#![cfg(feature = "testing")]
#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod uikit;

use egui_kittest::kittest::Queryable;
use guardian_console::backend::{Action, Event};
use guardian_console::kills::{KillsQuery, now_unix};
use guardian_proto::v1::{Kill, Role};
use uikit::*;

fn last_query(fake: &guardian_console::testing::FakeBackend) -> KillsQuery {
    fake.sent()
        .iter()
        .rev()
        .find_map(|a| match a {
            Action::LoadKills(q) => Some(*q),
            _ => None,
        })
        .expect("no LoadKills sent")
}

#[test]
fn a_room_shows_its_stopped_programs() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Stopped programs…").click();
    h.run();
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (10, 0));
    assert!(q.since_unix > 0 && q.since_unix <= now_unix());
    h.get_by_label("Loading…");

    let minute = now_unix() / 60 * 60;
    fake.push(Event::Kills(
        q,
        vec![
            Kill {
                computer_id: 1,
                minute_unix: minute,
                name: "roblox.exe".into(),
                user: "elev".into(),
                count: 12,
            },
            Kill {
                computer_id: 2,
                minute_unix: minute - 60,
                name: "steam.exe".into(),
                user: String::new(),
                count: 1,
            },
        ],
    ));
    h.run();
    h.get_by_label("roblox.exe");
    h.get_by_label("elev");
    h.get_by_label("×12");
    h.get_by_label("13 stops");
    h.get_by_label("—");
    assert!(h.query_all_by_label("pc-02").count() >= 1);
}

#[test]
fn rows_for_an_older_question_are_ignored() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Stopped programs…").click();
    h.run();
    let q = last_query(&fake);
    let stale = KillsQuery {
        computer_id: 99,
        ..q
    };
    fake.push(Event::Kills(
        stale,
        vec![Kill {
            computer_id: 1,
            minute_unix: 60,
            name: "old.exe".into(),
            user: String::new(),
            count: 1,
        }],
    ));
    h.run();
    assert!(h.query_by_label("old.exe").is_none());
    h.get_by_label("Loading…");
}

#[test]
fn a_computer_name_opens_its_own_list_and_filters_change_the_question() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("pc-01").click();
    h.run();
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (10, 1));
    fake.push(Event::Kills(q, vec![]));
    h.run();
    h.get_by_label_contains("No program was stopped");

    pick(&mut h, "Period", "Everything kept");
    let q = last_query(&fake);
    assert_eq!((q.computer_id, q.since_unix), (1, 0));

    pick(&mut h, "Computer", "All computers");
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id, q.since_unix), (10, 0, 0));
}

#[test]
fn the_tab_shows_every_room_and_filters_by_room() {
    let (mut h, fake) = signed_in(Role::Teacher);
    h.get_by_label("Stopped programs").click();
    h.run();
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (0, 0));
    let minute = now_unix() / 60 * 60;
    fake.push(Event::Kills(
        q,
        vec![Kill {
            computer_id: 2,
            minute_unix: minute,
            name: "steam.exe".into(),
            user: "elev".into(),
            count: 3,
        }],
    ));
    h.run();
    h.get_by_label("steam.exe");
    h.get_by_label("pc-02");

    pick(&mut h, "Room", "Sala 1");
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (10, 0));
    pick(&mut h, "Computer", "pc-01");
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (10, 1));
}

#[test]
fn the_computers_tab_opens_a_computers_stopped_programs() {
    let (mut h, fake) = signed_in(Role::Admin);
    open_tab(&mut h, "Computers");
    h.get_by_label("Stopped programs on pc-02").click();
    h.run();
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (10, 2));
    h.get_by_label_contains("Stopped programs — Sala 1");
}

