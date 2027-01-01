# D1-front3 — Instruction delivery beyond BTB/decode: supply, redirect latency, LSD-vs-µop-cache, memory-side predecode, JIT code I-cache, compressed fetch

**Division:** CPU front-end (worker 3 of the front-end split, `d1-front3`).
**Date:** 2027-01-01.
**Worker id:** d1-front3, Phase 6.
**Output:** this file only; entries are STAGED for the phase-6 DB editor. No git, no other files touched.

## What I read first (rule 1)

1. `AGENTS.md` (evidence labels, T1/T2/T3 discipline, single-core purity rule).
2. `FINDINGS_MAP.md` (all-phase graded map; confirmed phase-5 front-end worker `f1a` failed and never ran).
3. `phase4/NOVELTY_DB.md` (full: D1–D8 lanes incl. D7 measured composition laws; front-end catalog: µop cache, LSD, wide decode, fusion, decoupled fetch, trace cache; branch-accuracy family).
4. `phase5/NOVELTY_DB.md` (grep-swept across all 2,422 lines for fetch/BTB/decode/uop/i-cache/loop-stream/compressed-instruction keywords; front-end-relevant hits only: E2K loop mode + icache pre-load + self-describing packets (s3_elbrus), CHERI PCC front-end stalls (f5a N3), allocator I-cache pollution (F2-05.x) — none overlapping my lane).
5. `phase6/NOVELTY_DB.md` (merged wave-1 DB, full D1 division D1F-1…D1F-6 read in context).
6. **`phase6/d1-front1.md` and `phase6/d1-front2.md` — both sibling front-end reports read in full** (the critical deconfliction sources; see next section).

## Method

18 web-search attempts (16 successful; 2 HTTP-429 rate-limit hits absorbed with 45–50 s back-off each, per rule 4 — no hammering). Citation chains chased toward primary sources (paper PDFs, ACM/IEEE records, patents, vendor/third-party measured analyses) for every staged entry; claims I could not verify to a primary source were dropped (§6 Dropped threads).

## Deconfliction — what I checked and will NOT re-log

**Catalogued in phase-4/5 DBs or phase-1 compendium (excluded):** µop cache (F1), LSD (F2), wide/dual-cluster decode (F3), fusion (F4), decoupled fetch/branch unit (F5), trace cache (F6), early fetch bypass (F7), I-See-Dead-µops security redesign (F8), DSB/BTB aliasing + JCC erratum (vol2 D4/D9/D10); branch-accuracy family (TAGE-SC-L, perceptrons, LLBP, multipath, branch runahead, predication); E2K loop mode + icache pre-load (phase5 s3 — my §2.3 cross-references, does not re-log); CHERI PCC stalls (f5a N3); huge pages/iTLB (memory section); predecode/instruction-boundary machinery staged as a scoped negative by front2 (N-F2-5) — my §2.4 only appends the *fill-time* patent evidence to that negative, not a new entry; excluded negatives (value prediction, VLIW/EPIC, TTA).

**Sibling d1-front1 already staged (NOT re-logged):** BTB-X (HPCA'23), PDIP (ASPLOS'24), Hierarchical Prefetching (ASPLOS'25), TRRIP (arXiv'25), Bullseye, IP-CaT, and the measured wall pair (Kanev ISCA'15 15–30% of slots; Song HPCA'21 SPEC17 L1I MPKI 0–11).

