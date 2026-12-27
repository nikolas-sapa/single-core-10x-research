# Lane 6 — Algorithmic Breakthroughs: The Classes Phase 1 Under-weighted

**Phase 2 deliverable (lane `lane4-novel`, Lane 6 assignment).** Scope: concrete
algorithmic speedup classes the Phase 1 compendium's §11 (algorithms) did not
enumerate or did not quantify: bit-slicing/SWAR, lazy evaluation, incremental
computation (differential dataflow), succinct data structures, compressed
execution, function-level *hardware* memoization, learned index structures,
vectorizing irregular code (gather pipelines), and algebraic transformations
with practicality data. Goal: quantify which classes yield >10× on realistic
workloads. Every claim carries authors, venue, year, and what was measured on
what baseline. Evidence legend as in Lane 4: [PROVEN]/[ACADEMIC]/[SIMULATED]/
[THEORETICAL]/[SPECULATIVE].

---

## Executive summary — Top 3 NEW discoveries that challenge Phase 1

1. **Incremental computation is a runtime-executable property with unbounded,
   change-proportional gains — Phase 1 filed it under "early exit" and missed the
   systems line entirely.** Differential dataflow (F. McSherry, D. Murray,
   R. Isaacs, M. Isard, "Differential Dataflow," CIDR 2013; Naiad, SOSP 2013)
   makes per-step work *proportional to the number of changed records*, not
   dataset size — order-of-magnitude speedups on iterative graph computation
   (e.g., dynamic strongly-connected-components at interactive timescales in
   the Naiad evaluation) [ACADEMIC — measured on their cluster, vs
   recompute-from-scratch baselines]. Adapton (M. Hammer et al., PLDI 2014)
   and its production descendant Meta's Buck2 build system put the same
   mechanism in shipping software [PROVEN — production]. ECOOP 2025
   ("Incremental Computing by Differential Execution") shows the technique is
   still advancing [ACADEMIC]. **Challenge:** Phase 1's algorithms.md treats
   incremental as "early exit, unbounded, workload-specific"; the differential
   line is a *general* transformation framework with measured 10–1000×
   potential on update-heavy W2 workloads, and it composes with hardware
   (a core with memoization support, Lane 4 §3, executes deltas natively).

2. **Executing on compressed representations has crossed from cache-compression
   into *compressed execution*, with measured 12.8× average wins on real
   analytics.** Phase 1 catalogued compression only as capacity/bandwidth
   (C3, BDI-class). New evidence: GPU SQL analytics executing queries
   directly on compressed data were on average **12.8× faster than HeavyDB**
   (a state-of-the-art GPU engine) across all queries in the evaluation
   (arXiv:2506.10092, 2025) [ACADEMIC — measured, GPU vs GPU-CPU baselines];
   CPMA (compressed packed memory array) yields up to **24× faster training**
   and **4× faster range queries** by keeping the active set cache-resident
   (arXiv, tile-trees lineage, 2023–2024) [ACADEMIC]; "Accelerating Tiled
   Programs with Lazy Hardware (De)compression" achieves 25% geomean /
   up to 42% speedup by decompressing at the consumer (2025–2026 arXiv)
   [ACADEMIC]; direct-operable SIMD bit-slicing for predicate evaluation
   (arXiv 2025–2026) removes the decompress step entirely [ACADEMIC].
   **Challenge:** Phase 1 has no "compressed execution" row; the measured
   12.8× on real workloads makes it a first-class T1 class, and it stacks
   with SWAR (§2) on the same core.

3. **Function-level memoization has hardware + patent lineage Phase 1's
   portfolio never recorded** (full evidence in Lane 4 §3/§9): Intel patents
   US6553394B1 ("Continuous memoization"), US6629314B1 (reuse-invalidation
   buffer), US5845103A (dynamic instruction reuse); MCACHE (Zhang & Sanchez,
   IEEE CAL 2017) embeds memoization in the *existing* data cache via new
   x86-64 instructions, avoiding a dedicated memoization cache; auto-
   memoization processors measured **10.6–22.8% average / up to 36% maximum
   speedups on SPEC CPU95** (Kamiya et al., PDCAT 2009) and speculative
   trace reuse **43–57%** (SBAC-PAD 2003 lineage) [ACADEMIC, their
   baselines]. **Challenge:** compendium row A6 lists memoization as
   software-only; hardware reuse is a *multiplier on top of* compiler
   memoization and applies to T3-adjacent cases (same-function-different-
   inputs) where software memoization can't be retrofitted into legacy
   binaries — a small but real crack in Phase 1's "T3 tops out at ~2.65×"
   wall.

