//! The operating system behind one trait: processes, process-start events, the
//! active user session, system information and trusted executable locations.
//!
//! Only the Windows FFI modules (`windows/ffi_*.rs`) contain `unsafe`; everything
//! else, including all of Linux, is safe Rust.

#![deny(unsafe_code)]

use std::path::Path;
use std::sync::Arc;

use guardian_core::enforce::{Os, ProcessInfo};
use guardian_core::trusted::TrustedRoots;
use guardian_proto::v1::SystemInfo;

pub mod browser;
pub mod documents;
#[cfg(feature = "testing")]
pub mod fake;
pub mod ipc;
#[cfg(target_os = "linux")]
mod linux;
pub mod power;
mod unsupported;
#[cfg(windows)]
mod windows;
#[cfg(windows)]
pub use windows::trusted_roots_from;

/// Windows helpers for the setup: elevation and the parent console.
#[cfg(windows)]
pub mod windows_util {
    pub use crate::windows::{attach_parent_console, is_elevated};
}

/// A platform operation failed.
#[derive(Debug, thiserror::Error)]
pub enum PlatformError {
    /// Not available on this OS.
    #[error("not supported on this operating system")]
    Unsupported,
    /// The process (or session) does not exist.
    #[error("not found")]
    NotFound,
    /// Missing privileges.
    #[error("access denied")]
    AccessDenied,
    /// The PID now belongs to a different process; or (from an event source)
    /// events were lost and a full scan is needed.
    #[error("process changed")]
    Changed,
    /// I/O error.
    #[error("{0}")]
    Io(#[from] std::io::Error),
    /// Other OS error.
    #[error("{0}")]
    Os(String),
}

/// A new process was started.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ProcessStart {
    /// Its PID; details come from [`Platform::process_info`].
    pub pid: u32,
}

/// The interactive session of the user at the computer.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct UserSession {
    /// OS session id (logind session / WTS session).
    pub id: String,
    /// User name.
    pub user: String,
    /// Unix uid (Linux).
    pub uid: Option<u32>,
    /// Environment for processes started in it.
    pub env: Vec<(String, String)>,
}

/// A stream of process starts. An error means the source died (or, for
/// [`PlatformError::Changed`], that events were lost and a full scan is needed).
#[async_trait::async_trait]
pub trait ProcessEventSource: Send {
    /// The next process start.
    async fn next(&mut self) -> Result<ProcessStart, PlatformError>;
}

/// Everything the agent needs from the operating system.
pub trait Platform: Send + Sync + 'static {
    /// Which OS rules apply.
    fn os(&self) -> Os;
    /// All running processes.
    fn list_processes(&self) -> Result<Vec<ProcessInfo>, PlatformError>;
    /// One process.
    fn process_info(&self, pid: u32) -> Result<ProcessInfo, PlatformError>;
    /// Kills `p` only if its PID still has the same name, executable and start
    /// marker (otherwise [`PlatformError::Changed`]).
    fn kill(&self, p: &ProcessInfo) -> Result<(), PlatformError>;
    /// Starts the process-start notification source.
    fn process_events(&self) -> Result<Box<dyn ProcessEventSource>, PlatformError>;
    /// Where protected names are trusted.
    fn trusted_roots(&self) -> TrustedRoots;
    /// Hostname, OS, agent version, LAN addresses.
    fn system_info(&self, agent_version: &str) -> SystemInfo;
    /// The account that runs `pid` (Linux: the owner of `/proc/<pid>`; Windows:
    /// the user of the process's session). `None` when unknown or a system
    /// account without a user session.
    fn process_user(&self, _pid: u32) -> Option<String> {
        None
    }
    /// The active local graphical session, if a user is logged in.
    fn active_session(&self) -> Result<Option<UserSession>, PlatformError>;
    /// Starts `exe args` as the session's user; returns its PID.
    fn spawn_in_session(
        &self,
        s: &UserSession,
        exe: &Path,
        args: &[String],
    ) -> Result<u32, PlatformError>;
    /// The Documents folder of the session's user (it may not exist yet).
    fn documents_dir(&self, _s: &UserSession) -> Result<std::path::PathBuf, PlatformError> {
        Err(PlatformError::Unsupported)
    }
    /// Runs `f` with the file access rights of the session's user where the
    /// system can do that for one thread (Windows); elsewhere `f` runs as the
    /// agent and must check the owner of what it opens ([`documents::open`]).
    fn as_user(&self, _s: &UserSession, f: &mut dyn FnMut()) -> Result<(), PlatformError> {
        f();
        Ok(())
    }
    /// Powers the computer off after `countdown_seconds` (0 = now): schedules
    /// it with the system's `shutdown` and returns.
    fn power_off(&self, _countdown_seconds: u32) -> Result<(), PlatformError> {
        Err(PlatformError::Unsupported)
    }
}

/// The platform of the running OS.
pub fn current() -> Arc<dyn Platform> {
    #[cfg(target_os = "linux")]
    {
        Arc::new(linux::Linux)
    }
    #[cfg(windows)]
    {
        Arc::new(windows::Windows)
    }
    #[cfg(not(any(target_os = "linux", windows)))]
    {
        Arc::new(unsupported::Unsupported)
    }
}

/// LAN addresses: no loopback, no link-local.
pub(crate) fn lan_addresses() -> Vec<String> {
    let Ok(ifs) = if_addrs::get_if_addrs() else {
        return Vec::new();
    };
    ifs.into_iter()
        .map(|i| i.ip())
        .filter(|ip| !ip.is_loopback())
        .filter(|ip| match ip {
            std::net::IpAddr::V4(v4) => !v4.is_link_local(),
            std::net::IpAddr::V6(v6) => (v6.segments()[0] & 0xffc0) != 0xfe80,
        })
        .map(|ip| ip.to_string())
        .collect()
}

/// This machine's hostname.
pub(crate) fn hostname() -> String {
    gethostname::gethostname().to_string_lossy().into_owned()
}

/// `icacls <dir>` arguments that leave a folder to SYSTEM, Administrators and
/// `extra_sids` (full control, inherited by everything inside), with no other
/// access. Only the folder is changed: its files and subfolders inherit, so a
/// second run on a folder that already has files (a key, a certificate) keeps
/// them readable. (`/T` would apply folder-only inheritance flags to files.)
pub fn protected_acl_args(extra_sids: &[&str]) -> Vec<String> {
    let mut args = vec![
        "/inheritance:r".to_string(),
        "/grant:r".to_string(),
        "*S-1-5-18:(OI)(CI)F".to_string(),
        "/grant:r".to_string(),
        "*S-1-5-32-544:(OI)(CI)F".to_string(),
    ];
    for sid in extra_sids {
        args.push("/grant:r".to_string());
        args.push(format!("*{sid}:(OI)(CI)F"));
    }
    args.push("/C".to_string());
    args.push("/Q".to_string());
    args
}
