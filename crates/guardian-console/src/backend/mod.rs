//! The backend: a thread with its own tokio runtime that takes [`Action`]s from
//! the UI, talks gRPC to the server, and sends [`Event`]s back. The UI only
//! draws from events, so it can be tested with a fake backend.

mod actions;
mod conn;
mod errors;
mod fallback;
mod works;

use std::path::PathBuf;
use std::sync::{Arc, Mutex};
use std::time::Duration;

use futures_util::FutureExt;
use guardian_client::Authed;
use guardian_proto::v1::{
    CachedUser, EnrollCode, Kill, LocalWhitelistInfo, Profile, Role, Settings, User, WatchEvent,
    WorksStorageInfo,
};
use tokio::sync::mpsc;
use tokio::task::JoinHandle;
use tonic::transport::Channel;

pub use actions::open_link_summary;
pub use errors::{login_error_text, status_text};

use crate::embedded::{self, EmbeddedState};
use crate::fleet::Fleet;
use crate::kills::KillsQuery;
use crate::settings::{ConsoleSettings, Mode, Secret};

/// What the UI asks for.
#[derive(Debug, Clone)]
pub enum Action {
    /// Connect to a remote server (validated by the UI) and remember it.
    Connect {
        /// `https://host:port` (tests: `http://`).
        server: String,
        /// Pinned certificate SHA-256.
        cert_sha256: Option<String>,
    },
    /// Sign in.
    Login {
        /// Login name.
        login: String,
        /// Password.
        password: Secret,
    },
    /// Create the first administrator; an empty code = the embedded server's.
    Init {
        /// Bootstrap code.
        bootstrap_code: String,
        /// Login name.
        login: String,
        /// Password.
        password: Secret,
    },
    /// Sign out.
    Logout,
    /// Start the embedded server and connect to it (`data_dir: None` = the
    /// standard place).
    StartEmbedded {
        /// Data directory.
        data_dir: Option<PathBuf>,
        /// Listening port.
        port: u16,
    },
    /// Stop the embedded server.
    StopEmbedded,
    /// Add the firewall rule for the embedded server (Windows).
    OpenFirewall,
    /// Forget the mode and the session (back to the first-run choice); stops
    /// the embedded server.
    ForgetMode,
    /// Switch a room's active profile.
    SetRoomProfile {
        /// Room.
        room_id: i64,
        /// Profile.
        profile_id: i64,
    },
    /// Shut down every computer of a room now; `keep_off` also keeps the room
    /// off (`SetRoomPower`) first.
    ShutdownRoom {
        /// Room.
        room_id: i64,
        /// Its name (for the message).
        name: String,
        /// Keep the room off.
        keep_off: bool,
    },
    /// Open a web address in the default browser of every computer of a room.
    OpenLink {
        /// Room.
        room_id: i64,
        /// Its name (for the message).
        name: String,
        /// The address, already checked (`guardian_core::site::normalize_url`).
        url: String,
    },
    /// Keep a room's computers off, or let them start again.
    SetRoomPower {
        /// Room.
        room_id: i64,
        /// Kept off.
        power_off: bool,
    },
    /// New room.
    CreateRoom {
        /// Name.
        name: String,
    },
    /// Rename a room.
    RenameRoom {
        /// Room.
        id: i64,
        /// New name.
        name: String,
    },
    /// Delete a room.
    DeleteRoom {
        /// Room.
        id: i64,
    },
    /// Fetch the profiles.
    LoadProfiles,
    /// Create (`id == 0`) or update a profile.
    SaveProfile(Profile),
    /// Delete a profile.
    DeleteProfile {
        /// Profile.
        id: i64,
    },
    /// Rename, move or set the exception of a computer (`Some(0)` = none).
    UpdateComputer {
        /// Computer.
        id: u64,
        /// New name.
        name: Option<String>,
        /// New room.
        room_id: Option<i64>,
        /// New exception profile.
        exception_profile_id: Option<i64>,
    },
    /// Revoke a computer.
    RevokeComputer {
        /// Computer.
        id: u64,
    },
    /// Fetch the users.
    LoadUsers,
    /// New user.
    CreateUser {
        /// Login.
        login: String,
        /// Password.
        password: Secret,
        /// Role.
        role: Role,
    },
    /// Change a user.
    UpdateUser {
        /// User.
        id: i64,
        /// New role.
        role: Option<Role>,
        /// Enable/disable.
        active: Option<bool>,
        /// New password.
        new_password: Option<Secret>,
    },
    /// Set exactly the rooms of a user.
    SetUserRooms {
        /// User.
        user_id: i64,
        /// Rooms.
        room_ids: Vec<i64>,
    },
    /// New agent enrollment code (`room_id == 0`: one computer).
    CreateAgentCode {
        /// Room.
        room_id: i64,
        /// Uses (room codes).
        max_uses: u32,
        /// Lifetime (room codes).
        ttl_seconds: u32,
    },
    /// Upload the Documents of every computer of a room to the works storage.
    CollectWorks {
        /// Room.
        room_id: i64,
        /// Its name (for the messages).
        name: String,
    },
    /// Copy the Documents of every computer of a room to a folder here, over
    /// the school network.
    CollectWorksLocal {
        /// Room.
        room_id: i64,
        /// Its name.
        name: String,
        /// The folder (absolute).
        folder: PathBuf,
    },
    /// Fetch the works storage (admin).
    LoadWorksStorage,
    /// Fetch the agent update state (admin).
    LoadAgentUpdate,
    /// Ask GitHub for the newest agent release now (admin).
    CheckAgentUpdate,
    /// Ask every agent to run `version` ("" = stop asking) (admin).
    SetAgentUpdate {
        /// Release.
        version: String,
    },
    /// Install `version` on the server's computer (admin); the server restarts.
    UpdateServer {
        /// Release.
        version: String,
    },
    /// Set the works storage (admin): an empty `config` keeps the stored remote.
    SaveWorksStorage {
        /// rclone remote (`key = value` lines).
        config: Secret,
        /// Folder on the remote.
        path: String,
        /// Forget the remote.
        clear: bool,
    },
    /// Fetch the school settings.
    LoadSettings,
    /// Save the school settings.
    SaveSettings(Settings),
    /// Fetch the programs the agents closed.
    LoadKills(KillsQuery),
    /// Fetch a computer's local whitelist (admin).
    LoadWhitelist {
        /// Computer.
        computer_id: u64,
    },
    /// Replace a computer's local whitelist (admin).
    SaveWhitelist {
        /// Computer.
        computer_id: u64,
        /// Program names.
        apps: Vec<String>,
    },
    /// Add one program to a computer's local whitelist (admin; "Allow" in
    /// Stopped programs).
    AllowProgram {
        /// Computer.
        computer_id: u64,
        /// Program name as the agent reported it.
        name: String,
    },
    /// Add one program to a whitelist profile's list (admin; "Allow in
    /// profile" in Stopped programs). Every computer using the profile gets it.
    AllowInProfile {
        /// Profile.
        profile_id: i64,
        /// Program name as the agent reported it.
        name: String,
    },
    /// Change the signed-in user's password.
    ChangePassword {
        /// Current password.
        old: Secret,
        /// New password.
        new: Secret,
    },

