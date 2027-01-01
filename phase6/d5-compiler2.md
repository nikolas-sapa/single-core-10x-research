# Phase 6 — Division d5, Worker 2: Compiler automation gaps (superoptimization, polyhedral, PGO+LTO, devirtualization, layout automation)

**Division:** Compilers · **Worker:** d5-compiler2 · **Date:** 2027-01-01

**What I read before searching (deconfliction inputs):**
`AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md` (all 87 lines),
`phase5/NOVELTY_DB.md` (2422 lines; keyword-swept for souper/e-graph/superopt/PGO/
LTO/devirt/polyhedral/layout/PreFix/HALO/BOLT + read the compiler sections at
lines ~1380–1950 and the allocator section ~30–120), `phase4/d4_compiler_frontier.md`
(full), `phase5/f8a_compilers.md` (full), `phase6/d5-compiler1.md` (full — owns
HeapSiteSplit design), `phase5/EXPERIMENTS.md` (X1/X2 results), and grepped
`optimization_techniques/` catalogs via the DB cross-references.

**Method:** 7 web searches (1 rate-limited, retried after a pause; no hammering) +
~12 primary-source fetches (Chromium blog, Go docs, GCC release notes, Hubička's
FDO-devirt blog with raw instrumentation dumps, HAL metadata API, HP PLDI'06 PDF
via mirror, awesome-pgo corpus). Plus ONE measured experiment on this machine:
Phase 4 Discovery-1's designed 1-day falsifier, executed in ~15 minutes using the
existing `e2f_layout.c` harness (details in §1). That is a [MEASURED] result
produced by this session, Apple clang 21.0.0 (clang-2100.3.34.2), arm64, single
thread, sink-verified.

---

## 0. Deconfliction — what is already catalogued and therefore NOT re-logged

Verified present in phase4/phase5 DBs or the compendium (I did not re-log these):
- Superoptimization frame SW9 "Souper/STOKE, 5–30% fragments, ACADEMIC".
- Souper lineage 2024–26: **Hydra, Minotaur, Iago, SuperCoder** (f8a §5).
- **ODeSSy** super-analysis (f8a §1), **UJOpt** (f8a §2), **verified-opt/proof-guided
  optimization** (f8a §3), **SCRIBE** binary recompilation (f8a §4).
- eqsat 2023–26: eqsat MLIR dialect, DialEgg, SEER, Mind-the-Abstraction-Gap,
  Tensat 16% datapoint, whole-program scalar e-graph quadrant assessed empty
  (phase4 D4 Discovery 5 + f8a §6).
- ML-for-compilers production: **MLGO** (~1.5% ceiling), RL pass ordering
  (AutoPhase/MA-HRL/IRCompass ~9%), ComPilot/Compiler-R1/WarmTuner autotuning.
- PGO/LTO/BOLT/Propeller class + **AutoFDO 10.5% production geomean** (phase4
  Discovery 4 — treated as the ceiling of that class).
- Heap-layout line: **PreFix 21.7%, HALO ≤28%, HDS 7.3%, MaPHeA, Chilimbi PLDI'99
  lineage**, poolalloc (Lattner thesis lineage), F2-05.x Exgen/NextGen-Malloc
  allocators.
- BatchedDependentLoad pass design + its component literature (Pai MICRO'99,
  CASH CGO'03, Clairvoyance CGO'17, Cimple PACT'18, 2022 LLVM Dev Meeting
  indirect-indexing talk), llvm-indirect-prefetch tool.
- DBT-as-optimizer line (Dynamo/DAISY/FX!32/Prism/Rosetta).

**Genuinely new in this report (checked against all of the above):** the executed
falsifier of Phase 4 Discovery 1 (§1, measured), ROVER + sketch-guided eqsat (§2),
eggcc/effectful e-graphs (§3), a realistic-gains audit of polyhedral-on-irregular
with the Zhao/Kruse/Cohen CC'18 line (§4), measured PGO+LTO gaps on real apps
beyond AutoFDO (§5), whole-program devirtualization *rates* from GCC's own
instrumentation dumps (§6), and the Hundt/HP PLDI'06 structure-layout automation
abandoned line (§7).

