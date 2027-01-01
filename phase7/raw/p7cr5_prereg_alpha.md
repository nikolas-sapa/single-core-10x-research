# PREREQUISITE-FREE PREREGISTRATION — PR-α (P7-C-R5 Stack α)
# BFS grand stack, 4-technique: X2(CSR) → S1/S4(layout+SIMD) → E1(prefetch) → S8(frontier work-deletion)
# Written BEFORE any timing number exists for the new arms. Any post-hoc edit must be
# a dated amendment block, never a rewrite. Machine: Apple M3, cc -O2 -arch arm64,
# one thread, taskpolicy -c utility, CPU time primary (C4/d8-os5 protocol).

## 1. Base (carried, not re-measured)
- Harness: the C1 BFS program (phase6/c1-comp.md lineage), graph = 1M vertices,
  mean degree 16, uniform-random; second graph = same node/edge count, RMAT
  (skewed) — graph type is a preregistered discriminating variable, not a tuning knob.
- Arms carried from C1/X-BDL-GEN: A (linked adjacency), C (CSR + NEON SIMD),
  D (C + batch32 + prefetch). C1 anchors: C/A2 3.24x warm; D/C 1.12x warm.

## 2. New arms (fixed now)
- F3: C + S8 frontier work-deletion = direction-optimizing BFS
  (top-down above the switch threshold, bottom-up below; threshold rule frozen
  from Beamer SC'12 §5.2 heuristic constants; if the exact constants cannot be
  extracted at build time, freeze them on the RMAT graph in a bring-up session
  BEFORE any timed rep and record them here as an amendment).
- F1: D + the same S8 (full 4-stack).
- F2 (secondary): C + visited-recheck deletion only (top-down, skip already-
  discovered targets early) — the cheap deletion variant, isolates "delete the
  visit test" from "delete the whole edge scan".

## 3. Preregistered predictions (falsifiable, with numbers)
- P1: F3/C on RMAT >= 1.5x (edge-scan reduction from SC'12 is 1.5-6.7x; we book
  the low end because batch/prefetch already removed latency the deletion would
  also have hidden — marginal-diminution, HE13).
- P2: F3/C on uniform-random in [1.2, 1.8]x.
- P3: F1/D >= 1.15x on both graphs (S8 survives the prefetch arm — the
  third-order question; if F1/D < 1.1x while F3/C >= 1.5x, prefetch is subsumed
  by deletion: book max(), not product).
- P4: grid/road-style high-diameter graph (exploratory third graph, not booked):
  F3/C <= 1.1x (frontier never large enough for bottom-up). This is a
  discriminating falsifier, not a stack arm.
- P5: third-order interaction: marginal of prefetch under deletion,
  D vs F3 delta, predicted <= 1.05x (bottom-up phase reads incidence+bitmap,
  not adjacency, so the prefetch's target stream shrinks).

## 4. Decision rules (fixed now)
- WIN = speedup >= 1.15 with 95% log-t CI excluding 1.0, n >= 7, paired per-rep
  geomean, both graph types reported separately (never pooled).
- S8 enters the BFS portfolio iff WIN on at least one graph type, with the
  graph-type gate recorded in the model profile.
- If F1/D < 1.05 while F3/C >= 1.5: S8 replaces (not joins) the prefetch arm
  in the stack — subsumption, booked max().
- If both F3/C and F1/D fail WIN on both graphs: BFS stack stays capped at
  C1's 3.40-3.63x and the S8 slot is closed for this class (negative entry).

## 5. Verification standard
- parent[] bit-identical across A, C, D, F1, F2, F3 on every rep; visited-count
  and level-count identical; program exits 1 on drift.
- Bring-up logged (bugs, ASan); any crash => archive-invalid, rebuild, re-run.
- Episode timing excludes graph construction (CSR build amortized, steady-state
  convention, same as C1).

## 6. Cost estimate
~1 day: ~300 LOC on the existing C1 harness; no new infrastructure.
