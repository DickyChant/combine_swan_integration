#!/usr/bin/env bash

# Source this file to activate the pinned CMSSW + Combine runtime in a terminal.

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf 'This script must be sourced: source %q\n' "$0" >&2
  exit 2
fi

_combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=config/defaults.sh
source "${_combine_swan_root}/config/defaults.sh"

_combine_swan_area="${COMBINE_SWAN_AREA:-${_combine_swan_root}/${COMBINE_SWAN_CMSSW_VERSION}}"
_combine_swan_cmsset="/cvmfs/cms.cern.ch/cmsset_default.sh"

if [[ ! -r "${_combine_swan_cmsset}" ]]; then
  printf 'Combine SWAN: CMS CVMFS is unavailable at %s\n' "${_combine_swan_cmsset}" >&2
  return 1
fi

if [[ ! -d "${_combine_swan_area}/src" ]]; then
  printf 'Combine SWAN: missing CMSSW area %s\n' "${_combine_swan_area}" >&2
  printf 'Run %s/install.sh first.\n' "${_combine_swan_root}" >&2
  return 1
fi

# Drop the parent SWAN/LCG Python prefix before asking SCRAM for the CMSSW
# runtime. This script is sourced only when the caller intentionally switches
# from SWAN's Python environment to CMSSW's Python environment.
unset PYTHONHOME
unset PYTHONPATH

# shellcheck disable=SC1091
source "${_combine_swan_cmsset}"
export SCRAM_ARCH="${COMBINE_SWAN_SCRAM_ARCH}"

_combine_swan_runtime="$(
  cd "${_combine_swan_area}/src" &&
    scramv1 runtime -sh
)" || {
  printf 'Combine SWAN: failed to create the CMSSW runtime environment.\n' >&2
  return 1
}
eval "${_combine_swan_runtime}"

export COMBINE_SWAN_ROOT="${_combine_swan_root}"
export COMBINE_SWAN_AREA="${_combine_swan_area}"

unset _combine_swan_area
unset _combine_swan_cmsset
unset _combine_swan_root
unset _combine_swan_runtime
