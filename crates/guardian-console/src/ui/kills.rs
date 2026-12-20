//! "Stopped programs": which programs the agents closed, when and for whom. The
//! same view is drawn in a window (opened from a room, a computer or the
//! Computers tab) and in its own tab. Admins can add a stopped program to that
//! computer's whitelist from its row ("Allow"), or to the whitelist profile the
//! computer uses, for every computer using it ("Allow in profile").

use std::collections::HashMap;
use std::time::{Duration, Instant};

use egui::RichText;
use guardian_core::policy::AppName;
use guardian_proto::v1::{Kill, LocalWhitelistInfo, Mode, Profile};

use crate::backend::Action;
use crate::fleet::{ComputerView, Fleet};
use crate::kills::{KillsQuery, Period, now_unix, time_text, whitelist_names};

/// The view refreshes itself this often while it is shown.
const REFRESH_EVERY: Duration = Duration::from_secs(30);

/// Which computers.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RoomFilter {
    /// Every computer the user may see.
    All,
    /// Computers now in this room.
    Room(i64),
    /// Computers without a room (admins).
    NoRoom,
}

/// What the view shows.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Scope {
    /// Which computers.
    pub room: RoomFilter,
    /// One computer (0 = every computer of `room`).
    pub computer_id: u64,
}

impl Scope {
    /// One room (or [`RoomFilter::NoRoom`] for `room_id == 0`), every computer.
    pub fn room(room_id: i64) -> Scope {
        Scope {
            room: if room_id == 0 {
                RoomFilter::NoRoom
            } else {
                RoomFilter::Room(room_id)
            },
            computer_id: 0,
        }
    }

    /// One computer of a room (`room_id == 0`: without a room).
    pub fn computer(room_id: i64, computer_id: u64) -> Scope {
        Scope {
            computer_id,
            ..Scope::room(room_id)
        }
    }
}

/// The state of one view.
#[derive(Debug)]
pub struct KillsUi {
    scope: Option<Scope>,
    period: Period,
    asked: Option<(KillsQuery, Instant)>,
    rows: Option<Vec<Kill>>,
    /// Whitelists the console has seen, by computer (to mark allowed rows).
    whitelists: HashMap<u64, Vec<String>>,
}

impl Default for KillsUi {
    fn default() -> Self {
        KillsUi {
            scope: None,
            period: Period::Today,
            asked: None,
            rows: None,
            whitelists: HashMap::new(),
        }
    }
}

fn room_title(fleet: &Fleet, room: RoomFilter) -> String {
    match room {
        RoomFilter::All => "All rooms".into(),
        RoomFilter::NoRoom => "Not in a room".into(),
        RoomFilter::Room(id) => fleet
            .room_name(id)
            .map_or_else(|| format!("room {id}"), str::to_string),
    }
}

impl KillsUi {
    /// Shows `scope` and asks for its rows.
    pub fn open(&mut self, scope: Scope) -> Option<Action> {
        self.scope = Some(scope);
        self.rows = None;
        self.asked = None;
        self.refresh()
    }

    /// Stops showing anything.
    pub fn close(&mut self) {
        *self = KillsUi::default();
    }

    fn query(&self) -> Option<KillsQuery> {
        let s = self.scope?;
        Some(KillsQuery {
            room_id: match s.room {
                RoomFilter::Room(id) => id,
                RoomFilter::All | RoomFilter::NoRoom => 0,
            },
            computer_id: s.computer_id,
            since_unix: self.period.since(now_unix()),
        })
    }

    fn refresh(&mut self) -> Option<Action> {
        let q = self.query()?;
        self.asked = Some((q, Instant::now()));
        Some(Action::LoadKills(q))
    }

    /// Rows from the server; ignored unless they answer the last question.
    pub fn set_rows(&mut self, q: KillsQuery, rows: Vec<Kill>) {
        if self.asked.is_some_and(|(a, _)| a == q) {
            self.rows = Some(rows);
        }
    }

    /// A computer's whitelist as the server last described it.
    pub fn note_whitelist(&mut self, info: &LocalWhitelistInfo) {
        self.whitelists
            .insert(info.computer_id, whitelist_names(info).to_vec());
    }

    fn allowed(&self, computer_id: u64, name: &AppName) -> bool {
        self.whitelists
            .get(&computer_id)
            .is_some_and(|l| l.iter().any(|n| n == name.as_str()))
    }

    /// The computers `room` covers.
    fn computers(fleet: &Fleet, room: RoomFilter) -> Vec<ComputerView> {
        match room {
            RoomFilter::All => fleet.computers(),
            RoomFilter::NoRoom => fleet.unassigned(),
            RoomFilter::Room(id) => fleet
                .rooms()
                .into_iter()
                .find(|r| r.id == id)
                .map(|r| r.computers)
                .unwrap_or_default(),
        }
    }

