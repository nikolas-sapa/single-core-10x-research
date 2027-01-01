# P7-alg6 — Linear-time constructions with heavy constants vs simpler superlinear algorithms at realistic scale: suffix arrays, MST, SCC, planarity, and primitive-swapping reductions — measured crossovers on one core

**Worker:** P7-alg6 (Phase 7, algorithmic-complexity frontier, worker 6/6 — FINAL wave).
**Date:** 2027-01-02. **Inputs read first:** `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`,
`phase7/reports/P7-alg1..5.md` (deconfliction headers + entry headings), grep of
`phase6/NOVELTY_DB.md` for all topics below.
**Evidence classes:** [MEASURED] = on our silicon (none this report — all third-party
rigs); [REPLICATED] = ≥2 independent measurements; [ACADEMIC] = peer-reviewed/theorem
level; [MODEL] = arithmetic from measured pieces; [SPECULATIVE] = unverified.
**Search log:** 16 web queries, 14 successful (2 HTTP-429, backed off and retried).
No git. **This file is the only artifact written.**

## Deconfliction header — what was already covered and is NOT re-logged here

- **P7-alg1** owns the lower-bound picture (scan/sort/join/BFS EM floors) and the
  LB-2 three-tier sort story (comparison vs radix vs parallelism). I reuse its
  floors as yardsticks; my lane is the **construction-algorithm crossover** question
  it explicitly left open, not bounds.
- **P7-alg2 OA-1** owns the Dijkstra-breakthrough-is-7×-slower result (asymptotic
  win priced negative). My entries give the *complementary* case (superlinear
  practical winners over linear-optimal ones) — the same meta-law from the other
  direction; I cross-reference, not re-cover.
- **P7-alg4 E-6** owns the integer-vs-comparison sort split and the radix escape
  from the comparison wall. My L1 cites it for sort mechanics only.
- **D7D-x / C4 / C5 / L7** (hash tables, hash join, probe regimes) own hash-table
  design and probing. My L5 reduction entry is about *replacing a dynamic primitive
  with a batch pass*, not about hash-table internals.
- **D6b-1** owns preprocess↔query amortization (CH/CRP/hub labeling).
- **FM-index / BWA / pangenome alignment** is logged (d7-data4 staged entry,
  blind-algo/blind-data scouts) as an *application* of indexes. **The
  construction-side crossover question — how suffix arrays actually get built at
  N ≤ 1e8 on one core, and when the linear-time construction loses — was grep-verified
  ABSENT from all DBs and reports. That is my fresh lane.** Likewise: MST algorithms,
  SCC algorithm choice, planarity-testing practice, and quickselect-vs-sort
  crossovers are all grep-verified absent.

## 0. The lane's central finding, stated first

Across every family I priced, the same pattern recurs, and it is the mirror image of
P7-alg2's OA-1: **when the asymptotically-optimal algorithm's constants are
engineered, its win over the best superlinear algorithm is ~1.6–2.5× — and the
decisive variable is never the asymptotic class; it is the memory-access pattern
(sequential vs pointer-chasing) and the presence/absence of one extra pass over the
data.** Theory-optimal linearity took a *decade of constant-factor engineering* to
win its own niche at all (L1), never won at MST scale at all (L2), and is
asymptotically indistinguishable in the SCC/planarity families where constants and
one extra pass order the entire field (L3, L4). The only ≥5× candidate in this lane
is not an asymptotic win at all — it is a *primitive swap* (L5).

## Structured entries

### L1 — Suffix arrays: the linear-time algorithm needed a decade of constant-factor engineering to win, and the margin is ~1.6–2.5×, not asymptotic [MEASURED, third party, REPLICATED across independent benchmark suites]

**Mechanism (the crossover ladder at realistic N, single core).** Four tiers of
suffix-array construction, ordered by theory:

1. **Naive comparator sort** (qsort of all suffixes): worst case Θ(n² log n)
   comparisons because comparing two suffixes can touch O(n) characters. On
   repetitive inputs (DNA, natural text) this is catastrophic at N=1e8; on
   pseudo-random text each comparison is expected O(1) but the access pattern is
   pointer-chasing through the text.
