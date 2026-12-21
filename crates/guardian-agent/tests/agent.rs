#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use std::sync::Arc;
use std::time::{Duration, Instant};

use guardian_agent::config::{AgentConfig, AgentPaths};
use guardian_agent::engine::EngineConfig;
use guardian_agent::store::load_state;
use guardian_agent::{AgentHandle, AgentOptions, enroll, run};
use guardian_core::enforce::Os;
use guardian_platform::fake::FakePlatform;
use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::{
    AgentState, Command, CommandEnvelope, ComputerIdRequest, CreateEnrollCodeRequest,
    CreateRoomRequest, Empty, EnrollCodeKind, MessageCmd, ResultStatus, ServerFrame, command,
    server_frame,
};
use guardian_server::hub::HubEvent;
use guardian_server::testing::{TestServer, req};

fn engine_cfg() -> EngineConfig {
    EngineConfig {
        reconcile_every: Duration::from_millis(200),
        fallback_poll: Duration::from_millis(50),
        retry_events_every: Duration::from_millis(300),
    }
}

fn opts(paths: &AgentPaths, f: &Arc<FakePlatform>) -> AgentOptions {
    AgentOptions {
        paths: paths.clone(),
        platform: f.clone(),
        engine: engine_cfg(),
        backoff_min: Duration::from_millis(100),
        worker: None,
        offline_after: guardian_core::local::OFFLINE_AFTER,
        local: None,
        rclone: None,
        update: None,
    }
}