---

## 1. [MEASURED — NEW] F-D5-1 pre-falsifier EXECUTED: no shipped compiler pass performs the batched-dependent-load transform

Phase 4 Discovery 1 ("BatchedDependentLoad") specified a 1-day falsifier: compile
the *naive* E2f chained probe with every existing batching-adjacent pass and
measure whether any recovers ≥50% of the manual 1.70× batch gain (→ novelty dead)
vs <10% (→ gap confirmed). **I executed it.** Same harness the campaign already
replicated (`experiments/benchmarks/e2f_layout.c`, 2^18 buckets, 2^21 entries,
2^20 probes, sink check `262628` identical in every run — correctness confirmed).
Interleaved runs, medians of 3–5, same machine, same session:

| Config | naive chain (ms) | manual batch16 (ms) | csr_batch16 (ms) |
|---|---|---|---|
| `-O2` (campaign baseline) | 75.9 | 41.4 | 16.5 |
| `-O3` | 69.2 | 40.8 | 16.6 |
| `-O3 -mllvm -enable-unroll-and-jam` | 73.2 | 41.2 | 17.4 |
| `-O3 -mllvm -enable-pipeliner` | 71.1 | 39.6 | 17.6 |
| `-O3` + both `-mllvm` flags | 67.2 | 39.4 | 16.7 |

- Manual batch transform: 75.9 → 41.4 ms = **1.70×** on the chained layout;
  engineered total (CSR + batch) 75.9 → 16.5 = **4.6×** this session (campaign
  replicated band 4.11–4.2× on calmer runs — consistent, machine was noisy).
- Best existing-pass config on the *naive* loop: 67.2 vs -O3's 69.2 → flag-specific
  effect ≈ **6% of the manual gap** (the ~8% absolute improvement is plain -O3).
  Unroll-and-jam and the MachinePipeliner fire on *nothing* here: the loop's
  carried dependence is a **load→address recurrence** (`e = nxt[e]`), which no
  shipped pass restructures into stage loops.
- Verdict: the Phase 4 "gap is real" hypothesis **survives its falsifier**
  [MEASURED]. Recovery ≈ 6% « 50% kill threshold; also « the <10% prediction.

