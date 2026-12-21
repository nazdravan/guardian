//! Agent self-update (`agent.update`): installs the release the server asks
//! for, from GitHub, only if its manifest carries a valid release signature
//! and every file matches it (`guardian_core::update`).
//!
//! 1. `install`: downloads `agent-update.txt` + `.sig`, checks them, downloads
//!    this platform's `guardian-agent` and `guardian-worker` to `<name>.new`
//!    and checks size and SHA-256; writes the marker `update.txt` (from, to,
//!    starts) in the data dir; renames each `<name>` to `<name>.old` and
//!    `<name>.new` to `<name>` (a running program may be renamed on Linux and
//!    Windows). The agent then exits to be restarted by systemd / the service
//!    manager.
//! 2. `on_start` (next start): the marker names this version → `Confirm`, and
//!    the first connection to the server confirms it (`.old` files and marker
//!    removed). A version that keeps stopping (more than 3 starts) or does not
//!    reach the server within `confirm_within` is rolled back from the `.old`
//!    files and recorded in `update-failed.txt`, so it is not tried again.

use std::path::{Path, PathBuf};
use std::time::Duration;

use guardian_core::update::{
    MANIFEST_ASSET, MAX_MANIFEST, ManifestFile, SIGNATURE_ASSET, Version, asset_url, this_platform,
    verify_manifest_with,
};
use sha2::{Digest, Sha256};

/// Starts after which a new version that never confirmed is rolled back.
pub const MAX_STARTS: u32 = 3;
/// The files an update may replace.
const NAMES: &[&str] = &[
    "guardian-agent",
    "guardian-worker",
    "guardian-agent.exe",
    "guardian-worker.exe",
];

/// How updates are found and installed.
#[derive(Debug, Clone)]
pub struct UpdateOptions {
    /// Where `guardian-agent` and `guardian-worker` are installed.
    pub install_dir: PathBuf,
    /// `None` = GitHub; tests: `http://127.0.0.1:port` (`<base>/<version>/<asset>`).
    pub base_url: Option<String>,
    /// The release public key ([`guardian_core::update::RELEASE_PUBLIC_KEY`]).
    pub key: [u8; 32],
    /// The version running now.
    pub current: Version,
    /// A new version must reach the server within this (2 min in production).
    pub confirm_within: Duration,
    /// Each download may take this long (10 min in production).
    pub download_timeout: Duration,
}

impl UpdateOptions {
    /// Production settings for an agent installed in `install_dir`.
    pub fn production(install_dir: PathBuf) -> Option<UpdateOptions> {
        Some(UpdateOptions {
            install_dir,
            base_url: None,
            key: guardian_core::update::RELEASE_PUBLIC_KEY,
            current: Version::parse(crate::AGENT_VERSION).ok()?,
            confirm_within: Duration::from_secs(120),
            download_timeout: Duration::from_secs(600),
        })
    }

    fn url(&self, version: Version, asset: &str) -> String {
        match &self.base_url {
            Some(b) => format!("{}/{version}/{asset}", b.trim_end_matches('/')),
            None => asset_url(version, asset),
        }
    }
}

/// The marker of an update in progress.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Marker {
    /// The version replaced.
    pub from: Version,
    /// The version installed.
    pub to: Version,
    /// How often the new version has started.
    pub starts: u32,
}

fn marker_path(data: &Path) -> PathBuf {
    data.join("update.txt")
}

fn failed_path(data: &Path) -> PathBuf {
    data.join("update-failed.txt")
}

/// Reads the marker, if any.
pub fn read_marker(data: &Path) -> Option<Marker> {
    let text = std::fs::read_to_string(marker_path(data)).ok()?;
    let mut from = None;
    let mut to = None;
    let mut starts = 0;
    for l in text.lines() {
        match l.split_once(' ') {
            Some(("from", v)) => from = Version::parse(v).ok(),
            Some(("to", v)) => to = Version::parse(v).ok(),
            Some(("starts", n)) => starts = n.trim().parse().unwrap_or(0),
            _ => {}
        }
    }
    Some(Marker {
        from: from?,
        to: to?,
        starts,
    })
}

fn write_marker(data: &Path, m: &Marker) -> std::io::Result<()> {
    std::fs::write(
        marker_path(data),
        format!("from {}\nto {}\nstarts {}\n", m.from, m.to, m.starts),
    )
}

fn remove_marker(data: &Path) {
    let _ = std::fs::remove_file(marker_path(data));
}

