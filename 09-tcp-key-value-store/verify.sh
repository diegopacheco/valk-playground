#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ../scripts/common.sh

PORT="$TCP_KEY_VALUE_STORE_TEST"
! is_listening "$PORT" || fail "port $PORT is used by another program"
build_poc "$(basename "$PWD")" >&2
./build/app "$PORT" >/dev/null &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT
wait_for_port "$PORT"

send() {
  printf '%b' "$1" | nc -w 5 127.0.0.1 "$PORT" | paste -sd '|' -
}

expect "several commands on one connection" "PONG|OK|porto alegre|1" "$(send 'PING\nSET city porto alegre\nGET city\nCOUNT\n')"
expect "data is shared by later connections" "porto alegre" "$(send 'GET city\n')"
expect "unknown command" "ERR unknown command" "$(send 'FLY\n')"
expect "delete" "1|0|NIL" "$(send 'DEL city\nDEL city\nGET city\n')"

exec 3<>"/dev/tcp/127.0.0.1/$PORT"
expect "an idle client does not block the others" "PONG" "$(send 'PING\n')"
exec 3>&-

clients=""
for number in $(seq 1 40); do
  send "SET key$number $number\n" >/dev/null &
  clients="$clients $!"
done
for client in $clients; do wait "$client"; done
expect "40 parallel clients store 40 keys" "40" "$(send 'COUNT\n')"
