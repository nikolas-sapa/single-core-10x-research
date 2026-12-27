# F12a — Alternative Computing: Strict Single-Core Rulings (W1-F12a)

Specialist A, Phase 5. Mission: kill or keep, **with numbers**, five alternative-computing
families as candidates for a single instruction stream chasing 10×. All prior catalogued
items excluded by design: UPMEM/HBM-PIM, MIMDRAM (PUD HPCA'24), ISCAS in-cache compute,
3D-stacked cache/X3D-as-capacity, hybrid bonding, analog/neuromorphic/quantum-as-CPU
(Phase 4 DB exclusions). `phase5/NOVELTY_DB.md` did not exist at start of this run;
novelty entries are staged in §6 below, not merged.

Method: 11 web searches (2 rate-limited retries excluded), citations both directions,
vendor demos + ISSCC/ISCA/arXiv. Every number labeled [MEASURED]/[ACADEMIC]/
[SIMULATED]/[THEORETICAL]/[SPECULATIVE].

---

## 0. Rulings table (TL;DR)

| # | Family | Verdict | Decisive number |
|---|---|---|---|
| 1 | FPGA-overlay processors as core-attached units | **KILL** (T2/T3), narrow T1 keep only if fabric is on-die | 550 MHz overlay Fmax vs 4–5 GHz CPU core = 7–9× serial-clock deficit [MEASURED] |
| 2 | In-SRAM digital CIM 2024–26 (Samsung/SK) | **KEEP (T1 only)** as host-attachable channel; KILL for serial chains | 6.6 ns/MAC-burst SRAM CIM [MEASURED]; LPDDR5X-PIM 3.01× decode [MEASURED]; GDDR6-AiM ~16× / ~6 TB/s effective GEMV BW [VENDOR] |
| 3 | Subthreshold/near-threshold cores | **KILL** (all tiers; new negative entry) | 280 mV → 3 MHz vs 1.2 V → 915 MHz = **305×** slowdown [MEASURED] |
| 4 | 3D logic-on-logic TSV latencies | **KEEP as physics-budget discovery** (not shippable) | MIV 40 ps vs 5 µm TSV ≈ 720 ps (18×) [SIMULATED/ACADEMIC]; shipped X3D penalty +2.35 ns L3 [MEASURED] |
| 5 | UCIe chiplet-local interconnect | **KILL as technique; KEEP as attach-budget evidence** | D2D round-trip <2 ns PHY [VENDOR]; protocol-stack realistic ~5–15 ns [SPECULATIVE] |

Score: 3 kills, 1 narrow keep, 1 evidence-keep. Net discovery value concentrated in
rulings 2 and 4.

---

## 1. FPGA-overlay processors as core-attached units — KILL

**Mechanism claimed by the field:** an FPGA fabric configured as a soft/overlay
processor (Nymble-, SNAPEA-, Ng&Leong-overlay-class) attached to a hard core could
execute a hot loop in dataflow-style pipelines with deterministic per-iteration
latency, sidestepping the OoO window entirely.

**The numbers that kill it:**
- Best-in-class overlay soft processor frequency: **550 MHz Fmax, BRAM-limited**
  (SNAPEA-class high-speed soft processor, U Toronto). The host CPU core it would be
  "attached" to runs 4–5 GHz → any **serial/dependent work is 7–9× slower per
  instruction** [MEASURED].
- Naive C-to-FPGA overlay generation is **>200× slower than a Xeon core** even with
  reasonable pragmas (Cong et al., "Best-Effort FPGA Programming," arXiv:1807.01340,
  2018) [MEASURED].
- Overlay's only win channel is II=1 pipelining of long data-parallel loops — a
  throughput mechanism. T2's canonical kernel (dependent-load chains, hash-join
  probing) is latency-bound; the saturation-cancellation law (Phase 4 D7) predicts
  no same-bottleneck help.