    /// The title of a window showing this view.
    fn title(&self, fleet: &Fleet) -> String {
        let room = self.scope.map_or(RoomFilter::All, |s| s.room);
        format!("Stopped programs — {}", room_title(fleet, room))
    }

    /// Draws the window (when open); returns a request for the backend.
    /// `can_allow`: rows get an "Allow" button (admins).
    pub fn window(
        &mut self,
        ctx: &egui::Context,
        fleet: &Fleet,
        can_allow: bool,
    ) -> Option<Action> {
        self.scope?;
        let mut open = true;
        let mut out = None;
        egui::Window::new(self.title(fleet))
            .id(egui::Id::unique("kills-window"))
            .collapsible(false)
            .default_size([680.0, 460.0])
            .open(&mut open)
            .show(ctx, |ui| {
                out = self.body(ui, fleet, false, can_allow, "kills-window");
            });
        if !open {
            self.close();
            return None;
        }
        out
    }

    /// Draws the view in place (the tab, with a room filter); returns a request
    /// for the backend.
    pub fn inline(&mut self, ui: &mut egui::Ui, fleet: &Fleet, can_allow: bool) -> Option<Action> {
        if self.scope.is_none() {
            return self.open(Scope {
                room: RoomFilter::All,
                computer_id: 0,
            });
        }
        self.body(ui, fleet, true, can_allow, "kills-tab")
    }

    /// The "Allow" button of one row, or "In whitelist" once the console saw
    /// the program in that computer's whitelist.
    fn allow_cell(&self, ui: &mut egui::Ui, r: &Kill, computer: &str, out: &mut Option<Action>) {
        let Ok(name) = AppName::parse(&r.name) else {
            ui.label("");
            return;
        };
        if self.allowed(r.computer_id, &name) {
            ui.label(RichText::new("In whitelist").weak())
                .on_hover_text("This computer's whitelist has it: it runs when the profile allows only listed apps.");
            return;
        }
        let a11y = format!("Allow {} on {computer}", r.name);
        let b = ui.button("Allow").on_hover_text(format!(
            "Add {} to {computer}'s whitelist, so it is not stopped when the profile allows only \
             listed apps. A program on a blocked list is still stopped.",
            r.name
        ));
        b.widget_info(move || egui::WidgetInfo::labeled(egui::Role::Button, true, &a11y));
        if b.clicked() {
            *out = Some(Action::AllowProgram {
                computer_id: r.computer_id,
                name: r.name.clone(),
            });
        }
    }

