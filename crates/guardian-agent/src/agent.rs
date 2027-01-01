//! The agent: stored state → engine → server connection, and the rules for what
//! arrives (newer states only, each command answered once).

use std::net::SocketAddr;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;

use guardian_core::keys::{KeyPair, PublicKey};
use guardian_platform::Platform;
use guardian_proto::v1::{
    AgentState, CommandEnvelope, CommandResult, LocalReply, LocalRequest, LocalStore,
    LocalWhitelist, ResultStatus, StoredState, command,
};
use tokio::sync::{mpsc, watch};
use tokio::task::JoinHandle;

use crate::config::{AgentConfig, AgentPaths};
use crate::conn::{self, ConnConfig, ConnEvent, Connection};
use crate::engine::{Engine, EngineConfig, EngineMode, Policy};
use crate::kills::KillLog;
use crate::listener::{Listener, LocalOptions, LocalService};
use crate::local;
use crate::local_whitelist::WhitelistSync;
use crate::store::{self, SeenIds, StoreError};
use crate::worker::{OpenError, WorkerLink, WorkerManager, WorkerOptions};

/// Features this agent supports over the server connection.
pub const CAPABILITIES: &[&str] = &[
    guardian_core::feature::LOCAL_WHITELIST_CAP,
    guardian_core::feature::POWER_SHUTDOWN.name,
    guardian_core::feature::FILES_COLLECT.name,
    guardian_core::feature::SITE_OPEN.name,
];
/// What the local fallback channel reports: it runs no commands yet.
pub const LOCAL_CAPABILITIES: &[&str] = &[guardian_core::feature::LOCAL_WHITELIST_CAP];
/// How often new kill journal entries are sent, `kills.pb` is written and
/// `whitelist.txt` is checked for changes to report.
const KILLS_EVERY: Duration = Duration::from_secs(5);
/// The agent's version, sent to the server.
pub const AGENT_VERSION: &str = env!("CARGO_PKG_VERSION");

/// Why the agent could not start or enroll.
#[derive(Debug, thiserror::Error)]
pub enum AgentError {
    /// No `computer_id` in the config (or no config).
    #[error("this computer is not enrolled; run `guardian-agent enroll` first")]
    NotEnrolled,
    /// `enroll` on an enrolled computer.
    #[error("already enrolled (computer {0}); delete agent.key and the config to re-enroll")]
    AlreadyEnrolled(u64),
    /// Files.
    #[error(transparent)]
    Store(#[from] StoreError),
    /// The server refused or could not be reached.
    #[error(transparent)]
    Conn(#[from] conn::ConnError),
}

/// How to run.
#[derive(Clone)]
pub struct AgentOptions {
    /// Files.
    pub paths: AgentPaths,
    /// OS access.
    pub platform: Arc<dyn Platform>,
    /// Engine intervals.
    pub engine: EngineConfig,
    /// First reconnect delay (1 s in production).
    pub backoff_min: Duration,
    /// The worker in the user session (`None` = no worker).
    pub worker: Option<WorkerOptions>,
    /// Without the server this long, local requests are accepted
    /// ([`guardian_core::local::OFFLINE_AFTER`] in production).
    pub offline_after: Duration,
    /// The local fallback listener (`None` = off).
    pub local: Option<LocalOptions>,
    /// rclone for "Collect works" (`None` = next to the agent, then the usual
    /// bins; see [`crate::works::find_rclone`]).
    pub rclone: Option<std::path::PathBuf>,
    /// Self-update from GitHub (`None` = this agent never updates itself).
    pub update: Option<crate::update::UpdateOptions>,
}

impl std::fmt::Debug for AgentOptions {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("AgentOptions")
            .field("paths", &self.paths)
            .finish_non_exhaustive()
    }
}

/// What the agent is doing.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AgentStatus {
    /// Authenticated connection right now.
    pub online: bool,
    /// Time without an authenticated connection.
    pub offline_for: Option<Duration>,
    /// Version of the applied state.
    pub state_version: u64,
    /// Effective profile id.
    pub profile_id: i64,
    /// Effective profile name.
    pub profile_name: String,
    /// How process starts are seen.
    pub engine_mode: EngineMode,
    /// Processes killed since start.
    pub kills: u64,
    /// The server revoked this computer.
    pub revoked: bool,
    /// A worker is connected from the user session.
    pub worker_connected: bool,
    /// The profile a console set locally while the server was away.
    pub local_override: Option<i64>,
}

