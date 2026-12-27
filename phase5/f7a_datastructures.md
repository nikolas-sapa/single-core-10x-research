# F7a — Data Structures: Discoveries Missed by All Prior Phases

Specialist W1-F7a · Phase 5 · date: 2026 session
Input basis: `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md` (phase5/NOVELTY_DB.md does
not exist yet — staged entries below are for its first build), plus the compendium.

## 0. Deconfliction — what is already catalogued (NOT re-logged)

Checked before claiming anything:

- **Succinct class generically**: Jacobson rank/select, FM-index/BWT, r-index,
  QuadRank, 25–45% saving bit-vector layouts, PFP-FM (phase2 `lane6_algorithms.md`
  §4). The *class* is catalogued; the **2024–26 measurement wave is not** (see D3).
- **Vectorized hash joins**: Polychroniou et al. SIGMOD'15 / PVLDB'23 analysis,
  AMAC/DuckDB probing (phase3 `lane_algorithm_discovery.md` §7/appendix).
  The **metadata-first SIMD hash-table design class** (Swiss/F14/Iceberg) is not.
- **Learned lookup**: killed as standalone class (phase3 rebuttal). Qd-tree below
  is a *layout* technique, argued separately (D8).
- **Post-link heap layout / Chilimbi lineage**: PreFix/HALO/MaPHeA (phase4 D4).
  What phase4 logged is the *automation pipeline*; the **pointer-structure theory
  completion and pointer-free tree variants are not logged** (D6, D9).
- **Zone maps, learned-index rebuttal, layout-unlocks-SIMD, ρ-cycle trap** (D7
  measured laws): used below as constraints, never re-claimed.
- **Fractional cascading / cache-oblivious**: dropped with negative verdicts in
  phase4 D5. D6 below adds the *missing measured completion* of that verdict.

Method: 8 successful web searches (2 rate-limited and re-run), primary sources
chased (arXiv HTML/PDF, TUM/VMware/Dagstuhl PDFs), citations checked both
directions where the tooling allowed. Unverifiable threads dropped (none major;
Sierra Trees could not be re-verified via search — flagged inline).

---

## T1/T2/T3 map (summary)

| Discovery | T1 (specific workload) | T2 (suite) | T3 (legacy binary) |
|---|---|---|---|
| D1 SIMD hash-table design class | yes | yes | no (source needed) |
| D2 Iceberg probing primitive | yes | yes | no |
| D3 Modern rank/select wave | yes | partial | no |
| D4 Elias-Fano decoding as scan primitive | yes | yes | no |
| D5 ART practical wins | yes | partial | no |
| D6 Maple-tree struct-of-ranges | yes | partial | no |
| D7 FAST-class bit-packed B-trees | yes | partial | no |
| D8 Adaptive per-node B-tree re-layout ("B-Trees Are Back") | yes | yes | no |
| D9 Qd-tree learned data layout | yes | partial | no |
| D10 Chilimbi theory completion (Yotov 2007; CSB+-tree) | constraint | constraint | constraint |

T3 verdict (honest): **representation changes need source**. The only T3-angle is
indirect — these structures define the *upper bound* a DBT-as-optimizer or heap
re-layout can approach (phase4 D4), and IcebergHT's space claims (17% vs 2–3×)
matter when T3 memory footprints decide cache residency. No new T3 lever found.

---

## D1. The metadata-first SIMD hash-table design class (Swiss/F14) has a 2025 measured-theory anchor the campaign never priced

**Mechanism.** Store one byte of metadata per slot (1-bit occupancy + 7-bit H1
fingerprint; H2 folded into probe position) in a contiguous, SIMD-probeable
control array. A probe = one SIMD compare of 14–16 fingerprints → find/empty
mask in a few cycles, no branches on the value path. Collision handling becomes
almost irrelevant: the win is *layout* (metadata contiguous → SIMD legal),
which is exactly the campaign's measured D7 law re-discovered by the hash-table
world independently.

