# Phase 6 — Division d3-mem, worker 5/6: IRREGULAR REDUCTIONS beyond pointer chasing — histograms/scatter-adds single-core, conflict-free software privatization, the RMW-chain problem, and the DRAM refresh/tFAW/tRRD blind spot of waves 1–4

**Division:** Memory systems (d3-mem) · **Worker:** d3-mem5 (wave 5) · **Date:** 2027-01-01
**Mission:** the memory side of irregular workloads beyond pointer chasing — irregular reductions (histograms/scatter-adds) single-core, conflict-free privatization in software, the read-modify-write chain problem; plus what waves 1–4 missed about DRAM refresh and bank-conflict effects on single-thread latency (measured tFAW/tRRD impacts on one core).

## What I read (deconfliction inputs, in order)

1. `AGENTS.md` — evidence classes, single-core purity, T1/T2/T3 discipline, one-file/no-git rules.
2. `FINDINGS_MAP.md` (full) — graded state, C5 portfolio, C2/C3 measured results, pending E9'/EV-2/retro-audit queue.
3. `phase5/NOVELTY_DB.md` — headers + keyword sweep (`histogram`, `scatter`, `privatiz`, `refresh`, `tFAW`, `tRRD`, `bank conflict`, `read-modify-write`, `RMW`, `atomic`): **zero hits** for every one of my mission terms except `atomic` (2 hits: MOVDIRI/MOVDIR64B posted stores, F5a; and a speedup-table line).
4. `phase6/NOVELTY_DB.md` — headers + keyword sweep, same result: **zero hits** for histogram/scatter-add/privatization/RMW/tFAW/tRRD; the only refresh hits are *cryo* context (S2-05/CryoGuard, line 1501: "near-free refresh at 77 K"), and the only bank-conflict hits are **core-side L1 bank-conflict replay scheduling** (D2E2-6, Cost-Effective Speculative Scheduling ISCA'15 — a different mechanism from DRAM row-buffer conflicts). The DRAM-timing entry that exists (D4S3-01/02 area, line 2197) covers **tRCD/tAA latency reduction** (AL-DRAM, DIVA, TL-DRAM) — refresh *interference* and activation-rate limits (tFAW/tRRD) are absent from it.
5. `phase6/d3-mem1.md` … `d3-mem4.md` (all four siblings, full) — load reuse (mem1), chase prediction/TLB/prefetch-distance (mem2/mem4), near-memory compute + measured TLB×batch composition (mem3). **None touched reductions, scatter-adds, privatization, RMW chains, or refresh.** My lane is disjoint; I consume mem3's P4 composition law and mem4's β(I) envelope as inputs (cross-linked below).
6. Adjacent catalogued work I checked and do NOT re-log: MOVDIRI/MOVDIR64B posted stores (phase5 F5a); IMPICA/DX100/memory-side indirection (D3M2-6, D3M3-3); memory-controller scheduling for one thread incl. FR-FCFS/PADC/writeback drain (D4S3-07); AL-DRAM/DIVA/TL-DRAM timing reduction (D4S3-01/02); CXL negative (D2); C3-1's amendment of d3-mem3's page-diversity result ("with physical placement held constant most of the batched-regime step does not reproduce"); perfect-hash aggregation (C2-1, D7c-7 — probe *lookup*, not scatter-add update); compendium row I3 "Scatter/gather + masked ops, 1.5–4× where legal" (one vectorization line, no conflict-handling content, no reduction-privatization content).

**Deconfliction verdict: my lane is genuinely open.** Every mission term (histograms, scatter-adds, privatization, RMW chains, refresh, tFAW/tRRD) has **zero** DB entries. Waves 1–4 treated "irregular" as synonymous with "pointer chasing"; the *scatter side* of irregularity — where the cost is a **write** (RMW, conflict, serialization) rather than a read latency — was never catalogued.

## Method

- **20 successful web searches; 3 HTTP-429 rate-limit events, each retried after a 50–55 s backoff** (no hammering). Two searches returned no primary source and are logged as dropped threads below.
- **Primary-source extraction beyond snippets:** full PDFs downloaded and text-searched: Mukundan et al. ISCA'13 (Cornell copy — FGR/tRFC mechanics, AR/DCE/PCD numbers), Sectored DRAM arXiv:2207.13795 v-final (tFAW relaxation model, irregular-workload speedups), Besta et al. push/pull arXiv:2010.16012 (atomics taxonomy), Muła's AVX-512 conflict-detection note 0x80.pl (full measured table), Anton Ertl's memory-dependence microbenchmark page (store-to-load forwarding / memory renaming measurement apparatus). Citation chains chased both directions: Intel Opt-Manual §18.16.1 → Muła → Colfax/Algorithmica; RAIDR (ISCA'12) → Elastic Refresh (ISCA'10) → DSARP (HPCA'14) → EFGR (ISCA'14) → Flexible Auto-Refresh (ISCA'15) → Bhati IEEE TC'16 survey; PAR-BS (ISCA'08) → DX100 (ISCA'25, already catalogued D3M2-6 — extended, not re-logged); Vuduc dissertation (Berkeley 2003) → OSKI.
- One download host (`users.ece.cmu.edu`) was unreachable from this box; DSARP numbers were taken from the paper's cited figures via the PDL mirror listing and search synthesis, and are labeled accordingly.
- No experiment run this session (my planned falsifiers reuse existing campaign harnesses; see per-entry falsifiers). ρ-cycle-trap exposure flagged on every traversal-adjacent number; **a new analog trap for histograms is proposed in R8.**

---

# PART A — Irregular reductions: histograms, scatter-adds, conflict-free privatization

### R1 — The lane statement: scatter-adds are a *write-side* workload class the campaign never named

- **Mechanism.** An irregular reduction `H[k[i]] += v[i]` has three cost components pointer chasing does not have: (1) the **loop-carried dependence through memory** (same bin twice ⇒ serial RMW); (2) **write conflicts** that make naive SIMD illegal; (3) the **RMW cache-line round trip** (load line, modify, write back — twice the traffic of a streaming write on a miss). Waves 1–4 catalogued how to *read* irregular data fast (batch, prefetch, chase prediction, TLB, near-memory) but never how to *accumulate into* irregular data fast. The three components have three distinct software fixes, each with its own literature family (R2–R4) — and each is a **Law-3 work-deletion or Law-2 layout lever, not a latency hider**, i.e., they compose with the batch lever rather than competing for its bottleneck [MODEL, composition reasoning per the campaign's three laws].
- **Evidence class:** structural [MODEL] from the campaign's own measured laws; components measured separately below.
- **Single-core purity:** the whole lane is single-core; the *published* literature is mostly GPU/thread-centric and must be translated (flags below).
- **Band (honest):** per-workload-component, 1.5–5× on the scatter-add segment [MODEL from R2–R4 measured parts]; the campaign's own BFS data (X2) shows the extreme when the reformulation is total.

### R2 — In-register/lane privatization: the software's answer to write conflicts is *replicate the accumulator, not serialize the updates* [MEASURED, multiple sources]

- **Mechanism.** Replace one conflict-prone histogram with K independent accumulators that no update stream shares, then merge once at the end. Three granularities, all single-core:
  (a) **Scalar multiple accumulators** — break the loop-carried dependence so the reduction runs at load-port/ALU throughput instead of the accumulator chain's latency; textbook-measured ~2–3× on reduction loops (CS:APP's unrolling-with-multiple-accumulators result, Bryant & O'Hallaron) [MEASURED, textbook]. This is the *reduction-dual* of the campaign's batch lever: batch multiplies outstanding **loads**; multiple accumulators multiply outstanding **RMWs** — but they attack a *different* dependence (the accumulate chain), so the saturation law does NOT max() them [MODEL — worth one measurement].
  (b) **Lane privatization with in-register histograms** — one histogram per SIMD lane held in registers (AVX2 `vpshufb`-based byte histograms; Algorithmica/Colfax's standard pattern), merge horizontally at the end; the standard fast method on x86 for byte/word histograms [MEASURED, engineering-primary (Algorithmica, 0x80.pl, Colfax); no single peer-reviewed ×].
  (c) **Cache-granular privatization** — per-partition private tables sized to L1 (the radix-partitioned family, R4).
- **Why missed:** the privatization literature is *thread*-privatization (OpenMP reductions, GPU shared-memory privatization, Privateer PLDI'12 — see R5). The single-core reading — privatization as an **ILP/dependency-shape transform** with zero synchronization content — is exactly the translation the campaign's purity rule demands, and nobody staged it.
- **Band:** 2–3× on the accumulate-chain-bound segment [MEASURED-textbook]; ~1.0× once the segment is bandwidth-bound (then R4 owns it).
- **Cheapest falsifier (hours, existing harness):** add a k-accumulator arm (k ∈ {1,2,4,8}) to a campaign kernel with an in-loop accumulate (any of the E2f/E2d kernels' counting phases); kill if the gain vs the batch-16 arm is <10% of batch's — i.e., the dependence was never the bottleneck.

### R3 — SIMD scatter-add with hardware conflict detection: AVX-512CD is the *shipping* mechanism, and its measured record is honestly mixed [MEASURED, primary-fetched table]

- **Mechanism.** Intel's Opt-Manual §18.16.1 pattern: `VPGATHERDD` bin values → add → `VPCONFLICTD` detects intra-vector duplicate indices → conflict-resolution loop aggregates duplicates → `VPSCATTERDD`. Muła's alternative removes the resolution loop (accumulate duplicates during detection; extra storage), measured on a Xeon W-2104: **1.44× faster than Intel's reference algorithm at ≥100 K items (1226 vs 850 MB/s), but 0.26–0.76× at small sizes** (full table in primary) [MEASURED, primary: 0x80.pl note 2023-05-06, code published]. Secondary sources (Colfax SKL-AVX512 study; search syntheses) report the deeper comparison: **on Skylake-X a VPCONFLICT-based histogram measured 1.6× SLOWER than a plain AVX2 shuffle-lane histogram, and on Zen 5 the VPCONFLICT advantage is ~5% marginal** [MEASURED, secondary — I did not open the Colfax primary; flagged for verification, and it is the single most useful number in this entry].
- **Why missed:** the compendium's one-line I3 row ("scatter/gather, 1.5–4× where legal") silently assumes conflict-freedom; the actual shipping conflict machinery, its cost model, and its *measured losses* were never logged.
- **Single-core purity:** perfect — VPCONFLICT exists precisely to make scatter-adds legal **within one instruction stream**; no atomics, no threads. This is the one place where "GPU atomics" thinking has already been brought to scalar SIMD.
- **Boundary (ISA portability, matters for the campaign's ARM-only rig):** Arm SVE has **no** conflict-detection instruction (scatter collision order is implementation-defined); RISC-V V explicitly leaves scatter collisions unordered — the hardware conflict-detect mechanism is x86-only today [SPEC — ISA specs read].
- **Band:** 1.0–1.5× on high-conflict scatter-adds vs scalar; likely ≤1.0× vs a well-built lane-privatized histogram (R2b) — i.e., **the mechanism class may be a measured negative vs software privatization** [MODEL pending the Colfax primary read].
- **Cheapest falsifier (1 day, M3 doesn't have AVX-512 — needs any x86 box or emulation-level reasoning):** scalar vs shuffle-lane-privatized vs (if available) VPCONFLICT histogram on uniform vs Zipf(θ=0.99) indices; the R8 trap predicts VPCONFLICT's relative standing *improves* under high conflict rates and lane-privatization's *degrades* — either outcome is publishable in-campaign.

### R4 — Scatter→append conversion (radix partitioning): turn the random write into a sequential one and pay one linear merge [MEASURED, DB-engine primary, single-core-anchored]

- **Mechanism.** Two-pass inversion of the scatter: pass 1 appends `(key, partial)` records to per-partition buffers (sequential writes, hardware-prefetchable); pass 2 processes each cache-resident partition (dense accumulate, no conflicts, no RMW misses). The scatter-add's RMW round trips are replaced by streaming writes + one linear pass.
- **Evidence (the single-core-anchored primary):** Manegold, Boncz, Kersten, *Optimizing Main-Memory Join on Modern Hardware* (IEEE TKDE 2002) + the TODS'02 "new bottleneck: memory access" line — **radix-cluster partitioning with an explicit cost model over L1/L2/TLB misses, validated against hardware performance counters on single processors**; the direct ancestor of every production radix-partitioned aggregation/join (DuckDB's parallel grouped aggregation blog documents the same structure; ClickHouse/DuckDB partition before hash-accumulate). [MEASURED, author-reported on real single cores, 2002-era; ρ-trap not applicable — no pointer chasing.]
- **Why missed:** the campaign catalogued the *read* side of the DB tricks (C2 perfect-hash probe, D7c hash tables) and CSR conversion (representation switch), but never the **write-side partitioning** family — which is also the mechanism behind the campaign's own measured result that "batch is subsumed after probe deletion" (C2-1): partitioning is to scatter-adds what CSR is to pointer chasing, and it is **Law-3-adjacent work restructuring, so it composes with batch** rather than max()-competing [MODEL].
- **Band:** 2–5× on working-set-exceeding scatter-adds [MODEL from MEASURED parts: DB-engine measured partitioning gains + the campaign's own measured random-vs-sequential write asymmetry at 2 GB]; ~1.0–1.2× when the accumulator already fits in L1/L2.
- **Implementation cost:** moderate (one partitioner + buffer management); the amortization predicate (D5W4-9) applies — pays only for repeated or long scatter phases.
- **Cheapest falsifier (1 day, existing harness):** histogram of 2²⁷ uniform-random u32 into 2²⁰ bins, straight scalar scatter vs 64-way radix-partitioned (L1-resident partitions, sequential-append pass 1), on the 2 GB-pool discipline (Sattolo machinery not needed — keys are data-independent; EV-1 paired, sink-verified sum). Predicted ≥2×; kill if <1.2×.

### R5 — Compiler speculative privatization (Privateer, PLDI'12): the analysis exists; its single-core yield is the separation of reductions from their data [ACADEMIC; purity-flagged]

- **Mechanism/evidence.** Johnson, Kim, Prabhu, Zaks, August, *Speculative Separation for Privatization and Reductions* (PLDI 2012): fully automatic speculative separation of memory objects + privatization + reduction handling for C/C++ with unrestricted pointers, validated with a runtime check; headline **11.4× geomean whole-program over best sequential — on 24 cores** (vs 0.93× for non-speculative parallelization). Related: "Optimization techniques for parallel irregular reductions" (J. Systems Architecture 2003) and OpenMP-HTM speculative-privatization work [ACADEMIC].
- **Purity flag (explicit):** the *speedups* are multicore; do not enter any campaign number. The single-core yield is the **analysis**: proving `H[k[i]]` updates are a commutative reduction *through arbitrary pointers* is what licenses R2's register privatization and R4's partitioning — i.e., Privateer is the front-end analysis that turns the R2–R4 levers from "programmer folklore" into a compiler pass (the BatchedDependentLoad-pass sibling for the write side).
- **Band:** 0× standalone; enabler for R2/R4 automation. **Cheapest falsifier:** none beyond R2/R4's (the analysis is only worth staging if the transforms measure).

### R6 — The push→pull reformulation: every scatter-add with a commutative-associative operator has a gather-reduce dual whose memory behavior is batchable [ACADEMIC taxonomy + campaign MEASURED anchor]

- **Mechanism/evidence.** Besta et al., *To Push or To Pull* (HPDC'17/arXiv:2010.16012): the push (scatter, atomic-RMW) vs pull (gather, private-accumulate) dichotomy across graph algorithms and programming models; pull **eliminates write conflicts and atomics by construction** and converts the memory stream from unordered scattered writes to (prefetchable, batchable) reads — the paper's own analysis tables enumerate atomics/locks per algorithm per direction [ACADEMIC; its measurements are distributed/multithreaded — taxonomy only, purity-flagged]. The single-core existence proof for the mechanism's ceiling is the campaign's own X2 (edge-list → CSR BFS ≈ 5,300×) — CSR conversion *is* a total push→pull inversion; the *partial*, in-place version (flip only the scatter-heavy phase: PageRank push→pull, SSSP relax→gather-relax) is the uncatalogued middle [MODEL].
- **Why missed:** direction-optimizing BFS appears in the DBs only as a workload name (phase4 list line); the *mechanism rule* — "scatter-heavy phase ⇒ invert the loop, pay the inverse traversal, gain prefetchability + conflict-freedom + batchability" — was never stated, and it is the algorithm-lane counterpart of the d3 division's read-side laws.
- **Single-core purity:** fully (it is a loop rewrite).
- **Band:** workload-dependent; the honest statement is conditional: ≥2× on scatter-bound phases whose pull dual exists and whose frontier working set is prefetchable [MODEL, bounded above by X2's measured extreme]. **Cheapest falsifier:** PageRank on the campaign's graph harness, push vs pull at 2 GB-scale graph, EV-1 — 1 day; predicted pull ≥1.5× on the push-bound phase.

### R7 — Cross-domain anchor: PIC charge deposition, the canonical 8-point scatter-add, measured 2–2.5× single-core from conflict-avoiding SIMD + tiling [ACADEMIC, measured]

- **Evidence.** *An efficient and portable SIMD algorithm for charge/current deposition in Particle-In-Cell codes* (arXiv:1601.02056, 2016; PICSAR lineage): vectorizes the per-particle CIC deposition (each particle scatter-adds to 8 grid nodes — maximal intra-vector conflict probability) via conflict-resolving SIMD without atomics; **measured 2–2.5× double-precision on deposition** vs scalar, on CPU [ACADEMIC, author-measured]; Intel's PIC vectorization guide documents the same pattern incl. `omp ordered simd` for AVX2 [VENDOR]. Also the literature's confirmation that **cell-local buffering + deferred combine** (R4's mechanism) is the alternative that wins when conflict rates are high.
- **Novelty:** absent from all DBs; valuable as the D10-class cross-domain anchor (computational physics solved the same problem, measured, and its numbers transfer as a band, not a ×).
- **Band/falsifier:** covered by R2–R4's falsifiers; this entry is the priors-setting anchor.

### R8 — Methodology: the histogram analog of the ρ-cycle trap — conflict rate is the hidden free parameter [MODEL, proposed]

- **Content.** Published scatter-add/histogram speedups are measured on uniform or near-uniform indices, where intra-vector conflicts are rare; real distributions are skewed (Zipfian degree distributions, hot keys, power-law meshes), and the *conflict rate* — which determines whether conflict-handling or privatization or partitioning wins — is almost never reported. Benchmarking a scatter-add on uniform data is the same methodological error class as benchmarking a chase on a random permutation (the trap the campaign itself fell into and fixed via Sattolo): the workload parameter that governs the mechanism is uncontrolled.
- **Status:** [MODEL/proposed — no paper found that names this; the PIC and DB literature manage it implicitly]. **Cheapest falsifier:** every R-entry falsifier above gains one Zipf(θ=0.99) arm; if rankings between R2b/R3/R4 flip between uniform and Zipf arms, the rule is confirmed and goes in the retro-audit checklist next to the ρ-trap, the unloaded-vs-loaded hazard (Mess), and position-dependent in-cache latency (MEMSYS'24).

---

# PART B — The read-modify-write chain problem (in-cache)

### R9 — RMW chains decompose into two regimes the campaign's 110 ns/hop anchor does not cover: the in-cache RMW chain is a *forwarding-latency* chain, 4–5 cycles, and it is renamable

- **Mechanism/evidence.** An RMW to a line resident in L1 does not pay a memory round trip; it pays store-to-load forwarding: measured **4–5 cycles per dependent RMW iteration** on modern x86 (Golden Cove/Zen-class) and **4–5 cycles on Apple M-series** [MEASURED, third-party microbenchmarking — Ertl's memory-dependence microbenchmark (complang.tuwien.ac.at/anton/memdep) is the primary apparatus; its B/B1/B2 configurations measure exactly the "store still pending while next load issues" cases and document that all measured cores slow down when the next iteration's loads must pass earlier stores, and that **memory renaming** (B1 vs B) is what rescues it on cores that have it; Lemire's 2026 store-forwarding-trap note gives the same 4–5-cycle figure and the misaligned/partial-forwarding failure modes]. Uncontended *atomic* RMW (lock xadd) is worse: ~18 cycles Intel, ~8 cycles Zen in-L1 [MEASURED, secondary sources, no primary opened — flagged].
- **Why missed:** the campaign's serial-chain models all assume the chain is load-latency-bound (110 ns/hop at DRAM; 1–2 ns in-cache loads). The RMW chain in cache is a **different bottleneck** (forwarding/renaming, 4–5 cycles ≈ 1–2 ns) — an in-cache RMW-bound phase runs ~5–10× slower than a pure-load loop over the same data [MODEL from the cycle arithmetic], and the fix family is R2's (accumulate in registers; one store per N updates) — a Law-3 deletion, composable with everything.
- **Single-core purity:** fully.
- **Band:** 2–3× on RMW-chain-bound in-cache segments [MODEL from R2's measured multiple-accumulator result, which is the same transform]; 1.0× where the chain is genuine (each update must be visible — true atomics).
- **Cheapest falsifier (hours):** the Ertl B/B1-style microbenchmark on the M3 rig (tool exists, single .c file): 1-accumulator vs 8-accumulator dependent-RMW loop; predicted ≥2×; also supplies the M3 store-forwarding constant the campaign lacks.

---

# PART C — What waves 1–4 missed about DRAM: refresh and the activation-rate limits on a single core

**Lane statement.** The DBs contain cryo-refresh (one line), AL-DRAM/DIVA/TL-DRAM *timing reduction*, and FR-FCFS/PADC *scheduling* — but never the refresh *interference* family, never tFAW/tRRD, and never the connection between either and the campaign's batch envelope. All findings below are therefore new to the DBs.

### R10 — The DRAM refresh family: refresh costs a single core ~2–5% average on DRAM-resident phases and up to ~0.3–0.9 µs tail spikes, and the fix is a controller/firmware policy a single core cannot set [ACADEMIC, multicore-baseline; single-core reading derived]

- **Mechanism.** Each refresh command blocks a full rank for tRFC (DDR4: ~350 ns-class at 8 Gb; 2x/4x FGR: shorter commands, ~260 ns-class at 4x, issued 4× as often); refresh duty cycle ≈ tRFC/tREFI ≈ 5–9% of a rank's bank time; a demand access arriving during refresh stalls in the queue. Mechanisms: RAIDR (ISCA'12 — retention-aware refresh-rate reduction: 74.6% refresh reduction, 16.1% DRAM power, **8.6% avg system perf** on an 8-core/32 GB baseline); Elastic Refresh (ISCA'10, Stuecheli et al. — refresh scheduling virtualization); **DSARP** (HPCA'14, Chang et al. — parallelize refreshes with accesses via subarray parallelism: **3.3/7.2/15.2% avg over best previous at 8/16/32 Gb**, more with more cores); **Mukundan et al. ISCA'13** (primary PDF read this session: the *measured mechanism insight* — for memory-intensive workloads the 4x FGR mode has lower average read latency than 1x because commands wait less behind short refreshes; AR+DCE+PCD yield **8% (14%) mean speedup** over traditional refresh at normal (extended) temperature; simulation-based, DDR4 FGR); EFGR (ISCA'14) and Flexible Auto-Refresh (ISCA'15) in the same family; Bhati et al., IEEE TC'16 survey *DRAM Refresh Mechanisms, Penalties, and Trade-Offs* as the family's map.
- **Single-core honest reading (mine, [MODEL from the above MEASURED parts]):** every published number is multicore or system-level; for ONE core the mechanism is a **tail-latency and variance** effect, not a throughput one: a single DRAM-resident chase touching a refreshing rank pays up to one tRFC occasionally — duty-cycle arithmetic gives ~2–5% average hop-time impact and periodic spikes of ~350–890 ns (≈3–8 hops of the 110 ns anchor). The campaign's 110 ns/hop anchor is an average over many hops and *contains* this term; nobody has ever decomposed it. On Apple silicon (LPDDR5, per-bank/REFsb-class refresh, pseudo-channel independence [SPEC — JEDEC-standard reading]) the per-command blocking is smaller; not publicly measurable.
- **Single-core purity:** the *problem* is single-core-visible (latency tails); the *fixes* are controller-side platform policies — **flag: no software lever at this layer for one core** except keeping the working set off DRAM (already the campaign's law) and, on Linux x86, none at all (refresh policy is firmware).
- **Band:** ~1.02–1.05× available from refresh elimination on DRAM-resident phases [MODEL]; 1.0× from software.
- **Cheapest falsifier (½ day, Linux x86 box with 2DPC):** latency-histogram the 2 GB Sattolo chase for >64 ms wall time and look for the periodic tREFI-class spike train (predicted amplitude ≈ tRFC, period ≈ tREFI); absence of the pattern on a real box would mean the queue absorbs refresh blocking at single-core MLP — itself a useful decomposition datum for the 110 ns anchor. SoftMC (HPCA'17, Hassan et al.) is the decisive platform if module-level control is ever needed: it exists precisely to measure tFAW/tRRD/tRCD-class questions on real modules [ACADEMIC, open-source FPGA infrastructure].

### R11 — tFAW/tRRD are an activation-rate ceiling on the batch lever's envelope — the missing candidate mechanism behind the measured β(I) contention term [MODEL, anchored on MEASURED/sim parts — the session's key cross-link]

- **Mechanism.** DRAM limits how fast rows may be *opened*: tRRD_S/L between activations to different banks, and tFAW (four activations per ~25–35 ns window) overall — a per-rank activation-throughput ceiling of roughly 4/tFAW ≈ 110–160M ACT/s. A batched pointer chase at DRAM residency is ~one activation per hop (random rows): batch-16 at 6.6 ns/hop = **~151M hops/s ≈ 151M ACT/s — at or above the tFAW-class ceiling per rank**. d3-mem4's envelope analysis booked the batch-16 degradation into an unexplained β(I) contention factor; **tFAW/tRRD is the natural physical candidate for β** [MODEL].
- **Evidence.** (a) Sectored DRAM (arXiv:2207.13795, TACO 2024, primary text read): relaxing tFAW to allow 32 sector-activations per window (rate still tRRD-limited) — for **irregular/random-access workloads −20% DRAM energy and up to +36% (avg +17%) system performance**, single-core baseline = 1.00× (their reported speedup is vs a single-core baseline by construction) [ACADEMIC, sim]; (b) Chatterjee et al. HPCA'17 (GPU DRAM organization) shows tFAW/tRRD_S are first-order parameters for random-access throughput; (c) PAR-BS (ISCA'08, Mutlu et al.) — batch scheduling that preserves row-buffer locality measurably raises DRAM throughput (multicore framing; the *per-batch row-hit* mechanism is what the software lever uses); (d) memory-access scheduling (Rixner et al., ISCA'00) — the original activation-rate analysis.
- **Why missed:** the campaign models DRAM as "110 ns/hop latency" and treats the batch envelope as MSHR/queue-limited; the *command-rate* limits (tFAW/tRRD) — a bandwidth-like wall that binds a **single core** doing high-MLP random accesses — appear nowhere.
- **Predicted consequences (falsifiable):** (1) part of the batch-16→batch-32 gain flattening (C3-2's "19.2× at 256 MiB" regime) and part of d3-mem3's +25–30% batched-regime step are activation-rate-bound, not walk-bound; (2) the software-extractable fix is **page/bank-aware index ordering before a batched gather/scatter** (bucket indices by page so a burst of k hits fewer rows) — exactly the mechanism DX100 implements in hardware (D3M2-6), so R11 makes DX100's falsifier *and* its software variant a measurement the campaign should run anyway.
- **Single-core purity:** fully — the ceiling binds one core's MLP harder than it binds 16 cores'.
- **Band:** if β's activation component is real: up to ~1.1–1.2× on batched DRAM-resident gathers/scatters from software index ordering [MODEL]; the DRAM redesigns (Sectored DRAM-class) are out of single-core software reach — guardrail, not lever.
- **Cheapest falsifier (1 day, existing harness):** batch-16 gather over the 2 GB pool, three orderings: (i) program order (control), (ii) page-bucketed (indices sorted by page id), (iii) bank-strided (maximize distinct banks). Prediction: (ii) ≥ (i) by ≥5% if activation-rate-bound; (iii) ~≤ (i) (row conflicts up). Either outcome decomposes β. NOTE the C3-1 lesson: hold physical placement fixed and permute only *ordering* — otherwise the page-diversity confound returns.

### R12 — DRAM row-buffer conflicts on a single core: the campaign has core-side bank conflicts (D2E2-6) but never DRAM-side; the measured content is the row-hit-rate arithmetic [MODEL from MEASURED parts]

- **Content.** A random DRAM access pays tRCD + tCL + tBL ≈ 35–45 ns-class vs a row hit's tCL+tBL ≈ 12–15 ns-class — a ~2.5–3× per-access spread the campaign's constant 110 ns/hop averages over. Software controls the row-hit rate only through *placement* (already owned: PreFix/D5C-1 at line granularity; Temeraire/Mosaic at TLB granularity, D3M3-6/7) and *ordering* (R11's index bucketing; DX100's reordering). New content here is only the **explicit statement that bank/row conflict is the third term of the per-hop decomposition** (walk term: d3-mem3 P4; refresh term: R10; activation/row term: R11/R12) and the observation that the campaign's in-cache anchors (2–6 ns/hop) sit in MEMSYS'24's position-dependent-latency territory, so per-hop DRAM constants should be quoted as distributions, never as a constant. [MODEL/methodology]
- **Band:** 0× standalone; decomposition value for the retro-audit and for the β(I) falsifier above. **Falsifier:** shared with R11's three-ordering run (its (i)/(ii)/(iii) delta *is* the row-conflict term's size).

---

## Dropped / unverifiable threads (documented)

- **"Measured tFAW/tRRD impacts on a single core, on real silicon"** — after 2 targeted searches (microbenchmark phrasings, SoftMC use-cases): **no real-hardware single-thread tFAW/tRRD study exists in the accessible literature**; the evidence class is simulation (Sectored DRAM, Ramulator) + module-level programmability (SoftMC) + spec arithmetic. Logged honestly as a gap rather than fabricated; R11's falsifier is the campaign's route to the first measurement on its own workload.
- Intel patents on refresh scheduling (e.g., adaptive-refresh patents surfaced in the DDR5 search, Justia #12,038,855) — claim-level reading not done; folded as lineage into R10 rather than staged.
- OS per-CPU counter batching (Linux per-CPU statistics) as an RMW-avoidance pattern — real, but its hot-path relevance to the campaign's kernels is ~0; dropped as immaterial rather than staged as a minor.
- The "1.6× slower than AVX2 shuffle / 5% marginal on Zen 5" VPCONFLICT comparisons — kept in R3 **explicitly as secondary-source reports pending primary verification** (Colfax SKL-AVX512 article not opened this session); not silently dropped, not silently trusted.
- "Sectored DRAM" power claim (10 single-sector ACTs −20.34% power vs 4 full-row ACTs) — quoted from the paper's own Rambus-model check [ACADEMIC, model-internal]; not independently verified.

---

## Staged NOVELTY_DB entries (for the phase-6 merge editor — not merged by this worker)

```
### d3-mem5 (irregular reductions / scatter-adds / RMW / DRAM refresh+activation limits)
- LANE OPENING: the scatter side of irregularity (H[k[i]] += v[i]: loop-carried RMW
  dependence + write conflicts + RMW line round trips) has ZERO entries in all DBs;
  waves 1-4 treated "irregular" = pointer chasing (reads). Three distinct single-core
  fix families, all Law-2/Law-3 levers that COMPOSE with batch rather than max()-compete:
- Multiple-accumulator / lane privatization (R2): register-level privatization of
  accumulators breaks the reduce chain — ~2-3x measured on reduction loops (CS:APP);
  AVX2 vpshufb 16-lane in-register histograms = standard fast pattern [MEASURED,
  engineering-primary: Algorithmica/0x80.pl/Colfax]. The reduction-dual of batch
  (different dependence — saturation law should NOT max() it; untested, falsifier hours).
- AVX-512CD scatter-add (R3): the SHIPPING conflict-detection mechanism (Opt-Manual
  18.16.1); Mula's no-resolution-loop variant measured 1.44x vs Intel's reference at
  >=100K items, 0.26-0.76x at small sizes [MEASURED, primary table, Xeon W-2104];
  secondary reports: 1.6x SLOWER than AVX2 shuffle histogram on SKL-X, ~5% marginal
  on Zen 5 [secondary, verify]. SVE: no conflict instruction; RISC-V scatter order
  undefined [SPEC]. Band 1.0-1.5x vs scalar; possibly <=1.0x vs lane privatization.
- Scatter->append radix partitioning (R4): Manegold/Boncz/Kersten TKDE'02 cost-model +
  counter-validated on single cores; ancestor of all production partitioned aggregation;
  converts random RMW into sequential append + linear merge. Band 2-5x on
  working-set-exceeding scatter-adds [MODEL from MEASURED parts]. Falsifier 1 day:
  64-way partitioned histogram vs scalar, 2^27 keys, EV-1.
- Privateer (PLDI'12, Johnson et al.) (R5): automatic speculative separation/
  privatization/reductions through unrestricted pointers; 11.4x geomean — 24 CORES
  [purity flag]. Single-core yield = the ANALYSIS licensing R2/R4 as compiler passes.
- Push->pull reformulation (R6): Besta et al. HPDC'17/arXiv:2010.16012 taxonomy — pull
  eliminates conflicts/atomics by construction and makes the stream prefetchable;
  X2 (5,300x) is the total-inversion extreme; the uncatalogued rule: every
  commutative-associative scatter phase has a pull dual worth >=2x when scatter-bound
  [MODEL]. Falsifier: PageRank push vs pull, 1 day.
- PIC charge deposition (R7, cross-domain): canonical 8-point scatter-add; conflict-
  avoiding SIMD + cell buffers measured 2-2.5x single-core (arXiv:1601.02056) [ACADEMIC].
- Histogram rho-trap analog (R8, methodology, proposed): conflict rate is the hidden
  free parameter; uniform-index benchmarks understate real (Zipf) conflict behavior;
  add a Zipf arm to every scatter-add falsifier; candidate 4th hazard for the
  retro-audit checklist (after rho-trap, unloaded-vs-loaded, position-dependent latency).
- RMW chains in cache (R9): store-to-load forwarding 4-5 cycles/dependent-RMW on
  modern x86 AND M-series [MEASURED, third-party microbenchmarks; Ertl memdep apparatus
  documents the store-buffer-ordering slowdown and the memory-renaming rescue]; atomic
  lock-xadd ~18c Intel / ~8c Zen [secondary]. In-cache RMW-bound phase runs 5-10x
  slower than pure-load [MODEL]; fix = R2's register accumulation (Law-3). Falsifier:
  Ertl B/B1 microbench on M3, hours; also yields our store-forwarding constant.
- DRAM refresh family (R10): RAIDR ISCA'12 (8.6% avg system perf, 8-core/32GB),
  Elastic Refresh ISCA'10, DSARP HPCA'14 (3.3/7.2/15.2% avg at 8/16/32Gb), Mukundan
  ISCA'13 (PRIMARY READ: 4x-FGR beats 1x for memory-intensive workloads — rank-blocking
  dominates; AR+DCE+PCD 8%/14% mean speedup), EFGR ISCA'14, Flexible Auto-Refresh
  ISCA'15, Bhati TC'16 survey. Single-core honest reading [MODEL]: tail+variance
  mechanism — ~2-5% avg on DRAM-resident phases, spikes ~350-890ns (3-8 hops);
  the 110ns/hop anchor has never been decomposed against it. NO software lever
  (controller/firmware policy) — flag. Falsifier: 64ms latency histogram of the 2GB
  chase vs tREFI/tRFC pattern; SoftMC = module-level decisive platform.
- tFAW/tRRD = activation-rate ceiling on the batch envelope (R11, THE cross-link):
  batch-16 @ 6.6ns/hop = ~151M ACT/s vs tFAW-class ceiling ~110-160M ACT/s per rank —
  the physical candidate for d3-mem4's unexplained beta(I) contention factor [MODEL,
  anchored on Sectored DRAM TACO'24 (tFAW relaxation: up to +36%/avg +17% on irregular
  workloads), Chatterjee HPCA'17, PAR-BS ISCA'08, Rixner ISCA'00]. Software-extractable
  fix: page/bank-bucketed index ordering before batched gather/scatter (= DX100's
  mechanism in software, D3M2-6). Band 1.1-1.2x batched DRAM-resident [MODEL].
  Falsifier 1 day: batch-16 gather, 3 orderings (program/page-bucketed/bank-strided)
  at fixed physical placement (C3-1 lesson) — the delta decomposes beta.
- Row-buffer-conflict term (R12, methodology): per-hop DRAM cost = walk term (P4) +
  refresh term (R10) + activation/row term (R11/12); quote hop latency as a
  distribution, never a constant. 0x; falsifier shared with R11.
```

---

## TOP-3 strongest findings

1. **The scatter side of irregularity is a wholly uncatalogued lane with three measured fix families — and they compose with, rather than compete against, the campaign's batch lever (R1–R7).** Register/lane privatization (2–3× [MEASURED]), scatter→append radix partitioning (Manegold/Boncz TKDE'02, counter-validated on single cores; 2–5× band), and push→pull inversion (Besta HPDC'17; the campaign's own X2 is the total-inversion extreme) are all Law-2/Law-3 levers on the *write* path, which no phase 1–6 entry touches. The AVX-512CD entry doubles as an honesty item: the shipping hardware conflict-detection mechanism measures *worse than a software lane-privatized histogram* in the best secondary comparison on record.
2. **tFAW/tRRD is the physical candidate for the campaign's unexplained batch-envelope degradation β(I) (R11):** batch-16 at 6.6 ns/hop ≈ 151M activations/s sits at the per-rank tFAW-class activation ceiling; Sectored DRAM's measured +17% average on irregular workloads from relaxing exactly this constraint shows the effect's size class. One 1-day three-ordering experiment on the existing 2 GB harness (page-bucketed vs bank-strided vs program order, placement fixed per C3-1) either decomposes β into a physical mechanism or kills the hypothesis — and either way converts the batch envelope from curve-fit to mechanism.
3. **The 110 ns/hop anchor has never been decomposed, and it has three unexamined terms (R9/R10/R12):** store-forwarding-class effects don't apply at DRAM, but refresh (≈2–5% average, ~350–890 ns tail spikes, measured family: RAIDR/DSARP/Mukundan-FGR) and row-buffer/activation distribution (2.5–3× per-access spread) are both inside the constant. A ½-day latency-histogram of the Sattolo chase against the tREFI/tRFC pattern is the cheapest falsifier in this report and would give the campaign's most-cited constant its first error bars — while R10 also fixes a purity-blind spot: every published refresh number is multicore, and the honest single-core reading (tail/variance, no software lever) was never written down.

*Report ends. Exactly one file written (`phase6/d3-mem5.md`); no git commands; no other repo file touched; temp downloads in /tmp only.*
