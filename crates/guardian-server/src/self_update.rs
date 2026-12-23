//! The server updating itself (Linux service installed by `server-linux/install.sh`).
//!
//! The server runs as the user `guardian` and cannot replace its own program.
//! Two sides, two directories:
//!
//! - **The server** (`<data dir>/update/`, owned by `guardian`) writes `request`
//!   (`<id> <version>`) when an admin asks, and `ready` (`<version> <pid>`)
//!   once it listens. Around an update it saves the database before the new
//!   version opens it and puts it back when the old version returns
//!   ([`before_open`]).
//! - **The helper** (`guardian-server self-update` as root, started by
//!   `guardian-server-update.path`; [`STATE_DIR`], owned by root) takes only a
//!   version number from the request, and only a newer one. It downloads the
//!   release's `server-update.txt`, checks its signature and every file,
//!   replaces the programs, restarts the service and waits for `ready` from
//!   the service's main process. A version that does not come up is replaced
//!   by the old one.
//!
//! The helper never writes in the server's directory, so a hijacked server
//! cannot point it at other files; everything it reads there is untrusted.

use std::path::{Path, PathBuf};
use std::time::Duration;

use guardian_core::update::{
    MAX_MANIFEST, ManifestFile, SERVER_MANIFEST_ASSET, SERVER_SIGNATURE_ASSET, UpdateError,
    Version, asset_url, this_platform, verify_server_manifest_with,
};
use guardian_proto::v1::{ServerUpdateInfo, ServerUpdateState as State};
use sha2::{Digest, Sha256};

use crate::config::ServerConfig;

/// This server's version.
pub const SERVER_VERSION: &str = env!("CARGO_PKG_VERSION");
/// The helper's directory (root, readable by the server).
pub const STATE_DIR: &str = "/var/lib/guardian-update";
/// The files an update may replace, in the order they are replaced.
const NAMES: &[&str] = &["guardian-cli", "guardian-server"];
/// A request the helper has not taken by then is reported as failed.
const HELPER_ANSWERS_WITHIN: i64 = 60;
/// Main processes seen while waiting after which the new version "keeps stopping".
const MAX_PROCESSES: usize = 4;

/// What the helper last did.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Status {
    /// The request it belongs to.
    pub id: u64,
    /// How far it got.
    pub state: State,
    /// The version replaced.
    pub from: Version,
    /// The version asked for.
    pub to: Version,
    /// When this was written (Unix seconds).
    pub at: i64,
    /// Why it failed.
    pub error: String,
}

fn state_name(s: State) -> &'static str {
    match s {
        State::ServerUpdateNone => "none",
        State::ServerUpdateRequested => "requested",
        State::ServerUpdateDownloading => "downloading",
        State::ServerUpdateStarting => "starting",
        State::ServerUpdateDone => "done",
        State::ServerUpdateFailed => "failed",
        State::ServerUpdateRolledBack => "rolled_back",
    }
}

fn state_from(s: &str) -> Option<State> {
    [
        State::ServerUpdateDownloading,
        State::ServerUpdateStarting,
        State::ServerUpdateDone,
        State::ServerUpdateFailed,
        State::ServerUpdateRolledBack,
    ]
    .into_iter()
    .find(|x| state_name(*x) == s)
}

/// A small regular file (no symlink, no device), as text.
fn read_small(path: &Path) -> Option<String> {
    let m = std::fs::symlink_metadata(path).ok()?;
    if !m.is_file() || m.len() > 4096 {
        return None;
    }
    std::fs::read_to_string(path).ok()
}

/// Writes `path` in one step (a reader never sees half of it).
fn write_whole(path: &Path, text: &str) -> std::io::Result<()> {
    let tmp = path.with_extension("tmp");
    std::fs::write(&tmp, text)?;
    std::fs::rename(&tmp, path)
}

/// The helper's status, if it ever ran.
pub fn read_status(state_dir: &Path) -> Option<Status> {
    let text = read_small(&state_dir.join("status"))?;
    let get = |k: &str| {
        text.lines()
            .find_map(|l| l.strip_prefix(k)?.strip_prefix(' '))
    };
    Some(Status {
        id: get("id")?.parse().ok()?,
        state: state_from(get("state")?)?,
        from: Version::parse(get("from")?).ok()?,
        to: Version::parse(get("to")?).ok()?,
        at: get("at")?.parse().ok()?,
        error: get("error").unwrap_or_default().to_string(),
    })
}

