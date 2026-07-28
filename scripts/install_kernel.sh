#!/usr/bin/env bash
set -euo pipefail

combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
# shellcheck source=../activate.sh
source "${combine_swan_root}/activate.sh"

kernel_template="${combine_swan_root}/jupyter/kernel.json.in"
kernel_launcher="${combine_swan_root}/bin/combine-swan-kernel"
kernel_stage="$(mktemp -d "${TMPDIR:-/tmp}/combine-swan-kernel.XXXXXX")"

cleanup() {
  rm -rf "${kernel_stage}"
}
trap cleanup EXIT

python3 - "${kernel_template}" "${kernel_stage}/kernel.json" "${kernel_launcher}" <<'PY'
import json
import pathlib
import sys

source = pathlib.Path(sys.argv[1])
destination = pathlib.Path(sys.argv[2])
launcher = sys.argv[3]

payload = json.loads(source.read_text(encoding="utf-8"))
payload["argv"][0] = launcher
destination.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
PY

jupyter kernelspec install \
  --user \
  --replace \
  --name combine-v11 \
  "${kernel_stage}"

printf 'Installed kernel: combine-v11\n'
printf 'Launcher: %s\n' "${kernel_launcher}"
