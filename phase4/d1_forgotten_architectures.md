# Division 1: Forgotten, Abandoned, Unconventional CPU Architectures

Phase 4 "Breakthrough Hunt" — Division 1 output. Written per campaign rules
(citation + venue/year/baseline for every claim; evidence labels
[MEASURED]/[ACADEMIC]/[SIMULATED]/[THEORETICAL]/[SPECULATIVE]; unverifiable
threads dropped). Ruling vocabulary: **SC-COMPLIANT** = mechanism can raise
single-thread performance on one core without thread-level parallelism;
**SC-REJECTED** = depends on TLP/TM that the single-core constraint forbids;
**SC-PARTIAL** = the compliant subset is extracted and logged.

Positioning vs Phase 3: the open gap is ~1.3–2× composed on top of five
measured classes, and the **serial-chain / pointer-heavy W2 wall** is the
residual hard case (hardware-only: IMPICA + address prediction, E9' last
chance). Division 1's job: find dead architectures whose mechanisms attack
exactly that wall.

---

## 0. Coverage table — every assigned target, with its ruling

| Architecture | What it was | Verdict for our campaign |
|---|---|---|
| **Swarm** (Sanchez, Kozyrakis; ISCA 2014) | Tiled multicore, ordered-data-structure speculation, 1024-task windows, selective aborts | Catalogued → **deepened, not re-logged** (§1). The entire lineage is multicore; nobody published the single-core reduction — this is our miss |
| Swarm lineage: **Hive** (MICRO 2016), **FRACTAL** (ISCA 2017), **Chronos** (ASPLOS 2020), **eSW/reprioritizing** (Posluns et al., ISCA 2022) | Scheduler-carried dependence speculation; nested speculative parallelism (88× at 256 cores); accelerator-oriented speculation; reprioritized ordered parallelism | All SC-REJECTED as built; all SC-COMPLIANT as semantics (§1) |
| **iAPX 432** (Intel, 1981) | Capability/tagged object memory, ADs for all access, hardware GC | SC-PARTIAL: tagged-pointer hardware is now proven affordable; modern constraint that changed = memory-safety market pull + compilers (§2) |
| **SOAR** (Ungar et al., ISCA 1987) | Tagged RISC for Smalltalk; parallel tag checks, software trap fallback | SC-COMPLIANT but small multiplier (§3) |
| **Rekursiv** (Harland, Linn Products, 1988) | Recursive microcode, tagged object memory, persistent VM objects | SC-COMPLIANT but no measured speed evidence; expressiveness machine, not speed machine (§4) |
| **Cray MTA / XMT** (TERA → Cray, 1988–2010s) | Barrel multithreading, 21-cycle/instr single thread, no data caches, word-level **full/empty bits** | SC-REJECTED as built (pure TLP). Compliant salvage: readiness-tagged memory as the *substrate* for §5 (§5) |
| **MIT M-Machine** (Dally, Fillo, Keckler; 1993–97) | Multithreaded MAP nodes, sentinel-terminated speculative memory ops, FILM messages | SC-REJECTED (multithreaded). One salvage: sentinels = invalid-marker loads for pointer speculation (§6) |
| **iWarp** (CMU/Intel, 1988–93) | Systolic array PEs with integrated comm agent | SC-REJECTED; already covered by TTA-standalone exclusion |
| **Sun MAJC 5200** (Sun, ~1999) | Dual-core VLIW, "space-time computing" (speculative multithreading) | SC-REJECTED; instructive negative: **data speculation deliberately omitted** from silicon (§7) |
| **Alpha 21464 / EV8** (DEC/Compaq, cancelled 2001) | 8-issue OoO 4-way SMT | SC-REJECTED (SMT-as-single-thread is excluded in NOVELTY_DB). Killed by Itanium strategy, not by SMT — no salvage beyond SMT exclusion |
| **Project Denver** (NVIDIA, ~2011–15) | ARM decoder + software binary translation → internal VLIW, 128 MB code cache, up to 7 µops/cycle translated | SC-PARTIAL: software-decoupled translation is a real single-core latency-hiding layer; already adjacent to dual-ISA translation (catalogued). Denver 2 shipping evidence that the mechanism worked, Carmel abandonment shows it wasn't worth it. **Log as negative datapoint** |
| **Larrabee-as-CPU** (Intel, 2009→Xeon Phi) | In-order P54C-descended cores + 512-bit VPU | SC-REJECTED as CPU (in-order core without OoO destroys single-thread); vector-without-OoO lesson folded into the vector/quant class already measured (~3× W3). No new mechanism |
| **Transmeta** | Binary translation | Covered — skipped per assignment |
| **"condor engineering"** (assignment hint) | Resolves to **Condor Computing** (Andes subsidiary, Austin, founded Mar 2023) building the **"Cuzco"** datacenter RISC-V core; reportedly shut down (Jon Peddie Research; The Next Platform, Sep 2025 launch coverage) | Modern abandonment, thin public microarch detail; logged as a modern echo only (§8). No x86 "Condor" codename exists in public sources |
| **Destroy/MACSI** (assignment hint) | **DROPPED — unverifiable.** No literature under either name connects to a known architecture project. Zero corroborating sources after search | Dropped per campaign rule |
| **Task Superscalar** (Etsion et al., HotPar 2010; hardware design analysis, Procedia CS 2013) | Tasks scheduled as first-class items in an OoO window, processors as functional units | SC-PARTIAL: its single-core reduction is effectively the CRIB-lineage / task-as-muop idea already catalogued. **No new entry** — logged to prevent duplication |

