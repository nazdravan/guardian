-- A room kept off: its computers power off whenever they start (AgentState.power_off).
ALTER TABLE rooms ADD COLUMN power_off INTEGER NOT NULL DEFAULT 0;