**Strongest evidence.**
- Nicaud & Rotondo, "Fine-Grained Analysis of SIMD-Based Hash Table
  Implementations," arXiv:2610.02385 (2025): first formal treatment; headline
  finding: modern hash-table performance is **dominated by cache locality, not
  collision counts**; experimentally quadratic probing ≈ random probing;
  builds on Kuszmaul & Xi's proof that quadratic probing is constant-time at
  small constant load factors. [ACADEMIC + MEASURED microbenchmarks]
- Production learnings (Google Abseil SwissTable; Meta F14/VF14, Bronson &
  Shi 2017 talk): ~2× lookups vs classic chained/branchy tables, F14 ≈ 60%
  the memory of `std::unordered_map`; Rust, Go, Swift all converged on the
  same design — a rare all-vendor consensus. [MEASURED, production]
- The fine-grained analysis quantifies *why the campaign's ρ-cycle trap would
  distort old hash-table benchmarks*: probe sequences self-cache, so literature
  comparisons of "probe counts" overstate differences; metadata-first designs
  win because they reduce *cache-line touches*, not hops. Ties directly into
  the campaign's retro-audit mandate. [ACADEMIC]

**Why missed.** Phase 3 catalogued *vectorized joins* (SIMD on the value path)
and AMAC (batched dependent loads) but treated the hash table itself as
solved. Nobody logged that the table's *control plane layout* is the SIMD
enabler — it is the same mechanism as layout-unlocks-SIMD (D7) hiding inside
an ABEL (Abstract: Abseil, Folly, Rust, Go, Swift) engineering consensus.

**Single-core compliance.** Trivially yes; it is a single-thread lookup
primitive. Note per the saturation law: composes with batch decoupling only as
max() if both target the miss-latency bottleneck; composes multiplicatively
with the *value-path* batched dependent loads (disjoint: control plane vs
value plane).

**Cheap falsifier (1 day).** In the phase-3 E2f hash-join probe, swap the
chained table for a 16-wide metadata-first Swiss-style table: predicted ≥1.5×
probe-side alone [SIMULATED prediction]; if <1.05× on a pre-shuffled
in-cache working set, the class is only a memory-bound lever and the
interaction coefficient with layout should be recorded as ~1.

---

## D2. Iceberg hashing: the stable-fingerprint probe — 50%–3× insert, 20%–2× lookup, 17% space

**Mechanism.** Iceberg (Bender, Berry, Johnson, Kuszmaul, Patro et al., SEA
2022 / ACM JEA 2023, arXiv:2109.04548) uses a *stabilizing* hash (two-choice
→ settle) so each key's bucket is deterministic, then a bucket of ≤4 slots
with a SIMD-wide fingerprint bitmask. Probing is branchless, associativity is
low, and the fingerprint bitmask means one cache line answers "is it here"
for 4+ keys. IcebergHT (Pandey et al., SIGMOD 2023; VMware Research) measured
insertions 50%–3× faster and queries 20%–2× faster than Dash and CLHT at 17%
space overhead (vs 2–3× for alternatives).

**Strongest evidence.** Iceberg arXiv:2109.04548 (theory + microbench);
IcebergHT SIGMOD 2023 (full evaluation, open source). [MEASURED]

**Why missed.** The paper family is framed as *concurrent/PMEM* (crash
safety, linear scaling) — the campaign's single-core filter skimmed past it.
The probe primitive and the 4-lane fingerprint check are single-thread wins.

**Single-core compliance.** Yes. Per D1's caveat: same bottleneck class as
Swiss probing → portfolio math is max(), not sum, against D1.

**Cheap falsifier (1–2 days).** Load-factor sweep 0.5→0.9, single thread,
single-cycle-permutation keys (ρ-trap-safe), Iceberg-style 4-wide bucket vs
Swiss 16-wide metadata: establishes where the crossover is (predicted: Swiss
wins in-cache, Iceberg wins at low associativity under adversarial keys).
[MEASURED falsifier, designed]

---

