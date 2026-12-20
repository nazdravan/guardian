//! `kill_log`: programs the agents closed.

use guardian_proto::v1 as pb;
use sqlx::Row;

use super::{Db, DbError};

/// Which rows to read.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct KillFilter {
    /// One computer.
    pub computer_id: Option<u64>,
    /// Computers now in this room.
    pub room_id: Option<i64>,
    /// Only computers now in one of these rooms (`None` = every computer).
    pub visible_rooms: Option<Vec<i64>>,
    /// Minutes at or after this (Unix seconds).
    pub since: i64,
    /// Most rows.
    pub limit: u32,
}

/// Rows grouped by computer, minute, program and user, newest first.
pub async fn list(db: &Db, f: &KillFilter) -> Result<Vec<pb::Kill>, DbError> {
    let computer = f
        .computer_id
        .and_then(|c| i64::try_from(c).ok())
        .unwrap_or(0);
    let rooms = f
        .visible_rooms
        .as_ref()
        .map(|r| serde_json::to_string(r).unwrap_or_else(|_| "[]".into()));
    let rows = sqlx::query(
        "SELECT k.computer_id, k.minute, k.name, k.user, SUM(k.count) AS n \
         FROM kill_log k JOIN computers c ON c.id = k.computer_id \
         WHERE k.minute >= ? \
           AND (? = 0 OR k.computer_id = ?) \
           AND (? = 0 OR c.room_id = ?) \
           AND (? IS NULL OR c.room_id IN (SELECT value FROM json_each(?))) \
         GROUP BY k.computer_id, k.minute, k.name, k.user \
         ORDER BY k.minute DESC, k.computer_id, k.name, k.user \
         LIMIT ?",
    )
    .bind(f.since)
    .bind(computer)
    .bind(computer)
    .bind(f.room_id.unwrap_or(0))
    .bind(f.room_id.unwrap_or(0))
    .bind(rooms.clone())
    .bind(rooms)
    .bind(i64::from(f.limit))
    .fetch_all(&db.read)
    .await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in &rows {
        let n: i64 = r.try_get("n")?;
        out.push(pb::Kill {
            computer_id: u64::try_from(r.try_get::<i64, _>("computer_id")?).unwrap_or(0),
            minute_unix: r.try_get("minute")?,
            name: r.try_get("name")?,
            user: r.try_get("user")?,
            count: u32::try_from(n).unwrap_or(u32::MAX),
        });
    }
    Ok(out)
}
