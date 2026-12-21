//! The Documents folder of the signed-in user (what "Collect works" uploads).

use std::path::{Path, PathBuf};

/// `XDG_DOCUMENTS_DIR` from a `user-dirs.dirs` file (`"$HOME/Documente"` or an
/// absolute path). `None` when missing, relative, or the home itself (that
/// would upload the whole account).
pub fn from_user_dirs(content: &str, home: &Path) -> Option<PathBuf> {
    let line = content
        .lines()
        .map(str::trim)
        .find_map(|l| l.strip_prefix("XDG_DOCUMENTS_DIR="))?;
    let v = line.trim().trim_matches('"');
    let p = if let Some(rest) = v.strip_prefix("$HOME") {
        home.join(rest.trim_start_matches('/'))
    } else if v.starts_with('/') {
        PathBuf::from(v)
    } else {
        return None;
    };
    let p = PathBuf::from(p.to_string_lossy().trim_end_matches('/'));
    (p != home && !p.as_os_str().is_empty()).then_some(p)
}

/// Linux: the user's `user-dirs.dirs` (`~/.config`, or `~/.configtde` as Q4OS
/// sets `XDG_CONFIG_HOME`), else `~/Documents`.
pub fn linux_documents(home: &Path) -> PathBuf {
    for cfg in [".config", ".configtde"] {
        if let Ok(c) = std::fs::read_to_string(home.join(cfg).join("user-dirs.dirs"))
            && let Some(p) = from_user_dirs(&c, home)
        {
            return p;
        }
    }
    home.join("Documents")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn user_dirs_are_read() {
        let home = Path::new("/home/elev");
        let c =
            "# comment\nXDG_DESKTOP_DIR=\"$HOME/Desktop\"\nXDG_DOCUMENTS_DIR=\"$HOME/Documente\"\n";
        assert_eq!(from_user_dirs(c, home), Some(home.join("Documente")));
        assert_eq!(
            from_user_dirs("XDG_DOCUMENTS_DIR=\"/srv/d/\"", home),
            Some(PathBuf::from("/srv/d"))
        );
        assert_eq!(from_user_dirs("XDG_DOCUMENTS_DIR=\"$HOME/\"", home), None);
        assert_eq!(from_user_dirs("XDG_DOCUMENTS_DIR=\"docs\"", home), None);
        assert_eq!(from_user_dirs("", home), None);
    }
}
