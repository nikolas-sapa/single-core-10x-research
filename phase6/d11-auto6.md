# d11-auto6 — Wave 6 (FINAL): closure audit for Division 11 — automated discovery

**Division:** Automated discovery (Phase 6, Division 11)
**Worker:** d11-auto6 (worker 6/6 — closure mandate)
**Date:** 2027-01-01
**Repo rule compliance:** no git commands; this file only; all new entries STAGED for the phase-6 DB editor.

## What I read (mandatory, before searching)

- `AGENTS.md` (full) — evidence-label rules, T1/T2/T3 discipline, single-core purity.
- `FINDINGS_MAP.md` (full) — phase 1–6 status, STRONG/WEAK/PENDING grades, relaunch queue.
- `phase6/SYNTHESIS.md` (full, incl. all three addenda: wave-5 falsifiers, E3.0b, the executable composition model) — the division's contributions (Champ-5, the two-regime/two-layer laws, the verification bottleneck) as the synthesizer currently carries them.
- `phase6/NOVELTY_DB.md` (4,072 lines, waves 1–5 + wave-5b merged, 414 entries) — full outline; full reads of Division 11 sections (D11-1..7, D11B-1..11, D11C-1..6, D11D-1..10, D11E-1..8), the ECHAMP-1 entry and the e-law2x/ELAW-1 wave-5b merge record, the wave-5 merge totals, and the amendments to D11D-2 (QoS decomposition, no-arm64-affinity, drift-guard weather floor).
- **All five Division-11 sibling reports read in full:** `d11-auto1.md` (AlphaDev program, two-regime law, three staged search applications), `d11-auto2.md` (SPIRAL/FFTW/OSKI/Orio/Ansor, the 1.05–1.23× heuristic-space ceiling, STOKE 1.6×, Souper ~2%, patent prior-art note), `d11-auto3.md` (Peled/PPF/IPCP/DTAP/Prodigy, learned branch/scheduling policies, the D11C-6 combination-space negative answer + Champ-5 spec), `d11-auto4.md` (Champ-5 costing 5–6 days, pitfall triad, post-2024 learned-compiler ledger), `d11-auto5.md` (pulse-superopt, Trivet, the verification bottleneck, LPO/Lampo, Souper archive, EPSO).
- Campaign measurement artifacts touched: `phase6/e-champ.md` (full — the executed Champ-5 prototype), phase-5 pinned/QoS amendment notes grepped where Division-11 entries cite them.

## Method

- Deconfliction first: grep sweeps across phase4/phase5/phase6 DBs + compendiums + all sibling reports for every candidate gap term (`active learning`, `benchmark generat`, `workload generat`, `fuzz`, `COZ/causal profil`, `SimPoint`, `SPRT/sequential test`, `adaptive sampl`, `Bayesian`, `surrogate simulator`). Each candidate's absence verified by zero hits before staging.
- 5 web searches (all successful, no 429s encountered) + 2 direct primary-source fetches (arXiv abstract pages for AdapBench arXiv:2611.01255 and WEDGE arXiv:2505.23471 — both read from arxiv.org this session) + 1 primary PDF fetch (COZ, UMass TR UM-CS-2015-008; pdftotext, §3.3–3.4 read for the single-thread semantics check).
- Every number below is from a primary page read this session or carries an explicit caveat. One candidate lane (surrogate models for µarch simulation) was checked and DROPPED — see integrity log.

## 0. Deconfliction — what is catalogued and NOT re-logged

**The division's five prior waves, as banked (grep-verified against the 414-entry DB):**

