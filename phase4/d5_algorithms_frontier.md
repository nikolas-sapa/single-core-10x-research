# Phase 4 — Division 5: Algorithm / Math / Representation Frontier (beyond NOVELTY_DB)

Scope: learning-augmented algorithms, quantum-inspired *classical* algorithms, sketching
end-to-end, FM/BWT beyond search, SWAR for non-numeric code, monotone/log-structured reuse,
ZDD/BDD symbolic enumeration, fractional cascading, cache-oblivious, online-with-predictions.
Excluded per instructions: incremental/compressed/graph-algebra (already catalogued).

Hunt method: 14 web searches, citation-chasing through VLDB/SIGMOD/JEA/ACM venues and
production artifacts. Two search threads hit rate limits and were retried; two threads died
for lack of verifiable evidence (dropped per campaign rules — see §6).

---

## 1. DISCOVERY — Error-bounded learned lookup (learning-augmented binary search), with the *real* lever being footprint, not prediction

**Mechanism.** Learning-augmented binary search stores a per-key predicted position; a
lookup does one probe at the prediction and then searches a window of size 2η (η =
prediction error), giving O(log η) probes instead of O(log n) — with a hard robustness
fallback to O(log n) when the window misses. Consistency/robustness tradeoffs are provable
(Mitzenmacher & Vassilvitskii, NeurIPS 2018 tutorial; CACM 2022 survey, dl.acm.org/doi/10.1145/3528087;
arXiv:2411.16030, "Binary Search with Distributional Predictions", 2024).

**Why Phase 1–3 missed it.** The campaign priced representation switches (GraphBLAS, CSR)
and compressed execution, but treated "learned indexes" as ML hype and never priced the
*error-bounded guarantee* as a composable multiplier: unlike other learned components, this
one degrades gracefully and provably, so it can sit in a portfolio without tail risk. Phase
1–3 also never connected index class to the cache-footprint account.

**Strongest evidence.**
- PGM-index (Ferragina & Vinciguerra, SIGMOD 2020): [MEASURED] 1.13–1.71× faster than
  B+-tree lookups single-core across most workloads, **with up to 83× less space (static)
  / 1140× (dynamic)** — the footprint reduction is itself a cache-residency multiplier the
  benchmark's time column understates.
- Wongkham et al., "Are Updatable Learned Indexes Ready?", PVLDB 15(11), 2022 (arXiv:2207.02900):
  [MEASURED] ALEX/LIPP beat B+-trees in >80% of data×workload combos on read-heavy workloads;
  verdict "almost ready", not universal.
- Deployment-reality check: Marcus et al., "Benchmarking Learned Indexes", PVLDB 14(1), 2021:
  [MEASURED] learned indexes are *not* a universal win vs well-tuned baselines — the win is
  workload-dependent. Honest band: **1.1–1.7× on lookup-heavy phases, not a general multiplier.**
- Theory ceiling: O(log η) probe bound [ACADEMIC].

**Single-core compliance.** All cited single-thread numbers; software-only; PGM/ALEX are
public artifacts (pgm-index benchmark, ALEX code). Yes.

**Cheap falsification experiment (hours).** Build a PGM-class piecewise-linear index over a
hash-join build-side key set; compare probe latency vs B-tree **padded to identical cache
footprint**. If the time gap collapses to noise, the win was footprint (already counted under
compressed execution/layout) and the *prediction* component adds nothing — strike the class.

---

## 2. DISCOVERY — SWAR generalization to non-numeric parsing (branchless parsing)

**Mechanism.** Treat a 64-bit general register as 8×8-lane SIMD: multiply-shift-mask tricks
parse 8 digits or classify delimiters per instruction pair, eliminating data-dependent
branches whose mispredict rate on real text is 30–50%. Extends beyond digits: CSV/JSON
delimiter classification, fixed-point market-data text, base64/url encoding.

**Why Phase 1–3 missed it.** Parsing was filed under branch prediction / front-end (hardware
account) and under "ERMSB-class micro-quirks"; nobody priced *representation change* (bytes
→ bit-lanes) as an algorithmic class, or noticed the mispredict-elimination benefit
generalizes to any parse-heavy system workload (config, logs, wire formats, CSV loads).

