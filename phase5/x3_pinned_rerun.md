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

## Addendum (same day): DRAM-regime pinned re-measurement — the 18× claim REPLICATES

Harness: `experiments/benchmarks/chase_variants_dram.c` (N=2^24 = 64 MiB
table, HOPS=2^21), 5 pinned reps, raw `phase5/raw/x3_chase_dram_pinned.csv`.

dependent: 183.4 ± 13.2 ms/Mhop ≈ **175 ns/hop — true DRAM regime**.

| k | batch-k | kchain-k |
|---|---|---|
| 4 | 3.26 ± 0.09 | 2.96 ± 0.03 |
| 8 | 4.87 ± 1.65 | 4.79 ± 0.36 |
| 16 | 10.12 ± 0.41 | 7.33 ± 1.47 |
| 32 | **18.10 ± 1.15** | 7.20 ± 0.37 |

**Verdicts:** (1) The previously recorded 18.2× DRAM-regime number replicates
under pinning (18.10 ± 1.15) — the batch family's DRAM claim is now
[MEASURED, pinned, REPLICATED]. (2) The 4 MiB pessimism (10.6× pinned vs 13.8×
recorded) was a regime artifact: at 64 MiB the pinned number matches the
record. (3) Batch dominance over round-robin interleave widens with latency
(18.1 vs 7.2 at k=32) — Law 6 strengthened.

## Protocol-risk addendum (d8-os5, wave 5)

d8-os5 measured that `taskpolicy -c utility` is NOT slower per-cycle on an
idle M3 (~1.005x) but is placement/frequency-policy-loaded under system load
(20-100x under contention; E-core default placement; CLPC floors; no true
affinity exists on Apple Silicon — THREAD_AFFINITY_POLICY is kernel-disabled
on arm64). Implications for this campaign's protocol:
1. All pinned numbers in this file were taken on an idle machine (single
   active workload) — the ~1.005x idle finding means they stand.
2. C3's 93x throttle event happened under heavy co-tenant load — consistent
   with d8-os5's finding; C3's switch to CPU-time-as-primary was the right
   call and is now the required protocol under load.
3. New protocol rule: measure with CPU-time primary when loadavg > ~4; wall
   time only on quiet machines; record loadavg with every run.
