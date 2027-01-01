# P7-alg5 — Randomized algorithms & sketches as single-core work reduction: HLL/CountMin/CountSketch per-op costs vs exact, sampling with bounded error, RANSAC-class acceptance, crossover analysis vs our T2 classes, and the honest semantics-disclosure regime

**Worker:** P7-alg5 (Phase 7 wave, algorithmic-complexity frontier, worker 5/6).
**Date:** 2027-01-01. **Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`
(division-6 sketch entries read in full; others headings-grepped),
`phase7/RECONCILIATION.md`, `phase7/reports/P7-alg1.md`–`P7-alg4.md`.
**Evidence classes:** [MEASURED] = on our silicon (none here — third-party rigs);
[REPLICATED] = ≥2 independent runs; [ACADEMIC] = peer-reviewed/theorem-level;
[MODEL] = my arithmetic this session from measured pieces; [SPECULATIVE] =
unverified. **Searches:** 10 successful primary-source queries (3 HTTP-429
rate-limit errors, retried after backoff). No git. This is the only file written.

## Deconfliction header (already logged — NOT re-logged here)

- **D6c-1** owns streaming *quantile* sketches (GK/KLL/P²/DDSketch). My entries
  cover the **distinct-count / frequency / heavy-hitter** sketch family, a
  different statistic — no overlap.
- **D6c-4** owns HyperANF (HLL registers *inside a BFS traversal*, graph metrics).
  My SE-1 prices HLL as a *standalone distinct-count replacement for exact
  hashing* — the per-op cost/crossover question D6c-4 explicitly does not
  answer (its band was "[MODEL from state ratio]" with a falsifier).
- **D6c-2 / D6b-7** own *membership* (Bloom/xor/cuckoo/blocked). Membership is
  1 bit/key; frequency sketches estimate counts — I only cross-reference at the
  footprint-channel level.
- **D6c-7** owns AQP *mechanisms* (BlinkDB/VerdictDB/Hoeffding); **D6c-8** owns
  the exchange-rate meta-rule (the three-test rule). My SE-3 adds what D6c-7
  lacks — the **measured a-priori-guarantee generation (PilotDB) and the
  crossover arithmetic against our scan anchor** — and my SE-6 *applies* D6c-8
  to this frontier rather than re-deriving it.
- **D6c-3** owns bitstate/supertrace (approximate visited sets in search).
  **RANSAC-class acceptance sampling is grep-verified ABSENT from all DBs** —
  SE-4 is the fresh lane.
- **P7-alg2 OA-5** owns TinyLFU admission (a Count-Min *consumer*, cache
  admission); my SE-2 prices the sketch *itself* vs exact frequency counting.
- **P7-alg1** owns T2 lower bounds; I reuse its floors as yardsticks (the scan
  floor makes sampling the ONLY way to beat Ω(N) on a full aggregate — see SE-3).
- **P7-alg4** owns word-RAM bit-parallelism (exact outputs); sketches trade
  exactness — different mechanism class.

---

## SE-1 — HyperLogLog vs exact distinct count: the crossover is a FOOTPRINT crossover, not a per-op crossover; production systems already encode the honest regime via sparse/exact hybrid mode

- **Mechanism (per-op cost accounting, from primary benchmarks):** an HLL update
  is one hash + one register load/max/store on a ~2.5–16 KB resident array.
  Measured third-party single-thread update costs: Apache DataSketches C++ HLL_8
  asymptotes at **~10.5 ns/update** (vs Google's HLL++ reference ~105 ns on the
  same rig — datasketches.apache.org official comparison); an engineering
  benchmark of the Rust DataSketches port records **~1.3–3.9 ns/update**
  (1.32 ms / 3.91 ms per 1 M distinct u64 updates, simple_hll vs datasketches —
  apache/datasketches-rust issue #495). A C++ exact-`std::unordered_set` vs HLL
  A/B benchmark records **531 ms vs 73.9 ms (~7.2×)** for the same distinct-count
  workload, with 3.1 KB vs >2 MB of state (studyplan.dev — blog-grade,
  single-source, flagged). Our own silicon anchor: an exact hash-set insert in
  the DRAM regime costs ~1 miss-throughput probe = **9.2 ns (C4/L7 anchors)**;
  a 16 KB HLL sits in L1/SLC and pays ~0 misses.
- **The crossover [MODEL, the entry's core]:** per-op, the sketch is only
  ~1–7× cheaper than the exact structure — per-op alone never pays for itself.
  The multiplier is the state ratio (O(D) vs O(ε⁻²)): once the exact table's
  working set crosses the last cache tier (D ≈ 10⁵–10⁶ entries at 24–48 B/entry
  ⇒ 2.4–48 MB, i.e. L2/LLC boundary on our class of silicon), every exact insert
  pays the L7 miss-throughput plateau while the HLL stays resident — the
  campaign's footprint→residency channel (C3's law, inverted). Below D ≈ 10⁴
  the exact set is cache-resident, per-op costs converge, and exact wins on
  accuracy at equal speed. Production systems agree with this crossover from
  the accuracy side: ClickHouse's `uniqHLL12` (4096 registers, ~2.5 KB/group)
  shows ~1.6–2.2% error above 1 M cardinality but **up to ~10% below ~1,000** —
  the docs steer small cardinalities to exact `uniqExact`. HLL++ (Heule,
  Nunkesser & Hall, Google, EDBT'13) makes the crossover a *mechanism*:
  sparse representation + **linear counting = exact** below ~5m/2 cardinality,
  bias-corrected estimate above — the sketch auto-upgrades to exactness exactly
  where the exact structure is cheap.
- **Evidence class:** [ACADEMIC, vendor-documented measured] for the 10.5 ns
  anchor; [MEASURED, engineering-grade third-party] for the ns/update range;
  [MODEL] for the crossover arithmetic against C4/L7. **Single-core:** fully —
  HLL is serial by construction; union/merge of register arrays is exact and
  serial.
- **Honest band:** 2–7× on the distinct-count *segment* where D ≳ 10⁵ and the
  output is a count [MODEL from the per-op ratio + footprint channel];
  ~1.0× and preferable-to-stay-exact below D ≈ 10⁴; **0× suite-level on T2 as
  currently composed** (distinct-count segments are a minority of
  join/BFS/sort/scan time) — do not book beyond the segment.
- **Cheapest falsifier (1 day):** add a distinct-count arm to the C4 KV
  harness: exact open-addressing set vs HLL_8 (p=12) over Zipf streams at
  D = 10³/10⁴/10⁵/10⁶, sink = estimate within declared ε of the exact count.
  Kill the entry if HLL < 1.5× at D = 10⁶, or (confirmation, not kill) if it
  is *slower* than exact at D = 10³ — that would measure the crossover's
  existence, the report's central claim.

## SE-2 — Count-Min / CountSketch frequency estimation: a SPACE play that loses per-op — the crossover is negative until the exact map is memory-bound, and the error class is one-sided

- **Mechanism (the honest per-op ledger):** a CMS update performs d = ⌈ln(1/δ)⌉
  (typically 3–7) independent hash-lookup-increment-stores — **more instructions
  and, naive-layout, d *distinct* cache lines touched per update** vs the exact
  hash map's ~1–2 lines. Per-op, the sketch is a *loss* whenever the exact map
  is cache-resident (third-party benchmarks confirm: exact dict updates sub-µs
  in optimized C++ while naive CMS pays the multi-row dispersal; GitHub
  sparkx313/count-min-heavy-hitters benchmark suite). CMS wins only when
  (i) the exact map's working set exceeds cache on a high-cardinality stream
  (same footprint crossover as SE-1) AND (ii) the query is heavy-hitter-shaped —
  the (ε, δ) guarantee is **additive in ε·N** (total stream size), so tail-key
  estimates are dominated by noise; only keys with f_i ≫ εN are meaningfully
  estimated. CountSketch tightens this under skew: per-key error in units of
  **ε·‖f‖₂** instead of ε·N ([THEOREM], Cormode & Muthukrishnan; the ‖f‖₂ vs N
  gap is exactly the Zipf-skew advantage). **Misra-Gries** is the
  disclosure-friendly sibling: k counters, **deterministic** (no hash
  randomness), error ≤ N/(k+1) with overestimation-only — [THEOREM]. Space-Saving
  achieves the same class with ~5–20 M updates/s in optimized single-core
  implementations (DaMoN'25 "Insert-Optimized Implementation of Streaming Data
  Sketches" — venue-measured, spread across implementations flagged).
- **Novelty vs DB:** no frequency-sketch entry exists; D6c-2/D6b-7 are
  membership, OA-5 is admission. The negative per-op verdict is the entry's
  value: it kills any "sketch the frequency counts" portfolio line on T2.
- **Evidence class:** [THEOREM] for bounds; [MEASURED, third-party] for the
  per-op inversion; [MODEL] for the crossover condition. **Single-core:** fully.
- **Honest band:** **~0.3–1.0× (a loss) per-op when the exact map is
  cache-resident** [MODEL from the d-rows-per-update arithmetic]; up to
  footprint-crossover gains only in the SE-1 regime (exact map memory-bound);
  **0× portfolio credit on T2 as composed.**
- **Cheapest falsifier (½ day):** CMS (ε=1%, δ=1%) vs exact hash map increment
  on a Zipf stream at matched footprint; kill if CMS is not ≥1.2× *slower*
  per-op at D = 10³ (confirming the negative) or fails its declared ε·N bound
  on the measured stream (the disclosure test).

## SE-3 — Sampling-based estimation with a priori error guarantees vs exact scan: the only 10×+ band in the randomized frontier, gated on statistic-shaped outputs and N ≳ 10⁶ rows

- **Mechanism (crossover vs our scan anchor):** P7-alg1 LB-1 proves the exact
  full-scan aggregate floor is Ω(N/B) bytes read once — no fixed-problem
  software lever beats it. Sampling is the one legal walk-around: a mean/sum/
  percentage over N rows needs only O(ε⁻² log(1/δ)) independent samples
  ([THEOREM], Hoeffding/Chernoff — independent of N), so the speedup ≈ the
  inverse sampling fraction and grows linearly in N. Block-level sampling keeps
  the sampled reads sequential (same bandwidth regime as the scan), so the
  crossover is clean: **speedup ≈ 1/f, crossover where (sample block count +
  synopsis build) < full scan**. Measured anchor: **PilotDB** (arXiv:2503.21087,
  database-agnostic AQP with *a priori* error guarantees via TAQA/BSAP,
  evaluated on PostgreSQL, SQL Server and DuckDB) reports **up to 126× speedup
  at 5% guaranteed error / 95% confidence** — the strongest single-core-
  compliant measured number in this entire frontier (the older BlinkDB >200×
  was distributed-baseline, already de-rated by D6c-7 to 10–200× on the
  segment). Counter-anchor (honesty): "Approximate Query Processing: No Silver
  Bullet" (Agarwal et al., SIGMOD'17) shows AQP's wins vanish on
  low-selectivity/dense-data queries where sampling overhead is not amortized —
  the crossover exists and is real.
- **Crossover arithmetic on our anchors [MODEL]:** at our measured scan
  bandwidth (59–103 GB/s, P7-alg1 LB-1), a 1 GB scan costs 10–17 ms; a 1%-error
  aggregate needs ~2–7 × 10⁴ samples = a few MB of sampled blocks + overhead —
  sampling pays ~5–10× at 1 GB, ~50–100× at 10 GB, ~0× (overhead-dominated)
  below ~10⁷ rows ≈ 100 MB. At our 256K-vertex / MB-scale kernels: **0×** —
  the exact scan is already under a millisecond and PilotDB-class machinery
  would cost more than it saves. The band is real but lives at census/telemetry
  scale, which our T2 suite does not currently contain.
- **Novelty vs DB:** D6c-7 logged the AQP mechanism class and the de-rated
  BlinkDB band but no a-priori-guarantee system, no measured 126× anchor, and
  no crossover arithmetic vs the scan floor. This entry is that missing column.
- **Evidence class:** [ACADEMIC, in-paper measured, arXiv TR — acceptance of
  PilotDB unverified, flagged] for 126×; [THEOREM] for the sample bound;
  [MODEL] for the crossover. **Single-core:** fully — block sampling is serial.
- **Honest band:** 10–126× on statistic-shaped aggregates over ≳10⁷-row inputs
  [ACADEMIC upper + MODEL crossover]; 0× on our current T2 scale; never applies
  to discrete-artifact outputs (D6c-8 test (i) — a sampled BFS is not a BFS).
- **Cheapest falsifier (1 day):** block-sampled AVG/percentile arm over a
  1–4 GB synthetic scan on the campaign machine vs the full scan, ε = 1% and
  5%, sink = sampled estimate within declared CI of exact. Kill if speedup
  < 2× at 1 GB (predicted 5–10×) or if the CI mis-covers on skewed data.

## SE-4 — RANSAC-class acceptance sampling: feasibility-class conversion, not a multiplier — the 4×–7000× numbers are *within-family* engineering, and the honest disclosure is nondeterminism + a distribution assumption

- **Mechanism:** RANSAC (Fischler & Bolles, CACM 1981) converts robust model
  fitting from an exact-exhaustive problem — every s-subset is a hypothesis
  (O(Nᵏ) enumeration; LMedS-class deterministic alternatives cost O(N²) or
  worse) — into a sampled-acceptance loop: draw s points, fit, count inliers;
  k = log(1−p)/log(1−wˢ) iterations give success probability p at inlier ratio
  w ([THEOREM], the standard analysis). With w = 0.5, s = 4 (essential matrix):
  k ≈ 72 for p = 0.999; with w = 0.9 (line fit): k ≈ 5. The structure is
  identical to D6c-3's bitstate class (feasibility against an infeasible exact
  baseline) — **the strongest form of a complexity-reduction claim, but it
  banks 0× on an existing measurable workload; it creates a workload that
  cannot be run exactly at all.** Within the RANSAC *family*, the engineering
  ladder is measured: **USAC** (Raguram, Raguram, Frahm & Pollefeys, PAMI 2013)
  reports **4×–7000× vs baseline RANSAC** across homography/fundamental/
  essential scenarios (upper tail is scenario-specific — flagged), and
  **MAGSAC++** (Barath, Noskova & Majdik, CVPR 2020) is reported fastest by
  "almost an order of magnitude" vs GC-RANSAC/RANSAC/MSAC on six datasets while
  removing the hard inlier threshold.
- **Semantics-disclosure specifics (why RANSAC is the hardest honesty case):**
  (a) output is **nondeterministic** — seeded generators required for
  reproducibility, and several mainstream implementations (OpenCV pre-USAC
  params, irurueta libraries) expose no seed (GitHub issues verified);
  (b) p bounds *hypothesis discovery*, **not accuracy**: an all-inlier sample
  can still fit a degenerate model — verification is a separate stage (USAC's
  pre-emptive validation); (c) w is a *distribution assumption* — under
  adversarial outlier structure the iteration bound is void; (d) acceptance is
  a *decision*, not a value — fitting into D6c-8's test (i) only when the
  downstream consumer is itself decision-shaped.
- **Novelty:** grep-verified absent from every DB (phase4/5/6 and P7-alg1..4).
  Logged as a cross-domain mechanism template + boundary ruling for T2 (no
  geometry kernels in the suite).
- **Evidence class:** [THEOREM] for the iteration bound; [ACADEMIC,
  in-paper measured] for USAC/MAGSAC++; the T2 non-applicability is a ruling.
  **Single-core:** fully — the classic form is one core, one hypothesis at a
  time; all cited numbers are CPU settings.
- **Honest band:** 0× on T2 (no home); feasibility-class elsewhere;
  4×–7000× only *within the family* vs naive RANSAC [ACADEMIC, scenario-
  dependent]. **Cheapest falsifier:** none on T2; if a geometry-shaped kernel
  ever enters the suite, run MAGSAC++ vs naive RANSAC on it (1 day, OpenCV
  arm) and kill any claimed transfer if the speedup < 2×.

## SE-5 — The semantics-disclosure regime: five clauses every approximate result must carry before it can enter a 10× claim

- **Mechanism:** distilling the failure modes surfaced across SE-1..SE-4 plus
  the user-side evidence (HILDA'17 study: analysts systematically
  *misunderstand* uncertainty presented by AQP systems — Domoritz et al.;
  confidence intervals alone are not sufficient disclosure): approximate wins
  are bookable only under an explicit, machine-checkable contract:
  1. **Error class, named:** additive ε·N (CMS — useless for tail keys),
     ε·‖f‖₂ (CountSketch — skew-tightened), relative ε (DDSketch-class),
     rank ε (KLL/GK), or "none" (t-digest — unbookable per D6c-1's flag).
  2. **Tail probability + its model assumptions:** δ attaches to an
     independence assumption (pairwise-independent hashing; *i.i.d. or
     uniformly-sampled rows* for Hoeffding sampling). Adversarial key streams
     void CMS bounds unless the hash seed is secret/seeded (the mergeable-
     sketch attack literature's standard caveat); RANSAC's p assumes
     homogeneous inlier distribution. The disclosure names the assumption,
     not just the number.
  3. **One-sidedness direction:** CMS/Misra-Gries overestimate only — safe for
     pruning/eligibility gates, unsafe for accounting, payments, or any
     consumer where over-estimation is the failure mode. HLL is two-sided with
     bias tables (HLL++). The consumer decides, so the disclosure must state
     the direction.
  4. **Determinism and merge semantics:** seeded RNG (RANSAC-class) or fixed
     hash seeds (sketches) for reproducibility; error composition under merge
     (HLL unions are exact register-ORs — error ε holds for the union; CMS
     error *sums* across merged sketches; D6c-8's max()-not-product law applied
     to error, not speedup).
  5. **Exact-verify downstream:** no estimate feeds an exact-artifact consumer
     without exact verification (the filter-then-verify shape; D6c-8 test (i)
     and the analog-CIM boundary ruling both already encode this — this clause
     makes it a per-result requirement).
- **Novelty:** the DB has honesty *flags* scattered across entries (D6c-1's
  t-digest flag, D6c-3's inadmissibility warning, D6c-8's three tests) but no
  consolidated per-result contract. This entry is the consolidation, extended
  by the two clauses the DB lacks (adversarial-seed and merge-composition).
- **Evidence class:** [MODEL/synthesis over THEOREM-class bounds + ACADEMIC
  user study]. **Single-core:** n/a (a contract).
- **Honest band:** 0× direct; its value is *protective* — it caps which of
  SE-1..SE-4's bands can be booked into a composed 10× claim (under SE-5, the
  T2 answer is: only SE-3, only at census scale, only with CI columns attached).
- **Cheapest falsifier:** an audit, not an experiment — run the five clauses
  against every approximate-result entry in the DB (D6c-1..-4, -7, OA-5,
  D10E-7); any entry failing clauses 1–3 downgrades to [MEASURED,
  unbounded-error] or drops.

## SE-6 — Crossover synthesis vs our workload classes: where trading exactness for 10×+ actually pays, honestly

- **The table [MODEL over MEASURED anchors + THEOREM bounds], per T2 class:**
  - **Scan:** exact is at the Ω(N/B) floor (LB-1); sampling is the only walk-
    around and pays **0× at our scale, 10–126× only at ≳10⁷-row statistic-
    shaped aggregates** (SE-3). Below that scale, exactness is free — never
    trade it.
  - **Hash join / KV probe:** distinct-count segments pay 2–7× for HLL only at
    D ≳ 10⁵ where the exact table exits cache (SE-1); frequency sketches are a
    per-op **loss** until the exact map is memory-bound (SE-2); the
    admission-sketch lane (OA-5) remains the only sketch adjacent to the KV
    kernel with a plausible 2×+ path. The join's *decision* outputs are exact
    artifacts — untradeable.
  - **BFS:** the sketch lane was already banked at the feasibility level
    (D6c-4 HyperANF, ≥10× vs infeasible exact, [MODEL]); no new multiplier
    found; the SE-1 crossover arithmetic applies only to metric/aggregation
    segments, not the traversal itself.
  - **Sort:** exactness IS the output — the randomized lane contributes 0×,
    the only legal levers there are the integer-model ones (LB-2/alg3-E2).
- **Where 10×+ genuinely pays (the frontier's honest answer):** (a) sampling
  aggregates at census scale with *a priori* guarantees (SE-3's measured
  126× band — the only measured ≥10× in this frontier that is single-core
  compliant); (b) feasibility-class conversions (RANSAC, HyperANF, bitstate:
  infeasible-exact → feasible-approximate) — these bank **no** multiplier on an
  existing workload but enable work that cannot be done at all; a portfolio
  claim must book them as *new capability*, not speedup. (c) Everything else —
  HLL/frequency sketches on cache-resident problems — prices at ~1.0× or
  negative per-op.
- **This confirms D6c-8's three-test rule from the cost side**, and extends it:
  test (iii) ("baseline superlinear or memory-bound") is exactly the SE-1/SE-2
  footprint crossover, now quantified at D ≈ 10⁴–10⁶ for our silicon class.
- **Evidence class:** [MODEL]. **Cheapest falsifier:** SE-1's and SE-3's
  falsifiers are the portfolio-level tests; if both die, this frontier closes
  at "supporting lane, ≤1.2× suite credit, feasibility-class only."

---

## Dropped claims (per rules, stated explicitly)

- The studyplan.dev 7.2× exact-vs-HLL end-to-end number is **blog-grade,
  single-source** — retained in SE-1 flagged as directional only; the
  DataSketches vendor numbers (10.5 ns/update) and the rust-port benchmark
  (1.3–3.9 ns/update) carry the quantitative weight.
- The submillisecond.com "58 ns p99 insert" figure: blog-grade, rig-undersized
  (2-vCPU EC2); dropped from any band, cited only as existence evidence.
- USAC's "7000×" upper tail: scenario-specific (degenerate hard cases), cited
  as the band's ceiling only, never as an expected value.
- One claim I could not verify to standard: a peer-reviewed *single-core
  end-to-end* comparison of CountSketch vs exact counting with wall-clock
  numbers on modern silicon — no such primary source surfaced in budget; SE-2's
  per-op inversion rests on the theorems + third-party engineering
  benchmarks, and its band is [MODEL], not [MEASURED].
- Any RANSAC number applied to T2: no home in the suite — ruled out in SE-4
  rather than extrapolated.

## TOP-3 (highest campaign value for the 10×-single-core question)

1. **SE-3 — PilotDB-class sampling with a priori error guarantees is the only
   measured ≥10× single-core-compliant band in the randomized frontier
   (126× at 5% err/95% conf), and its crossover against our scan floor is now
   quantified: ~0× below ~10⁷ rows, 10–126× above.** It hands the campaign a
   new workload-class predicate (statistic-shaped aggregates at census scale)
   with a one-day falsifier on a synthetic scan arm.
2. **SE-1 — the HLL/exact crossover is a footprint crossover at D ≈ 10⁴–10⁶,
   not a per-op win (sketch updates are only 1.3–10.5 ns vs 9.2 ns/probe
   exact): 2–7× segment-level at high cardinality, 0× and stay-exact below,
   with production systems (HLL++ linear counting, ClickHouse) already
   encoding the honest switch.** One-day falsifier on the existing C4 arm;
   it is also the quantified instantiation of D6c-8's test (iii).
3. **SE-2 (negative) + SE-5 (the contract) — frequency sketches lose per-op to
   cache-resident exact maps, and every approximate result must carry the
   five disclosure clauses (error class, δ + model assumptions, one-sidedness,
   determinism/merge semantics, exact-verify downstream) before it can enter a
   composed 10× claim.** Together they cap this frontier's portfolio
   contribution at ~1.1–1.3× suite-level on current T2 and protect the
   campaign's honesty ledger from unbookable approximate wins.
