//! A small HTTP(S) GET for public downloads (GitHub releases): system and
//! Mozilla roots, follows up to five redirects, stops at a size limit.

use std::sync::Arc;
use std::time::Duration;

use bytes::Bytes;
use http_body_util::{BodyExt, Empty};
use hyper::{Request, StatusCode, Uri, header};
use hyper_util::rt::TokioIo;
use rustls::{ClientConfig, RootCertStore};
use rustls_pki_types::ServerName;
use tokio::io::{AsyncRead, AsyncWrite};

/// The `User-Agent` sent (GitHub's API refuses requests without one).
pub const USER_AGENT: &str = concat!("guardian/", env!("CARGO_PKG_VERSION"));
const MAX_REDIRECTS: usize = 5;

/// Why a download failed.
#[derive(Debug, thiserror::Error)]
pub enum FetchError {
    /// Not an `https://` (or, when allowed, `http://`) address.
    #[error("bad address {0:?}")]
    BadUrl(String),
    /// Connecting or TLS failed.
    #[error("cannot connect to {host}: {msg}")]
    Connect {
        /// Host.
        host: String,
        /// Why.
        msg: String,
    },
    /// The HTTP exchange failed.
    #[error("http: {0}")]
    Http(String),
    /// A status other than 200.
    #[error("{url}: HTTP {status}")]
    Status {
        /// Address.
        url: String,
        /// Status.
        status: u16,
    },
    /// Larger than allowed.
    #[error("the download is larger than {0} bytes")]
    TooLarge(u64),
    /// Too many redirects.
    #[error("too many redirects")]
    Redirects,
    /// Took too long.
    #[error("timed out")]
    Timeout,
}

/// Downloads with a TLS config; `allow_http` (tests only) also accepts `http://`.
#[derive(Clone)]
pub struct Fetcher {
    tls: Arc<ClientConfig>,
    allow_http: bool,
    timeout: Duration,
}

impl std::fmt::Debug for Fetcher {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("Fetcher")
            .field("allow_http", &self.allow_http)
            .finish_non_exhaustive()
    }
}

/// The system's roots plus Mozilla's (a fresh Windows 8.1 may lack the root a
/// site uses until Windows Update fetches it).
pub fn public_tls() -> Result<Arc<ClientConfig>, crate::ClientError> {
    let mut roots = RootCertStore::empty();
    roots.extend(webpki_roots::TLS_SERVER_ROOTS.iter().cloned());
    for c in rustls_native_certs::load_native_certs().certs {
        let _ = roots.add(c);
    }
    let mut cfg = ClientConfig::builder_with_provider(crate::provider())
        .with_safe_default_protocol_versions()
        .map_err(|e| crate::ClientError::Tls(e.to_string()))?
        .with_root_certificates(roots)
        .with_no_client_auth();
    cfg.alpn_protocols = vec![b"http/1.1".to_vec()];
    Ok(Arc::new(cfg))
}

impl Fetcher {
    /// HTTPS only, with [`public_tls`]; each request may take `timeout`.
    pub fn public(timeout: Duration) -> Result<Fetcher, crate::ClientError> {
        Ok(Fetcher {
            tls: public_tls()?,
            allow_http: false,
            timeout,
        })
    }

    /// Plain `http://` as well (tests with a local server).
    pub fn allowing_http(mut self) -> Fetcher {
        self.allow_http = true;
        self
    }

    /// GETs `url` (following redirects) and returns the body, at most `max` bytes.
    pub async fn get(&self, url: &str, accept: &str, max: u64) -> Result<Vec<u8>, FetchError> {
        tokio::time::timeout(self.timeout, self.get_inner(url, accept, max))
            .await
            .map_err(|_| FetchError::Timeout)?
    }