    /// Enroll this console for local fallback mode (`None`: an admin creates
    /// the console code itself).
    EnableFallback {
        /// A console enrollment code.
        code: Option<String>,
    },
    /// Sign in locally while the server cannot be reached.
    FallbackLogin {
        /// Login name.
        login: String,
        /// Password.
        password: Secret,
    },
    /// The signed-in user starts working locally.
    EnterFallback,
    /// Stop working locally.
    LeaveFallback,

    /// Stop everything (the window is closing).
    Shutdown,
}

/// Local fallback mode as the UI shows it.
#[derive(Debug, Clone, PartialEq)]
pub enum FallbackState {
    /// Not possible now (server reachable, embedded mode, or not enabled).
    Off,
    /// The server cannot be reached and someone may work locally.
    Available,
    /// Working directly with the computers.
    Active {
        /// Who works locally.
        user: CachedUser,
        /// Their rooms, as the computers answered.
        fleet: Fleet,
    },
}

/// Knobs for tests.
#[derive(Debug, Clone)]
pub struct BackendOptions {
    /// Discovery targets (`None`: the broadcast addresses of this computer).
    pub fallback_broadcast: Option<Vec<std::net::SocketAddr>>,
    /// How often fallback mode asks every computer again.
    pub fallback_sweep_every: Duration,
}

impl Default for BackendOptions {
    fn default() -> BackendOptions {
        BackendOptions {
            fallback_broadcast: None,
            fallback_sweep_every: Duration::from_secs(10),
        }
    }
}

