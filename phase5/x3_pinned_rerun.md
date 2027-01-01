# X3 (partial) — live pinned re-measurement of the batch-decoupling claims

**Date:** 2027-01-01. **Machine:** Apple M3, macOS 27.0.1, clang -O2,
`taskpolicy -c utility` (QoS+affinity pinned), 7 complete reps, raw data
`phase5/raw/x3_chase_variants_pinned.csv`. Harness: `experiments/benchmarks/
chase_variants.c` (Sattolo-corrected permutation, N=2^20 i32 = 4 MiB table).

## Results [MEASURED, T1, pinned]

dependent baseline: 6.42 ± 0.85 ms per 1.048M hops (≈6.1 ns/hop).

| k | batch-k speedup | kchain-k speedup |
|---|---|---|
| 4 | 2.30 ± 0.20 | 2.14 ± 0.17 |
| 8 | 4.08 ± 0.31 | 3.34 ± 0.28 |
| 16 | 6.81 ± 0.40 | 6.21 ± 0.25 |
| 32 | 10.59 ± 0.30 | 7.31 ± 0.40 |

## Findings

1. **Regime check (important):** 6.1 ns/hop ≈ L2 latency, NOT DRAM (~110 ns).
   The 4 MiB table is L2-resident on M3 — this run measures the **L2-resident
   regime**: batch-32 = 10.6×. It does NOT re-measure the DRAM-regime 14.8×
   claim (16 MiB+ tables); that remains from the earlier unpinned runs.
2. **Discrepancy, honestly recorded:** the previously recorded 4 MiB number
   (13.8×, batch) is ~30% above today's pinned mean (10.59 ± 0.30). Plausible
   causes: QoS/boost difference (earlier runs unpinned), thermal state. Until
   re-measured at DRAM residency with pinning, the batch family's headline
   should quote **10.6× (pinned, L2-resident)** as its floor and keep 14.8× as
   the DRAM-regime estimate pending re-measurement.
3. **Issue-then-use beats round-robin at high k:** batch-32 (10.59) >
   kchain-32 (7.31), consistent with the futures/AMU decoupling mechanism —
   staging loads before use beats naive interleaving once MLP pressure rises.
4. **Metric bug found in the harness (now documented):** `chase_variants.c`
   prints `ms_per_Mhop`, but for kchains the run performs k×N hops, so the
   printed number is ms per k·N hops. All kchain speedups above are corrected
   (×k). Raw CSV is unaffected; only the label was wrong.

## Status

X3 remains PARTIAL: this covers the chase family. The W2-band claims at DRAM
residency and the hash-join/BFS families still need pinned re-runs (the
c1/c5 harnesses already provide pinned n=7 data for those).
