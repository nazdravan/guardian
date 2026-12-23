//! Updates on the server side: which signed releases GitHub offers
//! (checked every 6 h and on request) and pushing the version an admin chose
//! to the agents. The agents download and verify the files themselves
//! (`guardian_core::update`).

use std::time::Duration;

use guardian_core::update::{SERVER_SIGNATURE_ASSET, SIGNATURE_ASSET, Version};

/// GitHub's list of releases (newest first).
pub const RELEASES_URL: &str =
    "https://api.github.com/repos/nazdravan/guardian/releases?per_page=30";

/// The last answer from GitHub.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct UpdateCheck {
    /// The newest release with signed agent files ("" = none known).
    pub latest: String,
    /// The newest release with signed server files ("" = none known).
    pub latest_server: String,
    /// When GitHub was asked (0 = never).
    pub checked_at: i64,
    /// Why the last check failed ("" = it did not).
    pub error: String,
}

/// The newest non-draft, non-prerelease release whose tag is a version and
/// that carries `asset` (a signature), from GitHub's JSON list.
pub fn newest_signed(json: &[u8], asset: &str) -> Result<Option<Version>, String> {
    let v: serde_json::Value =
        serde_json::from_slice(json).map_err(|e| format!("GitHub answered something else: {e}"))?;
    let list = v
        .as_array()
        .ok_or_else(|| "GitHub answered something else: not a list".to_string())?;
    let mut best: Option<Version> = None;
    for r in list {
        let flag = |k: &str| {
            r.get(k)
                .and_then(serde_json::Value::as_bool)
                .unwrap_or(false)
        };
        if flag("draft") || flag("prerelease") {
            continue;
        }
        let Some(Ok(ver)) = r
            .get("tag_name")
            .and_then(|t| t.as_str())
            .map(Version::parse)
        else {
            continue;
        };
        let signed = r.get("assets").and_then(|a| a.as_array()).is_some_and(|a| {
            a.iter()
                .any(|x| x.get("name").and_then(|n| n.as_str()) == Some(asset))
        });
        if signed && best.is_none_or(|b| ver > b) {
            best = Some(ver);
        }
    }
    Ok(best)
}

/// Asks `url` (GitHub's releases list) for the newest signed release for the
/// agents and for the server.
pub async fn fetch_latest(url: &str) -> Result<(Option<Version>, Option<Version>), String> {
    let mut f = guardian_client::https::Fetcher::public(Duration::from_secs(30))
        .map_err(|e| e.to_string())?;
    if url.starts_with("http://") {
        f = f.allowing_http();
    }
    let body = f
        .get(url, "application/vnd.github+json", 4 << 20)
        .await
        .map_err(|e| format!("cannot reach GitHub: {e}"))?;
    Ok((
        newest_signed(&body, SIGNATURE_ASSET)?,
        newest_signed(&body, SERVER_SIGNATURE_ASSET)?,
    ))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn picks_the_newest_signed_release() {
        let json = br#"[
          {"tag_name":"3.1.0","draft":false,"prerelease":true,"assets":[{"name":"agent-update.txt.sig"}]},
          {"tag_name":"3.0.2","draft":true,"prerelease":false,"assets":[{"name":"agent-update.txt.sig"}]},
          {"tag_name":"3.0.1","draft":false,"prerelease":false,"assets":[{"name":"agent-update.txt"},{"name":"agent-update.txt.sig"}]},
          {"tag_name":"3.0.10","draft":false,"prerelease":false,"assets":[{"name":"guardian-3.0.10.zip"}]},
          {"tag_name":"first_release","assets":[{"name":"agent-update.txt.sig"}]},
          {"tag_name":"2.3.1","assets":[{"name":"guardian-2.3.1.zip"}]}
        ]"#;
        assert_eq!(
            newest_signed(json, SIGNATURE_ASSET),
            Ok(Some(Version(3, 0, 1)))
        );
        assert_eq!(newest_signed(json, SERVER_SIGNATURE_ASSET), Ok(None));
        assert_eq!(newest_signed(b"[]", SIGNATURE_ASSET), Ok(None));
        assert!(newest_signed(b"{\"message\":\"rate limit\"}", SIGNATURE_ASSET).is_err());
    }
}
