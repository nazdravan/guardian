//! The server's own update: the helper against a local "GitHub" and a fake
//! service, the database around it, and the `UpdateServer` call.
#![cfg(target_os = "linux")]
#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use std::cell::{Cell, RefCell};
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::time::Duration;

use ed25519_dalek::{Signer, SigningKey};
use guardian_core::update::Version;
use guardian_proto::v1::ServerUpdateState as State;
use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::{Empty, UpdateServerRequest};
use guardian_server::self_update::*;
use guardian_server::testing::{TestServer, req};
use sha2::Digest;

const OLD: Version = Version(3, 0, 7);
const NEW: Version = Version(3, 0, 8);

struct Env {
    dir: tempfile::TempDir,
    o: HelperOptions,
    key: SigningKey,
}

impl Env {
    fn bin(&self, n: &str) -> PathBuf {
        self.dir.path().join("bin").join(n)
    }
    fn text(&self, n: &str) -> String {
        std::fs::read_to_string(self.bin(n)).unwrap()
    }
    fn data(&self) -> &Path {
        &self.o.data_dir
    }
    fn ask(&self, id: u64, v: Version) {
        std::fs::write(self.data().join("update/request"), format!("{id} {v}\n")).unwrap();
    }
    fn status(&self) -> Status {
        read_status(&self.o.state_dir).unwrap()
    }
    /// Only the two programs are left in the install directory.
    fn clean(&self) {
        let mut n: Vec<_> = std::fs::read_dir(self.dir.path().join("bin"))
            .unwrap()
            .map(|e| e.unwrap().file_name().into_string().unwrap())
            .collect();
        n.sort();
        assert_eq!(n, ["guardian-cli", "guardian-server"]);
    }
}

async fn assets(files: HashMap<String, Vec<u8>>) -> String {
    let app = axum::Router::new().fallback(move |uri: axum::http::Uri| {
        let body = files.get(uri.path().trim_start_matches('/')).cloned();
        async move { body.ok_or(axum::http::StatusCode::NOT_FOUND) }
    });
    let l = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = l.local_addr().unwrap();
    tokio::spawn(async move { axum::serve(l, app).await });
    format!("http://{addr}")
}

async fn env(tamper: bool) -> Env {
    let key = SigningKey::from_bytes(&[9; 32]);
    let mut manifest = format!("guardian-server-update 1\nversion {NEW}\n");
    let mut files = HashMap::new();
    for n in ["guardian-server", "guardian-cli"] {
        let body = format!("new {n}").into_bytes();
        manifest += &format!(
            "file linux-x86_64 {n} {} {} {n}-linux-x86_64\n",
            hex::encode(sha2::Sha256::digest(&body)),
            body.len()
        );
        let served = if tamper {
            format!("bad {n}").into_bytes()
        } else {
            body
        };
        files.insert(format!("{NEW}/{n}-linux-x86_64"), served);
    }
    let sig = key.sign(manifest.as_bytes()).to_bytes().to_vec();
    files.insert(format!("{NEW}/server-update.txt"), manifest.into_bytes());
    files.insert(format!("{NEW}/server-update.txt.sig"), sig);
    let dir = tempfile::tempdir().unwrap();
    for d in ["bin", "data/update", "state"] {
        std::fs::create_dir_all(dir.path().join(d)).unwrap();
    }
    std::fs::write(dir.path().join("bin/guardian-server"), "old server").unwrap();
    std::fs::write(dir.path().join("bin/guardian-cli"), "old cli").unwrap();
    std::fs::write(dir.path().join("data/guardian.db"), "old db").unwrap();
    let o = HelperOptions {
        data_dir: dir.path().join("data"),
        state_dir: dir.path().join("state"),
        install_dir: dir.path().join("bin"),
        base_url: Some(assets(files).await),
        key: key.verifying_key().to_bytes(),
        current: OLD,
        ready_within: Duration::from_millis(600),
        stable_for: Duration::from_millis(80),
        download_timeout: Duration::from_secs(5),
    };
    Env { dir, o, key }
}

/// A service whose program "runs" by what the installed file says: the old one
/// always starts, the new one as `new_works` says.
struct Fake<'a> {
    e: &'a Env,
    new_works: bool,
    /// The new version's process dies and is started again all the time.
    crash_loop: bool,
    pid: Cell<u32>,
    restarts: RefCell<Vec<String>>,
}

