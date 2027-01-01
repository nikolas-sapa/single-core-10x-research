# P7-alt1 — The CGRA-compiler gap 2024–2026: did the mapping problem get solved for any real CGRA?

**Worker:** P7-alt1 (Phase 7, frontier: alternative execution models). **Date:** 2027-01-01.
**Mission:** survey the latest CGRA toolchains with measured results (2024–2026) and judge
whether any changed the ~1.0–1.2×-vs-OoO picture — i.e., did the mapping problem (the
campaign's central question) get solved for any real CGRA.

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 12 sections in
full), `phase7/RECONCILIATION.md`. **Not re-logged here** (already in the DB):

- **D12c-2** (post-2015 CGRA census: every measured win vs in-order/VLIW/DSP baselines;
  honest vs-OoO band 1.0–1.2×; falsifier prediction "no post-2015 result uses a ≥4.5 GHz
  OoO baseline"), **D12c-3** (ADRES-class), **D12c-5** (regularity law, four decades),
  **D12c-6** (RFU lineage: PipeRench/PRISC/REMARC — thrice-refuted hypothesis).
- **D12a/b/d/e** (FPGA offload, PIM/CIM, associative engines, eFPGA, coherent-attach
  boundary) — different sub-lanes of Division 12.
- **D2E-2** (WaveScalar null result), **D2E-3** (CD-EDGE) — on-core dataflow, not CGRA.
- **phase7/reports/RT-ext3.md Attack 3** already one-lined: the MLIR CGRA control-flow
  framework (arXiv 2508.02167), LOOPer, ST-Flow, Graphiti, Survival of the Fastest — in a
  dataflow-*extraction* red-team context. This report deepens the CGRA-toolchain lane and
  issues one correction (E8 below); no duplicated claims are re-logged.
- **phase7/blind/blind-alt.md** covered Plasticine/Spatial/Gemmini/NEURA (spatial
  accelerators) — not re-logged; the NEURA 2.71× figure is cross-referenced in E4.

**Search log:** 9 web searches (2× HTTP 429 → 45–50 s backoff, then success). Primary
sources pulled where obtainable; two claims could not be verified past search-level
summaries and are labeled accordingly.

---

## The verdict up front

**No. The mapping problem was not solved for any real CGRA in 2024–2026, and the
~1.0–1.2×-vs-OoO picture is unchanged.** Three independent lines of evidence:

1. **The field's own 2026 self-assessment says it is open.** The most recent
   comprehensive survey of CGRA mapping algorithms (Li et al., *Journal of Computer
   Science and Technology*, 2026 — written by the NUS group that builds the leading
   open toolchain) states that place-and-route of dataflow graphs onto CGRAs "is a
   significant bottleneck for CGRA adoption," that the "fundamental conflict between
   the complicated CGRA architectures that demand massive fine-grained parallelism and
   the popular software programming models that are inherently sequential" remains
   unsolved, and that the *next* generation of mapping algorithms is "expected to"
   incorporate learning — aspirational, not accomplished. [ACADEMIC]
2. **The 2024–26 measured progress is real but intra-CGRA.** The strongest mapping
   result of the window (Rewire, DAC'25) improves mapping quality 2.1×/1.3× and
   compile time 13.5×/4.7× — **against other CGRA mappers**, with no CPU comparison
   anywhere in the evaluation. The entire learned-mapping wave (GEM, MapZero,
   SmartMap, DFGNet) optimizes the same intra-CGRA objective. [MEASURED, in-paper]
3. **The D12c-2 falsifier prediction held through 2026.** Targeted search for any
   2024–26 CGRA-vs-modern-OoO end-to-end measurement returned none. The newest
   full-stack toolchain numbers are still vs in-order cores (ML-CGRA: up to 9.1× vs
   Cortex-A53); the newest silicon (HyCUBE, SPEC, the SkyWater open CGRA, Ubitium's
   taped-out UPA) ships with energy/efficiency or no performance claims, never a
   vs-OoO latency claim. The honest vs-modern-OoO band therefore stays **1.0–1.2× on
   general code** — D12c-2's number, now verified current through 2026.

The mapping problem got *better tools*, not a *solution* — and every improvement is
scored on a leaderboard that never includes the opponent the campaign cares about.

---

## Entries

### E1 — The 2026 survey's own verdict: mapping is still the adoption bottleneck
- **Evidence class:** [ACADEMIC — peer-reviewed survey, contemporaneous].
- **Mechanism/novelty:** the field's canonical self-assessment of the mapping problem,
  published 2026 (Li et al., JCST 10.1007/s11390-026-5611-4): mapping remains NP-hard
  placement+routing; the sequential-software ↔ parallel-hardware conflict is named as a
  *fundamental*, unsolved problem; learning-based mapping is described as future work.
  No DB entry carried the field's own contemporaneous verdict — D12c-2 inferred the
  state of the problem from result baselines; this is the field saying it.
- **Single-core judgment:** the openness of mapping is precisely why CGRA results stay
  confined to regular kernels where mapping is easy — consistent with the campaign's
  E3.0 framing (extraction is not the bottleneck for affine code; mapping and
  control-flow handling are). No transferable single-core mechanism.
- **Honest band:** n/a (status claim, not a multiplier).
- **Cheapest falsifier:** read the survey's open-problems section (done); produce any
  2024–26 paper claiming P&R solved with adoption beyond one research group. None found.

### E2 — Rewire (DAC 2025): the best measured mapping progress of the window — measured only against other mappers
- **Evidence class:** [MEASURED, in-paper]. Li et al., NUS, DAC'25
  (comp.nus.edu.sg/~tulika/DAC25.pdf).
- **Mechanism/novelty:** replaces iterative per-node place-and-route with a consolidated
  routing paradigm that places and routes multiple nodes in a single shot, carrying
  routing knowledge across edges. Measured: **2.1× and 1.3× mapping-quality improvement
  over two popular mappers; 13.5× and 4.7× compilation-time speedup** over the same.
  This is the strongest quantitative "the mapping problem got better" datapoint in
  2024–26 — and it is the cleanest demonstration that the field's success metric is
  intra-CGRA QoR: no CPU, no OoO, no end-to-end-application comparison appears in the
  mapping evaluation.
- **Single-core judgment:** CGRAs are single-stream spatial accelerators (D12-compliant
  in form), but the win is compiler-internal. Better mapping narrows the
  hand-mapped-vs-compiled gap *within* the CGRA; it does not move the CGRA-vs-OoO
  ceiling, which is set by the regularity law (D12c-5), not by mapper quality.
- **Honest band:** 0× vs-OoO by construction of the evaluation. Intra-CGRA: up to 2.1×
  mapping QoR — meaning prior mappers left ≥2× on the table *against each other*, which
  is itself evidence the problem is far from solved (a solved problem has no 2× spread
  between its own solvers).
- **Cheapest falsifier:** read the DAC'25 evaluation section (done via paper page):
  confirm no CPU baseline exists in the mapping comparison.

### E3 — The learned-mapping wave (GEM, MapZero, RLMap, SmartMap, DFGNet) optimizes objectives the campaign does not care about
- **Evidence class:** [ACADEMIC, multiple papers 2022–2025; SmartMap IEEE 2025].
- **Mechanism/novelty:** RL/MCTS/GNN mappers formulate DFG→CGRA mapping as sequential
  decision-making; measured gains are mapping QoR, power/area proxies, compile time,
  and — SmartMap's novelty — *portability of the learned mapper across CGRA
  architectures*. No member of the wave reports end-to-end performance vs any CPU.
  Parallel to the D11 division's finding: RL works where the objective is local and
  well-defined (place a node, route an edge) — it optimizes the interior of the
  mapping problem, not its economic value.
- **Single-core judgment:** none — intra-CGRA optimization. Documents that four years
  of ML effort went into making mappers better *at each other's expense*, which is the
  strongest indirect evidence that the community considers mapping quality, not
  vs-CPU competitiveness, the open frontier.
- **Honest band:** 0× direct. **Cheapest falsifier:** grep the eval sections of
  MapZero/SmartMap/DFGNet for a CPU baseline (none present).

### E4 — ML-CGRA / ICED (NUS full-stack line, 2023–24): the newest end-to-end toolchain numbers are still vs in-order cores
- **Evidence class:** [MEASURED, in-paper, baseline-sensitive — partially secondhand:
  baseline identity verified via search summaries of the paper record, full PDF not
  parsed this session; flagged].
- **Mechanism/novelty:** ML-CGRA (TCC'23/DAC'23 lineage) is a complete LLVM-based
  framework: polyhedral front end → CGRA kernel mapping → runtime, targeting a
  high-performance spatio-temporal CGRA. Reported: up to **9.1× vs ARM Cortex-A53**
  (in-order) on mmul-bearing kernels; the 2.20×/2.71× figures circulating for the
  framework's spatio-temporal target are kernel/geomean numbers against non-OoO or
  prior-toolchain baselines (the 2.71× figure also appears in blind-alt's NEURA entry
  — same lineage, same caveat). ICED (MICRO'24) adds DVFS-aware power-island management:
  **1.32× / 1.26× energy-efficiency vs other CGRAs** — CGRA-vs-CGRA, energy only.
- **Single-core judgment:** extends D12c-2's census through 2024 with the same result:
  the best-to-date full-stack toolchain wins are vs an in-order core. Cortex-A53 is
  roughly 4–6× below a modern OoO core on these kernels; 9.1×/5 ≈ 1.5–2× gross, before
  the clock-frequency and per-kernel-selection discounts the census applies — landing
  back inside, or near, the 1.0–1.2× honest band once the baseline gap is honestly
  converted. [MODEL for the conversion; the raw 9.1× is MEASURED-in-paper]
- **Honest band:** 1.0–1.2× vs a modern OoO core on general code (unchanged from
  D12c-2); up to ~9× vs in-order embedded cores on regular kernels.
- **Cheapest falsifier:** pull ML-CGRA's evaluation table; prediction (D12c-2's, now
  extended): no ≥4.5 GHz OoO baseline anywhere in the 2023–24 additions. Confirmed for
  every 2024–26 item this session.

### E5 — MLIR CGRA control-flow framework (2025): the control-flow mapping gap is being attacked; the win is compiler-vs-compiler
- **Evidence class:** [MEASURED, in-paper; cross-ref RT-ext3 which first logged the
  citation]. arXiv 2508.02167.
- **Mechanism/novelty:** an MLIR-based framework adding control-flow management (loops,
  branches) to CGRA mapping as a compilation back-end, with feasibility guarantees
  under constrained hardware resources. Measured: **up to 2.1× runtime speedup over
  state-of-the-art prior CGRA compilation** on PolyBench/MiBench *including control
  flow*, "purely through compilation optimizations." The paper's existence is the
  datum: control flow remains *the* unsolved part of CGRA mapping in 2025 — exactly
  the class the campaign's E3.0 census found dominates real (non-kernel) code.
- **Single-core judgment:** 2.1× over prior CGRA compilers, not over a CPU; and it is
  simulation/FPGA-class work (no shipping CGRA silicon in the loop). Consistent with
  the thesis: the mapping problem's hard residue is precisely the code where CGRAs
  lose to OoO anyway.
- **Honest band:** 0× vs-OoO. **Cheapest falsifier:** the paper's own baseline table
  (compilers, not CPUs).

### E6 — Real CGRA silicon exists in 2024–26 — and none of it claims a vs-OoO number
- **Evidence class:** [MEASURED, taped-out silicon, in-paper; the open-ecosystem paper
  is an invited survey of the practice]. HyCUBE (4×4 CGRA, reconfigurable single-cycle
  multi-hop mesh — taped out, silicon-validated); SPEC (three taped-out prototypes,
  physical-design-friendly, frequency gains vs non-SPEC baselines — IEEE 2025/26); a
  4×8 open-source CGRA in SkyWater 130 nm (IEEE 2023); invited paper "Building an Open
  CGRA Ecosystem for Agile Innovation" (arXiv 2508.19090, 2025) documenting tapeout as
  a routine research practice.
- **Mechanism/novelty:** updates the DB's "real CGRA" frontier from X-28 (2023) to a
  2024–26 ecosystem where academic tapeouts are routine. The finding is what the
  silicon does *not* come with: not one 2024–26 silicon result claims performance vs a
  modern OoO core — the claims are energy, efficiency, frequency, or intra-CGRA.
  D12c-2's falsifier prediction ("no post-2015 result uses a ≥4.5 GHz OoO baseline")
  is now verified through 2026 silicon.
- **Single-core judgment:** compliant hardware class; no transferable single-core gain.
- **Honest band:** 1.0–1.2× vs-OoO stands. **Cheapest falsifier:** none needed for the
  negative (absence verified by search); the positive form is E7's 2027 measurement.

### E7 — Ubitium: the first commercial standalone-CGRA bet — taped out, zero measured numbers
- **Evidence class:** [SPECULATIVE — vendor claims only; no measurements exist].
  German startup (founded 2024, $18 M seed): a "Universal Processing Array" of 256
  RISC-V-ISA PEs in a 16×16 grid claiming CPU/GPU/DSP/FPGA replacement, runtime
  reconfiguration, Linux without a host controller; tapeout announced, evaluation
  units planned 2027.
- **Mechanism/novelty:** the first attempt to ship a CGRA as *the* processor rather
  than an accelerator — i.e., the first entity with a commercial incentive to publish
  a vs-OoO general-code number, because their entire pitch is replacing the CPU. If
  the pitch were true at general-code level, it would falsify the thrice-refuted
  hypothesis (D12c-6) and the regularity law (D12c-5) commercially.
- **Single-core judgment:** single-core-pure by construction (one array, one stream).
- **Honest band:** unknown — no data. Prior probability from 40 years of the record:
  the general-code claims will not survive contact with a modern OoO core; the
  embedded/regular-workload claims will.
- **Cheapest falsifier / decision point:** when evaluation units ship (2027), run the
  campaign's T1/T2 kernels (Sattolo-corrected harness) against a same-class Cortex-A
  OoO part. This is the cheapest real-hardware test of the campaign's central question
  that will ever exist.

### E8 — CORRECTION: LOOPer is not a CGRA result (fixes RT-ext3's citation)
- **Evidence class:** [MEASURED, in-paper]. arXiv 2403.11522.
- **Mechanism/novelty:** LOOPer is a *learned polyhedral CPU-code optimizer* (LLVM
  Polyhedral backend class): **1.84× geomean over the Tiramisu autoscheduler and 1.42×
  over Pluto on PolyBench** — compiler-vs-compiler on CPUs. RT-ext3 listed it among
  CGRA/dataflow mapping results; it belongs to the D5/compiler lane. Its numbers say
  nothing about the CGRA mapping problem — though the 1.84×-over-the-previous-best
  spread is the same phenomenon as E2's: scheduling/mapping quality still has 2×
  inside its own field, in *both* communities.
- **Single-core judgment:** CPU-side, single-core, T3-relevant only as evidence that
  polyhedral scheduling headroom over existing autoschedulers exists on ordinary CPUs.
- **Honest band:** 1.84× vs Tiramisu / 1.42× vs Pluto; unmeasured vs -O3/PGO baselines
  in the sources consulted. **Cheapest falsifier:** none needed (classification fix).

---

## TOP-3

1. **The mapping problem is not solved — by the field's own 2026 verdict (E1), by the
   structure of every 2024–26 measured result (E2/E3/E5: all intra-CGRA comparisons),
   and by the verified absence of any post-2015, now extended through 2026,
   CGRA-vs-modern-OoO measurement (E4/E6).** The campaign's central question gets the
   same answer from the toolchain lane that it got from the architecture lane: the
   ~1.0–1.2×-vs-OoO picture is unchanged. [ACADEMIC + MEASURED-in-paper]
2. **Rewire (DAC'25) is the strongest "mapping got better" datapoint — 2.1× QoR /
   13.5× compile time — and simultaneously the proof that the field's success metric
   never includes the CPU (E2).** A ≥2× spread between a field's own mappers is itself
   evidence of an unsolved problem; a solved mapping problem would have no headroom
   left to measure mappers against each other. [MEASURED, in-paper]
3. **Ubitium (E7) is the single cheapest future falsifier of the campaign's central
   question: a commercially-motivated, standalone, RISC-V-compatible CGRA with
   evaluation units planned 2027.** When units ship, the campaign's own T1/T2 harness
   against a same-class OoO part is a one-day experiment that would settle, on real
   shipping-class silicon, what 40 years of papers have only ever shown against
   in-order baselines. Until then: [SPECULATIVE], prior heavily against.

## What I could not verify (dropped or flagged)

- ML-CGRA's exact baseline configuration tables (full PDF not parsed; the 9.1×-vs-A53
  identity rests on search-level summaries of the paper record) — flagged in E4,
  evidence class downgraded accordingly.
- Exact node counts / technology nodes for the HyCUBE and SPEC tapeouts (claimed
  silicon-validated via the open-ecosystem invited paper; per-chip measured frequency
  tables not pulled within budget) — E6 carries the existence claim only.
- Any 2024–26 claim of CGRA mapping "solved" — searched for deliberately; none found;
  absence reported as a finding, not assumed.