/// A version that was installed and rolled back, and why.
pub fn read_failed(data: &Path) -> Option<(Version, String)> {
    let text = std::fs::read_to_string(failed_path(data)).ok()?;
    let (v, why) = text.split_once('\n').unwrap_or((text.as_str(), ""));
    Some((Version::parse(v).ok()?, why.trim().to_string()))
}

fn write_failed(data: &Path, v: Version, why: &str) {
    if let Err(e) = std::fs::write(failed_path(data), format!("{v}\n{why}\n")) {
        tracing::warn!("cannot record the failed update: {e}");
    }
}

/// What the start found.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Startup {
    /// No update in progress.
    Normal,
    /// This is a freshly installed version: confirm it once the server is reached.
    Confirm(Marker),
    /// The new version was rolled back: restart to run the old one.
    RolledBack,
}

/// Called once at start: confirms, counts or rolls back an update in progress.
pub fn on_start(data: &Path, o: &UpdateOptions) -> Startup {
    let Some(mut m) = read_marker(data) else {
        return Startup::Normal;
    };
    if o.current != m.to {
        // The old version runs again (rolled back, or the swap never happened).
        remove_marker(data);
        return Startup::Normal;
    }
    m.starts += 1;
    if m.starts > MAX_STARTS {
        tracing::error!("agent {} keeps stopping: going back to {}", m.to, m.from);
        rollback(data, o, m, "the new version kept stopping");
        return Startup::RolledBack;
    }
    if let Err(e) = write_marker(data, &m) {
        tracing::warn!("cannot update the update marker: {e}");
    }
    tracing::info!(
        "running {} after an update from {} (start {})",
        m.to,
        m.from,
        m.starts
    );
    Startup::Confirm(m)
}

/// The new version reached the server: drop the marker and the old files.
pub fn confirm(data: &Path, o: &UpdateOptions) {
    remove_marker(data);
    let _ = std::fs::remove_file(failed_path(data));
    for n in NAMES {
        let _ = std::fs::remove_file(o.install_dir.join(format!("{n}.old")));
    }
    tracing::info!("update to {} confirmed", o.current);
}

/// Puts the `.old` files back and records `to` as failed.
pub fn rollback(data: &Path, o: &UpdateOptions, m: Marker, why: &str) {
    for n in NAMES {
        let cur = o.install_dir.join(n);
        let old = o.install_dir.join(format!("{n}.old"));
        if old.is_file() {
            let bad = o.install_dir.join(format!("{n}.bad"));
            let _ = std::fs::remove_file(&bad);
            let _ = std::fs::rename(&cur, &bad);
            if let Err(e) = std::fs::rename(&old, &cur) {
                tracing::error!("cannot restore {}: {e}", cur.display());
            }
        }
    }
    write_failed(data, m.to, why);
    remove_marker(data);
}

/// Downloads, checks and installs `version`; on success the agent must exit to
/// be restarted.
pub async fn install(data: &Path, o: &UpdateOptions, version: Version) -> Result<(), String> {
    let mut f =
        guardian_client::https::Fetcher::public(o.download_timeout).map_err(|e| e.to_string())?;
    if o.base_url
        .as_deref()
        .is_some_and(|b| b.starts_with("http://"))
    {
        f = f.allowing_http();
    }
    let get = |asset: String, max: u64| {
        let url = o.url(version, &asset);
        let f = f.clone();
        async move {
            f.get(&url, "application/octet-stream", max)
                .await
                .map_err(|e| format!("download of {asset} failed: {e}"))
        }
    };
    let manifest = get(MANIFEST_ASSET.to_string(), MAX_MANIFEST as u64).await?;
    let sig = get(SIGNATURE_ASSET.to_string(), 1024).await?;
    let m = verify_manifest_with(&o.key, &manifest, &sig, version).map_err(|e| e.to_string())?;
    let files: Vec<ManifestFile> = m
        .for_platform(this_platform())
        .map_err(|e| e.to_string())?
        .into_iter()
        .cloned()
        .collect();
    if let Some(f) = files.iter().find(|f| !NAMES.contains(&f.name.as_str())) {
        return Err(format!("the release names an unexpected file {:?}", f.name));
    }
    for file in &files {
        let body = get(file.asset.clone(), file.size).await?;
        let sha = hex::encode(Sha256::digest(&body));
        if body.len() as u64 != file.size || sha != file.sha256 {
            return Err(
                guardian_core::update::UpdateError::Mismatch(file.asset.clone()).to_string(),
            );
        }
        let new = o.install_dir.join(format!("{}.new", file.name));
        write_executable(&new, &body)
            .map_err(|e| format!("cannot write {}: {e}", new.display()))?;
    }
    let marker = Marker {
        from: o.current,
        to: version,
        starts: 0,
    };
    write_marker(data, &marker).map_err(|e| format!("cannot write the update marker: {e}"))?;
    let mut done: Vec<&str> = Vec::new();
    for file in &files {
        if let Err(e) = swap(&o.install_dir, &file.name) {
            // Put back what was already swapped.
            for n in &done {
                let cur = o.install_dir.join(n);
                let _ = std::fs::rename(o.install_dir.join(format!("{n}.old")), &cur);
            }
            remove_marker(data);
            return Err(format!("cannot replace {}: {e}", file.name));
        }
        done.push(&file.name);
    }
    tracing::warn!("agent {version} installed over {}: restarting", o.current);
    Ok(())
}

