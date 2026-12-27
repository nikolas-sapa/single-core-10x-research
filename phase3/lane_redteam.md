# Phase 3 — Lane: Red Team (attack on Phase 2's biggest claims)

Lane output. Verdicts: **CONFIRMED / WEAKENED / REFUTED** per claim. All local numbers are
[MEASURED] on this machine (Apple M3, `cc -O2`, Apple clang, unpinned DVFS, single runs —
same method and same DVFS caveat as lane 8). Controls were compiled from /tmp scratch copies;
**no repo file other than this report was modified.** Every local control verified output
sinks identical to the original kernel's (chase: same permutation & deref counts by
construction; hash join: sink 262,628 in all five variants, matching lane 8's recorded sink).

---

## Claim 1 — "E2b: software issue/use decoupling recovers 10.3× on latent-parallel pointer work"

### What the code actually does (`experiments/benchmarks/chase_variants.c`)

| variant | total derefs | distinct chains | chain depth (hops per chain) |
|---|---|---|---|
| `chase_dep` | HOPS = 2²⁰ | **1** | **2²⁰** |
| `chase_kchains(k)` | HOPS × **k** | k | 2²⁰ |
| `chase_batch(k)` | **HOPS** = 2²⁰ | **k** | **2²⁰/k** |

**Same NUMBER of dereferences: yes** (dep vs batch). **Same number of DISTINCT chains and
same per-chain depth: no** — batch k=32 replaces one 2²⁰-deep serial chain with 32 chains of
2¹⁵ hops. The speedup is bounded by construction: T_batch ≈ (HOPS/k)·L_round ≥ (HOPS/k)·L, so
speedup ≤ k·(L/L_round) ≈ k. The measured 10.3–13.4× is k=32 realized at ~32–42% efficiency
(≈10–13 concurrent misses — the MSHR/queue limit), i.e. **it measures the machine's MLP
ceiling, not a software scheduling discovery**. Lane 8's finding 3 partially concedes this
("changes semantics") but the SYNTHESIS headline ("recovers 10.3×") drops the concession.

### The "naive interleaving fails" finding is a work-accounting artifact [REFUTED]

`chase_kchains(k)` performs **k× more dereferences** than `chase_batch(k)`, but lane 8's
table prints both as "ms per 2²⁰ hops" — overstating kchains' cost by k. Per-deref (my runs):

| k | kchains ns/deref | batch ns/deref | batch edge |
|---|---|---|---|
| 4 | **1.77** | 2.44 | **kchains wins** |
| 8 | 1.64 | 1.39 | 1.18× |
| 16 | 0.92 | 0.86 | 1.07× |
| 32 | 0.85 | 0.57 | 1.49× |

"Naive interleaving fails / load-use chaining defeats MLP" is backwards at k=4 and a ≤1.5×
effect at k=32. The monotone worsening in absolute ms is almost entirely the k× work
inflation, plus bandwidth saturation (k=32 does 32 M random loads).

### Is the 10.3× the "software futures" mechanism at all? No [REFUTED as mechanism, control experiment]

I built fused controls (no `nxt[]` staging array, no issue/use split — the exact form lane 8
claimed is defeated) in `/tmp/fair_chase.c` + `/tmp/redteam2.c`, all noinline, `cc -O2`
(staging verified NOT compiler-fused in the original binary: the gather loop
`ldr w,[x24,x,lsl #2]` + `stp` to `nxt[]` is distinct from the vectorized use loop):

| variant, 4 MB table, k=32 | ns/deref | speedup vs paired dep (7.27 ms, 6.9 ns/hop) |
|---|---|---|
| dependent (serial) | 6.93 | 1.0× |
| batch (original E2b form) | 0.58 | 11.9× |
| fused, single accumulator (original kchains form, equal work) | 0.82 | 8.2× |
| **fused, 4 accumulators — no staging at all** | **0.53** | **13.1×** |

The explicit issue/use staging contributes **nothing**; plain fused code with independent
accumulators — i.e., code an ordinary compiler can emit — reproduces and slightly exceeds the
10.3×. The gap between "batch" and "fused 1-acc" (the 1.4× lane 8 attributed to
"issue/use decoupling beating dependency chains") is fully explained by the serial
`acc += cur[j]` add chain, not by staging.

