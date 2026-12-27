# Phase 4 — Division 6: Cross-Domain Transfers

Techniques from OTHER fields applicable to single-core speed. Assignment mandate:
signal processing, bioinformatics, databases, compilers, physics, graphics,
networking, finance, OR, probability, ML-as-proxy. Baseline for dedup:
`phase4/NOVELTY_DB.md` + `phase3/SYNTHESIS.md` + compendium vols.
Method: 8 successful web searches, citation chains chased into primary sources;
unverifiable threads dropped (§Dropped). Nothing below re-logs a DB entry; where a
thread deepens one, it says so. DB additions listed in §9 for the coordinator to merge
(these were written ONLY to this file per division rules).

---

## D6.1 Physics/numerics: Fast Multipole Method + hierarchical-matrix family as a general direct-interaction replacement

**Mechanism.** Any O(N²) "all-pairs interaction" computation (N-body forces,
pairwise-distance kernels, Green's functions, dense kernel matrices) is replaced by a
hierarchical decomposition: cluster sources, build a tree, and evaluate far-field
interactions cluster-vs-cluster with truncated expansions (FMM), or low-rank-compress
off-diagonal blocks (H-matrices, Bebendorf). Error is controllable by expansion order p;
the direct loop disappears, replaced by O(N) (FMM) or O(N log N) (H-matrix) work with
cache-friendly tree traversal. This is the "representation switch" class of Phase 3 §3,
imported from computational physics.

**Why Phase 1–3 missed it.** The DB logs "asymptotics" and "blocking" generically, and
GraphBLAS as a representation switch, but never the hierarchical-interaction family as a
concrete, measured, software-only class. The campaign's algorithm lanes came from
databases/graphs, not computational physics; FMM papers live in JCP/SISC venues the
lanes never cited.

**Strongest evidence.** Gumerov & Duraiswami, J. Comput. Phys. 227 (2008), single-thread
CPU comparison vs direct summation: 2–11× depending on N and truncation p (speedups
grow with N; crossover above ~10³–10⁴ sources) [MEASURED]. Original Greengard & Rokhlin
JCP 1987 established the O(N) form [ACADEMIC]. H-matrix compression (Bebendorf, HAMB,
2000s) shows the same structure works for non-oscillatory dense problems with measured
assembly/apply wins on CPU [ACADEMIC].

**Single-core compliance.** Fully: FMM is sequential-friendly (tree traversal has decent
locality), all evidence above is single-threaded CPU, software-only, no approximation
beyond a user-set truncation tolerance.

**Cheap falsification.** Take the campaign's existing W2-style workload that computes
pairwise interactions (or a kernel-density / correlation step): implement Barnes-Hut
(q=0.5) or a p=3 FMM in ~300 LOC against the direct loop; if measured speedup at
tolerance 1e-3 is <1.5× on N=10⁵ single-core, drop the class as not matching our
workload profile. Days, one file.

---

## D6.2 Databases: zone maps / min-max metadata pruning as a generic early-discard pattern

**Mechanism.** Maintain per-block (or per-chunk, per-page) min/max metadata for any
monotone-comparable quantity, and evaluate the cheap predicate on metadata before the
expensive per-element work: scan only blocks whose [min,max] interval intersects the
query range. The same shape applies far beyond storage: per-workspace value ranges
before numeric filtering, per-shard key ranges before binary search, per-tile z-ranges
before geometry tests. It is the "organize data so most of it can be skipped in O(1)"
class.

**Why Phase 1–3 missed it.** Memory-lane entries (dead-block, RRIP, Hawkeye) prune at
the *cache* level; this prunes at the *data/logical* level before any cache cost is
incurred. Database lane hits (Phase 2/3) focused on join engineering (E2c batch
probe) and compression, never scan-side metadata pruning.

**Strongest evidence.** IBM BLU Acceleration / DB2 zone maps: production,
in-memory-or-disk, single-node — order-of-magnitude wins reported for
range-restricted queries on sorted-ish data; speedup is selectivity-dependent
(10×+ on selective predicates over well-clustered columns, ~1× on random data)
[MEASURED, production IBM Redbook tips1204]. Snowflake's min-max pruning and Oracle
In-Memory storage indexes are the same mechanism in production [ACADEMIC/INDUSTRIAL].

**Single-core compliance.** Fully: metadata is a tiny sorted array; the pruning step is
a branch over an interval test; no parallelism or hardware assumption.

**Cheap falsification.** On the campaign's W2 hash-join workload, tag each input block
with key min/max and skip blocks outside the probe's join-key histogram range; if
end-to-end gain is <5% (i.e., join-key distribution is too uniform), the transfer
dies for this workload class — but survives for range-scan workloads. Half a day.

---

## D6.3 OR/string-matching: filter-then-verify with prefix/positional filters (PPJoin family) — branch-and-bound bounds as a general speedup class

**Mechanism.** Before any expensive verification (edit distance, Jaccard, full
computation), compute an O(1)-size bound from a cheap partial computation (prefix
lengths under a global token order, positional overlap bounds, monotone partial-cost
lower bounds) and discard the pair/branch. This is branch-and-bound's bounding rule
made generic: any workload with a monotone partial-computation can early-terminate.
Operationally the same pattern as seed-and-extend in genomics and A*-admissible
heuristics in search.

**Why Phase 1–3 missed it.** The DB/red-team lanes evaluated join *data structure*
switches (hash→layout) but never *predicate-side* pruning; the OR lane (branch-and-bound)
appears nowhere in the DB or synthesis. Speculative-execution hardware entries are the
hardware analog; the software predication analog is absent.

**Strongest evidence.** Xiao, Wang & Lin, SIGMOD 2008 (PPJoin/PPJoin+): over the
strongest prior baseline (AllPairs), prefix + positional filters give 2× (PPJoin) and
3× (PPJoin+) end-to-end at similarity threshold 0.8 on DBLP, single-core, with
identical exact output [MEASURED]. Jiang, Li & Luo, PVLDB 7 (2013) experimental
evaluation confirms the filter family dominates across similarity-join variants on
one core [MEASURED].

**Single-core compliance.** Fully: filters are per-pair integer comparisons; no
SIMD/threading assumptions; results bit-identical to the unfiltered baseline (exact,
not approximate — stronger than sketching).

**Cheap falsification.** Add a length/prefix filter in front of the campaign's
existing dedup or near-duplicate workload; if candidate-pair reduction is <5× AND
end-to-end <1.3× (verification dominates), drop for this profile. One day.

---

## D6.4 Graphics: hierarchical-Z software occlusion culling as generic conservative early-discard

**Mechanism.** Rasterize only occluders into a low-res hierarchical depth buffer
(8×8 tiles), then test query geometry against the coarsest mip level where its
bounds are fully behind a tile's max depth — a conservative "is this provably
invisible" test that discards whole batches of downstream work for ~the cost of a
depth compare. Generalizes to any spatially-extended work where "visible/needed"
has a cheap conservative projection (e.g., skipping refinement in empty regions,
pruning simulation volumes with nothing to update).

**Why Phase 1–3 missed it.** Graphics contributed nothing to the campaign lanes
before; the closest DB entries are dead-block prediction (cache-level, statistical)
and branch prediction (control-level). Conservative geometric discard with a
*hierarchy over the discard predicate itself* was never catalogued.

**Strongest evidence.** Munkberg, Clarberg, Hasselgren & Toth, "Masked Software
Occlusion Culling," HPG 2016 + Intel developer release 2017 (public AVX2 code):
3× faster than prior software HiZ while culling 98% of the triangles a
full-resolution depth test would cull [MEASURED]. HiZ itself (Zhang et al.,
EGSR 1997) is the generic ancestor [ACADEMIC].

**Single-core compliance.** Fully: the reference implementation is single-threaded
CPU (AVX2 width only); the mechanism is per-tile branching, not a parallel algorithm.

**Cheap falsification.** Apply HiZ-style coarse visibility to one candidate
non-render workload with spatial extent (e.g., sparse field update: coarse max
over a tile decides whether to descend). If the coarse-pass overhead exceeds
the skipped work on the campaign's test geometry (typically true below ~50%
empty-space), drop. Two days.