/// Registers this computer with `code` and writes the config (key created if needed).
pub async fn enroll(
    paths: &AgentPaths,
    server: &str,
    pin: Option<&str>,
    code: &str,
    platform: &dyn Platform,
) -> Result<u64, AgentError> {
    let previous = AgentConfig::load(&paths.config).ok();
    if let Some(AgentConfig {
        computer_id: Some(id),
        ..
    }) = previous
    {
        return Err(AgentError::AlreadyEnrolled(id));
    }
    std::fs::create_dir_all(&paths.data).map_err(|e| StoreError::io(&paths.data, e))?;
    let key = store::load_or_create_key(&paths.key())?;
    let id = conn::enroll(server, pin, code, &key, platform.system_info(AGENT_VERSION)).await?;
    AgentConfig {
        server: server.to_string(),
        cert_sha256: pin.map(str::to_string),
        computer_id: Some(id),
        local_port: previous.and_then(|c| c.local_port),
    }
    .save(&paths.config)?;
    // State and command ids of an earlier enrollment must not carry over.
    for old in [paths.state(), paths.seen(), paths.local(), paths.kills()] {
        match std::fs::remove_file(&old) {
            Ok(()) => tracing::info!("removed {} from an earlier enrollment", old.display()),
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {}
            Err(e) => return Err(StoreError::io(&old, e).into()),
        }
    }
    tracing::info!("enrolled as computer {id}");
    Ok(id)
}

struct Live {
    stored: StoredState,
    local: LocalStore,
    online: bool,
    revoked: bool,
}

/// A running agent.
pub struct AgentHandle {
    restart: watch::Receiver<bool>,
    live: Arc<Mutex<Live>>,
    engine: Engine,
    conn: Arc<Connection>,
    worker: Option<WorkerManager>,
    stop: watch::Sender<bool>,
    task: JoinHandle<()>,
    local: Arc<LocalCore>,
    listener: Option<Listener>,
    kill_log: Arc<KillLog>,
}

/// What local fallback requests need: shared by the handle and the listener.
struct LocalCore {
    live: Arc<Mutex<Live>>,
    engine: Engine,
    conn: Arc<Connection>,
    paths: AgentPaths,
    computer_id: u64,
    offline_after: Duration,
    platform: Arc<dyn Platform>,
}

impl LocalCore {
    fn ctx<'a>(&self, l: &'a Live, offline_for: Option<Duration>) -> local::Ctx<'a> {
        local::Ctx {
            stored: &l.stored,
            online: l.online,
            offline_for,
            offline_after: self.offline_after,
            revoked: l.revoked,
            computer_id: self.computer_id,
            capabilities: LOCAL_CAPABILITIES,
        }
    }
}

impl LocalService for LocalCore {
    fn request(&self, console_id: i64, req: LocalRequest) -> LocalReply {
        let offline_for = self.conn.offline_for();
        // The switch, its file and the policy push happen under one lock, so
        // a server state applied at the same moment (also under this lock)
        // can never be overtaken by a late local push.
        with(&self.live, |l| {
            let mut store = std::mem::take(&mut l.local);
            let (reply, changed) = local::handle(
                &self.ctx(l, offline_for),
                &mut store,
                console_id,
                &req,
                unix_now(),
            );
            l.local = store;
            if changed {
                save_local(&self.paths, &l.local);
                let p = Policy::from_state(&local::effective_state(&l.stored, &l.local));
                tracing::info!(
                    "local fallback: console {console_id} set profile {:?}",
                    p.profile.name
                );
                self.engine.set_policy(p);
            }
            reply
        })
    }

    fn allow_works(&self, console_id: i64, req: &LocalRequest) -> Result<(), LocalReply> {
        let started = with(&self.live, |l| {
            let mut store = std::mem::take(&mut l.local);
            let r = local::gate_works(&self.ctx(l, None), &mut store, console_id, req, unix_now());
            l.local = store;
            if let Ok(Some(e)) = &r {
                save_local(&self.paths, &l.local);
                // Older entries are already on their way.
                if l.online {
                    self.conn.send_local_audit(vec![e.clone()]);
                }
            }
            r
        })?;
        if let Some(e) = started {
            tracing::info!("console {console_id} ({}) collects the works", e.login);
        }
        Ok(())
    }

    fn platform(&self) -> Arc<dyn Platform> {
        self.platform.clone()
    }

    fn trusted(&self) -> Vec<(i64, PublicKey)> {
        with(&self.live, |l| {
            l.stored
                .consoles
                .iter()
                .filter_map(|c| {
                    PublicKey::from_bytes(&c.public_key)
                        .ok()
                        .map(|k| (c.console_id, k))
                })
                .collect()
        })
    }

    fn online(&self) -> bool {
        with(&self.live, |l| l.online)
    }

    fn computer_id(&self) -> u64 {
        self.computer_id
    }
}