**DRAM-resident control (64 MB table, k=32):** dep 80–92 ns/hop (~260–290 cycles — the true
DRAM class); batch 4.89 ns/deref → **16.5×**; fused-4-acc 8.77 ns/deref → **8.8×**. So at
true DRAM residency explicit staging finally helps, **1.8×** — consistent with the
independent software-futures literature: AMAC, Koçberber, Falsafi, Grot, PVLDB 9(4), 2015 —
up to **2.3×** on irregular lookups; Chen, Ailamaki, Gibbons, Mowry, ICDE 2004 — **2.0–2.9×**
(join phase prefetching). Nobody in that literature reports ~10× from probe restructure
alone; the ~10–17× in E2b is OoO+MSHR parallelism given a 32-way independent workload.

### Additional defects found

1. **Baseline mislabeled**: the 4 MB table exactly equals the M3's L2 (`sysctl hw.cachesize`
   L2 = 4,194,304 B). It is L2-boundary-resident, not "DRAM/L3-resident" as lane 8 states.
   The true DRAM serial chase is ~82 ns/hop, ~12× slower than E2b's 5.75 ms/2²⁰ baseline —
   so E2b's absolute baseline understates real serial-chase cost by ~12×.
2. **Cycle arithmetic error in lane 8**: "5.75 ms → ~55–60 cycles/hop serial". 5.75 ms/2²⁰ =
   5.48 ns/hop ≈ **18–22 cycles** at 3.2–3.7 GHz (L2 latency class — consistent with defect 1).
   The "~6 cycles/hop at k=32" side is right (0.53 ns ≈ 1.8 cycles → MLP ≈ 10–13 ✓).
3. **DVFS spread**: my replications of the same binaries give 10.3–13.4× for the same
   batch-32/dependent pair across sessions; lane 8's "medians of 3" did not pin clocks.

### Verdict on Claim 1: **WEAKENED (headline number REFUTED as a mechanism claim)**

- CONFIRMED: an OoO M3 converts 32-way latent pointer parallelism into ~10–17× [MEASURED];
  explicit software staging is worth **≤1.8×** [MEASURED, and consistent with AMAC 2.3×];
  truly serial chains get ~1.0× from software [CONFIRMED, E2 correction].
- REFUTED: "software issue/use decoupling recovers 10.3×" — the 10.3× is k-way workload
  parallelism × OoO MLP machinery; the naive-vs-batch "form matters" contrast was a k×
  work-accounting artifact; and an unstaged fused form matches the batched form.
- Consequence: E2b is **not** a "software proof-of-concept at 10.3×" for an AMU/futures ISA.
  It is (at best) evidence that *batchable* W2 code already runs ~10× above serial on
  existing OoO hardware — which *lowers* the marginal value of AMU on such code and *raises*
  the value of AMU only for ILP-1 serial chains (IMPICA-class, unchanged).
- T3 consequence: re-anchor W2 serial baselines at ~80–90 ns/hop DRAM-resident, not 5.48 ns.

---

## Claim 2 — "E2c: 1.35× on real hash join"

### Replication [MEASURED]

Original binary on this machine: naive 96.7 ms, batch-16 61.1 ms → **1.58×** (lane 8: 62.5 →
46.7 ms = 1.35×). Same sink (262,628) both variants ✓. The run-to-run spread (1.35–1.6×)
again shows unpinned DVFS; the direction is robust.

### Bookkeeping discrepancies in lane 8's text

- Code probes **2²⁰** keys (`#define NPROBES (1 << 20)`); lane 8 says "2²⁴ keys".
- Avg chain length = POOL/NBUCK = 2²¹/2¹⁸ = **8**, not "~4".

### Is the batch loop a strawman? Partly yes [WEAKENED]

Two-sided analysis:

1. **The naive baseline is NOT a strawman** — this works *against* E2c's modest number being
   an underestimate: `probe_one` calls are independent across `i`, so the OoO window already
   overlaps probes in the "naive" loop. The measured 1.35–1.6× is the *marginal* gain of
   explicit batching on top of an OoO core — an honest marginal.