    fn body(
        &mut self,
        ui: &mut egui::Ui,
        fleet: &Fleet,
        room_picker: bool,
        can_allow: bool,
        salt: &str,
    ) -> Option<Action> {
        let scope = self.scope?;
        let mut new_scope = scope;
        let mut changed = false;
        let mut allow = None;
        let mut refresh = self
            .asked
            .is_some_and(|(_, at)| at.elapsed() >= REFRESH_EVERY);
        let computers = Self::computers(fleet, scope.room);
        let all = fleet.computers();
        let name_of = |id: u64| {
            all.iter()
                .find(|c| c.id == id)
                .map_or_else(|| format!("computer {id}"), |c| c.name.clone())
        };
        ui.horizontal_wrapped(|ui| {
            if room_picker {
                egui::ComboBox::new((salt, "room"), "Room")
                    .selected_text(room_title(fleet, scope.room))
                    .show_ui(ui, |ui| {
                        let mut options = vec![RoomFilter::All];
                        options.extend(fleet.rooms().iter().map(|r| RoomFilter::Room(r.id)));
                        if !fleet.unassigned().is_empty() {
                            options.push(RoomFilter::NoRoom);
                        }
                        for o in options {
                            if ui
                                .selectable_label(scope.room == o, room_title(fleet, o))
                                .clicked()
                                && scope.room != o
                            {
                                new_scope = Scope {
                                    room: o,
                                    computer_id: 0,
                                };
                            }
                        }
                    });
                ui.add_space(12.0);
            }
            let current = if scope.computer_id == 0 {
                "All computers".to_string()
            } else {
                name_of(scope.computer_id)
            };
            egui::ComboBox::new((salt, "computer"), "Computer")
                .selected_text(current)
                .show_ui(ui, |ui| {
                    if ui
                        .selectable_label(scope.computer_id == 0, "All computers")
                        .clicked()
                    {
                        new_scope.computer_id = 0;
                    }
                    for c in &computers {
                        if ui
                            .selectable_label(scope.computer_id == c.id, &c.name)
                            .clicked()
                        {
                            new_scope.computer_id = c.id;
                        }
                    }
                });
            ui.add_space(12.0);
            egui::ComboBox::new((salt, "period"), "Period")
                .selected_text(self.period.label())
                .show_ui(ui, |ui| {
                    for p in Period::ALL {
                        if ui.selectable_label(self.period == p, p.label()).clicked()
                            && self.period != p
                        {
                            self.period = p;
                            changed = true;
                        }
                    }
                });
            ui.add_space(12.0);
            if ui.button("Refresh").clicked() {
                refresh = true;
            }
        });
        ui.separator();
        // The server has no "without a room" filter: those rows are picked here.
        let rows: Option<Vec<&Kill>> = self.rows.as_ref().map(|rows| {
            rows.iter()
                .filter(|r| {
                    scope.room != RoomFilter::NoRoom
                        || computers.iter().any(|c| c.id == r.computer_id)
                })
                .collect()
        });
        match rows {
            None => {
                ui.label("Loading…");
            }
            Some(rows) if rows.is_empty() => {
                ui.label(format!(
                    "No program was stopped ({}).",
                    self.period.label().to_lowercase()
                ));
            }
            Some(rows) => {
                let total: u64 = rows.iter().map(|r| u64::from(r.count)).sum();
                ui.label(format!("{total} stops"));
                let now = now_unix();
                egui::ScrollArea::vertical()
                    .id_salt((salt, "scroll"))
                    .show(ui, |ui| {
                        egui::Grid::new((salt, "grid"))
                            .striped(true)
                            .num_columns(if can_allow { 6 } else { 5 })
                            .spacing([18.0, 4.0])
                            .show(ui, |ui| {
                                for h in ["Time", "Computer", "Program", "User"] {
                                    ui.label(RichText::new(h).strong());
                                }
                                ui.label(RichText::new("Starts").strong()).on_hover_text(
                                    "How many times the program was started and closed. \
                                     Several processes closed within a few seconds \
                                     (helpers, background starts) count as one start.",
                                );
                                if can_allow {
                                    ui.label("");
                                }
                                ui.end_row();
                                for r in rows {
                                    ui.label(time_text(r.minute_unix, now));
                                    ui.label(name_of(r.computer_id));
                                    ui.label(&r.name);
                                    ui.label(if r.user.is_empty() { "—" } else { &r.user });
                                    ui.label(format!("×{}", r.count));
                                    if can_allow {
                                        let profile = all
                                            .iter()
                                            .find(|c| c.id == r.computer_id)
                                            .and_then(|c| fleet.profile(c.profile_id));
                                        ui.horizontal(|ui| {
                                            self.allow_cell(
                                                ui,
                                                r,
                                                &name_of(r.computer_id),
                                                &mut allow,
                                            );
                                            profile_cell(ui, fleet, r, profile, &mut allow);
                                        });
                                    }
                                    ui.end_row();
                                }
                            });
                    });
            }
        }
        if allow.is_some() {
            return allow;
        }
        if new_scope != scope {
            self.scope = Some(new_scope);
            changed = true;
        }
        if changed {
            self.rows = None;
        }
        if changed || refresh {
            return self.refresh();
        }
        None
    }
}

/// The "Allow in profile" button of one row: only when the computer's profile
/// allows only listed apps; "In profile" once the profile has the program.
fn profile_cell(
    ui: &mut egui::Ui,
    fleet: &Fleet,
    r: &Kill,
    profile: Option<&Profile>,
    out: &mut Option<Action>,
) {
    let Some(p) = profile.filter(|p| p.mode == Mode::Whitelist as i32) else {
        return;
    };
    let Ok(name) = AppName::parse(&r.name) else {
        return;
    };
    if p.apps.iter().any(|a| a.eq_ignore_ascii_case(name.as_str())) {
        ui.label(RichText::new("In profile").weak())
            .on_hover_text(format!(
                "Profile {:?} has it: it runs on every computer using the profile.",
                p.name
            ));
        return;
    }
    let rooms: Vec<String> = fleet
        .rooms()
        .into_iter()
        .filter(|room| room.profile.as_ref().is_some_and(|rp| rp.id == p.id))
        .map(|room| room.name)
        .collect();
    let used_by = if rooms.is_empty() {
        String::new()
    } else {
        format!(" (now: {})", rooms.join(", "))
    };
    let a11y = format!("Allow {} in profile {}", r.name, p.name);
    let b = ui.button("Allow in profile").on_hover_text(format!(
        "Add {} to profile {:?}, so it is not stopped on any computer using that profile{used_by}.",
        r.name, p.name
    ));
    b.widget_info(move || egui::WidgetInfo::labeled(egui::Role::Button, true, &a11y));
    if b.clicked() {
        *out = Some(Action::AllowInProfile {
            profile_id: p.id,
            name: r.name.clone(),
        });
    }
}
