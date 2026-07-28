#!/usr/bin/env bash

# Release pins from the Combine v11.0.0 recommended CMSSW installation.
COMBINE_SWAN_CMSSW_VERSION="${COMBINE_SWAN_CMSSW_VERSION:-CMSSW_16_0_0}"
COMBINE_SWAN_TAG="${COMBINE_SWAN_TAG:-v11.0.0}"
COMBINE_SWAN_SCRAM_ARCH="${COMBINE_SWAN_SCRAM_ARCH:-el9_amd64_gcc13}"
COMBINE_SWAN_SOURCE="${COMBINE_SWAN_SOURCE:-https://github.com/cms-analysis/HiggsAnalysis-CombinedLimit.git}"

export COMBINE_SWAN_CMSSW_VERSION
export COMBINE_SWAN_TAG
export COMBINE_SWAN_SCRAM_ARCH
export COMBINE_SWAN_SOURCE
