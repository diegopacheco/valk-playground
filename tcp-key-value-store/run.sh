#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ../scripts/ports.env
mkdir -p build
valk build ./src -o build/app >&2
exec ./build/app "${1:-$TCP_KEY_VALUE_STORE}"
