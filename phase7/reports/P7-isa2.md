# P7-isa2 — ISA levers for dependency-bound code: x86 vs AArch64, tile/predicate machinery, deferred-load semantics

**Phase 7 frontier specialist, worker 2 of 6, frontier "ISA and HW/SW co-design".**
Date: 2027-01-01. Method: deconfliction grep of `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`
(headings + targeted greps), `phase7/RECONCILIATION.md`, `phase7/reports/` worker-1
reports, and the phase-7 blind scout `phase7/blind/blind-isa.md`; then 10 successful
web searches (3 HTTP-429 rate-limit events, backed off 45–90 s per campaign rule)
with primary-source verification (Arm architecture docs, ACM/IEEE/arXiv records,
travisdowns uarch-bench, LLVM/mimalloc issue trackers, TOSTING/ARCS'23 PDF).

## 0. DECONFLICTION — what the DB already covers (anchored, NOT re-logged)

- **Deferred-fault machinery**: Elbrus E2K [PROVEN-shipped], Itanium ALAT ledger with
  measured recovery tiers 0/8/18/~200 cycles (D9H4-4), M-Machine sentinel loads —
  covered at mechanism level.
- **The serial-chain endgame E9'** (Ravenel HPCA'25 speculative dependent-load issue,
  speculative VA→PA, runahead/AVD/DVR) — covered by d2-exec1/2/3.
