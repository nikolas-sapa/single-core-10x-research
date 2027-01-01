# P7-alt5 — Decoupled Access-Execute (DEX) revival assessment 2020–2026: Smith-lineage descendants, VectorThread/VIRAM legacy, pipelined DEX, and the subsumption question — an honest post-mortem

**Worker:** P7-alt5 (Phase 7, frontier: alternative execution models). **Date:** 2027-01-01.
**Mission:** the 2020–2026 decoupled access-execute revival: modern Smith-lineage
descendants, the VectorThread/VIRAM legacy, pipelined DEX in current research, measured or
simulated single-core results on irregular code, and a verdict on whether decoupling is
subsumed by OoO+runahead or retains independent value.

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 2 wave-2 and the
Division 9/12 history sections in full), `phase7/RECONCILIATION.md`, sibling reports
`P7-alt1/2/3.md` (alt4's file does not exist as of this writing). **Not re-logged here**
(already in the DB):

- **D2E2-1..9**: vanilla runahead + variants, AVD address-delta prediction, Decoupled
  Vector Runahead (MICRO'23) / Scalar Vector Runahead (2024) — the 2020s runahead revival
  *is already catalogued* (2.4× avg, 6.4× indirect-access band); iCFP (HPCA'09), Sun Rock
  scout, CPROB/chase-prediction lineage, LAP/SLAP shipping endpoint.
- **CFP / trace processors / control-independence / CRIB / CD-EDGE / DiAG** (Divisions 2 &
  12): the on-core dataflow half.
- **ZS-1 calibration** (d9-hist3 F3): 1988 two-queue decoupled machine, ~45 MIPS; decoupling
  gains on general code 0.1–17.3%; **the compilers never shipped** — code partitioning
  (Rich/Farrens) is the inherited unsolved problem. DSWP/dual-core revivals flagged
  out-of-scope there (and stay out here: multi-thread contexts are impure).
- **iWarp/RAW/Imagine** (summary level), **Berkeley IRAM/VIRAM as PIM** (tape-out failure
  anecdote), **Monsoon ETS**, **Sigma-1/EM-4** — history lanes.
- The campaign's own **software batch-decoupling measurements** (FINDINGS_MAP STRONG:
  11.6×/13.8×/18.2× at 1/4/16 MB, 14.8× at true DRAM) — cited below as anchors, not
  re-claimed.

**Nearest UNCOVERED subtopics claimed here (grep-verified absent from the DB and all
phase-7 siblings):** (1) **Krashinsky's SCALE / "The Vector-Thread Architecture"
(ISCA'04) and Vector Lane Threading (ICPP'06)** — the one silicon-built machine whose
vector lanes execute *branchy, irregular* inner loops, with measured per-kernel numbers —
plus **Batten's Cache Refill/Access Decoupling (MICRO'04)**, the missing vector member of
the Smith lineage; (2) the **2024–26 speculative-DAE compiler line** (Szafarczyk CC'25 +
2025 Glasgow PhD thesis) that finally attacks the control-dependency half of the
code-partitioning problem, with cycle-accurate numbers; (3) the **2025 domain-specific DAE
wave** (Ember/embeddings, Vortex decoupled GPGPU, TinyML DAE+DVFS); (4) **Snitch's FREP**
(IEEE TC 2020) as the one decoupling mechanism shipping in production-lineage silicon; and
(5) the **subsumption synthesis** itself, anchored on campaign-measured laws. The DECAP
name could not be resolved to any primary paper and is **dropped** (drop-unverifiable
rule).

**Search log:** 11 web searches (3× HTTP 429 → 35–90 s backoff, then success). Primary
sources pulled and read in full or in part: Krashinsky ISCA'04 PDF (scale.eecs.berkeley.edu),
Szafarczyk CC'25 arXiv HTML (2501.13553), Szafarczyk PhD thesis PDF (theses.gla.ac.uk
85229), Smith 1982 (safari.ethz.ch copy), Batten MICRO'04 (microarch.org), Snitch (htor.ethz.ch
PDF listing). Two claims verified only through the EmergentMind synthesis page are marked
[secondary] and de-rated.

---

## E1 — The Smith-lineage genealogy, completed: where the 2020–26 descendants actually live