/// Writes the helper's status.
pub fn write_status(state_dir: &Path, s: &Status) -> std::io::Result<()> {
    let error: String = s
        .error
        .chars()
        .map(|c| if c.is_control() { ' ' } else { c })
        .take(500)
        .collect();
    write_whole(
        &state_dir.join("status"),
        &format!(
            "id {}\nstate {}\nfrom {}\nto {}\nat {}\nerror {error}\n",
            s.id,
            state_name(s.state),
            s.from,
            s.to,
            s.at
        ),
    )
}

fn update_dir(data_dir: &Path) -> PathBuf {
    data_dir.join("update")
}

fn read_request(data_dir: &Path) -> Option<(u64, Version)> {
    let text = read_small(&update_dir(data_dir).join("request"))?;
    let (id, v) = text.trim().split_once(' ')?;
    Some((id.parse().ok()?, Version::parse(v).ok()?))
}

fn read_ready(data_dir: &Path) -> Option<(Version, u32)> {
    let text = read_small(&update_dir(data_dir).join("ready"))?;
    let (v, pid) = text.trim().split_once(' ')?;
    Some((Version::parse(v).ok()?, pid.parse().ok()?))
}

// ---- The server's side ----

/// Asks the helper to install `version`.
pub fn request(data_dir: &Path, state_dir: &Path, version: Version) -> Result<(), String> {
    let current = Version::parse(SERVER_VERSION).map_err(|e| e.to_string())?;
    if version <= current {
        return Err(format!("the server already runs {current}"));
    }
    if matches!(
        last_update(data_dir, state_dir).map(|s| s.state),
        Some(
            State::ServerUpdateRequested
                | State::ServerUpdateDownloading
                | State::ServerUpdateStarting
        )
    ) {
        return Err("a server update is already running".into());
    }
    let id = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| d.as_millis())
        .unwrap_or_default();
    let dir = update_dir(data_dir);
    std::fs::create_dir_all(&dir)
        .and_then(|()| write_whole(&dir.join("request"), &format!("{id} {version}\n")))
        .map_err(|e| format!("cannot ask for the update: {e}"))
}

/// The last update: the helper's status, or a request it has not taken yet.
fn last_update(data_dir: &Path, state_dir: &Path) -> Option<Status> {
    let status = read_status(state_dir);
    let Some((id, to)) = read_request(data_dir) else {
        return status;
    };
    if status.as_ref().is_some_and(|s| s.id == id) {
        return status;
    }
    let at = i64::try_from(id / 1000).unwrap_or_default();
    let late = crate::db::now_unix() - at > HELPER_ANSWERS_WITHIN;
    Some(Status {
        id,
        state: if late {
            State::ServerUpdateFailed
        } else {
            State::ServerUpdateRequested
        },
        from: Version::parse(SERVER_VERSION).ok()?,
        to,
        at,
        error: if late {
            "the update service did not start: run the server's install command again".into()
        } else {
            String::new()
        },
    })
}

/// What clients are told.
pub fn info(config: &ServerConfig, latest: String) -> ServerUpdateInfo {
    let mut i = ServerUpdateInfo {
        version: SERVER_VERSION.to_string(),
        supported: config.update_state_dir.is_some(),
        latest,
        ..Default::default()
    };
    if let Some(s) = config
        .update_state_dir
        .as_deref()
        .and_then(|d| last_update(&config.data_dir, d))
    {
        i.state = s.state as i32;
        i.target = s.to.to_string();
        i.error = s.error;
        i.at_unix = s.at;
    }
    i
}

/// Tells the helper that this process (of `version`) listens.
pub fn write_ready(data_dir: &Path, version: &str) -> std::io::Result<()> {
    let dir = update_dir(data_dir);
    std::fs::create_dir_all(&dir)?;
    write_whole(
        &dir.join("ready"),
        &format!("{version} {}\n", std::process::id()),
    )
}

fn with_suffix(p: &Path, suffix: &str) -> PathBuf {
    let mut s = p.as_os_str().to_owned();
    s.push(suffix);
    PathBuf::from(s)
}

