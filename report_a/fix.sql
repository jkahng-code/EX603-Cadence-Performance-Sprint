-- Report A: "Your Top Songs This Year"
-- Question: What are listener 1's 20 most-played songs in 2025?
--
-- Problem: plays had no index on user_id, so PostgreSQL scanned all
-- ~3 million rows to find about 10,000. The existing played_at index
-- wasn't used because a full year is about half the table.
--
-- Fix: a composite index with the equality column (user_id) first,
-- the range column (played_at) second, and track_id last so the index
-- covers every column the query needs from plays (an index-only scan).

CREATE INDEX IF NOT EXISTS idx_plays_user_played_track
    ON plays (user_id, played_at, track_id);

VACUUM ANALYZE plays;

-- The query itself is unchanged; only the index was added.
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;