/// The connection as the user sees it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ConnState {
    /// Nothing chosen yet.
    Disconnected,
    /// First attempt.
    Connecting,
    /// Connected, no session.
    NeedsLogin {
        /// The server has no administrator yet and the console holds its
        /// bootstrap code (embedded server).
        can_init: bool,
    },
    /// Signed in and following the server.
    Online,
    /// The connection broke; retrying.
    Reconnecting {
        /// Attempt number.
        attempt: u32,
        /// Why.
        error: String,
    },
}

/// What the backend tells the UI.
#[derive(Debug, Clone)]
pub enum Event {
    /// Connection state.
    Connection(ConnState),
    /// Signed in as.
    LoggedIn(User),
    /// Signed out; `reason` when the server ended the session.
    LoggedOut {
        /// Why, if not asked for.
        reason: Option<String>,
    },
    /// The whole fleet after a change.
    Fleet(Fleet),
    /// Profiles (admin).
    Profiles(Vec<Profile>),
    /// Users (admin).
    Users(Vec<User>),
    /// School settings (admin).
    Settings(Settings),
    /// The works storage (admin).
    WorksStorage(WorksStorageInfo),
    /// How a collection over the school network goes.
    Works(crate::fallback::works::Report),
    /// The agent update state.
    AgentUpdate(guardian_proto::v1::AgentUpdateInfo),
    /// A new enrollment code.
    Code(EnrollCode),
    /// Closed programs for this query, newest first.
    Kills(KillsQuery, Vec<Kill>),
    /// A computer's local whitelist.
    Whitelist(LocalWhitelistInfo),
    /// A short confirmation.
    Done(String),
    /// Something failed.
    Error(String),
    /// The embedded server's state.
    Embedded(EmbeddedState),
    /// Agents on other computers cannot reach the embedded server until this
    /// port is opened in the firewall (Windows).
    FirewallBlocked(u16),
    /// Local fallback mode.
    Fallback(FallbackState),
    /// This console's id for local fallback (`None`: not enabled here).
    FallbackEnabled(Option<i64>),
}

/// The UI's view of a backend.
pub trait Backend {
    /// Queues an action.
    fn send(&self, a: Action);
    /// Events since the last call; never blocks.
    fn poll(&self) -> Vec<Event>;
}

type Repaint = Box<dyn Fn() + Send + Sync>;

/// Shared state of the backend thread.
pub(crate) struct Core {
    events: std::sync::mpsc::Sender<Event>,
    repaint: Repaint,
    settings_path: PathBuf,
    settings: Mutex<ConsoleSettings>,
    channel: Mutex<Option<Channel>>,
    fleet: Mutex<Fleet>,
    session: Mutex<Option<JoinHandle<()>>>,
    bootstrap: Mutex<Option<String>>,
    embedded: tokio::sync::Mutex<Option<(guardian_server::ServerHandle, u16)>>,
    pub(crate) fallback: Mutex<fallback::Fb>,
    pub(crate) opts: BackendOptions,
    /// A collection over the school network is running.
    pub(crate) collecting: std::sync::atomic::AtomicBool,
    /// The signed-in user.
    pub(crate) user: Mutex<Option<User>>,
    /// The password of this session's own sign-in (never written), so that
    /// enabling fallback right after can make the local verifier.
    pub(crate) login_secret: Mutex<Option<(i64, Secret)>>,
}

pub(crate) fn lock<T>(m: &Mutex<T>) -> std::sync::MutexGuard<'_, T> {
    match m.lock() {
        Ok(g) => g,
        Err(p) => p.into_inner(),
    }
}

impl Core {
    /// Sends an event without the fallback hooks.
    pub(crate) fn send_event(&self, e: Event) {
        if self.events.send(e).is_ok() {
            (self.repaint)();
        }
    }

    pub(crate) fn emit(&self, e: Event) {
        let hook = match &e {
            Event::Connection(st) => Some(st.clone()),
            Event::LoggedIn(u) => {
                *lock(&self.user) = Some(u.clone());
                fallback::on_user(self, u);
                None
            }
            Event::LoggedOut { .. } => {
                *lock(&self.user) = None;
                *lock(&self.login_secret) = None;
                None
            }
            _ => None,
        };
        self.send_event(e);
        if let Some(st) = hook {
            fallback::on_connection(self, &st);
        }
    }

    pub(crate) fn emit_needs_login(&self) {
        let can_init = lock(&self.bootstrap).is_some();
        self.emit(Event::Connection(ConnState::NeedsLogin { can_init }));
    }

    fn save_settings(&self, s: &ConsoleSettings) {
        if let Err(e) = s.save(&self.settings_path) {
            tracing::warn!("cannot save the console settings: {e}");
            self.emit(Event::Error(format!("Cannot save the settings: {e}")));
        }
    }

