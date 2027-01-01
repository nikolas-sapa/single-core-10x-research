# D10-xdom (worker 2/6) — Cross-Domain Transfer II: GPU/DSIP/HPC/ML-Systems Techniques Reinterpreted for One Core

**Worker:** W2-D10b (Phase 6, division d10-xdom, slot 2/6). **Date:** 2027-01-01.
**Division scope assigned:** techniques from physics simulation, bioinformatics, signal
processing, and ML systems that generalize — warp-specialization reinterpreted
single-core, software pipelining from DSP compilers, register tiling from BLIS,
occupancy-style tuning for CPU caches, speculative decomposition from scientific
computing. Only single-core-pure transfers.

**Inputs read first (per rules):** `AGENTS.md`, `FINDINGS_MAP.md` (full),
`phase4/NOVELTY_DB.md` (full), `phase5/NOVELTY_DB.md` (structure + targeted reads;
2,422 lines swept by heading + grep), sibling phase-6 reports (`d10-xdom1.md`,
`d5-compiler1.md`, `d2-exec1.md`, `d12-alt1.md`, `f9a/f9b/f9d_crossdomain.md`),
`optimization_techniques/technique_compendium.md` + `_vol2.md` (L5, A2 rows read in
full), `phase4/d4_compiler_frontier.md` (§2 pipeliner/SPM sections), `phase4/d6_cross_domain.md`.

**Method:** 13 successful web searches (3 rate-limited → backed off ~30–45 s and
retried; per rule 4 no hammering). Primary sources chased to venue/author/baseline
where the search snippet gave enough; where it did not, the claim is labeled accordingly.
Output file only; no git; entries **STAGED** here, not merged into any DB.

---

## 0. Deconfliction — what I checked and what I will NOT re-log

Checked by full read + targeted grep against every DB above:

- **Software pipelines / decoupled access-execute** — catalogued
  (`technique_compendium.md` row L5, "PROVEN (DSPs), Smith 1982 lineage"). My
  pipelining entry (D10B-01) is about the *modulo-scheduling compiler machinery*
  (II computation, rotating registers, prologue/epilogue generation) and its 2024
  arrival on general-purpose ARM — a different, unlogged artifact — NOT the generic
  decoupling idea. Phase 4 d4 mentioned LLVM's `MachinePipeliner` only as a
  *dormancy note*; I deepen it with the upstream merge evidence and an honest
  measured band, crediting that prior note.
- **Blocking/tiling** — catalogued (compendium row A2, "2–30× cache-bound, PROVEN").
  My BLIS entry (D10B-02) is the *packing* (explicit copy-to-contiguous-buffer)
  discipline and the cache/TLB co-sizing rule (Goto), which A2 does not contain.
- **Cimple (PACT 2018)** coroutines-for-MLP — catalogued (phase4 D4). Cross-referenced
  in D10B-03, not re-logged.
- **Batch issue/use decoupling (E2f), saturation-cancellation law, layout-unlocks-SIMD**
  — catalogued (phase4 D7, [MEASURED]). D10B-03 (occupancy rule) is built ON these,
  cross-linked, not duplicating.
- **Dual-path/multipath/wish branches** — catalogued (front end, abbreviated DB).
  Ruled on in D10B-05 as the *already-catalogued* single-core reduction of one
  speculative-decomposition variant.
- **Event-driven simulation / speculative next-event in MD** — catalogued
  (phase3 rank 3, phase4 D6, phase6 d10-xdom1). Not touched.
- **Striped SIMD Smith–Waterman (Farrar)** — already referenced as a *baseline* by
  phase6 d12-alt1 (F4, FPGA entry); I do not stage it as a CPU technique.
- **Minimizer sketches, PPJoin, FMM, overlap-add** — catalogued (phase4 D6). Not touched.
- **HLS/SPM, e-graphs, AutoFDO, DBT-as-optimizer** — catalogued (phase4 D4). Not touched.

Nothing in this file duplicates any of the above. Every overlap is used as a
cross-link instead.

---

## 1. DISCOVERY D10B-01 — The modulo-scheduling machine finally landed on general-purpose cores (AArch64, LLVM upstream), and its real single-core value is as *infrastructure* for dependency-breaking transforms

