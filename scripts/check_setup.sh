#!/usr/bin/env bash
set -euo pipefail

combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
# shellcheck source=../activate.sh
source "${combine_swan_root}/activate.sh"

exec python3 "${combine_swan_root}/scripts/smoke_test.py"
