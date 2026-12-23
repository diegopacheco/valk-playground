#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

"$ROOT/scripts/unit-test.sh"
"$ROOT/scripts/integration-test.sh"
echo "all tests passed"
