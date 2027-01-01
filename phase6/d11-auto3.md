# d11-auto3 — Learned policies for microarchitecture decisions, and the combination-space question

**Division:** Automated discovery (Phase 6, Division 11)
**Worker:** d11-auto3 (worker 3/6)
**Date:** 2027-01-01
**Repo rule compliance:** no git commands; this file only; all entries STAGED for the phase-6 DB editor.

**Inputs read (deconfliction sources):**
- `AGENTS.md` (evidence rules, labels)
- `FINDINGS_MAP.md` (full)
- `phase4/NOVELTY_DB.md` (full)
- `phase5/NOVELTY_DB.md` (grep sweeps: `pythia|vulcan|prefetch|branch pred|perceptron|TAGE|policy|RL|DNN|neural`; targeted reads of the f11a sections ~lines 1660–1960)
- `phase6/NOVELTY_DB.md` — **re-read mid-session after the wave-2/3 merge grew it from 877 to ~1,887 lines**; full outline + full reads of Division 11 (wave 1: d11-auto1, wave 2: d11-auto2), Division 3 wave-2 (d3-mem2, lines 1152–1208), Division 2 wave-2 scheduling entries (D2E2-6/7), and Appendices A/B
- Sibling collision check: all `phase6/*.md` reports existing at write time (23 files incl. the wave-3 `d1-front3`, `d2-exec3`, `d5-compiler3`, `d7-data3`); Division-11 siblings `d11-auto1.md` and `d11-auto2.md` read in full

**Method:** 11 web-search attempts (9 successful, 2 rate-limited 429s — paced with 45–50 s backoffs, no hammering) + 5 direct primary-source fetches (defuddle/curl): the intelligent-prefetching survey (arXiv:2606.09955), the MLP-TAGE abstract (arXiv:2612.49777), the Peled ISCA'15 PDF (Technion primary), the Prodigy HPCA'21 camera-ready PDF (Michigan primary), one failed PDF fetch (ALT — gated; numbers taken from the arXiv abstract page instead). Citation chains followed both directions from the survey's taxonomy tables.

---

## 0. Deconfliction — what is catalogued and NOT re-logged

**Checked and excluded (grep-verified across phase4 + phase5 + current phase6 DB + compendiums):**

