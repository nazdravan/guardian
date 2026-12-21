//! "Collect works": `rclone copy <Documents> <remote>:<folder>` with the remote
//! the server sent (kept in memory, given to rclone through its environment),
//! so only new or changed files are uploaded.

use std::path::{Path, PathBuf};
use std::time::Duration;

use guardian_core::works;
use guardian_proto::v1::{ResultStatus, WorksStorage};
use tokio::io::{AsyncBufReadExt, BufReader};

/// The longest a collection may run.
pub const MAX_RUN: Duration = Duration::from_secs(50 * 60);
/// Files bigger than this are skipped (films, games, ISO images would fill a
/// free 15 GB Google account).
pub const MAX_FILE_SIZE: &str = "30M";

/// rclone's flags after `copy <src> <dest>`; `remote_type` is the remote's
/// `type`. Google Drive takes only about 2 new files a second per account and
/// a whole room uploads to one account at once, so on Drive each computer also
/// keeps to 2 requests a second and rclone retries a refused request longer.
pub fn copy_flags(remote_type: &str) -> Vec<&'static str> {
    let mut flags = vec![
        "--use-json-log",
        "--log-level",
        "INFO",
        "--stats",
        "0",
        "--max-size",
        MAX_FILE_SIZE,
        "--retries",
        "2",
        "--low-level-retries",
        "10",
    ];
    if remote_type == "drive" {
        flags.extend(["--tpslimit", "2"]);
    }
    flags
}

/// Where rclone is looked for: next to the agent, then (Linux) the usual bins.
pub fn find_rclone(exe_dir: Option<&Path>) -> Option<PathBuf> {
    let name = if cfg!(windows) {
        "rclone.exe"
    } else {
        "rclone"
    };
    let mut candidates: Vec<PathBuf> = exe_dir.map(|d| d.join(name)).into_iter().collect();
    if !cfg!(windows) {
        for d in ["/usr/bin", "/usr/local/bin", "/snap/bin"] {
            candidates.push(Path::new(d).join(name));
        }
    }
    candidates.into_iter().find(|p| p.is_file())
}

/// What rclone's JSON log said.
#[derive(Debug, Default, Clone, PartialEq, Eq)]
pub struct LogSummary {
    /// Files copied.
    pub copied: u64,
    /// The last error message.
    pub last_error: Option<String>,
}

impl LogSummary {
    /// Takes one stderr line of `rclone --use-json-log`.
    pub fn line(&mut self, line: &str) {
        let Ok(v) = serde_json::from_str::<serde_json::Value>(line) else {
            if !line.trim().is_empty() {
                self.last_error = Some(cut(line.trim()));
            }
            return;
        };
        let msg = v.get("msg").and_then(|m| m.as_str()).unwrap_or_default();
        let level = v.get("level").and_then(|m| m.as_str()).unwrap_or_default();
        if msg.starts_with("Copied") {
            self.copied += 1;
        }
        if level == "error" || level == "critical" || level == "fatal" {
            let object = v.get("object").and_then(|m| m.as_str()).unwrap_or_default();
            let m = if object.is_empty() {
                msg.trim().to_string()
            } else {
                format!("{object}: {}", msg.trim())
            };
            self.last_error = Some(cut(&m));
        }
    }
}

fn cut(s: &str) -> String {
    s.chars().take(300).collect()
}

/// The result of a successful run in words.
pub fn summary_text(copied: u64) -> String {
    match copied {
        0 => "nothing new to upload".to_string(),
        1 => "1 file uploaded".to_string(),
        n => format!("{n} files uploaded"),
    }
}

