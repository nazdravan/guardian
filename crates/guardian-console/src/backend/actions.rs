//! Control and administration calls. Each reports `Done(<short text>)` or
//! `Error(<text>)`; list-returning ones also send the fresh list.

use std::sync::Arc;

use guardian_client::Authed;
use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::auth_client::AuthClient;
use guardian_proto::v1::control_client::ControlClient;
use guardian_proto::v1::{
    ChangePasswordRequest, ComputerIdRequest, CreateEnrollCodeRequest, CreateRoomRequest,
    CreateUserRequest, Empty, EnrollCodeKind, IdRequest, ListKillsRequest, RenameRoomRequest,
    SetLocalWhitelistRequest, SetRoomPowerRequest, SetRoomProfileRequest, SetUserRoomsRequest,
    UpdateComputerRequest, UpdateUserRequest,
};

use super::errors::status_text;
use super::{Action, Core, Event};
use crate::kills::{AllowPlan, ProfilePlan};

fn authed(core: &Core) -> Option<Authed> {
    let a = core.authed();
    if a.is_none() {
        core.emit(Event::Error("Not signed in.".into()));
    }
    a
}

async fn load_profiles(core: &Core, a: Authed) {
    match AdminClient::new(a).list_profiles(Empty {}).await {
        Ok(r) => {
            let ps = r.into_inner().profiles;
            let f = core.set_profiles(ps.clone());
            core.emit(Event::Profiles(ps));
            core.emit(Event::Fleet(f));
        }
        Err(st) if st.code() == tonic::Code::Unauthenticated => {}
        Err(st) => core.emit(Event::Error(status_text(&st))),
    }
}

async fn load_users(core: &Core, a: Authed) {
    match AdminClient::new(a).list_users(Empty {}).await {
        Ok(r) => core.emit(Event::Users(r.into_inner().users)),
        Err(st) => core.emit(Event::Error(status_text(&st))),
    }
}

