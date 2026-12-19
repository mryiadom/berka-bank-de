# Q12: EXPLAIN ANALYZE on Q4 (Postgres, raw.trans, 1,056,320 rows)

Script: `q12_explain_q4.sql`. Index added: `(account_id, date desc, trans_id desc)`.
Measured 19 Dec 2026 on my Mac. Each version was run twice; the second run has a warmer cache.

| Version | Index | Plan | Run 1 | Run 2 |
|---|---|---|---|---|
| A. Window function | no | Seq Scan, sort spills to disk | 4,272 ms | 2,403 ms |
| B. `DISTINCT ON` | no | Seq Scan, sort spills to disk | 3,172 ms | 1,674 ms |
| C. Window function | yes | Index Scan, no big sort | 2,896 ms | 845 ms |
| D. `DISTINCT ON` | yes | Index Scan, no big sort | 1,136 ms | 797 ms |

## What I learnt
- Without the index, Postgres reads the whole table and sorts about 1 million rows, using disk.
- The index already holds the rows in the order needed, so the big sort disappears.
- All 1,056,320 index entries are still read, because neither query can jump straight to the
  latest row of each account. The saving comes from not sorting.
- On a warm cache, C and D are close. Timings vary from run to run, so compare the plans as well.
- The index costs disk space and makes inserts slower.
- These queries return account and balance only. Q4 also joins to the owner, which is a small step.
