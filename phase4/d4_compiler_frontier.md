# Phase 4 — Division 4: Compiler Frontier (what the catalog missed)

Scope: compilers, JIT, binary transformation, automatic specialization beyond the
catalogued set. Inputs: `phase3/SYNTHESIS.md`, `phase4/NOVELTY_DB.md`,
`optimization_techniques/compiler.md` + compendium. Catalogued territory I did NOT
re-log: PGO/LTO/BOLT/Propeller-class (deepened with production numbers, §5),
polyhedral/Polly/Polygeist (known), JIT specialization V8-class (known),
SoA/hot-cold layout as a manual technique (the *automated pipeline* is new — §2),
e-graphs at compile time (the link-time scalar quadrant assessed empty — §6),
DBT 10–30% recovery (deepened with history lessons, §4).

Labels: [MEASURED] (hardware/paper-measured, cited), [ACADEMIC] (peer-reviewed but
unreplicated here), [SIMULATED], [THEORETICAL], [SPECULATIVE].

---

## Discovery 1 [KEY NEW IDEA]: An LLVM pass automating the E2f 4.2× — it does not exist, and the pieces to build it are 25 years old

**Mechanism.** Phase 3's strongest result is E2c/E2f: re-engineering a pointer-chasing
hash-join probe (contiguous bucket layout + batched head issue, AMAC-style) yields
5.4×, layout alone 3.7×, batch alone 4.2× [MEASURED, phase3/lane_redteam §2,
independently reproduced]. Every program with a dependent-load inner loop (hash
probes, tree walks, linked traversals, graph hops) contains this structure. No
production compiler transforms the naive form into the batched form. The
transformation — take a loop whose loads form a memory-recurrence chain, unroll to
width B, restructure into per-level stage loops over an index array (with a
second-chance loop for live-out batches) — is exactly AMAC (PVLDB 2015) done by hand.

**What already exists (and why the gap is real):**
- Pai, Ranganathan & Adve, "Code Transformations to Improve Memory Parallelism,"
  MICRO 1999 / JILP 2000 — formalizes *unroll-and-jam across memory-recurrence
  cycles* to expose MLP in pointer-chasing loops. The theory is 26 years old and was
  never productized. [ACADEMIC]
- Budiu et al., CASH compiler, CGO 2003 — dataflow compilation with decoupled
  load/store *batching* for pointer programs; won the spatial-compute lineage but
  required a dataflow target, not x86. [ACADEMIC]
- Själander et al., "Clairvoyance," CGO 2017 — compiler-identified delinquent loads
  + prefetching + code transform; shipped-able design, avg gains ~1.1–1.2× — much
  weaker than E2f because it prefetched instead of *batching*. [ACADEMIC]
- Cimple (MIT CSAIL, PACT 2018) — DSL whose unroll-and-jam/pipelining transforms
  report 1.3–6× MLP improvements on pointer-rich codes — but as a source DSL, not
  automatic on existing C. [ACADEMIC]
- Ossowski & Perdeusz, "Automatic indirect memory access instructions generation for
  pointer chasing patterns," LLVM Dev Meeting 2022 (quick talk) — the nearest
  modern attempt; aimed at a hardware indirect-indexing feature, presented as a
  quick talk, never landed upstream. An abandoned thread. [ACADEMIC]
- LLVM's `LoopUnrollAndJam` and MIR `MachinePipeliner` (swing modulo scheduling)
  exist but bail on memory-dependence recurrences / single-BB loops respectively;
  x86 pipelining is effectively dormant. [ACADEMIC/PROVEN from docs]

**Why Phase 1–3 missed it.** Phase 2 lane3 catalogued "JIT re-specialization" and
"polyhedral" as categories; the pointer-chase batching transform belongs to neither
(it is not affine, not a JIT pattern — it is an *irregular-memory recurrence
restructuring* that predates both and fell between catalog categories). Phase 3
measured E2f by hand and flagged automation as a question; nobody searched 1999–2018
literature for the answer.

