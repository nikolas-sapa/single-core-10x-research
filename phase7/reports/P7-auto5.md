# P7-auto5 — ML-guided compilation & prefetching measured 2024–26: MLGO production specifics, learned prefetching on pointer workloads, imitation-learning branch predictors

**Worker:** P7-auto5 (Phase 7, frontier: automated discovery, worker 5 of 6) · **Date:** 2027-01-01 · **Assigned question:** MLGO production specifics beyond P7-auto3's coverage; learned prefetching (Pythia/vpref lineage) simulated wins on pointer workloads; imitation-learning branch predictors — which are real, which failed, and the honest single-core band.

## Deconfliction header

Read before this report: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Divisions 1, 6, 11), `phase7/RECONCILIATION.md`, sibling reports P7-auto1/2/3.

**Already covered — NOT re-logged** (referenced only for cross-checks):
- d11-auto3 / D11C-4: BranchNet (offline CNN H2P, up to 17.7% MPKI vs TAGE-SC-L) vs MLP-TAGE (negative pole: 0.89% MPKI at ~13× storage, capacity wins 10:1); the "capacity-beats-learned-refinement" law.
- d11-auto4 (per P7-auto1's header): MLGOPerf ≤2%, AutoPass, IntOpt quarantined; f11a: MLGO-class logged.
- P7-auto3 (same frontier, worker 3): MLGO as a summary row — **"0.3–1.5% QPS; 6.3% size (Fuchsia)"** and the learned-cost-model ledger. This report adds the *mechanism and production-trail* detail that row did not carry; no topic overlap beyond citing the same two headline numbers as anchors.
- phase6 D1F-1..3: BTB/prefetch *organization* (BTB-X, PDIP, hierarchical SW-HW instruction prefetch); D1F Bullseye mention (arXiv:2506.06773).
- phase6 line ~1030/2609: RL prefetchers Bingo/Pythia/MLOP "catalogued" — as lineage labels only; **no entry carries Pythia's or any successor's pointer-workload (Ligra/GAP) numbers**. That gap is this report's core.

**Method:** 22 web searches (4 HTTP-429 events, backoffs per protocol); 5 primary sources read at full-text level (Pythia arXiv HTML v5 — results sections grepped in detail; Pathfinder ASPLOS'24 PDF downloaded, pdftotext, results read; MLGO Google research blog + MLGO arXiv paper; Bullseye + agent-search abstracts; LLVM pub index cross-checked). Nothing measured on our silicon; every number below is source-tagged; one assigned lineage item ("vpref") is **dropped as unverifiable** — disclosed in §Dropped.

---

## P1 — MLGO inlining-for-size: the production specifics behind auto3's 6.3% row

**Source:** MLGO arXiv:2101.04808 (full text) + Google research blog 2022-07-06 (full text). [MEASURED, first-party, production]

- **Mechanism:** RL (PPO) replaces the inlining-for-size heuristic inside LLVM's AlwaysInliner pass. MDP state distilled to **11 numerical features** describing the local call site + coarse call-graph info; actions = inline/don't; reward = model size delta. The RL is **warmstarted with behavioral cloning** of the shipped heuristic policy — i.e., the production system is literally an imitation-learning system with an RL fine-tune on top.
- **Measured:** trained on one 30k-module internal package, the policy transfers to other software at **3–7% size reduction** (C++ TUs) and generalizes **across time** (months of software+compiler drift without retraining); Fuchsia deployment: **6.3% size reduction**.
- **Costs, priced (the part never in the DB):** inference in release mode nets only **~1% compile-time overhead** (model inference adds ~7–8% on the inlining pass, which is 10–15% of total compile time); the embedded model costs **115 KB (0.08%)** of clang binary. Training algorithm: **PG beats ES — ES needs >20× compute for equal policy quality**.
- **Why this row matters beyond size:** the whole production win came from a *noisy-reward-free* objective (size), explicitly chosen because "size is relatively easy to measure and non-noisy." The team's own future-work list concedes the speed version needs a supervised native-size/latency oracle they had not built — the same wall MLGOPerf hit (d11-auto4, ≤2%).

## P2 — MLGO regalloc eviction: production numbers + the 2024–26 community trail (real, but opt-in and maintained, not adopted)

**Sources:** llvm-dev RFC 2021-11 (lists.llvm.org/pipermail/llvm-dev/2021-November/153639.html); Google blog (same as P1); llvm-project PRs #224062, #239799, #253340 (2025-26 maintenance trail). [MEASURED + engineering-trail]

- **Mechanism:** learned eviction advisor for the greedy register allocator — the model scores which live range to evict when greedy allocation runs out of registers; spilling *quality* is the reward. Deployed as `RegAllocEvictionAdvisor`, opt-in build flag; **0.3–1.5% QPS** on internal ThinLTO+FDO datacenter applications, persistent over months (Google blog, first-party).
- **The trail nobody logged:** the sibling **RegAllocPriorityAdvisor** (learned eviction *priority*) shipped in-tree but with a documented robustness history: out-of-range/NaN advice could flip or zero priorities (saturating fix, PR #224062), and a learned eviction change had to be **reverted after causing register exhaustion on x86** (revert PR #239799) — the learned policy can make strictly worse decisions than the default heuristic on edge shapes, and the compiler must fall back cleanly. As of Nov 2025 the experimental per-instruction features were removed and dead advisor headers are being cleaned (PR #253340): MLGO is alive but in maintenance, not growth. No vendor outside Google/Fuchsia is publicly using it.
- **Single-core judgment:** production-real, fleet-amortized, and bounded by the same polish-band law auto3 logged. Nothing here moves our kernels' latency-bound or work-count axes.

## P3 — Pythia on pointer workloads: the simulated wins are real but thin, and the rule-based baselines go NEGATIVE

**Source:** Pythia, MICRO 2021, arXiv:2109.12021v5 (full text, results grepped). [SIMULATED, ChampSim, author-reported]

- **Setup honesty first:** single-core simulations, 150 traces / 50 workloads (SPEC06/17, PARSEC, **Ligra**, CloudSuite), all filtered to ≥3 LLC MPKI in the no-prefetch baseline — i.e., only memory-heavy kernels are scored, which inflates the averages relative to whole programs.
- **Headline:** Pythia (RL, reward = use × timeliness − bandwidth waste) improves performance **+22.4% over no-prefetching** single-core, beating MLOP/Bingo/SPP by +3.4/+3.8/+4.3% on that filtered mix.
- **On pointer workloads (the assigned question):** on Ligra-CC (graph connected-components), the *rule-based* SOTA prefetchers are net-harmful — **MLOP −11.8% and Bingo −1.8% vs no-prefetch** (they saturate DRAM bandwidth with useless prefetches). Basic Pythia lands ≈**+6.9%** on Ligra-CC (strict config reads as +10.4% = 3.5% more than basic), and a reward-retuned "strict Pythia" gives up to **+7.8% (avg +2.0%)** more across Ligra — via *configuration registers, no hardware change*.
- **Mechanism read (new for the DB):** Pythia's advantage on pointer streams is **bandwidth-awareness and abstention**, not superior pattern learning — the paper's own Ligra story is "prefetch accuracy beats coverage because demand traffic already saturates bandwidth." That is exactly the campaign's L7 regime law showing up inside a hardware prefetcher's reward function.

## P4 — Pathfinder (ASPLOS'24) and the fair-comparison demotion of the offline neural line (Voyager)

**Source:** Pathfinder, ASPLOS 2024 (PDF read; results and per-workload tables). [SIMULATED, ChampSim, author-reported]

- **Mechanism:** spiking neural network (STDP = local, real-time learning, no offline training set) predicting deltas; explicitly motivated by RL's "random explorations causing useless prefetches" and by offline-trained models that "can only predict patterns similar to the training set."
- **Measured (single-core, ML-DPC ChampSim fork; workloads incl. GAP cc-5, bfs-10):** Pathfinder is **+18.7% vs Delta-LSTM, +9.3% vs SPP, +2% vs Pythia, +2.1% vs BO, +1.7% vs Voyager, and only 99.12% of idealized SISB** (temporal/ISB-style). Best configuration is an **ensemble (NextLine + SISB + Pathfinder): +4.6% vs BO**, with the neural path used 80–99% of the time.
- **The honest read for our classes:** (1) the offline-trained neural champion Voyager — whose own paper claims **+41.6% IPC over no-prefetcher on irregular SPEC+GAP programs** (Google, "A Hierarchical Neural Model of Data Prefetching") — arrives *behind an online-learning SNN* and behind BO in fair head-to-head conditions; its headline number is against unaided baselines on filtered traces. (2) The learned model never beats the idealized classical temporal prefetcher it is compared to. (3) Real gains live in *ensembles with abstention*, again matching P3's mechanism read.

## P5 — Themis (2026): profile-guided software hints gating hardware prefetching — the one mechanism transferable to our campaign without hardware

**Source:** Themis, "Software-Defined Hardware Prefetching," arXiv:2608.00259 (abstract + reported results). [SIMULATED, author-reported]

- **Mechanism:** software (profiler) marks data pages whose prefetches are useless; hints ride in **page-table entries**; the hardware prefetcher abstains there. No binary or ISA change, applicable to any prefetcher, works on live processes.
- **Measured (datacenter workloads, simulation):** **~40% fewer useless prefetches**; speedup for every evaluated prefetcher: **+4.1% (BOP), +3.1% (SPP+PPF), +1.4% (Pythia)**. Note the ordering: the *dumber* the prefetcher, the more software gating helps — Pythia already self-gates (P3).
- **Why it's here:** it is the SW/HW interface analogue of the campaign's E1 finding (successor-prefetch composes only on schedule-keyed dependent streams) — the software side encodes exactly the structure the online learner cannot infer, at page granularity, and the measured gains on Pythia-class learners shrink to ~1.4%.

## P6 — Offline trace-trained (imitation-style) branch predictors: BranchNet's real numbers and what followed

**Sources:** BranchNet MICRO 2020 (microarch.org/micro53/papers/738300a118.pdf); UT-Austin TR-HPS-2022-002 (CNN refinement follow-up). [SIMULATED, author-reported; production interest Intel/Arm-funded]

- **Mechanism:** per-branch offline CNN trained on profiled executions (imitation of the branch's own observed future behavior), targeting only the hard-to-predict (H2P) subset alongside TAGE-SC-L; small on-chip inference engine.
- **Measured:** hybrid BranchNet+TAGE-SC-L reduces MPKI **7.6% avg (up to 15.7%)** vs a much larger MTAGE-SC; resource-constrained variant: **9.6% avg (up to 17.7%)** vs 64 KB TAGE-SC-L at equal prediction latency. The 2022 TR refines the CNN (history filtering, sum-pooling) to similar accuracy with simpler logic.
- **Cross-check against D11C-4:** consistent with the logged poles — the whole win is confined to the H2P tail (~3.4 MPKI base, Bullseye-class numbers); online MLP refinement of TAGE loses to equal-storage capacity tables 10:1 (MLP-TAGE). The offline/imitation pole is real but it buys **≤ a few % IPC** on branch-heavy code and ~1.0× on branch-sparse kernels — and our E3.0-class pointer kernels are exactly the sparse case. Extends, not duplicates, D11C-4 with the production-side numbers and the follow-up lineage.

## P7 — Residual-misprediction-driven agent search (2026): automated discovery applied to a saturated branch-predictor design space

**Source:** arXiv:2612.43152 (abstract, verified). [MEASURED-sim, author-reported, on official CBP2025 evaluation set]

- **Mechanism:** LLM supervisor + worker agents run the classical manual loop (profile residual mispredictions → propose one structural/policy change → validate under a pre-registered held-out acceptance rule) over all nine CBP2025 submissions at the fixed 192 KB budget.
- **Measured:** every host improves under the rule; on the winning **RUNLTS**, MPKI drops **3.1975 → 3.1864 (−0.35%)** using 2,028 additional bits; the result is the best-known predictor under the benchmark — and the flagship automated-discovery result of 2026 in this space is a **0.35%** improvement. Same shape as auto3's law (learned/automated machinery tunes inside an existing design; the multiplier lives elsewhere), now demonstrated at the very top of a competition leaderboard.

## P8 — Cross-cutting band: what the four evidence blocks jointly constrain

- **Real:** MLGO inlining-for-size (production, 3–7% size / 6.3% Fuchsia) and regalloc eviction (production, 0.3–1.5% QPS); BranchNet-class offline H2P CNNs (replicated 2020→2022→2025 Bullseye); Pythia-class bandwidth-aware RL prefetching (open-source, hardware-synthesized).
- **Failed or demoted:** rule-based SOTA prefetchers on bandwidth-constrained pointer streams (MLOP −11.8%, Bingo −1.8% on Ligra-CC); the offline-trained neural prefetcher champion Voyager under fair online comparison; MLP-TAGE (D11C-4); MLGOPerf ≤2% (d11-auto4); the regalloc priority advisor's robustness trail (x86 register-exhaustion revert); ES-vs-PG (20× compute penalty); and 2026 agent search's 0.35% ceiling on a saturated design.
- **Not found:** "vpref" (see §Dropped).

## Dropped / unverifiable (disclosure)

- **"Vpref"** (named in the assignment as part of the prefetching lineage): no paper with that name exists on arXiv (API full-text search returns only an unrelated remote-sensing benchmark), in Onur Mutlu's publication index, or in any search synthesis I could verify; the closest real artifacts are **vPrefetcher** (virtual *page* prefetching, PPoPP'25 — OS paging, not a core prefetcher; "reduces VM performance loss by up to 45%" per ACM DL listing, unverified in detail) and **Revelator** (speculative guest/host address translation, MICRO'25-class, 13.6% avg — translation, not prefetching). I did not verify either's numbers at full-text level; both are logged as leads, not findings.
- **IGLU (GCN-based prefetcher for irregular workloads):** surfaced as a named lineage member but I could not verify its paper or numbers this session (my arXiv ID guess resolved to an unrelated number theory paper; searches returned only secondary mentions). Dropped, flagged for any relaunch.

## Honest single-core band for ML-guided mechanisms on our classes

- **ML-guided compilation (MLGO-class, production):** **1.003–1.015× end-to-end performance** (regalloc 0.3–1.5% QPS), **0.93–0.97× code size** (inlining-for-size 3–7%). Confirms the campaign's compilation-immunity result (serial pointer chasing 1.08×) and auto3's polish-band floor; the size win is real but orthogonal to single-core speed.
- **Learned hardware prefetching on pointer workloads (simulation only, memory-heavy-trace-filtered):** **1.05–1.10× on bandwidth-saturated graph kernels (Ligra-class)** for the best bandwidth-aware learner vs no-prefetch; **~1.00–1.05× vs the best classical baseline** (Pythia +3.4–4.3% over MLOP/Bingo/SPP; Pathfinder +2% over Pythia; ensemble +4.6% over BO). And per the saturation-cancellation law (batch×prefetch = max), on any workload where we hold the batch lever the *marginal* value of a learned prefetcher is ~1.00×; per L7, our probe workloads are miss-throughput-bound, so the raw bandwidth argument weakens further. Rule-based prefetching on the same streams is ≤1.0× — the diagnostic value (abstention) exceeds the speed value.
- **Learned/imitation branch predictors:** **≤2–5% IPC** on branch-heavy integer code (D11C-4 band, now backed by BranchNet/Bullseye numbers); ~1.0× on our branch-sparse pointer kernels; automated search over the design space adds ≤0.4% MPKI on top of the best known design.
- **Composition with the 10× question:** no ML-guided mechanism in this report touches representation (X2-class) or work count (Law-3). The single defensible role in our portfolio: Pythia/Themis-class **abstention** (knowing when NOT to prefetch) as a safety layer under the batch lever, worth 1.0–1.1× only on unbatchable latency-bound segments, and never as a multiplier.

---

## TOP-3 findings for the 10×-single-core question

1. **Learned prefetching's real win on pointer workloads is abstention, not prediction — and it is bounded at ~1.1× even in the authors' own filtered simulations** (P3/P4/P5): MLOP −11.8% / Bingo −1.8% vs Pythia ≈+6.9% on Ligra-CC; Themis's software gating alone recovers +3–4% for the rule-based prefetchers and only +1.4% for Pythia. For the campaign: a learned prefetcher is a *guard rail* under our batch lever (max()-composition), never a multiplier. Cheapest falsifier (½ day): Pythia-style strict-accuracy gating (prefetch only on k≥4 dependent streams per E1) on our chained kernel; kill if end-to-end gain >1.1× appears from prediction rather than abstention.
2. **The production ML-compiler evidence is now fully priced, and it closes the lane at the top** (P1/P2/P7): MLGO ships inlining-for-size (6.3% Fuchsia) and regalloc (0.3–1.5% QPS) with 11-feature states, behavioral-cloning warmstarts, a documented x86 register-exhaustion revert, and a 2026 agent-search ceiling of 0.35% MPKI on the best branch predictor. Automated/learned decision-tuning inside compiler passes is worth ~1.00–1.015× — the entire remaining 10× is in representation and work-deletion, exactly where auto3's ledger put it. Cheapest falsifier (1 day): none needed beyond the already-queued E2f falsifiers — this band is four-source converged.
3. **The offline-trained neural champions do not survive fair head-to-heads — a transferable evaluation law** (P4, extending D11C-4's capacity law): Voyager's +41.6% headline compresses to behind-an-online-SNN / behind-BO under matched comparison; Pathfinder's own learned model reaches only 99.12% of the idealized classical temporal prefetcher. Rule for our queue: any author-reported ML win must be re-priced against the strongest non-ML baseline at matched budget before entering a composition estimate — this is the same trap rt-c5 caught in our own portfolio, now confirmed independently in a 2024 ASPLOS paper.