---

## 1. DISCOVERY A: The single-core reduction of Swarm — ordered-shred speculation inside one OoO window

**Mechanism.** Swarm's real invention is not parallelism; it is **speculation on a serial order held by an ordered data structure** (timestamps, tree keys, priority queues): execute a task speculatively ahead of its true serial position, detect conflict (read-after-ordered-write), roll back *selectively* (only dependent later tasks), forward speculative values. Every built implementation (Swarm, Hive, FRACTAL, Chronos, eSW) instantiates this across cores. But the semantics reduce exactly onto one core: a task is just a multi-instruction window with (a) a per-task version record, (b) eager version management with forwarding, (c) selective abort at task granularity instead of the ROB's instruction granularity. An OoO core already has the ROB, the load-store queue's disambiguation, and checkpoints (CPR — catalogued); what it lacks is task-granular abort and task-granular speculative forwarding of *memory* writes that span thousands of instructions.

**Why Phase 1–3 missed it.** Phase 2/3 treated ordered parallelism as a parallel-machine topic and covered the single-thread memory-latency levers separately (runahead, AMU, IMPICA). The E2b/E2f batch work is in fact *software-emulating* Swarm-style early issue ("batched head issue" ≈ speculative head dispatch; sink-check ≈ serial-order verification), but no lane connected that to the Swarm literature — so the hardware version of the mechanism (task-granular versioning making aborts cheap enough for pointer-heavy W2) was never priced. NOVELTY_DB lists "futures concept" under ISA but nothing about ordered-structure speculation hardware.

**Strongest evidence.**
- Sanchez, Kozyrakis, "Swarm: A Scalable Architecture for Ordered Parallelism," ISCA 2014 — 2.8–18× over sequential baselines on ordered graph workloads [ACADEMIC, multicore].
- Saeidi et al., "Hive: A Hardware ... Scheduler-Carried Dependence Speculation," MICRO 2016 — reduces spurious conflicts vs Swarm [ACADEMIC, multicore].
- Bhanushali et al., "Fractal: An Execution Model for Fine-Grain Nested Speculative Parallelism," ISCA 2017 — up to 88× at 256 cores on composed speculative algorithms [ACADEMIC, multicore; the 88× embeds parallelism, not single-core signal].
- Posluns et al., ISCA 2022 (reprioritizing ordered parallelism) — proves the ordered-speculation machinery still improves 8 years later [ACADEMIC, multicore].
- Our own Phase 3: E2f measured 5.4× (reproduced 4.2× without prefetch) from staged batch forms on the same W2 kernel [MEASURED] — i.e., the software shadow of this mechanism already carries most of a class multiplier.
- Single-core compliance ruling: **SC-COMPLIANT** — all work stays on one core's pipeline; the ordering that Swarm protects is a *data-structure* serial order, not a thread order. Hardware adds: task-granular ROB sections, memory-version masks, selective abort (Swarm's own conflict-scan structure shrunk to one core).

