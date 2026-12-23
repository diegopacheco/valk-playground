#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

mkdir -p "$RUN_DIR/logs"
for entry in $SERVERS; do
  IFS=: read -r poc name scheme <<< "$entry"
  port="${!name}"
  pid_file="$RUN_DIR/$poc.pid"
  if is_listening "$port"; then
    [ -f "$pid_file" ] && kill -0 "$(cat "$pid_file")" 2>/dev/null || fail "port $port is used by another program"
  else
    (build_poc "$poc")
    "$ROOT/$poc/build/app" "$port" > "$RUN_DIR/logs/$poc.log" 2>&1 &
    echo $! > "$pid_file"
    wait_for_port "$port"
  fi
  echo "$poc $scheme://localhost:$port"
done
