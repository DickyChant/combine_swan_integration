#!/usr/bin/env bash

# Optional SWAN session environment script.
#
# This intentionally does not source activate.sh. Loading CMSSW into the parent
# Jupyter server can replace SWAN's own Python and shared libraries. The
# dedicated "Python 3 (CMSSW_16_0_0 + Combine v11.0.0)" kernel activates CMSSW
# only inside its kernel process.

_combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
export COMBINE_SWAN_ROOT="${_combine_swan_root}"
export PATH="${_combine_swan_root}/bin:${PATH}"

# SWAN builds the notebook server's kernelspec registry in a session-local
# directory under /home/$USER and exports that location as KERNEL_DIR before
# running the user environment script. Stage a fresh copy there; a persistent
# CERNBox kernelspec alone is visible to terminal clients but not to the server.
if [[ -n "${KERNEL_DIR:-}" && -n "${SWAN_ENV_FILE:-}" ]]; then
  _combine_swan_session_kernel="${KERNEL_DIR}/combine-v11/kernel.json"
  if ! python3 "${_combine_swan_root}/scripts/render_kernel.py" \
    "${_combine_swan_root}/jupyter/kernel.json.in" \
    "${_combine_swan_session_kernel}" \
    "${_combine_swan_root}/bin/combine-swan-kernel"; then
    printf 'Failed to stage the Combine kernel in %s\n' "${KERNEL_DIR}" >&2
    unset _combine_swan_root _combine_swan_session_kernel
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
      return 1
    fi
    exit 1
  fi
fi

unset _combine_swan_root _combine_swan_session_kernel