Honest caveats: (a) Apple clang's `-mllvm` flags are honored but the exact pass
pipeline is not upstream LLVM 23's — upstream may differ marginally; (b) run
variance was high this session (IQR ~8–15%, the D8 E/P-core confound), but the
naive-vs-manual separation (69 vs 41 ms) is far outside it; (c) this does NOT
falsify *HeapSiteSplit* (F-D5-1 proper, d5-compiler1's §7) — that needs the pass
built; my runs bound the *compiler-side* claim only. HeapSiteSplit's falsifier
remains staged exactly as d5-compiler1 specified (P1 ModulePass, 3 allocation-heavy
kernels, paired-Welch vs mimalloc, kill <2% median on all three); the mimalloc-
residual caveat there is the honest number to report.

**Single-core purity:** pure ILP/MLP on one core.

**Novelty:** converts Phase 4's *designed* falsifier into a *executed* result;
no DB entry covers the measured outcome.

**Potential gain if the gap is closed (automation of E2f):** on pointer-chase-
dominated apps 1.2–1.7× end-to-end [MODEL, anchored by the measured 1.70×
in-harness]; on representative mixed suites ~1.1–1.25× [MODEL] — the ONLY
single-pass candidate in this report that plausibly clears 1.2×.

---

## 2. [ACADEMIC] ROVER + Sketch-Guided Equality Saturation — the verified-synthesis line and what it transfers to hot CPU loops

- **ROVER** (Coward, Constantinides, Drane — Imperial/Intel; arXiv:2406.12421,
  IEEE TCAD 2024): e-graph rewriting over RTL datapaths with an ILP extraction and
  a **back-end verification certificate**; up to 63% circuit-area reduction on
  industrial benchmarks. The mission's "Souper/ROVER line" — confirmed as RTL,
  not a CPU-loop superoptimizer (I also searched for a PLDI'23 ROVER on DNN/
  TensorIR; **no such paper exists** — the mission's pointer was this line).
- **Sketch-Guided Equality Saturation** (same authors; arXiv:2111.13040, PLDI
  2023 lineage): sketches (program patterns) filter the e-graph so eqsat scales
  to *long rewrite sequences* (loop blocking-class transformations) in an
  industrial optimizer. This is the scaling trick the campaign's batching search
  space needs: enumerate batched/unrolled/pipelined variants as rewrites, use the
  manual E2f transform as the sketch.

**Mechanism for the campaign:** ROVER's real contribution is not the rewrites —
it is the **verification certificate discipline**: every extraction is emitted with
a machine-checkable proof obligation. Phase 5's f8a §3 (proof-guided optimization)
logged Lean-verified rewrites as the correctness oracle enabling aggressive load
reordering; ROVER shows the same pattern industrialized for the *hardest*
transform class (datapath restructuring). Transfer to CPU hot loops: [SPECULATIVE]
directly, [ACADEMIC] as the pattern — the pairing "eqsat search + proof
certificate + sketch = the BatchedDependentLoad search space, correctness-proven"
is now fully precedented component-wise but unbuilt for CPU memory recurrences.

**Novelty vs DBs:** neither ROVER nor sketch-guided eqsat appears in phase4/phase5
DBs (f8a has Hydra/Minotaur/Iago/SuperCoder and the MLIR eqsat dialects, not this
line). **Single-core:** yes (RTL area ≠ CPU perf; on CPU it is compile-time
machinery only). **Honest gain band:** 0× direct — an enabler; its value is
de-risking §1's pass. **Implementation cost:** high as a full pipeline; low as a
pattern. **Cheapest falsifier (~1 day):** encode the E2f batch16/stage-loop
variants as sketches in egglog over the probe's IR and check extraction selects
the measured-best variant (the f8a §6 falsifier, now with the sketch mechanism
added).

---

## 3. [ACADEMIC — NEW, changes a prior verdict] eggcc / effectful e-graphs: the "whole-program scalar e-graph quadrant" is no longer empty

Phase 4 Discovery 5 assessed whole-program e-graph saturation for scalar code as
an **empty quadrant, probably for a reason**, because egg-style e-graphs cannot
represent memory effects and loop-carried order. **eggcc / "Efficient Extraction
for Effectful E-graphs"** (PACMPL, OOPSLA 2025; arXiv:2609.31887) closes the
representational half of that objection:
- Programs in a Bril/LLVM-like IR are lifted to **RVSDG** (region/value-state
  dependency graphs), where memory/order are *explicit values*; equality
  saturation runs over effectful code **including loop rules** (kept
  linear-matching for tractability).
- Extraction (the historical bottleneck) is replaced by a "statewalk DP" —
  order-of-magnitude (up to 520×) faster than ILP extraction; produces code
  comparable to LLVM on benchmarks.

**Why this matters here:** the campaign's single highest-leverage compiler
mechanism (§1's batched-dependent-load staging) is precisely an
*effectful-rewrite* problem — reordering dependent loads across iterations while
preserving each element's own chain order. Effectful e-graphs are the first
published substrate where that rewrite is even *expressible* as an e-graph rule.
The phase-4 "empty quadrant" verdict must be amended: the quadrant was empty
because the representational substrate did not exist until 2025 — now it does;
what remains empty is *nobody has encoded memory-recurrence restructuring rules*.

**Novelty vs DBs:** f8a §6 has eqsat-MLIR-dialect/DialEgg/SEER (tensor/HLS-scoped)
and reclassified "e-graphs (compile-time)"; eggcc's effectful RVSDG line is new
here. **Single-core:** yes (compile-time machinery; wins are per-core codegen).
**Honest gain band:** 0× direct; enabler for §1's pass (which is 1.2–1.7× on
pointer-chase apps). **Implementation cost:** medium — egglog + an RVSDG lift of
one loop shape, not a whole-program system. **Cheapest falsifier (1–2 days):**
lift `probe_chain`'s inner loop to RVSDG in eggcc's framework, write the
stage-loop rewrite, check the extractor finds the batch16 form. If the rewrite
cannot be stated, the enabler claim dies and the pass must stay hand-written.

---

## 4. [ACADEMIC — negative-leaning] Polyhedral compilation on irregular code: realistic gains audit — the domain wall is real and measured

The mission asked for realistic gains on irregular code. Synthesis of primary
sources:
- **The wall:** Polly/LooPo/Pluto/CHiLL require SCoPs (affine bounds + affine
  accesses). Pointer chasing and dependent-load recurrences are non-affine by
  construction — no affine schedule can express "next = *next". [ACADEMIC,
  standard; Polly docs + Grosser thesis]
- **The best extension line:** Zhao, Kruse & Cohen, "A polyhedral compilation
  framework for loops with dynamic data-dependent bounds" (CC 2018, hal-01720368)
  + Zhao's thesis "A combined language and polyhedral approach to heterogeneous
  parallelism" (Paris-Saclay, tel-02492209) — extends the model to *dynamic
  counted loops* (data-dependent trip counts) for DP/vision/FEM/sparse-LA,
  enabling locality/vectorization/parallelization transformations. Crucially,
  even this line addresses **data-dependent trip counts**, NOT **data-dependent
  addresses** — the campaign's frontier (AMAC-style recurrences) stays outside
  the model. [ACADEMIC, verified abstract]
- **PolyJIT** (IJPP 2018): JIT polyhedral multi-versioning over dynamic-bound
  functions, reported **2.07× average over baseline configurations** on 53
  programs, up to 13× [ACADEMIC, author-reported; primary PDF unreachable this
  session — Passau server down, Wayback snapshot truncated; baseline composition
  unverified, so treat the 2.07× as upper-bound-flavored].
- **Campaign-internal anchor [MEASURED]:** phase5 X1 already showed `-O3` gives
  nothing on the CSR scan; polyhedral's vectorization/locality output overlaps
  exactly that dead zone. The sparse-polyhedral lineage (Pouchet et al., "The
  polyhedral model is more widely applicable than you think") widens *detection*,
  not the address-recurrence class.

**Verdict:** polyhedral on irregular code is a **negative entry for this
campaign** — not because it fails, but because its measured successes live in
regular loop nests the campaign already covers, and its model *cannot* express
the dependent-load recurrences that hold the 1.7–4.6× gains. Realistic honest
band on representative mixed code: **1.0–1.1× end-to-end** [MODEL, anchored by
X1 + the SCoP-coverage literature]. Do not spend campaign budget. Flagged: its
*parallelization* successes are out of single-core scope entirely.

**Cheapest falsifier (½ day, already half-done):** run Polygeist→Polly on the
campaign's W2 kernels; prediction (this report's): zero SCoPs detected in
`probe_chain`-class loops, <5% on the suite. A nonzero SCoP detection on
`probe_chain` would falsify this entry.

---

## 5. [MEASURED, production] PGO+LTO measured gaps on real apps — the class ceiling confirmed from six independent fleets

Phase 4 priced the PGO class at AutoFDO's 10.5% geomean and called it a ceiling.
Five more independent production anchors agree (all [MEASURED, vendor/community,
single-thread-relevant components]):
- **Chromium M85 (2020):** PGO → up to 10% faster page loads (median);
  Speedometer 2.0 +11.4% (Windows) / +7.7% (Mac); browser responsiveness +3.9–7.3%.
- **PostgreSQL + ClickBench (community, Ryzen 9 5900X, clang 16):** `-O3 -flto
  -fprofile-instr-use` vs `-O3 -flto`: scan-heavy queries improve ~10–17%
  (e.g. `COUNT(DISTINCT SearchPhrase)` 76.0 s → 63.8 s ≈ 1.19×); **AutoFDO on the
  same rig gave ~nothing without LBR/BRS** — a counter-datapoint on sampling-PGO
  hardware dependence.
- **Go 1.21+ (2023):** PGO default-on; vendor band **2–14% CPU**.
- **Linux kernel (Google, LKML 2024 sampling-PGO):** same ~5–10% class.
- **LLVM WPD in ThinLTO (production commit data):** +0.4–0.6% on large-scale
  services (see §6).

**Reading for the campaign:** the PGO+LTO class on real apps is
**1.05–1.15× end-to-end**, with tail cases (database scans) to ~1.2× — consistent
with AutoFDO's 10.5% = 85%-of-instrumented. No new headroom here; the >1.2× hope
must come from passes *consuming* the profile differently (§1, §7), not from the
layout/inlining class itself. Do not double-count against the AutoFDO entry —
log this as corroboration.

**Cheapest falsifier:** none needed — already the campaign's own standard (cap
PGO-class at +10% net of -O3+PGO baseline, recompute portfolio; phase4 Discovery 4).

---

## 6. [MEASURED — NEW] Whole-program devirtualization rates are HIGH but the end-to-end gain is ≈1% — killed as a lever, kept as an enabler

The mission asked for whole-program devirtualization *rates*. The best primary
measurement I found is Honza Hubička's GCC FDO-devirtualization writeup (2014,
with raw `-fdump-ipa-profile` instrumentation output from a Firefox/libxul
training run) [MEASURED, primary dumps]:
- **29,162 indirect calls trained: 59.07% have a single common target; 53.48%
  produced speculations** (after dropping 5.6% useless ones).
