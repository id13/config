#!/bin/sh
# usage: lab-up.sh NAME PG_MAJOR [WORK_MEM=4MB]
# Match PG_MAJOR and WORK_MEM to prod (pganalyze get_server_details, get_postgres_settings).
set -eu
name=$1; major=$2; wm=${3:-4MB}; port=${LAB_PORT:-55432}
docker run -d --name "$name" -e POSTGRES_PASSWORD="${LAB_PASSWORD:-lab}" -e POSTGRES_DB="${LAB_DB:-lab}" \
  -p "127.0.0.1:$port:5432" --shm-size=1g "postgres:$major" \
  -c shared_buffers=1GB -c max_connections=300 -c work_mem="$wm" -c max_wal_size=8GB \
  -c synchronous_commit=off -c fsync=off >/dev/null
i=0
while [ $i -lt 60 ]; do
  "$(dirname "$0")/psqlw" -Atc "select version()" 2>/dev/null && exit 0
  i=$((i + 1)); sleep 1
done
echo "lab $name not ready on :$port" >&2; exit 1
