# P7-hist1 — Historical/international frontier: Chinese & Korean supercomputing/CPU research, Japanese embedded/DSP

**Worker:** P7-hist1 · **Date:** 2027-01-01 · **Phase 7, frontier wave 1**
**Scope:** Sunway, Loongson, Zhaoxin (+ XiangShan, the open Chinese core), Korean CPU research, SuperH, RH850/V850 — scalar/single-thread mechanisms published outside the mainstream western literature.

## Deconfliction

- Grepped the full repo (`FINDINGS_MAP.md`, `phase4/`, `phase5/`, `phase6/NOVELTY_DB.md` 4,072 lines, `phase7/` incl. blind/raw/reports) for `sunway|loongson|zhaoxin|shenwei|superh|rh850|renesas|v850|korean|hygon|x86-china|xiangshan`: **zero prior entries on any of these lines.**
- Existing Japanese-lane entries in phase6 (`D9H-5` Sigma-1/EM-4 dataflow graveyard; `D9H4-2` Hitachi Skyline pre-ALU; `D9H5-4/5` pseudo-vector sliding windows, SX-2 scalar units; `D9H5-6/7` Soviet line) are dataflow/mainframe/vector lanes — **no overlap** with this report's embedded/DSP (SuperH, RH850/V850) lane or the Chinese/Korean lanes. Nothing re-logged.
- 10 web searches, 0 rate-limit events. Sources: SCIS16 TaihuLight paper, FGCS 2018 SW26010 micro-benchmark paper, JCST Godson-2 papers, Chips and Cheese measured deep-dives (3A6000, KX-7000), ISCA 2020 Samsung Exynos paper (primary, TAMU-hosted PDF), Renesas SH-2A and RH850/V850 vendor documentation, XiangShan HPCA'25/26 tutorial material and ICT CRAD paper.

## The honest meta-finding

Western literature did not ignore Chinese/Korean scalar mechanisms because they were exotic — it largely ignored them because **most of them are not exotic**. The measured deep-dives (Chips and Cheese on 3A6000 and KX-7000) show Chinese high-performance cores converging on exactly the conventional mechanism set (wide OoO, big windows, TAGE-class prediction, µop caching), confirming the campaign's ~2× conventional-ceiling thesis. The genuinely *ignored* mechanisms cluster in two places: **(a)** ultra-cheap loop/front-end machinery on in-order cores (SH-2A, Sunway CPE), and **(b)** one shipped dependent-load latency mechanism (Exynos M4 load-load cascading) that sits directly on the campaign's serial-chain endgame (E9'). The Sunway scratchpad/DMA lane is a throughput story, but its LDM-as-cache hybrid is a hardware embodiment of the campaign's own C3 residency-composition law.

---

## Entries

### HIST1-1 — Exynos M4 "load-load cascading": a shipped, measured cut to dependent-load-to-use latency
- **Mechanism:** in the Exynos M4 core, a load that forwards its result to a *dependent* load does so a cycle earlier than the normal load-use path, reducing the effective first-load latency to 3 cycles for load→load chains (ISCA 2020 paper, Samsung Austin R&D).
- **Novelty:** this is the only publicly documented *shipping* mechanism that shortens the dependent-load chain — the exact primitive the campaign's serial-chain endgame (E9' / Ravenel HPCA'25) hunts at hardware level. It is cited almost nowhere in the western microarchitecture literature (the ISCA'20 paper mentions it in passing; no follow-up work builds on it).
- **Evidence class:** [ACADEMIC] — primary source, vendor-authored, silicon-shipped; not independently replicated.
- **Single-core judgment:** directly on-axis. The campaign's measured L7 regime law says probe workloads are miss-throughput-bound, but *true dependent chases in the L1-resident regime* are latency-bound per hop; a 1-cycle-per-hop cut compounds across chain length. Interacts with E9' speculative dependent-load issue as a cheaper, already-shipped cousin.
- **Honest band:** L1-resident chains only. If hop latency drops from ~4–5 to ~3–4 cycles, a chain of k independent L1-resident hops gains ~k/(k·5) ≈ 1.2–1.4× on that regime; **~1.0× in the DRAM/miss-throughput regime** (175–228 ns/hop dwarfs 1 cycle ≈ 0.3 ns). Blended on campaign kernels (mostly DRAM-regime or miss-bound): expect **1.0–1.1×**, up to ~1.3× only for L1-resident chained-kernel variants.
- **Cheapest falsifier:** model the 5→4-cycle hop delta into the existing chained-kernel latency model (`modeling/`); check the campaign's chained-kernel L1-resident variant's cycle count sensitivity. No exotic device needed for the first-order falsifier; silicon replication is blocked by Exynos device availability (M4 shipped in Exynos 9820/9825 phones, discontinued line).