**Strongest evidence.**
- Langdale & Lemire, "Parsing Gigabytes of JSON per Second", VLDB Journal 28(6), 2019
  (arXiv:1902.08318): [MEASURED] simdjson >2.5 GB/s single core — an order of magnitude over
  then-shipping parsers, built on SWAR stage-1 kernels.
- Lemire, simdjson PR #2873 (2021): [MEASURED] 12–21% speedup on 16-digit integer parsing
  from SWAR digit-grouping alone; Lemire's blog reports SWAR digit parse only "barely faster"
  than scalar in *other* variants — honest band is per-op 10–20%, end-to-end parser 2–4×.
- Production-adjacent artifact: migikun474/fastparse (GitHub): [MEASURED] branchless SWAR
  market-data text→fixed-point with rdtsc-percentile benchmarks.
- Generalization claim beyond parsers is [SPECULATIVE] until measured on our workloads.

**Single-core compliance.** Pure scalar-register software; fully compliant. This is exactly
the cheap kind of class-wide multiplier (~1.5–2× on parse-heavy segments) Phase 3 says
composes toward 10×.

**Cheap falsification experiment.** Perf-counters on one representative CSV/log-ingest
workload: if frontend-mispredict cycles <5% of total, SWAR can't buy >1.2× there — kills the
class for that workload in an afternoon.

---

## 3. DISCOVERY — ZDD/frontier-based symbolic enumeration (Knuth's Simpath class) for enumeration-shaped workloads

**Mechanism.** Zero-suppressed BDDs + frontier-based search (Minato; Knuth, TAOCP 4B, 2022
fascicle) represent *exponential solution sets symbolically*, doing set-algebra on ZDD nodes
instead of enumerating members. Frontier search holds only variables at the frontier, so
memory tracks frontier width, not solution count.

**Why Phase 1–3 missed it.** Enumeration problems were implicitly classified as
"exponential, hopeless" and never screened. The campaign's workload census never asked
"how much time is spent enumerating configurations/subsets/paths" — a census-level blind spot.

**Strongest evidence.**
- Knuth, The Art of Computer Programming 4B (2022), Simpath: [MEASURED] all self-avoiding
  paths between corners of a 14×14 grid — astronomically many — enumerated into a ~144M-node
  ZDD in minutes on a single core.
- Inoue et al., Graphillion (STTT/Springer 2014; PyPI, maintained): [MEASURED] 9×9 grid
  (10^37 spanning trees) — full set operations in <10 s, 500 MB, single core.
- Interval-memoized backtracking on ZDDs, arXiv:2201.08118 (2022) and ScienceDirect DEXA-class
  2024: [MEASURED] fast all-cost-bounded-solution enumeration — the *lazy/nested* variants
  matter for query-shaped use.

**Single-core compliance.** ZDD operations are inherently single-core-friendly (shared-node
table, reference-counted, sequential frontier sweep). Graphillion and Knuth's numbers are
single-core. Software-only. Yes.

**Cheap falsification experiment.** Instrument target workloads for enumeration-shaped hot
loops (nested loops over subsets/paths/combinations). If none >5% of time exists, the class
is dead for this portfolio; if found, a 1-day Graphillion prototype on that kernel decides it.

---

## 4. DISCOVERY (weakened) — Sketch-guided query optimization end-to-end

**Mechanism.** Omnisketch-class multi-dimensional sketches give near-exact join cardinality
in milliseconds; optimizer picks better plans; the win shows up end-to-end, not as approximate
answers.

**Evidence.** COMPASS (SIGMOD 2024, NSF par 10545562; Boehm 2025 survey): [MEASURED]
1.89–7.09× cumulative query-execution-time speedup on in-memory DBs for 10+-join queries;
OmniSketch: [MEASURED] estimation in ≤7.02 ms on JOB-light. **Baseline caveat:** the
multiplier embeds baseline-optimizer inefficiency (same class of embedded-opponent-inefficiency
as GraphBLAS-vs-slow-DB); ApproxJoin's 2–10× is distributed/shuffle-bound — **excluded**
(single-core). Honest core-side band: ~1.5–2× on join-heavy planning regimes, and only where
the shipped optimizer is bad.

**Single-core compliance.** COMPASS is in-memory single-host; compliant. **Falsification:**
re-run COMPASS's 10+-join queries under a hand-optimized plan/PGO'd optimizer — if the gap
shrinks below 1.3×, the win was opponent weakness.

