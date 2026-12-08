#!/bin/sh
# usage: warm-explain.sh QUERY.sql [REPS=8]
# Runs EXPLAIN (ANALYZE, BUFFERS, SUMMARY) REPS times in ONE session (warm catalog cache).
# Prints planning/execution per run, then the last plan. QUERY.sql holds one statement.
set -eu
q=$1; n=${2:-8}
sql=$(sed -e 's/;[[:space:]]*$//' "$q")
i=0
while [ $i -lt "$n" ]; do
  printf 'EXPLAIN (ANALYZE, BUFFERS, SUMMARY) %s;\n' "$sql"
  i=$((i + 1))
done | "$(dirname "$0")/psqlw" -At | awk '
  { buf = buf $0 "\n" }
  /^Planning Time/ { p = $3 }
  /^Execution Time/ { r++; printf "run %d  plan %s ms  exec %s ms\n", r, p, $3; last = buf; buf = "" }
  END { printf "\nlast plan:\n%s", last }'
