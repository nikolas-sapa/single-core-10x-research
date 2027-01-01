# d4-semi5 — Wave 5: on-die memory-technology substitution (eDRAM/LLC), fuse/antifuse/OTP post-silicon tuning, redundancy/repair economics, and resonant clocking priced

**Division:** Semiconductor physics · **Worker:** d4-semi5 (Phase 6, wave 5, worker 5/6 of the d4 lane)
**Date:** 2027-01-01 (session clock)
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Write scope:** this file only (STAGED for the phase-6 DB editor — do not merge from here). No git commands run; no other file touched.

---

## What I read (per rules, before any search)

- `AGENTS.md` (106 lines) — evidence-labeling, single-core purity, T1/T2/T3 separation rules.
- `FINDINGS_MAP.md` (101 lines) — full read; note that the pending "retro-audit of 7-cpu latencies" applies to two anchors I use below (flagged inline).
- `phase5/NOVELTY_DB.md` (2,422 lines) — full heading sweep + targeted reads: F12a (alternative computing: FPGA overlays, in-SRAM CIM, subthreshold, 3D wire anchors, UCIe), f12a §3 NTV negative, s3 Elbrus, F2a/F7a/F8a/F11a sections; keyword sweep `edram|resonant|fuse|antifuse|redundancy|repair|OTP` — **zero relevant hits**.
- `phase6/NOVELTY_DB.md` (3,046 lines, waves 1–4 merged, 323 entries) — full read of the ledger, all four Division-4 sections (D4S-01..04, D4S2-1..6, D4S3-01..07, D4S4-1..6), the composition-law notes, and the wave-2/3/4 deconfliction tables; same keyword sweep across the whole file — **zero relevant hits** (the only hit anywhere in the repo for "resonant" is phase4's one-line *name* in the physical list, never priced; d4-semi4 explicitly deferred it to me).
- **Sibling reports of my division, read in full:** `phase6/d4-semi1.md` (hybrid-bond/CFET lane), `d4-semi2.md` (stacked-SRAM/BSPDN/cryo/microfluidics), `d4-semi3.md` (DRAM latency floor/interconnect/controller scheduling), `d4-semi4.md` (power delivery/boost/adaptive clocking).
- Wave-5 sibling reports that exist (`d1-front5`, `d2-exec5`, `d6-algo5`, `d7-data5`, `d8-os5`, `d9-hist5`, `d10-xdom5`, `d11-auto4`, `d12-alt5`): checked for lane collisions via the same keyword sweep — their "fuse/antifuse" grep hits are false positives (`taskpolicy`, "refuse-the-expensive-semantics"). No collision.
- Compendium rows adjacent to my lane: T7 (IVR — one line, no numbers), T8 (cooling), C2 (3D cache) — checked for contradiction.

**Method:** 12 successful web searches (1 HTTP 429, retried once after a 45 s backoff, per house rules) + 6 primary-source fetches and full-text reads: Chun et al. ISSCC 2011 gain-cell eDRAM PDF (UMN mirror), Chan/Shepard/Restle JSSC 2005 resonant clock PDF (Columbia mirror), Ramadan Intel Technology Journal Q4'97 redundancy-yield-model PDF (smtnet mirror), Rizzolo et al. IBM JRD 51(1/2) 2007 eFUSE PDF (bitsavers), Rajwar et al. IEEE Micro 2014 Haswell PDF, Chips and Cheese Broadwell-eDRAM article full text, Real World Tech IEDM 2010 page 3 (Kanter, IBM 32 nm eDRAM), HPCA 2013 L3C technology-comparison PDF (UMD), UCIe/POWER9/POWER10/POWER7+ verification searches. Citation chains followed both directions (ISSCC'11 UMN → Barth ISSCC'10 POWER7 macro → Kanter IEDM'10 32 nm scaling; Rizzolo'07 → eFUSE lineage → POWER7+ JRD'13; JSSC'05 resonant → 90 nm chip). Every unverifiable thread dropped (§7).

---

## Deconfliction — what I checked and will NOT re-log

| Item | Where | My treatment |
|---|---|---|
| Hybrid-bond crossing latency 0.1–0.4 ns; capacitance ladder; Bow +40%; CFET ruling | d4-semi1 D4S-01..04 | Not touched — my lane is on-die memory tech + fuse/repair + clock network |
| Stacked-SRAM dual cost (+20% L3 latency AND −6…−16% clock); L2-in-3D; Clearwater Forest; BSPDN; cold CMOS incl. cryo-SRAM margins; microfluidics | d4-semi2 S2-01..06 | Not touched; cross-linked where eDRAM competes with stacked SRAM (§1) |
| DRAM latency anatomy (tRCD floor, 17–55% timing margin, TL-DRAM near-segment, DIVA); RLDRAM/FCRAM; Optane/CXL negatives; UCIe 3 ns; HBM-on-package 130–227 ns; controller scheduling | d4-semi3 D4S3-01..07 | Not touched; D4S3-01 owns *main-memory* DRAM, I own *embedded/on-die* DRAM — adjacent but distinct literatures (they cite no eDRAM papers, I cite no AL-DRAM/DIVA papers) |
| FIVR/DLVR burst budget; droop guardband + adaptive clocking (DVM/ACD); single-core sustained boost; TVB; boost ramp latency | d4-semi4 D4S4-01..06 | The guardband family: my fuse-tuning frequency channel and resonant-clocking headroom compose **max()** against it (booked inline) |
| Vertical-wire anchors (MIV 40 ps / TSV 720 ps / X3D +2.35 ns / UCIe <2 ns) | phase5 F12a-02 | Constants cited, not re-derived |
| In-SRAM digital CIM macros, 3D SRAM-CIM tier, FPGA overlays | phase5 f12a §1–2 | SRAM-*compute* lane; eDRAM-as-*capacity* is a different substitution |
| Prefetcher classes, IMPICA, AMU, Hermes, huge pages, NUCA generic | phase4 memory list | Not touched |
| Resonant clocking | phase4 physical list (**name only, never priced**) | Priced here for the first time — mission-assigned |
| eDRAM, gain cells, eFUSE/antifuse/OTP, memory redundancy/repair, ECC-as-repair, body biasing | **nowhere in any DB** (keyword-verified) | This report's five entries |

**Saturated-space check (rule 9):** after waves 1–4 the d4 lane had covered 3D stacking/packaging, the DRAM core floor, power delivery, and the boost/guardband stack. The genuinely uncatalogued mechanism classes remaining in semiconductor physics were exactly the mission's four — on-die memory-technology substitution, post-silicon tuning hardware, memory-repair economics, and clock-network energy recovery. All four are staged below. I also name the nearest still-unexplored adjacent space at the end (§8).

---

## 1. DISCOVERY D4S5-1 — eDRAM as last-level cache: a 15-year shipping substitution, measured at every level, never catalogued [MEASURED, shipping + third-party]

**Evidence, macro level (primary).** Kanter, *IEDM 2010 Process Technology Update* (Real World Tech, Feb 2011 — first-hand conference report of IBM's 32 nm eDRAM paper, IEDM session 27.5), anchored on Barth et al., *"A 45 nm SOI Embedded DRAM Macro for the POWER7 32 MB On-Chip L3 Cache,"* ISSCC 2010 / JSSC 46(1) 2011:

- POWER7 45 nm SOI eDRAM macro: **1.35 ns access / 1.7 ns cycle at 1.05 V**; 32 nm generation: **1.5 ns access / 2.0 ns cycle at 1.0 V**; cell 0.0672 µm² (45 nm) → **0.0394 µm² (32 nm)**. [MEASURED]
- Density vs SRAM **at the same node ≈ 2×** (IBM 45 nm eDRAM ≈ Intel 32 nm SRAM density); array-level 2–4×; cell 4–6× smaller. [MEASURED, cross-vendor array comparison]
- Leakage: eDRAM arrays substantially lower standby; **2–3 orders of magnitude better soft-error rate** than 6T SRAM. [MEASURED, vendor]
- The cost: **40 µs guaranteed retention at 85 °C** (refresh), deep-trench process steps (cost/yield impact — "the costs are clearly enough of an issue that AMD has forgone using eDRAM"), and macro access "substantially slower than SRAM" — eDRAM cannot reach sub-ns SRAM-class access. [MEASURED/ACADEMIC]
- **The mechanism that makes it a latency-neutral-or-better LLC:** at 8–100 MB array scale, access latency is wire-dominated; a 4–6× smaller cell shortens word/bitlines and the array perimeter. Kanter's report states the design intent explicitly: eDRAM suits "large arrays (e.g. a last level cache), since it cannot scale down to the sub-nanosecond times required for high performance SRAMs" — the substitution is for the LLC tier, not L1/L2. [ACADEMIC]

**Evidence, system level (third-party, shipping).**
- **POWER8 (22 nm SOI, 2014): 96 MB eDRAM L3, load-to-use 6.86 ns** [third-party, 7-cpu.com — ρ-trap retro-audit pending per FINDINGS_MAP; flag: this is *faster than most contemporaneous SRAM L3s* at any comparable size]. POWER9: **~37 cycles local L3** [same source, same flag]. POWER10 (7 nm, 2020): **120 MB L3 eDRAM** [VENDOR, Redbooks/Wikipedia].
- Every IBM server core from POWER7 (2008) to POWER10 (2020) — z-series included (z196 24 MB → z14 128 MB on-die + 672 MB off-die eDRAM L4) — shipped eDRAM LLCs. A 15-year unbroken production record of the substitution, absent from all 323 DB entries. [PROVEN-shipped, VENDOR]
- **Intel Crystal Well (Haswell/Broadwell, 22 nm eDRAM die, 128 MB L4):** IEEE Micro 2014 (Intel authors): 102 GB/s peak, victim cache, tags in SRAM on the CPU die, 1 KB superline tags, OPIO on-package link. Chips and Cheese (Nov 2024) measured on Broadwell: **eDRAM L4 load-to-use 36.6 ns (~139 cycles @ 3.8 GHz) vs L3 10.4 ns vs DRAM 64.3 ns** — the eDRAM tier is **0.57× of DRAM latency**; most of the 36.6 ns is the OPIO/fabric hop, not the eDRAM core. [MEASURED, third-party]
- **The single-core existence proof C&C surfaced:** estimated **>84% L4 hit rate on SPEC 520.omnetpp let Broadwell+eDRAM beat the newer, higher-clocked Skylake** on that workload — a pointer-heavy kernel exactly of the campaign's serial-chain class. [MEASURED, third-party]
- **Latency under load (the property that matters for composed portfolios):** Intel measured the eDRAM cache keeping near-flat latency up to ~99% bandwidth efficiency, while DRAM latency passed **101 ns at 85% utilization**; C&C replicated the shape. A single core cannot saturate the ~50 GB/s measured OPIO/eDRAM bandwidth — the "bandwidth doesn't scale with core count" drawback is a *multicore* defect and a *single-core non-issue* (all of it is one core's). [MEASURED]

**Evidence, simulation cross-check.** HPCA 2013 (UMD/Jacob group), *Technology Comparison for Large Last-Level Caches: Low-Leakage SRAM, Low Write-Energy STT-RAM, and Refresh-Optimized eDRAM*: at **equal capacity**, eDRAM LLC execution time is within ~1–5% of SRAM (their Fig. 8, SPEC-class, normalized) while cutting LLC energy 36% vs SRAM; refresh is the dominant eDRAM power term, and their deadline-prediction refresh scheme cuts refresh power 48% at **+1.2% execution time**; naive no-refresh loses 26% performance. [SIMULATED, in-paper]

**Why missed.** The DB's memory lanes went to main-memory DRAM (d4-semi3), PIM/CIM (d12-alt2), and SRAM-CIM/3D (f12a, d4-semi2). "What is the LLC made of" — the oldest successful technology substitution in cache history — fell between "memory hierarchy" and "device physics" vocabularies, exactly like the capacitance-ladder gap d4-semi1 documented.

**Single-core compliance.** Fully — capacity, latency-under-load, and SER all accrue per-access to one thread's requests; the one structural drawback (fixed per-die eDRAM bandwidth) binds only at high core counts.

**Honest gain band.** At equal die area: 2–4× more LLC [MEASURED, density]. Equal-capacity latency: ~1.0× (within a few %) [SIMULATED + MEASURED system anchors]. End-to-end single-core on cache-resident-bound kernels: the closest measured analog is 3D V-Cache's +10–20% (SRAM, 3× capacity) — an eDRAM path buys the same capacity more cheaply and without the stacked-SRAM voltage cap (d4-semi2 S2-01's −6…−16% clock tax does not apply: eDRAM sits in the same die's V-F envelope), so **1.1–1.4× on cache-bound T2 kernels** [MODEL, anchored by two measured capacity analogs]. Composition: attacks the *residency* bottleneck — interacts with composition law C3 (batch-k multiplies the residency requirement k×): a 2–4× denser LLC extends the regime where batch-class levers still compose. NOT additive with X3D-class capacity (same bottleneck, max()).

**Cheapest falsifier (½–1 day, historical parts).** Broadwell-with-eDRAM vs Skylake/Skylake-X at matched frequency: Sattolo-corrected pointer-chase across 16/32/64/128 MB working sets (single thread). Kill if the eDRAM-tier hop exceeds 1.3× the SRAM-L3 hop at equal resident size, or if the 520.omnetpp-class win does not reproduce on any latency-bound SPEC subset. Parts are commodity on the used market.

---

## 2. DISCOVERY D4S5-2 — Gain-cell eDRAM: the logic-process (no-extra-masks) cache tier, measured at 2 GHz random cycle [MEASURED, test chips]

**Evidence.**
- Somasekhar et al. (Intel), *"A 2 GHz 2 Mb 2T Gain-Cell Memory Macro with 128 GB/s Bandwidth in a 65 nm Logic Process,"* ISSCC 2008: **2 GHz random cycle in a plain logic process, no deep trench**. [MEASURED, test chip]
- Chun, Zhang, Jain, Kim (U. Minnesota), *"A 700 MHz 2T1C Embedded DRAM Macro in a Generic Logic Process with No Boosted Supplies,"* ISSCC 2011 (full PDF fetched and read this session): 2T1C gain cell with couple-up read / couple-down write on **regular thin-oxide devices — no boosted supplies, no thick-oxide access transistors, no extra masks**; measured **1.4 ns (714 MHz) random cycle, 500 µs retention** (after repair), **147.1 µA/Mb static including refresh vs 307.5 µA/Mb for 6T SRAM at data-retention voltage**; ~2× bit-cell density vs 6T SRAM; measured 5× retention difference 25 °C → 85 °C; 99.9-percentile retention 110 µs for the earlier asymmetric 2T cell (VLSI 2010). [MEASURED, test chips]
- Companion lineage: Ikeda et al. VLSI 2000 (2T1C cell), the entire UVA-Calhoun / Minnesota gain-cell literature. [ACADEMIC]

**Mechanism.** A 2-transistor (write transistor + read transistor) cell with a storage node: decoupled read/write paths, **non-destructive read** (no write-back needed on reads — halves array energy vs 1T1C), no boosted supplies so it builds in any logic process. Retention (100–500 µs) is far below 1T1C trench eDRAM (40 µs *guaranteed at 85 °C* vs gain-cell 110–500 µs typical at 25 °C — comparable orders), and refresh can be largely implicit: a line read/written within its retention window never needs an explicit refresh. At LLC access rates, explicit refresh duty is ~0.1–1%. [MEASURED device numbers / MODEL duty arithmetic]

**Why missed.** Waves 1–4 staged SRAM-CIM (compute-in-memory) and stacked SRAM (capacity-in-3D), and d4-semi1 recorded Kanter's "AMD forgoes eDRAM because of deep-trench cost" — but nobody staged the class that removes exactly that blocker: gain cells need **zero process additions**, making an eDRAM-class cache tier available on any foundry node (including the FDSOI/FinFET nodes a hypothetical core would tape out on). The 2 GHz/65 nm 2008 datapoint also falsifies any "eDRAM is too slow for on-die caches" folk inference from the Intel L4's 36.6 ns — that number was the OPIO hop, not the memory core (D4S5-1).

**Single-core compliance.** Fully — a denser on-die tier for one core's working set. Nothing parallel anywhere.

**Honest gain band.** Not shipping in any LLC today (the shipping record is trench-class, D4S5-1) — **T2-research class**: a same-area ~2× capacity tier at L2-class latency with ~2× worse-than-SRAM macro access [MEASURED macro, capacity MODEL]. In a portfolio it is an alternative realization of D4S5-1's residency channel, not additive with it (max()).

**Cheapest falsifier (≈1 day, simulation).** Reuse-interval census on the campaign's own kernels (chase/hash-join/BFS probes): measure the fraction of LLC lines re-referenced within a 110–500 µs window (implicit-refresh coverage). If <80% on the T2 kernels, explicit-refresh duty and its latency interference break the "free refresh" assumption; if >95%, the gain-cell tier's refresh cost is negligible and the capacity band stands. No silicon needed.

---

## 3. DISCOVERY D4S5-3 — eFUSE/antifuse/OTP post-silicon tuning: measured repair-recovery numbers exist, the frequency-tuning channel is real but un-isolated [MEASURED, vendor primary + ACADEMIC]

**Evidence, repair and in-field repair (primary, full PDF read).** Rizzolo, Foote, Crafts et al., *"IBM System z9 eFUSE applications and methodology,"* IBM J. Res. & Dev. 51(1/2), 2007:
- eFUSE = electromigration-blown silicide link (no physical rupture), blown by over-voltage under logic control — **blowable at every test stage and in the field**, by code, with no laser ablation risk to neighbors; substantially smaller than laser fuses and scaling with the process. [MEASURED, shipping]
- **~20% of all burn-in fails were recovered by eFUSE array repair**; **10–12% of System z9 MCM line returns were repaired by eFUSEs** (uncap/recap cycle eliminated). [MEASURED, production]
- **CAM fault tolerance without redundancy elements:** single-cell fails in a no-redundancy CAM (which previously killed at least one of two cores per chip) were tolerated by per-quadrant MISR signatures + eFUSE-tagged quadrant masking — 17 valid "good" signatures per core, chips re-sorted instead of scrapped. [MEASURED, production]
- eFUSE application list beyond repair: electronic chip ID, speed sort ("sort, PSRO, and flush delay from eFUSES"), repair tables applied at IML. [VENDOR, primary]
- Modern OTP continuity: eMemory NeoFuse OTP + Siemens Tessent MemoryBIST SRAM repair flows shipping on 22/16 nm-class foundry platforms; repair-signature storage at AI-die scale is pushing eFUSE→antifuse-OTP (MBISR literature). [VENDOR]

**Evidence, frequency tuning (ACADEMIC, un-isolated — flagged).** IBM POWER7+ (IBM J. Res. & Dev. 57(6), 2013, "design for higher frequency at fixed power"): post-silicon hardware-tuning methodology against process variability, with power-frequency-limited-yield (PFLY) models correlated to hardware; the processor's **single-cycle pulse-shaped critical-path monitor calibrates to within 2% of cycle time at 10 mV/bit** (ISLPED 2013), and POWER7+ delivered **+15–25% frequency at the same power** over POWER7. The eFUSE-per-die tuning share of that 15–25% is **not isolated in any public source** — the honest statement is: post-silicon per-die tuning (fuses + CPM-calibrated characterization) is a *documented production mechanism* for recovering frequency that process variability and worst-case guardbands leave on the table, and it is per-core/per-die addressable. [ACADEMIC]

**Adjacent sub-clause (runtime sibling, one number):** UTBB FDSOI forward body bias (CEA-Leti/ST, DATE 2013): at 0.6 V, 600 mV FBB lifted frequency **550 → 800 MHz (+45%) at iso-power** — device-Vt tuning as the "soft" version of what fuses hard-code per die; gain shrinks in the boost-region V/F where dF/dV is flattest. Not in any DB (d4-semi4's keyword sweep did not cover body bias). [MEASURED, test chip]

**Why missed.** All 323 DB entries treat silicon as fixed at tape-out. The post-silicon layer — where per-die frequency, per-array repair, and SKU segmentation are actually decided — was never opened, despite it being the layer that decides how much of the catalogued frequency wall's margin each individual die gives back.

**Single-core compliance.** Fully — repairs and frequency tuning are per-die/per-core; nothing needs a second processor. **Purity flag:** the frequency-tuning channel attacks the same Vmin-guardband bottleneck as d4-semi4's guardband family (BSPDN D4S2-4 / adaptive clocking D4S4-02 / Bow D4S-03) ⇒ **max(), never product**; a tuned die cannot book the same guardband twice.

**Honest gain band.** Yield/recovery: the measured 20%-of-burn-in-fails and 10–12%-of-MCM-returns numbers [MEASURED] — this is what buys D4S5-4's larger caches. Frequency: bounded by the guardband family's **1.05–1.10×** [MODEL, same bottleneck]; the +45% FBB figure applies only at low-Vdd operating points, not the campaign's boost regime [ACADEMIC].

**Cheapest falsifier (½ day, literature).** The claims are vendor-primary. The campaign-side implication to falsify is the size of the recoverable frequency fraction: pull POWER7+ JRD'13 PFLY tables (or any published per-die frequency-distribution histogram, e.g., in isscc sort-ring figures); if the inter-die frequency spread at fixed power is <5% on modern parts, per-die post-silicon tuning has <5% to give and the channel collapses into D4S4's guardband entries.

---

## 4. DISCOVERY D4S5-4 — Redundancy/repair economics: measured yield multipliers are what let caches be larger at equal yield [MEASURED, Intel production + MODEL arithmetic]

**Evidence (primary, full PDF read).** N. H. Ramadan (Intel, Hillsboro), *"Redundancy Yield Model for SRAMs,"* Intel Technology Journal Q4 1997: block-redundancy yield model (Poisson and gamma/correlated-defect formulations; spares replace whole subarrays, repair data fuse-programmed), **validated against three Intel products across two process generations** with measured improvement-factor curves: the yield multiplier **M = good-die-after-redundancy / good-die-before** rises from ~1.5× at ~60% initial yield to **~4.5–7× at low initial yield** (their Figs. 2–4; simple/cumulative models bracket the measured data from below/above). [MEASURED, production]

**The arithmetic that connects it to cache size** [MODEL, Poisson over the paper's verified formula Y = 1/(1+AD/n)^n]: at D = 0.05 defects/cm², adding 100 mm² of LLC area alone multiplies die-failure probability by e^{−0.5} ≈ 0.61 (i.e., ~39% of the marginal dies are lost to the cache alone); one spare subarray per block recovers the majority of random-defect losses (the paper's measured M). Repair converts the LLC's area-yield cost from exponential to a small spares-area constant: measured spare overheads of **1.23% for a single wordline repair per 128 wordlines** [MEASURED, Chun ISSCC'11 gain-cell array; same figure class in SRAM BISR literature]. Product-level confirmation of the same economics: Xeon Bronze SKU 3204 ships 8.25 MB L3 vs 30+ MB on Gold from the same silicon family — defective cache area harvested into lower SKUs instead of scrapped [VENDOR, spec tables]; AMD ships dies with whole CCXs disabled.

**Why missed.** The DBs treat cache capacity as a floorplanning decision and never open yield; meanwhile every shipping >32 MB cache in history (POWER eDRAM line, X3D, Xeon LLCs) rests on this layer. It is the reason the campaign's capacity-channel numbers (X3D +10–20%, eDRAM LLC) are real products and not paper designs.

**Single-core compliance.** Fully — yield economics determines how much cache one core can get at a fixed cost. No parallelism.

**Honest gain band.** 0× direct — an **enabler**: it prices the implementation cost of D4S5-1/D4S5-2's capacity bands (spares + fuse area ≈ low single-digit % of array) and de-risks them to "shipping-proven economics." Its falsifiable content is the claim "bigger caches need repair to ship" — the measured M curve is the evidence.

**Cheapest falsifier (½ day).** Recompute M from published modern defect densities (D0 ≈ 0.01–0.1/cm²) over LLC-scale areas with 1-spare-per-block redundancy; if M < 1.2 at realistic initial yields, the "repair enables larger caches" channel is marginal and D4S5-1's capacity band must carry the full unmitigated yield cost (which still leaves it standing, just thinner).

---

## 5. DISCOVERY D4S5-5 — Resonant clocking measured: 20–77% of clock-network power, and the mission's question answers "power only" [MEASURED, two test chips]

**Evidence (primary, full PDF read).** S. C. Chan, K. L. Shepard (Columbia), P. J. Restle (IBM Watson), *"Uniform-Phase Uniform-Amplitude Resonant-Load Global Clock Distributions,"* IEEE JSSC 40(1), 2005 — resonant clock grid + on-chip spiral inductors, measured on **two test chips (0.18 µm and 90 nm, 4.6 GHz target)**:
- Iso-buffer-strength comparison: **~20% less sector-buffer power** (Q = 1.6 measured ⇒ ~20% of clock energy recycled per cycle). [MEASURED]
- Fair comparison (smallest full-rail/low-jitter buffers: 88 µm resonant vs 1400 µm non-resonant): **>77% clock-sector power savings**. [MEASURED]
- 90 nm chip at 4.6 GHz: **35% lower driver current** (~20% energy-recycled + 15% smaller load). [MEASURED]
- **Jitter: the resonant sector rejects power-supply-noise-induced jitter measurably better** and full-swing operation is reachable with 16× smaller buffers. [MEASURED]
- **The property that settles the mission question:** below the resonance frequency the resonant network draws **~10× more** current than the non-resonant one (measured, 90 nm chip); the paper states resonance must sit at the lowest operating frequency, with switchable inductors to disable it otherwise. [MEASURED]

**Answer to the mission question.** A clock network is ~25–40% of core power at high frequency; a 20–35% (best-case ~77%-of-sector) clock-power saving is worth ~5–12% of *total core power* — a thermal/PDN-headroom term, i.e., the catalogued frequency-wall channel, **max() with the entire d4-semi4 guardband family**, never a latency mechanism. The measured jitter improvement tightens the usable cycle-time budget only at the ~1% level [MODEL]. And the fixed-resonance operating point is actively **hostile to the single-core boost pattern**: a core that changes frequency per phase (D4S4-05's ramp class, DVFS) either wastes the resonance or needs switchable inductors. **Verdict: power-only; no direct single-thread latency translation. 1.00× latency; ≤1.01–1.03× sustained-frequency-equivalent via headroom [MODEL], inside the wall.**

**Why it still earns an entry.** Phase 4 carried "resonant clocking" as an unpriced name; every later worker deferred it. Now it is priced, sourced, and closed — a negative/boundary entry that prevents a future worker from booking it as a latency lever.

**Single-core compliance.** Compliant but flag: the technique is clock-*network* machinery whose economics are best at large grids (multicore-scale networks); for a single core the clock tree is small and the absolute savings shrink. The 4.6 GHz measurement is a global-grid test chip, not a single-core product.

**Cheapest falsifier.** None needed — the measured figures settle it; the only open branch is whether any shipping part has used resonant clocking (none found; IBM's demos ended at test chips — same "demonstrated vs shipped" gap d4-semi1 documented for hybrid bonding).

---

## 6. Composition-law notes for the synthesizer

- **D4S5-1 (eDRAM LLC) and D4S5-2 (gain-cell tier) are alternative realizations of one bottleneck** (on-die capacity at LLC-class latency) ⇒ **max()**, not product. Both attack *residency* — they compose with C3's law (batch-k raises the residency requirement) as a *relaxation* of that law's wall, to be re-measured composed.
- **D4S5-3's frequency channel and D4S5-5's headroom channel both feed the d4-semi4 guardband family** ⇒ max(); the division now has five members of that family (BSPDN, adaptive clocking, Bow, post-silicon fuse tuning, resonant-clock headroom) — one booking, at most ~1.05–1.10× sustained each in their best measured forms, all inside the catalogued wall.
- **D4S5-4 is an enabler** (yield economics), like D4S4-06 (DLVRs); it carries no × but de-risks the capacity channel to shipping-proven.
- **D4S5-5 is a negative/boundary** (power-only): it should be booked the way d4-semi3 booked on-package HBM — a guardrail against future double-counting.
- Net new hardware the campaign can book from this wave: **an on-die 2–4× denser LLC tier (measured shipping for 15 years, voltage-cap-free vs X3D) worth 1.1–1.4× on cache-bound kernels** — the first capacity lever in the DB that does not carry the stacked-SRAM frequency tax.

---

## 7. Dropped / unverifiable threads (per rules)

- **"The 29%/36% IPC gain for eDRAM LLCs"** surfaced in a search snippet for the HPCA'13 comparison — the 36% number in the actual paper is *energy*, not IPC; no 29% IPC claim found in the primary. Dropped; only the paper's verified energy/execution-time figures are staged.
- **POWER7 eDRAM L3 redundancy specifics** (spare-row counts in the shipping 32 MB L3) — the JSSC/ISSCC POWER7 macro paper was not retrievable in full this session; only the UMN paper's 1.23% repair-overhead figure is verified. Dropped as unverified detail.
- **Isolated eFUSE→frequency recovery percent** (POWER7+/zEC12/z13/z14/z15): no public source isolates it; staged as mechanism-credible, un-isolated, inside D4S5-3 with the honest label. The 15–25% POWER7+ uplift is *total*, and is not booked.
- **"eFUSE invented by IBM ~1997 patent (Narayan/Scheuerlein)"** — mechanism and lineage corroborated by the JRD paper's references, but the specific patent numbers were not pulled this session. Dropped as citation; the JRD 2007 paper is the anchor.
- **Intel's early-2000s resonant-clock research and later industrial adoptions** — no shipping-product evidence found; resonant clocking remains test-chip-class (consistent with D4S5-5's verdict).
- **GlobalFoundries 22FDX eDRAM "2.5 ns" figure** — appears in secondary/legacy pages without a primary I could retrieve; the verified gain-cell anchors (ISSCC'08/'11) carry the logic-process eDRAM story instead. Dropped.
- **POWER9 53 MB vs 120 MB L3 confusion across sources** — staged only the 7-cpu 37-cycle figure with the pending-retro-audit flag and the POWER10 120 MB vendor figure; avoided an intermediate POWER9 capacity claim.

## 8. Single-core purity audit

- D4S5-1: pure — per-access latency/capacity; the eDRAM bandwidth-scaling drawback binds only at many cores (noted inline as a single-core *non-issue*).
- D4S5-2: pure — one core's denser tier; no parallelism in mechanism.
- D4S5-3: pure — per-die/per-core repair and tuning; frequency channel flagged into the guardband max() family.
- D4S5-4: pure — yield economics of one die's cache; SKU-harvesting examples are product-class, not parallelism.
- D4S5-5: pure mechanism, but the technique's economics are best on large clock grids — flagged inline as multicore-flavored economics with a single-core-pure (null) result.
- Nothing in this report requires a second core, GPU, or accelerator to function.

## 9. Nearest still-unexplored adjacent space (for the next wave, if any)

After wave 5 the d4 lane has: 3D/packaging (w1), stacking/cooling (w2), DRAM floor/interconnect (w3), power/boost (w4), on-die memory tech + repair + clock network (w5). The one adjacent class still absent from every DB is **on-chip voltage stacking** (single rail stacked into multiple load domains through the same regulator current — measured in academic IVR test chips as large current-density/efficiency gains; it interacts with everything d4-semi4 priced). Also thin: **SRAM assist-circuit/margin engineering** (only d4-semi2's cryo-SRAM margins touch it) and **ECC-as-capacity** (using ECC strength as a yield/repair layer *architecturally* — line retirement instead of fuses). Neither was priced here per scope; both are falsifiable with the same literature-first method.

---

## 10. TOP-3 strongest findings

1. **D4S5-1 — eDRAM-as-LLC is the campaign's missing capacity lever with a 15-year shipping record:** same-node ~2× array density (2–4× at array level) at ~1.0× equal-capacity latency [SIMULATED, HPCA'13] and measured system anchors (POWER8 96 MB eDRAM L3 at 6.86 ns load-to-use; Intel Crystal Well 128 MB at 36.6 ns = 0.57× of DRAM, near-flat latency to 99% bandwidth efficiency, and the >84%-hit-rate 520.omnetpp win where Broadwell+eDRAM beat newer higher-clocked Skylake) — 1.1–1.4× on cache-bound single-core kernels [MODEL], and unlike X3D it carries **no stacked-SRAM voltage/frequency tax** (d4-semi2 S2-01 does not apply). Falsifiable in half a day on used hardware.
2. **D4S5-4 + D4S5-3 — the post-silicon layer is measured and uncatalogued:** Intel's validated redundancy model measured yield multipliers of ~1.5–7× on production products, and IBM's eFUSE record measured ~20% of burn-in fails and 10–12% of MCM line returns recovered — the concrete economics that let every >32 MB cache in history ship; plus per-die fuse/CPM frequency tuning (POWER7+ CPM to 2% of cycle time) as a production mechanism whose frequency share is honestly un-isolated and bounded by the guardband family's max() band.
3. **D4S5-5 — resonant clocking priced and closed:** measured 20–77% clock-sector power savings and better PSN jitter on two test chips, but the resonance is frequency-fixed (10× over-current below resonance, measured) — the mission question answers **power-only, no direct single-thread latency**, DVFS-hostile, ≤1.01–1.03× frequency-equivalent via headroom inside the catalogued wall. A clean negative that closes the last unpriced name in the division.
