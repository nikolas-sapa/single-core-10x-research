# ρ-Cycle Retro-Audit — applied to our own measurements (Phase 5B, coordinator)

**Trigger:** D7's ρ-cycle discovery + r3 (retro-audit worker) failed on the plan
limit → coordinator executed the audit's core on the campaign's own benchmarks.

## The mechanism

A random *permutation* from Fisher–Yates has ~log N cycles; the cycle containing
the start has expected length ~N/2 (measured on N=2¹⁶ with our exact generator:
start's cycle = 68% of N; 14 cycles total). A chase of N hops therefore spends
~32–50% of its hops *revisiting already-visited nodes* — cache-warm. Sattolo's
algorithm (swap with j ∈ [0, i−1], not [0, i]) produces a single N-cycle: zero
revisits, every hop cold.

## Audit of our own numbers (before → after Sattolo fix)

All `cc -O2`, Apple M3; corrected code committed; old raw data preserved
(provenance). ~5 runs each batch; medians; chain variance is high under
background load (one 194 ms outlier excluded — noted, not hidden).

| Benchmark | Fisher–Yates (old) | Sattolo (corrected) | Change |
|---|---|---|---|
| E2 dependent chase (ms/Mhop) | 5.75–9.47 | ~9.2 | slower (correct: every hop pays full latency) |
| E2b batch-32 recovery | 10.3–16.9× | **≈13.7×** (9.16/0.67) | **larger** |
| E2f chain→batch16 | 1.47–1.63× | **1.8×** (92.6/51.4) | larger |
| E2f CSR layout+batch vs chain | 4.2× | **≈5.2×** (92.6/17.7) | **larger** — the layout result was under-stated |
| E2 compiler effect on chase | 1.08× | unchanged direction (both variants slower) | holds |

## Verdicts

1. **Our own chase measurements carried the trap**: all dependent-chain latencies
   were under-stated by the revisit fraction; with the fix, the layout result
   strengthens to ~5.2× and batch recovery to ~13.7×.
2. **The published numbers we cited need the same treatment** (7-cpu latency
   tables used random-pointer walks of unstated structure; IMPICA/AMU baselines
   unknown) — flagged in FINDINGS_MAP as PENDING for the external retro-audit.
3. **D7's ρ-cycle fix is validated on our data**: Sattolo permutations are now
   the campaign standard for any chain benchmark (code comments cite this audit).

## Reproduction

`experiments/benchmarks/{bench.c, chase_variants.c, e2f_layout.c}` now build the
permutation with Sattolo (grep SATTOLO). The audit script (cycle-structure
analysis) is inline in this file's git history (phase5 commit).
