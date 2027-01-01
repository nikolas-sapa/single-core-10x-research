# d12-alt4 — Historical unconventional computing, strictly single-core: the Goodyear bit-serial/associative engines, the Connection Machine pathologies, TPU scalar paths, and the 2024–25 in-SRAM-compute ISSCC class as the precision wall's resolution

**Division:** d12-alt (Alternative computing), worker 4/6 (Phase 6 breakthrough hunt). **Date:** 2027-01-01.
**Mission slice:** Goodyear MPP/ASPERR-class bit-serial engines; Connection Machine single-processor pathologies; tensor-processing-unit scalar paths; analog accelerators for inner loops — extending d12-alt2's precision wall with the 2024–2025 in-SRAM-compute ISSCC class. Verdict expected mostly negative; the deliverable is the **boundary conditions** where ANY unconventional engine beats ONE modern core on a general-purpose kernel, with measured numbers.

**Inputs read (in this order):**
1. `AGENTS.md` (full) — evidence rules, labels, tier discipline, single-core purity.
2. `FINDINGS_MAP.md` (full) — graded findings, the 5.46×/14.78× composition anchors, ρ-cycle trap, saturation-cancellation law.
3. `phase4/NOVELTY_DB.md` (full, 87 lines) — exclusions (analog/neuromorphic-as-CPU, VLIW/EPIC, TTA, value prediction), D1/D3/D5 entries incl. **SWAR/branchless parsing** (the software shadow of bit-serial, already catalogued — I do not re-log it).
4. `phase5/NOVELTY_DB.md` — F12a section in full (lines 1960–2250: the five-family ruling; in-SRAM digital CIM KEEP with 6.6 ns / 1241 GOPS / 37.01 TOPS/W / 192.3 TFLOPS/W constants; NTV kill; MIV/TSV/X3D anchors; UCIe budget), plus the s3 Soviet-scout section (Setun ruling: curiosity, closed).
5. `phase6/NOVELTY_DB.md` (1,887 lines: header/ledger full, Division-12 sections in full, grep-targeted elsewhere) — confirms D12a-01..08 (d12-alt1), D12b-1..6 (d12-alt2) are the merged records; nothing on my mission machines exists.
6. Sibling reports **in full**: `phase6/d12-alt1.md` (FPGA datapath lane), `phase6/d12-alt2.md` (PIM/CIM/analog/optical lane), `phase6/d12-alt3.md` (CGRA/soft-core/RFU lane), plus `d9-hist1/2/3.md` headers + deconfliction sections (graveyard-sweep ownership check).
7. Repo-wide greps: `Goodyear|ASPERR|Connection Machine|CM-1|CM-2|CM-5|bit-serial|TPU|STARAN|GAPP|associative` — the associative/bit-serial machines and the TPU appear **nowhere** in any DB, compendium, or lane report (only SWAR, the software analog, is catalogued).