/// Uploads `docs` to the storage; `data_dir` holds rclone's throwaway config
/// file (rclone may write a refreshed token there; it is deleted afterwards).
pub async fn collect(
    storage: &WorksStorage,
    docs: &Path,
    rclone: &Path,
    data_dir: &Path,
) -> (ResultStatus, String) {
    let pairs = match works::parse_remote(&storage.config) {
        Ok(p) => p,
        Err(e) => return (ResultStatus::ResultFailed, format!("works storage: {e}")),
    };
    if !docs.is_dir() {
        return (
            ResultStatus::ResultOk,
            format!("nothing to upload: no folder {}", docs.display()),
        );
    }
    let remote_type = pairs
        .iter()
        .find(|(k, _)| k == "type")
        .map(|(_, v)| v.clone())
        .unwrap_or_default();
    let conf = data_dir.join("rclone-works.conf");
    let dest = format!(
        "{}:{}",
        works::REMOTE_NAME.to_ascii_lowercase(),
        storage.folder
    );
    let mut cmd = tokio::process::Command::new(rclone);
    cmd.arg("copy")
        .arg(docs)
        .arg(&dest)
        .arg("--config")
        .arg(&conf)
        .args(copy_flags(&remote_type))
        .envs(works::rclone_env(&pairs))
        .stdin(std::process::Stdio::null())
        .stdout(std::process::Stdio::null())
        .stderr(std::process::Stdio::piped())
        .kill_on_drop(true);
    #[cfg(windows)]
    cmd.creation_flags(0x0800_0000); // CREATE_NO_WINDOW
    let mut child = match cmd.spawn() {
        Ok(c) => c,
        Err(e) => {
            return (
                ResultStatus::ResultFailed,
                format!("cannot start {}: {e}", rclone.display()),
            );
        }
    };
    let mut log = LogSummary::default();
    let run = async {
        if let Some(err) = child.stderr.take() {
            let mut lines = BufReader::new(err).lines();
            while let Ok(Some(l)) = lines.next_line().await {
                log.line(&l);
            }
        }
        child.wait().await
    };
    let status = tokio::time::timeout(MAX_RUN, run).await;
    let _ = std::fs::remove_file(&conf);
    match status {
        Err(_) => (
            ResultStatus::ResultFailed,
            format!(
                "stopped after {} min ({} files uploaded)",
                MAX_RUN.as_secs() / 60,
                log.copied
            ),
        ),
        Ok(Err(e)) => (ResultStatus::ResultFailed, format!("rclone: {e}")),
        Ok(Ok(s)) if s.success() => (ResultStatus::ResultOk, summary_text(log.copied)),
        Ok(Ok(s)) => (
            ResultStatus::ResultFailed,
            format!(
                "{} ({} files uploaded, rclone {s})",
                log.last_error.unwrap_or_else(|| "upload failed".into()),
                log.copied
            ),
        ),
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn copy_flags_skip_big_files_and_pace_drive() {
        let local = super::copy_flags("local");
        assert!(local.windows(2).any(|w| w == ["--max-size", "30M"]));
        assert!(local.windows(2).any(|w| w == ["--low-level-retries", "10"]));
        assert!(!local.contains(&"--tpslimit"));
        let drive = super::copy_flags("drive");
        assert!(drive.windows(2).any(|w| w == ["--tpslimit", "2"]));
    }

    use super::*;

    #[test]
    fn json_log_is_summarised() {
        let mut s = LogSummary::default();
        s.line(r#"{"level":"info","msg":"Copied (new)","object":"a.odt"}"#);
        s.line(r#"{"level":"info","msg":"Copied (replaced existing)","object":"b.py"}"#);
        s.line(r#"{"level":"info","msg":"There was nothing to transfer"}"#);
        s.line(r#"{"level":"error","msg":"failed to open source object: permission denied","object":"c.txt"}"#);
        assert_eq!(s.copied, 2);
        assert_eq!(
            s.last_error.as_deref(),
            Some("c.txt: failed to open source object: permission denied")
        );
        assert_eq!(summary_text(0), "nothing new to upload");
        assert_eq!(summary_text(1), "1 file uploaded");
        assert_eq!(summary_text(7), "7 files uploaded");
    }
}
