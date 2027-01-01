//! Windows: Toolhelp and process handles, ETW, WTS sessions.

use std::path::{Path, PathBuf};

use guardian_core::enforce::{Os, ProcessInfo};
use guardian_core::trusted::TrustedRoots;
use guardian_proto::v1::SystemInfo;

use crate::{Platform, PlatformError, ProcessEventSource, UserSession};

mod events;
mod ffi_console;
mod ffi_pipe;
mod ffi_procs;
mod ffi_session;
mod ffi_token;
mod procs;
mod session;

pub use ffi_console::attach_parent_console;
pub(crate) use ffi_pipe::{client_pid as pipe_client_pid, create_server as create_pipe_server};
pub use ffi_token::is_elevated;

/// The Windows platform.
#[derive(Debug, Default, Clone, Copy)]
pub struct Windows;

fn env_dir(var: &str, default: &str) -> PathBuf {
    std::env::var_os(var)
        .filter(|v| !v.is_empty())
        .map_or_else(|| PathBuf::from(default), PathBuf::from)
}

/// Trusted locations, from `%SystemRoot%`, `%ProgramFiles%` and `%ProgramData%`.
pub fn trusted_roots_from(
    system_root: &Path,
    program_files: &Path,
    program_data: &Path,
) -> TrustedRoots {
    let sr = |p: &str| system_root.join(p);
    let pf = |p: &str| program_files.join(p);
    TrustedRoots {
        recursive: vec![
            sr("System32"),
            sr("SysWOW64"),
            sr("SystemApps"),
            sr("ImmersiveControlPanel"),
            pf("WindowsApps"),
            pf("PowerShell"),
            pf("Windows Defender"),
            program_data.join(r"Microsoft\Windows Defender\Platform"),
            pf("Guardian"),
        ],
        direct_files: vec![system_root.to_path_buf()],
        // Places where ordinary users can create files.
        excluded: vec![
            sr(r"System32\spool"),
            sr(r"System32\Tasks"),
            sr(r"System32\com\dmp"),
            sr(r"System32\Microsoft\Crypto"),
            sr(r"System32\Tasks_Migrated"),
            sr(r"System32\FxsTmp"),
            sr(r"SysWOW64\Tasks"),
            sr(r"SysWOW64\Tasks_Migrated"),
            sr(r"SysWOW64\com\dmp"),
            sr(r"SysWOW64\FxsTmp"),
            sr("Temp"),
            sr("Tracing"),
        ],
    }
}

impl Platform for Windows {
    fn os(&self) -> Os {
        Os::Windows
    }

    fn list_processes(&self) -> Result<Vec<ProcessInfo>, PlatformError> {
        procs::list()
    }

    fn process_info(&self, pid: u32) -> Result<ProcessInfo, PlatformError> {
        procs::info(pid)
    }

    fn kill(&self, p: &ProcessInfo) -> Result<(), PlatformError> {
        procs::kill_checked(p)
    }

    fn process_events(&self) -> Result<Box<dyn ProcessEventSource>, PlatformError> {
        Ok(Box::new(events::EtwEvents::start()?))
    }

    fn trusted_roots(&self) -> TrustedRoots {
        trusted_roots_from(
            &env_dir("SystemRoot", r"C:\Windows"),
            &env_dir("ProgramFiles", r"C:\Program Files"),
            &env_dir("ProgramData", r"C:\ProgramData"),
        )
    }

    fn system_info(&self, agent_version: &str) -> SystemInfo {
        SystemInfo {
            hostname: crate::hostname(),
            os: "windows".into(),
            agent_version: agent_version.into(),
            lan_addresses: crate::lan_addresses(),
        }
    }

    fn process_user(&self, pid: u32) -> Option<String> {
        ffi_session::process_session(pid).and_then(ffi_session::session_user)
    }

    fn active_session(&self) -> Result<Option<UserSession>, PlatformError> {
        session::active()
    }

    fn spawn_in_session(
        &self,
        s: &UserSession,
        exe: &Path,
        args: &[String],
    ) -> Result<u32, PlatformError> {
        session::spawn(s, exe, args)
    }

    fn documents_dir(&self, s: &UserSession) -> Result<PathBuf, PlatformError> {
        ffi_session::documents(session::id(s)?)
            .map(PathBuf::from)
            .map_err(|e| PlatformError::Os(e.to_string()))
    }

    fn as_user(&self, s: &UserSession, f: &mut dyn FnMut()) -> Result<(), PlatformError> {
        ffi_session::as_session_user(session::id(s)?, f)
            .map_err(|e| PlatformError::Os(e.to_string()))
    }

    fn power_off(&self, countdown_seconds: u32) -> Result<(), PlatformError> {
        let (exe, args) = crate::power::shutdown_command(
            Os::Windows,
            countdown_seconds,
            &env_dir("SystemRoot", r"C:\Windows"),
            Path::new(""),
        );
        crate::power::run(&exe, &args)
    }
}
