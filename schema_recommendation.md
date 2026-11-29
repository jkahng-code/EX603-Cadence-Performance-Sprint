# Schema Recommendation: Adding Region

**Choice: Hybrid** (a `regions` table plus `region_code` copied onto `plays`)

I would choose the hybrid approach because it balances query performance
with keeping the data organized. Storing `region_code` on `plays` lets
PostgreSQL filter plays by region without joining through `listeners` on
every run, and an index on `plays (region_code, played_at, track_id)` would
let the regional report run as an index-only scan. The cost is that every
new play has to store a region code and that index covers millions of rows,
so writes get slightly heavier and the index takes more disk space. Keeping
a separate `regions` table means display names and sub-regions are stored
once, not repeated on millions of plays. Report A taught me that a filter is
only fast when the filtered column is in an index on `plays` itself and comes
first, which the normalized design can't offer, so I think the extra storage
is worth it for fast regional reports.