- **Staged by:** P7-alt5. **Label:** [ACADEMIC, lineage/corrective]. **Tier:** calibration.
- **Mechanism:** Smith's 1982 DAE = two SISD streams (access/execute) coupled by
  unbounded FIFOs; the machine never stalls until a FIFO is empty. The lineage has exactly
  four live branches, and the DB already owned two of them: (a) **runahead/scout
  speculation** (covered: D2E2-1..9, Decoupled Vector Runahead MICRO'23); (b) **dataflow
  windows** (covered: CFP/CRIB/DiAG/CD-EDGE). The two the DB missed are both
  **vector-lane** branches: **Batten et al., "Cache Refill/Access Decoupling for Vector
  Machines" (MICRO 2004)** — a Vector Refill Unit that decouples cache-refill addresses from
  vector access streams so refill overlaps execution under high latency; and the
  **Vector-Thread** branch (E2). Branch (d) is **compiler-explicit DAE**, dormant 2000–2020,
  revived 2024–26 (E3–E4). No fifth branch was found in 2020–26 literature.
- **Evidence:** Smith 1982 (primary PDF, Berkeley/ETH course mirrors); Batten MICRO'04
  (primary PDF); the 2020–26 sections of EmergentMind's DAE topic synthesis (updated
  2025-12-03) list no mechanism class outside these four.
- **Single-core:** all four branches are per-thread/per-core; no multicore dependency in
  the mechanism itself.
- **Band:** n/a (calibration). **Falsifier:** none needed (taxonomy; falsified only by a
  found 2020–26 mechanism outside the four classes).

## E2 — VectorThread/SCALE (ISCA 2004) + Vector Lane Threading (ICPP 2006): the one silicon-built answer to irregular code on vector lanes — and why it stayed an island

