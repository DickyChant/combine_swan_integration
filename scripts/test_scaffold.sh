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
  "${combine_swan_root}/scripts/render_kernel.py" \
  "${combine_swan_root}/scripts/smoke_test.py"

grep -Fq 'CMSSW_16_0_0' "${combine_swan_root}/config/defaults.sh"
grep -Fq 'v11.0.0' "${combine_swan_root}/config/defaults.sh"
grep -Fq 'el9_amd64_gcc13' "${combine_swan_root}/config/defaults.sh"
grep -Fxq '.sys.*' "${combine_swan_root}/.gitignore"
grep -Fxq 'AGENTS.md' "${combine_swan_root}/.gitignore"
grep -Fxq 'CLAUDE.md' "${combine_swan_root}/.gitignore"
grep -Fxq '.agents/' "${combine_swan_root}/.gitignore"
grep -Fxq '.codex/' "${combine_swan_root}/.gitignore"
grep -Fxq '.claude/' "${combine_swan_root}/.gitignore"
grep -Fxq '/site/' "${combine_swan_root}/.gitignore"
git -C "${combine_swan_root}" check-ignore --quiet --no-index \
  'notebooks/.sys.v#.Combine_SWAN_smoke_test.ipynb/lock'
git -C "${combine_swan_root}" check-ignore --quiet --no-index 'AGENTS.md'
git -C "${combine_swan_root}" check-ignore --quiet --no-index 'CLAUDE.md'
git -C "${combine_swan_root}" check-ignore --quiet --no-index '.agents/state.json'
git -C "${combine_swan_root}" check-ignore --quiet --no-index '.codex/config.toml'
git -C "${combine_swan_root}" check-ignore --quiet --no-index '.claude/settings.json'
git -C "${combine_swan_root}" check-ignore --quiet --no-index 'site/index.html'
grep -Fq 'unset PYTHONHOME' "${combine_swan_root}/install.sh"
grep -Fq 'unset PYTHONPATH' "${combine_swan_root}/install.sh"
grep -Fq 'unset PYTHONHOME' "${combine_swan_root}/activate.sh"
grep -Fq 'unset PYTHONPATH' "${combine_swan_root}/activate.sh"
grep -Fq 'CERNBOX_HOME' "${combine_swan_root}/scripts/install_kernel.sh"
grep -Fq 'JUPYTER_DATA_DIR="${kernel_data_dir}"' \
  "${combine_swan_root}/scripts/install_kernel.sh"
grep -Fq 'session_kernel_dir="${KERNEL_DIR}/combine-v11"' \
  "${combine_swan_root}/scripts/install_kernel.sh"
grep -Fq 'KERNEL_DIR' "${combine_swan_root}/swan_env.sh"
grep -Fq 'scripts/render_kernel.py' "${combine_swan_root}/swan_env.sh"

if grep -Fq 'source "${_combine_swan_root}/activate.sh"' \
  "${combine_swan_root}/swan_env.sh"; then
  printf 'swan_env.sh must not activate CMSSW in the notebook server.\n' >&2
  exit 1
fi

if grep -Fq 'export JUPYTER_DATA_DIR=' "${combine_swan_root}/swan_env.sh"; then
  printf 'swan_env.sh must preserve the LCG JUPYTER_DATA_DIR setting.\n' >&2
  exit 1
fi

if grep -Fq 'export JUPYTER_PATH=' "${combine_swan_root}/swan_env.sh"; then
  printf 'swan_env.sh must preserve SWAN\x27s session-local JUPYTER_PATH.\n' >&2
  exit 1
fi

combine_swan_stage="$(mktemp -d "${TMPDIR:-/tmp}/combine-swan-stage-test.XXXXXX")"
cleanup() {
  rm -rf "${combine_swan_stage}"
}
trap cleanup EXIT

(
  cd "${combine_swan_stage}"
  export KERNEL_DIR="${combine_swan_stage}/jupyter/kernels"
  export SWAN_ENV_FILE="${combine_swan_stage}/.bash_profile"
  export JUPYTER_PATH="${combine_swan_stage}/jupyter"
  export JUPYTER_DATA_DIR="${combine_swan_stage}/jupyter"
  # shellcheck disable=SC1090
  source "${combine_swan_root}/swan_env.sh"
  test "${PWD}" = "${combine_swan_stage}"
  test -z "${CMSSW_BASE:-}"
  test "${JUPYTER_PATH}" = "${combine_swan_stage}/jupyter"
  test "${JUPYTER_DATA_DIR}" = "${combine_swan_stage}/jupyter"
  python3 -m json.tool "${KERNEL_DIR}/combine-v11/kernel.json" >/dev/null
  grep -Fq "${combine_swan_root}/bin/combine-swan-kernel" \
    "${KERNEL_DIR}/combine-v11/kernel.json"
)

printf 'PASS: scaffold syntax, JSON, Python, pins, and SWAN isolation checks\n'