/// Runs one admin/control action.
pub(crate) async fn run(core: Arc<Core>, action: Action) {
    let Some(a) = authed(&core) else { return };
    let mut admin = AdminClient::new(a.clone());
    let done = |m: String| core.emit(Event::Done(m));
    let fail = |st: tonic::Status| {
        if st.code() == tonic::Code::Unauthenticated {
            core.abort_session();
            super::conn::session_ended(&core);
        } else {
            core.emit(Event::Error(status_text(&st)));
        }
    };
    match action {
        Action::SetRoomProfile {
            room_id,
            profile_id,
        } => match ControlClient::new(a)
            .set_room_profile(SetRoomProfileRequest {
                room_id,
                profile_id,
            })
            .await
        {
            Ok(r) => {
                let r = r.into_inner();
                let p = core
                    .profile_name(r.active_profile_id)
                    .unwrap_or_else(|| format!("profile {}", r.active_profile_id));
                done(format!("{}: {p}", r.name));
            }
            Err(st) => fail(st),
        },
        Action::SetRoomPower { room_id, power_off } => match ControlClient::new(a)
            .set_room_power(SetRoomPowerRequest { room_id, power_off })
            .await
        {
            Ok(r) => {
                let r = r.into_inner();
                done(if r.power_off {
                    format!("{}: kept off", r.name)
                } else {
                    format!("{}: computers can start", r.name)
                });
            }
            Err(st) => fail(st),
        },
        Action::ShutdownRoom {
            room_id,
            name,
            keep_off,
        } => match shutdown_room(a, room_id, &name, keep_off).await {
            Ok(m) => done(m),
            Err(st) => fail(st),
        },
        Action::OpenLink { room_id, name, url } => {
            match open_link(&core, a, room_id, &name, &url).await {
                Ok(m) => done(m),
                Err(st) => fail(st),
            }
        }
        Action::CreateRoom { name } => match admin.create_room(CreateRoomRequest { name }).await {
            Ok(r) => done(format!("Room {:?} created", r.into_inner().name)),
            Err(st) => fail(st),
        },
        Action::RenameRoom { id, name } => {
            match admin.rename_room(RenameRoomRequest { id, name }).await {
                Ok(r) => done(format!("Room renamed to {:?}", r.into_inner().name)),
                Err(st) => fail(st),
            }
        }
        Action::DeleteRoom { id } => match admin.delete_room(IdRequest { id }).await {
            Ok(_) => done("Room deleted".into()),
            Err(st) => fail(st),
        },
        Action::LoadProfiles => load_profiles(&core, a).await,
        Action::SaveProfile(p) => {
            let r = if p.id == 0 {
                admin.create_profile(p).await
            } else {
                admin.update_profile(p).await
            };
            match r {
                Ok(r) => {
                    done(format!("Profile {:?} saved", r.into_inner().name));
                    load_profiles(&core, a).await;
                }
                Err(st) => fail(st),
            }
        }
        Action::DeleteProfile { id } => match admin.delete_profile(IdRequest { id }).await {
            Ok(_) => {
                done("Profile deleted".into());
                load_profiles(&core, a).await;
            }
            Err(st) => fail(st),
        },
        Action::UpdateComputer {
            id,
            name,
            room_id,
            exception_profile_id,
        } => match admin
            .update_computer(UpdateComputerRequest {
                id,
                name,
                room_id,
                exception_profile_id,
            })
            .await
        {
            Ok(r) => done(format!("Computer {:?} saved", r.into_inner().name)),
            Err(st) => fail(st),
        },
        Action::RevokeComputer { id } => {
            match admin.revoke_computer(ComputerIdRequest { id }).await {
                Ok(_) => done("Computer revoked".into()),
                Err(st) => fail(st),
            }
        }
        Action::LoadUsers => load_users(&core, a).await,
        Action::CreateUser {
            login,
            password,
            role,
        } => match admin
            .create_user(CreateUserRequest {
                login,
                password: password.expose().to_string(),
                role: role as i32,
            })
            .await
        {
            Ok(r) => {
                done(format!("User {:?} created", r.into_inner().login));
                load_users(&core, a).await;
            }
            Err(st) => fail(st),
        },
        Action::UpdateUser {
            id,
            role,
            active,
            new_password,
        } => match admin
            .update_user(UpdateUserRequest {
                id,
                role: role.map(|r| r as i32),
                active,
                new_password: new_password.map(|p| p.expose().to_string()),
            })
            .await
        {
            Ok(r) => {
                done(format!("User {:?} saved", r.into_inner().login));
                load_users(&core, a).await;
            }
            Err(st) => fail(st),
        },
        Action::SetUserRooms { user_id, room_ids } => {
            match admin
                .set_user_rooms(SetUserRoomsRequest { user_id, room_ids })
                .await
            {
                Ok(r) => {
                    done(format!("Rooms of {:?} saved", r.into_inner().login));
                    load_users(&core, a).await;
                }
                Err(st) => fail(st),
            }
        }
        Action::CreateAgentCode {
            room_id,
            max_uses,
            ttl_seconds,
        } => match admin
            .create_enroll_code(CreateEnrollCodeRequest {
                kind: EnrollCodeKind::EnrollAgent as i32,
                room_id,
                max_uses,
                ttl_seconds,
            })
            .await
        {
            Ok(r) => core.emit(Event::Code(r.into_inner())),
            Err(st) => fail(st),
        },
        Action::LoadAgentUpdate => match admin.get_agent_update(Empty {}).await {
            Ok(r) => core.emit(Event::AgentUpdate(r.into_inner())),
            Err(st) => fail(st),
        },
        Action::CheckAgentUpdate => match admin.check_agent_update(Empty {}).await {
            Ok(r) => {
                let r = r.into_inner();
                if r.check_error.is_empty() {
                    done(if r.latest.is_empty() {
                        "GitHub has no signed agent release yet".to_string()
                    } else {
                        format!("Newest agent release: {}", r.latest)
                    });
                } else {
                    core.emit(Event::Error(r.check_error.clone()));
                }
                core.emit(Event::AgentUpdate(r));
            }
            Err(st) => fail(st),
        },
        Action::SetAgentUpdate { version } => match admin
            .set_agent_update(guardian_proto::v1::SetAgentUpdateRequest {
                version: version.clone(),
            })
            .await
        {
            Ok(r) => {
                done(if version.is_empty() {
                    "Agents are no longer asked to update".to_string()
                } else {
                    format!("Agents are updating to {version}")
                });
                core.emit(Event::AgentUpdate(r.into_inner()));
            }
            Err(st) => fail(st),
        },
        Action::UpdateServer { version } => match admin
            .update_server(guardian_proto::v1::UpdateServerRequest {
                version: version.clone(),
            })
            .await
        {
            Ok(r) => {
                done(format!("The server is updating to {version}"));
                core.emit(Event::AgentUpdate(r.into_inner()));
            }
            Err(st) => fail(st),
        },
        Action::LoadWorksStorage => match admin.get_works_storage(Empty {}).await {
            Ok(r) => core.emit(Event::WorksStorage(r.into_inner())),
            Err(st) => fail(st),
        },
        Action::SaveWorksStorage {
            config,
            path,
            clear,
        } => match admin
            .set_works_storage(guardian_proto::v1::SetWorksStorageRequest {
                config: config.expose().to_string(),
                path,
                clear,
            })
            .await
        {
            Ok(r) => {
                let r = r.into_inner();
                done(if r.configured {
                    format!("Works storage saved ({})", r.remote_type)
                } else {
                    "Works storage removed".to_string()
                });
                core.emit(Event::WorksStorage(r));
            }
            Err(st) => fail(st),
        },
        Action::CollectWorks { room_id, name } => collect_works(&core, a, room_id, &name).await,
        Action::LoadSettings => match admin.get_settings(Empty {}).await {
            Ok(r) => core.emit(Event::Settings(r.into_inner())),
            Err(st) => fail(st),
        },
        Action::SaveSettings(s) => match admin.update_settings(s).await {
            Ok(r) => {
                done("Settings saved".into());
                core.emit(Event::Settings(r.into_inner()));
            }
            Err(st) => fail(st),
        },
        Action::LoadKills(q) => match ControlClient::new(a)
            .list_kills(ListKillsRequest {
                computer_id: q.computer_id,
                room_id: q.room_id,
                since_unix: q.since_unix,
                limit: crate::kills::LIMIT,
            })
            .await
        {
            Ok(r) => core.emit(Event::Kills(q, r.into_inner().kills)),
            Err(st) => fail(st),
        },
        Action::LoadWhitelist { computer_id } => match AdminClient::new(a)
            .get_local_whitelist(ComputerIdRequest { id: computer_id })
            .await
        {
            Ok(r) => core.emit(Event::Whitelist(r.into_inner())),
            Err(st) => fail(st),
        },
        Action::SaveWhitelist { computer_id, apps } => match AdminClient::new(a)
            .set_local_whitelist(SetLocalWhitelistRequest { computer_id, apps })
            .await
        {
            Ok(r) => {
                let info = r.into_inner();
                done(if info.online {
                    "Whitelist sent to the computer".into()
                } else {
                    "Whitelist saved; the computer applies it when it connects".into()
                });
                core.emit(Event::Whitelist(info));
            }
            Err(st) => fail(st),
        },
        Action::AllowProgram { computer_id, name } => {
            let info = match admin
                .get_local_whitelist(ComputerIdRequest { id: computer_id })
                .await
            {
                Ok(r) => r.into_inner(),
                Err(st) => return fail(st),
            };
            match crate::kills::allow_plan(&info, &name) {
                AllowPlan::BadName => core.emit(Event::Error(format!(
                    "{name} is not a program name that a whitelist can hold."
                ))),
                AllowPlan::NotReported => core.emit(Event::Error(
                    "The computer has not reported its whitelist yet; open Whitelist… in the \
                     Computers tab to set it."
                        .into(),
                )),
                AllowPlan::Already => {
                    done(format!("{name} is already in the computer's whitelist"));
                    core.emit(Event::Whitelist(info));
                }
                AllowPlan::Set(apps) => match admin
                    .set_local_whitelist(SetLocalWhitelistRequest { computer_id, apps })
                    .await
                {
                    Ok(r) => {
                        let info = r.into_inner();
                        done(if info.online {
                            format!("{name} added to the computer's whitelist")
                        } else {
                            format!(
                                "{name} added to the computer's whitelist; it applies it when it connects"
                            )
                        });
                        core.emit(Event::Whitelist(info));
                    }
                    Err(st) => fail(st),
                },
            }
        }
        Action::AllowInProfile { profile_id, name } => {
            // The current list from the server, not the console's copy, so an
            // edit made meanwhile elsewhere is not undone.
            let profile = match admin.list_profiles(Empty {}).await {
                Ok(r) => r
                    .into_inner()
                    .profiles
                    .into_iter()
                    .find(|p| p.id == profile_id),
                Err(st) => return fail(st),
            };
            let Some(mut profile) = profile else {
                core.emit(Event::Error("That profile no longer exists.".into()));
                return load_profiles(&core, a).await;
            };
            match crate::kills::profile_plan(&profile, &name) {
                ProfilePlan::BadName => core.emit(Event::Error(format!(
                    "{name} is not a program name that a profile can hold."
                ))),
                ProfilePlan::NotWhitelist => {
                    core.emit(Event::Error(format!(
                        "Profile {:?} does not allow only listed apps any more.",
                        profile.name
                    )));
                    load_profiles(&core, a).await;
                }
                ProfilePlan::Already => {
                    done(format!("{name} is already in profile {:?}", profile.name));
                    load_profiles(&core, a).await;
                }
                ProfilePlan::Set(apps) => {
                    profile.apps = apps;
                    match admin.update_profile(profile).await {
                        Ok(r) => {
                            done(format!("{name} added to profile {:?}", r.into_inner().name));
                            load_profiles(&core, a).await;
                        }
                        Err(st) => fail(st),
                    }
                }
            }
        }
        Action::ChangePassword { old, new } => match AuthClient::new(a)
            .change_password(ChangePasswordRequest {
                old_password: old.expose().to_string(),
                new_password: new.expose().to_string(),
            })
            .await
        {
            Ok(_) => done("Password changed".into()),
            Err(st) => fail(st),
        },
        Action::Connect { .. }
        | Action::Login { .. }
        | Action::Init { .. }
        | Action::Logout
        | Action::StartEmbedded { .. }
        | Action::StopEmbedded
        | Action::OpenFirewall
        | Action::ForgetMode
        | Action::EnableFallback { .. }
        | Action::FallbackLogin { .. }
        | Action::EnterFallback
        | Action::LeaveFallback
        | Action::CollectWorksLocal { .. }
        | Action::Shutdown => {}
    }
}