**What modern constraint changed to resurrect it.** (1) Pointers got expensive for a different reason than 2014 assumed: W2 serial chains are now the measured wall (Phase 3 §5.4); (2) memory-system capacity makes wide speculative *write* versioning feasible on-die (3D-stacked cache/X3D catalogued as enabler); (3) ML/agent-style workloads are dominated by ordered pointer structures (schedules, tries, heaps) — the 2014 graph-processing motivation generalizes.

**Cheap falsification experiment (days, software).** Emulate task-granular abort in the existing E2f batch probe: checkpoint at batch granularity, inject the abort rate Swarm-style conflict detection would produce, and measure the slowdown of abort handling vs the 4.2–5.4× staged baseline. Decision rule: if abort-handling overhead ≤15% of the 4.2× gain, hardware task-granular versioning plausibly adds ≥1.2× on W2; if emulated aborts collapse the gain (>50% loss), the hardware mechanism dies on our workload and the thread stays multicore-only.

---

## 2. DISCOVERY B: Tagged/capability memory died three times for latency reasons that no longer hold — and the resurrection is already in shipping silicon

**Mechanism.** iAPX 432 paid indirection+tag on every access (ADs, no instruction literals, 64 KB segments; compiler cost 25–35% of its loss — Gem rough consensus; Wikipedia; The Chip Letter postmortem 2023–26 wave) [ACADEMIC]. SOAR paid tag checks but *speculated past them* (parallel tag check + software trap on mismatch, 2× over RISC II at equal cycle time — Ungar et al., "The Design and Evaluation of a High Performance Smalltalk System," MIT Press 1987) [ACADEMIC]. Rekursiv paid tags for object persistence with recursive microcode (Harland 1988, four gate arrays) — abandoned within a year because SPARC/486 passed it [ACADEMIC]. The repeated death pattern: **tag/capability logic sat on the critical path of every memory access.**

**Why Phase 1–3 missed it.** NOVELTY_DB covers prefetchers, compression, IMPICA — nothing about pointer *metadata in memory* as a latency/safety substrate. CHERI appears nowhere. The campaign treated memory safety as free-lunch-adjacent, not as a possible mechanism.

**Strongest evidence — the resurrection:**
- **Arm MTE is shipping**: Google Pixel 8 (Tensor G3, Oct 2023) is the first production MTE implementation; Arm estimates 1–2% ASYNC overhead for typical workloads [MEASURED, shipping silicon].
- But pointer-chasing workloads break it: independent 2026 measurements (arXiv:2601.11786, "ARM MTE Performance in Practice") show up to 1.82× slowdown on SPEC-class code and up to **6.64×** on memory-subsystem-stressing/pointer-chasing workloads, root-caused to **structural hazards between concurrent tag-check and data access in the Pixel big core** — the same critical-path disease that killed 432/SOAR/Rekursiv, now with a precise silicon-level diagnosis [MEASURED].
- CHERI-side latency check: database study (arXiv:2610.11525, 2026) measures 14–38% overhead on scans, worse on inter-node pointer chasing, with Morello-style checks off the critical path only when layout cooperates [MEASURED].

**The discovery proper.** A *fixed* tag-check pipeline (tag-check and access in parallel, not serialized — exactly the fix the 2026 paper implies) makes tagged memory ~free. Then the tag bits in memory become a **hardware substrate we can repurpose**: version/readiness bits for §1's ordered-shred speculation, or bounds+provenance metadata usable as prefetch hints (§3). Three dead architectures converge on one insight: tagged memory is cheap *if and only if* the check is parallel to the access; it took MTE's flawed shipping silicon plus a 2026 postmortem to prove both the cheapness and the failure mode.

**Single-core ruling.** **SC-COMPLIANT** — tagging is per-access hardware state, no threads involved.

**Cheap falsification experiment.** In the E2f probe, add 4 shadow bits per 16-byte block in software (a shadow-memory map), store batch/epoch versions there, and check whether version-bit checks add <5% time at 4.2× throughput; separately, re-run any available MTE-on Pixel 8 SPEC pointer-chasing case with tag-check pipelining simulated at the point of the 6.64× pathology. Days; uses existing harness.

---

## 3. DISCOVERY C: CHERI-picking — capability metadata as pointer-prefetch structure (the "CHERI-moredata" hint, resolved)

