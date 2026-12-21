//! "Open a link": the web addresses a teacher may open on the computers,
//! checked the same way by the server (when the command is sent), the agent and
//! the worker (before it hands the address to the system).

/// Longest address, in characters.
pub const MAX_URL: usize = 2048;

/// Why an address was refused.
#[derive(Debug, Clone, PartialEq, Eq, thiserror::Error)]
pub enum UrlError {
    /// Nothing was typed.
    #[error("the link is empty")]
    Empty,
    /// Longer than [`MAX_URL`].
    #[error("the link is longer than {MAX_URL} characters")]
    TooLong,
    /// Not `http://` or `https://`.
    #[error("the link must start with http:// or https://")]
    Scheme,
    /// Spaces, quotes, control characters or no host.
    #[error("the link is not a valid web address")]
    Invalid,
}

/// Checks an address to open: `http://` or `https://`, a host, at most
/// [`MAX_URL`] characters, no whitespace, quotes or control characters (so it
/// stays one argument for `xdg-open` / `rundll32`).
pub fn check_url(url: &str) -> Result<(), UrlError> {
    if url.is_empty() {
        return Err(UrlError::Empty);
    }
    if url.chars().count() > MAX_URL {
        return Err(UrlError::TooLong);
    }
    let lower = url.to_ascii_lowercase();
    let rest = if let Some(r) = lower.strip_prefix("https://") {
        r
    } else if let Some(r) = lower.strip_prefix("http://") {
        r
    } else {
        return Err(UrlError::Scheme);
    };
    if url
        .chars()
        .any(|c| c.is_whitespace() || c.is_control() || c == '"' || c == '<' || c == '>')
    {
        return Err(UrlError::Invalid);
    }
    let host = rest.split(['/', '?', '#']).next().unwrap_or_default();
    let host = host.rsplit('@').next().unwrap_or_default();
    if host.is_empty() || host.starts_with(':') {
        return Err(UrlError::Invalid);
    }
    Ok(())
}

/// What a teacher typed, made into an address: trimmed, `https://` added when
/// there is no scheme (`wikipedia.org` → `https://wikipedia.org`), then checked.
pub fn normalize_url(input: &str) -> Result<String, UrlError> {
    let t = input.trim();
    if t.is_empty() {
        return Err(UrlError::Empty);
    }
    let lower = t.to_ascii_lowercase();
    let url = if lower.starts_with("http://") || lower.starts_with("https://") {
        t.to_string()
    } else if lower.contains("://")
        || lower.starts_with("javascript:")
        || lower.starts_with("file:")
    {
        return Err(UrlError::Scheme);
    } else {
        format!("https://{t}")
    };
    check_url(&url)?;
    Ok(url)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn good_links_pass() {
        for u in [
            "https://wikipedia.org",
            "http://192.168.1.5:8080/tema?id=3&x=1#a",
            "HTTPS://Example.COM/Path",
            "https://ro.wikipedia.org/wiki/Ștefan_cel_Mare",
        ] {
            assert_eq!(check_url(u), Ok(()), "{u}");
        }
    }

    #[test]
    fn bad_links_are_refused() {
        assert_eq!(check_url(""), Err(UrlError::Empty));
        assert_eq!(check_url("file:///etc/passwd"), Err(UrlError::Scheme));
        assert_eq!(check_url("javascript:alert(1)"), Err(UrlError::Scheme));
        assert_eq!(check_url("ftp://x.org"), Err(UrlError::Scheme));
        assert_eq!(check_url("https://"), Err(UrlError::Invalid));
        assert_eq!(check_url("https:///path"), Err(UrlError::Invalid));
        assert_eq!(check_url("https://a b.org"), Err(UrlError::Invalid));
        assert_eq!(check_url("https://x.org/\"&calc"), Err(UrlError::Invalid));
        assert_eq!(check_url("https://x.org/\n"), Err(UrlError::Invalid));
        let long = format!("https://x.org/{}", "a".repeat(MAX_URL));
        assert_eq!(check_url(&long), Err(UrlError::TooLong));
    }

    #[test]
    fn typed_links_get_https() {
        assert_eq!(
            normalize_url("  wikipedia.org/wiki/Rust "),
            Ok("https://wikipedia.org/wiki/Rust".into())
        );
        assert_eq!(normalize_url("http://x.org"), Ok("http://x.org".into()));
        assert_eq!(normalize_url("file:///c:/x"), Err(UrlError::Scheme));
        assert_eq!(normalize_url("javascript:alert(1)"), Err(UrlError::Scheme));
        assert_eq!(normalize_url("   "), Err(UrlError::Empty));
    }
}
