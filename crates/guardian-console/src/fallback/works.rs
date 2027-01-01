//! "Collect works" over the school network: copies the Documents of the
//! computers of a room into a folder on this computer. The names and the sizes
//! come from students' computers, so every path is checked and every limit is
//! kept here too.

use std::collections::HashSet;
use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::time::{Duration, SystemTime, UNIX_EPOCH};

use guardian_core::works::{
    LOCAL_MAX_FILE, LOCAL_MAX_FILES, LOCAL_MAX_TOTAL, folder_name, local_path,
};
use guardian_local::channel::LocalStream;
use guardian_proto::v1::{
    CachedComputer, CachedUser, LocalReply, LocalRequest, WorksFile, WorksListRequest,
    WorksReadRequest, local_reply, local_request,
};
use tokio::io::AsyncWriteExt;

use super::client::{LocalClient, actor, request_id};

/// Computers copied from at once.
pub const PARALLEL: usize = 8;
/// How long a computer may think about one answer (a big folder on a slow disk).
const ANSWER: Duration = Duration::from_secs(60);
/// File systems round times (FAT: 2 s).
const SAME_TIME: i64 = 2;

/// What happened to the files of one computer.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Tally {
    /// New or newer: copied.
    pub copied: u32,
    /// Already here.
    pub unchanged: u32,
    /// The copy here was changed later than the file there: left alone.
    pub kept: u32,
    /// Left out: too big or too many.
    pub skipped: u32,
    /// Could not be read there or written here.
    pub failed: u32,
    /// Why the last one failed.
    pub error: Option<String>,
}

/// How far a computer is.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum State {
    /// Not reached yet.
    Waiting,
    /// Files copied so far.
    Copying(u32),
    /// Finished.
    Done {
        /// Who was signed in.
        user: String,
        /// The files.
        tally: Tally,
    },
    /// Nothing (more) could be copied, and why.
    Failed(String),
}

/// One computer in the report.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Row {
    /// Computer.
    pub id: u64,
    /// Its name.
    pub name: String,
    /// How far it is.
    pub state: State,
}

/// A collection, running or finished.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Report {
    /// The room's name.
    pub room: String,
    /// Where its files go (`<folder>/<room>`).
    pub folder: PathBuf,
    /// Still working.
    pub running: bool,
    /// The computers of the room, by name.
    pub computers: Vec<Row>,
}

impl Report {
    /// "Sala 1 works: 12 files copied from 3 of 5 computers."
    pub fn summary(&self) -> String {
        let (mut files, mut ok) = (0, 0);
        for r in &self.computers {
            if let State::Done { tally, .. } = &r.state {
                files += tally.copied;
                ok += 1;
            }
        }
        format!(
            "{} works: {files} {} copied from {ok} of {} computers.",
            self.room,
            if files == 1 { "file" } else { "files" },
            self.computers.len()
        )
    }
}

/// The folder of each computer of a room; equal names get the computer's id.
pub fn folders(computers: &[CachedComputer]) -> Vec<String> {
    let names: Vec<String> = computers.iter().map(|c| folder_name(&c.name)).collect();
    names
        .iter()
        .zip(computers)
        .map(|(n, c)| {
            let same = names
                .iter()
                .filter(|o| o.to_lowercase() == n.to_lowercase())
                .count();
            if same > 1 {
                format!("{n} ({})", c.id)
            } else {
                n.clone()
            }
        })
        .collect()
}

/// Two files of a Linux computer may differ only in case or in characters
/// other systems do not allow: the second gets a number.
fn unique(mut parts: Vec<String>, seen: &mut HashSet<String>) -> Vec<String> {
    let original = parts.last().cloned().unwrap_or_default();
    let mut n = 2;
    while !seen.insert(parts.join("/").to_lowercase()) {
        let name = match original.rsplit_once('.') {
            Some((stem, ext)) if !stem.is_empty() => format!("{stem} ({n}).{ext}"),
            _ => format!("{original} ({n})"),
        };
        if let Some(l) = parts.last_mut() {
            *l = name;
        }
        n += 1;
    }
    parts
}

enum Plan {
    Copy,
    Unchanged,
    Kept,
}

