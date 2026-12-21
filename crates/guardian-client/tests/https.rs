#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use std::time::Duration;

use guardian_client::https::{FetchError, Fetcher};

/// Needs the internet: `cargo test -p guardian-client --test https -- --ignored`.
#[tokio::test]
#[ignore]
async fn github_release_download_follows_the_redirect() {
    let f = Fetcher::public(Duration::from_secs(30)).unwrap();
    let api = f
        .get(
            "https://api.github.com/repos/nazdravan/guardian/releases/latest",
            "application/vnd.github+json",
            1 << 20,
        )
        .await
        .unwrap();
    let text = String::from_utf8(api).unwrap();
    assert!(text.contains("\"tag_name\""), "{text}");
    // A release asset: 302 to the CDN, then 200.
    let body = f
        .get(
            "https://github.com/nazdravan/guardian/releases/download/2.3.1/guardian-2.3.1.zip",
            "application/octet-stream",
            200 << 20,
        )
        .await
        .unwrap();
    assert_eq!(&body[..2], b"PK");
    let small = f
        .get(
            "https://github.com/nazdravan/guardian/releases/download/2.3.1/guardian-2.3.1.zip",
            "application/octet-stream",
            1000,
        )
        .await;
    assert!(
        matches!(small, Err(FetchError::TooLarge(1000))),
        "{small:?}"
    );
}

#[tokio::test]
async fn plain_http_is_refused_unless_allowed() {
    let f = Fetcher::public(Duration::from_secs(5)).unwrap();
    let r = f.get("http://127.0.0.1:9/x", "*/*", 10).await;
    assert!(matches!(r, Err(FetchError::BadUrl(_))), "{r:?}");
}
