#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

use std::time::Duration;

use guardian_proto::v1::admin_client::AdminClient;
use guardian_proto::v1::control_client::ControlClient;
use guardian_proto::v1::{
    ComputerIdRequest, CreateEnrollCodeRequest, CreateRoomRequest, EnrollCodeKind, Kill, KillEntry,
    ListKillsRequest, ServerFrame, server_frame,
};
use guardian_server::testing::{SimAgent, TestServer, req};
use tonic::transport::Channel;

const WAIT: Duration = Duration::from_secs(3);
const M: i64 = 1_766_000_040; // a whole minute

async fn room(a: &mut AdminClient<Channel>, t: &str, name: &str) -> i64 {
    a.create_room(req(t, CreateRoomRequest { name: name.into() }))
        .await
        .unwrap()
        .into_inner()
        .id
}

async fn agent(s: &TestServer, a: &mut AdminClient<Channel>, t: &str, room_id: i64) -> SimAgent {
    let code = a
        .create_enroll_code(req(
            t,
            CreateEnrollCodeRequest {
                kind: EnrollCodeKind::EnrollAgent as i32,
                room_id,
                max_uses: 1,
                ttl_seconds: 3600,
            },
        ))
        .await
        .unwrap()
        .into_inner()
        .code;
    SimAgent::enroll(s, &code, &[]).await.unwrap()
}

fn entry(seq: u64, minute: i64, name: &str, user: &str, count: u32) -> KillEntry {
    KillEntry {
        seq,
        minute_unix: minute,
        name: name.into(),
        user: user.into(),
        count,
    }
}

async fn next_ack(sim: &mut SimAgent) -> u64 {
    let end = tokio::time::Instant::now() + WAIT;
    loop {
        let left = end.saturating_duration_since(tokio::time::Instant::now());
        match sim.next_frame(left).await {
            Some(ServerFrame {
                msg: Some(server_frame::Msg::KillReportAck(a)),
            }) => return a.up_to_seq,
            Some(_) => {}
            None => panic!("no KillReportAck"),
        }
    }
}

async fn list(
    s: &TestServer,
    t: &str,
    r: ListKillsRequest,
) -> Result<Vec<(u64, i64, String, String, u32)>, tonic::Status> {
    let rows = ControlClient::new(s.grpc().await)
        .list_kills(req(t, r))
        .await?
        .into_inner()
        .kills;
    Ok(rows
        .into_iter()
        .map(
            |Kill {
                 computer_id,
                 minute_unix,
                 name,
                 user,
                 count,
             }| { (computer_id, minute_unix, name, user, count) },
        )
        .collect())
}

fn of(computer_id: u64) -> ListKillsRequest {
    ListKillsRequest {
        computer_id,
        ..ListKillsRequest::default()
    }
}

#[tokio::test]
async fn reports_are_stored_grouped_and_a_resend_replaces_the_count() {
    let s = TestServer::start().await;
    let mut a = AdminClient::new(s.grpc().await);
    let t = s.admin_token().await;
    let r = room(&mut a, &t, "Sala 1").await;
    let mut sim = agent(&s, &mut a, &t, r).await;
    let id = sim.id();

    sim.send_kills(vec![
        entry(10, M, "roblox.exe", "elev", 3),
        entry(11, M + 60, "roblox.exe", "elev", 1),
        entry(12, M, "steam.exe", "", 2),
    ])
    .await;
    assert_eq!(next_ack(&mut sim).await, 12);
    // The same minute again after the first entry was sent: another seq, summed.
    sim.send_kills(vec![entry(13, M, "roblox.exe", "elev", 2)])
        .await;
    assert_eq!(next_ack(&mut sim).await, 13);
    // A resend of seq 11 with a grown count replaces it.
    sim.send_kills(vec![entry(11, M + 60, "roblox.exe", "elev", 4)])
        .await;
    assert_eq!(next_ack(&mut sim).await, 11);

    let rows = list(&s, &t, of(id)).await.unwrap();
    assert_eq!(
        rows,
        vec![
            (id, M + 60, "roblox.exe".into(), "elev".into(), 4),
            (id, M, "roblox.exe".into(), "elev".into(), 5),
            (id, M, "steam.exe".into(), String::new(), 2),
        ]
    );
    let since = list(
        &s,
        &t,
        ListKillsRequest {
            since_unix: M + 1,
            ..of(id)
        },
    )
    .await
    .unwrap();
    assert_eq!(since.len(), 1);
    let one = list(&s, &t, ListKillsRequest { limit: 1, ..of(0) })
        .await
        .unwrap();
    assert_eq!(one.len(), 1);
}