async fn until(within: Duration, mut f: impl FnMut() -> bool) -> bool {
    let end = Instant::now() + within;
    while Instant::now() < end {
        if f() {
            return true;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    f()
}

fn base_url(s: &TestServer) -> String {
    s.ws_url().trim_end_matches("/agent/ws").to_string()
}

/// Server with a room whose profile ("Lecție") blacklists game.exe; an enrolled agent dir.
async fn setup() -> (
    TestServer,
    String,
    tempfile::TempDir,
    AgentPaths,
    Arc<FakePlatform>,
    u64,
) {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let room = a
        .create_room(req(&t, CreateRoomRequest { name: "R".into() }))
        .await
        .unwrap()
        .into_inner();
    let mut lesson = a
        .list_profiles(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .profiles
        .into_iter()
        .find(|p| p.name == "Lecție")
        .unwrap();
    lesson.apps = vec!["game.exe".into()];
    a.update_profile(req(&t, lesson)).await.unwrap();
    let code = a
        .create_enroll_code(req(
            &t,
            CreateEnrollCodeRequest {
                kind: EnrollCodeKind::EnrollAgent as i32,
                room_id: room.id,
                max_uses: 1,
                ttl_seconds: 0,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .code;
    let dir = tempfile::tempdir().unwrap();
    let paths = AgentPaths::under(dir.path());
    let f = FakePlatform::new(Os::Windows);
    let id = enroll(&paths, &base_url(&s), s.pin().as_deref(), &code, &*f)
        .await
        .unwrap();
    (s, t, dir, paths, f, id)
}

async fn online(h: &AgentHandle) {
    assert!(
        until(Duration::from_secs(5), || h.status().online).await,
        "agent never came online"
    );
}

#[tokio::test]
async fn enrolled_agent_applies_room_profile_and_kills() {
    let (s, _t, _d, paths, f, _id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(
        until(Duration::from_secs(2), || h.status().profile_name
            == "Lecție"
            && h.status().state_version > 0)
        .await
    );
    let game = f.spawn("game.exe", r"C:\g\game.exe");
    assert!(until(Duration::from_secs(1), || !f.is_running(game)).await);
    let saved = load_state(&paths.state()).unwrap();
    assert_eq!(saved.state.unwrap().version, h.status().state_version);
    h.shutdown().await;
    drop(s);
}

#[tokio::test]
async fn closed_programs_reach_the_server_with_their_user() {
    use guardian_proto::v1::ListKillsRequest;
    use guardian_proto::v1::control_client::ControlClient;
    let (s, t, _d, paths, f, id) = setup().await;
    f.set_user(0, "elev");
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(
        until(Duration::from_secs(2), || h.status().profile_name
            == "Lecție")
        .await
    );
    // Three kills in a row are one start (kills.rs SAME_START_GAP_MS).
    for _ in 0..3 {
        let game = f.spawn("game.exe", r"C:\g\game.exe");
        assert!(until(Duration::from_secs(1), || !f.is_running(game)).await);
    }
    let mut c = ControlClient::new(s.grpc().await);
    let mut total = 0;
    let end = Instant::now() + Duration::from_secs(10);
    while Instant::now() < end && total < 1 {
        let rows = c
            .list_kills(req(
                &t,
                ListKillsRequest {
                    computer_id: id,
                    ..Default::default()
                },
            ))
            .await
            .unwrap()
            .into_inner()
            .kills;
        assert!(
            rows.iter()
                .all(|k| k.name == "game.exe" && k.user == "elev")
        );
        total = rows.iter().map(|k| k.count).sum::<u32>();
        tokio::time::sleep(Duration::from_millis(100)).await;
    }
    assert_eq!(total, 1);
    // Acked: the journal on disk empties.
    let log = || guardian_agent::kills::KillLog::load(&paths.kills(), id).pending();
    assert!(
        until(Duration::from_secs(8), || log() == 0).await,
        "kills.pb still holds entries"
    );
    h.shutdown().await;
}

#[tokio::test]
async fn kills_made_offline_are_sent_when_the_server_is_back() {
    use guardian_proto::v1::ListKillsRequest;
    use guardian_proto::v1::control_client::ControlClient;
    let (s, t, _d, paths, f, id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(until(Duration::from_secs(2), || h.status().state_version > 0).await);
    h.shutdown().await;
    let stopped = s.stop().await;
    // Offline: the agent kills and keeps the entry on disk.
    let h = run(opts(&paths, &f)).await.unwrap();
    let game = f.spawn("game.exe", r"C:\g\game.exe");
    assert!(until(Duration::from_secs(1), || !f.is_running(game)).await);
    h.shutdown().await;
    assert_eq!(
        guardian_agent::kills::KillLog::load(&paths.kills(), id).pending(),
        1
    );
    // Back online with the same server.
    let s = stopped.start().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    let mut c = ControlClient::new(s.grpc().await);
    let mut rows = Vec::new();
    let end = Instant::now() + Duration::from_secs(5);
    while Instant::now() < end && rows.is_empty() {
        rows = c
            .list_kills(req(
                &t,
                ListKillsRequest {
                    computer_id: id,
                    ..Default::default()
                },
            ))
            .await
            .unwrap()
            .into_inner()
            .kills;
        tokio::time::sleep(Duration::from_millis(100)).await;
    }
    assert_eq!(rows.len(), 1);
    assert_eq!(
        (rows[0].name.as_str(), rows[0].user.as_str(), rows[0].count),
        ("game.exe", "", 1)
    );
    h.shutdown().await;
}

#[tokio::test]
async fn boots_offline_with_saved_state() {
    let (s, _t, _d, paths, f, _id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(until(Duration::from_secs(2), || h.status().state_version > 0).await);
    h.shutdown().await;
    let TestServer { handle, .. } = s;
    handle.shutdown().await;
    // The server is gone; the agent restarts from its files.
    let f2 = FakePlatform::new(Os::Windows);
    let h = run(opts(&paths, &f2)).await.unwrap();
    let game = f2.spawn("game.exe", r"C:\g\game.exe");
    assert!(until(Duration::from_secs(1), || !f2.is_running(game)).await);
    assert!(!h.status().online);
    h.shutdown().await;
}

#[tokio::test]
async fn first_boot_without_server_uses_default_lesson() {
    let dir = tempfile::tempdir().unwrap();
    let paths = AgentPaths::under(dir.path());
    AgentConfig {
        server: "ws://127.0.0.1:1".into(),
        cert_sha256: None,
        computer_id: Some(1),
        local_port: None,
    }
    .save(&paths.config)
    .unwrap();
    let f = FakePlatform::new(Os::Windows);
    let game = f.spawn("game.exe", r"C:\g\game.exe");
    let h = run(opts(&paths, &f)).await.unwrap();
    tokio::time::sleep(Duration::from_millis(400)).await;
    let st = h.status();
    assert_eq!((st.profile_name.as_str(), st.online), ("Lecție", false));
    assert!(f.is_running(game));
    h.shutdown().await;
}

#[tokio::test]
async fn not_enrolled_is_an_error() {
    let dir = tempfile::tempdir().unwrap();
    let paths = AgentPaths::under(dir.path());
    let f = FakePlatform::new(Os::Windows);
    assert!(run(opts(&paths, &f)).await.is_err());
}

#[tokio::test]
async fn older_state_is_ignored() {
    let (s, _t, _d, paths, f, id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(until(Duration::from_secs(2), || h.status().state_version > 0).await);
    let (v, prof) = (h.status().state_version, h.status().profile_id);
    let push = |version: u64| ServerFrame {
        msg: Some(server_frame::Msg::State(AgentState {
            version,
            effective_profile_id: 1,
            profiles: vec![guardian_proto::v1::Profile {
                id: 1,
                name: "Liber".into(),
                mode: guardian_proto::v1::Mode::Free as i32,
                apps: vec![],
            }],
            room_id: 0,
            exception_profile_id: 0,
            power_off: false,
        })),
    };
    s.handle.state().hub.send(id, push(v - 1));
    tokio::time::sleep(Duration::from_millis(300)).await;
    assert_eq!(h.status().profile_id, prof);
    s.handle.state().hub.send(id, push(v + 1));
    assert!(until(Duration::from_secs(1), || h.status().profile_id == 1).await);
    assert_eq!(h.status().state_version, v + 1);
    h.shutdown().await;
}

#[tokio::test]
async fn resent_command_is_answered_once() {
    let (s, _t, _d, paths, f, id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    let db = &s.handle.state().db;
    let env = CommandEnvelope {
        id: uuid_like(),
        expires_at_unix: guardian_server::db::now_unix() + 600,
        command: Some(Command {
            kind: Some(command::Kind::Message(MessageCmd {
                title: String::new(),
                text: "x".into(),
            })),
        }),
    };
    guardian_server::db::commands::create(db, &env, 1, &[(id, ResultStatus::ResultDelivered)])
        .await
        .unwrap();
    let mut events = s.handle.state().hub.events();
    let frame = || ServerFrame {
        msg: Some(server_frame::Msg::Command(env.clone())),
    };
    s.handle.state().hub.send(id, frame());
    s.handle.state().hub.send(id, frame());
    let mut answers = 0;
    let end = Instant::now() + Duration::from_millis(800);
    while Instant::now() < end {
        if let Ok(Ok(HubEvent::CommandResult {
            command_id, status, ..
        })) = tokio::time::timeout(Duration::from_millis(100), events.recv()).await
            && command_id.to_string() == env.id
        {
            assert_eq!(status, ResultStatus::ResultUnsupported);
            answers += 1;
        }
    }
    assert_eq!(answers, 1);
    // After a restart the id is still remembered.
    h.shutdown().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    s.handle.state().hub.send(id, frame());
    let end = Instant::now() + Duration::from_millis(500);
    while Instant::now() < end {
        if let Ok(Ok(HubEvent::CommandResult { command_id, .. })) =
            tokio::time::timeout(Duration::from_millis(100), events.recv()).await
        {
            assert_ne!(command_id.to_string(), env.id, "answered twice");
        }
    }
    h.shutdown().await;
}

fn uuid_like() -> String {
    let b = guardian_core::random::random_bytes::<16>();
    let h: String = b.iter().map(|x| format!("{x:02x}")).collect();
    format!(
        "{}-{}-4{}-a{}-{}",
        &h[0..8],
        &h[8..12],
        &h[13..16],
        &h[17..20],
        &h[20..32]
    )
}

#[tokio::test]
async fn revoked_agent_keeps_last_policy() {
    let (s, t, _d, paths, f, id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(until(Duration::from_secs(2), || h.status().state_version > 0).await);
    AdminClient::new(s.grpc().await)
        .revoke_computer(req(&t, ComputerIdRequest { id }))
        .await
        .unwrap();
    assert!(until(Duration::from_secs(3), || h.status().revoked).await);
    let game = f.spawn("game.exe", r"C:\g\game.exe");
    assert!(until(Duration::from_secs(1), || !f.is_running(game)).await);
    h.shutdown().await;
}

fn old_exam_state(computer_id: u64) -> guardian_proto::v1::StoredState {
    guardian_proto::v1::StoredState {
        state: Some(AgentState {
            version: 1_000_000,
            effective_profile_id: 9,
            room_id: 0,
            profiles: vec![guardian_proto::v1::Profile {
                id: 9,
                name: "Old exam".into(),
                mode: guardian_proto::v1::Mode::Whitelist as i32,
                apps: vec![],
            }],
            exception_profile_id: 0,
            power_off: false,
        }),
        computer_id,
        ..Default::default()
    }
}

#[tokio::test]
async fn state_saved_for_another_enrollment_is_discarded() {
    let (_s, _t, _d, paths, f, id) = setup().await;
    guardian_agent::store::save_state(&paths.state(), &old_exam_state(id + 1)).unwrap();
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(
        until(Duration::from_secs(2), || h.status().profile_name
            == "Lecție"
            && h.status().state_version < 1_000_000)
        .await,
        "the old enrollment's state still applies: {:?}",
        h.status()
    );
    h.shutdown().await;
}

#[tokio::test]
async fn enroll_removes_the_previous_state_and_seen_ids() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let code = AdminClient::new(s.grpc().await)
        .create_enroll_code(req(
            &t,
            CreateEnrollCodeRequest {
                kind: EnrollCodeKind::EnrollAgent as i32,
                room_id: 0,
                max_uses: 1,
                ttl_seconds: 0,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .code;
    let dir = tempfile::tempdir().unwrap();
    let paths = AgentPaths::under(dir.path());
    std::fs::create_dir_all(&paths.data).unwrap();
    guardian_agent::store::save_state(&paths.state(), &old_exam_state(7)).unwrap();
    std::fs::write(paths.seen(), "old-command\n").unwrap();
    let f = FakePlatform::new(Os::Windows);
    enroll(&paths, &base_url(&s), s.pin().as_deref(), &code, &*f)
        .await
        .unwrap();
    assert!(!paths.state().exists());
    assert!(!paths.seen().exists());
}

#[tokio::test]
async fn the_local_whitelist_is_reported_and_set_from_the_console() {
    use guardian_proto::v1::control_client::ControlClient;
    use guardian_proto::v1::{LocalWhitelistInfo, SetLocalWhitelistRequest, SetRoomProfileRequest};
    let (s, t, _d, paths, f, id) = setup().await;
    std::fs::write(paths.whitelist(), "# mine\nnotepad.exe\n").unwrap();
    let mut a = AdminClient::new(s.grpc().await);
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;

    async fn info(
        a: &mut AdminClient<tonic::transport::Channel>,
        t: &str,
        id: u64,
    ) -> LocalWhitelistInfo {
        a.get_local_whitelist(req(t, ComputerIdRequest { id }))
            .await
            .unwrap()
            .into_inner()
    }
    async fn wait_for(
        a: &mut AdminClient<tonic::transport::Channel>,
        t: &str,
        id: u64,
        within: Duration,
        f: impl Fn(&LocalWhitelistInfo) -> bool,
    ) -> LocalWhitelistInfo {
        let end = Instant::now() + within;
        loop {
            let i = info(a, t, id).await;
            if f(&i) || Instant::now() > end {
                return i;
            }
            tokio::time::sleep(Duration::from_millis(50)).await;
        }
    }

    // Reported after connecting.
    let i = wait_for(&mut a, &t, id, Duration::from_secs(3), |i| i.reported).await;
    assert_eq!(i.apps, ["notepad.exe"]);
    assert!(i.editable_now);

    // Exam mode: only the profile's apps (none) and the local whitelist run.
    let computer = a
        .list_computers(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .computers
        .into_iter()
        .find(|c| c.id == id)
        .unwrap();
    let exam = a
        .list_profiles(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .profiles
        .into_iter()
        .find(|p| p.name == "Examen")
        .unwrap();
    ControlClient::new(s.grpc().await)
        .set_room_profile(req(
            &t,
            SetRoomProfileRequest {
                room_id: computer.room_id,
                profile_id: exam.id,
            },
        ))
        .await
        .unwrap();
    assert!(
        until(Duration::from_secs(3), || h.status().profile_name
            == "Examen")
        .await
    );
    let calc = f.spawn("calc.exe", r"C:\Users\elev\calc.exe");
    assert!(until(Duration::from_secs(2), || !f.is_running(calc)).await);

    // Set from the console: written (comments kept), reported back, applied at once.
    a.set_local_whitelist(req(
        &t,
        SetLocalWhitelistRequest {
            computer_id: id,
            apps: vec!["calc.exe".into(), "notepad.exe".into()],
        },
    ))
    .await
    .unwrap();
    let i = wait_for(&mut a, &t, id, Duration::from_secs(3), |i| !i.pending).await;
    assert!(!i.pending && i.error.is_empty(), "{i:?}");
    assert_eq!(i.apps, ["calc.exe", "notepad.exe"]);
    assert_eq!(
        std::fs::read_to_string(paths.whitelist()).unwrap(),
        "# mine\ncalc.exe\nnotepad.exe\n"
    );
    let calc = f.spawn("calc.exe", r"C:\Users\elev\calc.exe");
    tokio::time::sleep(Duration::from_millis(800)).await;
    assert!(f.is_running(calc), "calc.exe is whitelisted now");

    // Edited on the computer: reported within a few seconds.
    std::fs::write(paths.whitelist(), "paint.exe\n").unwrap();
    let i = wait_for(&mut a, &t, id, Duration::from_secs(8), |i| {
        i.apps == ["paint.exe"]
    })
    .await;
    assert_eq!(i.apps, ["paint.exe"]);
    h.shutdown().await;
}

#[tokio::test]
async fn room_shutdown_powers_the_computer_off_once() {
    use guardian_proto::v1::control_client::ControlClient;
    use guardian_proto::v1::{
        GetCommandRequest, SendCommandRequest, ShutdownCmd, send_command_request,
    };
    let (s, t, _d, paths, f, id) = setup().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    let mut a = AdminClient::new(s.grpc().await);
    let room = a
        .list_computers(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .computers
        .into_iter()
        .find(|c| c.id == id)
        .unwrap()
        .room_id;
    let mut c = ControlClient::new(s.grpc().await);
    let cmd_id = c
        .send_command(req(
            &t,
            SendCommandRequest {
                target: Some(send_command_request::Target::RoomId(room)),
                command: Some(Command {
                    kind: Some(command::Kind::Shutdown(ShutdownCmd {
                        countdown_seconds: 60,
                    })),
                }),
                ttl_seconds: 60,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let mut status = ResultStatus::Unspecified;
    let end = Instant::now() + Duration::from_secs(5);
    while Instant::now() < end && status != ResultStatus::ResultOk {
        let st = c
            .get_command(req(
                &t,
                GetCommandRequest {
                    command_id: cmd_id.clone(),
                },
            ))
            .await
            .unwrap()
            .into_inner();
        status = st.results[0].status();
        tokio::time::sleep(Duration::from_millis(50)).await;
    }
    assert_eq!(status, ResultStatus::ResultOk);
    assert_eq!(f.power_offs(), [60]);
    // The id is remembered: a resend after a restart does not run it again.
    h.shutdown().await;
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    let st = c
        .get_command(req(&t, GetCommandRequest { command_id: cmd_id }))
        .await
        .unwrap()
        .into_inner();
    let env = CommandEnvelope {
        id: st.command_id,
        expires_at_unix: st.expires_at_unix,
        command: st.command,
    };
    s.handle.state().hub.send(
        id,
        ServerFrame {
            msg: Some(server_frame::Msg::Command(env)),
        },
    );
    tokio::time::sleep(Duration::from_millis(300)).await;
    assert_eq!(f.power_offs(), [60]);
    h.shutdown().await;
}

#[test]
fn shutdown_reports_failure_and_expiry() {
    use guardian_agent::run_command;
    use guardian_proto::v1::ShutdownCmd;
    let f = FakePlatform::new(Os::Linux);
    let env = |expires_at_unix| CommandEnvelope {
        id: "x".into(),
        expires_at_unix,
        command: Some(Command {
            kind: Some(command::Kind::Shutdown(ShutdownCmd {
                countdown_seconds: 0,
            })),
        }),
    };
    assert_eq!(
        run_command(&env(100), &*f, 101).0,
        ResultStatus::ResultFailed
    );
    assert!(f.power_offs().is_empty());
    f.fail_power_off(Some("no shutdown"));
    let (st, detail) = run_command(&env(0), &*f, 101);
    assert_eq!(st, ResultStatus::ResultFailed);
    assert!(detail.contains("no shutdown"), "{detail}");
    f.fail_power_off(None);
    assert_eq!(run_command(&env(200), &*f, 101).0, ResultStatus::ResultOk);
    assert_eq!(f.power_offs(), [0]);
}

#[tokio::test]
async fn a_room_kept_off_powers_its_computers_off_only_while_online() {
    use guardian_proto::v1::SetRoomPowerRequest;
    use guardian_proto::v1::control_client::ControlClient;
    let (s, t, _d, paths, f, id) = setup().await;
    let mut a = AdminClient::new(s.grpc().await);
    let room = a
        .list_computers(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .computers
        .into_iter()
        .find(|c| c.id == id)
        .unwrap()
        .room_id;
    let mut c = ControlClient::new(s.grpc().await);
    let set = |power_off| SetRoomPowerRequest {
        room_id: room,
        power_off,
    };
    // A teacher of another room may not.
    let other = s.teacher_token("prof.x", &[]).await;
    let err = c.set_room_power(req(&other, set(true))).await.unwrap_err();
    assert_eq!(err.code(), tonic::Code::PermissionDenied);

    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(f.power_offs().is_empty());
    let r = c
        .set_room_power(req(&t, set(true)))
        .await
        .unwrap()
        .into_inner();
    assert!(r.power_off);
    assert!(until(Duration::from_secs(3), || f.power_offs() == [0]).await);
    // Never saved on the computer.
    tokio::time::sleep(Duration::from_millis(200)).await;
    let saved = load_state(&paths.state()).unwrap().state.unwrap();
    assert!(!saved.power_off);
    h.shutdown().await;

    // Started again while the room is still off: off as soon as it connects.
    let f2 = FakePlatform::new(Os::Windows);
    let h = run(opts(&paths, &f2)).await.unwrap();
    assert!(until(Duration::from_secs(5), || f2.power_offs() == [0]).await);
    h.shutdown().await;

    // Without the server it runs.
    let TestServer { handle, .. } = s;
    handle.shutdown().await;
    let f3 = FakePlatform::new(Os::Windows);
    let h = run(opts(&paths, &f3)).await.unwrap();
    tokio::time::sleep(Duration::from_millis(800)).await;
    assert!(f3.power_offs().is_empty());
    h.shutdown().await;
}

#[tokio::test]
async fn a_room_let_start_again_stays_on() {
    use guardian_proto::v1::SetRoomPowerRequest;
    use guardian_proto::v1::control_client::ControlClient;
    let (s, t, _d, paths, f, id) = setup().await;
    let mut a = AdminClient::new(s.grpc().await);
    let room = a
        .list_computers(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .computers
        .into_iter()
        .find(|c| c.id == id)
        .unwrap()
        .room_id;
    let mut c = ControlClient::new(s.grpc().await);
    for off in [true, false] {
        c.set_room_power(req(
            &t,
            SetRoomPowerRequest {
                room_id: room,
                power_off: off,
            },
        ))
        .await
        .unwrap();
    }
    let h = run(opts(&paths, &f)).await.unwrap();
    online(&h).await;
    assert!(until(Duration::from_secs(2), || h.status().state_version > 0).await);
    tokio::time::sleep(Duration::from_millis(300)).await;
    assert!(f.power_offs().is_empty());
    h.shutdown().await;
}

#[cfg(unix)]
#[tokio::test]
async fn collect_works_uploads_the_documents_with_rclone() {
    use guardian_platform::UserSession;
    use guardian_proto::v1::control_client::ControlClient;
    use guardian_proto::v1::{
        CollectWorksCmd, GetCommandRequest, SendCommandRequest, SetWorksStorageRequest,
        send_command_request,
    };
    use std::os::unix::fs::PermissionsExt;
    let (s, t, d, paths, f, id) = setup().await;
    // A fake rclone: records its arguments and remote, reports two copies.
    let log = d.path().join("rclone.args");
    let rclone = d.path().join("rclone");
    std::fs::write(
        &rclone,
        format!(
            "#!/bin/sh\necho \"$@\" > {log}\necho \"$RCLONE_CONFIG_GUARDIANWORKS_TYPE $RCLONE_CONFIG_GUARDIANWORKS_TOKEN\" >> {log}\n\
             echo '{{\"level\":\"info\",\"msg\":\"Copied (new)\",\"object\":\"a.odt\"}}' >&2\n\
             echo '{{\"level\":\"info\",\"msg\":\"Copied (new)\",\"object\":\"b.py\"}}' >&2\n",
            log = log.display()
        ),
    )
    .unwrap();
    std::fs::set_permissions(&rclone, std::fs::Permissions::from_mode(0o755)).unwrap();
    let docs = d.path().join("Documents");
    std::fs::create_dir_all(&docs).unwrap();
    f.set_documents(Some(docs.clone()));
    f.set_session(Some(UserSession {
        id: "2".into(),
        user: "elev".into(),
        uid: Some(1001),
        env: vec![],
    }));
    let mut o = opts(&paths, &f);
    o.rclone = Some(rclone);
    let h = run(o).await.unwrap();
    online(&h).await;
    let mut a = AdminClient::new(s.grpc().await);
    let room = a
        .list_computers(req(&t, Empty {}))
        .await
        .unwrap()
        .into_inner()
        .computers
        .into_iter()
        .find(|c| c.id == id)
        .unwrap()
        .room_id;
    let mut c = ControlClient::new(s.grpc().await);
    let send = || SendCommandRequest {
        target: Some(send_command_request::Target::RoomId(room)),
        command: Some(Command {
            kind: Some(command::Kind::CollectWorks(CollectWorksCmd {})),
        }),
        ttl_seconds: 3600,
    };
    // Not set up yet.
    let err = c.send_command(req(&t, send())).await.unwrap_err();
    assert_eq!(err.code(), tonic::Code::FailedPrecondition);
    let info = a
        .set_works_storage(req(
            &t,
            SetWorksStorageRequest {
                config: "[gdrive]\ntype = drive\ntoken = {\"t\":1}\n".into(),
                path: "/Lucrari/".into(),
                clear: false,
            },
        ))
        .await
        .unwrap()
        .into_inner();
    assert!(info.configured);
    assert_eq!(
        (info.remote_type.as_str(), info.path.as_str()),
        ("drive", "Lucrari")
    );
    tokio::time::sleep(Duration::from_millis(300)).await;
    let wait = |c: &mut ControlClient<_>, cmd_id: String| {
        let mut c = c.clone();
        let t = t.clone();
        async move {
            let end = Instant::now() + Duration::from_secs(5);
            loop {
                let st = c
                    .get_command(req(
                        &t,
                        GetCommandRequest {
                            command_id: cmd_id.clone(),
                        },
                    ))
                    .await
                    .unwrap()
                    .into_inner();
                let r = st.results[0].clone();
                if r.status() != ResultStatus::ResultDelivered || Instant::now() > end {
                    return r;
                }
                tokio::time::sleep(Duration::from_millis(50)).await;
            }
        }
    };
    let cmd_id = c
        .send_command(req(&t, send()))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let r = wait(&mut c, cmd_id).await;
    assert_eq!(
        (r.status(), r.detail.as_str()),
        (ResultStatus::ResultOk, "2 files uploaded")
    );
    let args = std::fs::read_to_string(&log).unwrap();
    assert!(
        args.starts_with(&format!(
            "copy {} guardianworks:Lucrari/fake-pc ",
            docs.display()
        )),
        "{args}"
    );
    assert!(args.contains("drive {\"t\":1}"), "{args}");
    assert!(!paths.data.join("rclone-works.conf").exists());

    // Nobody signed in.
    f.set_session(None);
    let cmd_id = c
        .send_command(req(&t, send()))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let r = wait(&mut c, cmd_id).await;
    assert_eq!(r.status(), ResultStatus::ResultNoUser);
    h.shutdown().await;

    // Sent while the computer is off: it comes in Welcome with the storage,
    // so it does not fail as "not set up".
    f.set_session(Some(UserSession {
        id: "2".into(),
        user: "elev".into(),
        uid: Some(1001),
        env: vec![],
    }));
    tokio::time::sleep(Duration::from_millis(300)).await;
    let cmd_id = c
        .send_command(req(&t, send()))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let mut o = opts(&paths, &f);
    o.rclone = Some(d.path().join("rclone"));
    let h = run(o).await.unwrap();
    online(&h).await;
    let r = wait(&mut c, cmd_id).await;
    assert_eq!(
        (r.status(), r.detail.as_str()),
        (ResultStatus::ResultOk, "2 files uploaded")
    );
    h.shutdown().await;
}

#[cfg(unix)]
#[tokio::test]
async fn open_link_opens_in_the_signed_in_session() {
    use guardian_agent::worker::WorkerOptions;
    use guardian_platform::UserSession;
    use guardian_platform::ipc::IpcEndpoint;
    use guardian_proto::v1::control_client::ControlClient;
    use guardian_proto::v1::{
        GetCommandRequest, SendCommandRequest, SiteOpenCmd, send_command_request,
    };
    let (s, t, d, paths, f, id) = setup().await;
    // The worker runs in this process with a recording "browser".
    let opened: Arc<std::sync::Mutex<Vec<String>>> = Arc::default();
    let o2 = opened.clone();
    let opener: guardian_worker::Opener = Arc::new(move |url: &str| {
        o2.lock().unwrap().push(url.to_string());
        Ok(())
    });
    f.set_spawn_pid(std::process::id());
    let rt = tokio::runtime::Handle::current();
    f.on_spawn(Box::new(move |_s, _exe, args| {
        let ep = IpcEndpoint::parse(&args[1]);
        let opener = opener.clone();
        rt.spawn(async move {
            let _ = guardian_worker::run_with(ep, Duration::from_secs(5), opener).await;
        });
    }));
    let mut o = opts(&paths, &f);
    o.worker = Some(WorkerOptions {
        exe: "/opt/guardian-agent/guardian-worker".into(),
        endpoint: IpcEndpoint::Unix(d.path().join("w.sock")),
        check_every: Duration::from_millis(100),
        ping_every: Duration::from_millis(500),
    });
    let h = run(o).await.unwrap();
    online(&h).await;
    let mut c = ControlClient::new(s.grpc().await);
    let send = |url: &str| SendCommandRequest {
        target: Some(send_command_request::Target::Computers(
            guardian_proto::v1::ComputerIds { ids: vec![id] },
        )),
        command: Some(Command {
            kind: Some(command::Kind::SiteOpen(SiteOpenCmd { url: url.into() })),
        }),
        ttl_seconds: 60,
    };
    let c2 = c.clone();
    let result = |cmd_id: String| {
        let mut c = c2.clone();
        let t = t.clone();
        async move {
            let end = Instant::now() + Duration::from_secs(5);
            loop {
                let st = c
                    .get_command(req(
                        &t,
                        GetCommandRequest {
                            command_id: cmd_id.clone(),
                        },
                    ))
                    .await
                    .unwrap()
                    .into_inner();
                let r = st.results[0].clone();
                if r.status() != ResultStatus::ResultDelivered || Instant::now() > end {
                    return r;
                }
                tokio::time::sleep(Duration::from_millis(50)).await;
            }
        }
    };
    // The server refuses what is not a web address.
    let err = c
        .send_command(req(&t, send("file:///etc/passwd")))
        .await
        .unwrap_err();
    assert_eq!(err.code(), tonic::Code::InvalidArgument);

    // Nobody signed in: no worker.
    let cmd_id = c
        .send_command(req(&t, send("https://x.org")))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let r = result(cmd_id).await;
    assert_eq!(r.status(), ResultStatus::ResultNoUser);

    f.set_session(Some(UserSession {
        id: "2".into(),
        user: "elev".into(),
        uid: Some(1001),
        env: vec![],
    }));
    assert!(until(Duration::from_secs(5), || h.status().worker_connected).await);
    let cmd_id = c
        .send_command(req(&t, send("https://ro.wikipedia.org/wiki/Rust")))
        .await
        .unwrap()
        .into_inner()
        .command_id;
    let r = result(cmd_id).await;
    assert_eq!(
        (r.status(), r.detail.as_str()),
        (ResultStatus::ResultOk, "opened")
    );
    assert_eq!(
        *opened.lock().unwrap(),
        ["https://ro.wikipedia.org/wiki/Rust"]
    );
    h.shutdown().await;
}

/// A tiny HTTP server for release assets: `GET /<path>` → the bytes, else 404.
async fn asset_server(
    files: Arc<std::sync::Mutex<std::collections::HashMap<String, Vec<u8>>>>,
) -> String {
    use tokio::io::{AsyncReadExt, AsyncWriteExt};
    let l = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = l.local_addr().unwrap();
    tokio::spawn(async move {
        loop {
            let Ok((mut s, _)) = l.accept().await else {
                return;
            };
            let files = files.clone();
            tokio::spawn(async move {
                let mut buf = vec![0u8; 4096];
                let n = s.read(&mut buf).await.unwrap_or(0);
                let req = String::from_utf8_lossy(&buf[..n]).to_string();
                let path = req
                    .split_whitespace()
                    .nth(1)
                    .unwrap_or("/")
                    .trim_start_matches('/')
                    .to_string();
                let body = files.lock().unwrap().get(&path).cloned();
                let head = match &body {
                    Some(b) => format!(
                        "HTTP/1.1 200 OK\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",
                        b.len()
                    ),
                    None => {
                        "HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
                            .to_string()
                    }
                };
                let _ = s.write_all(head.as_bytes()).await;
                if let Some(b) = body {
                    let _ = s.write_all(&b).await;
                }
                let _ = s.shutdown().await;
            });
        }
    });
    format!("http://{addr}")
}

/// A signed release `version` with `agent`/`worker` bytes for this platform.
fn publish(
    files: &std::sync::Mutex<std::collections::HashMap<String, Vec<u8>>>,
    key: &ed25519_dalek::SigningKey,
    version: &str,
    agent: &[u8],
    worker: &[u8],
) {
    use ed25519_dalek::Signer;
    use sha2::Digest;
    let platform = guardian_core::update::this_platform();
    let ext = if cfg!(windows) { ".exe" } else { "" };
    let mut m = format!("guardian-agent-update 1\nversion {version}\n");
    let mut g = files.lock().unwrap();
    for (name, body) in [("guardian-agent", agent), ("guardian-worker", worker)] {
        let asset = format!("{name}-{platform}{ext}");
        m.push_str(&format!(
            "file {platform} {name}{ext} {} {} {asset}\n",
            hex::encode(sha2::Sha256::digest(body)),
            body.len()
        ));
        g.insert(format!("{version}/{asset}"), body.to_vec());
    }
    g.insert(
        format!("{version}/agent-update.txt.sig"),
        key.sign(m.as_bytes()).to_bytes().to_vec(),
    );
    g.insert(format!("{version}/agent-update.txt"), m.into_bytes());
}

#[tokio::test]
async fn the_agent_updates_itself_confirms_and_refuses_a_bad_signature() {
    use guardian_agent::update::{UpdateOptions, read_failed, read_marker};
    use guardian_core::update::Version;
    use guardian_proto::v1::SetAgentUpdateRequest;
    let (s, t, d, paths, f, id) = setup().await;
    let ext = if cfg!(windows) { ".exe" } else { "" };
    let bin = d.path().join("bin");
    std::fs::create_dir_all(&bin).unwrap();
    let agent = bin.join(format!("guardian-agent{ext}"));
    let worker = bin.join(format!("guardian-worker{ext}"));
    std::fs::write(&agent, "old agent").unwrap();
    std::fs::write(&worker, "old worker").unwrap();
    let files: Arc<std::sync::Mutex<std::collections::HashMap<String, Vec<u8>>>> = Arc::default();
    let base = asset_server(files.clone()).await;
    let key = ed25519_dalek::SigningKey::from_bytes(&[9; 32]);
    publish(&files, &key, "3.0.1", b"new agent", b"new worker");
    let update = |current: Version| UpdateOptions {
        install_dir: bin.clone(),
        base_url: Some(base.clone()),
        key: key.verifying_key().to_bytes(),
        current,
        confirm_within: Duration::from_secs(5),
        download_timeout: Duration::from_secs(5),
    };
    let mut o = opts(&paths, &f);
    o.update = Some(update(Version(3, 0, 0)));
    let h = run(o).await.unwrap();
    online(&h).await;
    let mut a = AdminClient::new(s.grpc().await);
    a.set_agent_update(req(
        &t,
        SetAgentUpdateRequest {
            version: "3.0.1".into(),
        },
    ))
    .await
    .unwrap();
    assert!(
        until(Duration::from_secs(5), || h.restart_pending()).await,
        "no restart asked"
    );
    assert_eq!(std::fs::read(&agent).unwrap(), b"new agent");
    assert_eq!(std::fs::read(&worker).unwrap(), b"new worker");
    assert_eq!(
        std::fs::read(bin.join(format!("guardian-agent{ext}.old"))).unwrap(),
        b"old agent"
    );
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        assert_eq!(
            std::fs::metadata(&agent).unwrap().permissions().mode() & 0o777,
            0o755
        );
    }
    assert_eq!(read_marker(&paths.data).unwrap().to, Version(3, 0, 1));
    h.shutdown().await;

    // "Restarted" on the new version: the first connection confirms it.
    let mut o = opts(&paths, &f);
    o.update = Some(update(Version(3, 0, 1)));
    let h = run(o).await.unwrap();
    online(&h).await;
    assert!(
        until(Duration::from_secs(5), || read_marker(&paths.data)
            .is_none())
        .await
    );
    assert!(!bin.join(format!("guardian-agent{ext}.old")).exists());
    assert!(!h.restart_pending());

    // A release signed with another key is refused and reported.
    let other = ed25519_dalek::SigningKey::from_bytes(&[10; 32]);
    publish(&files, &other, "3.0.2", b"evil agent", b"evil worker");
    a.set_agent_update(req(
        &t,
        SetAgentUpdateRequest {
            version: "3.0.2".into(),
        },
    ))
    .await
    .unwrap();
    let mut error = String::new();
    let end = Instant::now() + Duration::from_secs(5);
    while Instant::now() < end {
        let c = a
            .list_computers(req(&t, Empty {}))
            .await
            .unwrap()
            .into_inner()
            .computers
            .into_iter()
            .find(|c| c.id == id)
            .unwrap();
        error = c.update_error;
        if !error.is_empty() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(50)).await;
    }
    assert_eq!(error, "3.0.2: the release signature is not valid");
    assert_eq!(std::fs::read(&agent).unwrap(), b"new agent");
    assert!(!h.restart_pending());
    h.shutdown().await;
    assert!(read_failed(&paths.data).is_none());
}

#[tokio::test]
async fn a_new_version_that_cannot_reach_the_server_is_rolled_back() {
    use guardian_agent::update::{UpdateOptions, read_failed};
    use guardian_core::update::Version;
    let (_s, _t, d, paths, f, _id) = setup().await;
    let mut cfg = AgentConfig::load(&paths.config).unwrap();
    cfg.server = "ws://127.0.0.1:9".into();
    cfg.save(&paths.config).unwrap();
    let bin = d.path().join("bin");
    std::fs::create_dir_all(&bin).unwrap();
    let ext = if cfg!(windows) { ".exe" } else { "" };
    let agent = bin.join(format!("guardian-agent{ext}"));
    std::fs::write(&agent, "new agent").unwrap();
    std::fs::write(bin.join(format!("guardian-agent{ext}.old")), "old agent").unwrap();
    std::fs::write(
        paths.data.join("update.txt"),
        "from 3.0.0\nto 3.0.1\nstarts 0\n",
    )
    .unwrap();
    let mut o = opts(&paths, &f);
    o.update = Some(UpdateOptions {
        install_dir: bin.clone(),
        base_url: None,
        key: [0; 32],
        current: Version(3, 0, 1),
        confirm_within: Duration::from_millis(500),
        download_timeout: Duration::from_secs(1),
    });
    let h = run(o).await.unwrap();
    assert!(until(Duration::from_secs(5), || h.restart_pending()).await);
    assert_eq!(std::fs::read(&agent).unwrap(), b"old agent");
    assert_eq!(
        read_failed(&paths.data),
        Some((
            Version(3, 0, 1),
            "the new version could not reach the server".into()
        ))
    );
    h.shutdown().await;
}