/// Copies (or moves) a closed SQLite database with its write-ahead log. The
/// main file comes last: it exists only if the rest does.
fn transfer(from: &Path, to: &Path, keep: bool) -> std::io::Result<()> {
    let (from_wal, to_wal) = (with_suffix(from, "-wal"), with_suffix(to, "-wal"));
    for f in [to, &to_wal, &with_suffix(to, "-shm")] {
        if f.exists() {
            std::fs::remove_file(f)?;
        }
    }
    let one = |a: &Path, b: &Path| {
        if keep {
            let tmp = with_suffix(b, ".tmp");
            std::fs::copy(a, &tmp)?;
            std::fs::rename(&tmp, b)
        } else {
            std::fs::rename(a, b)
        }
    };
    if from_wal.exists() {
        one(&from_wal, &to_wal)?;
    }
    one(from, to)
}

/// Before the database is opened: a freshly installed version saves it once
/// (`update/before-<id>.db`); the old version, back after a failed update,
/// restores it (the other one stays as `guardian.db.failed`).
pub fn before_open(data_dir: &Path, state_dir: &Path, version: &str) -> Result<(), String> {
    let Some(s) = read_status(state_dir) else {
        return Ok(());
    };
    let current = Version::parse(version).map_err(|e| e.to_string())?;
    let dir = update_dir(data_dir);
    let db = data_dir.join("guardian.db");
    let saved = dir.join(format!("before-{}.db", s.id));
    match s.state {
        State::ServerUpdateStarting if s.to == current && db.exists() && !saved.exists() => {
            std::fs::create_dir_all(&dir)
                .and_then(|()| remove_saved(&dir))
                .and_then(|()| transfer(&db, &saved, true))
                .map_err(|e| format!("cannot save the database before the update: {e}"))?;
            tracing::info!("database saved to {}", saved.display());
        }
        State::ServerUpdateRolledBack if s.from == current && saved.exists() => {
            let failed = data_dir.join("guardian.db.failed");
            let result = if db.exists() {
                transfer(&db, &failed, false)
            } else {
                Ok(())
            };
            result
                .and_then(|()| transfer(&saved, &db, false))
                .map_err(|e| format!("cannot restore the database after the update: {e}"))?;
            tracing::warn!("update to {} undone: database restored", s.to);
        }
        _ => {}
    }
    Ok(())
}

/// Removes the databases saved by earlier updates.
fn remove_saved(dir: &Path) -> std::io::Result<()> {
    for e in std::fs::read_dir(dir)? {
        let e = e?;
        if e.file_name().to_string_lossy().starts_with("before-") {
            std::fs::remove_file(e.path())?;
        }
    }
    Ok(())
}

// ---- The helper's side (root) ----

/// The service the helper restarts.
pub trait Service {
    /// Stops it and starts the installed program.
    fn restart(&self) -> Result<(), String>;
    /// Its main process, while it runs.
    fn main_pid(&self) -> Option<u32>;
}

/// `guardian-server.service` through `systemctl`.
#[derive(Debug)]
pub struct Systemd;

const UNIT: &str = "guardian-server.service";

fn systemctl(args: &[&str]) -> Result<String, String> {
    let o = std::process::Command::new("systemctl")
        .args(args)
        .output()
        .map_err(|e| format!("systemctl: {e}"))?;
    if !o.status.success() {
        return Err(format!(
            "systemctl {}: {}",
            args.join(" "),
            String::from_utf8_lossy(&o.stderr).trim()
        ));
    }
    Ok(String::from_utf8_lossy(&o.stdout).trim().to_string())
}

impl Service for Systemd {
    fn restart(&self) -> Result<(), String> {
        // Earlier failures must not count against the start limit.
        let _ = systemctl(&["reset-failed", UNIT]);
        systemctl(&["restart", UNIT]).map(|_| ())
    }

    fn main_pid(&self) -> Option<u32> {
        let pid = systemctl(&["show", "--property=MainPID", "--value", UNIT]).ok()?;
        pid.parse().ok().filter(|p| *p != 0)
    }
}

/// How the helper works.
#[derive(Debug, Clone)]
pub struct HelperOptions {
    /// The server's data directory.
    pub data_dir: PathBuf,
    /// [`STATE_DIR`].
    pub state_dir: PathBuf,
    /// Where `guardian-server` and `guardian-cli` are installed.
    pub install_dir: PathBuf,
    /// `None` = GitHub, else `<base>/<version>/<asset>`.
    pub base_url: Option<String>,
    /// The release public key.
    pub key: [u8; 32],
    /// The installed version.
    pub current: Version,
    /// The new version must listen within this.
    pub ready_within: Duration,
    /// … and keep running this long.
    pub stable_for: Duration,
    /// Each download may take this long.
    pub download_timeout: Duration,
}