---

## D6.5 Signal processing: Winograd minimal filtering (and FFT/overlap-add) as convolution replacement

**Mechanism.** Winograd's minimal filtering algorithms (Shmuel Winograd 1980,
TOCCA-theory lineage) compute small-tile FIR convolution with far fewer
multiplications than direct convolution (e.g., 3×3 stencil, stride 1: 16
multiplies instead of 36, up to 4× arithmetic reduction), paying with extra
adds and a transform step. Overlap-add/overlap-save FFT convolution is the
large-kernel sibling: cost per sample drops from O(K) to O(log K), winning
beyond a kernel-size crossover.

**Why Phase 1–3 missed it.** The compiler/software lanes covered
auto-vectorization and polyhedral scheduling — i.e., *how* the direct
convolution runs — but never *complexity-reducing algebraic reformulations* of
the kernel itself. The nearest DB entry is "mixed precision+refinement"
(different mechanism: fewer bits, not fewer multiplies).

**Strongest evidence.** Lavin & Gray, CVPR 2016 / arXiv:1509.09308: up to 4×
arithmetic reduction for 3×3 conv, with end-to-end layer speedups measured
(predominantly GPU-measured; CPU stencil convolution crossovers for
FFT/Winograd are textbook [ACADEMIC→MEASURED boundary]). Winograd is shipped
in oneDNN/MKL-DNN CPU inference for f=2,3 tiles — production CPU use exists
but public single-core speedup numbers are thin [ACADEMIC].

