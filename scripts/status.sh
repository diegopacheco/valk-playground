#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

for entry in $SERVERS; do
  IFS=: read -r poc name scheme <<< "$entry"
  port="${!name}"
  pid_file="$RUN_DIR/$poc.pid"
  pid="-"
  [ ! -f "$pid_file" ] || pid="$(cat "$pid_file")"
  state="DOWN"
  ! is_listening "$port" || state="UP"
  echo "$poc port $port $state pid $pid"
done
