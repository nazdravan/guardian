//! The Documents folder of the signed-in user (what "Collect works" takes):
//! where it is, what is in it, and opening a file of it. The agent is root or
//! SYSTEM and the folder belongs to a student, so links are never followed and,
//! on Linux, only files the student owns are taken (on Windows the agent reads
//! with the student's own rights, see [`crate::Platform::as_user`]).

use std::fs::File;
use std::io;
use std::path::{Path, PathBuf};
use std::time::UNIX_EPOCH;

use guardian_core::works::{
    LOCAL_MAX_DEPTH, LOCAL_MAX_FILE, LOCAL_MAX_FILES, LOCAL_MAX_PATH, is_clutter,
};

/// One file under Documents.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DocFile {
    /// Folders and name, relative to Documents.
    pub parts: Vec<String>,
    /// Size in bytes.
    pub size: u64,
    /// Last change.
    pub modified_unix: i64,
}

/// What is in Documents.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Listing {
    /// The files, by path.
    pub files: Vec<DocFile>,
    /// Files and folders left out (too big, too many, unreadable).
    pub skipped: u32,
}

#[cfg(unix)]
fn owned(m: &std::fs::Metadata, uid: Option<u32>) -> bool {
    use std::os::unix::fs::MetadataExt;
    uid.is_none_or(|u| m.uid() == u)
}

#[cfg(not(unix))]
fn owned(_m: &std::fs::Metadata, _uid: Option<u32>) -> bool {
    true
}

/// Lists the regular files under `root` that belong to `uid` (`None`: anyone).
/// Links are skipped. A missing folder is empty.
pub fn list(root: &Path, uid: Option<u32>) -> io::Result<Listing> {
    let mut out = Listing::default();
    let top = match std::fs::read_dir(root) {
        Ok(d) => d,
        Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(out),
        Err(e) => return Err(e),
    };
    let mut stack: Vec<(Vec<String>, std::fs::ReadDir)> = vec![(Vec::new(), top)];
    // Folders full of things that do not count must not keep us here forever.
    let mut budget = LOCAL_MAX_FILES * 20;
    while let Some((parts, dir)) = stack.pop() {
        for entry in dir {
            budget = budget.saturating_sub(1);
            if budget == 0 {
                out.skipped += 1;
                stack.clear();
                break;
            }
            let Ok(entry) = entry else {
                out.skipped += 1;
                continue;
            };
            let Ok(name) = entry.file_name().into_string() else {
                out.skipped += 1;
                continue;
            };
            if is_clutter(&name) {
                continue;
            }
            let Ok(m) = entry.metadata() else {
                out.skipped += 1;
                continue;
            };
            let mut parts = parts.clone();
            parts.push(name);
            if m.is_dir() {
                match std::fs::read_dir(entry.path()) {
                    Ok(d) if parts.len() <= LOCAL_MAX_DEPTH => stack.push((parts, d)),
                    _ => out.skipped += 1,
                }
            } else if m.is_file() {
                let long = parts.iter().map(|p| p.len() + 1).sum::<usize>() > LOCAL_MAX_PATH;
                if long
                    || m.len() > LOCAL_MAX_FILE
                    || out.files.len() >= LOCAL_MAX_FILES
                    || !owned(&m, uid)
                {
                    out.skipped += 1;
                    continue;
                }
                out.files.push(DocFile {
                    parts,
                    size: m.len(),
                    modified_unix: m
                        .modified()
                        .ok()
                        .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
                        .and_then(|d| i64::try_from(d.as_secs()).ok())
                        .unwrap_or(0),
                });
            }
        }
    }
    out.files.sort_by(|a, b| a.parts.cmp(&b.parts));
    Ok(out)
}

/// Opens a listed file. Anything may have been swapped since the listing, so
/// every folder is entered without following links and the file is checked
/// again once it is open.
pub fn open(root: &Path, parts: &[String], uid: Option<u32>) -> io::Result<File> {
    let f = open_no_links(root, parts)?;
    let m = f.metadata()?;
    if !m.is_file() || !owned(&m, uid) {
        return Err(io::Error::new(
            io::ErrorKind::PermissionDenied,
            "not a file of this user",
        ));
    }
    Ok(f)
}

