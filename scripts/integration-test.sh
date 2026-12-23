#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

total="$(all_pocs | wc -l | tr -d ' ')"
[ "$total" -gt 0 ] || fail "no pocs found"
current=0
for poc in $(all_pocs); do
  current=$((current + 1))
  echo "[$current/$total] integration test $poc"
  (verify_poc "$poc")
done
echo "$current/$total pocs: integration test done"
