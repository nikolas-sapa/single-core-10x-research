# E-RADIX — PRE-REGISTRATION (stated before any measurement)

**Runner:** P7-X-RADIX (Phase 7 experiment engineer). **Mission:** falsify the
radix-sort claim of P7-alg1 LB-2 — "radix/integer sorting walks around the
comparison wall; honest band 2–5× on sort-heavy fixed-width-key workloads vs a
FAIR baseline" — on the campaign sort anchor (uint64 keys), random AND skewed
distributions, against `std::sort` (libc++, post-AlphaDev, D11-1/D11-2) — NOT
a strawman `qsort`.

This file is written BEFORE the harness is built and before any timing number
exists. It fixes the decision rule so the verdict cannot be fitted post hoc.

## Design point (fixed before measurement)

- Keys: `uint64_t`, the campaign sort anchor width (D6-algo2-3 falsifier used
  10^7 int64; P7-alg1 LB-2 names fixed-width integer keys). No satellite
  payload (key-only sort; the sort-anchor shape).
- Sizes: primary N = 10^7 (80 MB of keys ⇒ DRAM regime, above M3's 16 MB L2).
  Secondary N = 10^6 (8 MB ⇒ L2-boundary regime) for the size-sensitivity
  check.
- Distributions (all generated with splitmix64, campaign seed, fixed per
  session):
  - **RANDOM**: i.i.d. uniform uint64 (full 64-bit space).
  - **SKEW-DUP** (primary skewed): 90% of keys drawn uniformly from a fixed
    pool of 2^12 distinct u64 values, 10% uniform u64. Heavy duplicates +
    clustered low bytes: stresses MSD recursion balance and counting-sort
    occupancy.
  - **RANGE32** (secondary/sensitivity, declared now): keys uniform in
    [0, 2^32) — top 4 bytes constant. Adversarial for MSD (4 wasted passes),
    neutral for LSD. Reported, not part of the primary decision cell.
- Arms (each a separate `noinline` function, same input, same output contract
  = sorted ascending in the original buffer):
  - **STD**  — `std::sort` (libc++), the FAIR baseline. Same translation unit,
    same flags.
  - **LSD8** — LSD radix, 8 passes × 8-bit digits, 256 u32 counters. Not
    in-place: permute passes ping-pong between the input buffer and a temp
    buffer of N keys; if the final sorted data lands in the temp buffer, a
    final copy-back is INSIDE the timed region (both arms must deliver sorted
    data in the original buffer — fairness rule fixed now).
  - **LSD16** — LSD radix, 4 passes × 16-bit digits, 65536 u32 counters
    (256 KB of counters — larger than L1; declared now, cost counted where it
    lands). Same copy-back rule.
  - **MSD**  — MSB radix (American-flag style, in-place, byte 7 → byte 0),
    per-bucket counts, skip empty buckets, skip all-in-one-bucket levels;
    recursion proceeds until 1 byte remains, final byte placed by the same
    counting/permutation pass (no comparison sort at the bottom).
  - **HYB**  — the requested hybrid: MSD radix for large subarrays, plain
    insertion sort below a cutoff C. C is tuned ONCE on a tuning seed (seed
    T ≠ any measurement seed) over C ∈ {16, 32, 64, 128} at N = 10^6,
    distribution RANDOM; the winner is frozen and used for ALL measurement
    cells. All four C values are reported in the tuning table; the tuning run
    happens BEFORE session A and its choice is recorded here in the results
    header, not chosen after seeing session-A data.
- No key preprocessing is required (unsigned keys, big-endian-relevant bytes
  already in memory order for the MSD pass). Preprocessing cost of every arm
  is declared 0 passes; any arm that needed a transform (e.g. sign flip for
  signed keys) would have to pay it inside the timed region — none does.
- Temp memory, declared now: LSD8 = 1×N×8 B extra + 1 KB counters; LSD16 =
  1×N×8 B extra + 256 KB counters; MSD/HYB = O(depth) stacks only
  (≤ 256×4 B per level, depth ≤ 8) — in-place. Reported per arm in the
  results.

## Decision rule (fixed before measurement)

Primary metric: CPU time (CLOCK_PROCESS_CPUTIME_ID), ns/key; wall
(CLOCK_MONOTONIC) recorded secondary. Primary cell: RANDOM @ N=10^7.
Paired per-rep ratios (same rep index, same session): ratio_i =
t_STD,i / t_arm,i; report geomean ratio and 95% CI in log space
(t-distribution, df = reps−1).

- **IN-BAND CONFIRMED** iff geomean ratio ≥ 2.0 with the 95% CI lower bound
  > 2.0 on the primary cell, AND the direction replicates (point estimate
  ≥ 2.0) in the independent confirmation session (different seed ⇒ different
  keys).
- **ABOVE-BAND** iff geomean ratio > 5.0 with CI lower bound > 5.0, same
  replication requirement.
- **BELOW-BAND / KILL** iff geomean ratio < 2.0 on the primary cell, or the
  CI includes 1.0. (This also fires P7-alg1 LB-2's own kill rule, <1.5×.)
- **GRAY** otherwise: point estimate ≥ 2.0 but CI straddles 2.0, or
  replication fails in direction. Reported as "not established at this
  design point"; burden of proof stays with the claim.
- The band verdict is stated ONLY for the primary cell. SKEW-DUP, RANGE32 and
  N=10^6 results are reported as measured context with their own CIs and are
  explicitly NOT allowed to move the band verdict (no cherry-picking the best
  cell post hoc).
- Best-of-family rule, fixed now: the band verdict uses the BEST of
  {LSD8, LSD16, MSD, HYB} on the primary cell — the claim being tested is
  "some radix variant lands in 2–5×", not one specific variant. Per-arm
  results are all reported.

## Correctness gate (fail-closed)

- Verify mode, before any timed data: for every (arm × distribution × N),
  run the arm and compare the full output array ELEMENT-WISE against the
  oracle output (`std::sort` on an identical copy). Any mismatch ⇒ exit 1,
  no timing collected. Additionally each arm checks monotonicity and a
  sum⊕xor checksum of its own output every timed rep.
- Run mode takes the expected (sum, xor, first, last) 4-tuple as argv; every
  timed rep is checked; any mismatch prints `sink_fail` and exits 2 (timing
  discarded downstream). Expected values come from the verify-mode oracle
  run, not from the timed arms.

## Protocol (fixed before measurement)

- `taskpolicy -c utility` per process (D8/EV-1 clamp; macOS has no hard
  pinning — named confound). One thread, no atomics.
- Compile: Apple clang++, `-O2 -flto -std=c++17`, same flags for STD and all
  radix arms (single translation unit). Compiler version recorded.
- Sessions: **A (primary)** 9 timed reps per (arm × dist × N) after 2 untimed
  warm reps; **B (confirmation)** 7 timed reps, different seed. Total ≥ 7
  reps × 2 sessions as required.
- Cold: 256 MB scrub before EVERY timed config run (isolation between
  configs, not just reps). Fresh input copy per rep via `memcpy` OUTSIDE the
  timed region (every arm sorts the same unsorted bytes).
- Loadavg recorded per launch; quiet-machine threshold < 12 (c2 convention).
- Per-rep circular-rotation of arm execution order (stride coprime with arm
  count) to cancel order/drift artifacts.
- No Sattolo requirement: no permutation cycle is walked (input shuffles are
  Fisher-Yates placement only); the Sattolo single-cycle check does not apply
  and is not faked.
- No git commands. Raw data → `phase7/raw/e_radix_*.csv`. Report → exactly
  one file `phase7/reports/P7-X-RADIX.md`. Experiment source →
  `experiments/benchmarks/e_radix.c` (+ build script).