/// Keeps the room off when asked, shuts every computer down now, then waits up
/// to 10 s for their answers: "Sala 1: 5 of 8 shutting down (…)".
async fn shutdown_room(
    a: Authed,
    room_id: i64,
    name: &str,
    keep_off: bool,
) -> Result<String, tonic::Status> {
    use guardian_proto::v1::{
        Command, GetCommandRequest, ResultStatus, SendCommandRequest, ShutdownCmd, command,
        send_command_request,
    };
    let mut control = ControlClient::new(a);
    if keep_off {
        control
            .set_room_power(SetRoomPowerRequest {
                room_id,
                power_off: true,
            })
            .await?;
    }
    let id = control
        .send_command(SendCommandRequest {
            target: Some(send_command_request::Target::RoomId(room_id)),
            command: Some(Command {
                kind: Some(command::Kind::Shutdown(ShutdownCmd {
                    countdown_seconds: 0,
                })),
            }),
            ttl_seconds: 30,
        })
        .await?
        .into_inner()
        .command_id;
    let mut results = Vec::new();
    for _ in 0..20 {
        results = control
            .get_command(GetCommandRequest {
                command_id: id.clone(),
            })
            .await?
            .into_inner()
            .results;
        if !results
            .iter()
            .any(|r| r.status() == ResultStatus::ResultDelivered)
        {
            break;
        }
        tokio::time::sleep(std::time::Duration::from_millis(500)).await;
    }
    let ok = results
        .iter()
        .filter(|r| r.status() == ResultStatus::ResultOk)
        .count();
    let count = |s: ResultStatus| results.iter().filter(|r| r.status() == s).count();
    let mut notes = Vec::new();
    let offline = count(ResultStatus::ResultPending) + count(ResultStatus::ResultExpired);
    if offline > 0 {
        notes.push(format!("{offline} offline"));
    }
    let old = count(ResultStatus::ResultUnsupported);
    if old > 0 {
        notes.push(format!("{old} with an agent too old"));
    }
    let failed = count(ResultStatus::ResultFailed);
    if failed > 0 {
        notes.push(format!("{failed} failed"));
    }
    let waiting = count(ResultStatus::ResultDelivered);
    if waiting > 0 {
        notes.push(format!("{waiting} not answering yet"));
    }
    let mut m = format!("{name}: {ok} of {} shutting down", results.len());
    if !notes.is_empty() {
        m.push_str(&format!(" ({})", notes.join(", ")));
    }
    if keep_off {
        m.push_str("; kept off");
    }
    Ok(m)
}