### HIST1-2 — SH-2A zero-branch loop buffer: the embedded lane's zero-overhead loop machinery western cores dropped
- **Mechanism:** Renesas SH-2A (SuperH family) executes small loops with **zero branch overhead**: loop instructions are held in a small buffer, loop control is done by hardware, and no instruction fetch or branch execution cost is paid per iteration (vendor: "zero-overhead repeat control"). The mechanism is a fixed-size instruction loop buffer + iteration counter, not branch prediction.
- **Novelty:** shipped since the mid-2000s in SH-2A MCUs; essentially absent from western embedded designs (Cortex-M has no equivalent) and from academic loop literature (which went to unrolling/predication instead). Same mechanism *class* as the Sunway CPE's Jump Target Buffer (below): the in-order-core alternative to the loop overhead that OoO cores hide expensively.
- **Evidence class:** [VENDOR] — Renesas SH-2A documentation and compiler application notes; no independent measurement found.
- **Single-core judgment:** purity holds (pure scalar front-end mechanism). On-axis for the in-order-revival path (DiAG's 1.18× in-order bound, E3.0's "0% loop-carried, pointer code all the time" census): the mechanism helps *tight* loops only, and E3.0 says the campaign's irregular code is not tight-loop-shaped.
- **Honest band:** vendor-reported wins on embedded DSP-style kernels (5–15% on tight loops [VENDOR]); on campaign kernels (BFS, hash probes, pointer chasing) expected **~1.0×** — backward taken-branch overhead is a single-digit-% cycle fraction there. This is a mechanism-class datum for any in-order port of the campaign's kernels, not a campaign-workload lever.
- **Cheapest falsifier:** instruction-mix census of the campaign kernels: fraction of dynamic instructions in backward-branch closed loops with bodies ≤ 8 instructions. If < 1% of dynamic instructions, cap at 1.0× and log the lane closed for these workloads.

### HIST1-3 — Sunway CPE's Jump Target Buffer + register communication: the TaihuLight scalar core's ignored front-end
- **Mechanism:** each SW26010 CPE (256 of them per chip) is a minimal in-order 64-bit RISC core with a **Jump Target Buffer** caching jump targets so taken branches/short loops cost little, dual pipelines (0: FP/DMA/integer, 1: load-store/branch), **no data caches and no hardware prefetcher** — all latency work is pushed to software: explicit DMA double-buffering, 64→256 KB scratchpad (LDM), and register-level communication across the 8×8 CPE mesh (measured: broadcast register communication has the same latency as peer-to-peer, FGCS 2018 micro-benchmark study).
- **Novelty:** western supercomputing literature treated TaihuLight's cores as "something to get through to the FLOPs." The scalar-side mechanism worth harvesting is the *distribution of responsibility*: a JTB-class front-end aid + software-owned latency management on a core too small for OoO — i.e., the shipped existence proof that the campaign's software-batch/layout lane is what remains when the core gives up caches entirely.
- **Evidence class:** [ACADEMIC] — Fu et al., Science China Information Sciences 2016 (primary); Xu et al., FGCS 2018 micro-benchmark suite (measured latencies incl. register-communication and DMA behavior). JTB size/implementation not publicly disclosed.
- **Single-core judgment:** the JTB itself = HIST1-2's class (band ~1.0× on campaign kernels). The load-bearing part for the campaign is negative-space: Sunway chose scratchpad+DMA over caches at scale, consistent with the campaign's layout/batch results; the MPE (the only OoO core per CG) carries all irregular/serial code — the same Amdahl-on-scalar pattern phase6 logged for vector supercomputers (D9H5-7).
- **Honest band:** JTB as a mechanism on campaign kernels **1.0–1.02×**; the scratchpad/DMA lane is a throughput-regime mechanism already covered by the campaign's batch/layout portfolio — no new single-core multiplier here.
- **Cheapest falsifier:** for the JTB: same instruction-mix census as HIST1-2. For the scratchpad claim: none needed — it corroborates; no re-measurement warranted.

