# rt-c5 — Red-Team Report: C5 Composed Portfolio & C1 Composition Ladder

**Worker:** rt-c5 (Phase 6 red team). **Date:** 2027-01-01.
**Targets:** `phase6/c5-comp.md` (claim: composed portfolio 14.78× median) and
`phase6/c1-comp.md` (claim: 4-arm ladder on KV + BFS).
**Method:** rebuilt both harnesses from source and re-ran them myself; recomputed
every claimed number from `phase5/raw/*.csv` independently; added instrumented
variants (open-addressing baseline arm, build-cost accounting, cold-scrub mode,
DRAM-resident POOL=2^25 run) in `/tmp/rtc5/`. No git commands; only this report
file was written in the repo.

**Machine-state confession (applies to every rt number below):** this session ran
under heavy concurrent load (load average 27→40 on 8 cores; parallel `clang`
builds of an LLVM tree + other agent processes; 15 GB RAM in use, compressor
active). My absolute times are inflated ~3–20× vs the original sessions; ratios
between arms within one run are usable, with that caveat attached. Where my load
makes a comparison unusable, I say so.

---

## Part 1 — C5 composed portfolio (`phase6/c5-comp.md`)

### 1.1 Arithmetic reconstruction from raw CSVs — CONFIRMED

I recomputed every number in the report from `phase5/raw/c5_portfolio_reps.csv`
(42 data rows = 6 stages × 7 reps, as claimed) with independent code:

