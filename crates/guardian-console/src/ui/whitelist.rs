//! "Whitelist": a computer's local `whitelist.txt` — the programs allowed on
//! that computer in whitelist mode, on top of the profile's list. The agent
//! reports the file; a change is written by the agent (now, or when the
//! computer connects).

use std::time::{Duration, Instant};

use egui::{Color32, RichText};
use guardian_core::policy::AppName;
use guardian_proto::v1::LocalWhitelistInfo;

use crate::backend::Action;
use crate::kills::{now_unix, time_text};

/// Asked again this often while a change waits for the computer.
const REFRESH_PENDING: Duration = Duration::from_secs(3);
/// Asked again this often otherwise.
const REFRESH_EVERY: Duration = Duration::from_secs(30);

/// The state of the window.
#[derive(Debug, Default)]
pub struct WhitelistUi {
    /// The computer shown: id and name.
    computer: Option<(u64, String)>,
    info: Option<LocalWhitelistInfo>,
    /// The editor: one program per line.
    text: String,
    /// The text differs from what the server last said.
    edited: bool,
    asked: Option<Instant>,
}

/// Program names in `text` (blank lines skipped) and the lines that are not
/// valid names.
pub fn parse_lines(text: &str) -> (Vec<String>, Vec<String>) {
    let mut names = Vec::new();
    let mut bad = Vec::new();
    for line in text.lines().map(str::trim).filter(|l| !l.is_empty()) {
        match AppName::parse(line) {
            Ok(a) => names.push(a.as_str().to_string()),
            Err(_) => bad.push(line.to_string()),
        }
    }
    names.sort();
    names.dedup();
    (names, bad)
}

impl WhitelistUi {
    /// Shows computer `id` and asks for its list.
    pub fn open(&mut self, id: u64, name: &str) -> Action {
        *self = WhitelistUi {
            computer: Some((id, name.to_string())),
            asked: Some(Instant::now()),
            ..WhitelistUi::default()
        };
        Action::LoadWhitelist { computer_id: id }
    }

    /// Stops showing anything.
    pub fn close(&mut self) {
        *self = WhitelistUi::default();
    }

    /// The server's answer; ignored for another computer. The editor follows
    /// it unless the user has changed the text.
    pub fn set_info(&mut self, info: LocalWhitelistInfo) {
        if self.computer.as_ref().map(|c| c.0) != Some(info.computer_id) {
            return;
        }
        if !self.edited {
            let names = if info.pending {
                &info.pending_apps
            } else {
                &info.apps
            };
            self.text = lines(names);
        }
        self.info = Some(info);
    }

    /// Draws the window (when open); returns a request for the backend.
    pub fn window(&mut self, ctx: &egui::Context) -> Option<Action> {
        let (id, name) = self.computer.clone()?;
        let mut open = true;
        let mut out = None;
        egui::Window::new(format!("Whitelist — {name}"))
            .id(egui::Id::unique("whitelist-window"))
            .collapsible(false)
            .default_size([420.0, 480.0])
            .open(&mut open)
            .show(ctx, |ui| out = self.body(ui, id));
        if !open {
            self.close();
            return None;
        }
        if out.is_none() {
            let every = if self.info.as_ref().is_some_and(|i| i.pending) {
                REFRESH_PENDING
            } else {
                REFRESH_EVERY
            };
            if self.asked.is_some_and(|at| at.elapsed() >= every) {
                out = Some(self.ask(id));
            }
            ctx.request_repaint_after(every);
        }
        out
    }

    fn ask(&mut self, id: u64) -> Action {
        self.asked = Some(Instant::now());
        Action::LoadWhitelist { computer_id: id }
    }

