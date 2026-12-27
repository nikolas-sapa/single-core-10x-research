# W1-S4 — Supercomputer Heritage Scout: what single-core 10× can still harvest

**Worker:** W1-S4 (Phase 5, Wave 1). Method: 9 targeted web searches + citation chaining +
repo-wide dedup grep against phase2/3/4 and the compendiums.
**Dedup state:** I-structure/full-empty *memory semantics* (phase2/lane2 §1.1), MTA/XMT as
machine (negative, phase4/D1), EDGE/TRIPS (phase2/lane1/3), async-load ISAs AMU (phase2/lane2
§1.3), cp.async-class deferred copy (phase4/D3) are all catalogued. Four **mechanism families
below are absent from every catalogue** and are staged as new entries.

---

## What was already known (do not re-claim)

- Full/empty bits on memory words as async-completion objects (Arvind & Nikhil; TTDA/Monsoon
  concept level) — phase2/lane2 §1.1.
- MTA/XMT SC-REJECTED as TLP machine; full/empty bit salvaged as "substrate" (phase4/D1).
- cp.async-class deferred-copy ISA, proven on GPUs, absent in CPU ISAs (phase4/D3).
- EDGE/TRIPS hand-vs-compiled lesson (phase2). VLIW/EPIC excluded.

---

## NEW ENTRIES (staged for coordinator merge — not edited into NOVELTY_DB.md)

### N-S4-1. Element-count vector chaining: readiness as a counter, not a writeback (Cray X-MP lineage)

- **Mechanism.** On the Cray X-MP (1983), a vector functional unit began delivering results
  into its destination V-register after the first element landed; a *dependent* vector
  instruction chained onto it immediately, reading element 0 while the producer was still
  filling element 63. Readiness was tracked **per vector register by an element counter**
  (register file state = "N elements valid"), not by instruction-retirement state. Chaining
  composed across functional units *and* the two-load/one-store memory ports in a single
  expression, giving effective depth-unlimited in-flight dataflow chains through registers.
- **What is lost in modern ISAs.** On AVX-512/SVE/RVV, a dependent vector instruction waits
  for the producer's *full-register* writeback (~4–5 cycle FMA latency per dependent link);
  no shipped CPU ISA exposes element-granular readiness across instructions. The dependency
  chain of `C = A*B + C` over a long vector is therefore latency-bound per link, exactly the
  serial-chain wall the campaign identified — Cray solved it with a counter per register.
- **Strongest evidence.** Cray X-MP functional description manuals (HR-3020) and the
  Computer History Museum X-MP texts describe automatic chaining with concurrent
  fetch/arith/store [ACADEMIC — primary manuals, 1983–88]. Chaining + 3 memory ports is the
  standard cited reason X-MP sustained >2× Cray-1 rates on AXPY-class chains
  (CAAQA Appendix G lineage) [ACADEMIC]. I could **not** verify the oft-repeated claim that
  Knights Corner/Knights Landing VPUs supported chaining (only book-chapter folklore found)
  → dropped as unverifiable.
- **Why missed.** The compendium treats vectorization as an ISA throughput class (E1, 2–8×,
  measured) and never examined the *register-readiness semantics* that made Cray pipelines
  behave like hardware dataflow. Phase 4's D3 deferred-copy entry is the closest relative
  (memory side); the **register side** — readiness-counted vector registers — was never
  catalogued.
- **Single-core compliance.** Perfect: chaining is a single-pipeline ILP mechanism; Cray-1/2
  were uniprocessors at the vector level. It shortens latency chains rather than adding
  bandwidth, so it should compose **differently** with the campaign's saturation law than
  prefetch/batch (which add MLP) — testable, not assumed.
