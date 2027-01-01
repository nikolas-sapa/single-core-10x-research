# Phase 6 — Division d3-mem, worker 3/6: Near-memory/in-cache compute for pointer chasing, cache-line metadata, serialized-latency literature, and the TLB×batch composition

**Division:** Memory systems (d3-mem) · **Worker:** d3-mem3 · **Date:** 2027-01-01
**Mission:** IMPICA follow-ups; processing-in-DRAM for pointer chasing (UPSCALE etc.); smart cache-line headers; the serialized-latency literature; software side (hugepage-aware pointer layouts, interleaved allocation for TLB reach); and verification + quantification of whether the campaign's 14.8× batch result composes with TLB optimizations (d3-mem2 claims walk latency is a different stage — verify and quantify).

## What I read (deconfliction inputs, in order)

1. `AGENTS.md` — rules, evidence classes, single-core purity, T1/T2/T3 discipline.
2. `FINDINGS_MAP.md` — full graded map, including the C5 14.78× portfolio and the pending E9' / D8-OS-7 / retro-audit items.
3. `phase4/NOVELTY_DB.md` (full) — the already-covered list plus D1–D8. Adjacent catalogued and NOT re-logged: IMPICA (ICCD'16), UPMEM/HBM-PIM, ISCAS in-cache compute, MIMDRAM (PUD, HPCA'24), huge pages (baseline), speculative VA→PA (Revelator), direct segments (ISCA'13), in-DRAM bulk copy, CXL-as-scratchpad (negative), BatchedDependentLoad (D4, whose components include Cimple PACT'18 "1.3–6× MLP"), saturation-cancellation law (D7), ρ-cycle trap (D7), layout-unlocks-SIMD (D7).
4. `phase5/NOVELTY_DB.md` (grepped + read relevant sections) — LPDDR5X-PIM / GDDR6-AiM / SRAM-CIM family (T1-only verdicts; Tesseract-class 8.4× noted as already-catalogued 3D-stacked PIM territory), F2-05.1/F2-05.2 allocator entries (NextGen-Malloc metadata isolation), f3a's walk-optimization discoveries (N1 Speedy, N2 large-reach MMU caches/translation caches, N3 LA57 confound).
5. `phase6/NOVELTY_DB.md` (full, both halves) — all 69 merged wave-1 entries, in particular d3-mem1 (Constable/load-reuse, D3M-1/2) and d3-mem2 (M1–M8: chase-prediction lineage, pointer-load patents, learned-delta prefetch, Ainsworth–Jones, TLB-as-co-bottleneck M6, DX100 memory-side address generation M7, the 40–70% M8 quantification), and d8-os1's D8-OS-1..7 (HawkEye, mTHP/contpte, MADV_COLLAPSE, CBMM, shootdowns, pkeys, walk-share audit D8-OS-7).
6. Sibling reports read in full: `phase6/d3-mem1.md`, `phase6/d3-mem2.md`. Also grepped: `phase5/f3a_memory.md` (walk-lane sections), `phase4/d7_interaction_graph.md` + `phase4/exp_d7_raw.txt` (measured batch anchors), `phase5/x3_pinned_rerun.md`, `literature_review/niche_techniques.md` (Continuous Runahead, branch runahead already there).
7. `experiments/benchmarks/chase_variants.c` and `phase4/exp_d7/exp2_batch_compress.c` (source of the 14.8×/110 ns/hop anchors) — re-used, not modified.

**Deconfliction verdicts:**
- d3-mem1 covered load-reuse/duplicate-load merging — disjoint from my lane; I add nothing to it.
- d3-mem2 staged the TLB-as-co-bottleneck entry (its M6) and memory-side address generation (DX100, M7). My assignment overlaps both; I **extend, not repeat**: M6 asserted (without measurement) that the walk stage composes with batch; my contribution below is the **measurement that settles it** (and shows d3-mem2's per-stage claim is right in direction but needs an amendment, while f3a N1's opposite max() prediction is contradicted by the data).
- f3a (phase 5) already staged walk-latency optimization (Speedy, translation caches, LA57) — not re-logged; cross-linked.
- IMPICA itself: catalogued (phase 4). I log only the **evidence-update + follow-up lineage**, which no DB has.
- **"UPSCALE" is DROPPED as an acronym**: 3 targeted searches (exact-phrase, venue-scoped, synonym-scoped) found no such paper; search-synthesis results conflated it with IMPICA. Negative evidence logged. The pointer-chasing-PIM follow-up lineage it plausibly named is covered by entries P3/P4 below from primary sources.
- **"smart cache-line headers" does not resolve to a single named paper** (1 exact-phrase search: no academic usage beyond ordinary tag/metadata terminology). The verified literature family it maps to is staged as P5 (metadata-augmented cache lines: Linkey, pointer groups, header-shaped layouts).

## Method

