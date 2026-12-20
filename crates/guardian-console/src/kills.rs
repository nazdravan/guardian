//! The "Stopped programs" view: what to ask the server for and how its rows are
//! shown. Pure logic; times are shown in the computer's local time zone.

use chrono::{DateTime, Local, NaiveTime, TimeZone};
use guardian_core::policy::AppName;
use guardian_proto::v1::{LocalWhitelistInfo, Mode, Profile};

/// What the window asks for.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct KillsQuery {
    /// Computers now in this room (0 = any the user may see).
    pub room_id: i64,
    /// One computer (0 = all).
    pub computer_id: u64,
    /// Minutes at or after this (Unix seconds; 0 = everything kept).
    pub since_unix: i64,
}

/// Most rows the window asks for.
pub const LIMIT: u32 = 2000;

/// How far back the window looks.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum Period {
    /// The last 60 minutes.
    Hour,
    /// Since local midnight.
    #[default]
    Today,
    /// The last 7 days.
    Week,
    /// Everything the server keeps.
    All,
}

impl Period {
    /// Every period, in menu order.
    pub const ALL: [Period; 4] = [Period::Hour, Period::Today, Period::Week, Period::All];

    /// Menu text.
    pub fn label(self) -> &'static str {
        match self {
            Period::Hour => "Last hour",
            Period::Today => "Today",
            Period::Week => "Last 7 days",
            Period::All => "Everything kept",
        }
    }

    /// The first minute to show, for `now_unix`.
    pub fn since(self, now_unix: i64) -> i64 {
        match self {
            Period::Hour => now_unix - 3600,
            Period::Today => local_midnight(now_unix).unwrap_or(now_unix - 86_400),
            Period::Week => now_unix - 7 * 86_400,
            Period::All => 0,
        }
    }
}

fn local(unix: i64) -> Option<DateTime<Local>> {
    Local.timestamp_opt(unix, 0).single()
}

fn local_midnight(now_unix: i64) -> Option<i64> {
    let day = local(now_unix)?.date_naive().and_time(NaiveTime::MIN);
    Some(Local.from_local_datetime(&day).earliest()?.timestamp())
}

/// "14:05" for today, "Mon 18 Dec 14:05" for the last week, "2026-12-01 14:05"
/// before that (local time).
pub fn time_text(minute_unix: i64, now_unix: i64) -> String {
    let (Some(t), Some(now)) = (local(minute_unix), local(now_unix)) else {
        return "-".into();
    };
    if t.date_naive() == now.date_naive() {
        t.format("%H:%M").to_string()
    } else if (now_unix - minute_unix) < 6 * 86_400 && minute_unix <= now_unix {
        t.format("%a %d %b %H:%M").to_string()
    } else {
        t.format("%Y-%m-%d %H:%M").to_string()
    }
}

/// The current Unix time.
pub fn now_unix() -> i64 {
    std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| i64::try_from(d.as_secs()).unwrap_or(0))
        .unwrap_or(0)
}

/// What "Allow" does with a computer's whitelist.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum AllowPlan {
    /// Not a valid program name: nothing to add.
    BadName,
    /// The computer never reported its list: sending one would replace a file
    /// the console has not seen.
    NotReported,
    /// Already in the list (or in the change still waiting).
    Already,
    /// Send this list: the change still waiting (else the reported list) plus the program.
    Set(Vec<String>),
}

/// The names a computer's whitelist holds now: the change still waiting, else
/// the reported list.
pub fn whitelist_names(info: &LocalWhitelistInfo) -> &[String] {
    if info.pending {
        &info.pending_apps
    } else {
        &info.apps
    }
}

/// How to add program `name` to the whitelist described by `info`.
pub fn allow_plan(info: &LocalWhitelistInfo, name: &str) -> AllowPlan {
    let Ok(app) = AppName::parse(name) else {
        return AllowPlan::BadName;
    };
    if !info.reported && !info.pending {
        return AllowPlan::NotReported;
    }
    let names = whitelist_names(info);
    if names.iter().any(|n| n == app.as_str()) {
        return AllowPlan::Already;
    }
    let mut out = names.to_vec();
    out.push(app.as_str().to_string());
    out.sort();
    AllowPlan::Set(out)
}

