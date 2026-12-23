#![cfg(feature = "testing")]
#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod uikit;

use egui_kittest::kittest::Queryable;
use guardian_console::backend::{Action, Event};
use guardian_proto::v1::{EnrollCode, EnrollCodeKind, Mode as PMode, Role, Settings};
use uikit::*;

fn sent(fake: &guardian_console::testing::FakeBackend) -> Vec<Action> {
    fake.sent()
}

#[test]
fn rooms_add_sends_create() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Rooms");
    type_into(&mut h, "New room", "Sala 2");
    h.get_by_label("Add room").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::CreateRoom { name } if name == "Sala 2")),
        "{:?}",
        sent(&fake)
    );
}

#[test]
fn delete_room_needs_confirmation() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Rooms");
    h.get_by_label("Delete Sala 1").click();
    h.run();
    h.get_by_label_contains("move to no room");
    h.get_by_label("No").click();
    h.run();
    assert!(
        !sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::DeleteRoom { .. }))
    );
    h.get_by_label("Delete Sala 1").click();
    h.run();
    h.get_by_label("Yes").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::DeleteRoom { id: 10 }))
    );
}

#[test]
fn profile_mode_and_apps_are_saved() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Profiles");
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::LoadProfiles))
    );
    fake.push(Event::Profiles(profiles()));
    h.run();
    pick(&mut h, "Profile to edit", "Exam");
    h.get_by_label_contains("Allow only the listed apps");
    type_into(&mut h, "Application name", "notepad.exe");
    h.get_by_label("Add application").click();
    h.run();
    h.get_by_label("notepad.exe");
    h.get_by_label("Save profile").click();
    h.run();
    assert!(
        sent(&fake).iter().any(|a| matches!(
            a,
            Action::SaveProfile(p) if p.id == 3
                && p.mode == PMode::Whitelist as i32
                && p.apps == ["notepad.exe"]
        )),
        "{:?}",
        sent(&fake)
    );
}

#[test]
fn computer_move_sends_update() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Computers");
    pick(&mut h, "Room of pc-01", "— no room —");
    assert!(
        sent(&fake).iter().any(|a| matches!(
            a,
            Action::UpdateComputer {
                id: 1,
                name: None,
                room_id: Some(0),
                exception_profile_id: None
            }
        )),
        "{:?}",
        sent(&fake)
    );
    pick(&mut h, "Exception of pc-02", "Free");
    assert!(sent(&fake).iter().any(|a| matches!(
        a,
        Action::UpdateComputer {
            id: 2,
            exception_profile_id: Some(1),
            ..
        }
    )));
}

#[test]
fn revoke_needs_confirmation() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Computers");
    h.get_by_label("Revoke pc-01").click();
    h.run();
    h.get_by_label_contains("enrolled again with a new code");
    h.get_by_label("No").click();
    h.run();
    assert!(
        !sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::RevokeComputer { .. }))
    );
    h.get_by_label("Revoke pc-01").click();
    h.run();
    h.get_by_label("Yes").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::RevokeComputer { id: 1 }))
    );
}

#[test]
fn add_user_sends_create_without_echoing_password() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Users");
    assert!(sent(&fake).iter().any(|a| matches!(a, Action::LoadUsers)));
    type_into(&mut h, "New login", "ion");
    type_into(&mut h, "New password", "teacher-pass-1");
    h.get_by_label("Add user").click();
    h.run();
    assert!(sent(&fake).iter().any(|a| matches!(
        a,
        Action::CreateUser { login, password, role: Role::Teacher }
            if login == "ion" && password.expose() == "teacher-pass-1"
    )));
    assert!(h.query_by_value("teacher-pass-1").is_none());
    assert!(h.query_by_label_contains("teacher-pass-1").is_none());
}

#[test]
fn settings_save() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Settings");
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::LoadSettings))
    );
    fake.push(Event::Settings(Settings {
        default_profile_id: 2,
        retention_days: 90,
    }));
    h.run();
    pick(&mut h, "Default profile", "Exam");
    h.get_by_label("Save settings").click();
    h.run();
    assert!(sent(&fake).iter().any(|a| matches!(
        a,
        Action::SaveSettings(Settings {
            default_profile_id: 3,
            retention_days: 90
        })
    )));
}