/// How long an "Open link" may wait for a computer that is off: one switched
/// on a minute later still opens it, one switched on at the next lesson not.
pub const OPEN_LINK_TTL_SECONDS: u32 = 60;

/// Opens a link on every computer of a room, then waits up to 15 s for their
/// answers: "Sala 1: link opened on 5 of 8 (2 offline, 1 nobody signed in)".
async fn open_link(
    core: &Core,
    a: Authed,
    room_id: i64,
    name: &str,
    url: &str,
) -> Result<String, tonic::Status> {
    use guardian_proto::v1::{
        Command, GetCommandRequest, ResultStatus, SendCommandRequest, SiteOpenCmd, command,
        send_command_request,
    };
    let mut control = ControlClient::new(a);
    let id = control
        .send_command(SendCommandRequest {
            target: Some(send_command_request::Target::RoomId(room_id)),
            command: Some(Command {
                kind: Some(command::Kind::SiteOpen(SiteOpenCmd { url: url.into() })),
            }),
            ttl_seconds: OPEN_LINK_TTL_SECONDS,
        })
        .await?
        .into_inner()
        .command_id;
    let mut results = Vec::new();
    for _ in 0..30 {
        results = control
            .get_command(GetCommandRequest {
                command_id: id.clone(),
            })
            .await?
            .into_inner()
            .results;
        if !results
            .iter()
            .any(|r| r.status() == ResultStatus::ResultDelivered)
        {
            break;
        }
        tokio::time::sleep(std::time::Duration::from_millis(500)).await;
    }
    Ok(open_link_summary(name, &results, |id| {
        core.computer_name(id)
    }))
}

