//! Admin: each computer's local whitelist (`whitelist.txt`).

use guardian_core::feature::LOCAL_WHITELIST_CAP;
use guardian_core::whitelist::parse_names;
use guardian_proto::v1::{ComputerIdRequest, LocalWhitelistInfo, SetLocalWhitelistRequest};
use tonic::{Request, Response, Status};
use uuid::Uuid;

use super::admin::AdminSvc;
use crate::db;

impl AdminSvc {
    async fn whitelist_info(&self, id: u64) -> Result<LocalWhitelistInfo, Status> {
        if db::computers::get(&self.state.db, id).await?.is_none() {
            return Err(Status::not_found("computer not found"));
        }
        let row = db::whitelist::get(&self.state.db, id).await?;
        let caps = self.state.hub.capabilities(id);
        let (pending, pending_apps) = match row.pending {
            Some((_, apps)) => (true, apps),
            None => (false, Vec::new()),
        };
        Ok(LocalWhitelistInfo {
            computer_id: id,
            reported: row.apps.is_some(),
            apps: row.apps.unwrap_or_default(),
            reported_at_unix: row.reported_at,
            pending,
            pending_apps,
            error: row.error,
            online: caps.is_some(),
            editable_now: caps.is_some_and(|c| c.contains(LOCAL_WHITELIST_CAP)),
        })
    }

    pub(crate) async fn get_local_whitelist_impl(
        &self,
        req: Request<ComputerIdRequest>,
    ) -> Result<Response<LocalWhitelistInfo>, Status> {
        self.admin(&req).await?;
        Ok(Response::new(self.whitelist_info(req.get_ref().id).await?))
    }

    pub(crate) async fn set_local_whitelist_impl(
        &self,
        req: Request<SetLocalWhitelistRequest>,
    ) -> Result<Response<LocalWhitelistInfo>, Status> {
        let c = self.admin(&req).await?;
        let r = req.into_inner();
        let apps: Vec<String> = parse_names(&r.apps)
            .map_err(Status::invalid_argument)?
            .iter()
            .map(|a| a.as_str().to_string())
            .collect();
        let pending_id = Uuid::new_v4().to_string();
        if !db::whitelist::set_pending(&self.state.db, r.computer_id, &pending_id, &apps).await? {
            return Err(Status::not_found("computer not found"));
        }
        self.state.audit(
            Some(c.user_id),
            "SetLocalWhitelist",
            format!("computer:{}", r.computer_id),
            format!("{} programs", apps.len()),
        );
        self.state.push_local_whitelist(r.computer_id).await;
        Ok(Response::new(self.whitelist_info(r.computer_id).await?))
    }
}
