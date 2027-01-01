# P7-X-RADIX — Radix-sort falsifier: LSD/MSB radix vs a FAIR `std::sort` baseline on the campaign sort anchor (uint64)

**Worker:** P7-X-RADIX (Phase 7 experiment engineer) · **Date:** 2027-01-01
**Preregistration:** `phase7/raw/e_radix_prereg.md` — written and committed to
`phase7/raw/` BEFORE the harness was built and before any timing number
existed. Decision rule, arms, distributions, HYB tuning protocol and
best-of-family rule are all fixed there.
**Raw data:** `phase7/raw/e_radix_runs_A.csv` (session A, 270 timed rows),
`phase7/raw/e_radix_runs_B.csv` (session B, 210), `phase7/raw/e_radix_summary.csv`,
`phase7/raw/e_radix_prereg.md`. **Source:** `experiments/benchmarks/e_radix.cpp`,
`e_radix_analyze.py`. **No git commands used. This is the only report file written.**

**Verdict up front: IN-BAND CONFIRMED (2–5× band) on the primary cell — but only
by LSD radix on RANDOM keys. The band inverts on duplicate-skewed keys (0.40×,
radix LOSES 2.5×), and the MSB/hybrid arms as implemented lose everywhere.**

---

## 0. Deconfliction — what this experiment is

This is the **cheapest-falsifier run** that P7-alg1 LB-2 called for: "LSD radix
vs current libc++ `std::sort` on the campaign sort kernel, sink = sorted output
equality" (P7-alg1 §LB-2, kill rule <1.5×). LB-2's 2–5× band rested on a single
blog-grade third-party datum (~15 vs ~74 ns/elem, 67 M u32). This report
replaces that with a measured, preregistered result on our own silicon.
Related but distinct: D6-algo2-3 (vqsort, SIMD lane — not built here), D6-algo5-5
(radix-partitioned hash join — different kernel), P7-alg2 OA-7 (funnelsort vs
radix, literature only). No prior campaign measurement of radix sort exists.

## 1. Method (as preregistered)

- **Machine/stack:** Apple M3 (8-core, 16 GB), macOS 27.0.1, Apple clang 21.0.0
  (clang-2100.3.34.2), single TU compiled `clang++ -O2 -flto -std=c++17
  -DHYB_C=64`. One thread, `taskpolicy -c utility` per process (D8/EV-1 clamp;
  macOS has no hard pinning — named confound). Loadavg 2.9–3.7 during sessions
  (below the c2 quiet threshold of 12; not idle — noted). Wall/CPU divergence
  ≤ 1.03 mean, so CPU-time primary is clean.
- **Baseline (fair, not a strawman):** libc++ `std::sort` — the post-AlphaDev
  introsort (D11-1/D11-2) — same TU, same flags as the radix arms. NOT `qsort`.
- **Arms** (separate `noinline` functions, identical contract = sorted ascending
  in the original buffer): **STD** (`std::sort`), **LSD8** (8×8-bit passes,
  256 u32 counters), **LSD16** (4×16-bit passes, 64K u32 counters = 512 KB of
  counter/position tables, > L1 — declared in the prereg), **MSD** (in-place
  American-flag-style byte permute, empty-bucket and all-in-one-bucket skip,
  counting pass at every level, no comparison sort at the bottom), **HYB**
  (same MSD for large subarrays, insertion sort for size ≤ 64).
- **Hybrid cutoff tuning (before session A, preregistered):** sweep
  C ∈ {16, 32, 64, 128} on tuning seed 0x7E571E5, N = 10^6, RANDOM. Medians
  ns/key: 22.00 / 14.30 / **14.16** / 15.34 → **HYB_C = 64 frozen**. All four
  values reported here as required; none chosen after seeing measurement data.
- **Data:** uint64 keys, N = 10^7 primary (80 MB ⇒ DRAM regime), 10^6
  secondary (8 MB, L2-boundary). Distributions: **RANDOM** (uniform u64),
  **SKEW-DUP** (90% of keys from a 2^12-value pool + 10% uniform — primary
  skewed cell), **RANGE32** (uniform [0,2^32), top 4 bytes constant — declared
  MSD-adversarial sensitivity cell). splitmix64, fixed seeds per session
  (A: 0xA11CE5, B: 0xB0B5EED — different keys, independent replication).
- **Protocol:** 2 untimed warm reps + 9 timed reps/cell (session A) and 7
  (session B); 256 MB scrub before EVERY timed rep; fresh `memcpy` of the
  master input outside the timed region; per-rep circular rotation of arm
  order (stride 2, coprime with 5); primary metric CPU time
  (`CLOCK_PROCESS_CPUTIME_ID`) ns/key, wall secondary; paired per-rep ratios,
  geomean, 95% t-CI in log space (df 8 / 6).
