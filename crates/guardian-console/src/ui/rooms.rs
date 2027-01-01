//! The teacher's view: each room with its profile switch and its computers.

use egui::RichText;
use guardian_proto::v1::Mode as PMode;

use crate::fleet::{ComputerView, Fleet, RoomView};
use crate::ui::kills::Scope;

/// A profile change the user asked for.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ProfileChoice {
    /// Room.
    pub room_id: i64,
    /// Room name.
    pub room_name: String,
    /// Chosen profile.
    pub profile_id: i64,
    /// Whether it is a `free` profile (needs confirmation).
    pub free: bool,
    /// Computers in the room.
    pub computers: usize,
}

/// "Shut down all…" on a room.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ShutdownChoice {
    /// Room.
    pub room_id: i64,
    /// Room name.
    pub room_name: String,
    /// Computers online now.
    pub online: usize,
    /// Computers in the room.
    pub computers: usize,
}

/// What the user picked in the overview.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Picked {
    /// A profile switch.
    pub profile: Option<ProfileChoice>,
    /// Open "Stopped programs" for this scope.
    pub kills: Option<Scope>,
    /// Shut a room down (asks first).
    pub shutdown: Option<ShutdownChoice>,
    /// Let a kept-off room start again.
    pub let_start: Option<i64>,
    /// Collect the room's Documents (asks where to; room id, name).
    pub collect: Option<(i64, String)>,
    /// Open a link on the room's computers (asks for it; room id, name).
    pub open_link: Option<(i64, String)>,
}

/// The red used for "kept off" and the shutdown button.
pub const POWER_RED: egui::Color32 = egui::Color32::from_rgb(0xb3, 0x26, 0x1e);

/// Draws the computers; with `kills`, a name opens its stopped programs.
fn computers_table(
    ui: &mut egui::Ui,
    id: &str,
    list: &[ComputerView],
    room_id: i64,
    kills: bool,
) -> Option<Scope> {
    let mut picked = None;
    egui::Grid::new(id)
        .striped(true)
        .num_columns(3)
        .spacing([24.0, 4.0])
        .show(ui, |ui| {
            for c in list {
                if kills {
                    let r = ui
                        .link(&c.name)
                        .on_hover_text("Programs stopped on this computer");
                    if r.clicked() {
                        picked = Some(Scope::computer(room_id, c.id));
                    }
                } else {
                    ui.label(&c.name);
                }
                let colour = if c.online {
                    egui::Color32::from_rgb(0x1f, 0x7a, 0x3d)
                } else {
                    egui::Color32::GRAY
                };
                ui.horizontal(|ui| {
                    // A dot drawn as a shape: "●" is not in egui's built-in fonts.
                    let (rect, _) =
                        ui.allocate_exact_size(egui::vec2(10.0, 10.0), egui::Sense::hover());
                    ui.painter().circle_filled(rect.center(), 4.0, colour);
                    ui.label(RichText::new(&c.connection).color(colour));
                });
                let p = c.profile.clone().unwrap_or_default();
                if c.exception {
                    ui.label(format!("{p} (exception)"));
                } else {
                    ui.label(p);
                }
                ui.end_row();
            }
        });
    picked
}