## D3. The 2024–26 rank/select measurement wave: rank became effectively free, and nobody logged it

**Mechanism.** Modern rank/select bit-vectors replace the 1998–2012 design
points (RRR, sparse blocks) with SIMD-reconstructed cumulative counts and
permuted-block layouts.

**Strongest evidence.**
- Laws, "SPIDER: Improved Succinct Rank and Select Performance," SEA 2024
  (LIPIcs vol. 301): SIMD-aided layouts, measured wins over Poppy/CSDS-RRR
  baselines. [ACADEMIC, MEASURED]
- "Theory Meets Practice for Bit Vectors Supporting Rank and Select,"
  arXiv:2509.17819 (2025): **Pasta Flat — fastest non-constant-time
  rank/select, 3.5% space overhead**, consistent wins over Poppy. [MEASURED]
- ESA 2026 line ("Practical Bit Vectors Supporting Constant Time Rank and
  Select in Optimal Space"): up to **8× over previous best implementations**
  on hard inputs at **0.78% overhead**, worst-case constant time. [MEASURED]
  (Secondhand via search synthesis; treat exact factor as needing
  re-verification against the LIPIcs paper.)

**Why missed.** Phase 2 catalogued the *class* with 1989–2024 citations
(Jacobson → QuadRank) and correctly identified the locality mechanism, but
the entry predates the 2025–26 wave. The campaign's bitmap-scan, zone-map,
wavelet, and bloom-filter legs all silently use stale design points.

**Single-core compliance.** Yes — pure single-thread decode economics. The
8×/0.78% numbers *are* the locality story: smaller footprint → resident →
compute-bound, exactly the phase-2 argument, now with sharper implementations.

**Cheap falsifier (hours).** Swap `poppy`/`sdsl` rank-select for Pasta Flat
inside the D7 zone-map or bitmap-kernel probe; expected ≥2× on the rank-heavy
segment, 0 semantic change (bit-identical outputs).

---

## D4. Elias-Fano practical completion: the monotone-ID decoder is a scan primitive, not a compression footnote

**Mechanism.** Plain Elias-Fano is a baseline; the practical wins come from
(1) *partitioning* — PEF (Pibiri & Venturini, TOIS 2017) clusters chunks with
per-block parameters, ~2× better compression at equal speed; (2) *slicing* —
"On Slicing Sorted Integer Sequences" (arXiv:1907.01032); (3) *SIMD decode* —
the S4-BP128-D4 class (Lemire/Boytsov lineage) reaches ~0.7 cycles per
decoded integer; (4) *recursive prefix coding* (Pibiri & Trani, SIGIR 2024)
beats EF on clustered sequences in both space and speed; (5) SIMD set
intersection through recursive universe partitioning (Pibiri, DCC 2021).

**Strongest evidence.** PEF TOIS 2017 + DCC 2021 + SIGIR 2024 primary PDFs
(jermp.github.io). [MEASURED, academic implementations]

**Why missed.** Two compounding reasons: (a) phase 4 D6 *dropped* FM-index
joins with "baseline-embedded" — correct for BWT joins, but it silently took
the whole compressed-sorted-sequence family with it; (b) D7's measured "batch
× compression = 1.007 neutral" was measured for *block-decode-then-use* (BDI
class), not for *query-on-compressed* decoders where the decode IS the scan.
The distinction — decompress-in-loop vs search-in-compressed — was never
stated anywhere in the repo.

**Single-core compliance.** Yes. Composition warning per saturation law: on
the same miss-latency bottleneck as batch decoupling, use max().

**Cheap falsifier (1–2 days).** W2 join key-referenced-ID set: Roaring
bitmap vs SIMD-EF/PEF intersection, sorted random inputs 10⁷–10⁹. Predicted:
EF-class wins on dense monotone ranges, Roaring wins on sparse — the
crossover point is the actual discovery. [MEASURED falsifier, designed]

---

## D5. ART/PATRICIA: the point-lookup baseline the algorithm lanes forgot

