//! Guardian 3.0 server: gRPC for consoles and the CLI, WebSocket for agents,
//! SQLite for state — all on one port.

#![forbid(unsafe_code)]

use std::net::SocketAddr;
use std::sync::{Arc, Mutex};

use tokio::net::TcpListener;
use tokio::sync::watch;
use tokio::task::JoinHandle;

pub mod auth;
pub mod batch;
pub mod config;
pub mod db;
pub mod grpc;
pub mod hub;
pub mod net;
pub mod retention;
pub mod self_update;
pub mod state;
#[cfg(feature = "testing")]
pub mod testing;
pub mod tls;
pub mod updates;
pub mod ws;

pub use config::{ServerConfig, TlsMode};
pub use state::AppState;

/// Why the server could not start.
#[derive(Debug, thiserror::Error)]
pub enum StartError {
    /// Filesystem problem (data dir, certificate files).
    #[error("{0}")]
    Io(#[from] std::io::Error),
    /// Database problem.
    #[error(transparent)]
    Db(#[from] db::DbError),
    /// TLS setup problem.
    #[error("tls: {0}")]
    Tls(String),
    /// The database could not be saved or restored around an update.
    #[error("update: {0}")]
    Update(String),
}

/// A running server.
#[derive(Debug)]
pub struct ServerHandle {
    addr: SocketAddr,
    state: Arc<AppState>,
    cert_sha256: Option<String>,
    shutdown: watch::Sender<bool>,
    tasks: Vec<JoinHandle<()>>,
}

impl ServerHandle {
    /// The address actually bound (useful with port 0).
    pub fn local_addr(&self) -> SocketAddr {
        self.addr
    }

    /// The bootstrap code, while no user exists.
    pub fn bootstrap_code(&self) -> Option<String> {
        self.state.bootstrap_code()
    }

    /// SHA-256 hex of the served certificate; `None` in plaintext mode.
    pub fn cert_sha256(&self) -> Option<String> {
        self.cert_sha256.clone()
    }

    /// The shared state (for embedding and tests).
    pub fn state(&self) -> &Arc<AppState> {
        &self.state
    }

    /// Stops accepting, lets connections finish briefly, flushes batched writes and
    /// closes the database.
    pub async fn shutdown(self) {
        let _ = self.shutdown.send(true);
        self.state.hub.disconnect_all();
        for t in self.tasks {
            let _ = t.await;
        }
        self.state.batcher.flush().await;
        self.state.db.close().await;
    }
}

/// Runs `f` every `every` until shutdown.
async fn periodic<F, Fut>(mut shutdown: watch::Receiver<bool>, every: std::time::Duration, f: F)
where
    F: Fn() -> Fut,
    Fut: std::future::Future<Output = ()>,
{
    let mut tick = tokio::time::interval(every);
    tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);
    loop {
        tokio::select! {
            _ = tick.tick() => f().await,
            _ = shutdown.changed() => return,
        }
    }
}

/// Opens the database, seeds it on first start, and starts listening.
pub async fn start(config: ServerConfig) -> Result<ServerHandle, StartError> {
    std::fs::create_dir_all(&config.data_dir)?;
    let tls = tls::load(&config.tls, &config.data_dir)?;
    if tls.is_none() {
        tracing::warn!("TLS is off: tokens and agent traffic travel in clear text");
    }
    if let Some(dir) = &config.update_state_dir {
        self_update::before_open(&config.data_dir, dir, self_update::SERVER_VERSION)
            .map_err(StartError::Update)?;
    }
    let db = db::Db::open(&config.data_dir.join("guardian.db")).await?;
    db::profiles::seed_defaults(&db).await?;
    let users = {
        let mut conn = db.write.acquire().await.map_err(db::DbError::from)?;
        db::users::count(&mut conn).await?
    };
    let bootstrap = (users == 0).then(guardian_core::codes::generate_code);
    let batcher = batch::Batcher::spawn(db.clone());
    let state = Arc::new(AppState {
        db,
        batcher,
        limiter: auth::RateLimiter::new(config.auth_rate_per_minute),
        bootstrap: Mutex::new(bootstrap),
        config: config.clone(),
        hub: hub::Hub::new(),
        updates: Mutex::new(updates::UpdateCheck::default()),
    });
    let listener = TcpListener::bind(config.listen).await?;
    let addr = listener.local_addr()?;
    let (tx, rx) = watch::channel(false);
    let router = axum::Router::new()
        .route("/agent/ws", axum::routing::get(ws::handler))
        .with_state(state.clone())
        .merge(grpc::router(state.clone()));
    let rx_ret = rx.clone();
    let rx_ret_update = rx.clone();
    let (acceptor, cert_sha256) = match tls {
        Some((cfg, pin)) => (Some(tokio_rustls::TlsAcceptor::from(cfg)), Some(pin)),
        None => (None, None),
    };
    let serve = tokio::spawn(net::serve(listener, router, acceptor, rx.clone()));
    let expiry = tokio::spawn(periodic(rx, config.expiry_interval, {
        let state = state.clone();
        move || {
            let state = state.clone();
            async move { state.expire_commands().await }
        }
    }));
    let retention = tokio::spawn({
        let state = state.clone();
        let mut shutdown = rx_ret;
        let every = config.retention_interval;
        async move {
            let first = tokio::time::Instant::now() + std::time::Duration::from_secs(60).min(every);
            let mut tick = tokio::time::interval_at(first, every);
            loop {
                tokio::select! {
                    _ = tick.tick() => match retention::run_once(&state.db, db::now_unix()).await {
                        Ok(r) => tracing::info!("retention: {r:?}"),
                        Err(e) => tracing::error!("retention failed: {e}"),
                    },
                    _ = shutdown.changed() => return,
                }
            }
        }
    });
    let update_check = tokio::spawn({
        let state = state.clone();
        let mut shutdown = rx_ret_update;
        let every = config.update_check_interval;
        async move {
            if state.config.update_check_url.is_none() {
                return;
            }
            let first = tokio::time::Instant::now() + std::time::Duration::from_secs(60).min(every);
            let mut tick = tokio::time::interval_at(first, every);
            loop {
                tokio::select! {
                    _ = tick.tick() => { state.check_updates().await; }
                    _ = shutdown.changed() => return,
                }
            }
        }
    });
    if config.update_state_dir.is_some()
        && let Err(e) = self_update::write_ready(&config.data_dir, self_update::SERVER_VERSION)
    {
        tracing::error!("cannot tell the update helper that the server runs: {e}");
    }
    Ok(ServerHandle {
        addr,
        state,
        cert_sha256,
        shutdown: tx,
        tasks: vec![serve, expiry, retention, update_check],
    })
}