**Why Phase 1–3 missed it.** Sketching was catalogued as a *storage/aggregation* technique;
nobody traced it to *plan quality* as the end-to-end delivery mechanism.

---

## 5. DISCOVERY (margin) — Monotone-framework incrementalization as a *generic* transform (IncIDFA)

IncIDFA (PACMPL/OOPSLA 2025, doi:10.1145/3720436): [ACADEMIC with prototype measurements]
generic automatic incrementalization of *any* monotone unidirectional dataflow analysis —
i.e., log-structured reuse via the monotone lattice, not per-analysis handiwork. **Why
listed:** this is a *deepening* of the catalogued incremental class (it extends it from
incremental views/differential dataflow to arbitrary fixed-point analyses — compiler passes,
constraint solvers, abstract interpreters). Carried as a marginal entry, not a new pillar;
the incremental class is already credited ≈1.0× on batch workloads.

---

## 6. DROPPED / NEGATIVE threads (with the reason)

| Thread | Verdict | Evidence |
|---|---|---|
| Dequantized (quantum-inspired) linear algebra — Tang (arXiv:1807.04271, 2018; 1910.06151, 2019) | **Dropped.** Theory landmark; Tang herself notes implementations are "fairly slow"; ℓ2-sampling preprocessing overhead kills single-core practicality | [ACADEMIC] |
| Tensor-network/TT contraction for single-core linear algebra | **Dropped as multiplier.** Best measured ~1.3× (Huang et al., SIAM J. Sci. Comput. 2018, Strassen-for-contraction); TT compression is a re-label of catalogued compressed execution (~2×) | [MEASURED] |
| Fractional cascading | **Dropped.** O(k log n)→O(log n+k) real but implementation overhead + cache behavior often make it *slower* than plain binary search (Codeforces benchmark; practitioner write-ups); only pays when k large AND data static | [MEASURED, negative] |
| Cache-oblivious algorithms (Brodal/Fagerberg/Vinther, JEA 2007 funnelsort; Demaine survey 2002) | **Dropped as primary lever.** Competitive with, rarely better than well-tuned cache-aware code; layout-recompute overhead; adoption limited. Worth keeping only as a robustness property across unknown hierarchies | [MEASURED, mixed] |
| Online scheduling with predictions (A-SRPT, arXiv:2501.05563; interval scheduling w/ predictions) | **Dropped for this campaign.** Real trace-driven wins are waiting-time/utilization, not single-core throughput multipliers | [MEASURED, off-axis] |
| FM-index for joins | **Unverified → dropped.** No measured single-core software join evidence found; best numbers are FPGA (4× over software); Stringix SIGMOD claim could not be verified from search | [UNVERIFIED] |
| Fujitsu Digital Annealer / quantum-inspired QUBO solvers | **Out of scope.** QUBO-only, optimization-quality (not throughput), annealer hardware adjacency | [MEASURED, off-scope] |

---

## 7. Cross-cutting synthesis for the Phase 4 roll-up

Three distinct *mechanisms* hide inside "representation change" — mapping them onto the
campaign's cycle accounts explains when each pays on a single core:
1. **Footprint → cache residency** (learned indexes: 83× smaller; ZDDs: frontier-width memory)
   — pays via the memory-latency account, composes with compressed execution's ~2×.
2. **Branch elimination via bit-lane representation** (SWAR) — pays via the mispredict/branch
   account, nearly free to deploy, per-op 10–20% compounding to 2–4× on parse-heavy paths.
3. **Work-to-frontier compression** (ZDD, learning-augmented O(log η)) — converts
   exponential/log-n work into frontier-size/log-η work; the only mechanism here that can
   exceed 4× on a segment, but workload-dependent (enumeration/prediction quality).

Update to Phase 3's "gap = ~1.3–2× composed" statement: classes 2 and 3 are additional
*unmeasured-by-us* sources that plausibly supply part of that remaining gap — but class 3
exists only if the workload census finds enumeration-shaped time, and class 1's prediction
component must first survive the footprint-controlled falsification above.

Honesty ledger: 7 threads dropped with stated reasons (§6); 1 weakened on baseline-inefficiency
grounds (§4); all single-core claims checked for hidden threading (PGM multi-thread 27×/
FAST 32× numbers deliberately excluded).
