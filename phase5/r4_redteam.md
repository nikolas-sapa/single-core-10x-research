# RED TEAM 4 — Statistics Audit (EV-1 re-run, superseding medians-only reporting)

Phase 5, division 4. Date: 2025-12-27. Scope: re-run the statistics half of EV-1
(d8_verification.md §2) against **all committed raw timing data**, replacing the
campaign's medians-only reporting with paired ratios + 95% CIs, and ruling each
campaign claim against the D8 bar (**CI excludes 1.0**).

- Script: `phase5/stats/ev1_audit.py` (stdlib-only Python, parses the committed
  raw files directly; no benchmarks were re-run — this is the offline half of EV-1;
  the `taskpolicy` clamping half still requires live runs and is NOT covered here).
- Data audited: `phase3/raw/*.txt` (e2d run1/run2, e2f run1/run2, x2 run1),
  `phase4/exp_d7_raw.txt` (D7 exp1 + exp2, 3 runs × 3 reps), and the 5-run
  re-verification series committed in `phase4/d8_verification.md` §1.2–§1.4.

## 1. Method

Per EV-1's spec (Kalibera & Jones 2013; dudet/dudect pattern, Reparaz et al.,
DATE 2017), per claim:

- **Primary (paired):** per-run paired log-differences `d_i = ln(baseline_i) −
  ln(treatment_i)`, one-sample t interval (95%) on mean(d). Speedup =
  `exp(mean d)` (geometric-mean paired ratio); CI = exp of the d-interval.
  This is the load-robust statistic D8 §1.3 argued for, now with dispersion.
- **Robustness:** two-sample Welch t interval on ln(times) (unpaired, dudect-style).
  Reported where it disagrees with the paired verdict.
- **Verdict (D8 bar):** SURVIVES iff the paired 95% CI on the speedup excludes 1.0.
  For *control* comparisons (expected ratio ≈ 1), "CI covers 1" is a control PASS.
- Pairing units: phase-3 e2d/e2f files pair by run index (2 runs); S3 pairs are the
  adjacent naive/pf lines within each run (6 pairs); D7 pairs by (run, rep) within
  each block (9 pairs/claim). D8 series pair by run order as printed.

Honest caveats, applied below: (a) with n=2 the paired CI uses t(df=1) — brutal by
construction, exactly as it should be; (b) pooling sessions assumes no session effect
(pooled numbers are indicative only, inverse-variance weighted per session);
(c) offline stats cannot audit the D1 scheduler/E-core confound — only live
`taskpolicy` runs can; (d) S3 timings have 0.1 ms print granularity — the measured
differences (0.2–1.0 ms) exceed it, but the claimed effect (1.17×) is the same order
as the timer quantum; (e) ~27 comparisons, no correction applied; the marginal
1.5×-band survivors have t ≥ 5.9 (p < 0.005), so they also survive a Bonferroni
flag, but n stays small and CIs wide.

## 2. Per-claim verdicts (D8 bar: paired 95% CI excludes 1.0)

### Session: phase-3 raw (n = 2 runs — the campaign's original evidence)

| # | Claim (claimed value) | n | Geo paired ratio | 95% CI (paired) | Welch CI | Verdict |
|---|---|---|---|---|---|---|
| 1 | E2d-S1 chase batch16 vs dep @1 MB (11.6×) | 2 | 11.2× | [3.5, 36.0] | [2.0, 61.9] | **SURVIVES** (huge CI) |
| 2 | E2d-S1 chase batch16 vs dep @4 MB (13.8×) | 2 | 11.8× | [4.7, 29.7] | [3.3, 42.8] | **SURVIVES** |
| 3 | E2d-S1 chase batch16 vs dep @16 MB (18.2×) | 2 | 27.6× | [12.5, 61.2] | [4.0, 189.8] | **SURVIVES** (higher than claimed) |
| 4 | E2d-S2 hashjoin batch16 vs naive (1.55×) | 2 | 1.52× | [0.66, 3.49] | [1.19, 1.94] | **FAIL paired** (Welch ok) — phase-3 data alone cannot clear the bar |
| 5 | E2d-S2 +prefetch on batch16 ("≈1, weak") | 2 | 0.96× | [0.26, 3.54] | [0.52, 1.74] | **FAIL** — no detectable effect; sign flips; consistent with the "never multiply prefetch×batch" rule, now with stats |
| 6 | S3 bfs prefetch (1.17×) — "most at-risk" | 6 | 1.24× | [1.13, 1.35] | [1.13, 1.35] | **SURVIVES** — see §4 |
| 7 | E2f batch16 vs chain (1.47×) | 2 | 1.60× | [0.62, 4.11] | [0.80, 3.19] | **FAIL** on phase-3 data alone (n=2) |
| 8 | E2f CSR+batch16 vs chain (4.2×) | 2 | 4.35× | [2.23, 8.49] | [2.08, 9.09] | **SURVIVES** (huge CI) |
| 9 | X2 BFS repr switch (csr vs edgelist, ~5000×) | 3 | 5321× | [5269, 5373] | same | **SURVIVES** trivially; caveat stands: embeds baseline (edgelist) inefficiency |