/// "Sala 1: link opened on 5 of 8 (2 offline, 1 nobody signed in, 1 failed
/// (pc-02: …))".
pub fn open_link_summary(
    name: &str,
    results: &[guardian_proto::v1::ComputerResult],
    computer: impl Fn(u64) -> String,
) -> String {
    use guardian_proto::v1::ResultStatus as S;
    let count = |s: S| results.iter().filter(|r| r.status() == s).count();
    let mut notes = Vec::new();
    let offline = count(S::ResultPending) + count(S::ResultExpired);
    if offline > 0 {
        notes.push(format!("{offline} offline"));
    }
    let nobody = count(S::ResultNoUser);
    if nobody > 0 {
        notes.push(format!("{nobody} nobody signed in"));
    }
    let old = count(S::ResultUnsupported);
    if old > 0 {
        notes.push(format!("{old} with an agent too old"));
    }
    let waiting = count(S::ResultDelivered);
    if waiting > 0 {
        notes.push(format!("{waiting} not answering yet"));
    }
    let failed: Vec<String> = results
        .iter()
        .filter(|r| r.status() == S::ResultFailed)
        .map(|r| format!("{}: {}", computer(r.computer_id), r.detail))
        .collect();
    if !failed.is_empty() {
        notes.push(format!("{} failed ({})", failed.len(), failed.join("; ")));
    }
    let mut m = format!(
        "{name}: link opened on {} of {}",
        count(S::ResultOk),
        results.len()
    );
    if !notes.is_empty() {
        m.push_str(&format!(" ({})", notes.join(", ")));
    }
    m
}

