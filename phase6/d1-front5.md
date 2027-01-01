# D1-front5 — Wave-5 scan: the bytecode-dispatch path as a front-end workload, pre-decoded fetch for compressed ISAs beyond RVC, and the predictor-warming problem of short-lived processes

**Division:** CPU front-end. **Worker:** d1-front5 (wave 5, worker 5 of the front-end split). Phase 6.
**Date:** 2027-01-01.
**Output:** this file only, STAGED for the phase-6 DB editor. No git; no other file touched.

## What I read first (rule 1)

1. `AGENTS.md` — evidence labels, T1/T2/T3 discipline, single-core purity rule.
2. `FINDINGS_MAP.md` (full) — all-phase graded map; confirms phase-5 `f1a` (front-end/beyond-TAGE) failed and never ran; confirms the T3 pipeline is SCRIBE + PreFix + DBT-as-optimizer.
3. `phase5/NOVELTY_DB.md` (2,422 lines) — grep-swept for bytecode/interpreter/dispatch/JIT/serverless/cold-start/warm-up/compressed/RVC/Zcmt/inline-cache keywords; no front-end dispatch-path, serverless, or predictor-persistence entries exist anywhere in it.
4. `phase6/NOVELTY_DB.md` (3,046 lines, waves 1–4 merged) — same sweep, plus full read of Division-1 merged entries (D1F-1…6, D1F2-1…9, D1F4-1…5) and d8-os2's warm-up-tax entry (CRaC/SnapStart — *JVM-tier* warm-up, not predictor state), and d8-os3's interpreter-dispatch folklore entry.
5. Sibling reports `d1-front1.md`, `d1-front2.md`, `d1-front3.md`, `d1-front4.md` — all four read (full text of front4, entry-by-entry of 1–3 via extracted sections).

## Method

18 successful web searches; 2 HTTP-429 rate-limit hits absorbed with 20–60 s back-off (rule 4). Citation chains chased to primary sources (arXiv PDFs, ACM DL, ICCD/CSDL, JILP, ISCA slides/PDFs, Edinburgh thesis PDF, Google Patents, vendor specs) for every staged entry. Claims I could not verify to a primary source were dropped (§6).

## Deconfliction — what I checked and will NOT re-log