- **Wave 1 (d11-auto1):** the AlphaDev program — AlphaDev in libc++ (D11-1), base-case composition (D11-2), AlphaEvolve (D11-3), Presage (D11-4), FunSearch (D11-5), KernelEvolve boundary (D11-6), three forward search applications (D11-7), the **two-regime law** (learned heuristics = polish ≈1.5%; search-with-measurement = discovery up to 23%).
- **Wave 2 (d11-auto2):** representation-space search (SPIRAL D11B-1, FFTW D11B-2, OSKI D11B-3, Orio D11B-4, Ansor/Chameleon D11B-5), the **two-layer law** with the 12% oracle bound (D11B-6), STOKE production 1.6× (D11B-7), Souper ~2% (D11B-8), stochastic RA (D11B-9), ILP scheduling ≤8% (D11B-10), patent prior art (D11B-11).
- **Wave 3 (d11-auto3):** learned µarch policies — Peled ISCA'15 (D11C-1), PPF/IPCP/Voyager (D11C-2), DTAP/Prodigy (D11C-3), BranchNet/MLP-TAGE (D11C-4), Delay & Bypass (D11C-5), and the **D11C-6 negative answer** (no system searches algorithm × layout × SIMD × prefetch jointly) + the Champ-5 spec.
- **Wave 4 (d11-auto4):** Champ-5 costing (OpenTuner/ytopt/ml-suite survey; 5–6 engineering days), the **measurement-pitfall triad** (QoS drift, cache-wash, sink elision — D11D-2, since amended by d8-os5 + e-champ), post-2024 learned-compiler ledger (MLGOPerf, AutoPass, IntOpt, T-LLM, LLM Compiler — D11D-3).
- **Wave 5 (d11-auto5):** the superoptimization frontier — pulse-superopt (D11E-1), Trivet (D11E-2), the **verification bottleneck** (D11E-3), LPO/Lampo (D11E-4), the Souper archive event (D11E-5), LLM-Vectorizer 38.2% coverage (D11E-6), EPSO (D11E-7), boundary set (D11E-8).
- **Executed by experiment workers:** ECHAMP-1 (e-champ) — the Champ-5 prototype ran: bandit finds the exhaustive optimum at 39% of budget; **the binding cost is the measurement environment** (all 5 sessions aborted on the 10% drift guard; code-identical cells spread 15.5%); Law-2 exception admitted qualified as E1 by e-law2x.

**Adjacent coverage elsewhere in the DB (checked, not mine):** f11a's phase-5 lane (MLGO, RL pass ordering, learned cost models, agentic autotuning, SuperCoder, the bandit falsifier that became Champ-5); phase-4 D8 measurement-methodology entries (EV-1 paired A/B + Welch, Kalibera–Jones CIs, Mytkowicz-class confounds via d11-auto4's anchors); d3-mem4's H-BDP/harness protocols.

**This worker's verified-absent gaps (the closure audit's new items):** grep-verified zero hits in every catalogue for `COZ|causal profil`, `active learning`, `AdapBench`, `SPRT|sequential test`, `WEDGE|PERFFORGE|performance-stressing input`, `fuzz` (in the performance-fuzzing sense — compiler *correctness* fuzzing is also absent but is out of lane), `surrogate simulation`. The mission-named gaps — **automated benchmark generation for falsifiers** and **active learning for measurement** — are genuinely never searched by waves 1–5. Both are priced below (D11F-1, D11F-2), plus one verified boundary entry (D11F-3, COZ).

---

## 1. The coverage audit — what five waves searched, and how saturated each seam is

