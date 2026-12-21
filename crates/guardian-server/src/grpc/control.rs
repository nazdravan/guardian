//! `guardian.v1.Control` — what teachers do in their rooms.

use std::sync::Arc;

use guardian_proto::v1::control_server::Control;
use guardian_proto::v1::{
    CommandStatus, GetCommandRequest, KillList, ListKillsRequest, Role, Room, SendCommandRequest,
    SendCommandResponse, SetRoomPowerRequest, SetRoomProfileRequest,
};
use tonic::{Request, Response, Status};

use crate::auth::caller_from_request;
use crate::db;
use crate::state::{AppState, Scope};

/// The Control service.
#[derive(Debug, Clone)]
pub struct ControlSvc {
    pub(crate) state: Arc<AppState>,
}

impl ControlSvc {
    /// Wraps the shared state.
    pub fn new(state: Arc<AppState>) -> ControlSvc {
        ControlSvc { state }
    }
}

#[tonic::async_trait]
impl Control for ControlSvc {
    async fn set_room_profile(
        &self,
        req: Request<SetRoomProfileRequest>,
    ) -> Result<Response<Room>, Status> {
        let c = caller_from_request(&self.state, &req).await?;
        let r = req.into_inner();
        if db::rooms::get(&self.state.db, r.room_id).await?.is_none() {
            // Teachers learn nothing about rooms that are not theirs.
            return Err(if c.can_control_room(r.room_id) {
                Status::not_found("room not found")
            } else {
                Status::permission_denied("not your room")
            });
        }
        if !c.can_control_room(r.room_id) {
            return Err(Status::permission_denied("not your room"));
        }
        if !db::profiles::exists(&self.state.db, r.profile_id).await? {
            return Err(Status::not_found("profile not found"));
        }
        let room = db::rooms::set_active_profile(&self.state.db, r.room_id, r.profile_id)
            .await?
            .ok_or_else(|| Status::not_found("room not found"))?;
        self.state.audit(
            Some(c.user_id),
            "SetRoomProfile",
            format!("room:{}", r.room_id),
            format!("profile:{}", r.profile_id),
        );
        self.state.policy_changed(Scope::Room(r.room_id)).await;
        self.state.room_changed(r.room_id);
        Ok(Response::new(room))
    }

    async fn set_room_power(
        &self,
        req: Request<SetRoomPowerRequest>,
    ) -> Result<Response<Room>, Status> {
        let c = caller_from_request(&self.state, &req).await?;
        let r = req.into_inner();
        if !c.can_control_room(r.room_id) {
            return Err(Status::permission_denied("not your room"));
        }
        let room = db::rooms::set_power_off(&self.state.db, r.room_id, r.power_off)
            .await?
            .ok_or_else(|| Status::not_found("room not found"))?;
        self.state.audit(
            Some(c.user_id),
            "SetRoomPower",
            format!("room:{}", r.room_id),
            if r.power_off { "off" } else { "on" }.to_string(),
        );
        self.state.policy_changed(Scope::Room(r.room_id)).await;
        self.state.room_changed(r.room_id);
        Ok(Response::new(room))
    }

    async fn send_command(
        &self,
        req: Request<SendCommandRequest>,
    ) -> Result<Response<SendCommandResponse>, Status> {
        self.send_command_impl(req).await
    }

    async fn get_command(
        &self,
        req: Request<GetCommandRequest>,
    ) -> Result<Response<CommandStatus>, Status> {
        self.get_command_impl(req).await
    }

    async fn list_kills(
        &self,
        req: Request<ListKillsRequest>,
    ) -> Result<Response<KillList>, Status> {
        let c = caller_from_request(&self.state, &req).await?;
        let r = req.into_inner();
        if r.room_id != 0 && !c.can_control_room(r.room_id) {
            return Err(Status::permission_denied("not your room"));
        }
        if r.computer_id != 0 {
            let pc = db::computers::get(&self.state.db, r.computer_id).await?;
            let visible = pc.as_ref().is_some_and(|pc| {
                c.role == Role::Admin || pc.room_id.is_some_and(|room| c.can_control_room(room))
            });
            match (pc, visible) {
                (Some(_), true) => {}
                // Teachers learn nothing about computers that are not theirs.
                (None, _) if c.role == Role::Admin => {
                    return Err(Status::not_found("computer not found"));
                }
                _ => return Err(Status::permission_denied("not your computer")),
            }
        }
        let filter = db::kills::KillFilter {
            computer_id: (r.computer_id != 0).then_some(r.computer_id),
            room_id: (r.room_id != 0).then_some(r.room_id),
            visible_rooms: (c.role != Role::Admin).then(|| c.room_ids.iter().copied().collect()),
            since: r.since_unix.max(0),
            limit: match r.limit {
                0 => DEFAULT_KILLS,
                n => n.min(MAX_KILLS),
            },
        };
        let kills = db::kills::list(&self.state.db, &filter).await?;
        Ok(Response::new(KillList { kills }))
    }
}

/// Rows `ListKills` returns when no limit is given.
const DEFAULT_KILLS: u32 = 500;
/// Most rows `ListKills` returns.
const MAX_KILLS: u32 = 5000;
