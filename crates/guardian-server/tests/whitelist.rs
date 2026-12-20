#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use std::time::Duration;

use guardian_core::feature::LOCAL_WHITELIST_CAP;
use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::{
    ComputerIdRequest, CreateEnrollCodeRequest, EnrollCodeKind, LocalWhitelistInfo, ServerFrame,
    SetLocalWhitelist, SetLocalWhitelistRequest, server_frame,
};
use guardian_server::testing::{SimAgent, TestServer, req};
use tonic::transport::Channel;

const WAIT: Duration = Duration::from_secs(3);

async fn agent(s: &TestServer, a: &mut AdminClient<Channel>, t: &str, caps: &[&str]) -> SimAgent {
    let code = a
        .create_enroll_code(req(
            t,
            CreateEnrollCodeRequest {
                kind: EnrollCodeKind::EnrollAgent as i32,
                room_id: 0,
                max_uses: 1,
                ttl_seconds: 0,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .code;
    SimAgent::enroll(s, &code, caps).await.unwrap()
}

/// The next `SetLocalWhitelist`, skipping other frames; `None` if none comes.
async fn next_set(sim: &mut SimAgent, wait: Duration) -> Option<SetLocalWhitelist> {
    let end = tokio::time::Instant::now() + wait;
    loop {
        let left = end.saturating_duration_since(tokio::time::Instant::now());
        match sim.next_frame(left).await {
            Some(ServerFrame {
                msg: Some(server_frame::Msg::SetLocalWhitelist(w)),
            }) => return Some(w),
            Some(_) => {}
            None => return None,
        }
    }
}

async fn get(a: &mut AdminClient<Channel>, t: &str, id: u64) -> LocalWhitelistInfo {
    a.get_local_whitelist(req(t, ComputerIdRequest { id }))
        .await
        .unwrap()
        .into_inner()
}

async fn until_info(
    a: &mut AdminClient<Channel>,
    t: &str,
    id: u64,
    f: impl Fn(&LocalWhitelistInfo) -> bool,
) -> LocalWhitelistInfo {
    let end = tokio::time::Instant::now() + WAIT;
    loop {
        let i = get(a, t, id).await;
        if f(&i) || tokio::time::Instant::now() > end {
            return i;
        }
        tokio::time::sleep(Duration::from_millis(50)).await;
    }
}

fn set(id: u64, apps: &[&str]) -> SetLocalWhitelistRequest {
    SetLocalWhitelistRequest {
        computer_id: id,
        apps: apps.iter().map(|a| a.to_string()).collect(),
    }
}

#[tokio::test]
async fn an_online_agent_gets_the_change_and_reports_it_applied() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let mut sim = agent(&s, &mut a, &t, &[LOCAL_WHITELIST_CAP]).await;
    let id = sim.id();

    let before = get(&mut a, &t, id).await;
    assert!(!before.reported && !before.pending && before.online && before.editable_now);

    sim.send_local_whitelist(&["notepad.exe"], "", "").await;
    let i = until_info(&mut a, &t, id, |i| i.reported).await;
    assert_eq!(i.apps, ["notepad.exe"]);
    assert!(i.reported_at_unix > 0);

    // Sorted, lowercased, duplicates dropped.
    let i = a
        .set_local_whitelist(req(
            &t,
            set(id, &["Word.exe", "calc.exe", " calc.exe ", ""]),
        ))
        .await
        .unwrap()
        .into_inner();
    assert!(i.pending);
    assert_eq!(i.pending_apps, ["calc.exe", "word.exe"]);
    assert_eq!(i.apps, ["notepad.exe"]);

    let w = next_set(&mut sim, WAIT).await.expect("SetLocalWhitelist");
    assert_eq!(w.apps, ["calc.exe", "word.exe"]);
    sim.send_local_whitelist(&["calc.exe", "word.exe"], &w.id, "")
        .await;
    let i = until_info(&mut a, &t, id, |i| !i.pending).await;
    assert!(!i.pending && i.error.is_empty());
    assert_eq!(i.apps, ["calc.exe", "word.exe"]);
}

#[tokio::test]
async fn a_change_waits_for_an_offline_computer_and_the_newest_wins() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let sim = agent(&s, &mut a, &t, &[LOCAL_WHITELIST_CAP]).await;
    let (id, key) = (
        sim.id(),
        guardian_core::keys::KeyPair::from_seed(&sim.key().seed()),
    );
    sim.close().await;
    until_info(&mut a, &t, id, |i| !i.online).await;

    a.set_local_whitelist(req(&t, set(id, &["old.exe"])))
        .await
        .unwrap();
    let i = a
        .set_local_whitelist(req(&t, set(id, &["new.exe"])))
        .await
        .unwrap()
        .into_inner();
    assert!(i.pending && !i.online && !i.editable_now);

    let mut sim = SimAgent::connect(&s, id, &key, &[LOCAL_WHITELIST_CAP])
        .await
        .unwrap();
    let w = next_set(&mut sim, WAIT).await.expect("sent on connect");
    assert_eq!(w.apps, ["new.exe"]);
    // A report that answers nothing leaves the change waiting.
    sim.send_local_whitelist(&["x.exe"], "", "").await;
    let i = until_info(&mut a, &t, id, |i| i.apps == ["x.exe"]).await;
    assert!(i.pending);
    // A failed write: the change is over, with its error.
    sim.send_local_whitelist(&["x.exe"], &w.id, "access denied")
        .await;
    let i = until_info(&mut a, &t, id, |i| !i.pending).await;
    assert_eq!(i.error, "access denied");
    assert_eq!(i.apps, ["x.exe"]);
}

#[tokio::test]
async fn an_agent_without_the_capability_is_not_sent_the_change() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let mut sim = agent(&s, &mut a, &t, &[]).await;
    let i = a
        .set_local_whitelist(req(&t, set(sim.id(), &["calc.exe"])))
        .await
        .unwrap()
        .into_inner();
    assert!(i.online && !i.editable_now && i.pending);
    assert!(
        next_set(&mut sim, Duration::from_millis(500))
            .await
            .is_none()
    );
}

#[tokio::test]
async fn bad_requests_are_refused() {
    let s = TestServer::start().await;
    let t = s.admin_token().await;
    let mut a = AdminClient::new(s.grpc().await);
    let sim = agent(&s, &mut a, &t, &[LOCAL_WHITELIST_CAP]).await;
    let bad = a
        .set_local_whitelist(req(&t, set(sim.id(), &["ok.exe", "a/b.exe"])))
        .await
        .unwrap_err();
    assert_eq!(bad.code(), tonic::Code::InvalidArgument);
    assert!(bad.message().contains("a/b.exe"), "{}", bad.message());
    let missing = a
        .set_local_whitelist(req(&t, set(999, &["ok.exe"])))
        .await
        .unwrap_err();
    assert_eq!(missing.code(), tonic::Code::NotFound);
    let missing = a
        .get_local_whitelist(req(&t, ComputerIdRequest { id: 999 }))
        .await
        .unwrap_err();
    assert_eq!(missing.code(), tonic::Code::NotFound);
    let prof = s.teacher_token("prof", &[]).await;
    let denied = a
        .set_local_whitelist(req(&prof, set(sim.id(), &["ok.exe"])))
        .await
        .unwrap_err();
    assert_eq!(denied.code(), tonic::Code::PermissionDenied);
    let denied = a
        .get_local_whitelist(req(&prof, ComputerIdRequest { id: sim.id() }))
        .await
        .unwrap_err();
    assert_eq!(denied.code(), tonic::Code::PermissionDenied);
}
