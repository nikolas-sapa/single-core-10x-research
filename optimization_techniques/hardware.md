# Hardware Optimization Techniques (Master Catalog)

Cross-index of hardware techniques from the domain files, in one prioritized table.
This is the numeric backbone for the opportunity matrix (figures +
`architecture/combination_analysis.md`). Gains = our best-validated estimate for the
stated component of our baseline; see each domain file for derivation.

| # | Technique | Component attacked | Solo gain | Evidence | Complexity (1–5) | Power/area impact | Domain file |
|---|---|---|---|---|---|---|---|
| 1 | TAGE-SC-L + perceptron hybrid | branch | 2.0× (rate) | PROVEN | 2 | moderate (predictor SRAM, per-fetch energy) | microarchitecture §4 |
| 2 | 8–10-wide decode, dual cluster | frontend | 1.5× | PROVEN | 3 | large (execution area ~1.5–2×) | microarchitecture §1 |
| 3 | 512–1000+ ROB w/ OoO commit | base | 1.15× | ACADEMIC | 3 | large (RF, schedulers) | microarchitecture §2 |
| 4 | Runahead execution | memory | 1.6× | ACADEMIC | 3 | wasted re-exec energy | microarchitecture §3 |
| 5 | RL/spatial prefetch (Bingo/Pythia) | memory | 1.35× | ACADEMIC | 2 | moderate | memory_hierarchy §2 |
| 6 | On-core CGRA/DFG loop engine | base | 2.0× | ACADEMIC | 5 | large (fabric area) | experimental §A |
| 7 | Near-memory/in-cache helpers | memory | 1.5× | ACADEMIC | 4 | adds memory-side logic | memory_hierarchy §3 |
| 8 | ISA extension pack (vector+domain) | base (work per instr) | 1.8× | PROVEN | 3 | vector/data paths | instruction_set §2–3 |
| 9 | 3D-stacked cache + on-package DRAM | memory | 1.3–1.6× | PROVEN class | 3 | thermal/cost | semiconductor §3 |
| 10 | GAA + backside power node | freq/power | 1.25× | PROVEN (18A) | — (foundry) | net positive | semiconductor §2 |
| 11 | µop cache + fusion | frontend | 1.06× | PROVEN | 1 | small | microarchitecture §5 |
| 12 | Compressed caches | memory | 1.2× | PROVEN (server) | 2 | small | memory_hierarchy §5 |

## Deliberately excluded from the portfolio (documented negatives)

| Technique | Why excluded |
|---|---|
| Value prediction (primary role) | consensus-negative post-2003 studies; keep as probe |
| SMT-based throughput | violates single-thread objective |
| Frequency scaling as main lever | power model: perf/W collapses above ~5 GHz |
| Pure VLIW general-purpose | Itanium/Mill evidence |
| Optical/neuromorphic/quantum | category or scope errors |

## Portfolio arithmetic (pointer to model)

Naive product of rows 1–12 is ~25× — **wrong**, because components overlap.
Bottleneck-aware composition (combination_model.py) yields:
- W1: ~5.8× with the validated set + algo; ~2.0× without algo (legacy).
- W2: ~5.7× with algo; ~2.4× without.
- W3: ~5.0× with algo; hardware-only below 2× without bandwidth leap (stacked
  memory + HBM effectively needed).

These numbers are the quantitative heart of deliverable C and the basis of the
proposals and roadmap. They are [MODEL]-class: they must be stress-tested in
ChampSim/gem5 before being trusted for engineering decisions (roadmap, short term).