### HIST1-4 — SW26010-Pro LDM-as-cache hybrid: partitionable scratchpad (private/shared/data-cache) per CPE
- **Mechanism:** the SW26010-Pro (SC21 generation) grew CPE scratchpad to 256 KB and made it **partitionable at run time into private LDM, contiguously shared LDM, and a data-cache portion**; added CPE-to-CPE remote memory access (RMA) replacing the older register-communication path; 512-bit SIMD; ~307 GB/s DMA bandwidth per chip.
- **Novelty:** reintroduces hardware caching *without* abandoning scratchpad determinism — the Cell/WRP-class design point western HPC cores abandoned after Cell died. The cache/scratchpad hybrid is a hardware embodiment of exactly the trade-off the campaign measured as the **C3 composition law** (locality layout × batch-k multiplies residency requirement ~k×; 2 MB × batch-32 cannot compose in any L2 of this class): a hybrid lets software pick, per region, whether residency is compiler-managed (scratchpad) or stride-tolerant (cache).
- **Evidence class:** [ACADEMIC] — SC21-generation papers and Sunway application literature; no independent microarchitectural replication of the partitioning overhead.
- **Single-core judgment:** on-axis for the memory lane but multi-core-flavored in its sharing modes; the private-partition mode is the pure single-core part. It does not add a new multiplier — it *prices* one the campaign already measured in software (hugepage-class layout + batch interaction).
- **Honest band:** as a campaign lever **1.0×** (we already get the effect with software prefetch/hugepages); as a design datum for the architecture proposals' memory chapter: supports the C3 law's prediction that a hybrid would be needed if batch factors grow.
- **Cheapest falsifier:** emulate a partitioned hybrid on our silicon via page-colored/hugepage allocation (infrastructure exists from the layout experiments) and measure whether cache-mode regions under batch-32 behave as C3 predicts. Optional; low priority.

