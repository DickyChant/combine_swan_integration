#!/usr/bin/env python3
"""Start ipykernel after loading CMSSW PyROOT outside IPython.

ROOT automatically loads JupyROOT when its first import happens inside an
IPython kernel. That additional capture/event layer is unnecessary for Combine
and can deadlock in headless notebook execution. Preloading ROOT here selects
the ordinary PyROOT path while retaining ROOT objects in the Python kernel.
"""

from __future__ import annotations

import ROOT  # type: ignore

ROOT.PyConfig.IgnoreCommandLineOptions = True
ROOT.gROOT.SetBatch(True)

from ipykernel.kernelapp import IPKernelApp


if __name__ == "__main__":
    IPKernelApp.launch_instance()