**Single-core compliance.** Fully: pure algebra; no threading; CPU library
support confirms portability. Caveat: wins shrink when the stencil is large
relative to tile or data layout is against the transform.

**Cheap falsification.** Take the campaign's densest 3×3-stencil update loop;
implement Winograd f=2 (a day of work, ~100 LOC, exact in rational arithmetic
up to float error). If measured single-core gain <1.3× end-to-end (add/transform
overhead dominating memory-bound loops — plausible, since the campaign's
workloads are W2 memory-bound where multiply-count is not the binding
constraint), drop. This is the most likely-to-fail entry on the list, which is
itself useful (it marks the W2 memory-bound wall's indifference to FLOP-count).

---

## D6.6 Networking/kernel interface: syscall batching + zero-copy rings (io_uring pattern) for the CPU–memory–I/O boundary

**Mechanism.** The kernel-transition (syscall) is a serialized, pipeline-flushing
boundary analogous to the TLB-miss/interrupt costs Phase 3 studied. Batching N
operations behind one submit (io_uring SQ/CQ rings), plus shared-memory
zero-copy handoff, amortizes the transition to ~40 cycles/IO from ~300
cycles/IO. This is DPDK/DPDK-lineage batching logic applied below the network
layer to any I/O-bound single core.

**Why Phase 1–3 missed it.** Phase 3's batching discovery (E2c/E2d: batched
probe forms, batch recovery growing with latency) was *intra-process*
user-space batching. The kernel-boundary amortization variant — and its
measured numbers — never entered the DB. The mechanism identity with E2d
(transition cost amortized across batch, gains grow with boundary latency)
should be logged as a *confirmation from an independent field*, not a new
multiplier: per Phase 3 rules, do not multiply batching effects.

**Strongest evidence.** io_uring microbenchmarks: ~300→~40 cycles per
submission at batch 16 (5–6× per-IO syscall-cost reduction) [MEASURED];
single io_uring thread reaches ~247K IOPS where depth-1 sync I/O needs ~64
threads for the same throughput (Axboe's liburing test suite; io_uring
storage studies, arXiv 2512.04859 and Oracle production report arXiv
2609.22781: 3.4–3.5× vs libaio with batching) [MEASURED, but note libaio
baseline embeds a weaker interface].

