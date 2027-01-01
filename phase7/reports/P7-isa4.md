# P7-isa4 — Instructions that eliminate work: predication, non-faulting loads, sequence-compressing instructions (FMA3/VNNI/LDRA), bit-manipulation extensions, and reduce/scan ISA primitives

**Worker:** P7-isa4 (Phase 7, frontier "ISA and HW/SW co-design", worker 4 of 6).
**Date:** 2027-01-01.

**Method:** deconfliction reads of `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`,
`phase6/NOVELTY_DB.md` (headings + targeted greps for cmov/predication/LDRA/VNNI/
BMI/scan/ERMSB coverage), sibling reports `P7-isa1/2/3.md`, and the frontier's
blind scout (`phase7/blind/blind-isa.md`). Then 15 web-search attempts (11 with
results, 3 HTTP-429 events with 60–90 s backoffs per campaign rule, 1
bot-challenge fallback to direct primary-source fetching). Search-engine
summaries are treated as secondary sources; every number carries the underlying
primary artifact (vendor spec / ACM DOI / arXiv / LLVM source / measured
practitioner benchmark), and entries state when I read the search layer rather
than the full PDF.

## Deconfliction header — anchored in the DB, NOT re-logged here

- **SVE first-faulting loads (LDFF1/FFR) + predicate-as-counter** — covered at
  mechanism level in `P7-isa2.md` E-ISA2-5 with its own band (1.1–1.5× on
  overshoot-vectorizable scans). My non-faulting-load entry adds the
  **x86-negative side and the cost accounting** the DB lacks; it builds on
  E-ISA2-5 and does not re-log it.
- **Itanium predication + chk/ALAT deferred-fault ledger, Elbrus E2K** —
  covered (D9H4-4, D9H4-5, FINDINGS_MAP "PROVEN-shipped" line).
- **CMOV's cousin — branchless *data-movement* substitution (vqsort-class
  vpcompressb partition)** — covered (D6b-3); explicitly recorded there as
  "distinct from predication". I keep the distinction and price the
  predication side itself, which is absent.
- **ERMSB/FSRM REP MOVSB** — covered (phase-1 compendium row D6 "memcpy ~2×
  when conditions met [PROVEN]"; blind-isa §4 microcoded-composite class). Used
  here only as a cross-linked pattern anchor, not re-logged.
- **PEXT/PDEP as a query-engine select operator** — covered in
  `P7-ds3.md` (P7DS3-1) with the "two orders of magnitude vs software
  emulation" measurement. My bit-manipulation entry prices the *end-to-end and
  cross-implementation* dimension, which that entry does not.
- **Front-end / branch-predictor economics** (BTB, TAGE, mispredict wall) —
  division-1 territory (D1F-*, D1F2-*); not touched.
- **Custom instructions/coprocessors, vector-ISA convergence (SME/SME2/
  AVX10/RVV), x86-vs-AArch64 deltas, deferred-load ISA family** —
  P7-isa1/2/3 territory; excluded.
- **E3.0 census, L7 regime law, Law-1/2/3 composition laws, 1.08×
  compiler-immunity anchor** — campaign-internal measured results I *build on*
  for every band below.

**Search log:** 15 attempts, 11 returned results, 3 rate-limited (429) with
backoffs, 1 fallback to direct fetch of primary documents (Arm feature-names
PDF `109697_2025_09_en`, LLVM `AArch64Features.td` + commit b584478) after the
search layer repeatedly misinterpreted "LDRA".

---

## E-P7I4-1 — CMOV/csel vs branches, measured on modern cores: a two-sided, threshold-shaped lever the compiler now actively reverses [MEASURED, third-party + ACADEMIC + compiler-shipped]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED, third-party practitioner,
  recent hardware] + [ACADEMIC, peer-reviewed] + [MEASURED, production compiler].
- **Mechanism.** A conditional move deletes the branch: no predictor state, no
  flush on failure. The price: the select becomes a *data dependency* on both
  inputs, resolved late in the pipeline, often widening the critical path — and
  on x86 it costs 2 µops since Skylake (port-restricted). So the win is
  threshold-shaped in mispredict probability p: speedup ≈ (mispredict penalty
  ~17+ cycles on Golden Cove) × p vs (extra select latency, a few cycles).
