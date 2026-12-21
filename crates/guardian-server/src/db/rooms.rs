//! `rooms`.

use guardian_proto::v1 as pb;

use super::settings::bump_state_version;
use super::{Db, DbError};

type Row = (i64, String, i64, bool);

fn to_proto((id, name, active_profile_id, power_off): Row) -> pb::Room {
    pb::Room {
        id,
        name,
        active_profile_id,
        power_off,
    }
}

/// Every room, by name.
pub async fn list(db: &Db) -> Result<Vec<pb::Room>, DbError> {
    let rows: Vec<Row> =
        sqlx::query_as("SELECT id, name, active_profile_id, power_off FROM rooms ORDER BY name")
            .fetch_all(&db.read)
            .await?;
    Ok(rows.into_iter().map(to_proto).collect())
}

/// One room.
pub async fn get(db: &Db, id: i64) -> Result<Option<pb::Room>, DbError> {
    let r: Option<Row> =
        sqlx::query_as("SELECT id, name, active_profile_id, power_off FROM rooms WHERE id = ?")
            .bind(id)
            .fetch_optional(&db.read)
            .await?;
    Ok(r.map(to_proto))
}

/// A room by exact name.
pub async fn by_name(db: &Db, name: &str) -> Result<Option<pb::Room>, DbError> {
    let id: Option<i64> = sqlx::query_scalar("SELECT id FROM rooms WHERE name = ?")
        .bind(name)
        .fetch_optional(&db.read)
        .await?;
    match id {
        Some(id) => get(db, id).await,
        None => Ok(None),
    }
}

/// Creates a room whose active profile is the school default.
pub async fn create(db: &Db, name: &str) -> Result<pb::Room, DbError> {
    let id = sqlx::query(
        "INSERT INTO rooms(name, active_profile_id) \
         SELECT ?, default_profile_id FROM settings WHERE id = 1",
    )
    .bind(name)
    .execute(&db.write)
    .await?
    .last_insert_rowid();
    get(db, id)
        .await?
        .ok_or(DbError::Sqlx(sqlx::Error::RowNotFound))
}

/// Renames a room; `None` if it does not exist.
pub async fn rename(db: &Db, id: i64, name: &str) -> Result<Option<pb::Room>, DbError> {
    let n = sqlx::query("UPDATE rooms SET name = ? WHERE id = ?")
        .bind(name)
        .bind(id)
        .execute(&db.write)
        .await?
        .rows_affected();
    if n == 0 { Ok(None) } else { get(db, id).await }
}

/// Deletes a room (its computers lose their room); `false` if it did not exist.
pub async fn delete(db: &Db, id: i64) -> Result<bool, DbError> {
    let mut tx = db.write.begin().await?;
    let n = sqlx::query("DELETE FROM rooms WHERE id = ?")
        .bind(id)
        .execute(&mut *tx)
        .await?
        .rows_affected();
    if n > 0 {
        bump_state_version(&mut tx).await?;
    }
    tx.commit().await?;
    Ok(n > 0)
}

/// Sets the active profile; `None` if the room does not exist.
pub async fn set_active_profile(
    db: &Db,
    room_id: i64,
    profile_id: i64,
) -> Result<Option<pb::Room>, DbError> {
    let mut tx = db.write.begin().await?;
    let n = sqlx::query("UPDATE rooms SET active_profile_id = ? WHERE id = ?")
        .bind(profile_id)
        .bind(room_id)
        .execute(&mut *tx)
        .await?
        .rows_affected();
    if n == 0 {
        return Ok(None);
    }
    bump_state_version(&mut tx).await?;
    tx.commit().await?;
    get(db, room_id).await
}

/// Keeps the room's computers off or lets them start; `None` if the room does
/// not exist. The state version changes only when the value does.
pub async fn set_power_off(
    db: &Db,
    room_id: i64,
    power_off: bool,
) -> Result<Option<pb::Room>, DbError> {
    let mut tx = db.write.begin().await?;
    let n = sqlx::query("UPDATE rooms SET power_off = ? WHERE id = ? AND power_off != ?")
        .bind(power_off)
        .bind(room_id)
        .bind(power_off)
        .execute(&mut *tx)
        .await?
        .rows_affected();
    if n > 0 {
        bump_state_version(&mut tx).await?;
    }
    tx.commit().await?;
    get(db, room_id).await
}
