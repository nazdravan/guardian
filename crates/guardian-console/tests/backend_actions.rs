#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod common;

use std::time::{Duration, Instant};

use common::*;
use guardian_console::backend::{Action, Backend, Event};
use guardian_console::settings::Secret;
use guardian_proto::v1::{Mode, Profile, Role, Settings, server_frame};
use guardian_server::testing::{ADMIN_PASSWORD, SimAgent, TestServer};

async fn admin_console() -> (TestServer, String, Console) {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let c = Console::new();
    c.login(&s, "admin", ADMIN_PASSWORD).await;
    c.fleet_where(|f| f.profiles().len() == 3).await;
    (s, t, c)
}

async fn done(c: &Console) -> String {
    let evs = c
        .until(
            |e| matches!(e, Event::Done(_) | Event::Error(_)),
            "the action's result",
        )
        .await;
    match evs.last() {
        Some(Event::Done(m)) => m.clone(),
        other => panic!("action failed: {other:?}"),
    }
}

fn profile_id(f: &guardian_console::fleet::Fleet, name: &str) -> i64 {
    f.profiles().iter().find(|p| p.name == name).unwrap().id
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn room_lifecycle() {
    let (_s, _t, c) = admin_console().await;
    c.b.send(Action::CreateRoom {
        name: "Sala 1".into(),
    });
    done(&c).await;
    let f = c.fleet_where(|f| f.rooms().len() == 1).await;
    let id = f.rooms()[0].id;
    c.b.send(Action::RenameRoom {
        id,
        name: "Sala 2".into(),
    });
    done(&c).await;
    c.fleet_where(|f| f.rooms().first().is_some_and(|r| r.name == "Sala 2"))
        .await;
    c.b.send(Action::DeleteRoom { id });
    done(&c).await;
    c.fleet_where(|f| f.rooms().is_empty()).await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn set_room_profile_reaches_the_agent() {
    let (s, t, c) = admin_console().await;
    let (room, code) = room_with_code(&s, &t, "Sala 1").await;
    let mut agent = SimAgent::enroll(&s, &code, &[]).await.unwrap();
    let f = c.fleet_where(|f| f.totals() == (1, 1)).await;
    let exam = profile_id(&f, "Examen");
    c.b.send(Action::SetRoomProfile {
        room_id: room,
        profile_id: exam,
    });
    done(&c).await;
    c.fleet_where(|f| {
        f.rooms()
            .first()
            .and_then(|r| r.profile.as_ref())
            .is_some_and(|p| p.id == exam)
    })
    .await;
    let end = Instant::now() + WAIT;
    loop {
        assert!(Instant::now() < end, "the agent never got the Examen state");
        if let Some(fr) = agent.next_frame(Duration::from_millis(500)).await
            && let Some(server_frame::Msg::State(st)) = fr.msg
            && st.effective_profile_id == exam
        {
            break;
        }
    }
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn profile_edit_refreshes_profiles() {
    let (_s, _t, c) = admin_console().await;
    c.b.send(Action::SaveProfile(Profile {
        id: 0,
        name: "Test".into(),
        mode: Mode::Blacklist as i32,
        apps: vec!["game.exe".into()],
    }));
    done(&c).await;
    let evs = c
        .until(
            |e| matches!(e, Event::Profiles(p) if p.iter().any(|p| p.name == "Test")),
            "the new profile",
        )
        .await;
    let Some(Event::Profiles(ps)) = evs.last() else {
        panic!()
    };
    let mut test = ps.iter().find(|p| p.name == "Test").unwrap().clone();
    test.apps.push("other.exe".into());
    c.b.send(Action::SaveProfile(test.clone()));
    done(&c).await;
    c.until(
        |e| matches!(e, Event::Profiles(p) if p.iter().any(|p| p.apps.len() == 2)),
        "the edited profile",
    )
    .await;
    c.b.send(Action::DeleteProfile { id: test.id });
    done(&c).await;
    c.until(
        |e| matches!(e, Event::Profiles(p) if !p.iter().any(|p| p.name == "Test")),
        "the profile gone",
    )
    .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn computer_move_and_exception() {
    let (s, t, c) = admin_console().await;
    let (room, code) = room_with_code(&s, &t, "Sala 1").await;
    let agent = SimAgent::enroll(&s, &code, &[]).await.unwrap();
    let f = c.fleet_where(|f| f.totals() == (1, 1)).await;
    let free = profile_id(&f, "Liber");
    c.b.send(Action::UpdateComputer {
        id: agent.id(),
        name: Some("Catedra".into()),
        room_id: None,
        exception_profile_id: Some(free),
    });
    done(&c).await;
    let f = c
        .fleet_where(|f| f.computers().first().is_some_and(|c| c.exception))
        .await;
    assert_eq!(f.computers()[0].name, "Catedra");
    assert_eq!(f.computers()[0].room_id, room);
    c.b.send(Action::UpdateComputer {
        id: agent.id(),
        name: None,
        room_id: Some(0),
        exception_profile_id: Some(0),
    });
    done(&c).await;
    c.fleet_where(|f| f.unassigned().len() == 1 && !f.computers()[0].exception)
        .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn revoke_removes_the_computer() {
    let (s, t, c) = admin_console().await;
    let (_room, code) = room_with_code(&s, &t, "Sala 1").await;
    let agent = SimAgent::enroll(&s, &code, &[]).await.unwrap();
    c.fleet_where(|f| f.totals() == (1, 1)).await;
    c.b.send(Action::RevokeComputer { id: agent.id() });
    done(&c).await;
    c.fleet_where(|f| f.totals() == (0, 0)).await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn user_lifecycle() {
    let (s, t, c) = admin_console().await;
    let (room, _code) = room_with_code(&s, &t, "Sala 1").await;
    c.b.send(Action::CreateUser {
        login: "ion".into(),
        password: Secret::new("teacher-pass-1"),
        role: Role::Teacher,
    });
    done(&c).await;
    let evs = c
        .until(
            |e| matches!(e, Event::Users(u) if u.iter().any(|u| u.login == "ion")),
            "the new user",
        )
        .await;
    let Some(Event::Users(us)) = evs.last() else {
        panic!()
    };
    let ion = us.iter().find(|u| u.login == "ion").unwrap().clone();
    c.b.send(Action::SetUserRooms {
        user_id: ion.id,
        room_ids: vec![room],
    });
    done(&c).await;
    c.b.send(Action::UpdateUser {
        id: ion.id,
        role: None,
        active: Some(false),
        new_password: None,
    });
    done(&c).await;
    c.until(
        |e| matches!(e, Event::Users(u) if u.iter().any(|u| u.login == "ion" && !u.active && u.room_ids == [room])),
        "ion disabled, with the room",
    )
    .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn agent_code_is_returned() {
    let (s, t, c) = admin_console().await;
    let (room, _) = room_with_code(&s, &t, "Sala 1").await;
    c.b.send(Action::CreateAgentCode {
        room_id: room,
        max_uses: 50,
        ttl_seconds: 86400,
    });
    let evs = c
        .until(|e| matches!(e, Event::Code(_) | Event::Error(_)), "a code")
        .await;
    let Some(Event::Code(code)) = evs.last() else {
        panic!("{evs:?}")
    };
    assert!(!code.code.is_empty());
    assert_eq!((code.max_uses, code.room_id), (50, room));
    SimAgent::enroll(&s, &code.code, &[]).await.unwrap();
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn settings_roundtrip() {
    let (_s, _t, c) = admin_console().await;
    c.b.send(Action::LoadSettings);
    let evs = c
        .until(|e| matches!(e, Event::Settings(_)), "settings")
        .await;
    let Some(Event::Settings(mut st)) = evs.last().cloned() else {
        panic!()
    };
    st.retention_days = 30;
    c.b.send(Action::SaveSettings(st));
    c.until(
        |e| {
            matches!(
                e,
                Event::Settings(Settings {
                    retention_days: 30,
                    ..
                })
            )
        },
        "saved settings",
    )
    .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn change_password_then_login_with_new() {
    let (s, _t, c) = admin_console().await;
    c.b.send(Action::ChangePassword {
        old: Secret::new(ADMIN_PASSWORD),
        new: Secret::new("brand-new-password"),
    });
    done(&c).await;
    let c2 = Console::new();
    c2.login(&s, "admin", "brand-new-password").await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn permission_denied_is_shown() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let (room, _) = room_with_code(&s, &t, "Sala 1").await;
    let _ = s.teacher_token("ion", &[]).await;
    let c = Console::new();
    c.login(&s, "ion", guardian_server::testing::TEACHER_PASSWORD)
        .await;
    c.b.send(Action::SetRoomProfile {
        room_id: room,
        profile_id: 1,
    });
    let evs = c
        .until(|e| matches!(e, Event::Error(_) | Event::Done(_)), "result")
        .await;
    assert!(
        matches!(evs.last(), Some(Event::Error(m)) if m == "You are not allowed to do that."),
        "{evs:?}"
    );
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn unauthenticated_call_ends_session() {
    let (s, _t, c) = admin_console().await;
    let token = guardian_console::settings::ConsoleSettings::load(&c.path)
        .unwrap()
        .token()
        .unwrap()
        .to_string();
    // The session ends on the server; Watch only notices on its next re-check.
    guardian_proto::v1::auth_client::AuthClient::new(s.grpc().await)
        .logout(guardian_server::testing::req(
            &token,
            guardian_proto::v1::Empty {},
        ))
        .await
        .unwrap();
    c.b.send(Action::CreateRoom { name: "X".into() });
    let evs = c
        .until(
            |e| matches!(e, Event::LoggedOut { reason: Some(_) }),
            "the session to end",
        )
        .await;
    assert!(!evs.is_empty());
    assert!(
        guardian_console::settings::ConsoleSettings::load(&c.path)
            .unwrap()
            .token()
            .is_none()
    );
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn allow_adds_a_stopped_program_to_the_computers_whitelist() {
    let (s, t, c) = admin_console().await;
    let (_room, code) = room_with_code(&s, &t, "Sala 1").await;
    let mut agent = SimAgent::enroll(&s, &code, &["local.whitelist"])
        .await
        .unwrap();
    let id = agent.id();
    c.fleet_where(|f| f.totals() == (1, 1)).await;
    let allow = |name: &str| Action::AllowProgram {
        computer_id: id,
        name: name.into(),
    };

    // No list seen yet: sending one would overwrite the file blindly.
    c.b.send(allow("calc.exe"));
    let evs = c
        .until(|e| matches!(e, Event::Error(_) | Event::Done(_)), "result")
        .await;
    assert!(
        matches!(evs.last(), Some(Event::Error(m)) if m.contains("not reported")),
        "{evs:?}"
    );

    agent.send_local_whitelist(&["word.exe"], "", "").await;
    let end = Instant::now() + WAIT;
    let msg = loop {
        assert!(Instant::now() < end, "the reported list never arrived");
        c.b.send(allow("Calc.exe"));
        let evs = c
            .until(|e| matches!(e, Event::Error(_) | Event::Done(_)), "result")
            .await;
        if let Some(Event::Done(m)) = evs.last() {
            break m.clone();
        }
        tokio::time::sleep(Duration::from_millis(100)).await;
    };
    assert!(msg.contains("Calc.exe added"), "{msg}");
    let end = Instant::now() + WAIT;
    loop {
        assert!(Instant::now() < end, "the agent never got the change");
        if let Some(fr) = agent.next_frame(Duration::from_millis(500)).await
            && let Some(server_frame::Msg::SetLocalWhitelist(w)) = fr.msg
        {
            assert_eq!(w.apps, ["calc.exe", "word.exe"]);
            break;
        }
    }

    // A second click finds it in the change still waiting.
    c.b.send(allow("calc.exe"));
    assert!(done(&c).await.contains("already"));
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn allow_in_profile_adds_the_program_to_a_whitelist_profile_only() {
    let (_s, _t, c) = admin_console().await;
    let f = c.fleet_where(|f| f.profiles().len() == 3).await;
    let exam = profile_id(&f, "Examen");
    let lesson = profile_id(&f, "Lecție");

    c.b.send(Action::AllowInProfile {
        profile_id: exam,
        name: "Calc.exe".into(),
    });
    assert!(done(&c).await.contains("added to profile \"Examen\""));
    c.fleet_where(|f| {
        f.profile(exam)
            .is_some_and(|p| p.apps.iter().any(|a| a == "calc.exe"))
    })
    .await;

    c.b.send(Action::AllowInProfile {
        profile_id: exam,
        name: "calc.exe".into(),
    });
    assert!(done(&c).await.contains("already"));

    // Adding to a blocked list would block the program: refused.
    c.b.send(Action::AllowInProfile {
        profile_id: lesson,
        name: "calc.exe".into(),
    });
    let evs = c
        .until(|e| matches!(e, Event::Error(_) | Event::Done(_)), "result")
        .await;
    assert!(
        matches!(evs.last(), Some(Event::Error(m)) if m.contains("does not allow only listed apps")),
        "{evs:?}"
    );
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn shutdown_room_keeps_it_off_and_reports_answers() {
    use guardian_proto::v1::{CommandResult, ResultStatus, command};
    let (s, t, c) = admin_console().await;
    let (room, code) = room_with_code(&s, &t, "Sala 1").await;
    let mut agent = SimAgent::enroll(&s, &code, &["power.shutdown"])
        .await
        .unwrap();
    c.fleet_where(|f| f.totals() == (1, 1)).await;
    c.b.send(Action::ShutdownRoom {
        room_id: room,
        name: "Sala 1".into(),
        keep_off: true,
    });
    let (mut kept_off, mut answered) = (false, false);
    let end = Instant::now() + WAIT;
    while !(kept_off && answered) {
        assert!(
            Instant::now() < end,
            "kept off {kept_off}, answered {answered}"
        );
        let Some(fr) = agent.next_frame(Duration::from_millis(500)).await else {
            continue;
        };
        match fr.msg {
            Some(server_frame::Msg::State(st)) if st.power_off => kept_off = true,
            Some(server_frame::Msg::Command(env)) => {
                let kind = env.command.as_ref().and_then(|c| c.kind.as_ref());
                assert!(
                    matches!(kind, Some(command::Kind::Shutdown(s)) if s.countdown_seconds == 0)
                );
                agent
                    .send_result(CommandResult {
                        command_id: env.id,
                        status: ResultStatus::ResultOk as i32,
                        detail: String::new(),
                    })
                    .await;
                answered = true;
            }
            _ => {}
        }
    }
    assert_eq!(done(&c).await, "Sala 1: 1 of 1 shutting down; kept off");
    c.fleet_where(|f| f.rooms().first().is_some_and(|r| r.power_off))
        .await;
    c.b.send(Action::SetRoomPower {
        room_id: room,
        power_off: false,
    });
    assert_eq!(done(&c).await, "Sala 1: computers can start");
    c.fleet_where(|f| f.rooms().first().is_some_and(|r| !r.power_off))
        .await;
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn collect_works_reports_each_computer() {
    use guardian_console::settings::Secret;
    use guardian_proto::v1::{CommandResult, ResultStatus, command};
    let (s, t, c) = admin_console().await;
    let (room, code) = room_with_code(&s, &t, "Sala 1").await;
    let mut agent = SimAgent::enroll(&s, &code, &["files.collect"])
        .await
        .unwrap();
    c.fleet_where(|f| f.totals() == (1, 1)).await;
    c.b.send(Action::CollectWorks {
        room_id: room,
        name: "Sala 1".into(),
    });
    let evs = c
        .until(|e| matches!(e, Event::Error(_) | Event::Done(_)), "result")
        .await;
    assert!(
        matches!(evs.last(), Some(Event::Error(m)) if m.contains("not set up")),
        "{evs:?}"
    );
    c.b.send(Action::SaveWorksStorage {
        config: Secret::new("type = drive\ntoken = {\"x\":1}"),
        path: "Lucrari".into(),
        clear: false,
    });
    assert_eq!(done(&c).await, "Works storage saved (drive)");
    let end = Instant::now() + WAIT;
    loop {
        assert!(Instant::now() < end, "the agent never got the storage");
        if let Some(fr) = agent.next_frame(Duration::from_millis(500)).await
            && let Some(server_frame::Msg::WorksStorage(w)) = fr.msg
            && !w.config.is_empty()
        {
            assert_eq!(w.config, "type = drive\ntoken = {\"x\":1}\n");
            assert!(w.folder.starts_with("Lucrari/"), "{}", w.folder);
            break;
        }
    }
    c.b.send(Action::CollectWorks {
        room_id: room,
        name: "Sala 1".into(),
    });
    assert_eq!(done(&c).await, "Sala 1: collecting works…");
    let end = Instant::now() + WAIT;
    loop {
        assert!(Instant::now() < end, "no collect command");
        if let Some(fr) = agent.next_frame(Duration::from_millis(500)).await
            && let Some(server_frame::Msg::Command(env)) = fr.msg
        {
            assert!(matches!(
                env.command.as_ref().and_then(|c| c.kind.as_ref()),
                Some(command::Kind::CollectWorks(_))
            ));
            agent
                .send_result(CommandResult {
                    command_id: env.id,
                    status: ResultStatus::ResultOk as i32,
                    detail: "3 files uploaded".into(),
                })
                .await;
            break;
        }
    }
    assert_eq!(done(&c).await, "Sala 1 works: 1 uploaded (3 files)");
}

#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn open_link_reports_each_computer() {
    use guardian_proto::v1::{CommandResult, ResultStatus, command};
    let (s, t, c) = admin_console().await;
    let (room, code) = room_with_code(&s, &t, "Sala 1").await;
    let mut agent = SimAgent::enroll(&s, &code, &["site.open"]).await.unwrap();
    c.fleet_where(|f| f.totals() == (1, 1)).await;
    c.b.send(Action::OpenLink {
        room_id: room,
        name: "Sala 1".into(),
        url: "https://ro.wikipedia.org".into(),
    });
    let end = Instant::now() + WAIT;
    loop {
        assert!(Instant::now() < end, "no site.open command");
        if let Some(fr) = agent.next_frame(Duration::from_millis(500)).await
            && let Some(server_frame::Msg::Command(env)) = fr.msg
        {
            assert!(matches!(
                env.command.as_ref().and_then(|c| c.kind.as_ref()),
                Some(command::Kind::SiteOpen(s)) if s.url == "https://ro.wikipedia.org"
            ));
            agent
                .send_result(CommandResult {
                    command_id: env.id,
                    status: ResultStatus::ResultOk as i32,
                    detail: "opened".into(),
                })
                .await;
            break;
        }
    }
    assert_eq!(done(&c).await, "Sala 1: link opened on 1 of 1");
}

#[test]
fn open_link_summary_counts_each_answer() {
    use guardian_console::backend::open_link_summary;
    use guardian_proto::v1::{ComputerResult, ResultStatus as S};
    let r = |id: u64, s: S, d: &str| ComputerResult {
        computer_id: id,
        status: s as i32,
        detail: d.into(),
    };
    let results = [
        r(1, S::ResultOk, "opened"),
        r(2, S::ResultPending, ""),
        r(3, S::ResultNoUser, "nobody is signed in"),
        r(4, S::ResultFailed, "cannot open the link: no browser"),
    ];
    assert_eq!(
        open_link_summary("Sala 1", &results, |id| format!("pc-{id}")),
        "Sala 1: link opened on 1 of 4 (1 offline, 1 nobody signed in, 1 failed (pc-4: cannot open the link: no browser))"
    );
}
