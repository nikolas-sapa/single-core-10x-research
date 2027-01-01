# Phase 6 — Division d5 (Compilers), Worker 5: Wave 5 — profile-guided FUNCTION layout & I-cache beyond basic, the partial-profile problem, speculative inlining measured, and the devirt-in-LTO-at-scale kill verified

**Division:** Compilers · **Worker:** d5-compiler5 (wave 5) · **Date:** 2027-01-01

## What I read before searching (deconfliction inputs)

- `AGENTS.md` (full) — evidence-label rules, T1/T2/T3 discipline, single-core purity.
- `FINDINGS_MAP.md` (full) — C5/rt-c5 context, the relaunch queue, the "PGO class ceiling" framing.
- `phase4/NOVELTY_DB.md` (full, 87 lines).
- `phase5/NOVELTY_DB.md` (2,422 lines; keyword-swept for hfsort/Propeller/BOLT/layout/icache/
  inlin/devirt/PGO/AutoFDO/LBR/partial/staleness/hot-cold/split-machine/ICP/indirect-call/
  hugepage/iTLB + read the compiler sections ~1379–1950 and the allocator section ~20–140).
- `phase6/NOVELTY_DB.md` (3,046 lines, waves 1–4 merged; same keyword sweep + read the
  Division-1 I-cache/fetch block ~lines 400–560 and 2042–2180, and the Division-5 blocks
  ~649–800 and ~2230–2290).
- Sibling reports, full: `phase6/d5-compiler1.md`, `d5-compiler2.md`, `d5-compiler3.md`,
  `d5-compiler4.md`. Cross-checked `phase6/d1-front1.md` line 16 (it already name-checks
  Codestitcher-class and hfsort as "baseline context only" — see deconfliction).
- Repo greps for codestitcher/ext-tsp/newell/pupyrev/pettis/machine-function-splitter/
  profile-inference/partial-train/partial-prep across phase4/, phase5/, phase6/,
  optimization_techniques/ — exactly one hit (d1-front1's context line). Verified below.

## Method

14 web searches (3 HTTP-429 rate-limit hits, each followed by a 45–60 s backoff and a
successful retry — no hammering) + 2 primary-source probes against the live LLVM tree
(direct network fetch is blocked from this sandbox — `curl` returned 0 bytes — so
flag-semantic claims rest on search-verified documentation pages, each named). No git
commands; no repo file touched except this one. No code executed this session (the
mission for this wave is literature verification + lane adjudication, not measurement).

## Deconfliction — checked and NOT re-logged

Verified present in the DBs / sibling reports; I do not re-log any of these:

- **PGO/LTO/BOLT/Propeller-class as a mechanism family**, AutoFDO 10.5% production
  geomean (phase4 Discovery 4; re-corroborated by d5-compiler2 §5 across six fleets).
- **d5-compiler2 §6 + d5-compiler4 D5W4-8 own the devirt/inlining kill**: Hubička's GCC
  FDO-devirt dumps (59.07% single-common-target, 53.48% speculated, 0/109,280 fully
  devirtualized statically), LLVM WPD+ThinLTO +0.4–0.6% production, inlining-cascade
  ceiling ≤1.05×. My devirt work below is verification against ADDITIONAL datasets and
  the closure ruling — not a new mechanism.
- **d1-front1 already name-checks** "hfsort, hot/cold splitting, Codestitcher-class
  inter-procedural layout" and even "BOLT 3–25% on large apps, hfsort ~2% + large-page
  interaction" — as *baseline context* for its fetch-front-end entries. What nobody
  logged anywhere is (a) the per-tool measured end-to-end numbers with their baselines
  disentangled, (b) the ablation structure (which sub-transform carries the gain), and
  (c) the amendment this forces on d5-compiler2's "PGO+LTO class = 1.05–1.15×, no
  headroom" conclusion for LARGE binaries. That is D5W5-1 below.
- **d1-front3 D1F3-5** owns JIT-time code re-layout (DCR, Jikes); **d1 D1F-4** owns
  TRRIP i-cache replacement (hardware); **d1's µop-cache block** (UC-Check/FURBYS/
  Alternate-Path, DB line ~1277) owns the hardware µop-cache side. My D5W5-5 is the
  *software layout* half of the µop-cache story, which none of those cover.