**[PROVEN-shipped / ACADEMIC, in-paper numbers]**

- **Mechanism.** Iterative Modulo Scheduling (Rau, MICRO 1994 — schedule kernel of
  exactly II cycles on realistic machine models; the algorithm behind every serious
  DSP/VLIW compiler: HP-Labs HPL-94-115; Cydra-5, TI C6x lineage) computes a
  software-pipelined loop schedule with rotating registers, explicit prologue and
  epilogue. On out-of-order x86 this machinery was considered redundant (the OoO
  window already overlaps independent iterations). LLVM's target-independent
  `MachinePipeliner` (swing modulo scheduling) existed but shipped enabled only for
  Hexagon/PowerPC; **AArch64 support was merged upstream (LLVM PR #79589, late
  2023/early 2024, Fujitsu/Linaro, Kasuga)**, and the authors' own evaluation shows
  **5 llvm-test-suite tests >5% on Neoverse V1** [ACADEMIC, in-paper; MAD24-415].
- **Novelty vs DBs.** Phase 4 d4 noted the pass exists but "x86 pipelining is
  effectively dormant." The *new fact* the DB lacks: the machinery is no longer
  dormant — it is upstream, target-independent, and maintained, i.e., the
  prologue/epilogue/rotating-register infrastructure the campaign's
  `BatchedDependentLoad` design (phase4 D4) would otherwise have to rebuild by hand
  now exists in-tree.
- **Single-core applicability:** fully pure — one instruction stream, no threads.
- **Honest gain band:** as a standalone lever on an OoO core: **~1–3% suite-level;
  >5% on the specific loops where the OoO window was too small to overlap iterations**
  (long-latency in-order or small-window regimes are where DSP-style pipelining
  historically pays 2–4× [ACADEMIC, VLIW DSP literature]). As *infrastructure* for
  the campaign's batched-dependent-load pass: unpriced — the pipeliner's
  schedule-restructuring could host the E2f batch transform instead of hand-written
  unroll-and-jam. Do not claim more without measurement.