- **HW RL prefetchers** (Bingo/Pythia/MLOP/Sandbox): phase4 DB memory section. Pythia is the RL-prefetcher pole — not re-logged.
- **Learned-delta prefetch statistics** (Hashemi ISCA'18 LSTM, 50% of misses/~5k deltas; Peled–Weiser cited as ACM TECS 2019 name-drop; arXiv Pointer-Chase Prefetcher 1801.08088): **d3-mem2, D3M2-3** (wave-2 merge). The *mechanism class* is theirs; my entries below extend the *policy/automation* angle and the specific uncatalogued claims, with cross-references — no mechanism re-logged.
- **Chase-prediction lineage 1996–2005** (jump pointers, DGP/CPROB, DDMT, push prefetching): D3M2-1. Not touched.
- **Ainsworth–Jones scheduled software prefetch line (TOCS'19, 1.3–2.7× real hardware)**: D3M2-4. My compiler-metadata entries (D11C-3) are the *data-side metadata-to-hardware* class, distinct from scheduled prefetch *instructions* — cross-referenced.
- **AlphaDev/AlphaEvolve/Presage/FunSearch/KernelEvolve + the two-regime law + the three forward proposals (shred policy, representation-switch search, heap-layout policy search)**: d11-auto1 (D11-1..7). Not re-logged. **Note:** d11-auto1's proposal #2 ("search over representation switches") is adjacent to my §5 spec; my spec extends it to the full 4-axis combination lattice and makes it concrete — flagged as an extension, not a new discovery.
- **SPIRAL/FFTW/OSKI/Orio/Ansor + the two-layer search-space law + the STOKE/Souper/regalloc/scheduling boundaries + the pipeline sketch in §12**: d11-auto2 (D11B-1..11). My §5 spec operationalizes their sketch; §5's *verified negative answer* (no existing system searches the joint space) is new evidence, not a restatement.
- **f11a's staged bandit-over-5-lever-config-space falsifier** ("run Compiler-R1's recipe or plain UCB1 over layout × batch × SIMD × prefetch × heap-layout on W2"): phase5. This is the closest existing proposal to my §5 spec; my spec supersedes it with a design (kill criteria, taxonomy split, prior-encoded pruning) — attributed.
- **MLGO (+1.5% QPS), RL pass ordering (IRCompass 1.09×), learned cost models, agentic autotuning cluster**: f11a. Not re-logged.
- **Branch-accuracy side of prediction** (TAGE-SC-L, perceptrons, LLBP, Bullseye — D1F-6, IP-CaT): catalogued. My D11C-4 covers the *learned training/update-policy* lane, absent from every catalogue.
- **Critical-path/criticality scheduling** (Tune HPCA'01 class; phase4's ISCA'01/'16 window-scaling re-derivation; D2E2-6 speculative-scheduling engineering; D2E2-7 baseline-fragility red team): catalogued. My D11C-5 is the *learned-delay* scheduler variant (HPCA'20) plus the uncatalogued data-flow prescheduling prior art — cross-referenced.
- **Phase-4 pre-drop of my own lane:** phase4's DB lists "RL-class prefetchers" generically; nobody catalogued the supervised/classifier prefetcher pole (PPF/IPCP/Voyager), the compiler-metadata-to-prefetcher class (DTAP/Prodigy), the learned branch-training-policy lane (BranchNet/MLP-TAGE), or the learned-delay scheduler (Delay & Bypass). Grep across all current catalogues: **zero hits for every one of these names**.

**My unclaimed gaps (verified):** (1) the supervised/classifier prefetcher pole; (2) compiler-semantic-metadata-to-prefetcher co-design; (3) learned branch-predictor training/update policies (positive + negative poles); (4) learned-delay issue scheduling + data-flow prescheduling prior art; (5) the combination-space question itself — answered below with primary sources, plus the one-page spec.

---

## 1. Discovery D11C-1 — The Peled ISCA'15 result the DB cites but never priced: an RL prefetcher makes *naive pointer code perform like spatially optimized code*

- **Staged by:** d11-auto3. **Label:** [SIMULATED, in-paper — Technion primary PDF read; simulator-based evaluation]. **Tier:** T2 (evidence for the layout lever + automation anchor).
- **Mechanism:** the context-based prefetcher tracks machine + program state as a context and uses RL to approximate *semantic locality* — the relations between data objects implied by the traversal, independent of their physical layout. Reward-driven action selection over prefetch candidates; no compiler involvement, no annotations.
- **Evidence (primary PDF, Peled, Mannor, Weiser, Etsion, ISCA 2015):** speedups **up to 4.3×** over the irregular-applications suite; **2.8× (20% average) on SPEC2006**; +32% average over a no-prefetching baseline; **−76% average vs SMS (up to 2.1×)**; and the headline claim: it **"makes it possible for naive, unoptimized irregular codes to achieve performance comparable to that of spatially optimized code"** — unlike all competing prefetchers, which distinctly favor spatially optimized implementations. Honest failure modes logged in-paper: history-queue depth caps pattern depth, slow training on short phases (a stride prefetcher converges faster), 32-byte granularity thrashes internal tables on fine strides.
- **Novelty vs DBs:** d3-mem2-3 name-drops "Peled–Weiser (ACM TECS 2019)" as a citation anchor for learned-delta statistics but stages no entry; the ISCA'15 system's numbers and — critically — the **naive≈spatially-optimized equivalence claim are uncatalogued**. That claim is the only published instance of a *learned policy partially substituting for the human layout lever* on irregular code, which is exactly the axis where the campaign measured its strongest composition (layout-unlocks-SIMD, 5.46×).
- **Single-core compliance:** fully — one core's prefetcher; the paper's comparisons are single-threaded pointer-rich workloads.
- **Potential gain (honest band):** on unbatched pointer-chasing segments ~1.3–2× [SIMULATED]; over already-batched campaign kernels **max()** with the batch lever per D7 (prefetch and batch attack the same latency bottleneck); 1.0× on layout-friendly code. The *strategic* value is the substitution claim: hardware absorbing the layout lever means the layout×SIMD composition law has a hardware competitor on irregular code — worth one line in the synthesis.
- **Implementation cost:** the system itself is research hardware; the *policy* is transferable to software (the context→action structure is ~a few hundred lines over perf/PMTU traces).
- **Cheapest falsification experiment (1 day, doubles as D3M2-3's census):** kperf/EV-2 census of context-vocabulary size on our ρ-corrected chains; then ChampSim with Peled's cost model on the W2 traversal kernel vs the measured batch-16 anchor. Kill if coverage on our chains <20% of misses or the sim gain is within noise of batch-16's overlap prediction.

## 2. Discovery D11C-2 — The supervised/classifier prefetcher pole: PPF, IPCP, Voyager — the most-deployed ML-prefetching class is absent from the DB

- **Staged by:** d11-auto3. **Label:** [SIMULATED, in-paper; survey-verified taxonomy, arXiv:2606.09955]. **Tier:** T2 (catalogue completion + policy-class anchor).
- **Mechanism:** the DB's prefetcher entries are all RL or temporal-streaming (Bingo/Pythia/MLOP/Sandbox). The *other* pole — supervised lightweight models that rank/filter/trigger — is uncatalogued and is the class that actually deployed best:
  - **PPF (Perceptron-based Prefetch Filtering):** a 13 KB online perceptron that filters the *confidence* of a base prefetcher's (SPP) candidates rather than generating addresses; the pattern "cheap learned gate over a strong generator."
  - **IPCP (Bouquet of Instruction Pointers, ISCA 2020):** instruction-pointer-classified spatial prefetching — a learned classifier selects per-PC access-type templates; among the most-cited recent prefetchers (the ISCA'20 paper IS the modern classical baseline).
  - **Voyager (Shi, Jain, Swersky, Hashemi, Ranganathan, Lin — Google, ASPLOS 2021):** hierarchical neural prefetcher; **+19.4% coverage over ISB**; the Google production-lineage supervised model (same group as Pythia).
- **Novelty vs DBs:** grep `PPF|IPCP|Voyager|perceptron-based prefetch` across all catalogues: zero hits. The DB's learned-prefetcher picture is one pole of a two-pole field.
- **Single-core compliance:** fully (core-local prefetcher structures).
- **Potential gain (honest band):** same bottleneck as all prefetching ⇒ **max() vs batch/other prefetchers** in portfolio math; coverage-gain class +5–20% [SIMULATED]; on campaign kernels, D3M2-3's boundary (coverage ≠ stall removal) and the D3M2-3 falsifier apply unchanged.
- **Implementation cost:** n/a (catalogue completion).
- **Cheapest falsification experiment:** none new — inherits D3M2-3's census; the entry's job is to prevent a future worker from "discovering" IPCP or PPF as uncatalogued.

## 3. Discovery D11C-3 — Compiler-semantic-metadata-to-prefetcher co-design: DTAP (type-directed, 1.37×) and Prodigy (data-indirect-graph, 2.6×) — the data-side class behind D1F-3

- **Staged by:** d11-auto3. **Label:** [SIMULATED, in-paper; Prodigy primary PDF read]. **Tier:** T2.
- **Mechanism:** the *data-side* analogue of D1F-3's instruction-side hint family: the compiler extracts program semantics the hardware cannot see and hands it to the prefetcher as metadata.
  - **DTAP** (Dong et al.; survey §5): compiler pulls data types from strongly-typed code, writes per-load metadata letting the prefetcher recognize object pointers and prefetch referenced data **recursively**; depth auto-tuned at runtime from accuracy/bandwidth feedback. **1.37× average on SPEC CPU2006 + C++ STL, 5.6× higher coverage, 1.19 KB on-chip**; failure modes in-paper: bandwidth +up to 90% (cache contamination risk), depth-tuning loses power beyond ~5 nesting levels, strongly-typed languages only.
  - **Prodigy** (Talati et al., Michigan + Edinburgh/O'Boyle, HPCA 2021; primary PDF): compiler analysis extracts a *data-indirect graph* (DIG) and instruments the binary with API calls; a 0.8 KB hardware unit follows it. **2.6× average over a non-prefetching baseline (HPCG/NAS/graph workloads), 1.5–2.3× over modern data prefetchers, 1.6× energy saving.**
- **Novelty vs DBs:** the survey's own Gap 10 states: **"No existing compiler framework generates annotations specifically tailored to ML-based hardware prefetchers"** — and neither DTAP nor Prodigy appears in any campaign catalogue. Distinct from D3M2-4 (Ainsworth: scheduled prefetch *instructions*) and D1F-3 (instruction-side): here the compiler emits *semantics*, hardware keeps the policy.
- **Single-core compliance:** fully — prefetching for one core; Prodigy's harness is single-threaded irregular workloads.
- **Potential gain (honest band):** 1.3–2× on indirect-access segments [SIMULATED]; **max() vs batch** (same bottleneck); the recursive-pointer-prefetch channel partially overlaps the batch lever's MLP envelope.
- **Implementation cost:** moderate — DTAP-class needs a type-aware LLVM pass (LLVM's own `llvm.indirect-prefetch`-adjacent territory, catalogued phase5 as the weaker sibling); Prodigy-class needs the annotation ABI + a hardware unit.
- **Cheapest falsification experiment (1–2 days):** extend D5C2-1's falsifier harness: emit type-derived prefetch chains (depth 1–3, feedback-tuned distance) on the W2/BFS kernels vs manual batch-16. Kill if <1.05× over the batch anchor (saturation-law prediction).

## 4. Discovery D11C-4 — Learned branch-predictor training policies, bounded from BOTH poles: BranchNet (positive, ≤17.7% MPKI) and MLP-TAGE (negative, capacity wins 10:1)

- **Staged by:** d11-auto3. **Label:** [SIMULATED, in-paper; both primary sources read/verified]. **Tier:** boundary (prices the whole lane).
- **Mechanism:** the DB holds branch *accuracy* entries (TAGE-SC-L, perceptrons, LLBP, Bullseye D1F-6) but nothing on **who trains the predictor and when**:
  - **Positive pole — BranchNet** (Zangeneh et al., MICRO 2020; lineage: Tarsa et al., ISCA 2019 MLArchSys): offline-trained CNN targeting *hard-to-predict* branches only, using input-independent global-history correlations; **up to 17.7% MPKI reduction vs TAGE-SC-L** without added prediction latency. The pattern: *learned specialist gated over a classical predictor* — the branch-side twin of PPF (D11C-2).
  - **Negative pole — MLP-TAGE** (Anik & Lee, arXiv:2612.49777, Dec 2026; abstract verified): an online-trained MLP refining TAGE-SC-L's low-confidence predictions: **0.89% mean MPKI (CI 0.48–1.41%) at ~13× the baseline's storage — while equal-storage enlarged TAGE-SC-L tables lower MPKI 9.6%, ten times more.** Self-declared negative result; a linear model keeps 55% of the tiny gain, confirming the signal is shallow.
- **Novelty vs DBs:** BranchNet appears nowhere (grep zero); MLP-TAGE appears nowhere. Together they bound the "learned branch-training policy" lane the mission names: **offline targeted learning = real but polish-class; online learned refinement = dominated by capacity.** Mirrors MLGO's +1.5% and d11-auto2's Layer-1 ceiling — the branch-prediction instance of the same law.
- **Single-core compliance:** fully — predictor structures on one core; no SMT/threads anywhere.
- **Potential gain (honest band):** **≤2–5% IPC-class** on suites where mispredicts matter [MODEL]; ≈1.0× on the campaign's branch-sparse kernels. Boundary entry: do not spend campaign effort here; the f1a relaunch (D1F-6) already holds the accuracy lane.
- **Implementation cost:** n/a (boundary).
- **Cheapest falsification experiment (½ day):** PMU branch-mispredict share of our T2 kernels (EV-2); if mispredict stalls <5% of cycles, the lane's ceiling on our suite is <1% — logging closes it permanently.

## 5. Discovery D11C-5 — DNN-guided scheduling: Delay & Bypass (HPCA'20) is the learned-criticality entry; data-flow prescheduling (HPCA'01) is its uncatalogued ancestor; no deep DNN scheduler exists

- **Staged by:** d11-auto3. **Label:** [SIMULATED, in-paper; primary titles verified]. **Tier:** minor (extends D2E-3's evidence base).
- **Mechanism:** **Delay & Bypass** (Alipour, Kaxiras, Black-Schaffer, Kumar, HPCA 2020): a small learned model predicts each instruction's *delay* (not just readiness); the issue queue is reordered by predicted issue time + criticality, so the scheduler learns the critical path instead of hand-tuning heuristics. Directly relevant to CD-EDGE (D2E-3): it is the *measured, published* version of "learned priority beats heuristic priority inside the window." **Data-Flow Prescheduling** (Michaud & Seznec, HPCA 2001): preschedule instructions in a *predicted data-flow order* to cut wakeup pressure on large windows — the 2001 ancestor showing the campaign's "fire the window cheaply" idea was attempted and measured, then abandoned with the kilo-window line.
- **Novelty vs DBs:** neither appears in any catalogue (grep zero). D2E2-6 (speculative-scheduling engineering) and D2E2-7 (baseline fragility) are adjacent but distinct mechanisms; phase4's criticality entry is the Tune'01 class, not the learned-delay variant.
- **Single-core compliance:** fully — core-local issue-queue policy.
- **Potential gain (honest band):** +2–6% class [SIMULATED]; D2E2-7's discount rule applies (report baseline-fragility). **Negative-space verdict:** searches found *no* deep-DNN-guided microarchitecture scheduler — the DNN-scheduling literature is heterogeneous-core task placement (multicore/energy, **purity-flagged out**) and GPU/DL-compiler scheduling (catalogued via Ansor). The microarchitecture scheduler remains heuristic/learned-small-model territory; a "DNN scheduler for one core" is an open, likely uneconomic, niche.
- **Implementation cost:** n/a.
- **Cheapest falsification experiment:** fold into D2E-3's ChampSim stage-2 arm: add a delay-learned priority policy to the checkpoint-commit 2K window; if it doesn't beat static criticality by ≥3%, learned scheduling is harvested.

## 6. Discovery D11C-6 — The combination-space answer: NO existing system searches algorithm × layout × SIMD × prefetch jointly — with the verified nearest neighbors, and the one-page spec (§7)

- **Staged by:** d11-auto3. **Label:** the negative answer [ACADEMIC, survey-stated + verified per-system]; the spec [SPECULATIVE] until run. **Tier:** methodology/proposal.
- **The verified state of the art (every system checked this session, primary or abstract-verified):**
  - **ALT** (EuroSys 2023, arXiv:2210.12415): jointly searches **data-layout × loop transformations** — the closest published joint search — **1.5× per-operator / 1.4× end-to-end over Ansor-class**; but DL tensor programs, graph/operator levels only; no algorithm-choice axis, no prefetch axis, no scalar-code path.
  - **XTAT** (Phothilimthana et al., PACT 2021): flexible **multi-pass** autotuning of XLA (layout + fusion + passes) — again DL-compiler-bound.
  - **OSKI** (catalogued D11B-3): format selection only. **Ansor/Chameleon** (D11B-5): schedule space only. **Presage** (D11-4): software-prefetch placement only. **PreFix/ALP/Clairvoyance**: layout only.
  - **The survey's Gap 11 (arXiv:2606.09955):** "a truly cross-layer prefetching framework that coordinates decisions across hardware, OS, compiler, and application layers **does not exist**."
  - **f11a's bandit proposal** and **d11-auto2's §12 pipeline sketch**: both staged but neither built, published, nor specified to run-level.
- **Verdict:** every published system searches **one or two axes**; nobody searches the 4-axis lattice (algorithm × layout × SIMD × prefetch) — and no tool exists that would *automatically enforce the campaign's composition laws* (max() per bottleneck stage, superadditivity below L2) during search. The campaign's own C5 portfolio (14.78× median) was assembled by hand under those laws; the natural automated twin has never been run — **even once, even on one kernel.** This is the cheapest unmeasured experiment in the campaign's automation lane.
- **Single-core compliance:** the spec below is single-thread-only by construction.
- **Potential gain:** not a technique — an experiment. Its predictions are falsifiable and each outcome is informative (see §7 kill criteria).
- **Cheapest falsification experiment:** the spec itself.

## 7. The one-page spec — "Champ-5": the smallest system that searches the combination space

**Claim to test:** a measured-oracle bandit over the 4-axis lattice, seeded with nothing, rediscovers the campaign's hand-derived compositions on T1 kernels and finds nothing where the laws predict saturation — *or* finds an unexplored cell, which would be a campaign discovery.

**Scope:** one kernel at a time (start: the W2 hash-join; then BFS; then the serial chase as the negative control). One machine, one harness (`experiments/benchmarks/`, EV-1 paired A/B + Welch, Sattolo-corrected inputs, sink-byte verification — all campaign standard).

**Search space (≤ ~200 cells, pruned to ~50):**

| Axis | Levels | Source of the levels |
|---|---|---|
| A: algorithm | ≤3 per kernel (e.g., hash join: naive probe / batch-16 AMAC / partitioned) | X2-class representation moves (D11-7 #2) |
| B: layout | AoS / SoA / CSR-or-Eytzinger / PreFix-class arena | catalogued layout levers |
| C: SIMD | none / 128-bit / 512-bit (VL where legal) | layout-unlocks-SIMD dependency |
| D: prefetch/batch | none / software-prefetch / batch-k | batch lever + Presage-class placements |

**Pruning prior (the laws, encoded):** cells whose axes attack the same bottleneck stage are max()-candidates, not products — the bandit keeps them but the *interpretation layer* tags every accepted mutation with its bottleneck stage (derived from the phase-4 interaction graph + D7 laws) and reports portfolio gains as max() within a stage, product only across stages.

**Search algorithm:** UCB1 champion/challenger bandit over cells; every candidate is compiled, run n≥5 paired reps against the current champion; the judge is **measured single-thread wall-clock only** — no learned model ever decides (d11-auto2's Layer-2 rule). Budget ~50–100 measured runs per kernel (PACT'00 evidence: near-best within ~50 iterations).

**Correctness:** differential testing vs the original kernel's oracle output (sink-identical results), the DB's filter-then-verify pattern.

**Seeding & validation:** run once from cold, once seeded with C5's known composition (CSR × SIMD-after-layout × batch-16). Success = cold-start lands within ~10% of the hand-found 5.46× composition on the hash-join kernel.

**Taxonomy split (the informative output, per D11-3):** every accepted mutation classified as (i) heuristic-polish (Layer 1), (ii) representation/algorithm move (Layer 2 / X2-class), or (iii) new-interaction discovery (a cell the interaction graph has no edge for). If (ii) ever fires on a new kernel, automation has crossed into the 10× band by itself — the d11-auto1/D11-3 prediction tested.

**Kill criteria (all three must be logged either way):**
1. Cold-start best cell ≤ hand composition + 5% on all kernels AND
2. taxonomy split yields zero (ii) moves AND
3. the serial-chase control finds nothing (compiler-immune, 1.08× anchor).
→ verdict: the combination space on these kernels is human-saturated; automation's residual value is T3/regime-transfer only.

**Cost estimate:** ~2 days implementation (bandit + harness glue over existing `experiments/benchmarks/` + EV-1 machinery), ~1 day runtime. This subsumes f11a's staged falsifier (their UCB1-over-5-levers is the D-axis-only special case) and d11-auto2's §12 pipeline (their five-part recipe, concretized at minimum scale). **Not built by this worker** — staged for the phase-6 experiment queue.

---

## 8. Dropped / unverifiable threads (integrity log)

- **"Vulcan" (named in this worker's assignment as "the Vulcan/PPP literature"):** 4 targeted searches (title, venue, arXiv, Google Research) failed to surface any prefetching paper titled Vulcan — no primary source, no venue, no authors. **Dropped per the no-invention rule; do not cite "Vulcan" in any campaign document.** The assignment's "PPP" most plausibly resolves to **PPF** (Perceptron-based Prefetch Filtering, staged as D11C-2) and/or the Practical-Pointer-Prefetching memory (a PLDI'22 pointer-prefetching paper could not be confirmed in 2 searches either — the verified learned-pointer-prefetching record is instead Peled ISCA'15, DTAP, Prodigy, Linkey arXiv:2505.21669, catalogued/cross-referenced above and via d3-mem2). Honest note: this may be a garbled name in the assignment itself, analogous to "TRAPT"→TRIPS (d9-hist1's drop).
- **"Srinivasan et al. 2019 perceptron prefetcher"** (attributed by the survey's prose) — the same attribution was already rejected by d3-mem2 as unverifiable; my independent check concurs. The verified perceptron-prefetch anchor is PPF (survey table-verified).
- **ALT primary PDF** — fetch gated (PDF only); numbers taken from the verified arXiv abstract page and ACM DL listing, labeled accordingly.
- **XTAT** — title/venue verified via author's site listing (mangpo.net, PACT 2021); numbers not extracted, so staged with no × claim.
- **"Learning-based prefetching" GPU-UM papers (arXiv:2203.12672, FarSight 2506.00384)** — unified-memory/GPU contexts, single-core purity fails; not staged.
- **Heterogeneous DNN task scheduling (DQN core-placement class)** — multicore/energy management by construction; purity-flagged out of single-core math (noted in D11C-5's negative-space verdict only).

---

## 9. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11C-1 | Peled et al. ISCA'15 context-based RL prefetcher: up to 4.3×, and naive pointer code ≈ spatially optimized code | T2 | SIMULATED (in-paper) | the only published instance of a learned policy partially substituting for the layout lever; extends D3M2-3's name-drop to its uncatalogued headline claim |
| D11C-2 | Supervised/classifier prefetcher pole: PPF (13 KB perceptron filter), IPCP (ISCA'20), Voyager (ASPLOS'21, +19.4% coverage) | T2 | SIMULATED | the DB held only the RL pole; the deployed-best class was uncatalogued |
| D11C-3 | DTAP (type-metadata → HW prefetcher, 1.37×, 1.19 KB) + Prodigy (compiler DIG + 0.8 KB HW, 2.6×) | T2 | SIMULATED (Prodigy primary PDF read) | data-side compiler-semantic-metadata class; survey Gap 10 confirms nothing newer exists |
| D11C-4 | Learned branch-training policies bounded: BranchNet ≤17.7% MPKI (MICRO'20) vs MLP-TAGE negative (0.89% at 13× storage; capacity wins 10:1) | boundary | SIMULATED, in-paper | the lane the mission named is real but capacity-bound; offline-targeted = polish, online-refinement = dominated |
| D11C-5 | Delay & Bypass (HPCA'20) learned-delay scheduling + Michaud–Seznec data-flow prescheduling (HPCA'01); negative-space: no deep-DNN microarchitecture scheduler exists | minor | SIMULATED, in-paper | learned-criticality entry + uncatalogued ancestor; extends D2E-3's evidence base; D2E2-7 discount applies |
| D11C-6 | Combination-space negative answer (no system searches algorithm × layout × SIMD × prefetch jointly; verified per-system incl. ALT 1.5×/1.4× and survey Gap 11) | methodology | ACADEMIC | the division's headline question answered with sources; feeds §7 |

## 10. Lane verdict for the synthesizer

The learned-policy lane's measured single-core content is small and law-bounded: every prefetch/scheduling/branch-policy entry attacks a bottleneck stage the batch/layout levers already own (max(), not product), and the branch-policy lane is capacity-bound from both poles. The lane's two real contributions are (1) **evidence**, not techniques — Peled's naive≈optimized result is external validation of the layout lever from the hardware side, and the boundary entries (MLP-TAGE, the no-deep-DNN-scheduler verdict) prevent future workers from re-opening dead ends; and (2) **the Champ-5 spec** — the verified absence of any joint combination-space search system, on top of the campaign's hand-built C5 existence proof, makes a 3-day bandit-over-the-lattice run the cheapest decisive automation experiment in the campaign.

---

## Top-3

1. **D11C-6 + §7: the combination space has never been searched by any system** — verified against every published neighbor (ALT, XTAT, OSKI, Ansor, Presage, survey Gap 11). The campaign holds the hand-built C5 existence proof (14.78×) and all the components; the 3-day Champ-5 spec is the smallest experiment that either rediscovers it blind (validating the laws as sufficient) or finds an unexplored cell (new headroom). Either outcome is a result, and nothing like it exists in the literature.
2. **D11C-1: Peled ISCA'15 — a learned prefetcher makes naive pointer code perform like spatially optimized code** (up to 4.3×; the claim verified in the primary PDF): the only published substitution of a learned policy for the campaign's strongest measured lever, uncatalogued despite d3-mem2 citing the same authors as a name-drop.
3. **D11C-4: the learned branch-training-policy lane is bounded from both poles** — BranchNet (≤17.7% MPKI, offline-targeted) and the self-declared MLP-TAGE negative (0.89% MPKI at 13× storage vs 9.6% for equal-storage capacity): the same capacity-beats-learned-refinement law as MLGO/Souper, now closing the branch-policy lane with primary sources before any future worker re-opens it.
