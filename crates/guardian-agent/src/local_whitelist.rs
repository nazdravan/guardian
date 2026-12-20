//! The local whitelist (`whitelist.txt`) and the server: the agent reports the
//! names after every connect and whenever the file changes (also edits made
//! with `guardian-setup` or by hand), and writes the names a console sends
//! (`SetLocalWhitelist`), keeping the file's leading comments.

use std::path::{Path, PathBuf};
use std::sync::Mutex;

use guardian_core::whitelist::{Whitelist, parse_names};

use crate::store::{atomic_write, load_whitelist};

/// The header of a file the console creates.
pub const CONSOLE_HEADER: &str =
    "# Programs allowed in exam (whitelist) mode on this computer, edited from Guardian Console.";

/// What was last sent to the server.
#[derive(Debug)]
pub struct WhitelistSync {
    path: PathBuf,
    last_sent: Mutex<Option<Vec<String>>>,
}

impl WhitelistSync {
    /// For the file at `path`.
    pub fn new(path: &Path) -> WhitelistSync {
        WhitelistSync {
            path: path.to_path_buf(),
            last_sent: Mutex::new(None),
        }
    }

    fn with<R>(&self, f: impl FnOnce(&mut Option<Vec<String>>) -> R) -> R {
        let mut g = match self.last_sent.lock() {
            Ok(g) => g,
            Err(p) => p.into_inner(),
        };
        f(&mut g)
    }

    /// The names in the file now, sorted (a missing file = none).
    pub fn current(&self) -> Vec<String> {
        load_whitelist(&self.path)
            .iter()
            .map(|a| a.as_str().to_string())
            .collect()
    }

    /// A new connection: the next [`WhitelistSync::changed`] reports the list.
    pub fn reset(&self) {
        self.with(|l| *l = None);
    }

    /// The names, if they differ from what was last sent; they count as sent.
    pub fn changed(&self) -> Option<Vec<String>> {
        let now = self.current();
        self.with(|l| {
            if l.as_ref() == Some(&now) {
                None
            } else {
                *l = Some(now.clone());
                Some(now)
            }
        })
    }

    /// Writes `apps` as the file's names (comments at the top kept). Returns
    /// the names now in the file, or why it could not be written.
    pub fn apply(&self, apps: &[String]) -> Result<Vec<String>, String> {
        let names = parse_names(apps)?;
        let mut w = match std::fs::read_to_string(&self.path) {
            Ok(text) => Whitelist::parse(&text).0,
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                Whitelist::with_header(vec![CONSOLE_HEADER.to_string()])
            }
            Err(e) => return Err(format!("cannot read {}: {e}", self.path.display())),
        };
        w.set_names(names);
        atomic_write(&self.path, w.render().as_bytes(), false)
            .map_err(|e| format!("cannot write {}: {e}", self.path.display()))?;
        let now = self.current();
        self.with(|l| *l = Some(now.clone()));
        Ok(now)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn apply_keeps_the_header_and_changed_reports_once() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("whitelist.txt");
        let s = WhitelistSync::new(&path);
        assert_eq!(s.changed(), Some(vec![]));
        assert_eq!(s.changed(), None);

        let got = s.apply(&["Word.exe".into(), "calc.exe".into()]).unwrap();
        assert_eq!(got, ["calc.exe", "word.exe"]);
        let text = std::fs::read_to_string(&path).unwrap();
        assert!(text.starts_with(CONSOLE_HEADER), "{text}");
        // Applied names count as sent.
        assert_eq!(s.changed(), None);

        std::fs::write(&path, "# mine\nnotepad.exe\n").unwrap();
        assert_eq!(s.changed(), Some(vec!["notepad.exe".to_string()]));
        s.apply(&["paint.exe".into()]).unwrap();
        assert_eq!(
            std::fs::read_to_string(&path).unwrap(),
            "# mine\npaint.exe\n"
        );

        s.reset();
        assert_eq!(s.changed(), Some(vec!["paint.exe".to_string()]));
        assert!(s.apply(&["a/b".into()]).is_err());
    }
}
