# D1-front2 — CPU front-end beyond front1: µop-cache miss handling, predecode, loop buffers under SMT-off, wide instruction supply, large BTBs, decode-bypass

**Division:** CPU front-end (worker 2 of the front-end split, `d1-front2`).
**Date:** 2027-01-01.
**Worker id:** d1-front2, Phase 6.

## What I read first (rule 1)

1. `AGENTS.md` (evidence rules, T1/T2/T3 discipline, single-core purity).
2. `FINDINGS_MAP.md` (all-phase graded map; note: phase-5 front-end worker `f1a` failed and never ran).
3. `phase4/NOVELTY_DB.md` (front-end catalog: µop cache, LSD, wide/dual-cluster decode, fusion, trace cache; branch accuracy family; D7 composition laws).
4. `phase5/NOVELTY_DB.md` (full 2,423-line read of the front-end-relevant sections: f2a OS/runtime, f5a ISA incl. E2K loop mode + icache pre-load + self-describing packets, f7a data structures; grep sweep across all sections for fetch/decode/BTB/uop/i-cache keywords — the only front-end entries are E2K's loop mode (s3) and CHERI PCC stalls (f5a N3)).
5. `optimization_techniques/technique_compendium.md` + `_vol2.md` front-end rows (F1–F8, D4 DSB aliasing, D9 BTB aliasing, D10 JCC erratum).
6. **`phase6/d1-front1.md`** — the sibling front-end worker's completed report (critical deconfliction source; see below).

## Method

18 web searches (2 HTTP-429 rate-limit hits, absorbed with a 45 s back-off per rule 4; no hammering). Citation chains chased to primary sources (paper PDFs, IEEE/ACM records, patents, vendor docs, third-party measured analyses) for every entry staged below. Claims I could not verify to a primary source were dropped (see §5 "Dropped threads").

## Deconfliction — what I checked and will NOT re-log

**Already catalogued (phase-4 DB / phase-5 DB / Phase-1 compendium) — excluded from staging:**
- µop cache as a structure (F1), LSD (F2), 8–10-wide decode + dual-cluster decode as a concept (F3), macro/µop fusion (F4), decoupled fetch/branch unit (F5), trace cache historical (F6), early fetch bypass (F7), "I See Dead µops" security-aware µop-cache redesign (F8), DSB aliasing anomalies (vol2 D4), BTB branch-aliasing (vol2 D9), JCC erratum (vol2 D10).
- Branch *accuracy* family (TAGE-SC-L, perceptrons, LLBP, multipath, runahead, predication) — f1a's failed lane, deliberately not mine.
- E2K loop mode (loop control/induction/recurrences in hardware at VLIW width) and icache pre-load — phase5 s3_elbrus, staged there; my loop-buffer entries below are distinct (shipping-Arm/Apple forms and the SMT-off dimension) and cross-reference it.
- CHERI PCC front-end stalls (f5a N3) — not touched.
- Large-page/iTLB management (memory section), Control-Flow Decoupling MICRO'12, excluded negatives (value prediction, VLIW/EPIC, TTA).

**Sibling worker d1-front1 (phase6/d1-front1.md) already staged — I do NOT re-log these:** BTB-X (HPCA'23), PDIP (ASPLOS'24), Hierarchical Prefetching (ASPLOS'25), TRRIP (arXiv'25), Bullseye, IP-CaT (ISCA'26), and the Kanev ISCA'15 15–30%-of-slots wall + Song HPCA'21 SPEC17 L1I MPKI 0–11 regime contrast. Where my finds are same-family but mechanistically distinct (Boomerang vs BTB-X; EMISSARY vs TRRIP; AsmDB code prefetch vs Hierarchical Prefetching), I stage them with explicit dedup notes so the phase-6 DB editor merges, not duplicates.

**Result of the overlap check:** despite front1 having taken the fetch-bandwidth/BTB lane, the following whole sub-lanes had zero entries in any catalogue: (a) µop-cache *management and miss handling* (the DB has the µop cache but nothing about its utilization, replacement, or miss-path cost); (b) predecode/instruction-boundary machinery; (c) loop buffers as shipping SMT-off mechanisms; (d) the *purity* of "8-wide decode" claims; (e) the large-BTB organization studies predating/complementing BTB-X; (f) instruction-side L2 policy/bypass; (g) the sqrt-bandwidth sizing law for wide fetch. Everything below is new relative to all catalogues.

---

## 1. The lane's anchor findings

### 1.1 The measured shape of µop-cache misses on real code [MEASURED, third-party, primary]

- **UC-Check** (Kim*, Oh*, Kwon et al., MICRO 2021, SNU; `dl.acm.org/doi/10.1145/3466752.3480079`): first systematic characterization of shipping x86 µop caches (Haswell→Zen). On a µop-cache miss the pipeline falls back to the legacy decode path — the miss penalty is not a fetch bubble but a *decoder-re-engagement* penalty, and utilization on real code is far below the nominal capacity (their microbenchmarks reverse-engineer set/way structure, per-entry uop counts, and replacement; utilization measurements show large fractions of entries wasted on partial lines). [MEASURED, real silicon]
- **Kotra & Kalamatianos (AMD), MICRO 2020** report the same disease from the vendor side: µop-cache *internal fragmentation* (entries terminated at I-cache-line boundaries hold short uop groups) is what wastes capacity on server-class code.
- **FURBYS** (Zhu, Zhao, Gao, Braun, Khan, Litz, Kasikci, Deng; HPCA 2025; `homes.cs.washington.edu/~baris/public/furbys.pdf`): data-center applications suffer *frequent* µop-cache misses; their policy cuts µop-cache misses **14.34% vs LRU** (1.84× the prior SOTA policy), equivalent to an LRU policy on a **1.5–2× larger µop cache**, but the honest IPC gain is only **+0.47% geomean** (up to **+3.10% perf/W**).

**Lane verdict (honest):** µop-cache *replacement policy* is a real but small lever on IPC (~0.5–1%) and a moderate perf/W lever (~3%). The bigger prize in this sub-lane is utilization/fragmentation, not replacement.

### 1.2 Decode-bypass is the shipping winning design — measured on Apple Firestorm [MEASURED, third-party]

Dougall Johnson's Firestorm reverse-engineering (`dougallj.github.io/applecpu/firestorm.html`, 2021): instruction-source census on Apple M1 Firestorm: **~82.6% of instructions are served from the µop cache, ~14.6% from the decoders, ~2.1% from the loop buffer**, remainder from µcode. [MEASURED, real silicon] The shipping frontier core has effectively *reversed* the P4 ratio: decode is the cold path. Any "improve the decoder" proposal on a modern wide core touches ≤15% of the instruction stream by default — and the µop cache's miss path is where that 15% is lost. This datum reframes the whole lane: **the decoder is becoming the exception handler of the front end.**

---

## 2. Staged novelty entries

Each entry: mechanism / novelty vs DBs / evidence class / single-core applicability / honest gain band / implementation cost / cheapest falsification.

### N-F2-1. "8-wide decode" on shipping silicon is SMT-pair-wide, not single-thread-wide — the single-core purity hole in the campaign's wide-decode evidence

- **Mechanism.** AMD Zen 5 implements "8-wide decode" as two 4-wide decode clusters; Chips and Cheese's 2024–25 measurements (Ryzen 9950X; "Disabling Zen 5's Op Cache and Exploring its Clustered Decoder," Jan 2025) show each cluster is dedicated to one SMT thread — **a single thread (SMT off, sibling idle) sustains only 4-wide decode**; the 8-wide rate exists only across the SMT pair. The stated obstacle is re-serializing two out-of-order cluster streams into one µop queue. Intel's counterexample: Crestmont/Skymont E-cores *do* merge their 3-wide clusters for a single thread (6-wide single-thread decode). Apple Firestorm sustains 8-wide decode on one thread, but leans on the 82.6% µop-cache hit rate to keep the decoders (a historically slower path) off the critical path.
- **Novelty vs DBs.** The compendium's F3 ("8–10-wide decode, dual cluster, ~1.5× component from Firestorm/Zen5 evidence") books wide decode as a *single-core* technique. This entry shows the flagship x86 evidence for it is **not single-thread-achievable** — a de-rating of a catalogued entry, like f5a's CHERI de-rating. The unshipped mechanism is explicit: a merged dual-cluster decoder serving ONE thread (Skymont proves cluster-merging is possible; nothing ships it at performance-core width, and the queue re-serialization is the open problem).
- **Evidence class.** [MEASURED, third-party silicon-level analysis (Chips and Cheese); Skymont merging: vendor-documented.]
- **Single-core applicability.** The core point: it *corrects* single-core accounting. The sizing law that governs how much decode width one thread even needs is **N-F2-2**.
- **Honest gain band.** Not a speedup by itself — a correction. Zen-5-class single-thread decode is 4-wide, so the campaign's "8-wide decode ⇒ ~1.5× component" must be re-priced: a single thread's decode-width gain is bounded by N-F2-2's sqrt law, and the *realized* single-thread wide-supply mechanism on the best shipping core is the µop cache (82.6%), not wide decode.
- **Implementation cost.** Merged-cluster single-thread decode: queue merge logic at the µop queue (the known hard part); no ISA change.
- **Cheapest falsification.** Counter-example search rather than measurement: any performance core that sustains ≥6-wide decode per single thread from *decode* (not µop cache) disconfirms the "nobody ships merged wide decode single-thread" claim; Skymont's 6-wide merged decode already bounds it. ~1 hour of documentation checking.

### N-F2-2. The sqrt-bandwidth sizing law for wide fetch (Michaud–Seznec–Jourdan) — the campaign has no model of how much fetch bandwidth one thread needs

- **Mechanism.** Michaud, Seznec, Jourdan, "Exploring instruction-fetch bandwidth requirement in wide-issue superscalar processors," MICRO-35 2002 (HAL inria-00077111; journal version *Int. J. Parallel Programming* 2003): the fetch bandwidth a single out-of-order thread needs to avoid starving the window scales as the **square root of the distance between mispredicted branches** — with accurate prediction (TAGE-class), fetch bandwidth requirements grow slowly with issue width, and the binding resource shifts to *taken-branch boundaries per cycle* (one basic block per cycle unless multiple branches can be resolved per fetch block).
- **Novelty vs DBs.** The DB has branch *accuracy* entries and F3 wide-decode, but no entry prices *how much* instruction supply 8-wide actually needs, nor what limits it (taken-branch density, not i-cache, once TAGE is good). This is the quantitative link between the branch-accuracy lane (f1a) and the bandwidth lane (front1 + this report) that neither has.
- **Evidence class.** [MODEL/THEOREM] with in-paper [SIMULATED] validation (2002-era cores; re-validate against modern trace lengths).
- **Single-core applicability.** Perfect — it is explicitly a one-thread model. It *bounds* the achievable value of every wide-supply mechanism: for a single thread, past ~6–8 fetch/cycle the marginal requirement is dominated by mispredicted-branch distance, so the high-value levers are fewer taken-branch boundaries per cycle (multi-branch fetch blocks, N-F2-7) and better prediction, not raw decoder width. This directly de-rates N-F2-1's "merged 8-wide decode" into a small band for SPEC-class code and a larger one only where mispredict distances are long (server code).
- **Honest gain band.** Bounding law, not a speedup: it caps decode/fetch-width contributions at roughly the sqrt of mispredict distance in basic blocks; on modern TAGE-class predictors, expect single-thread fetch-width gains **≤1.1–1.2×** vs 4-wide supply for compute kernels [MODEL, honest band derived from the law].
- **Implementation cost.** Zero (a model to adopt in `modeling/`).
- **Cheapest falsification.** Add the sqrt law as a term in the D7/CPI model and check it against any measured wide-front-end IPC dataset (e.g., Zen 5 single-thread vs SMT-pair decode throughput from Chips and Cheese's data). ~half day.

### N-F2-3. µop-cache miss handling & utilization family: CLASP + compaction (MICRO'20), FURBYS (HPCA'25), Alternate-Path µop prefetching (ISCA'24)

- **Mechanism.** Three distinct cure classes for the shipping decode-bypass structure's weak spot (1.1):
  (a) **CLASP + µop-cache compaction** (Kotra & Kalamatianos, AMD, "Improving the Utilization of Micro-operation Caches in x86 Processors," MICRO 2020; US patents 11,016,763 et al.): CLASP relaxes the I-cache-line-boundary termination condition so short sequential uop groups fuse into single entries; compaction variants (RAC / PWAC / F-PWAC) pack multiple uop groups per entry, recovering capacity wasted to internal fragmentation. [SIMULATED, AMD research, server traces]
  (b) **FURBYS** (HPCA 2025, §1.1): practical µop-cache replacement + insertion-bypass tuned to data-center miss frequency: 14.34% miss reduction vs LRU; **+0.47% IPC geomean, +3.10% perf/W**. [SIMULATED, data-center traces]
  (c) **Alternate-Path µop-cache Prefetching** (ISCA 2024, Univ. Murcia/Intel-class collaboration; `dl.acm.org/doi/10.1109/ISCA59077.2024.00092`): prefetches µops along *alternate* (not-taken/mispredicted) paths into the µop cache using cheap alternate-path predictors (8.95–12.95 KB); naïve standalone-prefetcher seeding of the µop cache fails (capacity pressure), but alternate-path selection yields **~1.9–2% average IPC, up to ~12%** on datacenter-class traces. [SIMULATED]
- **Novelty vs DBs.** The DB's only µop-cache entries are the structure itself (F1) and its security redesign (F8). Management, fragmentation, miss-path economics, and µop-cache-targeted prefetch are all uncatalogued. Note the ISCA'24 result explicitly shows the naive version of "prefetch into the µop cache" *doesn't work* — the DB should record that negative too.
- **Evidence class.** [SIMULATED] throughout (no silicon implements any of these yet, to the best of my search); UC-Check provides the [MEASURED] motivation.
- **Single-core applicability.** Perfect — all are per-core front-end structures.
- **Honest gain band.** IPC: **+0.5–3%** (replacement/compaction small; alternate-path prefetch up to ~12% on µop-cache-sensitive server traces only). Perf/W: ~3% class. This is a *polish* lane, not a 10× lane.
- **Implementation cost.** Low: policy/boundary-condition changes to an existing structure; no new pipeline stages.
- **Cheapest falsification.** Reuse front1's EV-2 PMU topdown: on Apple silicon, `idfa.uop_cache_hit`-class events (Dougall's counters) on our T2 kernels + one large legacy binary; if µop-cache miss-bound fraction <2%, the whole sub-lane is bounded at <0.5% IPC. ~half day, shared with front1's experiment.

### N-F2-4. Loop buffers under SMT-off: the shipping evidence and the unshipped upsizing

- **Mechanism (evidence, three tiers).**
  1. **[MEASURED, vendor]** Intel killed the LSD on Skylake/Kaby Lake via microcode because of erratum **SKL150** — an SMT-only correctness bug (short loops touching AH/BH/CH/DH misbehave when both hyperthreads run). The correctness failure mode of instruction-loop capture is *SMT-specific*; with SMT off, the entire class of LSD bugs is void.
  2. **[VENDOR-documented]** Arm Cortex-A77 ships a dedicated **23-entry loop buffer** in an SMT-off design, positioned explicitly as the low-power fetch-bypass for tight loops complementing the µop cache (arm announcements + third-party teardowns).
  3. **[MEASURED, third-party]** On Apple Firestorm (SMT-off, loop buffer present), the loop buffer serves only **~2.1% of instructions** — the µop cache (82.6%) has absorbed the loop-buffer's role (§1.2).
- **The unshipped mechanism (staged, [SPECULATIVE]):** an SMT-off design point can afford a *much* larger loop buffer than Skylake's 28-uop LSD — both because SKL150-class hazards don't apply and because there is no second thread competing for the buffer. Honest expectation: **IPC ~1.0–1.02×** (tight loops are already captured by the µop cache on every modern core), perf/W **+5–10% on loop-dominated phases** (skips µop-cache tag + lookup), à la the E2K loop-mode insight (phase5 s3) but without owning induction/recurrences.
- **Novelty vs DBs.** LSD (F2) and E2K loop mode (phase5 s3) are catalogued; the *SMT-off dimension* — the erratum evidence that loop-capture correctness is SMT-bound, and the upsizing translation — is not. Generic "loop buffer" concept treated as catalogued per deconfliction; only the SMT-off-specific claim is staged.
- **Evidence class.** Tiers 1–3 as tagged above; the upsizing proposal is [SPECULATIVE] until simulated/measured.
- **Single-core applicability.** Perfect (it only exists in SMT-off, which is the campaign's regime).
- **Honest gain band.** As above; explicitly a power/efficiency lever with ≤2% IPC upside. Do not book IPC.
- **Implementation cost.** Very low (a bigger circular buffer + iteration-detect logic).
- **Cheapest falsification.** Software-side bound first: count loops in our T2 kernels whose bodies exceed typical µop-cache coverage (e.g., >64 uops or µop-cache-conflicted) via perf/ Instruments; if <1% of dynamic iterations fall outside µop-cache reach, no hardware needed. ~1 hour.

### N-F2-5. Predecode / instruction-boundary machinery: catalogued-in-patents, dead-as-a-lever — staged as a scoped negative

- **Mechanism (what it was).** Predecode metadata (instruction start/length marks) stored with instruction bytes so wide decode doesn't re-scan for boundaries — the P6-class design; patent line: US 5,689,672 / US 5,970,235 ("Pre-decoded instruction cache... variable byte-length instructions"), WO 1997/013192 (instruction predecode + multiple decode). Modern relevance: variable-length decode "scales poorly" with width (Heidi Pan, Berkeley, "High Performance Variable-Length Instruction Encodings"; SHRINK, ISCA 2015, makes the same point for ISA-recycling schemes).
- **Novelty vs DBs.** Not in any DB entry (the compendium's F3 covers wide decode but not the boundary-resolution sub-problem).
- **Evidence class.** [MEASURED, historical silicon] for the P6 mechanism; [ACADEMIC] for the scaling claims.
- **Why staged as scoped negative.** On 2020s silicon the boundary problem has been *bypassed*, not solved: fixed-length decode-friendly designs (Arm A64) and the µop-cache-centric front end (82.6% bypass, §1.2) plus dual-cluster split (Zen 5) keep predecode off the critical path. I found **no 2020–2026 peer-reviewed revival of predecode caches for wide cores**. A revived predecode cache would only pay on a hypothetical 8-wide single-thread x86 decode — which N-F2-1 shows nobody ships, and N-F2-2 shows is barely needed.
- **Single-core applicability.** Perfect but pointless: [SPECULATIVE] band ~1.0× for any design that also has a µop cache.
- **Cheapest falsification.** If N-F2-1's merged 8-wide single-thread decode is ever built, measure decode-stage occupancy; predecode earns an entry only if boundary resolution shows ≥5% of front-end cycles. Otherwise dead.

### N-F2-6. Boomerang (HPCA 2017): metadata-free BTB-directed control-flow delivery — the missing ancestor of front1's BTB-X/PDIP class

- **Mechanism.** Kumar, Huang, Grot, Nagarajan, HPCA 2017 (`users.cs.utah.edu/~vijay/papers/hpca17b.pdf`): a branch-predictor-directed prefetcher that pre-fills **both I-cache blocks and missing BTB entries**, with no separate prefetch metadata; decouples target discovery from fetch timing. Measured: front-end stall cycles **−50–75%, BTB-related flushes ~eliminated, +27.5% average** on server/scale-out workloads.
- **Novelty vs DBs.** front1 staged BTB-X (HPCA'23) and PDIP (ASPLOS'24) but missed Boomerang — the 2017 paper that established BTB-prefill-as-first-class and would be their natural baselines/ancestors. Same *family* (fetch-bandwidth via BTB provision), distinct mechanism (metadata-free predictor-directed joint I$/BTB prefetch vs BTB-X's hierarchical BTB or PDIP's priority queue). Dedup note for the DB editor: **merge into the front1 family as its ancestor with its own row** — the +27.5% number is the largest in the family and predates BTB-X by 6 years.
- **Evidence class.** [SIMULATED, server traces, peer-reviewed HPCA].
- **Single-core applicability.** Perfect (single-core front-end structure).
- **Honest gain band.** T3/datacenter-shaped binaries: +10–25% class (take Boomerang's 27.5% and BTB-X's 39% as the family's envelope, not to be summed); T1/T2 (our kernels): ~1.0× (BTB working set trivial).
- **Implementation cost.** Moderate: predictor-to-prefetch plumbing + a prefetch-capable BTB.
- **Cheapest falsification.** Same EV-2 topdown as front1 (shared run): if front-end-bound fraction <5% on the tier, family gains vanish there.

### N-F2-7. Large-BTB organization studies at 10K+ entries: PDede (MICRO'21) and "Branch Target Buffer Organizations" (MICRO'23)

- **Mechanism.**
  (a) **PDede** (Kanellopoulos et al., MICRO 2021; `people.ucsc.edu/~hlitz/papers/pdede.pdf`): partitioned, deduplicated, delta-encoded BTB — targets the redundancy among branches/targets that dominates a 10K+-entry BTB's storage; **iso-miss-rate at 42–49% lower BTB storage**, i.e., 2× the effective capacity per mm², which is how you get to 10K+ entries without a latency cliff. [SIMULATED, server workloads]
  (b) **"Branch Target Buffer Organizations"** (Perais & Sheikh, MICRO 2023; HAL hal-04234792): the systematic study the lane lacked — compares per-branch (I-BTB) vs block-based (B-BTB, MB-BTB: multiple branch slots per fetch block) organizations against an **ideal 512K-entry BTB**; block-based organizations let wide front-ends resolve *multiple taken branches per cycle* (directly attacking the one-basic-block-per-cycle limit that N-F2-2 identifies as the binding constraint) at a fraction of the entry count. [SIMULATED]
- **Novelty vs DBs.** front1 staged BTB-X (storage-effective *hierarchy*) but not PDede (storage-effective *encoding*) nor the Perais–Sheikh organization taxonomy. Compundium vol2 D9 covers aliasing pathology, not organization. All three are distinct mechanisms; the DB editor should file them as one "large-BTB organization" family (Boomerang, BTB-X, PDede, BTB-Org'23) with no summing.
- **Evidence class.** [SIMULATED, peer-reviewed] for both; PDede additionally has an AMD patent trail (vendor-credible).
- **Single-core applicability.** Perfect.
- **Honest gain band.** Capacity-equivalent gains in the BTB-miss-bound regime only: +5–20% on large-footprint binaries (envelope shared with N-F2-6/front1's N-FRONT-1 — do not compose); ~1.0× on T1/T2.
- **Implementation cost.** Low–moderate: encoding/partition changes to an existing BTB; block-based org touches fetch-unit alignment logic.
- **Cheapest falsification.** Shared EV-2 run: measure BTB-miss-class events per tier (front1's falsifier already names these); PDede/BTB-Org earn entries only where BTB misses are ≥5% of front-end stalls.

### N-F2-8. AsmDB (ISCA 2019): the fleet-scale front-end study + compiler-driven *code* prefetching (precursor of front1's N-FRONT-3, with a bigger measured miss-reduction)

- **Mechanism.** Nagendra, Ayers, Nagarakatte, et al. (Princeton/Rutgers + Google), "AsmDB: Understanding and Mitigating Front-End Stalls in Warehouse-Scale Computers," ISCA 2019 (`liberty.cs.princeton.edu/Publications/micro20_frontend.pdf`): assembly-level database of Google fleet code; **up to 13.8% of performance potential wasted to front-end stalls on web-search leaf servers**; key finding: a large fraction of I-cache misses come from **distant branches/calls** (jump tables, indirect dispatch, cold code fetched with hot) that next-line/streaming prefetchers structurally cannot cover; their **compiler-driven software code prefetching** reduces I-cache misses by **90–96%** with negligible overhead on the affected binaries.
- **Novelty vs DBs.** front1 staged Kanev ISCA'15 (slot fraction) and Hierarchical Prefetching ASPLOS'25 (software hints). AsmDB is the *diagnostic* + the measured *software* cure with an order-of-magnitude miss-reduction number neither has. Dedup note: same software-hint family as N-FRONT-3 — file as its measured precursor/anchor, one class, no double-counting; AsmDB's 90–96% is miss-reduction (not IPC), N-FRONT-3's +6.6% is IPC — different metrics, complementary evidence.
- **Evidence class.** [MEASURED, production fleet + simulator validation, peer-reviewed].
- **Single-core applicability.** Perfect (per-core stalls; the compiler pass is offline).
- **Honest gain band.** On distant-branch-heavy binaries (server/VM/JIT-host code): several % IPC class; on tight kernels ~1.0×. The 90–96% figure must not be quoted as an IPC speedup.
- **Implementation cost.** Compiler pass + ABI-compatible code annotation; moderate.
- **Cheapest falsification.** Distant-branch-miss census on our T2/T3 binaries via `L1I` miss sampling + source-correlation; if distant control flow is <5% of I-misses on a binary, the pass has no target there. ~1 day.

### N-F2-9. Instruction-side L2 policy family: EMISSARY (ISCA'23) and "Second-Level Caches: Not for Instructions" (TACO 2024)

- **Mechanism.**
  (a) **EMISSARY** (Nagendra et al., ISCA 2023): first **cost-aware** I-cache replacement policy — replaces the line whose *refill would cause the costliest front-end stall*, not the coldest one; **+3.24% IPC geomean (max +23.7%), −2.1% energy** on large-footprint server workloads incl. Google's. [SIMULATED, peer-reviewed]
  (b) **"Second-Level Caches: Not for Instructions"** (TACO 2024; DOI 10.1145/3769080; Diva fulltext diva2:1849477): instructions bypass L2 entirely (L1I misses go toward L3/memory) — unified L2 serves data better; **−0.9% to +8.6%** on sensitive benchmarks, most workloads gain, simplest variant ("Always-Bypass") captures nearly all of it. [SIMULATED, peer-reviewed]
- **Novelty vs DBs.** front1's N-FRONT-4 (TRRIP) is *temperature-based* insertion/replacement; EMISSARY is *cost-aware* replacement (different signal: stall cost vs recency/temperature); the TACO'24 bypass result is a *policy-free* structural claim nobody logged. Data-side RRIP/Hawkeye are catalogued but the instruction-side L2 policy/bypass lane was empty. Dedup: EMISSARY, TRRIP, and L2I-bypass are one sub-family (L2I policy/bypass) — three rows, no summing.
- **Evidence class.** [SIMULATED, peer-reviewed] both.
- **Single-core applicability.** Perfect.
- **Honest gain band.** +1–9% on large-footprint binaries; ~1.0× on our T1/T2 kernels (L2I miss-bound fraction ~0 there).
- **Implementation cost.** Trivial-to-low (policy change; bypass is a lookup-routing change).
- **Cheapest falsification.** Shared EV-2 run: L2I miss MPKI per tier; <2 MPKI on a tier ⇒ family bounded out there.

### N-F2-10 (context, one paragraph — catalogued-adjacent, NOT a new entry)

The Fetch-Target-Buffer / fetch-directed-prefetching lineage — Reinman, Calder, Jouppi, "Fetch Directed Instruction Prefetching" ISCA'99 and "A Scalable Front-End Architecture for Fast Instruction Delivery" (FTB-based decoupled target generation) — is the ancestor of everything in §N-F2-6/7 and of Arm Neoverse's fetch-target-buffer front end (multi-branch fetch blocks, decoupled from fetch timing). It sits inside catalogued F5 ("decoupled fetch/branch unit") + the branch-runahead entry. Logged here only so the DB editor can see the lineage and not fragment the family.

---

## 3. What measurable front-end stalls remain on modern cores, and what unshipped mechanism removes them

Synthesis (all component numbers cited above):

| Front-end stall source | Measured size (regime) | Catalogued cure? | Unshipped/uncatalogued cure staged here |
|---|---|---|---|
| Front-end bound slots on real server code | 15–30% of slots (Kanev '15, front1); up to 13.8% wasted potential (AsmDB '19) | partial (layout/BOLT-class) | AsmDB distant-branch code prefetching (N-F2-8); Boomerang-class joint I$/BTB prefetch (N-F2-6) |
| BTB capacity/miss at 10K+ footprints | envelope +27.5–39% recoverable (N-F2-6; front1's BTB-X) | no | PDede encoding (N-F2-7), block-based BTB (N-F2-7) |
| I-cache/L2I policy | +3.24% geomean (EMISSARY), −0.9/+8.6% (L2I bypass) | no (data-side only, catalogued) | N-F2-9 family |
| µop-cache miss/fragmentation | +0.5–3% IPC / ~3% perf/W (N-F2-3) | structure only (F1) | CLASP/compaction, FURBYS, alternate-path prefetch (N-F2-3) |
| Single-thread decode width | Zen 5 single thread = 4-wide [MEASURED]; sqrt law bounds gains ≤~1.1–1.2× (N-F2-2) | F3 (mis-attributed) | merged-cluster single-thread decode (N-F2-1) — small band, Skymont-precedented |
| Loop-buffer territory | ~2.1% of instructions (Apple, measured); LSD dead via SKL150 | F2, E2K s3 | SMT-off loop-buffer upsizing (N-F2-4) — perf/W lever only |
| Predecode/boundaries | bypassed by design on modern cores | no | staged negative (N-F2-5) |

**Headline answer for the lane:** the *remaining measurable* front-end stalls on modern cores are (1) BTB-miss/i-cache-miss bubbles on large-footprint real code — a real-code, T3-shaped wall worth up to ~1.3–1.4× on the affected binaries, addressed by the joint I$/BTB prefetch + large-BTB-encoding family (N-F2-6/7/8/9), and (2) a small µop-cache/decode-width polish band worth ≤1.05× (N-F2-1/2/3/4). The genuinely *unshipped mechanism with the largest single-core upside* in this lane is the **merged single-thread 8-wide decode + block-based multi-branch fetch supply** — but the sqrt law (N-F2-2) honestly caps it at ~1.1–1.2× for single threads with TAGE-class prediction, so the lane's real value concentrates in the T3/datacenter regime, exactly as front1 concluded independently.

**Single-core purity flags:** (a) Zen 5's 8-wide decode is an SMT-pair figure — any portfolio line that books "8-wide decode" as single-core evidence must be corrected (N-F2-1); (b) the DATE'17 CGRA decode/scheduling-reuse paper surfaced in the decode-bypass search — it executes in a reconfigurable *array*, i.e., an accelerator: **dropped, flagged as purity-violating**; (c) AsmDB/EMISSARY/BTB-X/Boomerang measurements are all per-core simulator or per-core fleet data — compliant.

## 4. Composition-law integration (D7)

- All entries are **front-end-serial levers**: under the saturation law they compose with memory/batch levers as a multiplicative (1+f) term where f = the workload's front-end-bound fraction, and they fight each other (max() rule) within the same stall source: do NOT sum Boomerang + BTB-X + PDede (same family, overlapping coverage); EMISSARY + TRRIP + L2I-bypass likewise. Across families (BTB vs I$ vs µop-cache), composition is plausible but unmeasured — flag for the phase-6 composition pass.
- The front-end fraction f belongs in D7's serial-fraction accounting alongside the serial-chain wall (front1's N-FRONT-5 made the same point; adopted here as shared, not double-logged).
- N-F2-1 + N-F2-2 jointly de-rate the compendium's F3 row ("~1.5× component from Firestorm/Zen5 evidence"): single-thread-achievable wide-decode gain is bounded by the sqrt law and by what the µop cache already delivers; recommended correction for the DB editor.

## 5. Dropped threads (rule 2 — could not verify, so dropped, not invented)

- **"Trace caches revisited on modern workloads":** I searched specifically for a modern (2015–2026) peer-reviewed revival of trace caches on contemporary workloads. None found — the only modern hits are the historical originals (Patterson MICRO'29 lineage), µop-cache papers (which are the trace cache's industrial successors), and a pre-2000s "Software Trace Cache." **Dropped as unverifiable; the honest statement is "the trace-cache idea survives only as the µop cache; no modern revisitation literature exists."**
- **"LBAs":** best reading of the brief's acronym is Loop-Buffer-Architecture-class designs (loop buffer / LSD / decoded-stream-buffer family). Treated per deconfliction as catalogued generically; the SMT-off dimension staged as N-F2-4. If the brief meant something else by "LBAs," flag to the editor — I found no established front-end mechanism by that exact acronym.
- **DATE 2017 CGRA decode/scheduling-reuse paper** — mechanism interesting, target is a reconfigurable array: dropped for purity (§3 flags).
- **JetStream** (IBM BTB-history instruction prefetch, attributed to POWER9-era HPCA'17 in secondary sources): I could not verify the paper's exact venue/results to a primary source within budget (the name collided with a JS benchmark suite); the same mechanism space is covered by verified Boomerang/BTB-X entries — dropped rather than half-claimed.
- **Springer 2024 embedded loop-buffer energy paper** (19.8%/4.5% energy on CHStone/Embench): embedded-only regime, no single-core throughput evidence — noted inside N-F2-4 as [ACADEMIC, embedded], not staged as its own entry.

## 6. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N-F2-1 | Zen 5 "8-wide decode" is SMT-pair-wide; single thread = 4-wide; Skymont merges clusters single-thread; unshipped: merged 8-wide single-thread decode | correction/T2 | MEASURED (third-party silicon) | de-rates compendium F3's single-core attribution; Skymont precedents cluster-merging |
| N-F2-2 | Michaud–Seznec–Jourdan sqrt(mispredict-distance) fetch-bandwidth sizing law (MICRO'02) | model | MODEL/THEOREM | single-thread fetch-width needs grow ~√(mispredict distance); caps wide-supply gains at ~1.1–1.2× with TAGE-class prediction |
| N-F2-3 | µop-cache management family: CLASP+compaction (MICRO'20), FURBYS (HPCA'25, 14.34% miss cut, +0.47% IPC, +3.1% perf/W), Alternate-Path µop prefetch (ISCA'24, ~2% avg, ≤12%), UC-Check characterization (MICRO'21) | T2/T3 | SIMULATED + MEASURED motivation | the shipping decode-bypass structure's miss path is uncatalogued; naive µop-cache prefetch doesn't work (negative sub-entry) |
| N-F2-4 | Loop buffers under SMT-off: SKL150 erratum (LSD correctness is SMT-bound), A77 23-entry loop buffer, Apple 2.1% measured share; unshipped SMT-off upsizing | T2 (perf/W) | MEASURED (vendor+third-party) + SPECULATIVE translation | IPC ≤1.02×, perf/W +5–10% on loop-dominated phases; falsify by µop-cache-reach census (~1 h) |
| N-F2-5 | Predecode/instruction-boundary machinery: patents (US 5,689,672; US 5,970,235), P6-era; no modern revival found — staged scoped negative | negative | MEASURED (historical) + ACADEMIC | modern cores bypass the boundary problem (µop cache, fixed-length, split clusters); dead unless merged 8-wide x86 decode is ever built |
| N-F2-6 | Boomerang (HPCA'17): metadata-free predictor-directed joint I$+BTB prefetch; −50–75% front-end stalls, +27.5% server avg | T3 | SIMULATED (peer-reviewed) | ancestor + largest measured number in front1's BTB-cure family; dedup with BTB-X/PDIP, no summing |
| N-F2-7 | Large-BTB encoding/organization: PDede (MICRO'21, iso-MPKI at 42–49% less storage) + Branch Target Buffer Organizations (Perais & Sheikh MICRO'23, block-based multi-branch fetch blocks vs 512K-entry ideal) | T3 | SIMULATED (peer-reviewed) | how to afford 10K+ BTB entries and multi-taken-branch cycles; same-family dedup with BTB-X |
| N-F2-8 | AsmDB (ISCA'19): fleet front-end census (≤13.8% wasted potential, distant-branch miss class) + compiler code prefetching (90–96% I-miss reduction) | T3 | MEASURED (fleet + sim) | precursor/anchor of front1's N-FRONT-3 software-hint family; 90–96% is miss-reduction, not IPC |
| N-F2-9 | Instruction-side L2 policy family: EMISSARY cost-aware L2I replacement (ISCA'23, +3.24% geomean, max +23.7%) + L2I bypass "Second-Level Caches: Not for Instructions" (TACO 2024, −0.9–8.6%) | T3 | SIMULATED (peer-reviewed) | L2I policy/bypass lane empty before; dedup as sub-family with front1's TRRIP |
| N-F2-10 | FTB/FDP lineage note (Reinman/Calder/Jouppi ISCA'99 → Neoverse FTB) | context | ACADEMIC (historical) | catalogued-adjacent under F5; logged only to keep the BTB-cure family's lineage intact |

**Shared falsifier (with front1):** the EV-2 PMU topdown on (a) T2 kernels, (b) one large legacy binary — front-end-bound slots, L1I/L2I MPKI, iTLB MPKI, BTB-miss and µop-cache-miss events — prices/kills every entry above in one run. The ρ-cycle trap does not apply (no memory-latency claims); the hybrid pinning rule (F2-05.5) does.

---

## Top-3 strongest findings

1. **N-F2-1 + N-F2-2 (the wide-decode purity correction + its sizing law):** shipping "8-wide decode" (Zen 5) is an SMT-pair figure — a single thread sustains 4-wide [MEASURED, third-party silicon analysis], and the Michaud–Seznec–Jourdan sqrt law bounds what single-thread decode width can even buy (~1.1–1.2× with TAGE-class prediction) [MODEL]. This corrects a compendium row booked as single-core evidence, precedents the only unshipped mechanism in the lane (merged single-thread clusters, Skymont-style), and explains *why* Apple won with µop-cache-bypass instead of decoder width.
2. **N-F2-6 + N-F2-7 (the large-BTB cure family front1 didn't reach):** Boomerang's +27.5% (HPCA'17), PDede's 2× effective capacity per mm² (MICRO'21), and the Perais–Sheikh block-based organizations (MICRO'23) complete the BTB-organization-at-10K+-entries picture around front1's BTB-X — same family, complementary mechanisms, honestly capped at ~1.3–1.4× on large-footprint binaries and ~1.0× on our kernels.
3. **N-F2-3 + N-F2-8/9 (the measured miss-handling and policy lanes):** UC-Check/AsmDB give the campaign its first [MEASURED] decomposition of *where* front-end cycles die on real code (µop-cache misses, distant-branch misses, L2I misses), and the cure literature (CLASP/FURBYS/Alternate-Path, AsmDB's 90–96% miss cut, EMISSARY +3.24%, L2I bypass +8.6%) is entirely absent from five phases of catalogues — small honest bands (each ≤~1.1× IPC), but they close the last unscouted corners of the front end and share one cheap EV-2 falsifier with front1's lane.