**Mechanism.** Adaptive Radix Tree (Leis, Kemper, Neumann, ICDE 2013):
node-span adaptivity (4/16/48/256), path compression; ~8.1 bytes/key
measured, point lookups beat B-trees in main memory. Lineage: PATRICIA
(Morrison, JACM 1968), HP (pre-2010 ✓).

**Strongest evidence.** ART paper (TUM, db.in.tum.de/~leis/papers/ART.pdf)
[MEASURED]; production adoption in DuckDB (primary-key/unique indexes) and
Tableau Hyper. [MEASURED, production]

**Why missed.** Phase 3's algorithm lane framed index work as
"learned-vs-B-tree" (and killed the learned side); ART was never entered as
the *third* baseline. It matters for the campaign because ART's fixed-shape
leaf/node arrays are SIMD-searchable (node-internal vectorized search exists
in Hyper lineage), i.e. it is another instance of D7's layout law, and
because it pairs with Iceberg/Swiss: hash for existence, ART for ordered
range predicates — a split the suite has never measured.

**Single-core compliance.** Yes.

**Cheap falsifier (1 day).** W2 key-value workload: sorted-vector + Swiss
(probe-only) vs ART (ordered) vs B-tree; measure the ordered-range segment
ART wins. If <1.2× over a tuned B-tree on the suite's ranges, demote D5 to
T1-only. [MEASURED falsifier, designed]

---

## D6. Maple Tree: "struct-of-ranges" proven in production, invisible in the literature

**Mechanism.** Linux kernel Maple Tree (Liam Howlett, Oracle; merged 6.1,
2022; design essays "The Maple Tree: Storing Ranges and Dumping the Tree,"
Oracle blogs) replaced the rbtree + per-VMA cached-node lookup with a
B-tree-like structure whose nodes store **pivot ranges, not object pointers**,
with a dense 16-slot node layout and a separate pivot array — a "struct of
ranges" in the assignment's sense. Lookups read one cache line of pivots;
memory for VMAs dropped ~20% with faster lookups. [MEASURED, production
kernel]

**Why missed.** No paper — kernel engineering only, plus the search term
"struct of ranges" maps to interval trees in the literature, burying it. The
generalizable mechanism — *represent any sparse-ID/dynamic-interval map as a
range-node B-tree with SIMD pivot search, no pointer indirection per element*
— is a portability claim the campaign can falsify in userspace.

**Single-core compliance.** Yes (upstream numbers are single-CPU-context
lookup paths).

**Cheap falsifier (2–3 days).** Userspace reimplementation of the rbtree+
cache pattern vs range-node layout on 10⁵–10⁷ dynamic intervals (memory-map
analog of VMA churn): predicted ≥1.5× on lookup-heavy, ≥1.3× on churn. If the
win vanishes without the kernel's RCU batching, the discovery shrinks to
"batched amortization," which the campaign already owns (incremental class).
[MEASURED falsifier, designed]

---

## D7. FAST-class bit-packed B-trees: the 6× lookup result never entered the DB

**Mechanism.** FAST (Kim, Chhugani, Satish et al., ICDE 2010) and FAST+
(PVLDB 2013): bit-pack keys and child references into fixed cache-line
geometry, group-compare with SIMD, prefix packing across levels. Measured up
to ~6× lookup over uncompressed in-memory index search for large keys; 5–6×
consistent across 1M–64M records. Complementary pre-2010 lineage: CSB+-tree
(Rao & Ross, SIGMOD 1999/2000) — eliminate child pointers, binary-search the
node array, ~1.5–2× on in-memory tree lookups.

**Strongest evidence.** ICDE 2010 + PVLDB 2013 papers (Semantic Scholar
records confirmed). [MEASURED]

**Why missed.** Pre-2010-flagged literature (✓) that simply never got an
entry; the compendium's B-tree row stops at "B-tree vs linear scan."

