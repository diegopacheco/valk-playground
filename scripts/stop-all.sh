#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

for entry in $SERVERS; do
  IFS=: read -r poc name scheme <<< "$entry"
  pid_file="$RUN_DIR/$poc.pid"
  if [ ! -f "$pid_file" ]; then
    echo "$poc is not running"
    continue
  fi
  pid="$(cat "$pid_file")"
  kill "$pid" 2>/dev/null || true
  tries=0
  while kill -0 "$pid" 2>/dev/null; do
    tries=$((tries + 1))
    [ "$tries" -lt 60 ] || fail "$poc did not stop"
    sleep 0.5
  done
  rm -f "$pid_file"
  echo "$poc stopped"
done