2. **The batch implementation IS a strawman as a ceiling claim.** It keeps the worst possible
   data layout — pointer-chained buckets with nodes scattered across three separate arrays
   (`head`, `nxt`, `key`+`val`: ≥2 cache lines touched per chain node, ~17 dependent misses
   per probe at chain ~8) — and adds per-node `while(live)` bookkeeping (~7–9 extra ops per
   node: live counter, conditional store to `ents[j]`, branch).

### What a well-engineered batch probe achieves [MEASURED, this machine, same sink]

Controls in `/tmp/hj_redteam.c` (K=16, same table, same probes, identical sinks):

| variant | ms | vs naive |
|---|---|---|
| A. naive chained (E2c baseline) | 76.9 | 1.00× |
| B. batch-16 issue-then-use (E2c "batch") | 54.0 | 1.42× |
| C. naive + batched head issue + prefetch | 60.0 | 1.28× |
| D. **bucket-contiguous layout**, naive walk | 20.9 | **3.7×** |
| E. **contiguous + batched head issue + prefetch** | 14.3 | **5.4×** |

The dominant lever is **layout** (contiguous buckets: ~3 dependent misses/probe instead of
~17, sequential lines the hardware prefetcher can take), worth 3.7× alone; batching on top
adds 1.4–1.5× (same marginal as B). Total **5.4×**, vs the "software-only promise bounded at
~1.3–1.5×" claim.

Literature triangulation: Chen et al. ICDE 2004 (2.0–2.9× join-phase prefetch); AMAC PVLDB
2015 (2.3× irregular lookups); Balkesen, Teubner, Özsu, Schindler, "Main-Memory Hash Joins on
Multi-Core CPUs: Tuning to the Underlying Hardware," ICDE 2013 (prefetch-distance-tuned
no-partitioning joins); Koçberber et al. PVLDB 2015; interleaved multi-vectorizing, VLDB 2019
(3–4×); production engines (DuckDB) use open/branch-free probing with 2048-wide vector
batches, precisely the "batch the long-latency first access, then walk cheap" pattern.
[ACADEMIC] throughout — all measured on other baselines, transfer caveat per repo rules.

### Verdict on Claim 2: **SPLIT — 1.35× CONFIRMED as a marginal; REFUTED as a bound**

- CONFIRMED: explicit batching restructure alone buys ~1.3–1.6× on this workload, on top of
  OoO; per-node bookkeeping is real overhead but not the main story (C variant: 1.28× with
  less bookkeeping).
- REFUTED: "batch restructuring is worth ~1.3–1.5× on real W2 algorithms in its simplest
  form, not 10×" as a statement about the software-only ceiling. The same workload, same
  machine, same sinks reaches **5.4×** with contiguous layout + batched issue + prefetch.
- Consequence for SYNTHESIS §6: "software scheduling recovers ~1.3–1.5× on real W2
  algorithms" understates well-engineered software by ~4×. The 10× gap-filling "algorithmic
  multiplier ≥4.4–5.6×" is partly payable by *mundane* structural changes (layout + batched
  prefetch), not only by exotic compressed/incremental techniques — but note the interaction:
  such layout changes must be booked **inside** the memory-technique cap (see Claim 4), not
  stacked on top of it.

---

## Claim 3 — "DiAG 1.18× caps dataflow" (C1)

### Verified paper facts

