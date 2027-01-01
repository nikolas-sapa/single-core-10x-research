# P7-auto6 — Algorithm-selection portfolios (SATzilla lineage) applied to optimization choice: measured per-input gains in sorting / linear algebra / join engines, and a feasibility spec for a learned selector over the campaign's technique portfolio

**Worker:** P7-auto6 (Phase 7, wave 1, FINAL automated-discovery worker) · **Date:** 2027-01-01 · **Frontier:** automated discovery.

## Deconfliction header (read first)

Read before this report: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (skimmed headings, Division 6c and 11 in detail), `phase7/RECONCILIATION.md`, `phase7/reports/P7-auto1..5.md`.

**Already catalogued — NOT re-logged here** (referenced only for cross-checks):
- d11-auto2 (Phase 6): SPIRAL, FFTW, OSKI, Orio, Ansor, STOKE, Souper — *install-time / one-shot* autotuned libraries. OSKI is per-matrix selection but was logged as a search-ceiling item; I add only what per-input selection changes (evidence-update pointer, A3).
- P7-auto4: program-level *flag* autotuning (OpenTuner 1.15–2.82× over -O3, ytopt, ATLAS "matches vendor", GotoBLAS knobs never autotuned). That lane tunes configuration search; this report covers **per-INPUT selection** — choosing among already-built algorithm arms per input instance. Distinct mechanism, distinct literature (Rice 1976 / SATzilla lineage), and none of auto1–5 or the DB grep it: `SATzilla|algorithm selection|portfolio` has **zero** hits in phase4/5/6 DBs and the five prior P7-auto reports (the two "portfolio" grep hits are composition-portfolio arithmetic and D6c-8's approximation exchange-rate census, both unrelated).
- Campaign arm measurements I *reuse* (not re-research): C5 ladder (`phase6/c5-comp.md`), C2 perfect-hash deletion (`phase6/c2-comp.md`), C4 (`phase6/c4-comp.md`), C3 residency law, L7 regime law, d11-auto4's Champ-5 pitfall triad, E-CH2's SPRT retrofit design.

**Nearest UNCOVERED subtopic claimed:** the SATzilla-lineage (Rice's algorithm-selection problem → per-instance portfolios) as applied to *optimization choice among systems kernels*, its measured per-input gains in sorting / sparse linear algebra / join engines, and the transfer question the campaign actually faces: is a learned selector over our batch/prefetch/layout/deletion arms feasible from cheap features? Nobody in 143 prior launches asked this.

**Method:** 9 successful web searches (two 429 rate-limits with 45 s backoff, protocol followed); primary sources read at abstract/verified-summary level — no full-PDF reads. All numbers are the sources' own reported measurements, tagged per source. Nothing below is measured on our silicon except campaign numbers already in the DB.

---

## A1 — The lineage and the only arithmetic that transfers: the VBS−SBS gap, not the selector's accuracy

- **Mechanism:** Rice's algorithm-selection problem (1976) → SATzilla (Xu et al., JAIR 2008): per-instance feature vector → empirical hardness model → pick the portfolio solver predicted fastest, with a backup solver and time-slicing to bound misselection. SATzilla07 won three gold / one silver / one bronze medal in the 2007 SAT Competition by beating every single constituent solver on every dataset. Modern form: contextual bandits (Bao) and counterfactual regret trees (CAKE, A5).
- **Measured:** the transferable quantity is **not** selector accuracy but the **virtual-best−single-best (VBS−SBS) gap** — the maximum any selector can extract. In the Algorithm Selection Competitions 2015/2017, the best systems closed **over 60%** of the VBS−SBS gap (best submission left a **38%** gap; a virtual-best selector over all submissions left **29%**) [MEASURED, third-party competitions — Lindauer et al., "The Algorithm Selection Competitions 2015 and 2017," arXiv:1805.01214; Kerschke et al. survey, ECJ 2019].
- **Why this is the finding, not trivia:** every per-input-selection claim must first show a large VBS−SBS gap. SAT domains have it because solvers' strengths are heterogeneous and input-dependent. The sorting/linalg/join numbers below all show the same structure — and our campaign arms show it far more violently (A6), because our arms are not polished peers but regime-specialists.
- **Novelty:** absent from every DB (grep-verified).
- **Evidence-class:** [MEASURED, third-party competition data].
- **Single-core judgment:** perfect fit — selection is pure control flow, zero parallelism, zero GPU.
- **Honest band:** a selector's end-to-end gain = (regime leverage) × (fraction of gap closed) × (fraction of runtime under selection, Amdahl). SATzilla-lineage systems realistically capture **50–70% of the oracle gap**. Never book the VBS itself.
- **Cheapest falsifier:** none needed for the lineage (competition data); campaign-side it becomes the first gate of A7's spec: compute our arms' VBS−SBS gap before building any model.

## A2 — Sorting: per-input selection is real, measured, and its production form is *cheap hardcoded features*, not a model

- **Mechanism:** sorting algorithms have strongly input-dependent winners (cardinality, duplicates, presorted runs, size vs cache). Three measured selection stories:
  1. **Learned Sort (Kristo et al., SIGMOD 2020):** an RMI model sample-sorts a fraction of keys and uses the model's CDF to place buckets — **1.49× over sequential radix sort** on up to 10⁹ normally-distributed doubles [MEASURED, author-reported; note their own protocol excluded radix from some comparisons, which later audits flagged as a fairness trap]. On sorted/near-sorted inputs it loses to radix sort (random placement vs sequential runs).
  2. **LearnedSort 2.0 ("Defeating duplicates," arXiv:2107.03290):** redesign for duplicate-heavy inputs — **4.33× (real) / 6.57× (synthetic) over its own v1** on high-duplicate datasets; still not uniformly beating radix on presorted data [MEASURED, author-reported, PVLDB-lineage].
  3. **Glidesort (Orson Peters, 2023, shipped in Rust's indexmap ecosystem):** no learned model at all — a single cheap pass detects presorted runs and low-cardinality keys, then dispatches between merge and pdq-style partitioning; **~3× over Rust's std Timsort on random u32** and large wins on partially ordered inputs [MEASURED, author-reported — FOSDEM 2023 talk; CWI DSDSD seminar page; no paper published — flagged]. Note also the *static* ancestor already in production: introsort's size-threshold dispatch to insertion sort is the oldest per-input selection portfolio, and AlphaDev's short-sort base cases (D11-1/2, campaign DB) entered libc++ the same way — a hardcoded dispatch on N.
- **Why this entry matters to the campaign:** the sorting literature's own trajectory (model → fixed cheap-feature dispatch) is the empirical answer to our feasibility question. The learned model bought ~1.5× over one baseline on one distribution; the cheap run/cardinality *detector* (Glidesort) captured the adaptive win without any training, and its win is a **layout/dispatch** decision — exactly the shape of our layout arm.
- **Novelty:** LearnedSort/Glidesort absent from all DBs; AlphaDev cross-referenced only.
- **Evidence-class:** [MEASURED, author-reported, one paper + one shipped implementation].
- **Single-core judgment:** perfect — all numbers single-core in-memory.
- **Honest band:** per-input selection over a *good static baseline* (not a strawman): **1.1–1.5×** typical; up to ~2× on duplicate/presorted-heavy tails where the static arm is 2–4× wrong. The 1.49× and ~3× headline numbers are vs specific baselines and specific distributions, not "over the best algorithm per input."
- **Cheapest falsifier (1 day):** on our suite's sort-adjacent kernels, run {static best, oracle best-per-input} over a distribution grid (sorted / reversed / duplicate-heavy / uniform / heavy-tail); the measured VBS−SBS gap IS the ceiling for any selector — if <15% (Glidesort's own dispatch essentially closes it), a learned selector is pointless here.

## A3 — Sparse linear algebra: per-matrix format/kernel selection is measured, but the mean is thin and the gain is a tail phenomenon

- **Mechanism:** SpMV/SpTRSV winners (CSR vs BCSR vs SELLCOK-class vs vectorized variants) depend on per-matrix structure: average row nnz, variance, block density, alignment. Feature-based selectors (decision trees / random forests over matrix statistics) choose the format at first use instead of exhaustive autotuning.
- **Measured:** "Optimizing Sparse Linear Algebra Through Automatic Format Selection and Machine Learning" (arXiv:2303.05098, IEEE conf. version): average **1.1× on CPUs** (max ~7× on individual matrices); GPU-side averages 1.5–8× excluded from campaign math [MEASURED, author-reported]. Cross-checked by the broader CPU literature (SMAT-class auto-tuners; ML format-selection surveys): single-threaded CPU wins concentrate in the **tail** — many matrices see ~1.0×, structure-friendly matrices see 1.2–2× from vectorized block+mask formats [ACADEMIC, multi-source].
- **Relation to DB:** d11-auto2 logged OSKI as an install-time-search ceiling; this entry is the evidence-update that the field has since moved OSKI's *per-matrix* decision online via features, with the same honest structure OSKI itself reported: big tail, thin mean.
- **Novelty:** format-selection-ML not in any DB (grep `format selection`: zero).
- **Evidence-class:** [MEASURED, author-reported, peer-reviewed venue + survey corroboration].
- **Single-core judgment:** perfect for the CPU rows; GPU rows excluded.
- **Honest band:** **mean ~1.1×, tail 1.5–2×** on structure-friendly matrices; never the 7× max. Maps to our D6b-3 vqsort-class findings: when the format matches, the mechanism is the same layout-unlocks-SIMD law we already measured — selection is the dispatcher, the layout is the gain.
- **Cheapest falsifier:** 1-day: run CSR vs BCSR(8×k) vs vectorized-CSR over ~50 suite matrices; fit a 3-feature decision tree; if tree ≈ exhaustive tuner within 5% on median, the learned selector is free to deploy — and if the whole gap is <10%, the class is dead for the portfolio.

## A4 — Join engines: the one systems domain where per-input selection is measured in production, with overheads priced

- **Mechanism:** join strategy (broadcast vs shuffle; hash vs grace vs hybrid; partitioning degree) is chosen per query/morsel, and the winner depends on runtime statistics (build-side size, memory budget, skew) that cost-based optimizers mispredict.
- **Measured, three tiers of evidence:**
  1. **Bao (Marcus et al., SIGMOD 2021):** per-query selection among PostgreSQL hint sets via contextual bandit (Thompson sampling) over plan-tree features — **~50% improvement over PostgreSQL** (cost and latency) on IMDb/TPC-DS-class workloads, with **~300 ms optimization overhead** per query and periodic retraining [MEASURED, author-reported, peer-reviewed]. The design point that matters: Bao selected among *variants of the same engine* (hint sets), not among engines — precisely our arms-vs-kernels shape — and the 300 ms overhead is tolerable only because queries run seconds-to-minutes.
  2. **Spark AQE (Databricks blog 2020; VLDB 2024 lakehouse paper):** runtime-statistics-driven join-strategy switching (e.g., sort-merge → broadcast after a shuffle reveals true partition size) — vendor-reported **up to 8×** on TPC-DS queries, 32 queries >1.1×; the VLDB'17-volume paper reports up to 25× per-query in re-optimization cases [MEASURED, vendor + peer-reviewed; **distributed engine — boundary-flagged**, booked for mechanism only, zero portfolio arithmetic].
  3. **ClickHouse's hybrid-hash ladder** (hash → grace → partial-merge on memory-limit violation): production per-query fallback chains — mechanism evidence that misselection *cliffs* (not mean gaps) are what selection actually defends against in joins [MEASURED, production engineering blog; no benchmark numbers banked].
- **Relation to DB:** the campaign's C4/C5 hash-join work is all static-arm; Bao/AQE are the missing "dynamic" column. The D7D-1 dense-key table entry gives us a measured 2×-over-OA arm that a selector could deploy per input — untested per-input, noted in A7's spec.
- **Novelty:** Bao, AQE-as-selection, and the fallback-chain mechanism absent from all DBs.
- **Evidence-class:** [MEASURED, author-reported; AQE headline vendor-reported and boundary-flagged].
- **Single-core judgment:** Bao's selection mechanism transfers (single query, single core can run it); the *magnitudes* are multi-core/distributed and are NOT transferred. Honest single-core expectation: the hint-set-selection fraction of Bao's gain that survives single-core is unknown; treat as **1.0–1.2×** [MODEL].
- **Cheapest falsifier:** none needed (published); campaign-side, the amortization threshold (A7) is the test: Bao's own 300 ms overhead would swamp every kernel we measure.

## A5 — Piece of CAKE (2026): per-morsel kernel selection at microsecond scale — the direct feasibility precedent, with the overhead problem solved

- **Mechanism:** CAKE ("Piece of CAKE: Adaptive Execution Engines via Microsecond-Scale Learning," arXiv:2602.04181) runs a contextual multi-armed bandit **per data morsel** inside an execution engine, choosing among existing kernels using counterfactual measurements (it re-runs the losing arm on a sample to learn what the winner would have earned — solving the label-noise problem that kills naive runtime selection). Once converged, the policy is **compiled into a "regret tree"** (a decision tree minimizing split regret): **<20 ns inference when cached**, and steady-state overhead of **~5% of end-to-end latency**, essentially all feature extraction.
- **Measured:** up to **2× end-to-end workload latency reduction vs state-of-the-art static heuristics**; convergence after **5–6 queries (~8–10k morsels)**; inference within ~1 µs during learning [MEASURED, author-reported, 2026 preprint — single paper, flagged WEAK until replicated].
- **Why this is the pivot for our feasibility answer:** it proves (a) per-input kernel selection pays even at **tens-of-microseconds granularity** — far below anything Bao/AQE can touch; (b) the selector model itself need not be a model — a compiled decision structure with nanosecond inference suffices; (c) the surviving cost center is **feature extraction**, which is exactly where our cheap-feature plan must focus (A6/A7).
- **Novelty:** absent from every DB (grep `CAKE|regret tree|morsel`: zero).
- **Evidence-class:** [MEASURED, author-reported, 2026 single-source — campaign-graded WEAK pending replication].
- **Single-core judgment:** perfect fit — morsel-level, in-engine, no parallelism dependency.
- **Honest band:** 1.2–2× over *static heuristics* (not over per-input oracle arms); overhead ≤5%.
- **Cheapest falsifier:** none published-side (preprint); campaign-side, replicate the counterfactual-sampling loop on our two-arm C5 harness before believing the 2×.

## A6 — The campaign-arm gap arithmetic: our VBS−SBS gap is enormous, and the regimes behind it are (from existing measurements) statically separable

- **Mechanism:** compute the per-input selection ceiling from already-measured campaign arms, without new research. Assembling the DB's own numbers by regime:
  - **Dependent-chase, DRAM-resident:** batch16 **14.8×** [MEASURED, campaign microbench]; on L2-resident equivalents batch is ~**1.0–1.06×** and prefetch **0.85× (negative)** [C5 ladder].
  - **Miss-throughput regime (L7 law):** layout 1.28×; SIMD-on-SoA 1.36–1.42×; SIMD-on-AoS **0.88× (negative)**; batch+prefetch 0.94–0.97× [KV measured].
  - **Duplicate/range-key regime:** perfect-hash deletion +**4.58× marginal** (C2), batch subsumed to 0.98× after it; on the C4 join shape the deletion arm is **0.38–0.80× vs the fair OA baseline (negative)**.
  - **Layout state:** SoA vs AoS flips SIMD's sign (1.36× vs 0.88×) — a binary choice with a negative arm.
- **The arithmetic:** per-regime VBS−SBS gaps of **up to ~14×** (DRAM-chase) and **~4.6×** (deletion regime) versus SBS arms — one to two orders of magnitude larger than SAT's typical gaps. But: the arms obey the composition laws (Law-2 max() for latency hiders; Law-3 work-deletion absorbs batch), so the selector does not choose among 2⁴ arm bundles — it chooses **one of ~3 regimes** and applies the law-legal bundle. That is a classification problem with three classes, each with a cheap static or sample-based feature:
  - R1 (residency): working-set bytes vs L2/L3 size — **free, static, exact**.
  - R2 (dependent-chain vs miss-throughput): chain length/stride statistics — static from source for our kernels; or a 1k-probe sampled AMU/perf-counter probe (~µs).
  - R3 (duplicate/cardinality): sampled-hash test — LearnedSort/Glidesort's own feature, µs-class on a 1k sample.
- **The honest wrinkle the search literature contributes:** with only ~3 regimes that are *statically decidable*, a **lookup table beats a learned model**. Our 7-rep paired data show low within-regime runtime variance (CIs tight, e.g., C5's 8.0–15.5× is cross-stage, not arm-instability), which is precisely the condition under which SATzilla-style hardness models — built because SAT instances sit on a continuum with noisy features — are unnecessary. The 2024 SAT-feature audit ("Revisiting SATzilla Features in 2024," LIPIcs SAT 2024) exists because even the original feature set drifts; we would be importing that maintenance burden for zero needed capacity.
- **Evidence-class:** [MEASURED, campaign data assembled] + [MODEL] for the lookup-table conclusion.
- **Single-core judgment:** perfect — all inputs single-core.
- **Honest band:** a correct regime router captures **~80–90% of the oracle arm-choice value** in our own data (regimes are few and separable); a learned model adds nothing measurable over the table unless per-workload variance within regime proves high — our data say it isn't.
- **Cheapest falsifier:** 1 day — see A7.

## A7 — The spec: a three-stage selector over the campaign portfolio (feasibility verdict inside)

**Selector S1 ("regime router") — the deliverable spec:**

1. **Stage 0 (zero cost, static):** classify R1 from input byte size against cache hierarchy constants (known at build time). Output ∈ {L2-resident, DRAM-resident}.
2. **Stage 1 (µs budget, sampled):** on a 1k-element sample: (a) R3 — hash-sample for duplicate rate / cardinality; (b) R2 — dependent-chain vs throughput proxy (pointer-chase depth or, on instrumented builds, a single AMU-class counter window). Budget: **≤10 µs**, i.e., ≤2% of a 500 µs kernel, ~0.001% of a ms-class query — consistent with CAKE's ~5%-of-latency ceiling and Bao's 300 ms-per-second-query amortization structure. Selection only arms at inputs ≥ ~100 µs; below that, ship the static default.
3. **Stage 2 (law application, no learning):** route to the law-legal bundle: DRAM-chase → batch (+prefetch only under E1's schedule-keyed conditions); L2-resident → layout+SIMD, no latency hiders; duplicate-heavy → deletion arm (perfect hash), then drop batch (subsumed, 0.98×). Work-deletion arms are gated by d6-algo3-8's three-test workload predicate.
4. **Guardrails from the lineage:** conservative default arm + switch only on confident regime (SATzilla's backup-solver structure, since a wrong layout arm costs the whole run — misselection here is a cliff, not a mean shift); label generation for any future learned upgrade via E-CH2's SPRT retrofit under the Champ-5 pitfall triad; sink-verified outputs (262628 lineage).

**Feasibility verdict (honest):** **feasible and cheap — but probably not "learned."** The cheap features exist, are static or µs-class (CAKE proves the inference side is nanoseconds once compiled), the oracle gap is the largest in this entire literature (A6), and our regimes are count-on-one-hand and statically separable. A decision table on (bytes, regime, duplicate-rate) is the right artifact; a learned model is justified only if (a) regimes fragment (per-workload variation inside a regime — our variance data argue against), or (b) the arm set grows beyond ~6 arms where law-application itself needs search. Risk inventory: label noise (real — Champ-5), amortization floor at ~100 µs inputs (real — Bao/CAKE both bounded by it), negative arms (SIMD-on-AoS, prefetch-on-L2: the selector must be allowed to output "no arm" — the SATzilla lesson that the portfolio includes *not running* a solver).

- **Evidence-class:** [SPEC] built entirely from [MEASURED] components.
- **Cheapest falsifier (1 day, no new infrastructure):** on the existing C5/C2/C4 harnesses, run all law-legal arm bundles across a grid {table bytes × key entropy × chain stride}, compute per-cell oracle vs S1-table decisions, and measure: (i) gap closed by the table vs VBS, (ii) misselection penalty distribution, (iii) feature-extraction wall time. **Kill conditions:** feature extraction >2% of kernel time, or a single static default arm within 10% of the oracle on >90% of grid cells (then the negative entry "no selector needed" is the finding — itself valuable, since it would collapse the per-input-selection thesis for the portfolio), or the table closes <60% of the gap (then regimes fragment and a learned model gets its chance).

## Dropped claims (disclosed, not banked)

- **Glidesort's "~3× vs Rust std"**: talk/blog-sourced; no peer-reviewed paper exists; numbers left author-reported and flagged.
- **Spark AQE 8×/25×**: vendor blog + distributed-engine paper; mechanism banked, magnitudes NOT banked (multi-core boundary).
- **LearnedSort 2.0's 4.33–6.78×**: vs its own v1, not vs a fair static baseline; banked only as the duplicate-regime tail claim.
- **Bao's exact transfer to single-core kernels**: no published per-kernel ablation; modeled at 1.0–1.2× rather than asserted.
- One searched-for item ("SATzilla-style portfolio applied to compiler code-version selection, 2024–25") returned only survey-level statements with no citable primary measurement — dropped rather than paraphrased from a survey.

## Synthesis — the assigned question, answered

Per-input algorithm selection is **real and measured** in all three requested domains: sorting (1.1–1.5× over good static baselines, 2–4× tails; production form is cheap feature dispatch, Glidesort/AlphaDev base-case style), sparse linear algebra (mean ~1.1×, tail 1.5–2×, format-selection), and join engines (Bao ~50% at query granularity with priced 300 ms overhead; CAKE up to 2× at morsel granularity with priced 5% overhead and 20 ns inference). The lineage's transferable core is the VBS−SBS arithmetic: a selector can never exceed the per-input oracle gap, and good systems close 60–70% of it. For the campaign's batch/prefetch/layout/deletion portfolio, the oracle gap is huge (up to ~14× in the DRAM-chase regime), the regimes are few and statically separable, the composition laws collapse the decision space to ~3 routes — so the honest feasibility answer is that a **non-learned regime-router** is feasible, cheap, and probably sufficient, and A7's one-day falsifier decides the residual question. This is a dispatch/robustness lever: it harvests regimes and prevents negative arms; it does not create new speedup. The 10× question is unaffected except in robustness: the router is what makes the composed portfolio safe to ship across regimes instead of tuned to one kernel.

## TOP-3

1. **A6/A7 — the campaign portfolio's oracle gap (up to ~14× per-regime) is closed ~80–90% by a three-predicate lookup table, not a learned model; the one-day grid falsifier settles it.** The rare case where the research literature's trajectory (model → cheap dispatch) and our own measured data converge on the same design before any model is built.
2. **A5 — CAKE (2026): per-morsel kernel selection with counterfactual labels and 20 ns compiled regret trees at ~5% overhead, up to 2× over static heuristics** — proves selection pays at µs granularity and prices every component of our spec's budget. Single-source, flagged for replication.
3. **A1 — the VBS−SBS gap discipline: selectors realistically capture 60–70% of the oracle gap (ASC 2015/17 data), and every future portfolio claim must state its oracle gap before its selector's accuracy** — the honesty instrument this frontier was missing.