**Single-core compliance.** Yes. Same caveat as D1/D2: competes on the same
miss-latency bottleneck as learned-lookup class → max() in portfolio math;
the phase-3 learned-index rebuttal ("optimized B-trees close the gap") gains
teeth here — the optimized B-tree IS FAST-class.

**Cheap falsifier (1–2 days).** Bit-pack the E2f B-tree probe's keys to
cache-line geometry with SIMD group-compare: predicted ≥2× on out-of-cache
working sets, ~1.1× in-cache. [MEASURED falsifier, designed]

---

## D8. "B-Trees Are Back" (SIGMOD 2025): the first honest adaptive re-layout structure, and it names six composable node layouts

**Mechanism.** Müller, Umarov, Leis (TUM), SIGMOD 2025: per-leaf **runtime
layout selection** from six known node-layout optimizations (dense-slot/
PDX-style variants among them), maintaining pageability (buffer-pool safe).
Closes the measured gap between pageable B-trees and pure in-memory
structures. This is the assignment's "adaptive re-layout structure" as a
shipped, measured artifact.

**Strongest evidence.** SIGMOD 2025 paper (dl.acm.org/10.1145/3709664;
cs.cit.tum.de PDF): adaptive layout selection recovers most of the gap vs
in-memory structures across mixed workloads. [MEASURED]

**Why missed.** Post-catalog date (2025) and it sits between the campaign's
"algorithm substitution" and "layout" categories — same blind-spot shape as
PreFix in phase 4 D4.

**Single-core compliance.** Yes.

**Cheap falsifier (2 days).** Port the dense-leaf layout to the E2f B-tree
probe; predicted ≥1.5× on the point/range mix, with the adaptive-selector
overhead measured separately. [MEASURED falsifier, designed]

---

## D9. Qd-tree: learned *data layout* is not the killed learned-index class

**Mechanism.** Qd-tree (Yang et al., SIGMOD 2020, Berkeley/Microsoft):
a learned decision tree *partitions data into zones* (a zone-map composer),
not a lookup predictor. No correctness risk, no baseline-embedding problem.
Measured >10× physical speedup on the claimed regime (analytics over S3-like
stored data); most of the gain within the first 10 minutes of adaptation.
[MEASURED, vendor/academic]

**Why missed.** The phase-3 learned-index rebuttal killed RMI-class *lookup
prediction*; Qd-tree's partitioner composes with the already-catalogued zone
maps (phase4 D6) and with succinct/index-free scans. It is the missing
"which zone map" optimizer, and its >10× number is the only one in this
report that exceeds the campaign's T1 bar *on its own claimed regime* — with
the usual caveat that the regime is selective-scan-heavy.

**Single-core compliance.** Yes (layout is per-zone; evaluation was
single-node). Composition: with batch decoupling, additive on distinct
bottlenecks only — zones reduce *work*, batching hides *latency*: passes the
saturation test by construction.

**Cheap falsifier (2 days).** Build a 2-level Qd-tree partitioner over the
W2 scan workload and compose with zone maps: if zone maps already capture
>80% of the benefit (both prune), log it as a duplicate and close the thread.
[MEASURED falsifier, designed]

---

## D10. The Chilimbi lineage is *theory-complete*, and the completion says something the campaign must not forget