#[test]
fn not_in_a_room_shows_only_computers_without_a_room() {
    use guardian_console::fleet::Fleet;
    use guardian_proto::v1::Computer;
    let (mut h, fake) = signed_in(Role::Admin);
    let f = fleet();
    let mut computers = f.raw_computers();
    computers.push(Computer {
        id: 3,
        name: "loose-pc".into(),
        room_id: 0,
        ..Default::default()
    });
    fake.push(Event::Fleet(Fleet::from_parts(
        f.raw_rooms(),
        computers,
        f.profiles().into_iter().cloned().collect(),
    )));
    h.run();
    let buttons: Vec<_> = h.query_all_by_label("Stopped programs…").collect();
    assert_eq!(buttons.len(), 2, "one for Sala 1, one for Not in a room");
    buttons[1].click();
    h.run();
    let q = last_query(&fake);
    assert_eq!((q.room_id, q.computer_id), (0, 0));
    let kill = |computer_id: u64, name: &str| Kill {
        computer_id,
        minute_unix: now_unix() / 60 * 60,
        name: name.into(),
        user: String::new(),
        count: 1,
    };
    fake.push(Event::Kills(
        q,
        vec![kill(1, "in-room.exe"), kill(3, "loose.exe")],
    ));
    h.run();
    h.get_by_label("loose.exe");
    assert!(h.query_by_label("in-room.exe").is_none());
}

fn tab_with_calc(
    role: Role,
) -> (
    egui_kittest::Harness<'static, App>,
    guardian_console::testing::FakeBackend,
) {
    let (mut h, fake) = signed_in(role);
    h.get_by_label("Stopped programs").click();
    h.run();
    let q = last_query(&fake);
    fake.push(Event::Kills(
        q,
        vec![Kill {
            computer_id: 1,
            minute_unix: now_unix() / 60 * 60,
            name: "calc.exe".into(),
            user: "elev".into(),
            count: 2,
        }],
    ));
    h.run();
    h.get_by_label("calc.exe");
    (h, fake)
}

#[test]
fn an_admin_allows_a_stopped_program_in_one_click() {
    use guardian_proto::v1::LocalWhitelistInfo;
    let (mut h, fake) = tab_with_calc(Role::Admin);
    h.get_by_label("Allow calc.exe on pc-01").click();
    h.run();
    assert!(
        fake.sent().iter().any(|a| matches!(
            a,
            Action::AllowProgram { computer_id: 1, name } if name == "calc.exe"
        )),
        "{:?}",
        fake.sent()
    );
    fake.push(Event::Whitelist(LocalWhitelistInfo {
        computer_id: 1,
        reported: true,
        apps: vec!["calc.exe".into()],
        online: true,
        ..Default::default()
    }));
    h.run();
    h.get_by_label("In whitelist");
    assert!(h.query_by_label("Allow calc.exe on pc-01").is_none());
    // pc-01 runs "Lecție" (a blocked list): adding to it would block the program.
    assert!(
        h.query_by_label("Allow calc.exe in profile Lecție")
            .is_none()
    );
}

/// The test fleet with pc-01 and pc-02 on "Examen" (apps `exam_apps`).
fn on_exam(exam_apps: &[&str]) -> guardian_console::fleet::Fleet {
    use guardian_console::fleet::Fleet;
    use guardian_proto::v1::Mode;
    let f = fleet();
    let mut rooms = f.raw_rooms();
    rooms[0].active_profile_id = 3;
    let mut computers = f.raw_computers();
    for c in &mut computers {
        c.effective_profile_id = 3;
    }
    let mut profiles: Vec<_> = f.profiles().into_iter().cloned().collect();
    for p in &mut profiles {
        if p.id == 3 {
            assert_eq!(p.mode, Mode::Whitelist as i32);
            p.apps = exam_apps.iter().map(|a| a.to_string()).collect();
        }
    }
    Fleet::from_parts(rooms, computers, profiles)
}

#[test]
fn an_admin_allows_a_program_in_the_whitelist_profile_of_the_room() {
    let (mut h, fake) = tab_with_calc(Role::Admin);
    fake.push(Event::Fleet(on_exam(&["word.exe"])));
    h.run();
    h.get_by_label("Allow calc.exe in profile Examen").click();
    h.run();
    assert!(
        fake.sent().iter().any(|a| matches!(
            a,
            Action::AllowInProfile { profile_id: 3, name } if name == "calc.exe"
        )),
        "{:?}",
        fake.sent()
    );
    fake.push(Event::Fleet(on_exam(&["calc.exe", "word.exe"])));
    h.run();
    h.get_by_label("In profile");
    assert!(
        h.query_by_label("Allow calc.exe in profile Examen")
            .is_none()
    );
}

#[test]
fn teachers_cannot_allow_programs() {
    let (h, _fake) = tab_with_calc(Role::Teacher);
    assert!(h.query_by_label("Allow calc.exe on pc-01").is_none());
    assert!(h.query_by_label("Allow").is_none());
    assert!(h.query_by_label("Allow in profile").is_none());
}