impl std::fmt::Debug for AgentHandle {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("AgentHandle")
            .field("status", &self.status())
            .finish()
    }
}

fn state_of(s: &StoredState) -> AgentState {
    s.state.clone().unwrap_or_default()
}

impl AgentHandle {
    /// Resolves when the agent wants to be restarted (a new version was
    /// installed, or rolled back): stop it and exit.
    pub async fn restart_requested(&self) {
        let mut rx = self.restart.clone();
        let _ = rx.wait_for(|r| *r).await;
    }

    /// The agent asked to be restarted.
    pub fn restart_pending(&self) -> bool {
        *self.restart.borrow()
    }

    /// A snapshot of the agent's status.
    pub fn status(&self) -> AgentStatus {
        let (stored, local, online, revoked) = with(&self.live, |l| {
            (l.stored.clone(), l.local.clone(), l.online, l.revoked)
        });
        let policy = Policy::from_state(&local::effective_state(&stored, &local));
        let stats = self.engine.stats();
        AgentStatus {
            online,
            offline_for: if online {
                None
            } else {
                self.conn.offline_for()
            },
            state_version: policy.version,
            profile_id: policy.profile.id.0,
            profile_name: policy.profile.name,
            engine_mode: self.engine.mode(),
            kills: stats.kills,
            revoked,
            worker_connected: self.worker.as_ref().is_some_and(WorkerManager::connected),
            local_override: local::active_override(&stored, &local),
        }
    }

    /// Answers a console's request in local fallback mode (the listener's only
    /// entry point; the console was authenticated by the channel).
    pub fn local_request(&self, console_id: i64, req: LocalRequest) -> LocalReply {
        self.local.request(console_id, req)
    }

    /// The TCP and UDP addresses of the local fallback listener (`None` = off
    /// or the port was taken).
    pub fn local_addrs(&self) -> Option<(SocketAddr, SocketAddr)> {
        self.listener.as_ref().map(Listener::addrs)
    }

    /// The engine (the worker manager needs it).
    pub fn engine(&self) -> &Engine {
        &self.engine
    }

    /// Stops the connection and the engine.
    pub async fn shutdown(self) {
        if let Some(l) = self.listener {
            l.shutdown().await;
        }
        drop(self.local);
        let _ = self.stop.send(true);
        let _ = self.task.await;
        if let Some(w) = self.worker {
            w.shutdown().await;
        }
        if let Ok(c) = Arc::try_unwrap(self.conn) {
            c.shutdown().await;
        }
        self.engine.shutdown().await;
        save_kills(&self.kill_log);
    }
}