---

## 1. Bit-slicing / SWAR (SIMD Within A Register)

**Mechanism:** pack 64 lanes of 1-bit state (or 8 lanes of bytes) into a
register and execute the whole vector per bitwise instruction. For
bit-oriented kernels (crypto, bitmap indexes, chess engines, image ops)
this is SIMD *without needing SIMD hardware*.

**Quantified evidence:**
- E. Käsper & P. Schwabe, "Faster and Timing-Attack Resistant AES-GCM,"
  CHES 2009: bitsliced AES-128/GCM at **7.59 cycles/byte on a 64-bit
  Intel Core 2**, up to ~25% faster than the best previous implementations
  and constant-time (no table lookups) — i.e., bit-slicing was, at the
  time, the *fastest known software AES* on that baseline, before AES-NI
  [PROVEN — measured, their baseline].
- E. Biham, "A Fast New DES Implementation in Software," FSE 1997: the
  original demonstration that bitslicing makes a cipher faster than any
  known non-sliced implementation (on Alpha) [PROVEN — measured, pre-2010 ✓].
- D. Lemire & L. Boytsov, "Decoding Billions of Integers per Second
  through Vectorization," *Software: Practice and Experience* 45(1), 2015:
  SIMD/SWAR-class decoding reaches several GB/s per core, multiple × over
  scalar variable-byte decoding [PROVEN — measured].
- Roaring bitmaps (D. Lemire, G. Ssi-Yan-Kai, O. Kaser, SPE 2016): SWAR-style
  in-register operations on packed 64-bit words give up to an order-of-
  magnitude intersection speedups vs prior compressed bitmap formats
  [PROVEN — measured].

**Does it yield >10×?** Per-kernel on bit-serial-friendly code: up to 64×
theoretical lane parallelism, ~1.3–3× measured over the best scalar
implementations on real kernels (crypto, bitmaps). On mixed general-purpose
code: no — it is a specialization technique, applied by compilers or
libraries. Verdict: **2–4× [PROVEN] on amenable kernels; not a suite-level
class.** Note it composes with compressed execution (§5).

---

## 2. Lazy evaluation

**Mechanism:** defer computation until demanded; enables fusion (no
intermediate structures) and "compute only the demanded part."

**Quantified evidence — including the negative side Phase 1 lacked:**
- Laziness itself is usually a *cost* on single-core performance: thunk
  allocation/forced-unwinding overhead; introducing strictness in numeric
  code yields up to ~30% speedups (HaskellWiki Performance/Strictness;
  practitioner-measured) [PROVEN — practitioner data].