#[cfg(target_os = "linux")]
fn open_no_links(root: &Path, parts: &[String]) -> io::Result<File> {
    use nix::fcntl::{OFlag, openat};
    use nix::sys::stat::Mode;
    let (name, dirs) = parts
        .split_last()
        .ok_or_else(|| io::Error::from(io::ErrorKind::InvalidInput))?;
    if parts.iter().any(|p| p.contains('/') || p == "..") {
        return Err(io::ErrorKind::InvalidInput.into());
    }
    let common = OFlag::O_RDONLY | OFlag::O_CLOEXEC | OFlag::O_NOFOLLOW;
    let mut dir: std::os::fd::OwnedFd = File::open(root)?.into();
    for d in dirs {
        dir = openat(&dir, d.as_str(), common | OFlag::O_DIRECTORY, Mode::empty())?;
    }
    // O_NONBLOCK: opening a pipe must not wait for a writer.
    let f = openat(
        &dir,
        name.as_str(),
        common | OFlag::O_NONBLOCK,
        Mode::empty(),
    )?;
    Ok(f.into())
}

#[cfg(not(target_os = "linux"))]
fn open_no_links(root: &Path, parts: &[String]) -> io::Result<File> {
    let mut p = root.to_path_buf();
    for part in parts {
        p.push(part);
        if std::fs::symlink_metadata(&p)?.is_symlink() {
            return Err(io::Error::new(io::ErrorKind::PermissionDenied, "a link"));
        }
    }
    File::open(p)
}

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

    fn names(l: &Listing) -> Vec<String> {
        l.files.iter().map(|f| f.parts.join("/")).collect()
    }

    #[test]
    fn listing_has_the_files_and_no_clutter() {
        let d = tempfile::tempdir().unwrap();
        std::fs::create_dir_all(d.path().join("Info/Tema 1")).unwrap();
        std::fs::create_dir(d.path().join(".git")).unwrap();
        for f in ["b.txt", "Info/Tema 1/a.txt", ".git/x", "~$b.docx"] {
            std::fs::write(d.path().join(f), f).unwrap();
        }
        let big = File::create(d.path().join("big.iso")).unwrap();
        big.set_len(LOCAL_MAX_FILE + 1).unwrap();
        let l = list(d.path(), None).unwrap();
        assert_eq!(names(&l), ["Info/Tema 1/a.txt", "b.txt"]);
        assert_eq!(l.skipped, 1);
        assert_eq!(l.files[1].size, 5);
        assert!(l.files[1].modified_unix > 1_600_000_000);
        assert_eq!(
            list(&d.path().join("missing"), None).unwrap(),
            Listing::default()
        );
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn links_and_foreign_files_are_never_read() {
        use std::os::unix::fs::symlink;
        let d = tempfile::tempdir().unwrap();
        let secret = d.path().join("secret");
        std::fs::create_dir(&secret).unwrap();
        std::fs::write(secret.join("s.txt"), "secret").unwrap();
        let docs = d.path().join("docs");
        std::fs::create_dir_all(docs.join("real")).unwrap();
        std::fs::write(docs.join("real/s.txt"), "mine").unwrap();
        symlink(secret.join("s.txt"), docs.join("file-link")).unwrap();
        symlink(&secret, docs.join("dir-link")).unwrap();
        nix::unistd::mkfifo(&docs.join("pipe"), nix::sys::stat::Mode::S_IRWXU).unwrap();
        assert_eq!(names(&list(&docs, None).unwrap()), ["real/s.txt"]);
        let p = |s: &str| s.split('/').map(str::to_string).collect::<Vec<_>>();
        assert!(open(&docs, &p("real/s.txt"), None).is_ok());
        for bad in [
            "file-link",
            "dir-link/s.txt",
            "pipe",
            "real",
            "../secret/s.txt",
        ] {
            assert!(open(&docs, &p(bad), None).is_err(), "{bad}");
        }
        assert!(open(&docs, &[], None).is_err());
        // The folder is swapped for a link after the listing.
        std::fs::rename(docs.join("real"), docs.join("old")).unwrap();
        symlink(&secret, docs.join("real")).unwrap();
        assert!(open(&docs, &p("real/s.txt"), None).is_err());
        // Someone else's file.
        let me = nix::unistd::getuid().as_raw();
        assert!(open(&docs, &p("old/s.txt"), Some(me)).is_ok());
        assert!(open(&docs, &p("old/s.txt"), Some(me + 1)).is_err());
        assert!(list(&docs, Some(me + 1)).unwrap().files.is_empty());
    }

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
