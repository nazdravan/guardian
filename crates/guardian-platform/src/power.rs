//! Powering the computer off: the system command for each OS (built here as
//! plain data so it can be tested anywhere) and running it.

use std::path::{Path, PathBuf};

use guardian_core::enforce::Os;

use crate::PlatformError;

/// Where Linux distributions keep `shutdown` (first one that exists is used).
pub const LINUX_SHUTDOWN: &[&str] = &["/usr/sbin/shutdown", "/sbin/shutdown", "/usr/bin/shutdown"];

/// The program and arguments that power the computer off after
/// `countdown_seconds`.
///
/// - Windows: `<SystemRoot>\System32\shutdown.exe /s /f /t N /d p:0:0`
///   (Windows shows the user its own countdown notice; `/f` closes programs
///   that would block it).
/// - Linux: `shutdown -P now`, or `shutdown -P +M` with the countdown rounded
///   up to whole minutes (`shutdown` counts in minutes and tells logged-in users).
///
/// `linux_shutdown` is the `shutdown` found on this machine.
pub fn shutdown_command(
    os: Os,
    countdown_seconds: u32,
    system_root: &Path,
    linux_shutdown: &Path,
) -> (PathBuf, Vec<String>) {
    match os {
        Os::Windows => (
            system_root.join("System32").join("shutdown.exe"),
            vec![
                "/s".into(),
                "/f".into(),
                "/t".into(),
                countdown_seconds.to_string(),
                "/d".into(),
                "p:0:0".into(),
            ],
        ),
        Os::Linux => {
            let when = match countdown_seconds {
                0 => "now".to_string(),
                s => format!("+{}", s.div_ceil(60)),
            };
            (linux_shutdown.to_path_buf(), vec!["-P".into(), when])
        }
    }
}

/// Runs `exe args` and waits for it (both `shutdown` programs only schedule
/// the shutdown and return).
pub(crate) fn run(exe: &Path, args: &[String]) -> Result<(), PlatformError> {
    let out = std::process::Command::new(exe)
        .args(args)
        .stdin(std::process::Stdio::null())
        .output()?;
    if out.status.success() {
        return Ok(());
    }
    let mut msg = String::from_utf8_lossy(&out.stderr).trim().to_string();
    if msg.is_empty() {
        msg = String::from_utf8_lossy(&out.stdout).trim().to_string();
    }
    Err(PlatformError::Os(format!(
        "{} exited with {}: {msg}",
        exe.display(),
        out.status
    )))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn cmd(os: Os, s: u32) -> (String, Vec<String>) {
        let (exe, args) = shutdown_command(
            os,
            s,
            Path::new(r"C:\Windows"),
            Path::new("/usr/sbin/shutdown"),
        );
        (exe.to_string_lossy().into_owned(), args)
    }

    #[test]
    fn windows_counts_in_seconds() {
        let (exe, args) = cmd(Os::Windows, 60);
        assert!(exe.ends_with("shutdown.exe") && exe.contains("System32"));
        assert_eq!(args, ["/s", "/f", "/t", "60", "/d", "p:0:0"]);
    }

    #[test]
    fn linux_rounds_up_to_minutes() {
        assert_eq!(cmd(Os::Linux, 0).1, ["-P", "now"]);
        assert_eq!(cmd(Os::Linux, 1).1, ["-P", "+1"]);
        assert_eq!(cmd(Os::Linux, 60).1, ["-P", "+1"]);
        assert_eq!(cmd(Os::Linux, 61).1, ["-P", "+2"]);
        assert_eq!(cmd(Os::Linux, 300).0, "/usr/sbin/shutdown");
    }
}