#[test]
fn connection_info_shows_commands_after_new_code() {
    let (mut h, fake) = signed_in(Role::Admin);
    h.get_by_label("Connection info…").click();
    h.run();
    h.get_by_label("New code").click();
    h.run();
    assert!(sent(&fake).iter().any(|a| matches!(
        a,
        Action::CreateAgentCode {
            room_id: 10,
            max_uses: 50,
            ttl_seconds: 86400
        }
    )));
    fake.push(Event::Code(EnrollCode {
        code: "ABCD-1234".into(),
        expires_at_unix: 0,
        max_uses: 50,
        kind: EnrollCodeKind::EnrollAgent as i32,
        room_id: 10,
    }));
    h.run();
    // First the online installers, downloaded from GitHub.
    h.get_by_label_contains("-Server 'wss://srv.school:8443' -Code 'ABCD-1234'");
    h.get_by_label_contains("| sudo sh -s -- wss://srv.school:8443 ABCD-1234");
    // The archive commands: guardian-setup.exe install …; install.sh <server> <code>.
    assert!(
        h.query_by_label_contains("guardian-setup.exe install --server")
            .is_none(),
        "the archive commands start folded"
    );
    h.get_by_label("Without internet: from the unpacked release archive")
        .click();
    h.run();
    h.get_by_label_contains(
        "guardian-setup.exe install --server wss://srv.school:8443 --code ABCD-1234",
    );
    h.get_by_label_contains("sudo ./install.sh wss://srv.school:8443 ABCD-1234");
}

#[test]
fn settings_copy_the_server_address_and_the_fingerprint() {
    use guardian_console::settings::{ConsoleSettings, Mode};
    let pin = "ab".repeat(32);
    let mut settings = ConsoleSettings::default();
    settings.mode = Some(Mode::Remote {
        server: "https://srv.school:8443".into(),
        cert_sha256: Some(pin.clone()),
    });
    let (mut h, fake) = harness(settings);
    fake.push(Event::Connection(
        guardian_console::backend::ConnState::Online,
    ));
    fake.push(Event::LoggedIn(user(Role::Admin)));
    fake.push(Event::Fleet(fleet()));
    h.run();
    open_tab(&mut h, "Settings");
    let mut copied = Vec::new();
    for button in ["Copy address", "Copy fingerprint"] {
        h.get_by_label(button).click();
        // One frame at a time: the copy command is in the output of the click's frame.
        for _ in 0..4 {
            h.step();
            for c in &h.output().platform_output.commands {
                if let egui::OutputCommand::CopyText(t) = c {
                    copied.push(t.clone());
                }
            }
        }
    }
    assert_eq!(copied, ["https://srv.school:8443".to_string(), pin]);
}

#[test]
fn change_mode_returns_to_setup() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Settings");
    h.get_by_label("Change mode…").click();
    h.run();
    h.get_by_label("Yes").click();
    h.run();
    assert!(sent(&fake).iter().any(|a| matches!(a, Action::ForgetMode)));
    h.get_by_label("Welcome to Guardian Console");
}

#[test]
fn works_storage_is_set_in_settings() {
    use guardian_proto::v1::WorksStorageInfo;
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Settings");
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::LoadWorksStorage))
    );
    fake.push(Event::Settings(Settings {
        default_profile_id: 2,
        retention_days: 90,
    }));
    fake.push(Event::WorksStorage(WorksStorageInfo {
        configured: false,
        remote_type: String::new(),
        path: "Guardian".into(),
    }));
    h.run();
    h.get_by_label("Not set up.");
    h.get_by_label("rclone remote").focus();
    h.run();
    h.get_by_label("rclone remote")
        .type_text("type = drive\ntoken = {}");
    h.run();
    h.get_by_label("Save works storage").click();
    h.run();
    assert!(
        sent(&fake).iter().any(|a| matches!(
            a,
            Action::SaveWorksStorage { config, path, clear: false }
                if config.expose() == "type = drive\ntoken = {}" && path == "Guardian"
        )),
        "{:?}",
        sent(&fake)
    );
    fake.push(Event::WorksStorage(WorksStorageInfo {
        configured: true,
        remote_type: "drive".into(),
        path: "Guardian".into(),
    }));
    h.run();
    h.get_by_label_contains("Set up: drive");
    h.get_by_label("Remove").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::SaveWorksStorage { clear: true, .. }))
    );
}