- **Cheap falsifier.** (1) Microbenchmark: dependent AVX-512/NEON FMA chain throughput vs
  independent chain — if the latency tax per link is already hidden, the idea is dead (a
  day on the existing harness). (2) Software emulation: strip-mine into VL-length chunks and
  software-pipeline the chunk boundary (issue chunk i+1's dependent op as soon as chunk i's
  result is partially ready — approximated by unroll-and-jam, i.e., the Pai MICRO'99
  primitive already in the DB); if a hand-chained variant of the W2 kernel beats plain SIMD
  after layout (the 1.48× config), the mechanism is real and worth an ISA note.
- **T-targets:** T2 (compose with layout+SIMD on W2 kernel), T1 (any stencil/AXPY segment).

### N-S4-2. In-memory dependence tracking: the Monsoon Explicit Token Store as an unbounded single-core window

- **Mechanism.** Monsoon (Papadopoulos & Culler, ISCA 1990) executed a *dynamic dataflow
  instruction set on a conventional single pipelined PE* (~8 stages). Instead of holding
  waiting instructions in an on-chip scheduler, each activation's frame lived in **local
  memory with presence bits**; when the second operand of a pending instruction arrived, the
  hardware matched the pair *in the frame store* and injected one ready instruction into the
  pipeline. The scheduling window is therefore **as large as local memory**, and the on-chip
  scheduler only ever sees ready instructions. Cost: one extra memory touch per rendezvous;
  the pipeline never stalls on absence of parallelism — it stalls on the match path.
- **Why missed.** Phase 2 catalogued I-structures (the *memory-side* full/empty semantics)
  but framed the lineage as async loads/futures. Nobody extracted the **scheduler-window
  implication**: the campaign's window-scaling entries (kilo-instruction windows, CRIB,
  CFP, load-slice) all scale *on-chip* state; Monsoon is the only built machine that proved
  the window can live in memory with hardware matching — i.e., a 4th lever for the
  serial-chain wall, complementary to the three in phase4/SYNTHESIS §2.
- **Strongest evidence.** Monsoon: An Explicit Token-Store Architecture, ISCA 1990
  (Papadopoulos & Culler; also *The Explicit Token Store*, J. Parallel & Distributed
  Computing 1990) — mechanism PROVEN in a real 8-PE prototype [ACADEMIC/MEASURED at
  machine level]. Known post-mortem: absolute per-PE speed lagged contemporary workstations
  (prototype-era; the *mechanism*, not the clock, transfers). *T (Nikhil, Papadopoulos,
  Arvind, ISCA 1992) and P-RISC carried the split-phase/scheduling side forward and are the
  compiler-side antecedent of the campaign's cp.async-class entry [ACADEMIC].
- **Single-core compliance.** Monsoon's PE is a single pipelined core executing dataflow —
  the closest thing ever built to an "infinite-window single core". Compliance is exact;
  the open question is whether the match-in-memory path's cost is smaller than the
  kilo-instruction CAM cost it replaces. This interacts with phase4/D1's readiness-tagged
  memory salvage: Monsoon is the *implementation evidence* that tag-in-memory matching was
  built and worked.
- **Cheap falsifier.** In the E2f probe, emulate ETS semantics in software on the W2
  hash-join: waiting consumers poll an in-L1 frame array updated by producers (matching done
  by a small unrolled scan), with the consumer's registers freed immediately on issue. If
  the emulation recovers IPC on the pointer-chase/serial-chain segments beyond the measured
  batch/breakup point, the mechanism prices in; expected result: helps exactly where the
  serial-chain levers (Revelator, CHERI-picking, ordered-shred) help — compare against
  ordered-shred emulation (already queued, phase4/SYNTHESIS §5.6) in the same run.
- **T-targets:** T1 serial chains (the residual wall), T2 secondarily.

### N-S4-3. Register-resident full/empty bits (Denelcor HEP): readiness state in the register file

- **Mechanism.** In the Denelcor HEP (Jordan, ~1978–82), **every register and memory word
  carried a full/empty bit**: reading set the location empty, writing set it full; a read of
  an empty register (or write of a full one) halted the issuing process. This made register
  reuse self-describing: the hardware *knows* a register is dead the moment its consumer
  reads it.