    pub(crate) fn token(&self) -> Option<String> {
        lock(&self.settings).token().map(str::to_string)
    }

    pub(crate) fn clear_token(&self) {
        let mut s = lock(&self.settings);
        if s.token().is_some() {
            s.set_token(None);
            let copy = s.clone();
            drop(s);
            self.save_settings(&copy);
        }
    }

    pub(crate) fn save_login(&self, login: &str, token: String) {
        let mut s = lock(&self.settings);
        s.login = Some(login.to_string());
        s.set_token(Some(token));
        let copy = s.clone();
        drop(s);
        self.save_settings(&copy);
    }

    pub(crate) fn set_mode(&self, mode: Mode) {
        let mut s = lock(&self.settings);
        if s.mode.as_ref() != Some(&mode) {
            s.mode = Some(mode);
            s.set_token(None);
            let copy = s.clone();
            drop(s);
            self.save_settings(&copy);
        }
    }

    pub(crate) fn forget_mode(&self) {
        *lock(&self.channel) = None;
        let mut s = lock(&self.settings);
        s.mode = None;
        s.set_token(None);
        let copy = s.clone();
        drop(s);
        self.save_settings(&copy);
    }

    pub(crate) fn set_channel(&self, c: Channel) {
        *lock(&self.channel) = Some(c);
    }

    pub(crate) fn channel(&self) -> Option<Channel> {
        lock(&self.channel).clone()
    }

    /// The channel with the session token, if signed in.
    pub(crate) fn authed(&self) -> Option<Authed> {
        let ch = self.channel()?;
        let t = self.token()?;
        guardian_client::with_token(ch, &t).ok()
    }

    pub(crate) fn apply(&self, ev: WatchEvent) -> Fleet {
        fallback::on_watch(self, &ev);
        let mut f = lock(&self.fleet);
        f.apply(ev);
        f.clone()
    }

    pub(crate) fn set_profiles(&self, ps: Vec<Profile>) -> Fleet {
        fallback::on_profiles(self, &ps);
        let mut f = lock(&self.fleet);
        f.set_profiles(ps);
        f.clone()
    }

    pub(crate) fn computer_name(&self, id: u64) -> String {
        lock(&self.fleet)
            .computers()
            .into_iter()
            .find(|c| c.id == id)
            .map_or_else(|| format!("computer {id}"), |c| c.name)
    }

    pub(crate) fn profile_name(&self, id: i64) -> Option<String> {
        lock(&self.fleet).profile(id).map(|p| p.name.clone())
    }

    pub(crate) fn reset_fleet(&self) {
        *lock(&self.fleet) = Fleet::default();
    }

    pub(crate) fn bootstrap(&self) -> Option<String> {
        lock(&self.bootstrap).clone()
    }

    pub(crate) fn set_bootstrap(&self, code: Option<String>) {
        *lock(&self.bootstrap) = code;
    }

    /// Starts the connect loop to the remote server again if none is running
    /// (the sign-in screen has none); leaves the fleet and fallback mode alone.
    pub(crate) fn ensure_session(self: &Arc<Self>) {
        let running = lock(&self.session)
            .as_ref()
            .is_some_and(|h| !h.is_finished());
        if running {
            return;
        }
        let (server, pin) = match &lock(&self.settings).mode {
            Some(Mode::Remote {
                server,
                cert_sha256,
            }) => (server.clone(), cert_sha256.clone()),
            _ => return,
        };
        let c = self.clone();
        self.replace_session(tokio::spawn(conn::run_session(c, server, pin)));
    }

    pub(crate) fn abort_session(&self) {
        if let Some(h) = lock(&self.session).take() {
            h.abort();
        }
    }

    pub(crate) fn replace_session(&self, h: JoinHandle<()>) {
        if let Some(old) = lock(&self.session).replace(h) {
            old.abort();
        }
    }

    /// Drops the current connection and connects to `server`.
    pub(crate) fn start_session(self: &Arc<Self>, server: String, pin: Option<String>) {
        self.abort_session();
        *lock(&self.channel) = None;
        self.reset_fleet();
        let remote = fallback::remote_server(self);
        fallback::session_started(self, remote.as_deref());
        let c = self.clone();
        self.replace_session(tokio::spawn(conn::run_session(c, server, pin)));
    }
}

