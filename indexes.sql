-- =================================================================
-- indexes.sql: every index kept on plays after the performance sprint
-- Database: ex603_data (Unit 7 scale-up, about 3 million rows in plays)
--
-- No two indexes overlap: each starts with a different column, so each
-- serves queries the others cannot. plays_pkey (on play_id) is created
-- automatically by the PRIMARY KEY and is not listed here.
-- =================================================================

-- Reports A and C: finds one listener's plays directly (user_id first
-- for the equality filter, played_at second for the date range and the
-- newest-first sort), and track_id makes it covering, so both reports
-- run as index-only scans without visiting the table.
CREATE INDEX IF NOT EXISTS idx_plays_user_played_track
    ON plays (user_id, played_at, track_id);

-- Report B: date-range searches on played_at, with user_id and
-- play_duration_seconds stored via INCLUDE so the monthly totals run as
-- an index-only scan. This replaces idx_plays_played_at from the
-- starting script, which it fully covers.
CREATE INDEX IF NOT EXISTS idx_plays_played_at_covering
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);

-- Removed: idx_plays_played_at (from the starting script). Keeping it
-- alongside idx_plays_played_at_covering would be an overlapping index,
-- costing disk space and slowing every insert into plays.
DROP INDEX IF EXISTS idx_plays_played_at;