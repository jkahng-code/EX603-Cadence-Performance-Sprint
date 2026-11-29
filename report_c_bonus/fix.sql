-- Bonus Report C: "Your Recent Listening"
-- Question: What are listener 1's 50 most recent plays?
--
-- Problem: without an index on user_id, PostgreSQL walked backward
-- through the played_at index and filtered on user_id, discarding
-- 7,233 other listeners' plays to find 50 of listener 1's, and visited
-- the table for each one to get track_id. For a light listener, that
-- walk could cover most of the table.
--
-- Fix: no new index. The Report A index (user_id, played_at, track_id)
-- already holds every column this query needs from plays, sorted by
-- listener and then by time. Reading it backward returns the newest
-- plays first, and LIMIT 50 stops after 50 entries (index-only scan).

CREATE INDEX IF NOT EXISTS idx_plays_user_played_track
    ON plays (user_id, played_at, track_id);

-- The query itself is unchanged.
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;