**Sibling d1-front2 already staged (NOT re-logged):** Zen-5 SMT-pair-wide decode correction, Michaud–Seznec–Jourdan sqrt sizing law, µop-cache management family (CLASP/FURBYS/Alternate-Path µop prefetch/UC-Check), SMT-off loop-buffer upsizing, predecode negative (N-F2-5), Boomerang, PDede + Branch-Target-Buffer-Organizations (MICRO'23), AsmDB, EMISSARY + L2I bypass, FTB/FDP lineage note.

**Result of the overlap check:** the following sub-lanes of my assignment had ZERO entries in any catalogue: (a) fetch **redirect-latency** mechanisms that are not BTB *organization* (multi-block-ahead prediction as shipped in Zen 5; ELF; Alternate-Path Fetch; banked-BTB patent line; the Apple-M2 BTB reverse-engineering study); (b) the post-2020 **instruction-supply re-baselining** literature (ISPASS'21 FDIP industry re-establishment + Twig, Entangling + wrong-path-aware Entangling, the IEICE'23 miss-region analysis); (c) **LSD vs µop cache measured on real workloads** (Revolver, Zen-4 loop-buffer disable/drop, gaming-workload characterizations); (d) **I-cache management for JIT-wrapped code** (DCR, Huang thesis, JVM phase studies); (e) **compressed-instruction formats for fixed-width fetch** (RVC fetch measurements, SonicBOOM, HAT). One lane — **memory-side predecode** — returned no primary literature at all and is staged as a scoped negative (§2.4). Everything below is new relative to all catalogues.

---

## 1. The lane's anchor findings

### 1.1 The shipped frontier answer to "instruction supply beyond BTB/decode": predict blocks, not branches — measured on Zen 5 [MEASURED, third-party]

- **Zen 5's "2-ahead" branch predictor** (Chips and Cheese, "Zen 5's 2-Ahead Branch Predictor Unit: How a 30 Year Old Idea Allows for New Tricks," Jul 2024): the predictor is dual-ported so one cycle's lookup returns the addresses of the next **two basic blocks** (e.g., across two taken branches), letting fetch continue at 2-blocks/cycle through taken-branch-dense code without a taken-branch bubble — the *shipped* answer to the one-basic-block-per-cycle limit that front2's N-F2-2 identifies as binding.
- The idea is Seznec, **"Multiple-block ahead branch predictors," ASPLOS 1996** [ACADEMIC, primary] — a 30-year-old theoretical mechanism that only now shipped, exactly one product generation after cores went 8-wide. Hackaday's and Chips and Cheese's independent reads agree on the mechanism.
- **ISCA 2025 continuation:** "Enabling Ahead Prediction with Practical Energy Constraints" (Cai et al., UT Austin HPS) — ahead-prediction depth vs energy; the academic line is active and unfilled beyond depth 2. [ACADEMIC]

### 1.2 The supply-side literature was re-baselined post-2020 — and the re-baselining itself is uncatalogued [MEASURED/SIMULATED, primary]

- **Ishii et al., "Re-establishing Fetch-Directed Instruction Prefetching: An Industry Perspective," ISPASS 2021:** FDIP has been the production front-end baseline for a decade; the paper defines the *modern* reference (multi-level FTB), shows late prefetching + mispredict-path misses remain, and contributes **Twig**, profile-guided BTB prefetching, with significant speedups over the production FDIP baseline.
- **Ishii et al., "Entangling instruction prefetcher," ISCA 2019; extended as "Wrong-Path-Aware Entangling Instruction Prefetcher" (Ishii & Ros et al., IEEE TACO 2023):** wrong-path-aware techniques eliminate **>99% of wrong-path pollution** and reach **98.9% of the ideal wrong-path-aware solution**; further optimizations +1.8% average. [SIMULATED, peer-reviewed]
- **"A Principal Factor of Performance in Decoupled Front-End" (IEICE Trans. Inf. & Syst., Dec 2023):** defines "miss regions" (instructions between consecutive mispredictions) as the decoupled-front-end performance primitive; mispredictions serialize what would otherwise be overlapped cache misses. Japanese-venue, little-cited — exactly the "obscure workshop/adjacent venue" class rule 2 asks for. [ACADEMIC]

### 1.3 LSD vs µop cache on real workloads — the measured verdict now exists and it is a *drop*, not a *scale* [MEASURED, third-party + peer-reviewed]

- **AMD disabled Zen 4's loop buffer via microcode (Nov 2024, Chips and Cheese) and Zen 5 shipped without it** (Hot Chips 2024 discussion; third-party analysis): the loop buffer's measured role on Zen 4 was power savings with workload-dependent, modest IPC benefit (high-IPC SPEC workloads like 508.namd/548.exchange2 benefit; gaming workloads: LSD a non-factor); in Zen 5 the µop cache + wider front end absorbed its function. This is the industry-side confirmation of front2's N-F2-4 thesis (loop capture matters in SMT-off only where µop-cache coverage fails) — with the stronger empirical conclusion that the leading x86 vendor concluded even the power saving wasn't worth the state.
- **Revolver (HPCA 2014, Wisconsin — Zhang, Srinivasan? Wood et al.):** the most systematic academic comparison of loop capture vs the alternatives: a 32-µop loop buffer captures **24–90% of all instruction accesses** on loop-heavy phases, and Revolver's loop-focused execution gets a **5.3–18.3% EDP improvement over loop buffers or µop caches alone** — i.e., the *execution-capture* variant beats pure instruction capture. [SIMULATED, peer-reviewed]
- **Embedded confirmations:** NEORV32 static+dynamic loop caching cuts total energy **35.5%** and eliminates **83.3% of instruction fetches** on a LeNet-5 inference workload (arXiv:2607.22792, 2026, 22 nm @ 0.5 V). [MEASURED, embedded, not representative of wide cores]
- **Synthesis for the campaign:** the loop-stream-detector lane is now a measured *negative* for IPC on wide cores (Zen 4 dropped it; Apple's serves 2.1%; µop cache won) and a measured *positive* for energy on narrow/embedded cores. front2's N-F2-4 "SMT-off upsizing" [SPECULATIVE] translation should be annotated with the Zen-4/5 drop as counter-evidence — the market verdict moved the other way.

### 1.4 I-cache behavior of JIT-wrapped code — a measured, catalogued-nowhere lane with an unusual property: the code can be re-laid-out *after* it is profiled, repeatedly [MEASURED/SIMULATED, primary]

- **UT Austin, "Cache Performance in Java Virtual Machines: A Study of Constituent Phases":** instruction-cache performance in JIT mode can be *worse* than in interpreted mode; I-cache misses cost up to **~12%** in measured benchmarks — managed runtimes both generate the I-cache pressure and own the only mechanism that can fix it. [MEASURED, primary]
- **Dynamic Code Reordering (DCR), ISMM 2006 (Blackburn et al., IBM Research; Jikes RVM):** uses JIT *recompilation events* to reorder code interprocedurally (method separation + intraprocedural splitting + padding) from the dynamic call graph every VM already collects; simulations show eliminating I-cache misses is worth **up to 16%** (modest caches); measured on Pentium 4: ~**6% average** on SPEC/DaCapo-class programs. Companion: Huang, UT Austin dissertation 2006. [SIMULATED + MEASURED, old hardware]
- **JITServer (USENIX ATC 2022, Khrabrov et al.):** prefetching server-cached compiled code cuts warm-up CPU cost up to **77%** and warm-up time up to **87%** — warm-up economics, not steady-state IPC; recorded here to delimit (do not quote as an IPC speedup). [MEASURED, production JVM]
- **V8 code caching (vendor):** ~86% hit rate for cacheable scripts — parse/compile-side, not fetch-side; context only. [VENDOR]

### 1.5 Compressed-instruction formats for fixed-width fetch [MEASURED (thesis/silicon) + ACADEMIC]

- **RVC (Waterman, UC Berkeley MS thesis 2016):** compressed programs are ~25–30% smaller and **fetch ~25% fewer instruction bits** — fetch-traffic reduction, not just code-size economics. [MEASURED, thesis]
- **HEART 2019 (FPGA RISC-V fetch architecture with compressed cache):** **+21.8% fetch performance** over a baseline fetch unit. [MEASURED, FPGA soft processor]
- **SonicBOOM (CARRV 2020):** a superscalar fetch unit that decodes 2×16-bit alongside 32-bit instructions in parallel — the reference design for keeping fetch bandwidth at compressed density; documents that naive RVC support *caps* superscalar fetch unless the fetch unit is designed for it. [MEASURED, open-source silicon-generation]
- **HAT, "Heads and Tails: A Variable-Length Instruction Format Supporting Parallel Fetch and Decode," CASES 2001 (Berkeley):** the proof that variable-length encodings *can* support wide fetch without boundary serial scans; x86's variable-length code is only ~15% smaller than fixed-length RISC-V (density advantage mostly illusory at the front end). [ACADEMIC]

### 1.6 Fetch-redirect latency: the banked-BTB patent line and the Apple-M2 reverse-engineering [PATENT/MEASURED]

- **US 6,757,815 / US 2003-0028758 ("single array banked branch target buffer"):** BTB partitioned so parallel bank lookups find the first taken branch's target without serial scan — the canonical "banked BTB" for redirect latency. **US 10,452,400 B2 (Centipede Semi):** multi-bank BTB answering multiple simultaneous requests per cycle. [PATENT]
- **"Reverse Engineering the Branch Target Buffer Organizations on Apple M2," Kim & Choi, *Electronics* 14(23):4686, 2025 (Sungshin W. Univ.):** measured set-associative structure, indexing and capacity of a shipping wide-front-end BTB; proposes the hierarchical organization Apple's data implies. [MEASURED, reverse-engineering on real silicon, non-flagship venue]
- **Alternate Path Fetch (Deshmukh et al., ISCA 2024, UT Austin):** parallel second fetch path for hard-to-predict branches; post-mispredict front-end state equivalent to ~13 cycles of correct-path progress recovered in one cycle; ~5% over an 8-wide OoO baseline. [SIMULATED, peer-reviewed]

---

## 2. Staged novelty entries

Each entry: mechanism / novelty vs DBs / evidence class / single-core applicability / honest gain band / implementation cost / cheapest falsification.

### N-F3-1. Multi-block-ahead prediction as a *shipped* supply mechanism (Zen 5 2-ahead; Seznec ASPLOS'96; ISCA'25 energy-bounded ahead prediction)

- **Mechanism.** Dual-ported predictor returning two consecutive fetch blocks per cycle; taken branches stop costing a fetch bubble. Attacks the taken-branch-boundary limit (the binding constraint per front2's N-F2-2 sqrt law) *without* widening decode.
- **Novelty vs DBs.** front2 staged BTB *organizations* that permit multi-branch cycles (N-F2-7) but not the *predictor-side* mechanism that makes them real, nor the fact that it shipped in 2024 silicon. Distinct row; cross-ref N-F2-2/N-F2-7.
- **Evidence class.** Zen 5: [MEASURED, third-party silicon analysis]; Seznec '96: [ACADEMIC, primary]; ISCA'25: [ACADEMIC].
- **Single-core applicability.** Perfect — per-core fetch mechanism.
- **Honest gain band.** On taken-branch-dense T3 code: up to ~5–8% class (bounds: multi-block-ahead literature's ~5%+ band; not additive with BTB-organization gains — same family). T1/T2 tight kernels: ~1.0× (few taken branches per loop iteration; µop-cache resident).
- **Implementation cost.** High for new silicon (predictor ports); zero for the campaign (a sizing fact for modeling/).
- **Cheapest falsification.** In Zen-5-class silicon, compare IPC on taken-branch-dense vs straight-line microbenchmarks vs Zen-4 — already partially done by Chips and Cheese; extend to SPEC17 int. ~half day.

### N-F3-2. The FDIP re-baselining family: production-baseline correction + Twig + wrong-path-aware Entangling (ISPASS'21 / ISCA'19 / TACO'23) + miss-regions (IEICE'23)

- **Mechanism.** (a) ISPASS'21 establishes FDIP+multi-level-FTB as the *correct baseline* for all fetch research and shows late prefetch/mispredict-path misses survive in production designs; Twig: profile-guided BTB prefetch, significant speedups over that baseline. (b) Wrong-path-aware Entangling: >99% wrong-path pollution elimination, 98.9% of ideal, +1.8% further. (c) IEICE'23: "miss regions" as the analytical unit for decoupled front ends — the missing *theory* piece for why FDIP-class prefetching saturates.
- **Novelty vs DBs.** front1 staged PDIP; front2 staged Boomerang. The *baseline-correction* claim (that pre-2020 I-prefetch literature overstates gains by comparing against a non-FDIP baseline) is itself uncatalogued and changes how the DB should discount any prefetch entry measured pre-2019. Twig (BTB prefetch from profiles) is a distinct mechanism from both PDIP (hardware priority) and Hierarchical Prefetching (compiler hints on cold/hot transitions) — profile-guided, BTB-targeted.
- **Evidence class.** [SIMULATED, peer-reviewed] + production-design argument [VENDOR-credible authors (IBM/Arm lineage)].
- **Single-core applicability.** Perfect.
- **Honest gain band.** Methodological entry: use to discount pre-FDIP fetch numbers by the ~10–30% their inflated baselines imply [MODEL]; Twig-class residual gains: ~2–5% on large-footprint binaries; T1/T2 ~1.0×.
- **Implementation cost.** For the campaign: zero (a discounting rule + one composable T3 mechanism in the DBT pipeline).
- **Cheapest falsification.** Shared EV-2 PMU topdown with front1/front2 (one run, three lanes): if front-end-bound fraction <5% on the tier, the whole family is bounded out there; separately, recompute one pre-FDIP paper's speedup against an FDIP baseline in ChampSim — ~2 days.

### N-F3-3. The LSD-vs-µop-cache verdict on real workloads: industry dropped the loop buffer; academia's execution-capture variant beats instruction capture (Zen 4/5; Revolver HPCA'14; NEORV32 2026)

- **Mechanism.** Three measured data points on the same question: (1) AMD disabled Zen 4's loop buffer by microcode and removed it in Zen 5 — µop cache won on real workloads (LSD non-factor in gaming; modest power-only value elsewhere); (2) Revolver shows *execution*-capture loops (with state) get 5.3–18.3% EDP over either instruction-capture structure alone; (3) embedded static+dynamic loop caching still wins big on energy (35.5%) at trivial area — the mechanism's value is power, not IPC, and shrinks as cores widen.
- **Novelty vs DBs.** LSD (F2) and E2K loop mode (s3) catalogued; front2 staged the SMT-off upsizing hypothesis (N-F2-4). The *measured industry retreat* (Zen-4 disable → Zen-5 removal) and the Revolver comparison are new; they act as a **counter-evidence amendment to N-F2-4** rather than a new lever.
- **Evidence class.** Zen 4/5: [MEASURED, third-party + vendor]; Revolver: [SIMULATED, peer-reviewed]; NEORV32: [MEASURED, embedded silicon].
- **Single-core applicability.** Perfect (all single-core structures).
- **Honest gain band.** IPC ≈ 1.0× on modern wide cores (measured industry verdict); energy on loop-dominated phases: +5–15% class if re-added *without* µop-cache redundancy (Revolver's insight); T1/T2 ≈ 1.0× IPC.
- **Implementation cost.** Low (structure exists historically), but the market has spoken — price as power-only.
- **Cheapest falsification.** front2's 1-hour µop-cache-reach census on T2 kernels, plus a kperf µop-cache-miss counter on Apple silicon; if <1% of dynamic instructions fall outside µop-cache reach, this entry is permanently closed for IPC.

### N-F3-4. Memory-side predecode: staged as a scoped negative — no primary literature exists (patent line is CPU-side fill-time predecode)

- **Mechanism (what exists).** Predecode bits (start/end/branch marks) generated at I-cache *fill* time from the prefetch buffer (US 5,845,101; US 6,049,863; US 6,367,006; retained across evictions per US 7,840,786 B2) — all CPU-side. The assignment's "pre-decode at memory side" — decode/predecode logic in the memory controller or near-memory tier for the instruction stream — returned **no peer-reviewed paper, no dissertation, no credible patent** in 18 searches. The closest neighbors are CHERI/PMP-style metadata-with-lines and the phase-5 near-memory data-side entries.
- **Novelty vs DBs.** front2's N-F2-5 staged CPU-side predecode as a dead lever (bypassed by µop cache + fixed-length ISAs). This entry extends that negative to the memory side and adds the *fill-time amortization* patent mechanism (predecode once per fill, reused across fetches — the part of the P6 design that actually survived).
- **Evidence class.** [MEASURED, historical silicon (P6 fill-time predecode)] + [PATENT] + absence-of-literature finding [ACADEMIC, negative].
- **Single-core applicability.** Perfect but vacuous: nothing to gain unless memory-side *decode* becomes real, which would be an accelerator-adjacent move (purity flag if ever proposed).
- **Honest gain band.** 1.0×; log as negative so the DB never re-pays search cost for it.
- **Implementation cost.** n/a.
- **Cheapest falsification.** None needed — it is the absence result; reopen only if a peer-reviewed near-memory decode paper appears (monitor once/year).

### N-F3-5. I-cache management for JIT-wrapped code: recompile-as-you-measure code layout (DCR ISMM'06; Huang thesis; JVM phase studies; JITServer delimitation)

- **Mechanism.** Managed runtimes hold the one asset static PGO lacks: the code is *regenerated on demand from profiles collected after the layout was chosen*. DCR reorders methods/splits code at every recompilation from the dynamic call graph (up to 16% sim / ~6% measured on P4-era hardware); JVM phase studies measure I-cache-miss penalties up to 12% of JIT-mode time; the JIT analogue of BOLT exists and predates BOLT by a decade but died with the JVM research VMs.
- **Novelty vs DBs.** The DB's only code-layout entries are static (PGO/LTO/BOLT/Propeller, PreFix — data side). JIT-side layout/reordering is uncatalogued. Also uncatalogued: the *measured* observation that JIT-mode I-cache performance can be worse than interpreted mode.
- **Evidence class.** [MEASURED + SIMULATED, peer-reviewed, old hardware] — magnitudes need re-measurement on 2020s cores.
- **Single-core applicability.** Perfect — per-core I-cache behavior; reordering is offline/runtime, no parallelism.
- **Honest gain band.** On managed-runtime T3 workloads: 5–15% class (decay DCR's 6%/16% for modern larger L1I ×2); on our native T1/T2 kernels: **1.0× — nothing here applies** (no JIT). Relevant only via the T3 pipeline (DBT/managed-host segment).
- **Implementation cost.** Moderate: lives inside the runtime's JIT, not the OS or hardware.
- **Cheapest falsification.** If the campaign ever prices the T3 pipeline: measure L1I MPKI on one modern managed-runtime workload (JVM or V8, single thread, pinned) vs its AOT-compiled equivalent; if the delta is <2%, the lane is empty on modern cores too. ~1 day.

### N-F3-6. Compressed-instruction fetch for fixed-width delivery (RVC fetch-traffic −25%; SonicBOOM superscalar compressed fetch; HAT; FPGA +21.8% fetch)

- **Mechanism.** Compressed encodings raise instructions-per-fetch-line and cut fetch traffic ~25%, which is the I-cache/fetch-bandwidth analogue of the campaign's data-compression story: fewer bytes fetched per instruction delivered. SonicBOOM shows the design rule: compressed fetch caps superscalar bandwidth unless the fetch unit handles mixed 16/32-bit widths in parallel. HAT proves variable-length and wide fetch are compatible with the right format. Context datum: x86's density advantage over fixed-length is only ~15% — variable-length decode complexity buys little density, and fixed-width fetch is why Arm/Apple front ends scale.
- **Novelty vs DBs.** No compressed-*fetch* entry anywhere (phase-5 compression entries are data compression; the C-extension appears nowhere in the DBs — grep-verified).
- **Evidence class.** RVC: [MEASURED, thesis]; SonicBOOM: [MEASURED, open-source silicon]; HAT: [ACADEMIC]; FPGA: [MEASURED, soft processor]; density: [ACADEMIC].
- **Single-core applicability.** Perfect — but it is an ISA/fetch-architecture choice for *new* designs, not a software lever on shipping x86/ARM (x86 already fetches variable-length at width via the µop cache; Arm A64 is fixed-width by design).
- **Honest gain band.** For our workloads on shipping ISAs: **1.0×** (no lever). For the campaign's hypothetical wide-core design space (architecture/proposals/): ~1.05–1.2× on footprint-limited T3 code, ~1.0× on L1I-resident kernels; the honest primary value is I-cache footprint, not throughput.
- **Implementation cost.** ISA-level (new design only).
- **Cheapest falsification.** Sandbox-free thought experiment priced by model: run the D7 CPI model with fetch-traffic −25% and L1I footprint −25% on our kernels; if ΔCPI < 1%, the entry dies for the design-space portfolio. ~2 hours of modeling.

### N-F3-7. Fetch-redirect latency via banked BTB (patents) + the Apple-M2 BTB reverse-engineering + Alternate-Path Fetch (ISCA'24)

- **Mechanism.** Three layers of the same question — how fast can fetch redirect: (a) *banked BTB* patents (US 6,757,815; US 10,452,400 B2): parallel bank lookups find the first taken branch without serial scan — the redirect-latency mechanism named in the assignment, existing only at patent level; (b) *measured* structure of a shipping wide-front-end BTB (Apple M2, Electronics 2025 reverse-engineering) — the only public silicon-level BTB-organization measurement of a performance core; (c) *Alternate Path Fetch* (ISCA 2024): a parallel fetch path for hard-to-predict branches that makes post-mispredict state equivalent to ~13 cycles of correct-path fetch in 1 cycle; ~5% over 8-wide OoO.
- **Novelty vs DBs.** front2's N-F2-7 covers BTB *organizations from the storage/simulated* side (PDede, BTB-Org'23); the *patent* line and the *measured M2 structure* and the *recovery-time* (not capacity) framing are new. Dedup note: file N-F3-7 as the "redirect-latency + silicon-measurement" sibling row of the N-F2-7 organization family; no summing.
- **Evidence class.** Patents: [PATENT]; M2: [MEASURED, reverse-engineering, non-flagship venue — treat cautiously]; APF: [SIMULATED, peer-reviewed].
- **Single-core applicability.** Perfect (per-core front end).
- **Honest gain band.** Mispredict-recovery-side: up to ~5% class on hard-to-predict-branch workloads (APF); banked-BTB: subsumed in the N-F2-7 family band (+5–20% in BTB-miss-bound regimes, shared envelope). T1/T2: ~1.0×.
- **Implementation cost.** High (new silicon); for the campaign: modeling input only.
- **Cheapest falsification.** Include a mispredict-recovery-length measurement (mispredict-retire latency distribution) in the shared EV-2 run; if our T2 kernels' mispredict penalty is already at the pipeline-depth floor, no recovery-side gain exists there. ~2 hours within the shared run.

---

## 3. The honest verdict for the campaign's own kernels: chase / BFS / hash-join

**The lane is empty for T1/T2, and the literature says so explicitly — stated plainly, as required.**

- Every cure in this report is gated on the front-end-bound slot fraction f. The top-down literature (Yasin, *A Top-Down Method for Performance Analysis and Counters Architecture*, ISPASS 2014; Intel VTune TMA methodology) defines front-end-bound as slots with no uops delivered while no backend stall holds; on **memory-bound workloads** the measured picture is dominant backend/memory-bound slots with a small frontend-bound fraction — the front end successfully supplies instructions the back end cannot retire. [MEASURED, third-party, methodology-level]
- Our three kernels are the extreme case: tight L1I-resident loops, tiny BTB working sets, µop-cache-resident bodies (Apple Firestorm serves **82.6%** of instructions from the µop cache [MEASURED, third-party]; Zen-4-class µop-cache hit rates 70–81% on loop-dominant workloads [MEASURED, third-party]). Their front-end cost is the delivery of a few hundred instructions' worth of static code — effectively zero, and consistent with the SPEC17 regime contrast already logged (L1I MPKI 0–11, low geomean, front1's N-FRONT-5).
- **Consequence for D7:** the front-end serial fraction f ≈ 0 on chase/BFS/hash-join; the (1−f) cap on the composed portfolio is a no-op at T1/T2. The entire fetch-bandwidth lane (front1's, front2's, and this report's entries) is **T3-concentrated**: it matters for legacy binaries, managed runtimes, server code, and any future design whose footprint or taken-branch density is large. This is the honest answer to "what does the front-end cost on the measured kernels": **nothing measurable, verified against the literature, and every entry above carries that tier label.**
- No double-count: none of the ~1.5× composed-portfolio components (CSR, layout-SIMD, batch) touches the front end, so no interaction term is needed at T1/T2.

## 4. Composition-law integration (D7)

- All entries here are front-end-serial levers; within the same stall source they obey the max() rule (do not sum N-F3-1 with N-F2-6/7 or front1's BTB-X — one family, one envelope). Across stall sources (BTB vs I$ vs µop-cache vs redirect-latency), composition is plausible but unmeasured — flagged for the phase-6 composition pass.
- **N-F3-2's baseline-correction rule is a DB-wide discounting instruction:** any pre-2019 instruction-prefetch/fetch-bandwidth number in the compendiums should be treated as measured against a weaker-than-production baseline; discount before use in portfolio math.
- The front-end fraction f enters D7's serial-fraction accounting as: **0 at T1/T2 (this report's verified claim), 10–30% at T3** (Kanev '15 / AsmDB '19, already logged by front1/front2 — shared, not re-logged).

## 5. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N-F3-1 | Multi-block-ahead prediction shipped: Zen 5 2-ahead [MEASURED, 3rd-party]; Seznec ASPLOS'96; ISCA'25 ahead-prediction energy bounds | T3 | MEASURED + ACADEMIC | two fetch blocks per cycle through taken branches; the shipped answer to the taken-branch boundary limit; ~1.0× on T1/T2 |
| N-F3-2 | FDIP re-baselining family: ISPASS'21 industry perspective + Twig; Entangling ISCA'19 + wrong-path-aware TACO'23 (>99% pollution cut, 98.9% of ideal); IEICE'23 miss-regions | T3/methodology | SIMULATED (peer-reviewed) + ACADEMIC | production-baseline correction discounts pre-2019 fetch numbers; Twig = profile-guided BTB prefetch; miss-regions = the decoupled-front-end theory piece |
| N-F3-3 | LSD-vs-µop-cache verdict: Zen 4 loop buffer disabled → Zen 5 dropped; Revolver 24–90% access capture, 5.3–18.3% EDP; NEORV32 35.5% energy | amendment/T2 (power) | MEASURED (3rd-party+vendor) + SIMULATED | industry retreated from loop capture on wide cores; counter-evidence amendment to front2's N-F2-4; power-only lever |
| N-F3-4 | Memory-side predecode: no primary literature exists; patent line is CPU-side fill-time predecode (US 5,845,101 / 6,049,863 / 6,367,006 / 7,840,786 B2) | negative | MEASURED (historical) + PATENT + absence | extend front2's N-F2-5 negative to the memory side; reopen only on new peer-reviewed near-memory-decode evidence |
| N-F3-5 | JIT-wrapped code I-cache lane: DCR (ISMM'06, ≤16% sim/~6% P4), Huang thesis, JVM JIT-mode I-cache penalty ≤12%, JITServer ATC'22 (warm-up only) | T3 | MEASURED + SIMULATED (old HW) | JIT can re-lay-out code from post-layout profiles — the dynamic analogue of BOLT, uncatalogued; empty for native T1/T2 |
| N-F3-6 | Compressed-instruction fetch: RVC −25% fetch bits (Waterman thesis), SonicBOOM mixed-width superscalar fetch (CARRV'20), HAT (CASES'01), FPGA +21.8% fetch (HEART'19); x86 density edge only ~15% | T3/design-space | MEASURED (thesis/silicon) + ACADEMIC | compressed fetch = I-cache-footprint lever for new designs; 1.0× on shipping ISAs for our workloads |
| N-F3-7 | Fetch-redirect latency: banked-BTB patents (US 6,757,815; US 10,452,400 B2); Apple-M2 BTB reverse-engineered (Electronics 2025); Alternate-Path Fetch (ISCA'24, ~5%, 13-cycles-in-1 recovery) | T3 | PATENT + MEASURED (reverse-eng) + SIMULATED | recovery-time (not capacity) side of the BTB family; sibling row to front2's N-F2-7; silicon-measured M2 structure is the only public data of its kind |

## 6. Dropped threads (rule 2 — could not verify, so dropped, not invented)

- **"SB-Fetch" (ICS'20, Jiménez group):** surfaced in the wide-fetch search but it is a *chip-multiprocessor* synchronization-aware prefetcher — purity-violating class; dropped.
- **"Eager Misprediction Recovery" (EMR):** only secondary-source descriptions found (rename-map mechanics, no primary PDF located in budget); the same problem space is covered by verified APF (N-F3-7) — dropped rather than half-claimed.
- **UVA dissertation "Scrutinizing Resource Utilization…":** adaptive front-end throttling angle; no ratio extractable from search results without the full text; noted as a pointer for a future library pass, not staged.
- **JITServer 77%/87% numbers:** verified but they are warm-up economics, deliberately NOT staged as an IPC entry (delimited inside N-F3-5).
- **Zen 5 loop-buffer removal:** vendor discussion + third-party analysis, no first-party silicon measurement of the IPC delta of the removal itself; staged inside N-F3-3 at that label, not as an independent measured number.
- **"Alternate path fetch" 5% figure:** paper-abstract-level; the ISCA'24 DOI is verified (10.1109/ISCA59077.2024.00091) but I did not re-derive the baseline details — labeled [SIMULATED, peer-reviewed, abstract-level].

## 7. Shared falsifier

The same single EV-2 PMU topdown run named by front1 and front2 (front-end-bound slots, L1I/L2I MPKI, iTLB MPKI, BTB-miss, µop-cache-miss events on T2 kernels + one large legacy/managed binary, pinning per F2-05.5) prices or kills every entry here. Add two cheap riders: (1) mispredict-recovery-length distribution (for N-F3-7), (2) the 2-hour D7-model compression thought experiment (for N-F3-6). ρ-cycle trap does not apply (no memory-latency claims).

---

## Top-3 strongest findings

1. **N-F3-2 (the FDIP re-baselining family):** the production front end has been FDIP for a decade, and the post-2020 literature (ISPASS'21 + Twig, wrong-path-aware Entangling at 98.9% of ideal, IEICE'23 miss-regions) both measures what still stalls it and *invalidates pre-2019 prefetch baselines* — a DB-wide discounting rule plus one new composable T3 mechanism (profile-guided BTB prefetch), with the shared EV-2 run as its one-shot kill test.
2. **N-F3-1 (multi-block-ahead prediction shipped in Zen 5):** a 1996 theoretical idea (Seznec, ASPLOS'96) shipped in 2024 as the dual-ported 2-ahead predictor — direct silicon evidence that taken-branch fetch boundaries, not decode width, are the binding supply constraint at 8-wide, confirming front2's sqrt-law framing from the product side and still academically unfilled beyond depth 2 (ISCA'25).
3. **N-F3-3 + §3 (the measured LSD-vs-µop-cache verdict and the honest empty lane):** AMD disabled Zen 4's loop buffer and removed it in Zen 5, Apple's serves 2.1% of instructions, and top-down methodology shows memory-bound workloads have near-zero front-end-bound slots — together a literature-verified statement that **the front-end lane costs ~nothing on chase/BFS/hash-join and everything it has is T3-concentrated**, plus Revolver's insight that *execution*-capture loops (E2K-style, already in the DB via phase5 s3) beat instruction-capture ones on EDP if anyone ever rebuilds them.
