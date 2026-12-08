#!/bin/sh
# usage: parity.sh OLD.sql NEW.sql [KEY=id]
# md5 of the ordered KEY values of each query's rows. Exit 1 when they differ. Run it in every mode.
set -eu
key=${3:-id}; d=$(dirname "$0")
sig() {
  sql=$(sed -e 's/;[[:space:]]*$//' "$1")
  printf 'SELECT md5(string_agg(%s::text, %s ORDER BY %s)) || %s || count(*) FROM (%s) parity_q;\n' \
    "$key" "','" "$key" "' rows='" "$sql" | "$d/psqlw" -At
}
a=$(sig "$1"); b=$(sig "$2")
echo "old $a"; echo "new $b"
[ "$a" = "$b" ] && echo "parity: same" || { echo "parity: DIFFERENT"; exit 1; }