### HIST1-5 — Samsung Exynos M1–M6 (ISCA 2020): shipping hashed-perceptron prediction + the honest Korean-gap record
- **Mechanism:** M3/M4 shipped a **hashed perceptron branch predictor** (gshare+path+global concepts merged; local-history perceptron in the µBTB, full SHP in the main BTB, doubled L2BTB, RAS with multi-push/pop speculative repair). M4 additionally shipped the load-load cascading of HIST1-1. The ISCA'20 paper also documents the unreleased M6 (deeper window, larger op cache).
- **Novelty:** the only commercial core family confirmed to ship perceptron prediction at scale (Intel/AMD/Apple have not, publicly) — a mechanism the academic literature (Jiménez) spent 20 years proposing without a western shipping adopter.
- **Evidence class:** [ACADEMIC] — primary ISCA 2020 paper by Samsung Austin R&D Center, silicon-backed.
- **Single-core judgment:** on-axis for the front-end lane (Phase-4/5 f1 "beyond-TAGE" assignments were never completed — this partially backfills that lane). The BPU result is accurate-by-measurement territory: predictor accuracy wins transfer only to branchy scalar code; campaign kernels are memory-bound, so band is small. Korean supercomputing proper (KISTI Nurion/Gemini) contributed **no published scalar-core mechanisms** — those systems use Intel/AMD silicon; the honest record is that Korea's published single-core line runs through Samsung Austin, not Korean supercomputing.
- **Honest band:** perceptron BPU on campaign kernels: **~1.0–1.05×** (branch misprediction cycles are a small fraction of memory-bound kernels; on SPEC-int-class branchy code the ISCA'20 numbers imply a few % over strong TAGE-class baselines, not a multiplier). No 10×-relevant transfer.
- **Cheapest falsifier:** static: count misprediction-vulnerable branch density in campaign kernels vs SPECint mix. If comparable to published M3-vs-baseline deltas, band holds at ~1.0× for our workloads.

### HIST1-6 — Loongson Godson-2 → 3A6000: the conventional-mechanism convergence datum, and the pseudo-dual-issue lineage
- **Mechanism:** Godson-2 (Hu, Zhang, Li; JCST 2005) documented early-2000s Chinese 4-issue OoO design: register mapping, dynamic scheduling, branch prediction — with the design-experience follow-up (JCST 2008) as the honest record of what worked. The measured modern endpoint (Chips and Cheese, 3A6000/LA664, 2024, third-party measured): ~6-wide, Zen-2/Zen-3-class IPC territory, reached with a bigger window and improved TAGE-class prediction — **no exotic scalar mechanism claimed**. Early Godson parts used restricted group-issue ("pseudo dual-issue": fetch/decode/commit adjacent instruction pairs as a group, cheaply, before full renaming existed) — a stepping-stone mechanism class comparable to the embedded dual-issue lane (HIST1-7).
- **Novelty:** the novel datum is **negative and confirmatory**: an independent design lineage converged on the same conventional mechanism set and hit the same IPC wall region — direct external replication of the campaign's ~2× conventional-ceiling finding (suite-dependent ≤2.1× SPECint) from a completely different industrial ecosystem.
- **Evidence class:** Godson-2 [ACADEMIC] (JCST primary papers); 3A6000 [MEASURED] (third-party silicon deep-dive, Chips and Cheese 2024). The pseudo-dual-issue attribution to Godson-1-generation parts is **[SPECULATIVE] from secondary memory — not verified against a primary source this session**; treat as folklore until checked against the JCST 2005 text.
- **Single-core judgment:** no new lever; strengthens the ceiling claim and the "graph-ILP/algorithm lane, not mapping/IPC lane" conclusion (DiAG 1.18×, E3.0 census).
- **Honest band:** n/a as a lever; as evidence, it is a corroborating measurement, band = the existing 2×-ceiling band.
- **Cheapest falsifier:** none needed beyond the existing SPEC-int records; if the campaign wants a real falsifier, run the 3A6000 through the same suite on loaned hardware (hard; skip).

### HIST1-7 — Zhaoxin KX-7000 (Century Avenue): front-end wider than execution — a measured lesson in the limits of fetch width
- **Mechanism:** 8-wide decode front-end feeding a 4-wide execution core; large OoO window, µop cache, chiplet with 32 MB L3, DDR5, up to 3.7 GHz ([MEASURED] third-party deep-dive, Chips and Cheese 2025).
- **Novelty:** no novel mechanism published; the measured lesson is that widening decode beyond execution width bought fetch-bandwidth headroom but **single-thread IPC still trails modern x86 by roughly 2–3×** — the front-end was not the binding constraint.
- **Evidence class:** [MEASURED] (third-party silicon analysis); no primary Zhaoxin paper located (no Hot Chips/ISSCC disclosure found in open literature — flagged gap).
- **Single-core judgment:** negative control for the front-end lane: fetch width ≠ IPC; consistent with the campaign's compiler-immunity and ceiling results.
- **Honest band:** n/a as a lever.
- **Cheapest falsifier:** none warranted; log as negative control.

### HIST1-8 — XiangShan (CAS ICT): the one lane where ignored mechanisms are open-RTL measurable
- **Mechanism:** open-source high-performance RISC-V core (taped out, Nanhu/Yanqihu generations; ICS'22/CRAD paper + HPCA'25/26 tutorial documentation): fully decoupled front-end (BPU → fetch-target queue → fetch), multi-level BTB (µBTB 256-entry, 2K-entry main BTB, L2 BTB, up to 8 branches/64B block handled), **fetch-directed instruction prefetch**, TAGE-SC-L + ITTAGE-class prediction; configurable Stream/Stride/BOP/SMS data prefetchers.
- **Novelty:** not that any single mechanism is new (all have western academic ancestry) — the novelty is **falsifiability**: the RTL and XS-Gem5 are open, so the campaign can *measure* front-end mechanisms (decoupled fetch, fetch-directed I-prefetch, multi-level BTB) instead of citing vendor slides. No other frontier in this lane offers that.
- **Evidence class:** [ACADEMIC] + open RTL ([MEASURED] possible but not yet run by us).
- **Single-core judgment:** infrastructure finding, on-axis: the campaign's unlaunched f1a lane (front-end/beyond-TAGE) can be executed against XS-Gem5 at zero silicon cost.
- **Honest band:** not claimed as a lever until measured; prior expectation on campaign kernels (memory-bound) is ~1.0×; on branchy code the decoupled front-end + fetch-directed prefetch is where a 5–10% IPC band would show.
- **Cheapest falsifier:** XS-Gem5 A/B run (front-end mechanisms on/off) on one branchy campaign kernel. One-day test; queued for any relaunch.

---

## Honest gaps (dropped or unverifiable this session)

- **Loongson hardware-assisted binary translation (LBT + LatX):** repeatedly reported as a shipped LoongArch mechanism (ISA support for accelerating x86/MIPS dynamic binary translation) — directly relevant to the T3 DBT-as-optimizer pipeline — but I could not verify it against a primary source within this session's search budget. **Not logged; flagged for a primary-source check against the LoongArch architecture manual and Loongson's LatX papers.**
- **Korean supercomputing scalar-core research:** no published native Korean scalar/CPU mechanisms found (KISTI systems are Intel/AMD-based); the lane closes with HIST1-5 as the only substantive Korean-published single-core line. Dropped as a separate entry — nothing to log.
- **Zhaoxin primary disclosure:** no first-party KX-7000 paper found; entry rests on third-party measurement only.
- **Sunway JTB micro-details:** size and behavior not publicly disclosed; entry limited to mechanism class.
- **RH850/V850E2M dual-issue:** vendor-documented 2-issue in-order superscalar with pairing constraints and lockstep safety cores; no independent measurement — subsumed into the HIST1-2 mechanism class (in-order cheap-ILP lane) rather than logged separately, since its single-core band on campaign kernels is the same ~1.0×.

## TOP-3

1. **HIST1-1 — Exynos M4 load-load cascading.** The only shipping, published mechanism that shortens the dependent-load chain — the serial-chain endgame's (E9') cheapest real-world cousin. Band 1.0–1.1× on campaign kernels, up to ~1.3× L1-resident; falsifiable from our existing latency model today.
2. **HIST1-2 + HIST1-3 — the in-order loop machinery family (SH-2A zero-branch loop buffer, Sunway CPE JTB).** A shipped, ignored mechanism class with one concrete, cheap falsifier (instruction-mix census of campaign kernels); on-axis for the in-order-revival path and the DiAG/E3.0 line.
3. **HIST1-8 — XiangShan as measurable infrastructure.** The only place in this frontier where ignored front-end mechanisms (decoupled fetch, fetch-directed I-prefetch, multi-level BTB) can be *measured* rather than cited; directly backfills the never-launched f1a lane via XS-Gem5.
