---
name: dust-db-perf
description: Investigate Dust front-api latency and front DB load (slow endpoints, p95 regressions, front DB CPU spikes or high baseline, "DB at 80%", heavy queries). Datadog APM + pganalyze read-only, "prove it" with plan links, measure a query fix in a local Postgres lab (pgbench, parity) and before/after deploy.
---

# dust-db-perf

Hard rules:
- Never run SQL against prod: no psql, SELECT or EXPLAIN. Prod insight comes from Datadog and pganalyze only.
- pganalyze workbooks (EXPLAIN ANALYZE through the collector) are the one allowed exception.
- Local SQL runs only on the lab container or dev/test DBs.
- Read-only on GitHub and Slack: post nothing.

## 1. Windows

1. Use UTC. jd's graphs are UTC+1: convert before querying.
2. Pick a bad window and a normal window. Widen the normal one (same hours, prior day) when traces are thin.
3. Report every number for both windows, with its sample size.

## 2. Datadog facts

- Server spans: `service:front`, operation `hono.request`, `kube_deployment:front-deployment`. `trace.express.request` returns nothing.
- `trace.hono.request` is a distribution with no `cell` tag: scope it `region:europe-west1`. `trace.hono.request.hits` has `cell:cell-00001`.
- On the distribution use `p50:`, `p95:`, `avg:`. Scalar `count:`/`sum:` return nonsense; count with `.hits`.
- Endpoint resource names look like `get_/api/w/:wid/inbox`.
- DB spans: `service:front-postgres` (API pods), `service:front-worker-postgres` (workers). Metrics `trace.pg.query`, `trace.pg.query.hits`; the SQL is the resource name.
- Big statements land in resource `Non-parsable SQL query`. Count it; it shrinks when an inlined query is fixed.
- Pool wait: span attribute `@db.pool.wait_time_ms` on pg spans, recorded before the span starts. Pool is 10 connections per pod.
- `sequelize.pool.*`: always scope `kube_deployment:<name>`. Unscoped reads are dominated by worker deployments. No `kube_container_name` tag.
- DB CPU: `max:gcp.cloudsql.database.cpu.utilization{database_id:*cell-00001-front-db*} by {database_id}` (fraction; the replica is its own series).
- pganalyze has no CPU data for Cloud SQL. Busy cores = utilization x reserved cores (EU front DB: 16).
- `execute_code`: `import { client, v1, v2 } from "@datadog/datadog-api-client";` statically. `import()` is disabled.
- `get_datadog_trace` fan-out hits rate limits: report how many traces failed.

Caller attribution (indexed spans have no trace-root facet):
1. `search_datadog_spans` for the method span, collect trace ids across several windows.
2. `get_datadog_trace` with `only_service_entry_spans: true`, `include_path: ["resource_name:<method>"]`. `operation_name:` matches nothing.
3. Map call sites to routes: `front-api/routes/**`, resource = `${method} ${routePath}` (`front-api/middlewares/request_logger.ts`).

Notebooks:
- Every number in a widget (APM grouped by the caller entry span, timeseries, toplist). Markdown cells for prose only, never data tables.
- DDSQL needs 3 cells: `analysis_data_source`, `analysis_sql` (`FROM <upstream>`), then a `query_table` cell with `request_type: "local_dataset"`. Dashboards have no SQL source.
- Appending cells can renumber cell ids: re-read the notebook after edits.

## 3. Per-endpoint time split

1. Take 20+ traces per endpoint per window. Bad window: all indexed traces. Normal: the slowest half (or slowest N) of a wide window.
2. Attribute each ms once, in order: PG execution, pool wait, Redis, outbound HTTP, other.
3. The parts sum to 100%. Name the remainder ("other: likely JS CPU, not proven").
4. Report median and max pg queries and Redis calls per request. Sequential queries multiply pool wait.

## 4. pganalyze

- `list_servers`, then `get_databases`.
  - EU cell-00001-front-db: server `bzhth5fdfzfo7ewfnsnhnvaixe`, database `-642267629`.
  - US cell-00000-front-db: database `-642267661`.
- Rank with `get_query_stats`, bad vs normal window: calls/s, avg, % of runtime.
- Exclude `SET application_name` (pooler, about one per transaction) from statement totals; say "non-SET statements".
- Executor stats exclude parse and plan. Cross-check with backend snapshots (section 5).
- `get_backends` / `get_backend_counts` at several timestamps: save to a file, group by fingerprint and client in python. Outputs overflow.
- `get_query_explains`, then link `https://app.pganalyze.com/databases/<db>/queries/<queryId>/explains/<explainId>`.
- auto_explain samples are executor time only, slow statements (seen at 50ms and up). Slow-statement log lines include parse and plan.
- Plan lines that prove a claim:
  - `loops=N` on the inner node, times rows per loop.
  - `Rows Removed by Filter`, and a key sitting in `Filter` instead of `Index Cond`.
  - `Buffers: shared hit/read` per node: which node holds the work.
  - estimated vs `actual rows` (flip risk); `Sort Method: external merge` (work_mem spill).
- Workbooks need PG 14.25+ (cell-00001 was refused at 14.23). No schema changes: emulate a dropped index with `col + 0`.
- Fingerprints: inlined literal lists split one query into one fingerprint per list length. A one-item `IN` and `=` share one. WHERE order changes the id.
- Before any index: `get_table`, read `updatesPerMinute` and `hotUpdateCapable` per column.

## 5. Little's law and per-statement overhead

- active backends = calls/s x wall time per call, so wall time = active / calls/s.
- Small share of executor time but big share of active backends = parse, plan or CPU queueing.
  - Example: inbox UNION, ~160 active at ~32 calls/s = ~5s per call vs 17ms executor. ~5% of executor time, ~50% of backends.
