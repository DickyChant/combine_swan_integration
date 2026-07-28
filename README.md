# Combine v11 in CERN SWAN

This repository installs the CMS Combine **v11.0.0** recommended release inside
**CMSSW_16_0_0** and exposes it as a dedicated Python kernel in CERN SWAN. The
real CMSSW area lives inside the repository folder as `CMSSW_16_0_0/` and is
ignored by Git.

The setup follows the
[Combine v11 recommended CMSSW recipe](https://cms-analysis.github.io/HiggsAnalysis-CombinedLimit/v11.0.0/#combine-v11-recommended-version)
and uses `el9_amd64_gcc13`.

## One-time setup in SWAN

1. Start a SWAN session with an **AlmaLinux 9** platform and an LCG 105-or-newer
   stack. Four cores and at least 8 GB of memory are a practical starting point.
2. Use **Download Project from git** with:

   ```text
   https://github.com/DickyChant/combine_swan_integration.git
   ```

3. Open a SWAN terminal, enter the downloaded project, and run:

   ```bash
   ./install.sh
   ```

   This creates `CMSSW_16_0_0`, checks out the exact Combine `v11.0.0` tag,
   performs a clean `scram` build, installs the user kernelspec, and runs a
   real counting-datacard limit.

   The first clean build can take several minutes. Keep the SWAN terminal open
   until the final `Installation complete` message appears.

4. End the current SWAN session. In the SWAN session configuration, set the
   **Environment script** to this checkout's persistent path:

   ```text
   $CERNBOX_HOME/combine_swan_integration/swan_env.sh
   ```

   Then start a new session. This adds the CERNBox kernelspec directory to the
   Jupyter server's discovery path without loading CMSSW into the server.

5. Open `notebooks/Combine_SWAN_smoke_test.ipynb` and select:

   ```text
   Python 3 (CMSSW_16_0_0 + Combine v11.0.0)
   ```

If the kernel does not appear, confirm that the restarted session uses
`swan_env.sh` as its Environment script. Rerun `./scripts/install_kernel.sh`
whenever the repository is moved to another path, because the kernelspec
records the kernel launcher's absolute path.

## Optional SWAN environment script

In the SWAN session configuration form, the optional **Environment script**
field can point to this repository's `swan_env.sh` in CERNBox. It adds
`combine-run` and `combine-shell` to terminals without replacing the parent
Jupyter server's Python environment.

For example, if SWAN placed the project at the usual location:

```text
$CERNBOX_HOME/SWAN_projects/combine_swan_integration/swan_env.sh
```

The script also adds `$CERNBOX_HOME/.local/share/jupyter` to `JUPYTER_PATH` so
the SWAN server can discover the installed Combine kernel. It deliberately
preserves the LCG stack's `JUPYTER_DATA_DIR`. The dedicated kernel still
performs the CMSSW activation; this isolation is intentional.

## Terminal use

Activate the environment directly:

```bash
source activate.sh
combine --help
text2workspace.py --help
combineTool.py --help
```

Or keep the current shell untouched:

```bash
./bin/combine-run combine --help
./bin/combine-shell
```

## Rebuild and validation

```bash
./install.sh --rebuild
./scripts/test_scaffold.sh
./scripts/check_setup.sh
```

`check_setup.sh` verifies all of the following:

- the CMSSW release and SCRAM architecture;
- the exact Combine Git tag;
- PyROOT and the `HiggsAnalysis.CombinedLimit` Python package;
- `combine`, `text2workspace.py`, and `combineTool.py`;
- an end-to-end blind asymptotic limit from a temporary counting datacard.

The installer is idempotent. It reuses a valid existing build unless
`--rebuild` is requested, and it refuses to silently reuse the wrong Combine
tag.

For an offline/local source checkout, override the clone source:

```bash
COMBINE_SWAN_SOURCE=/absolute/path/to/HiggsAnalysis-CombinedLimit ./install.sh
```

## Troubleshooting

If an older checkout fails during `Creating CMSSW_16_0_0` with:

```text
Fatal Python error: init_fs_encoding
ModuleNotFoundError: No module named 'encodings'
```

update the project and rerun the installer:

```bash
git pull --ff-only
./install.sh
```

SWAN exports `PYTHONHOME` and sometimes `PYTHONPATH` for the selected LCG
Python stack. The installer and CMSSW activation explicitly clear those values
before invoking CMS/SCRAM tools, preventing an LCG Python prefix from being
applied to CMSSW's Python interpreter.

If kernel installation fails with a read-only path under `/cvmfs`, update and
rerun only the idempotent kernel-registration step:

```bash
git pull --ff-only
./scripts/install_kernel.sh
```

The installer writes the kernelspec to
`$CERNBOX_HOME/.local/share/jupyter/kernels/combine-v11`. A running SWAN server
cannot inherit a new discovery path from a terminal, so end the current session
and start a new one with `swan_env.sh` configured as its Environment script.

## JMEDAS relationship

The inspected JMEDAS notebooks are Coffea/NanoAOD exercises using a normal
Python kernel; their legacy CMSSW package is no longer used by those notebooks.
They should keep using the SWAN/default Python environment. Use this repository's
dedicated kernel for Combine work, avoiding Python and shared-library conflicts
between the Coffea/LCG and CMSSW stacks. See
[`docs/source-audit.md`](docs/source-audit.md) for the detailed review.

## Project layout

```text
activate.sh                  terminal CMSSW activation
bin/combine-run              run one command in CMSSW
bin/combine-shell            open an interactive CMSSW shell
bin/combine-swan-kernel      dedicated Jupyter kernel launcher
config/defaults.sh           pinned release configuration
install.sh                   one-time, idempotent installer
jupyter/kernel.json.in       kernelspec template
notebooks/                   SWAN validation notebook
scripts/check_setup.sh       installed-runtime validation
scripts/install_kernel.sh    persistent user kernelspec installation
scripts/kernel_bootstrap.py  PyROOT-safe ipykernel startup
scripts/smoke_test.py        end-to-end Combine test
swan_env.sh                  safe optional SWAN session hook
CMSSW_16_0_0/               generated installation, ignored by Git
```
