#!/bin/sh
# usage: pgb.sh SCRIPT.sql CLIENTS [SECONDS=10]    PLAN_ONLY=1 wraps the statement in EXPLAIN (COSTS OFF)
# tps = statements/s summed across clients (one autocommit statement per pgbench transaction).
set -eu
s=$1; c=$2; t=${3:-10}; j=$c; [ "$j" -gt 8 ] && j=8
PGBENCH=${PGBENCH:-$(command -v pgbench || echo /opt/homebrew/opt/libpq/bin/pgbench)}
d=$(mktemp -d "${TMPDIR:-/tmp}/pgb.XXXX")
if [ "${PLAN_ONLY:-0}" = 1 ]; then
  printf 'EXPLAIN (COSTS OFF) %s;\n' "$(sed -e 's/;[[:space:]]*$//' "$s")" > "$d/script.sql"
else
  cp "$s" "$d/script.sql"
fi
PGPASSWORD=${LAB_PASSWORD:-lab} "$PGBENCH" -h 127.0.0.1 -p "${LAB_PORT:-55432}" -U postgres -n \
  -f "$d/script.sql" -c "$c" -j "$j" -T "$t" --log --log-prefix="$d/l" "${LAB_DB:-lab}" > "$d/out" 2>&1 \
  || { cat "$d/out" >&2; rm -rf "$d"; exit 1; }
python3 -I - "$d" "$s" "$c" "${PLAN_ONLY:-0}" <<'PY'
import glob, re, sys
d, s, c, plan_only = sys.argv[1:]
lat = sorted(int(p[2]) / 1000 for f in glob.glob(d + "/l*") for p in (l.split() for l in open(f)) if len(p) >= 3)
m = re.search(r"tps = ([\d.]+)", open(d + "/out").read())
pc = lambda q: round(lat[min(len(lat) - 1, int(q * len(lat)))], 1) if lat else None
mode = "plan-only" if plan_only == "1" else "full"
print(f"{s} {mode} clients={c} tps={m.group(1) if m else '?'} p50={pc(.5)}ms p95={pc(.95)}ms p99={pc(.99)}ms n={len(lat)}")
PY
rm -rf "$d"