- **Memory-dependence prediction / store sets** (ISCA'98 → color sets) — covered by
  d2-exec3.
- **AMU/AMI "Asynchronous Memory Access Unit"** (TCAS 2024, arXiv:2404.11044): its
  **2.42× µs-regime figure is in FINDINGS_MAP and already AUDITED** — "cannot transfer
  to DRAM latency; honest core-side hardware ceiling ~1.3–1.6×".
- **AMAC** software async chaining (PVLDB'16, 4.3×), IMV (PVLDB'20), Chen'04 group
  prefetching — covered via RT-ext2.
- **Near-memory pointer chasing** (IMPICA ICCD'16, Tesseract, UPMEM single-DPU
  negative) — covered by d12-alt2.
- **Gather/scatter tax** (Spatter, 3–8× slower than linear), **VPCONFLICT**, the
  **AArch64 `prfm` folded-addressing landmine** (d3-mem4), **SVE has no
  conflict-detection instruction** — covered.
- **blind-isa** (this frontier's scout, no repo access) covered AMX/SME for *matmul*
  (8–14×), AES-NI-class fused ops, predicated VL-agnostic vectors, PEXT negative
  control. My assignment's novel surface — **the x86-vs-AArch64 ISA comparison for
  dependency-bound code, load-pair/post-index effects, tile/predicate machinery for
  NON-SIMD-friendly code, and the deferred/asynchronous-load ISA-semantics
  literature family — is uncovered**; everything below fills exactly that gap.

---

## E-ISA2-1 — The x86-vs-AArch64 ISA delta for pointer chasing is enumerable and small: 1.0–1.15× [MEASURED-parts / MODEL-composite]

- **Mechanism.** For a dependent hop `next = *(cur + off)`, both ISAs fold the
  addressing into one instruction with no extra cycle: x86 `mov rax,[rax+off]`,
  AArch64 `ldr x0,[x0,#off]`; both also offer free scaled addressing
  (x86 SIB `[base+idx*8]`, ARM `[x1,x2,lsl #3]`). The *enumerable* ISA deltas are:
  (a) 31 vs 16 GPRs → fewer spills in pointer-heavy code; (b) LDP/STP pair ops
  (see E-ISA2-3); (c) post-index address-update forms x86 lacks (see E-ISA2-3);
  (d) AArch64 `LDNP` non-temporal pair loads for streaming structures; (e) x86's
  store→load disambiguation machinery absent on ARM (E-ISA2-2). Everything else
  people attribute to "the ISA" on pointer chasing (loads/cycle, queue depth,
  MLW) is microarchitecture, not ISA.
- **Evidence.** Arm A64 ISA reference (addressing forms); Intel SDM SIB
  addressing; the 2026 arXiv:2604.18896 assembly-level ARM-vs-x86 study explicitly
  concludes performance differences are **platform-level, not ISA-attributable**
  (their own finding; their branch-heavy kernel ran *faster* on x86) [MEASURED,
  third-party, platform-confounded]. travisdowns uarch-bench for the x86-specific
  mechanisms. The campaign's own anchor — serial pointer chasing is
  compiler-immune at 1.08× (resolvable band 1.0–1.25×) — bounds the ISA layer
  even harder: an ISA cannot rewrite a dependency chain.
- **Single-core judgment:** real but capped. The ISA *shape* differences buy
  instruction-count and spill relief, never chain-latency relief.
- **Honest band:** **1.0–1.15×** on dependency-bound code from all enumerable ISA
  deltas combined (register count is the largest single term; APX, E-ISA2-7,
  addresses exactly that term). Anything larger measured "between ISAs" is µarch.
- **Cheapest falsification (½ day):** paired hand-assembly microbench, same
  algorithm, both ISAs, L1/LLC/DRAM-resident arrays, isolating each delta
  (spill-rich vs spill-free forms; LDP vs 2×LDR). Prediction: DRAM-resident
  identical-chase ratio ~1.00±0.03; spill-rich multi-pointer code shows the
  1.05–1.15× register-count effect.

## E-ISA2-2 — Memory-model asymmetry: x86 TSO's speculation tax vs ARM's free hoisting — 1.0–1.1×, regime = store-then-load-dependent phases [MEASURED / ACADEMIC]

- **Mechanism.** Under x86 TSO, a load that turns out to depend on an
  older store forces a **memory-order machine clear** (~10–20+ cycles measured on
  Skylake, up to ~40 reported) — the price of the store-order guarantee is
  load-speculation bookkeeping the ISA forces on every store→load pair. AArch64's
  weak ordering lets the core hoist loads above may-alias stores with *no*
  architectural event; acquire/release (`LDAR`/`STLR`) is paid only where the
  source code asked. Apple silicon ships a per-thread **hardware TSO toggle**
  because Rosetta 2 needs it — and measured on that silicon, **TSO mode is ~8.94%
  slower than native weak ordering** (TOSTING, ARCS 2023) — the only direct
  weak-vs-TSO same-silicon number found.
- **Evidence.** travisdowns/uarch-bench "Memory Disambiguation on Skylake"
  [MEASURED, practitioner, PMU `MACHINE_CLEARS.MEMORY_ORDERING`];
  Wrenger et al., "TOSTING: Investigating Total Store Ordering on ARM", ARCS'23 +
  "Analyzing the memory ordering models of the Apple M1" (ScienceDirect 2024)
  [MEASURED on M1]; Apple Virtualization docs (TSO acceleration for Rosetta)
  [PROVEN-shipped]; Huang & Hilton's decoupled-load paper quantifies the
  compiler-side value of hoisting loads above may-alias stores: +8.4% geomean in
  a static-schedule regime (E-ISA2-6).
- **Novelty vs DB:** the DB has memory *dependence prediction* (d2-exec3) but no
  entry prices the *ISA-level* ordering-model asymmetry, and none records the
  8.94% same-silicon TSO constant.
- **Single-core judgment:** zero effect on pure dependent chains (no stores on the
  chain); real for interleaved store/load phases — GC marking with in-place
  pointer writes, insert-then-lookup, mark-and-sweep barriers, shadow-memory
  writers on hot read paths.
- **Honest band:** **1.0–1.1×** (delete machine-clears + hoist loads); near-zero
  on chase-only kernels.
- **Cheapest falsification (1 day):** single-thread kernel alternating a store to
  a rotating slot with dependent loads from the same cache lines (write-marking
  chase); compare `MACHINE_CLEARS.MEMORY_ORDERING` counts and wall-clock against
  an ARM build of the same kernel; verify the ~9% TSO-mode penalty reproduces
  via TSOEnabler-class toggle or Apple's virtualization TSO flag.

## E-ISA2-3 — LDP/STP and post-index: one-instruction MLP for two chains, with a documented pathology class [MEASURED, mixed]

- **Mechanism.** AArch64 `LDP X0,X1,[X2]` is one µop that brings back two
  independent values — i.e., the ISA lets a *single instruction* express the
  two-way MLP the campaign's E1 law (successor-prefetch × batch, k≥4 dependent
  streams) otherwise needs k software streams for. Two independent chains chased
  via `ldp` of (next₀, next₁) update both heads with one instruction per hop.
  Post-index (`ldr x0,[x2],#8`) folds the address advance into the load — an ADD
  x86 must spend, though x86's offset-folding usually removes that ADD anyway
  (E-ISA2-1), so the *net* post-index win is code density, not cycles.
- **Evidence.** Arm A64 reference (pair forms; single-µop dispatch on
  Cortex-A76+/Neoverse/Apple per vendor-adjacent docs) [SPEC + MEASURED-shipped].
  The negative side is primary-sourced: **LLVM issue #246328** — forming an
  `ldp` of values stored in the *previous* loop iteration is **slower than two
  `ldr`** (store-forwarding/pairing pathology); **mimalloc issue #1433** —
  paired `ldp/stp` on adjacent `mi_page_t` fields made malloc+free **27–29%
  slower**. Community pairing sweeps report 5–15% wins on spill-heavy kernels
  and ~5.4% cycles/iteration on X25519 (Neoverse N2) — secondhand, de-rated.
- **Novelty vs DB:** the DB's only AArch64 addressing entry is the `prfm`
  folded-addressing landmine (d3-mem4); the LDP-as-MLP affordance and its
  measured pathology class are new.
- **Single-core judgment:** the interesting claim is ISA-expressed MLP on
  *interleaved* dependent chains — exactly the E1 exception's shape — but no
  published measurement of LDP-driven dual-chain chasing exists; treat the
  upside as design, the pathology as measured.
- **Honest band:** **0.71–1.15×** — genuinely two-sided: 1.0–1.15× on
  independent-pair loads; the documented failures (dependent store-reload pairs)
  reach **0.71×** (mimalloc's −27–29%).
- **Cheapest falsification (½ day):** dual-chain chase microbench, `ldp` form vs
  two-`ldr` form vs two independent `ldr` chains interleaved by hand, L1/DRAM
  residency sweep; then A/B the LLVM `-mllvm` pair-forming toggle on a
  spill-heavy campaign kernel looking for the mimalloc sign flip.

## E-ISA2-4 — SME/SME2 tile machinery for non-SIMD-friendly code: a boundary ruling, not a lever [SPEC + SPEC-vendor]

- **Mechanism.** SME2 adds ZA tiles with multi-vector load/store/permute, LUT
  instructions, and a streaming mode; the documented benefit classes are GEMM,
  DSP, and LUT-based byte classification (Arm SME2 programmer's guide/learning
  paths; Lemire's SVE2 JSON-classification work is the vector cousin of the LUT
  pattern). For *dependency-bound* code the only plausible re-use is ZA as a
  software-managed register file for batched dependent lookups — i.e., ZA tiles
  as the ISA-visible state for a hardware BatchedDependentLoad: issue K hop
  prefetches into ZA rows, one instruction consumes K heads.
- **Evidence.** Arm SME2 docs/LUT blog [SPEC-vendor]; arXiv:2512.02371
  ("Pushing Tensor Accelerators beyond MatMul in a User-Schedulable Language")
  demonstrates AMX/SME-class tiles on non-GEMM workloads but reports no
  dependent-chain result [ACADEMIC]. **No measured SME2/AMX win on
  dependency-bound code exists anywhere found in 10 searches — the honest
  finding is the absence.**
- **Novelty vs DB:** blind-isa covers AMX/SME for *matmul* (8–14×); the DB's only
  non-matmul tile note is the D12a-08 co-processor-rule. The "ZA-as-batch-window"
  proposal and the absence-of-evidence ruling are new.
- **Single-core judgment:** in-bounds under the DB's core-attached-engine rule
  (D12a-08) but currently unbacked by any measurement. The campaign's own
  saturation-cancellation law predicts ZA-batching composes with nothing
  (batch×anything ≈ 1.0×) unless E1's dependent-stream condition holds.
- **Honest band:** **1.0× for true dependent chases today** (no evidence above
  1.0); the speculative ZA-batch design inherits BatchedDependentLoad's
  1.2–1.7× band ceiling and adds ISA-state plumbing. Explicitly dropped: any
  SME matmul number as evidence for this lane — unrelated speedups, not
  multiplied.
- **Cheapest falsification (2 days):** on Graviton4-class SME2 hardware, code the
  dual-chain ZA-hop kernel from E-ISA2-3 (multi-vector loads as the batch
  issue); if the ZA-batched form beats the hand-scheduled LDP form by <5% on
  dependent chains, the lane closes as negative.

## E-ISA2-5 — SVE2.1 first-faulting loads (LDFF1/FFR) + predicate-as-counter: the ISA semantics that legalize speculative over-read of irregular structures [SPEC + ACADEMIC anchor]

- **Mechanism.** `LDFF1` loads a vector of gathered addresses, suppressing faults
  on all lanes after the first, recording the lane in the First-Fault Register
  (readable via `RDFFR`); with predicate-as-counter (`PFIRST`, `PTRUE`, `WHILELO`)
  the vectorized loop can count active lanes, not mask lanes. Together they make
  *speculative over-read with precise fault recovery* a first-class ISA semantic:
  a vectorized traversal of a linked/short-record structure can overshoot the
  last element safely and learn where it stopped — no page-boundary fixup code,
  no mask-gather fault dance, no x86-style per-lane exception machinery.
- **Evidence.** Arm SVE/SVE2 architecture docs (LDFF1, FFR, RDFFR, SETFFR)
  [SPEC]; the performance *tax* side is DB-anchored: Spatter shows gathers
  3–8× slower than linear access, and the DB notes SVE lacks conflict-detection —
  so LDFF1 changes the *legality* of speculation, not the gather bandwidth.
- **Novelty vs DB:** not present; the DB's vector-irregular entries cover gather
  cost and VPCONFLICT, not fault-suppressed speculative traversal semantics.
- **Single-core judgment:** a real enabler for vectorizing scan-class irregular
  code (short-record lists, string scanning, small open-addressing runs) where
  the x86 alternative is masked gather with exception fixup; NOT a dependent-chain
  lever — a chase's next address still needs the previous load.
- **Honest band:** **1.1–1.5×** on scan/overshoot-vectorizable irregular loops
  vs the best legal x86-class alternative; **1.0× on dependent chases**.
- **Cheapest falsification (1–2 days):** vectorize a short-record table scan two
  ways on Neoverse V2/Grace (LDFF1 + predicate-as-counter vs masked-gather-free
  scalar-fallback form); if the LDFF1 form's margin over the scalar fallback is
  <10%, the semantic's value is implementation convenience, not speed.

## E-ISA2-6 — The deferred/asynchronous-load ISA-semantics family: a taxonomy, one measured same-silicon constant, and the software bridge already built [ACADEMIC / MEASURED-bridge]

- **Mechanism.** Research ISAs that split a load into *issue* and *commit*
  semantics, in four generations: (1) **OUTRIDER** (ISCA 2011): ISA extensions for
  decoupled strands on a FIFO interface — an in-order core tolerating latency
  like an OoO one; (2) **Decoupling Loads for NISC** (Huang & Hilton, IEEE 2016):
  split load into data-access and register-write instructions so the access can
  be hoisted above may-alias stores and branches; +8.4% geomean on a MIPS model;
  (3) **RISC-V AME** (CARRV 2022, Wang et al.): async load/store extension,
  decoupled request/response hardware; (4) **AMU/AMI** (TCAS 2024): async
  instructions + AMU with deep outstanding-request capacity — 2.42× avg at 1 µs
  far-memory latency, 26.86× GUPS at 5 µs — **already audited by this campaign**:
  the win scales with latency; at DRAM (~110 ns/hop) the honest core-side
  ceiling is ~1.3–1.6×. Itanium's chk/ALAT ledger (D9H4-4) prices the
  commit-side machinery at ~0.09 cycles/hoisted load — the constant that makes
  any of these semantics cheap to *support*, expensive to *schedule*.
- **Evidence.** OUTRIDER: +23–131% over single-threaded cores, up to +87% over
  4-way SMT on data-parallel workloads [SIMULATED, peer-reviewed]; NISC
  decoupled loads: +8.4% geomean [SIMULATED, IEEE]; AME CARRV'22 [SIMULATED];
  AMU/AMI numbers as above [MEASURED-simulated, audited in-campaign].
  **Campaign-internal bridge now measured:** E-BDL built and ran the
  `BatchedDependentLoadPass` LLVM prototype — it recovers ~100% of the manual
  batch gap on its test kernel, i.e. the compiler half of async-load semantics
  works without any ISA change.
- **Novelty vs DB:** AMU/AMI is DB-covered; **OUTRIDER, NISC-decoupled-loads, and
  RISC-V AME are absent**; the four-generation taxonomy and the
  latency-scaling honest band across the whole family are new DB content.
- **Single-core judgment:** every member of the family multiplies *outstanding
  memory parallelism*, which only pays where latency is long — the campaign's
  L7 regime law already says probe workloads are miss-throughput-bound, and the
  audited AMU verdict caps the DRAM-regime payoff. The family's real value for
  a 10× single-core portfolio is as the ISA form the BatchedDependentLoad
  software pass would compile *to* if hardware adopted it.
- **Honest band:** far-memory/µs regime: **2.4–27×** (AMU, audited);
  **DRAM-regime single core: 1.3–1.6×** (audited ceiling, family-wide);
  static-schedule regimes: ~1.1× (NISC). Never multiply the µs-regime numbers
  into the campaign's 110 ns/hop kernels.
- **Cheapest falsification (1 day):** ChampSim in-order core + AME-class async
  load FIFO at 110 ns latency on the campaign's chained kernel — if the modeled
  gain over E-BDL's software-batched form is <10%, hardware async-load semantics
  add nothing beyond what the pass already recovers.

## E-ISA2-7 — Intel APX (32 GPRs, no-flags loads): x86-64 buying back AArch64's register-file advantage [SPEC-vendor]

- **Mechanism.** APX doubles GPRs 16→32, adds no-flags (NF) instruction forms
  that kill flag false-dependencies, and keeps encoding backward-compatible via
  a new prefix. For pointer-heavy code the binding term is spill traffic, not
  chain latency: more live pointers in registers = fewer loads/stores around the
  chain.
- **Evidence.** Intel's APX technical article: **~10% fewer loads and >20% fewer
  stores on SPEC CPU 2017 integer** under simulation [SPEC-vendor-simulated —
  no silicon exists; treat as an upper bound on instruction-count relief, not a
  speedup].
- **Novelty vs DB:** absent; E-ISA2-1's register-count term (31 vs 16) is the
  AArch64 side of the same coin — APX is its x86 answer.
- **Single-core judgment:** instruction-count relief on spill-rich pointer code;
  nothing for true dependent chains (consistent with the 1.08× compiler-immunity
  anchor — a chase is immune even to a perfect scheduler).
- **Honest band:** **1.0–1.1×** on spill-rich irregular code once silicon ships;
  **1.0×** on spill-free dependent chases.
- **Cheapest falsification:** none possible until APX silicon; interim: measure
  the AArch64-vs-x86-64 spill-rich delta on shipping silicon as the proxy
  (folds into E-ISA2-1's falsifier).

---

## TOP-3 for the 10×-single-core question

1. **E-ISA2-6 — the deferred/asynchronous-load ISA family, honestly banded: 1.3–1.6× in the DRAM regime, already half-proven in software by E-BDL's measured LLVM pass.** The only ISA lane that touches the campaign's serial-chain endgame (E9') with numbers; the software bridge exists and measured ~100% gap recovery on its kernel. The 10× multiplier never comes from here — but this is the family that makes the batch lever durable across ISA generations.
2. **E-ISA2-2 — the memory-model asymmetry with its one same-silicon constant (TSO ≈ −8.94% on Apple M-class; x86 machine-clears ~10–20+ cycles on disambiguation failure).** A priced, falsifiable x86-vs-AArch64 difference with a concrete regime (store-then-load-dependent phases) the campaign's GC/barrier-heavy kernels may hit; zero on pure chases.
3. **E-ISA2-1 — the boundary ruling: the x86/AArch64 ISA delta for dependency-bound code is enumerable and caps at 1.0–1.15×.** Closes the "would a different ISA help pointer chasing?" question with a named list of mechanisms (registers, LDP, post-index, ordering speculation) and kills platform-confounded cross-ISA speedup claims by construction.

## Explicitly dropped / unverifiable

- All "40% faster LDP in prologue code" and "15.13% on Apple M4 Pro" pairing
  figures — blog/PR-grade, secondhand; recorded only as directionally-consistent
  de-rated corroboration.
- SME2 wins on DSP/satellite and binary-NN workloads — real per Arm blogs, but
  unrelated to dependency-bound code; not carried (no multiplication of
  unrelated speedups).
- The AMU 26.86× GUPS figure — µs-regime, already audited as non-transferring.
- Any AMX/Apple-AMX undocumented-unit performance — never documented by the
  vendor; unanchorable.

## Sources

- Arm A64/SVE/SME2 architecture references (LDFF1/FFR, LDP/STP, SME2 ZA/LUT,
  addressing modes): developer.arm.com DDI0584/DDI0602, learn.arm.com SME/SVE
  insights, SME2 programmer's guide (support.arm.com/documentation/109246).
- Wrenger et al., "TOSTING: Investigating Total Store Ordering on ARM," ARCS
  2023 (sra.uni-hannover.de PDF) + "Analyzing the memory ordering models of the
  Apple M1," J. Systems Architecture 2024; Apple Virtualization "Accelerating
  the performance of Rosetta"; saagarjha/TSOEnabler.
- travisdowns/uarch-bench wiki, "Memory Disambiguation on Skylake."
- LLVM issue #246328 (LDP slower than two LDR); microsoft/mimalloc issue #1433
  (LDP/STP pairing 27–29% slower on malloc/free).
- Kim et al., "Asynchronous Memory Access Unit," ACM TACS/TCAS 2024
  (arXiv:2404.11044); Wang et al., RISC-V AME, CARRV 2022; OUTRIDER, ISCA 2011
  (dl.acm.org/10.1145/2024723.2000079); Huang & Hilton, "Decoupling Loads for
  Nano-Instruction Set Computers," IEEE 2016.
- Intel APX technical article (intel.com developer).
- arXiv:2604.18896 (ARM vs x86-64 assembly-level study); arXiv:2512.02371
  (tensor tiles beyond matmul); arXiv:2505.09462 (SVE on Grace/Neoverse V2).
- Campaign-internal: E-BDL.md (measured pass), d2-exec3.md, d9-hist4.md
  (Itanium ledger), d12-alt2.md (IMPICA/PIM), d3-mem4 (prfm landmine),
  FINDINGS_MAP (AMU audit, L7 law, 1.08× compiler-immunity).