async fn handle(core: Arc<Core>, a: Action) {
    match a {
        Action::Connect {
            server,
            cert_sha256,
        } => {
            core.set_mode(Mode::Remote {
                server: server.clone(),
                cert_sha256: cert_sha256.clone(),
            });
            core.start_session(server, cert_sha256);
        }
        Action::Login { login, password } => conn::login(core, login, password).await,
        Action::Init {
            bootstrap_code,
            login,
            password,
        } => conn::init(core, bootstrap_code, login, password).await,
        Action::Logout => conn::logout(core).await,
        Action::StartEmbedded { data_dir, port } => start_embedded(core, data_dir, port).await,
        Action::StopEmbedded => {
            core.abort_session();
            stop_embedded(&core).await;
        }
        Action::OpenFirewall => open_firewall(core).await,
        Action::ForgetMode => {
            core.abort_session();
            stop_embedded(&core).await;
            fallback::forget(&core);
            core.forget_mode();
            core.reset_fleet();
            core.emit(Event::Connection(ConnState::Disconnected));
        }
        Action::EnableFallback { code } => fallback::enable(core, code).await,
        Action::FallbackLogin { login, password } => fallback::login(core, login, password).await,
        Action::EnterFallback => fallback::enter(core),
        Action::LeaveFallback => fallback::leave(&core),
        Action::CollectWorksLocal {
            room_id,
            name,
            folder,
        } => works::collect(core, room_id, name, folder).await,
        Action::SetRoomProfile {
            room_id,
            profile_id,
        } if fallback::is_active(&core) => {
            fallback::set_room_profile(core, room_id, profile_id).await;
        }
        Action::Shutdown => {}
        other => actions::run(core, other).await,
    }
}

async fn start_embedded(core: Arc<Core>, data_dir: Option<PathBuf>, port: u16) {
    core.abort_session();
    stop_embedded(&core).await;
    core.emit(Event::Embedded(EmbeddedState::Starting));
    let dir = data_dir.unwrap_or_else(crate::settings::embedded_data_dir);
    let prepared = {
        let dir = dir.clone();
        tokio::task::spawn_blocking(move || embedded::prepare_data_dir(&dir))
            .await
            .unwrap_or_else(|e| Err(e.to_string()))
    };
    let started = match prepared {
        Ok(()) => embedded::start_embedded(&dir, port).await,
        Err(e) => Err(e),
    };
    let handle = match started {
        Ok(h) => h,
        Err(reason) => {
            tracing::error!("embedded server: {reason}");
            core.emit(Event::Embedded(EmbeddedState::Failed { reason }));
            return;
        }
    };
    let pin = handle.cert_sha256().unwrap_or_default();
    tracing::info!("embedded server listening on {}", handle.local_addr());
    core.set_bootstrap(handle.bootstrap_code());
    core.set_mode(Mode::Embedded { port });
    *core.embedded.lock().await = Some((handle, port));
    core.emit(Event::Embedded(EmbeddedState::Running {
        port,
        cert_sha256: pin.clone(),
        started_at: std::time::Instant::now(),
    }));
    #[cfg(windows)]
    if !crate::firewall::rule_exists() {
        core.emit(Event::FirewallBlocked(port));
    }
    core.start_session(format!("https://127.0.0.1:{port}"), Some(pin));
}

async fn stop_embedded(core: &Arc<Core>) {
    let taken = core.embedded.lock().await.take();
    if let Some((h, _)) = taken {
        h.shutdown().await;
        core.emit(Event::Embedded(EmbeddedState::Stopped));
    }
}

async fn open_firewall(core: Arc<Core>) {
    let port = core.embedded.lock().await.as_ref().map(|(_, p)| *p);
    let Some(port) = port else {
        core.emit(Event::Error("The embedded server is not running.".into()));
        return;
    };
    #[cfg(windows)]
    {
        match tokio::task::spawn_blocking(move || crate::firewall::open_firewall(port)).await {
            Ok(Ok(())) => core.emit(Event::Done(format!("Port {port} is open in the firewall"))),
            Ok(Err(e)) => {
                core.emit(Event::Error(e));
                core.emit(Event::FirewallBlocked(port));
            }
            Err(e) => core.emit(Event::Error(e.to_string())),
        }
    }
    #[cfg(not(windows))]
    core.emit(Event::Done(format!(
        "No firewall rule needed on this system (port {port})"
    )));
}

