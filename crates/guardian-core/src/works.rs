//! "Collect works": the rclone remote the agents upload the students' Documents
//! to, checked the same way by the server (when an admin sets it) and the agent
//! (before it runs rclone).

/// Longest remote config, in bytes.
pub const MAX_CONFIG: usize = 16 * 1024;
/// Longest value of one key (an OAuth token is about 500 characters).
pub const MAX_VALUE: usize = 8192;
/// Longest folder path on the remote.
pub const MAX_PATH: usize = 200;
/// The name rclone knows the remote by (`RCLONE_CONFIG_<NAME>_<KEY>`).
pub const REMOTE_NAME: &str = "GUARDIANWORKS";
/// `ttl_seconds` of a `collect_works` command: a computer still uploading when
/// the command expires is marked `expired`, so give it an hour.
pub const COLLECT_TTL_SECONDS: u32 = 3600;

/// Over the school network: the biggest file collected, in bytes.
pub const LOCAL_MAX_FILE: u64 = 200 * 1024 * 1024;
/// Over the school network: the most files of one computer.
pub const LOCAL_MAX_FILES: usize = 5000;
/// Over the school network: the most bytes copied from one computer at once.
pub const LOCAL_MAX_TOTAL: u64 = 2 * 1024 * 1024 * 1024;
/// How deep folders are followed.
pub const LOCAL_MAX_DEPTH: usize = 16;
/// The longest relative path, in bytes.
pub const LOCAL_MAX_PATH: usize = 1000;

/// Names Windows keeps for devices, with any extension.
fn reserved(name: &str) -> bool {
    let stem = name.split('.').next().unwrap_or_default().trim_end();
    let s = stem.to_ascii_uppercase();
    matches!(s.as_str(), "CON" | "PRN" | "AUX" | "NUL")
        || (s.chars().count() == 4
            && (s.starts_with("COM") || s.starts_with("LPT"))
            && s.ends_with(|c: char| c.is_ascii_digit()))
}

/// The folders and the name under which a file a computer calls `path` is
/// saved, safe on every system; `None` when it could leave the folder. The
/// path comes from a student's computer: nothing in it is trusted.
pub fn local_path(path: &str) -> Option<Vec<String>> {
    if path.len() > LOCAL_MAX_PATH {
        return None;
    }
    let parts: Vec<&str> = path.split('/').collect();
    if parts.len() > LOCAL_MAX_DEPTH + 1
        || parts.iter().any(|p| matches!(p.trim(), "" | "." | ".."))
    {
        return None;
    }
    Some(
        parts
            .into_iter()
            .map(|p| {
                let n = folder_name(p);
                if reserved(&n) { format!("_{n}") } else { n }
            })
            .collect(),
    )
}

/// Files nobody hands in: hidden ones, Office's lock files and what Windows
/// puts in every folder.
pub fn is_clutter(name: &str) -> bool {
    name.starts_with('.')
        || name.starts_with("~$")
        || ["desktop.ini", "thumbs.db"]
            .iter()
            .any(|n| name.eq_ignore_ascii_case(n))
}

/// Why a remote config or path was refused.
#[derive(Debug, Clone, PartialEq, Eq, thiserror::Error)]
pub enum WorksError {
    /// Larger than [`MAX_CONFIG`].
    #[error("the remote config is longer than 16 KiB")]
    TooLong,
    /// A line is not `key = value`.
    #[error("line {0} is not \"key = value\"")]
    BadLine(usize),
    /// A key with other characters than `a-z`, `0-9`, `_`.
    #[error("line {0}: a key has only letters, digits and _")]
    BadKey(usize),
    /// A value too long or with control characters.
    #[error("line {0}: the value is too long or has control characters")]
    BadValue(usize),
    /// The same key twice.
    #[error("line {0}: {1} is set twice")]
    Duplicate(usize, String),
    /// No `type = …`.
    #[error("the remote config has no \"type = …\" line (drive, dropbox, webdav, …)")]
    NoType,
    /// A path with `..`, `\`, control characters or too long.
    #[error("the folder must be a plain path like Lucrari/2026 (no .., no \\)")]
    BadPath,
}