Wang, D.-K. & Kim, N. S., "DiAG: a dataflow-inspired architecture for general-purpose
processors," ASPLOS 2021, DOI 10.1145/3445814.3446703. From the published abstract and the
open extended abstract (asplos-conference.org/asplos21-paper101-extended_abstract.pdf):
RV32IMF SystemVerilog prototype; RTL simulation up to 512 PEs; FPGA (Xilinx VC709, ~100 MHz)
demonstration only; synthesis on a **45 nm** library, **88 mm² for 512 PEs** ("significant
hardware area... small fraction dynamically active"). **Baseline: "a simulated 12-core
8-issue OoO ARM processor with normalized frequency."** Results: extended abstract — 1.15×
single-thread / 1.31× multi-thread / 1.77× energy efficiency; final paper — 1.18× / 1.63×.

### Fairness audit

- **Baseline choice: fair, if anything harsh on dataflow.** An 8-issue OoO at 4 GHz-class is
  a state-of-the-art aggressive core; a weaker baseline would have raised DiAG's ratio. The
  SYNTHESIS phrasing "vs an aggressive OoO core" is accurate in spirit; it omits that the
  simulated baseline is a **12-core** processor and that MT speedup (1.31×) is a separate,
  larger number than the quoted 1.18×.
- **Clock/tech normalization: the one materially unverifiable term.** "Normalized frequency"
  means perf is compared at a common assumed clock. DiAG's synthesized Fmax on the 45 nm
  PE-mesh is not stated in any open source I could verify. If the 512-PE mesh with
  register-lane global wires clocks at, say, 1–1.5 GHz in 45 nm while the baseline is
  modeled at 4 GHz, the real-clock speedup is 1.18 × (Fmax/4 GHz) ≈ 0.3–0.45×. [SPECULATIVE
  — I could not verify; the paper's timing-analysis section is paywalled. This is the
  single highest-value missing datapoint for C1.]
- **Area efficiency: DiAG loses badly per-area on single thread.** 88 mm² (512 PEs, 45 nm) vs
  an 8-issue OoO core ≈ 2–4 mm² at 45 nm → 1.15× single-thread perf at ~20–40× the area;
  vs the 12-core baseline (~comparable die area) → 1.31× MT at ~area parity. No study
  normalizes perf/area; quoting 1.18× without the area cost overstates the design point.
- **The 1.18× is a zero-compiler-effort number, not a dataflow ceiling.** DiAG's stated
  philosophy: meet existing binaries first, "compiler assistance... valuable to unlock its
  full potential." The TRIPS record quantifies how much compiler maturity swings dataflow:
  Gebhart et al., "An Evaluation of the TRIPS Computer System," ASPLOS 2009 — compiled TRIPS
  needs **>2× the cycles of a Core 2 on SPECint** (≈0.5–0.6×, with the Core 2 *derated*
  1.8→1.6 GHz, i.e. the comparison already favors TRIPS), while **hand-optimized TRIPS beats
  the same Core 2 by ~3×**. A ±5× compiler-maturity swing means a single no-co-design
  datapoint cannot "measure the concept's ceiling."
- **Scope**: Rodinia + SPEC CPU2017 on RV32IMF RTL simulation; SPEC-level memory modeling in
  an RTL harness is coarse [ACADEMIC].

### Verdict on Claim 3: **CONFIRMED as a datapoint / WEAKENED as a "ceiling"**

- CONFIRMED: DiAG is real, the strongest no-compiler-change, runtime-DFG, arbitrary-control-
  flow general dataflow CPU published, and its measured gain vs an aggressive OoO baseline is
  ~1.15–1.31× perf — an order-of-magnitude-correct anchor for "auto-mapping alone buys ~1.2×".
- WEAKENED: SYNTHESIS C1's wording "the concept's *ceiling* is now measured" overclaims. The
  measured quantity is (512 PEs, ~88 mm², no compiler co-design, frequency-normalized,
  possibly-clocked-down RTL model) = 1.15×. The ceiling claim additionally needs (i) DiAG's
  synthesized Fmax, (ii) a perf/area column, (iii) a compiler-co-design point (TRIPS's 0.6×→3×
  swing shows one datapoint cannot bound it). None of these is available open-source.

---

## Claim 4 — "T2 honest portfolio ≈ 4.5–5.7×"

I re-ran `modeling/scripts/cpi_model.py` (reproduces lane 7's printed CPIs: W1 1.19, W2 3.49,
W3 0.46) and recomputed lane 7's stress arithmetic. Lane 7's corrected range is *mostly*
reproducible but contains three defects; the honest band is wider and lower.

### Arithmetic check of lane 7's corrected table

Model: speedup = (CPI/CPI′) × freq × algo × 0.95, components divided per technique.
W2 components (model): base 0.33, branch 0.02, frontend 0.03, memory 3.11, total 3.49.

- lane 7's stress-A+B W2 = **5.69×** reproduces only if the memory stack stays at
  runahead×prefetch = 1.6×1.35 = **2.16× (uncapped)**: CPI′ = 0.33+0.02+0.03+3.11/2.16 = 1.82;
  (3.49/1.82)×1.25×2.5×0.95 = **5.69**. With lane 7's own 2.0× cap actually applied:
  CPI′ = 1.935 → (3.49/1.935)×1.25×2.5×0.95 = **5.36×**. The headline 4.5–5.7× range
  therefore contains a cell that violates the cap it was derived under.

### Missed overlaps and omissions (direction of each noted)

1. **Algo × memory double-count [overlap; makes 4.5–5.7 optimistic].** The algo multiplier
   (2.5× work-per-instruction from specialization/approximation) and the memory-stack credit
   (2.0× on the full memory component) both assume the *uncompressed, recompute-everything*
   access stream. The very structural techniques lane 6 nominates for the algorithmic
   multiplier (compressed execution — 12.8× vs HeavyDB, arXiv 2506.10092; succinct layouts —
   "locality inversion") shrink the miss stream itself: with 2.5× fewer bytes moved, the
   memory component the 2.0× stack applies to is 2.5× smaller, so the absolute memory credit
   shrinks proportionally. Applying 2.5× algo and 2.0× memory to the full 3.11-cycle memory
   component double-counts the byte reduction. No interaction-aware composition exists in
   the repo (lane 7 itself lists this as required re-derivation).
2. **Security hardening omitted [omission; makes it optimistic].** The model applies
   SECURITY_TAX = 0.95 (CleanupSpec, −5.1%, Saileshwar & Qureshi MICRO 2019). Lane 8/§2
   state InvisiSpec-class hardening costs **−21–80%** when the threat model demands it. At
   the −21% end, multiply the memory/branch-lifted terms by 0.79.
3. **Frequency 1.25× vs the repo's own power model 1.1× [known to lane 7; headline ignores
   it].** Using iso-power 1.1×: W2 5.36→**4.72×**; W1 5.38→4.73→**4.73×**; W3 4.50→**3.96×**.
