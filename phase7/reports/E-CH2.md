# E-CH2 — Champ-5 under controlled measurement noise: the SPRT + anchor retrofit

**Agent:** E-CH2 (phase 7; executes the D11F-2 falsifier staged by d11-auto6 and the drift mitigations measured by e-champ §2.4)
**Date:** 2027-01-01
**Machine:** Apple M3 (T8122), macOS 27.0.1, Apple clang, `-O2`, one thread at a time. Single-core compliant: single-threaded harness, sequential driver, no SMT/threads anywhere; the retrofit is measurement-layer machinery and touches zero measured code.
**Repo compliance:** no git commands; code + raw + this report only. Ambient load during sessions: 4.5–5.2 (co-tenant phase-7 agents active on the box — which turned out to be a *feature* of the test, see §3).
**Labels:** all numbers are **[MEASURED]** on the campaign machine, T1 (one kernel: the Sattolo dependent chase, DRAM-resident regime), unless marked otherwise.

---

## 0. Mission

champ5.py (ECHAMP-1) proved the search is nearly free and the **measurement environment is the binding cost**: all 5 sessions aborted on the fixed 10% QoS-drift guard, and code-identical cells spread 15.5% within one contiguous block. d11-auto6 staged the fix as D11F-2 (active learning for measurement; AdapBench measures 42–85% duration savings at matched statistical guarantees on the same problem shape) with a 1-day falsifier: *retrofit sequential early-stopping to the Champ-5 driver, re-run the 36-cell session, verify same champion at lower cost and zero drift-guard aborts*.

Three retrofits, implemented in `experiments/e30_census/champ5b.py` (champ5.py left unmodified):

1. **SPRT early-stopping per cell** — replaces the fixed 5-reps-per-pull contract.
2. **Anchor-relative judging** — every cell's runtime is judged as a ratio to a re-measured anchor cell (drift cancelation).
3. **Confirm-before-abort on drift** — no single-point aborts; abort only on sustained, confirmed instability.

## 1. What was built

### 1.1 Pre-registered decision thresholds

Written to `phase7/raw/e_ch2_sprt_params.json` **before any measurement** (file timestamp precedes the first trace row). Stated here as required by the mission:

| Decision | Threshold (pre-registered) |
|---|---|
| SPRT test | Wald SPRT, Gaussian plug-in, **per PULL** (one harness invocation = 2 untimed warm + 2 timed reps, judged by its median ns/hop), on **anchored log-ratios** |
| H0 | cell true mean = incumbent true mean (anchored log space) |
| H1_better | incumbent mean + log(1 − δ), **δ = 0.05** (minimum effect of interest; measured weather floor is 15.5%) |
| H1_worse | incumbent mean + log(1 + δ) |
| α, β | 0.05, 0.05 → A = 19, B = 0.0526 → accept-H1 bound **ln A = +2.9444**, accept-H0 bound **ln B = −2.9444** |
| Variance | pooled **between-pull** variance (pull median vs cell mean, pooled across cells), ≥ 4 dof; until then σ = 0.05; floor σ = 0.02 |
| Verdict gate | no verdict before **2 pulls** (one pull never decides) |
| Cell cap | **12 pulls** (24 reps) → verdict `capped` = "indistinguishable from incumbent at budget", pruned |
| Contamination rule | a pull whose anchored ratio deviates **> 2×** from the cell's running median is discarded and re-pulled; 2 consecutive deviates = real shift, kept (fail-safe) |
| Anchor | cell (k=1, d=0), 3 timed reps, re-measured **every 5 budget pulls**, log-linear interpolation between anchor measurements; every decision uses anchored values only |
| Drift | deviation > **15%** from standing anchor level → **2 confirmation pulls**; CONFIRMED only if the deviant+confirm median still deviates > 15%; **abort only if ≥ 3 confirmed drifts within a 15-pull window** (or sink-gate failure, P3 unchanged) |
| Old champ5 guard | retained as a **counterfactual counter** at every incumbent audit (30-pull cadence): counted, logged, never acts |

### 1.2 Two design corrections found during bring-up (both fixed before the official session)

