-- Each computer's local whitelist (whitelist.txt) as its agent last reported it,
-- and a change from a console the agent has not applied yet.
-- Lists are program names joined by '\n' (names never contain one).

CREATE TABLE local_whitelist (
    computer_id INTEGER PRIMARY KEY REFERENCES computers(id) ON DELETE CASCADE,
    -- NULL = never reported.
    apps        TEXT,
    reported_at INTEGER NOT NULL DEFAULT 0,
    -- NULL = no change waiting.
    pending     TEXT,
    pending_id  TEXT,
    -- Why the last change could not be written on the computer.
    error       TEXT NOT NULL DEFAULT ''
);
