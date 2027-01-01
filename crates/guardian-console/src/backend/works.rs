//! "Collect works" over the school network: runs the copies of a room side by
//! side and keeps the window informed.

use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::sync::atomic::Ordering;
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};

use futures_util::StreamExt;
use futures_util::stream;
use guardian_core::works::folder_name;
use guardian_proto::v1::CachedComputer;

use super::{Core, Event, fallback, lock};
use crate::fallback::client::DISCOVER_WAIT;
use crate::fallback::works::{PARALLEL, Report, Row, State, folders};

/// The window hears about copied files at most this often.
const TELL_EVERY: Duration = Duration::from_millis(300);

/// The text for a computer that did not answer.
pub const NO_ANSWER: &str =
    "No answer: it is off, on another network, or port 11500 is closed there.";

struct Live {
    core: Arc<Core>,
    report: Mutex<(Report, Instant)>,
}

impl Live {
    fn set(&self, id: u64, state: State) {
        let mut g = lock(&self.report);
        let quiet = matches!(state, State::Copying(n) if n > 0);
        if let Some(r) = g.0.computers.iter_mut().find(|r| r.id == id) {
            r.state = state;
        }
        if quiet && g.1.elapsed() < TELL_EVERY {
            return;
        }
        g.1 = Instant::now();
        self.core.emit(Event::Works(g.0.clone()));
    }
}

/// Lets the next collection start, whatever ended this one.
struct Running(Arc<Core>);

impl Drop for Running {
    fn drop(&mut self) {
        self.0.collecting.store(false, Ordering::SeqCst);
    }
}

async fn prepare(folder: &Path, room: &str) -> Result<PathBuf, String> {
    if !folder.is_absolute() {
        return Err("Pick a folder with its full path.".into());
    }
    let dir = folder.join(folder_name(room));
    tokio::fs::create_dir_all(&dir)
        .await
        .map_err(|e| format!("Cannot create {}: {e}", dir.display()))?;
    Ok(dir)
}

/// `CollectWorksLocal`.
pub(crate) async fn collect(core: Arc<Core>, room_id: i64, room: String, folder: PathBuf) {
    if core.collecting.swap(true, Ordering::SeqCst) {
        core.emit(Event::Error("A collection is already running.".into()));
        return;
    }
    let _running = Running(core.clone());
    let dir = match prepare(&folder, &room).await {
        Ok(d) => d,
        Err(e) => {
            core.emit(Event::Error(e));
            return;
        }
    };
    {
        let mut s = lock(&core.settings);
        if s.works_dir.as_ref() != Some(&folder) {
            s.works_dir = Some(folder);
            let copy = s.clone();
            drop(s);
            core.save_settings(&copy);
        }
    }
    let c = match fallback::collector(&core, room_id).await {
        Ok(c) => c,
        Err(e) => {
            core.emit(Event::Error(e));
            return;
        }
    };
    let mut computers = c.computers.clone();
    computers.sort_by_key(|c| (c.name.to_lowercase(), c.id));
    let report = Report {
        room,
        folder: dir.clone(),
        running: true,
        computers: computers
            .iter()
            .map(|c| Row {
                id: c.id,
                name: c.name.clone(),
                state: State::Waiting,
            })
            .collect(),
    };
    core.emit(Event::Works(report.clone()));
    if c.fresh {
        // The server is telling the agents about this console right now.
        tokio::time::sleep(Duration::from_secs(1)).await;
    }
    let live = Arc::new(Live {
        core: core.clone(),
        report: Mutex::new((report, Instant::now())),
    });
    let jobs: Vec<(CachedComputer, PathBuf)> = computers
        .iter()
        .cloned()
        .zip(folders(&computers).into_iter().map(|f| dir.join(f)))
        .collect();
    let (client, user) = (Arc::new(c.client), Arc::new(c.user));
    let copy = |(pc, dest): (CachedComputer, PathBuf), addrs: Vec<SocketAddr>| {
        let (client, user, live) = (client.clone(), user.clone(), live.clone());
        async move {
            for a in addrs {
                let tell = |n| live.set(pc.id, State::Copying(n));
                if let Some(s) = client.collect(a, &pc, &user, room_id, &dest, &tell).await {
                    live.set(pc.id, s);
                    return None;
                }
            }
            Some((pc, dest))
        }
    };
    let first = jobs.into_iter().map(|j| {
        let addrs = client.candidates(&j.0, None);
        copy(j, addrs)
    });
    let missing: Vec<(CachedComputer, PathBuf)> = stream::iter(first)
        .buffer_unordered(PARALLEL)
        .filter_map(|x| async move { x })
        .collect()
        .await;
    if !missing.is_empty() {
        // Their addresses changed: ask the network where they are.
        let pcs: Vec<CachedComputer> = missing.iter().map(|(c, _)| c.clone()).collect();
        let found = client.discover(&pcs, DISCOVER_WAIT).await;
        let again = missing.into_iter().map(|j| {
            let addrs = found.get(&j.0.id).copied().into_iter().collect();
            copy(j, addrs)
        });
        let lost: Vec<(CachedComputer, PathBuf)> = stream::iter(again)
            .buffer_unordered(PARALLEL)
            .filter_map(|x| async move { x })
            .collect()
            .await;
        for (pc, _) in lost {
            live.set(pc.id, State::Failed(NO_ANSWER.into()));
        }
    }
    let mut r = lock(&live.report).0.clone();
    r.running = false;
    let text = r.summary();
    tracing::info!("{text}");
    core.emit(Event::Works(r));
    core.emit(Event::Done(text));
}
