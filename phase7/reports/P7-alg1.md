# P7-alg1 — Lower-bound frontier: what I/O & communication-complexity theory PROVES for the T2 workloads (hash join, BFS, sort, scan), and the measured gaps that remain

**Worker:** P7-alg1 (Phase 7 wave-1, algorithmic-complexity frontier).
**Date:** 2027-01-01. **Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`
(relevant entries grepped and read in full), `phase7/RECONCILIATION.md`.
**Evidence classes used:** [MEASURED] = run on our silicon; [REPLICATED] = ≥2
independent runs; [ACADEMIC] = peer-reviewed/theorem-level, incl. third-party
measured numbers; [SIMULATED] = non-native rig; [MODEL] = arithmetic derived
from measured constants by me this session; [SPECULATIVE] = unverified.
**No git commands used. This is the only file written.**

## Deconfliction header (what was already logged — NOT re-logged here)

- **D10C-06** (d10-xdom3): Hong–Kung / Ballard–Demmel communication lower bounds
  for *matmul* (Ω(n³/√M) words) + s-step Krylov. **This report extends the
  same theory family to the T2 workloads; the matmul floor itself stays where
  it is.**
- **D6-algo5-5 / R4** (d6-algo5, d3-mem5): radix-partitioned hash join
  (Balkesen et al., TKDE'13) — the *upper-bound* side of join I/O optimality.
- **D7D-1, D7D-4, D7b-7**: hash-table design points, funnel/elastic hashing,
  cache-oblivious verdict (phase4-D5). Sort-side: **D11-1/D11-2** (AlphaDev).
- **Measured anchors reused (not new):** X2 (CSR BFS 0.8 ms vs edge-list
  4,267 ms, 256K-vertex graph — `phase5/EXPERIMENTS.md`), C4 (OA 9.2 ns/probe
  on 256 MB table; ~17 GB/s random-line traffic — `phase6/c4-comp.md` §5.4),
  L7 (miss-throughput regime), C2/C4 work-deletion multipliers, C3 batch×residency law.
- Searches: 8 successful + 2 rate-limited (HTTP 429, 45 s backoff, both retried
  successfully). One claim I could not verify to my standard was **dropped**
  (noted in §3e).

---

## 1. The bound structure per T2 workload (what is provably unavoidable)

### LB-1 — Scan: the bound is Ω(N) bytes read once, and it is trivially tight — scan has NO algorithmic headroom
- **Mechanism:** a full scan must observe every input element once (otherwise
  it cannot produce the correct output for an arbitrary value); one streaming
  pass achieves it. In the EM model this is Θ(N/B) — the same quantity the new
  BFS paper (LB-4) calls the *scan lower bound*, the universal floor.
- **Novelty:** none as a theorem; the novelty is the *portfolio consequence* —
  scan contributes a hard ≤~1.0× algorithmic multiplier to any 10× claim, so
  the T2 multiplier must come entirely from representation/work-deletion on
  join/BFS/sort. This makes scan the *control kernel* of the portfolio
  arithmetic: any composed T2 portfolio's geometric mean is capped by the
  other three kernels' headroom.
- **Evidence class:** [ACADEMIC, theorem-level] for the bound; [MEASURED,
  third-party] for the achievable constant — single-core STREAM on M-class
  silicon reaches 59–103 GB/s (M1→M4; arXiv:2502.05317, "Apple vs. Oranges").
  The campaign has never run its own streaming-bandwidth arm (EV-2 blocked
  does *not* block this — bandwidth needs wall-clock only).
- **Single-core judgment:** pure — the bound is a one-core statement.
- **Honest band:** algorithmic headroom on scan **1.0×** (provable);
  microarchitectural headroom (prefetch/paging) ~1.1–1.5× [MODEL].
- **Cheapest falsifier (½ hour):** memcpy/sum-reduce arm on the campaign
  machine, wall-clock; report GB/s vs the 59–103 GB/s M-class band. If we sit
  >1.5× below it, there is a measurable microarch gap worth one entry; else
  scan closes as "at the floor."

### LB-2 — Sort: a three-tier bound structure, and the tiers disagree about which algorithm is optimal
- **Mechanism:** (a) comparison sorting is Ω(n log n) comparisons —
  information-theoretic, also holds for sorting networks (0-1 principle
  underpins network lower bounds; AKS matches it asymptotically but is
  impractical, Batcher wins in practice). (b) In the EM model, comparison
  sorting needs **sort(N) = Ω((N/B)·log_{M/B}(N/B)) I/Os** (Aggarwal–Vitter,
  CACM 31(9) 1988) — tight via mergesort/funnelsort variants. (c) For
  **integer keys** the EM bound was open for ~30 years: the first tight bound
  is *conditional* on a network-coding conjecture (Farach-Colton, Farhadi,
  Hajiaghayi, et al., "Lower Bounds for External Memory Integer Sorting via
  Network Coding," CACM 64(1) 2021; arXiv:1811.01313).
- **Novelty for the campaign:** the bound structure itself licenses an
  algorithm lane the campaign's sort kernel has not measured: because (c) is
  still conditional-open, **radix/integer sorting legitimately walks around the
  comparison wall** — the lower bound does not apply to it. Third-party
  measured: LSD radix ~15 ns/elem vs std::sort ~74 ns/elem at 67 M random u32
  keys (~5×), flat in N (Crucible shootout blog — blog-grade, single source).
- **Evidence class:** [ACADEMIC, theorem-level] for (a)/(b); [ACADEMIC,
  conditional] for (c); the radix-vs-std::sort number is [ACADEMIC/blog-grade,
  single-source — flagged].
- **Single-core judgment:** fully single-core (serial radix passes).
- **Honest band:** **2–5× on sort-heavy fixed-width-key workloads** [MODEL
  from the blog-grade datum + the known flat-cost behavior], decaying to ~1×
  where keys are strings/variable-width (the D12a-05 boundary finding already
  showed the same fixed-width-vs-string split at 6.7× vs ~1.3×). Fair baseline
  is post-AlphaDev libc++ (D11-1/D11-2) — the marginal is over *that*, not a
  strawman.
- **Cheapest falsifier (1 day):** LSD radix (u32, 4 passes) vs current libc++
  `std::sort` on the campaign sort kernel, D8 paired harness, sink = sorted
  output equality. Kill if <1.5× on the u32 shape.
- **Campaign gap statement:** the campaign has never measured its sort kernel
  against the EM floor. Without PMU (EV-2 blocked) we cannot count misses
  directly; the honest measurable proxy is runtime vs a bytes-moved model
  [MODEL] or a Linux `perf` rerun. Flagged as the sort lane's open measurement.

### LB-3 — Hash join: the I/O count is provably optimal already; the residual gap is a hardware constant, and the probe floor is one unpredictable line per probe
- **Mechanism:** partitioned/two-pass hash join is I/O-optimal in the EM model
  (matches scan/sort(N) floors; N < M² gives O(N/B) — the classic two-pass
  condition; our D6-algo5-5 radix-join entry is the measured instantiation).
  For the probe phase, the communication-complexity floor is sharper: each
  probe must transfer ≥1 cache line whose address is not known in advance —
  Ω(N) *random* line transfers (set-intersection/disjointness gives Ω(n)
  communication in the red-blue model; the AGM/worst-case-optimal-join line
  (Ngo et al., arXiv:1203.1952) gives the Ω(output) time floor for the join
  result itself). **No I/O-model bound allows fewer than one unpredictable
  line access per probe of an unmodified problem.**
- **Novelty:** the *gap arithmetic* below is new to the campaign, and its
  conclusion redirects the portfolio: the measured campaign probe rate already
  sits at a miss-throughput plateau (L7), and the remaining distance to the
  provable floor is owned by hardware MLP, not software.
- **Evidence class:** [ACADEMIC, theorem-level] for the bounds; [MEASURED] for
  campaign numbers (C4: OA 9.2 ns/probe on 256 MB; ~17 GB/s random-line traffic);
  [MODEL] for the derived floor: 64 B/line at 59–103 GB/s single-core streaming
  ⇒ **0.6–1.1 ns/probe** ⇒ measured residual gap **≈8–15×** vs the bandwidth
  floor. The streaming-vs-random penalty itself (59–103 GB/s vs 17 GB/s) is
  **3.5–6×** [MEASURED campaign + ACADEMIC third-party, cross-consistent].
- **Single-core judgment:** pure. Crucially, the floor is a *latency×MLP*
  product: closing even part of the 8–15× needs overlapped misses at MLP
  ~10–16 (E-law2x measured the batch-k peak at k=16 — the hardware's own
  statement of its MLP ceiling). That is the E9' speculative dependent-load
  endgame, not a compiler/layout lever.
- **Honest band:** software-closable headroom on the probe phase after C4's
  5.4–6.5× work-deletion: **~1.0–1.3×** (instruction-side only) [MODEL];
  hardware-closable: up to ~8–15× at infinite MLP [MODEL], realistically the
  E9' band. **10× from the join lane on a fixed problem is therefore not
  purchasable in software — the bounds prove the 10× must come from changing
  the problem (work-deletion, C2/C4 pattern), which is exactly where C2/C4
  banked it.**
- **Cheapest falsifier (½ day):** add a batch-k MLP sweep to the C4 DRAM arm
  (k = 1,4,16,32) and check the plateau slope against 9.2 ns/probe ÷ k;
  if throughput keeps scaling past k≈16, my MLP-ceiling attribution is wrong.

### LB-4 — BFS: the floor is ONE PASS over the graph, and a Dec-2026 theorem now says you can get within polylog of it — the campaign's CSR result is the practical face of that theorem
- **Mechanism:** scan lower bound Θ(1 + (N+E)/B) I/Os for BFS (every edge
  incident to a visited frontier must be read). Mehlhorn–Meyer (2002) got
  O(sort(N+E)); **new: Dhulipala, Giliberti, Li, "External-Memory BFS, Shortest
  Paths, and DFS in Near-Optimal I/Os" (arXiv:2612.25051, submitted 2026-12-15):
  BFS and SSSP in O(log³N · scan) I/Os, DFS in Õ(scan), deterministic, O(B)
  memory** — by preprocessing the graph into a layout tailored to the search.
  This is the theorem-level confirmation of the campaign's X2 mechanism:
  *representation/layout IS the entire remaining gap between practice and the
  provable floor.*
- **Novelty:** new to the DB (no EM-BFS entry exists; d6-algo2's graph lane has
  no lower-bound entry). Fresh (2 weeks old, arXiv-only — acceptance
  unverified; flagged).
- **Evidence class:** [ACADEMIC, theorem-level] (arXiv, not yet
  peer-review-verified); campaign side [MEASURED].
- **Single-core judgment:** fully single-core (the EM model IS the single-core
  abstraction; the paper's algorithms are sequential).
- **Honest band — the measurable gap:** X2's CSR BFS runs 0.8 ms on the 256K-
  vertex graph. A CSR of that graph is ~tens of MB and L2/SLC-resident; a pure
  scan of it at L2/SLC-class bandwidth would take ~0.1–0.3 ms ⇒ **t_BFS/t_scan
  ≈ 3–8× residual overhead** [MODEL, derived from measured pieces — the ratio
  itself is unmeasured]. That residual is frontier-queue + branch + bookkeeping
  work, not I/O. At DRAM scale the polylog theorem says the residual can be
  compressed to near-scan by layout alone — consistent with X2's 5,300× being
  representation-driven.
- **Cheapest falsifier (½ day):** add a t_scan(CSR) arm to `x2_bfs_repr.c`
  (sum of adjacency arrays, sink-verified), report t_BFS/t_scan. If ≤2×,
  CSR BFS is effectively at the floor and the BFS lane closes as
  "floor-reached at this scale"; if ≥4×, one more representation lever is
  measurable.

### LB-5 — Boundary/negative: the bounds are SILENT on dependent-pointer workloads — no theory floor prices the serial-chain lane
- **Mechanism:** red-blue pebbling gives superlinear I/O floors (FFT:
  Ω(n log n / log M), Hong–Kung 1981 [ACADEMIC, theorem-level; extends
  D10C-06's matmul statement to FFT]) only for DAGs with *known, shared*
  structure. A dependent pointer chase is a path DAG: its I/O lower bound is
  just Ω(chain length) reads — every bound is tight at "read each node once,"
  i.e., the theory prices no headroom in either direction. The ρ-cycle trap
  (Phase 4/5) even shows the *measured* side can be wrong by ~50× there.
- **Novelty:** a negative/boundary entry — the campaign's central serial-chain
  question (E9', batch, prefetch) has NO provable floor to grade against; all
  its bands must remain measured-only. This is the honest answer to "what do
  lower bounds prove is unavoidable" for the chase kernel: **nothing beyond
  one visit per node.**
- **Evidence class:** [ACADEMIC, theorem-level] + campaign [MEASURED] ρ-trap.
- **Single-core:** pure. **Honest band:** 0× banked (a boundary ruling).
- **Cheapest falsifier:** none needed (a ruling, not a claim).

### LB-6 — Synthesis: the lower bounds prove the 10× must live in problem redefinition — and the campaign's measured winners are exactly that
- **Mechanism:** every bound above is stated on a *fixed problem instance*:
  scan reads N, sort compares n log n (or integer-walks-around it), join probes
  one unpredictable line per probe, BFS reads the edges once. Work-deletion
  (C2's perfect-hash probe deletion, 4.58×; C4's 5.4–6.5× on join) and
  representation switch (X2, 5,300×) do not violate any bound — they change the
  problem: exploit the dense domain, exploit the known graph structure. The
  theory therefore *proves the partition*: on fixed problems the remaining
  software gap is constants (scan ~1.0×, join-probe hardware-owned, BFS near
  floor); across problem redefinitions the bounds are silent and the campaign's
  only measured ≥5× lives.
- **Novelty:** no DB entry states this partition; it unifies D10C-06's floor
  idea with C1–C5's composition measurements under one theorem-grounded
  accounting.
- **Evidence class:** [MODEL] (synthesis over [ACADEMIC] bounds + [MEASURED]
  campaign results).
- **Single-core:** pure. **Honest band:** applies only where the problem is
  genuinely redefinable (dense domains, known structure); adversarial/opaque
  inputs collapse back to LB-1/LB-3 floors.
- **Cheapest falsifier:** none beyond LB-2/LB-4's falsifiers; kill this entry
  if either falsifier shows a fixed-problem software lever ≥2× that the bounds
  should have forbidden.

### §3e — Dropped claim (stated per rules)
- I could not verify, from primary sources in budget, any peer-reviewed
  *measured* end-to-end number for "EM-optimal hash join on a single core vs
  naive join" beyond the already-logged Balkesen line; a vendor-grade "2–4×
  stencil-specialized hash join" figure already sits flagged in D10C-05's
  neighborhood and was not re-chased. No new claim is made from it.

---

## TOP-3 (highest campaign value)

1. **LB-6 — the bounds prove the 10× lives in problem redefinition, and the
   measured ≥5× results (X2, C2, C4) are exactly that class.** Turns the
   lower-bound literature into a portfolio-partition argument: fixed-problem
   lanes are constants or hardware-owned; the campaign's multiplier lane is
   theory-silent ground. Directly prices what Phase 7's remaining composition
   work should attempt (redefinition levers) and what it should stop attempting
   (faster probing of a fixed problem).
2. **LB-3 — the join-probe residual gap (9.2 ns/probe measured vs 0.6–1.1
   ns/probe provable-bandwidth floor) is a hardware-MLP constant (~8–15×),
   with the k=16 batch peak as its measured signature.** Closes the "probe
   faster in software" lane honestly and hands the gap to E9'; cheapest
   falsifier is a half-day k-sweep on the existing C4 arm.
3. **LB-4/LB-2 — two unmeasured, cheap falsifiers that decide whether two T2
   kernels are already at their provable floors:** t_scan(CSR) arm on BFS
   (½ day; decides if X2's 0.8 ms is floor-reached or ~3–8× above), and LSD
   radix vs post-AlphaDev libc++ on u32 (1 day; decides if the sort kernel
   has a 2–5× walk-around-the-comparison-wall lane the campaign never banked).
