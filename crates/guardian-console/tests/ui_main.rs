#![cfg(feature = "testing")]
#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod uikit;

use egui_kittest::kittest::Queryable;
use guardian_console::backend::{Action, ConnState, Event};
use guardian_console::embedded::EmbeddedState;
use guardian_console::fallback::works::{Report, Row, State, Tally};
use guardian_console::settings::{ConsoleSettings, Mode};
use guardian_proto::v1::Role;
use uikit::*;

#[test]
fn setup_remote_sends_connect() {
    let (mut h, fake) = harness(ConsoleSettings::default());
    h.get_by_label("Connect to a server").click();
    h.run();
    type_into(&mut h, "Server address", "https://srv.school");
    h.get_by_label("Connect").click();
    h.run();
    assert!(
        fake.sent().iter().any(|a| matches!(
            a,
            Action::Connect { server, cert_sha256: None } if server == "https://srv.school:8443"
        )),
        "{:?}",
        fake.sent()
    );
}

#[test]
fn setup_rejects_http() {
    let (mut h, fake) = harness(ConsoleSettings::default());
    h.get_by_label("Connect to a server").click();
    h.run();
    type_into(&mut h, "Server address", "http://x");
    h.run();
    h.get_by_label("Connect").click();
    h.run();
    h.get_by_label_contains("Use https://");
    assert!(fake.sent().is_empty(), "{:?}", fake.sent());
}

#[test]
fn setup_embedded_sends_start() {
    let (mut h, fake) = harness(ConsoleSettings::default());
    h.get_by_label("Run the server on this computer").click();
    h.run();
    h.get_by_label("Start the server").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::StartEmbedded {
            data_dir: None,
            port: 8443
        }
    )));
}

#[test]
fn first_admin_needs_matching_passwords() {
    let mut s = ConsoleSettings::default();
    s.mode = Some(Mode::Embedded { port: 8443 });
    let (mut h, fake) = harness(s);
    fake.push(Event::Connection(ConnState::NeedsLogin { can_init: true }));
    h.run();
    h.get_by_label_contains("Create the administrator account");
    type_into(&mut h, "Login", "admin");
    type_into(&mut h, "Password", "password-1");
    type_into(&mut h, "Repeat the password", "password-2");
    h.get_by_label("Create account").click();
    h.run();
    h.get_by_label_contains("do not match");
    assert!(fake.sent().is_empty());
}

#[test]
fn first_admin_sends_init() {
    let mut s = ConsoleSettings::default();
    s.mode = Some(Mode::Embedded { port: 8443 });
    let (mut h, fake) = harness(s);
    fake.push(Event::Connection(ConnState::NeedsLogin { can_init: true }));
    h.run();
    type_into(&mut h, "Login", "admin");
    type_into(&mut h, "Password", "password-1");
    type_into(&mut h, "Repeat the password", "password-1");
    h.get_by_label("Create account").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::Init { bootstrap_code, login, password }
            if bootstrap_code.is_empty() && login == "admin" && password.expose() == "password-1"
    )));
}

#[test]
fn sign_in_sends_login() {
    let (mut h, fake) = harness(remote());
    fake.push(Event::Connection(ConnState::NeedsLogin { can_init: false }));
    h.run();
    type_into(&mut h, "Login", "prof");
    type_into(&mut h, "Password", "secret-pass");
    h.run();
    h.get_by_label("Sign in").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::Login { login, password } if login == "prof" && password.expose() == "secret-pass"
    )));
}

#[test]
fn rooms_show_counts_and_computers() {
    let (h, _fake) = signed_in(Role::Admin);
    h.get_by_label("Sala 1");
    h.get_by_label("1/2 online");
    h.get_by_label("pc-01");
    h.get_by_label("Online");
    h.get_by_label_contains("Offline ·");
}

#[test]
fn switching_profile_sends_action() {
    let (mut h, fake) = signed_in(Role::Teacher);
    pick_profile(&mut h, "Exam");
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::SetRoomProfile {
            room_id: 10,
            profile_id: 3
        }
    )));
}

#[test]
fn free_profile_needs_confirmation() {
    let (mut h, fake) = signed_in(Role::Teacher);
    pick_profile(&mut h, "Free");
    h.get_by_label_contains("will run anything");
    assert!(fake.sent().is_empty());
    h.get_by_label("No").click();
    h.run();
    assert!(fake.sent().is_empty());
    assert!(h.query_by_label_contains("will run anything").is_none());
    pick_profile(&mut h, "Free");
    h.get_by_label("Yes").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::SetRoomProfile {
            room_id: 10,
            profile_id: 1
        }
    )));
}