fn room_card(
    ui: &mut egui::Ui,
    fleet: &Fleet,
    r: &RoomView,
    allow_free: bool,
    kills: bool,
) -> Picked {
    let mut choice = None;
    let mut picked_kills = None;
    let mut shutdown = None;
    let mut let_start = None;
    let mut collect = None;
    let mut open_link = None;
    egui::Frame::group(ui.style()).show(ui, |ui| {
        ui.set_width(ui.available_width());
        ui.horizontal(|ui| {
            ui.label(RichText::new(&r.name).strong().size(16.0));
            ui.label(format!("{}/{} online", r.online, r.computers.len()));
            ui.add_space(16.0);
            let current = r
                .profile
                .as_ref()
                .map(|p| p.name.clone())
                .unwrap_or_else(|| "—".into());
            egui::ComboBox::new(("room-profile", r.id), "Profile")
                .selected_text(current)
                .show_ui(ui, |ui| {
                    for p in fleet.profiles() {
                        if !allow_free && p.mode == PMode::Free as i32 {
                            continue;
                        }
                        let selected = r.profile.as_ref().is_some_and(|c| c.id == p.id);
                        if ui.selectable_label(selected, &p.name).clicked() && !selected {
                            choice = Some(ProfileChoice {
                                room_id: r.id,
                                room_name: r.name.clone(),
                                profile_id: p.id,
                                free: p.mode == PMode::Free as i32,
                                computers: r.computers.len(),
                            });
                        }
                    }
                });
            if !r.computers.is_empty() {
                ui.add_space(16.0);
                if ui
                    .button("Collect works…")
                    .on_hover_text("Copy the Documents folder of every computer here")
                    .clicked()
                {
                    collect = Some((r.id, r.name.clone()));
                }
            }
            if kills {
                if r.computers.is_empty() {
                    ui.add_space(16.0);
                }
                if ui.button("Stopped programs…").clicked() {
                    picked_kills = Some(Scope::room(r.id));
                }
                if !r.computers.is_empty()
                    && ui
                        .button("Open link…")
                        .on_hover_text("Open a web page in the browser of every computer here")
                        .clicked()
                {
                    open_link = Some((r.id, r.name.clone()));
                }
                if !r.computers.is_empty()
                    && ui
                        .button(RichText::new("Shut down all…").color(POWER_RED))
                        .on_hover_text("Power off every computer of this room now")
                        .clicked()
                {
                    shutdown = Some(ShutdownChoice {
                        room_id: r.id,
                        room_name: r.name.clone(),
                        online: r.online,
                        computers: r.computers.len(),
                    });
                }
            }
        });
        if kills && r.power_off {
            ui.horizontal(|ui| {
                ui.label(
                    RichText::new(
                        "Kept off: a computer started here shuts down as soon as it reaches the server.",
                    )
                    .color(POWER_RED)
                    .strong(),
                );
                if ui.button("Let them start").clicked() {
                    let_start = Some(r.id);
                }
            });
        }
        ui.add_space(4.0);
        if r.computers.is_empty() {
            ui.label("No computers in this room yet — use Connection info… to enroll them.");
        } else {
            let id = format!("room-computers-{}", r.id);
            if let Some(k) = computers_table(ui, &id, &r.computers, r.id, kills) {
                picked_kills = Some(k);
            }
        }
    });
    Picked {
        profile: choice,
        kills: picked_kills,
        shutdown,
        let_start,
        collect,
        open_link,
    }
}

/// Draws every room; returns what the user picked. `server: false` (fallback
/// mode) leaves the free profiles and the stopped programs out.
pub fn show(ui: &mut egui::Ui, fleet: &Fleet, admin: bool, server: bool) -> Picked {
    let mut picked = Picked::default();
    let rooms = fleet.rooms();
    if rooms.is_empty() {
        ui.label(if admin {
            "No rooms yet. An administrator creates them in Rooms."
        } else {
            "You have no rooms yet. Ask an administrator to give you one."
        });
    }
    for r in &rooms {
        let p = room_card(ui, fleet, r, server, server);
        if p.profile.is_some() {
            picked.profile = p.profile;
        }
        if p.kills.is_some() {
            picked.kills = p.kills;
        }
        if p.shutdown.is_some() {
            picked.shutdown = p.shutdown;
        }
        if p.let_start.is_some() {
            picked.let_start = p.let_start;
        }
        if p.collect.is_some() {
            picked.collect = p.collect;
        }
        if p.open_link.is_some() {
            picked.open_link = p.open_link;
        }
        ui.add_space(8.0);
    }
    if admin {
        let loose = fleet.unassigned();
        if !loose.is_empty() {
            ui.horizontal(|ui| {
                ui.label(RichText::new("Not in a room").strong());
                if server {
                    ui.add_space(16.0);
                    if ui.button("Stopped programs…").clicked() {
                        picked.kills = Some(Scope::room(0));
                    }
                }
            });
            if let Some(k) = computers_table(ui, "unassigned", &loose, 0, server) {
                picked.kills = Some(k);
            }
        }
    }
    picked
}
