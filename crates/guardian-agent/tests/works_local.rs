#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]
//! "Collect works" over the school network, from the agent's side.

mod common_local;

use common_local::*;
use guardian_agent::works_local::CHUNK;
use guardian_local::channel::{LocalStream, connect};
use guardian_platform::UserSession;
use guardian_proto::v1::{
    LocalActor, LocalReply, LocalRequest, WorksListRequest, WorksReadRequest,
    local_reply::Kind as Reply, local_request::Kind,
};

fn elev() -> UserSession {
    UserSession {
        id: "1".into(),
        user: "elev".into(),
        uid: None,
        env: vec![],
    }
}

async fn ask(ch: &mut LocalStream, actor: &LocalActor, kind: Kind) -> Reply {
    ch.send(&LocalRequest {
        id: "w".into(),
        actor: Some(actor.clone()),
        kind: Some(kind),
    })
    .await
    .unwrap();
    let r: LocalReply = ch.recv().await.unwrap();
    assert_eq!(r.request_id, "w");
    r.kind.unwrap()
}

fn list(room_id: i64, start: u32) -> Kind {
    Kind::WorksList(WorksListRequest { room_id, start })
}

fn read(room_id: i64, index: u32, offset: u64) -> Kind {
    Kind::WorksRead(WorksReadRequest {
        room_id,
        index,
        offset,
    })
}

fn code(r: &Reply) -> &str {
    match r {
        Reply::Refused(x) => &x.code,
        other => panic!("{other:?}"),
    }
}

#[tokio::test]
async fn files_are_listed_and_read_while_online() {
    let w = world().await;
    let docs = tempfile::tempdir().unwrap();
    let big: Vec<u8> = (0..CHUNK * 2 + 7).map(|i| (i % 251) as u8).collect();
    std::fs::create_dir(docs.path().join("Info")).unwrap();
    std::fs::write(docs.path().join("Info/big.bin"), &big).unwrap();
    std::fs::write(docs.path().join("empty.txt"), "").unwrap();
    w.f.set_documents(Some(docs.path().to_path_buf()));
    let h = started_with(&w, opts_with_listener(&w.paths, &w.f)).await;
    assert!(h.status().online);
    let (tcp, _) = h.local_addrs().unwrap();
    let key = agent_public(&w.paths);
    let mut ch = connect(tcp, &w.console_key, w.console_id, &key, test_limits())
        .await
        .unwrap();

    // Nothing was listed yet; then nobody is signed in.
    let r = ask(&mut ch, &w.teacher, read(w.room, 0, 0)).await;
    assert_eq!(code(&r), "bad_request");
    w.f.set_session(None);
    let r = ask(&mut ch, &w.teacher, list(w.room, 0)).await;
    assert_eq!(code(&r), "no_user");

    w.f.set_session(Some(elev()));
    let Reply::WorksList(l) = ask(&mut ch, &w.teacher, list(w.room, 0)).await else {
        panic!("no list")
    };
    assert_eq!((l.user.as_str(), l.total, l.skipped), ("elev", 2, 0));
    let paths: Vec<_> = l.files.iter().map(|f| f.path.as_str()).collect();
    assert_eq!(paths, ["Info/big.bin", "empty.txt"]);
    assert_eq!(l.files[0].size, big.len() as u64);

    let mut got = Vec::new();
    loop {
        let r = ask(&mut ch, &w.teacher, read(w.room, 0, got.len() as u64)).await;
        let Reply::WorksChunk(c) = r else {
            panic!("{r:?}")
        };
        got.extend(c.data);
        if c.last {
            break;
        }
    }
    assert_eq!(got, big);
    let Reply::WorksChunk(c) = ask(&mut ch, &w.teacher, read(w.room, 1, 0)).await else {
        panic!("no chunk")
    };
    assert!(c.data.is_empty() && c.last);
    let r = ask(&mut ch, &w.teacher, read(w.room, 2, 0)).await;
    assert_eq!(code(&r), "bad_request");

    // Only for this room and its users, on every request.
    let r = ask(&mut ch, &w.teacher, read(w.room + 1, 0, 0)).await;
    assert_eq!(code(&r), "not_in_room");
    let other = LocalActor {
        user_id: 999,
        login: "other".into(),
    };
    for k in [list(w.room, 0), read(w.room, 0, 0)] {
        assert_eq!(code(&ask(&mut ch, &other, k).await), "unauthorized");
    }

    // The profile switch still needs the server to be away.
    assert_eq!(h.status().profile_name, "Lesson");

    // The server's log has it at once: who, and only once per collection.
    let mut n = 0;
    for _ in 0..100 {
        let db = w.server().open_db_read_only().await;
        n = sqlx::query_scalar::<_, i64>(
            "SELECT COUNT(*) FROM audit_log WHERE source = 'local' AND action = 'local.collect_works'",
        )
        .fetch_one(&db)
        .await
        .unwrap();
        if n >= 2 {
            break;
        }
        tokio::time::sleep(std::time::Duration::from_millis(50)).await;
    }
    assert_eq!(n, 2, "one for each list that was allowed");
    h.shutdown().await;
}

#[tokio::test]
async fn a_long_list_comes_in_pages() {
    let w = world().await;
    let docs = tempfile::tempdir().unwrap();
    for i in 0..600 {
        std::fs::write(docs.path().join(format!("{i:04}-{}", "n".repeat(150))), "x").unwrap();
    }
    w.f.set_documents(Some(docs.path().to_path_buf()));
    w.f.set_session(Some(elev()));
    let h = started_with(&w, opts_with_listener(&w.paths, &w.f)).await;
    let (tcp, _) = h.local_addrs().unwrap();
    let key = agent_public(&w.paths);
    let mut ch = connect(tcp, &w.console_key, w.console_id, &key, test_limits())
        .await
        .unwrap();
    let mut all = Vec::new();
    let mut pages = 0;
    loop {
        let Reply::WorksList(l) = ask(&mut ch, &w.teacher, list(w.room, all.len() as u32)).await
        else {
            panic!("no list")
        };
        assert_eq!(l.total, 600);
        pages += 1;
        all.extend(l.files.into_iter().map(|f| f.path));
        if all.len() >= 600 {
            break;
        }
    }
    assert!(pages > 1, "{pages}");
    all.dedup();
    assert_eq!(all.len(), 600);
    h.shutdown().await;
}