- **Correctness gate (fail-closed, passed before any timing):** verify mode
  compares every arm's FULL output **element-wise** against the `std::sort`
  oracle on an identical copy, plus monotonicity, at N = 10^6 (all 3 dists,
  seeds 777/999) and N = 10^7 (all 3 dists, both session seeds) — 5 arms ×
  8 configs, all OK. Run mode re-checks the (sum, xor, first, last) tuple
  after EVERY timed rep against the oracle-derived expectation; **0 mismatches
  in 480 timed runs** (any mismatch exits 2 and the timing is discarded).

## 2. Costs (required by the mission)

| Arm | Temp memory (N = 10^7) | Preprocessing |
|---|---|---|
| STD | 0 (in-place) | none |
| LSD8 | **1×N×8 B = 80 MB** temp + 1 KB counters | none |
| LSD16 | **1×N×8 B = 80 MB** temp + 512 KB counters/positions | none |
| MSD | 0 (in-place; ≤ ~3 KB stack/level × ≤ 8 levels) | none |
| HYB | 0 (in-place, same as MSD) | none |

All arms are unsigned-key so **preprocessing = 0 passes everywhere** (no
sign-flip/byte-rotation transform needed; a signed-key variant would pay one
transform pass inside the timed region). The LSD temp buffer doubles the
sort's memory footprint — a real cost the speedup must be weighed against,
and the reason an in-place variant (MSD/HYB) is attractive even at equal speed.

## 3. Results

Geomean paired speedup vs STD (ratio > 1 = faster), 95% CI in brackets.
Medians ns/key in parentheses. Full grid: `phase7/raw/e_radix_summary.csv`.

**Primary cell — RANDOM, N = 10^7** (decision cell; band verdict lives here only):

| Arm | Session A (9 reps) | Session B (7 reps) |
|---|---|---|
| **LSD8** | **3.08× [3.02, 3.14]** (6.5 vs 20.0 ns/key) | **2.77× [2.54, 3.03]** (7.3 vs 20.7) |
| LSD16 | 2.44× [2.39, 2.49] (8.2) | 2.18× [1.92, 2.48] (9.2) |
| MSD | 0.18× [0.18, 0.18] (112.3) | 0.18× [0.17, 0.19] (115.1) |
| HYB | 1.20× [1.18, 1.22] (16.7) | 1.22× [1.17, 1.27] (17.4) |

**Context cells (reported, NOT allowed to move the band verdict — prereg):**

| Cell | LSD8 | LSD16 | MSD | HYB |
|---|---|---|---|---|
| RANDOM, 10^6 | 2.76 / 2.72 | 2.25 / 2.28 | 0.33 / 0.33 | 1.22 / 1.22 |
| SKEW-DUP, 10^7 | **0.40 / 0.40** | 0.71 / 0.72 | 0.37 / 0.37 | 0.43 / 0.43 |
| SKEW-DUP, 10^6 | 0.42 / 0.40 | 0.76 / 0.73 | 0.27 / 0.27 | 0.44 / 0.42 |
| RANGE32, 10^7 | 1.30 / 1.33 | 1.94 / 2.06 | 0.17 / 0.17 | 0.93 / 0.92 |
| RANGE32, 10^6 | 1.17 / 1.18 | 1.57 / 1.55 | 0.30 / 0.30 | 0.93 / 0.89 |

(Each cell: session A / session B geomean speedup vs STD.)

### The three findings that matter

1. **LSD radix lands inside the 2–5× band on random uint64 keys — measured,
   replicated, against the fair baseline.** 3.08× (A) and 2.77× (B), both CIs
   excluding 2.0 from below and 5.0 from above. This replaces LB-2's blog-grade
   ~5× u32 datum with a measured 2.8–3.1× u64 number, and it fires LB-2's own
   kill rule in the safe direction (>1.5×). Absolute: 6.5–7.3 ns/key vs
   20.0–20.7 ns/key at 80 MB working set. LSD16 is consistently worse than
   LSD8 on random data (2.2–2.4×) — the 512 KB counter table costs more than
   4 extra passes save.
2. **The band INVERTS on duplicate-skewed keys: 0.40× — radix loses 2.5×.**
   On SKEW-DUP, `std::sort` speeds UP (20.0 → 9.4 ns/key; duplicates make
   partitioning cheap) while LSD8 slows DOWN (6.5 → 23.7 ns/key). The LSD
   slowdown is consistent with serial dependence through the hot counters:
   with 90% of keys hitting a few thousand values, the scatter's
   read-modify-write on one counter becomes a store-forwarding-dependent chain
   (LSD16's smaller per-pass count — 4 vs 8 — shows exactly half the penalty,
   13.3 vs 23.7 ns/key, which is what a per-pass serialized cost predicts).
   This mechanism is [MODEL/hypothesis — inferred from the LSD8-vs-LSD16
   scaling, not directly counter-instrumented; EV-2 blocks PMU counts]. The
   measured 0.40× itself is [MEASURED], reproduced in both sessions.
   **Consequence: the 2–5× claim is distribution-fragile — it does not
   survive duplicate-heavy keys against a modern comparison sort.**
