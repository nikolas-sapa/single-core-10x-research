# d4-semi3 — Interconnect & packaging beyond 3D cache, memory-controller scheduling, and the DRAM latency floor

**Division:** Semiconductor physics · **Worker:** d4-semi3 (Phase 6, worker 3/6 of the d4 lane)
**Date:** 2027-01-01 (session clock)
**Write scope:** this file only (STAGED for the phase-6 DB editor — do not merge from here). No git, no other files touched.

**Inputs read first (per rules):**
- `AGENTS.md`, `FINDINGS_MAP.md`
- `phase4/NOVELTY_DB.md` (full, 87 lines)
- `phase5/NOVELTY_DB.md` (2,422 lines; full read of the F12a alternative-computing ruling §1–§5 and F12a-02 vertical-wire anchors, keyword sweeps for DRAM/latency/scheduler/UCIe/CXL/EMIB/CoWoS/optical/mesh)
- `phase6/NOVELTY_DB.md` (full, 877 lines — the merged wave-1 database)
- Sibling phase-6 reports in my division: `d4-semi1.md` (D4S-01..04, hybrid-bond/CFET lane) and `d4-semi2.md` (S2-01..06, stacked-SRAM/BSPDN/cryo lane) — both read in full
- Adjacent division reports whose lanes touch mine, checked for overlap: `d12-alt2.md` (owns the optical-for-latency 10 ns finding — D12b-05), `d3-mem1.md`/`d3-mem2.md` (load reuse; prefetch *software* scheduling incl. Ainsworth–Jones TOCS'19 and DX100/SmartDIMM memory-side), `d8-os1.md` (D8-OS-7 walk-share audit of the 110 ns/hop anchor)

**Method:** 10 successful web searches + 6 primary-source fetches (arXiv API, full PDFs: UCIe Hot Interconnects 2025 slides, Ebrahimi HPCA'09 paper text, Chips-and-Cheese MI300A and Skylake articles). 2 searches hit HTTP 429; retried once each after 45–60 s backoff, per house rules. Citation chains followed both directions from Lee/Mutlu DRAM-latency lineage → arXiv extended versions; from UCIe spec → HotI'25 measured slides; from MI300A review → primary article text. Every unverifiable thread is in §Dropped.

---

## 0. Deconfliction — what I checked and will NOT re-log

**Already catalogued (do not re-log):**

| Item | Where | My treatment |
|---|---|---|
| Vertical-wire latency anchors: MIV ~40 ps, 5 µm TSV ~720 ps, X3D +2.35 ns L3, UCIe <2 ns PHY | phase5 F12a-02 (+ phase4 D2) | Constants cited, never re-derived |
| Hybrid-bond logic-over-logic ~0.1–0.4 ns/crossing; capacitance ladder; Bow power-die; CFET ruling | d4-semi1 D4S-01..04 | No overlap; I stay on the *interconnect/scheduling/memory-floor* side of the division |
| Stacked-SRAM dual cost (+20% L3 latency AND −6…−16% clock); L2-in-3D (Puttaswamy/Loh, Black et al.); Clearwater Forest; BSPDN; cryo-CMOS **incl. −4× DRAM latency at 77 K**; microfluidics | d4-semi2 S2-01..06 | Cryo-DRAM latency is *theirs* — I cross-reference, not re-claim |
| Optical-for-memory-latency negative: TeraPHY ~10 ns vs UCIe <2 ns; ~5 ns/m fiber; OCM 5.5× vs NIC disaggregation | d12-alt2 D12b-05 | I *extend* with the 2025 crossover model (D4S3-06 amendment); no new entry over it |
| CXL-as-scratchpad negative (1.5–4× latency, unhideable single-thread) | phase4 D2 | CXL-LPDDR verdict builds on it, not over it |
| UPMEM single-DPU constants; HBM-PIM single-bank = plain DRAM; PIM historical 3.3× ceiling | d12-alt2 D12b-01/02/06 | Not touched |
| DX100/SmartDIMM (memory-side indirection); Ainsworth–Jones prefetch *scheduling in software* | d3-mem2 | Distinct from my memory-*controller hardware* scheduling lane; no re-log |
| Prefetcher class (Bingo/Pythia/MLOP), IMPICA, AMU, Hermes, huge pages, NUCA (generic) | phase4 DB memory list | Not touched |
| Walk-share audit of the 110 ns/hop anchor | d8-os1 D8-OS-7 | My D4S3-01 decomposition is complementary (core vs fabric, not TLB vs DRAM); cross-linked |
| 3D-stacked cache as capacity; X3D frequency tax | phase4 + d4-semi2 S2-01 | Not re-claimed |

**The gaps this report fills (verified absent from all DBs by keyword sweep):** (a) the *anatomy and physics floor* of DRAM access latency (the entire Lee/Mutlu SIGMETRICS/HPCA DRAM-latency literature is uncatalogued); (b) the RLDRAM/FCRAM-class 2× path and its discontinuation history; (c) Optane/3D-XPoint's measured latency as a *negative with numbers*; (d) UCIe 2.0/3.0 evolution and the consortium's *measured* round-trip constants; (e) CoWoS/EMIB-class *measured* HBM latency reality; (f) mesh-vs-ring L3 latency as a single-core question; (g) the memory-controller-scheduling literature judged for one thread.

---

## 1. DISCOVERY D4S3-01 — The DRAM latency anatomy: what the physics floor actually is [ACADEMIC + MEASURED (FPGA/real modules)]

**Evidence.** Donghyuk Lee et al., "DRAM Latency from the Ground Up" (SIGMETRICS 2011 lineage; extended: Lee's CMU/ETH dissertation, *Reducing DRAM Latency at Low Cost by Exploiting Heterogeneity*); companion arXiv:1604.08041.

- A cold access = tRCD + tCL + tBL. On DDR3-1.5 V-era parts that summed to ~37.5 ns **at the DRAM interface alone** — before controller, fabric, and protocol overheads that the campaign's measured ~110 ns/hop anchor includes. tRCD (~15 ns class) — wordline assertion → charge share → sense-amp amplification — is the largest single component [ACADEMIC].
- **The floor did not move:** tRCD and tRC decreased only ~30% over a decade while cost-per-bit fell ~16× [ACADEMIC, SIGMETRICS'11] — DRAM is optimized for density, not latency. Datasheet check on shipping parts: DDR3 CL9-1333 tAA ≈ 13.5 ns → DDR5-6400 CL40 tAA ≈ 12.5 ns — **essentially flat for 15 years** [MEASURED, vendor datasheets class].
- What the floor is made of: cell capacitor charge sharing into a long bitline and differential sense-amp development — a charge-transfer physics process, not a logic delay; it does not scale with the DRAM logic node [ACADEMIC].

**The measured margin (the actionable part).** The same group measured, on **115 real DRAM modules from 3 manufacturers with an FPGA platform**: timing parameters can be reduced by **17.3–54.8% at 55 °C while remaining bit-exact**; the adaptive-timing controller (AL-DRAM, HPCA 2015, arXiv:1603.08454) improved memory-intensive system performance **+14% average with zero DRAM changes** [MEASURED, FPGA + real-system]. Siblings: **DIVA** (SIGMETRICS'17, arXiv:1610.09604): design-induced variation (row position within subarray) permits **up to 35.1% read / 57.8% write latency reduction** by profiling; **TL-DRAM** (HPCA 2013, arXiv:1601.06903): bitline segmentation gives a low-latency near segment — **29.5% average access-latency reduction, 13.5% performance, −8.4% energy** [SIMULATED, in-paper]; **Charge-level-aware look-ahead partial restoration** (Wang et al., MICRO 2018, IEEE 8574549): destructive reads + partial/deferred restoration shorten tRCD — **+14.7% on an 8-core evaluation** [SIMULATED, multicore eval — single-core fraction unpriced].

**Why missed.** The DB prices the *system* hop (110 ns anchor, walk-share) and the *3D* crossing, but never opened the DRAM core itself; phase5's memory lanes went PIM/CIM; nobody staged the one literature that asks "what is DRAM latency made of and how much margin is really there."

**Single-core compliance.** Fully — timing-margin adaptation and near-segment placement are per-access properties of one thread's requests; no parallelism anywhere in the mechanism.

**Honest gain band.** This is the credible "2×-flavored" path at the *core* level: stacking timing-margin exploitation (17–55% of tRCD/tRP/tRAS) + near-segment/row-cache placement (TL-DRAM class) on a latency-optimized core (RLDRAM-class, D4S3-02) plausibly gives **~2× on the DRAM-core component** (~35–40 ns → ~20 ns) [MODEL, composed from three MEASURED components]. At system level (~110 ns/hop), the core is only part of the path, so the honest end-to-end single-core band is **1.15–1.35×** [MODEL] — real, cheap-to-claim, and far from 10×.

**Cheapest falsifier (≈1 day, no fab needed).** On any Linux x86 box with tunable DRAM timing: set CL-tRCD-tRP down in BIOS steps, run the campaign's Sattolo-corrected pointer-chase + hash-join probes pinned per D8 rules, log stable-passing minimum timings and measured hop latency. If measured system-hop gain stays <5% at the stable minimum, the in-production band collapses; if it tracks the 17–55% margin arithmetic, the MODEL band survives.

---

## 2. DISCOVERY D4S3-02 — RLDRAM/FCRAM-class: the one credible built-and-shipped ~2× core-latency path, and why it died commercially [MEASURED (vendor parts) + ACADEMIC]

**Evidence.** Fujitsu FCRAM (1999–2000s): shortened bitlines + per-bank sense amps gave random row-cycle ~**20 ns** vs ~45–50 ns commodity [MEASURED, vendor datasheets class]; Micron RLDRAM 3 (2011–2014): same mechanism, targeting ~20 ns-class random access with 30–80% die-area overhead [MEASURED, vendor; Infineon QDR/RLDRAM comparative analysis corroborates the mechanism]. Both product lines were **discontinued** (networking-linear-height niche absorbed by RLDRAM's failure: cost-per-bit and density never approached commodity; Micron wound RLDRAM down mid-2010s) [ACADEMIC, industry history — no single authoritative post-mortem found; flagged].

**Mechanism.** Shorter bitlines + more sense amps per Mbit = fewer gates loading each charge-share event = lower tRCD/tRC; exactly the physics of D4S3-01, bought with die area instead of margins. **TL-DRAM (HPCA'13) is the academic revival of the same idea** — and its near-segment is structurally the campaign's "hot region lives close to the sense amps" pattern: a *placement* lever, software-addressable in principle (page-colored allocation into the near segment).

**Single-core compliance.** Fully — per-access core latency; a single thread is exactly the buyer this memory class nominally targeted (networking lookup tables are single-stream-latency workloads).

**Honest gain band.** ~2× on the core component [MEASURED, vendor class]; end-to-end, same accounting as D4S3-01 → **1.2–1.4×** on a ~110 ns/hop chain [MODEL]. A modern re-cut (TL-DRAM-style segmentation on DDR5, or page-colored near-segment allocation on unsegmented parts exploiting row-position variation DIVA-style) is the buildable version.

**Cheapest falsifier.** Shared with D4S3-01's — page-color the campaign's hot arena into the lowest-latency DRAM rows (DIVA-class variation exists on real modules) and measure the probe; kill if <3% end-to-end.

---

## 3. DISCOVERY D4S3-03 — The candidate 2× paths that are measured negatives: AEP-class is 2–3× WORSE, CXL-LPDDR re-adds the path it was meant to remove [MEASURED]

**AEP-class (3D XPoint / Optane).** Yang et al., *"An Empirical Guide to the Behavior and Use of Scalable Persistent Memory,"* USENIX ATC 2020 (arXiv:1908.03583) + Intel's own characterization: Optane read latency ≈ **300 ns** vs ~80–100 ns DRAM — **2–3× worse**, with fine-grained random accesses and load imbalance pathologies on top [MEASURED, production hardware, multiple groups]. 3D XPoint's promised "10× lower latency than NAND" was vs NAND, not DRAM. Phase 1's "Optane tiering" exclusion now carries numbers: **the byte-addressable NVM class never was a latency play at DRAM scale.**

**CXL-LPDDR.** CXL.mem adds 150–250+ ns RT over the native path [MEASURED class, phase4 D2's 1.5–4× ruling; consistent with 2024–25 CXL latency literature]. Meanwhile the *existing* LPDDR5 memory interface itself measures **7.5 ns round-trip** and HBM3 6 ns (UCIe consortium, Hot Interconnects 2025 — D4S3-04), i.e., the interface is ~20× below the CXL tax. A CXL-attached LPDDR pool therefore cannot beat directly-attached LPDDR5 on latency by construction: the protocol stack re-adds exactly the hop the on-package form removed. **Both halves of the CXL-LPDDR candidate are measured; the combination is negative.**

**Net answer to the mission question:** of the three named candidates, **RLDRAM-class = yes (with the composed band above), AEP-class = no (2–3× worse), CXL-LPDDR = no (protocol re-adds the hop)**. The only measured ≥2× DRAM-latency path left standing is the catalogued cryo one (d4-semi2 S2-05, −4× at 77 K, system-buildable band ≥2×).

**Cheapest falsifier.** None needed beyond D4S3-01's — these are two-line inequalities from primary measurements. If a future CXL 3.x spec demonstrates sub-50 ns memory hops, re-open; nothing announced as of this sweep.

---

## 4. DISCOVERY D4S3-04 — UCIe 2.0/3.0 evolution: the protocol-stack latency guess is now a measured 3 ns, and the 3D tier targets <1 ns [VENDOR/consortium — primary slides]

**Evidence.** UCIe consortium, *"On-Package Memory with UCIe,"* Hot Interconnects 2025 (slides fetched in full, hoti.org/assets/slides/2025_08_21_day2_SessionD_UCIe_Mem.pdf); UCIe 2.0 spec (Aug 2024, adds **UCIe-3D** tier: bumpless hybrid bonding, 1–25 µm pitch, SoC-class frequency, PHY-less); per the slides "UCIe 3.0 doubles the planar data rate to 64 GT/s."

- **Measured round-trip latency of the full UCIe stack: 3 ns** — decomposed as analog PHY 1 ns + logical PHY 1 ns + flit pack/unpack 1 ns (one 2 GHz flop per interface crossing) [VENDOR, engineering breakdown].
- **Existing interfaces measured for comparison: LPDDR5 7.5 ns RT, HBM3 6 ns RT** [VENDOR, "measured"].
- Latency ladder across packaging tiers in the same table: 2D (110 µm bump) 2 ns → 2.5D (45 µm) → **3D (1 µm) <1 ns RT**, plus "<1 ns entry/exit with 85%+ power savings" for the memory-attach case.

**Why this matters to the DB.** F12a-02 carries "UCIe <2 ns PHY [VENDOR]" and a **SPECULATIVE** "protocol-stack realistic ~5–15 ns" guess. The 3 ns measured RT *upgrades that guess with a number* — and the 7.5/6 ns figures quantify what a chiplet-attached memory interface costs *today*, making the UCIe memory-attach proposal a ~2–2.5× interface-latency reduction vs LPDDR5/HBM3 PHYs. Combined with D4S-01's hybrid-bond class (0.1–0.4 ns/crossing), the chiplet path to a core-attached memory/agent die is now constant-priced at every tier.

**Single-core compliance.** Fully — attach constants for one core's memory path; no parallelism implied.

**Band.** Not a multiplier — budget constants. End-to-end effect bounded by the same accounting as D4S3-01 (interface is a small slice of the 110 ns hop): **≤1.05× end-to-end**, but it removes a *fixed tax* on any future disaggregated/core-attached design.

**Cheapest falsifier.** None beyond reading — consortium-measured on their own silicon specs; flag as vendor-measured until an academic replication exists (the Nature Electronics 2024 UCIe-3D paper, s41928-024-01126-y, is the likely independent check).

---

## 5. DISCOVERY D4S3-05 — CoWoS/EMIB-class measured latency reality: the package is nearly free; the fabric is the cost [MEASURED, third-party]

**Evidence.**
- AMD MI300A (CoWoS, CPU+GPU+HBM3 on one substrate): Chips and Cheese measured **Infinity Cache hit load-to-use latency >140 ns**, and **227 ns** to HBM without the cache [MEASURED, chlamchowder, Jan 2025]. For scale: a desktop Zen 4 L3 hit is ~50 cycles (~12 ns) [MEASURED, same source].
- Intel Xeon Max (Sapphire Rapids, HBM on EMIB): McCalpin (IXPUG/ISC'23) measured **HBM latency ≈130 ns**, ~20% above the socket's own DDR5 [MEASURED, primary analyst].

**Mechanism / finding.** The 2.5D packaging transition itself (µbump + interposer/bridge run, priced at ~2–3 ns/crossing by the catalogued µbump class) is a small term. What the measurements show is that **HBM-near-die does not buy latency**: the routed fabric, protocol, and cache-coherent network dominate — MI300A's "L3-equivalent" is 12× a desktop L3 in latency. Any campaign idea of the shape "put DRAM/HBM on package so the single core's dependent chain gets faster" is **de-rated by a measured 130–227 ns counter-example**. The real near-die latency levers remain the catalogued hybrid-bond SRAM tier (D4S-01) and cryo-DRAM (S2-05) — both attack the *hops and the core*, not the fabric.

**Single-core compliance.** Compliant — the numbers are per-access; the MI300A figures are flagged: measured on an accelerator APU whose fabric is sized for GPU traffic, so they are an *upper bound* on the fabric cost, not a clean EMIB/HBM isolation.

**Band.** A de-rating/guardrail, not a gain: it caps what "on-package HBM for one core" can claim at **1.0× (likely worse than DDR5 for a serial chain)**.

**Cheapest falsifier (½ day, hardware-available only).** Latency probe on any SPR-HBM or MI300-class box: pointer-chase L3-class and HBM-class resident sets, single thread, Sattolo permutations; compare vs same-socket DDR. Expected: HBM ≥ DDR latency at small working sets — confirming the entry.

---

## 6. DISCOVERY D4S3-06 — Mesh vs ring for ONE core's L3 access: topology is a multicore decision whose latency tail the single core pays [MEASURED, third-party + boundary]

**Evidence.**
- Ring (client Skylake, 4→10 ring stops): L3 latency grows **~11 cycles** across the ring-stop range, from **8–9 ns to just over 10 ns** [MEASURED, Chips and Cheese, "Skylake: Intel's Longest Serving Architecture," 2022].
- Mesh (Skylake-X/SP, same µarch): C&C finds the **mesh-based L3 "suffers from much higher latency"** than the ring part, which is why Intel enlarged L2 to 1 MB to insulate cores from it [MEASURED, same article]; mesh-hop cost itself is small (~1 uncore cycle/hop class) — the penalty is per-node serialization and distance to the slice, not the hop count.
- Cross-check at fabric scale: MI300A's mesh-class fabric pushes L3-equivalent to >140 ns (D4S3-05).

**Single-core reading (the point).** For one core, the L3-latency lever is **slice proximity and slice count, not topology**: a small local ring (8-slice CCX-class, ~8 ns) beats any die-wide mesh for that core's own accesses, and the worst-case mesh traversal is bandwidth machinery a single thread never uses. **Flag (single-core purity):** mesh/ring is chosen for multicore bandwidth and coherence scale; the single core is a *passenger* on that decision — so this entry is a constraint for any "big die, one core" proposal: give the one core its own local slice cluster; do not book mesh scalability as a single-core asset.

**Band.** Segment guardrail: **1.0–1.1×** available by slice-placement/locality (already partly covered by the generic NUCA catalogue entry — this entry's novelty is the *measured* ring-vs-mesh spread and the single-core placement rule), and a *negative* term (~−40% L3-latency class) if a T2 design silently assumed a die-wide mesh is latency-free.

**Cheapest falsifier.** None needed beyond the cited measurements; optional: an EV-2-style uncore-clock-relative latency probe on any mesh-based part vs a client ring part.

---

## 7. DISCOVERY D4S3-07 — Memory-controller scheduling for one thread: row-hit-first, demand-over-prefetch, writeback drain — a measured 5–20% class with a saturation caveat [ACADEMIC, in-paper simulation]

**Deconfliction note:** d3-mem2 owns *software* prefetch scheduling (Ainsworth–Jones); d12-alt2 owns PIM; neither touched the controller-scheduling literature. Catalogued FR-FCFS/TCM-class items: phase4's memory list names none of them explicitly — verified by keyword sweep — so this is a genuine open block, staged small because its honest band is small.

**Evidence and numbers.**
- Row-hit-first scheduling (FR-FCFS class: Zuravleff & Robinson, ISCA 1997; Rixner et al., "Memory Access Scheduling," ISCA 2000): order same-bank requests to hit the open row first — turns row-miss pairs (~45–60 ns) into row-hit pairs (~14 ns CL-class) [VENDOR datasheet constants; mechanism MEASURED in production DRAM for decades].
- **Prefetch-aware DRAM controller (PADC)**, Ebrahimi, Mutlu, Patt, HPCA 2009 — paper text fetched and read this session: on pointer-intensive SPEC/Olden single-core runs, ECDP + coordinated prefetcher throttling improves average performance **22.5% (16% excluding health)** and cuts bandwidth 25%, vs the original CDP losing 14% to its own prefetch-induced same-bank interference [SIMULATED, in-paper]. The interference mechanism it prices: a prefetcher that wins the row race repeatedly forces demand misses to pay tRC+tRP.
- **DRAM-aware LLC writeback** (Ebrahimi et al., CMU TR 2010-002 lineage): scheduling dirty-writeback drains to minimize write-caused row interference — **+7.1% single-core** [SIMULATED].

**Single-core compliance.** Fully — every mechanism arbitrates *one thread's own demand vs prefetch vs writeback* streams; no second core required. The literature's *headline* numbers (ATLAS/TCM-class, fairness/slowdown) are multicore — flagged: do not import them.

**Honest gain band.** On memory-bound single-thread kernels with an aggressive prefetcher or dirty data: **1.05–1.20×** [SIMULATED class / MODEL]. Composition: it attacks the same per-hop latency bottleneck as batch/prefetch levers → **max(), not product** (saturation law); its real role is protecting the campaign's measured batch gains from *prefetch-induced self-interference* in composed runs — a guardrail on the C5-style portfolios when they scale to DRAM-resident data.

**Cheapest falsifier (1 day).** On any tunable-CAM Linux box: run the Sattolo-corrected chain probe + a prefetch-friendly stream probe at matched timing settings, toggling (a) prefetcher on/off, (b) VM writeback dirty ratio; measure hop-latency distributions (EV-1). If demand-vs-prefetch row interference is <5% of hop-latency variance, close the lane as T2-negligible.

---

## 8. Amendment (append to d12-alt2 D12b-05, not a new entry): optical D2D closure re-confirmed by the 2025 modeling literature

The mission asked me to measure against d12-alt2's 10 ns optical finding. Checked: the 2025 3D electronic-photonic interconnect proposal (EPIC, arXiv:2510.03943) — whose *goal* is optical interconnect — still assigns **short-reach low-latency communication to electrical TSVs/2.5D copper** and uses photonics only for bandwidth density (>10 TB/s/mm²) and reach; independent modeling puts the optics-beats-copper crossover at **~2.5–15 mm reach** depending on channel loss (latency-aware interconnect FoM line, secondary). Both confirm D12b-05's inequality from the pro-optics side: at any distance a single core's memory path spans (<5 mm), copper UCIe-class wins latency outright; the 10 ns chiplet constant was never the relevant comparison — the <2 ns–3 ns UCIe constants (D4S3-04) are. **No further search spend on optical-for-single-core-latency is warranted.**

---

## 9. Dropped / unverifiable threads (per rules)

- **TRUSS (Ahmed et al., HPCA 2019, heterogeneous timing requirements):** paper exists but its exact headline percentages could not be verified from primary text within budget (two fetch paths failed; secondary echoes unreliable). Dropped as a *number*; the class it represents is fully covered by the verified AL-DRAM/DIVA/TL-DRAM entries (D4S3-01).
- **"SARP 2.6×"** — the 2.6× figure circulating for SARP could not be tied to a primary; the verifiable SARP-family numbers are refresh-parallelization class (3.3–18.6%, throughput-shaped). Dropped.
- **EMIB per-crossing ns from Intel** — no primary ns figure published (consistent with d4-semi1's §6 drop for Foveros); the McCalpin 130 ns system number is the honest EMIB-class anchor.
- **RLDRAM discontinuation post-mortem** — no authoritative primary found (product-line history reconstructed from vendor availability + industry coverage); flagged [ACADEMIC, weak].
- **"Same-bank interference" for a lone thread without prefetcher/writeback pressure** — no measured literature found (the interference term needs ≥2 request streams; a pure serial chain generates one). Logged as a boundary note inside D4S3-07 rather than an entry.
- **UCIe 3.0 formal spec release date/contents** beyond the slides' "doubles to 64 GT/s" claim — spec not yet public; quoted only from the consortium's own slides.

## 10. Search log (10 successful web searches; 2 × 429 retried after 45–60 s; 6 primary fetches)

1. DRAM latency anatomy (Lee SIGMETRICS'10/11 lineage) → TL-DRAM/AL-DRAM/DIVA source set
2. TL-DRAM / DIVA percentages → 29.5% / 35.1–57.8% confirmed via publisher + arXiv
3. "DRAM latency from the ground up" component breakdown → tRCD ~15 ns; 37.5 ns interface total; tRC −30%/decade
4. [429 → backoff] SALP/SARP numbers → SALP-1/2/MASA 7/13/17% single-core [SIMULATED]; SARP-family refresh-parallel
5. arXiv API fetches: AL-DRAM (1603.08454 — 17.3–54.8% timing margin, +14% system), TL-DRAM (1601.06903), "Exploiting Heterogeneity" (1604.08041)
6. TRUSS HPCA'19 percentages → unverified (dropped)
7. RLDRAM3/FCRAM specs → ~20 ns-class tRC, 30–80% area overhead, discontinued
8. Optane measured latency → ~300 ns (ATC'20 lineage)
9. UCIe 2.0/3D + measured link latency → HotI'25 slides fetched: 3 ns RT breakdown; LPDDR5 7.5 / HBM3 6 ns
10. MI300A / SPR HBM latency → C&C article fetched (>140 ns IC, 227 ns HBM); McCalpin ≈130 ns
11. [429 → backoff] PADC single-core → HPCA'09 PDF fetched: 22.5% (16% w/o health) single-core
12. Mesh vs ring → C&C Skylake article fetched (ring <10 ns, +11 cycles scaling; mesh "much higher latency")
13. Optical D2D 2025 → EPIC arXiv:2510.03943 abstract; crossover 2.5–15 mm modeling

## 11. Single-core purity audit

- D4S3-01/02 (DRAM floor, timing margins, near-segment): pure — per-access properties of one thread's stream; page-coloring placement is a single-process OS action.
- D4S3-03 (AEP/CXL negatives): pure (negatives).
- D4S3-04 (UCIe): constants; pure.
- D4S3-05 (CoWoS/EMIB): measured on server/accelerator parts; flagged — MI300A fabric numbers are an upper bound; the *conclusion* is per-core (one thread's chain).
- D4S3-06 (mesh/ring): topology choice is a multicore decision — the entry's content is exactly the single-core *passenger tax*; flagged inline.
- D4S3-07 (controller scheduling): the *literature* is multicore-first; only the single-core-verifiable subset (PADC single-core runs, writeback drain, row-hit ordering of one thread's own streams) is staged; ATLAS/TCM-class fairness numbers explicitly excluded.
- Nothing here requires a second core, GPU, or accelerator to function.

## 12. Composition-law notes for the synthesizer

- **Latency-reduction levers on the same hop are max(), not product:** timing margins (D4S3-01) × near-segment (D4S3-02) × controller scheduling (D4S3-07) all shorten/reorder the *same* DRAM access → compose sub-additively; the composed ~2× core-level band in D4S3-01 already assumes stacking.
- **Budget constants are additive per hop:** UCIe RT (D4S3-04), hybrid-bond crossing (D4S-01), µbump (F12a-02) attach to *different* hops of a chiplet design — sum per-path, then re-measure composed per D7.
- **D4S3-05 and D4S3-06 are guardrails** (de-ratings), like CBMM (D8-OS-4): they subtract from any T2 arithmetic that booked on-package HBM or die-wide mesh as latency-neutral or latency-positive for one core.
- The DRAM floor entries give the campaign its cleanest hardware answer to the serial-chain endgame: after batch/representation levers do their measured work, the residual ~110 ns/hop chain can be shortened ~1.15–1.35× by DRAM-core means [MODEL], ~2×+ more only via the catalogued cryo path (S2-05).

---

## 13. TOP-3 strongest findings

1. **D4S3-01 — the DRAM latency floor is measured, not folklore:** activation+sense-amp physics holds tAA ~flat for 15 years [MEASURED, datasheets; SIGMETRICS'11], but 115 real modules carry a verified **17.3–54.8% bit-exact timing margin** (AL-DRAM, HPCA'15, +14% system) with DIVA/TL-DRAM placement adding more — the only credible RLDRAM-class ~2× core-latency path, honest end-to-end 1.15–1.35× [MODEL], falsifiable in one day on a tunable-timing box.
2. **D4S3-04 — UCIe's SPECULATIVE protocol-stack guess is now a measured constant:** 3 ns full-stack round trip (1+1+1 ns, consortium-measured) vs **LPDDR5 7.5 ns / HBM3 6 ns existing interfaces** [VENDOR, measured], with the UCIe-3D tier targeting <1 ns — it upgrades F12a-02 and completes the attach-budget ladder (M3D 40 ps → hybrid 0.1–0.4 ns → UCIe-3D <1 ns → UCIe 2D 2–3 ns → CXL 150–250 ns).
3. **D4S3-03 + D4S3-05 — two measured negatives that close expensive lanes:** Optane/3D-XPoint is 2–3× *worse* than DRAM (~300 ns, ATC'20) and CXL-LPDDR re-adds the very hop it removes; and on-package HBM through EMIB/CoWoS measured **130–227 ns** for one thread's chain (McCalpin; C&C MI300A) — "DRAM near the die" is not a latency lever at fabric scale; the near-die levers remain the hybrid-bond SRAM tier and cryo-DRAM already catalogued.