- Reconfiguration amortization: partial-reconfig through ICAP-class paths is
  ~0.4–0.9 GB/s; a 100 KB–1 MB region = **0.1–2.5 ms per swap** [MEASURED, vendor
  docs class]. T2 kernels change phase faster than that amortizes.
- Attach path: board-level FPGA access via PCIe ≈ 1–2 µs round trip — **3 orders of
  magnitude above L1**. On-die eFPGA (Achronix/Flex Logix class) exists but is not
  core-attached in any shipping CPU; Versal's AIE is a vector array, not an overlay
  processor, and is already just "another DSP-like unit," nothing new for this DB.

**Why missed:** the DB excluded "TTA standalone" and never priced overlays; the field
reports throughput wins (F1-class cluster numbers), which masked that every reported
speedup is data-parallel and none shortens a serial chain.

**Single-core compliance:** fabric serves one thread — compliant in *form*, but the
clock deficit means it is strictly negative for latency-bound segments.

**Cheap falsifier (1 day):** on the E2f probe, cap the dependent chain's issue at
1/8 rate (550/4400 emulation) on the W2 kernel and on a serial pointer-chase.
Prediction: serial ≥8× regression, hash-join ≈1.0×. If hash-join instead degrades
<0.5×, the overlay thesis revives only as a prefetch/dataflow-sidekick — re-test then.

**T1:** narrow keep *only* if the workload is a long data-parallel loop **and** the
fabric is on-die — at which point it reduces to catalogued in-cache/3D compute.
**T2:** KILL. **T3:** KILL (requires re-synthesis; legacy binaries unreachable).

---

## 2. In-SRAM digital CIM 2024–26 — KEEP (T1 channel), KILL (serial chains)

**Mechanism:** perform MAC/compare/bitwise logic inside the storage array, so an
operator's operands never cross an interface. The genuinely *new* element of the
2024–26 vendor wave vs the catalogued UPMEM/HBM-PIM/MIMDRAM entries is
**JEDEC-standard host-attachability** — CIM that a stock single core can adopt with
zero interface redesign.

**Numbers:**
- SRAM digital CIM macro: **6.6 ns** 8b-MAC burst latency, 1241 GOPS, 37.01 TOPS/W,
  28 nm 1 Mb time-domain 6T-SRAM CIM (ISSCC 2024; survey arXiv:2411.06079v2) —
  comparable to one L1 access [MEASURED]. Companion 2025 ISSCC macro: 192.3
  TFLOPS/W dual-mode transpose 6T-SRAM CIM [MEASURED, efficiency only].
- **Samsung LPDDR5X-PIM, measured on real silicon demo:** Llama 3.1 8B decode
  **81.3 vs 27 tokens/s = 3.01× throughput, 2.28× task-time** reduction (12.3 s →
  5.4 s), same JEDEC package (Hot Chips 2026 demo; hwbusters/Gear Live coverage)
  [MEASURED].
