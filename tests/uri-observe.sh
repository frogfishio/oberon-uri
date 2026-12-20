#!/bin/sh
set -u
exe=$1 log=$2
"$exe" >"$log" 2>&1
status=$?
cat "$log"
[ "$status" -eq 0 ] || exit "$status"
awk 'BEGIN { ok=0; bad=0 } { for (i=1;i<=NF;i++) if ($i ~ /^live_records=/) { if ($i == "live_records=0") ok=1; else bad=1 } } END { exit !(ok && !bad) }' "$log"