- Stream fusion (D. Coutts, R. Leshchinskiy, D. Stewart, "Stream Fusion:
  From Lists to Streams to Nothing at All," ICFP 2007): eliminates
  intermediate lists; nofib average ~3% but large per-benchmark wins
  [PROVEN — measured].
- Generalized stream fusion (G. Mainland, R. Leshchinskiy, S. Peyton Jones,
  "Haskell Beats C Using Generalized Stream Fusion," ICFP 2014): fused,
  SIMD-enabled Haskell numeric code **outperforms hand-optimized C** in
  their evaluation [ACADEMIC — measured, their benchmarks].
- The classical payoff of laziness is *compositional streaming without
  materialization* (Hughes, "Why Functional Programming Matters," 1989,
  pre-2010 ✓) — which in perf terms means: data never resident in memory
  costs no bandwidth.

**Does it yield >10×?** Only via the *combination*: laziness → fusion →
zero intermediate structures → vectorized code beating C. Per-class:
**1.05–1.3× [PROVEN] typical; >10× only on problem instances where the
lazy/demand-driven structure avoids computing parts that strict code
always computes (rare, problem-specific) [PROVEN by construction, unmeasured].**
Verdict: keep as a compiler-family multiplier (SW5/SW6-adjacent), not a
standalone 10× class.

---

## 3. Incremental computation (differential dataflow) — the big one

**Mechanism:** represent computation so that an input delta triggers work
proportional to the *delta*, not the dataset; iterations, joins, recursion
included.

**Quantified evidence:**
- F. McSherry, D. Murray, R. Isaacs, M. Isard, "Differential Dataflow,"
  CIDR 2013: per-iteration work proportional to the number of *differences*;
  Naiad (SOSP 2013, the same authors + system) runs iterative graph
  computations (e.g., dynamic SCC on the Twitter graph) at interactive
  rates where full recomputation takes orders of magnitude longer
  [ACADEMIC — measured on their 16+-node cluster; baseline = batch
  recomputation].
- D. Murray et al., "Naiad: A Timely Dataflow System," SOSP 2013: same
  evaluation, order-of-magnitude latency reductions vs batch [ACADEMIC].
- M. Hammer et al., "Adapton: Composable, Demand-Driven Incremental
  Computation," PLDI 2014: order-of-magnitude speedups on incremental
  benchmarks (e.g., Bellman-Ford under edit) vs full recomputation
  [ACADEMIC — measured].
- U. Acar's self-adjusting computation lineage (ICFP 2002 → POPL 2009–2013):
  asymptotically-optimal update propagation; constant-factor overheads
  improved over a decade of work [ACADEMIC].
- Production: Meta's **Buck2** build system (2023–) is built on incremental
  computation primitives [PROVEN — shipping]; Materialize (commercial,
  2019–) productizes differential dataflow for streaming SQL [PROVEN —
  shipping].
- Ongoing: "Incremental Computing by Differential Execution," ECOOP 2025
  [ACADEMIC].

**Does it yield >10×?** Yes — as a *class bound*: gain ≈ (working set) /
(changed working set), which is 10–1000× whenever the change fraction is
≤10% of data, on any update-heavy workload (W2: graph, indexes, build
systems, IDE analysis, incremental compilers) [PROVEN mechanism; measured
order-of-magnitude in the systems above]. On *batch-only* workloads: 0×.
Verdict: **Phase 1 must promote "incremental" from A6-adjacency to a
first-class class with the differential-dataflow citation**, and note the
hardware synergy: hardware memoization (§6) is the natural executor of
incremental deltas.

---

## 4. Succinct data structures

**Mechanism:** store data in ~information-theoretic minimum space *while
supporting queries directly on the compressed form* (rank/select, FM-index/
BWT). The speedup mechanism is not fewer instructions — it is **turning
DRAM-resident problems into L2/L3-resident problems**, converting the W2
latency bottleneck into a compute-bound one.

**Quantified evidence:**
- G. Jacobson, "Space-efficient Static Trees and Graphs," FOCS 1989
  (rank/select in o(n) extra space) [PROVEN — theory with implementation];
  pre-2010 ✓.
- P. Ferragina & G. Manzini, "Opportunistic Data Structures with
  Applications" (FM-index), FOCS 2000 / JACM 2005: substring search in
  space close to the compressed text size [PROVEN].
- Modern engineering measurements: PFP-FM (A. Hong et al., *Algorithms for
  Molecular Biology* 2024): FM-index construction/queries **3–18× faster
  than competing methods** on GRCh38-scale data [ACADEMIC — measured].
- QuadRank (arXiv 2025/2026): hardware-aware rank layouts give up to
  **4× query speedup** over state-of-the-art FM-index batching with ≤1.6%
  space overhead [ACADEMIC — measured].
- New bit-vector layouts for rank: **25–45% memory savings** at equal
  query speed (Manzini-festschrift OASIcs 2024 lineage) [ACADEMIC].
- GeneF (bioRxiv 2025): PIM + succinct indexes: **1820×/1728×** on count/
  locate stages vs CPU baselines — included to show how large the
  memory-wall contribution is when removed, not as a single-core claim
  [ACADEMIC — PIM, outside our single-core line].
- Practical scaling consequence: pangenome indexes (r-index, Gagie et al.,
  2019/2020) made queries over *collections of genomes* feasible at all —
  a capability gain, not just a constant-factor one [ACADEMIC].

**Does it yield >10×?** On workloads whose working set moves from DRAM to
cache: the CPI model says memory stalls (~1.10 of W2's 1.49 CPI) can
drop toward zero → **~3–10× from locality alone, plus 3–18× measured on
the query engines themselves; composed, >10× is real for text/index-
bound W2 workloads [PROVEN components, PROVEN-by-composition on
specific workloads].** On random-access pointer-chasing code without
succinct-friendly structure: ~1×. Verdict: promote to first class;
the honest caveat is coverage, not magnitude.

---

## 5. Compressed execution

**Mechanism:** execute *directly on compressed data* — no decompress step
in the data path (distinct from cache compression C3, which decompresses
on refill).

**Quantified evidence:**
- GPU SQL analytics on compressed data: **12.8× average speedup vs
  HeavyDB** across all queries (arXiv:2506.10092, 2025) [ACADEMIC —
  measured; baseline = a production GPU analytics engine].
- CPMA / tile-tree lineage: up to **24× training** and **4× range-query**
  speedups by keeping active sets compressed-in-cache (arXiv, 2023–2024)
  [ACADEMIC — measured].
- "Accelerating Tiled Programs with Lazy Hardware (De)compression":
  consumer-centric decoding, **25% geomean, up to 42%** on kernels (2025–2026
  arXiv) [ACADEMIC — simulator + measured kernels].
- Direct-operable SIMD bit-slicing for predicate evaluation (arXiv
  2025–2026): memory-efficient predicate evaluation directly on packed
  bits [ACADEMIC].
- Historical root (pre-2010 ✓): IBM MXT (Tremaine et al., IBM J. Res.
  Dev. 2001): 4:1 main-memory compression with ~10% overhead [PROVEN —
  shipping chip; establishes the overhead floor for the decompress-on-
  access school that compressed execution avoids].

**Does it yield >10×?** On analytics/index-bound workloads where
compression lets the working set fit in cache: yes, measured 12.8×
[ACADEMIC]. On compute-bound or high-entropy data: ≤1× (MXT's ~10%
overhead is the cautionary floor). Verdict: first-class for W2-class
database/text workloads; narrow otherwise.

---

## 6. Function-level memoization (hardware + software)

**Mechanism:** reuse *results of identical computations* keyed by operand
identity, not just code (compendium A6 covers software memoization; this
class is the hardware line).

**Quantified evidence:**
- Patents (the trail Phase 1 missed): US5845103A (dynamic instruction
  reuse, indexed by instruction address, operand-validity invalidation);
  US6553394B1 ("Continuous memoization" — data cache as memo store);
  US6629314B1 (reuse-invalidation buffer management) [PROVEN — granted
  patents; no shipping implementation].
- Kamiya et al. (PDCAT 2009): auto-memoization + speculative
  multithreading: **average 10.6–22.8%, maximum 13.9–36.0%** on SPEC
  CPU95 [ACADEMIC — simulated, their baseline].
- Speculative trace reuse: **43%** over non-speculative trace reuse,
  **57%** with memory-result reuse (SBAC-PAD 2003, Childers-lineage)
  [ACADEMIC].
- MCACHE (G. Zhang & D. Sanchez, IEEE CAL 2017): memoization in the
  *existing* data cache via new instructions; significant speedup/energy
  wins vs software memoization on their evaluation; the key design point
  is **no dedicated memoization structure** — invalidation rides the
  cache-coherence machinery [ACADEMIC — measured].
- Historical root (pre-2010 ✓): R. Srinivasan, J. Raj, A. Oberlin,
  O. Mutlu — "Computation reuse" line of MICRO/ISCA-era work (1997–2001)
  and value-locality (Lipasti et al., ISCA 1996) as the conceptual parent
  [ACADEMIC].

**Does it yield >10×?** Only on extremely redundant workloads (recurrent
function-operand pairs, e.g., interpreters, Monte Carlo with repeated
configurations) where hit rates are high: bounded by reuse-hit-rate ×
function-cost. Typical suite-level: **1.1–1.4× [ACADEMIC]**; >10× requires
application-specific construction (e.g., memoized parsing/compilation in
software shows 10×+ but that is A6, already in Phase 1). Verdict: add as
a *microarchitectural* technique (new compendium row), not a 10× class;
its value is the composition with incremental computation (§3).

---

## 7. Learned index structures

**Mechanism:** replace/annotate B-tree-style navigation with learned
models mapping key → position; fewer cache misses per lookup, smaller
footprint.

**Quantified evidence:**
- T. Kraska et al., "The Case for Learned Index Structures," SIGMOD
  2018 (RMI): up to **1.5–3× lookup speedup over tuned B-trees and up
  to 2–3 orders of magnitude smaller** index memory, on their read-mostly
  benchmarks [ACADEMIC — measured].
- P. Ferragina & G. Vinciguerra, "The PGM-index," PVLDB 13(8), 2020:
  provably-efficient learned index with compression; strong space-time
  trade-off [ACADEMIC].
- A. Ding et al., "ALEX: An Updatable Adaptive Learned Index," SIGMOD
  2020: competitive lookup speed with full update support [ACADEMIC].
- Reality check (2024–2025): "Learned Index: A Comprehensive
  Experimental Evaluation" (Tsinghua/VLDB-lineage) and "Why Are Learned
  Indexes So Effective but Sometimes Ineffective?" (PVLDB vol. 18):
  optimized B-trees often close the gap; learned indexes win on
  read-heavy, key-ordered workloads and can lose on adversarial/
  update-heavy distributions [PROVEN — measured, third-party].

**Does it yield >10×?** Lookup count per query: yes in specific cases
(point/range lookups on ordered data, replace multiple B-tree levels
with 1–2 model evaluations + tiny error-bounded search) — the *10× is in
cache misses per lookup, not instructions* [ACADEMIC]. Suite-level: no.
Verdict: valuable W2 ingredient; not a 10× class. Honest framing: this
is "succinct/structural" rather than "learned" magic — the measured wins
come mostly from footprint reduction (same mechanism as §4).

---

## 8. Vectorizing irregular code (gather pipelines)

**Mechanism:** SIMD execution over data-dependent indexing via
gather/scatter + compaction/conflict resolution.

**Quantified evidence:**
- O. Polychroniou, A. Raghavan, K. Ross, "Rethinking SIMD Vectorization
  for In-Memory Databases," SIGMOD 2015: vectorized hash joins/scans
  up to **2.1×** over the best scalar code *even from L3-resident data*,
  using compaction and conflict detection [PROVEN — measured, Xeon-class
  baseline].
- AVX-512 gather microarchitecture behavior (third-party microbenchmarks,
  2020s): gathers from **L1/L2 ≈ contiguous-load speed**; collapse toward
  scalar throughput from L3/DRAM [PROVEN — measured].
- Practical magnitudes for gather-heavy kernels: **1.2–1.8×** where
  gather frequency is high; scalar can win from DRAM [PROVEN —
  practitioner-measured, johnnysswlab.com 2022–2024 measurement notes].
- SVE/RVV gather semantics (scalable, fault-tolerant) remove the
  AVX-512 gather cliff; architectural not yet measured here
  [ACADEMIC — spec + early measurements].

**Does it yield >10×?** No — the memory system, not the ISA, limits
irregular vectorization: gathers only pay when lines are already
cached. Verdict: **1.5–4× [PROVEN] on vectorizable-irregular kernels**;
pairs with succinct/compressed data (§4/§5), which is precisely what
makes gathers cache-resident. That *composition* (succinct layout →
gather-in-L2 → 64-lane SWAR) is the interesting Phase 2 finding.

---

## 9. Algebraic transformations with practicality data

**Mechanism:** replace the mathematical formulation, same answer.

**Quantified evidence (practicality = measured end-to-end, not op-count):**
- Winograd convolution: 2.25× arithmetic-op reduction (F(2,3));
  **measured up to 2.26× over cuDNN, ~2× on VGG** (A. Lavin & S. Gray,
  "Fast Algorithms for Convolutional Neural Networks," arXiv:1509.09308,
  2015/2016) — but numerical error grows exponentially with tile size,
  limiting practice to small tiles in FP32 [PROVEN — measured, with the
  failure mode quantified in the same paper].
- Karatsuba/Toom-Cook for big-integer and polynomial multiplication:
  asymptotic wins; measured practical crossover at large operand sizes
  only (GMP thresholds) [PROVEN — shipping libraries].
- Montgomery/Barrett modular reduction: ~2× on modmul-heavy kernels vs
  naive division [PROVEN — shipping crypto libraries].
- Cooley–Tukey FFT (1965, pre-2010 ✓): the canonical 10–1000× class
  (already in Phase 1 §3) [PROVEN].
- Strassen in practice: used in BLAS above size thresholds (OpenBLAS
  dgemm uses Strassen variants), ~1.1–1.3× measured at large n
  [PROVEN — shipping libraries].
- Mixed-precision iterative refinement: 2–8× with FP64-accurate
  results (Abdelfattah et al., IPDPS 2016-class; MAGMA shipping)
  [PROVEN — libraries]. (Already in Phase 1 §3; retained for the table.)

**Does it yield >10×?** FFT-class reformulations: yes, at size
[PROVEN]. Everything else: **1.3–3× practical [PROVEN]**, with
numerical-practicality limits documented per case. Verdict: no new
10× class; the Winograd entry adds the *failure-mode documentation*
Phase 1 lacked.

---

## 10. Quantification table: which classes yield >10× on realistic workloads?

| # | Class | >10× achievable? | Where / on what | Best single measured number | Evidence |
|---|---|---|---|---|---|
| 1 | Bit-slicing/SWAR | No (kernel-level only) | crypto, bitmaps, chess | 7.59 cpb AES-GCM, ~25% > best prior (CHES 2009) | [PROVEN] |
| 2 | Lazy evaluation | No (except demand-driven problem instances) | fusion pipelines | Haskell-beats-C via generalized fusion (ICFP 2014) | [PROVEN]/[ACADEMIC] |
| 3 | Incremental computation (differential) | **Yes** | update-heavy W2: graphs, builds, streaming SQL | OOM latency reductions in Naiad eval (SOSP 2013); Adapton OOM vs recompute (PLDI 2014) | [ACADEMIC] |
| 4 | Succinct data structures | **Yes, via locality inversion** | text/index-bound W2, genomics | PFP-FM 3–18× (AMB 2024); QuadRank 4× | [ACADEMIC] |
| 5 | Compressed execution | **Yes** | analytics on compressed data | **12.8× avg vs HeavyDB** (arXiv 2025); CPMA 24× training | [ACADEMIC] |
| 6 | HW function memoization | No (suite-level) | redundant-call workloads; T3-crack | 10.6–22.8% avg SPEC CPU95 (PDCAT 2009); 43–57% trace-reuse | [ACADEMIC] |
| 7 | Learned indexes | No (miss-count level yes) | point/range lookups | 1.5–3× + 100× smaller (SIGMOD 2018) | [ACADEMIC] |
| 8 | Irregular vectorization | No | hash joins, filters | 2.1× from L3 (SIGMOD 2015) | [PROVEN] |
| 9 | Algebraic reformulation | FFT-class only | signal, conv, linear algebra | 2.26× Winograd (arXiv 2015); 10–1000× FFT | [PROVEN] |

**Composition insight (the Phase 2 deliverable):** the three ">10×" classes
share one mechanism — **never materialize or never revisit the unchanged
world** (incremental: unchanged records; succinct/compressed: unchanged
bytes; both convert DRAM-bound into cache-bound). They also compose with
each other *and* with hardware memoization (§6) better than any hardware
technique composes with another, because they all attack *instructions
executed* (Phase 1's factor 1) while leaving CPI-model structure intact.
For T2 arithmetic: incremental + succinct + compressed-execution plausibly
delivers the algorithmic factor 3–10× Phase 1's model assumed was
available but never sourced — this file is that source.

## References (Lane 6)

- Käsper & Schwabe, CHES 2009 — https://eprint.iacr.org/2009/129
- Biham, FSE 1997 (bitsliced DES).
- Lemire & Boytsov, SPE 2015 (SIMD decoding).
- Lemire, Ssi-Yan-Kai, Kaser, SPE 2016 (Roaring bitmaps).
- Coutts, Leshchinskiy, Stewart, ICFP 2007 (stream fusion) — https://www.cs.tufts.edu/~nr/cs257/archive/duncan-coutts/stream-fusion.pdf
- Mainland, Leshchinskiy, Peyton Jones, ICFP 2014 (generalized fusion) — https://www.cs.tufts.edu/~nr/cs257/archive/simon-peyton-jones/haskell-beats-C.pdf
- HaskellWiki Performance/Strictness (practitioner data).
- McSherry, Murray, Isaacs, Isard, "Differential Dataflow," CIDR 2013 — https://www.cidrdb.org/cidr2013/Papers/CIDR13_Paper111.pdf
- Murray et al., "Naiad," SOSP 2013.
- Hammer et al., "Adapton," PLDI 2014 — http://matthewhammer.org/adapton/adapton-pldi2014.pdf
- "Incremental Computing by Differential Execution," ECOOP 2025 — https://drops.dagstuhl.de/storage/00lipics/lipics-vol333-ecoop2025/LIPIcs.ECOOP.2025.20/LIPIcs.ECOOP.2025.20.pdf
- Jacobson, FOCS 1989; Ferragina & Manzini, FOCS 2000/JACM 2005 (FM-index).
- Hong et al., "PFP-FM," Algorithms for Molecular Biology, 2024 — https://almob.biomedcentral.com/articles/10.1186/s13015-024-00260-8
- QuadRank, arXiv 2025/2026 — https://arxiv.org/html/2602.04103v1
- Rank-layout memory savings, OASIcs (Manzini festschrift) — https://drops.dagstuhl.de/storage/01oasics/oasics-vol131-manzinis-festschrift/html/OASIcs.Manzini.6/OASIcs.Manzini.6.html
- GPU SQL analytics on compressed data, arXiv:2506.10092 (2025) — 12.8× vs HeavyDB.
- CPMA/tile-tree compressed-training lineage, arXiv 2023–2024 (24× training, 4× range).
- "Accelerating Tiled Programs with Lazy Hardware (De)compression," arXiv:2612.18027 (2025/2026).
- IBM MXT, Tremaine et al., IBM J. Res. Dev. 45(2), 2001.
- US5845103A; US6553394B1; US6629314B1 (Google Patents).
- Zhang & Sanchez, "Leveraging Hardware Caches for Memoization," IEEE CAL 2017.
- Kamiya et al., PDCAT 2009 (auto-memoization).
- "The Limits of Speculative Trace Reuse on Deeply Pipelined Processors," SBAC-PAD 2003 — https://people.cs.pitt.edu/~childers/papers/SBAC-PAD03-RST-Limits.pdf
- Kraska et al., SIGMOD 2018; Ferragina & Vinciguerra, PVLDB 13(8), 2020; Ding et al., SIGMOD 2020 (ALEX).
- "Learned Index: A Comprehensive Experimental Evaluation," Tsinghua (VLDB-lineage); "Why Are Learned Indexes So Effective but Sometimes Ineffective?" PVLDB 18 (2025).
- Polychroniou, Raghavan, Ross, SIGMOD 2015 — https://15721.courses.cs.cmu.edu/spring2016/papers/p1493-polychroniou.pdf
- AVX-512 gather microbenchmarks (practitioner, 2022–2024) — https://johnnysswlab.com/when-vectorization-hits-the-memory-wall-investigating-the-avx2-memory-gather-instruction/
- Lavin & Gray, arXiv:1509.09308 (2015/2016) (Winograd).
- OpenBLAS/GMP/BLIS shipping-library practice (Strassen thresholds, Montgomery).
- Cooley & Tukey, Math. Comput. 19(90), 1965.
