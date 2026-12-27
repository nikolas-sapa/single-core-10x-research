# Proposal 1 — "Conservative": Everything Proven, Nothing New

**Question it answers:** what does the best risk-free build achieve with only
shipped, proven technology?

## Design

- Core: 8-wide decode, dual execution clusters (Zen 5 / Firestorm-class, PROVEN)
- ROB: 576–640 entries (PROVEN scale)
- Branch: TAGE-SC-L with large BTB (PROVEN)
- Caches: 4 MB private L2 + 128 MB 3D-stacked L3 (X3D-class, PROVEN); on-package LPDDR5X
- Process: TSMC N2 / Intel 18A GAA + backside power (PROVEN in 2025)
- ISA: existing AArch64/x86-64 + full vector (SVE2/AVX-10-class, PROVEN)
- Software: PGO + LTO + BOLT + vectorized libraries (PROVEN)

## Modeled performance (vs Skylake reference) [MODEL]

| Workload class | Modeled speedup | Basis |
|---|---|---|
| W1 branchy integer | 1.9–2.3× | width+window+predictor+freq+process composition |
| W2 irregular memory | 2.2–2.6× | stacked memory latency + capacity effects |
| W3 regular numeric | 3.5–5× (vectorized), ~1.9× (legacy scalar) | vector width + bandwidth |

**Geometric mean over a mixed suite: ~2.0–2.5×.** This matches the empirical
trajectory of the best shipping cores (M1→M4-class, Zen5-class) — a consistency check
on the model.

## What it cannot do

- Cannot reach 3× on legacy branchy code (validated-technique ceiling, per model).
- Cannot touch 10× on any class. Its role: establishes the honest "incremental
  frontier" baseline and validates our models against shipping reality.

## Validation path

All components exist; validation is a *model calibration* exercise: run SPECint2017
on a Zen5/M4-class machine, compare measured speedup vs Skylake against model
prediction (±15% tolerance). This is experiment E0 in `experiments/benchmarks/`.

## Risks

Low technical risk. Model risk: composition may overestimate (window/width/scheduler
interactions); mitigated by the E0 calibration.