    fn body(&mut self, ui: &mut egui::Ui, id: u64) -> Option<Action> {
        let mut out = None;
        ui.label(
            "Programs allowed on this computer when its profile is \"Allow only the listed \
             apps\", on top of the profile's list.",
        );
        ui.add_space(6.0);
        let Some(info) = self.info.clone() else {
            ui.label("Loading…");
            return None;
        };
        if info.reported {
            ui.label(format!(
                "On the computer: {} programs (reported {}).",
                info.apps.len(),
                time_text(info.reported_at_unix, now_unix())
            ));
        } else {
            ui.label("The computer has not reported its list yet.");
        }
        if info.pending {
            let why = if !info.online {
                "The computer is offline; it applies the change when it connects."
            } else if !info.editable_now {
                "The agent on this computer is too old to apply it."
            } else {
                "Waiting for the computer to apply the change…"
            };
            ui.label(RichText::new(why).color(Color32::from_rgb(0xd0, 0x9a, 0x30)));
        }
        if !info.error.is_empty() {
            ui.label(
                RichText::new(format!(
                    "The last change failed on the computer: {}",
                    info.error
                ))
                .color(Color32::from_rgb(0xe0, 0x50, 0x50)),
            );
        }
        ui.add_space(6.0);
        let label = ui.label("Programs, one per line (e.g. calc.exe):");
        let edit = egui::ScrollArea::vertical()
            .max_height(280.0)
            .show(ui, |ui| {
                ui.add(
                    egui::TextEdit::multiline(&mut self.text)
                        .desired_rows(12)
                        .desired_width(f32::INFINITY)
                        .code_editor(),
                )
                .labelled_by(label.id)
            })
            .inner;
        if edit.changed() {
            self.edited = true;
        }
        let (names, bad) = parse_lines(&self.text);
        if !bad.is_empty() {
            ui.label(
                RichText::new(format!(
                    "Not a program name (3-64 letters, digits, space, '.', '_', '-'): {}",
                    bad.join(", ")
                ))
                .color(Color32::from_rgb(0xe0, 0x50, 0x50)),
            );
        }
        ui.add_space(6.0);
        ui.horizontal(|ui| {
            let can_save = self.edited && bad.is_empty();
            if ui
                .add_enabled(can_save, egui::Button::new("Save"))
                .clicked()
            {
                self.edited = false;
                self.asked = Some(Instant::now());
                out = Some(Action::SaveWhitelist {
                    computer_id: id,
                    apps: names.clone(),
                });
            }
            if ui
                .add_enabled(self.edited, egui::Button::new("Undo changes"))
                .clicked()
            {
                self.edited = false;
                let names = if info.pending {
                    &info.pending_apps
                } else {
                    &info.apps
                };
                self.text = lines(names);
            }
            if ui.button("Refresh").clicked() {
                out = Some(self.ask(id));
            }
            ui.label(format!("{} programs", names.len()));
        });
        out
    }
}

fn lines(names: &[String]) -> String {
    let mut s = names.join("\n");
    if !s.is_empty() {
        s.push('\n');
    }
    s
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lines_are_parsed_sorted_and_checked() {
        let (names, bad) = parse_lines(" Word.exe\n\ncalc.exe\nword.exe\na/b\nx\n");
        assert_eq!(names, ["calc.exe", "word.exe"]);
        assert_eq!(bad, ["a/b", "x"]);
    }

    #[test]
    fn answers_for_another_computer_are_ignored_and_edits_are_kept() {
        let mut w = WhitelistUi::default();
        w.open(1, "pc-01");
        w.set_info(LocalWhitelistInfo {
            computer_id: 2,
            apps: vec!["x.exe".into()],
            ..Default::default()
        });
        assert!(w.info.is_none());
        w.set_info(LocalWhitelistInfo {
            computer_id: 1,
            reported: true,
            apps: vec!["calc.exe".into()],
            ..Default::default()
        });
        assert_eq!(w.text, "calc.exe\n");
        w.text.push_str("paint.exe\n");
        w.edited = true;
        w.set_info(LocalWhitelistInfo {
            computer_id: 1,
            reported: true,
            apps: vec!["calc.exe".into(), "word.exe".into()],
            ..Default::default()
        });
        assert_eq!(w.text, "calc.exe\npaint.exe\n");
    }
}