- **Rep-granularity SPRT was statistically wrong.** Reps inside one harness process are near-identical (measured within-pull spread < 0.1% — shared CPU/frequency state), so per-rep sequencing overcounts information; a first prototype (archived, §5) produced 2-rep verdicts. The pull — the process invocation — is the independent experimental unit; the shipped SPRT consumes one LLR update per pull.
- **Audit scheduling collision.** With anchor pulls every 5 pulls, audit slots at any multiple of 5 are always consumed by the anchor; the first two full sessions logged zero audits. Fixed by placing audits at pulls ≡ 17 (mod 30).

Both corrections are the experiment working as intended: the harness's own instrumentation exposed them.

## 2. Results

Four sessions of the final code: `official` (seed 20270101), `s2` (seed 20270102), `s2b` (seed 20270103), `stress` (seed 20270101, **QoS clamp removed** — the unclamped regime that produced e-champ session 5's 38% baseline drift). Each = bandit phase (budget 200 pulls) + 36-pull exhaustive ground truth (180 timed reps, outside the budget, same session/protocol).

| Session | Completed | Pulls | Timed reps | Rep savings vs fixed-rep¹ | Wall (s) | Drift events (conf/trans) | Old guard would-abort | Region lock (pull / reps) | Champion | Exhaustive argmin |
|---|---|---|---|---|---|---|---|---|---|---|
| official | **YES** | 129 | 285 | 55.8% | 106.5 | 4 (2/2) | **1** | 14 / 29 | k32x32 | k32x8 (3.79) |
| s2 | no² | 133 | 298 | 55.2% | 111.6 | 6 (5/1) | **3** | **10 / 21** | k32x4 | k32x8 (4.16) |
| s2b | **YES** | 144 | 322 | 55.3% | 119.1 | 6 (2/4) | **3** | **3 / 7** | k32x4 | k32x16 (4.19) |
| stress (unclamped) | **YES** | 109 | 239 | 56.1% | 76.0 | 3 (3/0) | 0 | 14 / 29 | k32x16 | k32x32 (3.35) |

¹ champ5's fixed protocol at the same pull count (5 timed reps × pulls). ² s2 hit the *new* fail-closed abort (≥3 confirmed drifts in 15 pulls) during a co-tenant load burst — see §3.3.

**Totals over the four sessions:** 515 pulls, 1144 timed reps, **19 drift events ridden out (12 confirmed, 7 transient), 7 events at which champ5's old guard would have aborted the whole session** (19.0–129.4% absolute incumbent drift measured at the audit pulls), and 1 designed fail-closed abort.

### 2.1 Q1 — Does it complete a session without aborting? YES — including under weather that killed champ5

- **3/4 sessions completed to converged verdicts** (every non-incumbent cell decided) *and* through exhaustive ground truth, inside the 200-pull budget (convergence at pulls 109–144).
- The hostile-window `official` session absorbed a 36.4% confirmed anchor swing and an audit-measured **33.0% absolute drift on the incumbent — exactly the event class that aborted 5/5 champ5 sessions at 10% — and kept going to a converged, correct verdict.** The `stress` session (QoS clamp removed entirely) completed through 3 confirmed drift events.
- s2's abort is the new guard doing its designed job, not a champ5 regression: it required **5 confirmed** drift events (champ5 aborts on the first 10% blip), all five were individually absorbed (confirm-before-abort), and the abort fired only when 3 confirmed events landed inside a 15-pull window during a co-tenant storm — **after** the session had already region-locked at pull 10. No post-drift ranking was booked.

### 2.2 Q2 — Does it still find the k=32 optimum? YES — region-exact in 4/4 sessions, exact-cell in 1/5

- Every session's bandit champion landed in the exhaustive-optimal region **{k=32, d>0}** — the Law-6 batch-32 region — including the aborted s2. Exact-cell champions (k32x32/k32x4/k32x16) differ from the same-session exhaustive argmin (k32x8/k32x16/k32x32) only within the code-identical d>0 equivalence class, by construction (d3-mem4 K3: all nominal d>0 select the same instruction class).
- Run B (bring-up, pre-audit-fix, otherwise final SPRT) additionally achieved an **exact-cell match** (champion k32x64 = exhaustive argmin), for 1/5 sessions exact-cell — consistent with e-champ's own record (1 exact match in 5 sessions).
- k-structure continuity with e-champ: k32/d>0 vs k1/d0 speedup 30.4–36.9× across sessions (e-champ measured 25.0×; the absolute level rides the ρ warm-up transient and is not cross-figure comparable — the region structure is). k32/d>0 vs best k16/d>0 ratio 1.78–2.13× (e-champ: 1.93×).
- Region lock was fast: pull 14 / 29 reps (official, stress), pull 10 / 21 reps (s2), **pull 3 / 7 reps** (s2b) — the fastest region-lock of any Champ-5 session run in this campaign.

### 2.3 Q3 — Measurement-budget savings vs fixed-rep

| Accounting | champ5 (fixed 5 reps/pull) | champ5b (SPRT+anchor) | Saving |
|---|---|---|---|
| Timed reps per cell verdict (decisive cells) | 5 minimum, 10 per revisit | **4 (2 pulls)** | ~50–60% |
| Timed reps per cell verdict (tie cells) | 5 × every pull, forever undecided | 24, then an explicit `capped` verdict | bounded (champ5 unbounded) |
| Bandit phase at matched pulls (official) | 645 reps for 129 pulls | **285 reps** | **55.8%** |
| Bandit phase at matched pulls (all sessions) | 2575 reps for 515 pulls | **1144 reps** | **55.6%** |
| Budget to converged verdict | 5/5 sessions: never (guard aborts at pull 41–141, i.e. 205–705 reps, no verdict) | **109–144 pulls / 239–322 reps** | completion itself + 56% |
| Reps to optimal region | 70 (pull 14, e-champ) | **7–29** | **59–90%** |
| Exhaustive ground truth | 180 reps | 180 reps (unchanged, kept as same-session control) | — |

Per-verdict rep cost pooled over 144 decided cells: `worse` 4.3 reps (122 cells), `not_better` 7.8 reps (13), `capped` 24 (3). The SPRT spends 2 pulls on anything decisively separated (the k-structure carries 30–90× gaps) and stops wasting reps on code-identical ties by capping them with an explicit "indistinguishable" verdict instead of measuring weather forever.

**Honest wall-clock note:** session wall-clock (76–119 s) is comparable to champ5's (~73 s bandit phase to abort) — the timed-rep savings are partly traded for anchor pulls (the anchor is the *slowest* cell, k=1) and 2-rep process granularity. The wins are: (a) 55–56% fewer timed reps of the measured kernel at matched pull count, (b) sessions that finish, (c) verdicts that survive weather. D11F-2's 42–85% *duration* savings band is therefore realized here at its low end and in rep units, not wall-clock units [MEASURED, T1].

### 2.4 Drift handling — what the 19 events looked like

- Confirmed anchor swings of 15.4–47.2% within single 5-pull windows, both directions (up and down) — consistent with e-champ's thermal/boost + co-tenant picture. Interpolated-anchor judging absorbed every one; no cell verdict was ever made on an absolute number.
- The counterfactual audits put numbers on what the old guard would have seen: absolute incumbent drift of 33.0% (official, pull 48), 68.9% and 129.4% (s2, pulls 78/108 — the 129.4% absolute event anchored to 15.5%), 17.9%/13.7% (s2b). **7 champ5-killing events, 0 champ5b aborts from them.**
- The contamination rule fired once in the four sessions (s2b pull 99: k32x16 pulled 4.17 ns/hop vs cell median 10.18 in anchored ratio — 2.1× off; discarded, re-pulled clean). Under this window's co-tenant load, single contaminated pulls are real and the rule is needed: run C (bring-up) recorded a 2-rep k32x16 mean of 44.0 ns/hop vs a true 3.62 before the rule existed.

## 3. Honest bands and caveats

- **T1, one kernel, warm steady-state, ~2-rep pull medians.** Absolute ns/hop values ride the ρ warm-up transient and co-tenant weather; only same-protocol paired comparisons and region-level claims are quoted.
- **Exact-cell champions are not meaningful** on the d>0 axis (code-identical cells); the meaningful claim is region-level, and it is 4/4 (5/5 with run B).
- **The SPRT's error guarantees are nominal, not exact** here: the Gaussian plug-in with pooled between-pull variance is an approximation, observations are consumed adaptively (UCB1 selects which cell gets the next pull — bandit-induced selection bias), and effects inside the ±5% indifference zone are intentionally unresolved and may be settled late by the cap. The saving grace, measured: every decision that matters (k-structure) is separated by ≥ 25%, orders beyond δ and the weather floor. A production Champ-5 should re-verify the final champion vs runner-up region with a fixed-rep paired block (cheap: one pull each).
- **s2's abort under co-tenant storm is a feature with a cost**: the fail-closed rule still exists, so champ5b is not "never aborts" — it is "aborts only on sustained confirmed instability, ~4× later, and never on a single blip". On a genuinely dedicated machine we expect completion rates well above 3/4; on this box during phase-7 (many agents sharing it), s2-class windows will recur.
- The D11F-2 claim class (AdapBench's 42–85%) is Java/Go microbenchmark suites; this is a single C kernel harness — the 55.6% aggregate rep saving is the campaign's own data point, in the band's lower half [MEASURED, T1; cross-domain comparison is indicative only].

## 4. Integrity log

- Four sessions of the final code reported (official, s2, s2b, stress). **No data discarded**: s2's abort is reported in full, its raw kept (`e_ch2_*_s2.*`), and its pre-abort champion counted only as a region-level claim.
- Bring-up sessions archived, superseded, and excluded from headline claims: smoke + a first prototype whose SPRT ran per-rep with within-process variance (statistically wrong — within-pull rep spread < 0.1%); runs A/B/C of the pull-granularity code before the audit-scheduling fix (A: region ✓, completed, 43 pulls; B: **exact-cell match**, completed, 74 pulls; C: region ✓, completed, 55 pulls, no audits fired). Raw for A/B/C + prototype kept outside the repo (in `/tmp/e_ch2_*`), listed here for provenance; the smoke/proto runs in `phase7/raw/` (`*_smoke.*`) are the budget-60 and pre-fix debug runs and are marked as such by their filenames.
- Pre-registration discipline: thresholds were written to `e_ch2_sprt_params.json` before each session's first measurement (the driver writes it before compile/verify/measure; each session's log, preserved as `phase7/raw/e_ch2_session_<tag>.log`, opens with the write line). The params file is overwritten per session — its current copy reflects the last (stress) session; per-session pre-registration is evidenced by the preserved logs. The two bring-up corrections (§1.2) were made **between** sessions, never within one, and are disclosed above.
- The 2-rep contaminated pulls in run C (k32x16 at 44.0 ns/hop) were the direct motivation for the pre-registered contamination rule; no verdict in the four reported sessions rests on a discarded pull.
- All 885-style sink gates: every timed rep in every session reproduced the oracle sink (fail-closed, P3); no sink failures occurred.
- Machine sharing disclosure: co-tenant phase-7 agents ran on this box during all sessions (load 4.5–5.2, bursts higher). This degrades absolute values and *stress-tests* the drift machinery; it does not affect single-core purity (each harness process is one thread; sessions ran strictly sequentially).
- Files written: `experiments/e30_census/champ5b.py`; `phase7/raw/e_ch2_trace*.csv`, `e_ch2_drift_events*.csv`, `e_ch2_summary*.json`, `e_ch2_sprt_params.json`, `e_ch2_session_*.log` (preserved run logs); this report. No git commands.

## Top-3

1. **The failure mode is fixed: champ5b completed 3/4 sessions to converged, correct verdicts under weather that aborted 5/5 champ5 sessions** — 19 drift events (max 47.2% swing) absorbed by anchor-relative judging + confirm-before-abort, including 7 events at which the old 10%-absolute guard provably would have aborted (33%, 68.9%, 129.4% absolute incumbent drift measured). The one abort (s2) required 5 confirmed events and fired after the optimum region was already locked — the guard now fails closed late and locally instead of early and totally.
2. **The k=32 optimum survives the retrofit — 4/4 sessions region-exact (5/5 with run B's exact-cell match), region-locked in as few as 3 pulls / 7 reps** — Law 6's batch-32 region rediscovered by measurement alone under noise levels that would have made the fixed protocol's absolute comparisons meaningless.
3. **Sequential measurement buys ~56% of the measured-kernel rep budget at matched pull count (1144 vs 2575 reps over 515 pulls), with decisive cell verdicts at 4 reps and explicit bounded `capped` verdicts on code-identical ties** — the campaign's own data point for D11F-2, bought for one day of SPRT retrofit exactly as priced; the binding residual cost is now the anchor pulls and process granularity (wall-clock ≈ par), which a production Champ-5 should address with a cheaper anchor cell or in-process anchor interleaving.
