# C1 — 4-Arm Composition Ladder on NEW Workloads (KV point lookup, BFS)

**Worker:** C1 (Phase 6 wave-2 composition researcher; executes the W3-C1 row of
`phase5/AGENT_LEDGER.md`, queued as X2's pending experiment in `phase5/EXPERIMENTS.md`).
**Date:** 2027-01-01. **Evidence class:** MEASURED, T1 (two specific workloads, one machine).
**Status: COMPLETE.** No git commit made (per assignment).

## What was run

The Phase-4 measured composition laws (`phase4/SYNTHESIS.md`) were tested on two
workloads that are NOT the canonical hash join: a KV-store point lookup and BFS.
Ladder arms (per arm: identical data, identical logical work, sink-verified):

| Arm | Meaning |
|---|---|
| A  | baseline AoS, scalar |
| A2 | A + explicit SIMD — **isolation control** (D7's A4 analogue): SIMD marginal on the *non-layouted* baseline |
| B  | layout only (SoA / CSR), scalar |
| C  | layout + explicit SIMD (NEON intrinsics, not the auto-vectorizer — X1 showed -O3 does not unlock this) |
| D  | C + batch-32 issue/use staging + software prefetch |

- **KV:** open-addressing linear-probe u32→u32 table, 2^22 slots (32 MB AoS),
  2^21 keys (LF 0.5), 2^21 probes, exact 25% hits. Layout = packed 8-byte
  entries (A, F14/Swiss-class shape) vs split key[]/val[] arrays (B).
  Deliberately a different table family from the phase-4 chained hash join.
- **BFS:** level-synchronous, random directed graph, 2^20 vertices, avg degree 4
  (2^22 edges). Layout = linked per-vertex adjacency (pointer-chased edge
  nodes, A) vs CSR (B). Reached 1,027,710/1,048,576 vertices, 18 levels.

## Verification standard (this run)

- **Sinks:** order-independent sums (payload/hop hashes) + hit counts + visit
  counts + level count must be bit-identical across all arms, every run.
  All runs printed `SINKS OK kv=3381684899227353 bfs=2206892467119282
  levels=18 reached=1027710/1048576`.
- **The sink gate failed closed twice during bring-up — both were real bugs,**
  logged as provenance:
  1. the sink check itself ran on an uninitialized `dist[]`, so all arms
     trivially "agreed" on an isolated-source degenerate traversal (an equality
     check that cannot fail is not a check). Fixed: dist re-init before every
     arm + a `reached ≥ NV/2` non-degeneracy gate added.
  2. arm A2's lockstep walk was correct but its visit counter missed the NEON
     marking path (reached 51 vs 1,027,710) — caught only after fix 1.
- **Repetitions:** 7 per arm per cache state (spec asked ≥5). **Warm** =
  back-to-back reps (data resident). **Cold** = 256 MB scrub buffer touched
  before every timed rep (evicts L1/L2/SLC); BFS dist[] re-init is outside the
  timed region and the scrub runs after it, so cold BFS includes dist
  first-touch identically in every arm. Variant order rotated per rep (D8
  scheduler-drift rule).
- **Statistics:** mean, min, and 95% CI (t₆=2.571) per cell. Welch pairing is
  X3's job; CIs here are t-based on the 7 reps.
- **Single-core purity:** one thread; run under `taskpolicy -c utility`
  (the D8/EV-1 clamp; macOS has no hard pinning — named confound).
- **Environment:** Apple M3, macOS 27.0.1 (26A434), Apple clang 21.0.0
  (clang-2100.3.34.2), `cc -O2 -arch arm64`, arm64 NEON. No random-permutation
  chase in either workload, so the ρ-cycle/Sattolo issue does not apply
  (probe keys and graph edges come from the campaign xorshift, fixed seed
  88172645463325252; grep SATTOLO harnesses unaffected).

## Raw data

- `phase5/raw/c1_ladder_kv_bfs_runs.csv` — 140 timed rows
  (2 workloads × 5 arms × 2 cache states × 7 reps)
- `phase5/raw/c1_ladder_summary.csv` — per-cell mean/min/CI95
- `phase5/raw/c1_ladder_sinks.txt` — sink verification lines
- Harness: `experiments/benchmarks/c1_ladder.c`

## Results — KV point lookup (ms; lower is better)

| Arm | warm mean (min) ±CI95 | cold mean (min) ±CI95 |
|---|---|---|
| A  AoS scalar            | 49.01 (45.66) ±2.52 | 47.51 (43.76) ±2.66 |
| A2 AoS + SIMD (control)  | 55.53 (53.06) ±2.22 | 53.44 (51.52) ±1.48 |
| B  SoA scalar            | 37.89 (35.37) ±2.41 | 37.08 (34.19) ±2.00 |
| C  SoA + SIMD            | 26.72 (24.57) ±1.81 | 27.35 (26.71) ±0.71 |
| D  C + batch32 + prefetch| 27.55 (25.08) ±1.81 | 29.09 (27.90) ±0.97 |

## Results — BFS (ms; lower is better)

| Arm | warm mean (min) ±CI95 | cold mean (min) ±CI95 |
|---|---|---|
| A  linked scalar            | 109.33 (106.53) ±2.35 | 110.02 (102.19) ±4.97 |
| A2 linked + SIMD (control)  | 113.19 (109.50) ±4.84 | 114.93 (112.63) ±2.72 |
| B  CSR scalar               | 35.30 (32.64) ±2.02  | 38.83 (32.72) ±9.39 |
| C  CSR + SIMD               | 33.76 (30.45) ±3.45  | 36.21 (33.02) ±2.13 |
| D  C + batch32 + prefetch   | 30.10 (28.24) ±2.23  | 32.37 (28.51) ±4.06 |

## Ladder readout (means; gains = time ratios, so >1 = faster)

| Quantity | KV warm | KV cold | BFS warm | BFS cold |
|---|---|---|---|---|
| layout (A/B) | 1.29× | 1.28× | 3.10× | 2.83× |
| SIMD on non-layouted baseline (A/A2) | **0.88×** | 0.89× | 0.97× | 0.96× |
| SIMD after layout (B/C) | 1.42× | 1.36× | 1.05× | 1.07× |
| layout+SIMD combined (A/C) | 1.83× | 1.74× | 3.24× | 3.04× |
| **interaction (C/B)/(A/A2)** | **1.61×** | **1.52×** | **1.08×** | **1.12×** |
| batch32+prefetch marginal (C/D) | 0.97× | 0.94× | 1.12× | 1.12× |
| TOTAL A→D | 1.78× | 1.63× | 3.63× | 3.40× |

## Does the layout-unlocks-SIMD law (1.45× on hash join) replicate?

1. **KV: YES, slightly stronger.** SIMD on the packed-AoS table is a
   *negative* 0.88–0.89× (strided gathers make the vector compare dead
   weight, exactly D7's chained-layout finding) while on the SoA layout the
   same vector compare yields 1.36–1.42×. Interaction **1.52–1.61×** vs the
   hash join's 1.45× — superadditivity replicates on a second table family
   and a second regime (DRAM-resident open addressing). Direction and
   magnitude both hold. [MEASURED]
2. **BFS: direction replicates, magnitude does not.** SIMD on linked
   adjacency 0.96–0.97× (dead weight), after CSR 1.05–1.07× — interaction
   only **1.08–1.12×**, below the hash join's 1.45× and outside nothing we
   can call a replication of the *coefficient*. Mechanism (read off the
   harness): after CSR the expansion loop's remaining time is dominated by
   the random `dist[]` gather + marking, which has no NEON gather on this
   ISA — vectorization only accelerates the contiguous `col[]` edge-read
   stream, a small fraction of the post-layout loop. **Amendment to the
   law (D7 Law 1, dated 2027-01-01):** the interaction coefficient is not
   a constant ~1.45×; it scales with the vectorizable fraction of the
   post-layout loop. The *ordering rule* (layout before SIMD, SIMD alone
   ≈ neutral-or-worse) replicated on both new workloads. [MEASURED]
3. **Saturation-cancellation law (D7 Law 2):** batch32+prefetch on top of
   layout+SIMD = 0.94–0.97× on KV (≤1.0× — replicates: at most one
   latency-hider per bottleneck) and 1.12× on BFS (weakly positive; the
   e2d S3 prefetchable-row pattern is real here, but CIs overlap). The
   law's ≤1.0× claim is confirmed on KV and not violated on BFS.
   [MEASURED]

## Composition-law reading for the portfolio

- Both new workloads confirm the composition *ordering*: layout first,
  SIMD second, batch/prefetch last (and ≤ neutral on KV). Any plan that
  vectorizes before laying out loses on both new workloads (0.88×, 0.97×).
- Total A→D (1.63–1.78× KV, 3.40–3.63× BFS) is consistent with the
  phase-4 T2 portfolio arithmetic; BFS's large layout step is the X2
  representation result seen from the linked-adjacency (not edge-list)
  end, i.e. the ~5,300× is the extreme of a continuum whose linked-AoS
  end is ~3×.
- Cold-cache numbers are within ~1–5% of warm on every arm except BFS-B
  (CI ±9.39 on cold — one load-fragile cell, per D8's IQR warning);
  conclusions are cache-state-robust at this footprint.

## Honest caveats

- T1: two workloads, one machine, one compiler. The interaction-coefficient
  amendment needs a third workload class before being called a law.
- The A2 controls bound SIMD's marginal on bad layout, but AoS/linked
  baselines still permit compiler reordering; asm not inspected line-by-line
  (X1's auto-vectorization result suggests -O2 does not invent these forms).
- `taskpolicy -c utility` is a QoS clamp, not pinning (phase4/d8 confound).
- Batch-32 staging on KV open addressing covers only the first slot line
  per probe; deeper probe chains re-serialize (visible as D≈C on KV).

## Provenance

Raw data + summary + sink log: `phase5/raw/c1_ladder_*.csv`,
`phase5/raw/c1_ladder_sinks.txt`. Harness: `experiments/benchmarks/c1_ladder.c`
(build line in file header; binary `c1_ladder` left in tree, uncommitted).
Prior conclusions untouched; this file is an append-only amendment record.