- Statically (IPA-devirt, same binary): **109,280 polymorphic calls, 0 fully
  devirtualized, 3,184 speculatively devirtualized, 85,942 cold** — i.e. the
  *static* whole-program pass devirtualizes essentially nothing; profile-driven
  speculation is where the 53% comes from.
- Same series: speculation + subsequent inlining/unswitching gave ~30% on the
  microexample, but on real apps the class nets ≤1%: **LLVM WPD + ThinLTO
  measured +0.4–0.6% on large-scale services** (production commit/author data)
  [MEASURED, commit-msg grade].

**Why the gap between rate (53–59%) and gain (≤1.5%):** on modern OoO cores an
indirect call costs ~1–2 cycles over a direct call (BTB/indirect predictors) and
the real win would need the *inlining + unswitching cascade* that follows — which
the profile enables but which is capped by the same inlining-cost machinery PGO
already uses. Speculative-devirtualization rates are an **oracle for how much
monomorphic structure hides in "polymorphic" code** (useful input to
BatchedDependentLoad's guard-synthesis step, and to ODeSSy's guard cloning) —
but devirtualization itself is **not a >1.2× lever on representative code**.

**Novelty vs DBs:** DBs have "devirt/inlining" catalogued generically and
ODeSSy's guard synthesis; the *measured rates* (59%/53% Firefox; 0% static/3k
speculative of 109k) and the rate-vs-gain dissociation are new.
**Single-core:** yes. **Honest gain band:** 0.5–1.5% end-to-end [MEASURED+ACADEMIC].
**Cheapest falsifier (1 day):** build a virtual-heavy kernel (interpreter-style
dispatch loop) with `-fprofile-instr-use` devirt + `-fstrict-vtable-pointers`;
if the composed gain stays <2%, the kill is final. Prediction: <2%.