#[test]
fn failed_embedded_is_red_with_reason() {
    let mut s = ConsoleSettings::default();
    s.mode = Some(Mode::Embedded { port: 8443 });
    let (mut h, fake) = harness(s);
    fake.push(Event::Embedded(EmbeddedState::Failed {
        reason: "Port 8443 is already in use — another Guardian server".into(),
    }));
    h.run();
    h.get_by_label_contains("Server is not running");
    h.get_by_label_contains("Port 8443 is already in use");
    assert!(h.query_by_label_contains("Server running").is_none());
}

#[test]
fn error_event_shows_banner_and_ui_survives() {
    let (mut h, fake) = signed_in(Role::Admin);
    fake.push(Event::Error("boom".into()));
    h.run();
    h.get_by_label("boom");
    h.run();
    h.get_by_label("Dismiss").click();
    h.run();
    assert!(h.query_by_label("boom").is_none());
}

#[test]
fn teacher_sees_only_room_controls() {
    let (h, _fake) = signed_in(Role::Teacher);
    for tab in ["Rooms", "Profiles", "Computers", "Users", "Settings"] {
        assert!(
            h.query_by_label(tab).is_none(),
            "{tab} visible to a teacher"
        );
    }
    h.get_by_label("Sala 1");
}

#[test]
fn admin_sees_the_admin_tabs() {
    let (h, _fake) = signed_in(Role::Admin);
    for tab in ["Rooms", "Profiles", "Computers", "Users", "Settings"] {
        h.get_by_label(tab);
    }
}

#[test]
fn logged_out_shows_reason() {
    let (mut h, fake) = signed_in(Role::Admin);
    fake.push(Event::LoggedOut {
        reason: Some("Your session has ended. Sign in again.".into()),
    });
    fake.push(Event::Connection(ConnState::NeedsLogin { can_init: false }));
    h.run();
    h.get_by_label("Your session has ended. Sign in again.");
    h.get_by_label("Sign in");
}

#[test]
fn reconnecting_is_shown_with_the_last_state() {
    let (mut h, fake) = signed_in(Role::Admin);
    fake.push(Event::Connection(ConnState::Reconnecting {
        attempt: 2,
        error: "Cannot reach the server".into(),
    }));
    h.run();
    h.get_by_label_contains("Reconnecting… (attempt 2)");
    h.get_by_label("Sala 1");
}

#[test]
fn failed_embedded_can_retry_or_change_mode() {
    let mut s = ConsoleSettings::default();
    s.mode = Some(Mode::Embedded { port: 8443 });
    let (mut h, fake) = harness(s);
    fake.push(Event::Embedded(EmbeddedState::Failed {
        reason: "Port 8443 is already in use".into(),
    }));
    h.run();
    h.get_by_label("Retry").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::StartEmbedded {
            data_dir: None,
            port: 8443
        }
    )));
    h.get_by_label("Change mode…").click();
    h.run();
    h.get_by_label("Yes").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(a, Action::ForgetMode)));
    h.get_by_label("Welcome to Guardian Console");
}

#[test]
fn unreachable_server_can_change_mode_without_signing_in() {
    let (mut h, fake) = harness(remote());
    fake.push(Event::Connection(ConnState::Reconnecting {
        attempt: 3,
        error: "Cannot reach the server".into(),
    }));
    h.run();
    h.get_by_label("Change mode…").click();
    h.run();
    h.get_by_label("Yes").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(a, Action::ForgetMode)));
}

#[test]
fn shut_down_all_asks_and_can_keep_the_room_off() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Shut down all…").click();
    h.run();
    h.get_by_label_contains("1 online computer will power off now");
    h.get_by_label_contains("1 offline: skipped");
    h.get_by_label("Cancel").click();
    h.run();
    assert!(fake.sent().is_empty(), "{:?}", fake.sent());
    assert!(h.query_by_label_contains("will power off now").is_none());

    h.get_by_label("Shut down all…").click();
    h.run();
    h.get_by_label("Keep them off").click();
    h.run();
    h.get_by_label("Shut down").click();
    h.run();
    assert!(
        fake.sent().iter().any(|a| matches!(
            a,
            Action::ShutdownRoom { room_id: 10, name, keep_off: true } if name == "Sala 1"
        )),
        "{:?}",
        fake.sent()
    );
}

