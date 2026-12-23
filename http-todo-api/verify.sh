#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ../scripts/common.sh

PORT="$HTTP_TODO_API_TEST"
! is_listening "$PORT" || fail "port $PORT is used by another program"
build_poc "$(basename "$PWD")" >&2
./build/app "$PORT" >/dev/null &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT
wait_for_port "$PORT"

request() {
  curl -s --max-time 10 -w ' %{http_code}' -X "$1" "http://127.0.0.1:$PORT$2" ${3:+-d "$3"}
}

expect "health" '{"status":"ok"} 200' "$(request GET /health)"
expect "list starts empty" '[] 200' "$(request GET /todos)"
expect "create" '{"id":1,"title":"learn valk","done":false} 201' "$(request POST /todos '{"title":" learn valk "}')"
expect "complete" '{"id":1,"title":"learn valk","done":true} 200' "$(request PUT /todos/1/done)"
expect "show keeps the change" '{"id":1,"title":"learn valk","done":true} 200' "$(request GET /todos/1)"
expect "blank title" '{"error":"title is required"} 400' "$(request POST /todos '{"title":"  "}')"
expect "broken json" '{"error":"body is not valid json"} 400' "$(request POST /todos '{"title":')"
expect "unknown id" '{"error":"no todo with id 99"} 404' "$(request GET /todos/99)"
expect "unknown path" '{"error":"not found"} 404' "$(request GET /nope)"
expect "wrong method" '{"error":"method not allowed"} 405' "$(request PATCH /todos)"
expect "delete" ' 204' "$(request DELETE /todos/1)"
expect "deleted todo is gone" '{"error":"no todo with id 1"} 404' "$(request GET /todos/1)"

clients=""
for number in $(seq 1 40); do
  request POST /todos "{\"title\":\"task $number\"}" >/dev/null &
  clients="$clients $!"
done
for client in $clients; do wait "$client"; done
expect "40 parallel creates get 40 different ids" "40" \
  "$(request GET /todos | grep -o '"id":[0-9]*' | sort -u | wc -l | tr -d ' ')"