- **Heap/field layout** (PreFix/HALO/HDS/Hundt/poolalloc/MemProf/MTC/OOR/DynaSOAr/
  data-views/GreenThumb/TALC/DTU) — d5-compiler1–4; out of my lane this wave.
- **BatchedDependentLoad + executed falsifier, eggcc, ROVER, polyhedral negative,
  MLGO, RL pass-ordering** — d5-compiler2/3; not touched.
- Composition laws (saturation-cancellation, max()-not-product, C1-1/C3/rt-c5
  amendments) — used as constraints only.

**Genuinely unclaimed ground found this session:** the partial-profile failure mode and
its mitigation flags (D5W5-2), the profile-inference mechanism class (D5W5-3), the
consolidated large-binary function-layout evidence base with ablations and the ceiling
amendment it forces (D5W5-1), software uop-cache-aware layout (D5W5-5), the iTLB/large-
code-page channel of function layout as a *separable* mechanism (D5W5-6), and the
third independent production dataset that closes the devirt lane (D5W5-4).

---

## Entries (STAGED for the phase-6 DB editor — not merged from here)

### D5W5-1 — Function-layout/I-cache class, measured end-to-end on LARGE binaries: the numbers, the ablations, and the ceiling amendment

**Staged by:** d5-compiler5. **Label:** [ACADEMIC, author-reported, multi-source-consistent].
**Tier:** T3 (large legacy binaries) primarily; T2 secondary.

**The consolidated evidence base** (every number below is the paper's own, with its
baseline named; none previously recorded with this precision in any DB):

| Tool (venue) | Measured end-to-end | Baseline it is measured ON | Source |
|---|---|---|---|
| Pettis–Hansen positioning (PLDI 1990) | BB reordering alone +0.6–16.2%; + procedure reordering → +2.1–20.3% | VAX 8600, SPEC89, pre-PGO compilers | Debray's course notes citing the original |
| hfsort / C3 (CGO 2017, Meta) | C3 **+2.9% avg over Pettis–Hansen**; **+2.0% avg** from huge-page-aware placement on top | Facebook production services incl. HHVM, already PGO'd | Ottoni & Maher, CGO'17 |
| BOLT (CGO 2019, Meta) | **+7.45%** on clang built with GCC+PGO; BB reordering alone **+2–4%** on clang; up to **+20.4%** on FDO+LTO builds (and larger, to a search-reported **52.1%**, without FDO/LTO — see caveat); on Facebook data-center workloads **+5.4% avg / +8.0% max on top of hfsort** | post-PGO+LTO binaries | Panchenko et al., arXiv:1807.06735 |
| Propeller (ASPLOS 2023, Google) | **+1.1% to +8%** over PGO+ThinLTO (clang **+7%**, MySQL **~+1%**); memory overhead **−30–70%** vs BOLT-class rewriters | warehouse-scale apps, post-PGO+LTO | ASPLOS'23 paper + google/llvm-propeller docs |
| Codestitcher (CGO 2019) | **+3% to +25%** (half the tests >10%), range 5.1% (Apache+opcache) to 26.9% (MySQL), avg ≈10% | five large apps (MySQL, Clang, Firefox, Apache, Python) | arXiv:1810.00905 |
| Machine Function Splitter (LLVM, in-tree) | clang bootstrap **>2%**; Google workloads **~1%**; SPECint 2017 **+2.33%** mean | post-PGO | llvm-dev RFC + Phoronix follow-up |

**The ablation structure (the new content):** across BOLT's Figure-9-style breakdowns,
the gain decomposes as **function reordering (hfsort-class) > basic-block reordering
(2–4%) > splitting/ICP/other** — i.e., the *function-placement* layer the DB files
under a generic "BOLT/Propeller-class" label is itself the majority carrier, and it
keeps paying **on top of** PGO+LTO because PGO's own layout pass (LLVM's
`-mllvm -enable-machine-outliner`-era pipeline; GCC's) optimizes *within* functions
and template layout, while the inter-function/I-cache/iTLB packing problem is only
solved post-link with precise (LBR/PT-grade) profiles.