**Single-core compliance.** Fully — the entire point: one thread saturating a
device; software-only; kernel 5.1+.

**Cheap falsification.** Convert one syscall-heavy campaign utility path
(e.g., trace/log write, file-join input) to batched io_uring with same sinks;
if wall-clock gain <1.2× at depth 16, the workload is not
transition-bound. One day, `liburing`-only.

---

## D6.7 Finance/stream processing: two-stack sliding-window aggregation — O(1) amortized recompute instead of O(N) window recompute

**Mechanism.** Decompose a FIFO window into two monotone partial-aggregate
stacks (reversed-front, linear-back); every element is aggregated into a
partial exactly once, evictions pop; window aggregate = combine of two
partials. Amortized O(1) per element, replacing the naive O(N)-per-tick
rescan (or the O(log N) tree). This is the debit-credit incremental-maintenance
trick generalized to any associative-and-invertible aggregate (sum, max with
monotone stack, count, moments) — the software analog of the DB's
incremental/memoization pillar, at *window* granularity.

**Why Phase 1–3 missed it.** The DB's "differential dataflow/Adapton/incremental"
entry is about *changing data*; this is about *sliding extents* — eviction, not
mutation. Finance/CEP venues (DEBS) were never cited in any lane.

**Strongest evidence.** Tangwongsan, Hirzel & Kang, PVLDB 12 (2019)
(DABA/FiBA lineage; Traub et al. IBM RC25574 2015): worst-case/amortized O(1)
SWAG with measured throughput above O(log n) augmented-tree baselines on one
core [MEASURED]; original two-stack algorithm folklore→Traub 2015 [ACADEMIC].

**Single-core compliance.** Fully: two arrays + two partials; branch-light;
no concurrency needed.

**Cheap falsification.** Any campaign aggregation loop over a sliding window
(rolling stats in the benchmark harness itself, moving averages in the
measurement pipeline): if window size is ≤64, cache effects make naive recompute
faster — the transfer only lives above ~10³-element windows. Half a day.

---

## D6.8 Compilers: abstract-interpretation range analysis → proven-eliminable guard checks (RCE) as a measured precompute-the-loop class

**Mechanism.** Use interval/range abstract interpretation over induction
variables to *prove* per-iteration index ranges at compile time, eliminating
bounds/guard checks and enabling downstream loop optimizations — the compiler
*precomputes the loop's behavior* so the running program does less per
iteration. This is the assigned "abstract interpretation to precompute loop
behavior" thread, with a concrete measured instance (Range Check Elimination).

**Why Phase 1–3 missed it.** The compiler lanes catalogued PGO/LTO/BOLT
(profile- and binary-level) and polyhedral/Polly (scheduling transforms) but
not *abstract-interpretation-driven guard elimination* — a static-proof class
with its own measured wins, distinct from profiling.

**Strongest evidence.** Würthinger, Wimmer & Mössenböck, PPPJ 2007 (array
bounds-check elimination in the HotSpot client compiler) [ACADEMIC];
Red Hat/OpenJDK RCE engineering: SciMark mean ~40% speedup, individual
benchmarks up to ~2× (99% of checks eliminated; FFT/SMM/mpegaudio
1.1–1.5×) [MEASURED]. Multiplier is modest — but it *enables* the SIMD/
layout classes already in the portfolio, so its honest pricing is partly
as an enabler, not a standalone.

**Single-core compliance.** Fully: static analysis at compile time;
runtime behavior identical except removed checks (deopt on the fallback
path remains available).

**Cheap falsification.** Compile one W2-class inner loop with/without RCE
under a managed runtime (or replicate the check manually in C as an A/B
`#pragma`-guarded pair): if removing checks gains <3% on the
already-unrolled C baseline (checks are a small fraction of a well-written
tight loop), the class is JVM/managed-world-only — log it as such. Half a day.

---

## D6.9 Probability/ML-as-proxy: neural surrogates replacing simulation steps — the honest single-core version

