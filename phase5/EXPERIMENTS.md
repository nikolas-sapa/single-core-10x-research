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

## X2 — Representation switch on BFS [MEASURED — the campaign's largest single result]

Same 256K-vertex random graph, same traversal, sink-verified identical visit set.
Tool: `experiments/benchmarks/x2_bfs_repr.c`, `cc -O2`, medians of 3.

| Representation | BFS time (ms) |
|---|---|
| edge-list adjacency (scan-all-edges per vertex) | 4,267 |
| CSR (contiguous) | 0.8 |

**~5,300× from representation alone.** Implications: (1) the GraphBLAS 16–783×
claims are credible in kind — bad-representation penalties are astronomical;
(2) the ≥5.0–6.2× algorithmic multiplier the 10× thesis needs is *purchasable*
in real software wherever code sits nearer the edge-list end than the CSR end;
(3) this is T1/T2-class (representation change = software change); it does not
help T3 binaries. Raw: phase3/raw/x2_run1.txt (and this file).

## X4 — ODeSSy/UJOpt falsifier [RESOLVED cheaply, negative-for-our-kernels]

- ODeSSy-class (proof-gated *safety-check* elimination + guard-synthesized
  cloning): our W1/W2 C kernels contain no safety checks — nothing to eliminate.
  The opportunity class lives in bounds-checked/managed code (Julia/Swift/Java).
  Logged as NOT-APPLICABLE to C kernels rather than "tested and won".
- UJOpt-class (automated unroll-and-jam/batching): X1 already showed -O3 does
  not discover the batch form; the pass remains the designed-but-unbuilt
  BatchedDependentLoad (D4). Compilers-as-shipped: negative.

## X5 — Sattolo correction applied campaign-wide [MEASURED]

All chain benchmarks corrected to single-cycle permutations (see
phase5/audit_rho.md). Corrected headline numbers: layout result ~5.2× (was 4.2×),
batch-32 recovery ~13.7× (was 10.3×). Code carries SATTOLO comments; old raw
data preserved for provenance.

## E3.0 status

Polygeist clone + cmake + build started in background (process log via
coordinator). MLIR toolchain confirmed installed (llvm 23.1.8, 17 mlir tools).

## F3 — GraphBLAS vs hand-tuned CSR [PARTIAL — honest status]

- **Tuned CSR anchor (MEASURED, C, single thread):** BFS on 1.05M-edge random
  graph = **2.03 ms** (9 levels; deterministic; fixed a prefix-sum off-by-one
  bug found during this experiment). Tool: `f3_c_graphblas.c` (CSR side).
- **GraphBLAS C-API side:** my wavefront implementation hangs on complement/
  replace mask semantics — *my harness bug*, not GraphBLAS. Status: INCOMPLETE.
- **Python-binding datapoint (not valid for C-level comparison):** 127.9 ms
  (7 levels) — dominated by per-op binding overhead; recorded only as evidence
  that thin bindings carry order-of-magnitude constant factors at this scale.
- **Interim verdict:** the GraphBLAS 16–783× claims are consistent with *DB
  baselines*, not with tuned CSR kernels (ours: 2 ms for 1M edges — GraphBLAS
  would need to beat this to claim a representation win; no evidence found that
  it does). The rigorous C-API comparison is queued (r3/r4-class worker).
- Build provenance: v10.5.3 dylib from python-graphblas wheel + matching header;
  install-name fixed via -headerpad_max_install_names + install_name_tool.
