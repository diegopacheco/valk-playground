#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUN_DIR="$ROOT/.run"
SERVERS="08-http-todo-api:HTTP_TODO_API:http 09-tcp-key-value-store:TCP_KEY_VALUE_STORE:tcp"
source "$ROOT/scripts/ports.env"

fail() {
  echo "FAIL: $1" >&2
  exit 1
}

all_pocs() {
  local run
  for run in "$ROOT"/[0-9][0-9]-*/run.sh; do
    basename "$(dirname "$run")"
  done
}

build_poc() {
  cd "$ROOT/$1"
  mkdir -p build
  valk build ./src -o build/app
}

unit_test_poc() {
  cd "$ROOT/$1"
  valk check ./src --deny-warnings
  valk fmt ./src ./tests --check
  local output
  output="$(valk test ./src ./tests)" || { echo "$output"; fail "$1 unit tests"; }
  echo "$output"
  echo "$output" | grep -qE '^Tests: [1-9]' || fail "$1 ran no unit tests"
}

verify_poc() {
  cd "$ROOT/$1"
  if [ -f verify.sh ]; then
    ./verify.sh
    return
  fi
  local output
  output="$(./run.sh)" || fail "$1 run.sh exited with an error"
  diff expected.txt <(echo "$output") || fail "$1 output does not match expected.txt"
  echo "PASS: $1 output matches expected.txt"
}

test_poc() {
  unit_test_poc "$1"
  verify_poc "$1"
}

is_listening() {
  nc -z 127.0.0.1 "$1" >/dev/null 2>&1
}

wait_for_port() {
  local tries=0
  until is_listening "$1"; do
    tries=$((tries + 1))
    [ "$tries" -lt 60 ] || fail "nothing is listening on port $1"
    sleep 0.5
  done
}

expect() {
  [ "$2" = "$3" ] || fail "$1: expected [$2] but got [$3]"
  echo "PASS: $1"
}