### Session: D8 re-verification (n = 5 interleaved runs)

| # | Claim (claimed) | n | Geo paired | 95% CI paired | Welch CI | Verdict |
|---|---|---|---|---|---|---|
| 10 | E2f batch16 vs chain (1.56×) | 5 | 1.58× | [1.45, 1.72] | [1.46, 1.71] | **SURVIVES** |
| 11 | E2f CSR+batch16 vs chain (4.11×) | 5 | 4.16× | [3.97, 4.36] | [3.85, 4.49] | **SURVIVES** — tightest big claim in the ledger |
| 12 | hashjoin batch16 vs naive (1.54×) | 5 | 1.55× | [1.26, 1.91] | [0.97, 2.49] | **SURVIVES paired; Welch barely includes 1** — paired is the correct statistic here (falling load), but note the fragility |
| 13 | chase batch16 vs dep (15.3×) | 5 | 13.4× | [9.2, 19.6] | [9.6, 18.9] | **SURVIVES** |
| 14 | chase batch32 vs dep (23×) | 5 | 20.2× | [13.9, 29.5] | [14.4, 28.5] | **SURVIVES** |

Pooled (phase-3 + D8, per-session inverse-variance weighting, t≈50 df — indicative):
E2f batch/chain **1.58× [1.49, 1.67]**, CSR/chain **4.18× [4.04, 4.32]** — both SURVIVE.
(Pooling hashjoin across sessions was not legitimate — naive-kernel load sensitivity differs between sessions — so claim 12 stands on the D8 session alone.)

### Phase 4 D7 experiments (3 runs × 3 reps, n = 9 pairs, sinks exact)

| # | Comparison (D7 interpretation) | Geo paired | 95% CI | Verdict |
|---|---|---|---|---|
| 15 | chain_scalar → contig_simd (layout alone ~5–6×) | 5.71× | [5.48, 5.96] | **SURVIVES**, very tight |
| 16 | chain_scalar → contig_simd_batch (best form) | 5.53× | [5.26, 5.83] | **SURVIVES** — but ≤ #15: adding batch+SIMD on top of layout is *not* better than layout+SIMD alone |
| 17 | chain_scalar → chain_simd4 (SIMD alone) | 1.67× | [1.52, 1.83] | **SURVIVES** |
| 18 | chain_scalar → chain_lock4 | 1.57× | [1.46, 1.68] | **SURVIVES** |
| 19 | contig_scalar → contig_simd (SIMD on layout) | 1.53× | [1.50, 1.57] | **SURVIVES** |
| 20 | contig_simd vs contig_simd_batch (batching on top) | **0.97×** | [0.95, 0.99] | **NEGATIVE FINDING**: batching on top of SIMD+layout is a statistically significant ~3% *slowdown* |
| 21 | wide_serial vs wide_batch8 | 8.01× | [7.54, 8.51] | **SURVIVES** |
| 22 | wide_batch8 vs wide_batch16 | 1.90× | [1.85, 1.95] | **SURVIVES** (batch width 16 ≫ 8 for wide decodes) |
| 23 | narrow_serial vs narrow_batch8 | 7.89× | [7.48, 8.32] | **SURVIVES** |
| 24 | narrow_batch8 vs narrow_dec_then (decode-then-chase vs fused) | 1.00× | [0.98, 1.01] | **No effect** (CI on 1) — D7's decode-then-chase ≡ fused batching, exactly |
| 25 | CONTROL wide vs narrow serial (expect 1) | 1.03× | [0.99, 1.08] | **Control PASSES** (CI covers 1) |
| 26 | CONTROL wide vs narrow batched (expect 1) | 1.01× | [0.98, 1.05] | **Control PASSES** |

