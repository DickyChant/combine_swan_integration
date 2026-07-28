#!/usr/bin/env bash
set -euo pipefail

combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

bash -n \
  "${combine_swan_root}/activate.sh" \
  "${combine_swan_root}/install.sh" \
  "${combine_swan_root}/swan_env.sh" \
  "${combine_swan_root}"/bin/* \
  "${combine_swan_root}"/scripts/*.sh

python3 -m json.tool "${combine_swan_root}/jupyter/kernel.json.in" >/dev/null
python3 -m json.tool \
  "${combine_swan_root}/notebooks/Combine_SWAN_smoke_test.ipynb" >/dev/null
python3 -m py_compile \
  "${combine_swan_root}/scripts/kernel_bootstrap.py" \
  "${combine_swan_root}/scripts/smoke_test.py"

grep -Fq 'CMSSW_16_0_0' "${combine_swan_root}/config/defaults.sh"
grep -Fq 'v11.0.0' "${combine_swan_root}/config/defaults.sh"
grep -Fq 'el9_amd64_gcc13' "${combine_swan_root}/config/defaults.sh"
grep -Fq 'unset PYTHONHOME' "${combine_swan_root}/install.sh"
grep -Fq 'unset PYTHONPATH' "${combine_swan_root}/install.sh"
grep -Fq 'unset PYTHONHOME' "${combine_swan_root}/activate.sh"
grep -Fq 'unset PYTHONPATH' "${combine_swan_root}/activate.sh"

if grep -Fq 'source "${_combine_swan_root}/activate.sh"' \
  "${combine_swan_root}/swan_env.sh"; then
  printf 'swan_env.sh must not activate CMSSW in the notebook server.\n' >&2
  exit 1
fi

printf 'PASS: scaffold syntax, JSON, Python, pins, and SWAN isolation checks\n'