**Mechanism.** Two closing results the repo lacks:
1. **Yotov et al., SPAA 2007** ("An Experimental Comparison of Cache-Oblivious
   and Cache-Conscious Programs"): even tuned cache-oblivious programs lose to
   cache-conscious ones across platforms (matmul, transpose, FFT) — the
   phase-4 D5 "cache-oblivious: mixed, dropped" verdict now has a measured
   precedent to cite instead of standing as folklore. [MEASURED]
2. Chilimbi & Hill PLDI 1999's core claim — **layout beats prefetching on
   pointer structures** — is the single-core ancestor of D7's layout-unlocks-
   SIMD law. The phase-4 D4 entry credits the lineage for *heap automation*;
   the missing half is that the theory predicts the failure mode of every
   pointer-based structure in D1–D9: any structure whose nodes chase
   pointers after a miss cannot be fixed by prefetching, only by co-location.
   [ACADEMIC]

**Why this matters now.** It is the ranking rule for this report's entries:
prefer D3/D4 (few cache lines per operation) over D5/D6 (per-node chasing)
when both apply; and it warns that ρ-cycle-trapped historical measurements
of pointer structures (D5/D6 lineage) are likely optimistic — the retro-audit
(phase 4 §1.3) should include Leis' ART and Maple-tree timing methodology.

**Cheap falsifier.** None needed — citation-completion entry, no new claim.
[ACADEMIC]

---

## Staged novelty-DB entries (for first phase5/NOVELTY_DB.md build; NOT edited into it by this agent)

```
### F7a (data structures — beyond catalogued)
- Metadata-first SIMD hash tables (Swiss/F14 class): cache-locality-dominated, collision theory
  retired; Nicaud & Rotondo arXiv:2610.02385 (2025); all-vendor consensus (Abseil/Rust/Go/Swift/Folly).
  ~2x lookups [MEASURED]; same bottleneck as batch decoupling -> max() rule.
- Iceberg hashing / IcebergHT: stabilizing hash + 4-lane fingerprint buckets; 50%-3x insert,
  20%-2x lookup, 17% space (Bender SEA'22/JEA'23; Pandey SIGMOD'23) [MEASURED]; misfiled as PMEM-only.
- Modern rank/select wave: SPIDER (SEA'24), Pasta Flat 3.5% overhead fastest, ESA'26 8x at 0.78%,
  constant time [MEASURED] — phase2 lane6's class entry predates this wave.
- Elias-Fano practical completion: PEF (TOIS'17), sliced EF (arXiv:1907.01032), SIMD decode ~0.7
  cycles/int (S4-BP128 class), recursive prefix coding (SIGIR'24), DCC'21 SIMD intersection
  [MEASURED]; search-on-compressed vs decompress-in-loop distinction now explicit (saturation-law
  carve-out).
- ART as the missing third baseline (Leis ICDE'13, 8.1 bytes/key; DuckDB/Hyper production)
  [MEASURED]; pairs Swiss (existence) + ART (order); SIMD node search = layout-law instance.
- Maple Tree struct-of-ranges (Linux 6.1, Howlett/Oracle): range-nodes not pointers, one-line
  pivot reads, ~20% less VMA memory [MEASURED, production]; no paper; userspace falsifier designed.
- FAST-class bit-packed B-trees (Kim ICDE'10, FAST+ PVLDB'13; CSB+-tree SIGMOD'99/2000): up to 6x
  lookup, bit-packing + SIMD group-compare [MEASURED]; pre-2010 gap never logged.
- "B-Trees Are Back" (Müller/Umarov/Leis SIGMOD'25): per-leaf adaptive layout selection from six
  node layouts, closes gap to in-memory structures, pageable [MEASURED].
- Qd-tree learned data layout (SIGMOD'20): learned zone partitioning, NOT the killed learned-lookup
  class; >10x on its regime [MEASURED]; duplicate-check against zone maps required.
- Chilimbi theory completion: Yotov SPAA'07 (cache-conscious > cache-oblivious, measured) + layout-
  beats-prefetch as ranking rule for pointer structures; retro-audit should cover ART/Maple timing
  methodology [ACADEMIC].
```

## Verification notes / honesty ledger

- All venue/year/author strings taken from primary pages or publisher records
  surfaced by search; the ESA 2026 8× figure is secondhand synthesis and is
  flagged for direct re-check of the LIPIcs paper.
- Sierra Trees (SIGMOD 2020) exists in my prior knowledge as an adaptive
  B-tree layout paper but could **not** be re-verified by search this session
  → dropped from staged entries per the drop-unverifiable rule.
- IcebergHT is SIGMOD 2023, not 2024 (search initially suggested 2024;
  corrected against VMware Research page).
- No source-code experiments were run (report-only phase); all falsifiers are
  designed, not executed.