    async fn get_inner(&self, url: &str, accept: &str, max: u64) -> Result<Vec<u8>, FetchError> {
        let mut url = url.to_string();
        for _ in 0..=MAX_REDIRECTS {
            let uri: Uri = url.parse().map_err(|_| FetchError::BadUrl(url.clone()))?;
            let tls = match uri.scheme_str() {
                Some("https") => true,
                Some("http") if self.allow_http => false,
                _ => return Err(FetchError::BadUrl(url)),
            };
            let host = uri
                .host()
                .ok_or_else(|| FetchError::BadUrl(url.clone()))?
                .to_string();
            let port = uri.port_u16().unwrap_or(if tls { 443 } else { 80 });
            let path = uri
                .path_and_query()
                .map(|p| p.as_str())
                .unwrap_or("/")
                .to_string();
            let connect = |msg: String| FetchError::Connect {
                host: host.clone(),
                msg,
            };
            let tcp = tokio::net::TcpStream::connect((host.as_str(), port))
                .await
                .map_err(|e| connect(e.to_string()))?;
            let (status, location, body) = if tls {
                let name =
                    ServerName::try_from(host.clone()).map_err(|e| connect(e.to_string()))?;
                let s = tokio_rustls::TlsConnector::from(self.tls.clone())
                    .connect(name, tcp)
                    .await
                    .map_err(|e| connect(e.to_string()))?;
                exchange(s, &host, port, tls, &path, accept, max).await?
            } else {
                exchange(tcp, &host, port, tls, &path, accept, max).await?
            };
            if status.is_redirection() {
                let Some(next) = location else {
                    return Err(FetchError::Http(format!("{status} without a Location")));
                };
                url = if next.starts_with('/') {
                    format!(
                        "{}://{host}:{port}{next}",
                        if tls { "https" } else { "http" }
                    )
                } else {
                    next
                };
                continue;
            }
            if status != StatusCode::OK {
                return Err(FetchError::Status {
                    url,
                    status: status.as_u16(),
                });
            }
            return Ok(body);
        }
        Err(FetchError::Redirects)
    }
}

async fn exchange<S: AsyncRead + AsyncWrite + Unpin + Send + 'static>(
    io: S,
    host: &str,
    port: u16,
    tls: bool,
    path: &str,
    accept: &str,
    max: u64,
) -> Result<(StatusCode, Option<String>, Vec<u8>), FetchError> {
    let http = |e: &dyn std::fmt::Display| FetchError::Http(e.to_string());
    let (mut sender, conn) = hyper::client::conn::http1::handshake(TokioIo::new(io))
        .await
        .map_err(|e| http(&e))?;
    let conn = tokio::spawn(conn);
    let default_port = if tls { 443 } else { 80 };
    let host_header = if port == default_port {
        host.to_string()
    } else {
        format!("{host}:{port}")
    };
    let req = Request::get(path)
        .header(header::HOST, host_header)
        .header(header::USER_AGENT, USER_AGENT)
        .header(header::ACCEPT, accept)
        .body(Empty::<Bytes>::new())
        .map_err(|e| http(&e))?;
    let resp = sender.send_request(req).await.map_err(|e| http(&e))?;
    let status = resp.status();
    let location = resp
        .headers()
        .get(header::LOCATION)
        .and_then(|v| v.to_str().ok())
        .map(str::to_string);
    let mut body = Vec::new();
    if status == StatusCode::OK {
        if let Some(len) = resp.headers().get(header::CONTENT_LENGTH)
            && let Some(n) = len.to_str().ok().and_then(|s| s.parse::<u64>().ok())
            && n > max
        {
            conn.abort();
            return Err(FetchError::TooLarge(max));
        }
        let mut b = resp.into_body();
        while let Some(frame) = b.frame().await {
            let frame = frame.map_err(|e| http(&e))?;
            if let Some(d) = frame.data_ref() {
                if body.len() as u64 + d.len() as u64 > max {
                    conn.abort();
                    return Err(FetchError::TooLarge(max));
                }
                body.extend_from_slice(d);
            }
        }
    }
    conn.abort();
    Ok((status, location, body))
}
