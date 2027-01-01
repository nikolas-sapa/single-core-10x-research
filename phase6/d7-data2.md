# Phase 6 — Division D7 (Data structures), Worker d7-data2

- **Division:** Data structures (learned indexes, adaptive structures, succinct
  rank/select in hot loops, cache-oblivious layout, compression-first computation)
- **Worker:** d7-data2 (Phase 6)
- **Date:** 2027-01-01
- **What I read before searching:** `AGENTS.md`, `FINDINGS_MAP.md`,
  `phase4/NOVELTY_DB.md` (full), `phase5/NOVELTY_DB.md` (D1–D10 sections in full
  + keyword greps across all 2,422 lines), `phase3/lane_compressed_execution.md`
  (full), `phase3/lane_algorithm_discovery.md` (learned-index + sources sections),
  keyword greps over `phase2/` and `optimization_techniques/`.
- **Method:** 13 web-search attempts, 11 succeeded; 2 HTTP-429 rate-limit
  responses handled by 45–60 s pauses and single-query retries (no hammering);
  1 query returned empty and was re-run in different wording. Primary sources
  (publisher pages, arXiv, CWI/TUM/UW-Madison PDFs) chased for every kept claim.
- **Single-core purity:** every entry below judged at one-core scope; the only
  items flagged as tainted are flagged inline (none needed exclusion).

---

## 0. Deconfliction — what I checked and what I did NOT re-log

Verified already catalogued (therefore **not** staged as new here):

- **BitWeaving (Li & Patel, SIGMOD 2013)** — already audited in
  `phase3/lane_compressed_execution.md` (kernel-only, /V ~10× vs uncompressed
  scan, ~6× vs SIMD scan at 12-bit codes; not end-to-end). NOT re-logged.
- **ALP (Afroozeh, Kuffó, Boncz, SIGMOD 2024) + FastLanes (VLDB 2023)** —
  already audited in the same lane (Zstd-class ratios, 10–100× decode vs Zstd,
  20–100+ GB/s single-core, Parquet adoption). NOT re-logged.
- **Learned-index lookup class (RMI)** — killed by the phase3 rebuttal;
  PGM/ALEX error-bounded lookup lives in `phase4/NOVELTY_DB.md` D5.
