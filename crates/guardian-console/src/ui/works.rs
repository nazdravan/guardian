//! "Collect works" on screen: where to copy to, and how it goes.

use std::path::PathBuf;
use std::sync::mpsc::{Receiver, TryRecvError, channel};

use egui::RichText;

use crate::backend::Action;
use crate::fallback::works::{Report, State, Tally};

#[derive(Debug)]
struct Ask {
    room_id: i64,
    name: String,
    error: Option<String>,
}

/// The dialog and the progress window.
#[derive(Debug)]
pub struct WorksUi {
    folder: String,
    ask: Option<Ask>,
    /// The system's folder dialog is open (on its own thread).
    picking: Option<Receiver<Option<PathBuf>>>,
    report: Option<Report>,
    open: bool,
}

fn files(n: u32) -> String {
    format!("{n} {}", if n == 1 { "file" } else { "files" })
}

/// "12 files copied, 3 already here, 1 skipped (too big or too many)".
pub fn tally_text(t: &Tally) -> String {
    let mut s = match (t.copied, t.unchanged) {
        (0, 0) if t.kept + t.skipped + t.failed == 0 => "No files in Documents".to_string(),
        (0, _) => "Nothing new".to_string(),
        (n, _) => format!("{} copied", files(n)),
    };
    for (n, what) in [
        (t.unchanged, "already here"),
        (t.kept, "kept (changed here later)"),
        (t.skipped, "skipped (too big, too many or unreadable)"),
        (t.failed, "failed"),
    ] {
        if n > 0 {
            s.push_str(&format!(", {n} {what}"));
        }
    }
    if let Some(e) = &t.error {
        s.push_str(&format!(" — {e}"));
    }
    s
}

impl WorksUi {
    /// Starts with the folder used last.
    pub fn new(folder: PathBuf) -> WorksUi {
        WorksUi {
            folder: folder.display().to_string(),
            ask: None,
            picking: None,
            report: None,
            open: false,
        }
    }

    /// Asks where the works of a room go.
    pub fn start(&mut self, room_id: i64, name: String) {
        self.ask = Some(Ask {
            room_id,
            name,
            error: None,
        });
    }

    /// Progress from the backend.
    pub fn set_report(&mut self, r: Report) {
        if self.report.as_ref().is_none_or(|old| !old.running) {
            self.open = true;
        }
        self.report = Some(r);
    }

    /// Forgets everything (signed out).
    pub fn close(&mut self) {
        self.ask = None;
        self.report = None;
        self.open = false;
    }

    fn pick_folder(&mut self, ctx: &egui::Context) {
        let (tx, rx) = channel();
        let (start, ctx) = (PathBuf::from(self.folder.trim()), ctx.clone());
        let pick = move || {
            let mut d = rfd::FileDialog::new().set_title("Folder for the works");
            if start.is_dir() {
                d = d.set_directory(start);
            }
            let _ = tx.send(d.pick_folder());
            ctx.request_repaint();
        };
        // macOS only allows dialogs on the main thread.
        if cfg!(target_os = "macos") {
            pick();
        } else {
            std::thread::spawn(pick);
        }
        self.picking = Some(rx);
    }

    /// The dialog; `cloud`: the server can be asked to upload instead.
    pub fn dialog(&mut self, ui: &mut egui::Ui, cloud: bool) -> Option<Action> {
        match self.picking.as_ref().map(Receiver::try_recv) {
            Some(Ok(p)) => {
                if let Some(p) = p {
                    self.folder = p.display().to_string();
                }
                self.picking = None;
            }
            Some(Err(TryRecvError::Disconnected)) => self.picking = None,
            Some(Err(TryRecvError::Empty)) | None => {}
        }
        let mut ask = self.ask.take()?;
        let (mut out, mut close, mut pick) = (None, false, false);
        let modal = egui::Modal::new(ui.scope_id().with("collect-works")).show(ui.ctx(), |ui| {
            ui.set_max_width(520.0);
            ui.label(RichText::new(format!("Collect works from {}", ask.name)).strong());
            ui.add_space(6.0);
            ui.label(
                "Copies the Documents folder of whoever is signed in on each computer, over the \
                 school network. Only new or newer files are copied; nothing is deleted.",
            );
            ui.add_space(8.0);
            let l = ui.label("Folder on this computer");
            ui.horizontal(|ui| {
                let edit = ui
                    .add(egui::TextEdit::singleline(&mut self.folder).desired_width(400.0))
                    .labelled_by(l.id);
                if edit.changed() {
                    ask.error = None;
                }
                let free = self.picking.is_none();
                pick = ui.add_enabled(free, egui::Button::new("Browse…")).clicked();
            });
            if let Some(e) = &ask.error {
                ui.colored_label(ui.visuals().error_fg_color, e);
            }
            ui.add_space(12.0);
            ui.horizontal(|ui| {
                if ui.button("Cancel").clicked() {
                    close = true;
                }
                if ui.button("Collect to this computer").clicked() {
                    let folder = PathBuf::from(self.folder.trim());
                    if folder.is_absolute() {
                        out = Some(Action::CollectWorksLocal {
                            room_id: ask.room_id,
                            name: ask.name.clone(),
                            folder,
                        });
                    } else {
                        ask.error = Some("Pick a folder with its full path.".into());
                    }
                }
                if cloud
                    && ui
                        .button("Upload to the works storage")
                        .on_hover_text(
                            "Google Drive or another storage an administrator set in Settings",
                        )
                        .clicked()
                {
                    out = Some(Action::CollectWorks {
                        room_id: ask.room_id,
                        name: ask.name.clone(),
                    });
                }
            });
        });
        if pick {
            self.pick_folder(ui.ctx());
        }
        if !(close || out.is_some() || modal.should_close()) {
            self.ask = Some(ask);
        }
        out
    }

    /// The progress window.
    pub fn window(&mut self, ui: &mut egui::Ui) {
        let Some(r) = self.report.as_ref().filter(|_| self.open) else {
            return;
        };
        let mut open = true;
        egui::Window::new(format!("Works from {}", r.room))
            .id(egui::Id::unique("works-report"))
            .collapsible(false)
            .default_width(560.0)
            .open(&mut open)
            .show(ui.ctx(), |ui| {
                ui.horizontal(|ui| {
                    if r.running {
                        ui.spinner();
                        ui.label("Collecting…");
                    } else {
                        ui.label(r.summary());
                    }
                });
                ui.label(format!("In {}", r.folder.display()));
                ui.separator();
                egui::ScrollArea::vertical()
                    .max_height(360.0)
                    .show(ui, |ui| {
                        egui::Grid::new("works-rows")
                            .striped(true)
                            .num_columns(3)
                            .spacing([20.0, 4.0])
                            .show(ui, |ui| {
                                for row in &r.computers {
                                    ui.label(&row.name);
                                    match &row.state {
                                        State::Waiting => {
                                            ui.label("");
                                            ui.label("Waiting…");
                                        }
                                        State::Copying(n) => {
                                            ui.label("");
                                            ui.label(format!("Copying… {}", files(*n)));
                                        }
                                        State::Done { user, tally } => {
                                            ui.label(user);
                                            ui.label(tally_text(tally));
                                        }
                                        State::Failed(m) => {
                                            ui.label("");
                                            ui.colored_label(ui.visuals().error_fg_color, m);
                                        }
                                    }
                                    ui.end_row();
                                }
                            });
                    });
            });
        self.open = open;
    }
}
