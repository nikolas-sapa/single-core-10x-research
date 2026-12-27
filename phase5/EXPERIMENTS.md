# Phase 5 EXPERIMENTS (coordinator-executed, this machine)

## X1 — Auto-vectorization does NOT unlock the layout law [MEASURED]

D7 measured hand-written SIMD-on-contiguous = 1.48× (interaction 1.45×).
Question: does the compiler's auto-vectorizer recover the same? Same e2f_layout
kernel at `-O3` vs `-O2` (Apple clang 21, medians):

| Config | chain | chain_batch16 | csr_batch16 |
|---|---|---|---|
| -O2 | 70.4 | 40.5 | 15.7 |
| -O3 | 87.8 | 51.9 | 16.8 |

**Verdict: -O3 gives nothing on the CSR scan (and hurts under load).** The
layout-unlocks-SIMD law requires *explicit* SIMD (SWAR/NEON intrinsics) —
consistent with D5's SWAR-parsing class and with why production hash tables
(F14/Swiss) hand-write their probe loops. Compiler implication: the
BatchedDependentLoad + layout passes must emit or enable vector idioms, not rely
on the vectorizer.

## Pending coordinator experiments (next cycle)

- X2: 4-arm ladder (chain → +batch → +layout → +layout×SIMD) on a NEW workload
  (KV store with updates; BFS) — tests whether D7's laws transfer beyond the
  hash-join kernel (C1's unlaunched assignment, executed by coordinator next).
- X3: EV-1 paired A/B + Welch statistics on all committed raw data (D8's
  standard, applied by coordinator).
- E3.0: LLVM 23.1.8 brew build restarted in background (previous instance killed
  by app-server restart); Polygeist build + census after.
