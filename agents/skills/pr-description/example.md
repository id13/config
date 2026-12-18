## Description

- `fetchEventsByResource` is the number 1 query by runtime on the EU front DB (12.1% of executor time, 42 calls/s, 0.19 cores) and number 2 on US (6.2%, 0.07 cores). Pages with long uncleared threads load up to 2,000 events per offset: up to 20.5k rows and 10 MiB per call.
- Lower `MAX_EVENTS_PER_OFFSET` from 2000 to 500. SQL fetches 501 rows as a one-row lookahead, and logs a `panic: true` error only when an unread row loses an unread event to the cap.
- Lab, heaviest page: buffers and wire bytes -48%, client decode p50 109 to 54 ms, throughput +89% at 1 client and +41% at 14. Pages under 500 events are unchanged.

<details><summary>Production stats (pganalyze)</summary>

Windows: Dec 10 and Dec 9, 11:28-14:28 UTC. Dec 9 is the predecessor DISTINCT ON query.

| DB | Window | Calls/s | Avg exec | Total exec | Share of DB |
|---|---|---:|---:|---:|---:|
| EU | [Dec 10](https://app.pganalyze.com/databases/-642267629/queries/14257781581) | 42.4 | 4.45 ms | 2,037 s | 12.1% |
| EU | [Dec 9](https://app.pganalyze.com/databases/-642267629/queries/14255702473) | 57.8 | 2.63 ms | 1,645 s | 12.1% |
| US | [Dec 10](https://app.pganalyze.com/databases/-642267661/queries/14257782288) | 19.8 | 3.48 ms | 744 s | 6.2% |
| US | [Dec 9](https://app.pganalyze.com/databases/-642267661/queries/14255702318) | 28.4 | 2.45 ms | 751 s | 5.7% |

Tail (auto_explain, plans over 50 ms): 48 of 259 EU plans and 9 of 51 US plans touch over 10k buffers. The worst read 20,590 rows across 36 offsets: [282.9 ms with 2,127 disk reads](https://app.pganalyze.com/databases/-642267629/queries/14257781581/explains/e2isf56erzg6hfazbbhdse3jcy), [106.7 ms fully cached](https://app.pganalyze.com/databases/-642267629/queries/14257781581/explains/v7ow3cypl5grpofrdsd6v3feta).

</details>

<details><summary>Lab (Postgres 14, LIMIT 2000 vs 501)</summary>

800k rows seeded to match EU pg_stats, production schema and indexes. Heavy = the 36 offsets of the worst EU plan above. Typical = 61 offsets, 173 events. Exec = warm median; decode = client socket + JSONB decode p50; tps = statements/s across clients (pgbench, 10 s).

| Page | Limit | Exec | Rows | Buffers | Wire | Decode | tps c=1 | tps c=14 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Heavy | 2000 | 16.9 ms | 20,590 | 21,113 | 10.0 MiB | 109.4 ms | 17.4 | 141.5 |
| Heavy | 501 | 11.1 ms | 10,602 | 10,971 | 5.1 MiB | 53.6 ms | 32.9 | 200.0 |
| Typical | 2000 | 0.37 ms | 234 | 664 | 116 KiB | 2.0 ms | | |
| Typical | 501 | 0.40 ms | 234 | 664 | 116 KiB | 1.9 ms | | |

</details>

<details><summary>Rows above 500 events</summary>

- Read rows, or unread rows whose 500th newest event is already read: count stays exact. Actors and non-sticky activity older than 500 events drop. No log.
- Unread rows with more than 500 unread events: count undercounts, older unread mentions and actors drop, delayed Novu checks on those events skip with `event_not_in_row`. Logs `panic: true`.
- No false positives on read rows, Pod neutral projections, never-bumped rows, or rows cleared while unread.

</details>

## Tests

- New cap tests in `inbox_row_resource.test.ts`: exactly 500 unread events after a read one (no log), 501 unread (newest 500 kept, panic logged), and no log for read rows, Pod neutral projections and rows cleared while unread.
- Breaking the cap or the panic condition fails them.

## Risk

- Rows with 500 or fewer post-clear events: same result.
- Above 500: older actors and activity drop; unread undercounts log a panic. Rollback is a one-constant revert.

## Deploy Plan

- Deploy front and front-worker. No migration.
- Watch logs for "Inbox event cap prevented reaching readUpToEventId", and the query in pganalyze.
