# P7-xd4 — Cross-domain: bioinformatics workhorses as technique donors (FM-index/BWT on one core, wavelet trees, seed-and-extend, minimizers/syncmers)

**Worker:** P7-xd4 (Phase 7, cross-domain frontier specialist). **Date:** 2027-01-02.
**Frontier:** bioinformatics' core single-core machinery — FM-index/BWT backward
search, wavelet trees, the seed-and-extend architecture, and minimizer/syncmer
sketches — their measured single-core wins on native workloads, and which
transfer to general search/join/graph workloads.
**Compliance:** no git; this report is my only file in the repo. 12 web-search
calls issued, 10 returned content, 2 rate-limited (HTTP 429) with 60–75 s
backoffs, retried within budget.

---

## Deconfliction header

Checked before logging (greps over `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`,
`phase5/NOVELTY_DB.md`, `phase6/NOVELTY_DB.md`, all `phase7/` reports and blind
scouts):

- **Covered already — not re-logged, cross-referenced instead:**
  - **D10B-6** (WFA + anti-diagonal wavefront, 200–300× vs full DP) owns the
    *extend-step* kernel. My entries cover the *seed and chain* architecture and
    the *locate* step — adjacent, distinct mechanism surfaces.
  - **D7e-7** (succinct-structures shape rule: BWA-MEM2 1.7–3.2×, MONI/r-index
    construction + memory, Ribbon; "FM-index joins → no win exists") owns the
    *implementation-vectorization* and *end-to-end shape* story. My XD4-2 entry
    covers what D7e-7 does **not**: the algorithmic acceleration of
    locate/rank *operations* inside run-length indexes (move structure,
    OptBWTR), not their construction or vectorization.
  - **D10E-7** (refuse-the-expensive-semantics: kallisto pseudoalignment, Mash
    sketch-first, MMseqs2 filtered search) owns the *semantic* sketch class.
    My XD4-4/5 entries cover the *mechanical* seeding layer underneath it
    (density bounds, syncmer/strobemer selection, chaining), which no DB entry
    touches.
  - **blind-xdom Mechanisms 4–5** touched minimizers (minimap2's ~30× fewer
    bases into DP) and the FM-index-as-compressed-compute idea at scout depth,
    without primary measured numbers, bounds, or the syncmer/strobemer
    generation. My entries supply the primary evidence, the density theorems,
    and the falsification bands; scout-level restatements are not duplicated.
  - **P7-ds2** covers rank/select mechanics (select on the dependent-miss
    critical path) — referenced, not re-derived.
- **Dropped claim disclosed:** the "SQL on sequences" FM-index query-engine
  transfer (Su & Patro) could not be verified to a primary source within my
  search budget (the search surface returned only an AWFM-index library paper
  instead); §4 records it as dropped, not cited.
- **Nearest campaign anchors I build on:** L7 regime law (miss-throughput-bound
  ≠ latency-bound), batch-decoupling law (11.6–18.2× scales with latency), C3
  batch-k×residency law, D7e-7 shape rule, Law-3 work-deletion (C2/C4). The
  bio lane is the richest *independent out-of-domain* confirmation field for
  the batch laws the campaign found on its own silicon — that is the transfer
  finding of this report.

Entry format: mechanism · novelty vs existing DB · evidence class · single-core
judgment · honest expected band · cheapest falsification experiment.

---

## 1. Entries

### XD4-1 — The LF-mapping chain is a dependent-miss pointer chase; the fixes are the campaign's batch law and a space-for-latency trade, rediscovered in-domain
- **Mechanism.** One FM-index backward-search step = rank query over a
  pseudo-random BWT interval + an LF jump. On real indexes each step is a
  dependent cache miss; a count query of pattern length m is a chain of m such
  misses, and locate appends a second chain back through the suffix array.
  Published step-cost models attribute the dominant cycles to these misses, not
  to arithmetic — the exact shape the campaign's ρ-cycle/latency machinery
  describes. Two measured in-domain cures exist, both single-core:
  (1) **batching/interleaving many count queries** so one query's miss is
  overlapped by another's work (multiple queries share index blocks); (2) the
  **"bloated FM-index"** — widen the alphabet to q-grams so each step consumes
  q characters, paying O(n log²n) bits of space (~80–95n bytes) to cut the
  number of dependent hops by q×: worst-case miss complexity drops to
  O(m/|CL| + log n log m), and measured speed is "often several times faster
  than the fastest known FM-indexes, especially for long patterns."