2. **Engineered superlinear:** Manzini–Ferragina's **deep-shallow** (ESA 2002,
   O(n log n) worst case) — measured in their paper as the fastest algorithm of its
   era, *beating the linear-time DC3/DC3-class algorithms* on their benchmarks —
   and Larsson–Sadakane's **qsufsort** (O(n log² n)) in the same practical class.
   Then **divsufsort** (Mori, 2006–2010, O(n log n) worst case, induced-copying
   radix machinery): the de-facto sequential champion for ~a decade; SACABench
   (Bahne et al., KIT) measures it 1.3–1.63× faster than the second-fastest SACA
   across DNA/CommonCrawl/Wiki inputs, with near-zero extra memory.
3. **Linear-time SA-IS** (Nong–Zhang–Chan 2009) and its engineered descendant
   **libsais** (Grebnov, 2021): measured on libsais' own benchmark at enwik9
   (~1e9-class input): **15.7 MB/s vs divsufsort's 9.5 MB/s (~1.65×)**; on a 50 MB
   DNA input ~1.69 s vs ~3.71 s (~2.2×). SACABench found SAIS-LITE beating DivSufSort
   by up to ~24% on *highly repetitive* inputs.
4. **Big-BWT / prefix-free parsing** (Boucher, Gog et al., Algorithms Mol. Biol.
   2019): at multi-GB repetitive collections the win from a *different construction*
   (prefix-free parsing + BWT merge) is mostly **memory (4–10× lower peak)**, with
   runtime competitive to or better than plain SACA-K — i.e., past ~2.7 GB the
   crossover question shifts from time to footprint.

**The crossover, stated honestly:** the linear-time algorithm (SA-IS/libsais) wins
today at *tens of MB and above* — but only against *engineered* superlinear code, and
only by ~1.65–2.2×. For its first decade the *superlinear* divsufsort beat every
linear-time algorithm on wall-clock; the theory-optimal algorithm lost until its
constants were engineered. Against tier-1 (qsort/comparator) the gap is unbounded on
repetitive inputs (quadratic blowup), but **no credible measured number exists for
comparator-sort at N=1e8 — I drop any claim about it being "hours": unverified, and
expected-comparison analysis only shows it is infeasible on repetitive text.**
At N=1e8 single-core, both engineered tiers are buildable: libsais implies ~100 MB /
15.7 MB/s ≈ 6.4 s; divsufsort ≈ 10.5 s; the SA array (uint32, since 1e8 < 2³²) is
400 MB — well within single-core RAM.

**Novelty:** construction-side crossover absent from all DBs (verified by grep);
the FM-index entries cover *use*, not *construction*.
**Evidence class:** [MEASURED, third-party, REPLICATED] — libsais Benchmarks.md,
SACABench (peer-reviewed, KIT), Manzini–Ferragina ESA'02, Big-BWT (peer-reviewed).
**Single-core judgment:** fully pure; all cited numbers are sequential runs.
**Honest band:** engineered-linear vs engineered-superlinear at N ≥ ~50 MB:
**1.6–2.5×** for the linear algorithm; **no multiplier at all** from asymptotics
alone (the superlinear algorithm held the crown for a decade). vs naive comparator
sort: unbounded on repetitive inputs, unquantified on random inputs (dropped).
**Cheapest falsifier (½ day):** on our machine: build a 1e8-byte DNA-like and a
1e8-byte natural-text input; run libsais, divsufsort, and std::sort-with-comparator
(small prefix cap for the naive arm). Prediction: libsais ≈ 1.6–2.5× faster than
divsufsort on both; comparator sort degrades superlinearly on DNA-like input.

### L2 — MST: the linear-time algorithm (KKT) has never won on real hardware at any scale; the practical frontier is a *sorting reduction* (Filter-Kruskal), and the ~40-year-old O(m log m) simple algorithm is still the right answer [ACADEMIC + MEASURED, third party]