- **Measured numbers.** QuestDB's 2025 benchmark (x86-64, recent cores):
  using `cmov` where the branch was actually predictable (50/50 alternating
  data the predictor handles) costs **2.9× slowdown**; keeping a branch where
  data is random 90/10 costs **1.9× slowdown**; the gap **disappears entirely
  when the selected value does not feed the next iteration** (no loop-carried
  dependency) [MEASURED, practitioner]. Misprediction penalty ~17+ cycles on
  Golden Cove (Algorithmica, pipelining chapter) [MEASURED, third-party].
  Compiler-side, LLVM's shipped **SelectOptimize** pass (Clang 17+) converts
  *selects back to branches* when the profile says they are predictable — its
  cost model defaults to "branches are 75% predictable" and measured
  **0.5–1.5% geomean on internal Google workloads and ~1% on clang bootstrap**
  [MEASURED, production compiler, self-reported by the LLVM project]. Academic
  antecedents: Wish Branches (Kim et al., MICRO'05 — adaptive predication vs
  prediction; measured IPC wins over either pure form) and Selective Predicate
  Prediction (HPCA'11-class, up to ~6.6% IPC) [SIMULATED, peer-reviewed].
- **Novelty vs DB:** absent. The DB has branchless *data-movement* (D6b-3) and
  front-end predictor machinery, but never priced the scalar select-vs-branch
  tradeoff, its threshold shape, or the fact that the production compiler now
  spends effort *undoing* this "work-eliminating" instruction.
- **Single-core judgment:** fully compliant; this is pure per-core control-flow
  semantics. The lesson for the campaign: "instructions that eliminate work"
  here eliminate *flush* work and substitute *latency* work — under Law-2
  bookkeeping this is a latency-resident transform, max()-composed, and it
  regresses when the eliminated branch was predictable.
- **Honest band.** Kernel-local, unpredictable-branch-dominated loops:
  **1.5–3×** (from the measured 1.9× at p=0.1 random up to the ~3× wrong-way
  band) [MEASURED]. Whole-program: ≤**1.05×** (SelectOptimize's own 0.5–1.5%
  geomean bounds what correct select placement buys across general code).
  On the campaign's kernels: ~**1.0×** — probe/chase inner loops are
  miss-throughput-bound (L7), their branch outcomes (key-match/misfire) are
  data-rare and mostly predictable; no measured campaign kernel is
  mispredict-bound.
- **Cheapest falsification (½ day, existing rig):** the QuestDB harness
  re-run on the campaign kernel family: inject a data-dependent select into
  the KV-probe loop and sweep mispredict rate 0→50%; confirm the crossover
  sits near p ≈ penalty/branch-cost and that L7-bound probes stay flat.

## E-P7I4-2 — Non-faulting loads, x86 side: the ISA that *adds* work x86 cannot delete — masked loads suppress only inactive lanes, so speculation still costs a fixup path [MEASURED-semantics / MODEL-band]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED, vendor-semantics
  (Intel SDM, via Lemire's practitioner verification)] + [MODEL] for the band.
- **Mechanism.** AVX-512 masked loads suppress faults on *mask-off* lanes only;
  every enabled lane that touches an unmapped page faults (Intel SDM
  semantics; verified and demonstrated in Lemire's "Modern vector programming
  with masked loads and stores", 2022). There is no scalar or vector
  first-faulting load on x86: an out-of-order core may speculate the load
  microarchitecturally, but *architecturally* any vectorized over-read of an
  irregular structure (page-boundary tails, variable-length records,
  speculative gathers) requires a registered **fixup/exception-handler path**
  the compiler must emit and the I-cache must carry — work the instruction set
  forces on every such loop. SVE's LDFF1+FFR deletes exactly this (E-ISA2-5's
  finding: legality of speculation as a first-class semantic); x86 has no
  equivalent, and RVV has no first-fault form either (its masked loads mask
  faulting lanes entirely, changing semantics, not adding speculation
  legality).
- **Novelty vs DB:** the DB prices gather *bandwidth* (Spatter 3–8×) and SVE's
  LDFF1 *legality* gain (E-ISA2-5), but never records the x86 **negative**:
  the non-faulting-load family is not merely "absent" on x86 — its absence
  *adds* a per-loop fixup cost and caps which irregular loops can be
  vectorized at all. This is the work-*adding* mirror image of the report's
  theme, and it strengthens P7-isa1's P7-ISA-7 (missing primitive) with a
  second, cost-side argument.
- **Single-core judgment:** compliant; per-core LSU semantics and per-thread
  exception path.
- **Honest band.** On x86, for irregular scan/overshoot loops, the fixup
  machinery is overhead on top of what SVE-class silicon avoids; E-ISA2-5's
  measured-band logic transfers: ~**1.1–1.5× in SVE's favor** on those loops
  is the cross-ISA reading, **1.0×** on the campaign's dependent chases and
  saturated probes (L7). No new multiplier claimed; this entry closes the
  cost side of a two-sided ledger.
- **Cheapest falsification (1 day, existing x86 rig):** compile the same
  variable-length-record scan with and without the speculative-gather form
  (`-mllvm` masked.gather lowering) and compare I-cache footprint and loop
  throughput; the fixup path's cost is directly visible as code size + cold
  path. If the fixup overhead is <5% of loop time, the *legality* framing
  (not cost) dominates and the entry downgrades to a semantics note.

## E-P7I4-3 — Armv9 LDRA (LDRAA/LDRAB): a real shipped sequence-compressor — fused authenticate-then-load — with an honest ≤1.05× band [MEASURED-shipped + MEASURED-overhead, no performance number for the fusion itself]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED-shipped silicon class
  (PAuth is in every Armv8.3+/Armv9 core)] + [MEASURED, peer-reviewed overhead
  study] + [SPEC-vendor] for the instruction semantics.
- **Mechanism.** LDRAA/LDRAB (FEAT_PAuth; mandatory-in-practice on Armv9) fuse
  a pointer-authentication code check *into* the load: one instruction does
  authenticate + address-form + load, where the software sequence would be
  AUT + LDR (two instructions, one extra dependency link, and an extra
  round-trip through the PAC unit). This is a literal "instruction that
  compresses a common sequence" in the JIT/managed-runtime and CFI-hot-path
  sense: every indirect call return and vtable-style pointer dereference
  under PAC pays the sequence, and LDRA deletes one instruction + one
  dependency from each.
- **Measured context.** The cost being compressed is real and measured:
  PAC instrumentation overhead of **1.3–5.8%** across SPEC CPU 2017-class
  benchmarks (Liljestrand et al., "PAC it up: Towards Pointer Integrity",
  USENIX Security 2021) [MEASURED, peer-reviewed]; Apple ships PAC on all
  M-series cores with vendor-claimed sub-2-cycle PAC on the fast path
  [vendor, not independently verified]. **No published measurement of the
  LDRA-vs-AUT+LDR delta itself surfaced in this session** — the honest
  performance statement is the bound: the fusion can recover at most the PAC
  sequence's own share of runtime.
- **Novelty vs DB:** absent — the DB has no pointer-authentication entry at
  all, and LDRA is the cleanest *shipped* example of sequence compression by
  fusion in the AArch64 line.
- **Honesty disclosure (dropped claim):** I entered this assignment believing
  "Armv9 LDRA" was a *new* Armv9.6/9.7 load with a "replay attribute" for
  cheap speculative retry. Five targeted searches plus direct inspection of
  Arm's official feature-names document (109697_2025_09_en, Sept 2025) and
  LLVM's `AArch64Features.td` found **no such feature**: LDRA is
  LDRAA/LDRAB, the Armv8.3 pointer-authentication load. The "replay
  attribute" recollection is **dropped as unverifiable** per campaign rules.
  (The mechanism it would have described — cheap per-instruction speculative
  retry — remains genuinely missing from all three ISAs and is adjacent to
  E-ISA2-6's deferred-load family; noted, not claimed.)
- **Single-core judgment:** compliant; per-core PAC unit, single thread.
- **Honest band:** on PAC-protected code: up to the full **1.03–1.06×**
  (inverse of the measured 1.3–5.8% overhead) if LDRA is used everywhere the
  sequence occurs; on the campaign's kernels and any non-PAC workload:
  **1.0×**. Never multiplied with anything.
- **Cheapest falsification (½ day, any Apple-Silicon/Neoverse-V-class rig
  with ptrauth):** a microbench of N chained authenticated indirect loads
  with AUT+LDR vs LDRAA forms; the delta prices the fusion; predicted
  1-instruction/1-dependency saving ≈ 1–2 cycles per event.

## E-P7I4-4 — FMA3 and VNNI: sequence compression measured, and the compression pays in *dependency-chain latency and fetch*, not µops — bounded off the campaign's kernel classes [MEASURED, third-party + vendor]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED, third-party
  microbenchmarks + community kernels] + [MEASURED, vendor] for the VNNI
  throughput claim.
- **Mechanism.** FMA3 (`vfmadd`) fuses mul+add: on Skylake-class cores its
  latency is **4 cycles vs 8** for the separate `vmulps`+`vaddps` pair —
  halving any FMA-dominant dependency chain — while costing **2 µops, the
  same as the pair**: the compression eliminates the *add's latency link and
  one fetch/decode slot*, not execution resources (uops.info tables;
  Stack Overflow-measured case where FMA loses to mul+add precisely when the
  chain is not FMA-critical). VNNI (`VPDPBUSD`) fuses the 4-way INT8
  multiply-reduce-accumulate that AVX2 emulates with a
  shuffle/madd/widen/add sequence: measured kernel-level **1.61×
  (1.76 vs 2.83 ns/op)** AVX-512-VNNI vs AVX2-emulated INT8 dot product
  (community benchmark, sora5801/avx512-vnni-int8-dot), vendor-measured INT8
  MAC uplift "1.33× (AVX-512_BW) → 4× (VNNI) over FP32 at iso-frequency"
  (Intel AIA 2019 material) [MEASURED, vendor].
- **Novelty vs DB:** the DB carries vector ISAs as unpriced baselines and
  never decomposed *what* sequence compression buys (latency vs µops vs
  fetch). The decomposition matters for the campaign because it predicts the
  class boundary: compression pays on short, recurring, dependency-chained
  arithmetic; it does nothing to memory-parallelism or miss throughput.
- **Single-core judgment:** compliant (per-core FMA/VNNI units).
- **Honest band:** on FMA/VNNI-dominant dense inner loops: **1.5–4×
  kernel-local** (measured above); end-to-end Amdahl-bounded by the loop
  fraction. On the campaign's kernel classes (probes, BFS/CSR residuals,
  dependent chases): **~1.0×** — the E3.0 census shows our hot loops are not
  FMA-shaped, and P7-isa1's SME finding (dense-outer-product class,
  measured-irrelevant to campaign kernels) transfers to VNNI by the same
  census argument. Consistency check passed: this band matches P7-isa1's
  P7-ISA-1/2 verdict from a completely different instruction family.
