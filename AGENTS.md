# Repository guide

This repository provides a CERN SWAN integration for the CMS Combine tool.

## Invariants

- Keep the recommended release pins in `config/defaults.sh`.
- Keep the generated CMSSW area inside this repository and ignored by Git.
- Do not add generated CMSSW files, ROOT output, notebook checkpoints, or EOS
  `.sys.*` version/lock artifacts.
- `swan_env.sh` must not load the full CMSSW runtime into the SWAN notebook
  server. The dedicated kernel loads CMSSW only in the kernel process.
- The kernel bootstrap must preload CMSSW PyROOT before IPython starts; do not
  reintroduce the JupyROOT capture hook without an executable notebook test.
- Clear inherited `PYTHONHOME` and `PYTHONPATH` before invoking CMS/SCRAM
  tooling; SWAN's LCG Python prefix is not compatible with CMSSW's Python.
- Keep the persistent CERNBox kernelspec, but also stage a copy in SWAN's
  session-local `KERNEL_DIR` from `swan_env.sh`; do not replace the parent
  server's `JUPYTER_PATH` or `JUPYTER_DATA_DIR`.
- Shell scripts must be idempotent, fail with a useful message, and preserve the
  caller's working directory when sourced.

## Validation

Run:

```bash
bash -n activate.sh install.sh swan_env.sh bin/* scripts/*.sh
./scripts/test_scaffold.sh
./scripts/check_setup.sh
```

The final command requires a completed local installation.