**The ceiling amendment this forces:** d5-compiler2 §5 concluded "the PGO+LTO class on
real apps is 1.05–1.15×, no new headroom" from six fleets whose workloads are
app-server-shaped. On **large binaries** (text ≫ L1I/L2I — clang, MySQL, browsers,
interpreters: exactly the T3 class), the post-link layout layer is a *second,
stackable* measured layer: **+3–8% typical, ~+10% average claimed by Codestitcher,
+20% tail on FDO+LTO builds** [ACADEMIC, author-reported]. Mechanistically consistent
with our own findings: this is the code-side instance of the residency law — when the
hot text working set crosses an i-cache/iTLB boundary, layout buys real latency, and
the C3+hugepage result (+2.0%) shows the iTLB sub-channel is separable and additive
at this scale. **Amend, do not overwrite:** on representative small-footprint code the
1.05–1.15× band stands (layout ≈ free when text fits L1I); the correction is scoped to
T3/large-binary workloads, where the honest stacked band becomes
**PGO+LTO (1.05–1.15×) × post-link layout (1.03–1.10×, sub-additive — same
I-cache/iTLB bottleneck, apply max()-with-overlap accounting)**.

- **Novelty vs DBs:** the class is catalogued; the per-tool numbers, the ablation
  ordering, and the large-binary ceiling amendment are new.
- **Single-core purity:** fully — I-cache/iTLB/BTB effects on one core; all cited
  measurements single-thread or single-thread-relevant.
- **Honest gain band:** 1.03–1.10× additional on large binaries already built with
  PGO+LTO; ~1.0× when hot text fits the i-cache; up to ~1.2× for the no-PGO legacy
  case (52.1%-class claims live there — see caveat).
- **Cheapest falsification experiment (1–2 days):** on this machine's toolchain there
  is no BOLT/Propeller port, so the honest falsifier is literary-first: pull BOLT's
  Table/Fig-9 and Propeller's Table 4 from the PDFs and confirm the ablation split and
  baselines quoted above (they came through search synthesis; two numbers carry that
  caveat inline). Empirical fallback: build one large T3-class binary (clang LTO+PGO)
  on a Linux box with `-fbasic-block-sections=list` from a perf/LBR profile vs without,
  and measure; kill threshold <2% median.

**Caveats carried inline:** (a) the BOLT "52.1% without FDO/LTO" figure appears in
search syntheses of the paper text but I could not independently verify it against the
PDF this session — treat as [ACADEMIC, unverified-exact] and check Table 2 before
citing; the 20.4%-with-FDO+LTO figure is the paper's abstract-level claim and is
consistent across sources. (b) Codestitcher's baseline composition (with/without PGO
per experiment) must be read off its tables before any portfolio multiplication — its
10% average is the highest claim in the class and the most baseline-sensitive.
(c) The 2024 "Chrome Speedometer +72% since 2022" press numbers conflate compiler,
V8, and rendering changes — not usable as layout evidence; excluded.

### D5W5-2 — The partial-profile problem: PGO's silent failure mode, with a measured real-world regression — NEW failure-mode entry

**Staged by:** d5-compiler5. **Label:** [MEASURED (regression case), PROVEN-in-tools].
**Tier:** T2/T3 methodology; risk register for every PGO-class entry in the DB.

**Mechanism:** PGO compilers treat basic blocks/functions absent from the training
profile as *precisely zero*, not *unobserved*. Consequences: (a) hot-but-untrained
code is scheduled for size, stripped of inlining, and physically split into
`.text.cold`/`.cold` sections — an I-cache *de*-optimization if that code is hot in
production; (b) layout/inlining decisions downstream inherit the wrong zero. GCC
exposes the knob as `-fprofile-partial-training` (uncovered code stays "guessed zero,"
not split/de-optimized); LLVM long lacked an equivalent — tracked as LLVM issue
#63024 ("Partial training option for PGO"), with related shipped mitigations:
`-fno-profile-sample-accurate` (callsites without samples not marked cold), and the
SampleFDO option (Phabricator D62540) to place functions *without profiles* in a
special text section treated as warm rather than cold.

