# EX603 Unit 7: Cadence Performance Sprint

Query optimization for Cadence's "Year in Music" feature: before and after
query plans, the fix for each report, the indexes kept, and a schema
recommendation for adding region.

**Author:** Jordan Kahng
**Teammates:** None (completed solo, asynchronous version)
**Database:** PostgreSQL, `ex603_data` with the Unit 7 scale-up data
(about 3 million rows in `plays`)

## Contents

| Path | What's there |
|---|---|
| `report_a/` | "Your Top Songs This Year": plans and fix |
| `report_b/` | "Top Listeners This Month": plans and fix |
| `report_c_bonus/` | "Your Recent Listening" (bonus): plans and fix |
| `indexes.sql` | Every index kept, with one line of reasoning each |
| `schema_recommendation.md` | Recommendation for adding region |