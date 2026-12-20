//! `local_whitelist`: each computer's `whitelist.txt` as reported, and the
//! change a console asked for that the agent has not applied yet.

use super::{Db, DbError};

/// One computer's row.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct WhitelistRow {
    /// The list on the computer; `None` = never reported.
    pub apps: Option<Vec<String>>,
    /// When it was reported (Unix seconds).
    pub reported_at: i64,
    /// The change waiting for the agent: its id and the names.
    pub pending: Option<(String, Vec<String>)>,
    /// Why the last change failed on the computer.
    pub error: String,
}

fn join(apps: &[String]) -> String {
    apps.join("\n")
}

fn split(s: &str) -> Vec<String> {
    s.split('\n')
        .filter(|n| !n.is_empty())
        .map(str::to_string)
        .collect()
}

/// `apps, reported_at, pending, pending_id, error`.
type RawRow = (Option<String>, i64, Option<String>, Option<String>, String);

fn id_i64(id: u64) -> i64 {
    i64::try_from(id).unwrap_or(i64::MAX)
}

/// The row of `computer_id` (empty when there is none).
pub async fn get(db: &Db, computer_id: u64) -> Result<WhitelistRow, DbError> {
    let row: Option<RawRow> = sqlx::query_as(
        "SELECT apps, reported_at, pending, pending_id, error FROM local_whitelist \
             WHERE computer_id = ?",
    )
    .bind(id_i64(computer_id))
    .fetch_optional(&db.read)
    .await?;
    Ok(match row {
        None => WhitelistRow::default(),
        Some((apps, reported_at, pending, pending_id, error)) => WhitelistRow {
            apps: apps.as_deref().map(split),
            reported_at,
            pending: pending.zip(pending_id).map(|(p, id)| (id, split(&p))),
            error,
        },
    })
}

/// A console asked for `apps`; replaces any earlier change not applied yet.
/// `false` if the computer does not exist.
pub async fn set_pending(
    db: &Db,
    computer_id: u64,
    pending_id: &str,
    apps: &[String],
) -> Result<bool, DbError> {
    let r = sqlx::query(
        "INSERT INTO local_whitelist (computer_id, pending, pending_id, error) \
         SELECT ?1, ?2, ?3, '' WHERE EXISTS (SELECT 1 FROM computers WHERE id = ?1) \
         ON CONFLICT(computer_id) DO UPDATE SET pending = ?2, pending_id = ?3, error = ''",
    )
    .bind(id_i64(computer_id))
    .bind(join(apps))
    .bind(pending_id)
    .execute(&db.write)
    .await?;
    Ok(r.rows_affected() > 0)
}

/// The agent reported its list; when it answers the waiting change
/// (`applied_id`), that change is done (with `error` when it failed).
pub async fn reported(
    db: &Db,
    computer_id: u64,
    apps: &[String],
    applied_id: &str,
    error: &str,
    now: i64,
) -> Result<(), DbError> {
    sqlx::query(
        "INSERT INTO local_whitelist (computer_id, apps, reported_at) \
         SELECT ?1, ?2, ?3 WHERE EXISTS (SELECT 1 FROM computers WHERE id = ?1) \
         ON CONFLICT(computer_id) DO UPDATE SET apps = ?2, reported_at = ?3, \
           error = CASE WHEN ?4 <> '' AND pending_id = ?4 THEN ?5 ELSE error END, \
           pending = CASE WHEN ?4 <> '' AND pending_id = ?4 THEN NULL ELSE pending END, \
           pending_id = CASE WHEN ?4 <> '' AND pending_id = ?4 THEN NULL ELSE pending_id END",
    )
    .bind(id_i64(computer_id))
    .bind(join(apps))
    .bind(now)
    .bind(applied_id)
    .bind(error)
    .execute(&db.write)
    .await?;
    Ok(())
}