/// The `key = value` pairs of an rclone remote, in order. Empty lines,
/// comments (`#`, `;`) and a `[name]` header (as `rclone config show` prints
/// it) are skipped; keys are lowercased.
pub fn parse_remote(text: &str) -> Result<Vec<(String, String)>, WorksError> {
    if text.len() > MAX_CONFIG {
        return Err(WorksError::TooLong);
    }
    let mut out: Vec<(String, String)> = Vec::new();
    for (i, raw) in text.lines().enumerate() {
        let n = i + 1;
        let line = raw.trim();
        if line.is_empty()
            || line.starts_with('#')
            || line.starts_with(';')
            || (line.starts_with('[') && line.ends_with(']'))
        {
            continue;
        }
        let (k, v) = line.split_once('=').ok_or(WorksError::BadLine(n))?;
        let key = k.trim().to_ascii_lowercase();
        let value = v.trim().to_string();
        let key_ok = !key.is_empty()
            && key.len() <= 64
            && key
                .bytes()
                .all(|b| b.is_ascii_lowercase() || b.is_ascii_digit() || b == b'_');
        if !key_ok {
            return Err(WorksError::BadKey(n));
        }
        if value.chars().count() > MAX_VALUE || value.chars().any(char::is_control) {
            return Err(WorksError::BadValue(n));
        }
        if out.iter().any(|(k, _)| *k == key) {
            return Err(WorksError::Duplicate(n, key));
        }
        out.push((key, value));
    }
    let has_type = out.iter().any(|(k, v)| {
        k == "type" && !v.is_empty() && v.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
    });
    if !has_type {
        return Err(WorksError::NoType);
    }
    Ok(out)
}

/// The remote as stored and sent: one `key = value` per line.
pub fn normalize(text: &str) -> Result<String, WorksError> {
    Ok(parse_remote(text)?
        .into_iter()
        .map(|(k, v)| format!("{k} = {v}\n"))
        .collect())
}

/// The remote's `type`, if the config parses.
pub fn remote_type(text: &str) -> Option<String> {
    parse_remote(text)
        .ok()?
        .into_iter()
        .find(|(k, _)| k == "type")
        .map(|(_, v)| v)
}

/// A folder on the remote: trimmed, no leading/trailing `/`, no empty, `.` or
/// `..` parts, no `\` or control characters. Empty = the remote's root.
pub fn check_path(path: &str) -> Result<String, WorksError> {
    let p = path.trim().trim_matches('/');
    if p.chars().count() > MAX_PATH || p.contains('\\') || p.chars().any(char::is_control) {
        return Err(WorksError::BadPath);
    }
    if p.is_empty() {
        return Ok(String::new());
    }
    let parts: Vec<&str> = p.split('/').map(str::trim).collect();
    if parts
        .iter()
        .any(|s| s.is_empty() || *s == "." || *s == "..")
    {
        return Err(WorksError::BadPath);
    }
    Ok(parts.join("/"))
}

/// A computer name as one folder: characters that are not allowed in file
/// names (on Windows, Drive and Dropbox) become `_`; never empty.
pub fn folder_name(name: &str) -> String {
    let s: String = name
        .trim()
        .chars()
        .map(|c| {
            if c.is_control() || matches!(c, '/' | '\\' | ':' | '*' | '?' | '"' | '<' | '>' | '|') {
                '_'
            } else {
                c
            }
        })
        .collect();
    let s = s.trim_matches(|c| c == '.' || c == ' ').to_string();
    if s.is_empty() {
        "computer".to_string()
    } else {
        s
    }
}

/// `<path>/<computer name>` (just the name when the path is empty).
pub fn computer_folder(path: &str, computer_name: &str) -> String {
    let name = folder_name(computer_name);
    if path.is_empty() {
        name
    } else {
        format!("{path}/{name}")
    }
}

