#!/usr/bin/env bash

# Optional SWAN session environment script.
#
# This intentionally does not source activate.sh. Loading CMSSW into the parent
# Jupyter server can replace SWAN's own Python and shared libraries. The
# dedicated "Python 3 (CMSSW_16_0_0 + Combine v11.0.0)" kernel activates CMSSW
# only inside its kernel process.

_combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

if [[ -n "${COMBINE_SWAN_JUPYTER_DATA_DIR:-}" ]]; then
  _combine_swan_jupyter_data_dir="${COMBINE_SWAN_JUPYTER_DATA_DIR}"
else
  _combine_swan_user_home="${CERNBOX_HOME:-${HOME:-}}"
  if [[ -z "${_combine_swan_user_home}" ]]; then
    printf 'CERNBOX_HOME or HOME is required for the Combine kernel path.\n' >&2
    unset _combine_swan_root _combine_swan_user_home
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
      return 1
    fi
    exit 1
  fi
  _combine_swan_jupyter_data_dir="${_combine_swan_user_home}/.local/share/jupyter"
fi

export COMBINE_SWAN_ROOT="${_combine_swan_root}"
export PATH="${_combine_swan_root}/bin:${PATH}"

# SWAN's LCG stack may intentionally set JUPYTER_DATA_DIR to a read-only CVMFS
# view. Keep that setting intact, and add the persistent CERNBox user directory
# to the server's discovery path instead.
case ":${JUPYTER_PATH:-}:" in
  *":${_combine_swan_jupyter_data_dir}:"*) ;;
  *)
    export JUPYTER_PATH="${_combine_swan_jupyter_data_dir}${JUPYTER_PATH:+:${JUPYTER_PATH}}"
    ;;
esac

unset _combine_swan_root _combine_swan_user_home _combine_swan_jupyter_data_dir
