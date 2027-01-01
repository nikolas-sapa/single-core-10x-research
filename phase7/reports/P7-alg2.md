# P7-alg2 — Amortized, online, and adaptive algorithms as single-core work-elimination: splay/tango theory vs practice, adaptive sorting (galloping), competitive ratios as real speedups, cache-oblivious on one core

**Worker:** P7-alg2 (Phase 7 wave 3, algorithmic-complexity frontier, worker 2/6).
**Date:** 2027-01-01. **Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`
(headings skimmed + covered entries read in full), `phase7/RECONCILIATION.md`,
`phase7/reports/P7-alg1.md` (worker 1, lower-bound frontier).
**Evidence classes:** [MEASURED] = on our silicon; [REPLICATED] = ≥2 independent
runs; [ACADEMIC] = peer-reviewed/theorem-level incl. third-party measured
numbers; [SIMULATED] = non-native rig; [MODEL] = arithmetic derived by me this
session from measured pieces; [SPECULATIVE] = unverified.
**Searches:** 10 successful (0 rate-limited). No git. This is the only file written.

## Deconfliction header (already logged — NOT re-logged here)

- **D7b-6** (d7-data2): adaptive pointer BSTs (tango/multi-splay/zip/zip-zip/
  splay) — NEGATIVE wall-clock result; plain splay beats multi-splay ~30×, all
  lose to layout-fixed structures (arXiv:2405.18825). My entry **OA-6 adds only
  the dated 2024–2026 theory update**; the wall-clock lane stays closed.
- **D6-algo5-1** (d6-algo5): the 2024 production stable-sort wave
  (DriftSort/ipnsort/GlideSort/Powersort) — run detection + merge policy +
  superscalar small-sorts. **Galloping was NOT covered**; OA-2 is the new
  mechanism, positioned as that entry's missing column.
- **D7b-7 / phase4-D5 / Yotov SPAA'07 / D6-algo5-4**: cache-oblivious layout
  verdicts (CO loses to tuned cache-aware, beats naive B-trees; CO-BFS
  concrete). My OA-7 adds only the sort-specific funnelsort measured record.
- **D6b-1**: preprocess↔query amortization (CH/CRP/hub-labeling) — the
  *offline-amortization* lane is owned; nothing here re-covers it.
- **F9B-3**: amortized-iteration elimination (numerical fixed points) —
  different mechanism class; no overlap.
- **P7-alg1 (worker 1)**: lower bounds for T2 (scan/sort/join/BFS floors, LB-6
  partition). This report is the *upper-bound/online* complement: what adaptive
  and online algorithms actually deliver in wall-clock, not what is provable.
- **T2** in this campaign = the workload *suite* tier (hash join, BFS, sort,
  scan are its T2 anchors, per AGENTS.md and P7-alg1's usage).

---

## OA-1 — The asymptotic-breakthrough lane, measured: the first break of Dijkstra's sorting barrier (STOC 2025) is ~7× SLOWER than textbook Dijkstra — competitive/asymptotic wins price NEGATIVE as end-to-end single-core gains [MEASURED, third-party]

- **Mechanism (and its failure):** Duan, Mao, Mao, Shu & Yin, "Breaking the
  Sorting Barrier for Directed Single-Source Shortest Paths" (STOC 2025;
  arXiv:2504.17033) gives the first deterministic O(m·log^(2/3) n) SSSP
  algorithm — asymptotically better than Dijkstra's O(m + n log n) on sparse
  graphs, the first such break. The first implementation study (arXiv:2511.03007,
  "Implementation and Brief Experimental Analysis of the Duan et al. (2025)
  Algorithm for SSSP") measures the opposite on real road networks: **Dijkstra
  is ~7× faster on average** than the theory-optimal algorithm.
- **Why:** the asymptotic win lives in avoiding a priority queue's log n; the
  price is a heavier constant per edge, and Dijkstra's "sorting barrier" was
  never the binding cost on real instances (heap operations are cache-friendly
  and amortized cheap). This is the online-algorithms frontier's clearest
  measured statement of the pattern the campaign already saw with DiAG (1.18×)
  and CO layouts (D7b-7): **asymptotic superiority on the comparison model does
  not survive contact with the memory hierarchy on T2-shaped instances.**
- **Novelty:** new to the DB (no SSSP-asymptotics entry exists; the wave-4
  verdict paragraph mentions "Dijkstra improvements" generically but logs none).
  Fresh (Dec 2025 implementation study).
- **Evidence class:** [ACADEMIC, theorem-level] for the bound; [MEASURED,
  third-party, arXiv-only — acceptance of the implementation study unverified]
  for the 7× reversal.
- **Single-core:** both algorithms sequential; fully compliant.
- **Honest band:** **≤1.0× (worse)** on T2-class graph workloads today; the
  theoretical headroom it addresses (vs the Ω(m) scan floor, P7-alg1 LB-4) is
  unreachable through this construction at any n we can hold in DRAM. Kill the
  "watch the theory frontier for a 10× algorithmic swap" lane for sparse-graph
  T2 work; keep the *problem-redefinition* lane (LB-6) as the only theory-blessed
  multiplier source.
- **Cheapest falsifier (1 day):** reproduce the implementation study's Dijkstra
  arm on the campaign BFS/SSSP rig with integer weights; if the gap is <2× on
  our graphs (smaller n), the finding is still directionally logged but the
  magnitude is scale-dependent — worth one amendment, not a lane.

## OA-2 — Galloping: the one adaptive-sorting mechanism the DB never logged, and the only one with measured 2×-class wins in a merge/intersection lane [ACADEMIC, in-paper measured]

- **Mechanism:** galloping (exponential search on the winning run) fires when
  one input of a merge wins a threshold number of consecutive comparisons
  (Timsort's trigger: 7); cost of locating a gap of length k drops from
  O(k log n) comparisons to O(k + log n)-class. In set intersection on sorted
  lists it becomes the adaptive probe: gallop from the current position instead
  of binary-searching the whole partner array — cost tracks the *actual* gap
  distribution, not the worst case. This is pure work-elimination: the
  comparisons deleted are provably unnecessary on the realized input.
- **Evidence:** (a) Barbay et al., "An Experimental Investigation of Set
  Intersection Algorithms for Text Searching" (JEA 2009): galloping-based
  small-set-first (SvS / swapping-SvS) variants are top performers in both
  comparisons and CPU time on real corpus-derived instances; more
  asymptotically sophisticated competitors underperform them on real data.
  (b) Lemire, Boytsov & Kurz, "SIMD Compression and the Intersection of Sorted
  Integers" (arXiv:1401.6399): a vectorized galloping intersection is **up to
  ~2× faster than the best scalar galloping** across list-length ratios up to
  64:1 — the adaptive mechanism composes with the SIMD lane (D6b-3 pattern).
  (c) "Galloping in fast-growth natural merge sorts" (arXiv:2012.03996): on a
  representative test set, galloping saves 22,104 comparisons on nearly-sorted
  input and 33,270 on few-distinct input, with negligible overhead on random —
  the classic adaptive-algorithms bargain: insurance premiums are ~0, payouts
  are input-structure-dependent.
- **Novelty:** galloping as a mechanism is absent from every DB (D6-algo5-1
  logged run detection and merge policy only; D6b-4 logged Eytzinger lookup).
  It is also the missing link between the sort lane and the intersection/join
  lane: hash-join probe phases and merge-join phases contain sorted-list
  intersection subproblems where galloping deletes work the fixed-probe
  baseline must spend.
- **Evidence class:** [ACADEMIC, in-paper measured, multiple independent
  sources] for (a)/(b)/(c). Not yet [REPLICATED] on our silicon.
- **Single-core:** fully — one cursor pair, no parallelism; SIMD-galloping
  uses one vector unit (already-campaign-compliant lane).
- **Honest band:** **1.3–2× on sorted-intersection segments with skewed gap
  distributions; ~1.0–1.1× on uniform random merges** (where galloping never
  triggers). Segment-level, not suite-level: intersection/merge-join segments
  are a minority of T2 suite time, so suite-level credit caps at ~1.2–1.5×
  [MODEL] unless a T2 workload is intersection-dominated. This respects the
  max()-not-product law; do not multiply with D6-algo5-1's sort win — same
  segments, competing mechanisms.
- **Cheapest falsifier (½ day):** galloping vs plain binary-search merge and
  vs SvS on the campaign sort arm with (i) random u64, (ii) 95%-presorted,
  (iii) two sorted lists of ratio 64:1 (the Lemire shape); kill if <1.3× on
  (ii)/(iii) or >1.15× overhead on (i).

## OA-3 — List-update online algorithms (MTF/timestamp): the rare lane where the competitive-ratio star and the practice star agree — but the real speedup channel is output-size, i.e. downstream work, not algorithm time [ACADEMIC]

- **Mechanism:** the list-update problem — maintain an unordered list under
  accesses with per-access cost = position — has MTF (move-to-front) at
  2-competitive (the tight, best-possible deterministic bound) and *statically
  optimal*; Timestamp(0) trades a slightly different reordering rule for better
  average-case behavior on memoryless sources. In compression pipelines
  (BWT post-processing, bzip2-class MTF stage, FM-index rank), the reorder rule
  determines the *entropy of the emitted symbol stream*: better online list
  management → fewer bytes → less decode work downstream — a genuine
  single-core work-elimination, but paid in output size, not in access time.
- **Evidence:** Mitzenmacher's average-case analyses with compression
  applications (Algorithmica 2005 / ESA 1997 lineage, harvard eecs postscript)
  show TS(0) beating MTF's compression ratio on some sources; the experimental
  list-update literature (incl. "On List Update with Locality of Reference",
  Irani's two-context model lineage) confirms MTF best-in-practice under
  locality. No source I could verify claims a *wall-clock* end-to-end speedup
  ≥2× from swapping MTF→TS-class algorithms.
- **Novelty:** no list-update entry exists in any DB. Logged as a **boundary
  entry**: the lane is theory-complete and practice-irrelevant for T2 wall-clock
  (the D7b-6 pattern recurring in a different family).
- **Evidence class:** [ACADEMIC, mixed] — competitive bounds theorem-level;
  practical preference experimental.
- **Single-core:** fully. **Honest band:** 1.0× wall-clock on T2; ~1.0–1.1×
  via compression-ratio deltas (a few % output bytes) even in its home
  compression habitat. No portfolio credit.
- **Cheapest falsifier:** none needed (boundary ruling); if anyone disputes,
  swap MTF→TS(0) in a BWT decode and measure decode wall-clock (predicted
  ≤1.1×).

## OA-4 — Amortized analysis vs practice, the heap edition: amortized-optimal Fibonacci heaps lose, pairing/radix heaps win — measured segment-level wins of 1.5–2× cap at ≤1.3× end-to-end on T2 graph workloads [ACADEMIC]

- **Mechanism:** Fibonacci heaps are the canonical amortized-analysis triumph
  (O(1) amortized decrease-key) and the canonical practice failure (pointer
  chasing, huge constants). The measured inversion: binary heaps win when
  decrease-key is rare (array locality); **pairing heaps — whose amortized
  analysis took 40 years to pin down (Iacono & Yagnatinsky's linear potential,
  arXiv:1606.06389) — win on decrease-key-heavy graph workloads** (Larkin, Sen
  & Tarjan, "A Back-to-Basics Empirical Study of Priority Queues," WADS 2014).
  On integer-bounded weights the array-family radix heap (Ahuja–Mehlhorn–Orlin–
  Tarjan, Networks 1990; O(m + n log C)) sidesteps comparisons entirely; a
  lazy-update radix-heap Dijkstra is reported ~50% faster than conventional
  Dijkstra on DIMACS benchmarks (Takahashi & Takashima).
- **Novelty:** no priority-queue entry exists in any DB. Two sharp campaign
  implications: (1) the segment the amortized machinery addresses (the priority
  queue) is ~10–30% of SSSP/Prim time → the honest end-to-end translation of a
  1.5–2× segment win is **≤1.3× suite-level** [MODEL]; (2) combined with OA-1,
  the graph-algorithm lane's remaining software headroom on T2 is *constants*,
  confirming LB-6: the 10× must come from representation/work-deletion, not
  from asymptotic structures.
- **Evidence class:** [ACADEMIC, in-paper measured, multi-source] (Larkin et
  al. 2014; Ahuja et al. 1990; the lazy-radix-heap report is
  [ACADEMIC, single-source — flagged]).
- **Single-core:** fully. **Honest band:** 1.3–2× on the heap segment; ≤1.3×
  end-to-end on T2 graph workloads; 0× elsewhere (sort/join/scan don't use
  decrease-key-heavy heaps).
- **Cheapest falsifier (1 day):** binary-heap vs pairing-heap vs radix-heap
  Dijkstra on the campaign BFS/SSSP rig (u32 weights, DIMACS-shape graph);
  kill the radix-heap leg if <1.15× vs binary heap at our n.

## OA-5 — Online cache admission (TinyLFU-class): the only unmeasured candidate in this frontier with a plausible 2×+ path — and only on working-set-boundary workloads, where a hit-rate delta converts at the 10–100× hit/miss cost ratio [MEASURED hit rates / MODEL translation — the 2× itself is SPECULATIVE until run]

- **Mechanism:** online eviction/admission theory (LRU is k-competitive and
  stack-optimal for the worst case) prices the *guarantee*, but the measured
  lever is different: **admission control** — TinyLFU (Einziger, Friedman &
  Manes, ACM TOS 13(4) 2017; arXiv:1512.00727) filters one-time/noisy entries
  with a tiny Count-Min sketch before they can pollute the recency-ordered
  cache; W-TinyLFU (production in Caffeine, the Java JVM's standard cache)
  adds a tiny window. Measured on real traces (OLTP, search-engine, F2):
  W-TinyLFU matches or beats ARC and LIRS essentially everywhere, and LRU +
  TinyLFU admission alone reaches best-in-class hit rates.
- **The translation arithmetic (the honest part):** a hit-rate *percentage*
  point converts to end-to-end speedup only at hit/miss cost ratio R. For the
  campaign's KV/probe workloads near the L2/LLC boundary (C4: 9.2 ns/probe
  measured; a hit costs ~1–4 ns at that scale; a DRAM miss ~100–200 ns), R ≈
  10–50. A measured W-TinyLFU-over-LRU delta of +10–20 hit-rate points on
  admission-noisy traces then projects to **1.5–5× on the affected access
  stream** [MODEL, band = R × Δh arithmetic, NOT a product of independent
  gains]. On traces where LRU is already near-optimal the delta is ~0 — the
  mechanism is entirely a property of the access distribution.
- **Novelty:** no software-cache-admission entry exists (D8-OS-* covers kernel
  page promotion, a different layer; the DB's hashing entries are probe-side,
  not residency-side). This is the one place the "online/competitive" frontier
  offers the campaign an *unmeasured* mechanism with a defensible 2×+ path.
- **Evidence class:** [MEASURED, third-party] for hit rates (TOS paper +
  Caffeine engineering corpus); [MODEL] for the translation;
  **[SPECULATIVE]** for any concrete 2× on campaign workloads until run.
- **Single-core:** fully (one sketch, one cache).
- **Honest band:** 1.0× where LRU is already adequate; 1.5–5× [MODEL] on
  working-set-boundary KV streams with noisy admission; unbounded-noise
  caveat — on adversarial (sketch-defeating) streams it degrades to LRU,
  i.e. ≥1.0× by construction.
- **Cheapest falsifier (1 day):** add a TinyLFU-admission arm to the C4
  KV/probe harness with a Zipf+one-shot-noise access stream, cache sized at
  the working-set boundary; kill if <1.3× vs plain LRU at every cache size.

## OA-6 — Splay/tango theory update 2024–2026: the conjecture gap narrows to Õ(log log n) — and thereby confirms, not reopens, the D7b-6 wall-clock closure [ACADEMIC, theory]

- **Mechanism (dated amendment to D7b-6):** three fresh theory results
  materially change what is *known* about the structures D7b-6 measured:
  (a) "Splay trees are almost dynamically optimal" (arXiv:2607.18498, 2026) —
  splay proven Õ(log log n)-competitive with the offline optimum by direct
  charging (first sublogarithmic competitive ratio for splay itself, no longer
  just multi-splay trees); (b) "Hardness Amplification for Dynamic Binary
  Search Trees" (arXiv:2411.14387, 2024) — lower-bound machinery strengthened;
  (c) "It is sufficient to beat the tortoise: one rotation per access is as
  hard as dynamic optimality" (arXiv:2612.26453, Dec 2026). The dynamic-
  optimality conjecture remains open for both splay and Greedy.
- **Why this does not reopen the lane:** even a *proved* O(1)-competitiveness
  would mean splay matches the offline optimum up to a constant — and D7b-6's
  measured record shows the preferred-path machinery's constant factors already
  cost 30×+ vs plain splay and unbounded vs array layouts at realistic n. A
  tighter competitive ratio prices the *worst case*; it cannot improve the
  constants that own the wall clock on T2-sized structures (the same
  arithmetic that made OA-1 negative).
- **Novelty:** date-stamped theory extension; D7b-6's measured verdict
  unchanged. **Evidence class:** [ACADEMIC, arXiv-only — acceptance
  unverified for (a)/(c)].
- **Single-core:** n/a (theory). **Honest band:** 0× wall-clock (closure
  upheld). **Cheapest falsifier:** D7b-6's existing falsifier stands; none new.

## OA-7 — Cache-oblivious on one core, the sort residue: lazy funnelsort is measured competitive with cache-aware sorts and loses to radix — the D7b-7 verdict extends cleanly to the sort lane [ACADEMIC, in-paper measured]

- **Mechanism:** Brodal, Fagerberg & Vinther, "Engineering a Cache-Oblivious
  Sorting Algorithm" (ACM JEA 2007): the lazy funnelsort — the canonical CO
  sort, optimal I/O without knowing M or B — is measured **faster than
  std::sort-class quicksort at large N, second only to tuned external-memory
  (TPIE) sorts, and below tuned cache-aware/radix alternatives in RAM**.
  This completes the CO picture on the sort workload the campaign's T2 suite
  actually runs: where D7b-7 recorded the search-structure verdict (vEB layouts
  beat naive B-trees, lose to tuned), the sort lane adds: CO beats *naive*
  comparison sorts, loses to the two already-banked winners (vqsort-class
  superscalar partitioning D6b-3; radix on fixed-width keys, P7-alg1 LB-2).
- **Novelty:** sort-specific measured CO record not previously logged;
  extension to D7b-7. **Evidence class:** [ACADEMIC, in-paper measured,
  single study + JEA-published].
- **Single-core:** fully. **Honest band:** ≤1.0× vs the campaign's already-
  banked sort winners; 1.0–1.5× vs naive comparison sorts only. **No portfolio
  credit; lane stays closed** — with the single D7b-7 residue (DBT emulation
  of CO layout for legacy binaries) unchanged.
- **Cheapest falsifier:** D7b-7's existing E2f probe stands; none new.

## OA-8 — Synthesis verdict for the frontier question: on T2-class workloads, exactly one unmeasured 2×+ candidate and one already-banked 2×-class mechanism; everything else in the amortized/online/adaptive canon prices at or below 1.3×

- **The partition (all mechanisms in my brief, judged):**
  - **Adaptive sorting — run detection** (natural mergesort runs,
    DriftSort/Powersort): already banked at 1.2–2× random / 2–10×
    low-cardinality (D6-algo5-1). **Real 2×+, conditionally** — on input
    structure.
  - **Adaptive sorting — galloping** (OA-2): 1.3–2× on skewed
    merge/intersection segments [ACADEMIC]; ≤1.5× suite-level [MODEL]. **2×-
    class, segment-level, unreplicated on our silicon.**
  - **Splay/tango** (D7b-6 + OA-6): **no** — closure confirmed by the theory
    progress itself.
  - **Cache-oblivious** (D7b-7 + OA-7): **no** — loses to tuned on every
    measured lane; the campaign's banked winners (CSR, vqsort, radix) already
    occupy the ground CO would have taken.
  - **Online competitive ratios** (OA-1/OA-3): **no** — the lane's two
    measured probes (the strongest asymptotic SSSP result, and the
    competitive-ratio star MTF) both fail the end-to-end test; a competitive
    ratio bounds the worst case and cannot pay the constants.
  - **Online cache admission** (OA-5): **the single unmeasured 2×+ candidate**,
    working-set-boundary KV only, MODEL band 1.5–5×, SPECULATIVE until the
    C4-arm falsifier runs.
  - **Amortized structures** (OA-4): **no at suite level** (≤1.3×); instructive
    as the amortized-theory-practice inversion (Fibonacci loses, pairing/radix
    win) but the addressable segment is too small.
- **The governing pattern (extends LB-6 from the other side):** every measured
  win in this frontier — galloping, run detection, MTF-in-compression, radix
  heaps, TinyLFU admission — is *adaptive exploitation of realized input
  structure*; every competitive-ratio/asymptotic-optimality artifact measured
  negative (Duan 7× slower, MTF-vs-TS indistinguishable in wall-clock,
  Fibonacci heaps losing). The campaign's law: **pay only for adaptivity to
  the input you actually have; never pay for a guarantee against inputs you
  don't.** Under max()-not-product, the amortized/online/adaptive frontier
  contributes at most ~1.3–2× suite-level to a T2 portfolio (galloping +
  admission), i.e. it is a supporting lane — the 10× continues to live in the
  representation/work-deletion lanes the lower-bound worker and the C2/C4
  experiments already identified.
- **Evidence class:** [MODEL] (synthesis over the [ACADEMIC]/[MEASURED]
  entries above + campaign-measured anchors).
- **Cheapest falsifier:** run OA-2's and OA-5's falsifiers; if both die
  (<1.3×), this frontier closes at "supporting lane, no portfolio credit" and
  the synthesis downgrades to 1.0–1.2×.

---

## Dropped claims (per rules, stated explicitly)

- A specific TS(0)-vs-MTF compression-ratio percentage from the
  average-case/compression literature: I could not verify a concrete,
  citable number within budget — the entry (OA-3) makes no quantitative
  compression claim.
- ConnectIt/GPU union-find speedups (2.11×–2,482×, arXiv:2008.03909 /
  arXiv:2008.11839): measured in parallel/GPU settings — violates
  single-core purity; dropped rather than imported with a caveat.
- The 2026 "splay almost dynamically optimal" and Dec-2026 "tortoise"
  results are cited as arXiv-only; their acceptance status is explicitly
  unverified (flagged in OA-6), and no numerical claim is built on them.
- The lazy-radix-heap "50% faster" number is single-source
  (Takahashi & Takashima) and flagged as such in OA-4; it feeds only the
  1.3–2× segment band, not the suite verdict.

## TOP-3 (highest campaign value for the 10×-single-core question)

1. **OA-1 — the strongest asymptotic-algorithms breakthrough in a decade
   (Duan et al., STOC 2025) is ~7× slower than textbook Dijkstra when
   implemented.** This is the measured death certificate for "import theory
   frontier results into the T2 portfolio," the exact complement P7-alg1's
   LB-6 needed: the bounds and the breakthroughs agree that problem
   redefinition (X2/C2/C4) is the only ≥5× lane, and everything
   asymptotic-optimality-shaped prices ≤1.0×.
2. **OA-2 — galloping: a 2×-class, mechanism-level adaptive win the DB had
   entirely missed, sitting one half-day falsifier from a verdict.** It is the
   missing column of the adaptive-sort entry (D6-algo5-1), composes with the
   banked SIMD lane per the D6b-3 pattern, and its cheapest falsifier reuses
   the existing sort arm.
3. **OA-5 — online cache admission (TinyLFU-class) is the frontier's one
   unmeasured candidate with a defensible 2×+ path (MODEL band 1.5–5×) on
   working-set-boundary KV workloads.** It is a one-day falsifier on the
   existing C4 harness, it is single-core-pure, and it is the only place this
   entire frontier can still put a new multiplier on the Phase-7 portfolio.
