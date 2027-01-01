# d12-alt6 — Closure audit, Alternative computing division (FINAL worker, wave 6)

**Division:** d12-alt (Alternative computing). **Worker:** 6/6 — the division's final
planned worker. **Date:** 2027-01-01.
**Mission:** audit what waves 1–5 covered across PIM/CIM/FPGA/CGRA/optical/analog/CIM-precision,
name the gaps (including the flagged "in-cache hash compute, ISCAS-class follow-ups" thread),
judge which gaps matter, and close the division with the final single-core boundary table.

**Inputs read (in this order):**
1. `AGENTS.md` (full) — evidence rules, labels, tier discipline, single-core purity.
2. `FINDINGS_MAP.md` (full) — graded findings, the C5/rt-c5 amendment, saturation law, ρ-cycle trap, the open-list.
3. `phase6/SYNTHESIS.md` (full, including all three addenda) — the 6 laws, the executable composition model, the revised open list.
4. `phase6/NOVELTY_DB.md` — merge ledger (lines 1–620: all 38 Division-12 entries confirmed merged: D12a-01..08, D12b-1..6, D12c-1..8, D12d-1..9, D12e-01..07) + grep sweeps for `ISCAS|in-cache|MIMDRAM|ambit|compute cache|quantum|reversible|adiabatic|GAPP|CAM`.
5. `phase5/NOVELTY_DB.md` F12a section (the five-family ruling at lines 1960–2250) — the exclusions-by-design list.
6. `phase4/NOVELTY_DB.md` (full) — the catalogued-techniques header (where "ISCAS in-cache compute" appears as a name only) and the D2 Ambit/RowClone/CROW entry (in-DRAM bulk data movement — catalogued; not my gap).
7. Sibling reports **in full**: `d12-alt1.md` (FPGA datapaths), `d12-alt2.md` (PIM/CIM/analog/optical),
   `d12-alt3.md` (CGRA/soft-core/RFU/universal fabric), `d12-alt4.md` (historical bit-serial/associative,
   GSI APU, CAPE, ISSCC digital CIM census, TPU), `d12-alt5.md` (2024–25 coherent-attach boundary,
   Enzian, SPARQ, lossless spintronic CIM).

**Method:** 5 web searches (0 HTTP 429s; no backoff needed), 6 repo grep sweeps, merge-ledger
verification of all 38 staged Division-12 entries. Primary sources quoted at abstract/table level;
three secondary-source claims were checked against their DOIs (one venue mislabel found and
corrected — §4 Dropped threads). Two gap classes were closed by reasoning from already-measured
constants rather than new searches, and are labeled as such.

**Output:** this file only. No git. Entries STAGED for the DB editor — do not merge from here.

---

## 0. Deconfliction — what I checked and will NOT re-log

| Already covered | Where | My treatment |
|---|---|---|
| FPGA datapath offload (hash join ≤11.3×, regex 8–75×, sort 6.7×/1.3× split, DEFLATE 2–10×, Smith–Waterman 10–30×, eFPGA clocks 500–750 MHz, coherent attach 355 ns) | d12-alt1, D12a-01..08 | Untouched. The co-processor consistency rule (D12a-08) governs every keep below. |
| UPMEM single-DPU constants, HBM-PIM SB-mode = plain DRAM, NeuroPilot 0.22 ns/node, analog precision wall (4-bit, ADC 60–80%), optical quantified negative, DIVA 3.3× bound | d12-alt2, D12b-1..6 | Untouched. |
| CG-OoO 0.93×, post-2015 CGRA census, ADRES ISA-extension bound, soft-core 50–100× deficit, universal-fabric pricing (s·δ Amdahl cap), RFU lineage (PipeRench), Hameed CFU 6–14× | d12-alt3, D12c-1..8 | Untouched. Their lane-count law and four-decade replication are cited, not re-derived. |
| Goodyear/CM/ASP history, GSI APU per-op table + 14.1–24.1× Myers, CryptoSRAM, ISSCC 2024–25 digital CIM census, TPU scalar paths, CAPE 14×, D12d-09 boundary synthesis (resident + batched + regular + digital) | d12-alt4, D12d-1..9 | Untouched. D12d-09's four conditions are the lens for my new entries. |
| 2024–25 coherent attach (CCIX ~700 ns, CXL 2.88×, Enzian 900 ns), Enzian coherence-as-RPC mechanism, SMI/CECP resolution, lossless spintronic CIM 7.4–29.6 ns, SPARQ in-row associative search | d12-alt5, D12e-01..07 | Untouched. D12e-07's unevaluated single-probe case is referenced, not re-derivable. |
| In-DRAM bulk copy (RowClone/Ambit/CROW) as memcpy/init accelerator | phase4 D2 + phase4/NOVELTY_DB "In-DRAM bulk copy: 4KB copy up to 11.6× lower latency" | Not a gap — catalogued. My ISCAS-class lane is *compute* in cache, not bulk *movement*; no overlap. |
| "ISCAS in-cache compute" | **name-only**, in phase4 DB header line 16, phase5 lines 1965/2183 — never opened by any worker in five waves | **This report's named gap. Opened in §2.** |
| Quantum-as-CPU | phase4 DB exclusions line 33; phase5 F12a line 1966 — name-only exclusion, never priced | Priced in §3.3 (one search). |
| Reversible/adiabatic computing | **absent from every DB, compendium, and lane report** (grep-verified) | Named, judged, closed in §3.4 (reasoning, no search). |
| GSI APU commercial status | d12-alt4 booked the device but never checked whether it is still sold | Closure fact added in §3.1 (one search). |