impl<'a> Fake<'a> {
    fn new(e: &'a Env, new_works: bool) -> Fake<'a> {
        Fake {
            e,
            new_works,
            crash_loop: false,
            pid: Cell::new(100),
            restarts: RefCell::default(),
        }
    }
}

impl Service for Fake<'_> {
    fn restart(&self) -> Result<(), String> {
        self.pid.set(self.pid.get() + 1);
        let program = self.e.text("guardian-server");
        self.restarts.borrow_mut().push(program.clone());
        let new = program.starts_with("new");
        let version = if new { NEW } else { OLD };
        let (data, state) = (&self.e.o.data_dir, &self.e.o.state_dir);
        before_open(data, state, &version.to_string())?;
        if new {
            std::fs::write(data.join("guardian.db"), "migrated db").unwrap();
        }
        if !new || self.new_works {
            let ready = format!("{version} {}\n", self.pid.get());
            std::fs::write(data.join("update/ready"), ready).unwrap();
        }
        Ok(())
    }
    fn main_pid(&self) -> Option<u32> {
        if self.crash_loop && self.e.text("guardian-server").starts_with("new") {
            self.pid.set(self.pid.get() + 1);
        }
        Some(self.pid.get())
    }
}

fn db(e: &Env) -> String {
    std::fs::read_to_string(e.data().join("guardian.db")).unwrap()
}

#[tokio::test]
async fn installs_a_signed_release_once() {
    let e = env(false).await;
    let s = Fake::new(&e, true);
    run_helper(&e.o, &s).await.unwrap();
    assert!(read_status(&e.o.state_dir).is_none(), "nothing asked for");
    e.ask(1, NEW);
    run_helper(&e.o, &s).await.unwrap();
    let st = e.status();
    assert_eq!(
        (st.state, st.from, st.to),
        (State::ServerUpdateDone, OLD, NEW)
    );
    assert_eq!(e.text("guardian-server"), "new guardian-server");
    assert_eq!(e.text("guardian-cli"), "new guardian-cli");
    e.clean();
    assert_eq!(db(&e), "migrated db");
    let saved = e.data().join("update/before-1.db");
    assert_eq!(std::fs::read_to_string(saved).unwrap(), "old db");
    // The same request again (a reboot) does nothing.
    run_helper(&e.o, &s).await.unwrap();
    assert_eq!(s.restarts.borrow().len(), 1);
}

#[tokio::test]
async fn a_version_that_does_not_start_is_undone_with_its_database() {
    for crash_loop in [false, true] {
        let e = env(false).await;
        std::fs::write(e.data().join("guardian.db-wal"), "old wal").unwrap();
        let mut s = Fake::new(&e, false);
        s.crash_loop = crash_loop;
        e.ask(1, NEW);
        run_helper(&e.o, &s).await.unwrap();
        let st = e.status();
        assert_eq!(st.state, State::ServerUpdateRolledBack);
        let why = if crash_loop {
            "keeps stopping"
        } else {
            "did not start in time"
        };
        assert!(st.error.contains(why), "{}", st.error);
        assert_eq!(e.text("guardian-server"), "old server");
        assert_eq!(e.text("guardian-cli"), "old cli");
        e.clean();
        assert_eq!(db(&e), "old db");
        let wal = std::fs::read_to_string(e.data().join("guardian.db-wal")).unwrap();
        assert_eq!(wal, "old wal");
        // Starting again does not restore twice.
        std::fs::write(e.data().join("guardian.db"), "later").unwrap();
        before_open(e.data(), &e.o.state_dir, "3.0.7").unwrap();
        assert_eq!(db(&e), "later");
    }
}

#[tokio::test]
async fn refuses_old_versions_other_keys_and_changed_files() {
    let e = env(true).await;
    let s = Fake::new(&e, true);
    e.ask(1, NEW);
    run_helper(&e.o, &s).await.unwrap();
    assert_eq!(e.status().state, State::ServerUpdateFailed);
    assert!(e.status().error.contains("does not match"));
    e.ask(2, Version(3, 0, 6));
    run_helper(&e.o, &s).await.unwrap();
    assert!(e.status().error.contains("already runs"));
    let mut e = env(false).await;
    e.key = SigningKey::from_bytes(&[8; 32]);
    e.o.key = e.key.verifying_key().to_bytes();
    let s2 = Fake::new(&e, true);
    e.ask(3, NEW);
    run_helper(&e.o, &s2).await.unwrap();
    assert!(e.status().error.contains("signature"));
    assert_eq!(e.text("guardian-server"), "old server");
    e.clean();
    assert!(s.restarts.borrow().is_empty() && s2.restarts.borrow().is_empty());
    // A request that is a link or nonsense is ignored.
    let r = e.data().join("update/request");
    std::fs::write(&r, "9 ../../etc\n").unwrap();
    run_helper(&e.o, &s2).await.unwrap();
    std::fs::remove_file(&r).unwrap();
    std::fs::write(e.data().join("other"), format!("9 {NEW}\n")).unwrap();
    std::os::unix::fs::symlink(e.data().join("other"), &r).unwrap();
    run_helper(&e.o, &s2).await.unwrap();
    assert_eq!(e.status().id, 3);
}

