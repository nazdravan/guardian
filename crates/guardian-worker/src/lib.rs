//! Guardian worker: runs in the logged-in user's session and talks to the agent
//! over local IPC: says hello, answers pings and opens the links the agent
//! sends in the user's default browser (`site.open`); stage 4 adds the other
//! visible features (messages, screen lock).

#![forbid(unsafe_code)]

use std::sync::Arc;
use std::time::{Duration, Instant};

use guardian_platform::ipc::{self, IpcEndpoint, IpcStream, read_frame, write_frame};
use guardian_proto::v1::{
    AgentToWorker, OpenUrlResult, Pong, WorkerFrame, WorkerHello, agent_to_worker, worker_frame,
};
use tokio::sync::mpsc;

/// The worker's version, sent in the hello.
pub const WORKER_VERSION: &str = env!("CARGO_PKG_VERSION");

/// Why the worker stopped.
#[derive(Debug, thiserror::Error)]
pub enum WorkerError {
    /// The agent could not be reached within the connect timeout.
    #[error("cannot reach the agent at {endpoint}: {source}")]
    Connect {
        /// Where it tried.
        endpoint: String,
        /// The last error.
        source: std::io::Error,
    },
    /// The connection broke in an unexpected way.
    #[error("connection to the agent failed: {0}")]
    Io(#[from] std::io::Error),
}

async fn connect(ep: &IpcEndpoint, timeout: Duration) -> Result<IpcStream, WorkerError> {
    let end = Instant::now() + timeout;
    loop {
        match ipc::connect(ep).await {
            Ok(s) => return Ok(s),
            Err(e) if Instant::now() >= end => {
                return Err(WorkerError::Connect {
                    endpoint: ep.to_arg(),
                    source: e,
                });
            }
            Err(e) => {
                tracing::debug!("agent not reachable yet: {e}");
                tokio::time::sleep(Duration::from_millis(250)).await;
            }
        }
    }
}

fn env_or_empty(names: &[&str]) -> String {
    names
        .iter()
        .find_map(|n| std::env::var(n).ok().filter(|v| !v.is_empty()))
        .unwrap_or_default()
}

/// Opens a web address in the user's browser; `Err` = why it failed. Runs on a
/// blocking thread.
pub type Opener = Arc<dyn Fn(&str) -> Result<(), String> + Send + Sync>;

/// How long the system opener waits for `xdg-open`/`rundll32` to finish; one
/// still running then (a browser started in the foreground) counts as opened.
const OPEN_WAIT: Duration = Duration::from_secs(5);

/// Opens `url` with the system's default browser
/// ([`guardian_platform::browser::open_url_here`]).
pub fn system_opener() -> Opener {
    Arc::new(|url: &str| {
        let (exe, args) = guardian_platform::browser::open_url_here(url)?;
        let mut child = std::process::Command::new(&exe)
            .args(&args)
            .stdin(std::process::Stdio::null())
            .stdout(std::process::Stdio::null())
            .stderr(std::process::Stdio::null())
            .spawn()
            .map_err(|e| format!("cannot start {}: {e}", exe.display()))?;
        let end = Instant::now() + OPEN_WAIT;
        loop {
            match child.try_wait() {
                Ok(Some(st)) if st.success() => return Ok(()),
                Ok(Some(st)) => return Err(format!("{} exited with {st}", exe.display())),
                Ok(None) if Instant::now() >= end => {
                    // Still running: reap it whenever it ends.
                    std::thread::spawn(move || child.wait());
                    return Ok(());
                }
                Ok(None) => std::thread::sleep(Duration::from_millis(100)),
                Err(e) => return Err(format!("{}: {e}", exe.display())),
            }
        }
    })
}

/// [`run_with`] and the system's browser.
pub async fn run(endpoint: IpcEndpoint, connect_timeout: Duration) -> Result<(), WorkerError> {
    run_with(endpoint, connect_timeout, system_opener()).await
}

fn closed(e: &std::io::Error) -> bool {
    matches!(
        e.kind(),
        std::io::ErrorKind::UnexpectedEof
            | std::io::ErrorKind::BrokenPipe
            | std::io::ErrorKind::ConnectionReset
    )
}

/// Connects (retrying for `connect_timeout`), sends the hello, answers every
/// ping, opens the links the agent sends with `opener`, and returns `Ok` when
/// the agent closes the connection.
pub async fn run_with(
    endpoint: IpcEndpoint,
    connect_timeout: Duration,
    opener: Opener,
) -> Result<(), WorkerError> {
    let s = connect(&endpoint, connect_timeout).await?;
    let (mut rd, mut wr) = tokio::io::split(s);
    let hello = WorkerFrame {
        msg: Some(worker_frame::Msg::Hello(WorkerHello {
            pid: std::process::id(),
            session_id: env_or_empty(&["GUARDIAN_SESSION"]),
            user: env_or_empty(&["USER", "USERNAME"]),
            worker_version: WORKER_VERSION.to_string(),
        })),
    };
    write_frame(&mut wr, &hello).await?;
    let (in_tx, mut in_rx) = mpsc::channel::<std::io::Result<AgentToWorker>>(8);
    let reader = tokio::spawn(async move {
        loop {
            let r = read_frame::<_, AgentToWorker>(&mut rd).await;
            let end = r.is_err();
            if in_tx.send(r).await.is_err() || end {
                break;
            }
        }
    });
    let (out_tx, mut out_rx) = mpsc::channel::<WorkerFrame>(8);
    let result = loop {
        tokio::select! {
            Some(f) = out_rx.recv() => {
                if let Err(e) = write_frame(&mut wr, &f).await {
                    break Err(e.into());
                }
            }
            m = in_rx.recv() => {
                let m = match m {
                    Some(Ok(m)) => m,
                    Some(Err(e)) if closed(&e) => {
                        tracing::info!("agent closed the connection");
                        break Ok(());
                    }
                    Some(Err(e)) => break Err(e.into()),
                    None => break Ok(()),
                };
                match m.msg {
                    Some(agent_to_worker::Msg::Ping(p)) => {
                        let pong = WorkerFrame {
                            msg: Some(worker_frame::Msg::Pong(Pong { seq: p.seq })),
                        };
                        if let Err(e) = write_frame(&mut wr, &pong).await {
                            break Err(e.into());
                        }
                    }
                    Some(agent_to_worker::Msg::OpenUrl(o)) => {
                        let opener = opener.clone();
                        let out = out_tx.clone();
                        tokio::spawn(async move {
                            let error = open(&opener, o.url).await.err().unwrap_or_default();
                            let f = WorkerFrame {
                                msg: Some(worker_frame::Msg::OpenUrlResult(OpenUrlResult { id: o.id, error })),
                            };
                            let _ = out.send(f).await;
                        });
                    }
                    None => tracing::debug!("empty frame from the agent"),
                }
            }
        }
    };
    reader.abort();
    result
}

/// Checks the address again and opens it.
async fn open(opener: &Opener, url: String) -> Result<(), String> {
    guardian_core::site::check_url(&url).map_err(|e| e.to_string())?;
    tracing::info!("opening {url}");
    let opener = opener.clone();
    let r = tokio::task::spawn_blocking(move || opener(&url))
        .await
        .map_err(|e| format!("opening failed: {e}"))?;
    if let Err(e) = &r {
        tracing::warn!("cannot open the link: {e}");
    }
    r
}