#[tokio::test]
async fn bad_entries_are_skipped_but_acked() {
    let s = TestServer::start().await;
    let mut a = AdminClient::new(s.grpc().await);
    let t = s.admin_token().await;
    let mut sim = agent(&s, &mut a, &t, 0).await;
    let long = "x".repeat(500);
    sim.send_kills(vec![
        entry(0, M, "zero-seq", "", 1),
        entry(5, M, "   ", "", 1),
        entry(6, M, "nocount", "", 0),
        entry(u64::MAX, M, "huge-seq", "", 1),
        entry(7, M + 17, &long, &long, 1),
    ])
    .await;
    assert_eq!(next_ack(&mut sim).await, u64::MAX);
    let rows = list(&s, &t, of(sim.id())).await.unwrap();
    assert_eq!(rows.len(), 1);
    assert_eq!(rows[0].1, M, "the minute is rounded down");
    assert_eq!(rows[0].2.chars().count(), 200);
    assert_eq!(rows[0].3.chars().count(), 200);
}

#[tokio::test]
async fn teachers_see_only_their_rooms() {
    let s = TestServer::start().await;
    let mut a = AdminClient::new(s.grpc().await);
    let t = s.admin_token().await;
    let r1 = room(&mut a, &t, "Sala 1").await;
    let r2 = room(&mut a, &t, "Sala 2").await;
    let mut pc1 = agent(&s, &mut a, &t, r1).await;
    let mut pc2 = agent(&s, &mut a, &t, r2).await;
    pc1.send_kills(vec![entry(1, M, "a.exe", "", 1)]).await;
    next_ack(&mut pc1).await;
    pc2.send_kills(vec![entry(1, M, "b.exe", "", 1)]).await;
    next_ack(&mut pc2).await;

    let prof = s.teacher_token("prof", &[r1]).await;
    let all = list(&s, &prof, of(0)).await.unwrap();
    assert_eq!(all.len(), 1);
    assert_eq!(all[0].2, "a.exe");
    let room1 = list(
        &s,
        &prof,
        ListKillsRequest {
            room_id: r1,
            ..of(0)
        },
    )
    .await;
    assert_eq!(room1.unwrap().len(), 1);
    let denied = list(&s, &prof, of(pc2.id())).await.unwrap_err();
    assert_eq!(denied.code(), tonic::Code::PermissionDenied);
    let denied = list(
        &s,
        &prof,
        ListKillsRequest {
            room_id: r2,
            ..of(0)
        },
    )
    .await
    .unwrap_err();
    assert_eq!(denied.code(), tonic::Code::PermissionDenied);
    let missing = list(&s, &prof, of(999)).await.unwrap_err();
    assert_eq!(missing.code(), tonic::Code::PermissionDenied);
    let missing = list(&s, &t, of(999)).await.unwrap_err();
    assert_eq!(missing.code(), tonic::Code::NotFound);

    assert_eq!(list(&s, &t, of(0)).await.unwrap().len(), 2);
}

#[tokio::test]
async fn revoking_a_computer_drops_its_rows() {
    let s = TestServer::start().await;
    let mut a = AdminClient::new(s.grpc().await);
    let t = s.admin_token().await;
    let mut sim = agent(&s, &mut a, &t, 0).await;
    let id = sim.id();
    sim.send_kills(vec![entry(1, M, "game", "", 1)]).await;
    next_ack(&mut sim).await;
    a.revoke_computer(req(&t, ComputerIdRequest { id }))
        .await
        .unwrap();
    assert!(list(&s, &t, of(0)).await.unwrap().is_empty());
}
