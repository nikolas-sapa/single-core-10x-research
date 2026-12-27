# Research Objectives

Derived directly from the mission brief (`single-core-10x-research-mission.md`).

## Objective

Discover, model, and assess every technically plausible way to achieve a 10× improvement
in **single-core CPU performance** over a defined reference processor, across:

- microarchitecture
- memory hierarchy
- semiconductor technology
- instruction set architecture
- compiler and software optimization
- algorithmic and mathematical improvement
- novel and experimental architectures

## Formal target

Let `perf(W, R)` = performance of workload `W` on reference CPU `R` (see
`performance_baseline.md`). The investigation evaluates three distinct targets, which
must never be conflated:

| Target | Definition | Difficulty intuition |
|---|---|---|
| **T1: workload-specific 10×** | 10× on a single favorable workload (e.g., sparse matvec, media decode) | Often achievable with domain techniques |
| **T2: suite-level 10×** | Geometric-mean 10× over a representative suite (SPEC CPU 2017 rate-like mix) | Very hard; requires composition of many gains |
| **T3: general-purpose 10×** | Geometric-mean 10× over arbitrary compiled legacy code | Hardest; bounded by memory latency and ILP limits |

The mission brief asks us to investigate all three and clearly distinguish them.

## Success criteria

1. Every optimization domain from brief §4 is investigated with per-technique entries
   covering the 10 required investigation points (brief §2).
2. A quantitative, reproducible performance model identifies what combination of
   changes reaches 2×, 3×, 5×, 10× (brief §6).
3. A prioritized opportunity matrix separates proven / academic / simulated /
   theoretical / speculative evidence classes (brief §5).
4. Three complete architectural proposals (conservative, aggressive, radical) with
   diagrams, models, requirements, and risks (brief §10).
5. A reproducible experimental plan per major claim (brief §7), with tools mapped to
   research questions.
6. Figures for every major finding, clearly labelled as measured / calculated /
   theoretical (brief §9).
7. A prioritized engineering roadmap (brief §11-G) and a final technical assessment
   (brief §11-H).

## Non-goals and constraints

- **Single-core means single-core.** Techniques that secretly introduce extra processor
  cores (or lean on other cores via SMT) are excluded, or must be flagged when they
  cross the line. Heterogeneous *units* inside one core (vector units, fixed-function
  accelerators, near-memory compute) are in scope when they execute the thread's work
  within one core's pipeline context.
- No invented benchmark results. All quoted numbers cite sources.
- No pretending unimplemented experiments are complete. Unimplemented experiments
  appear as documented plans with expected outcomes.