impl HelperOptions {
    /// For the server this program is installed with.
    pub fn production(
        data_dir: PathBuf,
        base_url: Option<String>,
    ) -> Result<HelperOptions, String> {
        let exe = std::env::current_exe().map_err(|e| format!("own path: {e}"))?;
        Ok(HelperOptions {
            data_dir,
            state_dir: PathBuf::from(STATE_DIR),
            install_dir: exe
                .parent()
                .ok_or("the program has no directory")?
                .to_path_buf(),
            base_url,
            key: guardian_core::update::RELEASE_PUBLIC_KEY,
            current: Version::parse(SERVER_VERSION).map_err(|e| e.to_string())?,
            ready_within: Duration::from_secs(180),
            stable_for: Duration::from_secs(10),
            download_timeout: Duration::from_secs(600),
        })
    }

    fn save(&self, s: &mut Status, state: State, error: &str) -> Result<(), String> {
        s.state = state;
        s.error = error.to_string();
        s.at = crate::db::now_unix();
        match state {
            State::ServerUpdateFailed | State::ServerUpdateRolledBack => {
                tracing::error!("server update to {}: {}: {error}", s.to, state_name(state));
            }
            _ => tracing::info!("server update to {}: {}", s.to, state_name(state)),
        }
        write_status(&self.state_dir, s).map_err(|e| format!("cannot write the status: {e}"))
    }

    fn path(&self, name: &str, suffix: &str) -> PathBuf {
        self.install_dir.join(format!("{name}{suffix}"))
    }

    /// Puts the `.old` programs back.
    fn restore(&self) -> Result<(), String> {
        for n in NAMES {
            let old = self.path(n, ".old");
            if old.is_file() {
                std::fs::rename(&old, self.path(n, ""))
                    .map_err(|e| format!("cannot restore {n}: {e}"))?;
                // Renaming a link over the same file leaves both names.
                let _ = std::fs::remove_file(&old);
            }
        }
        Ok(())
    }

    fn remove(&self, suffix: &str) {
        for n in NAMES {
            let _ = std::fs::remove_file(self.path(n, suffix));
        }
    }
}

/// One run of the helper: finishes an update that was interrupted (power cut),
/// then does what the server asked for, once per request.
pub async fn run_helper(o: &HelperOptions, service: &dyn Service) -> Result<(), String> {
    let mut last = read_status(&o.state_dir);
    if let Some(s) = &mut last {
        match s.state {
            State::ServerUpdateDownloading => {
                o.remove(".new");
                o.save(s, State::ServerUpdateFailed, "the update was interrupted")?;
            }
            State::ServerUpdateStarting => return watch(o, service, s).await,
            _ => {}
        }
    }
    let Some((id, to)) = read_request(&o.data_dir) else {
        return Ok(());
    };
    if last.is_some_and(|s| s.id == id) {
        return Ok(());
    }
    let mut s = Status {
        id,
        state: State::ServerUpdateDownloading,
        from: o.current,
        to,
        at: 0,
        error: String::new(),
    };
    if to <= o.current {
        let why = format!("the server already runs {}", o.current);
        return o.save(&mut s, State::ServerUpdateFailed, &why);
    }
    o.save(&mut s, State::ServerUpdateDownloading, "")?;
    let files = match download(o, to).await {
        Ok(f) => f,
        Err(e) => {
            o.remove(".new");
            return o.save(&mut s, State::ServerUpdateFailed, &e);
        }
    };
    // The old programs stay as hard links, so each one is replaced in one step.
    o.remove(".old");
    for f in &files {
        if let Err(e) = std::fs::hard_link(o.path(&f.name, ""), o.path(&f.name, ".old")) {
            o.remove(".old");
            o.remove(".new");
            let why = format!("cannot keep the old {}: {e}", f.name);
            return o.save(&mut s, State::ServerUpdateFailed, &why);
        }
    }
    // From here on an interrupted update is finished or undone by `watch`.
    o.save(&mut s, State::ServerUpdateStarting, "")?;
    for n in NAMES {
        if let Err(e) = std::fs::rename(o.path(n, ".new"), o.path(n, "")) {
            o.restore()?;
            o.remove(".new");
            let why = format!("cannot replace {n}: {e}");
            return o.save(&mut s, State::ServerUpdateFailed, &why);
        }
    }
    if let Err(e) = service.restart() {
        return undo(o, service, &mut s, &e);
    }
    watch(o, service, &mut s).await
}