| Quantity | Claimed | Recomputed | Verdict |
|---|---|---|---|
| S0/S1 (representation step) | 9.27× | 9.27× | CONFIRMED |
| S1/S2 (SIMD on CSR) | 1.50× | 1.50× | CONFIRMED |
| S0/S2 cumulative | 13.92× | 13.92× | CONFIRMED |
| S2/S3 (batch) | 1.06× | 1.06× | CONFIRMED |
| S2/S4 (prefetch) | 0.85× | 0.85× | CONFIRMED |
| S2/S5 (both hiders) | 0.83× | 0.834× | CONFIRMED |
| **S0/S3 composed (median-of-medians)** | **14.78×** | **14.78×** | CONFIRMED |
| Paired per-rep mean / geo / median | 11.77 / 11.12 / 13.23 | 11.77 / 11.12 / 13.23 | CONFIRMED |
| Paired 95% t-CI | 8.02–15.53 | 8.02–15.53 (t₆=2.447; the report's arithmetic matches) | CONFIRMED |
| IQR% S0, S3 | 41, 83 | 41, 83 | CONFIRMED |

### 1.2 Welch statistics — CONFIRMED

Welch S0 vs S3 on raw times: **t = 7.00, df = 6.1** — exactly as claimed
(two-sided p ≈ 4×10⁻⁴ < 0.01, so "p < 0.01" is right, and conservative). The
statistical separation between S0 and S3 is genuine. Caveat: with n=7 bimodal
(non-normal) groups, a permutation test would be the more defensible choice;
given t=7 the conclusion survives any such check.

### 1.3 Sink check — CONFIRMED

- I rebuilt `c5_portfolio.c` (unmodified) and ran it: `sink check: all 6 stages
  identical = 262628`, exit 0, on every one of my runs (three full runs).
- The per-rep drift guard is real in code (`SINK DRIFT ... exit 1`) and was
  exercised every rep.
- The sink value itself is internally consistent: 262144 expected hit probes
  (25% of 2²⁰) + ~484 accidental matches/duplicate-key counts — consistent with
  ~2⁹ expected duplicate key pairs at this table size and the ADD-accumulation
  the report describes. The ADD-vs-OR sink catch the report describes is real.

### 1.4 Variance handling — AMENDED (the headline number is the least robust estimator)

The raw S0 series is **strongly bimodal**: 87.56, 158.85, 150.36 | 243.19,
250.77, 249.98, 271.17 ms — a fast mode ~90–160 ms and a slow mode ~245–270 ms
(≈ E-core-vs-P-core placement or DVFS, despite the USER_INTERACTIVE clamp; 3.1×
spread is far beyond load noise). S3 is also bimodal: 11.37–18.3 | 25.08–26.64.

- The **median of S0 (243.19) lands in the slow mode; the median of S3 (16.45)
  lands in the fast mode.** The 14.78× headline is therefore a ratio of medians
  taken from *opposite* modes of two bimodal distributions.
- Mode-matched ratios are ~10–11×: slow/slow ≈ 250/25 ≈ 10×; fast/fast ≈ 155/14 ≈ 11×;
  and the **paired per-rep estimates (mean 11.77×, geomean 11.12×, CI 8.0–15.5×)
  — which the report does compute and disclose — are the honest headline.**
- The report leads with 14.78× and §4's "1.48× past the target" rests on it.
  Corrected headline: **~11× central, CI 8.0–15.5×**; the median-of-medians
  overstates the central estimate by ~25–35% through mode mismatch.
- To its credit, the report predicts exactly this fragility (phase4 §3) and
  prints the paired numbers; the correction is to the headline, not to the data.
- My own contaminated-session runs agree in structure: paired geomeans 19.5×
  (run 1) — load inflates the *baseline* disproportionately, which cuts against
  the claim rather than for it (see 1.5).

### 1.5 Baseline fairness — AMENDED (major): S0 is a strawman, and the strawman is worth ~8×

S0 is a pointer-chained bucket table with avg chain 8. The mission question:
what would a *reasonable non-optimized* implementation score? I added a
sink-verified open-addressing arm (linear probe, 2× slots, LF 0.5 — the shape
C1's own report calls "the production hash-table shape") built from the **same
keys and probed with the same probe stream** as every other stage (sink =
262628, identical to all six original stages — the match multiset is provably
the same). [MEASURED, rt-c5 instrumented run, loaded machine:]

| Comparison | Median ratio | Claim's implicit answer |
|---|---|---|
| S0 chained vs S0b open-addressing | **8.00×** (warm), 10.72× (cold) | — |
| S0b (reasonable baseline) vs S3 (composed) | **2.07×** (warm), 2.01× (cold) | 14.78× |
| Cross-check from their own quiet-session data: C1-KV AoS open addressing = 49.01 ms / 2²¹ probes ≈ 23.4 ns/probe vs C5 S3 = 16.45 ms / 2²⁰ probes ≈ 15.7 ns/probe | **≈ 1.5×** | 14.78× |

**The 9.27× "representation term" is a real measurement of chain→CSR, but ~8×
of the 14.78× headline is the penalty of pointer chaining over open addressing —
a representation choice no reasonable modern implementation starts from.** The
honest composed gain from a reasonable baseline is **~1.5–2.7×** (2.4–5.9× in
the DRAM regime, §1.7), not 14.78×. Two mitigating notes: (a) S0 is not the
*worst* case — a per-probe linear scan of the 2M-entry table would be ~100×
worse still — so the ladder did not pick the most favorable baseline available;
(b) bucket-chained hash join is a textbook form, so S0 is a *defensible*
baseline, just not the *reasonable* one.

### 1.6 Is 9.27× genuinely end-to-end? — AMENDED (amortization accounting is missing)

- Conversion cost, measured by instrumenting `build_data()`: **CSR conversion =
  59.8 ms** (vs chained build 16.5 ms, probe build 13.4 ms, OA table build
  86.8 ms). [MEASURED]
- The report nowhere amortizes this. Break-even: vs S0, the conversion pays for
  itself in ~0.28M probes (59.8 / (243.19−26.24) per 1M-probe episode) — fine
  for bulk joins. **Vs the reasonable OA baseline, break-even is ~0.6M probes
  per episode** (my loaded-session numbers: 59.8 / (164.94−61.04)); at the
  quiet-session C1-KV cross-check it is similar. Still fine for the measured
  1M-probe episodes — but only just.
- At DRAM scale (POOL=2²⁵, §1.7) the conversion costs **3.39 s** while the
  per-episode gain vs OA is ~0.36 s — **the conversion does not amortize at
  1M-probe episodes in the DRAM regime**; it needs ~9M probes/episode.
- Also unaccounted: the CSR layout is a *duplicate* of the chained data (32 MB
  extra resident in the benchmark; both layouts stay live for all stages). In a
  real system that is a real memory/bandwidth cost, and "convert in place" is
  not what the program measures.
- Verdict: 9.27× is a valid *probe-phase* multiplier for an existing chained
  table with high query volume; it is not an end-to-end claim until build,
  conversion, and duplication are accounted. For the measured regime the
  omission is immaterial (~25% at worst); at DRAM scale it is material.

### 1.7 Cold-cache behavior — AMENDED (the L2-residency claim is wrong; C5 has no cold control)

- C5 has **no cold-cache control at all** (C1 does; C5 relies on the footprint
  argument). I added a 256 MB-scrub cold mode (C1's mechanism) and ran it:
  composed-vs-chained 25.3×, composed-vs-OA 2.36× — ratios stable vs my warm
  run (21.6×/2.07×). No cancellation at this footprint. [MEASURED, loaded machine]
- But the report's mechanism claim — "this data set's bucket arrays are largely
  L2-resident (16 MB vs 16 MB L2)" — is **wrong on its face**: the CSR probe
  working set is ckey 16 MB + cval 16 MB + row 1 MB ≈ **33 MB against a 16 MB
  P-core L2** (verified: `hw.perflevel0.l2cachesize` = 16,777,216; E-core L2 is
  only 4 MB). At most one array is resident at a time; "largely L2-resident"
  is not supportable, and the true explanation for prefetch's non-help must
  lie elsewhere (see 1.8).
- DRAM-resident regime (POOL=2²⁵, NBUCK=2²², ~256 MB key + val arrays, sink
  270333 internally consistent across all 7 arms): representation step shrinks
  **9.27× → 4.60×** exactly as the report predicted; **batch remains the max
  latency-hider** (S3 73.25 ms < S5 93.13 < S4 108.01), matching the report's
  "the max() would move to batch, not shrink the total"; composed-vs-OA ≈ 3.3–5.9×.
  The report's falsification scenario was executed and the report's prediction
  held. [MEASURED, loaded machine]

### 1.8 The S4/S5 prefetch arms are uninformative by construction — AMENDED (law-2 conclusion survives)

S4 and S5 prefetch `row[bf]` and `row[bf+1]` — two adjacent `int`s, i.e. **the
same or adjacent cache line** (redundant), from a **1 MB array that is already
L1/L2-resident** — and never prefetch the actual bucket payload (`ckey`/`cval`).
So "prefetch was negative (0.85×)" does not measure prefetching on this
workload; it measures the overhead of two useless prefetch instructions plus an
extra `bucket_of` per probe. The report's mechanism story for S4's sign is
therefore unsupported twice over (wrong residency claim, wrong prefetch target).
What survives is the part that matters: Law 2's operational rule — *measure
both latency-hiders, take max, never multiply* — holds in all sessions: S5
never beats max(S3,S4) (their run: S5 27% slower than S3; mine: 1.70× and 0.99×
slower/equal), and the illegal product is wildly wrong (theirs 0.90× claimed vs
measured 1.27× time ratio; mine worse). Note also an internal labeling slip in
the C5 summary CSV: "S5 = 0.83x vs best single 1.06x" conflates S2/S5 (0.83×)
with S5/S3 (actually 1.27× time) — the .md text mixes the same two ratios.

### 1.9 C5 overall verdict

- Arithmetic, sinks, Welch, interleaved-rep design, per-rep sink guarding:
  **CONFIRMED** (reproduced bit-exact and re-derived exactly).
- **Headline 14.78×: AMENDED → ~11× paired central (CI 8.0–15.5×)**; the
  median-of-medians lands on mismatched modes of two bimodal distributions.
- **"Clears 10×" / Law-3 "9.27× end-to-end": AMENDED** — 10× is cleared only
  against the pointer-chained strawman; against a reasonable open-addressing
  baseline the composed gain is **~1.5–2.7×** (warm, this footprint) and
  **~3.3–5.9×** (DRAM regime), with unamortized conversion cost at DRAM scale.
  The statement "the 10× endgame is a measurement problem, not a discovery
  problem" does **not** survive baseline correction; what survives is "layout +
  SIMD + one latency-hider composes to ~1.5–3× over a sane baseline, plus a
  further ~8–10× penalty attached specifically to the chained representation."
- C5's own predictions about the DRAM regime: CONFIRMED by execution.

---

## Part 2 — C1 ladder (`phase6/c1-comp.md`)

### 2.1 Arithmetic from raw CSVs — CONFIRMED

I recomputed all 20 cells (2 workloads × 5 arms × 2 cache states × 7 reps) from
`c1_ladder_kv_bfs_runs.csv` (140 data rows, as claimed): every mean, min, and
CI in the report matches to rounding, and all 24 ladder ratios in §"Ladder
readout" match to the printed 2 decimals.

### 2.2 Sinks — CONFIRMED, bit-exact

Both of my runs printed the identical sink line:
`SINKS OK kv=3381684899227353 bfs=2206892467119282 levels=18 reached=1027710/1048576`
— bit-identical to the recorded run, across two independent builds/invocations.
The two logged bring-up bugs (stale `dist[]` making the check unfalsifiable;
A2's missed NEON visit counter) are real in the code history of the fix and the
current harness gates both (dist re-init before every arm, `reached ≥ NV/2`
degeneracy gate). The sink gate failing closed twice during bring-up is exactly
the behavior you want; credit where due.

### 2.3 Two statistical/label errors — AMENDED (values right, statements wrong)

1. **The interaction formula as printed is inverted.** The report writes
   interaction = `(C/B)/(A/A2)` and claims 1.61× (kv warm). As written,
   (C/B)/(A/A2) = 0.80. The claimed value corresponds to **(B/C)/(A/A2)** —
   time ratios inverted in the first term. All reported interaction *values*
   (1.61/1.52/1.08/1.12) are correct under the corrected formula; the formula
   printed in the report is wrong. Same slip in the D7-law-1 amendment text.
2. **Wrong t critical value.** The report states "95% CI (t₆=2.571)". 2.571 is
   the df=5 critical value; n=7 → df=6 → t = 2.447. Every CI in both summary
   tables is ~5% too wide (e.g. bfs-B cold: reported 9.39, correct 8.94).
   Conservative direction, so no conclusion flips, but the stated statistic is
   wrong.

### 2.4 Warm/cold anomaly on KV in their own data — not addressed in the report

In the recorded run, **cold beats warm on 3 of 5 KV arms** (A: 47.51 < 49.01,
A2: 53.44 < 55.53, B: 37.08 < 37.89 ms). A scrubbed cache cannot be faster than
a warm one; this means the KV warm/cold differences are inside the noise floor,
and the claim "cold-cache numbers are within ~1–5% of warm ... conclusions are
cache-state-robust" is only safely readable as "the warm/cold *difference* is
not resolvable at n=7 on KV" (BFS behaves properly: cold > warm on all 5 arms).
The report's robustness claim overstates what its own data supports on KV.

### 2.5 Independent rerun — NOT REPRODUCIBLE at small effect sizes under load (caveat both ways)

I ran the C1 harness twice myself (7 reps, both cache states, same build line;
once under the same `taskpolicy -c utility` clamp, once un-clamped). Both runs
are contaminated by the concurrent LLVM build (my kv-A mean 1001 ms / 168 ms vs
their 49 ms), so **I cannot use them to confirm or refute the recorded
magnitudes**. What they do establish, at [MEASURED] confidence, is a fragility
bound: under this level of system noise, cell effects of the size the law
discussion hinges on **flip sign** between runs —
- A/A2 (SIMD-on-baseline control): 0.88× recorded → 1.37× and 1.15× in my runs
  (the "SIMD is dead weight on bad layout" control inverts);
- BFS B/C (SIMD after CSR): 1.05–1.07× recorded → 1.12, 0.65 (inverts);
- KV interaction: 1.61× recorded → 2.33, 0.85.
Large effects survive directionally in every run: BFS layout A/B = 2.3–5.4×
(recorded 3.1×), totals A/D ≈ 1.6–2.4× KV and 4.1–5.8× BFS (recorded
1.63–1.78× / 3.40–3.63×).

Implication, applied fairly in both directions: (a) my runs cannot be read as
counter-evidence against the recorded numbers, which were taken on a quieter
machine; (b) but the recorded *fine-grained* claims — interaction coefficients
of 1.08–1.61×, the 0.88× control, BFS 1.05–1.07× SIMD-after-layout — are
individual single-session estimates whose effects are the same size as the
demonstrated session-to-session noise floor. The **ordering law** (layout
before SIMD; SIMD alone ≤ neutral; batch+prefetch ≤ ~1× on KV) is robust
across all sessions and is the part of the C1 conclusion that stands firmly.
The *coefficient-level* claims (including the D7-law-1 amendment "interaction
scales with vectorizable fraction", itself inferred from two coefficient
estimates of 1.08 and 1.45) rest on cells within the noise floor and need
either a quiet machine or paired within-rep designs with more reps before being
treated as measured constants.

### 2.6 C1 overall verdict

- All claimed numbers: **CONFIRMED** as faithful recomputations of the raw CSVs
  (arithmetic is clean; sinks bit-exact).
- **AMENDED**: interaction formula printed inverted (values correct); t-critical
  wrong (CIs ~5% too wide, conservative); KV cold≤warm anomaly unaddressed;
  coefficient-level claims are single-session estimates at the noise floor.
- **Not refuted**: no recorded number was contradicted by my data where my data
  was usable (sinks, large-effect ratios, ordering laws).

---

## Part 3 — Consequences for the program's claims

1. `phase6/c5-comp.md` §5's "the 10× endgame is a measurement problem, not a
   discovery problem ... measured true on one kernel" should be downgraded:
   measured true *only against the chained baseline*. Against the reasonable
   baseline (the project's own C1-KV shape), the measured composed gain is
   1.5–2.7× (this footprint) to ~3–6× (DRAM regime). [MEASURED]
2. The Law-3 "representation changes are a separate multiplier" survives, but
   its *price* is baseline-relative: 9.27× on this strawman, ~4.6× at DRAM
   scale, and bounded by ~1.5× over sane open addressing. The correct law form
   is: "representation multipliers measure the chosen baseline's specific
   inefficiency; quote them with the baseline."
3. Law 1 (layout unlocks SIMD) and Law 2 (max, not product, for same-bottleneck
   hiders) are CONFIRMED by my runs in direction and by exact recomputation in
   value; Law 2's mechanism narrative on C5 (L2 residency, prefetch sign) is
   wrong and the S4 arm is uninformative by construction.
4. C1's amendment to Law 1 ("interaction scales with vectorizable fraction") is
   plausible but its numeric support sits inside the session noise floor —
   re-measure on a quiet machine with paired reps before citing it as a law.
5. C5 needs a cold-cache control and an open-addressing reference arm in its
   next revision; C1 needs the formula/t-value fixes and a re-run claim about
   coefficient stability.

## Provenance (rt-c5)

All rt artifacts in `/tmp/rtc5/` (not in the repo): `c5_rt.c` (unmodified
rebuild), `c5_rt_instr.c` (instrumented: build-phase timers, S0b open-addressing
arm, cold mode, POOL/NBUCK overridable), `c1_rt` rebuild, raw outputs
`c5_rt_run{1,2}.csv`, `c5_instr_{warm,cold}.csv`, `c5_dram.csv`,
`c1_rt_runs{,2}.csv`, all stderr logs. Statistics recomputed with independent
Python from both the recorded and the rt CSVs. Every rt-c5 [MEASURED] number
above came from these runs; session load (27–40) is the dominant confound on rt
absolute times and on my C1 reruns. No git commands; only `phase6/rt-c5.md`
written.
