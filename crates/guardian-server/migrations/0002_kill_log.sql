-- Programs the agents closed, one row per agent journal entry (minute, program, user).
-- A resend of the same (computer_id, seq) replaces the count.

CREATE TABLE kill_log (
    computer_id INTEGER NOT NULL REFERENCES computers(id) ON DELETE CASCADE,
    seq         INTEGER NOT NULL,
    minute      INTEGER NOT NULL,
    name        TEXT NOT NULL,
    user        TEXT NOT NULL,
    count       INTEGER NOT NULL,
    PRIMARY KEY (computer_id, seq)
);
CREATE INDEX kill_log_minute ON kill_log(minute);
CREATE INDEX kill_log_computer_minute ON kill_log(computer_id, minute);
