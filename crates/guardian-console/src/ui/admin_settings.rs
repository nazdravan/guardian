//! Admin: school settings, and the console's own mode.

use guardian_proto::v1::Settings;

use guardian_core::update::Version;
use guardian_proto::v1::ServerUpdateState as Update;

use super::{Confirm, ConsoleApp, field};
use crate::backend::{Action, Backend, ConnState};
use crate::embedded::EmbeddedState;
use crate::settings::Mode;

impl<B: Backend> ConsoleApp<B> {
    pub(super) fn settings_tab(&mut self, ui: &mut egui::Ui) {
        ui.strong("School");
        if let Some(mut st) = self.admin.school {
            let profiles = self.known_profiles();
            let current = profiles
                .iter()
                .find(|p| p.id == st.default_profile_id)
                .map(|p| p.name.clone())
                .unwrap_or_else(|| "?".into());
            egui::ComboBox::new("default-profile", "Default profile")
                .selected_text(current)
                .show_ui(ui, |ui| {
                    for p in &profiles {
                        if ui
                            .selectable_label(p.id == st.default_profile_id, &p.name)
                            .clicked()
                        {
                            st.default_profile_id = p.id;
                        }
                    }
                });
            ui.label("Computers that are not in a room follow the default profile.");
            field(ui, "Retention (days)", &mut self.admin.retention, false);
            let days = self.admin.retention.trim().parse::<u32>().ok();
            match days {
                Some(d) if (1..=3650).contains(&d) => {
                    if ui.button("Save settings").clicked() {
                        self.backend.send(Action::SaveSettings(Settings {
                            default_profile_id: st.default_profile_id,
                            retention_days: d,
                        }));
                    }
                }
                _ => {
                    ui.colored_label(
                        egui::Color32::from_rgb(0xb3, 0x26, 0x1e),
                        "Retention is a number of days from 1 to 3650.",
                    );
                }
            }
            self.admin.school = Some(st);
        } else {
            ui.label("Loading settings…");
        }
        ui.separator();
        self.works_storage(ui);
        ui.separator();
        self.server_update(ui);
        ui.separator();
        self.agent_updates(ui);
        ui.separator();
        ui.strong("This console");
        match &self.mode {
            Some(Mode::Remote {
                server,
                cert_sha256,
            }) => {
                ui.horizontal(|ui| {
                    ui.label(format!("Connected to a server: {server}"));
                    if ui.button("Copy address").clicked() {
                        ui.ctx().copy_text(server.clone());
                    }
                });
                if let Some(p) = cert_sha256 {
                    ui.horizontal(|ui| {
                        ui.label(format!("Certificate SHA-256: {p}"));
                        if ui.button("Copy fingerprint").clicked() {
                            ui.ctx().copy_text(p.clone());
                        }
                    });
                }
            }
            Some(Mode::Embedded { port }) => {
                ui.horizontal(|ui| {
                    ui.label(format!("The server runs on this computer, port {port}."));
                    if ui.button("Copy address").clicked() {
                        let (hostname, _) = crate::connect_info::this_computer();
                        ui.ctx().copy_text(format!("https://{hostname}:{port}"));
                    }
                });
                if let EmbeddedState::Running { cert_sha256, .. } = &self.embedded {
                    ui.horizontal(|ui| {
                        ui.label(format!("Certificate SHA-256: {cert_sha256}"));
                        if ui.button("Copy fingerprint").clicked() {
                            ui.ctx().copy_text(cert_sha256.clone());
                        }
                    });
                }
                ui.label(format!(
                    "Data: {}",
                    crate::settings::embedded_data_dir().display()
                ));
            }
            None => {}
        }
        if ui.button("Change mode…").clicked() {
            self.admin.confirm = Some(Confirm::ChangeMode);
        }
    }

    fn works_storage(&mut self, ui: &mut egui::Ui) {
        ui.strong("Works storage (optional)");
        ui.label(
            "Collect works copies to the teacher's computer over the school network and needs nothing \
             here. With a storage set up it can also upload the Documents folder of the signed-in user on every computer of \
             a room to <folder>/<computer name> on this storage, with rclone (only new or changed \
             files).",
        );
        match &self.admin.works {
            None => {
                ui.label("Loading…");
                return;
            }
            Some(w) if w.configured => {
                ui.label(format!("Set up: {} — folder \"{}\"", w.remote_type, w.path));
            }
            Some(_) => {
                ui.label("Not set up.");
            }
        }
        let configured = self.admin.works.as_ref().is_some_and(|w| w.configured);
        field(ui, "Folder", &mut self.admin.works_path, false);
        let l = ui.label(if configured {
            "rclone remote (leave empty to keep the current one)"
        } else {
            "rclone remote"
        });
        ui.add(
            egui::TextEdit::multiline(&mut self.admin.works_config)
                .desired_rows(4)
                .desired_width(480.0)
                .hint_text("type = drive\nscope = drive\ntoken = {\"access_token\":…}")
                .password(true),
        )
        .labelled_by(l.id);
        ui.label(
            egui::RichText::new(
                "Google Drive: install rclone on your computer, run  rclone authorize \"drive\"  \
                 and sign in; paste  type = drive  and  token = <what it prints>. Dropbox: \
                 rclone authorize \"dropbox\"  and  type = dropbox. Or paste the remote from \
                 rclone config show. Every computer gets this secret (in memory): use an account \
                 only for works.",
            )
            .small(),
        );
        ui.horizontal(|ui| {
            let can = configured || !self.admin.works_config.trim().is_empty();
            if ui
                .add_enabled(can, egui::Button::new("Save works storage"))
                .clicked()
            {
                self.backend.send(Action::SaveWorksStorage {
                    config: crate::settings::Secret::new(self.admin.works_config.clone()),
                    path: self.admin.works_path.clone(),
                    clear: false,
                });
            }
            if configured && ui.button("Remove").clicked() {
                self.backend.send(Action::SaveWorksStorage {
                    config: crate::settings::Secret::new(String::new()),
                    path: String::new(),
                    clear: true,
                });
            }
        });
    }

