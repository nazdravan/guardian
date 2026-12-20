//! The journal of closed programs: one entry per minute, program name and user,
//! kept in `kills.pb` until the server acks it.
//!
//! An entry grows (its `count`) until it is sent; after that a new kill in the
//! same minute opens a new entry, so an ack never drops a kill the server has
//! not seen. On every new connection all unacked entries are sent again; the
//! server keeps one row per `seq` and a resend replaces the count, so resends
//! never double anything.
//!
//! `count` is starts, not processes: one start of a program often ends in
//! several kills (a launcher that retries, helper processes, the desktop's
//! search starting the program in the background), so kills of the same name
//! and user less than [`SAME_START_GAP_MS`] apart count once, for at most
//! [`MAX_START_MS`] after the first.

use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::sync::Mutex;

use guardian_proto::v1::{KillEntry, KillStore};
use prost::Message as _;

use crate::store::{StoreError, atomic_write};

/// Most entries kept; the oldest are dropped beyond this.
pub const MAX_ENTRIES: usize = 5000;
/// Most entries in one `KillReport` frame (the server takes at most this many).
pub const MAX_PER_REPORT: usize = 1000;
/// Longest program or user name kept (characters).
const MAX_NAME: usize = 200;
/// Kills of the same program and user closer than this are one start.
pub const SAME_START_GAP_MS: i64 = 3_000;
/// A start never lasts longer than this, so a program restarted in a loop
/// keeps counting.
pub const MAX_START_MS: i64 = 10_000;

/// The start a kill belongs to: when it began and the last kill in it.
#[derive(Debug, Clone, Copy)]
struct Start {
    first_ms: i64,
    last_ms: i64,
}

#[derive(Debug, Default)]
struct Inner {
    store: KillStore,
    /// Entries with `seq <= sent_up_to` are on their way to the server.
    sent_up_to: u64,
    last_seq: u64,
    dirty: bool,
    /// The current start per (name, user); only in memory.
    starts: HashMap<(String, String), Start>,
}

/// The journal. Cheap to share behind an `Arc`.
#[derive(Debug)]
pub struct KillLog {
    path: PathBuf,
    inner: Mutex<Inner>,
}

fn cut(s: &str) -> String {
    s.chars().take(MAX_NAME).collect()
}

impl KillLog {
    /// Loads `path`; entries of another enrollment are dropped.
    pub fn load(path: &Path, computer_id: u64) -> KillLog {
        let store = match std::fs::read(path) {
            Ok(b) => match KillStore::decode(b.as_slice()) {
                Ok(s) if s.computer_id == computer_id => s,
                Ok(_) => KillStore::default(),
                Err(e) => {
                    tracing::warn!("{} is corrupt ({e}); ignoring it", path.display());
                    KillStore::default()
                }
            },
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => KillStore::default(),
            Err(e) => {
                tracing::warn!("cannot read {}: {e}", path.display());
                KillStore::default()
            }
        };
        let last_seq = store.entries.iter().map(|e| e.seq).max().unwrap_or(0);
        KillLog {
            path: path.to_path_buf(),
            inner: Mutex::new(Inner {
                store: KillStore {
                    computer_id,
                    ..store
                },
                last_seq,
                ..Inner::default()
            }),
        }
    }

    fn with<R>(&self, f: impl FnOnce(&mut Inner) -> R) -> R {
        let mut g = match self.inner.lock() {
            Ok(g) => g,
            Err(p) => p.into_inner(),
        };
        f(&mut g)
    }