---

## 7. [ACADEMIC — NEW, abandoned line] Profile-guided STRUCTURE-layout automation: Hundt et al. PLDI 2006 is the missing ancestor of the layout-law tooling

The DB's layout entries cover *heap-object placement* (PreFix/HALO/HDS — where
objects live) and *manual SoA/hot-cold* source work. The **field-level
automation** layer — struct splitting, peeling, field reordering, dead-field
removal, all profile-driven, inside a production compiler — exists as **one
published generation**: Hundt, Mannarswamy & Chakrabarti (HP Labs), "Practical
Structure Layout Optimization and Advice", PLDI 2006 [ACADEMIC, full text read]:
- Measured per-benchmark gains **−1.5% to +78.2%** (181.mcf +16.7–17.3%, 179.art
  +78.2%, moldyn +21.8–30.9%); legality analysis blocks a large fraction of
  types; the *advisory* tool (compiler analysis correlated with per-field
  D-cache-miss/latency data, reported back to the developer) recovered wins the
  automatic transform could not legally take (their example: +40% from a
  developer-applied split).
- The HP compiler line died; GCC's `-fipa-struct-reorg` was experimental,
  never LTO-compatible, effectively dead (removed from docs; the old
  `-fwhole-program -combine` requirement) [PROVEN from GCC docs]; **no successor
  exists in LLVM** — `clang-reorder-fields` is padding-only, no profile.