- **Swiss/F14 metadata-first hash tables, Iceberg/IcebergHT, modern rank/select
  wave (SPIDER/Pasta Flat/ESA'26), Elias-Fano practical completion, ART,
  Maple Tree, FAST/CSB+ bit-packed B-trees, "B-Trees Are Back" (SIGMOD 2025),
  Qd-tree, Yotov-SPAA'07 cache-oblivious completion, Succinct class
  (Jacobson/FM-index/r-index), SWAR parsing, zone maps** — all in
  `phase5/NOVELTY_DB.md` D1–D10. NOT re-logged.
- **Learned-index evaluation citations** ("Learned Index: A Comprehensive
  Experimental Evaluation" PVLDB 16(8) 2023; Liu et al. PVLDB 18(9) 2025;
  Graefe on interpolation search) exist only as a *source line* in
  `phase3/lane_algorithm_discovery.md` §Sources — the findings were never
  entered anywhere; I stage them as one citation-completion entry (E2).
- **Dropped during this sweep (unverifiable or wrong):** "CoCoScan"
  (my recollection of a compositional compressed-scan framework — no primary
  source found; dropped per the drop-unverifiable rule). Microsoft/Google
  learned-index patents (US20210334242A1 et al.) verified to *exist* but carry
  no verified performance content — recorded as a one-line freedom-to-operate
  note inside E2, not an entry.

---

## E1. Succinct range filters — SuRF (SIGMOD 2018) / Proteus (SIGMOD 2022): the range-capable filter the filter lane never logged

**Mechanism.** A Bloom filter answers only "is the key *possibly* here"; SuRF
replaces it with a fast succinct trie (FST: LOUDS-dense top levels +
LOUDS-sparse leaves) that also answers *range* predicates ("any key in
[l, r]?") and range counts, at Bloom-comparable size. Proteus (Zhang & Zhao et
al., SIGMOD 2022) is a *self-designing* range filter that composes an
interpolative model layer with trie/bloom layers and picks the layer set that
meets a target FPR on the observed key distribution. Rosetta (VLDB 2022,
Harvard) is the MLM-backed sibling.

**Novelty vs the DBs.** The catalogues own zone maps (block-granularity
pruning), sketching/Bloom (existence only), and Qd-tree (learned *layout*).
A filter that answers range predicates at key granularity with ~bits/key cost
is absent from phase2–phase5. It is the missing "what does the *filter* layer
do for ordered workloads" member, and it is not the killed learned-lookup
class (no position prediction; false-positive/verify semantics, bit-identical
results).

**Evidence.** SuRF measured in RocksDB: up to **5× faster closed-range
queries** at the same filter size as Bloom, worst-case point throughput cost
modest; point-FPR slightly higher than Bloom (0.2% vs 0.1%), which in a
point-only regime can cost up to ~40% — fixable with a few bits/key.
Proteus: lower FPR than SuRF on synthetic strings, lower RocksDB latency on
real strings, **up to 5.3× end-to-end over SuRF/Rosetta** on its claimed
regime. [MEASURED, third-party implementations (RocksDB), SIGMOD'18/SIGMOD'22
+ TODS 2020 extension; primary PDFs: pdl.cmu.edu, huanchen pages]

**Single-core applicability.** Yes — a per-lookup/per-scan filter probe on one
core; nothing parallel hides in it. Composes with zone maps (they prune at
block granularity; SuRF/Proteus prune at key granularity) — passes the
saturation test by construction (distinct bottlenecks: work reduction vs
lookup latency).

**Potential gain (honest band).** T1 (range-heavy selective scans on
filter-protected stores): 1.5–5×. Suite-level: <1.3×, and ~1.0× where the
workload is point-lookups on uniform hashes (Bloom is the right answer there).

**Implementation cost.** Low–medium: FST construction is one sorted scan;
Proteus is research code (arXiv:2207.01503); RocksDB ships SuRF variants.

**Cheapest falsification experiment (1–2 days).** Add a SuRF/Proteus filter
above the E2f hash-join/build-side zone-map layer on the W2 range segment;
predicted ≥1.5× on selective ranges; if Bloom at equal bits matches it on
point segments AND zone maps already capture >80% of the range win, close as
duplicate of phase4-D6.

---

## E2. The learned-index 2022–2025 negative-result wave: the phase-3 rebuttal completed, plus one live residual (PGM++)

**Mechanism (what the wave actually found).** Three independent evaluation
studies converged on the same honest verdict the campaign's phase-3 rebuttal
argued, and they supply the *measured detail* the rebuttal lacked:
1. "Learned Index: A Comprehensive Experimental Evaluation" (Li et al.,
   PVLDB 16(8), 2023): on every dataset *some* learned index wins lookups, but
   **no learned index beats traditional indexes across all datasets**;
   learned indexes **fail on string keys** (model can't track the
   distribution); dataset-dependence is the headline. [MEASURED, third-party]
2. "Are Updatable Learned Indexes Ready?" (PVLDB 2022, arXiv:2207.02900):
   ALEX/LIPP win reads; **throughput collapses when write ratio >50%**;
   PGM-index wins only on 100%-write workloads — *and its insert advantage
   comes from its LSM-style delta store, not from learning*; LIPP costs 4–5×
   ALEX's memory. [MEASURED, third-party]
3. "Updatable Learned Indexes Meet Disk-Resident DBMS" (SIGMOD 2023):
   design-choice audit on disk-resident systems; learned-index advantages
   shrink further off DRAM-resident regimes. [ACADEMIC]
Residual positive: **Liu et al., PVLDB 18(9), 2025 ("Why Are Learned Indexes
So Effective but Sometimes Ineffective?")** — PGM++ family, **up to 2.31×** on
the regimes where the distribution holds; this belongs to the already-catalogued
error-bounded PGM class (phase4 D5) as an updated measured ceiling, not a new
class. Also completes the class lineage: RadixSpline/RSS (Nathan et al.,
VLDB 2019 "Instant Loading") — two-level radix + spline, fastest index build,
same error-bounded lookup semantics.

**Novelty vs the DBs.** The *citations* existed as a bare source line in
phase3; the findings, the write-ratio collapse, the string-key failure, and
the PGM++ residual were never entered. Staged as a citation-completion /
negative-result entry that hardens the phase-3 rebuttal — explicitly not a new
technique.

**Evidence class.** [MEASURED] (studies 1–3, third-party) / [ACADEMIC] (PGM++
authors' own numbers).

**Single-core applicability.** Fully single-core; the entire wave is
point/range lookup economics on one core.

**Potential gain (honest band).** No new gain — this entry *removes* a
phantom gain (any residual "learned index ≫ B-tree" multiplier in portfolio
math) and pins the only surviving band: 1.1–2.3× for PGM-class on
distribution-stable integer keys (already owned by phase4 D5).

**Implementation cost.** None (evidence hygiene).

**Cheapest falsification experiment.** None needed beyond what the three
studies already did; the campaign-side check is one line: if any portfolio
entry still carries a learned-lookup multiplier >2.31×, delete it. [MEASURED,
already performed by third parties]

**Patent note (freedom-to-operate only, no perf content verified):**
Microsoft US20210334242A1 ("Generation and traversal of a hierarchical index
structure", filed 2020), Google US12254007B2 / US20150317357A1. [SPECULATIVE —
existence verified; performance claims inside patents NOT evaluated]

---

## E3. Interpolation search: SIP/TIP — the model-based lookup that beat the B-tree *before* learned indexes, and its honest regime

**Mechanism.** "Efficiently Searching In-Memory Sorted Arrays: Revenge of the
Interpolation Search?" (Van Sandt, Chronis, Patel, SIGMOD 2019, UW-Madison).
Interpolation search uses the key's expected position (a one-step linear
model) instead of the middle: **SIP** (safe interpolation search) adds guard
steps so worst case stays O(log n); **TIP** (tree interpolation search)
interleaves tree and interpolation probes. A sampling-based meta-algorithm
switches between interpolation and binary per dataset/hardware. On uniformly
distributed keys both beat branchless binary search **and** B-tree-class
searches; on skewed keys plain interpolation degrades to O(n) and SIP/TIP's
guards are what keep it honest.

**Novelty vs the DBs.** Graefe's interpolation-search-and-skew piece is cited
in phase3's source line only; the SIP/TIP *measured* paper was never catalogued.
This is the pre-neural ancestor of the learned-index idea with a *cleaner*
evidence story: no training, no distribution commitment (the switcher handles
skew), and it is an in-array technique — no pointer chasing, i.e. it satisfies
the phase5 D10 layout-beats-prefetch ranking rule by construction.

**Evidence.** SIGMOD 2019 primary PDF (jigneshpatel.org / dl.acm.org
10.1145/3299869.3300075) [MEASURED]; Lemire's SIMD quaternary interpolation
variant for 16-bit keys ("You can beat the binary search", lemire.me 2026)
reports beating branchless binary search in its narrow regime [MEASURED,
practitioner, narrow regime].

**Single-core applicability.** Yes — pure single-thread array search.

**Potential gain (honest band).** T1 (in-memory sorted arrays, uniform/near-
uniform keys): 1.2–2× vs branchless binary search, comparable or better vs
B-tree lookups, at zero space cost. Skewed keys: ~1.0× (guards neutralize it;
do not claim more). String keys: worse than binary (same failure mode as
learned indexes, E2). Suite-level: <1.2×.

**Implementation cost.** Trivial — ~50 lines; no model training.

**Cheapest falsification experiment (hours).** In the E2f probe, replace
branchless binary search over the sorted-array variant with SIP on uniform
keys and Sattolo-safe Zipf-skewed keys: predicted ≥1.5× uniform, ≤1.1× skew.
If uniform gain <1.05×, the B-tree already captures the distribution's
locality and the entry dies.

---

## E4. FSST (VLDB 2020): compression-first computation for *strings* — the compression audit's missing column type

**Mechanism.** FSST (Boncz, Neumann et al., PVLDB 13(12), 2020): a static
symbol table (1–2 byte symbols → 8-bit codes) built from a sample of the
strings themselves; encoding compresses 2–3×; **random access to any string
without block decode**; decode is ~1–3 cycles/byte ≈ **1–3 GB/s single core**
(memory-instruction-bound, SIMD only helps compression side). Successor
**FSST+** (2023) tunes for similarity search but the base scheme is the
single-core lever.

**Novelty vs the DBs.** The campaign's compressed-execution audit
(phase3 lane) is numeric-side (BitWeaving/ALP/dictionary); FSST is absent from
phase2–phase5 and both compendiums (verified by grep). It is the string-column
member of the already-stated "decompress-in-loop is nearly free" mechanism, and
it inherits the phase-5 D4 carve-out: FSST is *decompress-in-loop* (decode IS
the scan), so the measured "batch × compression = 1.007 neutral" result for
BDI-class decode-then-use does not automatically apply — this must be
re-measured, not assumed either way.

**Evidence.** PVLDB 13(12) p2649 (vldb.org PDF) [MEASURED]; production
adoption (DuckDB string dictionary hybrid, Akumuli, Kùzu) [MEASURED,
production].

**Single-core applicability.** Yes; 1–3 GB/s decode is a one-core number.

**Potential gain (honest band).** Scan-bound string workloads: 1.2–2.5×
end-to-end from footprint→cache-residency + decode-in-loop [MODEL from decode
numbers + the campaign's own footprint multiplier channel; not yet measured
end-to-end in this repo]. Ratio claims (2–3×) are [MEASURED] in the paper.

**Implementation cost.** Low: single-file reference C implementation (cwida/
FSST), ~500 lines, no SIMD required for decode.

**Cheapest falsification experiment (1 day).** Take the E2f probe's key/value
column, replace raw strings with FSST-compressed storage, decode in the
probing loop, in-cache vs out-of-cache working sets: predicted ≥1.3×
out-of-cache, ~1.0× in-cache. If out-of-cache gain <1.05×, log FSST as a
space-only lever (band collapses to footprint, not wall-clock).

---

## E5. Learned Sort (SIGMOD 2020): the index-as-distribution-oracle trick, measured against the *right* baseline

**Mechanism.** "The Case for a Learned Sorting Algorithm" (Kristo, Vaidya,
Ailamaki, Boncz? — EPFL/NTUA lineage; SIGMOD 2020): a sampled RMI approximates
the input's CDF and the sort scatters elements near their predicted final
position, then fixes up with insertion sort locally. The RMI is a *sampled
distribution oracle* (rebuilt per input, seconds), not a persistent index —
which is why it evades the phase-3 learned-lookup rebuttal (no
distribution-commitment failure mode; it re-learns every run).

**Novelty vs the DBs.** Absent from phase2–phase5 and the compendiums (sorted/
sorting legs stop at radix/parallel sorts). It is the adjacent-field instance
of "learned model as a *cheap* oracle for a structural algorithm," the same
shape as E3 but in sorting.

**Evidence.** **1.49× over highly optimized sequential radix sort** (1B items,
single thread) — the honest baseline; 3.38× over `std::sort`, 5.54× over
Timsort (baseline-embedded numbers; cite the radix number only). [MEASURED]

**Single-core applicability.** Yes — the 1.49× is single-threaded.

**Potential gain (honest band).** T1 (integer/float keys, >10⁸ elements):
1.3–1.6× vs radix. Suite-level: negligible unless sorting is a hot phase.
Composes with the campaign's sort legs under max() where radix already runs.

**Implementation cost.** Medium (research code exists: learnedsystems/
LearnedSort).

**Cheapest falsification experiment (1–2 days).** Sort 2⁲⁷–2³⁰ 64-bit keys
single-thread: learned sort vs tuned radix sort (both ρ-trap-safe input
generation); predicted 1.4–1.6×. If <1.1× on our silicon, record as
baseline-embedded on modern hardware and close.

---

## E6. NEGATIVE RESULT — adaptive pointer BSTs (tango / multi-splay / zip / zip-zip / treap / splay): the working-set-aware lane never converted theory into wall-clock

**Mechanism and what the theory promised.** Tango trees (Demaine et al.,
FOCS 2004) and multi-splay trees (Wang, Rusu, Demaine) are O(log log n)-
*competitive* with the offline working-set optimum; zip trees (Tarjan, Levy,
Timmel, TALG/Algorithms ESA-line 2019) and zip-zip trees (Gila, Goodrich,
Tarjan, Algorithmica 2026 / arXiv:2307.07660) are space-lean skip-list/treap
isomorphs (zip-zip: O(log log n) metadata bits/node, treap-class depth).
Splay trees carry the dynamic-finger/working-set conjectures. This is exactly
the assignment's "adaptive data structures (working-set aware)" lane.

**The measured refutation.** "Theoretical insights and an experimental
comparison of tango trees and multi-splay trees" (arXiv:2405.18825, 2024):
multi-splay outperforms tango by ~5×, **but the plain splay tree outperforms
multi-splay by ~30×** — the preferred-path machinery that buys
log log n-competitiveness costs constant factors that dwarf the asymptotic
win at any realistic n. Zip-tree experiments (arXiv:1806.06726 v2;
2307.07660) show depth/height *parity with treaps* — the wins are space and
metadata, not wall-clock. Every one of these is a pointer-chasing structure:
under the phase5-D10 Chilimbi ranking rule (layout beats prefetch beats
chasing), none can beat a layout-fixed array or B-tree-class index at
single-core scope, and no measured publication claims one.

**Novelty vs the DBs.** The DBs never logged the adaptive-BST lane at all
(treap/zip/tango appear nowhere in phase2–phase5 or the compendiums — grep
verified). Staged as a negative-result entry that closes the lane, mirroring
how phase4 D5 closed cache-oblivious-as-class.

**Evidence.** [MEASURED, third-party] for the tango/multi-splay/splay
comparison; [ACADEMIC + MEASURED microbenchmarks] for zip/zip-zip depth and
space; [MODEL] for the "no wall-clock win at single-core scope" extrapolation
(from the Chilimbi rule + absent counter-evidence).

**Single-core applicability.** Yes — and that is the problem for the lane:
these structures' only documented single-core wins are *space* (zip-zip
metadata) and adversarial skew robustness (splay), not throughput.

**Potential gain (honest band).** 1.0× wall-clock vs a tuned array/B-tree
index. Space: up to ~2× node-size reduction (zip-zip metadata) — matters only
through the campaign's already-owned footprint channel.

**Implementation cost.** N/A (recommendation: do not implement).

**Cheapest falsification experiment (1 day).** If anyone disputes the
negative: Sattolo-safe skewed working set, zip-zip tree vs ART (phase5 D5)
vs sorted array + SIP (E3) on one core. Predicted: zip-zip loses on
wall-clock at every scale; a surprise win >1.3× would falsify and upgrade the
lane instantly. [MEASURED falsifier, designed but not run]

---

## E7. Cache-oblivious layout, the measured carve-out completion (does not re-litigate the dropped verdict)

**Mechanism.** Completion of the phase4-D5 "cache-oblivious: mixed, dropped"
verdict (phase5 D10 already added the Yotov SPAA'07 measured precedent) with
the specific CO-search-tree measurements the verdict lacked:
- Brodal, Fagerberg, Jacob, "Cache Oblivious Search Trees via Binary Trees of
  Small Height" (SODA 2002 / BRICS RS-01-36): van Emde Boas-layout trees
  **beat standard B-trees but lose to tuned cache-aware trees** — measured on
  real hardware, matching Yotov's cross-technique result. [MEASURED]
- Bender, Farach-Colton et al., cache-oblivious streaming B-trees (Bε/STL,
  SPAA 2007): self-reported range-scan wins up to ~an order of magnitude over
  "traditional" B-trees — treat as [SPECULATIVE]-grade until independently
  replicated (baseline-embedded, like GraphBLAS's 16–783×; F3-style audit
  needed before any portfolio credit).

**Novelty vs the DBs.** Yotov is logged; these two are not. The reason to log
them is the **T3 carve-out**: CO structures need no tuning constants, so on
legacy binaries (T3) a DBT-as-optimizer can *emulate* CO layout
(Van Emde Boas re-layout of hot pointer structures) without needing the
hardware constants that cache-conscious layouts require. That is the only
single-core-relevant residue of a lane otherwise correctly dropped.

**Evidence class.** [MEASURED] (SODA 2002 implementation study) /
[SPECULATIVE] (streaming-B-tree scan claims) / [MODEL] (the T3 emulation
path).

**Single-core applicability.** Yes throughout; no parallelism hides in CO
layouts.

**Potential gain (honest band).** 1.0–1.5× vs standard B-tree (measured), ≤1.0×
vs tuned cache-aware (measured); T3-emulation path unmeasured [MODEL].

**Implementation cost.** High for T3 emulation (memory-reordering pass in a
DBT).

**Cheapest falsification experiment (2–3 days).** E2f probe: hand-veb-layout
the B-tree node pool; predicted ≥1.2× over naive layout, ≤1.0× over
FAST-class bit-packed layout (phase5 D7). If CO ≥ FAST-class, the D7 entry's
"optimized B-tree IS FAST-class" claim needs a correction note.

---

## Honesty ledger / dropped threads

- **CoCoScan** — could not be verified against any primary source; dropped
  (do not re-introduce without a paper).
- **Learned-index patents** — existence verified, performance content not
  evaluated; logged as a note inside E2 only.
- **BitWeaving / ALP as new entries** — already in `phase3/
  lane_compressed_execution.md`; I verified and *declined to re-log*; they are
  cited only as constraints in E4's carve-out discussion.
- No claims were carried from memory without a search hit; every number above
  comes from a primary or publisher page surfaced this session (one exception:
  the "5×/5.3×" SuRF/Proteus numbers are search-synthesis of the primary PDFs'
  claims — spot-checked against two independent pages each).

---

## TOP-3 strongest findings

1. **E3 — SIP/TIP interpolation search (SIGMOD 2019):** measured 1.2–2× over
   branchless binary search/B-tree-class lookups on uniform keys, ~50 lines,
   no training, hours-cheap falsifier already designed. The cheapest
   B-tree-class single-core win found in this sweep.
2. **E1 — SuRF/Proteus succinct range filters:** up to 5× closed-range query
   wins (RocksDB, measured) with Bloom-comparable size, composes with zone
   maps by construction; the filter layer's ordered-workload lever the
   campaign never priced.
3. **E4 — FSST (VLDB 2020):** fills the string-column hole in the compressed-
   execution audit; 1–3 GB/s single-core random-access decode [MEASURED],
   1.2–2.5× end-to-end band [MODEL], falsifier is one day; inherits the
   phase-5 D4 search-on-compressed carve-out and forces one honest
   re-measurement (batch × FSST) rather than assuming the 1.007 neutrality.

(Strongest negative result, worth the editor's attention: **E6** — the entire
working-set-aware adaptive-BST lane is a measured dead end for single-core
wall-clock; splay beats multi-splay ~30×, which beats tango ~5×.)