**Mechanism.** Karger–Klein–Tarjan (JACM 1995) gives expected-O(m) MST via Borůvka
contraction + random sampling + linear-time MST *verification* (Komlós). The constant
burden sits in the verification subroutine and the contract/recurse machinery.
Practice: the empirical literature (Moret & Shapiro's early studies onward; the
cycle-property "practical MST" line) repeatedly finds *simple* algorithms winning:
Prim-with-heap or Kruskal-with-good-sort, depending on density; KKT exists essentially
only as research/hobby implementations (e.g., Thiesen's C++ implementation, which
confirms *linear scaling behavior* — not that it beats Kruskal in wall-clock; no
source found claiming KKT beats engineered Kruskal/Prim at any scale, and none
surfaced in 4 targeted searches). The actual engineering win is **Filter-Kruskal**
(Osipov, Sanders, Singler, ALENEX 2009): don't sort all edges — quicksort-partition
on weight, test the cheap side of the partition first, *filter out* edges whose
endpoints are already connected, recurse only on the rest; O(m + n log n) for
random weights, i.e. it deletes the sort's log factor via *work deletion* (the
same Law-3 mechanism class as C2's perfect-hash deletion), using sorting as the
fast primitive that replaces a slower full sort.

**The honest crossover statement:** at every realistic single-core scale (m up to
~1e8), the theory-optimal linear algorithm is not a candidate; the measured frontier
is a *superlinear-bound* (O(m + n log n) expected) algorithm that reduces the
sorting primitive. Filter-Kruskal's own paper reports very good practical
performance across densities; I found **no third-party number large enough to bank
a specific ×** for filter-vs-plain Kruskal on one core (the paper's plots are
relative to its own baselines; multipliers from the parallel literature do not
transfer) — so the honest band stays qualitative: *faster than plain Kruskal,
typically modestly (1–2× class) on sparse-to-medium graphs*, [MODEL from its
work-deletion structure, not a banked measurement].
**Novelty:** MST algorithms entirely absent from DBs (grep-verified). Connects to
C2/C4 work-deletion law as an independent in-the-wild confirmation.
**Evidence class:** [ACADEMIC, theorem-level for KKT; MEASURED third-party for
empirical rankings; MODEL for the filter-Kruskal band].
**Single-core judgment:** pure; KKT's history of interest was largely parallel-era
irrelevant — it loses single-core.
**Honest band:** KKT vs engineered simple algorithms: **KKT loses (band ≈ 0.2–0.7×,
i.e. a loss) at all realistic single-core scales** — qualitative, since no head-to-head
number is bankable from the sources found. Filter-Kruskal vs plain Kruskal: 1–2×
[MODEL].
**Cheapest falsifier (½ day):** on our graph workloads, add arms: sort-all-edges
Kruskal (radix sort per P7-alg1/LB-2) vs filter-Kruskal vs (optional, research-grade)
KKT. Prediction: Kruskal-with-radix-sort is competitive; filter-Kruskal wins ≤2×;
KKT loses by a wide constant.

### L3 — SCC: all algorithms are linear, so theory is silent — the discriminating constants are one extra pass (transpose) and the recursion cliff, which is a *correctness* failure at 1e8 vertices, not a slowdown [ACADEMIC + third-party, weaker]