#[tokio::test]
async fn an_interrupted_update_is_finished_or_undone_at_boot() {
    // Power lost after the programs were replaced: the new version runs.
    let e = env(false).await;
    let starting = Status {
        id: 1,
        state: State::ServerUpdateStarting,
        from: OLD,
        to: NEW,
        at: 0,
        error: String::new(),
    };
    for n in ["guardian-server", "guardian-cli"] {
        std::fs::rename(e.bin(n), e.bin(&format!("{n}.old"))).unwrap();
        std::fs::write(e.bin(n), format!("new {n}")).unwrap();
    }
    write_status(&e.o.state_dir, &starting).unwrap();
    let s = Fake::new(&e, true);
    s.restart().unwrap();
    run_helper(&e.o, &s).await.unwrap();
    assert_eq!(e.status().state, State::ServerUpdateDone);
    e.clean();

    // Lost between the two renames: the old server runs, its command line is new.
    let e = env(false).await;
    std::fs::rename(e.bin("guardian-cli"), e.bin("guardian-cli.old")).unwrap();
    std::fs::write(e.bin("guardian-cli"), "new cli").unwrap();
    std::fs::hard_link(e.bin("guardian-server"), e.bin("guardian-server.old")).unwrap();
    std::fs::write(e.bin("guardian-server.new"), "new server").unwrap();
    write_status(&e.o.state_dir, &starting).unwrap();
    let s = Fake::new(&e, true);
    s.restart().unwrap();
    run_helper(&e.o, &s).await.unwrap();
    assert_eq!(e.status().state, State::ServerUpdateFailed);
    assert_eq!(e.text("guardian-cli"), "old cli");
    assert_eq!(e.text("guardian-server"), "old server");
    e.clean();

    // Lost while downloading.
    let mut d = starting.clone();
    d.state = State::ServerUpdateDownloading;
    write_status(&e.o.state_dir, &d).unwrap();
    run_helper(&e.o, &s).await.unwrap();
    assert_eq!(e.status().state, State::ServerUpdateFailed);
}

#[tokio::test]
async fn admins_ask_for_the_update() {
    let state = tempfile::tempdir().unwrap();
    let dir = state.path().to_path_buf();
    let s = TestServer::start_with(|c| c.update_state_dir = Some(dir.clone())).await;
    let admin = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let ask = |v: &str| UpdateServerRequest { version: v.into() };
    let i = a.get_agent_update(req(&admin, Empty {})).await.unwrap();
    let i = i.into_inner().server.unwrap();
    assert!(i.supported && i.version == SERVER_VERSION);
    assert_eq!(i.state(), State::ServerUpdateNone);
    for bad in ["x", "3.0.0"] {
        assert!(a.update_server(req(&admin, ask(bad))).await.is_err());
    }
    let teacher = s.teacher_token("prof", &[]).await;
    let e = a.update_server(req(&teacher, ask("99.0.0"))).await;
    assert_eq!(e.unwrap_err().code(), tonic::Code::PermissionDenied);
    let i = a.update_server(req(&admin, ask("99.0.0"))).await.unwrap();
    let i = i.into_inner().server.unwrap();
    assert_eq!(i.state(), State::ServerUpdateRequested);
    assert_eq!(i.target, "99.0.0");
    // One at a time.
    let e = a.update_server(req(&admin, ask("99.0.1"))).await;
    assert_eq!(e.unwrap_err().code(), tonic::Code::FailedPrecondition);

    let plain = TestServer::start().await;
    let admin = plain.admin_token().await;
    let mut a = AdminClient::new(plain.grpc().await);
    let e = a.update_server(req(&admin, ask("99.0.0"))).await;
    assert!(e.unwrap_err().message().contains("install command"));
}