- **Cheapest falsification:** none needed for the numbers (measured,
  multi-source); relevance is already falsified by the campaign's own E3.0
  census (same logic as P7-ISA-1's).

## E-P7I4-5 — Bit-manipulation extensions measured end-to-end: the same ISA name spans a 10× implementation gap, and the general-code constant is small [MEASURED, third-party + academic, cross-implementation]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED, third-party latency
  measurements across vendors] + [MEASURED, peer-reviewed end-to-end studies].
- **Mechanism/numbers.** BMI2's PEXT/PDEP: Intel Skylake+ ≈ **3-cycle latency,
  1/cycle throughput**; AMD Zen1/Zen2 implement them in **microcode: ~18
  cycles for simple masks, >200 cycles worst case** (mass-variant masks),
  fixed to hardware only at Zen3 (vendor-adjacent measurements compiled in
  the x86 BMI literature; umezawa measurement; chess-engine community
  switchover data) [MEASURED, third-party, multi-source]. End-to-end use:
  SFVInt (arXiv:2403.06898) builds variable-length-integer decoding on
  BEXTR/BZHI/PEXT-class ops with measured end-to-end decode wins over scalar
  varint on Intel and AMD [MEASURED, peer-reviewed; exact multipliers not
  re-verified this session — flagged, band left open]. RISC-V Zbb
  end-to-end: **29.9% average speedup + 37.5% memory-footprint reduction**
  (softcore implementation study, IEEE 9906776); **18% Dhrystone speedup /
  4% code-size reduction on CVA6** (10xEngineers); **3.37% CoreMark** for a
  lightweight equivalent extension; **>2× on hash-based post-quantum crypto,
  1.38× on common hashes** [MEASURED, academic/vendor, in-order softcore and
  crypto-dominated baselines — selection-biased upward for general code].
