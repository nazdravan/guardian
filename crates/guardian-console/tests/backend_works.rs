#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]
//! "Collect works" over the school network: real agents (library), a real
//! server and the console's backend.

mod common;
#[path = "../../guardian-agent/tests/common_local/mod.rs"]
mod common_local;

use std::path::Path;
use std::time::{Duration, SystemTime};

use common::Console;
use common_local::*;
use guardian_console::backend::{Action, Backend, BackendOptions, Event, FallbackState};
use guardian_console::fallback::works::{Report, State, Tally};
use guardian_console::settings::ConsoleSettings;
use guardian_platform::UserSession;
use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::{Empty, IdRequest};
use guardian_server::testing::{ADMIN_PASSWORD, TEACHER_PASSWORD, req};

fn elev(name: &str) -> Option<UserSession> {
    Some(UserSession {
        id: "1".into(),
        user: name.into(),
        uid: None,
        env: vec![],
    })
}

fn console(udp: Vec<std::net::SocketAddr>) -> Console {
    Console::at_with(
        tempfile::tempdir().unwrap(),
        BackendOptions {
            fallback_broadcast: Some(udp),
            fallback_sweep_every: Duration::from_millis(500),
        },
    )
}

async fn collect(c: &Console, room_id: i64, folder: &Path) -> Result<Report, String> {
    c.b.send(Action::CollectWorksLocal {
        room_id,
        name: "Sala 1".into(),
        folder: folder.to_path_buf(),
    });
    let evs = c
        .until_within(
            Duration::from_secs(30),
            |e| matches!(e, Event::Works(r) if !r.running) || matches!(e, Event::Error(_)),
            "the works",
        )
        .await;
    match evs.into_iter().last() {
        Some(Event::Works(r)) => Ok(r),
        Some(Event::Error(e)) => Err(e),
        _ => unreachable!(),
    }
}