**Mechanism.** Replace an expensive, well-validated deterministic simulation
step with a trained predictor whose CPU inference is orders of magnitude
cheaper; correctness becomes a tolerance question, not an invariant.

**Why Phase 1–3 missed it.** No lane covered learned approximation; the DB's
negative list rejects value prediction (hardware) but nothing covers
learned *algorithmic* surrogates, where the trade is output-tolerance-for-
speed with far larger multiples.

**Strongest evidence.** Xu, Wang & Dowling (arXiv:1906.01510 / Frontiers in
Big Data 2019), oil-reservoir proxies: smallest model 2,343× over the OPM
simulator **on one CPU core** (10 s → milliseconds) [MEASURED]. Battery
single-particle-model PINN: 551 ms → 56 ms, ~10×, CPU [MEASURED]
(arXiv:2601.01466). Caveats are structural: outputs are within a tolerance,
not identical; training cost is up-front; generalization is
distribution-bound. Sits in the same honesty tier as the campaign's
"sketching" entry (approximate-but-bounded), not with exact-speed classes.

**Single-core compliance.** Yes for inference (the headline numbers above are
explicitly 1-core CPU); software-only.

**Cheap falsification.** Pick the campaign's most expensive *verifiable*
step (e.g., the sink-check simulation in E2f): train a 2-layer MLP on
2,000 (input,output) pairs; if test-set relative error can't be held under
the sink's existing tolerance at ≥10× step speedup single-core, drop.
One day; scikit-learn suffices.

---

## D6.10 Bioinformatics: minimizer/winnowing sketches — deepens DB "sketching"; BWT/FM-index-as-hash-join-replacement thread judged UNPROVEN (see §Dropped)

**Mechanism (kept part).** Minimizers (Schleimer, Wilkerson & Aiken, SIGMOD
2003; Roberts et al. 2004) pick, via a global hash order, the minimum of every
w-sized window — a deterministic, order-consistent subsample (~1/w density)
that guarantees equal windows pick equal representatives. Used as
filter-then-verify and as dedup key for streams. Marçais et al., Bioinformatics
2017 (ISMB) showed lexicographic ordering causes pathological bucket balance and
fixed it with universal hitting sets [MEASURED].

**Why Phase 1–3 missed it.** The DB's "sketching" entry is cardinality/Monte-Carlo
flavored (HLL-class); minimizers are *deterministic, position-consistent* window
sketches — a different guarantee (same key always maps to same representative)
that HLL cannot give. Cross-domain import from genomics, which no lane cited.

**Strongest evidence.** Marçais et al. 2017 (bucket-balance measurements);
Minirmd read-dedup via shared minimizers, faster and lighter than
exact-dedup baselines [MEASURED]; Zheng, Marçais & Kingsford, J. Comput.
Biol. 2023 tutorial [ACADEMIC].

**Single-core compliance.** Fully (streaming, sequential, hash-order only).

**Cheap falsification.** Apply w=16 minimizer pre-clustering to the campaign's
near-duplicate workload before exact verification (composes with D6.3's
PPJoin filters); if end-to-end <1.3× over PPJoin alone, fold into D6.3 and
log no separate entry. Half a day.

---

## D6.11 Physics: multigrid as a general solver replacement — narrow but real, with a crisp when-it-wins predicate

**Mechanism.** Replace direct/factorization solves of large sparse elliptic
systems with a hierarchy-of-grids relaxation: error components of wavelength
~h damp fast on the ~h grid, so coarser levels remove smooth error cheaply —
O(N) total work vs O(N^1.5)–O(N²) storage/factorization for direct solves.

**Why Phase 1–3 missed it.** "When does multigrid beat direct" was an explicit
assignment hunt item; no lane covered numerical linear algebra. Phase 3's
algorithmic classes are data-systems-centric.

**Strongest evidence.** COMSOL user-conference benchmark (Joppich): on large
3D problems multigrid finished in 4 iterations while the direct solve
(MUMPS) exceeded 27 minutes / 43.8 GB before cancellation [MEASURED, single
study]; classical theory fixes the boundary: direct wins for small/dense/
ill-conditioned/anisotropic systems, multigrid wins for large sparse
well-structured elliptic problems [ACADEMIC].