- The enabling infrastructure that killed the 2006 objections now exists in LLVM:
  **memprof callstack profiles** (per-context allocation/access behavior) and
  BOLT-style post-link rewriting. Nobody has re-derived Hundt's transforms on
  modern infrastructure — the same "died before profiles were good" pattern as
  poolalloc (noted by d5-compiler1 for pool *allocation*; this is the *field
  layout* twin, unlogged until now).

**Mechanism to automate the campaign layout law:** the campaign's measured law is
"layout-unlocks-SIMD (1.45× interaction) + heap placement 3–21.7%". The Hundt
line is the field-granularity complement: hot-field clustering *within* objects
decides whether the hot working set crosses the L2 boundary that the 1.45×
interaction coefficient is about. A `FieldHotSplit` pass (memprof consumer →
split/peel/reorder → clang-reorder-fields-style emission) is the piece that makes
the layout law *default-on*.

**Novelty vs DBs:** new — phase4 D4's entry 2 explicitly framed the gap as
"tools cluster by allocation site, not by probed key"; field-granularity
automation is one notch finer than anything logged. **Single-core:** yes, pure
cache-line economics. **Honest gain band:** 3–10% suite-average, 20–70% on
hot-struct kernels [MODEL, anchored by Hundt's measured band and the PreFix
class]; composes with HeapSiteSplit (P1/P2) — the object level and field level
are different mechanisms and should compose near-additively until the same
bottleneck saturates. **Implementation cost:** medium-high (legality analysis is
the hard part; the advisory-tool-only variant is LOW and shippable).
**Cheapest falsifier (2 days):** on a fat-node W2-class kernel (interpreter
object graph or trie), hand-apply the Hundt transforms (hot-field split +
reorder) and measure vs the campaign's EV-1 harness; then check whether memprof's
existing per-callstack data + clang-reorder-fields suffice to recover ≥half of it
automatically. Kill threshold: <3% on all three kernels → the field layer is
already harvested by object-level PreFix-class tools; log as redundant.

---

## 8. The mission question, answered: which closed automation gap yields >1.2× end-to-end on representative code?

Each candidate, honestly bounded (evidence classes per §refs):

| Automation gap | End-to-end band (representative code) | Verdict |
|---|---|---|
| PGO+LTO production line | 1.05–1.15× (§5, 6 sources) | already deployed; no headroom |
| Devirtualization (whole-program + speculative) | ≤1.015× (§6) | killed as lever; enabler only |
| Polyhedral (incl. irregular extensions) | 1.0–1.1× (§4) | domain wall; negative |
| Souper-class fragment superoptimization | 1.05–1.3× on fragment-dominated apps; ~1.05× suite (SW9 + Hydra economics) | marginal |
| **BatchedDependentLoad (dependent-load staging)** | **1.2–1.7× on pointer-chase apps; ~1.1–1.25× representative** (§1 measured 1.70× in-harness, zero existing-pass recovery) | **the gap that clears 1.2×** |
| **Layout automation stack (HeapSiteSplit P1/P2 + field-level Hundt-class)** | **1.1–1.35× on heap/struct-intensive apps** (PreFix 21.7% + Hundt 3–10% bands) | second lever; composes |
| ODeSSy-class check elimination (f8a) | 1.1–1.4× branchy segments (author-reported) | pending falsifier, not re-logged |

