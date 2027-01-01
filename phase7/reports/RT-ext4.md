# RT-ext4 — External Red-Team Review: Statistical & Methodological Integrity of the Measured Experiments

**Reviewer:** RT-ext4 (Phase 7, external; did not produce this research; no affiliation with any Phase 5/6 worker).
**Date:** 2027-01-02.
**Scope:** `phase5/raw/` CSVs for c5_portfolio, c1_ladder, c4_comp, e_imv, e_champ, and the reports claiming statistics from them: `phase6/rt-c5.md`, `phase6/c4-comp.md`, `phase6/e-champ.md` (plus claim sources `phase6/c5-comp.md`, `phase6/c1-comp.md`, `phase6/e-imv.md` read for context).
**Method:** every headline statistic below was recomputed by me from the raw CSVs with independent Python (statistics module; Welch's t via the standard pooled-variance-free formula, Welch–Satterthwaite df, log-space paired t-CIs on geomeans, exact permutation test for C5 S0 vs S3). I ran no benchmarks; I did not re-execute any C harness (so I cannot speak to machine-state claims, only to the recorded data). No git; this report is my only file in the repo.

---

## Executive verdict

**No fabrication, no arithmetic fraud, no cherry-picked winners detected at the headline level.** Every number I could recompute from the raw CSVs — C5's 14.78×/11.77×/CI/Welch, C1's 20 cell means and CIs, C4's 36 geomean/CIs, e_imv's 48 ratios, e-champ's 36-cell exhaustive table and Welch t values — reproduces exactly (to rounding or 4 decimals). Sink discipline is real and consistent. The program's measurement hygiene is far above the norm for this kind of self-reported campaign.

However, the statistical **inference layer** has real defects, one of them severe:

1. **SEVERE — e-champ's §2.3 p-values are invalid by 3–49 orders of magnitude.** They use a normal approximation with pseudo-replicated pooled samples (25 reps from 5 *code-identical* cells, between-cell spread 15.5% vs within-cell 4–6%). Correct Welch df are 4.2–10.4, giving p ≈ 8e-4 … 8e-3, not 1.9e-56 … 6.9e-118. The qualitative claim survives (I confirmed it directionally in all 5 sessions); the stated statistics are wrong.
2. **Both rt-c5 and c4-comp gloss over a same-day reproduction failure on C5's two largest multipliers.** `c4_provenance_c5_sameday.csv` (quiet, load ≈2, same binary, sink 262628 bit-identical) gives S0/S1 = **4.64×** (recorded: 9.27×) and S0/S3 = **8.62×** (recorded headline: 14.78×). c4-comp calls this "reproduces ITS claims"; it does not — it halves the representation multiplier and cuts the headline 42%. rt-c5's otherwise-excellent §1.4 bimodality amendment understates the consequence: the *representation term itself*, not just the fine-grained coefficients, is a single-session estimate.
3. **e-champ has two small factual errors**: the champion mean is over **5** pulls (4 bandit + 1 guard), not "7 pulls incl. guards" (the value 3.342 matches n=5); and the "best non-32 cell" is **(k=16, d=4) = 6.39 ns/hop → 1.90×**, not (16, 64) = 6.47 → "1.93×" as printed.
4. Multiple comparisons are uncorrected in all three reports (48–36 CIs per report); the headline claims survive any correction, but several sub-claims sit exactly where false positives are expected (e_imv: 48 CIs, exactly 1 nominally significant).
5. Protocol drift between experiments is real and documented but inconsistently accounted when numbers are compared across experiments (QoS clamp changes, wall→CPU metric switch in C4, warm-only vs cold-controlled designs, 5/7/11-rep regimes, load 2 vs 8–18).

Per-experiment verdicts with recomputed numbers follow.

---

## 1. c5_portfolio (reports: phase6/c5-comp.md; audited via phase6/rt-c5.md)

### 1.1 Recomputed from `phase5/raw/c5_portfolio_reps.csv` (42 rows = 6 stages × 7 reps) — all MATCH

| Quantity | Claimed (c5-comp / rt-c5) | My recomputation | Verdict |
|---|---|---|---|
| S0/S1 median-of-medians | 9.27× | 9.267× | MATCH |
| S1/S2 | 1.50× | 1.503× | MATCH |
| S0/S2 | 13.92× | 13.925× | MATCH |
| S2/S3, S2/S4, S2/S5 | 1.06 / 0.85 / 0.83 | 1.062 / 0.845 / 0.834 | MATCH |
| S0/S3 median-of-medians | 14.78× | 14.784× | MATCH |
| Paired per-rep mean / geo / median | 11.77 / 11.12 / 13.23 | 11.77 / 11.12 / 13.23 | MATCH |
| Paired 95% t-CI | 8.02–15.53 (t₆) | 8.02–15.53 (per-rep ratios 7.63, 6.33, 13.71, 9.13, 16.48, 15.91, 13.23; sd 4.06) | MATCH |
| Welch S0 vs S3 | t = 7.00, df = 6.1, p<0.01 | t = 7.00, df = 6.09; my exact permutation test p = 6.6e-4 | MATCH (p-value correct and, if anything, conservative) |
| IQR% S0, S3 | 41, 83 | 41, 83 | MATCH |

rt-c5's §1.1–1.2 "CONFIRMED" verdicts are themselves confirmed by my independent recomputation. Its §1.4 bimodality amendment is also confirmed in the raw data: S0 = 87.6, 158.9, 150.4 | 243.2, 250.8, 250.0, 271.2 (3.1× spread); S3 = 11.4–18.3 | 25.1–26.6. The median-of-medians 14.78× does land on opposite modes (S0 median in the slow mode, S3 median in the fast mode). The paired CI is the honest headline, exactly as rt-c5 says.

### 1.2 n adequacy — INSUFFICIENT for the "clears 10×" framing, adequate for the direction

n=7 per stage, single session, one warm-up rep. The paired CI (8.0–15.5×, ±32% relative) is too wide to support c5-comp §4's "1.48× past the target" framing — the CI's own lower bound (8.0×) is 20% *below* target, which c5-comp concedes in the same paragraph. The Welch result is robust (permutation p = 6.6e-4 despite bimodality), so "S3 < S0, by roughly an order of magnitude" is sound; "clears 10×" is not.

### 1.3 NEW FINDING (missed by both rt-c5 and c4-comp): the same-day quiet cross-check contradicts the two largest multipliers

`phase5/raw/c4_provenance_c5_sameday.csv` is an untouched-binary re-run of `c5_portfolio.c`, same day, load ≈2, sink 262628 (bit-identical), 7 reps. My recomputation:

| Quantity | Recorded session | Same-day quiet re-run | Ratio of ratios |
|---|---|---|---|
| S0/S1 (representation, "Law 3") | 9.27× | **4.64×** | 2.0× smaller |
| S0/S3 (composed, headline) | 14.78× | **8.62×** | 1.7× smaller |
| S2/S3 (batch) | 1.06× | 1.30× | sign-consistent, magnitude moves |
| S2/S4, S2/S5 (hiders "negative") | 0.85× / 0.83× | **1.02× / 1.21× (positive)** | **sign flip** |
| Paired S0/S3 geomean (my calc) | 11.12× (CI 8.0–15.5) | 9.05× (CI 5.3–14.2) | overlapping |

- c4-comp §5.3(a) characterizes this file as "same-day quiet re-run of the untouched `c5_portfolio.c` **reproduces ITS claims** — S0/S3 = 8.62×". **8.62× is not the recorded claim; 14.78× is.** The file confirms the *pipeline structure* (ordering of stages, sink identity, Welch-level separation: my Welch t = 3.78, df = 6.0) and *contradicts the recorded central estimates* of the two biggest terms.
- rt-c5 §1.4 attributes the recorded run's spread to bimodal placement but still treats 9.27× as "a real measurement of chain→CSR". The same-day file shows that multiplier moving by 2× between sessions. The corrected reading is rt-c5's own §2.5 language applied to C5: **9.27× and 14.78× are single-session estimates; the session-to-session variance of the largest terms is of the same order as the terms.**
- Note the sign flip on S2/S4 and S2/S5 (negative hiders in the recorded session, neutral-to-positive in the quiet re-run): Law 2's *negative* hider readings on C5 are session-specific, consistent with rt-c5's §1.8 conclusion that the S4 arm is uninformative by construction.
- Also small: c4-comp §5.3(a) states "S3 = 10.6 ns/probe" for this file. Recomputed: 10.61 ms / 2²⁰ probes = **10.1 ns/probe** (the 10.6 figure is the c4 B arm's own value, 22.24 ms / 2²¹). The arms still agree to ~5%; the quoted equality is a slip.

### 1.4 C5 verdict

- Arithmetic, sinks, Welch: **CONFIRMED** (bit-faithful to the raw CSVs).
- **AMENDED beyond rt-c5:** the 9.27× representation term is itself a single-session estimate (4.64× on the same-day quiet re-run); the hider signs flip between sessions; the honest family of statements is "composed gain vs chained baseline: 8.6–14.8× median-of-medians across two same-day sessions, paired per-rep geomean 9.1–11.1×", and everything baseline-relative from rt-c5 §1.5 (1.5–2.7× vs open addressing) inherits this variance.

---

## 2. c1_ladder (reports: phase6/c1-comp.md; audited via phase6/rt-c5.md)

### 2.1 Recomputed from `c1_ladder_kv_bfs_runs.csv` (140 rows = 2×5×2×7) — all MATCH

All 20 cell means and mins match the summary CSV to 0.01 ms. All ladder ratios I recomputed match c1-comp's table (kv warm A/B 1.29, B/C 1.42, A/D 1.78; bfs warm A/B 3.10, B/C 1.05, A/D 3.63; interactions 1.61 / 1.52 / 1.08 / 1.12 under the corrected formula (B/C)/(A/A2)).

rt-c5's two §2.3 amendments both verified in the raw data:

1. **The printed interaction formula `(C/B)/(A/A2)` is inverted.** As printed: (26.72/37.89)/(49.01/55.53) = 0.799, not 1.61. The claimed values correspond to (B/C)/(A/A2). Values right, formula wrong — confirmed.
2. **The CIs were built with t₅ = 2.571, not t₆ = 2.447.** Every summary `ci95` matches 2.571·sd/√7 exactly (e.g. bfs B cold: 9.39 with t₅; correct value 8.94 with t₆). Confirmed; direction conservative, no conclusion flips.

### 2.2 n adequacy — INADEQUATE for the coefficient-level claims, and no ratio-level uncertainty is ever quantified

- Per-cell CIs (correct t₆) run ±3–15% of the mean; bfs-B-cold is ±23% (sd 24.9%). The claims that carry the law amendments — SIMD-after-layout 1.05–1.07×, the 0.88× SIMD-on-baseline control, interaction 1.08–1.61× — are point ratios of 7-rep means **with no CI on any ratio or interaction anywhere in c1-comp.md**. The only claims these data support at n=7 are the large ones (BFS layout 2.8–3.2×, totals 1.6–1.8× / 3.4–3.6×); everything in the 1.0–1.6× band is a point estimate whose sampling error and session variance (demonstrated by rt-c5's sign-flipping reruns) exceed the effect.
- The KV cold≤warm anomaly (cold faster than warm on 3 of 5 KV arms: A 47.51<49.01, A2 53.44<55.53, B 37.08<37.89 — all confirmed by me) proves the warm/cold contrast on KV is unresolvable at n=7 and, worse, that the 7 sequential runs within the single session drift more than a cache scrub. rt-c5's §2.4 amendment stands.

### 2.3 Multiple comparisons / pseudo-replication

20 cells → ~30 quoted ratios from one session, uncorrected, no ratio CIs. The 4 interaction "coefficients" (the entire basis of the D7-law-1 amendment "interaction scales with vectorizable fraction") are 4 of ~30 possible contrasts; under the demonstrated noise floor (rt-c5's reruns: the same coefficients 0.85–2.33 across sessions) they are indistinguishable from selection noise. This is the weakest inferential structure in the campaign: many ratios, one session, no propagation, only winners discussed as laws.

### 2.4 C1 verdict

- All recorded numbers **CONFIRMED** as faithful; **AMENDED** exactly as rt-c5 says (inverted formula print, t₅/t₆ error, cold≤warm anomaly), and I add: **no ratio or interaction carries any uncertainty quantification at all** — the coefficient-level law claims are unsupported at their stated precision, not merely fragile.

---

## 3. c4_comp (report: phase6/c4-comp.md)

### 3.1 Recomputed from the primary `c4_comp_quiet.csv` (56 rows = 4 arms × 2 caches × 7 reps) and `c4_comp_dram.csv` — all MATCH

I recomputed all 12 primary + 12 DRAM paired log-space geomeans and 95% t-CIs (df=6); every one matches `c4_comp_ratios.csv` and the report's §4 tables to the 4th decimal. Spot table (primary, warm):

| Pair | Report | Mine |
|---|---|---|
| A/B (portfolio vs fair OA) | 0.799 [0.750, 0.852] | 0.7992 [0.7501, 0.8515] |
| B/C (PH marginal) | 5.421 [5.160, 5.696] | 5.4213 [5.1599, 5.6960] |
| C/D (batch on PH) | 0.926 [0.745, 1.150] | 0.9257 [0.7451, 1.1499] |
| A/C (TOTAL) | 4.333 [4.019, 4.671] | 4.3329 [4.0193, 4.6709] |

Per-arm medians match too (A warm 17.961; D warm median 4.138 from the 7 reps 3.38–8.29). IQR% figures in `c4_comp_summary.csv` reproduce under the same quartile convention C5 used (8 of 8 cells within rounding; one cell, D cold, off by 1.3pp — immaterial). Paired design verified structurally in the CSV: rep order actually rotates (A,B,C,D → B,C,D,A → …) and warm/cold passes are interleaved per rep, exactly as §1 claims.

### 3.2 n adequacy — ADEQUATE for every headline claim, marginal for one sub-claim

The three load-bearing verdicts have enormous margins vs their CIs: portfolio-negative (0.38–0.80, CI excludes 1 by ≥7%), PH marginal (5.4–6.5, CI ±3–8%), total (2.4–4.8). Even Bonferroni across all 36 intervals in the report cannot touch these. The one fragile sub-claim is **"batch LOSES cold" (C/D 0.527 [0.423, 0.657])**: D's cold reps are bimodal (5.98–6.33 | 8.06–8.48) with warm IQR 35.6%, and a t-interval on 7 heavy-tailed log-ratios is optimistic — but the direction replicates in 6 independent cells (2 runs × 2 caches + DRAM warm/cold all < 0.61), so the subsumption conclusion stands even though the specific CI should be read as indicative.

### 3.3 Multiple comparisons — 36 CIs, uncorrected, but the winners are not subtle

6 pairs × 2 caches × 3 runs, all reported in the derived CSV (no winner-only reporting — the archived run with its descheduling event is published in full, which is good practice). Headline verdicts survive any correction. Small overstatement found: §5.1 claims "**every DRAM rep > 6.3×**" for the PH marginal; the raw minimum is **6.277×** (B/C cold rep 1). Trivial, but it is stated as a per-rep bound and it is false.

### 3.4 Cross-experiment comparison hygiene — the "exceeds the transfer" claim is not statistically established

§0/§5.1 state the PH marginal "meets or exceeds the transferred 4.27–4.58×" and "exceeds the transfer: 5.4–6.5×". The comparison is between C2's KV point-lookup marginal (wall-time, utility QoS, load <12, n=7) and C4's join marginal (CPU-time, load ≈2, n=7) — no CI exists on the 4.58× figure, and the two numbers come from different metrics under different load regimes. For calibration, C2's own confirmation table shows the *same class of ratio* moving 4.27 → 3.06 (−28%) between quiet and loaded regimes, i.e. the 18% by which 5.42 "exceeds" 4.58 is the size of the demonstrated regime effect. The *transfer* verdict (order of magnitude preserved, mechanism real) is solid; the "exceeds the transfer" magnitude claim is over-read.

### 3.5 Protocol/provenance nits

- `load1` is a single constant in every row (1.95 primary, 1.87 DRAM, 2.05 run1) while the report says "load ≈ 1.9–2.2 (1-min), declining". A constant recorded per-rep cannot support "declining"; it was likely sampled once. Cosmetic, but it means the CSV cannot audit the quietness claim.
- The metric switch (CPU-time primary here vs wall-time everywhere else in the campaign, per the x3/d8-os5 addendum) is disclosed, and cpu≈wall in all 112 primary+DRAM rows, so nothing here is hidden — but see §6 below for the drift consequence.

### 3.6 C4 verdict

- All recomputable statistics: **CONFIRMED** to 4 decimals, from both the primary and DRAM runs.
- **AMENDED (minor):** "every DRAM rep > 6.3×" false in cold (6.277); "exceeds the transfer" not established as a magnitude; load provenance constant-valued.
- Design quality (paired rotation, fail-closed sinks, archived failed run, both prior bugs logged with the tells) is the best in the set.

---

## 4. e_champ (report: phase6/e-champ.md) — the report with the worst inference layer

### 4.1 What recomputes exactly — CONFIRMED

- The 36-cell exhaustive median table in §2.1: **matches cell-for-cell** from `e_champ_trace.csv` (177 rows: 135 bandit + 36 exhaustive + 6 guard; sink_ok = 1 on all 177 rows → 885/885 timed reps verified, as claimed).
- Exhaustive argmin (32, 64) = 3.36 ns/hop: **confirmed**.
- Bandit champion mean 3.342: **the value matches but the stated n does not** — it is the mean of **5** values (4 bandit pulls 3.16/3.28/3.48/3.34 + 1 guard re-measure 3.45), not "over 7 pulls incl. guards" (§2.2). The other guard re-measures were of (32,16), not the champion cell.
- Region lock: first incumbent in {k=32, d>0} at bandit pull 14, never leaves afterwards: **confirmed** (incumbent 32x0 from pull 5, 32x8 from pull 14).
- Pull allocation by k: 12/18/24/25/30/32 for k=1→32: **confirmed exactly**.
- §2.3 effect sizes and Welch t values: **confirmed** — +3.8/+16.0/+18.4/+26.9/+33.2/+35.0%, t = 5.22/15.83/14.21/23.08/4.82/18.03 (report: 5.2/15.8/14.2/23.1/4.8/18.0).

### 4.2 SEVERE: the §2.3 p-values are invalid — normal approximation on pseudo-replicated pooled samples

The report's Welch p-values (1.8e-07, 1.9e-56, 7.7e-46, 6.9e-118, 1.4e-06, 1.1e-72) are reproduced by me *exactly* under a two-sided **normal** approximation — but the samples are n₁ = 5 (the single d=0 cell's reps) vs n₂ = 25 (reps pooled from the five d>0 cells). Welch–Satterthwaite df are **4.2–10.4**, not ∞. My recomputed correct p-values:

| k | t | true df | correct p | report's p | inflation |
|---|---|---|---|---|---|
| 1 | 5.22 | 7.9 | 8.3e-04 | 1.8e-07 | ×2e3 |
| 2 | 15.83 | 10.4 | 1.2e-08 | 1.9e-56 | ×10⁴⁸ |
| 4 | 14.21 | 5.3 | 2.1e-05 | 7.7e-46 | ×10⁴⁰ |
| 8 | 23.08 | 6.7 | 1.3e-07 | 6.9e-118 | ×10¹¹¹ |
| 16 | 4.82 | 4.2 | 7.6e-03 | 1.4e-06 | ×550 |
| 32 | 18.03 | 9.1 | 2.0e-08 | 1.1e-72 | ×10⁶⁴ |

This is textbook **pseudo-replication**: the five d>0 cells are *code-identical by construction* (the report says so itself, §1.1), and their medians spread 15.5% at k=32 — four times the within-cell rep spread (~4–6%). Pooling their 25 reps as independent inflates the effective sample size; the honest unit is the pull/cell median (n = 6 at each k: one d=0, five d>0), on which the comparison is a 5/5 sign win — real, but with p ≈ 0.06 per k by sign test, not e-118. The disclosure "(Welch two-sided normal approx)" does not license printing eleven-digit exponents. After Bonferroni over the 6 tests (α = 8.3e-3), k=16 (p = 7.6e-3) is marginal; the monotone-in-k *pattern* is the surviving evidence, not any single test.

### 4.3 Factual slips

1. §2.1/Top-3: "Best cell (k=32) is **1.93×** better than the best non-32 cell (**k=16, d=64: 6.47**)". Recomputed argmin over the 30 non-32 cells: **(k=16, d=4) = 6.39 ns/hop → 1.90×**. The quoted cell is not the argmin and the ratio is wrong. (Also both "best non-32" and "argmin" are minima over noisy medians — selection-biased low — so 1.90× is itself a winner's-curse-biased estimate; the true contrast is smaller.)
2. §2.2: "mean 3.342 ns/hop over 7 pulls incl. guards" — it is 5 pulls (§4.1). The remaining-pulls accounting (127 = 141−14) and the budget numbers are correct.
3. §2 header: "Machine load 4–7 (quiet window)"; the trace records load1 = 4.8–5.4 only. Cosmetic.

### 4.4 "Replicated 5×" — directionally true, independence false

I recomputed the d>0-vs-d=0 comparison per k in **all five** archived session traces. Direction: 5/5 cell wins at every k in the official, run2, session3, and session5 grids; run1 shows 3/5 (k=4), 4/5 (k=1). So the qualitative prefetch-composition effect is directionally present in all five sessions — the claim survives. But the "five sessions" are five runs **within 17 minutes** (08:25:07–08:42) on the same machine, sharing the documented cumulative thermal decay (+38% absolute baseline drift in session 5), i.e. they are repeated measures of one afternoon, not independent replicates. The report's own §2.4 drift analysis says exactly this; the word "independently" in Top-3 contradicts it.

Two further observations the report does not surface: (a) even the aborted sessions contain a full 36-pull exhaustive grid *after* the guard abort — so "no post-drift data was used" holds for the bandit ranking but the §2.3 Welch table's exhaustive reps were all collected after each session's guard had already declared the environment drifting; (b) exact-argmin matches occurred in only 2/5 sessions (champion k32xd32 vs argmin k32xd8 in run1; k32xd16 vs k32xd64 in run2; k32xd64 vs k32xd8 in session3), which the report discloses in §2.4 ("two with exact-cell argmin matches") but which sits in tension with the Top-3 framing "found the exhaustive optimum exactly" — the exact-match result is 2/5 at cell level and 5/5 only at region level, where the d-cells are code-identical anyway.

### 4.5 Sink/verification — CONFIRMED

sink_ok=1 on all 885 timed reps in the official trace; the per-rep `reps_ns` fields are internally consistent with min/max/median on every row I checked (spot-checked 30). The ρ-warm-state incomparability with x3 (175 vs 84 ns/hop) is disclosed in §2.5 and is the right call.

### 4.6 e-champ verdict

- Exhaustive surface, bandit dynamics, allocation, region lock, t statistics, sink integrity: **CONFIRMED**.
- **AMENDED (major):** all six §2.3 p-values invalid (correct p: 8e-4 … 8e-3, not 1e-56 … 1e-118); the pseudo-replication (25 pooled reps from 5 code-identical cells) and the normal approximation jointly manufacture the precision.
- **AMENDED (minor):** champion "7 pulls" → 5; best non-32 cell (16,4)=6.39 → 1.90× not 1.93×; "five independent sessions" are five same-hour runs; "replicated 5×" true only directionally.
- The headline automation finding (optimal region at pull 14, search cheap, drift guard the binding constraint) survives all of this — it rests on counts and region membership, which recompute exactly.

---

## 5. e_imv (auxiliary check; report: phase6/e-imv.md)

Recomputed both runs (`e_imv_runs.csv` n=11, `e_imv_runs_conf.csv` n=7; 10 configs × 2 caches): all quoted geomeans and CIs match, including the derived `e_imv_ratios.csv` (C/B d=4 warm 1.0676 [1.0061, 1.1327] primary; 1.0444 [1.0199, 1.0695] confirmation). Two integrity notes:

1. **The negative verdict is slightly overstated in one sentence.** "The >5% composition bar is never met" is false as written: the primary d=4 warm point estimate (6.8%) and cold (5.1%) sit at/above the pre-registered bar, and the confirmation d=4 warm CI ([1.020, 1.069]) **excludes 1.0** — the report's "no composition" is defended by the scalar-control match (D/A d=4 warm 1.039, interaction ≈1.03 straddling 1), which is the right argument, but the sentence as printed misstates its own data.
2. **The B/A control moved 0.79 → 0.60 (a 1.32× relative shift) between the two same-day runs** (primary warm [0.744, 0.845] vs confirmation [0.541, 0.671], both disclosed). The report treats this parenthetically; it is in fact the single strongest datum in the whole file set for the campaign-wide conclusion that *single-session mechanism estimates move by tens of percent between sessions on identical protocols* — which retroactively weakens every fine-grained constant in C1/C5, not just IMV's reading.
- Multiple comparisons: 48 CIs, exactly one nominally significant — precisely the false-positive rate expected at α=0.05, which is itself evidence the fine structure is noise.
- Otherwise this is the most statistically honest report of the five: pre-registered flip condition, control arm, confirmation run, and a negative result stated as negative.

---

## 6. Protocol drift across experiments (cross-cutting)

| | C5 | C1 | C2 (context) | C4 | e_imv | e-champ |
|---|---|---|---|---|---|---|
| QoS clamp | **USER_INTERACTIVE** | utility | utility | utility | utility | utility |
| Primary metric | wall ms | wall ms | wall ms | **CPU ms (getrusage)** | wall ms | wall ns/hop (median) |
| Reps | 7 (+1 warm-up) | 7 | 7 / 21 | 7 | **11 + 7** | **5/pull (+2 warm)** |
| Cold control | **none** | 256 MB scrub | 256 MB scrub | 256 MB scrub | 256 MB scrub | **none (warm-only)** |
| Recorded load | not in CSV | not in CSV | <12 primary | constant 1.95 | 8.3 / 8.25 | 4.8–5.4 |
| Estimator | median + Welch | mean + t-CI (t₅!) | mean/median | paired log-geomean + t-CI | paired log-geomean + t-CI | median (5 reps) |
| Date | 2027-01-01 | 01-01 | 01-01 | 01-01 | **01-02** | 01-01 |

Findings:

1. **C5 is the odd one out on QoS** (USER_INTERACTIVE vs utility everywhere else) — and C5 is also the experiment whose headline did not survive its own same-day re-run. The two facts are plausibly related (different clamp ⇒ different placement/frequency behavior) and neither rt-c5 nor c4-comp connects them.
2. **The metric switched mid-program** (wall → CPU time, introduced with C4 per the x3/d8-os5 addendum). C4's supersession of rt-c5's OA-vs-portfolio numbers (§5.3) therefore rests partly on a metric change; it is disclosed, and cpu≈wall in C4's own data, but no experiment has yet run *both* metrics under both clamps, so the sign-flip attribution (protocol vs load) is not isolated by any single measurement.
3. **Warm-only vs cold-controlled designs interleave in the same evidence chain**: C5 and e-champ (the two experiments whose multipliers feed Law-3/Law-6 headlines) have no cold control; C1/C2/C4/e_imv do. Cross-referencing claims (e.g. C4's use of C5's numbers, e-champ's Law-6 framing) silently bridges designs with different cache-state disciplines.
4. **Rep-count and estimator churn** (7 vs 11+7 vs 5; mean+t-CI vs log-geomean+t-CI vs median) means CIs are never comparable across experiments, yet the synthesis multiplies ratios across them (e.g. C4's 5.42 vs C2's 4.58, §3.4 above).
5. What is *not* drifting: the sink discipline. Every one of the five experiments sink-verifies per rep, fail-closed, with hit-count plus value-sum (C4, e_imv) or oracle-equality (e-champ) checks, and the cross-harness bit-identical sink sums (C4 = C2 at 1390882729966931; C5 re-runs at 262628) are a genuine and impressive workload-identity control.

---

## 7. Consolidated verdicts

| Target | Recomputation fidelity | Inference integrity | Verdict |
|---|---|---|---|
| **rt-c5.md** | All its recomputed C5/C1 numbers match the raw CSVs (my independent pass agrees with every figure, including t=7.00/df=6.09, CI 8.02–15.53, t₅/t₆ error, inverted formula, cold≤warm anomaly) | Its amendments are correct and correctly calibrated; it *understated* one thing: the same-day cross-check halves the 9.27× representation term (§1.3 here) | **CONFIRMED, one amendment to the amendment** |
| **c4-comp.md** | All 24 primary+DRAM geomeans/CIs match to 4 decimals; medians and IQRs match; rotation design verified in the CSV | Headline verdicts robust to any multiplicity correction; "exceeds the transfer" over-read across metrics/loads; two per-rep/numeric slips ("every DRAM rep > 6.3×" false in cold; "S3 = 10.6 ns/probe" should be 10.1) | **CONFIRMED with minor amendments** |
| **e-champ.md** | Exhaustive table, t values, allocation, region lock, sinks: exact match | **Six invalid p-values** (off by 10³–10¹¹¹ via normal-approx + pseudo-replication); "7 pulls" → 5; "1.93× vs (16,64)" → 1.90× vs (16,4); "5 independent sessions" → 5 same-hour runs; headline automation finding survives | **CONFIRMED numerically, AMENDED inferentially (major)** |
| **e-imv.md** (auxiliary) | All ratios/CIs match | One misstated sentence (bar "never met"); B/A control instability under-disclosed; otherwise the honesty exemplar | **CONFIRMED with one wording amendment** |

**Priority fixes, in order:**
1. Rewrite e-champ §2.3 with the correct Welch df/p (or, better, a per-k sign/permutation test on cell medians), delete the e-56/e-118 exponents, and correct the two factual slips (§2.2 pulls, §2.1 best-non-32 cell).
2. Amend c5-comp/rt-c5/c4-comp to record that the same-day quiet cross-check reproduces the C5 *pipeline* but not its two largest multipliers (9.27×→4.64×, 14.78×→8.62×); quote the composed gain as a cross-session range, never a single number.
3. Give C1's ratio/interaction claims either propagated CIs or demote them to "directional observations"; with n=7 single-session they currently carry no uncertainty statement at all.
4. Add a small cross-protocol matrix (clamp × metric × cache-state × n) to any synthesis that multiplies ratios across experiments, and re-run the one comparison that crosses a metric change (C4 vs rt-c5's OA arm) under both metrics in one session.

**What I checked and did not find:** no selective reporting of arms or cells (all runs archived, including failed ones); no post-hoc n inflation (n's in the reports match the CSV row counts exactly: 42, 140, 56×3, 220+140, 177); no silent data replacement (the archived C4 run1 with its descheduling event and the five aborted e-champ sessions are all preserved and their absence from conclusions is correctly justified); no unverified "sink-verified" claims (per-rep sink columns are present and internally consistent everywhere I checked).

## Provenance

Recomputations done in ad-hoc Python (stdlib `statistics`/`math`) directly against `phase5/raw/*.csv` / `*.json`; no scratch files kept; no code added to the repo; no git commands. The permutation test for C5 S0 vs S3 used 100k shuffles, seed 0. Welch p-values computed via numerical regularized incomplete beta (trapezoid, 2000 steps — accurate to the printed digits). All session-archive claims in §4.4 come from `e_champ_summary_*.json` and `e_champ_trace_*.csv` in `phase5/raw/`.