- **Novelty vs DB:** P7-ds3 covers PEXT/PDEP as an operator trick with its
  software-emulation comparison; the DB has no cross-implementation latency
  gap entry and no Zbb end-to-end constant. The sharp new finding: **the
  "speedup of an extension" is not a property of the extension** — PEXT
  differs by ~10× across two vendors shipping the same acronym, and Zbb's
  29.9% on a softcore vs 3.37% CoreMark elsewhere brackets general-code
  reality at low single digits once the baseline is a modern OoO core where
  most of these ops are already 1-cycle ALU ops.
- **Single-core judgment:** compliant everywhere (scalar ALU ops).
- **Honest band.** On in-order/softcore or bitop-dominated workloads:
  **1.04–1.3× end-to-end** (measured constants above, deduplicated);
  bitop-dominated kernels (varint decode, PQC hashes): **1.4–2×**
  kernel-local. On a modern OoO core running the campaign's kernel classes:
  **~1.0×** — the ops are already cheap, and the campaign's bottlenecks are
  L7's miss-throughput and chain latency, not bit-twiddling instruction
  counts. Cross-link: P7-ds3's select-operator win is a *compressed-scan*
  win, not an ISA-extension win, and is not re-multiplied here.
- **Cheapest falsification (½ day):** on the campaign rig, A/B the one
  campaign-relevant BMI2 use (the P7-ds3 select operator) with the
  software-emulation fallback forced by masking CPUID — reproduces the
  "two orders of magnitude" claim and prices the extension's actual
  marginal contribution to our kernels in one run.