**The measured regression case (this is why it earns a slot):** CPython had to apply
partial-training handling specifically to `Python/ceval.c` (issue #163369) because
standard PGO training **split the interpreter eval loop into `.cold`** — the single
hottest loop in the binary was physically segregated by a profile that under-covered
it. That is a production-verified instance of a layout *regression* caused by the
profile layer, in exactly the interpreter-shaped workload this campaign cares about
(T1 dispatch loops).

**Connection to the mission's `-fprofile-partial-preparation`:** the Clang flag of
that name exists in recent Clang option tables (per the ClangCommandLineReference
listing surfaced in search); its precise semantics (which side of the
"uncovered = cold vs warm" divide it takes, and since which release) could not be
pinned from primary sources this session because direct fetches are blocked —
**[UNVERIFIED-DETAIL: read `clang --help` / UsersManual on a live toolchain before
citing the flag's exact behavior]**. The *problem class*, its GCC/LLVM mitigations,
and the CPython regression are verified and stand regardless of that flag's semantics.

- **Novelty vs DBs:** no DB entry covers profile-coverage failure modes, partial
  training, or the cold-splitting regression class. Every PGO-class entry in the DB
  (AutoFDO 10.5%, the six-fleet corroboration, BOLT/Propeller numbers) silently
  assumes adequate training coverage; this entry is the caveat those entries need.
- **Single-core purity:** fully (it is a correctness-of-optimization issue, not a
  parallelism issue).
- **Honest gain band:** 0× as a mechanism; it *removes* a regression class. On
  partially-covered workloads the band is "avoid −X%": the CPython case shows the
  downside is real on interpreter loops; magnitude on our kernels unmeasured.
- **Cheapest falsification experiment (½ day):** build one campaign kernel with IR-PGO
  from a deliberately partial training run (profile captured on 10% of inputs), with
  and without the partial-training mitigation, and measure the hot-loop penalty.
  If the penalty is <1%, demote the entry to a footnote; if ≥5% on an
  interpreter/dispatch-shaped kernel, it is a first-class risk term for the T3
  portfolio (SCRIBE + PGO plans must carry it).

### D5W5-3 — Profile inference as a mechanism class: improve the PROFILE, not the consumer — 1.16×→1.3× measured at Meta scale

**Staged by:** d5-compiler5. **Label:** [ACADEMIC, in-paper MEASURED, in-tree].
**Tier:** T2/T3 enabler with a measured yield of its own.

**Mechanism:** sampled profiles (AutoFDO-style) are sparse and noisy: sample
attribution leaves "dangling" basic blocks (up to **50% of blocks** in real cases,
per the paper), and uncovered functions/blocks get the D5W5-2 zero-treatment.
*Profile inference* reconstructs a globally consistent block/edge count assignment
from the observed samples — a constrained optimization over the CFG (minimizing
deviation from observed counts while satisfying flow conservation), run per function
at profile-read time. This is a **new mechanism class for this campaign**: waves 1–4
catalogued every consumer of profiles (inlining, layout, splitting, devirt) and the
profile *formats* (AutoFDO, LBR, memprof), but never the layer that *repairs the
profile itself* before any consumer runs.

**Evidence:** He, Mestre, Panchenko(?), "Profile Inference Revisited" (Meta, POPL
2022, DOI 10.1145/3498714): on Facebook production workloads + SPEC CPU, improved
inference raises sampling-based FDO from **1.16× to 1.3× average speedup** — i.e.,
**~92% of the gains of full instrumentation-based PGO** recovered from cheap
sampling profiles, purely by better inference. The mechanism ships in LLVM
(`llvm/lib/Transforms/Utils/SampleProfileInference.cpp`) [PROVEN-in-tree].

**Why this matters to the campaign:** it re-prices every sampling-PGO number in the
DB upward *for free* (same profiling cost, better profile): the AutoFDO 10.5%
ceiling and the six-fleet 1.05–1.15× band were measured with pre-2022 inference on
some fleets; the inference layer is the cheapest known multiplier on the entire
profile-guided class (~+12% relative on the PGO gain, per the 1.16→1.3 delta), and
it directly mitigates D5W5-2 (inference fills the zeros with consistent estimates
instead of precise zeros for *reachable* uncovered blocks).

- **Novelty vs DBs:** new — verified absent from phase4/5/6 and the compendiums
  (grep: profile-inference → zero hits before this report).
- **Single-core purity:** fully (compile-time; benefits per-core codegen).
- **Honest gain band:** on sampling-PGO-built binaries, roughly +1–3% end-to-end
  additional on top of an already-sampled-optimized build [MODEL, anchored by the
  1.16→1.3× in-paper delta and the ~10% PGO base]; 0× where profiles are already
  instrumentation-grade.
- **Implementation cost:** ~zero where LLVM ≥14 is used (already in-tree and on by
  default for sample PGO); the campaign-relevant action is *verification*, not
  building: confirm which inference generation our reference toolchains use.
- **Cheapest falsification experiment (½ day):** A/B one large binary's sample-PGO
  build with `-mllvm -disable-sample-profile-inference` vs default; if the delta is
  <1%, the inference layer is already amortized into the fleet numbers and this
  entry becomes a correction note rather than headroom.

### D5W5-4 — Speculative inlining / indirect-call promotion, MEASURED across five independent sources: the cascade's end-to-end ceiling confirmed

**Staged by:** d5-compiler5. **Label:** [MEASURED, multi-source]. **Tier:** rate data /
negative complement (extends d5-compiler2 §6 + d5-compiler4 D5W4-8; no overlap in
sources).

New measured datapoints this session, none previously in the DBs:

1. **BOLT ICP (post-link, LBR-derived):** indirect-call promotion is part of BOLT's
   up-to-8.0% data-center total; the BOLT paper's clang ablation attributes the
   majority of gains to layout, with ICP a smaller, incremental term (search synthesis
   could not extract the exact ICP-only percentage — **[unverified-exact: read Fig. 9]**).
2. **LLVM dynamic type profiling RFC (2023, Meta/Google lineage):** devirtualization +
   ICP on internal workloads measured **~0.3% throughput directly**, with the rest of
   the value in *enabling* subsequent inlining [MEASURED, vendor RFC].
3. **Qualcomm ICP (LLVM Dev Meeting 2015, Baev):** profile-based ICP shipped in LLVM;
   ~4%-class gains reported on some workloads for promoting second targets [ACADEMIC,
   slide-grade].
4. **Graal/HotSpot deoptimization study (ECOOP 2017, Zheng et al.):** the *cost side*
   of speculative inlining measured in production: speculative-optimization-induced
   deoptimizations mainly tax **startup**, and are amortized quickly in steady state
   [ACADEMIC, in-paper measured] — i.e., the JIT evidence says speculation is cheap at
   steady state, which sharpens (rather than weakens) the AOT verdict: a static
   speculative devirt has no deopt-recompile loop to recover with, so its guard-miss
   path is a permanent cost.
5. **IBM Java devirt study (OOPSLA-adjacent, ~1998) + Stancu et al. PPPJ 2014:**
   85–90% of virtual calls monomorphic; devirt cut dynamic dispatch volume by **40.2%
   average** (8.9–97.3%) for **−1% to +133% performance, geomean +16%** — on 1998-era
   JITs whose baselines lacked the optimization; Stancu's later measurement shows the
   **majority of virtual calls execute <9,000 times** (cold — no end-to-end value in
   devirtualizing them) and runtime profiles beat static points-to by only ~10% on
   the hot calls that matter.

**Verdict (the mission question, answered):** the rate-vs-gain dissociation
d5-compiler2 found (53–59% speculation rates vs ≤1.5% end-to-end) is confirmed by
every independent source found this session: the hot-and-monomorphic calls that
devirtualization helps are a small *time* fraction in AOT code, modern indirect-branch
predictors make the raw dispatch cheap, and the real value was always the downstream
inlining cascade — which is capped by ordinary inlining economics (D5W4-8's ≤1.05×).
**The speculative-inlining-of-indirect-calls lane is measured-out: no configuration of
it clears 1.05× end-to-end on representative AOT code.** Its residual value is exactly
what d5-compiler2 assigned: the monomorphism rates are a free oracle for guard
synthesis in BatchedDependentLoad/ODeSSy-class passes.

- **Single-core purity:** fully. **Honest band:** ≤1.05× end-to-end [MEASURED class];
  JIT-internal gains (geomean +16% on 1998 baselines) are already inside every modern
  runtime's shipped baseline and must not be booked by an AOT portfolio.
- **Cheapest falsification experiment (1 day):** d5-compiler2 §6's virtual-heavy-kernel
  test covers this entry too; add one arm: BOLT ICP on the same kernel's binary, to
  test whether post-link ICP beats IR-level devirt on the same workload (prediction:
  both <2%).

### D5W5-5 — NEW mechanism class: uop-cache-aware SOFTWARE code layout — the hardware half is catalogued, the software half is unbuilt

**Staged by:** d5-compiler5. **Label:** [ACADEMIC (mechanism rules measured); the
software proposal is SPECULATIVE]. **Tier:** T2/T3, large-binary; new mechanism class.

**Mechanism:** the D1 entries (DB line ~1277) catalogued the *hardware* µop-cache
line: UC-Check's characterization (miss = decoder re-engagement; utilization far
below nominal; capacity wasted on partial lines), FURBYS (−14.34% misses = 1.5–2×
effective capacity for +0.47% IPC), and the Firestorm census (82.6% of instructions
from the µop cache). The hardware papers also establish the *layout rules* software
could target: an Intel/AMD µop-cache line holds a bounded byte span with **at most
two branches per line**, entries terminate at branch/line boundaries, and the cache
is indexed in ways/partitions — so two hot blocks that share a line boundary, or a
hot block whose third branch spills it, waste entries ("I See Dead µops", ISCA 2021,
documents the placement rules; Jagadish et al., MICRO 2020 — CLASP/compaction —
state explicitly that their hardware fixes are **orthogonal to code-reordering
proposals**, i.e., the software half was left open by the hardware community).

**The gap:** no published compiler/BOLT pass lays out basic blocks *to the µop-cache's
line rules* (align hot block boundaries so each 64B line holds ≤2 branches; co-locate
hot traces to fill lines; pad only where the padding buys a full additional line of
cached uops). Pettis-Hansen-class layout optimizes I-cache/iTLB locality; it is
structurally blind to decode-bandwidth line packing. On a Firestorm-class core where
83% of instructions come from the µop cache, the decode path is the *second* front-end
bottleneck after fetch, and it is address-layout-sensitive in a way no current
optimizer exploits.

- **Novelty vs DBs:** new mechanism class (software side); the hardware side is
  d1's and is cited as the boundary, not re-logged.
- **Single-core purity:** fully — front-end microarchitecture of one core.
- **Honest gain band:** honestly small: the FURBYS anchor (+0.47% IPC geomean for a
  1.5–2× effective-capacity gain) bounds what *full* utilization recovery is worth on
  representative code; a software-only pass captures a fraction of that. Band:
  **0–2% IPC on µop-cache-sensitive hot loops, ~0% suite-average** [SPECULATIVE,
  bounded by FURBYS]. Worth one experiment, not a portfolio line.
- **Implementation cost:** medium (a BOLT-style post-link pass with alignment/packing
  heuristics; the rules are documented).
- **Cheapest falsification experiment (1 day):** on a Linux x86 box: take one hot
  dispatch-loop binary, hand-realign/pad its hottest basic blocks to the ≤2-branches-
  per-line rule, measure `idq.dsb_uops`/`idq.dsb_misses` (or Apple equivalent via
  kperf when EV-2 unblocks) + wall time. Kill: <1% on the hottest loop ⇒ the class
  stays hardware-only; log as a boundary note next to d1's entries.

### D5W5-6 — The iTLB channel of function layout, priced separately: huge-page-aware placement is a measured, separable +2%

**Staged by:** d5-compiler5. **Label:** [ACADEMIC, in-paper measured; partially
cross-family]. **Tier:** T3 (large binaries); family note — max() against D8-OS THP
entries, not additive.

**Mechanism/evidence:** Ottoni & Maher (CGO 2017) measured that beyond C3 function
placement, **huge-page-aware placement adds +2.0% average** on their production
workloads — the code lives in 2 MB pages, so iTLB pressure collapses independently
of i-cache locality. Intel's large-code-pages blueprint quantifies the channel:
large pages cut iTLB-miss stalls ~16%, total page walks ~29%; the mechanism
literature ("Automated Hot_Text and Huge_Pages", Springer 2019; the ACMTCS'23
page-size/microarchitecture study) confirms iTLB pressure is a first-class cost
specifically when hot text exceeds L1i-TLB coverage (a few hundred KB at 4K pages).
This is the *code-side* twin of the D8-OS THP/mTHP/MADV_COLLAPSE entries — but with a
different actor: the **linker/BOLT places functions so that hot text is
huge-page-aligned and cold text is excluded from hot pages**, which no runtime THP
policy can do (THP sees an already-scattered text segment).

- **Novelty vs DBs:** the DB's huge-page entries (D8-OS-1/3, mTHP, MADV_COLLAPSE) are
  data-side and runtime-side; d1-front1 name-checked "large-page interaction" as
  context. The linker/placement-side mechanism with its measured +2.0% and the
  Intel blueprint numbers were never logged.
- **Single-core purity:** fully (one core's ITLB).
- **Honest gain band:** +1–3% on binaries with hot text ≫ 512 KB–1 MB; ~0%
  otherwise [MEASURED class at the top end, MODEL below]. Composes with D5W5-1's
  layout band but shares the front-end bottleneck — book max()-with-overlap, and note
  the C3 paper itself measured the two together (2.9% + 2.0%, roughly additive there).
- **Cheapest falsification experiment (½ day, Linux):** link one large binary with
  `-z hugepage-size-class`-style text hugepaging (or hugepage-aligned text via
  linker script) with/without hot/cold section splitting; measure
  `dtlb_load_misses.walk_active` / iTLB-load-miss and wall time. Kill: <1% median.

### D5W5-7 — Devirtualization-in-LTO-at-scale: the ≤1.5% kill VERIFIED against a third independent production dataset — LANE CLOSED

**Staged by:** d5-compiler5. **Label:** [MEASURED, third independent production
anchor]. **Tier:** closure ruling on the lane d5-compiler2 opened.

The mission asked to verify d5-compiler2's ≤1.5% kill against the largest available
measured datasets. Found and verified this session: **"Modeling the Invariance of
Virtual Pointers in LLVM"** (arXiv:2003.04228, authors from Google's LLVM
production team) reports, from Google's own large-scale deployment measurements:
- **Web Search** — one of the largest C++ binaries in production anywhere —
  WPD-class devirtualization delivered **+0.65% QPS** [MEASURED, production];
- across real-world C++ programs, **~0.8% average**, with rare >30% outliers
  (hot monomorphic dispatch loops — the tail d5-compiler2's falsifier targets).

Combined with the two existing anchors (LLVM WPD+ThinLTO +0.4–0.6% production;
Hubička's 53–59% rates vs ≤1.5% end-to-end) and this session's five speculative-
inlining sources (D5W5-4), the evidence is now: **three independent production
measurements, all ≤0.8% central tendency, none >1.5%**. The rate data (85–90%
monomorphic; 53% speculated) confirms the mechanism fires — the bottleneck is that
virtual-call *time* on modern OoO cores is ~1–2 cycles/call plus the missed inlining
cascade, and the cascade is capped by ordinary inlining economics.

**Ruling: the whole-program-devirtualization-in-LTO lane is CLOSED as a performance
lever for this campaign.** Retained value: (a) the monomorphism rates as a free
guard-synthesis oracle (BatchedDependentLoad/ODeSSy inputs — unchanged from
d5-compiler2); (b) the >30% outlier class (hot monomorphic dispatch loops) is exactly
the interpreter-dispatch shape — if the campaign's T1 kernels contain one, a
hand-applied devirtualization there is an *algorithm-choice* action, not a compiler
lever, and belongs to the algorithm lane's bookkeeping.

- **Single-core purity:** fully. **Honest band (final):** 0.4–0.8% end-to-end at
  production scale [MEASURED ×3]; do not book in any portfolio.

---

## Dropped / unverifiable this session

- **BOLT's "52.1% without FDO/LTO"** — appears in search syntheses of the paper text;
  not independently verified against the PDF (direct fetch blocked). Carried in D5W5-1
  with an explicit unverified-exact flag instead of dropped, because the surrounding
  verified numbers (7.45%, 20.4%, 5.4%/8.0%) already establish the class; the flag
  must be resolved before citing.
- **Pearl / MLIR-RL "code optimization" (2024–25)** — no measured I-cache/layout
  result exists in the surfaced material; generic transformation-selection RL,
  overlapping catalogued MLGO/RL-pass-ordering entries. Dropped as a distinct entry.
- **"Chrome Speedometer +72% since 2022" (2024 press)** — confounded multi-cause
  engineering claims (compiler + V8 + rendering); unusable as layout evidence. Excluded.
- **Exact ICP-only percentage in BOLT's clang ablation** — search synthesis could not
  extract it; flagged in D5W5-4 rather than invented.
- **Exact semantics/release of clang's `-fprofile-partial-preparation`** — flag's
  existence surfaces in option-table listings; semantics not pinnable without primary
  docs (network-blocked sandbox). Flagged in D5W5-2, problem class stands without it.
- **Propeller-on-Chrome deployment-specific numbers** — only the ASPLOS'23 paper
  ranges (1.1–8%) verified; later Chrome-specific deployment deltas not separable
  from concurrent changes. Not claimed.

## Single-core purity audit

D5W5-1/2/3/4/6/7: compliant by construction — every mechanism is per-core
front-end/cache/compile-time; every cited measurement is single-thread or
single-thread-relevant (BOLT/Propeller/hfsort/Codestitcher evaluate single-thread
latency of large binaries; production QPS figures are service-level but the mechanism
is per-core code layout — flagged where the metric is fleet-level). D5W5-5: compliant
(single-core front-end); its proposal is explicitly SPECULATIVE. Nothing in this
report secretly requires multicore/GPU/accelerator; no GPU number was encountered in
this lane at all.

## TOP-3

1. **D5W5-3 — Profile inference is a missing mechanism CLASS with a measured yield:
   improving the profile itself (not any consumer) took Meta's sampling-FDO from
   1.16× to 1.3× (≈92% of instrumentation-PGO's gain), ships in LLVM today
   (SampleProfileInference), and directly mitigates the uncovered-code failure mode.
   Waves 1–4 catalogued every profile consumer and format but never the repair layer;
   it is the cheapest known multiplier on the entire PGO-class entries in the DB.**
2. **D5W5-1 + D5W5-6 — the large-binary function-layout evidence base, consolidated
   with ablations: hfsort/C3 +2.9% over Pettis–Hansen (+2.0% more from huge-page-aware
   placement), BOLT +5.4% avg/+8.0% max on top of hfsort (clang +7.45% GCC+PGO; up to
   +20.4% on FDO+LTO), Propeller +1.1–8% over PGO+ThinLTO, Codestitcher avg ~10% on
   five large apps, MFS +1–2.3% — which AMENDS d5-compiler2's "PGO class 1.05–1.15×,
   no headroom" verdict: on text ≫ i-cache (exactly T3), post-link layout is a real,
   measured, stackable second layer of ~3–10%.**
3. **D5W5-7 — the devirt-in-LTO-at-scale lane is CLOSED on a third independent
   production dataset (Google Web Search +0.65% QPS; ~0.8% average; arXiv:2003.04228),
   alongside D5W5-4's five-source confirmation that the speculative-inlining cascade
   nets ≤1.05× — with the partial-profile failure mode (D5W5-2, CPython's `.cold`-split
   interpreter regression) recorded as the risk term every PGO-class entry in the DB
   was missing.**