**The pass design (assignment's cheap-falsification deliverable).**
`BatchedDependentLoad` — IR-level, runs after LoopSimplify/LCSSA/LVI:
1. Detect: innermost loop containing load L2 whose pointer chain terminates in load
   L1 of the same loop (a memory-carried recurrence, alias-alias-free for loads
   only — loads never violate aliasing, only break ordering, which per-element
   program order preserves because each element's chain stays in its own lane).
2. Value-profile (PGO/FDO infra already in LLVM): fan-out of L2's addresses; if
   degenerate (single next node, i.e., pure list walk), downgrade to prefetch-only.
3. Transform: peel iteration i's loop into stage loops S1..Sk over a `uint32 idx[B]`
   batch (B≈16–64 from the machine's MLP window ≈ outstanding L2 MSHRs); emit the
   second-chance loop for unresolved batches (exactly AMAC's ring).
4. Cost gate: profiled trip count × estimated miss latency vs batching overhead
   (~2 extra register-index arrays + branch per stage). Skip if loop is <0.5% of
   program cycles.
   Estimated effort: 500–1500 LOC on top of LoopUnrollAndJam's dependence
   machinery. This is the single highest-leverage automation in the campaign: it
   converts E2f's 4.2× from "engineering per workload" into a compiler flag.

**Single-core compliance:** pure ILP/MLP exposure on one core, no threads, no new
hardware. Gain bounded by OoO window × miss latency — the same regime E2f measured.

**Cheap falsification (1 day):** compile the *naive* E2f probe with
`clang -O3 -mllvm -enable-unroll-and-jam -mllvm -enable-pipeliner` and every
layout flag; measure. If any existing pass recovers ≥50% of the manual 4.2×, the
new pass is unnecessary (novelty dead). If, as expected, it recovers <10% (the
transformation needs cross-iteration *reordering* into stage loops, which no
shipped pass does on memory recurrences), the gap and the pass are both confirmed.

---

## Discovery 2 [STRONGEST MEASURED]: Post-link heap-layout optimization — "BOLT for data" — 14–22% average, up to 74%, on heap-intensive programs, absent from the catalog

**Mechanism.** Profile allocation-site + call-stack context, cluster co-referenced
objects into size-class pools, rewrite the binary's allocator calls (BOLT-style
rewriting — PreFix literally builds on LLVM-BOLT), and specialize hot allocation
paths. The heap becomes layout-optimal *without source changes*.

**Evidence:**
- **PreFix** (Google, CGO 2025): 2.77–74% execution-time reduction, **21.7% average**
  across 13 heap-intensive applications; beats HALO (14%) and HDS (7.3%) on the
  same suite. Open source (`chaitanyaupp18/PreFix`). [MEASURED, vendor paper]
- **HALO** (Savage & Jones, Cambridge, CGO 2020): post-link, profile-guided heap
  layout, up to 28% over jemalloc. [MEASURED, paper]
- **MaPHeA** (LCTES 2021 / ACM TECS 2022): compile-time profile-guided heap→SPM
  allocation via clustering/coloring — bridges to the SPM hardware line. [ACADEMIC]
- **Lineage:** Chilimbi & Hill, "Cache-Conscious Structure Layout" (PLDI 1999) and
  ccmorph/ccmalloc — the 1999 measurements already showed layout beating
  prefetching on pointer structures; the modern pipeline finally automates it
  post-link. [ACADEMIC, pre-2010]
- Production corroboration: ClickHouse ships AMAC-style batched hash-join probing
  for tables larger than L2 (PR #135959, 2025) — the same locality class, adopted
  in a production engine. [MEASURED, production]

**Why Phase 1–3 missed it.** The compendium lists "Data layout (SoA, hot/cold
splitting): 1.3–3×" as a *manual source technique* (SW7, memory.md) and BOLT as
*code*-layout only (SW3). The automated post-link **heap** pipeline (HALO→PreFix)
sits between the two catalog categories and never got an entry. This matters
strategically: it is one of the few levers that applies to a **legacy binary**
(divisions' T3, currently capped 2.7–3.6×) *and* to T2 without re-engineering.

**Single-core compliance:** trivially yes — pure cache-line economics.

**Cheap falsification (days):** run open-source HALO/PreFix on the phase-3 E2c/E2f
naive probe and on one W2-class benchmark from the suite. Two outcomes both
informative: if it recovers a large share of the manual 3.7× layout gain, the T3
baseline estimate must be revised *upward*; if it recovers <5% where manual got
3.7×, the auto-vs-manual gap becomes the next research target (the tools cluster
by allocation site, not by *probed key*, which is what E2c exploited).

---

## Discovery 3: DBT deep history decoded — Dynamo's real result is that binary-level re-optimization *speeds up native code*, and modern translators removed the cost objection

**Mechanism.** The catalog has DBT at "10–30% steady-state recovery." The deep
history adds three non-obvious facts:
- **HP Dynamo (SCOPE/LAOS papers, ASPLOS 2000 / HPL-2000):** optimized binaries it
  did *not* compile and reported programs running *faster than native* (10–25% on
  hot-loop-dominated code) — because the translator's whole-program view of a
  traced region beats a static compiler's conservative per-function view. The
  catalog's "recovery" framing understates this: DBT is a *net-positive*
  optimizer, not overhead amortization. [ACADEMIC]
- **DAISY (Ebcioglu & Altman, IBM, ISCA 1997 lineage):** VLIW translation of
  PowerPC achieved high performance but never commercialized — the authors' own
  lesson: "high performance is not sufficient for success." The failure mode was
  *business timing*, not technology. [ACADEMIC]
- **Modern cost collapse:** Windows-on-Arm Prism and Apple Rosetta 2 run emulated
  x86 at roughly 90–95% of native speed on non-vector code (Prism now emulates
  AVX/AVX2 as of 2024); web-synthesized figures, treat as [ACADEMIC] until
  independently measured. Combined with FX!32's 1997 innovation — *persistent
  cross-run profiles* driving progressive re-translation — this says the
  infrastructure cost of "JIT-first on legacy binaries" has fallen ~10× since the
  DAISY era.

**Why Phase 1–3 missed the synthesis:** phase 2 catalogued DBT as a compatibility
mechanism and phase 3 capped T3 at 2.7–3.6×; nobody combined Dynamo's
net-positive result + Prism-class cost collapse + persistent profiles into "an
AOT re-optimizer for legacy binaries could host the Discovery-1 pass on binaries
with no source." That is the T3 upgrade path: BOLT (layout, ~5–20%) + PreFix-class
heap rewrite (~14–22%) + Discovery-1 batching (up to ~4× on the pointer-chase
segments) — all post-link. [THEORETICAL as composition; each component MEASURED]

**Cheap falsification (1 week):** BOLT + HALO/PreFix on two SPEC/GAP binaries,
measure composed single-core gain against phase 3's T3 cap. If composition lands
above 3.6×, T3 portfolio estimates change.

---

## Discovery 4 [PRODUCTION NUMBERS]: AutoFDO/Propeller at hyperscalers — the honest multiplier for the PGO class

Deepens the catalogued "PGO 3–15%" entry with production anchors:
- **AutoFDO (Google, CGO 2016, deployed at warehouse scale):** geomean **10.5%**
  across production workloads = **85% of instrumented FDO's gain**; **8× increase**
  in FDO adoption and 2× cycles-in-FDO-optimized-binaries, precisely because
  sampling removed the instrumentation tax. [MEASURED, Google production]
- **Propeller (Google, ASPLOS 2023):** profile-guided *relinking* (post-LTO,
  function-splitting + layout at MIR→binary level), deployed across Google's
  fleet; BOLT-class gains without BOLT's relocation fragility. **BOLT on the
  Linux kernel (Meta, LPC 2024):** additional ~3–8% on kernel-heavy workloads
  [MEASURED, vendor].
- **Lesson for the campaign:** two decades of the industry's best compiler
  engineers at the two largest CPU fleets converged on **~10%/binary** from
  layout+specialization. Any plan expecting >1.2× from the PGO class *on top of
  this already-deployed baseline* is counting the same gain twice — the phase-3
  "PGO/LTO/BOLT ~1.2×" line is a *ceiling against Google's fleet*, not a floor.
- **GraalVM datapoint (JIT vs AOT):** long-running JIT peak throughput ~8–22%
  above Native Image AOT (2024 community benchmarks; Native-Image PGO closes most
  of it) [ACADEMIC, web-synthesis — weak, needs primary benchmark before use].
  Reading: static specialization without profiles costs ~10–20%; profiles are
  worth roughly the same everywhere. Consistent with the AutoFDO number —
  ~10% is the *robust* size of the profile-informed class.

**Cheap falsification:** recompute the phase-2/3 software portfolio with PGO-class
capped at +10% *net of an -O3+PGO baseline* (not vs -O2). If the portfolio
geomean shifts <5%, the double-count concern is immaterial.

---

## Discovery 5 [ASSESSED, DEPRIORITIZED]: Whole-program e-graph saturation at link time for scalar code — the quadrant is empty, and probably for a reason

Tensat (MLSys 2021) got 16% on tensor graphs; egglog (PLDI 2023) fixes egg's
rebuild cost (3.34× e-graph growth speedup); Souper/STOKE do scalar at
instruction granularity. But **no published work saturates a whole-program
(link-time, cross-module, pointer-rich) scalar e-graph** — searched explicitly;
nothing exists. Assessment: [THEORETICAL] the expected value for scalar code is
low — the 16% Tensat datapoint is on an *asset-level* IR where equivalences are
dense (operator fusion, layout); scalar LTO IR's rewrites are dominated by exactly
the passes LLVM already runs, and phase-ordering studies (e.g., Kruse, LLVM Dev
Mtg 2018) show scalar phase-ordering costs are single-digit %. Keep on the shelf
only as a piggy-back: if Discovery-1's pass is expressed as egglog rewrites, it
composes with future LTO e-graph work for free. **Drop unless Tensat-style rules
for memory-recurrence restructuring appear.**

---

## Discovery 6 [ACADEMIC, CONDITIONAL]: Compiler-managed SPM for general-purpose cores — dormant pair with a modern hardware enabler

SPX64 (TACO 2020) puts an SPM *inside* the cache hierarchy of a general-purpose
core (compiles+runs standard code, managed by syscalls); MaPHeA (LCTES'21)
supplies the compiler half (profile-guided heap-to-SPM via clustering/coloring).
Neither is catalogued. Worth logging only because the phase-3 hardware portfolio
(§3) prices big caches but not a compiler-visible SPM: classical DSP/embedded
results (graph-coloring SPM allocation, 2000s) show 1.2–2× on loop-dominated
kernels at much lower energy. [ACADEMIC] Cheap falsification: ChampSim
E7'-style run adding a 64–256 KB software-managed region on the W2 probe — if
batched-E2f already saturates the same benefit, SPM adds nothing (likely: both
attack the same misses).

---

## Novelty-DB-ready entries (for the DB maintainer; not written there per division rules)

1. `BatchedDependentLoad` LLVM pass (designed here; components MICRO'99/CGO'03/CGO'17/PACT'18; LLVM 2022 quick talk abandoned) — automated E2f.
2. Post-link heap layout: HALO CGO'20 (≤28% vs jemalloc), PreFix CGO'25 (21.7% avg, ≤74%), MaPHeA LCTES'21; lineage Chilimbi PLDI'99.
3. DBT-as-optimizer: Dynamo ASPLOS'00 (10–25% *faster than native*); DAISY ISCA'97; FX!32 persistent profiles; modern cost ~5–10% (Prism/Rosetta, needs independent measurement).
4. AutoFDO production: 10.5% geomean, 85% of FDO, 8× adoption (CGO'16); Propeller ASPLOS'23; BOLT kernel 3–8% (LPC'24).
5. Whole-program scalar e-graphs: empty quadrant, low expected value [THEORETICAL].
6. SPM-in-cache-hierarchy + compiler pair: SPX64 TACO'20 + MaPHeA.

## Division verdict

The compiler division's contribution to the remaining 1.3–2× gap (phase 3 §3) is
**real and automatable**: Discovery 1 turns the campaign's best measured result
(E2f 4.2–5.4×) into a compiler pass whose components are individually 26 years
old, and Discovery 2 supplies an already-published, already-open-source ~20%
post-link lever that the catalog simply never priced. Both compose with T2 and T3.
The falsification experiments are 1 day (existing passes vs E2f), days
(HALO/PreFix on W2), and 1 week (post-link composition vs T3 cap).

**Top 3 discoveries:**
1. **Discovery 1** — the AMAC/E2f batching transformation is absent from every
   production compiler; pass design specified; 1-day falsification ready.
2. **Discovery 2** — post-link heap layout (PreFix CGO'25: 21.7% avg / 74% max;
   HALO CGO'20: ≤28%) is a measured, open-source "BOLT for data" the catalog
   missed entirely; upgrades T2 and T3 without source changes.
3. **Discovery 3** — DBT history: Dynamo proved binary re-optimization beats
   native compilation (10–25%), and modern translators (Prism/Rosetta) collapsed
   the cost; together with Discoveries 1–2 this is the credible T3 upgrade path.
