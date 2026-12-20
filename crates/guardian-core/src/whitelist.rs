//! The agent's local `whitelist.txt`: programs allowed on one computer in
//! whitelist mode, on top of the profile's list. Read and written by the agent
//! (edits from the console) and by `guardian-setup`.

use std::collections::BTreeSet;

use crate::enforce::{Os, ProcessInfo};
use crate::policy::{AppName, AppNameError};
use crate::protected::is_protected;
use crate::trusted::TrustedRoots;

/// Most names a whitelist may hold.
pub const MAX_NAMES: usize = 2000;

/// The file: names (one per line) and the comment
/// lines at the top, which are kept.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Whitelist {
    names: BTreeSet<AppName>,
    header: Vec<String>,
}

impl Whitelist {
    /// An empty list with these comment lines at the top.
    pub fn with_header(header: Vec<String>) -> Whitelist {
        Whitelist {
            names: BTreeSet::new(),
            header,
        }
    }

    /// Replaces every name, keeping the header.
    pub fn set_names(&mut self, names: BTreeSet<AppName>) {
        self.names = names;
    }

    /// The names.
    pub fn app_names(&self) -> &BTreeSet<AppName> {
        &self.names
    }

    /// Reads the text the agent reads (BOM, CRLF, `#` comments); bad lines
    /// become warnings.
    pub fn parse(text: &str) -> (Whitelist, Vec<String>) {
        let text = text.strip_prefix('\u{feff}').unwrap_or(text);
        let mut w = Whitelist::default();
        let mut warnings = Vec::new();
        let mut in_header = true;
        for raw in text.lines() {
            let line = raw.trim();
            if line.is_empty() {
                continue;
            }
            if line.starts_with('#') {
                if in_header {
                    w.header.push(line.to_string());
                }
                continue;
            }
            in_header = false;
            match AppName::parse(line) {
                Ok(a) => {
                    w.names.insert(a);
                }
                Err(e) => warnings.push(format!("skipping {line:?}: {e}")),
            }
        }
        (w, warnings)
    }

    /// Adds a program name; `Ok(false)` if it was there.
    pub fn add(&mut self, name: &str) -> Result<bool, AppNameError> {
        Ok(self.names.insert(AppName::parse(name)?))
    }

    /// Removes a program name; `false` if it was not there.
    pub fn remove(&mut self, name: &str) -> bool {
        match AppName::parse(name) {
            Ok(a) => self.names.remove(&a),
            Err(_) => false,
        }
    }

    /// The names, sorted.
    pub fn names(&self) -> Vec<String> {
        self.names.iter().map(|a| a.as_str().to_string()).collect()
    }

    /// The file's text: the header comments, then one name per line.
    pub fn render(&self) -> String {
        let mut out = String::new();
        for h in &self.header {
            out.push_str(h);
            out.push('\n');
        }
        for n in &self.names {
            out.push_str(n.as_str());
            out.push('\n');
        }
        out
    }
}

/// Parses names sent over the network: trimmed, sorted, duplicates dropped;
/// the first bad name or too many names is an error.
pub fn parse_names<S: AsRef<str>>(names: &[S]) -> Result<BTreeSet<AppName>, String> {
    if names.len() > MAX_NAMES {
        return Err(format!("at most {MAX_NAMES} programs"));
    }
    let mut out = BTreeSet::new();
    for n in names {
        let n = n.as_ref().trim();
        if n.is_empty() {
            continue;
        }
        out.insert(AppName::parse(n).map_err(|e| format!("{n:?}: {e}"))?);
    }
    Ok(out)
}

/// `true` if `path` is in a user's own folders (`C:\Users\…` on Windows;
/// `/home`, `/root`, `/tmp`, `/var/tmp`, `/run/user`, `/dev/shm` on Linux):
/// programs a user started from there are not system programs.
fn in_user_folder(os: Os, path: &std::path::Path) -> bool {
    let s = path.to_string_lossy();
    match os {
        Os::Windows => {
            let s = s.replace('/', "\\").to_lowercase();
            s.get(1..)
                .is_some_and(|rest| rest.starts_with(":\\users\\"))
        }
        Os::Linux => [
            "/home/",
            "/root/",
            "/tmp/",
            "/var/tmp/",
            "/run/user/",
            "/dev/shm/",
        ]
        .iter()
        .any(|d| s.starts_with(d)),
    }
}

/// The whitelist made from what runs now (design §8.3), written when a
/// computer has none yet: every process except those started from a user's
/// folders and those the agent protects anyway.
pub fn generate(
    os: Os,
    procs: &[ProcessInfo],
    roots: &TrustedRoots,
    header: Vec<String>,
) -> Whitelist {
    let mut w = Whitelist::with_header(header);
    for p in procs {
        if p.exe_path.as_ref().is_some_and(|e| in_user_folder(os, e)) {
            continue;
        }
        let name = p.name.trim().to_lowercase();
        let stem = name.strip_suffix(".exe");
        let protected = (is_protected(os, &name) || stem.is_some_and(|s| is_protected(os, s)))
            && p.exe_path.as_ref().is_some_and(|e| roots.contains(os, e));
        if protected {
            continue;
        }
        let _ = w.add(&p.name);
    }
    w
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    fn p(name: &str, exe: &str) -> ProcessInfo {
        ProcessInfo {
            pid: 1,
            name: name.into(),
            exe_path: Some(PathBuf::from(exe)),
            start_marker: 0,
        }
    }

    #[test]
    fn generate_on_linux_skips_home_and_protected() {
        let roots = TrustedRoots {
            recursive: vec![PathBuf::from("/usr")],
            ..TrustedRoots::default()
        };
        let procs = vec![
            p("gsd-power", "/usr/libexec/gsd-power"),
            p("NetworkManager", "/usr/sbin/NetworkManager"),
            p("bash", "/usr/bin/bash"),
            p("game", "/home/pupil/game/game"),
            p("x", "/tmp/x"),
            p("chronyd", "/usr/sbin/chronyd"),
        ];
        let w = generate(Os::Linux, &procs, &roots, vec!["# h".into()]);
        assert_eq!(w.names(), vec!["chronyd", "gsd-power"]);
        assert_eq!(w.render(), "# h\nchronyd\ngsd-power\n");
    }

    #[test]
    fn set_names_keeps_the_header() {
        let (mut w, _) = Whitelist::parse("# top\nzeta.exe\n# later\nalpha.exe\n");
        w.set_names(parse_names(&["b.exe", " a.exe ", "", "a.exe"]).unwrap());
        assert_eq!(w.render(), "# top\na.exe\nb.exe\n");
    }

    #[test]
    fn bad_or_too_many_names_are_refused() {
        assert!(parse_names(&["ok.exe", "a/b"]).is_err());
        let many: Vec<String> = (0..=MAX_NAMES).map(|i| format!("p{i}")).collect();
        assert!(parse_names(&many).is_err());
    }
}