    fn server_update(&mut self, ui: &mut egui::Ui) {
        ui.strong("Server");
        let Some(u) = &self.admin.agent_update else {
            ui.label("Loading…");
            return;
        };
        let s = u.server.clone().unwrap_or_default();
        let state = s.state();
        let newer = |a: &str| match (Version::parse(a), Version::parse(&s.version)) {
            (Ok(a), Ok(b)) => a > b,
            _ => false,
        };
        if !s.version.is_empty() {
            ui.label(format!("Server version: {}", s.version));
        }
        let error = ui.visuals().error_fg_color;
        let v = &s.target;
        let busy = match state {
            Update::ServerUpdateRequested => {
                ui.label(format!("Update to {v}: asked for…"));
                true
            }
            Update::ServerUpdateDownloading => {
                ui.label(format!("Update to {v}: downloading…"));
                true
            }
            Update::ServerUpdateStarting => {
                ui.label(format!("Update to {v}: restarting the server…"));
                true
            }
            Update::ServerUpdateDone if *v == s.version => {
                ui.label(format!("Updated to {v}."));
                false
            }
            // An old failure matters only until that version runs.
            Update::ServerUpdateFailed if newer(v) => {
                ui.colored_label(error, format!("The update to {v} failed: {}", s.error));
                false
            }
            Update::ServerUpdateRolledBack if newer(v) => {
                ui.colored_label(
                    error,
                    format!(
                        "Version {v} did not work, so the old one is back: {}",
                        s.error
                    ),
                );
                false
            }
            _ => false,
        };
        if busy {
            // Ask how it goes; the server is away while it restarts.
            let every = std::time::Duration::from_secs(3);
            if self.conn == ConnState::Online
                && self.admin.server_asked.is_none_or(|t| t.elapsed() >= every)
            {
                self.admin.server_asked = Some(std::time::Instant::now());
                self.backend.send(Action::LoadAgentUpdate);
            }
        } else if !s.supported {
            if matches!(self.mode, Some(Mode::Embedded { .. })) {
                ui.label("It runs in this console: a new console brings a new server.");
            } else {
                ui.label(
                    "It cannot be updated from here: run its install command again on the \
                     server's computer (README.md, Quick Start). On Linux, servers from 3.0.7 on \
                     are updated with a button here.",
                );
            }
        } else if newer(&s.latest) {
            if ui
                .button(format!("Update the server to {}", s.latest))
                .clicked()
            {
                self.admin.confirm = Some(Confirm::UpdateServer(s.latest));
            }
        } else if !s.latest.is_empty() {
            ui.label("This is the newest version.");
        }
    }

    fn agent_updates(&mut self, ui: &mut egui::Ui) {
        ui.strong("Agent updates");
        let computers = self.fleet.computers();
        let mut versions: std::collections::BTreeMap<String, usize> = Default::default();
        for c in &computers {
            let v = if c.agent_version.is_empty() {
                "?".to_string()
            } else {
                c.agent_version.clone()
            };
            *versions.entry(v).or_default() += 1;
        }
        if !versions.is_empty() {
            let list: Vec<String> = versions
                .iter()
                .map(|(v, n)| format!("{v} on {n}"))
                .collect();
            ui.label(format!("Agents: {}", list.join(", ")));
        }
        let Some(u) = self.admin.agent_update.clone() else {
            ui.label("Loading…");
            return;
        };
        ui.horizontal(|ui| {
            ui.label(if u.latest.is_empty() {
                "Newest release on GitHub: none with signed agent files yet".to_string()
            } else {
                format!("Newest release on GitHub: {}", u.latest)
            });
            if ui.button("Check now").clicked() {
                self.backend.send(Action::CheckAgentUpdate);
            }
        });
        if !u.check_error.is_empty() {
            ui.colored_label(ui.visuals().error_fg_color, &u.check_error);
        }
        if !u.target.is_empty() {
            ui.label(format!(
                "Agents are asked to run {}: online ones update now, the others when they connect.",
                u.target
            ));
        }
        ui.horizontal(|ui| {
            if !u.latest.is_empty()
                && u.latest != u.target
                && ui
                    .button(format!("Update all agents to {}", u.latest))
                    .on_hover_text(
                        "Every agent downloads it from GitHub, checks its signature and restarts \
                         (a few seconds; the profile keeps being enforced)",
                    )
                    .clicked()
            {
                self.backend.send(Action::SetAgentUpdate {
                    version: u.latest.clone(),
                });
            }
            if !u.target.is_empty() && ui.button("Stop updating").clicked() {
                self.backend.send(Action::SetAgentUpdate {
                    version: String::new(),
                });
            }
        });
        for c in computers.iter().filter(|c| !c.update_error.is_empty()) {
            ui.colored_label(
                ui.visuals().error_fg_color,
                format!("{}: {}", c.name, c.update_error),
            );
        }
    }
}