## E-P7I4-6 — Reduce/scan ISA primitives: the literature's case exists, one shipping ancestor (CM-2's scanner) proved it, modern software prices the headroom — and no modern CPU ISA ships it [MEASURED-software / ACADEMIC-proposals / historical-silicon]

- **Staged by:** P7-isa4. **Evidence class:** [MEASURED, third-party software
  benchmarks] + [ACADEMIC proposals] + [MEASURED, historical silicon].
- **The proposals.** The scan-as-primitive argument is old and explicit:
  Hillis & Steele (1986) and Blelloch (1990) elevated scan to a *model-level
  primitive* precisely because it converts an O(n) serial dependency chain
  into O(log n) tree work; the **Connection Machine CM-2 shipped dedicated
  scanner hardware** implementing segmented scans (Thinking Machines CM-2
  Technical Summary; Sengupta et al. "Scan Primitives for GPU Computing",
  Graphics Hardware 2007, is the GPU-era restatement) [MEASURED-shipped,
  historical]. Modern ISA proposals: the RISC-V reconfigurable-SIMD study
  (arXiv:2106.07456) adds prefix-sum as a first-class custom SIMD
  instruction; camel-cdr's widely-cited RVV gap analysis names
  **prefix-sum/scan (and cross-lane compress/expand) as the highest-value
  missing RVV primitives**, noting current vrgather/vcompress-based
  emulation is expensive and complexity-limited [ACADEMIC/ENGINEERING,
  primary analysis]. Within RVV, `vredsum` reduces in ~**20 serialized
  cycles** largely independent of vl (FPRox analysis of the v1.0 spec) —
  i.e., the shipped *reduce* is itself a small dependency chain, not a
  primitive.
- **The measured headroom.** Best software SIMD scan on AVX-512
  (in-register Kogge–Stone/Hillis–Steele): **≈3×10⁹ float32/s (≈12 GB/s
  payload) single-thread** on Skylake-X (Zhang et al., "Parallel Prefix Sum
  with SIMD", ADMS/VLDB 2020 + arXiv:2312.14874; replicated in Algorithmica's
  hpc chapter) [MEASURED, third-party]. The scalar baseline is a serial
  add chain: 1 element/cycle at best for int32, latency-bound (3–4
  cycles/element) for FP — so the *software* scan primitive already buys
  ~width× on this shape, and a hardware scan instruction would delete the
  remaining ~6–10 log-step instructions per vector.
- **Novelty vs DB:** the DB covers *maintained data structures* for dynamic
  prefix sums (Fenwick, d6-algo3) and *branchless data movement* (D6b-3),
  but no entry covers **scan/reduce as an architectural primitive**, its
  CM-2 shipping ancestor, or the RVV gap analysis. This is the one
  "instructions-that-eliminate-work" family where the *dependency structure
  itself* is rewritten rather than hidden — the only mechanism in this
  report that escapes the 1.08× compiler-immunity anchor, because a scan
  instruction changes what is computable per instruction, not how well the
  window schedules.
