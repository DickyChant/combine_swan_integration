#!/usr/bin/env bash
set -euo pipefail

combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
# shellcheck source=../activate.sh
source "${combine_swan_root}/activate.sh"

kernel_template="${combine_swan_root}/jupyter/kernel.json.in"
kernel_launcher="${combine_swan_root}/bin/combine-swan-kernel"
kernel_stage="$(mktemp -d "${TMPDIR:-/tmp}/combine-swan-kernel.XXXXXX")"

if [[ -n "${COMBINE_SWAN_JUPYTER_DATA_DIR:-}" ]]; then
  kernel_data_dir="${COMBINE_SWAN_JUPYTER_DATA_DIR}"
else
  kernel_user_home="${CERNBOX_HOME:-${HOME:-}}"
  if [[ -z "${kernel_user_home}" ]]; then
    printf 'CERNBOX_HOME or HOME is required to install the Jupyter kernel.\n' >&2
    exit 1
  fi
  kernel_data_dir="${kernel_user_home}/.local/share/jupyter"
fi

cleanup() {
  rm -rf "${kernel_stage}"
}
trap cleanup EXIT

python3 "${combine_swan_root}/scripts/render_kernel.py" \
  "${kernel_template}" \
  "${kernel_stage}/kernel.json" \
  "${kernel_launcher}"

mkdir -p "${kernel_data_dir}"
JUPYTER_DATA_DIR="${kernel_data_dir}" jupyter kernelspec install \
  --user \
  --replace \
  --name combine-v11 \
  "${kernel_stage}"

printf 'Installed kernel: combine-v11\n'
printf 'Kernel directory: %s/kernels/combine-v11\n' "${kernel_data_dir}"

if [[ -n "${KERNEL_DIR:-}" && -n "${SWAN_ENV_FILE:-}" ]]; then
  session_kernel_dir="${KERNEL_DIR}/combine-v11"
  mkdir -p "${session_kernel_dir}"
  cp "${kernel_stage}/kernel.json" "${session_kernel_dir}/kernel.json"
  printf 'SWAN session kernel: %s/kernel.json\n' "${session_kernel_dir}"
fi

printf 'Launcher: %s\n' "${kernel_launcher}"