/// Starts the agent: the saved (or default) state is enforced before any
/// connection attempt.
pub async fn run(opts: AgentOptions) -> Result<AgentHandle, AgentError> {
    let cfg = AgentConfig::load(&opts.paths.config).map_err(|_| AgentError::NotEnrolled)?;
    let computer_id = cfg.computer_id.ok_or(AgentError::NotEnrolled)?;
    let key: KeyPair = store::load_or_create_key(&opts.paths.key())?;
    let listener_key = KeyPair::from_seed(&key.seed());
    // A state saved under another enrollment (another server, or this computer
    // enrolled again) is not ours: its version numbers mean nothing here.
    let stored = store::load_state(&opts.paths.state())
        .filter(|st| {
            let ours = st.computer_id == computer_id;
            if !ours {
                tracing::warn!(
                    "ignoring the saved state of computer {} (enrolled as {computer_id})",
                    st.computer_id
                );
            }
            ours
        })
        .unwrap_or_else(store::default_state);
    let mut stored = stored;
    if let Some(st) = stored.state.as_mut() {
        st.power_off = false;
    }
    let local_store = store::load_local(&opts.paths.local())
        .filter(|l| l.computer_id == computer_id)
        .unwrap_or_else(|| LocalStore {
            computer_id,
            ..Default::default()
        });
    let first = Policy::from_state(&local::effective_state(&stored, &local_store));
    tracing::info!(
        "enforcing {:?} (state version {}) before connecting",
        first.profile.name,
        state_of(&stored).version
    );
    if let Some(n) =
        crate::local_whitelist::write_if_missing(&opts.paths.whitelist(), opts.platform.as_ref())
    {
        tracing::info!("whitelist.txt written from the {n} programs running now");
    }
    let engine = Engine::spawn(
        opts.platform.clone(),
        first,
        opts.paths.whitelist(),
        opts.engine,
    );
    let kill_log = Arc::new(KillLog::load(&opts.paths.kills(), computer_id));
    if kill_log.pending() > 0 {
        tracing::info!(
            "{} closed-program entries wait for the server",
            kill_log.pending()
        );
    }
    engine.set_kill_log(Some(kill_log.clone()));
    let whitelist = Arc::new(WhitelistSync::new(&opts.paths.whitelist()));
    let (tx, mut rx) = mpsc::channel(64);
    let conn = Arc::new(Connection::spawn(
        ConnConfig {
            server: cfg.server.clone(),
            pin: cfg.cert_sha256.clone(),
            computer_id,
            capabilities: CAPABILITIES
                .iter()
                .copied()
                .chain(
                    opts.update
                        .is_some()
                        .then_some(guardian_core::feature::AGENT_UPDATE_CAP),
                )
                .map(str::to_string)
                .collect(),
            backoff_min: opts.backoff_min,
            backoff_max: Duration::from_secs(60),
        },
        key,
        opts.platform.system_info(AGENT_VERSION),
        tx,
    ));
    let live = Arc::new(Mutex::new(Live {
        stored,
        local: local_store,
        online: false,
        revoked: false,
    }));
    let (stop, mut stop_rx) = watch::channel(false);
    let mut seen = SeenIds::load(&opts.paths.seen());
    let powering_off = Arc::new(AtomicBool::new(false));
    let (restart_tx, restart_rx) = watch::channel(false);
    let updates = Arc::new(UpdateCtx {
        opts: opts.update.clone(),
        data: opts.paths.data.clone(),
        busy: AtomicBool::new(false),
        confirm: Mutex::new(None),
        restart: restart_tx,
    });
    if let Some(o) = &opts.update {
        match crate::update::on_start(&opts.paths.data, o) {
            crate::update::Startup::Normal => {}
            crate::update::Startup::RolledBack => {
                let _ = updates.restart.send(true);
            }
            crate::update::Startup::Confirm(m) => {
                if let Ok(mut g) = updates.confirm.lock() {
                    *g = Some(m);
                }
                let u = updates.clone();
                tokio::spawn(async move {
                    let Some(o) = u.opts.clone() else { return };
                    tokio::time::sleep(o.confirm_within).await;
                    let pending = u.confirm.lock().ok().and_then(|mut g| g.take());
                    if let Some(m) = pending {
                        tracing::error!(
                            "agent {} did not reach the server within {:?}: going back to {}",
                            m.to,
                            o.confirm_within,
                            m.from
                        );
                        crate::update::rollback(
                            &u.data,
                            &o,
                            m,
                            "the new version could not reach the server",
                        );
                        let _ = u.restart.send(true);
                    }
                });
            }
        }
    }
    let works = Arc::new(WorksCtx {
        storage: Mutex::new(None),
        busy: AtomicBool::new(false),
        rclone: opts.rclone.clone(),
    });
    let worker = opts
        .worker
        .map(|w| WorkerManager::spawn(opts.platform.clone(), w, engine.clone()));
    let worker_link = worker.as_ref().map(WorkerManager::link);
    let task = tokio::spawn({
        let live = live.clone();
        let engine = engine.clone();
        let conn = conn.clone();
        let paths = opts.paths.clone();
        let kill_log = kill_log.clone();
        let whitelist = whitelist.clone();
        let platform = opts.platform.clone();
        let powering_off = powering_off.clone();
        let works = works.clone();
        let updates = updates.clone();
        async move {
            let worker = worker_link;
            let mut kills_tick = tokio::time::interval(KILLS_EVERY);
            kills_tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Delay);
            loop {
                let ev = tokio::select! {
                    _ = stop_rx.changed() => return,
                    _ = kills_tick.tick() => {
                        if with(&live, |l| l.online) {
                            for report in kill_log.take_unsent() {
                                conn.send_kills(report);
                            }
                            report_whitelist(&whitelist, &conn);
                        }
                        save_kills(&kill_log);
                        continue;
                    }
                    ev = rx.recv() => match ev { Some(ev) => ev, None => return },
                };
                let ctx = EventCtx {
                    computer_id,
                    live: &live,
                    engine: &engine,
                    conn: &conn,
                    paths: &paths,
                    kill_log: &kill_log,
                    whitelist: &whitelist,
                    platform: &platform,
                    powering_off: &powering_off,
                    works: &works,
                    worker: &worker,
                    updates: &updates,
                };
                handle_event(ev, &ctx, &mut seen);
            }
        }
    });
    let local = Arc::new(LocalCore {
        live: live.clone(),
        engine: engine.clone(),
        conn: conn.clone(),
        paths: opts.paths.clone(),
        computer_id,
        offline_after: opts.offline_after,
        platform: opts.platform.clone(),
    });
    let listener = match opts.local {
        Some(o) => Listener::start(o, listener_key, local.clone()).await,
        None => None,
    };
    Ok(AgentHandle {
        restart: restart_rx,
        live,
        engine,
        conn,
        worker,
        stop,
        task,
        local,
        listener,
        kill_log,
    })
}

