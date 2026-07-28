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
unset _combine_swan_root
