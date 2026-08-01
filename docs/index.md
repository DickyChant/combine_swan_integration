---
hide:
  - toc
---

<div class="combine-hero" markdown>

# Combine v11, ready for CERN SWAN

A pinned, isolated notebook environment for running CMS Combine without replacing SWAN's own Python stack.

[Start on SWAN](getting-started.md){ .md-button .md-button--primary }
[See the verified notebook](https://github.com/DickyChant/combine_swan_integration/blob/main/notebooks/Combine_SWAN_smoke_test.ipynb){ .md-button }

</div>

<div class="release-grid">
  <div class="release-card"><strong>Combine</strong><span>v11.0.0</span></div>
  <div class="release-card"><strong>CMSSW</strong><span>CMSSW_16_0_0</span></div>
  <div class="release-card"><strong>Architecture</strong><span>el9_amd64_gcc13</span></div>
  <div class="release-card"><strong>Kernel</strong><span>combine-v11</span></div>
</div>

## The short path

Download the project from Git in SWAN:

```text
https://github.com/DickyChant/combine_swan_integration.git
```

Then open a terminal in the checkout and run:

```bash
./install.sh
```

The installer creates the complete CMSSW area at:

```text
<repository checkout>/CMSSW_16_0_0
```

Refresh JupyterLab, open the supplied notebook, and select:

```text
Python 3 (CMSSW_16_0_0 + Combine v11.0.0)
```

For later sessions, configure the repository's `swan_env.sh` as the SWAN **Environment script**. The [setup guide](getting-started.md) walks through this once, including the kernel-picker restart behavior.

## What is isolated

The parent SWAN notebook server keeps its selected LCG Python and libraries. Only the dedicated Combine kernel activates CMSSW. This boundary prevents the two Python stacks from contaminating each other while keeping both available in the same SWAN project.

```mermaid
flowchart LR
    A[SWAN server<br/>LCG Python] --> B[combine-v11<br/>kernel launcher]
    B --> C[CMSSW_16_0_0<br/>PyROOT + ipykernel]
    C --> D[Combine v11.0.0]
```

## Verified on SWAN

<div class="validation-strip" markdown>

**Reference execution: 1 August 2026.** The committed notebook imports PyROOT and `HiggsAnalysis.CombinedLimit`, checks the exact Combine tag, exercises the main command-line tools, and completes a blind `AsymptoticLimits` run that produces a non-empty ROOT file.

</div>

That is an installation and runtime validation. It does not independently validate a user's physics model, datacard, nuisance model, or statistical interpretation. See [Validation](validation.md) for the exact boundary.

## Choose your next step

- [Install and register the kernel](getting-started.md)
- [Use Combine in notebooks and terminals](using-combine.md)
- [Understand the two-process architecture](architecture.md)
- [Diagnose Python or kernel discovery failures](troubleshooting.md)
- [Audit the pinned release contract](reproducibility.md)