/// The environment that defines the remote for rclone without a config file:
/// `RCLONE_CONFIG_GUARDIANWORKS_TYPE=drive`, ….
pub fn rclone_env(pairs: &[(String, String)]) -> Vec<(String, String)> {
    pairs
        .iter()
        .map(|(k, v)| {
            (
                format!("RCLONE_CONFIG_{REMOTE_NAME}_{}", k.to_ascii_uppercase()),
                v.clone(),
            )
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rclone_config_show_output_is_accepted() {
        let text =
            "[gdrive]\ntype = drive\nscope = drive\ntoken = {\"access_token\":\"a=b\"}\n# note\n";
        let pairs = parse_remote(text).unwrap();
        assert_eq!(pairs[0], ("type".into(), "drive".into()));
        assert_eq!(pairs[2].1, "{\"access_token\":\"a=b\"}");
        assert_eq!(
            normalize(text).unwrap(),
            "type = drive\nscope = drive\ntoken = {\"access_token\":\"a=b\"}\n"
        );
        assert_eq!(remote_type(text).as_deref(), Some("drive"));
        assert_eq!(rclone_env(&pairs)[2].0, "RCLONE_CONFIG_GUARDIANWORKS_TOKEN");
    }

    #[test]
    fn local_paths_stay_in_the_folder() {
        let ok = |p: &str| local_path(p).map(|v| v.join("/"));
        assert_eq!(ok("a/b c.txt").as_deref(), Some("a/b c.txt"));
        assert_eq!(ok("Temă/lecție.odt").as_deref(), Some("Temă/lecție.odt"));
        for bad in [
            "",
            "/etc/passwd",
            "../x",
            "a/../b",
            "a//b",
            "a/",
            ".",
            "a/ .. /b",
        ] {
            assert_eq!(ok(bad), None, "{bad:?}");
        }
        assert_eq!(ok(r"..\..\x.exe").as_deref(), Some("_.._x.exe"));
        assert_eq!(ok("C:/x").as_deref(), Some("C_/x"));
        assert_eq!(ok("a.txt:evil").as_deref(), Some("a.txt_evil"));
        assert_eq!(ok("nul.txt").as_deref(), Some("_nul.txt"));
        assert_eq!(ok("COM1").as_deref(), Some("_COM1"));
        assert_eq!(ok("come.txt").as_deref(), Some("come.txt"));
        assert_eq!(ok("x. ").as_deref(), Some("x"));
        assert_eq!(ok(&"a/".repeat(40)), None);
        assert_eq!(ok(&"a".repeat(1001)), None);
    }

    #[test]
    fn clutter_is_left_out() {
        for n in [".cache", "~$tema.docx", "Desktop.ini", "Thumbs.db"] {
            assert!(is_clutter(n), "{n}");
        }
        assert!(!is_clutter("tema.docx"));
    }

    #[test]
    fn bad_configs_are_refused() {
        assert_eq!(parse_remote("scope = drive"), Err(WorksError::NoType));
        assert_eq!(parse_remote("type drive"), Err(WorksError::BadLine(1)));
        assert_eq!(
            parse_remote("type = drive\nbad key = 1"),
            Err(WorksError::BadKey(2))
        );
        assert!(matches!(
            parse_remote("type = drive\nTYPE = x"),
            Err(WorksError::Duplicate(2, _))
        ));
        assert_eq!(
            parse_remote("type = drive\nx = a\u{7}b"),
            Err(WorksError::BadValue(2))
        );
        assert_eq!(
            parse_remote(&"x".repeat(MAX_CONFIG + 1)),
            Err(WorksError::TooLong)
        );
    }

    #[test]
    fn paths_and_folders() {
        assert_eq!(check_path(" /Lucrari/2026/ ").unwrap(), "Lucrari/2026");
        assert_eq!(check_path("").unwrap(), "");
        assert_eq!(check_path("a/../b"), Err(WorksError::BadPath));
        assert_eq!(check_path("a//b"), Err(WorksError::BadPath));
        assert_eq!(check_path("a\\b"), Err(WorksError::BadPath));
        assert_eq!(folder_name("PC/01: sala?"), "PC_01_ sala_");
        assert_eq!(folder_name(" .. "), "computer");
        assert_eq!(computer_folder("Lucrari", "pc-03"), "Lucrari/pc-03");
        assert_eq!(computer_folder("", "pc-03"), "pc-03");
    }
}