    /// Notes that `name` (run by `user`) was closed at `now_ms` (Unix milliseconds).
    pub fn record(&self, name: &str, user: Option<&str>, now_ms: i64) {
        let minute = now_ms.div_euclid(60_000) * 60;
        let name = cut(name);
        let user = user.map(cut).unwrap_or_default();
        self.with(|i| {
            let key = (name.clone(), user.clone());
            if let Some(s) = i.starts.get_mut(&key) {
                let gap = now_ms - s.last_ms;
                if (0..SAME_START_GAP_MS).contains(&gap) && now_ms - s.first_ms < MAX_START_MS {
                    s.last_ms = now_ms;
                    return;
                }
            }
            if i.starts.len() >= 256 {
                i.starts
                    .retain(|_, s| (0..SAME_START_GAP_MS).contains(&(now_ms - s.last_ms)));
            }
            i.starts.insert(
                key,
                Start {
                    first_ms: now_ms,
                    last_ms: now_ms,
                },
            );
            let sent = i.sent_up_to;
            let open = i.store.entries.iter_mut().rev().find(|e| {
                e.seq > sent && e.minute_unix == minute && e.name == name && e.user == user
            });
            if let Some(e) = open {
                e.count = e.count.saturating_add(1);
            } else {
                // Seqs follow the clock, so they keep growing even if kills.pb is lost.
                let seq = (i.last_seq + 1).max(u64::try_from(now_ms).unwrap_or(0));
                i.last_seq = seq;
                i.store.entries.push(KillEntry {
                    seq,
                    minute_unix: minute,
                    name,
                    user,
                    count: 1,
                });
                if i.store.entries.len() > MAX_ENTRIES {
                    let drop = i.store.entries.len() - MAX_ENTRIES;
                    tracing::warn!("kill journal full; dropping the {drop} oldest entries");
                    i.store.entries.drain(..drop);
                }
            }
            i.dirty = true;
        });
    }

    /// Entries not sent yet, in reports of at most [`MAX_PER_REPORT`]; they
    /// count as sent from now on.
    pub fn take_unsent(&self) -> Vec<Vec<KillEntry>> {
        self.with(|i| {
            let sent = i.sent_up_to;
            let new: Vec<KillEntry> = i
                .store
                .entries
                .iter()
                .filter(|e| e.seq > sent)
                .cloned()
                .collect();
            if let Some(max) = new.iter().map(|e| e.seq).max() {
                i.sent_up_to = max;
            }
            new.chunks(MAX_PER_REPORT).map(<[_]>::to_vec).collect()
        })
    }

    /// Every unacked entry (a new connection: whatever was in flight may be lost).
    pub fn take_all(&self) -> Vec<Vec<KillEntry>> {
        self.with(|i| i.sent_up_to = 0);
        self.take_unsent()
    }

    /// The server stored every entry up to `up_to`.
    pub fn ack(&self, up_to: u64) {
        self.with(|i| {
            let before = i.store.entries.len();
            i.store.entries.retain(|e| e.seq > up_to);
            if i.store.entries.len() != before {
                i.dirty = true;
            }
        });
    }

    /// Entries waiting for the server.
    pub fn pending(&self) -> usize {
        self.with(|i| i.store.entries.len())
    }

