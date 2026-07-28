#!/usr/bin/env bash
set -euo pipefail

combine_swan_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=config/defaults.sh
source "${combine_swan_root}/config/defaults.sh"

combine_swan_rebuild=0
combine_swan_install_kernel=1
combine_swan_run_smoke=1

combine_swan_usage() {
  cat <<'USAGE'
Usage: ./install.sh [OPTIONS]

Install the pinned CMSSW and Combine release inside this repository.

Options:
  --rebuild       Force a clean rebuild when Combine is already compiled.
  --skip-kernel   Do not install the user Jupyter kernel.
  --skip-smoke    Do not run the end-to-end Combine smoke test.
  -h, --help      Show this help.

Environment overrides:
  COMBINE_SWAN_SOURCE       Combine Git URL or local repository path.
  COMBINE_SWAN_BUILD_JOBS   Number of parallel scram build jobs.
  COMBINE_SWAN_AREA         CMSSW installation path.
  COMBINE_SWAN_JUPYTER_DATA_DIR
                            Persistent writable Jupyter data directory.
USAGE
}

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --rebuild)
      combine_swan_rebuild=1
      ;;
    --skip-kernel)
      combine_swan_install_kernel=0
      ;;
    --skip-smoke)
      combine_swan_run_smoke=0
      ;;
    -h|--help)
      combine_swan_usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      combine_swan_usage >&2
      exit 2
      ;;
  esac
  shift
done

combine_swan_cmsset="/cvmfs/cms.cern.ch/cmsset_default.sh"
combine_swan_area="${COMBINE_SWAN_AREA:-${combine_swan_root}/${COMBINE_SWAN_CMSSW_VERSION}}"
combine_swan_source_dir="${combine_swan_area}/src/HiggsAnalysis/CombinedLimit"

if [[ ! -r "${combine_swan_cmsset}" ]]; then
  printf 'CMS CVMFS is unavailable at %s\n' "${combine_swan_cmsset}" >&2
  exit 1
fi

# SWAN's selected LCG stack exports PYTHONHOME/PYTHONPATH for its own Python.
# SCRAM may invoke /usr/bin/python3 while creating a CMSSW project; inheriting
# an LCG Python prefix from a different version makes that interpreter fail
# before it can import even the standard-library encodings module.
unset PYTHONHOME
unset PYTHONPATH

# shellcheck disable=SC1091
source "${combine_swan_cmsset}"
export SCRAM_ARCH="${COMBINE_SWAN_SCRAM_ARCH}"

if [[ ! -d "${combine_swan_area}/src" ]]; then
  printf 'Creating %s with %s\n' \
    "${COMBINE_SWAN_CMSSW_VERSION}" \
    "${COMBINE_SWAN_SCRAM_ARCH}"
  (
    cd "$(dirname "${combine_swan_area}")"
    scramv1 project CMSSW "${COMBINE_SWAN_CMSSW_VERSION}"
  )
fi

if [[ ! -d "${combine_swan_source_dir}/.git" ]]; then
  if [[ -e "${combine_swan_source_dir}" ]]; then
    printf 'Refusing to replace non-Git path: %s\n' "${combine_swan_source_dir}" >&2
    exit 1
  fi
  mkdir -p "$(dirname "${combine_swan_source_dir}")"
  printf 'Cloning Combine %s from %s\n' \
    "${COMBINE_SWAN_TAG}" \
    "${COMBINE_SWAN_SOURCE}"
  git -c advice.detachedHead=false clone \
    --depth 1 \
    --branch "${COMBINE_SWAN_TAG}" \
    "${COMBINE_SWAN_SOURCE}" \
    "${combine_swan_source_dir}"
fi

combine_swan_actual_tag="$(
  git -C "${combine_swan_source_dir}" describe --tags --exact-match 2>/dev/null || true
)"
if [[ "${combine_swan_actual_tag}" != "${COMBINE_SWAN_TAG}" ]]; then
  printf 'Combine checkout must be exactly %s; found %s\n' \
    "${COMBINE_SWAN_TAG}" \
    "${combine_swan_actual_tag:-no exact tag}" >&2
  exit 1
fi

combine_swan_available_jobs="$(nproc)"
combine_swan_default_jobs=$((combine_swan_available_jobs > 2 ? combine_swan_available_jobs - 2 : 1))
combine_swan_build_jobs="${COMBINE_SWAN_BUILD_JOBS:-${combine_swan_default_jobs}}"
if ! [[ "${combine_swan_build_jobs}" =~ ^[1-9][0-9]*$ ]]; then
  printf 'COMBINE_SWAN_BUILD_JOBS must be a positive integer.\n' >&2
  exit 2
fi

combine_swan_binary="${combine_swan_area}/bin/${COMBINE_SWAN_SCRAM_ARCH}/combine"
if [[ ! -x "${combine_swan_binary}" || "${combine_swan_rebuild}" -eq 1 ]]; then
  printf 'Building Combine with %s job(s)\n' "${combine_swan_build_jobs}"
  (
    cd "${combine_swan_area}/src"
    eval "$(scramv1 runtime -sh)"
    cd "${combine_swan_source_dir}"
    scramv1 b clean
    scramv1 b -j "${combine_swan_build_jobs}"
  )
else
  printf 'Using existing Combine binary: %s\n' "${combine_swan_binary}"
fi

if [[ "${combine_swan_install_kernel}" -eq 1 ]]; then
  "${combine_swan_root}/scripts/install_kernel.sh"
fi

if [[ "${combine_swan_run_smoke}" -eq 1 ]]; then
  "${combine_swan_root}/scripts/check_setup.sh"
fi

printf '\nInstallation complete.\n'
printf 'Terminal: source %s/activate.sh\n' "${combine_swan_root}"
printf 'Notebook kernel: Python 3 (CMSSW_16_0_0 + Combine v11.0.0)\n'
