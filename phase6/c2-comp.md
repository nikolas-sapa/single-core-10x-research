# C2 — Algorithm x Portfolio Composition on a KV Point Lookup: Perfect-Hash Probe Deletion vs the Measured CSR+SIMD+Batch Portfolio

**Worker:** C2 (Phase 6 wave-3 composition lane; the algorithm-×-compiler composition
experiment).
**Date:** 2027-01-01. **Evidence class:** MEASURED, T1 (one workload, one machine,
one program; primary run quiet-machine, protocol-consistent with c1 — see §3).
**Status: COMPLETE.** No git commands used.

## 0. The choice, and why not the other candidate

Two mechanisms were on offer:

1. **Fenwick / incremental-maintenance transformation** (d6-algo3 entry 5, the
   incremental-maintenance ladder).
2. **Perfect-hash probe deletion** (d7-data3 entry 7, D3-7): when the key domain
   is known and dense, the probe is *deleted* — `val = ph[key]` directly, no
   hash, no probe loop, no collision code (the DuckDB
   `PhysicalPerfectHashAggregate` mechanism, DuckDB 2022 + MPHF wave).

**Picked #2.** Reasons: (a) it is *native* to a KV point lookup — the Fenwick
ladder replaces recompute-in-loop *aggregate* patterns, which a point lookup
does not contain; pricing it here would have meant bolting a synthetic
prefix-sum segment onto the workload, i.e. measuring a pattern the workload
doesn't have (the exact trap d6-algo3-5's own falsifier warns about: "kill if
the pattern share <2% of suite time"); (b) the direct-index table is ~30 lines
of C on the c1_ladder.c harness pattern — the whole new mechanism fits the
150-line budget with the harness largely shared; (c) it is the exact falsifier
d7-data3 staged ("keys drawn from a known domain, {hash table, direct-index
perfect table}"), never run. The Fenwick composition on an update-heavy KV
workload (maintaining aggregates over value mutations) remains open — §7.

## 1. What was run

**Harness:** `experiments/benchmarks/c2_comp.c` (new; c1_ladder.c KV pattern —
same table family, sizes, seed 88172645463325252, sink discipline, 256 MB
cold scrub, per-rep order rotation). Build: `cc -O2 -arch arm64 -o c2_comp
c2_comp.c`.

**Workload:** open-addressing linear-probe u32→u32 point lookup, 2^22 slots,
**2^21 keys drawn from a KNOWN DENSE DOMAIN [0, 2^22)** (the mechanism's stated
precondition — this predicate is what the experiment prices), 2^21 probes,
exact 25% hits, misses also in-domain. The hash arms see the *same* keys,
probes and hits — the baseline is not handicapped by the domain knowledge;
what is measured is the value of *exploiting* it.

**One program, six arms, identical logical work per arm:**

| Arm | What it is | Class |
|---|---|---|
| A | hash table AoS, scalar | baseline (c1 anchor) |
| B | hash table SoA, scalar | layout step |
| C | B + NEON SIMD vector compare | layout-unlocks-SIMD step |
| D | C + batch-32 staging + prefetch | latency-hider class (Law-2 max check) |
| E | **perfect hash direct index, scalar** | **the new algorithm (probe deletion)** |
| F | E + batch-32 prefetch staging | **redundancy test: does latency hiding still pay after deletion?** |

## 2. Verification standard (and what it caught)

- **Sinks:** value-sum + hit-count must be identical across all 6 arms. All
  three runs printed `SINKS OK sum=1390882729966931 hits=524288/2097152
  (all 6 arms identical)`.
- **The gate failed closed twice during bring-up — both real, logged as
  provenance:**
  1. The original sink packed hits as `sum ^ (hits << 32)` — but the value
     sum reaches 2^53 and overlaps the hits field, corrupting the extracted
     count (the workload was fine; the *check* was broken — an equality check
     whose operand extraction is wrong is not a check). Fixed: hits passed by
     pointer, sum returned plain, both compared separately.
  2. A build-ordering bug: hash tables were built from one key set while
     `inskeys` was overwritten with dense-domain keys — arms would have probed
     disjoint key spaces. Caught by the hits gate (848128 ≠ 524288) before any
     timing was recorded.
