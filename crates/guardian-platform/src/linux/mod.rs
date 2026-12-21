//! Linux: `/proc`, signals, the proc connector and `loginctl`.

use std::path::Path;

use guardian_core::enforce::{Os, ProcessInfo};
use guardian_core::trusted::TrustedRoots;
use guardian_proto::v1::SystemInfo;

use crate::{Platform, PlatformError, ProcessEventSource, UserSession};

mod events;
mod procs;
mod session;

/// The Linux platform.
#[derive(Debug, Default, Clone, Copy)]
pub struct Linux;

impl Platform for Linux {
    fn os(&self) -> Os {
        Os::Linux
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
        Ok(Box::new(events::ProcConnector::start()?))
    }

    fn trusted_roots(&self) -> TrustedRoots {
        TrustedRoots {
            recursive: [
                "/usr",
                "/bin",
                "/sbin",
                "/lib",
                "/lib64",
                "/opt/guardian-agent",
            ]
            .iter()
            .map(Into::into)
            .collect(),
            ..TrustedRoots::none()
        }
    }

    fn system_info(&self, agent_version: &str) -> SystemInfo {
        SystemInfo {
            hostname: crate::hostname(),
            os: "linux".into(),
            agent_version: agent_version.into(),
            lan_addresses: crate::lan_addresses(),
        }
    }

    fn process_user(&self, pid: u32) -> Option<String> {
        procs::owner(pid)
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

    fn documents_dir(&self, s: &UserSession) -> Result<std::path::PathBuf, PlatformError> {
        let user = match s.uid {
            Some(uid) => nix::unistd::User::from_uid(nix::unistd::Uid::from_raw(uid)),
            None => nix::unistd::User::from_name(&s.user),
        }
        .map_err(|e| PlatformError::Os(e.to_string()))?
        .ok_or(PlatformError::NotFound)?;
        Ok(crate::documents::linux_documents(&user.dir))
    }

    fn power_off(&self, countdown_seconds: u32) -> Result<(), PlatformError> {
        let found = crate::power::LINUX_SHUTDOWN
            .iter()
            .map(Path::new)
            .find(|p| p.exists())
            .ok_or_else(|| PlatformError::Os("shutdown not found".into()))?;
        let (exe, args) =
            crate::power::shutdown_command(Os::Linux, countdown_seconds, Path::new("/"), found);
        crate::power::run(&exe, &args)
    }
}