/// Waits for the new version to listen and keep running; undoes the update if
/// it does not.
async fn watch(o: &HelperOptions, service: &dyn Service, s: &mut Status) -> Result<(), String> {
    let start = tokio::time::Instant::now();
    let mut seen: Vec<u32> = Vec::new();
    let mut steady: Option<(u32, tokio::time::Instant)> = None;
    loop {
        let pid = service.main_pid();
        if let Some(p) = pid
            && !seen.contains(&p)
        {
            seen.push(p);
        }
        match read_ready(&o.data_dir).filter(|(_, p)| Some(*p) == pid) {
            Some((v, p)) if v == s.to => match steady {
                Some((q, since)) if q == p => {
                    if since.elapsed() >= o.stable_for {
                        o.remove(".old");
                        o.remove(".new");
                        return o.save(s, State::ServerUpdateDone, "");
                    }
                }
                _ => steady = Some((p, tokio::time::Instant::now())),
            },
            Some((v, _)) => {
                // Interrupted before the server was replaced, or someone
                // installed another version meanwhile.
                if v == s.from {
                    o.restore()?;
                }
                o.remove(".old");
                o.remove(".new");
                return o.save(s, State::ServerUpdateFailed, "the update was interrupted");
            }
            None => steady = None,
        }
        if seen.len() >= MAX_PROCESSES {
            return undo(o, service, s, "the new version keeps stopping");
        }
        if steady.is_none() && start.elapsed() >= o.ready_within {
            return undo(o, service, s, "the new version did not start in time");
        }
        tokio::time::sleep(Duration::from_millis(250).min(o.stable_for / 2)).await;
    }
}

fn undo(o: &HelperOptions, service: &dyn Service, s: &mut Status, why: &str) -> Result<(), String> {
    o.restore()?;
    o.remove(".new");
    // Written before the restart: the old version then restores its database.
    o.save(s, State::ServerUpdateRolledBack, why)?;
    service.restart()
}

/// Downloads and checks the release's files into `<name>.new`.
async fn download(o: &HelperOptions, version: Version) -> Result<Vec<ManifestFile>, String> {
    let mut f =
        guardian_client::https::Fetcher::public(o.download_timeout).map_err(|e| e.to_string())?;
    if o.base_url
        .as_deref()
        .is_some_and(|b| b.starts_with("http://"))
    {
        f = f.allowing_http();
    }
    let get = |asset: String, max: u64| {
        let url = match &o.base_url {
            Some(b) => format!("{}/{version}/{asset}", b.trim_end_matches('/')),
            None => asset_url(version, &asset),
        };
        let f = f.clone();
        async move {
            f.get(&url, "application/octet-stream", max)
                .await
                .map_err(|e| format!("download of {asset} failed: {e}"))
        }
    };
    let manifest = get(SERVER_MANIFEST_ASSET.to_string(), MAX_MANIFEST as u64).await?;
    let sig = get(SERVER_SIGNATURE_ASSET.to_string(), 1024).await?;
    let m =
        verify_server_manifest_with(&o.key, &manifest, &sig, version).map_err(|e| e.to_string())?;
    let files: Vec<ManifestFile> = m
        .for_platform(this_platform())
        .map_err(|e| e.to_string())?
        .into_iter()
        .cloned()
        .collect();
    let mut names: Vec<&str> = files.iter().map(|f| f.name.as_str()).collect();
    names.sort_unstable();
    if names != NAMES {
        return Err(format!("the release names other files: {names:?}"));
    }
    for file in &files {
        let body = get(file.asset.clone(), file.size).await?;
        let sha = hex::encode(Sha256::digest(&body));
        if body.len() as u64 != file.size || sha != file.sha256 {
            return Err(UpdateError::Mismatch(file.asset.clone()).to_string());
        }
        let new = o.path(&file.name, ".new");
        write_executable(&new, &body)
            .map_err(|e| format!("cannot write {}: {e}", new.display()))?;
    }
    Ok(files)
}

fn write_executable(path: &Path, body: &[u8]) -> std::io::Result<()> {
    use std::io::Write;
    let _ = std::fs::remove_file(path);
    let mut f = std::fs::File::create(path)?;
    f.write_all(body)?;
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        f.set_permissions(std::fs::Permissions::from_mode(0o755))?;
    }
    f.sync_all()
}