**Honest answer:** on a *truly representative* mixed suite, **no single compiler
automation gap alone clears 1.2×** — the production lines are harvested (§5, §6),
and the two candidate gaps (batching, layout stack) clear 1.2× only on
pointer-chase/heap-intensive apps. What clears 1.2× on representative code is the
**composition**: profile-consuming passes that the current toolchain structurally
lacks (batched dependent loads + heap/field layout automation + ODeSSy-class
check elimination), each profile-driven, composed under the saturation-cancellation
law (re-measure after each step). Plausible composed band: **1.3–1.8×** [MODEL,
anchored per-component by MEASURED 1.70× / 21.7% / ODeSSy 1.44×] — consistent
with FINDINGS_MAP §4's portfolio framing. The decisive cheap experiment remains
F-D5-1 proper (HeapSiteSplit P1, 1–2 days) plus §1's already-done pre-falsifier.

**Single-core purity check:** every mechanism above is one-thread, no-accelerator
by construction; polyhedral's parallelization output (§4) is flagged out of scope
and does not enter any band; the Exgen/allocator line (F2-05) is d2's, not mine.

---

## 9. Dropped / unverifiable this session

- **"GCC 15 reworked struct-reorg"** — searched, not found in gcc.gnu.org release
  notes or Hubička's current blog; the opposite (dead/removed) is documented.
  Dropped per rules.
- **CompPoly "up to 8.66×"** — surfaced in search synthesis without an
  attributable primary; the CC'18 framework I verified makes no such claim in its
  abstract. Dropped.
- **PolyJIT's 2.07× baseline composition** — primary PDF unreachable (server down;
  Wayback truncated). Kept in §4 with an explicit upper-bound-flavored caveat.
- **A PLDI'23 "ROVER for DNN/TensorIR"** — does not exist; the mission's ROVER
  pointer resolved to the RTL line (§2). Noted to prevent future workers from
  chasing it.

---

## TOP-3

1. **[MEASURED] The Phase 4 Discovery-1 falsifier, executed: no shipped pass
   recovers the batched-dependent-load transform.** On the campaign's own
   replicated harness (sinks verified), `-O3`/unroll-and-jam/pipeliner recover
   ≈6% of the manual 1.70× batch gap on the naive chained probe; the manual
   transform and CSR composition reproduce at 1.70×/4.6×. The automation gap is
   real, and it is the only single-pass candidate here that plausibly yields
   >1.2× end-to-end (1.2–1.7× on pointer-chase apps).
2. **[ACADEMIC] Effectful e-graphs (eggcc, OOPSLA'25) void the phase-4 "empty
   quadrant" verdict on whole-program scalar e-graphs** — RVSDG-lifted, loop-capable,
   with fast extraction; combined with ROVER/sketch-guided eqsat's verification-
   certificate discipline, the search substrate for expressing the batching
   transform as rewrites now exists. Nobody has encoded memory-recurrence
   restructuring rules yet — that is the next staged experiment.
3. **[MEASURED + ACADEMIC] Two negative results that redirect the portfolio:**
   (a) devirtualization rates are high (59% common-target, 53% speculated on
   Firefox from GCC's own dumps) but end-to-end gain is ≤1.5% (LLVM WPD +0.4–0.6%
   in production) — killed as a lever, kept as an oracle for guard synthesis;
   (b) polyhedral compilation cannot express dependent-load recurrences even in
   its 2018/2024 irregular extensions (dynamic *bounds* ≠ dynamic *addresses*) —
   realistic band 1.0–1.1×. Plus one resurrectable ancestor for the layout-law
   tooling: Hundt's PLDI'06 field-level profile-guided structure splitting
   (−1.5% to +78.2% measured), dead with HP's compiler and never re-derived on
   LLVM/memprof infrastructure.
