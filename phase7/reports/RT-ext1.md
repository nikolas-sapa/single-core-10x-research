# RT-ext1 — External red-team attack on the Phase-6 algorithm-canon closure claims

**Reviewer:** RT-ext1 (external; did not produce the research under attack)
**Date of review:** 2027-01-02 (independent searches and primary-source fetches performed fresh)
**Targets:** `phase6/SYNTHESIS.md` (all four addenda), `phase6/d6-algo5.md`, `phase6/d6-algo6.md`.
**Claims under attack:**

- **C-A** (d6-algo5 §3, echoed in SYNTHESIS Addendum 5): "the standard-algorithm canon for the T2 shapes is **effectively closed for ≥2× suite-wide multipliers**" (BFS, sort, hash join, scan, grep, SSSP).
- **C-B** (d6-algo6 §6): "The Algorithms division is **closed after wave 6**… No other ≥2×-class mechanism in the algorithm space is visible from wave 6's vantage."
- **C-C** (citation integrity of the closure evidence): the audits' specific cited measurements say what the audits claim.

**Method:** 11 independent web searches (independent of the audits' 13+6), plus ~12 primary-source fetches and full-text reads (Balkesen TKDE'13 PDF, Zhao et al. SIGMOD'25 arXiv HTML, Siebert arXiv HTML, driftsort writeup, lcs147/bmssp README, Castro et al. arXiv:2511.03007 v3, logtwothirds README, orlp.net Anchorsort, XAV/RE# abstracts, MultiTable, arXiv:2602.07868). Everything below was re-derived from primary sources, not from the campaign's files.

---

## Verdict summary

| # | Claim | Verdict |
|---|---|---|
| C-A | Standard-algorithm canon (T2 shapes) closed for ≥2× suite-wide multipliers | **WEAKENED** (directionally supported; two supporting citations defective; closures already stale at write-time) |
| C-B | Algorithms division closed; no other ≥2×-class mechanism visible in the algorithm space | **REFUTED as written**; **SURVIVES** only in its scoped form ("closed at mechanism-class granularity for the current T2 kernels, pending four staged falsifiers") |
| C-C-1 | Balkesen TKDE'13 radix-join numbers booked as single-thread | **REFUTED** (numbers real, single-thread label false) |
| C-C-2 | Zhao SIGMOD'25 2–7× / RPT 1.54–1.56× on TPC-H/JOB | **SURVIVES with a citation defect** (2–7× verbatim; geomeans misattributed to the wrong suites) |
| C-C-3 | BMSSP "Dijkstra ~7× faster on road networks" per lcs147/bmssp | **WEAKENED** (direction survives; the 7× figure is untraceable; primary sources say 3–4×, community best-engineered says 1.1–2.0×) |
| C-C-4 | Siebert in-place-merge negative, "ESA'24/SOSA'25 lineage" | **WEAKENED** (numbers verified; venue claim refuted by the paper's own footnote — thrice rejected) |
| C-C-5 | DriftSort ">2× vs Rust Timsort, equal comparisons, superscalar small-sort" | **SURVIVES** (verified verbatim in the primary writeup) |

---

## 1. Is the closure claim supported, or was the suite defined to make it true?

### 1.1 The definitional structure of the claim

The claim C-A is scoped by three qualifiers that each do independent work:

1. **"T2 shapes"** — the suite is hash join, BFS, sort, scan, grep, as chosen by the campaign. This is a *probe/enumeration-shaped* suite (the campaign's own e-wdcensus finds the data-structure lane's hot loops are "structurally ~100% probe-shaped"). Any workload class whose hot loops are not probe-shaped (dense numeric — the campaign's own T1, at 1.50× measured; graph kernels in the GNN era; retrieval/ANN; edit-distance DP; SSD-resident segments) is outside the claim by construction.
2. **"suite-wide"** — a mechanism that is ≥2× on a segment but absent from the suite (or whose segment share is small) cannot be "suite-wide."
3. **"standard algorithm"** — mechanisms that change the algorithm are in scope, but the division's own biggest finds (external-memory tier, HNSW ANN, bit-parallel DP) are declared *not* canon because they are "not on the campaign's current kernels."

Attack result: **the claim is not circular, but it is self-scoping to the point of near-vacuity.** The audits themselves stage three entries that are ≥2×-class mechanisms in the *algorithm space* (EM tier ~30–100× interface band; HNSW ~14× wall-clock at 0.95 recall; Myers bit-parallel DP ~4–16× on its segment) and then close the division on the grounds that these are not "suite-wide on the campaign's current kernels." That is the "define the suite" move: the division's own final report simultaneously (a) lists ≥2×-class mechanisms and (b) asserts none are visible. d6-algo6's exact sentence — "No other ≥2×-class mechanism in the algorithm space is visible" — is contradicted by the three entries in the same document. The scoped form ("closed at mechanism-class granularity for the current T2 kernels, pending the four staged falsifiers") survives; the unscoped sentence does not.

### 1.2 Independent sweep for post-2024 breakthroughs the audits missed

Eleven searches across sort/join/scan/grep/BFS/SSSP/hashing. Findings, ordered by damage:

**M1 — Anchorsort (orlp.net, 2026-12-31). REFUTATION-BY-TIMING of C-A's sort closure.** A novel stable, in-place, worst-case O(n log n) sorting algorithm published **one day before** the audit's 2027-01-01 date, by **the same author (orlp) whose GlideSort the audit itself cites** (D6-algo5-1 uses orlp's GlideSort for its ~3× anchor). The blog states explicitly: "No attempt is made at making it run fast in practice, its purpose is to be understandable" — so it does not by itself add a multiplier. But it falsifies the *form* of D6-algo5-2's verdict: "the class closes… this prevents a future worker re-deriving" a stable-in-place win. A permanent class closure was stale within ~24 hours of being written, in the exact class it closed, from an author already inside the audit's citation list. ForSort (community, r/algorithms 2024/25) makes an explicit *fast, adaptive, stable, in-place O(n log n)* claim in the same class. The sort canon was not closed; it was closed-at-instant-of-writing.

**M2 — arXiv:2602.07868, "A Faster Directed Single-Source Shortest Path Algorithm" (Duan, Mao, Shu, Yin; submitted 2026-02-08).** Eleven months before the audit's date, four of the five BMSSP authors sharpened their own bound to O(m√(log n) + √(mn log n log log n)) ≈ O(m√(log n log log n)) sparse. D6-algo5-3's watch-list ("if constants ever come within 2×…") was never updated; no wave-6 worker re-checked the SSSP theory lane it had declared "closed (negative-in-practice, watch-list)." The practice verdict is probably unaffected (constants are the problem, and this paper improves asymptotics, not constants) — but a "closure audit" that misses its own watch-list item's successor paper by 11 months demonstrates the sweep's search budget (6 queries for the final closure wave) is not adequate for the closure standard it claims.

**M3 — RE# (OOPSLA/PACMPL 2025, doi 10.1145/3704837) and XAV (arXiv:2403.16533, 2024).** d6-algo5-6 closed grep as "no new mechanism (no new prefilter species, no new automaton-width trick) surfaced." RE# is a *derivative-based* (Brzozowski) matching engine, peer-reviewed, measured competitive to significantly faster than RE2/Hyperscan-class engines on some workloads — it is neither a prefilter nor an automaton-width trick; it is a different automaton-construction mechanism. (XAV is FPGA-CPU — correctly out of scope under the campaign's purity rule, but also unlogged.) RE# does not demonstrate ≥2× suite-wide, so C-A's grep closure is *weakened*, not refuted: the closure's stated search criterion ("the regex-engine literature") was narrower than its claim.

**M4 — MultiTable (arXiv:2609.39233, Sept 2026): up to 2.1× throughput vs hashbrown/SwissTable at load factor 1.0**, plus the 2025 non-greedy open-addressing results and PtrHash (minimal perfect hashing at RAM throughput, 2025). The SYNTHESIS Addendum-4 division closures include "data structures (no uncovered hash quadrant)" and the algorithm audits' hash-lane grep lists contain no `minimal perfect hash`, `ptrhash`, `non-greedy`, or `multitable` terms. MultiTable's 2.1× is segment-level (hash-probe segment) and baseline-relative (vs hashbrown, which the campaign's rt-c5 fair baseline may already approach) — so it does not refute C-A — but "no uncovered hash quadrant" is stated more strongly than the evidence supports.

**M5 — GNN-era graph kernels.** My targeted search surfaced BLEST (2025, tensor-core BFS) and the 2024–25 line of GPU/tensor-core BFS work — all accelerator-based and correctly out of scope for one CPU core. **No CPU-side ≥2× suite-wide BFS mechanism surfaced in my independent sweep either.** This part of C-A *survives my independent attack*.

**M6 — "Universal optimality of Dijkstra via beyond-worst-case heaps" (Haeupler, Hladký, Rozhoň, Tarjan, Tětek; FOCS 2023, IEEE proceedings 2024, arXiv:2311.11793).** A major SSSP-theory artifact adjacent to the audit's named "2024–25 Dijkstra improvements" check, never named in any D6 report. It *supports* the campaign's conclusion (Dijkstra with a proper heap is universally optimal — no work-deletion win available in the ordering), but its absence shows the SSSP sweep was not systematic.

**M7 — Data Chunk Compaction in Vectorized Execution (Qiao & Zhang, SIGMOD 2025).** Up to 63% on JOB/TPC-H/TPC-DS in DuckDB — a join-pipeline phase (chunk compaction after chunk-reducing operators) that does not appear in d6-algo5-5's "every phase of the join (partitioning, build, probe, filter, code-domain) has an entry" inventory. <2×, so no refutation; another completeness defect.

### 1.3 Rate-of-evidence problem

The two closure waves rest on **13 + 6 = 19 search queries total** for closing an entire algorithm division, with named named-checks resolved by single queries. My independent review needed 11 queries plus 12 primary fetches to find seven unlogged artifacts (M1–M7), one of which (M1) falsified a closure verdict within a day. The closure standard ("closed at mechanism-class granularity", "prevents future re-derivation") is a claim about *the future*, and the sort-canon history inside the audit's own window (DriftSort shipped Aug 2024, Anchorsort Dec 2026) shows the mechanism-class inventory of standard sorting turns over faster than the audit process. Closures of this kind should be dated and auto-expiring, not permanent negatives.

---

## 2. Citation checks against primary sources (C-C)

### C-C-1 — Balkesen–Teubner–Özsu–Schindler, TKDE 2013 (D6-algo5-5) — **REFUTED as booked**

Primary source fetched and read in full (cs.uwaterloo.ca/~tozsu/publications/other/hash-joins-tkde-final.pdf).

- The numbers are real: "Radix join is approximately 3.5 times faster than no partitioning on Intel machines and 2.5 times faster on AMD and Sun machines" (Workload B), and ~25% for Workload A — exactly as the audit states.
- **But the audit's purity booking is false.** D6-algo5-5 states: "All numbers single-socket/single-thread configurations reported in-paper" and "the cited comparison is single-thread." The primary text says the Figure-10 experiments those numbers come from used "Using 8 threads on Nehalem, 16 threads on Sandy Bridge and AMD, and 64 threads on Niagara." The headline 3.5×/2.5× radix-vs-no-partitioning comparison is a **multi-threaded** measurement. Single-thread data exists elsewhere in the paper (the scalability section), but the specific booked numbers are not single-thread. Under the campaign's own single-core purity rule this entry should have carried a purity flag; it was instead booked "Pure, no flags." The audit's honest de-rated band (1.5–2.5× vs a good baseline) may still hold, but it is now a *hypothesis*, not a measured single-thread anchor.

### C-C-2 — Zhao et al., "Debunking the Myth of Join Ordering," SIGMOD 2025 (D6-algo5-5 composition data point) — **SURVIVES, with a citation defect**

Primary source fetched (arXiv:2502.15181v1, full text).

- The quote is verbatim in the primary: "the SIMD version of Bloom probes outperforms vectorized hash probes by 2−7×. The performance gap grows as the size of the hash table / Bloom filters increases." Verified.
- **Defect:** the audit says "their RPT… beats DuckDB **1.54–1.56× geometric mean on TPC-H/JOB**." The paper's actual geomeans are **1.53× (TPC-H), 1.46× (JOB), 1.56× (TPC-DS), 1.54× (DSB)**. The audit attributed the top of the range to the two benchmarks where RPT is actually weakest (JOB is 1.46, below the audit's range floor). The mechanism and magnitude survive; the specific suite attribution is wrong.

### C-C-3 — BMSSP practice-negative anchor "Dijkstra ~7× faster on road networks" (D6-algo5-3) — **WEAKENED**

- lcs147/bmssp exists (header-only C++, Lucas Castro et al.) and does report Dijkstra faster — but its README table shows ratios of **3.0–4.2× on random graphs**, not ~7× on road networks, and defers to arXiv:2511.03007.
- arXiv:2511.03007 (the detailed benchmark paper by the same authors, fetched, v3) states: "**Dijkstra's algorithm remains 3 to 4 times faster in all tested scenarios**" across random, grid, and USA road networks up to 10M vertices. I found no ~7× road-network figure in either source.
- An independent third implementation the audit also cites (primaryaesthetics/logtwothirds, fetched) measures the faithful implementation **26–128× slower** and the best-engineered variant **~1.1–2.0× slower** (USA-road-d.NY: ~2.0×) — materially different from "~7×."
- The direction of the verdict (theory broke the barrier; practice says Dijkstra wins) **survives** on all three primary sources. The number is wrong or untraceable — ironic given the audit's own headline "verify-or-drop precedent," in which it dropped an unsourced "2.7×" claim for exactly this reason, while booking its own unsourced "~7×."

### C-C-4 — Siebert in-place mergesort, arXiv:2509.24540 (D6-algo5-2) — **WEAKENED**

- Paper exists; the performance numbers are verbatim in the primary: in-place variant is "a factor between 2.0 and 3.1 slower than the traditional Mergesort implementation, or a factor of 2.6 to 4.0 slower than the optimized Quicksort." Verified (the audit's "incl. Timsort" gloss is the audit's own addition — the paper compares against optimized Quicksort).
- **Refuted sub-claim:** the audit describes it as "arXiv:2509.24540, **ESA'24/SOSA'25 lineage**." The paper's own footnote states: "This publication was submitted to ESA 2024, to SOSA '25 and again to ESA 2025, but **got rejected all the time**." It is a thrice-rejected, unrefereed preprint booked as [MEASURED, in-paper] support for a permanent class closure, with a false provenance claim about peer-review lineage. The negative direction is plausibly correct (and my M1 shows the class reopening anyway), but the citation as written misrepresents the source's status.

### C-C-5 — DriftSort writeup (D6-algo5-1) — **SURVIVES**

Primary writeup fetched (Voultapher/sort-research-rs, driftsort_introduction, Zen 3 section): "random sees a more than 2x improvement, despite performing roughly the same number of comparisons. This is primarily caused by a significantly faster small-sort that makes more effective use of the superscalar CPU capabilities." Exactly as the audit characterized (same conclusion, equal comparisons, superscalar small-sort mechanism).

---

## 3. Verdicts per claim

### C-A — "Standard-algorithm canon has no remaining ≥2× suite-wide single-core mechanism" (T2 shapes) — **WEAKENED**

- **Supported:** my independent sweep found no post-2024 CPU single-core mechanism that is simultaneously (a) in the standard-algorithm canon of the five T2 shapes, (b) ≥2×, and (c) suite-wide. The strongest near-misses are segment-level (MultiTable 2.1× on the hash-probe segment; radix partitioning 1.5–3.5× vs its own baselines). The GNN-era graph-kernel probe (BLEST et al.) surfaced only accelerator work, correctly out of scope.
- **Weakened by:** (i) the closure's evidentiary base (19 total search queries across both closure waves) is too thin for a claim of permanence, and my 11-query sweep immediately surfaced seven unlogged artifacts (M1–M7); (ii) the sort closure was falsified-in-form within one day of being written (Anchorsort, by an author the audit cites); (iii) the SSSP watch-list was stale by 11 months at write time (arXiv:2602.07868); (iv) two of the six load-bearing citations carry factual defects (C-C-1, C-C-4) — a closure built partly on misbooked evidence does not earn "closed with evidence" status; (v) the "suite-wide" qualifier is defined by a suite the campaign itself composed from probe-shaped kernels, so the claim is true partly by construction of the suite.
- **Required repairs:** re-issue C-A as a dated, expiring verdict; add Anchorsort/ForSort to the sort lane as watch-list members; add arXiv:2602.07868 to D6-algo5-3's watch-list; strip the single-thread label from D6-algo5-5's Balkesen numbers and add a purity flag; correct the venue lineage for Siebert; correct the RPT geomean attribution (TPC-H 1.53, JOB 1.46); add RE# as a grep-lane completion note; log MultiTable/PtrHash in the hash-lane deconfliction appendix.

### C-B — "Algorithms division closed after wave 6; no other ≥2×-class mechanism visible in the algorithm space" — **REFUTED as written; SURVIVES in scoped form**

The sentence is self-contradicted by its own document: D6-algo6 stages three ≥2×-class unmeasured mechanisms in the same report (EM tier ~30–100× interface band; HNSW ~14× wall-clock at 0.95 recall above crossover; Myers bit-parallel DP ~4–16× segment-level), and my sweep adds at least three more visible ≥2×-class items (MultiTable 2.1×, Anchorsort/ForSort class, plus the unmeasured BMSSP-successor constants). What survives is the report's own hedge: 10 of 18 sub-areas genuinely closed, four real gaps staged with falsifiers, closure "at mechanism-class granularity… on the campaign's current kernels." That scoped statement is honest and my attack found no *additional* whole-mechanism-class gap beyond those four. The unscoped closure sentence ("The Algorithms division is closed") should be struck or date-stamped.

### C-C — Citation integrity — **MIXED**: C-C-5 SURVIVES; C-C-2 SURVIVES with a defect; C-C-3, C-C-4 WEAKENED; C-C-1 REFUTED

Rate: 1 refuted booking (a multi-thread number booked single-thread under a purity-ledger "no flags" entry), 2 weakened (an untraceable quantitative anchor; a false venue-lineage claim on a rejected preprint), 1 minor numeric misattribution, 1 clean. For closure audits whose entire product is evidentiary hygiene, a 1/5 hard-failure rate on the entries I sampled (sampled non-randomly, weighted toward load-bearing entries) is a material finding.

---

## 4. Bottom line for the Phase-7 synthesis

The Phase-6 closure program's *direction* holds: nothing in my independent sweep produces a ≥2× suite-wide single-core standard-algorithm mechanism the campaign missed, and the campaign's own composition arithmetic (Addendum 4: measured portfolio 2–5× on fair baselines; 10× only under work-deletion/representation-saturation/serial-chase regimes) is untouched by anything I found. But the closure **verdicts** over-claim: they are unscoped, undated, partially built on misbooked citations, and one was already stale the day after it was written. Recommend Phase 7 treat "canon closed" as "canon closed as of 2027-01-01, scoped to the T2 kernel suite, with five staged falsifiers and a dated watch-list" — and never as a permanent negative.

## Appendix — key primary sources used (independent of the campaign's files)

1. Balkesen, Teubner, Özsu, Schindler, "Main-Memory Hash Joins on Modern Processor Architectures," TKDE 2013 — https://cs.uwaterloo.ca/~tozsu/publications/other/hash-joins-tkde-final.pdf (Fig. 10 thread counts; §6.1 3.5×/2.5×/25%).
2. Zhao et al., "Debunking the Myth of Join Ordering," SIGMOD 2025 — https://arxiv.org/html/2502.15181v1 (§5.5 2−7×; Table geomeans 1.53/1.46/1.56/1.54).
3. Duan, Mao, Mao, Shu, Yin, "Breaking the Sorting Barrier…," STOC 2025 — https://arxiv.org/abs/2504.17033; Duan, Mao, Shu, Yin, "A Faster Directed SSSP Algorithm," Feb 2026 — https://arxiv.org/abs/2602.07868.
4. Castro, Clementino, de Freitas, "Implementation and Brief Experimental Analysis of the Duan et al. (2025) Algorithm…," arXiv:2511.03007v3 — "Dijkstra… 3 to 4 times faster in all tested scenarios"; repo https://github.com/lcs147/bmssp (README ratios 3.0–4.2×).
5. logtwothirds (independent Rust/Python BMSSP benchmark) — https://github.com/primaryaesthetics/logtwothirds (faithful 26–128× slower; best-engineered 1.1–2.0× slower).
6. Siebert, "Simple in-place yet comparison-optimal Mergesort," arXiv:2509.24540 (footnote: rejected from ESA 2024, SOSA'25, ESA 2025; §4: 2.0–3.1× / 2.6–4.0× slower).
7. orlp, "Anchorsort: Simple Stable In-Place O(n log n) Sorting," 2026-12-31 — https://orlp.net/blog/anchorsort/.
8. driftsort introduction writeup — https://github.com/Voultapher/sort-research-rs (Zen 3 u64 10k: >2×, equal comparisons, superscalar small-sort).
9. RE#, PACMPL/OOPSLA 2025 — https://dl.acm.org/doi/10.1145/3704837; XAV, arXiv:2403.16533 (FPGA — out of scope).
10. MultiTable, arXiv:2609.39233 (2.1× vs hashbrown at LF 1.0); Haeupler et al., "Universal Optimality of Dijkstra…," arXiv:2311.11793 / FOCS.