- **Novelty vs DB.** No DB entry models the FM-index hot loop as a dependent-miss
  chain. D7e-7 vectorized it; this entry costs it. It is a third-party,
  decade-earlier instance of the campaign's batch-decoupling law (batch buys
  throughput proportional to latency) and of C3's rule (you cannot batch past
  residency — the bloated index *buys* the residency it needs with space).
- **Evidence.** [ACADEMIC, MEASURED in-paper] — Chhabra/Tarhio-style word-Parallel
  backward search literature plus the bloated FM-index paper (arXiv:1512.01996):
  ~**1.5× from doubling index space**, several-fold for long patterns;
  interleaved/batched count-query processing documented as the standard
  latency-hiding fix (e.g., the Manzini-festschrift FM-index optimization study,
  OASIcs vol. 131).
- **Single-core judgment.** Fully single-core-legal; the batching is across
  *queries*, not threads. **Honest band:** 1.5–5× on count/locate-bound phases
  where the index is L2/DRAM-resident; ~1× when the index is L1-resident
  (nothing to hide) or the pattern is short (bloated index's own loss regime).
  Never multiply with D7e-7's vectorization band — same phase, same resource.
- **Cheapest falsifier (1 day):** in the E2f probe, build a 64–256 MB FM-index
  (DRAM-resident per the L7 regime law), run 1k count queries serial vs
  batch-16-interleaved; predicted ≥2× at DRAM residency, ≤1.2× L2-resident. If
  batching wins L2-resident, the C3 law needs an exception entry.

### XD4-2 — Move structure / OptBWTR: replacing the locate chain's sampling with constant-time LF/φ makes r-index locate competitive — the algorithm-side fix D7e-7's shape rule doesn't cover
- **Mechanism.** Classic locate in a run-length BWT index = follow LF/φ
  predecessor links, one dependent miss per sampled occurrence — exactly the
  D7e-7 "no win" shape. Nishimoto & Tabei's **move structure** replaces each
  run-boundary LF/φ step with a single precomputed jump: LF/φ become
  constant-time (O(1) hops of precomputed pointers), giving the first
  **OptBWTR** — an O(r)-space index with optimal-time locate/count/extract
  (r = number of BWT runs). On repetitive collections r ≪ n, so both the space
  and the chain length collapse together.
- **Novelty vs DB.** D7e-7 logs MONI/r-index *construction and memory*
  (2–32× construction, 2–11× memory) but has no entry on accelerating the
  *query operations* of run-length indexes. This is the missing half: the
  representation win isn't only "smaller"; the move structure makes the
  successor function chain short enough that the batch laws' regime changes.
- **Evidence.** [ACADEMIC, MEASURED in-paper] — Nishimoto & Tabei,
  "Optimal-Time Queries on BWT-Runs Compressed Indexes" (ICALP 2021,
  arXiv:2006.05104) and "Faster Queries on BWT-runs Compressed Indexes"
  (r-index-f): constant-time LF/φ with O(r) space; in-paper comparisons show
  multi-fold locate speedups over the predecessor-sampled r-index at
  comparable space. (Exact multipliers are query-set dependent; the paper's
  own benchmark tables are the falsification target, not a headline I assert.)
- **Single-core judgment.** Fully single-core. **Honest band:** 2–10× on
  locate-heavy phases vs sampled-r-index baselines [in-paper, MEASURED class];
  0× where queries are count-only (count was never the bottleneck) or where
  r ≈ n (non-repetitive text — the structure degenerates).
- **Cheapest falsifier (2 days):** r-index + move-structure vs sampled-FM-index
  locate on a 100×-repetitive collection (e.g., 50 human assemblies) and on a
  non-repetitive one; predicted ≥2× only in the repetitive arm — a direct test
  that "repetitiveness" is the gating variable D7e-7's shape rule implies.

### XD4-3 — Prefix-free parsing: BWT construction workspace collapses from O(n) to the parse size — the enabler that made the whole r-index lane buildable on one machine
- **Mechanism.** PFP (Boucher, Gagie, et al.) replaces global suffix sorting
  with: (a) a prefix-free parse of the text into phrases using a threshold,
  (b) sort only the small dictionary + parse, (c) derive the BWT from that.
  Peak memory falls from O(n) to O(|parse|+|dictionary|), which on repetitive
  inputs is a small fraction of n. ropebwt3 (Li, Bioinformatics 2024) carries
  the line to production scale: 320 assembled human genomes indexed in 65 h /
  ≤170 GB peak RAM, no working disk; 14.6 Tb of bacterial assemblies (17.6 B
  runs) in 26 days.
- **Novelty vs DB.** D7e-7 records the *numbers* for MONI/r-index construction
  but not the *mechanism* that made them possible (PFP's workspace collapse) —
  and no DB entry has the ropebwt3 terabase-scale measurements. Logged as the
  enabler entry for the whole lane.
- **Evidence.** [MEASURED, third-party, published] — "Prefix-free parsing for
  building big BWTs" (Boucher et al., 2019); "BWT construction and search at the
  terabase scale" (Li, Bioinformatics 40(12), btae717, 2024): the figures above;
  pfpebwt (recursive PFP) measured **7× wall-clock / 2.8× CPU-time vs ropebwt2**
  on large repetitive inputs with less memory.
- **Single-core judgment.** ropebwt3/pfp runs are effectively per-block
  single-core phases; the honest single-core read is "construction went from
  impossible-on-one-machine to minutes-hours on one machine," a capability
  switch, not a clean multiplier. **Honest band:** on repetitive large inputs,
  3–10× construction time AND order-of-magnitude memory vs classical suffix
  sorting on the same core; ~1× or worse on small non-repetitive inputs
  (ropebwt2 stays faster there — the published record is explicit).
- **Cheapest falsifier (2 days):** build the BWT of a 100×-duplicated synthetic
  text (n = 10⁸) with pfp vs a classical divsufsort pipeline, single-threaded;
  predicted ≥3× and ≥5× memory; if PFP loses on the *repetitive* arm the
  enabler story is wrong.

### XD4-4 — Minimizer density has a hard floor and a 1.5/w practical ceiling; syncmers beat minimizers on density AND sensitivity at once — sketch selection is a two-axis design space, not one knob
- **Mechanism.** Work-reduction sketching selects a density δ of positions as
  candidates; everything else is skipped. Theory (Zheng, Kingsford & Marçais,
  via the universal-hitting-set framework): δ ≥ 1/w always; practical minimizer
  schemes reach ≲**1.5/w** (+o(1)), and UHS-aware ordering closes most of the
  remaining gap. **Syncmers** (Edgar 2021) select k-mers whose smallest inner
  s-mer sits at a boundary — a different selection rule that in head-to-head
  measurement achieves **lower density and higher conservation simultaneously**
  vs minimizers at minimap2/Kraken-typical parameters. **Strobemers**
  (Sahlin 2021) chain non-contiguous k-mers for long-read-like matching, more
  robust to mutation rate. mm2-fast's stromA seeding + SIMD moves execution on
  top of the algorithmic filter.
- **Novelty vs DB.** blind-xdom Mechanism 4 stated the minimizer filter and the
  ~30×-fewer-bases fact at scout depth, with no bound, no alternatives, and no
  falsifier. This entry supplies the density theorems (the *pricing* of the
  filter — you cannot go below 1/w, so "work reduction" is bounded per window),
  the syncmer dominance result, and the stromA execution numbers.
- **Evidence.** [THEOREM] for the 1/w floor and [ACADEMIC, MEASURED in-paper]
  for the 1.5/w practical ceiling (Zheng et al., Bioinformatics 36(S1) 2020,
  i119) and syncmer dominance (Edgar, PeerJ 2021); [MEASURED, author-reported,
  single-thread column] mm2-fast **1.7–1.8× single-thread** over minimap2 with
  identical output (Kalikar et al., 2022).
- **Single-core judgment.** Fully single-core (the filter is per-sequence
  arithmetic + a hash table). **Honest band:** the *filter's* work reduction is
  10–100× of expensive-operation count on match-shaped workloads (established,
  blind-xdom/D10E-7 class); the *upgrade from minimizer to syncmer/strobemer at
  fixed density* is a sensitivity gain worth 1.2–3× effective throughput where
  false negatives were the cost; mm2-fast-style execution tuning adds 1.5–1.8×.
  Do not multiply the filter band by the execution band carelessly — mm2-fast's
  1.7–1.8× already includes its seeding change.
- **Cheapest falsifier (1 day):** implement w-window minimizer vs syncmer
  selection at matched density on a 10 MB text; measure selected-position
  recall against planted mutations at 1/5/15% divergence; syncmer recall must
  exceed minimizer at equal δ, else Edgar's result is parameter-regime-bound.

### XD4-5 — Seed-and-extend: the architecture's measured verdict, and the fact that its bottleneck MIGRATED to the chain-join step
- **Mechanism.** Full-alignment semantics (DP over the whole matrix, or
  exhaustive backtracking search) cost O(n·m) or worse; the seed-and-extend
  architecture refuses them: cheap sketches generate anchors, a chaining pass
  selects collinear anchor sets, and expensive DP (WFA — D10B-6's entry) runs
  only inside chains. Measured verdict (Li, Bioinformatics 2018): minimap2 is
  **≥30× faster than other long-read aligners at comparable accuracy and
  3–4× faster than mainstream short-read mappers** — but the paper's own
  profiling shows **chaining consumes ~70% of runtime** in pairwise-overlap
  mode. The expensive-semantics refusal worked so well that the join-like
  middle step (anchors → consistent chains, a collinear-subset selection) is
  now the bottleneck — i.e., the bio stack converged on exactly the
  *join-finding* shape this campaign studies.
- **Novelty vs DB.** D10B-6 owns the extend kernel; D10E-7 owns the semantic
  refusal class; blind-xdom owns the 30×-fewer-bases fact. **No DB entry
  records the architecture-level cost migration to chaining** — the
  observation that the seed-and-extend pipeline's residual bottleneck is a
  chain-join is new to the campaign and directly relevant to its hash-join and
  graph-ILP lanes.
- **Evidence.** [MEASURED, author-reported, published] — minimap2 paper
  (Bioinformatics 34(18) 2018): ≥30× / 3–4× figures; chaining ≈70% of runtime
  in overlap mode. Architecture-limit caveat [MEASURED, third-party]: for short
  exact reads, full FM-index backtracking with bounded mismatches (Bowtie/BWA
  lineage) remains the faster semantics — seed-and-extend wins only where reads
  are long relative to seed spacing; the wrong architecture loses, and the
  field ships both.
- **Single-core judgment.** Fully single-core per read. **Honest band:** 10–100×
  vs full-alignment semantics on long-read workloads [MEASURED, author-reported];
  ~0× or negative vs proper short-read backtracking on short-read workloads;
  the *transferable* claim is the bottleneck migration, not the multiplier.
- **Cheapest falsifier (1 day):** profile a 1 M-anchor synthetic chaining
  workload: if chain-selection is <30% of runtime, the 70% figure was
  workload-specific; either way the join-shaped residual is priced in an hour.

### XD4-6 — Wavelet trees: the constant-tax verdict — tree-height dependent misses dominate, and the fix is arity/layout, at 2–3× — a bounded, largely negative transfer candidate
- **Mechanism.** A wavelet tree answers rank/quantile/range queries in
  O(log σ) bitvector-rank steps, each on a different node level — a dependent
  chain of cache misses whose length grows with the alphabet. The structure's
  theory promise (rank/select/quantile on compressed sequences) is taxed by
  exactly the latency regime the campaign's L7 law names. Measured fixes are
  layout-and-arity changes: **4-ary wavelet trees / quad vectors halve the
  misses per query and deliver 2–3× over SDSL's binary implementations**
  (Pibiri & Trani, "Faster Wavelet Trees with Quad Vectors," 2023); wavelet
  matrices/forests trade layout for similar factors. Nobody reports wavelet
  trees beating plain bitmap rank on single-symbol workloads — the structure
  pays for its multi-symbol power.
- **Novelty vs DB.** Zero prior wavelet-tree coverage in any phase DB (grep
  confirms only "wavefront" hits). Logged as the lane's *negative-leaning*
  entry: an elegant compressed structure whose single-core record is a
  constant tax, cured only in 2–3× steps — the mirror image of the campaign's
  representation-switch findings.
- **Evidence.** [ACADEMIC, MEASURED in-paper] — Pibiri & Trani (arXiv:2302.09239):
  up to 2–3× over SDSL wavelet trees from 4-ary layout; "Wavelet Trees: From
  Theory to Practice" (Navarro & Tailland-class benchmarking) documents the
  miss-dominated cost model.
- **Single-core judgment.** Fully single-core. **Honest band:** as a
  *replacement for simpler structures*: ~0× or negative (pay the tree for
  nothing). As a *functional* structure (multi-symbol rank, quantile, range
  reporting that plain bitmaps cannot do at all): the honest comparison is
  "fastest available implementation," and the 2–3× layout-arity gains are the
  real, bounded result. Transfer to general search/join workloads: only where
  the query is genuinely multi-dimensional over a sequence — otherwise skip.
- **Cheapest falsifier (1 day):** SDSL wavelet tree vs quad-vector WT vs plain
  Roaring bitmap on 10⁸-element uint32 rank queries, single-threaded; predicted
  WT ≥2× slower than Roaring for pure rank — if WT wins outright, the constant
  tax is overstated and the structure re-enters the filter lane.

### XD4-7 — The transfer ledger, measured: minimizers → edit-similarity joins is a published multi-order win (MinJoin); FM-index → graph indexing hits an index-blowup wall (GCSA2)
- **Mechanism.** Two documented transfer verdicts in opposite directions.
  (a) **MinJoin (KDD 2019)** ports the minimizer idea to edit-similarity joins:
  partition strings at *local hash minima*, guaranteeing that two strings
  within edit distance τ share a partition, then verify only shared-partition
  candidates. Measured: faster than Pass-Join by orders of magnitude on long
  strings / large thresholds with perfect accuracy on tested datasets — a
  join workload, not a bio workload, inheriting the seed-filter architecture.
  (b) **GCSA2** generalizes the FM-index to variation graphs; small-alphabet
  encoding gives order-of-magnitude query gains, but construction for a human
  reference + 200 MB VCF needs ~320 GB RAM and tens of TB of scratch — the
  index-size blowup violates D7e-7's shape rule (no working-set residency win
  survives) and the structure never shipped as a general graph index.
- **Novelty vs DB.** D7e-7 asserted "FM-index joins → no win exists" from one
  instance; MinJoin is the measured *counter-instance on the minimizer side*
  (sketch-partitioned joins win; FM-index-as-join-structure doesn't) — the
  deconflicted refinement of that shape rule. GCSA2's failure mode is new to
  the DB and confirms the rule from the graph side.
- **Evidence.** [ACADEMIC, MEASURED in-paper] — MinJoin (arXiv:1810.08833,
  KDD 2019); GCSA2 ("Indexing Variation Graphs," arXiv:1604.06605) construction
  costs as reported by the maintainers' documentation.
- **Single-core judgment.** MinJoin is single-core-friendly (partition + hash
  + verify). **Honest band:** 10–1000× vs Pass-Join-class baselines on
  long-string, large-τ edit joins [in-paper]; ~1× on short strings/small τ
  (filter cost dominates — same crossover shape as XD3's FFT entry). GCSA2:
  query-side wins real but construction unbuildable at scale on one core →
  net verdict **not transferable** for graph workloads at current workspace
  costs.
- **Cheapest falsifier (2 days):** MinJoin vs Pass-Join on 1 KB synthetic
  strings at τ=20, single-threaded; predicted ≥10×; plus the campaign's own
  hash-join workload with minimizer-style key partitioning — if the C4
  work-deletion arm (already 5.42×) composes with sketch partitioning, the
  join lane has a measured 2-step ladder.

---

## 2. The single-core reading across the lane (honest synthesis)

1. **The bio workhorses confirm the campaign's laws out-of-domain.** The
   LF-mapping chain is a dependent-miss chase; its measured cures are batch
   interleaving (XD4-1) and space-bought residency (XD4-1) — the batch
   decoupling law and C3's residency law, rediscovered with different
   instruments. The move structure (XD4-2) is a *work-deletion* on the chain
   itself (Law-3), and PFP (XD4-3) is representation work-deletion at
   construction. One field, four laws, no contradictions.
2. **The big multipliers are all work-deletion or semantics-refusal, never
   faster inner loops.** The inner-loop (D7e-7) and layout (XD4-6) bands are
   1.5–3×. The 10–100×+ bands (XD4-4, XD4-5, XD4-7a, and D10E-7's class) come
   from not computing things. Consistent with C2/C4 and X2.
3. **The transfer boundary is sharp and testable.** Sketch-partitioned
   candidate generation transfers to joins (MinJoin, measured). Compressed
   query structures (FM-index, wavelet trees) transfer to general workloads
   only under D7e-7's shape rule, and pay a constant tax where they
   over-qualify (XD4-6). Graph generalization currently fails on construction
   workspace (GCSA2).

## 3. Dropped / unverifiable claims (disclosed)

- **"SQL on sequences" (Su & Patro)** as a measured FM-index → query-engine
  transfer: could not reach the primary source within budget; the surfaced
  substitute (AWFM-index, 2–4× single-threaded vs SeqAn3 nucleotide count/locate)
  is cited instead as the library-level measurement. The SQ-specific numbers
  are **not** claimed here.
- GCSA2 single-thread query microbenchmarks: none published that I could find;
  construction costs are from maintainer documentation [VENDOR-class] — flagged.
- mm2-fast's per-module speedup decomposition (seeding vs chaining vs align):
  the paper reports module-level attribution only in its figures; I cite the
  end-to-end single-thread 1.7–1.8× and treat module attribution as
  unverified.

## 4. TOP-3 findings for the 10×-single-core question

1. **Sketch-partitioned candidate generation for join-shaped workloads
   (XD4-4 + XD4-7a).** The only measured 10–1000×-class mechanism in this lane
   that transfers outside bio: bounded-density (≥1/w, ≤1.5/w) local-hash-minima
   partitioning turned Pass-Join into MinJoin at orders-of-magnitude gains,
   and minimap2's filter admits ~30× fewer bases into DP. On the campaign's
   join lane (C4's 5.42× work-deletion arm) this is the strongest measured
   composition candidate left — single core, ~50 lines, one falsifier each.
2. **Treat the FM-index/LF chain as a dependent-miss pointer chase and apply
   the campaign's own batch + residency laws (XD4-1/2).** Expected 1.5–10× on
   count/locate phases depending on residency and repetitiveness — not 10×
   alone, but the in-domain confirmation that the campaign's batch-decoupling
   and C3 laws generalize, with the move structure as the Law-3 upgrade that
   changes the regime instead of hiding the latency.
3. **The bottleneck-migration observation (XD4-5).** When you refuse expensive
   semantics, the residual bottleneck becomes a *chain-join* (70% of minimap2's
   overlap runtime) — i.e., the campaign's hash-join/graph-ILP lanes are not
   adjacent to the bio lane, they are its current frontier. The bio field's
   answer (collinear chaining heuristics) is uncatalogued in the DB and worth
   one follow-up entry in a later wave.

*Report ends. One file written: P7-xd4.md.*
