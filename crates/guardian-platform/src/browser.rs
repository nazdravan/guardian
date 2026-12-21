//! Opening a web address in the user's default browser: the system command for
//! each OS, built here as plain data so it can be tested anywhere. The worker
//! runs it inside the user's session.

use std::path::{Path, PathBuf};

use guardian_core::enforce::Os;

/// Where Linux distributions keep `xdg-open` (first one that exists is used).
pub const LINUX_XDG_OPEN: &[&str] = &[
    "/usr/bin/xdg-open",
    "/usr/local/bin/xdg-open",
    "/bin/xdg-open",
];

/// The program and arguments that open `url` with the default browser.
///
/// - Windows: `<SystemRoot>\System32\rundll32.exe url.dll,FileProtocolHandler <url>`
///   (the shell's own handler for links; works from Windows 7 on).
/// - Linux: `xdg-open <url>` (the desktop's default, e.g. `tdeio` on Q4OS).
///
/// `url` must have passed [`guardian_core::site::check_url`]: one argument with
/// no spaces or quotes.
pub fn open_url_command(
    os: Os,
    url: &str,
    system_root: &Path,
    xdg_open: &Path,
) -> (PathBuf, Vec<String>) {
    match os {
        Os::Windows => (
            system_root.join("System32").join("rundll32.exe"),
            vec!["url.dll,FileProtocolHandler".into(), url.into()],
        ),
        Os::Linux => (xdg_open.to_path_buf(), vec![url.into()]),
    }
}

/// This machine's command for `url`, or why there is none.
pub fn open_url_here(url: &str) -> Result<(PathBuf, Vec<String>), String> {
    if cfg!(windows) {
        let root = std::env::var_os("SystemRoot").unwrap_or_else(|| r"C:\Windows".into());
        Ok(open_url_command(
            Os::Windows,
            url,
            Path::new(&root),
            Path::new(""),
        ))
    } else {
        let xdg = LINUX_XDG_OPEN
            .iter()
            .map(Path::new)
            .find(|p| p.is_file())
            .ok_or_else(|| "xdg-open is not installed".to_string())?;
        Ok(open_url_command(Os::Linux, url, Path::new("/"), xdg))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn commands_per_os() {
        let (exe, args) = open_url_command(
            Os::Windows,
            "https://x.org/?a=1&b=2",
            Path::new(r"C:\Windows"),
            Path::new(""),
        );
        assert!(exe.to_string_lossy().ends_with("rundll32.exe"));
        assert!(exe.to_string_lossy().starts_with(r"C:\Windows"));
        assert_eq!(
            args,
            ["url.dll,FileProtocolHandler", "https://x.org/?a=1&b=2"]
        );
        let (exe, args) = open_url_command(
            Os::Linux,
            "https://x.org",
            Path::new("/"),
            Path::new("/usr/bin/xdg-open"),
        );
        assert_eq!(exe, Path::new("/usr/bin/xdg-open"));
        assert_eq!(args, ["https://x.org"]);
    }
}