    /// Writes `kills.pb` if something changed since the last save.
    pub fn save_if_dirty(&self) -> Result<(), StoreError> {
        let bytes = self.with(|i| {
            if !i.dirty {
                return None;
            }
            i.dirty = false;
            Some(i.store.encode_to_vec())
        });
        match bytes {
            Some(b) => atomic_write(&self.path, &b, true).map_err(|e| {
                self.with(|i| i.dirty = true);
                StoreError::io(&self.path, e)
            }),
            None => Ok(()),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const T0: i64 = 1_766_000_040_000; // a whole minute, in ms

    fn log() -> (tempfile::TempDir, KillLog) {
        let dir = tempfile::tempdir().unwrap();
        let l = KillLog::load(&dir.path().join("kills.pb"), 7);
        (dir, l)
    }

    fn flat(r: Vec<Vec<KillEntry>>) -> Vec<KillEntry> {
        r.into_iter().flatten().collect()
    }

    #[test]
    fn same_minute_name_and_user_are_grouped() {
        let (_d, l) = log();
        for s in 0..12 {
            l.record("roblox.exe", Some("elev"), T0 + s * 4000);
        }
        l.record("roblox.exe", Some("elev"), T0 + 60_000);
        l.record("roblox.exe", Some("prof"), T0 + 1000);
        l.record("steam.exe", Some("elev"), T0 + 2000);
        let e = flat(l.take_unsent());
        let rows: Vec<(i64, &str, &str, u32)> = e
            .iter()
            .map(|e| (e.minute_unix, e.name.as_str(), e.user.as_str(), e.count))
            .collect();
        let m = T0 / 1000;
        assert_eq!(
            rows,
            vec![
                (m, "roblox.exe", "elev", 12),
                (m + 60, "roblox.exe", "elev", 1),
                (m, "roblox.exe", "prof", 1),
                (m, "steam.exe", "elev", 1),
            ]
        );
        let mut seqs: Vec<u64> = e.iter().map(|e| e.seq).collect();
        seqs.dedup();
        assert_eq!(seqs.len(), 4);
        assert!(seqs.windows(2).all(|w| w[0] < w[1]));
    }

    #[test]
    fn a_sent_entry_does_not_grow_and_an_ack_keeps_newer_kills() {
        let (_d, l) = log();
        l.record("game", None, T0);
        let first = flat(l.take_unsent());
        assert_eq!(first.len(), 1);
        assert_eq!(first[0].user, "");
        // Same minute, after sending: a new entry.
        l.record("game", None, T0 + 5000);
        assert!(
            l.take_unsent()
                .iter()
                .flatten()
                .all(|e| e.seq > first[0].seq)
        );
        l.ack(first[0].seq);
        assert_eq!(l.pending(), 1);
        assert!(l.take_unsent().is_empty());
    }

    #[test]
    fn take_all_resends_what_was_not_acked() {
        let (_d, l) = log();
        l.record("a", None, T0);
        l.record("b", None, T0);
        assert_eq!(flat(l.take_unsent()).len(), 2);
        assert!(l.take_unsent().is_empty());
        assert_eq!(flat(l.take_all()).len(), 2);
    }

    #[test]
    fn reports_are_split_and_the_journal_is_capped() {
        let (_d, l) = log();
        for n in 0..(MAX_ENTRIES + 10) {
            l.record(&format!("p{n}"), None, T0);
        }
        assert_eq!(l.pending(), MAX_ENTRIES);
        let r = l.take_unsent();
        assert_eq!(r.len(), MAX_ENTRIES.div_ceil(MAX_PER_REPORT));
        assert!(r.iter().all(|c| c.len() <= MAX_PER_REPORT));
        assert_eq!(r[0][0].name, "p10");
    }

    #[test]
    fn long_names_are_cut() {
        let (_d, l) = log();
        l.record(&"x".repeat(1000), Some(&"u".repeat(1000)), T0);
        let e = flat(l.take_unsent());
        assert_eq!(e[0].name.chars().count(), MAX_NAME);
        assert_eq!(e[0].user.chars().count(), MAX_NAME);
    }

    #[test]
    fn survives_a_restart_and_ignores_another_enrollment() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("kills.pb");
        let l = KillLog::load(&path, 7);
        l.record("game", Some("elev"), T0);
        l.save_if_dirty().unwrap();
        let again = KillLog::load(&path, 7);
        assert_eq!(again.pending(), 1);
        // An unsent entry keeps growing after a restart; seqs keep growing too.
        again.record("game", Some("elev"), T0);
        again.record("other", Some("elev"), T0);
        let e = flat(again.take_unsent());
        assert_eq!(e.len(), 2);
        assert_eq!(e[0].count, 2);
        assert!(e[1].seq > e[0].seq);
        assert_eq!(KillLog::load(&path, 8).pending(), 0);
    }

    #[test]
    fn kills_close_together_are_one_start() {
        let (_d, l) = log();
        // A desktop search starting the program in the background, then the real start.
        for ms in [0, 600, 1000, 1200, 2600] {
            l.record("firefox", Some("elev"), T0 + ms);
        }
        // Another user at the same time is another start.
        l.record("firefox", Some("prof"), T0 + 700);
        // Started again later.
        l.record("firefox", Some("elev"), T0 + 30_000);
        let rows: Vec<(String, u32)> = flat(l.take_unsent())
            .into_iter()
            .map(|e| (e.user, e.count))
            .collect();
        assert_eq!(rows, vec![("elev".into(), 2), ("prof".into(), 1)]);
    }

    #[test]
    fn a_program_restarted_in_a_loop_keeps_counting() {
        let (_d, l) = log();
        // Every second for 25 s: a new start every MAX_START_MS.
        for s in 0..25 {
            l.record("game", None, T0 + s * 1000);
        }
        let e = flat(l.take_unsent());
        assert_eq!(e.iter().map(|e| e.count).sum::<u32>(), 3);
    }

    #[test]
    fn a_corrupt_file_is_ignored() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("kills.pb");
        std::fs::write(&path, b"\xff\xff\xff garbage").unwrap();
        assert_eq!(KillLog::load(&path, 7).pending(), 0);
    }
}