fn with<R>(live: &Mutex<Live>, f: impl FnOnce(&mut Live) -> R) -> R {
    let mut g = match live.lock() {
        Ok(g) => g,
        Err(p) => p.into_inner(),
    };
    f(&mut g)
}

fn save_local(paths: &AgentPaths, l: &LocalStore) {
    if let Err(e) = store::save_local(&paths.local(), l) {
        tracing::error!("cannot save the local fallback file: {e}");
    }
}

fn save_kills(log: &KillLog) {
    if let Err(e) = log.save_if_dirty() {
        tracing::error!("cannot save the kill journal: {e}");
    }
}

/// Writes `state.pb`. "Kept off" is never saved: it applies only while the
/// server says so, and a computer that starts without the server runs.
fn save(paths: &AgentPaths, stored: &StoredState) {
    let mut stored = stored.clone();
    if let Some(st) = stored.state.as_mut() {
        st.power_off = false;
    }
    if let Err(e) = store::save_state(&paths.state(), &stored) {
        tracing::error!("cannot save state: {e}");
    }
}

/// Applies `st` if it is newer (or the current one is the default, version 0),
/// or always with `force` (the server is back after local fallback mode).
fn apply_state(
    st: AgentState,
    computer_id: u64,
    live: &Mutex<Live>,
    engine: &Engine,
    paths: &AgentPaths,
    force: bool,
) {
    let updated = with(live, |l| {
        let current = state_of(&l.stored).version;
        if st.version <= current && current != 0 && !force {
            tracing::debug!("ignoring state version {} (have {current})", st.version);
            return None;
        }
        if st.version >= current || current == 0 {
            l.stored.state = Some(st.clone());
        }
        l.stored.computer_id = computer_id;
        l.stored.saved_at_unix = unix_now();
        // Pushed under the lock: see `LocalCore::request`.
        let p = Policy::from_state(&local::effective_state(&l.stored, &l.local));
        tracing::info!(
            "applying profile {:?} (state version {})",
            p.profile.name,
            p.version
        );
        engine.set_policy(p);
        Some(l.stored.clone())
    });
    if let Some(stored) = updated {
        save(paths, &stored);
    }
}

fn unix_now() -> i64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| i64::try_from(d.as_secs()).unwrap_or(0))
        .unwrap_or(0)
}

/// Powers off now unless that was already done.
fn power_off_now(platform: &Arc<dyn Platform>, powering_off: &AtomicBool, why: &str) {
    if powering_off.load(Ordering::SeqCst) {
        return;
    }
    match platform.power_off(0) {
        Ok(()) => {
            powering_off.store(true, Ordering::SeqCst);
            tracing::warn!("powering off: {why}");
        }
        Err(e) => tracing::error!("cannot power off ({why}): {e}"),
    }
}

/// After a server state was applied: the room may be kept off.
fn enforce_power(cx: &EventCtx<'_>) {
    if with(cx.live, |l| state_of(&l.stored).power_off) {
        power_off_now(cx.platform, cx.powering_off, "the room is kept off");
    }
}

/// Runs a command once (by id) and sends its result.
fn answer(cmd: &CommandEnvelope, cx: &EventCtx<'_>, seen: &mut SeenIds) {
    if !seen.insert(&cmd.id) {
        tracing::debug!("command {} already handled", cmd.id);
        return;
    }
    // Saved before running it: a shutdown must not run again after the reboot.
    if let Err(e) = seen.save(&cx.paths.seen()) {
        tracing::warn!("cannot save seen commands: {e}");
    }
    let expired = cmd.expires_at_unix != 0 && cmd.expires_at_unix < unix_now();
    match cmd.command.as_ref().and_then(|c| c.kind.as_ref()) {
        Some(command::Kind::CollectWorks(_)) if !expired => {
            start_collect(cmd.id.clone(), cx);
            return;
        }
        Some(command::Kind::SiteOpen(site)) if !expired => {
            start_open_url(cmd.id.clone(), site.url.clone(), cx);
            return;
        }
        _ => {}
    }
    let already = cx.powering_off.load(Ordering::SeqCst)
        && matches!(
            cmd.command.as_ref().and_then(|c| c.kind.as_ref()),
            Some(command::Kind::Shutdown(_))
        );
    let (status, detail) = if already {
        (ResultStatus::ResultOk, "already shutting down".to_string())
    } else {
        let r = run_command(cmd, cx.platform.as_ref(), unix_now());
        if r.0 == ResultStatus::ResultOk
            && matches!(
                cmd.command.as_ref().and_then(|c| c.kind.as_ref()),
                Some(command::Kind::Shutdown(_))
            )
        {
            cx.powering_off.store(true, Ordering::SeqCst);
        }
        r
    };
    cx.conn.send_result(CommandResult {
        command_id: cmd.id.clone(),
        status: status as i32,
        detail,
    });
}