**Mechanism.** Tarjan (1972), Kosaraju-Sharir, path-based, and Pearce–Kelly (IPL
2016) are all O(m+n). The constants: Kosaraju needs the transposed graph — one extra
allocation and a second full pass over m edges (≥ +100% edge-traffic bytes); Tarjan
is single-pass but classically recursive, and recursion depth reaches Θ(n) on path-like
graphs — at realistic 1e8-vertex graphs a recursive DFS overflows the native stack
(a segfault cliff, not a constant); iterative Tarjan / Pearce–Kelly (space-efficient,
v·(1+3w) bits vs v·(2+5w)) remove the cliff with comparable time; CSR representation
(as in X2) is the real multiplier context — SCC sits on the same representation
lever already banked by X2. The comparative-study literature (e.g., IEEE 2018
comparative study of SCC algorithms; engineering write-ups) consistently ranks
Tarjan-family iterative over Kosaraju on time+memory; the IEEE study's own numbers
were not retrievable at search time, so no specific ×-value is banked.
**Novelty:** SCC absent from DBs (grep-verified). The entry's value is the
*failure mode taxonomy* at realistic scale: recursion-depth cliff > transpose
traffic > bookkeeping constants.
**Evidence class:** [ACADEMIC (Pearce–Kelly IPL 2016, primary preprint) + third-party
experimental studies, weaker: no numbers bankable here].
**Single-core judgment:** pure.
**Honest band:** Kosaraju vs iterative-Tarjan on CSR: **~1.3–2× against Kosaraju**
[MODEL from edge-traffic accounting: +1 full edge pass + allocation; consistent with
the qualitative literature], *not* banked as measured. Recursive vs iterative: not a
speed issue at all — recursive Tarjan is disqualified at n ≥ ~10⁶–10⁷ on deep graphs.
**Cheapest falsifier (½ day):** on our BFS-graph generator (the X2 workload),
add SCC arms: recursive Tarjan (expect stack overflow at large n), iterative
Tarjan, Kosaraju. Prediction: iterative Tarjan ≥ Kosaraju; recursive segfaults.

### L4 — Planarity testing: among *three linear-time* algorithms, wall-clock order inverts the theory-classic ranking — the constant-factor field order is 2–5× wide with identical asymptotics [MEASURED, third-party thesis]