**Method:** 20 successful web searches; 2 queries hit HTTP 429 and were retried after 40–55 s backoff (no hammering, per house rules). Citation chains followed in both directions; **six primary sources fetched in full**: Tucker & Robertson, *Architecture and Applications of the Connection Machine*, IEEE Computer 1988 (TMC's own paper); CAPE, HPCA 2021 PDF (Cornell); GSI compute-in-SRAM workload characterization, arXiv:2509.05451 (incl. its measured per-op latency table); APU DNA-read-mapping, arXiv:2401.11685; CryptoSRAM, arXiv:2509.22986; ASTRA/ASP algorithms paper, arXiv:comp-gas/9509005.
**Output:** this file only. No git. Entries STAGED for the phase-6 DB editor — do not merge from here.

---

## 0. Deconfliction — what I checked and will NOT re-log

| Already catalogued | Where | My treatment |
|---|---|---|
| UPMEM, HBM-PIM (SB-mode concession), MIMDRAM, ISCAS in-cache compute, optical-for-latency (quantified negative), analog precision wall (~4-bit states, ADC 60–80% of cost, 5–13% unmitigated loss), DIVA 3.3× historical single-chip PIM bound, NeuroPilot 0.22 ns/node | phase4 DB; phase5 F12a-01..04; phase6 D12b-1..6 | Not re-logged. My ISSCC-class entry (D12d-6) is the **census extension** of D12b-4 with five macros the DB does not hold, and my GSI-APU entries (D12d-04/05) are **commercial-hardware** evidence on a device absent from every DB. |
| In-SRAM digital CIM 2024–26 KEEP (T1): 6.6 ns 8b-MAC burst / 1241 GOPS / 37.01 TOPS/W (ISSCC 2024, 28 nm time-domain); 192.3 TFLOPS/W dual-mode transpose (ISSCC 2025); Samsung LPDDR5X-PIM 3.01×; GDDR6-AiM ~16×/~6 TB/s | phase5 F12a-01 | Kept. I add new macros from the same session class (3 nm INT12; 16 nm INT/FP gain-cell; capacitor-reconfigured 818–4094 TOPS/W; full-datapath sparsity; multiply-less approximate) and the **commercial** compute-in-SRAM device (the GSI APU), which F12a-01 explicitly noted did not exist as a product. |
| NeuroPilot (ISSCC 2025 14.7): the search-shaped CIM exception | phase6 D12b-3 | Not re-logged; my boundary-condition synthesis (D12d-07) cites it as a member of the same "non-MAC, latency-shaped" family my APU/CAPE entries extend. |
| SWAR/branchless parsing (bit-lanes on a single core) | phase4 D5 | Cross-referenced, not re-logged: SWAR is the *software shadow* of the bit-serial PE, and it is already the DB's accepted form of the idea. My historical entries (D12d-01/02) state the equivalence in one line each. |
| FPGA datapath offload lane (hash join ≤11.3×, regex 8–75×, sort boundary 6.7×/1.3×, DEFLATE, eFPGA clocks, coherent attach 355 ns) | phase6 d12-alt1 / D12a-01..08 | Untouched; I adopt their **co-processor consistency rule (D12a-08)** for all my core-attached keeps and cite it, not re-derive it. |
| CGRA/RFU lane (CG-OoO 0.93×, post-2015 CGRA census, ADRES, soft-core 50–100× deficit, universal-fabric pricing, PipeRench 2–11.75×, Hameed CFU 6–14×) | phase6 d12-alt3 / D12c-01..08 | Untouched; my lane-count-law observations cite their four-decade replication instead of re-deriving it. |
| Graveyard-sweep ownership: Multiflow, Convex/Alliant, iAPX 432, Lisp machines, Tera MTA/HEP, trace processors, Manchester dataflow, ZS-1, Wall/Jouppi ceilings | phase6 d9-hist1/2/3 | Checked so I do not stray into their machines. None of them covered STARAN/MPP/GAPP/ASP/Connection Machine (grep-verified); my machines are genuinely unscouted. |
| Setun / balanced ternary | phase5 s3 (closed curiosity ruling) | No ternary claims made. |
| VLIW/EPIC, TTA-standalone, value-prediction, stochastic-computing exclusions | phase4 DB | Respected; nothing here re-opens them. |

**Lane cleanliness:** nothing in any DB, compendium, phase report, or sibling file records (a) the Goodyear STARAN/MPP/GAPP measured constants, (b) the Connection Machine single-PE/router pathology numbers from TMC's own 1988 paper, (c) the TPU scalar-path structure as a single-core question, (d) the GSI APU as commercial compute-in-SRAM with measured per-op latencies, (e) CryptoSRAM, (f) CAPE, or (g) the 2024–25 ISSCC macro census beyond the two constants F12a-01 holds. All seven are this report.

---

## 1. Findings

### F1 — The Goodyear generation (STARAN '72, MPP '83, GAPP '84): the bit-serial/associative engines measured, and the per-PE arithmetic that always loses [MEASURED, primary/secondary, historically]

**Mechanism:** 1-bit PEs with bit-serial arithmetic at low clock, in enormous arrays; associative (content-addressed) search as the killer primitive. This is the *hardware ancestor* of everything the division has priced since — and of SWAR.

**The measured numbers:**
- **MPP** (Goodyear Aerospace, delivered NASA 1983; Batcher lineage): 16,384 PEs in a 128×128 array, ~10 MHz, bit-serial; **>6 billion 8-bit additions/s and ~2 billion 8-bit multiplications/s aggregate** [MEASURED, NASA NTRS + Batcher's IEEE TC design papers]. Per-PE: **~373k 8-bit adds/s** — roughly **3× slower than a contemporaneous scalar core** (a 1983 VAX-11/780 sustains ~1 MIPS on such work). The machine beat a single contemporary core by ~6,000× — by being 16,384 weak lanes.
- **STARAN** (Goodyear, 1972; Batcher, *STARAN parallel processor system hardware*, ACM'76 lineage): associative array of 256×4 1-bit PEs; **~7.7 MIPS aggregate**; a 512-point 16-bit FFT on real radar data in **2.7 ms on two array modules** (3.0 ms, 1024-pt, four arrays) [ACADEMIC, via Batcher's own paper as excerpted in secondary sources]. A 1972 scalar core (S/370-class) sustained ~1 MIPS: STARAN was the **only machine in this generation measured beating a contemporary single core on an exact kernel at low array count** — and it did it on exactly two things: associative search and FFT.
- **GAPP** (Goodyear/NCR, 1984): the commercialized chip — 72 PEs, 6×12 mesh, 10 MHz, 1-bit ALU, bit-serial [SPEC + ACADEMIC, datasheet class].

**The per-PE arithmetic (the eternal law of this family):** every engine here is N lanes each ~3–500× slower than one scalar core. The win over one core is exactly min(N, parallelism-in-the-kernel) times the per-lane deficit. As scalar cores gained 10³–10⁴× (1972→2027), the lane count needed to beat one core grew by the same factor — which is why every member of the family died, and why its 2020s descendants (D12d-04/05) survive only where the lane count is effectively free (inside SRAM bit-lines: ~10⁶ processors per card).

**Single-core purity:** these machines are multicore by construction (SC-REJECTED as machines). The honest single-core residue: **bit-serial arithmetic as software = SWAR, already catalogued (phase4 D5)**; and **associative search as a hardware primitive**, which is the one mechanism from this family that survived into something a single core can invoke (F4/F5).

- **Novelty vs DBs:** absent everywhere (grep-verified). Value is a historical bound, same epistemic role as d12-alt2's D12b-6: **any future "massive-lane weak-PE" proposal must state its per-PE deficit and required lane count against a 4–5 GHz core** — the arithmetic above is the template.
- **Gain estimate:** 1.0× for one thread (the machines contain no faster single chain); historical aggregate wins were pure lane count.
- **Cheapest falsification experiment:** none needed — primary numbers + two lines of arithmetic; the entry is a bound, not a candidate.

### F2 — The Connection Machine pathologies, from TMC's own 1988 paper — and CM-5 as the admission [MEASURED, primary source]

**Mechanism under test:** the campaign's canonical questions — per-op serial cost, indirect (pointer) access latency, and what the vendor did when the pathology showed — answered by the Connection Machine's own documentation.

**The measured numbers (Tucker & Robertson, "Architecture and Applications of the Connection Machine," IEEE Computer, June 1988):**
- Bit-serial ALU: **0.75 µs per bit + decode/overhead; a 32-bit add takes ~24 µs per PE** (7 MHz class). One CM-2 PE thus sustains ~1.3 32-bit ops/s·µs⁻¹ ≈ **1.3 Mops/s — roughly 250–500× slower than a contemporary 1988 scalar core** (Sun-3/SPARC-class, 50–100 ns/add) [MEASURED primary + MODEL arithmetic for the comparison ratio].
- **General router Send: ~600 µs for a 32-bit message** (typical message mix, collision-dependent) — i.e., **pointer/indirect access through the hypercube router cost ~25,000× a 32-bit ALU op and ~10⁴× DRAM latency of the day**. This is the *same pathology* d12-alt2 measured on UPMEM in 2025 (µs-class dispatch walls, D12b-1) — 37 years apart, identical failure.
- NEWS grid sends: ~3 µs/bit → **96 µs per 32-bit 2-D grid operation** (20 Gbit/s) — the dedicated grid hardware is 6× the general router but still µs-class.
- The win shape: **sustained >20 GFLOPS on 4K×4K matrix multiply** (64K PEs + FPUs) — bit-serial PE arrays with FP accelerators hit GFLOPS-class *only* on dense, resident, perfectly regular kernels.
- **CM-5 (1991) is TMC's own post-mortem in silicon:** the successor abandoned bit-serial PEs and shipped **a 32 MHz SPARC scalar processor + up to 4 vector units (128 MFLOPS/node)** per node [MEASURED, vendor/ACADEMIC]. The fix for the scalar pathology was to *install the baseline machine* — a scalar core — beside the vector lanes. That scalar core is the campaign's subject; the vector units are the throughput engine, governed by the same lane-count law as every other fabric (d12-alt3's governing law).
- **Family extinction measured by its own users:** the ASP (Associative String Processor, ASPEX Microsystems) machines — four **ASTRA** systems with 4,096 ASP processors installed 1992 at CERN/Orsay/Saclay/Brunel — by 1995 were "**no longer competitive with the latest generation of sequential machines**" (Ódor, Rohrbach et al., CERN, arXiv:comp-gas/9509005, the authors' own words), and the ASP program pivoted to proposing *memory-chip-resident* PE strings — i.e., it re-invented itself as PIM (D12b territory) to survive.

**Single-core purity:** all of it is multicore by construction (SC-REJECTED as machines). The exportable single-core content is the *pathology table itself*: (a) per-PE serial cost of bit-serial = ~25 cycles/bit [MEASURED]; (b) indirect access through any network = µs-class, unhideable by one thread [MEASURED]; (c) when a bit-serial engine's vendor needed general code, they added a scalar core [MEASURED, shipped]. Point (c) is a second, vendor-made confirmation of the campaign's central claim that general-purpose time lives on the scalar path.

- **Novelty:** absent everywhere (grep-verified); the CM-1 "no indirect addressing" limitation circulates only in secondary retrospectives.
- **Gain estimate:** 1.0× (negative per-PE). Historical aggregate wins: lane count only.
- **Cheapest falsification experiment:** none needed; bound entry. Retro-audit hook: any future "thousands of tiny in-memory cores beat one CPU" claim must beat this pathology table AND UPMEM's 2025 re-measurement (D12b-1) — two independent extinctions of the same shape.

### F3 — TPU scalar paths: a tensor engine is a MAC array that admits it needs a core; the scalar path gains a single thread nothing [ACADEMIC, in-paper]

**Mechanism under test:** what a production tensor engine does with non-GEMM work — the campaign's "general-purpose kernel" question aimed at the most successful accelerator of the decade.

**The facts (Jouppi et al., ISCA 2017, primary):** TPU v1 is a 4-stage CISC-pipeline machine whose execute stage is the 256×256 8-bit systolic MXU, fed by a 24 MiB unified buffer and a 4-tile weight FIFO. Around the MXU the design carries a **scalar unit** (control, addressing, data flow) and a **vector processing unit** (VPU: ReLU/softmax/pooling-class element-wise ops in INT32/FP32). Measured rooflines across production NNs: LSTMs/MLPs are **memory-bound** (matrix utilization far below peak; the roofline ridge sits at ~1350 ops/byte), only large CNNs approach the compute ceiling. The headline 15–30× perf/W over Haswell/K80 is on **multithreaded server inference** — flagged: not single-core evidence.

**The single-core reading, which no DB entry makes:**
1. The **scalar path of a TPU is a modest in-order core** — it exists *by design* because a tensor engine cannot stand alone. A general-purpose kernel running on the TPU's scalar/VPU path runs on hardware *weaker* than any catalogued host core (the VPU's element-wise ops are what the campaign's host SIMD does at 3–5× the clock). Utilization of the MXU on non-GEMM code: ~0. **Gain: 1.0× or negative on any general-purpose kernel.**
2. The TPU therefore enters the DB as **constructive evidence for the campaign's thesis**: the most heavily-resourced accelerator program of the 2010s, given a blank check, *shipped a scalar core next to its MAC array* — the same structural concession CM-5 made in 1991 (F2), repeated at Google scale. "Tensor engine + scalar companion" is the recurring resolution of this division's boundary, and the scalar companion is always the baseline machine the campaign starts from.
3. The only kernels where the TPU beats one modern core: large dense/sparse GEMM with operands already resident in the 24 MiB buffer — batched, regular, throughput-shaped; same max() rule as every other fabric (d12-alt3's D12c-05 pricing applies with the buffer substituted for fabric storage).

- **Evidence class:** [ACADEMIC, in-paper] for the structure and roofline shape; the per-workload utilization percentages circulating in secondary sources could **not** be verified in the primary within budget and are DROPPED (see §4).
- **Novelty:** the TPU appears nowhere in the repo (grep-verified). The entry's value is the *structural admission* (scalar companion by design) plus the memory-bound roofline, not new speedup numbers.
- **Gain estimate:** 1.0× single-thread general code; T1 GEMM segments only, batched — redundant with the catalogued AMX/SME class under the consistency rule.
- **Cheapest falsification experiment:** half a day, no hardware: run a non-GEMM campaign kernel (CSR scan, hash-join probe) through a TPU-emulating scalar-only model (or XLA on CPU with the MXU disabled) — prediction: ≤1.0× vs the same core's scalar path, confirming the scalar path is the machine.

### F4 — The GSI APU: the commercial associative compute-in-SRAM — the strongest MEASURED positive boundary condition in the division's record [MEASURED on commercial hardware]

**Mechanism:** GSI Technology's **Associative Processing Unit** — the direct living descendant of STARAN (F1): a PCIe card whose SRAM bit-lines carry **~1M one-bit ALUs**; element-wise vector operations execute across the whole array in constant time; the modern "Gemini-II" tape-out holds **96 MB of SRAM, 46 TB/s internal** [VENDOR]. This is exactly the STARAN associative-search mechanism, now at SRAM economics — and it is a **shipped product**, which no ISSCC macro in the DB is.

**The measured numbers (Cornell/GSI, real device):**
- **Per-op latencies measured on the device** (arXiv:2509.05451, Table 5; 32K-element 16-bit vectors per APU core): bitwise/logic/compare/**add: 8–23 ns** (constant time, vector-length-independent); **mul_u16 115 ns, mul_s16 201, mul_f16 77**; division **664–739 ns**; fixed-point sin/cos 761 ns; **exp_f16 40,295 ns** (the transcendental path is 4 orders above the logical path); count-marked 239 ns. [MEASURED, commercial hardware]
- **vs one modern core (campaign-side arithmetic, [MODEL]):** a 4–5 GHz core with AVX2 does a 32K-element u16 add in ~0.3–1 µs (1024 vector ops at ~1–4 IPC); the APU does it in 8–16 ns → **~30–80× per-op on in-array data**, collapsing with op complexity (mul: ~3–8×; div/exp: <1×) — the lane-count law again, now with the sign flipped *only* for data resident in the array.
- **DNA read mapping (arXiv:2401.11685, AACBB 2023, work-in-progress, Golden/Batten et al.):** Myers' bit-parallel edit-distance filtering on the Gemini APU: **14.1× average / up to 24.1× vs a single-core Intel Xeon Gold 6230R** on 500 queries × up to 32K candidates each. [MEASURED, commercial hardware, vs a genuine modern core] — this is the exact evidence class the mission asks for: an unconventional engine beating ONE modern core on a general-purpose kernel (edit-distance filtering is exact, bit-parallel, integer work).
- **RAG retrieval (arXiv:2509.05451):** with communication-aware reduction mapping + coalesced DMA + broadcast-friendly layouts: retrieval **4.8–6.6× over an optimized CPU baseline**; end-to-end RAG latency **1.1–1.8×**; parity with an A6000 GPU at **54.4–117.9× lower energy** (HBM component simulated; APU components measured). [MEASURED device + SIMULATED component, stated by authors]

**The walls, from the same papers (why the verdict is still "boundary, not breakthrough"):**
- PCIe-attached: a single query pays the host round trip — the per-query-latency case is negative, exactly as for every F12 sibling; all measured wins are **batched independent work units over corpora resident in the card's SRAM**.
- **96 MB working-set ceiling** (Gemini-II): the campaign's 2 GB batch pool does not fit; T1 only.
- The retrieval/complex-op numbers degrade with irregularity (div/exp per-op losses; Amdahl plateau in the RAG end-to-end 1.1–1.8×) — d12-alt3's governing law (wins survive only as far as the workload is regular) confirmed on shipping hardware.
- The 14.1× is a work-in-progress paper's number on one kernel family; the authors did not compare against a vectorized-Myers CPU baseline — flag for the ρ-variant audit queue (d12-alt1's D12a-02-style provenance check).

- **Novelty vs DBs:** absent everywhere. F12a-01's keep is standard-interface *DRAM*-side PIM; D12b-3's NeuroPilot is an unshipped ISSCC macro; **no DB entry holds a commercial, host-attachable, measured, non-MAC compute-in-SRAM engine.** This is the first.
- **Single-core purity:** compliant **under the D12a-08 consistency rule** — one host thread issues; the APU runs no independent instruction stream. **Flagged:** every measured win needs batched queries; a single-query stream is negative; deployment shape is throughput-adjacent. T1 only.
- **Gain estimate (honest band):** per-op on in-array regular integer/logic work: **~20–80× [MODEL]**; whole general-purpose kernels measured: **4.8–24.1× [MEASURED, vendor-collaboration papers, baselines unaudited by us]**; single-query or non-resident workloads: **≤1.0× (negative after PCIe)**; anything >96 MB: not applicable.
- **Implementation cost:** a PCIe card already exists (Gemini-II, taped out 2023, shipping as a product); programming model is a vector/associative API — the cheapest unconventional engine to actually falsify in this division's record.
- **Cheapest falsification experiment (1–2 days, no APU needed):** implement Myers' bit-parallel edit-distance filter on the campaign rig (one core, AVX2, EV-1 protocol, Sattolo-clean data) and compare against the paper's per-query/candidate rates; if the campaign's software is within 3× of their APU numbers, the 14.1× is baseline-embedded and the entry de-rates to the RAG band (4.8–6.6×).

### F5 — CryptoSRAM: exact in-SRAM cryptography — proof that non-MAC exact bit-ops map to in-SRAM compute, with an honest modern-core de-rate to ≤1× [SIMULATED]

**Mechanism:** repurpose an MCU's standard SRAM array as a massively parallel bit-op fabric (in-SRAM computing on commodity SRAM, physical addressing + DMA) and run **exact** cryptographic kernels — AES rounds, SHA-3 keccak-f permutations — as bulk bit-logical operations in-place.

**The numbers:** throughput **up to 74× (AES) and 67× (SHA-3) vs software** on the same MCU, and **up to 6× vs the MCU's dedicated AES hardware accelerator**; at 110 MHz MCU mode, ~0.71 GB/s/W throughput/power. Evaluation: **custom cycle-accurate simulator with SRAM timing/power from OpenRAM + PyMTL3 layouts and SPICE-validated bitline ops** — not silicon. [SIMULATED, layout-anchored; UC Riverside, arXiv:2509.22986, 2025]

**The honest de-rate the entry must carry:** the baseline is a 110 MHz in-order MCU — the weakest core class in this division's record. A modern core runs AES-NI at ~GB/s per core with ~1–3 cycle/round AES-NI instructions; against *that* baseline, in-SRAM bulk bit-ops do not win on wall-clock — they win on energy at MCU scale. So the mechanism's campaign value is **negative-as-time on modern cores, positive as evidence**: exact, bit-level, non-MAC kernels (the class analog computation can never touch — cf. D12b-4's 4-bit pointer) demonstrably map to in-SRAM compute. It is the missing middle between the MAC-engine census (D12d-6) and the search-shaped exceptions (NeuroPilot, APU).

- **Novelty:** absent everywhere (grep-verified). Distinct from the catalogued in-cache compute (ISCAS/MIMDRAM are cache/DRAM-resident bitwise; CryptoSRAM is an MCU-SRAM *architecture* with measured crypto kernels).
- **Single-core purity:** compliant — one thread issues via DMA; no independent instruction stream; the win is batched block-throughput (flagged as the usual throughput shape).
- **Gain estimate:** MCU-class, energy-dominated: 46–74× throughput at that scale [SIMULATED]; **modern-core wall-clock: ≤1×** vs AES-NI-class ISA support (the ISA already absorbed this exact kernel — the same convergence d12-alt1 measured for DEFLATE/libdeflate, second independent instance).
- **Cheapest falsification experiment:** the authors' own simulator is the experiment; for the campaign, the falsifier is arithmetic: AES-NI GB/s on the campaign rig vs CryptoSRAM's absolute GB/s at MCU clock (hours).

### F6 — The 2024–25 in-SRAM-compute ISSCC class: the precision wall's measured resolution — the field migrated to digital CIM, and the migration succeeded at latency that matters [MEASURED macros, in-paper]

**Mechanism:** the response to the analog precision wall (D12b-4: ~4-bit states, ADC = 60–80% of array cost) was not better analog — it was **digital CIM**: exact arithmetic computed at the bitline with standard foundry cells. The 2024–25 ISSCC sessions are the measured record of that migration:

- **ISSCC 2024 §34.2:** 16 nm 96 Kb **integer/FP dual-mode gain-cell** CIM macro: **73.3–163.3 TOPS/W (INT) / 33.2–91.2 TFLOPS/W (FP)** — exact FP in-SRAM compute, no ADC in the loop [MEASURED, in-paper].
- **ISSCC 2024 §34.4:** **3 nm** fully-digital CIM macro, **INT12×INT12, 32.5 TOPS/W, 55.0 TOPS/mm², 3.78 Mb/mm²**, foundry 6T bit cell — the first leading-edge-node CIM macro [MEASURED, in-paper, Xplore].
- **ISSCC 2025 §34.5:** **818–4094 TOPS/W capacitor-reconfigured CIM macro** unified for CNNs and transformers (Keio) [MEASURED, in-paper, Xplore].
- **ISSCC 2025 §14.4:** 51.6 TFLOPS/W **full-datapath** CIM approaching the sparsity bound (compound-AI workloads) [MEASURED, in-paper].
- **ISSCC 2023 §7.3:** 28 nm 38–102 TOPS/W **multiply-less approximate** digital SRAM CIM — the surviving analog-flavored branch is explicitly *approximate-only* [MEASURED, in-paper].
- Together with the two already-catalogued constants (6.6 ns/8b-MAC burst; 192.3 TFLOPS/W transpose), the census reads: **by 2025, every precision-relevant in-SRAM compute macro is digital and exact; analog CIM survives only in declared-approximate products.** D12b-4's precision wall is therefore not just a negative result — it is a *measured architectural forcing function*, and the winning design point lands at **6.6 ns per MAC burst ≈ one L1 access** (F12a-01's number), which is the first CIM latency constant in the same regime as the campaign's core-side budgets.

**What the class still cannot do (unchanged from D12b-1/D12b-2):** every macro in the census is a **MAC/GEMV throughput engine** — bank-parallel, batch-fed, host-dispatched. None shortens a dependent chain; none has a single-thread latency win; none ships in a host-attachable product except via the DRAM-side PIM demos. The exceptions to "MAC engine only" in the entire 2023–25 ISSCC record remain exactly two, and both are catalogued or staged here as non-MAC: NeuroPilot (search-shaped, D12b-3) and the APU/CryptoSRAM line (bit-logical/associative, D12d-04/05).

- **Novelty:** extends F12a-01/D12b-4 with five macros the DB does not hold and the *digital-turn* reading; the turn itself was never recorded.
- **Single-core purity:** as F12a-01 — compliant only as core-invoked offload; serial chains pay the host interface per hop.
- **Gain estimate:** no single-thread gain; the entry's value is (a) closing the analog-precision thread with a measured resolution, (b) new budget constants (6.6 ns/one-L1-access CIM; 3.78 Mb/mm² at 3 nm) for pricing any future core-attached SRAM-CIM tier — which slots directly into F12a-02's vertical-wire pricing (40 ps MIV class) as the compute-side constant.
- **Cheapest falsification experiment:** none needed — macro datasheets; the falsifiable claim is the composed one (a core-attached SRAM-CIM tier), already priced by F12a-02's falsifier.

### F7 — CAPE: the associative engine's modern measured claim — 14× average over an *area-equivalent* modern OoO core, with the Amdahl plateau in its own results [SIMULATED, synthesis-grade]

**Mechanism:** CAPE (Caminal et al., Cornell, HPCA 2021) — a RISC-V core whose vector instructions offload to a **Compute-Storage Block**: tens of thousands of associative 2-bit cells executing search/update/aggregate micro-ops, with reduction logic across chains. The STARAN/GAPP primitive (associative search over stored data) rebuilt as a modern CMOS co-processor.

**The numbers:** **average 14×, peak 254×, over an area-equivalent (~9 mm² at 7 nm) out-of-order CPU with three cache levels**, across eight real applications including Phoenix-benchmark kernels (word count, string match, reverse index, histogram, PCA, matmul) — i.e., *general-purpose kernels*, against an *area-parity modern core*, the fairest baseline in the associative literature. Methodology: Synopsys-DC synthesis + fixed-latency timing model — **not silicon**. [SIMULATED, synthesis-anchored]

**The boundaries the paper itself reports (the part the DB needs):**
- **Variable-intensity applications (word count, string match, reverse index) lose ground** as batches grow irregular; only constant-intensity kernels (matmul, histogram, PCA) hold the headline — d12-alt3's regularity law, measured inside the friendliest paper in the genre.
- Sequential (scalar) residue caps the whole system: "the speedup from the vectorized regions is overshadowed by the cost of sequential regions, causing overall speedup to plateau" — Amdahl, quoted from the authors themselves.

- **Novelty:** absent everywhere. It is the associative lineage's only area-parity-vs-modern-OoO number, and the direct theoretical bridge between F1's dead machines and F4's shipped one.
- **Single-core purity:** compliant under D12a-08 (one RISC-V thread; the CSB is a co-processor, no independent stream). Batched shape flagged.
- **Gain estimate:** T1 regular associative-shaped kernels: **~14× [SIMULATED]**, de-rate for silicon risk (CAPE never taped out; the APU is its shipping cousin at 4.8–24.1× measured — the two agree remarkably well, which raises confidence in both); variable-intensity/pointer work: **~1× or worse** (their own data).
- **Cheapest falsification experiment:** the F4 falsifier doubles for this — a software bit-parallel implementation of the Phoenix string-match/word-count kernels vs the paper's reported rates (1 day, no hardware).

---

## 2. Synthesis — the mission question answered

**Verdict: mostly negative, as predicted — but this lane found the division's best-measured positive boundary condition.**

1. **The bit-serial/associative generation is a twice-measured extinction with a clean law.** STARAN/MPP/GAPP/CM-2/ASP all hold: N lanes × (3–500× slower per lane than a contemporary core) = wins only at army scale, µs-class indirect access, death by scalar-core progress (F1/F2). The single-core residue — bit-serial as SWAR, associative search as a primitive — is exactly what survived, and SWAR is already the DB's accepted software form.
2. **TPU scalar paths are a third vendor-made confirmation of the campaign's thesis** (F3): the tensor-engine era's flagship ships a scalar core *because* general-purpose time lives there. No single-core gain exists on the TPU side; the DB gains a structural argument, not a number.
3. **The precision wall's resolution is measured** (F6): 2024–25 ISSCC digital CIM made exact in-SRAM compute real at L1-access-class latency; analog is now confined to declared-approximate macros. The wall closed — in favor of digital MAC engines, which remain throughput devices with no single-thread path.
4. **The boundary conditions where an unconventional engine beats one modern core on a general-purpose kernel — now with measured numbers:**
   - **Resident data:** operands live in the engine's own storage (APU's 96 MB; MXU's 24 MiB; macro's SRAM) — every element fetched from the host kills the result.
   - **Batched independent work units:** hundreds+ per dispatch; per-query/per-item latency loses to PCIe/µs walls every time (2025 and 1988 agree).
   - **Regular, constant-intensity, lane-parallel shape:** CAPE's own variable-intensity losses; the APU's div/exp collapse; the CM's grid-vs-router 6×.
   - **Exactness from digital/bit-logical paths only:** analog never touches pointers/keys; exact crypto and edit-distance are in-SRAM-digital territory.
   - **The measured results that survive these conditions:** GSI APU Myers edit-distance filter **14.1×/24.1× vs single-core Xeon** and RAG retrieval **4.8–6.6×** [MEASURED, commercial hardware]; CAPE **~14× avg vs area-equivalent OoO** [SIMULATED]; NeuroPilot **≥3–10× on grid pathfinding** [MEASURED macro]. All are T1, Amdahl-limited, batched, and judged under the D12a-08 consistency rule.
5. **Durable exports beyond the entries:** (a) the **24 µs/32-bit-add and 600 µs/router-Send constants** — the historical price of per-PE weakness and indirect access, for the retro-audit queue; (b) the **6.6 ns CIM-MAC ≈ one L1 access** constant joined to F12a-02's 40 ps MIV constant — the complete pricing kit for any future core-attached SRAM-CIM tier; (c) a **third independent vendor confirmation** (CM-5, TPU, and now CryptoSRAM's own MCU comparison) that when a non-core engine meets general-purpose work, the industry's answer is "add a core" — the campaign's baseline machine is the load-bearing part of every such system.

**Consistency note for the DB editor (cross-ref D12a-08):** the two keeps here (D12d-04 APU, D12d-05 CryptoSRAM, plus D12d-08 CAPE) must be judged by the same co-processor rule as AMX/SME/AMU/NeuroPilot — one rule, all core-attached engines. All three keeps are T1-only, batched, unshipped-in-CPU-form (the APU ships as a card, not a CPU-attached die).

---

## 3. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D12d-01 | Goodyear bit-serial/associative generation measured: STARAN ~7.7 MIPS aggregate + 512-pt FFT 2.7 ms (1972); MPP 16,384 PEs, >6 G 8-bit adds/s (per-PE ~373k/s ≈ 3× slower than a 1983 VAX); GAPP 72 PEs/10 MHz | historical bound | MEASURED (primary/secondary) | bit-serial wins are lane count; per-PE always loses to the contemporary core; software shadow = SWAR (phase4 D5, cross-ref, not re-logged) |
| D12d-02 | Connection Machine pathologies from TMC's own 1988 paper: 0.75 µs/bit serial ALU → 24 µs/32-bit add/PE; router Send ~600 µs/32-bit; NEWS grid 96 µs; >20 GFLOPS sustained only on 4K×4K matmul; CM-5 = TMC shipping a scalar SPARC core as the fix | historical bound + thesis confirmation | MEASURED (primary) + MODEL (ratio arithmetic) | indirect access was µs-class in 1988 and still is on UPMEM in 2025 (D12b-1) — two independent extinctions of the same shape; vendors fix general code by adding a scalar core |
| D12d-03 | ASP/ASTRA extinction: four 4,096-processor associative-string machines (CERN 1992) declared "no longer competitive with the latest generation of sequential machines" by their own users in 1995 | historical bound | ACADEMIC (primary, authors' words) | the associative-string lineage self-reported extinction in 3 years; program pivoted to memory-resident PIM (D12b territory) |
| D12d-04 | GSI APU (commercial compute-in-SRAM, STARAN's living descendant): measured per-op table on real hardware — 32K×16-bit vector add/logic/compare 8–23 ns constant-time; mul 77–201 ns; div 664–739 ns; exp_f16 40.3 µs; Gemini-II 96 MB SRAM, ~1M bit ALUs, 46 TB/s internal | T1 conditional (keep) | MEASURED (commercial hardware) + MODEL (core comparison) | ~30–80× per-op vs a modern core on in-array regular integer work; 14.1×/24.1× measured vs single-core Xeon on Myers edit-distance filtering; 4.8–6.6× RAG retrieval; PCIe + 96 MB + batching are the walls |
| D12d-05 | CryptoSRAM: exact in-SRAM cryptography on MCU SRAM — AES 74× / SHA-3 67× vs MCU software, 6× vs MCU AES accelerator; cycle-accurate simulator + OpenRAM/SPICE, not silicon | T1 negative-on-modern-cores (evidence keep) | SIMULATED (layout-anchored) | non-MAC exact bit-ops map to in-SRAM compute (the analog-impossible class); vs modern core ≤1× — the ISA (AES-NI) already absorbed the kernel, second instance of the DEFLATE/libdeflate convergence |
| D12d-06 | ISSCC 2024–25 in-SRAM-compute census (extension of D12b-4): the digital turn — 16 nm INT/FP gain-cell 73.3–163.3 TOPS/W; 3 nm fully-digital INT12 32.5 TOPS/W / 3.78 Mb/mm²; capacitor-reconfigured 818–4094 TOPS/W (ISSCC'25 34.5); full-datapath sparsity 51.6 TFLOPS/W; multiply-less approximate 38–102 TOPS/W (ISSCC'23, the surviving analog branch is approximate-only) | extension / budget constants | MEASURED (macros, in-paper) | the precision wall resolved by architectural migration to exact digital CIM at ~L1-access-class MAC latency; all remain MAC throughput engines — no single-thread path; completes the analog thread as closed |
| D12d-07 | TPU scalar paths (ISCA'17): scalar unit + VPU exist by design because a tensor engine cannot stand alone; MXU utilization ~0 on non-GEMM; roofline memory-bound on LSTM/MLP-class workloads; 15–30× perf/W claim is multithreaded (flagged) | negative + thesis confirmation | ACADEMIC (primary) | the flagship accelerator ships a scalar core because general-purpose time lives on it — third vendor confirmation (CM-5 '91, TPU '17) that the campaign's baseline is the load-bearing component |
| D12d-08 | CAPE (HPCA'21): associative Content-Addressable Processing Engine, RISC-V + 10⁴s of 2-bit associative cells — 14× avg / 254× peak vs area-equivalent (~9 mm², 7 nm) OoO CPU on eight applications incl. Phoenix kernels | T1 conditional (SIMULATED) | SIMULATED (synthesis + fixed-latency model) | the associative lineage's only area-parity-vs-modern-OoO number; its own data shows variable-intensity kernels lose and sequential residue plateaus the gain — regularity law measured inside the friendliest paper |
| D12d-09 | Boundary-condition synthesis for this division (meta): resident data + batched independent units + regular constant-intensity shape + digital/bit-logical exactness = the four measured conditions under which any unconventional engine beats one modern core; surviving measured results: 14.1–24.1× (APU, commercial), ~14× (CAPE, simulated), ≥3–10× (NeuroPilot, macro) | governance/T1 | MEASURED + SIMULATED (mixed, per member) | all T1, Amdahl-limited, batched; single-query/non-resident/irregular/analog work: 1.0× or negative; judged under D12a-08 |

## 4. Dropped threads (per rules)

- **"ASPERR" as a distinct machine** — the acronym could not be identified in any primary or secondary source after two targeted searches (best match is the ASP/ASTRA Associative String Processor family, treated as such in F2/D12d-03). Flagged unresolved rather than guessed.
- **CM-2 "28 GFLOPS peak" figure** — appeared in a search summary without a traceable primary; the primary's own ">20 GFLOPS sustained on 4K×4K matmul" (Tucker & Robertson 1988) is quoted instead.
- **TPU v1 per-workload matrix-utilization percentages (78%/70%/64%/86% class)** — circulated in search answers; could not be verified in the ISCA'17 primary within budget. Dropped; only the roofline *shape* (memory-bound LSTM/MLP, ~1350 ops/byte ridge) is booked, [ACADEMIC].
- **STARAN 7.7 MIPS / 2.7 ms FFT exact figures** — Batcher's own paper is the origin but I reached it via secondary excerpts; labeled [ACADEMIC, via secondary] rather than MEASURED-primary.
- **ACRONYM (ANN-in-memory, arXiv:2606.03151, 400× vs HNSW)** — approximate-only (90% recall), macro-array throughput shape, simulation-class; the exact-search APU line (D12d-04) dominates it for this campaign; not logged as a mechanism.
- **CAPE's 426× "vs area-comparable multicore" figure** — a multicore comparison (out of scope by purity rules); the 14×/254× single-core-equivalent band is the booked one.
- **GSI APU single-query latency** — not published in the sources reached; the PCIe wall plus the batching requirement make the question moot for single-thread use, so not chased further (same treatment as d12-alt2's UPMEM latency chase).
- **Bit-serial arithmetic as modern-CPU software (bignum/crypto SWAR beyond the catalogued parsing class)** — the modern ISA's word-parallel multipliers beat any software bit-serial scheme on the campaign's kernels; would re-log SWAR. Dropped.

## 5. Search log (20 successful queries; 2 × HTTP 429 retried after 40–55 s backoff; 6 primary sources fetched in full)

1. Goodyear MPP 1983 specs/performance → 16,384 PEs, >6 G 8-bit adds/s (NTRS/TC'80) (F1)
2. GAPP chip 72 PEs/10 MHz → datasheet class (F1)
3. STARAN associative array performance → 7.7 MIPS, FFT 2.7 ms (F1)
4. ASPERR/associative string processor → ASPEX ASP/ASTRA family (F2); [dedicated "ASPERR" check → no such acronym]
5. [429] CM-2 bit-serial → backoff 40 s
6. CM-2 bit-serial measured → 28 GFLOPS secondary / per-PE class (F2)
7. CM-1 pathologies/indirect addressing → limited secondary (F2)
8. CM-2 7 MHz single-PE vs workstation → confirms bit-serial scalar deficit (F2)
9. CM-5 vector unit/scalar SPARC → 32 MHz + 4 VUs, 128 MFLOPS/node (F2)
10. CM-2 router latency → Tucker/Robertson primary PDF fetched: 0.75 µs/bit, 24 µs 32-bit add, 600 µs Send, >20 GFLOPS sustained (F2)
11. TPU v1 scalar/vector unit structure → ISCA'17 primary (F3)
12. TPU v1 utilization figures → per-workload % unverifiable; roofline shape kept (F3)
13. ISSCC 2024/25 digital CIM macro census → 34.2/34.4/34.5/14.4/7.3 (F6)
14. [429] in-SRAM search CAM → backoff 55 s
15. CAM/in-SRAM search macros → ACRONYM + CAM-modeling leads (DROPPED for ACRONYM; F4 context)
16. ACRONYM ANN-in-memory vs CPU → 400×/90% recall, simulation class → DROPPED
17. compute-in-SRAM AES/hash → CryptoSRAM (74×/67×, SIMULATED) + GSI APU workload paper lead (F5/F4)
18. CAPE associative engine → HPCA'21 PDF fetched: 14× avg/254× peak vs 9 mm² 7 nm OoO; variable-intensity losses; Amdahl plateau (F7)
19. capacitor-reconfigured CIM venue check → ISSCC 2025 §34.5 confirmed (F6)
20. GSI APU Gemini-II specs → 96 MB, 1M bit processors, 46 TB/s [VENDOR] (F4)
21. GSI APU measured vs Xeon → Myers edit-distance 14.1×/24.1× (arXiv:2401.11685 fetched) (F4)
22. GSI APU realistic workloads → arXiv:2509.05451 fetched incl. Table 5 per-op latencies + RAG 4.8–6.6× (F4)
23. CryptoSRAM abstract + full text fetched (F5)
24. ASTRA/ASP paper fetched (Ódor/Rohrbach 1995): "no longer competitive" quote (F2)

## 6. TOP-3

1. **D12d-04 — the GSI APU is the division's first MEASURED-on-commercial-hardware "unconventional engine beats one modern core on a general-purpose kernel" result:** Myers' bit-parallel edit-distance filtering at 14.1× avg / 24.1× max vs a single-core Xeon Gold 6230R, RAG retrieval 4.8–6.6× over an optimized CPU, and a full measured per-op latency table (32K-element vector add in 8–16 ns; exp_f16 in 40 µs) — the STARAN associative-search mechanism surviving 50 years by moving into SRAM bit-lines, with its walls (PCIe, 96 MB, mandatory batching) measured in the same papers. One-day software falsifier defined; runs without hardware.
2. **D12d-02 — the Connection Machine pathologies, from TMC's own 1988 paper:** 24 µs per 32-bit add per PE (0.75 µs/bit bit-serial), ~600 µs per router Send (indirect access), >20 GFLOPS sustained only on dense resident matmul, and CM-5 as TMC's own fix — shipping a 32 MHz scalar SPARC core beside the vector units. Together with UPMEM 2025 (D12b-1) and ASTRA's 1995 self-reported extinction (D12d-03), the "army of weak lanes behind a network" design has been measured dead three times across four decades — the strongest prior in the division, and the µs-wall constants feed the retro-audit queue.
3. **D12d-06 + D12d-07 — the precision wall's measured resolution and the tensor-engine admission:** the 2024–25 ISSCC class shows the analog precision wall (D12b-4) closed not by better analog but by an architectural migration to exact digital CIM at L1-access-class latency (3 nm, 3.78 Mb/mm², 818–4094 TOPS/W) — every macro still a MAC throughput engine with no single-thread path; while the TPU's own block diagram (a scalar unit + VPU wrapped around the MXU because the tensor engine cannot stand alone) is the third vendor-made confirmation (after CM-5) that general-purpose time lives on the scalar core the campaign starts from. Both lanes are now closed and should stop consuming search budget.
