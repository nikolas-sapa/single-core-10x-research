# Executive Summary

**Project:** Can a single CPU core be made 10× faster? — a 6-phase, evidence-driven research campaign.
**Author:** Nikolas Sapalidis · with a 130-agent AI research system he directed
**Repository:** this document is the entry point; every claim links to raw data, scripts, or a cited primary source.

---

## The one-paragraph version

This campaign set out to find every credible route to a 10× single-core CPU performance improvement. It has run 143 research-worker launches with 122 confirmed completions through the end of Phase 6 reconciliation (phase7/RECONCILIATION.md — the canonical count; Phase 7 is ongoing and live counts are kept in phase7/AGENT_LEDGER.md), produced a 446-entry literature database with per-claim evidence labels, built 10 measurement experiments with fail-closed correctness gates, and — most importantly — **red-teamed its own results and published the corrections**. The final answer is measured, not wished: **2–5× on general-purpose workloads against fair baselines; 10×+ is real but only in specific regimes** (serial pointer-chase latency: 27×; representation-broken baselines: up to 5,300×; superlinear work-deletion: measured 4.3–6.5× and rising with problem structure). Seven quantitative composition laws — including one with a measured, bounded exception — govern how optimizations combine, and an executable model encodes them so no speedup can be double-counted.

---

## The five strongest verified results

| # | Result | Number | Evidence |
|---|---|---|---|
| 1 | **Dataflow-execution hypothesis closed** — on-core dataflow extraction is feasible but worthless as a speedup mechanism | 86% of loops extractable, but only **0–18% of execution time**; payoff bounded 0.93–1.18× by three independent lines (DiAG ASPLOS'21, CG-OoO TACO'17, our census) | `phase6/e30_census.md`, `phase6/e-e30b.md` [MEASURED] |
| 2 | **Composition laws measured, not assumed** — stacking optimizations the way papers imply (multiplying speedups) is wrong; 7 laws govern combination | e.g. batch+prefetch ≤ 1.0× (saturation); layout must precede SIMD; batch-32 = **18.1× ± 1.15** at DRAM but only on true dependent chains | `phase6/SYNTHESIS.md`, `phase6/e-imv.md`, `phase5/x3_pinned_rerun.md` [MEASURED, replicated] |
| 3 | **Work-deletion is the real multiplier** — deleting work (perfect-hash probe deletion) beats every latency-hiding trick and composes forward | **5.42× marginal [5.16–5.70] on top of a full optimized portfolio**; batch *hurts* afterward (0.53–0.98×) | `phase6/c2-comp.md`, `phase6/c4-comp.md` [MEASURED] |
| 4 | **The benchmark-literature trap** — published pointer-chase latencies can be wrong by ~50× (ρ-cycle self-caching); and single-core numbers degrade ~30% under pinned re-measurement | Our own published-number audit; 13.8× → 10.6× pinned, then 18.1× replicated at true DRAM | `phase5/audit_rho.md`, `phase5/x3_pinned_rerun.md` [MEASURED, methodological] |
| 5 | **Honest portfolio accounting** — our own 14.78× headline was built on a strawman baseline; a fair open-addressing baseline cuts it to 2.4–4.9× | We found it, measured it, and published the correction | `phase6/rt-c5.md`, `phase6/c4-comp.md` [MEASURED, self-corrected] |

---

## How the work was done (the part that transfers to any performance problem)

1. **Every benchmark run is verified, not just timed.** Each experiment computes a correctness sink checked on every timed repetition; the harness *fails closed* — if the sink drifts, no number is reported. This caught 6 real bugs during the campaign, including two in our own headline experiments.
2. **Adversarial self-review.** Dedicated red-team workers re-derived every claimed number from raw CSVs, added fair-baseline control arms, and re-ran experiments under independent protocols. Two headline claims were corrected this way. The correction trail is public in the repo.
3. **Measurement hygiene as a first-class subject.** We measured our own measurement stack: QoS-class effects on Apple Silicon (1.005× idle, 20–100× under load), the absence of true CPU affinity on arm64, thermal/QoS drift bands, and a published-number reproducibility protocol (CPU-time primary under load, pinned wall-clock on quiet machines).
4. **Evidence classes on every claim.** [MEASURED] / [REPLICATED] / [ACADEMIC] / [SIMULATED] / [MODEL] / [SPECULATIVE] — nothing circulates without one. ~120 unverifiable claims were logged and dropped rather than guessed; 9 nonexistent papers/concepts proposed by search engines were caught and recorded.
5. **Scale with provenance.** 131 agent runs, ~700 literature searches, 136 commits — every number in the repo traces to a committed raw CSV, a runnable script, or a cited primary source.

## What this demonstrates for inference/performance engineering

The transferable core of this project is exactly what serving-stack performance work demands:

- **Regime analysis before optimization** — the campaign's central lesson (a 7th law, L7) is that "the same workload" can be latency-bound or throughput-bound depending on structure, and the optimization that works in one regime is neutral or harmful in the other. This is the daily reality of inference serving (batching vs latency, KV-cache residency, roofline reasoning).
- **Composition discipline** — inference stacks stack optimizations (quantization × batching × caching × kernels); the measured composition laws and the executable no-double-counting model are directly the methodology needed to keep such stacks honest.
- **Benchmark integrity** — the fair-baseline discipline and the published-number audit are the skills that keep a perf team from shipping conclusions about models/hardware that don't replicate.
- **Operating AI research systems** — 130+ coordinated agents with honest bookkeeping, deconfliction, and adversarial review: a working pattern for scaling technical work with AI.

## Honest limitations (stated up front)

- All hardware measurements are on **one machine** (Apple M3, macOS); no PMU counter attribution (blocked in this environment — documented with unlock paths); microbenchmark-heavy, T1-class evidence for most headline numbers.
- Nothing here is peer-reviewed; external numbers are cited, not re-measured (except where flagged).
- The 10× headline is intentionally **not** claimed for general-purpose workloads — the honest answer is a decomposition by regime, which is the point.

## Where to look next

- `FINDINGS_MAP.md` — every finding, graded, one page per phase
- `phase6/SYNTHESIS.md` — the full argument with 5 dated addenda
- `phase6/hypergraph/` — the interaction hypergraph + executable composition model
- `phase5/EXPERIMENTS.md`, `phase5/raw/` — every experiment and its raw data
- `phase5/FAILED_APPROACHES.md` — what didn't work, and why (the part most repos omit)