**Mechanism.** CHERI capabilities are (base, length) pairs checked in hardware. Every pointer load therefore *reveals* — for free, in the existing hardware — the bounds of the object it points into. CHERI-picking (Patel et al., PLOS 2023 workshop, with Seltzer's group; also UBc copy plos23-final64) uses capability metadata during traversal to prefetch the pages subsequent pointers will land in: during linked-list/BFS traversal it reduces major faults and beats the default prefetcher by **up to 3×** on a linked-list microbenchmark and BFS over the Wikipedia-links dataset [ACADEMIC/MEASURED — page-fault-dominated regime]. Plain prefetching (Bingo/Pythia/MLOP/Sandbox) is catalogued; what is *not* catalogued is using **pointer-carrying metadata already in the memory system** as the prefetch oracle — i.e., the structure of the data structure, mined from the pointer representation itself rather than learned by the prefetcher.

**Why Phase 1–3 missed it.** The memory lane treated prefetching as a black-box correlation problem (Bingo et al.) and treated CHERI as a security tax, never as an oracle. "CHERI-moredata" in the assignment brief pointed here but was never resolved before this division.

**Strongest evidence.** PLOS 2023 paper as above; corroborated by the 2026 database-on-CHERI study showing traversal behavior is the sensitive term in CHERI's cost model [MEASURED].

**Single-core ruling.** **SC-COMPLIANT** — pure per-core fetch behavior; no parallelism.

**What modern constraint changed.** 3D-stacked memory (catalogued enabler) changes the prefetch-value calculus: with latency ~1/3 of DDR, a high-precision pointer-guided prefetch pays off where learned prefetchers could not. Also, bounded pointers enable *safe speculative traversal* — you can prefetch-into and even speculatively read within a capability's bounds without fault risk, which no vanilla-pointer machine can do.

**Cheap falsification experiment.** Take E2f's linked-structure workload; simulate capability bounds in software (store (base,len) next to each node); prefetch the next node's page when the current node's capability is loaded. Measure vs the E2f baseline (which already showed prefetch composes weakly with batch — so the test is whether capability-prefetch beats *batch alone* on the pointer-descent segments, not just raw traversal). If <10% gain over batch-only, drop.

---

## 4. Per-target salvage notes (short entries; rulings inline)

**iAPX 432 — what died and why it matters now.** Composite pointers in C-like structures had no hardware support (compiler-emitted tag-preservation code), 64 KB segment limit, no instruction-stream literals, no local data registers, Ada compiler −25–35% [ACADEMIC; Wikipedia; The Chip Letter, mark.engineer engineering postmortems 2026]. *Modern constraint changed:* bounds-carrying pointers cost ~5% or less when checked in parallel with access (Morello-class), and the demand-side pull (memory safety) is a multi-billion-dollar market absent in 1981. Salvage for us: 432 is evidence that pointer metadata per access is *architecturally absorbable* when the check is parallel — feeds §2/§3. SC-COMPLIANT (as substrate).

**SOAR — the speculation trick that generalizes.** Tag check in parallel with the op; trap only on mismatch (assume-int). This is value-class speculation done in 1987 with zero hardware prediction tables — the *shape* of a cheap dynamic-language W2 accelerator. Modern echo: JS engines do the identical trick in software (inline caches + bailout); a shipping-chip tag/unit (e.g., an MTE-like check repurposed for type tags) would give them hardware bailouts. Multiplier is likely small (SOAR measured 2× over a same-cycle RISC II *for Smalltalk specifically*) [ACADEMIC, ISCA'87]. SC-COMPLIANT. Falsification: run V8-class pointer-heavy traces through our probe with simulated tag-bailout; expected ceiling ~1.1× on W2 — probably below our bar; log and move on.

**Rekursiv.** Recursive microcode = instructions that can call themselves, with paging below the instruction level (Harland, Linn Products 1988; Numerik/Logik/Objekt/Klock gate arrays) [ACADEMIC]. No speed evidence survives; abandoned on perf grounds within a year. The one modern echo: user-defined instruction semantics in *reconfigurable* control store is what eBPF/DPU micro-engines and ML-ISA extensions reinvent — but for our 10× ledger it contributes no measured multiplier. SC-COMPLIANT, LOW VALUE. Kept only as lineage for §2's tagged-object memory.

**Cray MTA/XMT.** Barrel multithreading, 21 cycles/instruction single-thread latency, no data caches, 128 threads/CPU, full/empty bits per word [ACADEMIC; Wikipedia; InfoQ retrospective]. Ruling: **SC-REJECTED as a machine** — its whole speed story is TLP-from-many-threads, and NOVELTY_DB excludes SMT-as-single-thread (this is coarser and even further out). Honest salvage, two items: (1) the full/empty readiness bit is the memory-side primitive §1 and §5 need (Swarm's version bits ≈ full/empty generalization); (2) its total-cachelessness is the extreme endpoint of E2f's finding that layout+explicit movement beats cache-implicit behavior on W2 — a design-space anchor, not a mechanism. Falsification is subsumed by §1's.

**MIT M-Machine.** MAP chip: cycle-interleaved multithreaded clusters, sentinel-terminated speculative loads (a sentinel word marks not-yet-produced data so speculative consumers fault/branch on sentinel instead of polling), integrated virtual memory across a 3D mesh [ACADEMIC; Dally et al., "The M-Machine Multicomputer," Int'l J. Parallel Programming 1996; Stanford Hot Chips 1997]. Ruling: **SC-REJECTED as built (multithreaded), SC-PARTIAL on one mechanism** — sentinel loads are a single-core idea: a *distinguished invalid value* that lets a load be issued speculatively before its producer, with detection at use. That is Ravenel-class address-prediction's cheaper cousin (predict "no data yet" instead of predicting the address). No standalone measured result exists for single-core sentinel speculation — the mechanism has never been isolated. Falsification: in E2f, emulate sentinel semantics as "load-before-producer returns marker, branch at consumer" and measure vs Ravenel-style address prediction in the same probe; whichever is cheaper per recovered chain wins the residual serial-chain slot against E9'.

**Sun MAJC 5200.** Dual-core VLIW, variable-length instruction packets, generalized FUs, "space-time computing" = compiler-exposed speculative multithreading; **data speculation deliberately left out of silicon** (the design assumed Java/multimedia, throughput over latency) [ACADEMIC; Wikipedia/MAJC; Stanford EE380 abstract 2000]. Ruling: SC-REJECTED. Value here is *negative evidence*: the one feature MAJC shipped-cards-then-died without is the one (data speculation) our campaign keeps shortlisting — VLIW+no-data-spec died, and the 2000s consensus (VLIW/EPIC excluded in NOVELTY_DB) should not be read as a verdict on data speculation itself, which was never the tested variable in MAJC. Logged to prevent a wrong historical inference.

**Alpha 21464 / EV8.** 8-issue OoO, 4-way SMT, cancelled 2001 for Itanium strategy, not for technical failure [ACADEMIC; Wikipedia; MPR Dec 1999]. Ruling: SC-REJECTED (SMT excluded). Nothing survives that the DB doesn't already hold (its fetch/branch machinery is in the TAGE/perceptron family). **No new entry.**

**Project Denver (NVIDIA).** x86 ambitions killed by licensing; shipped as ARM+software-translation-to-VLIW with a 128 MB optimized-code cache, up to 7 µops/cycle translated vs 2 native [ACADEMIC/MEASURED, WikiChip Denver page; Wikipedia]. Carmel (successor) dropped translation — the honest post-mortem: translation wins only where software paths are stable and hot, which on client SoCs was rare. Ruling: SC-PARTIAL but **negative datapoint** for T3 (legacy-binary) expectations: even a full-stack translation layer with heroic caches didn't create a durable win over conventional OoO on the same process. Downgrades any residual hope that T3's ~2.7–3.6× could ride translation hardware beyond what BOLT-class tools give in software. No new mechanism.

**Larrabee/Xeon-Phi-as-CPU.** In-order P54C cores + 512-bit VPU + coherent ring: as a *CPU* it failed (single-thread = in-order P5); as a vector offload it survived 5 years [ACADEMIC; Seiler et al., SIGGRAPH 2008]. Confirms NOVELTY_DB's vector class is the right home; no single-core mechanism beyond "vector width needs OoO or explicit prefetch discipline." **No new entry.**

**Condor Computing / "Cuzco" (Andes).** Founded Mar 2023 to build a datacenter-class RISC-V core ("Cuzco", RVA23, Austin); reported shut down ~2026 (Jon Peddie Research "Condor flies no more"; SemiWiki; The Next Platform Sep 2025) [ACADEMIC/PRESS]. Too little public microarchitectural detail to mine a mechanism; logged as (a) confirmation that non-incumbent wide cores keep dying for ecosystem reasons, (b) a watch-item: if Cuzco's papers surface, check whether it contains any ordered-speculation machinery. **No mechanism claimed.**

---

## 5. Cross-division synthesis: what Division 1 adds to the 10× ledger

1. **The strongest single contribution is Discovery A + §2 combined**: ordered-shred speculation on one core needs (a) task-granular versioning and (b) memory-side bits — the bits exist in shipping tagged-memory silicon (MTE), and the known failure mode (serialized tag check) has a named fix. The resurrected-then-broken-by-integration pattern is the classic "what changed" answer: *the constraint that killed tagged memory (per-access latency) is now a pipeline-implementation bug, not an architectural law.*
2. **Negative space is also informative**: MAJC omitted data speculation; Denver's translation didn't durably win; EV8's death was strategic; Larrabee's failure was in-order cores, not vectors. None of these break Phase 3's portfolio; two of them (Denver→T3, Larrabee→vector class) *tighten* existing estimates.
3. **The W2 serial-chain wall gains two candidate hardware levers beyond E9'** (IMPICA + address prediction): task-granular selective abort (A) and sentinel loads (M-Machine salvage) — both cheaply falsifiable in the existing E2f/E9' probes.

## Proposed additions for phase4/NOVELTY_DB.md (not written there per file-ownership rules; add via integrator)

- `ordered-shred speculation (single-core reduction of Swarm lineage)` — pending falsification experiment §1.
- `capability-metadata prefetch oracle (CHERI-picking, PLOS'23)` — new, SC-COMPLIANT.
- `tagged-memory-as-speculation-substrate (MTE shipping; 6.64× hazard postmortem arXiv:2601.11786)` — SC-COMPLIANT, substrate status.
- `sentinel loads (M-Machine) as alternative to address prediction` — untested; pairs with E9'.
- Negative logs: Denver translation (T3 ceiling), MAJC (data-speculation omission), EV8 (SMT exclusion), Condor/Cuzco (modern abandonment).

## Dropped threads (per campaign rules)

- **"Destroy/MACSI"** (assignment hint) — no identifiable architecture found under either name; zero corroborating sources. Dropped.
- **Piper/"data-dependent pipelining for pointer chasing"** — the specific ASPLOS-era software work I sought could not be verified under that name (searches surfaced unrelated ML "Piper" systems). Dropped rather than mis-cited.
- **Rekursiv speed claims** — no surviving performance measurements; kept only as tagged-memory lineage, explicitly labeled LOW VALUE.

---

## TOP-3 DISCOVERIES

1. **Ordered-shred speculation: the single-core reduction of the entire Swarm lineage (Swarm ISCA'14 → Hive MICRO'16 → FRACTAL ISCA'17 → Chronos ASPLOS'20 → eSW ISCA'22) has never been built or priced.** Every implementation spends the mechanism on cores; the semantics (task-granular versioning, selective abort, speculative forwarding on a *data-structure* serial order) reduce exactly onto one OoO core's ROB/LSQ and directly attack the measured W2 serial-chain wall. Phase 3's E2f (4.2–5.4× [MEASURED]) is the software shadow of this hardware. Falsify in days by emulating task-granular aborts in E2f.
2. **Tagged memory is resurrected in shipping silicon (Arm MTE, Pixel 8, 2023) — and a 2026 postmortem (up to 6.64× pointer-chasing slowdown) locates its death-cause as a fixable *pipeline structural hazard*, not an architectural cost.** Once tag-checks run parallel to access, memory-resident tag/version bits become the substrate for single-core ordered speculation (A) and readiness semantics (MTA's full/empty bits, generalized). Three dead architectures (432, SOAR, Rekursiv) converge on the same lesson; MTE proves the hardware bill.
3. **CHERI-picking (Patel et al., PLOS 2023): capability (base, length) metadata used as a pointer-structure prefetch oracle — up to 3× over default prefetchers on linked-list/BFS traversal.** Pointer-carrying metadata already in the memory system beats learned prefetchers precisely on the W2/pointer-heavy class the campaign's prefetchers (Bingo/Pythia family) serve worst; composes with 3D-stacked-memory economics. SC-COMPLIANT; falsifiable against E2f batch-only in the same harness.
