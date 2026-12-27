# Research: Achieving 10× Single-Core CPU Performance

> **New here?** Read [`FINDINGS_MAP.md`](FINDINGS_MAP.md) — everything found so
> far, graded strong/weak/pending, plus the unfinished-worker relaunch queue and
> the honest map of what's left.

> **Origin:** This research campaign started from [this post](https://x.com/AniC_dev/status/2136991992500687068)
> by [@AniC_dev](https://x.com/AniC_dev) on X.

An exhaustive, evidence-driven investigation into every technically plausible way to
achieve a 10× improvement in single-core CPU performance, relative to a defined
reference processor.

**Status: research in progress.** Every quantitative claim in this repository is
labelled with an evidence class:

| Label | Meaning |
|---|---|
| **[PROVEN]** | Demonstrated in shipping silicon or in published, replicated measurements. |
| **[ACADEMIC]** | Demonstrated in peer-reviewed research, not necessarily shipped. |
| **[SIMULATED]** | Observed in a cycle-accurate or analytical simulation, not silicon. |
| **[MODEL]** | Result of the analytical models in `modeling/` (reproducible scripts included). |
| **[THEORETICAL]** | Consistent with known physics/engineering limits but never demonstrated end-to-end. |
| **[SPECULATIVE]** | Plausible-looking idea with no direct experimental support; flagged for future research. |

Benchmark results are never invented: where external numbers are quoted they carry a
citation; where numbers come from this project's models they are reproducible from
`modeling/scripts/` with documented assumptions.

## Key questions this investigation answers

1. What is the reference baseline, and what exactly does "10×" mean? (`performance_baseline.md`)
2. Which bottlenecks dominate on which workloads? (`modeling/`, `figures/bottleneck_analysis/`)
3. What is the best validated gain available in each optimization domain?
   (`architecture/`, `optimization_techniques/`)
4. Which combinations compose without overlap or conflict? (`architecture/combination_analysis.md`)
5. What are three complete architectural proposals at different risk levels? (`architecture/proposals/`)
6. What should be built first? (`roadmap/`)
7. What is the most credible path to 10×? (`final_assessment.md`)

## Repository layout

    performance_baseline.md     Reference CPU, workloads, target definition
    research_objectives.md      Formal objectives and success criteria
    research_methodology.md     How the research was conducted; quality rules
    literature_review/          Papers, patents, existing architectures, industry research
    architecture/               Domain deep-dives + combination analysis + proposals
    optimization_techniques/    Hardware, compiler, software, algorithm, memory techniques
    modeling/                   Quantitative models (CPI, Amdahl, roofline, combo) + scripts
    experiments/                Benchmark harnesses, simulation plans, results
    figures/                    Generated technical figures (source scripts in modeling/scripts)
    implementation/             Prototype plans and starter implementations
    roadmap/                    Short-, medium-, long-term engineering roadmap
    references/                 Full bibliography and citation index
    final_assessment.md         Deliverable H: the most credible path to 10×

## Quick start

```bash
# Regenerate all figures and model outputs
python3 modeling/scripts/generate_figures.py
python3 modeling/scripts/cpi_model.py
python3 modeling/scripts/combination_model.py
```

Requirements: Python 3.9+, matplotlib.

## Start here

- **`optimization_techniques/technique_compendium.md`** — the master catalog: ~70
  techniques across every pipeline stage with mechanisms, validated gains, and
  evidence classes. The reference index for everything else.
- **`literature_review/prior_work_on_10x.md`** — who has attacked this question
  before (Hennessy–Patterson's slowdown analysis, CPU DB, TRIPS, CPR, Load Slice,
  Continuous Runahead, IMPICA…) and the gap this project occupies.
- **`literature_review/niche_techniques.md`** — deep dives on the lesser-known but
  real techniques: Load Slice Core, Checkpoint Processing, Continuous Runahead,
  IMPICA, Branch Runahead, MorphCore, Multiscalar, and the intelligent-prefetching
  frontier.

## Primary sources

- J. L. Hennessy, D. A. Patterson, *Computer Architecture: A Quantitative Approach*, 6th ed., Morgan Kaufmann, 2017.
- SPEC CPU 2017 benchmark suite, Standard Performance Evaluation Corporation, 2017. https://www.spec.org/cpu2017/
- See `references/bibliography.bib` and `references/citation_index.md` for ~120 cited sources with evidence notes.
