#![cfg(feature = "testing")]
#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod uikit;

use egui_kittest::kittest::Queryable;
use guardian_console::backend::{Action, Event};
use guardian_proto::v1::{LocalWhitelistInfo, Role};
use uikit::*;

const EDITOR: &str = "Programs, one per line (e.g. calc.exe):";

fn open(
    role: Role,
) -> (
    egui_kittest::Harness<'static, App>,
    guardian_console::testing::FakeBackend,
) {
    let (mut h, fake) = signed_in(role);
    open_tab(&mut h, "Computers");
    h.get_by_label("Whitelist of pc-02").click();
    h.run();
    (h, fake)
}

fn saved(fake: &guardian_console::testing::FakeBackend) -> Option<(u64, Vec<String>)> {
    fake.sent().iter().rev().find_map(|a| match a {
        Action::SaveWhitelist { computer_id, apps } => Some((*computer_id, apps.clone())),
        _ => None,
    })
}

#[test]
fn the_computers_tab_opens_and_saves_a_computers_whitelist() {
    let (mut h, fake) = open(Role::Admin);
    assert!(
        fake.sent()
            .iter()
            .any(|a| matches!(a, Action::LoadWhitelist { computer_id: 2 }))
    );
    h.get_by_label_contains("Whitelist — pc-02");
    h.get_by_label("Loading…");

    fake.push(Event::Whitelist(LocalWhitelistInfo {
        computer_id: 2,
        reported: true,
        apps: vec![],
        reported_at_unix: guardian_console::kills::now_unix(),
        online: true,
        editable_now: true,
        ..Default::default()
    }));
    h.run();
    h.get_by_label_contains("On the computer: 0 programs");
    // Nothing changed yet: Save does nothing.
    h.get_by_label("Save").click();
    h.run();
    assert_eq!(saved(&fake), None);

    type_into(&mut h, EDITOR, "Calc.exe");
    h.get_by_label("Save").click();
    h.run();
    assert_eq!(saved(&fake), Some((2, vec!["calc.exe".to_string()])));
}

#[test]
fn a_bad_name_cannot_be_saved() {
    let (mut h, fake) = open(Role::Admin);
    fake.push(Event::Whitelist(LocalWhitelistInfo {
        computer_id: 2,
        reported: true,
        online: true,
        editable_now: true,
        ..Default::default()
    }));
    h.run();
    type_into(&mut h, EDITOR, "a/b");
    h.get_by_label_contains("Not a program name");
    h.get_by_label("Save").click();
    h.run();
    assert_eq!(saved(&fake), None);
}

#[test]
fn a_change_waiting_for_an_offline_computer_is_explained() {
    let (mut h, fake) = open(Role::Admin);
    fake.push(Event::Whitelist(LocalWhitelistInfo {
        computer_id: 2,
        reported: false,
        pending: true,
        pending_apps: vec!["word.exe".into()],
        error: "access denied".into(),
        online: false,
        ..Default::default()
    }));
    h.run();
    h.get_by_label("The computer has not reported its list yet.");
    h.get_by_label_contains("it applies the change when it connects");
    h.get_by_label_contains("The last change failed on the computer: access denied");
    // The editor shows the waiting change.
    h.get_by_label_contains("1 programs");
}

#[test]
fn teachers_have_no_whitelist_button() {
    let (h, _fake) = signed_in(Role::Teacher);
    assert_eq!(h.query_all_by_label("Whitelist of pc-02").count(), 0);
}