- **Implementation cost:** low for evaluation (flag + `-mllvm` options exist for
  AArch64; for Apple Silicon test via upstream LLVM build). Low-medium for the
  E2f-hosting experiment (patch the pass's memory-dependence handling).
- **Cheapest falsification experiment (½–1 day):** build upstream LLVM with
  AArch64 pipelining enabled, run the campaign's W2 probe kernels
  (`chase_variants`, `hashjoin_variants`, e2d sweeps) pipelined vs not. Prediction
  to falsify: "modulo scheduling adds nothing beyond -O2 on pointer-chase loops but
  >5% on at least one stream/compute loop in the e2d suite."
- **Why the field missed it / campaign missed it:** assumed OoO makes software
  pipelining redundant; the V1 result shows a bounded but real residue where the
  static schedule beats the dynamic window (front-end and scheduling-resource
  pressure the OoO window cannot remove).

---

## 2. DISCOVERY D10B-02 — BLIS/Goto *packing* is a layout transform class of its own (copy-to-packed-buffer + cache/TLB co-sizing + microkernel epilogue), never catalogued outside matmul

**[MEASURED (matmul domain) / ACADEMIC (extensions)]**

- **Mechanism.** The BLAS lineage separates *compute* from *layout* with an explicit
  **packing step**: sub-panels are copied into contiguous, padded work arrays sized
  so that **all simultaneously-live operands fit in the TLB together** (Goto &
  van de Geijn, "Anatomy of High-Performance Matrix Multiplication," ACM TOMS 2005 —
  mc/kc chosen so packed A, panel B and panel C are all TLB-addressable; packing
  also removes strided access and edge-case code from the hot loop). BLIS
  (Van Zee & van de Geijn, ACM TOMS 2015) generalizes: ONE microkernel + ONE packing
  facility serves all Level-3 BLAS variants by casting every special case (triangular,
  symmetric, general stride) into the common packed "base case"; arbitrary strides
  and zero-padded edges are handled at pack time. Extensions into new territory:
  SpeedSparse (semi-structured sparsity packed into dense BLIS-class kernels;
  ~50% fewer loads at 50% sparsity) [ACADEMIC]; BLIS-style partitioning +
  on-the-fly transposition beating Apple Accelerate by up to 1.23× on M1-AMX LLM
  prefill GEMM [ACADEMIC, arXiv 2026]; BLASFEO shows the same microkernel+packing
  pattern wins even at *small* matrix scales (embedded) [ACADEMIC].
- **Novelty vs DBs.** Compendium row A2 catalogues *blocking* (in-place tiling).
  It does **not** contain: (a) packing as an explicit copy-then-compute transform,
  (b) the TLB co-sizing rule (mc/kc bound by total TLB reach), (c) the "cast every
  operand into one packed base case" simplification, (d) packing applied to
  *sparse/irregular* operands. Phase-3 layout findings (SoA, PreFix) are static
  layout; packing is a *runtime* layout transform amortized over reuse — a distinct
  point in the design space (it trades one copy for the right to ignore the input's
  stride/case forever after).
- **Single-core applicability:** fully pure — packing is a per-core transform in
  every implementation; the numbers above are single-core (BLIS single-thread
  numbers in TOMS; SpeedSparse memory-side; AMX result is per-core).
- **Honest gain band, non-matmul transfer:** the campaign's kernels are
  gather/scatter-shaped (hash join, BFS). Transfer hypothesis: pack the build side
  (or the frontier) into kc-style dense panels once, then run a register-microkernel
  probe/relax loop. Expected on *reuse-rich* segments: **1.1–1.5×** over the same
  kernel on raw strided/sparse layout [SPECULATIVE — the transfer has not been run
  on non-matmul]; ~1.0× where reuse is too low to amortize the pack (the pack costs
  one extra pass; at 1-pass-use, packing strictly loses — this is the honest
  boundary and it is sharp).
- **Implementation cost:** medium (a packing buffer + a specialized inner loop; ~1–2
  days per kernel). Low for the falsifier.
- **Cheapest falsification experiment (1 day):** in `hashjoin_variants.c`, add a
  pack-the-build-side variant (copy keys+payloads into kc-panel contiguous buffers,
  then probe from panels) and compare against the existing layout-optimized build
  (the 1.48×-SIMD-on-contiguous configuration). Prediction to falsify: "packing
  adds ≤5% on top of the already-contiguous build" — if true, packing is subsumed
  by static layout in this regime and the entry gets a negative annotation.
- **Cross-links:** composes with layout-unlocks-SIMD (phase4 D7) — packing is the
  mechanism that *produces* the contiguous layout at runtime when the input's
  natural layout cannot be changed (T3/legacy data). Distinct bottleneck from
  PreFix (phase4 D4): PreFix fixes allocation order; packing fixes access order.

---

## 3. DISCOVERY D10B-03 — "Occupancy" is a CPU-cache design rule: S independent streams × footprint per stream ≤ cache capacity, co-tuned with MLP — with a measured compiler anchor

**[ACADEMIC (primary anchor), + cross-linked MEASURED campaign results]**

- **Mechanism.** GPU "occupancy" tuning balances *concurrent work items* against
  *per-item footprint* to keep both latency-hiding resources and caches busy. The
  CPU single-core analog has an exact statement: choose **S** (number of independent
  instruction streams / coroutine-style interleaved tasks / batched chains in
  flight) and **B** (batch size per stream) subject to **S · footprint(item, B) ≤
  L2 capacity** while S·B·(loads in flight) saturates the MSHR/MLP budget. Too few
  streams: latency unhidden. Too many/too big: the working set spills the cache and
  the win inverts. This is the failure mode of the campaign's own batch decoupling
  at large B (E2d sweeps showed batch benefits peaking and decaying — footprint
  growth is the mechanism).
- **Evidence.** Primary anchor: Tang et al., *"Co-optimizing Memory-Level
  Parallelism and Cache-Level Parallelism,"* PACT 2019 — compiler co-tuning of MLP
  and CLP (parallelism of LLC hits and misses treated as separate resources):
  **MLP-first +11.31% avg, MLP+CLP balanced +17.32% avg** over an LLC-miss-minimized
  baseline [ACADEMIC; **caveat: evaluated on 12 multithreaded applications** — the
  transform is per-thread, but the paper's suite is not single-thread; treat the
  single-core transfer as plausible, not replicated]. Single-thread MLP-overhead
  evidence exists in Cimple (PACT 2018, catalogued — 1.3–6× MLP improvements on
  pointer-rich codes via coroutine interleaving). The campaign's own [MEASURED]
  batch-decoupling data (11.6×→18.2× scaling with table size; batch×prefetch ≤1.0×
  saturation law) provides the single-core measured half of the rule.
- **Novelty vs DBs.** The DBs have the ingredients (batch decoupling, Cimple,
  saturation law) but never the *unified tuning rule* — the occupancy-style
  inequality that predicts, before measurement, where batch decoupling stops paying
  (when S·footprint crosses the L2 boundary) and that "one latency-hider per
  bottleneck" (phase4 D7) plus "streams must collectively fit in cache" are the two
  constraints of a small 2-D search space. This gives E2f/E2d a *closed-form knob
  policy* instead of a sweep.
- **Single-core applicability:** fully pure — S streams on ONE core are software
  interleaved (coroutines/unroll-and-jam/batch), not threads. Flag: Tang et al.'s
  evaluation is multithreaded [flagged]; Cimple and our E2f data are single-thread.
- **Honest gain band:** as a *tuning rule* it adds the difference between a
  footprint-blind batch size and the optimum: from our own E2d sweeps and Tang's
  +17.3% balanced-vs-MLP-only gap, expect **~5–20%** recovered on batched kernels
  near the cache boundary, and nothing on kernels far from it [MODEL + MEASURED
  components].
- **Implementation cost:** zero to evaluate (a 2-D sweep over S and B on existing
  benchmark binaries); zero in production once tuned.
- **Cheapest falsification experiment (½ day):** on `hashjoin_variants.c`, sweep
  (S, B) on a grid over {1..8}×{8..4096} at a fixed input, and check whether the
  optimum lies on the S·footprint ≈ L2 line (predict peak at the boundary; if the
  peak sits well inside, the capacity constraint is wrong and the entry weakens).

---

## 4. RULING D10B-04 — Warp specialization has (almost) no uncatalogued single-core content — a boundary entry

**[ACADEMIC, ruling]**

- **Mechanism (source field).** Warp specialization (Singe, Garland et al.,
  PPoPP 2014 — producer/consumer warps synchronized by named barriers; revived
  2024–25 by FlashAttention-3's warp-specialized async attention and Tawa's
  automatic warp specialization, arXiv:2510.14719) assigns *different worker roles*
  (load/stage, compute, epilogue/reduce) to different warps of one kernel.
- **Single-core reinterpretation, piece by piece:**
  1. *Producer/consumer role split* → decoupled access-execute / software pipelines
     (compendium L5, catalogued) and, in batched form, the campaign's measured E2f
     batch decoupling [MEASURED]. Collapses.
  2. *Staging role (async copy to on-chip)* → cp.async-class deferred-copy ISA gap,
     already logged as an open ISA item (phase4 D3). Collapses into that entry.
  3. *Epilogue/reduction specialization* → the microkernel epilogue discipline of
     BLIS-class packing (D10B-02). Collapses.
  4. *Role specialization across persistent blocks with per-role private state* →
     needs multiple concurrent execution contexts; on one core this is SWS-style
     SMT [excluded by the DB] or thread-level parallelism [impure].
- **Verdict:** log as a **negative/boundary entry**: warp specialization is the GPU
  name for a bundle the campaign already owns, plus one genuinely multicore piece.
  No staged technique. Value of the entry: closes the question the division was
  assigned, and records *why* (named-barrier role sync has no single-core analog
  with independent benefit beyond catalogued decoupling).
- **Cheapest falsification of the *ruling*:** attempt a role-rotated software
  pipeline on the E2f hash join (iteration i loads for i+2 while computing i) and
  show it does not beat plain batch decoupling — this is exactly the E2f
  configuration already measured (1.35–1.6× on real hash join, i.e., the ceiling is
  already priced).

---

## 5. DISCOVERY D10B-05 — Speculative decomposition from scientific computing: most of it is multicore, but one piece survives single-core as *software versioned alias speculation*

**[ACADEMIC (HLS lineage) / SPECULATIVE (single-core instantiation)]**

- **Mechanism (source field).** "Speculative decomposition" in parallel-algorithm
  practice is overwhelmingly thread-level speculation: execute out-of-order/parallel
  on guessed independence, roll back on conflict (empirical TLS decomposition,
  Johnson et al. 2007; speculative SSSP, Ahmad et al. — both multicore [impure, not
  staged]). Scientific-computing variants: speculative relaxation in Dijkstra/SSSP
  (redundant relaxations, multicore), speculative next-event in event-driven MD
  (catalogued phase4 D6).
- **The surviving single-core piece — HLS speculative loop pipelining, transposed
  to software.** In High-Level Synthesis, loop-carried *memory* dependences of
  unknown aliasing block pipelining; the fix (Vanderbauwhede group, Glasgow:
  "Toward Speculative Loop Pipelining for HLS," 2020; Szafarczyk et al., speculative
  load-store queue allocations, arXiv:2311.08198, FPT 2023; area-efficient variant
  2025) is: **assume alias-freedom, schedule at the minimal initiation interval,
  verify at runtime, recover on violation** — speculation on *independence*, not on
  values. The software transposition on one core: interleave two iterations' memory
  operations with an explicit version/alias check (sequence-lock style or shadow
  version counters) and redo the iteration if the check fails. On an OoO core this
  partially duplicates hardware memory disambiguation [honest caveat: on big OoO
  cores the hardware already does exactly this within its window; the software form
  is valuable where the window is too small — in-order cores, or dependence
  distances beyond the window, which is the campaign's documented serial-chain
  regime].
- **Novelty vs DBs.** The DBs have hardware memory disambiguation (catalogued,
  window/scheduling) and value prediction (probe-only, excluded). *Compiler/software
  speculation on alias-freedom with explicit rollback on one thread* is not in any
  DB. The HLS lineage (2020–2025, actively published) has never been carried into
  the CPU-software literature — checked.
- **Single-core applicability:** pure (one thread), with the caveat above that its
  niche on OoO cores is the beyond-window regime. **Flag:** the HLS papers target
  FPGA pipelines — the transfer is the *compiler technique*, not the target; the
  single-core CPU instantiation is [SPECULATIVE] (not published as such).
- **Honest gain band:** on alias-ambiguous streaming loops (join probes with
  unknown-key overlap, sparse updates): **1.1–1.3×** [SPECULATIVE, bounded by the
  same window/latency regime as E2f]; ~1.0× on true-dependence (pointer-chase) loops
  where speculation cannot help at all.
- **Implementation cost:** medium (manual transform ~1–2 days; robust compiler pass
  much more).
- **Cheapest falsification experiment (1 day):** hand-write the versioned
  speculatively-pipelined form of an alias-ambiguous loop from `hashjoin_variants.c`
  (probe with unknown overlap) and the pointer-chase loop (control: should show ~1.0×).
  Prediction to falsify: "≥10% on the ambiguous loop, ≤3% on the chase."
- **Also ruled here (do not re-log):** the "compute both outcomes while the
  decision is pending" flavor of speculative decomposition reduces to the
  catalogued dual-path/wish-branch front-end family, and to catalogued
  event-driven-MD speculative next-event. Ruled, closed.

---

## 6. DISCOVERY D10B-06 — Wavefront Alignment (WFA): the DP-algorithm representation switch with a measured 20–300× single-core number, plus the general "anti-diagonal wavefront" transform

**[MEASURED (single-core, third-party, published)]**

- **Mechanism.** Two siblings from sequence bioinformatics, both recasting dynamic
  programming:
  1. **WFA** (Marco-Sola et al., *"Fast gap-affine pairwise alignment using the
     wavefront algorithm,"* Bioinformatics 37(4), 2021 — ISMB 2020): exploits the
     sparsity of the furthest-reaching-point set on each DP diagonal; instead of
     computing the full O(m·n) grid, it computes only the O(s) scores/skip/backtrack
     points actually reachable, where s = alignment score. **Measured on one CPU
     core: 200–300× vs full DP and 20–40× vs adaptive-banded DP** (HiSeq reads;
     28–200× and 6–7× respectively on long noisy ONT reads; WFA-Adapt adds ~1.6×).
     Exact output, not approximate.
  2. **Anti-diagonal wavefront SIMD** (Huang; Farrar's striped query-profiling
     lineage; Edlib/Parasail implementations): reindex the DP matrix by anti-diagonal
     so the within-diagonal recurrence becomes data-parallel — converting the serial
     row-recurrence into SIMD lanes. Smaller, but a *layout* fix rather than an
     algorithm-exponent fix. [ACADEMIC]
- **Novelty vs DBs.** The DBs price representation switches (X2 edge-list→CSR
  5,300×; event-driven; GraphBLAS/CSR) but contain **no DP-recurrence entry at all**
  — grep-verified: no wavefront/anti-diagonal/WFA/DP-matrix entry in phases 1–6.
  d12-alt1 mentions the anti-diagonal only as an *FPGA* parallelization note. This
  is the missing class: "sparse-recurrence recasting of DP."
- **Why it generalizes beyond bioinformatics:** any DP/gapped-matching kernel with
  low-density reachable states — diff/patch alignment, version-merge (3-way merge
  base alignment), regex/gapped-search in log processing, edit-distance-only
  dedup — the same exponent change (score-proportional instead of
  length-proportional) applies wherever divergence is low relative to length.
- **Single-core applicability:** fully pure — all headline numbers are single-core
  CPU (the 2022 ISCA-workshop acceleration paper is about going *faster than the
  single-core baseline* with accelerators, which itself confirms the CPU baseline
  strength). WFA2-lib is open source.
- **Honest gain band:** **20–300× on the alignment segment** [MEASURED, in-paper,
  vs the field's own strong baselines]; end-to-end in a pipeline where alignment is
  a minor phase: proportional to phase share (same T1/T2 discipline as the DB's
  other entries). The bound degrades as error/divergence grows (score-proportional
  → length-proportional at high divergence); banded-DP remains the high-divergence
  winner — the crossover is the same activity-crossover shape phase6 d10-xdom1
  logged for event-driven simulation.
- **Implementation cost:** low — WFA2-lib is public C; integrating into a candidate
  workload is a linking exercise, not a research project.
- **Cheapest falsification experiment (½ day):** benchmark WFA2-lib vs Parasail
  (striped-SIMD DP, the strongest CPU baseline d12 already names) on the campaign
  rig at matched error rates, single core, verify exact-output equivalence and the
  20–40× banded-DP class. If the rig shows <5× vs banded, the transfer band is
  inflated and the entry gets corrected.

---

## 7. Dropped / unverifiable threads (per rules — honesty ledger)

- **Polyphase/multirate signal processing as loop restructuring** — reduces to
  catalogued streaming pipelining + blocking (L5/A2). Dropped as duplicate.
- **Speculative decomposition in constraint solving / parallel B&B on one core** —
  every primary source found is thread-level [impure]. Dropped.
- **"Co-optimizing MLP and CLP" as a directly staged single-core technique** —
  kept only as evidence for D10B-03's rule because the paper's suite is
  multithreaded; I will not stage the paper itself as a single-core result. Dropped
  as a standalone entry, folded into D10B-03 with the caveat.
- **LLM-compiler-era GPU kernel autotuning (occupancy search) for CPU caches** —
  the *rule* is staged (D10B-03); the GPU autotuning machinery itself needs GPU
  timers/profilers. Dropped as impure.
- **"Singe-style named barriers on CPU"** — no hardware analog on any CPU ISA;
  futex/spin barriers cost more than the specialization saves at single-thread
  granularity. Dropped, reasoning recorded in D10B-04.
- **A specific 2026 "Tawa" CPU port** — does not exist (searched); Tawa is
  GPU-only with async references. Recorded so nobody later claims it transfers
  unexamined.

---

## 8. Cross-links for the phase-6 DB editor (merge instructions, no double-counting)

- D10B-01 ↔ phase4 D4 (`BatchedDependentLoad`): the pipeliner is the *scheduling
  substrate* candidate for that pass; one line, not two entries.
- D10B-02 ↔ compendium A2 and phase4 D7 (layout-unlocks-SIMD): packing = runtime
  layout producer; static layout remains the owner of the measured numbers.
- D10B-03 ↔ phase4 D7 (saturation-cancellation law) and E2d sweeps: D10B-03 is the
  *predictive inequality* over the same measured surface.
- D10B-05 ↔ catalogued hardware memory disambiguation + phase4 D1 (E2K
  deferred-fault): same "speculate, verify at commit" family, software alias
  flavor.
- D10B-06 ↔ X2 (representation switch) and phase6 d10-xdom1 (activity-crossover
  law): WFA is a third instance of the representation-switch class and its
  divergence-crossover is a second measured instance of the crossover-law shape.

## 9. Staged one-liners (for the phase-6 editor)

### D10B (cross-domain transfer II — GPU/DSP/HPC/ML-systems → single core)

| ID | Entry | Tier | Evidence | One-line |
|---|---|---|---|---|
| D10B-01 | Modulo-scheduling machinery on GP cores (AArch64 MachinePipeliner upstream 2024; Rau MICRO'94 lineage) | T2 | ACADEMIC + PROVEN-shipped | Software-pipelining infra is in-tree; standalone ~1–3%, real value = substrate for dependency-breaking passes |
| D10B-02 | BLIS/Goto packing: copy-to-packed-buffer + TLB co-sizing + packed base-case casting | T1/T2 | MEASURED (matmul) / SPECULATIVE transfer | Runtime layout transform with sharp reuse threshold; 1.1–1.5× on reuse-rich non-matmul segments (unproven) |
| D10B-03 | Occupancy rule for CPU caches: S·footprint ≤ L2, co-tuned with MLP | T1/T2 | ACADEMIC (PACT'19, MT-eval caveat) + MEASURED components | Closed-form knob policy predicting where batch decoupling stops paying; 5–20% recovered near boundary |
| D10B-04 | Warp specialization boundary ruling | — | ACADEMIC (Singe PPoPP'14) | NEGATIVE entry: collapses into catalogued decoupling/pipelining/packing + one multicore piece |
| D10B-05 | Software versioned alias speculation (HLS speculative loop pipelining transposed) | T1/T2 | ACADEMIC (HLS) / SPECULATIVE (CPU instantiation) | Speculate alias-freedom at minimal II, verify, redo; 1.1–1.3× niche beyond-window regime |
| D10B-06 | WFA + anti-diagonal wavefront: DP-recurrence recasting class | T1/T2 | MEASURED (single-core, 2021) | 200–300× vs DP, 20–40× vs banded on alignment segment; third representation-switch instance |

## 10. TOP-3 strongest findings

1. **D10B-06 — WFA (wavefront alignment).** The only entry with a big measured
   single-core number from third parties (200–300×/20–40×, exact output, open
   source), it extends the campaign's central representation-switch thesis to a
   class the DB entirely lacked (DP recurrences), and its falsifier is a half-day
   with public code on the campaign rig.
2. **D10B-03 — the occupancy inequality for CPU caches.** It converts the
   campaign's measured batch/saturation data into a predictive tuning rule
   (S·footprint ≤ L2 co-tuned with MLP), anchored by PACT'19's +17.3%
   balanced-vs-MLP-only result; it directly improves the flagship E2f/E2f-f
   experiments for half a day of sweep work.
3. **D10B-02 — BLIS/Goto packing as a first-class layout class.** Thirty-year-old,
   hyper-optimized, never catalogued outside matmul; it supplies the *runtime*
   layout mechanism that static-layout findings (PreFix, SoA) cannot, and it comes
   with a sharp, cheap-to-test boundary (one-pass-use ⇒ packing loses).

---

*End of report. Entries STAGED for the phase-6 DB editor; nothing merged, no git
commands run, no other files touched.*