- Per-statement overhead = (busy cores - execution s/s) / statements/s. Label it derived, upper bound (planning, protocol, background).
  - Example: EU, 8.1 busy cores, 2.4 executing, ~21k statements/s = ~270us per statement.
- Always show the formula and its inputs next to the number.

## 6. Local lab

Helpers in `scripts/` next to this file (env `LAB_PORT`=55432, `LAB_DB`=lab, `LAB_PASSWORD`=lab):

```sh
S=~/.agents/skills/dust-db-perf/scripts
$S/lab-up.sh <x>-lab <prod PG major> <prod work_mem>   # docker postgres, fsync off, shared_buffers 1GB
$S/psqlw -f schema.sql                                 # psql wrapper: zsh does not word-split "$P"
$S/warm-explain.sh q.sql 8                             # 8x EXPLAIN (ANALYZE, BUFFERS, SUMMARY) in ONE session
$S/parity.sh old.sql new.sql id                        # md5 of ordered ids, exit 1 on mismatch
for c in 1 14 56 112; do $S/pgb.sh q.sql $c 10; done   # tps, p50/p95/p99 from the pgbench log
PLAN_ONLY=1 $S/pgb.sh q.sql 112 10                     # EXPLAIN (COSTS OFF): parse + plan only
docker rm -f <x>-lab
```

1. Container: prod major and prod `work_mem` (`get_server_details`, `get_postgres_settings`; front was 14 and 4MB).
2. Schema: the Sequelize model plus prod indexes from `get_table`.
3. Seed with `setseed` and skew: workspaces `power(random(), 3)`, resource long tail `power(random(), 1.6)`, real payload size. `VACUUM ANALYZE` after.
4. Vary one factor at a time: list length, rows returned, table size, stale stats, dead tuples, index count.
5. Warm EXPLAIN only: a new connection per call inflated planning (0.9ms vs 0.16 to 0.4ms warm). Run 1 of warm-explain is cold; drop it.
6. Parity: old vs new SQL in every mode; all must say same.
7. pgbench: `-j min(c, 8)`. Every table says "tps = statements/s summed across clients".
8. Define each mode in one line before its table. Inbox example:
   - recent: cleared just before the resource's last 3 events (typical unread tail).
   - zero: never cleared. mid: cleared at the median event.
   - mixed: half recent, half cleared after a bump.
9. Throughput collapsed past ~2x host CPUs: report that knee.
10. State the lab vs prod gap. Inbox: prod per call 10 to 40x heavier (auto_explain 50 to 310ms vs 1 to 7ms; 3x table, cold reads, Cloud SQL CPUs); literal arrays instead of bind params.
11. Python: `uv run -q --with 'psycopg[binary]' x.py` (no psycopg2 on the host). Quote globs in zsh.
12. When done, run `docker rm -f <x>-lab` or offer to.

## 7. Fix rules

- Rewrite SQL; add indexes only when allowed. No new columns, denormalized state or write-path changes.
- Variable-length lists: bind arrays, `FROM unnest($1::text[], $2::bigint[]) AS s(...) CROSS JOIN LATERAL (...)`. Never N inlined UNION branches.
- No sentinels (no `COALESCE(x, 9223372036854775807)`). A NULL bound matches nothing: give each row kind its own `UNION ALL` branch.
- Reuse the predicates of the code you replace (shared where helper; change the source method if needed). Never restate filters by hand.
- SQL does the filtering: LIMIT counts survivors, no app-side refill loops.
- Prefer the shape where the bad plan cannot come back (only one usable index) over one a few ms faster.
- Never index a hot-updated column (e.g. `conversations.updatedAt`), nor add stats only to unlock such a plan.
- Check sorts against prod `work_mem`: inbox `DISTINCT ON` + `ORDER BY` spilled above ~7k rows at 4MB.
- Mutation check: break the change, watch tests fail, restore. A break that fails nothing marks an untested or redundant bound.

## 8. Reporting

- Each prod claim carries its link (pganalyze explain, DD trace id) and the plan lines proving it, in a code block.
- Mark every number measured, derived (with formula) or estimated. Drop numbers you cannot back.
- Define every mode, label and unit at first use.
- PR body numbers first: calls/s, % of runtime, cores, both DBs. Then the change, lab table, one before/after plan excerpt. Short.
- Merge onto the live PR body; never overwrite jd's edits.

## 9. Post-deploy check

1. Pin the rollout from `version` tags: first version serving traffic, time fully rolled out.
2. Old fingerprints gone in pganalyze; note the new query id. Old-shape pg spans gone; `Non-parsable SQL query` bucket down.
3. Same UTC hours on 2 or 3 prior days, at matched calls/min (endpoint and total front).
4. Compare p50/p95/p99, DB CPU avg/max, client-side pg span time (includes parse and plan), errors, sampled plan shape.
5. Executor-only totals can be inconclusive when the old shape spread over many fingerprints: say so.
6. Caveat off-peak windows (evening was about half of peak). Schedule the peak re-check (10:00 to 14:00 UTC) as a numbered list.

## 10. Pitfalls seen

- Executor time hid the inbox cost: 5% of executor time, half the active backends, planning not in the stats.
- Poke "Force Client Reload": each front-api process re-reads flags within 60s (`FLAGGED_COMMITS_REFRESH_MS`), so every open tab on the build reloads at once (herd of cold boots).
- `pg_advisory_xact_lock` with a big executor share is lock wait, not CPU.
- Sequelize drops `dialectOptions.appName` (pg reads only `application_name`): clients show as pooler `app - <ip>:<port>`, no attribution by app.
- Lab `work_mem` left at 16MB hides spills that prod (4MB) has.
- pganalyze and Datadog outputs overflow the context: save to a file, parse with python.
