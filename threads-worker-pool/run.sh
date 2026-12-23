#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p build
valk build ./src -o build/app >&2
exec ./build/app "$@"