/// Runs `a` so that a panic becomes an error event instead of killing the
/// backend.
async fn guarded(core: Arc<Core>, a: Action) {
    let name = format!("{a:?}")
        .split([' ', '{', '('])
        .next()
        .unwrap_or_default()
        .to_string();
    let r = std::panic::AssertUnwindSafe(handle(core.clone(), a))
        .catch_unwind()
        .await;
    if let Err(p) = r {
        let msg = p
            .downcast_ref::<&str>()
            .map(|s| s.to_string())
            .or_else(|| p.downcast_ref::<String>().cloned())
            .unwrap_or_else(|| "unknown panic".into());
        tracing::error!("panic in {name}: {msg}");
        core.emit(Event::Error(format!("Internal error in {name}: {msg}")));
    }
}

/// The real backend.
pub struct RealBackend {
    actions: mpsc::UnboundedSender<Action>,
    events: Mutex<std::sync::mpsc::Receiver<Event>>,
    done: Mutex<std::sync::mpsc::Receiver<()>>,
}

impl std::fmt::Debug for RealBackend {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("RealBackend")
    }
}

impl RealBackend {
    /// Starts the backend thread. `repaint` is called after every event.
    pub fn start(settings_path: PathBuf, repaint: Repaint) -> RealBackend {
        RealBackend::start_with(settings_path, repaint, BackendOptions::default())
    }

    /// [`RealBackend::start`] with other options (tests).
    pub fn start_with(
        settings_path: PathBuf,
        repaint: Repaint,
        opts: BackendOptions,
    ) -> RealBackend {
        let (atx, mut arx) = mpsc::unbounded_channel::<Action>();
        let (etx, erx) = std::sync::mpsc::channel();
        let (dtx, drx) = std::sync::mpsc::channel();
        let settings = match ConsoleSettings::load(&settings_path) {
            Ok(s) => s,
            Err(e) => {
                tracing::warn!("{e}; starting with empty settings");
                let _ = etx.send(Event::Error(format!("Settings ignored: {e}")));
                ConsoleSettings::default()
            }
        };
        let spawned = std::thread::Builder::new()
            .name("guardian-console-backend".into())
            .spawn(move || {
                let rt = match tokio::runtime::Builder::new_multi_thread()
                    .worker_threads(2)
                    .enable_all()
                    .build()
                {
                    Ok(rt) => rt,
                    Err(e) => {
                        let _ = etx.send(Event::Error(format!("Cannot start: {e}")));
                        let _ = dtx.send(());
                        return;
                    }
                };
                let core = Arc::new(Core {
                    events: etx,
                    repaint,
                    settings_path,
                    settings: Mutex::new(settings),
                    channel: Mutex::new(None),
                    fleet: Mutex::new(Fleet::default()),
                    session: Mutex::new(None),
                    bootstrap: Mutex::new(None),
                    embedded: tokio::sync::Mutex::new(None),
                    fallback: Mutex::new(fallback::Fb::default()),
                    opts,
                    collecting: std::sync::atomic::AtomicBool::new(false),
                    user: Mutex::new(None),
                    login_secret: Mutex::new(None),
                });
                rt.block_on(async {
                    while let Some(a) = arx.recv().await {
                        match a {
                            Action::Shutdown => break,
                            // Connection and server lifecycle run one at a time, in order,
                            // so a Change mode is finished before the next Start.
                            Action::Connect { .. }
                            | Action::Login { .. }
                            | Action::Init { .. }
                            | Action::Logout
                            | Action::StartEmbedded { .. }
                            | Action::StopEmbedded
                            | Action::ForgetMode
                            | Action::OpenFirewall
                            | Action::EnableFallback { .. }
                            | Action::FallbackLogin { .. }
                            | Action::EnterFallback
                            | Action::LeaveFallback => guarded(core.clone(), a).await,
                            other => {
                                tokio::spawn(guarded(core.clone(), other));
                            }
                        }
                    }
                    core.abort_session();
                    stop_embedded(&core).await;
                });
                rt.shutdown_timeout(Duration::from_secs(2));
                let _ = dtx.send(());
            });
        if let Err(e) = spawned {
            tracing::error!("cannot start the backend thread: {e}");
        }
        RealBackend {
            actions: atx,
            events: Mutex::new(erx),
            done: Mutex::new(drx),
        }
    }
}

impl Backend for RealBackend {
    fn send(&self, a: Action) {
        let _ = self.actions.send(a);
    }

    fn poll(&self) -> Vec<Event> {
        lock(&self.events).try_iter().collect()
    }
}

impl Drop for RealBackend {
    fn drop(&mut self) {
        let _ = self.actions.send(Action::Shutdown);
        let _ = lock(&self.done).recv_timeout(Duration::from_secs(5));
    }
}