- **Why missed.** HEP appears nowhere in the repo. Phase 4 catalogued full/empty *memory*
  bits and dead-value/kill-instruction *renaming* (Roth MICRO'97; Butts–Sohi ASPLOS'02) as
  separate entries; HEP is the missing prior art that unifies them — register readiness
  bits give dead-value detection and zero-cost register recycling without rename tables.
- **Strongest evidence.** HEP architecture reports and Jordan's HEP Fortran work
  [ACADEMIC; archive.org HEP papers collection]. **Measured negative worth keeping:** a
  single HEP process capped at ~1.25 MIPS of the PEM's 10 MIPS (one instruction per process
  in the pipe; full rate needed ≥8 processes) — hard confirmation that per-process
  interleaving is TLP, not single-core ILP [MEASURED]. The register-readiness *primitive*
  survives the rejection; the machine does not.
- **Single-core compliance.** The primitive itself is single-core-compliant (it tracks
  readiness of one stream's registers). HEP's IPC numbers must never be cited as
  single-core evidence.
- **Cheap falsifier.** Software shadow: none directly (no RF state bits in software).
  Hardware-cost probe only: extend the phase4 D3 dead-value analysis — count registers
  whose last-read time is statically known in the W2 kernels (profile read-before-write
  distances) to estimate how many renames a readiness bit would save vs ROB-based freeing.
  If ≈0, drop.
- **T-targets:** T2 (scheduler/window pressure on W2), weak for T1/T3.

### N-S4-4. The CDC 6600 scoreboard's functional-unit dependency matrix: hazard state O(FUs), not O(instructions)

- **Mechanism.** The 6600 scoreboard tracked hazards at *functional-unit granularity* via
  dependency matrices (which FUs feed which FUs, plus register tags), with in-order issue,
  OoO completion, and stall-on-WAR/WAW. Tomasulo (IBM 360/91, 1967) replaced this with
  distributed reservation stations + renaming + CDB, enabling WAR/WAW elimination and
  larger windows. What Tomasulo's victory buried: hazard bookkeeping that scales with
  **the number of functional units**, not with the instruction window — the strategic
  part of the design, per modern re-examinations, never even fully documented in the
  original patent.
- **Why missed (and why it matters now).** The campaign's window-scaling levers
  (kilo-instruction, CRIB, CFP, load-slice) all attack per-instruction scheduler state by
  partitioning or slicing it. An FU-granular dependency matrix with *register-renaming only
  where WAR/WAW actually bite* (profiled) is an unexplored hybrid for very large windows:
  O(FUs) matching state + selective renaming, in-order issue with OoO completion. IBM
  360/91's own buffers add the second lost trick: its load buffers fetched operands
  *before* issue-time dependence resolution — aggressive operand prefetch ahead of the
  scheduler (echoes the catalogued Ravenel HPCA'25 address-prediction result: +38.4% on
  in-order cores).
- **Strongest evidence.** Thornton's 6600 design (CDC report + his thesis) and Tomasulo,
  IBM JRD 1967 [ACADEMIC — canonical]; the "dependency matrices were the strategic,
  under-documented part" observation is documented in the Libre RISC-V M-Class CDC-6600
  re-derivation notes [ACADEMIC, secondary — treat as a lead, not a result]. No modern
  paper found that builds the FU-matrix + selective-rename hybrid for kilo-instruction
  windows → this is a genuinely unbuilt combination [THEORETICAL until simulated].
- **Single-core compliance.** Exact — single instruction stream, classic ILP machinery.
- **Cheap falsifier.** Analytic first: with k FUs and W window, compare scheduler-state
  scaling per-instruction (W×W or W×regs CAM) vs FU-matrix (k² bit-matrix + k tag
  comparators), using published window-area/power numbers (e.g., Palacharla's
  complexity-effective line, already in the DB as clustered schedulers). If the analytic
  case shows ≥2× scheduler-state reduction at equal IPC on the campaign's W2 profile
  (few FU types, long memory chains), escalate to a BookSim/gem5 window model.
- **T-targets:** T2 (enabler for window-scaling portfolio), T3 indirectly (simpler wide
  core for DBT targets — thin, do not over-claim).

### Strengthening citations for existing entries (not new entries)

- **CYBER 205 (CDC, 1981): memory-to-memory vector streams.** No vector registers; pipelines
  streamed operands from memory via input/output buffers; 16 *Result Address Registers*
  enabled "shortstopping" — forwarding an in-flight result as a source operand before
  writeback. This is **1970s–80s production prior art for phase4/D3's cp.async-class
  deferred-copy ISA** (memory-to-memory deferred motion) *and* for in-flight forwarding;
  a CPU "stream instruction" family would have direct supercomputer precedent. Also the
  extreme endpoint of the E2f layout finding (explicit movement beats cache-implicit
  behavior).
- **Cray-2's negative result:** no chaining, single memory port per CPU; compensated with
  4 background processes per CPU (TLP workaround). Confirms chaining × port-parallelism was
  the superadditive pair on X-MP — consistent with the campaign's composition-law framing
  (chaining = latency-chain shortener; ports = bandwidth; different bottlenecks).
- **IBM 360/91:** confirmed as the origin of everything Tomasulo kept (renaming, CDB,
  load buffers with operand prefetch ahead of issue). Loss vs scoreboard catalogued in
  N-S4-4; no separate entry warranted.

### Dropped threads (unverifiable or already covered)

- Knights Corner/Knights Landing "VPU chaining" — only book folklore; no primary evidence
  found. Dropped.
- Monsoon prototype clock-rate claims (400 kHz-class) — I could not pin a primary number;
  kept the mechanism claim only, flagged per-PE slowness as qualitative.
- Soviet/Multiflow-style heritage — out of scope (S3 covers Elbrus).
- "Modern full/empty-bit revival" search returned nothing newer than the already-catalogued
  Arm MTE/tagged-memory line (phase4/D1) — no new entry.

---

## T1 / T2 / T3 separation

| Target | Relevant staged entries | Honest status |
|---|---|---|
| **T1** (specific workload) | N-S4-2 (ETS window for serial chains — attacks the residual wall directly, alongside ordered-shred), N-S4-1 (chained stencil/AXPY segments) | ACADEMIC mechanisms, unbuilt combination; software shadows measurable in days |
| **T2** (representative suite) | N-S4-1 (compose with layout+SIMD on W2 kernel; distinct saturation behavior since it shortens chains, doesn't add MLP), N-S4-3 (window pressure), N-S4-4 (window enabler) | falsifiers designed; expect small single factors, real value in composition |
| **T3** (legacy binaries) | Nothing strong: chaining needs recompilation; scoreboard/ETS are new-core designs. Only thin hook: N-S4-4 simplification argument for DBT-host cores | do not claim T3 headroom from this scout |

## Composition-law notes

- N-S4-1 chains **shorten latency chains** — predicted to compose *differently* from
  batch/prefetch (same-bottleneck max() rule may not apply); must be measured, not assumed.
- N-S4-2/4 both attack scheduler state — likely redundant with each other (pick one per
  design point); N-S4-2 composes with the readiness-tagged-memory salvage already in
  phase4/D1 (Monsoon = its implementation evidence).

---

### Summary

Four staged entries, one prior-art upgrade (CYBER 205 → cp.async-class), two citations for
existing entries, two dropped threads. The single most campaign-relevant result: **Monsoon
is the only built machine that put the instruction-scheduling window in memory with
hardware matching** — the missing implementation evidence for the readiness-tagged-memory
substrate and a candidate 4th lever for the serial-chain wall.