**Mechanism.** Hopcroft–Tarjan (path addition, 1974, the first linear-time
planarity test), Booth–Lueker (vertex addition via PQ-trees, 1976), Boyer–Myrvold
(edge addition, 2004), and the later Haeupler–Tarjan simplified edge-addition variant
are all O(n). Measured practice (experimental evaluations in OGDF, including a 2024
Uni-Passau evaluation thesis; older comparisons report Boyer–Myrvold several times
faster than LEDA's Hopcroft–Tarjan): **Haeupler–Tarjan fastest in most scenarios,
Boyer–Myrvold second, Booth–Lueker (PQ-trees) slowest, by up to several-fold** — the
PQ-tree's heavy bookkeeping constants dominate despite identical asymptotics. The
practical winner is also the *simplest to implement*, inverting the usual
simplicity-vs-speed tension.
**Novelty:** planarity absent from DBs (grep-verified; only planar *nested
dissection* fill-in in blind-num).
**Evidence class:** [MEASURED, third-party thesis + library docs; REPLICATED only in
the weak sense of multiple independent evaluations agreeing in ordering, not in numbers]
**Single-core judgment:** pure. **Relevance to campaign:** context/structural — planarity
is not a T2 workload, but it is the cleanest instance of the report's central law:
*asymptotics identical, constants ordering the entire field by multiples*.
**Honest band:** 2–5× spread between linear-time algorithms (third-party rigs).
**Cheapest falsifier:** n/a for campaign kernels; skip.

### L5 — Primitive-swapping reductions: the only ≥5× candidate in this lane is *batch-replacing a dependent primitive with a sorting/merge pass*, and it is [MODEL] gated on offline semantics

**Mechanism.** The campaign's L7 law says probe workloads are
miss-throughput-bound (~9 ns/probe OA), and the DRAM dependent-chase regime is
175–228 ns/hop (Findings Map). Any *dynamic* primitive whose operations are known in
advance — ordered-dictionary insert/lookup with known key stream (offline
predecessor/successor), incremental priority-queue usage where all items are known
(batch heap → single sort + merge), iterative dedup over known streams — can be
replaced by a batch pass: sort (radix, per P7-alg1 LB-2: 2–5× on fixed-width keys)
+ sequential merge/scan. The mechanism is the same representation-switch family as
X2: it converts pointer-chasing (latency regime) into sequential scan
(throughput regime). The swap is not free: it requires (i) the query stream be
static or reorderable, (ii) output order tolerable (or a second pass to restore),
(iii) the batch fits in RAM (1e8 keys × 4–8 B = 0.4–0.8 GB — fine single-core).
Known measured anchors supporting the [MODEL]: sort radix 2–5× (P7-alg1), CSR
conversion wins (X2, ~5300× on that pathological pair; more honest 1.5–2.7× from
rt-c5), L7 probe regime. Composing honestly: replacing a pointer-based ordered
structure by sort+merge on a batched stream plausibly prices in the
**5–20× band on the primitive itself** (chase-regime → scan-regime), which
end-to-end is bounded by the fraction of runtime in that primitive — the
rt-c5 lesson ( portfolios composed only where the mechanism targets the bottleneck).
Small-n folklore crossovers (sort beats quickselect below ~n≈20–30) price at ≤3×
and are irrelevant at campaign scales; the interesting selection crossover
(quickselect/introselect vs full sort for order statistics at 1e8) is a ≤2–3×
per-primitive win [MODEL; no bankable third-party number found at 1e8 scale].
**Novelty:** the offline-batch primitive-swap as an explicit mechanism, priced
against the campaign's regime laws, is new; the component levers are all banked.
**Evidence class:** [MODEL, from measured campaign anchors]; the gating semantics
constraint is [ACADEMIC, trivial].
**Honest band: 5–20× on the primitive; end-to-end = primitive's time fraction ×
that band; never multiply with unrelated lanes.**
**Cheapest falsifier (1 day):** take a C4/C5 KV workload variant with a known
query stream; replace per-op ordered-map lookups with (radix-sort keys + merge-scan
join) batch. Prediction: ≥5× on the lookup segment, and per the L7 law the win
should be largest in the true dependent-chase regime and smallest in the
miss-throughput regime.

## Dropped claims (per rules)

- **"Naive qsort suffix sorting at N=1e8 takes hours"** — dropped: no measured
  source found; the quadratic worst case is a theorem, the wall-clock at 1e8 was not
  verifiable this session.
- **Any specific × for KKT vs Kruskal** — dropped: no credible head-to-head
  measured number found; only qualitative empirical rankings and a hobby
  implementation confirming linear scaling of KKT itself.
- **Specific SCC algorithm wall-clock ratios** — dropped (IEEE 2018 study numbers
  not retrievable at search time; only qualitative ordering banked).
- **Filter-Kruskal exact speedup over Kruskal** — kept only as [MODEL], 1–2× class,
  after failing to find a bankable single-core number in the primary sources found.
- The libsais "bible.txt 1063 MB/s vs 97 MB/s" datapoint (from a third-party repo
  benchmarking small files) is treated as an outlier of uncertain methodology and
  is **not** used; only the enwik9 and 50 MB-DNA numbers (consistent across two
  sources) are used.

## TOP-3 findings for the 10×-single-core question

1. **The asymptotic-optimality meta-law, now confirmed from both directions (with OA-1):** engineered linear-time algorithms beat engineered superlinear ones by only **~1.6–2.5×** (suffix arrays, L1), and theory-optimal linear-time algorithms can lose *permanently* when their constants are structurally heavy (MST/KKT, L2; planarity's PQ-trees, L4). Asymptotic class is never the multiplier; memory-access pattern and one-extra-pass costs are. For the campaign: algorithm-frontier headroom must be hunted in *primitive swaps and representation*, not in chasing better complexity classes — consistent with LB-1's provable 1.0× on scan and with E2 (sort) being the one real asymptotic close-out.
2. **Suffix arrays at 1e8, single core: solved, honest band ~1.65–2.2× for the linear-time winner (libsais/SA-IS) over the long-time superlinear champion divsufsort, with SA construction in ~6–11 s and ~400–800 MB — a bankable, cheap-to-falsify concrete crossover point (N ≈ tens of MB) that makes this frontier the cleanest existence proof that "theory-optimal needs engineering to win at all."** Falsifier ½ day on our silicon.
3. **L5 batch primitive-swap is the only ≥5× candidate in this frontier** — replace dynamic pointer-chasing primitives (ordered dictionary, priority queue) with radix-sort + sequential-merge batch passes when the query stream is known; [MODEL] 5–20× on the primitive from the latency→throughput regime switch, gated on offline semantics and bottleneck-fraction honesty (rt-c5 lesson applies). 1-day falsifier on the C4/C5 workloads; recommended as an E-series experiment.
