-- Agent self-update: the release every agent is asked to run ('' = none) and,
-- per computer, the last update that failed there.
ALTER TABLE settings ADD COLUMN agent_update TEXT NOT NULL DEFAULT '';
ALTER TABLE computers ADD COLUMN update_error TEXT NOT NULL DEFAULT '';
