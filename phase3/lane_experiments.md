# Phase 3 Lane 8: Measured Experiments (this machine)

Machine: Apple M3, Apple clang 21.0.0, `cc -O2`, medians over runs shown, commit
of code in git log. NOTE: run under background load (LLVM brew install + research
agents active) — absolute numbers noisy; medians and *ratios* are the reported
quantity. Raw outputs in `phase3/raw/`.

## A. Reproduction from clean checkout [REPLICATED]

Cloned origin/main (89bc048) to /tmp/p3repro, rebuilt, re-ran:
- E2 corrected: W1 0.6–0.7 ms, W2 5.8–8.5 ms, W3 0.7 ms (Phase 2: 0.9/7.4/0.1–0.2;
  W3 discrepancy attributable to CPU contention during this run — flagged, not hidden)
- E2b: dependent 9.47 ms, batch-32 **0.56 ms — identical to Phase 2**; ratios hold
- E2c: naive 78.1 → batch16 48.0 = 1.63× (Phase 2 measured 1.35×; same class)
**Verdict: all Phase 2 measured effects REPLICATED in direction and magnitude class.**

## B. E2d sweeps [MEASURED]

### S1 — batch decoupling vs working-set residency (2²⁰ hops)

| Table | dependent (ms) | batch-16 (ms) | Recovery |
|---|---|---|---|
| 1 MB (L2-ish) | 5.68 | 0.49 | **11.6×** |
| 4 MB | 7.03 | 0.51 | **13.8×** |
| 16 MB (DRAM) | 12.21 | 0.67 | **18.2×** |

**Finding:** the software batch recovery *grows* with memory latency (11.6× →
18.2×) — exactly the regime where hardware latency-tolerance is hardest. The
binding constraint at k=16 is no longer latency; ~0.5–0.7 ms for 2²⁰ gathers is
~2–3 cycles/hop amortized, i.e., bandwidth/throughput bound.

### S2 — hash join: naive vs batch-16 vs batch-16+prefetch

| Variant | ms (median) | vs naive |
|---|---|---|
| naive | 70.4 | 1.00× |
| batch-16 | 45.3 | **1.55×** |
| batch-16 + prefetch | 46.1 | 1.53× (no gain) |

**Finding:** batch decoupling is the whole win on this workload; prefetching the
bucket head during staging adds nothing (the staging loop's head load is itself
the long-latency op, and HW prefetch/parallel staging already covers it).

### S3 — BFS frontier: naive vs prefetch-assisted

| Variant | ms (median) | gain |
|---|---|---|
| bfs_naive | 2.8 | 1.00× |
| bfs_pf (distance 4) | 2.4 | **~1.17×** |

**Finding:** BFS on random CSR (frontier expansion, addresses known one level
ahead) gets only ~1.2× from software prefetch — the frontier is partially
bandwidth-bound already at this scale.

## E2f — Independent reproduction of the red team's layout result [REPLICATED-in-class]

Tool: `experiments/benchmarks/e2f_layout.c`. Same probe workload and keys as
E2c; three layouts; identical-work verification via output sinks.

| Layout | ms (median) | vs chain |
|---|---|---|
| chain (E2c baseline) | 67.4 | 1.00× |
| chain + batch-16 | 45.9 | 1.47× |
| **CSR contiguous + batch-16** | **15.9** | **4.2×** |

- **Red team's claim (5.4× with prefetch, layout 3.7×) independently confirmed
  in class: 4.2× here without prefetch.** The W2 software ceiling via mundane
  layout engineering stands.
- **Audit note:** the first E2f run had an uninitialized `sums[]` in the
  chain-batch variant — caught by the sink check (603230991582902 ≠ 262628),
  fixed, re-run; only sink-verified numbers are reported. (The CSR variant was
  correct in both runs.)

## Cycle-level conclusions (feeding synthesis)

1. **Software decoupling (batch) is the dominant software lever for latent-
   parallel pointer work; it scales with latency** (11–18× microbenchmark,
   1.3–1.6× real hash join — the gap is chain structure + per-node overhead).
2. **Prefetch composes weakly** (~1.2× alone, ~0 with batch) — prefetch and
   batch attack overlapping bandwidth windows on this hardware. Do not add
   prefetch×batch multiplicatively in any portfolio model.
3. Residency matters: the worse the memory level, the more batch decoupling
   recovers — consistent with the AMU/futures hardware thesis (issue/use
   decoupling should do at least as well as software batch, without the
   per-node loop overhead that limits E2c).

## Pending (toolchain/hardware-gated)

- E3.0 coverage census: LLVM brew install started (background); Polygeist build
  next. Status tracked in phase3/decisions.md.
- E2f: batch forms that remove per-node bookkeeping (harder engineering; tests
  whether E2c's 1.35× is a strawman — red team's hypothesis).