- **Single-core judgment:** compliant — in-register per-lane tree work, one
  core, no coherence. (CM-2's scanner was a machine-wide network; the
  single-core re-claim is the in-register/in-cache form only.)
- **Honest band.** Scan-dominated loops (running totals, partition
  boundaries, allocation-free stream compaction): software SIMD scan already
  measured ~**2–4× kernel-local** vs scalar; a hardware scan primitive would
  compress further but is bounded by memory traffic for anything
  non-register-resident: **≤1.2× end-to-end** on aggregate-heavy campaign
  phases [MODEL, from the measured 12 GB/s vs L1/L2 bandwidth ratio]. On the
  campaign's probe/chase kernels: **~1.0×** (they contain no scan-shaped
  loops per E3.0). Composition: it is a *work-reduction* lever (Law-3 class,
  like C2's perfect-hash deletion), so it composes multiplicatively **only
  with latency-hiders it does not subsume** — an honest, never-measured
  composition, flagged as such.
- **Cheapest falsification (1 day):** take the campaign's c2 KV workload's
  result-compaction stage and the BFS frontier build; hand-write the AVX-512
  in-register scan form vs scalar; if the scan-shaped stages are <10% of
  loop time on every campaign kernel, the lane closes at ~1.0× for the
  campaign while standing for T3/DBT targets with scan-shaped loops.

## E-P7I4-7 — The class law of work-eliminating instructions: three channels, only one rewrites structure — and the campaign's kernels sit outside all three [SYNTHESIS / MODEL, anchored on measured parts]

- **Mechanism.** Every measured entry in this report reduces to one of three
  elimination channels: (i) **control→data conversion** (cmov/csel,
  predicated execution): deletes flush work, substitutes dependency latency;
  pays only when mispredict rate × penalty exceeds added latency — and the
  production compiler now reverses it when predictable (E-P7I4-1).
  (ii) **sequence fusion** (FMA3, VNNI, LDRA): deletes fetch slots and
  dependency links; pays only on recurring, dependency-chained arithmetic
  and is Amdahl-bounded by that fraction (E-P7I4-3/4). (iii) **algorithmic
  primitives** (scan/reduce): rewrites the dependency structure itself —
  the only channel that can beat the 1.08× compiler-immunity anchor, and
  the only one with zero modern-CPU silicon despite a 40-year literature
  and one shipping ancestor (E-P7I4-6). Bit-manipulation extensions are
  channel-ii ops whose *value is implementation-defined* (E-P7I4-5); the
  non-faulting-load family is channel-(i)'s memory-side twin whose x86
  absence *adds* work (E-P7I4-2).
- **Novelty vs DB:** the DB bounds each mechanism separately; this entry
  records the unifying class law and the finding that the campaign's kernel
  classes (miss-throughput-bound probes, chase residuals) sit outside all
  three channels' win regimes — the honest ISA-side conclusion for the
  10× question is a *negative with structure*, exactly like the
  custom-datapath lane's E-ISA3-6, from an independent instruction family.
- **Single-core judgment:** the entry is the single-core ruling.
- **Honest band:** campaign kernel classes: **~1.0–1.1× end-to-end from a
  perfect execution of everything in this report** [MODEL, composed from
  measured per-entry bands, max()-composed per Law 2, never multiplied].
  Scan-shaped and mispredict-shaped phases elsewhere: the per-entry bands
  above.
- **Cheapest falsifier:** E-P7I4-1's crossover sweep + E-P7I4-6's scan
  share measurement together falsify the "outside all three channels"
  claim for the campaign's kernels; one day total.

---

## Dropped as unverifiable this session

- **"Armv9.6/9.7 LDRA with replay attribute"** — my entering belief; five
  searches + direct inspection of Arm's feature-names document
  (109697_2025_09_en) and LLVM's feature table found no such feature.
  Dropped; disclosed in E-P7I4-3.
- **SFVInt's exact end-to-end multipliers** — paper exists and is cited
  (arXiv:2403.06898), but I did not re-verify its numbers this session;
  qualitative use only, band left open in E-P7I4-5.
- **Apple PAC "sub-2-cycle" fast-path claim** — vendor-only, not
  independently measured; used only as context, never as a number.
- **"22.5 GB/s" AVX-512 scan figure** from one search summary — internally
  inconsistent with the source's own 3×10⁹ float32/s; I carry only the
  computed-consistent ≈12 GB/s payload figure with its source.

## TOP-3 for the 10×-single-core question

1. **E-P7I4-6 — Reduce/scan is the only "instruction that eliminates work"
   which rewrites dependency structure instead of hiding it:** a 40-year
   literature, one shipping ancestor (CM-2 scanner), a measured software
   headroom (≈12 GB/s single-thread AVX-512 scan vs latency-bound scalar),
   a named gap in RVV, and zero modern CPU silicon. It is Law-3-class
   (work-reduction) — the only family here that could ever compose toward
   10× rather than saturate — but its campaign-relevant band today is
   ~1.0–1.2× and unmeasured on our kernels; falsifiable in one day.
2. **E-P7I4-1 — The predication threshold is now measured on both sides and
   the compiler actively reverses it:** cmov wins ~1.9× only on
   unpredictable data, loses 2.9× where branches were predictable, and
   SelectOptimize's 0.5–1.5% geomean bounds the whole-program value of
   getting this right everywhere. A clean negative-with-structure for
   "instructions that eliminate work": predication eliminates flush work
   and bills latency work.
3. **E-P7I4-2/3 — The x86 non-faulting-load gap and the fused
   authenticate-load (LDRA) bracket the memory-side of the story:** x86
   *adds* fixup work to every speculated irregular access (no first-fault
   load), Armv9 *deletes* one instruction per PAC dereference — both are
   real, priced, single-core-relevant, and both sit at ≤1.1× end-to-end,
   reinforcing P7-isa1's finding that the ISA-side frontier for the
   campaign's kernels is memory *semantics* (MLP exposure), not instruction
   count.

**Sources (primary artifacts):** QuestDB "The Most Expensive Instruction Might
Be… cmov" (2025); Algorithmica hpc/pipelining + prefix chapters; xiadz/cmov
benchmark repo; LLVM SelectOptimize (SelectOptimize.cpp + RFC thread +
PRs); Kim et al., "Wish Branches," MICRO 2005; "Improving Branch Prediction
and Predicated Execution in OoO Processors," HPCA 2007 (hpca07.pdf,
people.ac.upc.edu); Intel SDM AVX-512 masked-load semantics; Lemire,
"Modern vector programming with masked loads and stores" (2022);
Arm ARM DDI0487 (LDRAA/LDRAB); Jon's Arm Reference (arm.jonpalmisc.com/ldra);
Arm "Feature names in A-profile architecture" 109697_2025_09_en (fetched,
grep-verified: no LDRA/replay feature); Liljestrand et al., USENIX Security
2021 (PAC overhead 1.3–5.8%); uops.info tables (FMA latency/µops, via
SO threads); sora5801/avx512-vnni-int8-dot (1.61× measured); Intel AIA'19
VNNI tutorial (Baruffa); x86 BMI literature (Wikipedia BMI page, umezawa
PEXT/PDEP measurements, chess-engine switchover issues); SFVInt
(arXiv:2403.06898); IEEE 9906776 (Zbb softcore study); 10xEngineers CVA6
Zbb report; Hillis & Steele 1986; Blelloch 1990; Thinking Machines CM-2
Technical Summary; Sengupta et al., Graphics Hardware 2007; arXiv:2106.07456
(RISC-V reconfigurable SIMD incl. prefix sum); camel-cdr RVV gap analysis
(gist); FPRox, "RISC-V Vector Reduction Operations"; Zhang et al.,
"Parallel Prefix Sum with SIMD" (ADMS 2020 / arXiv:2312.14874); glibc FSRM
threshold commit (inbox.sourceware.org, 2112 B).

**Campaign-internal:** E3.0 census; L7 regime law; Laws 1–3; the 1.08×
compiler-immunity anchor; D6b-3; D6b-5; d6-algo3 (Fenwick); D9H4-4;
D12d-2 (CM pathologies); P7-ds3 (P7DS3-1); P7-isa1 (P7-ISA-1/6/7);
P7-isa2 (E-ISA2-5/6).