async fn plan(path: &Path, f: &WorksFile) -> Plan {
    let Ok(m) = tokio::fs::metadata(path).await else {
        return Plan::Copy;
    };
    let here = m
        .modified()
        .ok()
        .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
        .and_then(|d| i64::try_from(d.as_secs()).ok())
        .unwrap_or(0);
    if here > f.modified_unix.saturating_add(SAME_TIME) {
        Plan::Kept
    } else if m.len() == f.size && here >= f.modified_unix.saturating_sub(SAME_TIME) {
        Plan::Unchanged
    } else {
        Plan::Copy
    }
}

/// Why one exchange did not work.
enum Trouble {
    /// This file only.
    File(String),
    /// The whole computer.
    Computer(String),
}

struct Peer<'a> {
    ch: LocalStream,
    user: &'a CachedUser,
}

impl Peer<'_> {
    async fn ask(&mut self, kind: local_request::Kind) -> Result<local_reply::Kind, Trouble> {
        let lost = |e: String| Trouble::Computer(format!("The connection was lost: {e}."));
        self.ch
            .send(&LocalRequest {
                id: request_id(),
                actor: Some(actor(self.user)),
                kind: Some(kind),
            })
            .await
            .map_err(|e| lost(e.to_string()))?;
        let r: LocalReply = self.ch.recv().await.map_err(|e| lost(e.to_string()))?;
        match r.kind {
            Some(local_reply::Kind::Refused(x)) if x.code == "failed" => {
                Err(Trouble::File(x.message))
            }
            Some(local_reply::Kind::Refused(x)) => Err(Trouble::Computer(
                // What an agent without this feature answers.
                if x.code == "online" || x.code == "bad_request" {
                    "The agent on this computer is too old: update it.".into()
                } else {
                    x.message
                },
            )),
            Some(k) => Ok(k),
            None => Err(Trouble::Computer("Unexpected answer.".into())),
        }
    }

    async fn list(&mut self, room_id: i64) -> Result<(String, Vec<WorksFile>, u32), String> {
        let mut files: Vec<WorksFile> = Vec::new();
        loop {
            let start = u32::try_from(files.len()).unwrap_or(u32::MAX);
            let ask = local_request::Kind::WorksList(WorksListRequest { room_id, start });
            let l = match self.ask(ask).await {
                Ok(local_reply::Kind::WorksList(l)) => l,
                Ok(_) => return Err("Unexpected answer.".into()),
                Err(Trouble::File(m) | Trouble::Computer(m)) => return Err(m),
            };
            let end = l.files.is_empty();
            files.extend(l.files);
            let total = usize::try_from(l.total).unwrap_or(usize::MAX);
            if end || files.len() >= total || files.len() >= LOCAL_MAX_FILES {
                files.truncate(LOCAL_MAX_FILES);
                return Ok((l.user, files, l.skipped));
            }
        }
    }

    /// Copies one file next to its place, then renames it there, so a lost
    /// connection never leaves half a file behind.
    async fn copy(
        &mut self,
        room_id: i64,
        index: u32,
        f: &WorksFile,
        path: &Path,
    ) -> Result<u64, Trouble> {
        let here = |e: std::io::Error| Trouble::File(e.to_string());
        let dir = path.parent().unwrap_or(path);
        tokio::fs::create_dir_all(dir).await.map_err(here)?;
        let tmp = dir.join(format!(".guardian-{}.part", request_id()));
        let r = self.fetch(room_id, index, f, &tmp).await;
        let r = match r {
            Ok(n) => tokio::fs::rename(&tmp, path)
                .await
                .map(|()| n)
                .map_err(here),
            Err(e) => Err(e),
        };
        if r.is_err() {
            let _ = tokio::fs::remove_file(&tmp).await;
        }
        r
    }

    async fn fetch(
        &mut self,
        room_id: i64,
        index: u32,
        f: &WorksFile,
        tmp: &Path,
    ) -> Result<u64, Trouble> {
        let here = |e: std::io::Error| Trouble::File(e.to_string());
        let mut out = tokio::fs::File::create_new(tmp).await.map_err(here)?;
        let mut offset = 0u64;
        loop {
            let ask = local_request::Kind::WorksRead(WorksReadRequest {
                room_id,
                index,
                offset,
            });
            let local_reply::Kind::WorksChunk(c) = self.ask(ask).await? else {
                return Err(Trouble::Computer("Unexpected answer.".into()));
            };
            if c.data.is_empty() && !c.last {
                return Err(Trouble::Computer("Unexpected answer.".into()));
            }
            offset += u64::try_from(c.data.len()).unwrap_or(0);
            if offset > LOCAL_MAX_FILE {
                return Err(Trouble::File("the file grew too big".into()));
            }
            out.write_all(&c.data).await.map_err(here)?;
            if c.last {
                break;
            }
        }
        out.flush().await.map_err(here)?;
        let time = SystemTime::UNIX_EPOCH
            .checked_add(Duration::from_secs(
                u64::try_from(f.modified_unix).unwrap_or(0),
            ))
            .unwrap_or(UNIX_EPOCH);
        let std = out.into_std().await;
        if let Err(e) = std.set_modified(time) {
            tracing::debug!("cannot set the time of {}: {e}", tmp.display());
        }
        Ok(offset)
    }
}