**Catalogued (phase-1 compendium / phase-4 / phase-5 / phase-6 DBs; excluded):**
- **Interpreter dispatch, software side:** D8-OS3-1 (threaded-vs-switch folklore inversion, Rohou/Inria TAGE result, CPython 3.14 tail-call 2–4%, superinstructions 5–20% interpreter-loop, multi-level threading). My lane A is the *hardware/front-end* side of the same dispatch path — the software folklore is not re-logged.
- **Compressed-ISA fetch, RVC generation:** d1-front3's N-F3-6 (RVC −25% fetch bits, SonicBOOM mixed-width superscalar fetch, HAT, FPGA +21.8%, x86 density edge ~15%). My lane B extends the *decompression-point* axis and non-RVC compressed ISAs only.
- **DBT warm-up and cold-BTB:** d1-front4's N-F4-5 (adaptive-BTB cure, 3× per-jump cold-vs-warm, DBT-pass hint emission). My lane C is *process/invocation-level* predictor persistence (context switch, serverless invocation), not re-translation-level; cross-referenced, not duplicated.
- **JVM/managed-runtime warm-up tax, software side:** d8-os2's warmup-tax elimination (CRaC/SnapStart checkpoint-restore, 53 ms vs 4,352 ms) — OS/runtime-level; predictor/front-end *microarchitectural* state is absent from that entry and is my lane C.
- **µop cache / LSD / trace caches / predecode-as-x86-lever (front2's scoped negative), BTB organization and prefetch (front1/front2/front3 families), indirect prediction (front4 N-F4-1), RAS (N-F4-3), loop-exit prediction (N-F4-4).**
- **Patent trail already partially logged:** front3's N-F3-7 banked-BTB patents (US 6,757,815; US 10,452,400 B2) — not re-logged.

**Grep-verified zeros (the reason this wave exists):** the strings `Ignite`, `Jukebox`, `serverless`, `Schall`, `inline cache`, `polymorphic`, `HOT table`, `Jazelle`, `Zcmt`, `Thumb-2` appear nowhere in phase5/phase6 DBs. Three mechanism classes were never catalogued by any worker in any phase: (A) hardware-assisted bytecode-dispatch delivery, (B) decompression-point placement for compressed ISAs, (C) front-end-state persistence across short-lived processes. The division is **not saturated**; all three lanes below are new classes, not new members of catalogued families.

---

## 1. Lane A — instruction delivery for tier-0: the bytecode-dispatch path itself as a front-end workload

The dispatch indirect branch is, in any tier-0 interpreter loop, simultaneously the single hottest dynamic branch, the largest BTB resident, and the one branch whose outcome the *software* already knows from the bytecode stream it just fetched. The DB's only interpreter entry (D8-OS3-1) treats this as a compiler problem; the following three entries treat it as front-end machinery.

### N-F5-1 — Software-supplied dispatch-target metadata + hardware lookahead engine: the dispatch indirect branch does not need to be predicted at all

- **Mechanism.** *Improving Indirect Branch Prediction in Interpreters via Hardware/Software Co-Design* (arXiv:2609.34263, 2026; HTML v1 verified): the interpreter registers, at startup, a software-visible metadata table (bytecode size, control-flow class, low-order handler-PC bits) plus a new `BR.DISP` instruction replacing the dispatch indirect jump and carrying the virtual program counter. A small hardware lookahead engine (1.3 KB) runs ahead of the pipeline, fetches bytecode, and *derives* the next dispatch target from the metadata table instead of predicting it. Measured: **bytecode-jump MPKI −73.7%, overall branch MPKI −23.3% vs a 16 KB ITTAGE baseline; +3.2% harmonic-mean IPC across 15 CPython server workloads; ~50 lines of CPython change** [ACADEMIC, primary; simulation-based].
- **Novelty vs DBs.** D8-OS3-1 explicitly flagged this arXiv id "out of software scope" and dropped it; no DB entry stages it. It is the first staged mechanism where *software hands the front end the answer to its hardest prediction problem* — a different mechanism class from BOSS outcome hints (front4 N-F4-2: per-branch outcome stream from a DBT; this is per-bytecode structural metadata from the interpreter itself, no history needed).
- **Evidence class.** [ACADEMIC — peer-venue status unconfirmed, arXiv 2026; internal numbers author-reported, gem5-class simulation.]
- **Single-core applicability.** Perfect — one core, one metadata table, one lookahead engine; no SMT/GPU/accelerator anywhere. Interpretation cost (metadata table walk) is on the front end's own path.
- **Honest gain band.** +3.2% harmonic-mean IPC on interpreter-tier workloads is the *measured* number — small. But the honest framing is per-tier: it is a **tier-0 lever for the campaign's T3 pipeline** (DBT-wrapped legacy code starts at tier-0), where the dispatch branch is a larger fraction. On T1/T2 compiled kernels: 1.0×. Do not book the 73.7% MPKI cut as IPC.
- **Implementation cost.** Low hardware (1.3 KB + a decode-stage path), low software (~50 LoC interpreter patch); ISA-adjacent (one new instruction).
- **Cheapest falsifier (½ day, rider on the shared EV-2 run):** measure `BR_MISP_RETIRED`-class events attributed to the top dispatch PC in a CPython or SQLite interpreter loop on our T2 suite; if dispatch-mispredict cost <1% of cycles on a modern core with TAGE-class prediction, the mechanism has no headroom and the entry closes at "already-solved by catalogued predictors" (consistent with Rohou/Inria in D8-OS3-1).

### N-F5-2 — HOT tables: software-visible dispatch tables that populate the predictor itself (the 2003 ancestor nobody staged)

- **Mechanism.** Ertl & Gregg, *Optimizing Indirect Branch Prediction Accuracy in Virtual Machine Interpreters*, PLDI 2003 (DOI 10.1145/781131.781162; JILP v5 companion verified): **HOT (Hardware Opcode dispatch) tables** — dispatch tables extended so each entry carries the next bytecode's handler address *and prefetched bytecode fields*, letting the dispatch branch's target be available to the BTB/predictor as data rather than reconstructed from history. Measured on that era's CPUs: eliminating dispatch mispredictions yielded **up to 3.17× over efficient threaded-code interpreters**, and switch-dispatch misprediction rates of 81–98% on indirect branches [ACADEMIC, primary].
- **Novelty vs DBs.** Never catalogued; D8-OS3-1 prices the *software* descendants (superinstructions, threading) but never the hardware-assisted-table mechanism, which is the direct ancestor of N-F5-1's metadata table (metadata moved from per-opcode table entries into a core-visible side structure).
- **Evidence class.** [ACADEMIC, primary; era caveat mandatory — 2003 CPUs with weak indirect prediction; the 3.17× must shrink toward Rohou's 0–15% modern gap on TAGE-class predictors.]
- **Single-core applicability.** Perfect.
- **Honest gain band.** Historical existence proof, not a modern lever: on a modern core the *unassisted* predictor already captures most of it (Rohou et al., catalogued). Value is lineage + the design lesson that **dispatch targets are software-derivable, prediction is the fallback**. Book as ~1.0× modern; the entry exists to anchor N-F5-1's novelty claim and the falsifier in D8-OS3-1's band.
- **Implementation cost.** Historical n/a.
- **Cheapest falsifier.** None needed (lineage entry); if N-F5-1's EV-2 rider kills dispatch headroom, this entry inherits the kill.

### N-F5-3 — Jazelle DBX: the shipped hardware that executed bytecode directly — the existence proof and the post-mortem

- **Mechanism.** Arm Jazelle DBX (ARMv5TEJ, ARM926EJ-S): the core fetches *Java bytecode* directly as a third instruction-set state; ~134 of 203 bytecodes execute in hardware, the rest trap to short ARM stubs; ARM's claim ~95% of dynamic bytecode executes in hardware [SPEC, vendor-documented]. Third-party measurement on simple all-hardware loops: **~8.5× faster than the pure interpreter, ~2.1× slower than a warmed JIT** [MEASURED, third-party — embedded.com analysis; treat the exact ratios as blog-grade, the shipped mechanism as PROVEN].
- **Novelty vs DBs.** The DB's DBT entries (phase-4 D4, s2/s3 E2K) cover *binary* translation; hardware *bytecode* execution (a compressed, dispatch-free encoding fetched natively) is absent. It is also the missing bridge between lanes A and B: **bytecode is an extreme compressed ISA, and its front-end win was the elimination of the dispatch branch entirely, not decode width.**
- **Evidence class.** [PROVEN-shipped mechanism] + [MEASURED, third-party, blog-grade magnitudes].
- **Single-core applicability.** Perfect — one core, one ISA state.
- **Honest gain band.** As a lever today: **1.0×** — the lane is dead for market reasons (JIT tiers + RAM growth won; Jazelle dropped from ARMv8 AArch64). Its campaign value is negative-space evidence: hardware bytecode execution beat interpretation ~8.5× but *lost to JIT*, which bounds what any tier-0 hardware shortcut can claim vs the catalogued DBT-as-optimizer portfolio.
- **Implementation cost.** n/a (historical).
- **Cheapest falsifier.** None; post-mortem entry. Merger action: append to the s2/s3 E2K checklist as the second shipped "non-native-ISA front-end" datapoint ("append, don't duplicate" convention).

**Lane A verdict.** The dispatch path as a front-end workload was genuinely uncatalogued. The modern measured prize is small on server CPUs (+3.2% IPC-class, N-F5-1) because modern indirect predictors already do the job — the honest campaign book is a **T3 tier-0-concentrated +1–5% lever**, and the strongest content of this lane is the mechanism-class observation: *the front end's hardest prediction problem on tier-0 code is one the software can hand over as data.*

---

## 2. Lane B — pre-decoded fetch for compressed ISAs beyond RVC

d1-front3's N-F3-6 owns the RVC generation (fetch-traffic −25%, SonicBOOM, HAT). The axis it did not open is **where in the memory hierarchy decompression happens** — fetch-time (decode stage), fill-time (L1I), or memory-side — and the non-RVC shipping data points. Three staged items:

### N-F5-4 — The decompression-point design space: compress-in-memory / decompress-at-fill was built in 1997 and the placement variable was never re-opened for RVC-class ISAs

- **Mechanism.** Chen, Bird & Mudge, *The Impact of Instruction Compression on I-cache Performance*, U. Michigan CSE-TR-330-97 (primary PDF verified): the **Compressed Code RISC Processor (CCRP)** keeps the cache *compressed* and decompresses Huffman-coded lines at fetch, vs the alternative of decompressing at cache fill; the trade-off surface includes: compressed lines hold more instructions (effective capacity gain), decompressor in the fetch path (latency/bandwidth), and the address-remap problem (compressed and uncompressed instructions never share addresses → branch targets and BTB need translation) [ACADEMIC, primary].
- **Novelty vs DBs.** N-F3-6 stages fetch-bandwidth effects; front3's N-F3-4 staged *memory-side predecode* as a negative — but that negative is scoped to **x86-style instruction-length predecode** ("no primary literature exists"), which is a *different* mechanism (computing unknown boundaries) from **lossless decompression of a known compressed encoding** (CCRP-class, boundaries determined by the encoding itself). The decompress-at-fill design point for RVC/Zc-class cores — a shadow line format with a per-line valid-decompressed bit — is uncatalogued and is not refuted by N-F3-4.
- **Evidence class.** [ACADEMIC, primary 1997] for the mechanism and trade-off; [SIMULATED] for any modern gain.
- **Single-core applicability.** Perfect — one core's fetch path.
- **Honest gain band.** For the campaign's hypothetical embedded/wide-core design space (same booking as N-F3-6): fetch-bit savings are already booked by N-F3-6 (−25%); the *marginal* claim of decompress-at-fill over decode-stage decompression is **~1.0× on IPC** (RVC decompression is trivially cheap at fetch; CCRP mattered because Huffman decode was not) — the real marginal value is decode-stage simplicity and formal verification: CHERIoT-Ibex (arXiv:2502.04738, 2025) ships decompression as a *separate pipeline stage* fed from a fetch FIFO precisely to make the core formally verifiable [ACADEMIC, primary; shipped open-source design]. Book as **1.0× perf, correctness/verifiability value only**, unless a >2×-denser-than-RVC encoding (TU-Darmstadt CF 2026 "Advances in Instruction Compression and Memory Footprint Reduction for RISC-V" — pointer only, numbers not extracted) revives the placement question.
- **Implementation cost.** Moderate (line-format shadow state, fill-path decompressor).
- **Cheapest falsifier (2 h):** the same D7-CPI-model thought experiment N-F3-6 specified, plus a decode-stage vs fill-stage delta term; if ΔCPI < 0.5% and no verification story is wanted, close as "design point, no lever."

### N-F5-5 — Zcmt table jumps: the ISA merged dispatch tables into the fetch stream, and the cost is a second fetch the front end can hide

- **Mechanism.** RISC-V **Zcmt** (ratified Zc 1.0 family): `cm.jt`/`cm.jalt` replace jump-table sequences with one 16-bit instruction indexing a `JVT` jump-vector-table base CSR — an ISA-level dispatch-table compression aimed exactly at tier-0 dispatch and switch code in embedded cores. Documented cost: **executing a table jump takes two instruction fetches** (the `cm.jt` itself, then the target from the table), i.e., the decompression of a dispatch target is a *memory access* the front end must absorb [SPEC, ratified ISA manual; 10xEngineers Zce impact study as vendor-grade context].
- **Novelty vs DBs.** `Zcmt`/`Zce` appear nowhere in the DBs (grep-verified). The uncatalogued microarchitectural move is: **treat the JVT line as part of the fetch stream** — prefetch the indexed table line at decode-issue time or cache recently used table entries in the BTB's target field (the hardware analogue of N-F5-2's HOT tables, at ISA level) [SPECULATIVE — no published implementation of the prefetch found].
- **Evidence class.** [SPEC — ratified spec, double-fetch documented]; the fix is [SPECULATIVE].
- **Single-core applicability.** Perfect.
- **Honest gain band.** On embedded in-order cores where Zcmt targets, a mis-pipelined double fetch costs ~1 fetch bubble per table jump; interpreter-shaped embedded workloads (the campaign's T3 tier-0) dispatch every bytecode — a hidden JVT line is worth **~1–3% on dispatch-heavy embedded loops [MODEL, bubble arithmetic], 1.0× elsewhere**. Code-size win (the ISA's actual goal) is not a perf book.
- **Implementation cost.** Low (JVT-line prefetcher or BTB-target integration).
- **Cheapest falsifier (½ day):** coremark-style table-jump microbenchmark on any Zcmt-capable simulator (Spike+OT References class): count fetch bubbles with/without a one-entry JVT lookahead; kill if <0.5% cycles.

### N-F5-6 — Variable-length compressed fetch in shipping silicon: the Thumb-2 datapoint the DB never booked

- **Mechanism.** Thumb-2 (Cortex-A8 TRM, primary; ARM Thumb-2 supplement) is the only mass-shipping ISA that freely interleaves 16- and 32-bit encodings and *scales wide fetch on it*: the front end must read a halfword, classify length, and possibly fetch the second halfword — the exact predecode problem front2's N-F2-5 declared dead *for x86*, solved at scale in Arm's A-profile and M-profile lines for two decades, with measured net effect that code-density wins (~26–30% smaller than ARM per vendor docs) offset the alignment complexity at equal or better performance [SPEC + vendor docs; no independent measured ×-number surfaced — honest gap].
- **Novelty vs DBs.** front3's compressed-fetch entry is RVC-only and cites "fixed-width fetch is why Arm/Apple front ends scale" — the A64 claim; Thumb-2 is the counterexample *within the same vendor's history* and is uncatalogued. Correction-class entry: the DB's fixed-width-scales argument survives for A64 but must not be read as "variable length cannot scale" — Thumb-2 and x86 both scale wide fetch; the 2001 Michigan x86-decode citation front2 used predates both.
- **Evidence class.** [SPEC, primary documentation]; magnitudes [MODEL].
- **Single-core applicability.** Perfect.
- **Honest gain band.** **1.0×** (correction/lineage entry, no lever on shipping ISAs; design-space input for N-F3-6's "new designs" band).
- **Implementation cost.** n/a.
- **Cheapest falsifier.** None (correction).

**Lane B verdict.** The RVC family is catalogued and closed for perf; what was missed is the *placement* axis (N-F5-4: design point, not perf lever), the ISA-merged dispatch table (N-F5-5: small, falsifiable), and the shipping counterexample that variable length does scale (N-F5-6: correction). Honest: **lane B is near-saturated for perf on shipping ISAs**; its remaining value is design-space and correctness.

---

## 3. Lane C — the branch-predictor warming problem of short-lived processes (serverless-class)

The classic measured answer (Co & Skadron, *The Effects of Context Switching on Branch Predictor Performance*, U.Va. CS paper 2001, primary abstract verified): at OS-class time slices, context switching has **little to no effect** on misprediction rates — slices are longer than predictor training time [ACADEMIC, primary]. Every DB entry inherited that regime implicitly. The regime inverted: serverless-class invocations complete in **milliseconds** — shorter than modern predictor training time. This lane is the price of that inversion, and it was never catalogued.

### N-F5-7 — The cold-front-end penalty is measured at 31–114% CPI on serverless-class invocations; the mechanism class is front-end-state record-and-replay

- **Mechanism.** Schall, Margaritov, Ustiugov, Sandberg, Grot, *Lukewarm Serverless Functions: Characterization and Optimization*, ISCA 2022 (primary PDF verified): warm instances are invoked at seconds-to-minutes intervals and run milliseconds; microarchitectural state thrashes between invocations; cold state costs **+31–114% CPI vs warm**, with **fetch-latency stalls +94%** (fetch-bandwidth stalls only +22%) — the loss is concentrated in *instruction delivery and branch prediction*, and cold BTB/predictor state **defeats state-of-the-art front-end prefetchers** [ACADEMIC, primary; gem5 simulation]. Their **Jukebox** (ISCA'22) records the instruction working set and replays it into caches at invocation: **>95% of long-latency off-chip instruction misses eliminated** [ACADEMIC, primary].
- **Ignite** (Schall et al., *Warming Up a Cold Front-End with Ignite*, MICRO 2023, primary PDF verified) extends the class to the *predictor* side: records instructions + BTB + conditional-predictor working sets in unified metadata and restores all three on re-invocation; **avg +43% performance**; explicitly designed for per-context save/restore and applicable to context switches and security flushes, not just serverless [ACADEMIC, primary; gem5].
- **Novelty vs DBs.** Grep-verified zero hits for serverless/Ignite/Jukebox/Schall in all DBs. d1-front4's N-F4-5 covers *DBT-re-translation* cold state; d8-os2 covers *JVM-tier* warm-up (software/runtime); **front-end microarchitectural-state persistence across invocations is a new mechanism class**, and it is the first DB entry that treats *predictor state as a checkpointable per-context resource*.
- **Evidence class.** [ACADEMIC, primary, peer-reviewed (ISCA/MICRO); gem5-simulated magnitudes].
- **Single-core applicability.** The mechanisms are per-core front-end structures (one record buffer, one restore engine, one hart) — **compliant**. Honest flag: the *characterization* regime is a multi-instance server (functions interleaving on one core, not across cores); the single-core gain claim is "one core serving a stream of short-lived contexts," which is the campaign's T3-adjacent regime. Nothing requires a second processor.
- **Honest gain band.** +43% avg [ACADEMIC, in-paper] on serverless-shaped workloads; for the campaign: **1.0× on T1/T2 long-running kernels; T3/serverless-class segments where invocation < training time is where the 31–114% CPI band lives.** Composition: it is a *warm-up eliminator*, orthogonal to steady-state levers — composes multiplicatively with everything already booked, but only on the cold fraction of time (Amdahl on invocation length).
- **Implementation cost.** Moderate (record metadata structure + restore path; a software-visible trigger e.g. new invocation ioctl/ISA hint).
- **Cheapest falsifier (1 day):** on our own machine, measure a short-lived CPython/SQLite process (10⁷–10⁸ instructions) with `perf stat -e branch-misses,cycles` cold vs immediately re-invoked warm (same process image, warm BTB). If the cold-warm mispredict/cycle delta <2%, the lane is closed for our workload class and stays T3/serverless-only.

### N-F5-8 — The save/restore machinery already exists as patents and an embedded-core result: the per-context predictor-state checkpoint is a 32-bit-class problem when you only save the history

- **Mechanism.** Three primaries spanning 22 years: (a) Ramaswamy/... *et al.* (UCI), *Improving Branch Prediction Accuracy in Embedded Processors in the Presence of Context Switches*, ICCD 2003 (primary PDF verified): at **100K-instruction switch intervals** (the embedded/serverless boundary), saving **<32 bits** of history state per context yields **2–6% prediction-rate improvement** on small predictors [ACADEMIC, primary, in-paper simulation]; (b) **Arm's shipping-patent line**: US 10,838,730 B2, *Saving and restoring branch prediction state* — a branch state buffer that snapshots/restores active predictor state per execution context (virtualization/context-switch events) [PATENT, verified filing]; (c) the OPTS lineage (*Computers and Digital Techniques* 2002) partitioning predictor state per context [ACADEMIC, abstract-verified].
- **Novelty vs DBs.** Zero per-context predictor-save/restore entries in any DB (front4's N-F4-5 is DBT warm-up; the security side — BRB, two-level encryption, eIBRS tagging — is isolation machinery, priced for flushes not warm-up, and front4 §5 mentions ASID/PCID tagging only as a DBT requirement). The insight to stage: **the campaign's 10×-from-fair-baselines problem includes cold baselines** — every C5-class measured episode starts with a cold predictor, and per-context restore is the mechanism that makes short-episode measurement *and* short-lived execution honest.
- **Evidence class.** [ACADEMIC primary 2003] + [PATENT].
- **Single-core applicability.** Perfect — per-context state on one core; the patent's virtualization framing does not add processors.
- **Honest gain band.** 2–6% prediction-rate class at short slices [ACADEMIC]; scales with invocation density. On long-lived T1/T2: 1.0×. Honest software-only note: **without hardware exposure of predictor state, a kernel cannot restore it** — the software-only variant (profile-seeded warm-up) degenerates to the catalogued code-layout family; this lane's lever is hardware-or-nothing, and Ignite (N-F5-7) is its modern full form.
- **Implementation cost.** Low for history-only (the ICCD'03 result is <32 bits); moderate for full-table snapshot (Ignite).
- **Cheapest falsifier.** Same EV-2/perf rider as N-F5-7, plus an interleave variant: two alternating processes × ms-class slices; if alternating-run aggregate cycles ≈ solo-run cycles (Co & Skadron's regime), the lane is closed at OS timeslices and confined to serverless/DBT-episode regimes.

**Lane C verdict.** Not saturated — this is the wave's strongest new class. The measured anchors (31–114% CPI cold; +43% from restore; >95% I-miss elimination) are peer-reviewed primaries from 2022–2023, none catalogued. The regime boundary (Co & Skadron's "context switching doesn't matter" inverting at ms-class invocations) is the one-sentence version of why waves 1–4 missed it: every prior entry priced steady state.

---

## 4. Saturation verdict for the division

**Not saturated, but three of its sub-lanes are.** Uncatalogued classes found (lanes A and C) are real and primary-anchored. What *is* saturated: BTB organization/prefetch (front1/front2), indirect/RAS/loop-exit prediction (front4), µop-cache management (front2), compressed-fetch-for-perf (front3 + my lane B verdict). The genuinely unexplored adjacent space this wave opens for any future worker: **predictor state as a first-class per-context, checkpointable resource** (lane C) — it connects to d8-os2's checkpoint-restore entry (CRaC saves JVM state; Ignite saves front-end state; nobody has staged the composition), and it is the front-end completion of the campaign's pending "cold-baseline honesty" concern in rt-c5.

## 5. Single-core purity audit

All eight entries are one-core mechanisms. Flags: (1) N-F5-7's *characterization* is multi-instance server workloads — the mechanism is per-core but the measured regime includes interleaving on a shared core; booked T3/serverless-class only. (2) N-F5-3's Jazelle comparisons reference JIT-compiled warm state — a software tier, not a second processor; compliant. (3) N-F5-1's metadata table is per-process software state; no cross-core traffic. No multicore/GPU/accelerator dependency found in any staged entry.

## 6. Dropped threads (rule 2 — honest effort, could not verify, so dropped)

- **WO 2024/031108 "Branch prediction checkpoint state restoration"**: filing exists, but the only surfaced applicant record ("Sang Wook Do") and zero extractable technical detail or assignee verification in budget — dropped as unverifiable; US 10,838,730 B2 covers the same mechanism class with a verified Arm assignment.
- **ParTAGE**: surfaced only in a side-channel-security context (BRB paper citation chain); no primary ParTAGE record with performance numbers surfaced in two follow-ups — folded into N-F5-8's lineage note, not staged separately.
- **"Hardware lookahead dispatch" as a *separate* mechanism from arXiv:2609.34263**: D8-OS3-1's flag pointed at exactly this paper; no second, distinct hardware-dispatch paper surfaced — the class is staged once (N-F5-1).
- **Thumb-2 vs ARM independent measured performance delta**: only vendor documentation and Stack-Overflow-grade claims surfaced; per rule 2 the ×-number is NOT quoted and the entry is staged as [SPEC/MODEL] lineage only.
- **TU-Darmstadt CF 2026 RISC-V compression paper**: pointer recorded in N-F5-4; numbers not extractable in budget, not staged as an entry.

## 7. TOP-3 strongest findings

1. **N-F5-7 — Ignite/Jukebox: the cold-front-end penalty of short-lived invocations is measured at 31–114% CPI, and record-and-replay of front-end state recovers +43% avg** (ISCA'22 + MICRO'23, peer-reviewed primaries, grep-verified absent from every DB). The wave's only new *mechanism class with large measured magnitude*; single-core compliant with one honest regime flag; falsifiable in one perf run on our own machine.
2. **N-F5-1 — Software-supplied dispatch-target metadata + 1.3 KB hardware lookahead engine kills 73.7% of bytecode-jump mispredictions** (arXiv:2609.34263, flagged-but-never-chased by d8-os3): a new co-design class — the front end's hardest tier-0 prediction handed over as data. Honest +3.2% IPC measured; T3 tier-0-concentrated.
3. **N-F5-8 — Per-context predictor-state save/restore is a <32-bit-class problem at short slices (ICCD'03: +2–6% prediction rate) and already exists as a shipping-patent line (Arm US 10,838,730 B2)** — the mechanism that makes short-episode campaigns and serverless-class execution honest, and the missing composition partner for d8-os2's checkpoint-restore entry.