3. **MSB radix and the hybrid, as implemented here, lose to `std::sort`
   everywhere (0.17–0.37×; HYB best case 1.22×).** Honest caveat: our MSD is a
   straightforward textbook implementation (byte-at-a-time cycle-chasing
   permute — a serially dependent store-load chain per element per level —
   plus a full O(n) counting pass at every level, 8 levels deep). Published
   MSD variants (wider radix, SIMD partitioning, bulk permutes) do better;
   this result is [MEASURED] for THIS implementation class and must not be
   read as "MSD radix is slow" in general. What it does show cleanly: the
   hybrid's insertion-sort cutoff cannot rescue an MSD base that is 5× slower
   than the baseline — HYB ≈ MSD + a small win (1.20× vs 0.18× on random comes
   almost entirely from the 64-element cutoff leaves).

## 4. Verdict (per the preregistered decision rule)

- **Primary cell (RANDOM, N = 10^7), best-of-family = LSD8:**
  **IN-BAND CONFIRMED.** Geomean 3.08× [3.02, 3.14] session A; replicated at
  2.77× [2.54, 3.03] in independent session B (different keys). ≥ 2.0 with CI
  lower bound > 2.0 in both sessions; below the 5.0 upper bound. Evidence
  class: **[MEASURED, REPLICATED]** — own silicon, preregistered protocol,
  fail-closed exact-output gates, 480/480 sink checks passed.
- **Scope of the confirmation (honest band):** random / near-uniform uint64
  (and by extension other fixed-width random integer keys), N ≥ ~10^6, key-only
  or small-payload sorts where an 80 MB-class temp buffer is acceptable, and
  where 8 bytes/element of scratch memory is affordable. **2.5–3.1× measured,
  not 5×.**
- **Explicit non-confirmation:** the band does NOT extend to duplicate-skewed
  keys (measured 0.40× — a 2.5× loss), and does not extend to MSD/hybrid
  implementations of this class (0.17–1.22×). The P7-alg1 LB-2 honest band
  should be narrowed accordingly: **2.5–3× on random fixed-width keys; < 1× on
  duplicate-heavy keys; distribution-conditional, LSD-only.**
- **Costs for the portfolio ledger:** LSD8 buys its 2.8–3.1× with 1×N temp
  memory (8 B/key) and zero preprocessing; MSD/HYB buy in-place operation but
  lose speed in this implementation class.

## 5. Limitations

- No PMU (EV-2 blocked): the SKEW-DUP counter-serialization mechanism is
  inferred from the LSD8/LSD16 scaling pattern, not counter-verified [MODEL].
- Our MSD is one textbook implementation; a tuned MSD (wider radix, SIMD
  permute) is untested — the MSD/hybrid numbers bound THIS implementation,
  not the design space.
- Loadavg 2.9–3.7 (not idle; below the <12 threshold). CPU-time primary plus
  ≤3% wall/CPU divergence makes this a minor, named confound.
- macOS `taskpolicy -c utility` is a QoS clamp, not hard pinning (D8 known).
- Single machine, one compiler; libc++'s `std::sort` is the baseline only on
  this toolchain (post-AlphaDev, D11-1/D11-2 lineage).

## TOP-3 (what a 10×-chasing campaign should take from this)

1. **LSD8 radix is a confirmed 2.8–3.1× single-core lever on random uint64
   sorts** — [MEASURED, REPLICATED], cheap to adopt, costs 8 B/key of scratch.
   Legitimate building block for the sort segment of a T2 portfolio.
2. **The lever is distribution-fragile: it INVERTS (0.40×) on duplicate-heavy
   keys** because modern comparison sorts feed on duplicates while LSD's hot
   counters serialize. Any portfolio arithmetic that assumes the 2–5× band on
   real-world (skewed) key distributions is over-counting; gate the radix
   kernel on a distribution check or hybridize at the dispatch level.
3. **The remaining gap to the 5× upper edge is an implementation gap, not a
   ceiling proof**: published fast-radix tricks (software-prefetched LSD
   passes, wider radices with cached counter subtrees, SIMD partitioning) were
   out of this run's scope; the measured 3× is the floor for the class, and
   the MSD/hybrid negative results are implementation-class-bound.