#[test]
fn agents_are_updated_from_settings() {
    use guardian_proto::v1::AgentUpdateInfo;
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Settings");
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::LoadAgentUpdate))
    );
    fake.push(Event::AgentUpdate(AgentUpdateInfo {
        latest: "3.0.1".into(),
        checked_at_unix: 1,
        check_error: String::new(),
        target: String::new(),
        server: None,
    }));
    h.run();
    h.get_by_label("Newest release on GitHub: 3.0.1");
    h.get_by_label("Check now").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::CheckAgentUpdate))
    );
    h.get_by_label("Update all agents to 3.0.1").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::SetAgentUpdate { version } if version == "3.0.1"))
    );
    fake.push(Event::AgentUpdate(AgentUpdateInfo {
        latest: "3.0.1".into(),
        checked_at_unix: 1,
        check_error: String::new(),
        target: "3.0.1".into(),
        server: None,
    }));
    h.run();
    assert!(h.query_by_label("Update all agents to 3.0.1").is_none());
    h.get_by_label_contains("Agents are asked to run 3.0.1");
    h.get_by_label("Stop updating").click();
    h.run();
    assert!(
        sent(&fake)
            .iter()
            .any(|a| matches!(a, Action::SetAgentUpdate { version } if version.is_empty()))
    );
}

#[test]
fn the_server_is_updated_from_settings_after_a_question() {
    use guardian_proto::v1::{AgentUpdateInfo, ServerUpdateInfo, ServerUpdateState};
    let info = |state: ServerUpdateState, supported| {
        Event::AgentUpdate(AgentUpdateInfo {
            server: Some(ServerUpdateInfo {
                version: "3.0.7".into(),
                supported,
                latest: "3.0.8".into(),
                state: state as i32,
                target: "3.0.8".into(),
                error: "it kept stopping".into(),
                at_unix: 1,
            }),
            ..Default::default()
        })
    };
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Settings");
    fake.push(info(ServerUpdateState::ServerUpdateNone, false));
    h.run();
    h.get_by_label_contains("run its install command again");
    fake.push(info(ServerUpdateState::ServerUpdateNone, true));
    h.run();
    h.get_by_label("Server version: 3.0.7");
    h.get_by_label("Update the server to 3.0.8").click();
    h.run();
    let asked = |fake: &guardian_console::testing::FakeBackend| {
        sent(fake)
            .iter()
            .any(|a| matches!(a, Action::UpdateServer { version } if version == "3.0.8"))
    };
    assert!(!asked(&fake), "only after Yes");
    h.get_by_label("Yes").click();
    h.run();
    assert!(asked(&fake));
    let loads = |fake: &guardian_console::testing::FakeBackend| {
        sent(fake)
            .iter()
            .filter(|a| matches!(a, Action::LoadAgentUpdate))
            .count()
    };
    let before = loads(&fake);
    fake.push(info(ServerUpdateState::ServerUpdateDownloading, true));
    h.run();
    h.get_by_label("Update to 3.0.8: downloading…");
    assert!(h.query_by_label("Update the server to 3.0.8").is_none());
    assert_eq!(
        loads(&fake),
        before + 1,
        "asks how it goes, not every frame"
    );
    fake.push(info(ServerUpdateState::ServerUpdateRolledBack, true));
    h.run();
    h.get_by_label_contains("the old one is back: it kept stopping");
    h.get_by_label("Update the server to 3.0.8");
}
