//! The agent's local `whitelist.txt`: programs allowed on one computer in
//! whitelist mode, on top of the profile's list. Read and written by the agent
//! (edits from the console) and by `guardian-setup`.

use std::collections::BTreeSet;

use crate::policy::{AppName, AppNameError};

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

#[cfg(test)]
mod tests {
    use super::*;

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