impl LocalClient {
    /// Copies the works of one computer into `dest/<user>`. `None`: nothing
    /// answered at `addr`. `progress` gets the number of files copied so far.
    pub async fn collect(
        &self,
        addr: SocketAddr,
        c: &CachedComputer,
        user: &CachedUser,
        room_id: i64,
        dest: &Path,
        progress: &(dyn Fn(u32) + Send + Sync),
    ) -> Option<State> {
        let ch = self.open(addr, c, ANSWER).await?;
        let mut peer = Peer { ch, user };
        progress(0);
        let (who, files, skipped) = match peer.list(room_id).await {
            Ok(x) => x,
            Err(m) => return Some(State::Failed(m)),
        };
        let dest = dest.join(folder_name(&who));
        let mut t = Tally {
            skipped,
            ..Default::default()
        };
        let mut seen = HashSet::new();
        let mut total = 0u64;
        for (i, f) in files.iter().enumerate() {
            let Some(parts) = local_path(&f.path) else {
                t.skipped += 1;
                continue;
            };
            let path = unique(parts, &mut seen)
                .iter()
                .fold(dest.clone(), |p, x| p.join(x));
            match plan(&path, f).await {
                Plan::Unchanged => t.unchanged += 1,
                Plan::Kept => t.kept += 1,
                Plan::Copy
                    if f.size > LOCAL_MAX_FILE
                        || total.saturating_add(f.size) > LOCAL_MAX_TOTAL =>
                {
                    t.skipped += 1;
                }
                Plan::Copy => {
                    let index = u32::try_from(i).unwrap_or(u32::MAX);
                    match peer.copy(room_id, index, f, &path).await {
                        Ok(n) => {
                            total = total.saturating_add(n);
                            t.copied += 1;
                            progress(t.copied);
                        }
                        Err(Trouble::File(m)) => {
                            tracing::warn!("collecting {} from {}: {m}", f.path, c.name);
                            t.failed += 1;
                            t.error = Some(format!("{}: {m}", f.path));
                        }
                        Err(Trouble::Computer(m)) => {
                            return Some(State::Failed(format!(
                                "{m} Files copied before: {}.",
                                t.copied
                            )));
                        }
                    }
                }
            }
        }
        Some(State::Done {
            user: who,
            tally: t,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pc(id: u64, name: &str) -> CachedComputer {
        CachedComputer {
            id,
            name: name.into(),
            ..Default::default()
        }
    }

    #[test]
    fn computers_with_one_name_get_two_folders() {
        assert_eq!(
            folders(&[pc(1, "PC"), pc(2, "pc"), pc(3, "b/c")]),
            ["PC (1)", "pc (2)", "b_c"]
        );
    }

    #[test]
    fn names_that_clash_get_a_number() {
        let mut seen = HashSet::new();
        let mut put =
            |p: &str| unique(p.split('/').map(str::to_string).collect(), &mut seen).join("/");
        assert_eq!(put("a/Tema.odt"), "a/Tema.odt");
        assert_eq!(put("a/tema.odt"), "a/tema (2).odt");
        assert_eq!(put("a/TEMA.odt"), "a/TEMA (3).odt");
        assert_eq!(put("b/tema.odt"), "b/tema.odt");
        assert_eq!(put("x"), "x");
        assert_eq!(put("X"), "X (2)");
    }
}
