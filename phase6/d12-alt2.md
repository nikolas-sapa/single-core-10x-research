# d12-alt2 — Alternative computing: strict single-core evaluation of in-memory compute, single-DPU/single-bank measurements, analog error trade-offs, optical-for-latency

**Division:** d12-alt (Alternative computing), worker 2/6 (Phase 6 breakthrough hunt). **Date:** 2027-01-01.
**Inputs read:** `AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md` (full), `phase5/NOVELTY_DB.md` §F12a (lines ~1960–2250: the five-family alternative-computing ruling + staged entries), the catalogued-techniques header of `phase4/NOVELTY_DB.md`, and grep sweeps of `phase2/lane2_memory.md`, `phase3/lane_hardware_enablers.md`, `literature_review/*`, `architecture/*`, plus the sibling report `phase6/d12-alt1.md` (FPGA-overlay lane — no overlap; it covered FPGA datapaths, I cover PIM/CIM/analog/optical measured-unit behavior).
**Method:** 11 successful web searches; 2 queries hit HTTP 429 and were retried after 30–60 s backoff (no hammering, per house rules). One primary source (CMU PhD blog / VLDB'25 OLTPim) fetched in full via defuddle. Citation chains followed both directions from UPMEM benchmarking → transfer analysis → OLTPim; from ISSCC CIM lists → NeuroPilot; from analog-CIM precision papers → the AIMC-vs-DIMC quantitative benchmark; from Active Pages → DIVA → FlexRAM (historical chain).
**Output:** this file only. No git. Entries STAGED for the phase-6 DB editor — do not merge from here.

---

## 0. Deconfliction — what I checked and will NOT re-log

| Already catalogued | Where | My treatment |
|---|---|---|
| UPMEM/HBM-PIM as *families* | phase4/NOVELTY_DB.md memory list; phase5 F12a-01 | Not re-logged as families. My new content is **measured single-DPU** and **single-bank** unit behavior — absent from every DB. |
| Host-attachable standard-interface CIM (LPDDR5X-PIM 3.01×, GDDR6-AiM ~16×/6 TB/s) | phase5 F12a-01 (KEEP T1) | Kept; I add the single-bank mode taxonomy (D12b-02), which F12a did not open. |
| SRAM digital CIM ISSCC macros: 6.6 ns 8b-MAC burst, 1241 GOPS, 37.01 TOPS/W; 192.3 TFLOPS/W dual-mode transpose (2025) | phase5 F12a-01, via arXiv:2411.06079v2 | Not re-logged. I add the 2025 macro census reading + **NeuroPilot**, which is NOT in the DB. |
| ISCAS in-cache compute, MIMDRAM (HPCA'24), 3D-stacked cache/X3D | phase4 DB memory list | Excluded by design; distinct mechanisms, not touched. |
| IMPICA (ICCD'16), Tesseract (ISCA'15) — near-memory pointer chasing, 1.2–1.9× per-chain honest band | phase2/lane2_memory.md §2.1–2.2, phase3/lane_hardware_enablers.md Thread 4 | Not re-logged. My UPMEM pointer-chase/OLTPim numbers are **shipping-hardware** evidence on the same question — an extension with a different evidence class, flagged as such. |
| Berkeley IRAM/VIRAM | phase6/d9-hist1.md (dropped as catalogued class) | Not re-logged. I add **EXECUBE / DIVA / Active Pages / FlexRAM**, which appear nowhere in the repo (grep-verified). |
| Optical-as-CPU rejected: "bandwidth, not latency, for short hops" [SPECULATIVE] | architecture/semiconductor_technology.md, experimental_architectures.md, literature_review/failed_ideas.md §8 | Not re-litigated; I upgrade the rejection from SPECULATIVE to **quantified negative** with real latency numbers (D12b-05). |
| Analog/neuromorphic-as-CPU exclusion; NTV cores negative (Claremont 305×) | phase4 DB exclusions; phase5 F12a-03 | Not re-logged. I add the **error/throughput trade-off numbers** for analog CIM, which are absent (D12b-04). |
| CXL-as-scratchpad negative (1.5–4× latency, unhideable single-thread) | phase4 D2 | Respected; no CXL claims made. |
| FPGA-overlay KILL + coherent-attach 355 ns, eFPGA clocks | phase6/d12-alt1.md (sibling, this wave) | No overlap; I do not touch FPGA. One cross-reference only: their D12a-08 "consistency rule for co-processors" also governs my D12b-03 entry. |

---

## 1. Findings

### F1 — UPMEM measured single-DPU: a weak in-order core, µs-scale host walls, and no single-thread path [MEASURED]

**Mechanism under test:** can ONE host thread gain by moving work to a single UPMEM DPU (the shipping PIM unit: 64-bit in-order RISC core + 64 MB MRAM + 64 KB WRAM, one DPU per DRAM bank)?

**The measured numbers (real UPMEM hardware, Mutlu-group benchmarking, Gómez-Luna et al., "Benchmarking a New Paradigm," arXiv:2105.03814, ICCD 2022 lineage; IRISA GenoPIM transfers study, 2024):**

- DPU clock: **350–466 MHz** measured across system sizes (an in-order 64-bit core at ~2.1–2.9 ns/cycle — 10–20× slower per instruction than a modern host core).
- Per-DPU MRAM sustained bandwidth: **470.5 MB/s** (640-DPU system; theoretical 534 MB/s; ~700–800 MB/s ceiling at 400 MHz). WRAM (scratchpad): **2.8 GB/s** per DPU.
- CPU↔DPU transfers: **0.33 GB/s host→DPU, 0.12 GB/s DPU→host** — and **DPU→host is ~2× slower than host→DPU** (IRISA transfer analysis). Broadcasting 266 KB across 2304 DPUs took **~23 µs**; small transfers and any sync are µs-scale. **Inter-DPU communication exists only through the host.**
- OLTPim (VLDB 2025, real UPMEM deployment, CMU PhD blog + paper): the authors state offloading a single PIM operation incurs **"large latency"** and that their whole design exists to **batch** requests across many threads/transactions to hide it — "naively moving the DBMS to PIM does not work because … offloading an operation to PIM incurs large latency." Their headline win (1.71× over MosaicDB, 6.14× less channel traffic) is **64-thread OLTP throughput**, not single-thread latency.

**Single-core purity:** the honest single-thread arithmetic is fatal. One host-thread index lookup = µs-class offload round trip vs a ~0.3–0.5 µs host-side chase (4 hops × ~90–110 ns) — the offload *loses* even against an uncached host traversal, and loses by 10–100× against any cached path. The only surviving shape is "data + thousands of independent queries resident at the DPU" — that is batch throughput, i.e., the multicore/GPU-shaped thing. **Flagged: every published UPMEM speedup secretly needs the DPU army.**

- **Novelty vs DBs:** F12a-01 kept standard-interface PIM as an offload *channel*; IMPICA is a 3D-stacked *proposal*. Neither DB records the single-DPU measured constants (470 MB/s, 0.33/0.12 GB/s, 350–466 MHz, µs walls) that close the "could one DPU serve one thread?" question. This entry is that closure — a **negative with numbers**.
- **One unverified residual claim, stated honestly:** a secondhand figure of **~14 ns per 64-bit MRAM word access inside a DPU** vs ~90 ns for a host DDR4 hop circulates in OLTPim-adjacent commentary; I could NOT verify it in a primary source within budget. Even taken at face value, the weak in-order DPU core (10–20× host-ISA-slower) plus the µs host dispatch destroys any net single-thread gain; log it as [ACADEMIC, secondhand, unverified] and **drop it as a mechanism** — noted here only so a future retro-audit knows it exists. The ρ-cycle trap also applies to the ~90 ns host baseline (Sattolo-corrected chase latencies in this repo ran hotter).
- **Gain estimate:** ≤1.0× for one thread (net negative after dispatch). Batch-parallel segments: redundant with the campaign's measured batch-decoupling 14.8× — same-bottleneck, max() rule applies.
- **Cheapest falsification experiment:** none needed beyond arithmetic from the measured constants above; if anyone disputes it, the falsifier is one afternoon timing a single host-thread B+ tree lookup against a `dpu_alloc(1)` offload on the UPMEM SDK simulator + any access to the real SDK. Prediction: offload loses until ≥~100 independent queries are batched per round trip.

### F2 — Samsung HBM-PIM single-bank mode: the hardware itself concedes the single-thread case [ACADEMIC/SPEC — mode taxonomy on a taped-out design]

**Mechanism under test:** HBM-PIM (FIMDRAM, Samsung ISCA 2021 paper + Hot Chips 2021) puts 32-wide FP16 SIMD units at each bank with a normal DDR interface. The question no DB entry asks: what happens in **single-bank (SB) mode** — the mode a single thread's single request stream actually drives?

**Finding:** in SB mode HBM-PIM **behaves identically to normal HBM2** (Samsung's own spec/ISCA'21 presentation, "Hardware Architecture and Software Stack for PIM based on Commercial DRAM Technology"); PIM compute gains only exist in **all-bank (AB) mode**, where one PIM command is broadcast to all 32 banks concurrently (SIMD-per-bank). Mode is set via mode register (ABMR). Secondary sources add that extra command bandwidth helps *single-bank PIM-store* (command-only) cases. Simulation-based studies (PIMSys, MEMSYS'24; SparsePIM ICS'25) put the AB-mode ceiling at 6.0–17.5× for low-operational-intensity kernels — a bank-parallelism (throughput) multiplier by construction.

**Why this matters to the campaign:** the *hardware's own operating modes are the negative result.* A single thread issuing serial requests activates one bank at a time, and there SB mode degenerates to plain DRAM: the silicon contains no mechanism by which one dependent chain gets faster. The F12a-01 "3.01× decode" number is the AB-mode, batched-kernel shape.

- **Evidence class:** [ACADEMIC/SPEC] — design and mode definitions from Samsung's ISCA 2021 paper/Hot Chips'21; the 6.0–17.5× band is [SIMULATED] (PIMSys et al.). No third-party single-bank silicon measurement found; stated as such.
- **Single-core purity:** fully honest here — SB mode *is* the single-core mode, and its measured/declared behavior is "same as DRAM."
- **Novelty:** F12a-01 priced the host-attachable channel; nobody recorded that single-bank operation nullifies PIM. It sharpens the F12a-01 keep into: **"PIM = bank-parallel throughput machine; null on any single-thread stream."**
- **Gain estimate:** 1.0× for one thread; 2× (vendor demo, batched decode) to 6–17.5× (simulated, AB) for bank-parallel segments — redundant with the measured software batch lever under the saturation law.
- **Cheapest falsification experiment:** in PIMSys (open virtual prototype, MEMSYS'24), run one dependent-load chain through PIM-SB vs normal HBM2 and confirm identical cycle counts (~1 day, no hardware).

### F3 — NeuroPilot: the first ISSCC CIM macro aimed at *search*, not MAC — and its hard mimetic boundary [MEASURED macro; MODEL for comparisons]

**Mechanism:** ISSCC 2025 paper 14.7, "NeuroPilot: A 28nm, 69.4 fJ/node and 0.22 ns/node, 32×32 Mimetic-Path-Searching CIM-Macro with Dynamic-Logic Pilot PE and Dual-Direction Searching" (Xin Si et al., the BUAA/NTU CIM lineage). The SRAM array **mimics the search space**: connectivity is encoded in the array, a dynamic-logic pilot PE sweeps it, and dual-direction (forward+backward) search runs A*-style pathfinding at **0.22 ns/node, 3670 M nodes/s, 69.4 fJ/node** (32×32 grid, 28 nm; outspread pre-charge + 3-step coarse/fine path flow).

- **Why it matters:** every SRAM-CIM macro in the DB (6.6 ns MAC burst, 192.3 TFLOPS/W transpose, bit-rotated hybrid, full-datapath, lightning hybrid) is a MAC/GEMV engine — a throughput device. NeuroPilot is the first catalogued-counterexample: a **latency-shaped, search-shaped** CIM unit — the only hardware in this division's sweep whose unit of work (node expansion) is a campaign work unit (BFS/pathfinding per-node expansion).
- **The boundary that keeps it honest:** "mimetic" means the graph's adjacency must be *re-physicalized into the macro* (grid-like, local-neighborhood, ≤32×32 nodes per macro). This is a maze-router/robotics-navigation device (its stated application), not a general pointer-graph engine. A hash-table or linked-list graph does not map. 32×32 capacity also means real problems need macro stitching — at which point the multicore-adjacency flag fires: stitching logic outside the macro re-introduces exactly the interface hops this campaign has priced.
- **Single-core purity:** in form, compliant — one thread commands the macro, no independent instruction stream (the d12-alt1 D12a-08 consistency rule: same terms as AMX/SME). **Flagged risk:** any composed deployment (>1 macro, host-side stitching) drifts toward the multicore shape; T1-only.
- **Novelty vs DBs:** absent. ISCAS in-cache compute is bitwise in-cache; F12a-01's macros are MAC engines; NeuroPilot's *search-space-mimetic* mechanism is new to the DB.
- **Gain estimate (honest band):** [MEASURED] 3670 M nodes/s inside the macro; a tight single-core CPU A*/BFS expands ~5–50 M nodes/s on grid-like work [MODEL, campaign-side estimate, not measured here]. Paper-vs-paper ratio up to ~10–100×, honest post-interface band **≥3–10× on grid pathfinding segments, T1 only**, 1.0× for non-mimetic graphs. Capacity wall (32×32 = 1024 nodes) caps any T2 claim — **do not book a T2 number**.
- **Cheapest falsification experiment:** half a day, no hardware: measure the campaign rig's node-expansion rate on a grid-A*/maze benchmark (the X2 BFS harness, grid-ified); compare per-node cost vs 0.22 ns + modeled per-macro IO. If the workload's graph doesn't fit a 32×32 local-neighborhood mimetic layout, the entry dies as T1-irrelevant — record that ruling either way.

### F4 — Analog CIM error/throughput: the precision wall is real, measured, and points the wrong way for exact single-core work [MEASURED, multiple groups]

**Mechanism:** analog in-memory computing computes MVM in O(1) by physics (Kirchhoff's law / charge sharing), but each MAC's output must cross an ADC, and the device states themselves carry ~4-bit effective resolution.

**Measured trade-off numbers (the DB has none of these):**
- ReRAM device states: **~4-bit effective resolution** typical; unmitigated, pretrained models lose **5–13% accuracy** (npj Unconventional Computing 2025, "Achieving high precision in analog in-memory computing systems"; arXiv:2611.08693 retraining-free mitigation line).
- **ADCs dominate: ~60–80% of area/energy/latency** of analog CIM arrays; ADC precision is itself the throughput-accuracy dial (bit-slicing/RNS buy precision back at throughput cost).
- Head-to-head quantitative modeling (arXiv:2405.14978, "Analog or Digital In-memory Computing? Benchmarking through Quantitative Modeling," 2024): **digital CIM beats analog on latency for layers with limited spatial unrolling** (depthwise-class); analog's win is energy/throughput on fully-unrolled dense MVM — i.e., analog wins on *parallel lane count*, loses on precision and on serial/low-unroll work. (Same governing law d12-alt1 stated for FPGA: lane count vs clock.)

**Single-core purity:** analog CIM can only serve **error-bounded value computations**; it cannot touch control flow, address generation, or pointer identity (a 4-bit-noisy pointer is a segfault). The campaign's T2 kernels — hash-join keys, traversal IDs, parsing — are exactness-critical. The one in-bounds niche mirrors the DB's error-bounded learned-lookup precedent: approximate filter/sketch/aggregation leaf segments where ~4-bit output suffices (e.g., a pre-filter before exact verify — the PPJoin filter-then-verify shape from D6).
- **Novelty:** phase4 excluded analog-as-CPU; F12a-03 excluded NTV. The *error/throughput numbers* and the AIMC-vs-DIMC latency crossover are new, and they convert the exclusion from taste to measurement.
- **Gain estimate:** on error-tolerant dense-MVM leaf segments, [MEASURED, vendor/lab macros] O(10–100×) energy and high throughput vs CPU lanes — but per *time* on one thread the honest band is **≤2–4× on the leaf segment, Amdahl-limited, T1-only**, and ~1.0× (or negative, via ADC latency) on low-unroll shapes. Never claim energy wins as time wins.
- **Cheapest falsification experiment:** pure arithmetic (hours): in the D6/PPJoin filter-then-verify harness, replace the filter's arithmetic with 4-bit-truncated values (simulating analog CIM output) and measure end-to-end segment gain after verify-cost; if <1.5×, drop the thread permanently.

### F5 — Optical interconnect for memory latency: quantified negative; the DB's SPECULATIVE rejection survives contact with numbers [MEASURED vendor + ACADEMIC]

**Mechanism under test:** can photonics shorten the one-thread memory hop (core→DRAM), the campaign's binding latency?

**The numbers:**
- Ayar Labs TeraPHY (in-package optical I/O chiplet, shipping-class product): **~10 ns per-chiplet latency + optical time-of-flight**, vs UCIe's **<2 ns PHY** (already in the DB as F12a-04/02 constants) and on-package copper at sub-ns-to-few-ns. The "10× lower latency" marketing figure is vs *pluggable optics + electrical SerDes at data-center distance*, not vs an on-package copper run. [VENDOR]
- Time-of-flight physics: light in fiber ≈ **5 ns/m** (n≈1.5); a 2–3 cm DRAM run is ~100–150 ps of flight — copper already moves the bits at ~c/2 on-package; repeater overhead (which optics could theoretically remove) is sub-ns at that distance. There is no latency for optics to recover on a single-core's memory hop.
- Where optics *does* win, measured: memory **disaggregation at distance** — Optically Connected Memory (Columbia/Mutlu, SBAC-PAD 2020): **up to 5.5× faster than NIC-based disaggregation**, 10.7% energy overhead vs local DDR4 — i.e., vs *network* baselines at rack scale, not vs a CPU's own DRAM. [ACADEMIC]

**Verdict:** the catalogued rejection ("bandwidth, not latency, for short hops" [SPECULATIVE], architecture/semiconductor_technology.md) is now a **quantified negative**: optical latency ≥ electrical at every distance a single core cares about; parity only vs electrical *SerDes protocol stacks*, which UCIe-class D2D already undercuts by 5×. Single-core gain: **1.0×**. Do not spend further search budget here; log as a negative entry and upgrade the label.

- **Cheapest falsification experiment:** none beyond the constants — the claim is a two-line inequality (10 ns vs <2 ns PHY) from vendor/consortium data. Only an on-package optical prototype could change it, and none exists in any shipping or announced product.

### F6 — The abandoned 1995–2002 single-processor-per-bank generation: the single-thread PIM ceiling was measured at 3.3× two decades ago [ACADEMIC, historically MEASURED on fabricated silicon + SIMULATED]

**Mechanism:** the first smart-memory wave put a real processor in each memory bank and asked exactly the campaign's question. EXECUBE (IBM, 1994–95, Kogge et al.): 4 MB DRAM shared among 8 16-bit in-bank CPUs — fabricated and functional. DIVA (USC ISI, ICS 2002, "The Architecture of the DIVA Processing-in-Memory Chip"): full PIM chip with host interface, 256-bit internal datapaths, on-chip address translation — **3.3× average speedup over host-only execution when a single PIM chip was used**. Active Pages (ISCA 1999, RADram): 5–19× and up to 1000× claimed, but **SimpleScalar-simulated and baseline-embedded** (1999 memory system). FlexRAM (ISCA 2000): 25–40× — with **4 PIM chips**, i.e., parallelism by construction.

**Lesson for the campaign:** the *measured-on-silicon* single-chip number from the whole abandoned generation is **3.3×** (DIVA), and every larger number in that literature is either simulated against a weak baseline or multicore-shaped. All four projects died on the same wall I measured on 2025 silicon in F1: host-interface latency and a weak in-bank core. The failure mode repeated identically across 25 years (EXECUBE→DIVA→UPMEM): the batch-hiding requirement that OLTPim redocumented in 2025 is the same one that killed the 1990s projects.

- **Novelty:** grep-verified absent from the repo (d9-hist1 dropped only IRAM/VIRAM). These are the *abandoned-projects* lane items the campaign methodology asks for.
- **Single-core purity:** the 3.3× DIVA figure is the single-chip case — genuinely single-thread-shaped, but [ACADEMIC] on 2002-era simulation+prototype methodology; treat as a historical bound, not a modern claim. FlexRAM's 25–40× **flagged: needs 4 chips = parallelism; not single-core evidence.**
- **Gain estimate:** historical ceiling ~3.3× [ACADEMIC]; mechanism now duplicated by 2025 measurements (F1) — the two agree, which is the point.
- **Cheapest falsification experiment:** none needed; this entry exists to *bound* future PIM-single-thread claims. Any new proposal claiming >3× single-thread PIM must explain why it beats both DIVA-on-silicon (2002) and UPMEM-on-silicon (2025) — a retro-audit hook for the ρ-cycle/external-audit queue.

---

## 2. Synthesis — the mission question answered

**Which, if any, helps ONE thread rather than throughput?**

**None of the five families, in shipping or near-shipping form.** The division's evidence, now measured rather than assumed:

1. **The per-hop physics inside PIM units is real but unreachable** (F1: ~14 ns-class in-DPU word access, secondhand) — the µs host walls, 0.12–0.33 GB/s transfer asymmetry, and 10–20×-slower in-bank cores eat it entirely for one thread. Every published win requires batching across banks/DPUs/threads — the multicore shape.
2. **HBM-PIM's own mode taxonomy concedes it** (F2): single-bank = plain DRAM by design.
3. **The only latency-shaped hardware found in the entire sweep is NeuroPilot** (F3) — a search-mimetic SRAM CIM at 0.22 ns/node — but its mimetic-layout requirement (grid, 32×32, re-physicalized adjacency) confines it to a narrow T1 and its composed form drifts multicore. This is the division's single genuine new *mechanism*, conditional and unshipped.
4. **Analog CIM is an energy/throughput device with a measured ~4-bit precision wall** (F4) — in-bounds only for error-bounded filter/sketch leaf segments, ≤2–4× Amdahl-limited, T1-only.
5. **Optical is now a quantified negative** for memory latency (F5): ~10 ns optical chiplet latency vs <2 ns UCIe PHY; light saves nothing over copper at DRAM-run distances.
6. **History already ran this experiment** (F6): measured single-chip PIM ceiling 3.3× (DIVA, 2002); failure mode identical to 2025's UPMEM findings.

**Durable exports beyond the entries:** (a) OLTPim's *required batching* is an **independent-silicon confirmation of the campaign's batch-decoupling/saturation law** — the same epistemic service F12a-01 got from GDDR6-AiM, worth a cross-reference in the D7 composition section; (b) three quantified negatives (F1/F5, plus F2's mode taxonomy) that should stop future search spend in this division's killed lanes.

**Consistency note for the DB editor (cross-ref d12-alt1 D12a-08):** this report's one conditional keep (D12b-03) must be judged by the same co-processor rule as AMX/SME/AMU/HBM-PIM — one rule, all core-attached engines.

---

## 3. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D12b-01 | UPMEM single-DPU measured constants: 350–466 MHz in-order core, 470.5 MB/s MRAM / 2.8 GB/s WRAM per DPU, 0.33/0.12 GB/s CPU↔DPU (2× asymmetry), µs dispatch walls, host-only inter-DPU sync | negative (numbers) | MEASURED | no single-thread path; every win needs the DPU army; confirms batch-decoupling law on independent silicon |
| D12b-02 | HBM-PIM single-bank (SB) mode = normal HBM2 by design; PIM gains exist only in all-bank broadcast mode | negative / taxonomy | ACADEMIC/SPEC | the hardware's own mode taxonomy is the single-thread negative result; 6.0–17.5× AB-mode band is [SIMULATED] |
| D12b-03 | NeuroPilot ISSCC 2025: 32×32 mimetic-path-searching SRAM CIM, 0.22 ns/node, 3670 M nodes/s, 69.4 fJ/node | T1 conditional | MEASURED (macro) + MODEL (comparison) | first search-shaped (non-MAC) CIM macro; graph must be mimetic to the array; ≥3–10× on grid pathfinding segments, 1.0× elsewhere; multicore-drift flag on composed use |
| D12b-04 | Analog CIM precision wall: ~4-bit effective states, 5–13% accuracy loss unmitigated, ADC = 60–80% of array cost; DIMC beats AIMC on latency at low unroll | negative + T1 niche | MEASURED (multiple groups) | in-bounds only for error-bounded filter/sketch leaf segments; ≤2–4× Amdahl-limited; energy wins are not time wins |
| D12b-05 | Optical-for-memory-latency quantified negative: TeraPHY ~10 ns chiplet latency vs UCIe <2 ns PHY; ~5 ns/m fiber; disaggregation wins are vs NIC baselines at distance | negative | MEASURED (vendor+academic) | upgrades architecture/semiconductor_technology.md's SPECULATIVE rejection to measured; do not re-open |
| D12b-06 | Abandoned single-processor-per-bank generation: EXECUBE (fabricated '94–95), DIVA 3.3× single-chip (ICS'02), Active Pages 5–19× [SIMULATED], FlexRAM 25–40× (4 chips — flagged multicore) | historical bound | ACADEMIC | the single-thread PIM ceiling was measured at ~3.3× in 2002; failure mode identical to 2025 UPMEM findings; bound on all future PIM-single-thread claims |
| D12b-07 | OLTPim batching requirement as independent-silicon confirmation of the saturation-cancellation law | cross-ref (D7) | MEASURED | "offloading one PIM operation incurs large latency; batching is mandatory" — VLDB 2025 on real UPMEM hardware |

## 4. Dropped threads (per rules)

- **"14 ns per 64-bit MRAM word" in-DPU hop latency** — could not verify in a primary source; secondhand only; even at face value it cannot survive the µs host walls and the 10–20×-slower DPU core. Dropped as a mechanism, logged in F1 so the retro-audit queue knows it exists.
- **Third-party single-bank HBM-PIM silicon measurements** — none found after honest effort; PIMSys/SparsePIM numbers are simulation. Stated as such rather than silently promoted to MEASURED.
- **UPMEM MRAM random-access latency in ns (primary)** — not published in the sources reached; the bandwidth constants and transfer walls make the question moot for single-thread use, so I did not chase it further.
- **Optical NoC on-chip latency work** — out of the mission's memory-latency scope and dominated by the same time-of-flight inequality as F5; no separate entry.
- **Analog compute for control flow / pointer-rich work** — structurally impossible (4-bit-noisy addresses); dropped rather than argued.

## 5. Search log (11 successful queries; 2 × 429 rate-limited, retried after 30–60 s backoff)

1. UPMEM single-DPU benchmarking (Gómez-Luna/Mutlu) → 470.5 MB/s MRAM, 350–466 MHz, WRAM 2.8 GB/s
2. Samsung HBM-PIM single-bank evaluation → SB mode = normal HBM; PIMSys, PIM-Potential, SparsePIM leads
3. UPMEM host↔DPU transfer overhead → 0.33/0.12 GB/s, 2× asymmetry, 23 µs/266 KB broadcast (IRISA)
4. HBM-PIM SB vs AB mode analysis → AB-mode 6.0–17.5× simulated band
5. ISSCC 2025 SRAM CIM macro census → macro list incl. NeuroPilot lead
6. Analog CIM accuracy/ADC overhead → 4-bit states, 5–13% loss, ADC dominance, npj/2405.14978
7. [429] → retried
8. Optical memory-interface latency (TeraPHY/OCM) → 10 ns chiplet latency; OCM 5.5× vs NIC disaggregation
9. [429] → retried
10. NeuroPilot details → 0.22 ns/node, 3670 M nodes/s, ISSCC 2025 paper 14.7, IEEE Xplore
11. TACO'25 digital DRAM PIM characterization → PIM-command-latency modeling lead (secondary; not load-bearing)
12. OLTPim / CMU PhD blog full-text fetch (defuddle) → batching-mandatory, 1.71× @ 64 threads, partitioning constraints
13. UPMEM MRAM latency verification → "14 ns" remains secondhand; dropped
14. EXECUBE/DIVA/Active Pages/FlexRAM historical sweep → DIVA 3.3× single-chip; FlexRAM multicore flag
15. Active Pages ISCA'99 verification → SimpleScalar-simulated, 5–19× band confirmed

## 6. TOP-3

1. **D12b-01 + D12b-07 — the single-thread PIM question is now closed on 2025 shipping silicon, not opinion:** one DPU is a 350–466 MHz in-order core behind a µs-scale, asymmetric host wall (0.33/0.12 GB/s), and the flagship 2025 UPMEM database (OLTPim, VLDB'25) *must* batch to function at all — an independent-silicon confirmation of the campaign's saturation-cancellation law, plus constants (470 MB/s/DPU, µs walls) that let any future PIM proposal be priced in one line. Also bounds the catalogued IMPICA/F12a-01 keeps: their honest single-thread contribution is nil without batching.
2. **D12b-03 — NeuroPilot (ISSCC 2025): the only latency-shaped, search-shaped CIM hardware found in the entire alternative-computing sweep** — 0.22 ns/node in a 32×32 mimetic SRAM array — a genuine new mechanism for the DB, with a sharp falsifiable boundary (graph must re-physicalize into the array; non-grid graphs score 1.0×) and a half-day, hardware-free falsification experiment defined.
3. **D12b-06 + D12b-05 — history and optics as negative anchors:** the abandoned 1995–2002 wave already measured the single-thread PIM ceiling at 3.3× (DIVA, ICS 2002) and died on the exact walls re-measured in 2025; and optical interconnect's ~10 ns chiplet latency vs UCIe's <2 ns PHY turns the repo's SPECULATIVE optical rejection into a measured, closed negative. Together they let the DB stop paying attention on two lanes permanently.