- **Staged by:** P7-alt5. **Label:** [MEASURED, in-paper + silicon]. **Tier:** T1
  mechanism / T2-bounded transfer. (Corrects the mission's attribution: "VectorThread" is
  **Krashinsky et al. (MIT), ISCA 2004** — Kozyrakis owns VIRAM (ISCA'97, DB PIM entry) and
  Vector Lane Threading (ICPP'06, Stanford).)
- **Mechanism:** SCALE pairs a scalar control processor with 4 clusters × 8 lanes; the ISA
  key for irregular code is the **pseudo-vector instruction**: each lane runs its own
  control thread with *conditional thread-fetch* (per-VP branches), so branchy inner loops
  and data-dependent exits run on lanes instead of being masked or scalarized. Traditional
  vector machines lose 2–31× work to predication/masking on such code; SCALE's dither
  kernel executes **18 lane instructions for white pixels vs 49 for non-white** — work
  *deletion* by per-lane branching, the same Law-3 shape the campaign found elsewhere.
- **Evidence (primary, ISCA'04 PDF):** silicon in 0.18 µm TSMC (6.7 mm², ~200 MHz class);
  measured kernel speedups vs SCALE's own MIPS control processor: **qsort 3.5×**,
  **rijndael 2.4–2.5×**, **sha 2.2×**, average **6.7 compute-ops/cycle** sustained, up to
  **5.5×** on tuned kernels; data-dependent-exit ("while") loops handled by cross-iteration
  reduction (text benchmark 1.5× overall). ICPP'06 VLT (Rivoire/Kozyrakis): idle vector
  lanes run short scalar threads, **1.4–2.3× on already-optimized code**.
- **Single-core:** pure (one control processor, one lane array). **But:** ~200 MHz silicon
  class vs a 4–5 GHz OoO = the **~10–20× clock deficit** already priced in D12c (CRISP/ADRES
  pattern); and qsort-class kernels on a modern OoO with superscalar speculation close much
  of the 3.5× from below. Honest transfer band: **2–5× vs an embedded in-order scalar; ≈1.0–1.2×
  suite-level vs a modern OoO** [MODEL, anchored on D12c-2's census law] — a T3 KILL for
  custom-ISA general-purpose use, same verdict class as the CGRA lane.
- **The post-mortem nugget:** SCALE's legacy is not the machine — it is that
  **irregular-code exploitation on lanes required control-decoupling into the lane ISA**, the
  exact problem CC'25 solves at the compiler level (E3). The idea did not die; it moved
  from the ISA to the compiler.
- **Cheapest falsifier:** E3.0 census coverage × per-segment gain < 1.15 closes the lane
  (same falsifier as D12c's dual-mode fabric entry — reuse it).

## E3 — Speculative DAE (Szafarczyk, Nabi, Vanderbauwhede — CC 2025 + 2025 Glasgow PhD): the control-dependency half of the code-partitioning killer is now solved, in the HLS context

- **Staged by:** P7-alt5. **Label:** [MEASURED, in-paper, cycle-accurate simulation +
  place-and-route]. **Tier:** T2 mechanism transfer (HLS-accelerator; CPU-side value is the
  compiler theory).
- **Mechanism:** the historical DEX death was **loss-of-decoupling (LoD)**: any
  address-generating instruction depending on control flow or loaded values forces the
  access slice to stall on the execute slice, collapsing DAE to serial execution.
  Previous speculative-DAE work (Ham et al. 2015/2017) handled only triangle/diamond CFGs.
  CC'25 gives general compiler support for **arbitrary reducible control flow**: speculate
  memory requests in the access slice, **poison** mis-speculated stores in the execute slice
  (predicated stores on the existing valid signal), with an algorithm proven to preserve
  sequential consistency and deadlock-freedom — no replays, no synchronization.
- **Evidence (primary numbers, Intel Arria 10 HLS, ModelSim cycles):** on **BFS**: static
  scheduling (STA, industry default) 37,243 cycles; **naive DAE 398,616 cycles — 10.7×
  SLOWER than static scheduling** (control-LoD catastrophe); with speculation **27,561
  cycles = 1.35× vs STA**; oracle (manual LoD removal) 21,569 = 1.73×. Mis-speculation
  rates of **82–97% cost nothing** (poisoning is free; the paper shows no correlation
  between mis-speculation rate and cost). Averages: **1.9× (up to 3×) vs STA** across
  graph/analytics kernels; area +<5% (<25% for deeply nested CFGs); no critical-path
  impact. Same group's PhD thesis adds the other half: an **out-of-order address window
  via an HLS LSQ** (speculative DAE + LSQ = OoO loads in statically-scheduled hardware),
  matching an oracular baseline within 5%.
- **Single-core:** pure (single accelerator instance; the paper lists CPU/GPU
  **compiler-driven prefetchers** — DESC, WASP, Phloem, ROMA — as direct consumers of the
  speculation theory, which is where a single-core CPU dividend could land; those
  prefetchers' individual bands are adjacent to the DB's prefetch lane, not re-claimed).
- **Band:** [MEASURED] 1.9× avg vs static-scheduled HLS on irregular kernels — **not a CPU
  number**; honest CPU-transfer band **unknown, ≤ the prefetcher lane's existing band**
  [MODEL]. The transferable claim is qualitative: the 1990s killer objection ("compilers
  cannot partition under control deps") is no longer true in general; the data-LoD half
  (address depends on a *loaded value* = pointer chasing) **remains open and is exactly
  where the campaign's representation/work-deletion lane (X2, C2) wins instead**.
- **Cheapest falsifier (1 day):** run the CC'25 speculation algorithm's poisoning pass
  shape on the campaign's BatchedDependentLoad design (E-BDL): if the campaign's BFS/hop
  kernels contain data-LoD addresses on >90% of dynamic accesses (they do — dependent
  chases), the CPU-side DAE revival is bounded to prefetching, confirming the subsumption
  verdict below.

## E4 — The 2025 domain-specific DAE wave: Ember (embeddings), Vortex decoupled GPGPU, TinyML — the revival is real but *not* general-purpose

- **Staged by:** P7-alt5. **Label:** [ACADEMIC, recent; two claims secondary-flagged].
  **Tier:** T2-bounded, mostly impure for the single-core question.
- **Mechanism/evidence, three items:**
  1. **Ember (arXiv:2504.09870, Apr 2025):** a compiler for embedding/recommender
     operations on DAE architectures, with a layered IR — Structured Lookup-Compute (SLC)
     and **Decoupled Lookup-Compute (DLC)** IRs that hide queue serialization; claim:
     matches hand-written DAE code. [ACADEMIC, abstract-verified; the "multi-fold
     perf/watt" figure is from the EmergentMind synthesis only — **secondary, not
     banked**.] Reading: DAE is alive where lookups are *regular in shape* (embedding
     gather) — i.e., where the campaign's layout/batch lane already operates.
  2. **Sarda et al., "Decoupled Control Flow and Data Access in RISC-V GPGPUs"
     (arXiv:2512.00032, Nov 2025):** hardware control-flow manager + decoupled
     memory-streaming lanes on Vortex; up to **8× / 10× dynamic-instruction reduction**
     [ACADEMIC, abstract-verified]. **Purity flag: GPGPU = many-thread context; the
     single-core analogue is bounded by the co-processor consistency rule (D12a-08) and the
     campaign's SMT/TLP exclusions — mechanism transfer only.**
  3. **Alvanaki et al. 2024:** DAE optimization + DVFS on microcontrollers, **up to 25.2%
     energy** savings on ML kernels [secondary via EmergentMind — flagged, not banked];
     **Khadem et al. 2025:** MLIR-based automatic offloading of indirect accesses
     (A[B[i]]) to accelerator APIs — **3.7% (4-core)** [secondary — flagged]: the
     automatic-partitioning payoff at CPU-adjacent scope is currently *small*.
- **Single-core:** 1 and 3 are single-core-compatible in mechanism (energy, not latency,
  in the embedded case); 2 is impure.
- **Band:** no general-purpose single-core band survives this filter; the honest reading
  is **the 2020s DEX revival is a compiler-for-accelerators revival, not a CPU ISA
  revival**. HPCA'25's NOVA (graph accelerator decoupling reduction/propagation) is the
  same story one level up [secondary, impure — one line only].
- **Cheapest falsifier:** E2f falsifier pattern — attempt the Ember SLC/DLC slicing on the
  campaign's KV workload; predicted ≈0 marginal over the measured batch lane (batch already
  owns the same decoupling in software), kill on any >5% add.

## E5 — Snitch's FREP (IEEE TC 2020): decoupling ships today — as an energy/sequencing mechanism in regular lanes, not as an irregular-code machine

- **Staged by:** P7-alt5. **Label:** [MEASURED, silicon 22 nm]. **Tier:** evidence anchor.
- **Mechanism:** Snitch (Zaruba & Benini, IEEE TC 2020) is a **pseudo-dual-issue RISC-V
  core whose FP subsystem decouples from the integer pipeline via FREP** (Floating-Point
  REPetition): the integer core pushes a loop's FP instruction stream into the FP-SS's
  micro-loop buffer once; the FP-SS sequences it autonomously. This is literal Smith
  decoupling at instruction granularity — the "execute" engine drains a FIFO the "control"
  engine fills — and it is the reason a tiny in-order core sustains 1 FP op/cycle at
  high clock.
- **Evidence:** 22 nm octa-core cluster, >6× multicore speedup / 3.5× energy-efficiency
  gain on parallel microkernels, 2× energy-efficiency over contemporary vector lanes
  (paper-reported; multicore headline, single-core mechanism extracted). Production
  lineage: Snitch is the base of EU EPAC/QUEST-class research silicon.
- **Single-core:** the FREP mechanism is per-core and pure; the headline numbers are
  cluster-level (purity-flagged). **Band:** on FP/regular kernels the decoupling removes
  front-end overhead, not memory latency — it is a **1.1–1.3×-class sequencing win with a
  large energy dividend** [MODEL, mechanism-level]; it hides no DRAM latency (no
  address-generation engine). Not a runahead competitor; a different job.
- **Cheapest falsifier:** none needed beyond the paper (anchor).

## E6 — The subsumption verdict: OoO+runahead absorbs explicit DEX on general-purpose cores; explicit decoupling retains independent value in exactly three niches [ANALYSIS on measured anchors]

- **Staged by:** P7-alt5. **Label:** [MODEL, built strictly from measured anchors]. **Tier:** closing synthesis.
- **The argument, priced:**
  1. **OoO ≈ implicit DEX with hardware-managed FIFOs.** ROB+LSQ = the access/execute
     queues, sized in the 100s–1000s of entries; the kilo-window literature (already in
     DB: CPR, Pajuelo +49.5%/+88.9%) shows what explicit queues buy *on top*: that is the
     whole residual. DiAG's 1.18× in-order bound and CG-OoO's 0.93× close the
     hardware-window branch.
  2. **Runahead+AVD = DEX's speculative form, already catalogued at 1.4–1.8× (+10–15%
     AVD) on pointer-chasing code** — against explicit DAE's historical 0.1–17.3% (ZS-1,
     general code). The speculative form wins on general code because it needs **no
     compiler partitioning at all** — it gets partitioning for free from the predictor.
     That is the post-mortem's core mechanism: **DEX's queue depth was always bounded by
     the compiler's ability to partition, and speculation makes that ability
     unbounded-but-implicit.**
  3. **Against this, the campaign's own measurements say explicit software decoupling
     (batch) is worth 11.6–18.2× on dependent chases at DRAM** — orders above runahead —
     *but* only after a representation change (Sattolo-corrected), and C2 measured it
     **≤0.98× on top of work deletion**. So explicit decoupling's independent value is
     real but **belongs to the representation/algorithm lane**, where the campaign already
     banks it; adding a DEX *hardware model* on top captures nothing the software batch
     lane hasn't.
  4. **The three surviving niches** (all with measured anchors above): (a) **energy/area
     efficiency in regular lanes** — Snitch FREP (E5), VLT (E2); (b) **accelerator/HLS
     compilation** — speculative DAE 1.9× vs static HLS (E3), Ember (E4); (c) **as compiler
     theory inside CPU prefetchers** — the DESC/WASP/Phloem/ROMA consumer list (E3), which
     feeds the existing prefetch lane rather than creating a new execution model.
- **Band:** general-purpose single-core DEX-as-ISA: **1.0–1.2× vs OoO** (clock-deficit +
  census laws); DEX-as-compiler-theory: bounded by the prefetcher lane's existing band;
  DEX-as-software: already banked (11.6–18.2×, representation-gated).
- **Falsifier:** a shipped or taped-out 2020s single-core general-purpose DEX machine with
  a ≥1.3× suite win vs a ≥4 GHz OoO would falsify the verdict. None was found in
  2020–26; the falsifier therefore stands as a prediction, not a formality.

---

## Honest post-mortem (narrative)

DEX did not die of a wrong idea; it died of a **division of labor**. Its queues are only
as deep as the compiler's partition is clean (ZS-1: 0.1–17.3% on general code, compilers
never shipped; CC'25's BFS shows the naive-partition catastrophe directly: 10.7× *slower*
than static scheduling). OoO execution absorbed the mechanism — ROB/LSQ are DAE's queues
with dynamic partitioning — and runahead/AVD (1.4–1.8× +10–15%) absorbed its speculative
form without any compiler at all. What survived is exactly what survived everywhere else
in this campaign: **the irregular-code problem yields to work deletion (per-lane
branching in SCALE's dither: 18 vs 49 instructions; perfect hashing in C2), not to deeper
queues**. The 2020s revival (CC'25, Ember, Vortex-DAE, TinyML) is genuine but
domain-scoped: it lives in HLS compilers, embedding gathers, and energy-constrained
lanes — the three niches of E6 — not in general-purpose ISAs. VectorThread's legacy is
one idea worth keeping: irregular code needs *control* decoupling into the execution
engine, and CC'25 now supplies it from the compiler side — which is a prefetcher and
accelerator story, not a 10× single-core story.

## TOP-3 findings for the 10×-single-core question

1. **The subsumption verdict is closed with numbers** (E6/E1): OoO+runahead+AVD absorb
   hardware DEX at 1.0–1.2×-vs-OoO band; the campaign's *software* batch-decoupling
   (11.6–18.2×, representation-gated) is the only form of decoupling with 10×-class
   leverage, and it is already banked in the layout/batch lane. Spend nothing further on a
   DEX hardware model.
2. **CC'25 speculative DAE kills the last "compilers can't partition" objection — and
   thereby confirms where the 10× is not** (E3): with control-LoD solved (BFS: 0.09× →
   1.35× vs static scheduling, 82–97% mis-speculation cost-free), the *remaining* blocker
   is data-LoD — addresses depending on loaded values — which is precisely the dependent-
   chase class the campaign converts via representation changes (X2/C2). The DEX and
   algorithm lanes converge on the same frontier from opposite sides.
3. **SCALE's per-lane conditional execution is the cheapest measured existence proof that
   irregular-code work deletion works on lanes** (E2): qsort 3.5×, dither 18-vs-49
   instructions, in silicon — but at a ~10–20× clock deficit vs a modern OoO, it validates
   the *mechanism* (work deletion), not the *architecture*; the transferable form is
   compiler-level control speculation (niche c of E6), not a vector-thread ISA.