/// "Collect works" state: the storage from the server (memory only) and
/// whether a collection runs.
struct WorksCtx {
    storage: Mutex<Option<guardian_proto::v1::WorksStorage>>,
    busy: AtomicBool,
    rclone: Option<std::path::PathBuf>,
}

/// Self-update state.
struct UpdateCtx {
    opts: Option<crate::update::UpdateOptions>,
    data: std::path::PathBuf,
    busy: AtomicBool,
    /// A freshly installed version waiting for its first connection.
    confirm: Mutex<Option<crate::update::Marker>>,
    restart: watch::Sender<bool>,
}

/// The first connection after an update: the new version works.
fn confirm_update(cx: &EventCtx<'_>) {
    let Some(o) = &cx.updates.opts else { return };
    let pending = cx.updates.confirm.lock().ok().and_then(|mut g| g.take());
    if let Some(m) = pending {
        crate::update::confirm(&cx.updates.data, o);
        cx.conn
            .send_update_status(guardian_proto::v1::UpdateStatus {
                version: m.to.to_string(),
                error: String::new(),
            });
    }
}

/// The server wants this agent on `version` ("" = no wish).
fn handle_agent_update(version: &str, cx: &EventCtx<'_>) {
    use guardian_core::update::Version;
    let Some(o) = cx.updates.opts.clone() else {
        return;
    };
    if version.is_empty() {
        return;
    }
    let status = |error: String| guardian_proto::v1::UpdateStatus {
        version: version.to_string(),
        error,
    };
    let wanted = match Version::parse(version) {
        Ok(v) => v,
        Err(e) => {
            cx.conn.send_update_status(status(e.to_string()));
            return;
        }
    };
    if wanted == o.current {
        cx.conn.send_update_status(status(String::new()));
        return;
    }
    if let Some((failed, why)) = crate::update::read_failed(&cx.updates.data)
        && failed == wanted
    {
        tracing::info!("not installing {wanted} again: {why}");
        cx.conn
            .send_update_status(status(format!("rolled back: {why}")));
        return;
    }
    if cx.updates.busy.swap(true, Ordering::SeqCst) {
        return;
    }
    tracing::info!("updating the agent {} → {wanted}", o.current);
    let u = cx.updates.clone();
    let conn = cx.conn.clone();
    tokio::spawn(async move {
        match crate::update::install(&u.data, &o, wanted).await {
            Ok(()) => {
                let _ = u.restart.send(true);
            }
            Err(e) => {
                tracing::warn!("update to {wanted} failed: {e}");
                conn.send_update_status(guardian_proto::v1::UpdateStatus {
                    version: wanted.to_string(),
                    error: e,
                });
                u.busy.store(false, Ordering::SeqCst);
            }
        }
    });
}

/// Keeps the works storage the server sent (in memory only).
fn set_works_storage(
    slot: &Mutex<Option<guardian_proto::v1::WorksStorage>>,
    w: guardian_proto::v1::WorksStorage,
) {
    tracing::info!(
        "works storage: {}",
        if w.config.is_empty() {
            "not set up".to_string()
        } else {
            format!("uploads to {}", w.folder)
        }
    );
    match slot.lock() {
        Ok(mut g) => *g = Some(w),
        Err(p) => *p.into_inner() = Some(w),
    }
}