The two controls passing at n=9 with tight CIs is itself new evidence: the D7 harness
discriminates ~1.03 from ~1.0 with n=9, i.e. the harness can resolve sub-5% effects —
which the phase-2/3 bench harness (n=3, no CI) demonstrably could not.

### NOT AUDITABLE — no committed raw data (fails the D8 bar by default)

| Claim | Claimed | Status |
|---|---|---|
| **W2 O0→O2 (dependent chase)** | **1.08×** | **UNAUDITABLE** — never committed as per-run data (only medians-of-3 in `experiments/results/E2_software_ceiling.md` and D8's prose ranges). The single most consequential sub-1.3× claim in the campaign ("compilers can't manufacture memory parallelism") has **no auditable evidence trail**. The thesis direction is supported by D8's independent 1.14–1.22× re-measurement, but under the D8 bar this claim is **not stamped** until re-run under the EV-1 paired harness. |
| W1 O0→O2 | 5.6× (later 8.8×) | UNAUDITABLE (no raw runs; D8's own session shows 5–9× spread). Quote as "5–9×" only. |
| W3 O0→O2 | 10× | UNAUDITABLE + resolution-limited (0.1 ms timer tick). Do not quote. |
| AMU 2.42×, GraphBLAS 16–783×, rustc 67×, dir-optimized BFS 2.4–4.6×, event-driven sim 4–10×, compressed-execution ~2× geomean | various | No per-run raw data in repo (external or aggregate figures). Not auditable here; their existing caveats (baseline-embedding, regime errors) stand. |

## 3. Campaign-level verdicts (what survives the D8 bar)

**Survive, restamped with CIs:**
1. **The flagship 4.2× CSR result** — survives in both sessions and pooled
   (4.16× [3.97, 4.36] on n=5; 4.18× pooled). Strongest claim in the campaign; now
   carries a CI. Downstream uses (T2 portfolio ~3.2–5.0×) may keep it, quoted as
   "4.0–4.4× (95% CI, n=5)".
2. **Chase batching (k16/k32 vs dependent)** — survives everywhere with wide-but-clean
   CIs; the 11.6→18.2× growth-with-latency claim is directionally confirmed (16 MB
   measured 27.6×, above claim).
3. **D7's layout/SIMD results (n=9, sinks exact)** — all main effects survive with
   ±3% CIs; the harness's own controls pass. The strongest new statistics in the repo.
4. **X2 representation switch** — survives trivially; baseline-embedding caveat
   unchanged.

**Survive conditionally:**
- **Hashjoin 1.55× (E2c)** — SURVIVES on D8's n=5 paired data [1.26, 1.91], but
  (i) fails the bar on phase-3's own n=2 data, and (ii) the unpaired Welch CI touches
  0.97. Quote as "1.55×, 95% CI [1.26, 1.91], paired, n=5, D8-verified" — and note
  the CI lower bound (1.26) is barely above the 1.3 fragility threshold D8 set.
- **S3 prefetch 1.17× — the number D8 called "most at risk" — statistically
  SURVIVES**: 6 interleaved pairs, CI [1.13, 1.35], t=5.95. D8's at-risk flag was a
  load-variance worry, not a statistical one; with pairing, the effect stands
  (though note the median 1.17 vs geo 1.24 and the 0.1 ms timer quantum: quote as
  "1.2× [1.1, 1.4]").
- **E2f batch-only (1.47×)** — fails on phase-3 data alone (n=2), survives on D8
  (n=5, [1.45, 1.72]) and pooled. Stamp the D8 value, not phase-3's.

**Dead / never alive at this bar:**
- **Prefetch-on-batch composition (S2):** 0.96×, CI [0.26, 3.54] — no effect, and
  now also no *statistical* support for any prefetch-on-batch gain. The campaign's
  "never multiply prefetch×batch" rule is confirmed; any portfolio line assuming
  composition is dead.
- **D7 exp1 "batch on top of SIMD/layout":** 0.97× [0.95, 0.99] — a significant ~3%
  *regression*. D7's best form is layout+SIMD; batch does not compose there either.
- **decode-then-chase** ≡ fused batch (1.00 [0.98, 1.01]): D7's decode-then-chase
  contributes nothing beyond fused batching.
- **W2 1.08×, W1 5.6×, W3 10×:** not auditable — no committed raw data. The W2
  thesis survives on D8's independent re-measurement; the point estimates do not.

## 4. The one result that changes a D8 conclusion

**S3 prefetch (1.17×) survives the bar and should NOT be pre-emptively downgraded.
** D8 §1.3/§D1 listed it as "the most at-risk number in the whole ledger" based on the
hashjoin naive-kernel's load sensitivity. But the committed S3 data are already
interleaved pairs (3 per run × 2 runs, n=6), and the paired CI [1.13, 1.35] excludes 1
comfortably (t=5.95, also survives Bonferroni across all 27 comparisons). The honest
restatement is "1.24× geomean, 95% CI [1.13, 1.35], n=6 interleaved pairs" — with the
caveat that the effect (~0.2–1.0 ms absolute) sits near the 0.1 ms timer quantum, so
EV-2 cycle counts remain the clean confirmation. D8's "sub-1.3× not trustworthy"
blanket rule was too coarse: *paired* sub-1.3× claims can clear the bar; unpaired ones (W2) cannot even be evaluated.

## 5. Systemic findings (statistics process, not individual numbers)

1. **Phase 3 committed n=2 raw data for its headline experiments** (e2f, e2d).
   At n=2, *no* 1.0–1.7× claim can clear the D8 bar (t(df=1)=12.7). Every sub-2×
   campaign number that rests only on phase-3 raw data is formally unsupported.
   The claims survive today only because D8 independently re-ran them with n=5.
   Going forward: minimum n=5 interleaved, or n≥10 for any ratio < 1.3×.
2. **The W-bench claims (the W2 1.08× especially) were never committed as raw
   data at all** — a provenance failure, not just a statistical one. EV-1's live
   re-run should treat W2 as unmeasured until it produces paired runs.
3. **Pairing discipline works.** Everywhere pairs exist (S3, D7, D8), CIs are
   5–50× tighter than the unpaired spread, and the D7 controls resolve 3% effects
   at n=9. The dudect/Kalibera-Jones pattern is both cheap and decisive; make it
   the campaign's default harness.
4. **Composition is now dead in three independent measurements** (S2 pf-on-batch:
   0.96 n.s.; D7 batch-on-SIMD: 0.97 significant-negative; D7 dec-then-chase: 1.00).
   Any portfolio arithmetic that multiplies per-technique speedups is inconsistent
   with the campaign's own data; composition must be measured end-to-end per
   workload class (this strengthens §3 of phase-3 SYNTHESIS: "no longer a fantasy
   multiple, but not demonstrated as a composed whole").

## Method note / limitations

- Offline audit only: the `taskpolicy -c utility / -b` clamping half of EV-1
  (D1's E-core/scheduler confound) still requires live runs; nothing here
  confirms or refutes D1.
- Session-level pairing in phase-3 files assumes run-index correspondence
  (both files written sequentially in the same session — consistent with
  lane_experiments.md's interleaving description).
- Welch two-sample intervals are reported as robustness only; under falling load
  (D8's observed trend) the paired statistic is the appropriate primary.
- All CIs are 95%, two-sided, on ln-scale, exp-transformed back. Script and full
  output: `phase5/stats/ev1_audit.py`.

## TOP 3

1. **The 4.2× flagship survives everywhere with tight CIs — 4.16× [3.97, 4.36] (n=5, D8), 4.18× pooled [4.04, 4.32] — and is now the only campaign claim with full paired-statistical provenance at both sessions.** Restamp it "4.0–4.4 (95% CI)" in the T2 portfolio.
2. **The W2 1.08× claim is unauditable — no raw data was ever committed — and therefore fails the D8 bar by default.** The "compilers can't manufacture memory parallelism" thesis rests on D8's independent 1.14–1.22× re-measurement only; re-run under the paired EV-1 harness before any portfolio math uses it. (Phase-3's own n=2 hashjoin/e2f-batch raw data likewise cannot clear the bar alone — those claims live only via D8's n=5.)
3. **Composition is now statistically dead in all three measured forms** (prefetch-on-batch 0.96 n.s.; batch-on-SIMD/layout 0.97 significant-negative; decode-then-chase 1.00), while S3's 1.17× prefetch — the number D8 flagged most at-risk — *survives* statistically ([1.13, 1.35], n=6 paired). Downstream consequence: the "1.3–2× remaining gap" in the T2 story must be treated as a measured-end-to-end target, never as a product of per-technique multipliers.