/// Sends "Collect works" to a room, then follows the answers (every 2 s, at
/// most 55 min) and reports them: "Sala 1 works: 5 uploaded (37 files), …".
async fn collect_works(core: &Core, a: Authed, room_id: i64, name: &str) {
    use guardian_proto::v1::{
        CollectWorksCmd, Command, GetCommandRequest, ResultStatus, SendCommandRequest, command,
        send_command_request,
    };
    let mut control = ControlClient::new(a);
    let id = match control
        .send_command(SendCommandRequest {
            target: Some(send_command_request::Target::RoomId(room_id)),
            command: Some(Command {
                kind: Some(command::Kind::CollectWorks(CollectWorksCmd {})),
            }),
            ttl_seconds: guardian_core::works::COLLECT_TTL_SECONDS,
        })
        .await
    {
        Ok(r) => r.into_inner().command_id,
        Err(st) => {
            core.emit(Event::Error(status_text(&st)));
            return;
        }
    };
    core.emit(Event::Done(format!("{name}: collecting works…")));
    let end = std::time::Instant::now() + std::time::Duration::from_secs(55 * 60);
    let results = loop {
        match control
            .get_command(GetCommandRequest {
                command_id: id.clone(),
            })
            .await
        {
            Ok(r) => {
                let results = r.into_inner().results;
                let busy = results
                    .iter()
                    .any(|r| r.status() == ResultStatus::ResultDelivered);
                if !busy || std::time::Instant::now() > end {
                    break results;
                }
            }
            Err(st) => {
                core.emit(Event::Error(status_text(&st)));
                return;
            }
        }
        tokio::time::sleep(std::time::Duration::from_secs(2)).await;
    };
    core.emit(Event::Done(collect_summary(name, &results, |id| {
        core.computer_name(id)
    })));
}

/// "Sala 1 works: 5 uploaded (37 files), 2 offline, 1 nobody signed in, 1
/// failed (pc-02: …)".
pub fn collect_summary(
    name: &str,
    results: &[guardian_proto::v1::ComputerResult],
    computer: impl Fn(u64) -> String,
) -> String {
    use guardian_proto::v1::ResultStatus as S;
    let count = |s: S| results.iter().filter(|r| r.status() == s).count();
    let files: u64 = results
        .iter()
        .filter(|r| r.status() == S::ResultOk)
        .filter_map(|r| r.detail.split_whitespace().next()?.parse::<u64>().ok())
        .sum();
    let mut parts = vec![format!("{} uploaded ({files} files)", count(S::ResultOk))];
    let offline = count(S::ResultPending) + count(S::ResultExpired);
    if offline > 0 {
        parts.push(format!("{offline} offline"));
    }
    let nobody = count(S::ResultNoUser);
    if nobody > 0 {
        parts.push(format!("{nobody} nobody signed in"));
    }
    let old = count(S::ResultUnsupported);
    if old > 0 {
        parts.push(format!("{old} with an agent too old"));
    }
    let busy = count(S::ResultDelivered);
    if busy > 0 {
        parts.push(format!("{busy} still uploading"));
    }
    let failed: Vec<String> = results
        .iter()
        .filter(|r| r.status() == S::ResultFailed)
        .map(|r| format!("{}: {}", computer(r.computer_id), r.detail))
        .collect();
    if !failed.is_empty() {
        parts.push(format!("{} failed ({})", failed.len(), failed.join("; ")));
    }
    format!("{name} works: {}", parts.join(", "))
}