/// Uploads the signed-in user's Documents in the background; the result is
/// sent when rclone is done.
fn start_collect(id: String, cx: &EventCtx<'_>) {
    let result = |status: ResultStatus, detail: &str| CommandResult {
        command_id: id.clone(),
        status: status as i32,
        detail: detail.to_string(),
    };
    let storage = match cx.works.storage.lock() {
        Ok(g) => g.clone(),
        Err(p) => p.into_inner().clone(),
    };
    let Some(storage) = storage.filter(|s| !s.config.is_empty()) else {
        cx.conn.send_result(result(
            ResultStatus::ResultFailed,
            "the works storage is not set up on the server",
        ));
        return;
    };
    let rclone = cx.works.rclone.clone().or_else(|| {
        let exe = std::env::current_exe().ok();
        crate::works::find_rclone(exe.as_deref().and_then(std::path::Path::parent))
    });
    let Some(rclone) = rclone else {
        cx.conn.send_result(result(
            ResultStatus::ResultFailed,
            "rclone is not installed next to the agent",
        ));
        return;
    };
    let session = match cx.platform.active_session() {
        Ok(Some(s)) => s,
        Ok(None) => {
            cx.conn
                .send_result(result(ResultStatus::ResultNoUser, "nobody is signed in"));
            return;
        }
        Err(e) => {
            cx.conn.send_result(result(
                ResultStatus::ResultFailed,
                &format!("cannot find the signed-in user: {e}"),
            ));
            return;
        }
    };
    let docs = match cx.platform.documents_dir(&session) {
        Ok(d) => d,
        Err(e) => {
            cx.conn.send_result(result(
                ResultStatus::ResultFailed,
                &format!("cannot find the Documents folder of {}: {e}", session.user),
            ));
            return;
        }
    };
    if cx.works.busy.swap(true, Ordering::SeqCst) {
        cx.conn.send_result(result(
            ResultStatus::ResultFailed,
            "a collection is already running",
        ));
        return;
    }
    tracing::info!("collecting works: {} → {}", docs.display(), storage.folder);
    let conn = cx.conn.clone();
    let works = cx.works.clone();
    let data = cx.paths.data.clone();
    tokio::spawn(async move {
        let (status, detail) = crate::works::collect(&storage, &docs, &rclone, &data).await;
        works.busy.store(false, Ordering::SeqCst);
        tracing::info!("collecting works: {detail}");
        conn.send_result(CommandResult {
            command_id: id,
            status: status as i32,
            detail,
        });
    });
}

/// Has the worker open a link in the signed-in user's default browser; the
/// result is sent when the worker answers.
fn start_open_url(id: String, url: String, cx: &EventCtx<'_>) {
    let send = |conn: &Connection, id: String, status: ResultStatus, detail: String| {
        conn.send_result(CommandResult {
            command_id: id,
            status: status as i32,
            detail,
        });
    };
    if let Err(e) = guardian_core::site::check_url(&url) {
        send(cx.conn, id, ResultStatus::ResultFailed, e.to_string());
        return;
    }
    let Some(link) = cx.worker.clone() else {
        send(
            cx.conn,
            id,
            ResultStatus::ResultUnsupported,
            "this agent runs without a worker".into(),
        );
        return;
    };
    if !link.connected() {
        let (status, detail) = match cx.platform.active_session() {
            Ok(None) => (
                ResultStatus::ResultNoUser,
                "nobody is signed in".to_string(),
            ),
            Ok(Some(_)) => (
                ResultStatus::ResultFailed,
                "the user session is still starting; try again".to_string(),
            ),
            Err(e) => (
                ResultStatus::ResultFailed,
                format!("cannot find the signed-in user: {e}"),
            ),
        };
        send(cx.conn, id, status, detail);
        return;
    }
    let conn = cx.conn.clone();
    tokio::spawn(async move {
        let (status, detail) = match link.open_url(&url).await {
            Ok(()) => {
                tracing::info!("command {id}: opened {url}");
                (ResultStatus::ResultOk, "opened".to_string())
            }
            Err(OpenError::NoWorker) => (ResultStatus::ResultNoUser, "nobody is signed in".into()),
            Err(e) => {
                tracing::warn!("command {id}: cannot open {url}: {e}");
                (
                    ResultStatus::ResultFailed,
                    format!("cannot open the link: {e}"),
                )
            }
        };
        send(&conn, id, status, detail);
    });
}

/// Runs one command: the result status and its detail.
pub fn run_command(
    cmd: &CommandEnvelope,
    platform: &dyn Platform,
    now_unix: i64,
) -> (ResultStatus, String) {
    if cmd.expires_at_unix != 0 && cmd.expires_at_unix < now_unix {
        tracing::info!("command {} expired before it arrived", cmd.id);
        return (
            ResultStatus::ResultFailed,
            "expired before it arrived".into(),
        );
    }
    match cmd.command.as_ref().and_then(|c| c.kind.as_ref()) {
        Some(command::Kind::Shutdown(s)) => {
            let secs = s.countdown_seconds.min(3600);
            match platform.power_off(secs) {
                Ok(()) => {
                    tracing::warn!("command {}: shutting down in {secs} s", cmd.id);
                    (ResultStatus::ResultOk, format!("shutting down in {secs} s"))
                }
                Err(e) => {
                    tracing::error!("command {}: cannot shut down: {e}", cmd.id);
                    (ResultStatus::ResultFailed, format!("cannot shut down: {e}"))
                }
            }
        }
        _ => {
            tracing::info!("command {} is not supported by this agent version", cmd.id);
            (
                ResultStatus::ResultUnsupported,
                "not supported by this agent version".into(),
            )
        }
    }
}