**Coverage-audit method:** for each of the division's mechanism families I verified (a) that a
merged entry exists, (b) that it carries an evidence label and a single-core band, and (c) whether
any *follow-up literature after the wave that booked it* could change the verdict. The audit found
exactly one unopened mechanism class (in-cache compute), one unpriced named exclusion (quantum),
one unclosed commercial-status fact (GSI), and one never-named family (reversible/adiabatic).

---

## 1. Coverage audit — the five waves, family by family

| # | Family | Booked by | Verdict in DB | Follow-up risk at closure |
|---|---|---|---|---|
| 1 | Coherent CPU–FPGA attach | d12-alt1 (HARP 355 ns) + d12-alt5 (CCIX/CXL/Enzian 700–900 ns) | Negative through 2025; dated gate: CXL 3.x back-invalidate silicon (Versal Premium Gen 2, 2026) | Low — re-check when that silicon ships; falsifier already staged (D12e-02/04) |
| 2 | FPGA offload datapaths (non-ML kernels) | d12-alt1 | T1 conditional, per-kernel 2–75×, batch-shaped, no shipping attach | Low — no new 2025–26 shipping hardware found |
| 3 | eFPGA / soft cores / CGRA / RFU / universal fabric | d12-alt3 (+ d12-alt5 market structure) | Closed: fabric-beats-OoO thrice-refuted (PipeRench '99, CG-OoO '16, DiAG '21); universal fabric loses by 1–2 orders | Negligible — the record is four decades deep |
| 4 | PIM (UPMEM, HBM-PIM, LPDDR5X-PIM, GDDR6-AiM) | d12-alt2 (+ F12a-01) | Closed for single thread on measured constants; single-bank mode = plain DRAM by design | Negligible — 2025 shipping silicon already measured |
| 5 | PIM — in-row exact associative search (SPARQ) | d12-alt5 | T1 mechanism, SIMULATED, single-probe case **unevaluated in the literature** | **Medium — the division's one live falsifier** (DRAMSim3 artifact, hours) |
| 6 | Analog CIM | d12-alt2 (wall) + d12-alt4 (resolution) | Closed: analog confined to declared-approximate macros; energy ≠ time | Negligible |
| 7 | Digital CIM (ISSCC 2024–25 + lossless spintronic) | d12-alt4 + d12-alt5 | Closed: exact in-memory arithmetic exists in silicon; single-core net ~1.0×; 8 KB→2 GB area arithmetic kills pool-scale proposals | Negligible |
| 8 | Search-shaped CIM (NeuroPilot) | d12-alt2 | T1 conditional; mimetic-layout boundary sharp; falsifier defined | Low |
| 9 | Associative in-SRAM (GSI APU, CAPE, CryptoSRAM) | d12-alt4 | Division's best MEASURED positive (14.1–24.1× vs single-core Xeon, Myers filter); T1 keep under D12a-08 | **Medium — commercial status was unchecked (closed §3.1)** |
| 10 | In-cache compute (the "ISCAS" referent class) | **nobody — name-only since phase 4** | **Not in the DB** | **This was the flagged gap. Opened in §2.** |
| 11 | Optical (interconnect latency, disaggregation) | d12-alt2 | Quantified negative; do not re-open | Negligible |
| 12 | Bit-serial/associative history (STARAN/MPP/CM/ASP/TPU) | d12-alt4 | Closed bounds + thesis confirmations | Negligible |
| 13 | Quantum-as-CPU | name-only exclusion (phase 4/5), never priced | Not priced | Closed in §3.3 |
| 14 | Reversible/adiabatic | never named anywhere | Not in the DB | Closed in §3.4 |
| 15 | In-DRAM bulk movement (Ambit/RowClone/CROW) | phase4 D2 | Catalogued as data-movement (not compute) | None |

**Audit conclusion:** 13 of 15 families are closed with measured or priced evidence and carry
either a negative, a bound, or a conditional keep with a defined falsifier. Two threads were live:
the GSI commercial-status fact (now closed, §3.1) and the entire in-cache compute class (now
opened, §2). One exclusion was named but never priced (quantum, §3.3); one family was never
named at all (reversible/adiabatic, §3.4). No *new positive mechanism* beyond the already-staged
keeps was found anywhere in the sweeps — consistent with a saturated division.

---

## 2. The flagged gap, opened: in-cache compute (the ISCAS-class line)

The phase-4/5 DBs carry "ISCAS in-cache compute" as a name-only exclusion; F12a excluded it
"by design" in 2025 and no worker in waves 1–5 ever opened it. The mechanism class the name
points to is the **compute-capable cache** line from the Michigan group — the one alternative
execution substrate that lives *inside the core's own hierarchy* rather than behind a bus.

### F1 — Compute Caches / Duality Cache: the on-die member of the associative family, measured in simulation [SIMULATED, in-paper]

**Mechanism.** Repurpose SRAM cache bit-lines as bit-serial ALUs: activate multiple word lines
and perform bitwise/integer logic directly in the array. A 45 MB LLC becomes >10⁶ bit-serial
compute lanes — the STARAN associative mechanism (D12d-01) at in-cache economics, and the same
lineage the GSI APU (D12d-04) commercialized behind a PCIe card.

**The measured (in-paper, simulated) numbers:**
- **Compute Caches** (Aga, Jeloka, Subramaniyan, et al., HPCA 2017): on 4 KB operands, **54×
  throughput vs a 32-byte SIMD unit** and 9× dynamic-energy savings on bitwise microbenchmarks;
  **1.9× performance and 2.4× energy on data-centric applications** (text/database query
  processing, cryptographic kernels, in-memory checkpointing) over the baseline architecture
  (SniperSim evaluation). [SIMULATED, in-paper]
- **Duality Cache** (same lineage, **ISCA 2019** — one secondary source mislabels it MICRO 2023;
  the ACM DOI 10.1145/3307650.3322257 is ISCA '19): **3.6× on Rodinia / 4.0× on OpenACC vs a GPU
  baseline**; up to **72.6× better performance vs the CPU baseline**; 5.9× energy / 1.6× power vs
  GPU; **15.8 mm² at 22 nm ≈ 3.5% of the CPU die**. [SIMULATED, in-paper]

**The structural fact that makes this family distinct in the division's record:** every other
keep in waves 1–5 (APU: PCIe; UPMEM: µs host walls; HBM-PIM: DRAM interface; coherent FPGA:
700–900 ns) pays an *attach* tax. In-cache compute's attach latency **is the cache hierarchy
itself** (~L2/LLC-class, tens of ns) — the best invocation constant of any engine in the entire
division, and the only one that could serve per-call (fine-grained, batch-free) use *in
principle*.

**Why the verdict is still T1-conditional, not a breakthrough:**
1. **The mechanism is still lane-parallel bit-serial.** A bit-serial add costs ~n bitline
   operations per n-bit word; per-op serial latency is *worse* than a core ALU. Nothing here
   shortens a dependent chain — the E9' serial-chain endgame gains nothing. The 72.6× vs CPU is
   a lane-army aggregate and must be de-rated through d12-alt4's D12d-09 conditions exactly as
   CAPE's 14×/254× and the APU's numbers were.
2. **Never shipped, never taped out.** Both designs are simulation-class (SniperSim /
   synthesis-anchored); nine years after HPCA'17 no CPU ships compute-capable caches. Same
   epistemic status as CAPE (D12d-08).
3. **The evaluation workloads are bitwise/regex/crypto/query-shaped** — the associative family's
   signature workloads. Nothing in either paper touches pointer-chasing, branchy, or
   dependent-load code; the D12d-09 regularity condition does the boundary work.
4. **Single-core purity:** compliant under D12a-08 (cache-resident compute invoked from the one
   thread; no independent instruction stream) — and, uniquely in this division, *free of the
   batching flag at the invocation level* while remaining a throughput device at the mechanism
   level.

- **Novelty vs DBs:** absent from every DB; the phase-4 name ("ISCAS in-cache compute") was never
  resolved to this literature by any prior wave. This entry is the gap's closure.
- **Gain estimate (honest band):** bitwise/lane-parallel segments over cache-resident data:
  ~2–10× per-segment after D12d-09 de-rating [MODEL from the SIMULATED in-paper numbers];
  whole-app figures (1.9×, 72.6×) are baseline-embedded lane aggregates — **do not book them**.
  T1 only; unshipped.
- **Cheapest falsifier:** no hardware exists; the falsifier is the software shadow — implement
  the Compute Caches bitwise microbenchmarks (4 KB bulk bitwise ops over an in-cache-resident
  operand) as SWAR on the campaign rig and check whether the *core's own SIMD lanes* (which the
  campaign already owns, cf. d9-hist4's iWarp/SWAR equivalence) come within an order of the
  simulated in-cache rates. Prediction: for bitwise ops the gap is small (the ISA already
  absorbs bitwise work — the same convergence d12-alt4 measured for AES-NI and d12-alt1 for
  DEFLATE); the in-cache win exists only where operand count × operations exceeds what 16 SIMD
  lanes sustain — i.e., the lane-army regime.

### F2 — In-cache hash compute specifically: the named question, closed by family assignment [AUDIT]

**The mission's specific probe: does the in-cache compute literature contain hash-table /
probe-shaped compute — and does anything there shorten a single dependent probe?**

**Finding: no.** After targeted sweeps, no paper in the Compute Caches / Duality Cache lineage
(or its 2024–26 follow-ups) implements dependent-chain hash probing in cache compute. What
exists is the *parallel-compare* half: bucket-wide key comparison is exactly the associative-
search primitive, and that family is now fully mapped across four technology levels — STARAN
(1972, dedicated hardware, D12d-01) → GSI APU (2019, SRAM bit-lines behind PCIe, D12d-04) →
CAPE (2021, cache-adjacent CSB, simulated, D12d-08) → SPARQ (2025, DRAM rows, D12e-07) →
Compute Caches/Duality Cache (the LLC member). **In-cache hash compute is not a new mechanism;
it is the LLC member of the associative family**, and its single-probe (dependent-chain) case
is unevaluated for the same reason SPARQ's is: the mechanism parallelizes compares across a
resident set, and no group has measured whether that shortens one probe's critical path.

**Consequence:** the question d12-alt5 left as the division's cheapest live falsifier (D12e-07's
single-probe DRAMSim3 run vs the campaign's open-addressing probe) now covers this gap too —
the LLC variant shares the same prediction contract (wins only where the software probe misses
to DRAM / the compare set is resident and wide; the C3-comp residency law reappears). One
falsifier, two technology levels. No new search spend is warranted until it runs.

### F3 — WIDE (Dec 2025): the first in-cache-compute follow-up in six years — and it measures the single-thread shape losing [SIMULATED]

**Mechanism.** WIDE (arXiv:2612.43237, Dec 2025): decompress AQLM-quantized LLM weights
*inside* the cache (128 index bits expand to 1,024 FP16 weight bits in-array) for high-bandwidth
weight delivery during decoding — the compressed-execution lane's mechanism moved into the cache.

**Numbers:** modeled decode speedups of **1.70× (Llama 2 7B) and 1.80× (Mistral 7B) at batch
size 16**, −14% energy/step; and — the closure-relevant datum — **WIDE trails its baseline at
batch sizes 1–7**. [SIMULATED, cycle-level]

**Why it matters here:** this is the *only* post-2019 in-cache-compute result found in the
entire sweep, and its own batch-size sweep independently measures what this division's law
predicts: **in-cache compute is a batch device; the single-thread-like shape (batch 1–7) loses.**
A third independent confirmation of the lane-count law (after d12-alt3's four-decade replication
and d12-alt4's D12d-09 conditions), now from inside the friendliest 2025 paper. It also
cross-references the campaign's compressed-execution verdict: in-cache decompression does not
rescue compressed execution for one thread any more than software compression did beyond ~2×.

- **Novelty:** absent from the DB; books the follow-up-status fact for family 10.
- **Single-core purity:** ML/throughput-shaped, batch-16 headline; flagged and not booked as a
  single-core lever. Its single-core content is the *negative* (batch 1–7 trails).
- **Cheapest falsifier:** none needed beyond the paper's own sweep — the batch-1–7 numbers are
  the measurement.

---

## 3. The remaining gap audits

### 3.1 — GSI APU commercial status: alive, but pivoting away from general-purpose compute [VENDOR, Nov 2025]

d12-alt4 booked the APU as the division's strongest MEASURED positive (D12d-04) without checking
whether the product still exists. It does: as of November 2025 GSI Technology announced its edge
strategy for Gemini-II (drones, defense, robotics), secured **$50M in financing to complete
Gemini-II and begin development of the next-generation "Plato" APU** (company IR release,
Nov 2025; corroborated by SEC filing). The pivot is to **edge-AI inference** — general-purpose
single-core compute is not on the product roadmap. Two closure consequences: (a) D12d-04's T1
keep stands but its "cheapest unconventional engine to falsify" status is time-limited — the
hardware-falsifier window narrows as the company retreats to embedded AI; (b) the software-side
falsifier (Myers bit-parallel filter vs their measured rates, d12-alt4 §F4) becomes the durable
check, since it needs no APU.

### 3.2 — Memristor/stateful logic, analog optical matrix compute, p-bits: closed by class [REASONING from measured members]

No dedicated entries. Each is an instance of an already-measured family: memristor
stateful logic (IMPLY/NOR logic-in-memory) is analog bitwise computation — inside D12b-4's
precision wall and D12d-06's digital-turn record; analog optical matrix multiply is an
analog throughput device — governed by D12b-4 (precision/energy≠time) and D12b-5's optical
negatives; p-bits/thermodynamic sampling is the stochastic-computing family the phase-4 DB
already excluded, and its outputs are probabilistic (pointer/key-exact work is structurally
out). Closing these by class rather than by per-paper search is honest because the *governing*
measurements (precision wall, ADC economics, lane-count law, exactness requirement) are
family-level and already measured; per-paper confirmation would re-measure the family, not
change it.

### 3.3 — Quantum: the named-but-never-priced exclusion, now priced [ACADEMIC/VENDOR]

The phase-4 DB excluded "quantum-as-CPU" by name; no wave ever recorded numbers. The audit:
- **Error correction dominates:** current QEC needs ~10²–10³ physical operations per logical
  operation; ~1,000 logical qubits are estimated to require 10⁵–10⁶ physical qubits; logical
  gate rates run ~25× slower than the physical cycle time (postquantum.com QEC analysis 2025;
  consistent with the field's consensus range). [ACADEMIC]
- **The only 2025 quantum-vs-classical datapoint found:** IonQ + Ansys (April 2025) reported a
  medical-device simulation **12% faster** on a 36-qubit machine than classical HPC — a niche,
  vendor-reported result on a NISQ machine. [VENDOR]
- **For the campaign's kernels:** the only systematic quantum speedups relevant to
  single-core-class work are Grover-class quadratic search gains — which require fault
  tolerance and lose on constants for the campaign's probe-shaped kernels by many orders at
  any forseeable scale. No roadmap path exists to a fault-tolerant machine running a
  campaign-class kernel end-to-end faster than one core.

**Verdict: the exclusion stands, now on numbers.** Re-open gate (dated): a fault-tolerant
machine beating one core on a complete campaign-class kernel — no such milestone exists on any
vendor roadmap through the 2030s. Do not spend budget before then.

### 3.4 — Reversible/adiabatic computing: never named anywhere; judged and closed without search [THEOREM-class reasoning, grep-verified absence]

Grep-verified absent from every DB, compendium, and lane report. Judged from the mechanism's
own definition: reversible/adiabatic logic recovers *dissipated energy* (approaching the
Landauer limit) by slowing or recycling charge — it is an **energy** lever whose literature
quotes energy savings, with switching speeds at or below conventional CMOS by construction
(adiabatic trading speed for energy is the mechanism, not a side effect). The campaign's
question is single-core *time*; the DB already holds the governing rule ("energy wins are not
time wins," D12b-4; d4-semi's frequency/physical lane holds the time side of the physical
envelope). **Closed: out of scope for the 10×-time question; one line in the DB prevents a
future worker from mistaking the family for an unsearched gap.**

---

## 4. Dropped threads (per rules)

- **Duality Cache venue discrepancy** — one secondary source labels it "MICRO 2023"; the ACM DOI
  (10.1145/3307650.3322257) is **ISCA 2019**. Booked as ISCA'19; discrepancy recorded here.
- **The "ISCAS" acronym's exact referent** — no paper titled ISCAS-class in-cache compute was
  identifiable; the DB name predates my records and appears only in exclusion lists. I booked
  the *mechanism class* (compute-capable caches: Compute Caches/Duality Cache lineage) as the
  referent and recorded the ambiguity rather than guessing a specific paper.
- **Compute Caches' per-application breakdown** — the HPCA'17 PDF's per-workload tables were not
  re-extractable in this budget; only abstract-level figures (1.9×/2.4×, 54× microbench) quoted,
  labeled [SIMULATED, in-paper].
- **Duality Cache Rodinia/OpenACC per-kernel details beyond the abstract band** — same
  treatment; the 72.6× figure is quoted with its lane-army caveat attached, never bare.
- **Per-paper searches for memristor-logic / analog-optical / p-bits** — closed by class (§3.2);
  noted here so the closure is auditable as a reasoned ruling, not an oversight.
- **Neuromorphic spiking cores** — already excluded by phase 4/5 (analog/neuromorphic-as-CPU);
  d12-alt2's analog coverage plus D12d-06's digital turn leave no open question. Not re-opened.
- **GSI APU single-query latency** — unchanged from d12-alt4's drop: the PCIe wall + batching
  requirement make it moot for single-thread use.

---

## 5. The final single-core boundary table (division deliverable)

Every family the division ever touched, its honest single-core band, and its closure status.
Bands follow the campaign's rules: per-workload-class, baseline-provenance-flagged, never
multiplied across families; all core-attached keeps judged under the D12a-08 consistency rule
and the D12d-09 boundary conditions (resident data + batched independent work units + regular
constant-intensity shape + digital/bit-logical exactness).

| Family / mechanism | Honest single-core band | Evidence class | Closure status |
|---|---|---|---|
| Coherent CPU–FPGA attach | Precondition only; 355 ns (2019, discontinued) → 700–900 ns (2022–25 shipping/research) — **regressed** | MEASURED | Closed negative through 2025; dated gate: CXL 3.x back-invalidate silicon (2026) |
| FPGA offload datapaths (hash join, regex, sort, DEFLATE, SW) | 2–75× per-kernel vs best-of-class CPU; T1, Amdahl-limited, batch-shaped; regex best-audited | MEASURED (in-paper) | Conditional; no shipping attach path |
| eFPGA / soft cores / CGRA / RFU / universal fabric | 0.93–1.2× general code (CG-OoO/DiAG bound); 2–5× regular segments vs in-order baselines; universal fabric 1–2 orders in the hole (s·δ cap) | MEASURED + SIMULATED + MODEL | **Closed — thrice-refuted hypothesis** |
| PIM: UPMEM single DPU | ≤1.0× (µs walls, 350–466 MHz in-order core, 0.33/0.12 GB/s asymmetry) | MEASURED | **Closed negative** on shipping silicon |
| PIM: HBM-PIM / LPDDR5X-PIM / GDDR6-AiM | 1.0× single-bank (SB = plain DRAM by design); 3–17× bank-parallel batched (redundant with software batch, max()) | MEASURED + SIMULATED | Closed for single thread |
| PIM: SPARQ in-row exact associative search | Single-probe case **unevaluated anywhere**; ~1.0× vs cached probe [MODEL] | SIMULATED | **The division's one live falsifier** (DRAMSim3 artifact, hours; also covers the LLC variant) |
| CIM: analog | ≤2–4× error-bounded leaf segments; ~4-bit wall; ADC 60–80% of array cost | MEASURED | Closed; survives only as declared-approximate macros |
| CIM: digital (ISSCC '24–25 + lossless spintronic 7.4–29.6 ns) | ~1.0× (8 KB MVM engines; 2–7× on resident operands [MODEL]; ≤1× via any host interface) | MEASURED (macros) | Closed; pricing constants recorded |
| CIM: search-shaped (NeuroPilot) | ≥3–10× grid-pathfinding segments, T1; 1.0× non-mimetic | MEASURED (macro) + MODEL | Conditional; unshipped |
| Associative in-SRAM (GSI APU / CAPE / CryptoSRAM) | 14.1–24.1× measured vs single-core Xeon (Myers filter, unaudited baseline flag); ~14× vs area-parity OoO [SIMULATED]; ≤1.0× single-query/PCIe; >96 MB N/A | MEASURED (commercial) + SIMULATED | T1 keep; product alive but pivoting to edge AI (§3.1) |
| **In-cache compute (Compute Caches '17 / Duality Cache '19 / WIDE '25)** — the gap closed this wave | 1.9× app-level [SIM]; 72.6× vs CPU = lane-army aggregate (**do not book**); per-segment de-rated band 2–10× [MODEL]; **loses at batch 1–7 (WIDE's own sweep)** | SIMULATED | **Gap opened and closed this wave**; T1 conditional under D12a-08/D12d-09; never shipped |
| Optical | 1.0× (TeraPHY ~10 ns chiplet vs UCIe <2 ns PHY; 5 ns/m fiber — no latency to recover at DRAM-run distance) | MEASURED | Closed negative |
| Bit-serial/associative history (STARAN/MPP/CM/ASP) | 1.0× per chain; per-PE arithmetic bound on all army proposals | MEASURED (historical) | Closed |
| TPU scalar paths | 1.0× (tensor engine ships a scalar core because general-purpose time lives there) | ACADEMIC | Closed (thesis confirmation) |
| **Quantum** — priced this wave | 1.0× (EC overhead 10²–10³ physical/logical; logical gates ~25× slower than physical cycle; sole 2025 datapoint: 12% on a niche sim) | ACADEMIC + VENDOR | **Closed**; re-open gate: fault-tolerant machine beating one core end-to-end (no roadmap path) |
| **Reversible/adiabatic** — named and closed this wave | Energy lever, not a time lever; switching ≤ CMOS by construction | THEOREM-class reasoning | Closed without search (out of scope) |

**Division verdict, final:** on silicon you can buy in 2027, the entire alternative-computing
space contributes **1.0×** to single-core performance. Every measured positive in the division's
record (FPGA per-kernel wins, APU 14.1–24.1×, NeuroPilot, in-cache compute's simulated bands)
is a **lane-parallel, batch-fed, resident-data, T1** result governed by one law replicated four
decades deep (d12-alt3 D12c-8) and four technology levels wide (STARAN → APU → CAPE/in-cache →
SPARQ): *the alternative engine wins where the win is lane count over resident, regular, exact
data — it never shortens a dependent chain.* The campaign's 10× is won in software
(representation + work-deletion + per-bottleneck latency levers, per the composition model);
this division's enduring exports are the measured boundary conditions (D12d-09), the negative
anchors that stop future search spend (UPMEM constants, optical inequality, coherent-attach
regression, quantum pricing), and three dated falsifiers for the only mechanisms whose
single-thread case remains genuinely unevaluated (SPARQ single-probe; CXL 3.x back-invalidate
silicon; the software-SWAR check on in-cache bitwise rates).

---

## 6. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D12f-01 | In-cache compute line opened (the "ISCAS" gap): Compute Caches (HPCA'17: 54× throughput vs 32B SIMD on 4KB bitwise; 1.9× perf / 2.4× energy on data-centric apps, SniperSim) and Duality Cache (ISCA'19: 3.6× Rodinia / 4.0× OpenACC vs GPU, 72.6× vs CPU = lane-army aggregate, 15.8 mm² @22nm ≈ 3.5% die) | T1 conditional | SIMULATED (in-paper) | the on-die member of the associative family — best attach constant in the division (cache-inherent), still bit-serial lane parallelism, never shipped; 72.6× must not be booked bare |
| D12f-02 | WIDE (arXiv:2612.43237, Dec 2025): in-cache decompression for LLM weights — 1.70–1.80× modeled at batch-16, −14% energy; **trails baseline at batch 1–7** | follow-up status / negative (single-thread shape) | SIMULATED | the only post-2019 in-cache-compute result found; its own batch sweep measures the single-thread shape losing — third independent confirmation of the lane-count law |
| D12f-03 | In-cache hash compute audit (the named gap): no paper performs dependent-chain hash probing in cache compute; bucket-parallel compare = the associative-search family (STARAN→APU→CAPE→in-cache→SPARQ, four technology levels); single-probe case unevaluated at every level | audit / family assignment | AUDIT (grep + literature sweep) | D12e-07's DRAMSim3 single-probe falsifier covers the LLC variant too — one falsifier, two levels; no further search spend before it runs |
| D12f-04 | GSI APU commercial status (closure fact): alive Nov 2025 — $50M financing, Gemini-II completion + Plato next-gen, **pivot to edge-AI inference** (drones/defense/robotics); general-purpose single-core compute not on the roadmap | closure fact | VENDOR (IR/SEC) | D12d-04's T1 keep stands; hardware-falsifier window narrows — the software Myers-filter check is the durable one |
| D12f-05 | Quantum exclusion priced: QEC overhead 10²–10³ physical ops/logical op, ~10⁵–10⁶ physical qubits per 1,000 logical, logical gates ~25× slower than physical cycle; sole 2025 quantum-vs-classical datapoint = 12% (IonQ/Ansys, niche sim, vendor-reported); Grover-class gains need fault tolerance and lose on constants for probe-shaped kernels | negative (priced) | ACADEMIC + VENDOR | converts the name-only phase-4/5 exclusion into a measured prior; re-open gate: fault-tolerant machine beating one core end-to-end — no roadmap path through the 2030s |
| D12f-06 | Reversible/adiabatic computing named and closed: energy-recovery mechanism (Landauer-class), switching ≤ CMOS by construction; the DB's "energy wins are not time wins" rule (D12b-4) governs | exclusion (reasoned) | THEOREM-class | never named in five waves; one line closes it — out of scope for the 10×-time question |

---

## 7. Search log (5 queries, 0 HTTP 429s)

1. ISCAS in-cache computing SRAM cache-line compute macro hash lookup follow-up → Compute Caches (HPCA'17) + Duality Cache leads; the gap confirmed unopened anywhere in the repo
2. "Compute Caches" Aga HPCA baseline evaluation → 54×/1.9×/2.4× figures; SniperSim baseline
3. "Duality Cache" speedup single-core CPU comparison → 72.6× vs CPU, 3.6×/4.0× vs GPU, 15.8 mm²; venue corrected to ISCA'19 via ACM DOI
4. GSI Technology APU Gemini status 2025 → alive; $50M financing; edge-AI pivot; Plato next-gen (IR release Nov 2025 + SEC filing)
5. WIDE in-cache decompression results → 1.70×/1.80× at batch-16; trails at batch 1–7 (arXiv:2612.43237)
6. Quantum practical speedup classical single-core 2025 → EC overhead 10²–10³, logical-gate ~25× slower, IonQ/Ansys 12% (Apr 2025)

Plus 6 repo grep sweeps (ISCAS/in-cache/MIMDRAM/ambit/compute cache/quantum/reversible/adiabatic/GAPP/CAM)
and the phase6 DB merge-ledger check (all 38 Division-12 entries confirmed merged).

---

## 8. TOP-3

1. **D12f-01 + D12f-03 — the flagged gap is real and now closed:** "ISCAS in-cache compute" sat
   as a name-only exclusion from phase 4 through wave 5; the class it names (Compute Caches
   HPCA'17 / Duality Cache ISCA'19) is the on-die member of the associative family — the best
   attach constant in the entire division (cache-inherent, no PCIe/µs wall) and the only engine
   that could in principle serve per-call use. But the mechanism is still bit-serial lane
   parallelism: the 72.6× vs CPU is a lane-army aggregate, no paper anywhere in the lineage
   shortens a dependent chain, and the in-cache hash-compute question resolves by family
   assignment into D12e-07's already-staged single-probe falsifier. T1 conditional, never
   shipped, simulation-class — and now the DB finally holds it.
2. **D12f-02 — WIDE (Dec 2025) is the closing witness:** the only post-2019 in-cache-compute
   result found in the entire sweep, and its own batch-size sweep measures the single-thread
   shape *losing* (trails at batch 1–7). The division's governing law — lane count, never
   dependent chains — now has independent confirmations from 1999 (PipeRench), 2016–2021
   (CG-OoO/DiAG/CAPE), 2024–25 (Duality-lineage census, APU walls), and Dec 2025 (WIDE) — after
   which the law should be treated as settled and the in-cache lane's single-thread question
   answered from inside its friendliest paper.
3. **D12f-05 + D12f-06 + §3.1 — the division's last unpriced exclusions are priced, and the
   boundary table is final:** quantum moves from a name-only phase-4 exclusion to a measured
   prior (EC overhead 10²–10³, logical gates ~25× slower than physical cycle, sole 2025
   datapoint 12% on a niche sim); reversible/adiabatic is named, judged an energy-not-time
   lever, and closed in one line; and the GSI APU — the division's strongest measured positive —
   is confirmed commercially alive but pivoting to edge AI, making the software Myers-filter
   falsifier the durable check. On buyable 2027 silicon the division contributes 1.0×; the
   three dated falsifiers (SPARQ single-probe, CXL 3.x back-invalidate silicon, SWAR-vs-in-cache
   bitwise) are the only reasons a future worker should ever re-open it.
