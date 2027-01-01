# P7-ds2 — Rank/select speed, MPH families beyond CHD/PTHash/RecSplit, learned-index successors, and the fair-baseline miss accounting for point lookups

**Worker:** P7-ds2 (Phase 7 wave 1, data-structures frontier, worker 2 of 6)
**Date:** 2027-01-01
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (targeted reads of Division 7 waves 1–5 + ledger), `phase7/RECONCILIATION.md`, `phase7/reports/P7-ds1.md` (frontier worker 1), `phase6/c2-comp.md`.
**Search budget:** 10 web-search calls issued; 8 returned content, 2 rate-limited (HTTP 429) and retried within budget. All numbers below from primary sources (arXiv HTML/PDF, VLDB PDFs, LIPIcs, author blogs with public code).

## Deconfliction header

What the DB already holds at mechanism level, and what this report does instead:

| Prior entry | Content | This report's delta |
|---|---|---|
| **phase5 D3** | The 2024–26 rank/select wave: SPIDER (SEA'24), Pasta Flat (fastest, 3.5% overhead), ESA'26 8× at 0.78% (= arXiv:2509.17819, "Theory Meets Practice for Bit Vectors Supporting Rank and Select"); falsifier "swap poppy/sdsl for Pasta Flat" designed but **unrun**. | **Not re-logged.** New entry P7DS2-6 covers the *select-side* asymmetry the wave entry does not (rank covered; select-speed engineering absent), and re-surfaces the unrun falsifier. |
| **D7e-7** | Succinct end-to-end shape rule: rank/select *microbenchmarks* never convert end-to-end. | Cited as a constraint; P7DS2-6 extends it with the select-on-critical-path condition. |
| **D7c-7** | Perfect hashing in query engines: DuckDB `PhysicalPerfectHashTable` + construction wave **PTHash, SicHash, ShockHash, PHOBIC** + survey arXiv:2506.06536; **C2-1** measured probe deletion at **4.58×** marginal with a trivial dense direct index. | **Extends with the two post-PHOBIC families the DB never logged: PtrHash (SEA 2025, peer-reviewed) and PHast (arXiv 2025)**, plus the survey's journal form (ACM Computing Surveys 2026) — P7DS2-1. |
| **D7b-2** | Learned-index negative wave (Li et al. PVLDB'23, updatable-index audit, PGM++ ≤2.31× ceiling; RadixSpline named as lineage only). | **Not re-logged.** P7DS2-3 adds the SOSD measurement itself (RMI 1.27–2.9× vs plain binary search) and RadixSpline's measured configuration trade-off; P7DS2-2 adds the *fair baseline* (S+ tree / Eytzinger class) that the negative wave never priced. |
| **D7b-3** | SIP/TIP interpolation search. | Cited; P7DS2-4/5 stay on the neural/model successor line. |
| **P7-ds1** | ART fully covered: node ladder, OLC scaffolding ≈ free single-core, SIGMOD'18 instruction/miss counters, B-Trees-Are-Back single-threaded ART-vs-B-tree lookups/scans (ART wins int point lookups by 73–129%, loses scans by 85–219%). | **ART point-lookup/scan-vs-classical is declared COVERED at mechanism level with miss/instruction accounting** — not re-researched. This report's remaining ART-adjacent content is folded into P7DS2-7's miss-chain accounting, which prices *why* ART wins (shorter miss chains), consistent with P7-ds1's numbers. |
| **L7 regime law, batch decoupling, C3** | Probe workloads miss-throughput-bound; batch×layout residency law. | Used as the accounting frame in P7DS2-2 and P7DS2-7. |

Entries staged with IDs `P7DS2-*` for the wave merge.

---

## P7DS2-1 — PtrHash and PHast: the post-2024 MPHF frontier reaches the machine's random-access floor

- **Staged by:** P7-ds2. **Label:** [MEASURED, peer-reviewed for PtrHash (SEA 2025, LIPIcs 338, 21:1–21:21); ACADEMIC arXiv for PHast (arXiv:2504.17918); survey now in ACM Computing Surveys (arXiv:2506.06536)]. **Tier:** T2 segment extension of D7c-7 (dense/static domains).
- **Mechanism:** both structures reduce the MPHF probe to (hash → one flat bucket → one seeds/fingerprints access → one remap-table access), i.e. ~1–2 dependent cache lines, then exploit *streaming/batched* queries with prefetching to hide the remaining latency. PtrHash: single remap table (removes PTHash's per-partition mapping), flat buckets, per-cacheline Elias-Fano storage. PHast: uniform (linear) bucket assignment + fixed-width seed encoding, removing explicit partitioning without query cost; PHast+ variant uses bit-parallel additive seed search for construction.
- **Evidence:** PtrHash at 10⁹ integer keys: **~2.4 bits/key, 12 ns/key iterated, 8 ns/key streaming-with-prefetch** — within ~8% of the measured random-access floor (7.4 ns per cache line on their machine). PHast: **<2 bits/key with the fastest queries of any method below 2.5 bits/key across input sizes, up to ~120 M queries/s** (≈8 ns/query); the survey grades RecSplit queries **~60% slower than PHast** at equal space; Consensus-RecSplit holds the space floor at **1.444 bits/key**. PHOBIC (already in DB) is the construction-speed anchor: up to ~83× faster construction than PTHash at 1.74 bits/key.
- **Novelty:** D7c-7 catalogued the construction wave but neither 2025 probe-speed family; C2's measured arm used a trivial `key−min` direct index valid only on dense domains. PtrHash/PHast extend probe-deletion to arbitrary static key sets at ~8 ns/probe single-core.
- **Single-core judgment:** fully compliant — all evaluation numbers are single-threaded; the streaming prefetch arm is exactly the DB's Law-2 exception E1 (successor-prefetch × batch composes on dependent-address streams), so the 8 ns figure must be booked as a *batched-throughput* number, not single-query latency.
- **Honest band:** probe-segment speed vs CHD-class multi-access MPHFs: **~2–4×** [MODEL from miss-count ratio 3–4 lines → 1–2 lines]. Vs the C2 direct index on dense domains: **no gain expected** (already 1 probe, ~0 model) — the value is *domain-independence* (sparse/unknown key domains) at ~2.4 b/key. Do not multiply by C2's 4.58×: it already occupies the same mechanism slot (Law-3 work-deletion); the correct composition is max(), not product.
- **Cheapest falsifier (1 day):** in the C2 KV harness, add a PtrHash arm (code public) on a sparse 2²⁰-subset-of-2³² domain; predicted ≥2× probe-segment speed vs CHD build at equal probe count; kill if PtrHash probe >12 ns/key warm.
- **Dropped/unverified:** PHast's 120 Mqps was not confirmed single-thread-only (paper's concurrency configuration unread); the survey's per-family table not extracted beyond the cited claims. Flagged.

## P7DS2-2 — The static-search-tree result: 40× over binary search is layout × batch, and it is the fair baseline the learned-index literature keeps missing

- **Staged by:** P7-ds2. **Label:** [MEASURED, author blog + public code, single source, NOT peer-reviewed (confirmed: no S+-tree paper exists in the author's SEA'25 record; GitHub `static-search-tree` + CuriousCoding post 2024)]. **Tier:** T1 (in-memory integer search) + methodology (fair-baseline rule).
- **Mechanism:** plain binary search on a 4 GB sorted array is ~log₂N ≈ 32 *dependent* cache misses ≈ 1150 ns/query. The S+ tree (hash-space static search tree, node-per-cacheline packed, fixed last-mile) reduces the dependent chain to ~2–3 lines (27 ns measured, batched+prefetched, 4 GB input). The author's companion batching study decomposes the gain: **prefetch alone 1.10–1.15×; batching+prefetch >10× (memory-bandwidth saturation); the layout remainder ≈3–4×**.
- **Novelty:** nobody in the DB prices the *fair classical baseline* for learned indexes. The DB's negative wave (D7b-2) compared learned indexes to each other and to B-trees/binary search; the S+ tree/Eytzinger+SIMD class — which achieves a ~2–3-line miss chain with **no model and no distribution commitment** — was never booked. Under the campaign's L7 law (probe workloads are miss-throughput-bound), a learned index's only available mechanism is *shortening the same miss chain*; therefore any learned-index multiplier must be booked **against this class**, not against naive binary search.
- **Single-core judgment:** compliant, with the batch-purity flag: 27 ns/query is batched-streaming throughput (same flag as PtrHash). Single-query latency of the S+ tree class is bounded by the miss-chain reduction (~32→2–3 misses), i.e. **~10–15×** in the true DRAM regime [MODEL, miss-count arithmetic + the campaign's 110–175 ns/hop anchors] and far less warm (few ns in cache — warm comparisons compress to ~2–4×, per the C5 open-addressing lesson).
- **Honest band:** vs naive binary search: up to **40× batched** [MEASURED, single source]; **~10–15× single-query DRAM-regime** [MODEL]; vs the S+ tree, learned indexes must show ≥0 on the *same* miss-chain axis — expected honest residual for learned models after a tuned S+ tree: **≤1.3×** [MODEL, from the model's ±ε last-mile vs the tree's fixed last-mile].
- **Cheapest falsifier (1–2 days):** port `static-search-tree` into the SOSD harness (both public); measure single-query and batched arms vs RMI/PGM on the same data. Prediction: RMI ≤1.3× over S+ tree warm; kill the "learned beats tuned layout" lane if >2×.

## P7DS2-3 — RMI's measured band re-anchored, and the successor line's configuration economics (RadixSpline)

- **Staged by:** P7-ds2. **Label:** [MEASURED, primary (SOSD, PVLDB 14(1), Marcus et al.; RadixSpline arXiv:2004.14541)]. **Tier:** completion of D7b-2.
- **Mechanism:** RMI = two-level piecewise-linear CDF model → predicted position in a flat sorted array → error-bounded local search. Its entire speed mechanism is removing ~30 dependent array probes down to 1–2 — the identical mechanism to the S+ tree, minus the distribution-free guarantee. RadixSpline adds a radix table over spline points (single-pass construction, no training): measured trade at spline error 16 / 20 radix bits: **−11.5% lookup performance for −99.9% index space** vs full RMI; still requires a binary search between two spline points (an inner search RMI avoids).
- **Evidence:** SOSD: RMI **1.27×–2.9× faster than binary search** (dataset-dependent — the same dataset-dependence Li et al. later generalized). Marcus's PVLDB'14 benchmark is the primary source for both SOSD setup and the RMI/binary-search latencies; RadixSpline numbers from its own evaluation.
- **Novelty:** D7b-2 held the negative wave and the ≤2.31× (PGM++) ceiling but never logged SOSD's own RMI-vs-bsearch numbers or RadixSpline's measured space/perf trade point. The two now anchor an honest bookkeeping rule: **any learned-lookup claim between 1.27× and 2.9× vs plain binary search is inside the already-measured SOSD band — zero novelty**; claims above 2.9× must beat the fair baseline (P7DS2-2) and D7b-2's 2.31× PGM++ residual, both of which bound it.
- **Single-core judgment:** fully (SOSD is single-threaded lookups on flat arrays).
- **Honest band:** RMI vs plain binary search **1.27–2.9×** [MEASURED]; vs Eytzinger/S+ tree class **≤1.3×, expected ≈1.0×** [MODEL, P7DS2-2]; RadixSpline ≈ RMI at 1/1000th index space on stable distributions [MEASURED, author-reported].
- **Cheapest falsifier:** subsumed by P7DS2-2's.
- **Dropped:** the aggregator claim "RMI 2–3× faster than cache-optimized B-trees throughout 2025–2026" (tech-champion.com) — **rejected as unsourced and contradicted by Li et al. PVLDB'23**; not cited anywhere in this report's bands.

## P7DS2-4 — Learned models as hash-function replacements: the 1.4× crossover claim needs a 2025 re-benchmark

- **Staged by:** P7-ds2. **Label:** [MEASURED, primary (Sabek et al., "Can Learned Models Replace Hash Functions?", PVLDB 16(5), 2023)]. **Tier:** T2 niche; crossover flagged stale.
- **Mechanism:** replace the table's hash function with a learned model that maps keys directly to near-optimal positions (skew-adaptive CDF), paying model evaluation instead of collision resolution.
- **Evidence:** learned models give **1.4× lower probe latency** than the best classical baseline on some datasets, **28% faster non-partitioned hash-join runtime**, and **30% smaller / 10% lower-probe** bucket-chaining tables — all explicitly **distribution-dependent, not universal** (the paper's own headline caveat).
- **Novelty:** the entry sits between the DB's two lanes (D7c-7 MPHF, D7b learned) and was never logged. Its 1.4× MPHF-crossover claim predates PtrHash/PHast (P7DS2-1); given the 2025 MPHF frontier probes at ~8 ns (≈ the random-access floor), a learned model cannot beat it by 1.4× on arbitrary domains — the crossover claim should be assumed **stale against the 2025 probe frontier** and only survivable on highly skewed domains where MPHF space efficiency degrades.
- **Single-core judgment:** compliant (probe latency, single thread).
- **Honest band:** **≤1.4× on favorable distributions, ≈1.0× vs PtrHash/PHast-class on uniform domains** [MEASURED for the first half; MODEL for the stale-flag]. Book as max() vs the MPHF lane, never product.
- **Cheapest falsifier (1 day):** rerun the paper's public code with a PtrHash arm on its most skewed dataset; predicted learned advantage shrinks to <1.15×.

## P7DS2-5 — LITS (PVLDB'24): the surviving string branch of the learned-index negative wave

- **Staged by:** P7-ds2. **Label:** [ACADEMIC, primary (Chen et al., "LITS: An Optimized Learned Index for Strings", PVLDB 17, p3415)]. **Tier:** completion of D7b-2's "fail on string keys" negative.
- **Mechanism:** string keys defeat CDF models (variable length, skewed prefixes, expensive last-mile comparisons). LITS composes a global **hash-enhanced prefix table** (approximates next-character conditional distribution, i.e. a per-prefix CDF) with per-node local linear models, attacking exactly the last-mile search cost that made learned indexes lose on strings.
- **Novelty:** D7b-2 recorded the string failure (Li et al.) with no surviving successor; LITS is the named 2024 repair. **Author-reported numbers not independently extracted in this session** — no band is booked until a third-party measurement exists (the DB's own methodology: unextracted author numbers get no ×).
- **Single-core judgment:** compliant (single-thread point lookups).
- **Honest band:** **unbooked pending numbers**; mechanism-level expectation ≤1.5× vs tuned string B-tree/ART on the last-mile axis [MODEL]. It matters strategically only because string keys are the W2 join's shape.
- **Cheapest falsifier (2 days):** LITS public code vs ART and B-Trees-Are-Back's adaptive B-tree on W2 string keys (P7-ds1's harness); kill if <1.2×.

## P7DS2-6 — select() is not rank(): the select-side asymmetry is the remaining rank/select lever, and phase5's falsifier is still unrun

- **Staged by:** P7-ds2. **Label:** [MEASURED, primary (Vigna, "Broadword Implementation of Rank/Select Queries"; Ashraf & Pibiri, "Engineering Compact Data Structures for Rank and Select Queries on Bit Vectors", arXiv:2206.01149; SPIDER arXiv:2405.05214)]. **Tier:** amendment to phase5 D3; constants.
- **Mechanism:** rank(i) = popcount + one block lookup — a few ns, effectively free on modern cores (phase5 D3's thesis, confirmed). select(k) is categorically harder: it depends on the *distribution of set bits*, and the classic hint/one-level-inventory + binary-search select degrades on uneven bit distributions (long zero runs defeat the hint). Dedicated select-only structures (Vigna's sparse-select; Pibiri's design-space engineering; SPIDER/Pasta Flat's SIMD final scan) trade extra inventory space to restore uniform query cost. In succinct hot paths (FM-index/Louds traversals, r-index queries), it is select — not rank — that sits on the dependent-miss critical path.
- **Novelty:** phase5 D3 logged the wave's structures and speeds but not the rank/select cost asymmetry or the "select-on-critical-path" condition; D7e-7's shape rule ("no end-to-end win in rank/select microbenchmarks") lacked the mechanism for *why some succinct loops still win* — those are the ones whose inner loop is select-bound and where a select-only structure shortens the chain.
- **Single-core judgment:** fully (per-query micro-ops; no concurrency content anywhere in this literature).
- **Honest band:** rank: ~free (confirming D3); select with generic hinted-bsearch: **2–5× slower than rank** on adversarial/uneven vectors [MODEL from the distribution-dependence arguments in Vigna's and Pibiri's papers — no single clean measured ratio found]; with a dedicated select-only structure: restored to near-rank cost at extra inventory space. End-to-end conversion remains governed by D7e-7's shape rule.
- **Cheapest falsifier:** **execute phase5 D3's designed-but-unrun falsifier** (swap `sdsl`/`poppy` rank-select for Pasta Flat in a campaign harness, hours), extended with a select-heavy arm on an uneven (low-density) vector; prediction: select-side gap ≥2× where rank-side ≈0.

## P7DS2-7 — Miss-chain accounting unifies the frontier: every measured point-lookup win here is one mechanism (Law-3 work-deletion of dependent misses), with one honest 10× shape

- **Staged by:** P7-ds2. **Label:** [MODEL from MEASURED parts]. **Tier:** synthesis/rule for the portfolio.
- **Mechanism:** inventory of this frontier's measured wins and their miss arithmetic, single-query vs batched:
  - naive binary search, 4 GB: ~32 dependent misses ≈ 1150 ns [MEASURED, P7DS2-2 source];
  - S+ tree / Eytzinger class: ~2–3 misses → **~10–15×** single-query DRAM-regime [MODEL]; 40× batched [MEASURED, single source];
  - ART (int point lookups): the node ladder keeps the probe short — consistent with P7-ds1's counters (ART 0.24 L3-misses/op vs 1.4–2.0 for scaffolded trees) and its 73–129% win over adaptive B-trees [MEASURED, third-party];
  - MPHF frontier (PtrHash/PHast): 1–2 lines, **8–12 ns/key** — i.e. *probe deletion*, the warm end of the same axis [MEASURED];
  - RMI/PGM: same miss-chain shortening, rented from a distribution assumption [MEASURED 1.27–2.9× vs the *naive* baseline].
  All of these are max()-composable slots under the campaign's composition laws (C2/C5: perfect-hash probe deletion adds a distinct 4.58× marginal on top of the portfolio; batch is subsumed after it). No structure here beats the machine's random-access floor (~7.4 ns/line measured) — the floor is the frontier's hard ceiling per independent random access, and only batch/Law-2-E1 prefetch converts latency into throughput beyond it.
- **The honest 10× shape for the single-core question:** point lookup from a *tuned classical baseline that is already 2–3 misses* (ART/S+ tree) has ≤2–4× headroom warm and ~0 structural headroom at the MPHF floor; the 10× region exists only between **naive/multi-miss structures and the floor** (binary search → MPHF-class/S+ tree ≈ 10–40×, batch-dependent) or by **deleting the probe** (C2's 4.58× portfolio slot). Any learned component must beat the S+ tree on the same axis to earn its slot (expected residual ≤1.3×, P7DS2-2).
- **Cheapest falsifier:** the P7DS2-2 SOSD port plus the C2 PtrHash arm jointly test both halves; 2 days.

---

## TOP-3 ranked findings for the 10×-single-core question

1. **P7DS2-2 — The fair-baseline rule: 40×-over-binary-search static search trees decompose into batch (>10×) × layout (≈3–4×), and no learned index or tree should be booked against naive binary search again.** The S+ tree class achieves the ~2–3-miss probe with no model and no distribution commitment; it is the honest classical baseline that bounds RMI/PGM's residual at ≤1.3× and redirects the learned-index lane's remaining value to strings (P7DS2-5) and space (RadixSpline's −99.9%). [MEASURED + MODEL]
2. **P7DS2-1 — PtrHash (SEA'25) and PHast: probe deletion at the RAM floor (8 ns/key, ~2.4 b/key) for arbitrary static domains.** Extends C2's measured 4.58× probe-deletion slot from dense domains to sparse/unknown ones; composes as max() into the T1 portfolio, never product. [MEASURED, peer-reviewed]
3. **P7DS2-7 — The unified miss-chain account: single-query point-lookup headroom above a tuned 2–3-miss structure is ≤2–4× warm; the 10×+ region is naive-structure → floor (10–40×, batch-dependent) and probe deletion (4.58× measured slot).** This is the frontier's clean statement of where a single core still has multipliers — and where it does not. [MODEL from MEASURED parts]

## Honest gaps (dropped or flagged)

- **S+ tree is not peer-reviewed** (blog + code; verified against the author's SEA'25 record). All 40×/27 ns numbers carry the single-source + batched-purity flag until the SOSD port (P7DS2-2 falsifier) runs.
- **PHast's 120 Mqps concurrency configuration unread**; per-family survey table not extracted. Numbers cited are the survey's and paper's abstract-level claims only.
- **select-vs-rank ratio (2–5×) is a MODEL**, not a single measured constant — the literature gives the asymmetry direction, no clean head-to-head number surfaced in budget.
- **LITS left unbooked** (no numbers extracted; author-reported only in the sources reached).
- **Sabek 1.4× flagged stale** against the 2025 MPHF frontier; re-benchmark designed, not run.
- The two early searches that were rate-limited were retried; no claim in this report rests on a failed search.