**Single-core compliance.** Fully (smoothers are sequential sweeps);
the cited comparisons are timing-based, not parallel-speedup claims.

**Cheap falsification.** The predicate itself is the falsification: multigrid
is only a T2 candidate where the program solves large sparse elliptic systems
repeatedly. If the T2 workload suite contains zero such systems, log the
class as out-of-scope for the portfolio rather than falsified. A one-hour
grep of workload kernels settles scope. [SCOPE-CHECK, no benchmark needed]

---

## Dropped threads (unverifiable or already-catalogued)

- **BWT/FM-index replacing hash joins / hash dedup** (assignment bioinformatics
  item): found no measured evidence of FM-index *beating* hash-based joins in
  memory-resident, non-string workloads; FM-index wins are compression/scan
  regimes (ropeBWT2, Bowtie/BWA lineage) whose baseline inefficiency embeds
  the win. No defensible single-core multi on our workload classes → dropped
  rather than logged. Revisit only if a compressed-execution × FM-index
  composition experiment ever runs.
- **Overlap-add FFT convolution in "unexpected places" beyond D6.5**: found
  claims (stream joins, DB pattern matching) but no clean measured single-core
  multi independent of the kernel-size crossover already covered by D6.5.
- **Adaptive query execution (assignment databases item)**: it is a
  *multi-query runtime re-planning* pattern; single-core equivalents reduce
  to counter-based re-specialization already catalogued under JIT
  specialization / PGO in the DB → skipped as duplicate.
- **Bloom-join** (assignment databases item): same mechanism family as the
  DB's sketching + semi-join reduction; a faithful cross-transfer to the
  campaign's hash-join workload is exactly the E2c/E2f batch-probe territory
  already measured → skipped as duplicate (note the family resemblance in
  the DB entry, not a new one).
- **Event-driven MD**: explicitly already in DB ("event-driven/RESPA") → not re-logged.

## §9 Coordinator merge-list for NOVELTY_DB.md "New entries (Phase 4)"

One-line forms, ready to paste by the phase coordinator (I did not edit NOVELTY_DB.md
per division write-only rules):

- FMM/H-matrices: O(N) replace-all-pairs class, 2–11× single-thread CPU vs direct (Gumerov & Duraiswami JCP'08); exact within truncation tolerance.
- Zone maps/min-max pruning: data-level metadata early-discard, order-of-magnitude on selective scans (IBM BLU zone maps); ~1× on uniform data.
- PPJoin prefix/positional filters: exact filter-then-verify bounds, 2–3× over AllPairs (Xiao et al. SIGMOD'08); composes with D6.10.
- Software HiZ occlusion culling: conservative geometric early-discard via hierarchical depth (Munkberg et al. HPG'16, 3× over prior HiZ, 98% cull parity).
- Winograd minimal filtering: ≤4× arithmetic reduction for small stencils (Lavin & Gray CVPR'16); likely dies on memory-bound W2 (cheap falsification pending).
- io_uring syscall batching: 5–6× per-IO transition-cost amortization, ~247K IOPS/thread; confirms Phase 3 E2d mechanism from the kernel boundary, do NOT multiply with E2d.
- Two-stack SWAG: amortized O(1) sliding-window aggregation (Traub'15/Tangwongsan PVLDB'12); wins only for windows ≥~10³.
- RCE via range abstract interpretation: 40% SciMark mean, ≤2× (Würthinger PPPJ'07, OpenJDK); enabler class.
- Neural surrogates: up to 2,343× single-CPU vs simulator step (Xu et al. 2019); approximate-tier, tolerance-bound.
- Minimizers: deterministic window-consistent sketching (Schleimer'03, Marçais'17); deepens "sketching" entry.
- Multigrid: O(N) sparse-elliptic solves; out-of-scope unless T2 suite has such systems.