4. **Suite statistic: min–max over 3 archetype classes, not a time-weighted suite mean.**
   Conservative direction (fine), but the "4.5–5.7×" is not a portfolio number — it is the
   spread of three class optima.
5. **Counter-direction: the W2 baseline CPI is inflated [omission; makes the *barrier*
   overpriced].** The model uses W2 MLP = 1.2 → memory CPI 3.11. My E2b/E2c measurements show
   batchable W2 shapes run at MLP ≈ 10–17 on a plain M3 (0.53–4.9 ns/deref at L2/DRAM
   residency), and the repo's own `performance_baseline.md` says W2 CPI ≈ 1.49, not 3.49
   (lane 7's defect (e), never resolved). On a realistic W2 baseline, the *remaining*
   hardware headroom is smaller and the 10× gap larger — consistent with the thesis's
   direction, but it means both the original 10.23× and the corrected 5.69× are computed
   against a strawman W2 baseline.
6. **Counter-direction: the "≥4.4–5.6× algorithmic multiplier" barrier is overpriced for
   W2-class code.** My Claim-2 result (5.4× from layout+batching on the canonical W2 kernel)
   shows mundane structural change can pay most of that multiplier on pointer-heavy code —
   but it must be booked inside the memory cap (item 1), so it enlarges the *reachable*
   portion of the stack rather than stacking on it.

### Recomputed honest T2 band [MODEL, this lane]

Stress stack: base /1.15/1.25, branch /2.0, memory capped /2.0, algo 2.5×, freq 1.1×,
security 0.95 — then the same with InvisiSpec-class 0.79:

| class | CPI′ | speedup (freq 1.1, sec 0.95) | + InvisiSpec 0.79 |
|---|---|---|---|
| W1 branchy | 0.6707 | 4.6× | 3.7× |
| W2 irregular | 1.8246 | 5.0× | 4.0× |
| W3 numeric | 0.2967 | 4.0× | 3.2× |

Arithmetic example (W2): (3.49/1.8246)×1.1×2.5×0.95 = 4.997×; ×0.79 = 3.95×.

**Verdict on Claim 4: WEAKENED — honest T2 ≈ 3.2–5.0×** (lane 7's 4.5–5.7× used an uncapped
memory cell, a 1.25× frequency its own power model contradicts, and a 0.95-only security
tax). Under the same assumptions, 10× needs an algorithmic multiplier of
10/(1.91×1.1×0.95) ≈ **5.0× (W2) to 6.2× (W3)** — i.e. ≥5.0–6.2×, or ≥6.3–7.8× with
InvisiSpec-class hardening, *higher* than the ≥4.4–5.6× SYNTHESIS quotes, but with the
measured counter-evidence of Claim 2 that W2-class structural multipliers of ~5× are
demonstrably reachable on a single canonical kernel.

---

## Summary verdict table

| # | Claim | Verdict | One-line basis |
|---|---|---|---|
| 1 | E2b 10.3× batch recovery | **WEAKENED** (10.3× REFUTED as mechanism) | Same deref count but 1 vs 32 chains, depth 2²⁰ vs 2¹⁵ → speedup ≤ k by construction; fused no-staging control matches (0.53 vs 0.58 ns/deref); "naive fails" was a k× work-accounting artifact; staging worth ≤1.8× (matches AMAC 2.3×, PVLDB 2015); baseline table is L2-resident, not DRAM |
| 2 | E2c 1.35× hash join | **SPLIT** | 1.35–1.6× marginal CONFIRMED (OoO already overlaps probes — naive not a strawman); "~1.3–1.5× bound on software" REFUTED: contiguous layout + batched heads + prefetch = **5.4×** measured, same sinks (cf. Chen ICDE 2004 2.0–2.9×) |
| 3 | DiAG 1.18× caps dataflow | **CONFIRMED as datapoint / WEAKENED as ceiling** | Baseline fair (8-issue OoO, 4 GHz-class); but 88 mm²/45 nm area never normalized, "normalized frequency" hides an unverifiable Fmax risk, and TRIPS's 0.6×→3× compiler swing (ASPLOS 2009, verified) shows one no-co-design datapoint cannot bound the concept |
| 4 | T2 4.5–5.7× | **WEAKENED → ≈3.2–5.0×** | 5.69× cell violates its own memory cap (2.16× used); freq 1.25× vs own power model 1.1×; InvisiSpec-class security omitted; algo×memory double-count; honest T2 band 3.2–5.0×, 10× needs algo ≥5.0–6.2× (≥6.3–7.8× hardened) |

## What would falsify *this* red team

1. Pin clocks (or use `powermetrics`) and re-run: if batch-32 with staging beats fused-4-acc
   by >2× at fixed frequency, the staging mechanism is real and my control was unlucky.
2. DiAG: obtain the paper's §"Performance" — if synthesized Fmax at 45 nm ≈ 4 GHz, the
   clock-risk disappears and 1.18× stands as a ceiling candidate.
3. Run the Claim-2 probe variants against a *prefetched open-addressing* baseline (DuckDB-
   class): if the 5.4× collapses to <2× against that, my "well-engineered software" point
   shrinks to layout only.

## References

- Wang & Kim, DiAG, ASPLOS 2021, DOI 10.1145/3445814.3446703 + extended abstract
  (asplos-conference.org/asplos21-paper101-extended_abstract.pdf) [primary]
- Gebhart et al., An Evaluation of the TRIPS Computer System, ASPLOS 2009
  (cs.utexas.edu/~mckinley/papers/trips-eval-asplos-2009.pdf) [primary, verified quotes]
- Koçberber, Falsafi, Grot, Asynchronous Memory Access Chaining, PVLDB 9(4), 2015 [primary]
- Chen, Ailamaki, Gibbons, Mowry, Improving Hash Join Performance through Prefetching,
  ICDE 2004 [primary]
- Balkesen, Teubner, Özsu, Schindler, Main-Memory Hash Joins on Multi-Core CPUs, ICDE 2013
- Kersten et al., Everything You Always Wanted to Know About Compiled and Vectorized Queries,
  PVLDB 11(12), 2018
- Local controls: /tmp/fair_chase.c, /tmp/redteam2.c, /tmp/hj_redteam.c (repo-unmodified
  copies; numbers inline above, [MEASURED] this machine, M3, cc -O2, DVFS unpinned)
