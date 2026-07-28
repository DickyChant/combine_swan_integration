#!/usr/bin/env python3
"""End-to-end smoke test for the CMSSW + Combine notebook runtime."""

from __future__ import annotations

import os
from pathlib import Path
import subprocess
import tempfile


EXPECTED_CMSSW = "CMSSW_16_0_0"
EXPECTED_COMBINE = "v11.0.0"
EXPECTED_ARCH = "el9_amd64_gcc13"


def run(
    command: list[str],
    cwd: Path | None = None,
    preview_lines: int | None = None,
) -> subprocess.CompletedProcess[str]:
    result = subprocess.run(
        command,
        cwd=cwd,
        check=False,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    )
    print(f"$ {' '.join(command)}")
    output_lines = result.stdout.rstrip().splitlines()
    if preview_lines is None or len(output_lines) <= preview_lines:
        print(result.stdout.rstrip())
    else:
        print("\n".join(output_lines[:preview_lines]))
        print(f"... ({len(output_lines) - preview_lines} more lines)")
    if result.returncode:
        raise RuntimeError(
            f"command failed with exit code {result.returncode}: {' '.join(command)}"
        )
    return result


def check_environment() -> Path:
    cmssw_version = os.environ.get("CMSSW_VERSION")
    scram_arch = os.environ.get("SCRAM_ARCH")
    cmssw_base_text = os.environ.get("CMSSW_BASE")

    if cmssw_version != EXPECTED_CMSSW:
        raise RuntimeError(f"expected {EXPECTED_CMSSW}, found {cmssw_version!r}")
    if scram_arch != EXPECTED_ARCH:
        raise RuntimeError(f"expected {EXPECTED_ARCH}, found {scram_arch!r}")
    if not cmssw_base_text:
        raise RuntimeError("CMSSW_BASE is not set")

    cmssw_base = Path(cmssw_base_text).resolve()
    combine_source = cmssw_base / "src/HiggsAnalysis/CombinedLimit"
    if not combine_source.is_dir():
        raise RuntimeError(f"Combine source is missing: {combine_source}")

    exact_tag = run(
        ["git", "-C", str(combine_source), "describe", "--tags", "--exact-match"]
    ).stdout.strip()
    if exact_tag != EXPECTED_COMBINE:
        raise RuntimeError(f"expected {EXPECTED_COMBINE}, found {exact_tag!r}")

    import ROOT  # type: ignore
    import HiggsAnalysis.CombinedLimit.PhysicsModel  # noqa: F401

    print(f"PyROOT: {ROOT.gROOT.GetVersion()}")
    return cmssw_base


def check_combine() -> None:
    help_result = run(["combine", "--help"], preview_lines=12)
    if "Usage: combine" not in help_result.stdout:
        raise RuntimeError("combine help output is missing its usage line")

    run(["text2workspace.py", "--help"], preview_lines=12)
    run(["combineTool.py", "--help"], preview_lines=12)

    datacard = """\
imax 1
jmax 1
kmax *
------------
bin bin1
observation 10
------------
bin      bin1       bin1
process  signal     background
process  0          1
rate     5          10
------------
lumi lnN 1.05 1.05
"""

    with tempfile.TemporaryDirectory(prefix="combine-swan-smoke-") as tmp:
        workdir = Path(tmp)
        card = workdir / "counting.txt"
        card.write_text(datacard, encoding="utf-8")
        combine_result = run(
            [
                "combine",
                "-M",
                "AsymptoticLimits",
                str(card),
                "--run",
                "blind",
                "-m",
                "125",
                "-n",
                ".SwanSmoke",
            ],
            cwd=workdir,
        )
        if EXPECTED_COMBINE not in combine_result.stdout:
            raise RuntimeError(f"combine run banner does not contain {EXPECTED_COMBINE}")
        output = workdir / "higgsCombine.SwanSmoke.AsymptoticLimits.mH125.root"
        if not output.is_file() or output.stat().st_size == 0:
            raise RuntimeError(f"Combine output was not created: {output}")
        print(f"Output: {output.name} ({output.stat().st_size} bytes)")


def main() -> None:
    cmssw_base = check_environment()
    check_combine()
    print(
        "PASS: "
        f"{EXPECTED_COMBINE} runs in {EXPECTED_CMSSW} "
        f"({EXPECTED_ARCH}) at {cmssw_base}"
    )


if __name__ == "__main__":
    main()