| Seam (division space) | Waves | Key banked results | Saturation verdict |
|---|---|---|---|
| RL/evolutionary/LLM kernel & algorithm discovery (AlphaDev program) | 1 | D11-1..7; two-regime law | **Saturated.** Every named system priced; forward applications staged as D11-7 with inherited falsifier slots. |
| Classical measured-oracle search (formula/format/schedule space, 1998–2020) | 2 | D11B-1..5; two-layer law; 12% oracle bound (D11B-6) | **Saturated.** The 1.05–1.23× heuristic-space ceiling is fixed by six independent systems over 25 years; representation-space band 1.5–4× measured across five systems. |
| Learned µarch policies (prefetch/branch/scheduling) | 3 | D11C-1..5 | **Saturated.** Both poles of each lane priced (positive + negative); branch lane closed by capacity argument; prefetch lane law-bounded (max() vs batch). |
| Combination-space search (the campaign's own lattice) | 3–4 + e-champ | D11C-6 negative answer; D11D costing; **ECHAMP-1 measured** | **Closed by execution.** The prototype validated the premise (bandit = exhaustive at 39% budget) and measured the binding cost (environment, not search). Full Champ-5 (4-axis, 3 kernels) remains the one queued scale-up — an experiment item, not a discovery gap. |
| Superoptimization & verification economics | 5 | D11E-1..8; verification bottleneck; Souper archive | **Saturated.** Search-collapsed/certification-binding reframe banked; deployment channels (upstream patches, cached rules, verifier-captive domains) enumerated. |
| Autotuning infrastructure & measurement hygiene | 4 (+amendments) | D11D-1..2; d8-os5 QoS decomposition; e-champ drift floor | **Saturated** on tooling; **one named gap remains open — see D11F-2** (the measurement layer itself was never automated). |
| **Automated falsifier / workload generation** | — | **absent (zero grep hits)** | **Never searched.** Priced as D11F-1. |
| **Active learning / sequential testing for measurement** | — | **absent (zero grep hits)** | **Never searched.** Priced as D11F-2. |
| Causal/perturbation profiling | — | **absent (zero grep hits)** | Never searched; verified as degenerate-on-one-thread as built. Boundary entry D11F-3. |
| Surrogate µarch simulation / active learning for DSE | — | checked, no admissible primary source found | **Dropped** (integrity log). |
| Automated literature/hypothesis mining (meta-automation of the campaign itself) | — | named, judged out of lane | Process tooling, not a performance mechanism; no × possible; not staged. |

**The division's cumulative verdict, now closed in three stages:** automation's binding constraint has migrated twice inside this campaign's own evidence — search collapsed first (LLM/e-graph proposals cheap, D11E-4/5), then **verification** became binding (38.2% Alive2 coverage, hours/kernel SMT, D11E-3), and e-champ measured the third stage: at campaign scale, **the measurement environment** (15.5% code-identical spread, drift-guard aborts, QoS/uncore axes) is the binding cost, with search nearly free (~10 s for the optimal region). Each stage has a catalogued response (certificate replay; verifier-captive domains; pitfall triad + protocol rules) — but the third stage's *automation* response (adaptive/sequential measurement control) is exactly what was never searched. That is the division's one remaining open seam, and it is priced below.

---

## 2. New staged entries (closure wave)

### D11F-1 — Automated falsifier generation: WEDGE/PERFFORGE synthesize performance-stressing inputs that expose residual inefficiency in "optimized" code — the campaign's red-team lane, automated [ACADEMIC, primary abstract fetched]

- **Staged by:** d11-auto6. **Label:** [ACADEMIC — arXiv:2505.23471, abstract read on arxiv.org this session; numbers below are the abstract's own]. **Tier:** T2 (methodology/red-team automation).
- **Mechanism:** given a program under test, WEDGE synthesizes explicit *performance-characterizing constraints* (branch conditions that partition the execution space into performance-specific regions) and integrates them with a coverage-guided fuzzer, so input generation is rewarded for reaching inefficient implementations. Its released test corpus (PERFFORGE) shows that code claimed optimized by existing LLM-based approaches (and CodeContests test inputs) still harbors **significant slowdowns** the standard inputs never trigger.
- **Novelty vs DBs:** zero hits (`WEDGE`, `PERFFORGE`, `performance-stressing`, `fuzz`). The campaign's fairness infrastructure (rt-c5's fair-baseline arm, the ρ-cycle trap, Sattolo correction) was all built by *human insight into specific inputs*; no DB entry automates the *generation* of adversarial workloads. This is the automated twin of the campaign's own red-team discipline — and the direct answer to the mission's named gap.
- **Single-core compliance:** full — inputs for single-thread kernels; the fuzzer is offline tooling.
- **Honest band:** not a speedup mechanism; it *prices* others. Its measured claim class: WEDGE inputs reveal substantial slowdowns in code that passed standard-benchmark optimization claims — i.e., it is a falsifier of speedup generality.
- **Implementation cost:** low — PERFFORGE is released; WEDGE's recipe (branch-condition partitioning + coverage-guided rewards) is clonable onto the campaign harnesses in ~2–3 days.
- **Cheapest falsification experiment (1 day):** run WEDGE/PERFFORGE-style input synthesis against the **C5 composed portfolio's chained kernel**: if generated inputs exist where the portfolio's fair-baseline gain falls below the measured 1.5–2.7× warm band (e.g., input distributions that shift residency regime or ρ-structure), the portfolio's workload-generality claim is falsified; if no generated input escapes the band, the campaign's red-team discipline is confirmed as *sufficient* on this kernel — either outcome is a result.

### D11F-2 — Active learning for measurement: sequential early-stopping and prioritization for benchmark suites measured at 42–85% duration savings — the automation layer e-champ's drift problem is missing [ACADEMIC, primary abstract fetched]

- **Staged by:** d11-auto6. **Label:** [ACADEMIC — AdapBench, arXiv:2611.01255, abstract read on arxiv.org this session; the sequential-testing frame is standard statistics, e.g., Wald's SPRT]. **Tier:** T2 (methodology/harness automation; direct input to the queued full Champ-5).
- **Mechanism:** AdapBench is an online scheduler for microbenchmark suites: it makes at-runtime decisions to (a) **prioritize the most informative benchmarks** and (b) **early-stop each one once enough evidence accumulates to accept or reject a performance-change hypothesis** — i.e., sequential hypothesis testing (SPRT/group-sequential class) over rep counts, plus information-driven scheduling over the suite. Measured: at matched 90% change detection and matched false-positive rate, it saves **42% of aggregate execution duration** on Java microbenchmark projects and **85%** on Go projects with zero false positives, scheduling overhead <0.001%.
- **Novelty vs DBs:** zero hits (`AdapBench`, `active learning`, `SPRT`, `sequential test`, `adaptive sampl`). The DB's measurement entries are all *discipline* (EV-1 protocol, D11D-2 pitfall triad, pinned-QoS rules, drift guard) — fixed-n, human-designed, fail-closed. **Nobody priced adapting the measurement effort itself.** e-champ's measured finding (search nearly free; environment binding; all 5 sessions aborted on a fixed 10% guard; mitigation list "confirm-before-abort, anchor-relative judging, shorter sessions" hand-designed) is precisely the problem this class solves: reps-per-verdict becomes a sequential decision, and drift detection becomes an evidence-accumulation problem instead of a fixed threshold.
- **Single-core compliance:** full — measurement-layer machinery; zero effect on the code being measured.
- **Honest band:** not a speedup mechanism; it buys **experiment budget** (42–85% duration savings at matched statistical guarantees, on the same problem shape as the campaign's harness). For Champ-5's queued 3-kernel full run this is the difference between ~1 and ~2 machine-days, and — more importantly — sequential tests *bound the damage weather can do* (they stop when the evidence is clear, so fewer post-drift comparisons ever happen).
- **Implementation cost:** low — SPRT over paired Welch deltas inside `champ5.py`, ~1 day; the prioritization half is already the UCB1 bandit (ECHAMP-1).
- **Cheapest falsification experiment (1 day):** retrofit sequential early-stopping to the existing Champ-5 prototype driver; re-run the 36-cell session; verify (a) same champion as exhaustive at ≤60% of the reps, (b) zero drift-guard aborts that the fixed protocol had. If sequential testing cannot match the fixed protocol's verdicts at lower cost on this harness, the entry downgrades to CI-scale relevance.

### D11F-3 — COZ / causal profiling: verified degenerate on one thread as built — but the perturbation probe is the cheapest software-only substitute for the environment-blocked EV-2 [PROVEN (mechanism read from primary) + MODEL (the probe proposal)]

- **Staged by:** d11-auto6. **Label:** mechanism [PROVEN, primary PDF read: Curtsinger & Berger, "COZ: Finding Code that Counts with Causal Profiling," ASPLOS 2015 / UMass TR UM-CS-2015-008, §3.3–3.4]; the probe proposal [MODEL, unrun]. **Tier:** boundary + methodology proposal.
- **Mechanism (verified):** COZ measures the *causal* impact of optimizing a line via "virtual speedups": it pauses **all other threads** while the selected line runs, measuring end-to-end progress-point period change. §3.3–3.4 confirm the mechanism is pause-other-threads — **on a single-threaded program there are no other threads to pause**, so causal profiling as built reduces to ordinary time attribution on one core. (The paper's single-thread reference point is Mytkowicz et al.'s delay-insertion validation of profilers — a *perturbation* idea, not causal attribution.)
- **Novelty vs DBs:** zero hits; and the DB's attribution layer (EV-2/kperf PMU) is **environment-blocked** — FINDINGS_MAP lists it as a PENDING unlock. That makes the honest spinoff worth staging: **a delay-injection slack probe.** Insert a measured, parameterized delay at a chosen program point (post-load, pre-dependence; around a prefetch arm) and measure end-to-end latency change: the response curve directly reads out how much latency-hiding slack (MLP headroom, prefetch distance payoff) exists at that point — the same question EV-2's MSHR-occupancy run was staged to answer for the pending Law-2/E1 mechanism decision, without any PMU. This is perturbation-based attribution, single-core-clean, and costs ~½ day on the existing e_law2x harness.
- **Honest band:** 0× direct (attribution, not optimization); the probe's value is deciding E1's mechanism (schedule-heal vs lookahead-extension) before EV-2 unlocks.
- **Cheapest falsification experiment (½ day):** on `e_law2x.c`, inject delays of 0/25/50/100 ns after the issue-phase load at (k=32, d=0) vs (k=32, d=4): if the prefetched arm's curve is flat (no slack left) and the un-prefetched arm's curve shows recoverable time, the lookahead-extension mechanism wins; the inverse supports schedule-healing. Either result resolves E1's candidate mechanism at software cost.

---

## 3. Integrity log — dropped / unverifiable threads

- **Surrogate models / active learning for µarch simulation** (learned performance models to skip ChampSim-class simulation): searched; the returned sources were generic engineering-surrogate surveys and non-CPU domains (analog design, scientific simulation) — no admissible primary source pricing learned surrogates for *single-core CPU performance* simulation within budget. **Dropped per the no-invention rule.** Note: the campaign's need is partially served by catalogued items (llvm-mca static census in E3.0-lite; d11-auto2's surrogate-rank pattern), so the loss is small.
- **COFFE** (a second performance-test-generation system named in one search result): could not be pinned to a primary source this session; WEDGE alone carries the gap. Dropped.
- **"Rethinking Code Performance Benchmarks for LLMs" (arXiv:2607.07619) and the benchmark-gaming anecdotes** surfaced in search: plausible corroboration for D11F-1's motivation, but the specific claims (e.g., a 10× unseen-workload regression) were not verified on a primary page this session. Dropped; WEDGE's own abstract makes the necessary point verifiably.
- **"Stop Guessing When to Stop Testing" (arXiv:2607.08522)** — sequential model evaluation; surfaced only via search synthesis. Not fetched; logged here so the DB editor knows it exists as a possible second leg for D11F-2, unbanked.
- **SimPoint** (phase-based simulation sampling) — one grep hit only inside phase4's simulation-cost note (not an entry); sampled simulation is orthogonal to the campaign's measured-harness discipline (we measure real runs, not simulate); not staged.
- **Meta-automation of the campaign's own research loop** (LLM literature-mining/hypothesis generation): named in the audit table, judged process tooling with no × — not staged.

---

## 4. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11F-1 | WEDGE/PERFFORGE (arXiv:2505.23471): performance-stressing input synthesis via performance-constraint partitioning + coverage-guided fuzzing; reveals significant slowdowns in code standard inputs certify as optimized | T2 | ACADEMIC (abstract-verified) | automated falsifier generation — the red-team lane, automated; falsifier = input-synthesis attack on the C5 portfolio's gain band, 1 day |
| D11F-2 | AdapBench (arXiv:2611.01255) + the SPRT frame: sequential early-stopping + prioritization for microbenchmark suites; 42–85% duration savings at matched 90% detection/FPR | T2 | ACADEMIC (abstract-verified) | active learning for measurement — the automation layer the D11D-2 pitfall triad lacks; falsifier = sequential retrofit of the Champ-5 driver, 1 day |
| D11F-3 | COZ causal profiling verified degenerate on one thread (pause-other-threads mechanism, ASPLOS'15 primary read) + the delay-injection slack probe as the software-only EV-2 substitute | boundary + proposal | PROVEN (mechanism) + MODEL (probe) | perturbation attribution without PMUs; falsifier = E1 mechanism decision on e_law2x, ½ day |

---

## 5. Closure verdict

**The division is closed.** Six waves covered every seam of the automated-discovery space with primary-sourced, evidence-labeled entries:

- **Discovery mechanisms:** RL/evolutionary/LLM kernel discovery (AlphaDev program, shipped), classical measured-oracle search (SPIRAL/FFTW/OSKI/Orio/Ansor), LLM compiler agents, superoptimization (STOKE/Souper→pulse-superopt/LPO/EPSO), learned µarch policies — all priced, with two cross-cutting measured laws (two-regime, two-layer) and one quantified reframe (search→verification→measurement binding-constraint migration).
- **The campaign's own automation:** Champ-5 went from spec (D11C-6) → costing (D11D) → executed prototype (ECHAMP-1) → an admitted composition-law amendment (E1) — the division didn't just catalog, it produced the campaign's first automated search measurement.
- **The two never-searched seams the mission named are now priced** (D11F-1 automated falsifier generation; D11F-2 active-learning measurement), each with a ≤1-day falsifier on harnesses the campaign already owns. Neither is a speedup mechanism; both are *honesty/budget infrastructure* — which is where this division's residual value correctly sits.

**Handed to the synthesizer (open items, all experiment-queue, not discovery gaps):**
1. Full 4-axis Champ-5 (3 kernels) with the D11F-2 sequential retrofit and the ECHAMP-1 drift mitigations — ~1 week per d11-auto4, reduced machine time by D11F-2's measured class.
2. D11F-1's input-synthesis attack on the C5 portfolio band — the automated twin of rt-c5.
3. D11F-3's slack probe for the E1 mechanism decision — software-only, ahead of any EV-2 unlock.
4. EV-2 remains environment-blocked (other divisions' dependency).

**What a wave-7 worker in this space would find:** nothing new in the discovery seams — they are saturated at the priced-band level; the only live surface is *running* the three items above. I recommend no relaunch.

## Top-3

1. **D11F-2 — the measurement layer itself was never automated, and the field measured the fix:** e-champ proved search is nearly free and the environment is the binding cost (all 5 sessions drift-aborted, 15.5% code-identical spread); AdapBench (arXiv:2611.01255, abstract-verified) proves sequential early-stopping + prioritization saves 42–85% of suite duration at matched statistical guarantees. One day of SPRT retrofit on `champ5.py` closes the division's last unpriced seam and de-risks the queued full Champ-5.
2. **D11F-1 — automated falsifier generation (WEDGE/PERFFORGE, arXiv:2505.23471, abstract-verified):** performance-constraint-guided input synthesis that exposes significant slowdowns in code standard inputs certify as optimized — the campaign's rt-c5/Sattolo/ρ-cycle red-team discipline, automated; the 1-day test attacks the C5 portfolio's 1.5–2.7×/3.3–5.9× fair-baseline band with generated inputs instead of human insight.
3. **The three-stage binding-constraint migration, now fully measured inside the campaign** (search collapsed → verification binding, D11E-3 → measurement environment binding, ECHAMP-1): the division's final synthesis is that automation's frontier moved twice within 18 months of primary literature and once within the campaign's own experiments — and every stage's response (certificate replay, verifier-captive domains, pitfall triad + the now-staged sequential-measurement layer, D11F-2) is catalogued. COZ (D11F-3) additionally verified as degenerate-on-one-thread, preventing a future worker from staging a parallel-only tool as single-core attribution machinery.
