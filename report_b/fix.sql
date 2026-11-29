-- Report B: "Top Listeners This Month"
-- Question: Which 20 listeners played the most minutes in December 2025?
--
-- Problem 1 (SARGability): WHERE DATE(p.played_at) BETWEEN ... wrapped
-- the indexed column in a function, so idx_plays_played_at could not be
-- used and every row had to be scanned. It also broke the row estimate.
-- Fix 1: compare the raw column against a half-open range instead.
--
-- Problem 2: after fix 1 the index was used, but December's plays are
-- scattered across nearly every page of the table (Heap Blocks: exact=21906),
-- so fetching user_id and play_duration_seconds still read ~22,000 pages.
-- Fix 2: replace idx_plays_played_at with a covering version that stores
-- user_id and play_duration_seconds, so the query never visits the table.
-- The old index is dropped because the new one does everything it did.

CREATE INDEX IF NOT EXISTS idx_plays_played_at_covering
    ON plays (played_at) INCLUDE (user_id, play_duration_seconds);

DROP INDEX IF EXISTS idx_plays_played_at;

VACUUM ANALYZE plays;

-- Fixed query: same results, SARGable date range.
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;