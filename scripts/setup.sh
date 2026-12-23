#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

command -v valk >/dev/null || fail "valk is not installed, see https://valk-lang.dev/"
command -v curl >/dev/null || fail "curl is not installed"
command -v nc >/dev/null || fail "nc is not installed"
version="$(valk version)"
case "$version" in
  valk-0.12.*) echo "$version is ready" ;;
  *) fail "these pocs need valk 0.12 but found $version, run: vman use 0.12.0" ;;
esac