- **Hits gate:** `hits == NPROBE/4` exactly, guarding a can't-fail sink
  equality (c1's lesson, re-applied).
- **Repetitions:** 7 per cache state in the primary run (c1 protocol); 21 in
  the archived loaded runs. Warm = data resident. Cold = 256 MB scrub before
  every timed rep. Variant order rotated per rep (D8 drift rule).
- **Build cost:** perfect-table build 2.9–52 ms one-time (untimed, same
  convention as c1's CSR build; ≈1–2 probe-passes of work — amortized to ≈0
  in the read-heavy regime this workload models).
- **Purity:** one thread; no random-permutation chase (the ρ-cycle/Sattolo
  issue does not apply; dense-domain selection is a partial Fisher-Yates
  *selection* shuffle, not a chase).

## 3. Environment, and the load confound that shaped the protocol

Apple M3, macOS 27.0.1 (26A434), Apple clang 21.0.0, `-O2 -arch arm64`,
`taskpolicy -c utility` (D8/EV-1 clamp; macOS has no hard pinning — named
confound). No thermal throttling recorded.

A concurrent LLVM/Polygeist build (the E3.0 census workstream,
`~/p5build/psrc-build`) ran at load average 32–51 on 8 cores for most of the
session. Two earlier runs landed inside that window (IQR 40–160%, per-cell
spreads up to 10×, and one 581 ms outlier) — **archived, not used for
conclusions** (`c2_comp_runs.csv` utility n=7, `c2_comp_runs21.csv` default
QoS n=21; at default QoS the spread was ≤1.2× per cell — measured, not
assumed). A background watcher polled the load average; when it dropped below
12 the **primary run** executed under the c1 protocol (`taskpolicy -c
utility`, 7 reps): per-cell IQR 1.6–15%. All three runs agree on the sign of
every verdict; only the primary run's magnitudes are booked.

Absolute-time note (bench.c header rule): cross-run absolute comparison is
void. For orientation only — this run's A arm (18.7 ms warm) is ~2.6× faster
than c1's recorded A (49 ms); plausible causes: this harness is KV-only
(c1's process also held the BFS structures live) and the key stream differs
(dense domain). Only intra-run ratios below are valid.

## 4. Results (primary, quiet run)

Raw: `phase5/raw/c2_comp_quiet.csv` (primary), `c2_comp_sinks_quiet.txt`,
plus archived `c2_comp_runs.csv`, `c2_comp_runs21.csv`,
`c2_comp_summary.csv`, `c2_comp_ratios.csv` (paired statistics for all runs).

Per-cell ms (mean / median / min; IQR% on median):

| Arm | warm | cold |
|---|---|---|
| A hash AoS scalar | 18.74 / 18.77 / 18.29 (1.6%) | 18.57 / 18.57 / 18.05 (2.1%) |
| B hash SoA scalar | 17.59 / 17.55 / 17.24 (2.9%) | 17.44 / 17.39 / 17.06 (2.8%) |
| C SoA + SIMD | 19.45 / 19.30 / 18.81 (2.2%) | 19.99 / 19.93 / 19.01 (4.7%) |
| D C + batch32 + prefetch | 20.12 / 20.04 / 18.83 (6.8%) | 21.77 / 21.55 / 20.51 (4.2%) |
| **E perfect direct index** | **4.40 / 4.33 / 4.04 (15.4%)** | **4.51 / 4.32 / 4.22 (11.6%)** |
| F E + batch32 | 4.49 / 4.07 / 2.84 (70%) | 6.44 / 6.26 / 5.85 (15.8%) |

Ladder readout (paired per-rep ratios, geomean over 7 reps; full range in
brackets — with IQR ≤ 7% on the hash arms these are tight):

| Quantity | warm | cold |
|---|---|---|
| layout (A/B) | 1.07 [1.06,1.07] | 1.07 [1.06,1.08] |
| SIMD after layout (B/C) | **0.90 [0.87,0.92]** | **0.87 [0.82,0.90]** |
| batch marginal (C/D) | 0.97 [0.94,1.00] | 0.92 [0.91,0.93] |
| portfolio core (A/C) | 0.96 | 0.93 |
| best portfolio incl. batch (A/D) | 0.93 | 0.85 |
| **PH marginal on portfolio core (C/E)** | **4.43 [4.12,4.69]** | **4.45 [4.13,4.64]** |
| **PH marginal on FULL portfolio (D/E)** | **4.58 [4.31,4.78]** | **4.84 [4.56,5.03]** |
| **batch on top of PH (F/E)** | **0.98 [0.70,1.25]** | **1.43 [1.39,1.47] — batch LOSES** |
| PH+batch vs portfolio+batch (F/D) | 0.21 | 0.30 |
| **TOTAL baseline → PH (A/E)** | **4.27 [3.98,4.56]** | **4.14 [3.56,4.32]** |

## 5. The verdicts

### 5.1 The new mechanism adds a DISTINCT multiplier — it is NOT bottleneck-redundant with batch

Phase-4 Law 2 says same-bottleneck techniques compose with max(), never
product. The question posed: is probe deletion in the same bottleneck class as
batch (dependent-load latency hiding), and therefore capped at max()?

**Answer: no — measured three ways, all in one program on the same reps:**

1. **The marginal of probe deletion ON TOP of the full portfolio is 4.58×
   (warm) / 4.84× (cold), paired geomean, every rep > 4.3×.** If probe
   deletion were redundant with the batch lever in D, its marginal on D would
   be ≈1.0×. It is ~4.6×. A distinct multiplier, measured.
2. **The converse composition is ≤ neutral: batch on top of probe deletion
   (F) is 0.98× warm / 1.43× SLOWER cold than probe deletion alone (E).**
   Once the probe is deleted there is no dependent chain left to hide — the
   staging loop and 32 prefetches per block buy nothing (warm) or cost ~30%
   (cold), against loads the OoO core already has in flight. Latency hiding
   is *subsumed* by work deletion, never additive with it. (Warm F's one
   outlier rep at 0.70× shows the prefetch pipeline occasionally pays when
   perfectly scheduled — noise-level, never a portfolio term.)
3. **Even with batch applied to BOTH sides (F vs D), probe deletion wins
   3.3–4.8×.** The mechanism is strictly dominant in the same-bottleneck
   class — it does not join the max() set; it *removes the set*.

**Law-2 reading for the portfolio rulebook:** probe deletion is a
**work-deletion / representation-class mechanism (Law 3), not a latency-hider
(Law 2)**. It changes the *work* (deletes hash compute + probe loop +
collision branches), so it composes multiplicatively in the forward direction
(portfolio → +PH) — the same argument class as the CSR conversion itself
(c5's 9.27× step) — and is ≤ neutral in the reverse direction (PH → +batch).
The saturation-cancellation law caps latency-hiders *against each other*; it
says nothing about mechanisms that delete the dependent structure the hiders
exist to hide. Measured: composition with batch is anti-additive in one
direction (batch on PH: −2% to −30%) and strongly positive in the other (PH
on the batch-laden portfolio: 4.6×).

### 5.2 The composed multiplier

On THIS program, this run (all six stages, same data, same reps, quiet
machine):

- **Baseline → portfolio (A→max(C,D)): 0.93–0.96× — the measured
  layout+SIMD+batch portfolio does not pay on this workload.** Layout
  contributes 1.07×, SIMD after layout is a *negative* 0.87–0.90×, batch a
  negative 0.92–0.97×. The composition *ordering* (layout before SIMD, SIMD
  never alone, at most one latency-hider) still holds — every step matches
  the laws' predictions in sign — but on this KV shape (dense domain, LF 0.5,
  ~9 ns/probe ≈ L2/SLC-resident regime) the portfolio's multipliers are all
  ≈1.0×. This is c1's own Law-1 amendment (the interaction coefficient scales
  with the vectorizable fraction of the post-layout loop) taken to its KV
  endpoint: at LF 0.5 nearly every probe terminates within the first 4 slots,
  the vector pre-scan does strictly more work than the scalar walk it
  replaces, and the double-resolve overhead is visible.
- **Portfolio → portfolio+PH (D→E): 4.58× warm / 4.84× cold.**
- **TOTAL baseline → PH (A→E): 4.27× warm / 4.14× cold paired geomean; tight
  ranges [3.98,4.56] / [3.56,4.32]; mean-based 4.3×/4.2×.**

So the honest composed statement on this workload: **the entire measured
composition gain comes from the algorithmic mechanism, not the measured
microarchitectural portfolio** — 4.1–4.3× total, of which ~4.6× is the PH
marginal on top of the portfolio and the portfolio itself contributes ≈0.9×.
Cross-check against the d7-data3 D3-7 prediction (2–4× on the lookup
segment, MODEL from DuckDB's threshold design): **measured and exceeded at
the top of the band, on top of an already-optimized portfolio.**

Caveat carried from the archived loaded runs: under heavy external load the
same program measured A→E at 2.3–3.6× (paired) — the load's direction of bias
was not predictable ex ante (it compressed E's advantage there, contrary to
this observer's ex-ante guess, by destroying the hash arms' cache residency
more than E's leaner 16 MB footprint). The quiet run supersedes it.

### 5.3 The workload predicate is the finding's boundary (d6-algo3-8's three-test rule)

The mechanism requires: key domain known, dense, static (build-time). It is
exact (sinks prove identical outputs), and the deleted work (the probe) is
the dominant cost, so tests (i)/(iii) pass. Its boundary is the *domain*
predicate: unpredictable wide-domain keys (the campaign's W2 join) get
nothing. On qualifying segments the mechanism also carries a footprint
channel (16 MB perfect table vs 32 MB hash tables ≈ 2× residency headroom) —
part of the measured gain, consistent with d7-data3's footprint-channel
framing; a D=2^24 control would isolate it (§7).

## 6. Confirmation runs (all archived, all sign-consistent)

| Run | Conditions | A/E | D/E | F/E |
|---|---|---|---|---|
| **quiet (PRIMARY)** | utility QoS, load < 12, n=7, IQR ≤ 15% | 4.27 / 4.14 | 4.58 / 4.84 | 0.98 / 1.43 |
| loaded n=21 | default QoS, load 32–51 | 2.32 / 2.75 | 3.21 / 3.60 | 1.49 / 1.47 |
| loaded n=7 | utility QoS, load ~32 | 3.06 / 3.70 | 3.85 / 3.16 | 1.91 / 1.54 |

(warm / cold, paired geomeans). Every verdict (PH ≫ portfolio marginal;
batch ≤ neutral on PH; batch ≤ 1.0 on the portfolio) holds in all three runs
and both cache states.

## 7. Honest caveats and follow-ups

- **The SIMD-step flip is real, not load noise (quiet run 0.87–0.90× vs c1's
  1.36–1.42×), and is an amendment candidate for Law 1's KV coefficient.**
  Leading explanation: regime + workload shape. This run is ~L2/SLC-resident
  (~9 ns/probe) where SIMD's miss-hiding value is small and its extra
  instructions bill fully; c1's KV measured in a slower regime (~23 ns/probe)
  where the vector scan's miss-batching paid. The *ordering rule* (layout
  first; SIMD alone ≈ neutral-or-worse; here SIMD even after layout is
  negative at LF 0.5) is unchanged. c1 already amended Law 1's coefficient to
  be fraction-of-loop-dependent; this extends it: **on KV point lookups the
  SIMD-after-layout step can be ≤ 1.0×, and the KV portfolio's honest value
  is layout-only (~1.07×) until the DRAM regime is reached.**
- **The portfolio measured ≈0.9–1.1× on THIS workload — do not read this as a
  refutation of c1/c5.** Different regime (L2-resident vs DRAM), different
  table family detail (dense domain), and c1's own numbers already showed the
  KV portfolio at only 1.6–1.8×. The composition *laws* are what this run
  tests and confirms (ordering, ≤1 latency-hider, representation class
  separate); the *coefficients* are workload- and regime-dependent — which is
  exactly Law 2's own "re-measure after every composition step" rule.
- **T1:** one workload family, one machine, one compiler. The Law-2
  "deletes-the-class" extension needs a second workload before it amends the
  rulebook (candidate: BFS with a perfect-hash visited-set on dense vertex
  IDs — same shape, trivially portable).
- **Static-domain predicate:** dynamic inserts/deletes would need re-fill
  (~1–2 probe passes) or an overflow table — that is exactly where the
  Fenwick/incremental-maintenance composition (d6-algo3-5) would re-enter;
  follow-up: update-heavy KV workload, {PH+rebuild, PH+overflow,
  Fenwick-class maintenance}.
- Footprint-channel isolation (D=2^24 control) queued; EV-2 PMU accounting of
  E's remaining 1/4.3 of cycles queued.

## 8. Provenance

- Harness: `experiments/benchmarks/c2_comp.c` (binary `c2_comp` left in tree,
  uncommitted). No git commands used.
- Raw data: `phase5/raw/c2_comp_quiet.csv` + `c2_comp_sinks_quiet.txt`
  (primary); `c2_comp_runs.csv`, `c2_comp_runs21.csv`, `c2_comp_sinks.txt`,
  `c2_comp_sinks21.txt` (archived, load-confounded); `c2_comp_summary.csv`,
  `c2_comp_ratios.csv` (paired statistics, all runs).
- Prior conclusions untouched; this file is an append-only amendment record.