fn tally(r: &Report, id: u64) -> Tally {
    match &r.computers.iter().find(|x| x.id == id).unwrap().state {
        State::Done { tally, .. } => tally.clone(),
        other => panic!("{other:?}"),
    }
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn an_admin_collects_a_room_and_only_what_changed() {
    let w = world().await;
    let extra = extra_agent(&w).await;
    let (d1, d2) = (tempfile::tempdir().unwrap(), tempfile::tempdir().unwrap());
    let big: Vec<u8> = (0..1_000_003u32).map(|i| (i % 249) as u8).collect();
    std::fs::create_dir(d1.path().join("Info")).unwrap();
    std::fs::write(d1.path().join("Info/Temă.odt"), &big).unwrap();
    std::fs::write(d1.path().join("b.txt"), "one").unwrap();
    std::fs::write(d2.path().join("c.txt"), "two").unwrap();
    w.f.set_documents(Some(d1.path().into()));
    w.f.set_session(elev("ana"));
    extra.f.set_documents(Some(d2.path().into()));
    extra.f.set_session(elev("ion"));
    let a1 = started_with(&w, opts_with_listener(&w.paths, &w.f)).await;
    let a2 = started_with(&w, opts_with_listener(&extra.paths, &extra.f)).await;
    let udp = vec![a1.local_addrs().unwrap().1, a2.local_addrs().unwrap().1];
    let c = console(udp);
    c.login(w.server(), "admin", ADMIN_PASSWORD).await;
    c.fleet_where(|f| f.rooms().first().is_some_and(|r| r.online == 2))
        .await;
    let out = tempfile::tempdir().unwrap();

    // The console was never registered: an admin's does it by itself.
    let r = collect(&c, w.room, out.path()).await.unwrap();
    assert_eq!(tally(&r, w.computer_id).copied, 2, "{r:?}");
    assert_eq!(tally(&r, extra.id).copied, 1, "{r:?}");
    assert_eq!(r.folder, out.path().join("Sala 1"));
    let find = |user: &str, file: &str| {
        std::fs::read_dir(&r.folder)
            .unwrap()
            .map(|e| e.unwrap().path().join(user).join(file))
            .find(|p| p.is_file())
            .unwrap_or_else(|| panic!("{user}/{file} was not saved"))
    };
    let tema = find("ana", "Info/Temă.odt");
    assert_eq!(std::fs::read(&tema).unwrap(), big);
    assert_eq!(std::fs::read(find("ion", "c.txt")).unwrap(), b"two");
    assert_eq!(
        ConsoleSettings::load(&c.path).unwrap().works_dir.as_deref(),
        Some(out.path())
    );

    // Again: one file is newer there, one was corrected here.
    let later = SystemTime::now() + Duration::from_secs(60);
    let set = |p: &Path, text: &str| {
        std::fs::write(p, text).unwrap();
        let f = std::fs::File::options().write(true).open(p).unwrap();
        f.set_modified(later).unwrap();
    };
    set(&d1.path().join("b.txt"), "one, longer");
    set(&tema, "marked: 10");
    let r = collect(&c, w.room, out.path()).await.unwrap();
    let t = tally(&r, w.computer_id);
    assert_eq!((t.copied, t.kept, t.unchanged, t.failed), (1, 1, 0, 0));
    assert_eq!(tally(&r, extra.id).unchanged, 1);
    assert_eq!(std::fs::read(find("ana", "b.txt")).unwrap(), b"one, longer");
    assert_eq!(std::fs::read(&tema).unwrap(), b"marked: 10");

    // Nobody signed in on one, the other gone.
    w.f.set_session(None);
    a2.shutdown().await;
    let r = collect(&c, w.room, out.path()).await.unwrap();
    let states: Vec<&State> = r.computers.iter().map(|x| &x.state).collect();
    assert!(
        states
            .iter()
            .any(|s| matches!(s, State::Failed(m) if m == "Nobody is signed in.")),
        "{states:?}"
    );
    assert!(
        states
            .iter()
            .any(|s| matches!(s, State::Failed(m) if m.starts_with("No answer"))),
        "{states:?}"
    );

    // Revoked on the server: an admin's console registers again.
    w.f.set_session(elev("ana"));
    let mut a = AdminClient::new(w.server().grpc().await);
    let all = a
        .list_consoles(req(&w.admin, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .consoles;
    for x in all {
        a.revoke_console(req(&w.admin, IdRequest { id: x.id }))
            .await
            .unwrap();
    }
    let r = collect(&c, w.room, out.path()).await.unwrap();
    assert_eq!(tally(&r, w.computer_id).unchanged, 1, "{r:?}");
    a1.shutdown().await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn a_teacher_needs_a_code_once_and_works_offline_too() {
    let mut w = world().await;
    let docs = tempfile::tempdir().unwrap();
    std::fs::write(docs.path().join("a.txt"), "a").unwrap();
    w.f.set_documents(Some(docs.path().into()));
    w.f.set_session(elev("ana"));
    let h = started_with(&w, opts_with_listener(&w.paths, &w.f)).await;
    let c = console(vec![h.local_addrs().unwrap().1]);
    c.login(w.server(), "prof", TEACHER_PASSWORD).await;
    c.fleet_where(|f| f.profiles().len() >= 2 && f.any_online())
        .await;
    let out = tempfile::tempdir().unwrap();
    let e = collect(&c, w.room, out.path()).await.unwrap_err();
    assert!(e.contains("console code"), "{e}");
    let code = w
        .admin_client()
        .await
        .create_enroll_code(req(
            &w.admin,
            guardian_proto::v1::CreateEnrollCodeRequest {
                kind: guardian_proto::v1::EnrollCodeKind::EnrollConsole as i32,
                room_id: 0,
                max_uses: 1,
                ttl_seconds: 0,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .code;
    c.b.send(Action::EnableFallback { code: Some(code) });
    c.until(|e| matches!(e, Event::FallbackEnabled(Some(_))), "enabled")
        .await;
    let e = collect(&c, w.room + 50, out.path()).await.unwrap_err();
    assert_eq!(e, "You may not control this room.");

    w.stop_server().await;
    c.until(
        |e| matches!(e, Event::Fallback(FallbackState::Available)),
        "fallback available",
    )
    .await;
    c.b.send(Action::EnterFallback);
    c.until(
        |e| matches!(e, Event::Fallback(FallbackState::Active { .. })),
        "fallback active",
    )
    .await;
    let r = collect(&c, w.room, out.path()).await.unwrap();
    assert_eq!(tally(&r, w.computer_id).copied, 1);
    h.shutdown().await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn the_embedded_server_collects_too() {
    use guardian_agent::config::AgentPaths;
    use guardian_agent::{enroll, run};
    use guardian_console::backend::ConnState;
    use guardian_console::embedded::EmbeddedState;
    use guardian_console::settings::Secret;
    use guardian_core::enforce::Os;
    use guardian_platform::fake::FakePlatform;

    let free = |udp: bool| {
        let any = "127.0.0.1:0";
        if udp {
            std::net::UdpSocket::bind(any).unwrap().local_addr()
        } else {
            std::net::TcpListener::bind(any).unwrap().local_addr()
        }
        .unwrap()
    };
    let port = free(false).port();
    // The console is told where to look before the agent exists.
    let udp = free(true);
    let d = tempfile::tempdir().unwrap();
    let c = console(vec![udp]);
    c.b.send(Action::StartEmbedded {
        data_dir: Some(d.path().join("server")),
        port,
    });
    let evs = c
        .until(
            |e| matches!(e, Event::Embedded(EmbeddedState::Running { .. })),
            "the embedded server",
        )
        .await;
    let Some(Event::Embedded(EmbeddedState::Running { cert_sha256, .. })) = evs.last() else {
        unreachable!()
    };
    let pin = cert_sha256.clone();
    c.until(
        |e| {
            matches!(
                e,
                Event::Connection(ConnState::NeedsLogin { can_init: true })
            )
        },
        "first-admin prompt",
    )
    .await;
    c.b.send(Action::Init {
        bootstrap_code: String::new(),
        login: "admin".into(),
        password: Secret::new("admin-password-1"),
    });
    c.until(|e| matches!(e, Event::LoggedIn(_)), "logged in")
        .await;
    c.b.send(Action::CreateRoom {
        name: "Sala 1".into(),
    });
    let room = c.fleet_where(|f| f.rooms().len() == 1).await.rooms()[0].id;
    c.b.send(Action::CreateAgentCode {
        room_id: room,
        max_uses: 1,
        ttl_seconds: 600,
    });
    let evs = c.until(|e| matches!(e, Event::Code(_)), "a code").await;
    let Some(Event::Code(code)) = evs.last() else {
        unreachable!()
    };
    let f = FakePlatform::new(Os::Windows);
    std::fs::create_dir(d.path().join("docs")).unwrap();
    std::fs::write(d.path().join("docs/a.txt"), "a").unwrap();
    f.set_documents(Some(d.path().join("docs")));
    f.set_session(elev("ana"));
    let paths = AgentPaths::under(&d.path().join("agent"));
    let url = format!("wss://127.0.0.1:{port}");
    let id = enroll(&paths, &url, Some(&pin), &code.code, &*f)
        .await
        .unwrap();
    let mut o = opts_with_listener(&paths, &f);
    if let Some(l) = o.local.as_mut() {
        l.udp = udp;
    }
    let h = run(o).await.unwrap();
    c.fleet_where(|f| f.any_online()).await;
    let r = collect(&c, room, &d.path().join("out")).await.unwrap();
    assert_eq!(tally(&r, id).copied, 1, "{r:?}");
    // Local fallback stays a matter of remote servers.
    assert!(
        !c.seen
            .lock()
            .unwrap()
            .iter()
            .any(|e| matches!(e, Event::FallbackEnabled(Some(_))))
    );
    h.shutdown().await;
}