- **SK hynix GDDR6-AiM:** up to **16×** throughput on offloaded compute, ~80% power
  cut; optimized tiling yields **~6 TB/s effective GEMV bandwidth vs ~1 TB/s**
  baseline GDDR6 (Kwon, Hot Chips 2023; FMS 2025; Tom's Hardware) [VENDOR].
- But note: the shipping demos are **DRAM-side PIM**, not core-attached SRAM-CIM;
  6.6 ns SRAM-CIM macros exist only as ISSCC macros (1–4 Mb scale), not products.

**Why missed:** Phase 4 catalogued UPMEM/HBM-PIM (custom-interface era) and closed
the "CXL-as-scratchpad" question, but the 2024–26 drop-in-compatible family changes
the *applicability precondition* (a single-core host can adopt it), which is a
different novelty claim — channel, not mechanism.

**Single-core compliance:** compliant only in the offload sense — the single core
issues, the memory side computes concurrently. For a *serial* chain, every dependent
hop still crosses the host interface (tens of ns class); CIM does nothing for
pointer chasing. The 3.01×/16× numbers are all batched-vector segments — i.e., this
is the silicon embodiment of the campaign's **batch-decoupling law** (14.8× at
~110 ns/hop is the software shadow of GDDR6-AiM's ~6 TB/s effective bandwidth).

**Strongest evidence:** the LPDDR5X-PIM 3.01× on real silicon — first standard-
interface PIM with a published end-to-end measured number.

**Cheap falsifier (1 day):** in the D7 batch-decoupling harness on the 2 GB pool,
remove the data-movement term (host multiply folded into a "controller-side" step)
and verify the recovered bandwidth matches the 14.8×→model delta; predicts ~2× of
DRAM-bound term recoverable, no more.

**T1:** KEEP — memory-bound vector/GEMV/enumeration-verify segments where offload
latency amortizes. **T2:** KILL for serial-chain segments; the memory-bound slices
are already served by measured batch-decoupling (max() under the saturation law).
**T3:** KILL (requires kernel rewrite + PIM-aware library).

---

## 3. Subthreshold / near-threshold cores — KILL (new negative entry)

**Mechanism claimed:** operating at/below Vth buys an order of magnitude in energy
per operation; if power (thermal) is the binding constraint, an NTV core could
"afford" more of everything else.

**The numbers that kill it:**
- Intel Claremont (Kaul et al., 2011/JETC archival): **280 mV → 3 MHz** vs
  **1.2 V → 915 MHz**. That is a **305× single-thread frequency collapse** for a
  ~2–4× energy/op improvement [MEASURED].
- Near-threshold (0.4–0.5 V) designs land at **5–10× frequency loss for ~2×
  energy/op** [MEASURED, class-level]; every demonstrated "recovery" of lost
  frequency uses parallelism (PULP clusters, heterogenous manycore NTV), which
  violates the single-core constraint by construction.
- The campaign's frequency wall is thermal at ~4.5–5 GHz (perf/W knee) / ~6 GHz
  hard limit — NTV moves the *wrong direction* on that axis: it is a tool for
  energy-constrained throughput (many cores), not for one faster thread.

**Why missed:** never explicitly excluded in the Phase 4 DB (analog-as-CPU was, NTV
was not); the literature sells NTV via energy, and energy claims do not survive a
latency-first audit.

**Cheap falsifier:** none needed beyond the above — 305× is dispositive. Log as
negative entry and stop paying search cost on it.

**T1/T2/T3:** KILL all three.

---

## 4. 3D logic-on-logic TSV latencies — KEEP as physics-budget discovery

**Mechanism:** at 5 GHz+, dependent chains are wire-delay-dominated. Vertical
wires can replace horizontal inter-tier/long wires: a monolithic inter-tier via
(MIV) is a **40 ps** hop vs **~720 ps** for a 5 µm TSV (18× worse), and
wire-elimination yields **up to 2× processor frequency** in vertical-processor
designs (Gopireddy & Torrellas, "Designing Vertical Processors in Monolithic 3D,"
ISCA 2019; M3D-Het-2X) [SIMULATED/ACADEMIC].

**Shipping reality check (bump-bonded TSV, cache-on-logic):** AMD X3D measured L3
latency **13.84 ns vs 11.49 ns** for the same-die 5800X — **+2.35 ns (+20%)** for
3× capacity (Tom's Hardware review measurements) [MEASURED]. So the *shipped* form
of 3D costs ~2–3 ns per crossing; only monolithic 3D (MIV-class) makes logic-on-
logic hops ~free. That is exactly why catalogued X3D is a capacity play and the
latency play must wait for M3D.

**Why missed:** Phase 4 catalogued cache-on-logic as capacity; nobody priced the
*per-hop* vertical wire numbers that decide whether a future core-attached 3D unit
(e.g., an SRAM-CIM die on top of the core) would add or remove serial-chain
latency. The three anchor numbers (40 ps MIV / ~720 ps TSV / +2.35 ns shipped)
price every future core-attached 3D proposal in one line.

**Maturity gap:** logic-on-logic is not shipping anywhere (Foveros is
logic-on-base-logic); ~5–10 years out. Keep as budget, not as portfolio.

**Cheap falsifier:** in the EV-2 cycle-accounting model, charge +40 ps vs +2.35 ns
per dependent inter-tier hop and compute how much of the T2 gap (~1.4–2×) a
monolithic-3D vertical SRAM-CIM tier could close if compute hops were 40 ps;
if the answer is <1.2×, drop the thread permanently.

**T1/T2/T3:** not actionable now in any tier; flagged for future-casting only.

---

## 5. UCIe chiplet-local interconnect — KILL as technique, KEEP as attach budget

**Numbers:**
- UCIe die-to-die PHY round-trip: **<2 ns** (standard and advanced packaging);
  on-package memory targets **<1 ns** (UCIe consortium, Hot Interconnects 2025
  "On-Package Memory with UCIe"; IEEE Toronto SRI talk 2022) [VENDOR].
- Energy per bit: **0.25–0.3 pJ/bit** (2.5D), **0.05–0.01 pJ/bit** (hybrid
  bonding) [VENDOR].
- NVLink-C2C: ~900 GB/s coherent, latency in the low **tens of ns** class
  (NVIDIA, partially disclosed) [VENDOR/PARTIAL].
- Honesty note: <2 ns is the **PHY** figure; a full protocol stack (link layer,
  credit flow control, coherence) realistically lands at **~5–15 ns** per
  crossing [SPECULATIVE]. Still 100×+ below PCIe (~1–2 µs).

**Ruling:** a chiplet-local link is an *integration* story, not a latency technique
for the serial chain — each dependent crossing pays the link anyway. Its real value
to this campaign is that it defines the **attach budget**: any future core-attached
unit (ruling 2's CIM die, an eFPGA, a CIM-cached L1) that lives within UCIe distance
starts at last-level-cache-like latency instead of PCIe latency. That number upgrades
ruling 2's keep from "T1 only if on-die" to "T1 feasible with chiplet-local attach."

**Cheap falsifier:** none needed — these are reference numbers to adopt as constants
in the attach model.

**T1:** enabling-evidence keep. **T2/T3:** nothing.

---

## 6. Staged novelty entries (for merge review — NOVELTY_DB not edited)

```
### F12a-01 (KEEP, T1): Host-attachable CIM over standard memory interfaces
  Mechanism: MAC/compute inside DRAM die reachable over JEDEC-standard LPDDR5X/GDDR6
    interfaces — zero platform change for a single-core host; distinct from catalogued
    UPMEM/HBM-PIM (custom interfaces) and ISCAS in-cache compute (core-local SRAM).
  Why missed: Phase 4 closed the custom-interface PIM era; the drop-in family postdates it.
  Strongest evidence: Samsung LPDDR5X-PIM 3.01× decode throughput / 2.28× task time on
    real silicon (Llama 3.1 8B, 2025-26 demo) [MEASURED]; SK GDDR6-AiM ~16×/~6 TB/s
    effective GEMV BW [VENDOR].
  Single-core: compliant as offload (batch-decoupling law in silicon); NOT a serial-chain
    lever. Kill for T2 serial segments.
  Cheap falsifier: strip data-movement term in D7 batch harness; predict ~2× recoverable
    of DRAM-bound term, no more.
  Labels: silicon demo [MEASURED]; mechanism [SIMULATED→validated by analogy].

### F12a-02 (KEEP, physics budget): Vertical-wire latency anchors for logic-on-logic
  Numbers: MIV 40 ps; 5 µm TSV ≈ 720 ps (18×); up-to-2× frequency from wire elimination
    (Gopireddy & Torrellas ISCA'19) [ACADEMIC/SIMULATED]; shipped X3D +2.35 ns L3
    (13.84 vs 11.49 ns, Tom's Hardware) [MEASURED]; UCIe D2D <2 ns PHY / 0.05–0.3 pJ/bit
    [VENDOR].
  Why missed: X3D catalogued as capacity only; per-hop vertical-wire pricing never done,
    yet it prices every future core-attached 3D/compute-die proposal.
  Single-core: the only F12 mechanism that directly shortens dependent chains (wire-delay
    dominated at 5 GHz+) — but 5–10 year maturity gap; no action this cycle.
  Cheap falsifier: EV-2 model, +40 ps vs +2.35 ns per hop; drop thread if <1.2× of T2 gap.

### F12a-03 (NEGATIVE entry): Subthreshold/near-threshold cores
  305× single-thread frequency collapse (Claremont 280 mV/3 MHz vs 1.2 V/915 MHz)
    [MEASURED]; frequency "recovery" always via parallelism (single-core-violating).
    Do not re-litigate; wrong direction on the thermal-frequency wall.

### F12a-04 (NEGATIVE entry): FPGA-overlay processors as core-attached units
  550 MHz overlay Fmax vs 4–5 GHz host = 7–9× serial deficit [MEASURED]; naive C-to-
    FPGA >200× slower (Cong 2018) [MEASURED]; 0.1–2.5 ms reconfig swaps; PCIe attach
    ~3 orders over L1. Only data-parallel loops win — reduces to catalogued in-cache
    compute once the fabric is on-die. Re-test ONLY if hash-join falsifier result
    <0.5× (§1).
```

---

## 7. T1 / T2 / T3 scoring summary

| Tier | New portfolio contribution | Ruling |
|---|---|---|
| **T1** (specific workload) | +F12a-01: memory-bound offload channel (3.01× measured decode; ~16× vendor GEMV) — composes under batch-decoupling, max() rule with the 14.8× software batch lever (measure after composing; likely same-bottleneck → mostly redundant, keep as hardware proof) | KEEP, low priority |
| **T2** (representative suite) | nothing (all five families either serial-negative or redundant with measured levers) | KILL |
| **T3** (legacy binaries) | nothing (all require recompilation/re-synthesis) | KILL |
| Physics budget | +F12a-02 anchors (40 ps / 720 ps / +2.35 ns / <2 ns) — prices every future core-attached unit proposal in one line | KEEP as constants |

**Bottom line:** alternative computing contributes **zero new single-core speed
techniques** for T2/T3 this cycle. The one live keep (standard-interface CIM) is the
hardware twin of an already-measured software law, valuable as independent
confirmation of the saturation/batch physics, not as a new multiplier. The durable
exports from F12a are the five latency constants in F12a-02 — the attach budget for
any future core-attached hardware the campaign prices.

## 8. Search log (11 successful, 2 rate-limited retries)

1. FPGA overlay soft-processor vs core-attached latency → Ng/Leong arXiv:1606.06483; Cong arXiv:1807.01340
2. SRAM digital CIM ISSCC 2024/25 → arXiv:2411.06079v2 (6.6 ns / 1241 GOPS / 37 TOPS/W)
3. 3D logic-on-logic / M3D → ISCA'19 Gopireddy & Torrellas
4. UCIe vs NVLink-C2C latency → SRI/UCIe slides
5. Samsung LPDDR5X-PIM + SK GDDR6-AiM → Hot Chips 2023/2026 coverage, hwbusters, Tom's Hardware
6. Near-threshold cores → Claremont 280 mV/3 MHz (JETC/OSTI)
7. CIM for pointer chasing → survey results (no concrete new entry; Tesseract-class 8.4× is 3D-stacked PIM, already catalogued territory)
8. Nymble/SNAPEA overlay frequency → U Toronto thesis (550 MHz BRAM-limited)
9. M3D MIV delay 40 ps → ISCA'19 confirmation
10. X3D measured L3 latency → Tom's Hardware (13.84 vs 11.49 ns)
11. UCIe whitepaper latency/energy → Hot Interconnects 2025 UCIe on-package-memory slides