fn swap(dir: &Path, name: &str) -> std::io::Result<()> {
    let cur = dir.join(name);
    let old = dir.join(format!("{name}.old"));
    let new = dir.join(format!("{name}.new"));
    let _ = std::fs::remove_file(&old);
    if cur.exists() {
        std::fs::rename(&cur, &old)?;
    }
    if let Err(e) = std::fs::rename(&new, &cur) {
        let _ = std::fs::rename(&old, &cur);
        return Err(e);
    }
    Ok(())
}

fn write_executable(path: &Path, body: &[u8]) -> std::io::Result<()> {
    let _ = std::fs::remove_file(path);
    std::fs::write(path, body)?;
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        std::fs::set_permissions(path, std::fs::Permissions::from_mode(0o755))?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn opts(dir: &Path, current: Version) -> UpdateOptions {
        UpdateOptions {
            install_dir: dir.to_path_buf(),
            base_url: None,
            key: [0; 32],
            current,
            confirm_within: Duration::from_secs(1),
            download_timeout: Duration::from_secs(1),
        }
    }

    #[test]
    fn a_new_version_that_keeps_stopping_is_rolled_back() {
        let d = tempfile::tempdir().unwrap();
        std::fs::write(d.path().join("guardian-agent"), "new").unwrap();
        std::fs::write(d.path().join("guardian-agent.old"), "old").unwrap();
        let m = Marker {
            from: Version(3, 0, 0),
            to: Version(3, 0, 1),
            starts: 0,
        };
        write_marker(d.path(), &m).unwrap();
        let o = opts(d.path(), Version(3, 0, 1));
        for n in 1..=MAX_STARTS {
            assert_eq!(
                on_start(d.path(), &o),
                Startup::Confirm(Marker { starts: n, ..m })
            );
        }
        assert_eq!(on_start(d.path(), &o), Startup::RolledBack);
        assert_eq!(
            std::fs::read_to_string(d.path().join("guardian-agent")).unwrap(),
            "old"
        );
        assert!(read_marker(d.path()).is_none());
        assert_eq!(
            read_failed(d.path()),
            Some((Version(3, 0, 1), "the new version kept stopping".into()))
        );
        // The old version starting again finds nothing to do.
        assert_eq!(
            on_start(d.path(), &opts(d.path(), Version(3, 0, 0))),
            Startup::Normal
        );
    }

    #[test]
    fn confirming_removes_the_old_files() {
        let d = tempfile::tempdir().unwrap();
        std::fs::write(d.path().join("guardian-agent.old"), "old").unwrap();
        std::fs::write(d.path().join("guardian-worker.old"), "old").unwrap();
        write_marker(
            d.path(),
            &Marker {
                from: Version(3, 0, 0),
                to: Version(3, 0, 1),
                starts: 1,
            },
        )
        .unwrap();
        confirm(d.path(), &opts(d.path(), Version(3, 0, 1)));
        assert!(!d.path().join("guardian-agent.old").exists());
        assert!(!d.path().join("guardian-worker.old").exists());
        assert!(read_marker(d.path()).is_none());
    }

    #[test]
    fn a_marker_for_another_version_is_dropped() {
        let d = tempfile::tempdir().unwrap();
        write_marker(
            d.path(),
            &Marker {
                from: Version(3, 0, 0),
                to: Version(3, 0, 1),
                starts: 1,
            },
        )
        .unwrap();
        assert_eq!(
            on_start(d.path(), &opts(d.path(), Version(3, 0, 0))),
            Startup::Normal
        );
        assert!(read_marker(d.path()).is_none());
    }
}