/// What "Allow in profile" does with a profile.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ProfilePlan {
    /// Not a valid program name: nothing to add.
    BadName,
    /// The profile does not allow only listed apps: adding the program to its
    /// list would block it (blacklist) or change nothing (free).
    NotWhitelist,
    /// Already in the profile's list.
    Already,
    /// Save the profile with this list.
    Set(Vec<String>),
}

/// How to add program `name` to profile `p`'s list.
pub fn profile_plan(p: &Profile, name: &str) -> ProfilePlan {
    let Ok(app) = AppName::parse(name) else {
        return ProfilePlan::BadName;
    };
    if p.mode != Mode::Whitelist as i32 {
        return ProfilePlan::NotWhitelist;
    }
    if p.apps.iter().any(|a| a.eq_ignore_ascii_case(app.as_str())) {
        return ProfilePlan::Already;
    }
    let mut out = p.apps.clone();
    out.push(app.as_str().to_string());
    out.sort();
    ProfilePlan::Set(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn allow_in_profile_only_for_whitelist_profiles() {
        let exam = Profile {
            id: 3,
            name: "Examen".into(),
            mode: Mode::Whitelist as i32,
            apps: vec!["word.exe".into()],
        };
        assert_eq!(
            profile_plan(&exam, "Calc.exe"),
            ProfilePlan::Set(vec!["calc.exe".into(), "word.exe".into()])
        );
        assert_eq!(profile_plan(&exam, "WORD.EXE"), ProfilePlan::Already);
        assert_eq!(profile_plan(&exam, "a/b"), ProfilePlan::BadName);
        let lesson = Profile {
            mode: Mode::Blacklist as i32,
            ..exam
        };
        assert_eq!(profile_plan(&lesson, "calc.exe"), ProfilePlan::NotWhitelist);
    }

    #[test]
    fn allow_adds_to_the_waiting_change_or_the_reported_list() {
        let reported = LocalWhitelistInfo {
            reported: true,
            apps: vec!["word.exe".into()],
            ..Default::default()
        };
        assert_eq!(
            allow_plan(&reported, "Calc.exe"),
            AllowPlan::Set(vec!["calc.exe".into(), "word.exe".into()])
        );
        assert_eq!(allow_plan(&reported, "WORD.exe"), AllowPlan::Already);
        assert_eq!(allow_plan(&reported, "a/b"), AllowPlan::BadName);
        let waiting = LocalWhitelistInfo {
            pending: true,
            pending_apps: vec!["paint.exe".into()],
            ..reported.clone()
        };
        assert_eq!(
            allow_plan(&waiting, "calc.exe"),
            AllowPlan::Set(vec!["calc.exe".into(), "paint.exe".into()])
        );
        assert_eq!(
            allow_plan(&LocalWhitelistInfo::default(), "calc.exe"),
            AllowPlan::NotReported
        );
    }

    #[test]
    fn periods_look_back() {
        let now = 1_766_150_000;
        assert_eq!(Period::Hour.since(now), now - 3600);
        assert_eq!(Period::Week.since(now), now - 7 * 86_400);
        assert_eq!(Period::All.since(now), 0);
        let midnight = Period::Today.since(now);
        assert!(midnight <= now && now - midnight < 86_400 + 3600);
        assert_eq!(time_text(midnight, now), "00:00");
    }

    #[test]
    fn times_are_short_for_today() {
        let now = now_unix();
        let t = time_text(now / 60 * 60, now);
        assert_eq!(t.len(), 5, "{t}");
        let old = time_text(now - 400 * 86_400, now);
        assert!(old.len() == 16 && old.as_bytes()[4] == b'-', "{old}");
        let week = time_text(now - 3 * 86_400, now);
        assert!(
            week.starts_with(|c: char| c.is_ascii_alphabetic()),
            "{week}"
        );
    }
}