/// What handling a connection event needs.
struct EventCtx<'a> {
    computer_id: u64,
    live: &'a Mutex<Live>,
    engine: &'a Engine,
    conn: &'a Arc<Connection>,
    paths: &'a AgentPaths,
    kill_log: &'a KillLog,
    whitelist: &'a WhitelistSync,
    platform: &'a Arc<dyn Platform>,
    powering_off: &'a AtomicBool,
    works: &'a Arc<WorksCtx>,
    worker: &'a Option<WorkerLink>,
    updates: &'a Arc<UpdateCtx>,
}

/// Sends the local whitelist if it changed since it was last sent.
fn report_whitelist(w: &WhitelistSync, conn: &Connection) {
    if let Some(apps) = w.changed() {
        conn.send_whitelist(LocalWhitelist {
            apps,
            ..Default::default()
        });
    }
}

/// Writes the names a console sent and answers with what the file holds now.
fn apply_whitelist(
    set: guardian_proto::v1::SetLocalWhitelist,
    w: &WhitelistSync,
    engine: &Engine,
    conn: &Connection,
) {
    let (apps, error) = match w.apply(&set.apps) {
        Ok(apps) => {
            tracing::info!(
                "local whitelist set from the console ({} programs)",
                apps.len()
            );
            engine.reload_whitelist();
            (apps, String::new())
        }
        Err(e) => {
            tracing::warn!("cannot set the local whitelist: {e}");
            (w.current(), e)
        }
    };
    conn.send_whitelist(LocalWhitelist {
        apps,
        applied_id: set.id,
        error,
    });
}

fn handle_event(ev: ConnEvent, cx: &EventCtx<'_>, seen: &mut SeenIds) {
    let EventCtx {
        computer_id,
        live,
        engine,
        conn,
        paths,
        kill_log,
        whitelist,
        platform: _,
        powering_off: _,
        works,
        worker: _,
        updates: _,
    } = *cx;
    match ev {
        ConnEvent::Online { welcome } => {
            let (trust, journal) = with(live, |l| {
                l.online = true;
                l.stored.consoles = welcome.consoles.clone();
                l.stored.users = welcome.users.clone();
                // The server's state wins again (§11.5); the file is written
                // under the lock so a late local write cannot land after it.
                if l.local.r#override.take().is_some() {
                    tracing::info!("server is back: undoing the local profile switch");
                    save_local(paths, &l.local);
                    let p = Policy::from_state(&local::effective_state(&l.stored, &l.local));
                    engine.set_policy(p);
                }
                (l.stored.clone(), l.local.journal.clone())
            });
            save(paths, &trust);
            if !journal.is_empty() {
                tracing::info!(
                    "sending {} local fallback actions to the server",
                    journal.len()
                );
                conn.send_local_audit(journal);
            }
            // Whatever was in flight on the old connection may be lost.
            for report in kill_log.take_all() {
                conn.send_kills(report);
            }
            whitelist.reset();
            report_whitelist(whitelist, conn);
            if let Some(st) = welcome.state {
                // Forced: after a local switch the same version must apply again.
                apply_state(st, computer_id, live, engine, paths, true);
            }
            enforce_power(cx);
            if let Some(w) = welcome.works_storage {
                set_works_storage(&cx.works.storage, w);
            }
            confirm_update(cx);
            if let Some(u) = welcome.agent_update {
                handle_agent_update(&u.version, cx);
            }
            for cmd in &welcome.pending {
                answer(cmd, cx, seen);
            }
        }
        ConnEvent::State(st) => {
            apply_state(st, computer_id, live, engine, paths, false);
            enforce_power(cx);
        }
        ConnEvent::LocalAuditAck(up_to) => {
            let l = with(live, |l| {
                local::ack(&mut l.local, up_to);
                l.local.clone()
            });
            save_local(paths, &l);
        }
        ConnEvent::KillReportAck(up_to) => {
            kill_log.ack(up_to);
            save_kills(kill_log);
        }
        ConnEvent::Trust(w) => {
            let stored = with(live, |l| {
                l.stored.consoles = w.consoles;
                l.stored.users = w.users;
                l.stored.clone()
            });
            save(paths, &stored);
        }
        ConnEvent::Command(cmd) => answer(&cmd, cx, seen),
        ConnEvent::SetLocalWhitelist(set) => apply_whitelist(set, whitelist, engine, conn),
        ConnEvent::WorksStorage(w) => set_works_storage(&works.storage, w),
        ConnEvent::AgentUpdate(u) => handle_agent_update(&u.version, cx),
        ConnEvent::Offline { .. } => with(live, |l| l.online = false),
        ConnEvent::Revoked => {
            tracing::warn!("revoked: keeping the last policy");
            with(live, |l| {
                l.online = false;
                l.revoked = true;
            });
        }
    }
}