#[test]
fn a_kept_off_room_can_be_let_start() {
    use guardian_proto::v1::{Room, WatchEvent, watch_event};
    let (mut h, fake) = signed_in(Role::Teacher);
    assert!(h.query_by_label("Let them start").is_none());
    let mut f = fleet();
    f.apply(WatchEvent {
        event: Some(watch_event::Event::Room(Room {
            id: 10,
            name: "Sala 1".into(),
            active_profile_id: 2,
            power_off: true,
        })),
    });
    fake.push(Event::Fleet(f));
    h.run();
    h.get_by_label_contains("Kept off");
    h.get_by_label("Let them start").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::SetRoomPower {
            room_id: 10,
            power_off: false
        }
    )));
}

#[test]
fn collect_works_is_sent_for_the_room() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Collect works…").click();
    h.run();
    h.get_by_label("Upload to the works storage").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::CollectWorks { room_id: 10, name } if name == "Sala 1"
    )));
}

#[test]
fn works_are_collected_to_a_folder_here() {
    let mut s = remote();
    let dir = tempfile::tempdir().unwrap();
    s.works_dir = Some(dir.path().to_path_buf());
    let (mut h, fake) = harness(s);
    fake.push(Event::Connection(ConnState::Online));
    fake.push(Event::LoggedIn(user(Role::Teacher)));
    fake.push(Event::Fleet(fleet()));
    h.run();
    h.get_by_label("Collect works…").click();
    h.run();
    h.get_by_label("Collect works from Sala 1");
    h.get_by_label("Collect to this computer").click();
    h.run();
    assert!(fake.sent().iter().any(|a| matches!(
        a,
        Action::CollectWorksLocal { room_id: 10, name, folder }
            if name == "Sala 1" && folder == dir.path()
    )));
    assert!(h.query_by_label("Collect to this computer").is_none());

    let row = |id, name: &str, state| Row {
        id,
        name: name.into(),
        state,
    };
    let mut r = Report {
        room: "Sala 1".into(),
        folder: dir.path().join("Sala 1"),
        running: false,
        computers: vec![
            row(
                1,
                "pc-01",
                State::Done {
                    user: "elev".into(),
                    tally: Tally {
                        copied: 2,
                        unchanged: 1,
                        ..Default::default()
                    },
                },
            ),
            row(2, "pc-02", State::Failed("No answer".into())),
        ],
    };
    fake.push(Event::Works(r.clone()));
    h.run();
    h.get_by_label("Sala 1 works: 2 files copied from 1 of 2 computers.");
    h.get_by_label("2 files copied, 1 already here");
    h.get_by_label("No answer");
    // Progress is shown while it runs (the spinner keeps drawing).
    r.running = true;
    r.computers[0].state = State::Copying(1);
    fake.push(Event::Works(r));
    h.step();
    h.step();
    h.get_by_label("Copying… 1 file");
}

#[test]
fn a_relative_folder_is_refused() {
    let mut s = remote();
    s.works_dir = Some("works".into());
    let (mut h, fake) = harness(s);
    fake.push(Event::Connection(ConnState::Online));
    fake.push(Event::LoggedIn(user(Role::Teacher)));
    fake.push(Event::Fleet(fleet()));
    h.run();
    h.get_by_label("Collect works…").click();
    h.run();
    h.get_by_label("Collect to this computer").click();
    h.run();
    h.get_by_label("Pick a folder with its full path.");
    assert!(fake.sent().is_empty(), "{:?}", fake.sent());
}

#[test]
fn open_link_asks_for_the_address_and_sends_it() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Open link…").click();
    h.run();
    h.get_by_label("Open a link on Sala 1");
    h.get_by_label("Cancel").click();
    h.run();
    assert!(fake.sent().is_empty(), "{:?}", fake.sent());
    assert!(h.query_by_label("Open a link on Sala 1").is_none());

    h.get_by_label("Open link…").click();
    h.run();
    h.get_by_label("Link").focus();
    h.run();
    h.get_by_label("Link").type_text("file:///etc/passwd");
    h.run();
    h.get_by_label("Open").click();
    h.run();
    h.get_by_label("the link must start with http:// or https://");
    assert!(fake.sent().is_empty(), "{:?}", fake.sent());

    h.get_by_label("Link").focus();
    h.run();
    for _ in 0.."file:///etc/passwd".len() {
        h.key_press(egui::Key::Backspace);
        h.run();
    }
    h.get_by_label("Link")
        .type_text("ro.wikipedia.org/wiki/Rust");
    h.run();
    h.get_by_label("Open").click();
    h.run();
    assert!(
        fake.sent().iter().any(|a| matches!(
            a,
            Action::OpenLink { room_id: 10, name, url }
                if name == "Sala 1" && url == "https://ro.wikipedia.org/wiki/Rust"
        )),
        "{:?}",
        fake.sent()
    );
    assert!(h.query_by_label("Open a link on Sala 1").is_none());
}