- 12 successful web searches; 1 rate-limited (HTTP 429) and retried after a 45 s backoff; no hammering. 3 searches returned no primary source and are logged as dropped threads (UPSCALE ×3; cache-line-header exact phrase ×1 — counted in the 12).
- Citation chains chased both directions: IMPICA (ICCD'16) → its ISCA'16 sibling (EMC) → DATE'18 follow-up → CXL-NDP 2024 and PimTree 2023 descendants; Linkey ← the 2025 Northwestern LDS-prefetching compilation ← Roth–Sohi/jump-pointer ancestors (already in d3-mem2's M2); Temeraire ← the hugepage-allocator literature; the serialized-latency benchmark lineage (multichase → MEMSB/Mess → MEMSYS'24).
- **One new measured experiment run this session** (details in §1/P4): a page-diversity sweep on this M3, re-using the campaign's Sattolo-corrected chase machinery, compiled from /tmp (no repo file touched), sink-verified, two full runs for stability.
- Every external number quoted with authors/venue/year and its baseline. ρ-trap exposure flagged on traversal numbers.

---

## 1. The composition question, settled by measurement (before the literature, because it changes what the literature lane is worth)

**The dispute to settle.** d3-mem2 (M6) staged: "walk latency is an UNCLAIMED second serial stage … the saturation law's one-latency-hider-per-bottleneck rule applies *per stage*" → TLB fixes compose with the 14.8× batch lever. f3a N1 (phase 5) staged the opposite: "on a single core both compete for the same memory-level parallelism → the saturation law predicts max()-not-product." Both claims were unmeasured. They cannot both be right.

**Experiment (new, this session).** [MEASURED, Apple M3, this rig, 2 independent runs, sink-verified 6663848534802103, unpinned (taskpolicy pinning attempt failed; known ±8% spread), Sattolo single-cycle permutation, u32 next, batch-16 issue-then-use identical to the exp2 harness]. Manipulated variable: **number of distinct 16K pages in the pool** (pages × 4096 nodes × 4 B = pool bytes; hw.pagesize = 16384). 2²¹ hops, 5 reps, min and median reported. min-of-5 ns/hop:

| pages | pool | serial ns/hop | batch16 ns/hop | serial/batch16 |
|---|---|---|---|---|
| 2048 | 32 MB | 64.3 / 67.1 | 6.0 / 4.6 | ~11–14× |
| 4096 | 64 MB | 77.4 / 81.4 | 4.9 / 5.1 | ~15–16× |
| 16384 | 256 MB | 97.9 / 100.5 | 6.1 / 6.5 | ~16× |
| 131072 | 2 GB | 106.9 / 105.8 | 6.6 / 6.7 | **~15.9× (replicates the campaign's 14.8×)** |

(16 MB/1024-page point discarded — L2-resident artifact, run-to-run 10.7 vs 51.3 ns/hop.)

**Findings:**

1. **The serial anchor replicates.** 105.8–106.9 ns/hop at 2 GB vs the campaign's measured 107–127 ms serial (≈110–120 ns/hop) [MEASURED, REPLICATED].
2. **Serial-regime TLB/page term is real and large.** Serial hop latency rises monotonically with page diversity: 64→107 ns from 2048 to 131072 pages. The 2 GB vs 64 MB delta (+26–30 ns/hop) has both points outside L2 (M3 P-L2 = 16 MB) — a conservative serial-regime walk/page-diversity term of **~25–30 ns of ~107 ns/hop ≈ 25–30%** [MEASURED, with the caveat that DRAM row/bank-locality differences between pool sizes are an unseparated confound; the 32 MB STLB-hit point's +42 ns delta is an upper bound (partially L2-resident)].
3. **The batched regime does NOT fully absorb the TLB stage — the composition is near-multiplicative.** Batch-16 per-hop cost is flat within the STLB-covered regime (64 MB: 4.9–5.1 ns) and steps to 6.6–6.7 ns/hop once page diversity exceeds L2-TLB coverage (256 MB and 2 GB indistinguishable). That step — **~1.5 ns/hop ≈ 25–30% of the batched per-hop time** — is the walk/TLB term that survives batching. A perfect TLB fix would compose with the 14.8× batch lever at **~1.25–1.30×** (14.8× → ~18.5–19×) on DRAM-resident chases [MEASURED, same row-locality confound].
4. **Verdict on the dispute:** d3-mem2's per-stage claim is **verified in direction** (composition, not max()), f3a N1's max() prediction is **contradicted by measurement** — but the mechanism is narrower than d3-mem2 stated: batching *hides* walk latency, and what survives is walk *throughput* (extra accesses/hop in the MLP pipeline + PTE cache traffic), i.e., a second *term* of per-hop cost, not a second fully-serial stage. The correct law: **TLB fixes remove an additive per-hop term; batch multiplies MLP; the two compose multiplicatively, and the TLB term's batched-regime share (~25–30% here) is smaller than its serial-regime share only if walks are cheap and cache-resident** — on 4K-page x86 (LA57, colder PTEs) the batched-regime share should be *larger*, making the composition more valuable there, not less.
5. **Portfolio consequences.** (a) D8-OS-7's pending walk-share check is now partially executed on M3 without kperf: walk/page-diversity share ≈ 25–30% of both serial and batch-16 hop time at ≥256 MB — the 110 ns/hop anchor stands, with a newly quantified ~1.25–1.3× headroom term on top of batch. (b) C5's 14.78× composed portfolio is unaffected in its in-cache regime (page diversity of an in-cache working set ≈ 0) — the composition bonus applies to DRAM-resident ladders (the CI's low-end caveat region), where it is *good news*: the honest upper end of C5's batch term rises. (c) The mTHP/MADV_COLLAPSE levers (D8-OS-2/3) acquire a measured batched-regime payoff they did not previously have: they are worth ~1.25× on top of batch, not merely ~1.1× on serial code.

**Cheapest falsifier for the residual uncertainty** (inherits and completes D8-OS-7's): one kperf session with DTLB-miss/walk-active counters on the same sweep, separating the walk term from the row-locality confound; and one run of the same sweep on Linux x86-64 at {4K, 2M} page sizes. ~½ day.

---

## 2. Literature findings (staged entries)

### P1 — EMC: migrate the dependent chain's uops into the memory controller (Hashemi et al., ISCA 2016)

- **Mechanism.** The core identifies dependent memory instructions (address of one miss depends on the result of another) and migrates the consumer µops to a µop buffer in the memory controller, which executes them the moment their source data arrives — cutting the core↔MC round trip out of every dependent hop. Requests issued at the MC experience ~20% lower latency than core-issued ones. This is the memory-side *execution* counterpart of d3-mem2's memory-side *address generation* (DX100, M7) — neither exists in any DB.
- **Evidence.** Hashemi, Khubaib, Ebrahimi, Mutlu, Patt, "Accelerating Dependent Cache Misses with an Enhanced Memory Controller," ISCA 2016: **+15% over no-prefetching, +13% over GHB, +10–11% over stream/Markov baselines** on memory-intensive quad-core workload mixes; the author's dissertation (Hashemi, *On-Chip Mechanisms to Reduce Effective Memory Access Latency*, UT Austin 2016, arXiv:1609.00306) collects the whole line including the catalogued Continuous Runahead Engine (MICRO 2016, 43.3% weighted — already in `literature_review/niche_techniques.md`; extension, not re-log). [ACADEMIC, simulator]
- **Novelty vs DBs:** absent from phase 1–6 catalogues (grep: EMC/enhanced memory controller zero hits).
- **Single-core applicability:** compliant — the MC executes the single thread's own µops (same core-attached-engine class the DB grants AMU/EMC-class units); the reported mixes are quad-core but the mechanism is per-thread. Flag: shared-MC resource in multicores; a core-private queue is the compliant variant.
- **Potential gain (honest band):** 1.10–1.15× on dependent-miss-heavy segments [ACADEMIC, era-baseline simulator]; competes inside d3-mem2's M8 40–70% union ceiling → portfolio max() with software batch on structure-known chains; residual value on structure-hidden chains.
- **Implementation cost:** MC-side µop buffers + dependence tracking; moderate; no ISA change.
- **Cheapest falsifier (½ day, no hardware):** software emulation — hoist the chase's use-instructions into a "controller thread" is not possible single-core; instead bound the mechanism: the EMC's win is bounded by the round-trip fraction it deletes. Measure the campaign's chase with and without the load-use gap on the critical path (dependent load → address arithmetic → next load) vs a fused addressing mode; if the address-arithmetic round trip is <5% of 110 ns/hop, EMC-class migration is bounded ~1.05× here and drops to T3.

### P2 — Node Tracker: single-thread 4.1×–18.8× on in-memory KV lookups — the strongest single-core pointer-chase hardware number on record (Cavus et al., TACO 2021)

- **Mechanism.** A core-attached hardware engine that **pre-executes each in-flight KV lookup's traversal** — it maintains the full state of every in-flight tree/hash traversal in an "in-flight node table," prefetching each next node *and streaming predicted branch outcomes* so the core neither waits for the loads nor mispredicts the traversal branches. Four modes, measured separately: prefetcher-only (+4.1×), prefetcher + branch-outcome streaming (+11.9×), pre-execution (+14.9×), pre-execution + BOS (**+18.8×**) — **single-thread** speedups over a conventional core on in-memory-database lookups (memory-bound, ~100 ns-class per hop); 24-core throughput 203× vs 1-core baseline (out of scope).
- **Evidence.** Cavus, Shatnawi et al., "Fast Key-Value Lookups with Node Tracker," ACM TACO 2021 (doi 10.1145/3452099). [ACADEMIC, author-reported simulation; single-source — red-team flag]
- **Novelty vs DBs:** absent everywhere (grep: "Node Tracker"/"Cavus" zero hits). This is the missing *measured* upper anchor for the E9' serial-chain endgame: d3-mem2's M2 calibrated pure chase *prediction* at 1.1–1.3×; Node Tracker shows full chase *pre-execution with per-lookup state* reaches 4–19× on real lookups — the gap between those two numbers is exactly the value of maintaining per-lookup traversal state instead of predicting deltas.
- **Why it composes differently from batch:** the engine removes the *core-side* per-hop work and latency, i.e., it is the hardware embodiment of the software batch-16 lever (issue-then-use with 16 in-flight states) — per the saturation law it is **max()-redundant with batch on structure-known chains**; its unique value is structure-*hidden* chains (index tree shape unknown to software) and T3 binaries. Honest expectation after composing with the campaign's software levers: the 18.8× de-rates toward the batch16 band (~1.3–2× marginal on real kernels [SPECULATIVE]); quote both numbers with their baselines, never the 18.8× into campaign portfolio math.
- **Single-core applicability:** compliant — one engine serving one thread's lookups; no second instruction stream; governance note: classify it by the same D12a-08 co-processor consistency rule as AMU/AMX.
- **Implementation cost:** moderate-to-high (state table sized by in-flight lookups; branch streaming path into the front end).
- **Cheapest falsifier (2 days, simulation):** ChampSim/gem5: pre-execute the E2f hash-join probe's tree traversal with an in-flight-state engine vs the manual batch-16 transform (4.11× anchor); kill if the hardware engine captures <80% of software batch on structure-known chains (redundant) or >1.5× over batch on a structure-hidden variant (real E9' value).

### P3 — IMPICA evidence-update + follow-up lineage: near-memory pointer chasing de-rated for one core, with the single-core per-hop number extracted

- **Evidence-update to the catalogued IMPICA entry (phase 4, one line):** the ICCD'16 paper's own numbers decompose as **linked lists +92% (1.92×), hash tables +29% (1.29×), B-trees +18% (1.18×)** end-to-end, and its mechanism reduces **per-hop cache-miss latency to 60–70% of baseline** — i.e., the *serial single-core* value of near-memory chase execution is **~1.4–1.7× per hop** [ACADEMIC, simulator], while the campaign's software batch-16 already measured **14.8×** on the same latency budget. The near-memory lane's single-core honest band is therefore far below its throughput framing: per the saturation law it is max()-redundant with software batch on structure-known chains, and its unique residual is per-hop-latency reduction on structure-hidden serial chases (~1.4–1.7× [ACADEMIC]) — consistent with d3-mem2's M7/F12a-01 precedent for DX100/GDDR6-AiM.
- **Follow-up lineage (none in any DB):**
  - **DATE 2018**, "Processing in 3D memories to speed up operations on complex data structures" (same author group; the engineering follow-up to IMPICA). [ACADEMIC]
  - **PimTree** (PVLDB 2023, arXiv:2211.10516): skew-resistant index co-designed for PIM nodes — offloads tree traversal to on-bank processors; multicore/PIM-node framing. **Boundary entry** (shared PIM resource).
  - **M2NDP**, "Low-overhead General-purpose Near-Data Processing in CXL Memory Expanders" (arXiv:2404.19381, 2024): up to **128× (14.5× avg)** — throughput-class vs *passive CXL* baselines; **inherits the DB's CXL negative entry** (phase4 D2: CXL round trip 1.5–4× DRAM latency, unhideable single-thread) — for a single core's serial chase the CXL path *adds* latency; the 128× must never enter single-core math.
  - **TESSERACT (ISCA'15) / GraphQ (MICRO'18) / GraphP (HPCA'19-class)**: multicore graph-processing PIM — out of single-core scope by construction; logged to close the assignment's lineage question (Tesseract's 8.4× class already noted in phase 5).
- **Single-core applicability:** as above — compliant only as a core-attached/per-thread engine; all headline numbers are throughput-class.
- **Potential gain (honest band, single core):** 1.0–1.7× per-hop on structure-hidden chases [ACADEMIC]; ~1.0× marginal after software batch on structure-known chains.
- **Cheapest falsifier:** the P2 ChampSim run doubles for this — a near-memory engine's per-hop latency (60–70% of 110 ns) is emulable as a latency-reduction arm; kill if per-hop reduction captures less of the real-kernel gap than software batch does (expected).

### P4 — MEASURED TLB×batch composition law (this session) — amendment to D7/D8-OS-7/d3-mem2-M6

Staged as the §1 measurement above; entered in the DB as a **composition-law amendment**: *additive per-hop terms (walk, data) are hidden by MLP levers at different rates; latency-reducing levers on one term compose multiplicatively with parallelism levers on the other; measured composition of TLB-fix × batch-16 ≈ 1.25–1.30× on DRAM-resident chases (M3, 16K pages, STLB-boundary step located between 4096 and 16384 pages).* Completes the measurement half of D8-OS-7 without kperf; the kperf counter half (walk-share split from row-locality) remains the decisive falsifier.

### P5 — Metadata-augmented cache lines / smart headers for linked structures (Linkey-class)

- **Mechanism.** Embed per-line (or per-node) layout metadata — offsets of "linking pointers," node start offsets — supplied by compiler annotations or a custom instruction (`lds.add_offset`), so the prefetcher extracts and follows child/next pointers *without value speculation* and without polluting the cache with wrong-path lines. The hardware keeps small Address/Child-Address tables mapping metadata to prefetch targets; multi-level prefetch (bounded BFS of the structure) amortizes DRAM latency across hops. Software-only shadow: fixing the next-pointer at a constant offset within every cache-line-sized node ("one node per line, header at offset 0") makes any line fetch prefetch-legal — a layout-law corollary the campaign's layout-unlocks-SIMD entry does not carry (it prices contiguity, not in-line pointer headers).
- **Evidence.** Linkey, in "Improved Prefetching Techniques for Linked Data Structures," Northwestern, arXiv:2505.21669 (2025): geomean +1.40% IPC (max +12.1% on lookup benchmarks), miss-rate −13% geomean, prefetch-accuracy +65.4% geomean, prefetch-hit increase up to 19.8× on lookups. Sibling: "Techniques for Bandwidth-Efficient Prefetching of Linked Data Structures" (HPCA 2009, pointer groups — metadata-guided, bandwidth-frugal). The Pointer-Chase Prefetcher (arXiv:1801.08088, already flagged arXiv-only by d3-mem2 M4) is the speculative (no-metadata) sibling of this class. [ACADEMIC, author-reported simulation]
- **Novelty vs DBs:** the *metadata-in-the-line* variant of LDS prefetching is absent (d3-mem2 staged the *prediction* side, M2–M4; phase 4 catalogued CHERI-picking, which is capability-metadata-as-oracle — Linkey is its non-speculative compiler-metadata cousin; cross-link, not duplicate).
- **Single-core applicability:** fully — core-side prefetcher + compiler metadata; one thread.
- **Potential gain (honest band):** 1.01–1.12× on LDS-heavy segments [ACADEMIC]; ~1.0× portfolio-wide; the software header-layout shadow is bounded by the layout law (composes with PreFix/D5C-1, sub-additive with batch per the laws).
- **Implementation cost:** ISA/custom-instruction + compiler annotation; moderate.
- **Cheapest falsifier (1 day):** software arm only — re-layout the E2f probe's node pool so every 128 B line begins with the next-pointer at offset 0 and measure vs the current layout under EV-1; kill if <2% (then the hardware-metadata version has no software-extractable value on our kernels).

### P6 — Temeraire: the allocator as TLB-reach controller (Hunter et al., OSDI 2021)

- **Mechanism.** A hugepage-aware TCMalloc: (a) **stacked allocation** — objects with correlated lifetimes/accesses are placed adjacently so they share 2 MB pages; (b) hugepage-coverage-driven sizing; (c) released-page tracking to keep fragmentation from destroying coverage. The allocator, not the OS, decides *which* regions earn TLB reach — the fleet-scale version of the campaign's layout laws applied to translation, and the missing bridge between the catalogued PreFix (cache-locality layout, phase4 D4/D5C-1) and the catalogued promotion-policy levers (D8-OS-1/3): PreFix co-locates for *cache* lines; Temeraire co-locates for *TLB entries*; both are the same "layout unlocks downstream mechanisms" pattern at different granularities.
- **Evidence.** Google fleet: **6% reduction in TLB-miss stalls, 26% reduction in fragmentation-wasted memory** after deployment [MEASURED, vendor, fleet-scale]. Companion policy paper: "Architectural Support for Optimizing Huge Page Selection Within the OS" (ASPLOS 2023, doi 10.1145/3613424.3614296): greedy Linux THP selection is measurably non-optimal under fragmentation — selection policy, not just promotion, is a lever. [ACADEMIC]
- **Novelty vs DBs:** absent (grep Temeraire/hugepage-aware allocator: zero hits). Extends the D8-OS-1/2/3 axis from "OS promotes pages" to "allocator plans for TLB reach," and extends D5C-1's heap-layout pass with a translation-dimension objective.
- **Single-core applicability:** fully (per-address-space allocation policy; no parallelism implied).
- **Potential gain (honest band):** +2–8% general, higher on GB-scale pointer-heavy segments; **composes with batch at the measured ~1.25–1.3× rate on DRAM-resident chases (P4) because it attacks the walk term** [MODEL anchored on P4's MEASURED composition].
- **Implementation cost:** allocator surgery (real; Temeraire took Google a fleet effort) — but the campaign-relevant slice (madvise + collapse + arena grouping, D8-OS-3's LD_PRELOAD shim) is 1 day.
- **Cheapest falsifier:** D8-OS-3's existing 1-day MADV_COLLAPSE shim run, now *scored against the P4 prediction*: on a 2 GB Sattolo chase with THP=always vs never (Linux box), the collapse arm should recover ≈ the 25–30% batched-regime TLB term. Kill if <5%.

### P7 — Mosaic Pages: compressed TLB entries via virtual contiguity (Gosakan et al., ASPLOS 2023; IEEE Micro Top-Picks 2024)

- **Mechanism.** Increase TLB reach **without physical contiguity**: an allocator maintains *virtual* contiguity (the property that matters for TLB compression), and the TLB stores a Compressed Physical Frame Number — the physical frame is picked from a small set by Iceberg-hashing on the VPN, so one TLB entry covers many 4 K pages. TLB miss reductions **6–81%** on pointer-rich workloads (Graph500, B-tree) with rare conflicts until memory is ~98% full; hashing runs at 4 GHz in 28 nm CMOS (no clock penalty). This is the "interleaved allocation for TLB reach" mechanism in its strongest form: *hash-interleave the physical placement, keep virtual contiguity, compress the TLB*.
- **Evidence.** ASPLOS 2023 (doi 10.1145/3582016.3582021); IEEE Micro 2024 Top Picks. [ACADEMIC, simulation + 28 nm timing check]
- **Novelty vs DBs:** distinct from everything catalogued — direct segments (phase4 D2) eliminate translation by base+bounds; f3a-N2's translation caches skip walk *levels*; D8-OS-2's contpte fuses 16 PTEs; Mosaic compresses *entry encoding* and lets the *allocator* supply the structure. Composes with (does not duplicate) all three.
- **Single-core applicability:** fully — MMU/TLB-encoding change, per-address-space.
- **Potential gain (honest band):** up to the 6–81% miss-reduction class on pointer-rich segments; end-to-end bounded by the walk term measured in P4 — i.e., **~1.25–1.4× on DRAM-resident pointer chases** [MODEL]; ~1.0× in-cache.
- **Implementation cost:** high (MMU + allocator co-design; no shipping path).
- **Cheapest falsifier (½ day, software model):** the P4 sweep already bounds it — Mosaic-class reach extension moves a 2 GB chase's page diversity back to the 4096-page point; predicted batched per-hop 6.6 → ~5.0 ns/hop. A Linux/x86 or kperf run of the P4 sweep is the falsifier (shared with P4/P6).

### P8 — The serialized-latency measurement lineage: multichase → Mess/MEMSB → MEMSYS'24 (methodology entry for the pending retro-audit)

- **Mechanism/content.** The literature the campaign's pending "retro-audit of cited published latencies" (IMPICA, 7-cpu, AMU baselines) must audit *with*: (a) **Google multichase** — the industry-standard serialized-latency harness (random-permutation dependent loads, k chains); (b) **"A Mess of Memory System Benchmarking, Simulation and Application Profiling"** (arXiv:2405.10170, MEMSYS/2024 — the survey that systematizes loaded-vs-unloaded, read-vs-write-mix, and dependent-chain methodology, with the Mess benchmark); (c) **"Measuring Data Access Latency in Large CPU Caches"** (MEMSYS 2024, doi 10.1145/3695794.3695806) — position-dependent latency inside large caches, directly relevant to the campaign's in-cache anchors (2–6 ns/hop) and to the 16–22 ns/hop "anomalous LLC" note in phase4 D7's threats-to-validity.
- **Why it earns an entry:** the ρ-cycle trap (D7) is one of (at least) three methodological hazards in this literature — (1) functional-graph-vs-permutation (the trap the campaign found), (2) unloaded-vs-loaded conflation (Mess's core point), (3) position-dependent in-cache latency (MEMSYS'24). The retro-audit checklist should carry all three. Multichase itself uses *permutation* chains (trap-resistant in the revisit sense) but *loaded* numbers are routinely quoted against unloaded baselines — the exact conflation class d8-os1 flagged for the 110 ns/hop anchor.
- **Evidence.** [MEASURED, third-party benchmarks/methodology]. Single-core: fully.
- **Band:** 0× (methodology). **Cheapest falsifier:** none (checklist item); its test is the retro-audit itself.

---

## 3. Dropped / unverifiable threads (documented)

- **"UPSCALE"** — no such pointer-chasing/PIM paper found in 3 targeted searches; search-syntheses conflated it with IMPICA. Negative evidence logged; the lineage the acronym plausibly pointed at is covered by P3 from primary sources. **Do not cite "UPSCALE" in any campaign document.**
- **"Smart cache-line headers" as a named design** — no single paper (exact-phrase search returned only textbook tag/metadata usage). Covered by the verified Linkey/pointer-groups family (P5).
- Concurrent-data-structures-with-NMP dissertations (Brown, Choe) and HATS — concurrent-first framing; single-core probe content already captured; not staged (consistent with d7-data1's deconfliction rule for concurrent-first work).
- Intel patent US20170139836A1 ("Near-memory accelerator for offloading pointer chasing") — found during the UPSCALE search; same class as d3-mem2's M3 pointer-load patents (issued claims, no measured ×); folded as a one-line addition to that entry rather than staged separately.

---

## 4. Staged NOVELTY_DB entries (for the merge editor — not merged by this worker)

```
### d3-mem3 (near-memory/in-cache compute for pointer chasing; TLB×batch composition)
- MEASURED composition law (this session, M3, 2 runs, Sattolo-corrected, sink-verified):
  page-diversity sweep 2048→131072 16K pages (32MB→2GB): serial ns/hop 64→107
  [REPLICATES the 110ns/hop anchor]; batch16 ns/hop flat 4.9-5.1 within L2-TLB coverage,
  steps to 6.6-6.7 beyond it (~25-30% of batched per-hop time). TLB-fix × batch16
  composes at ~1.25-1.30x (14.8x → ~18.5-19x at 2GB) — NEITHER max()-redundant (f3a N1
  contradicted) NOR a separate fully-serial stage (d3-mem2 M6 amended): batch hides walk
  LATENCY; what survives is walk THROUGHPUT (extra accesses/hop + PTE cache traffic).
  Batched-regime TLB term expected LARGER on 4K-page LA57 x86 than on M3. Completes the
  measurement half of D8-OS-7; C5 in-cache portfolio unaffected (~1.0x), DRAM-resident
  ladders gain. Falsifier: kperf DTLB/walk counters on the same sweep + Linux {4K,2M} run.
- EMC (Hashemi et al., ISCA'16; dissertation arXiv:1609.00306): migrate dependent-miss
  µops INTO the memory controller; +13-15% over stream/GHB baselines on memory-intensive
  mixes, ~20% lower per-request latency [ACADEMIC, sim]. Memory-side EXECUTION sibling of
  d3-mem2's memory-side ADDRESS GENERATION (DX100). Single-core-compliant (per-thread
  µops; core-private variant). Band 1.10-1.15x dependent-miss segments; max() with batch.
  Falsifier: bound it — measure load-use/address-arith round-trip share of 110ns/hop; <5%
  ⇒ ≤1.05x here, T3.
- Node Tracker (Cavus et al., TACO 2021, doi 10.1145/3452099): core-attached pre-execution
  engine holding FULL STATE of each in-flight KV-lookup traversal + branch-outcome
  streaming; SINGLE-THREAD 4.1x (prefetcher) / 11.9x (+BOS) / 14.9x (pre-exec) / 18.8x
  (pre-exec+BOS) on in-memory-DB lookups [ACADEMIC, author-reported sim, single-source
  red-team flag]. Strongest single-core pointer-chase hardware number on record; the
  missing E9' upper anchor (vs chase-PREDICTION's 1.1-1.3x, d3-mem2 M2): per-lookup
  traversal state >> delta prediction. max()-redundant with software batch on
  structure-known chains; residual value on structure-hidden chains + T3. Classify under
  the D12a-08 co-processor rule. Falsifier: ChampSim pre-execution engine vs manual
  batch16 (4.11x anchor); kill if <80% of batch on structure-known chains.
- IMPICA evidence-update + follow-ups (extends phase4 IMPICA entry): single-core value =
  per-hop miss latency 60-70% of baseline ⇒ ~1.4-1.7x serial per-hop [ACADEMIC sim];
  end-to-end 1.92x/1.29x/1.18x (lists/HT/B-tree). vs software batch16 14.8x measured ⇒
  near-memory lane de-rated for single core; max() with batch (F12a-01 precedent).
  Lineage: DATE'18 engineering follow-up; PimTree PVLDB'23 (boundary, shared PIM nodes);
  M2NDP CXL-NDP up to 128x/14.5x avg [throughput-class vs passive CXL — inherits the
  CXL negative entry; never into single-core math]; TESSERACT/GraphQ/GraphP multicore
  (out of scope). + patent US20170139836A1 folded into d3-mem2's M3 pointer-load patent
  entry (one line).
- Metadata-augmented cache lines / Linkey-class (arXiv:2505.21669, 2025; HPCA'09
  bandwidth-efficient LDS prefetching "pointer groups"): compiler-supplied per-line
  layout metadata (linking-pointer offsets, custom instr) ⇒ non-speculative multi-level
  LDS prefetch; +1.40% geomean IPC, max +12.1% on lookups, prefetch-accuracy +65.4%
  [ACADEMIC, sim]. Software shadow: next-pointer at fixed offset in every line-sized
  node (layout-law corollary, composes with PreFix/D5C-1). Band 1.01-1.12x LDS segments.
  Falsifier: software header-layout arm on E2f probe, 1 day, kill <2%.
- Temeraire (Hunter et al., OSDI 2021): hugepage-aware TCMalloc — stacked allocation
  (correlated objects share 2MB pages), coverage-driven sizing; fleet: TLB-miss stalls
  -6%, fragmentation waste -26% [MEASURED, vendor]. The ALLOCATOR as TLB-reach controller:
  bridge between PreFix (cache-line layout) and D8-OS-1/3 (promotion policy); composes
  with batch at the measured 1.25-1.3x rate (attacks the walk term, P4). Band +2-8%
  general, more on GB-scale pointer-heavy. Falsifier = D8-OS-3's collapse shim scored
  against P4's predicted 25-30% batched-regime recovery; kill <5%. (+ASPLOS'23
  huge-page-SELECTION policy paper: greedy THP selection measurably non-optimal.)
- Mosaic Pages (Gosakan et al., ASPLOS 2023; IEEE Micro Top-Picks'24): one TLB entry per
  many 4K pages via VIRTUAL contiguity + hash-compressed physical frame number
  (Iceberg-hashed interleaving); TLB misses -6..-81% on Graph500/BTree; 4GHz hash in
  28nm [ACADEMIC, sim]. Distinct from direct segments / translation caches / contpte —
  composes with all. Band ~1.25-1.4x DRAM-resident pointer chases [MODEL anchored on P4].
  Falsifier: shared with P4's sweep (reach extension moves 2GB chase to the 4096-page
  point: predicted batched per-hop 6.6 → ~5.0 ns/hop).
- Serialized-latency measurement lineage (methodology): multichase → "A Mess of Memory
  System Benchmarking" (arXiv:2405.10170, MEMSYS/2024; loaded-vs-unloaded conflation) →
  "Measuring Data Access Latency in Large CPU Caches" (MEMSYS'24, position-dependent
  in-cache latency). Retro-audit checklist now carries THREE hazards: ρ-cycle trap
  (D7), unloaded-vs-loaded (Mess), position-dependent in-cache latency (MEMSYS'24).
  0x; falsifier = the retro-audit itself.
- DROPPED: "UPSCALE" — no such paper in 3 searches; search-syntheses conflate it with
  IMPICA; do not cite. "Smart cache-line headers" as a named design — no single paper;
  covered by Linkey-class (P5). Concurrent-DS-with-NMP dissertations/HATS — concurrent-
  first, out of scope.
```

---

## 5. TOP-3 strongest findings

1. **The TLB×batch composition is measured, not argued: ~1.25–1.30× on top of the 14.8× batch lever (P4/§1).** The dispute between d3-mem2 (composes — walk is a different stage) and f3a-N1 (max()-redundant) is settled by a page-diversity sweep on our own silicon: batch-16 per-hop cost is flat inside L2-TLB coverage (4.9–5.1 ns/hop) and steps +25–30% beyond it (6.6–6.7 at 2 GB), while serial hop latency climbs 64→107 ns. Batch hides walk *latency* but not walk *throughput*. This upgrades every D8-OS translation lever (mTHP, MADV_COLLAPSE, Temeraire, Mosaic) from "serial-regime only" to "worth ~1.25× even after batching," raises the honest upper end of the C5 batch term, and hands the campaign's most-cited constant (110 ns/hop) its first decomposition.
2. **Node Tracker (TACO 2021): single-thread 4.1×→18.8× on real in-memory-database lookups via core-attached pre-execution with per-lookup traversal state (P2).** Absent from every DB; it is the measured upper anchor the E9' serial-chain-endgame spec lacks, and it calibrates the difference between chase *prediction* (1.1–1.3×, d3-mem2's lineage) and chase *pre-execution with full per-lookup state* (4–19×) — with the honest caveat that it is max()-redundant with software batch on structure-known chains, so its unique value concentrates exactly where E9' needs it: structure-hidden chains and legacy binaries.
3. **The allocator, not the OS, is the right owner of TLB reach — Temeraire (OSDI'21) and Mosaic Pages (ASPLOS'23), both uncatalogued (P6/P7).** Temeraire proves at fleet scale that allocation policy controls TLB stalls (−6% fleet-wide) and composes with the campaign's PreFix line along a second (translation) axis; Mosaic shows the endgame — one TLB entry per many 4 K pages via virtual contiguity + hash-interleaved physical placement, 6–81% miss reduction on pointer-rich workloads — bounded on our kernels by P4's measured walk term. Both are single-core-compliant and falsifiable with the D8-OS-3 shim harness inside a day.

*Report ends. Exactly one file written (`phase6/d3-mem3.md`); no git commands; no other repo file touched. Experiment compiled from /tmp only.*
