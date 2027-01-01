# P7-isa5 — Branchless & if-conversion engineering on ONE core: CMOV/csel vs branches, mispredict-pattern taxonomy, if-conversion profitability 2020–26, select-merge vs branch in hash/probe kernels

**Worker:** P7-isa5 (Phase 7, wave 2; frontier "ISA and HW/SW co-design", worker 5 of 6).
**Date:** 2027-01-01.
**Method:** deconfliction grep of `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (targeted
greps: branch/cmov/mispredict/hash-probe), `phase7/RECONCILIATION.md`, sibling
reports `P7-isa1/2/3.md`; then **12 web-search attempts (10 with results, 2
no-find)** following citation chains to primary artifacts (arXiv HTML/PDF, ACM
DOI pages, uops.info, vendor optimization guides, LLVM review/discourse records,
GitHub PRs). Search-engine summaries were treated as secondary sources: every
number below carries its underlying primary artifact where one was surfaced,
and entries are labeled with the caveat that I read the search layer / abstract
layer, not always the full PDF.

## Deconfliction header — what the DB already covers (anchored, NOT re-logged)

- **Branch predictors as hardware** (TAGE lineage, BTB families, Boomerang,
  BranchNet MICRO'20 vs MLP-TAGE): D1F2-6, D11C-4, d1-front4 — closed at
  mechanism level. BranchNet's headline (−7.6% MPKI SPEC-int, up to −15.7% vs
  large MTAGE-SC; resource-constrained variant −9.6% vs 64KB TAGE-SC-L) is the
  hardware-side anchor I build on.
- **Branch-free probing as a production anchor**: D7c-2 (DuckDB CIDR'25 probe
  path, salt fingerprints, PR #28081). I do not re-log it; my job is to price
  *when* it pays and when it measurably does not.
- **Branchless sorted/partition kernels**: D6b-3 (vqsort-class), D6b-4
  (Eytzinger branch-free search) — closed.
- **Constant-time branchless cost** (crypto natural experiment: median <5%,
  most <1–4%): D8-OS3 entry — anchored, used as a boundary datapoint below.
- **Vector ISAs / SME / AVX10 / RVV** (P7-isa1), **ISA levers for
  dependency-bound code, APX, SVE2.1 first-faulting** (P7-isa2), **custom
  instructions / coprocessor interfaces** (P7-isa3) — adjacent lanes, not touched.
- **The campaign's own hash-probe measurements** (C2/C4/C5, L7 regime law,
  EIMV): the probe kernels are miss-throughput-bound, not latency-bound — the
  L7 law bounds how much of a mispredict-bubble saving can even show up
  end-to-end in a DRAM-regime probe. I use it, not re-log it.

**What is genuinely uncovered:** nobody in the campaign priced the *compiler /
ISA* side of the branchless question — (a) the measured microarchitecture
constants that decide cmov-vs-branch on this decade's cores (Firestorm/Oryon
predictor dissection, Zen4 cmov latency), (b) the if-conversion profitability
literature trajectory 2016→2026, (c) the compiler machinery that currently makes
the choice (LLVM SelectOptimize), and (d) an explicit mispredict-pattern
taxonomy a practitioner can apply. That gap is filled here. Entry IDs `E-ISA5-*`.

**Search log (12 attempts):** 429/rate-limit: 0. No-find queries: 2 (an
"Anthoine 2023 thesis" query and an arXiv author query — see Dropped section).
All others returned results.

---

## E-ISA5-1 — The predictor-side ceiling: Firestorm-class predictors are TAGE-strong, and their mispredict penalty is 13–19 cycles — the maximum any branchless rewrite can recover [MEASURED, third-party]

**Primary artifact:** *Dissecting Conditional Branch Predictors of Apple
Firestorm and Qualcomm Oryon for Software Optimization and Architectural
Analysis*, arXiv:2411.13900 (2024) —
https://arxiv.org/abs/2411.13900

**Mechanism:** the authors reverse-engineer Firestorm's conditional predictor
via PMU event 0xc5 and targeted microbenchmarks: a TAGE-like bank of six PHTs
with varied history lengths, a first PHT of 4-way × 4096 entries, a 28-bit
branch-history register, plus two previously undocumented accuracy effects
("Scatter", "Annihilation"). Measured misprediction penalty on Firestorm:
**13–19 cycles** (13–14 most common). On AMD's side, the Zen 4 Software
Optimization Guide + independent measurements put the penalty at **11–18
cycles** (Op-Cache-dependent), with Zen 4 sustaining **two conditional branches
per cycle** — https://numberworld.org/blogs/2024_8_7_zen5_avx512_teardown/57647_zen4_sog.pdf
(zero secondary: vendor doc). The *usable* gain from eliminating a branch is
`mispredict_rate × penalty_cycles` minus the new cost of the replacing dataflow
(the csel dependency chain, extra instructions, lost early-exit work). On a
Firestorm core running a 50/50-unpredictable branch at 1 branch per 5
instructions: ~0.2 × 14 ≈ 2.8 cycles/5 instr ≈ up to ~1.8× on a *purely
mispredict-bound* loop — but realistic code is not purely mispredict-bound, and
L7's law says our probe kernels are miss-throughput-bound, where an in-flight
bubble partially hides behind memory stalls.

**Novelty:** the campaign DB has predictor *designs* (D11C-4) but no measured
*this-silicon* penalty/capacity constants to compute the branchless ceiling
against. This is the denominator every branchless claim must be divided by.

**Single-core:** yes, by construction. **Band:** the recoverable mispredict
budget is ≤ ~10–20% of cycles on typical integer code (consistency check:
BranchNet's best hardware fix recovered 7.6–9.6% MPKI, i.e. low single-digit %
of cycles) — so the *total* prize for perfect branch elimination on general
single-core code is ~1.05–1.2×, with ~1.5–1.8× only on pathologically
branch-bound microkernels. **Cheapest falsification (½ day):** on Firestorm,
A/B a branch-bound kernel with data-pattern swizzle (sorted vs random keys);
predicted gain scales linearly with measured MPKI × 14; if measured gain
exceeds MPKI×19 consistently, the penalty model is wrong.

## E-ISA5-2 — CMOV/csel economics on this decade's silicon: 1-cycle latency on both Zen 4 and Firestorm, but the dependency chain — not the instruction — is what branchless costs [MEASURED, third-party + SPEC-vendor]

**Primary artifacts:** uops.info measured tables (Zen 4 CMOV latency 1 cycle,
https://uops.info/html-instr/CMOVZ_R32_R32.html); QuestDB engineering
measurement *"The Most Expensive Instruction Might Be… cmov"* (2025),
https://questdb.com/blog/cmov-vs-branch-perf/; shipilev.net JVM Anatomy Quark
#30, https://shipilev.net/jvm/anatomy-quarks/30-conditional-moves/.

**Mechanism:** csel/cmov is not "slower" as an instruction (1c on Zen 4
measured; AArch64 CSEL 1c). The cost is (i) it converts a *speculative,
control-independent* choice into a *data dependency*: the selection now feeds
the next iteration, serializing what the branch used to overlap; (ii) both
operands must be computed (loses early-exit work; on x86 pre-APX it also
consumes a GPR and the flag dependency); (iii) it forfeits the near-zero cost
of a well-predicted branch. The QuestDB measurement on real hardware quantifies
both poles on the *same* code shape: with the selected value feeding the next
iteration, the wrong choice (cmov on predictable data, forced by HotSpot C2's
heuristic) measured **up to 2.9× slower**, and the opposite wrong choice (branch
on random 90/10 data) measured **1.9× slower**; without the feed-forward
dependency, the cmov-vs-branch gap largely disappears. [MEASURED, third-party —
single-source blog; treat multipliers as shape-specific, not portable.]

**Novelty:** the DB's branchless entries (vqsort, Eytzinger, DuckDB) record
where branchless *won*; nobody recorded the measured *loss pole* — branchless
code that is 2.9× slower — or the mechanism (dependency serialization) that
decides it. The practitioner rule that falls out: **branchless wins iff
(mispredict_rate × penalty) > (added dependency-chain length in cycles on the
hot path) + (second-operand compute cost)**. On Firestorm (14c penalty) the
crossover sits near ~7–15% mispredict rate for a 1–2-cycle added dependency;
below ~5% mispredict rate the branch almost always wins. [MODEL, anchored on
the measured constants above.]

**Single-core:** yes. **Band:** correct choice vs wrong choice: 1.0–2.9× on
feed-forward-dependent microkernels; ~1.0–1.2× on realistic kernels. **Cheapest
falsification (½ day):** re-run the QuestDB harness shape (min/median-of-3
selection, value feeds next iteration) on this machine with sorted/90-10/random
keys; the 2.9×/1.9× poles should reproduce within ~30%; if the predictable-data
gap is <20%, this silicon's longer penalty window (M-series) changes the
crossover — recompute.

## E-ISA5-3 — If-conversion profitability, the 2016→2026 trajectory: the honest end-to-end number for *automatic* if-conversion on real code is ≈1.0× — the branch predictor already ate this lane [MEASURED, peer-reviewed]

**Primary artifacts:** NEAT — *If-Conversion Optimization using Neuro Evolution
of Augmenting Topologies*, arXiv:1603.01112 (2016, up to **8.6%** over -O3 by
ML-deciding which branches to convert, SPEC-class);
*Eliminate Branches by Melding IR Instructions* (MERIT), ECOOP 2026,
arXiv:2512.22390 — https://arxiv.org/abs/2512.22390 /
https://drops.dagstuhl.de/storage/00lipics/lipics-vol372-ecoop2026/html/LIPIcs.ECOOP.2026.18/LIPIcs.ECOOP.2026.18.html

**Mechanism:** MERIT is the decisive 2026 datapoint and it includes the
control: **traditional early if-conversion achieves only a 1.06× geomean on
24 branch-heavy microbenchmarks** on x86 — because it fails on paths with
memory operations and pays operand overhead — while MERIT's IR-level melding
reaches 1.51× geomean on those same branch-heavy micros (peak 32× on a
toUpper-style microkernel). **On realistic workloads (SPECrate 2017, SQLite
TPC-H, CPython pyperformance) MERIT-PGO measures 1.01× geomean.** Read with
E-ISA5-1: a decade of ML/heuristic if-conversion research (NEAT 8.6% → MERIT
1.01–1.51×) brackets the whole lane, and the realistic-workload geomean sits at
1.0× because TAGE-class predictors (E-ISA5-1) already recover most mispredict
bubbles, and the L7 law keeps the remainder partially hidden behind memory
stalls in probe-shaped kernels.

**Novelty:** the DB has no entry for the if-conversion *profitability*
literature or its honest realistic-workload ceiling; this corrects the natural
over-reading of "branchless wins" blog folklore.

**Single-core:** yes. **Band:** [MEASURED, peer-reviewed] 1.00–1.06× geomean
automatic if-conversion on realistic suites; 1.0–1.5× only on deliberately
branch-heavy kernels; microkernel peaks (32×) are shape-specific and must not
be multiplied into anything. **Cheapest falsification (1 day):** compile the
campaign's two probe kernels with `-mllvm -x86-cmov-converter=false` +
force-if-converted variants vs default -O3 on Firestorm; if the delta exceeds
±3% steady-state, MERIT's realistic-workload result does not transfer to this
kernel class — re-price.

## E-ISA5-4 — The compiler machinery that currently makes the choice: LLVM's SelectOptimize is profile-guided, branch-miss-penalty-aware, and still wrong in both directions — the residual headroom is in the cost model, not the ISA [SPEC-vendor + ACADEMIC]

**Primary artifacts:** LLVM SelectOptimize pass (D120230, 2021+),
https://reviews.llvm.org/D120230 and
https://www.llvm.org/doxygen/SelectOptimize_8cpp_source.html; original RFC
https://discourse.llvm.org/t/rfc-cmov-vs-branch-optimization/6040; operand
sinking fix https://github.com/llvm/llvm-project/pull/197869.

**Mechanism:** LLVM lowers `select` → cmov/csel, then SelectOptimize may
convert the cmov *back* to a branch when: branch probability (profile or
static) exceeds a predictability threshold; operands are expensive to compute
(e.g., division — sink them into the taken path); or `branch_cost/miss_prob`
arithmetic favors the branch, using a target-supplied branch-miss penalty
(TTI). This is exactly the E-ISA5-2 crossover rule implemented in production —
but driven by heuristics that are known to misfire: the QuestDB datapoint
(E-ISA5-2) is a HotSpot case of the same class of error, and MERIT's 1.06×
control shows the *static* variant of the same machinery underperforming even
on branch-heavy code. The open problem the pass's own documentation names: a
fine-grained cost model needs scheduling/latency information that IR-level
passes lack.

**Novelty:** the campaign's compiler-mapping lanes (phase2 lane3, E-BDL) covered
loop/dataflow passes; nobody logged the select-vs-branch decision machinery as
a co-design surface. For a single-core campaign the actionable form: **annotate
predictability** (`__builtin_expect` / `llvm.expect` / PGO profiles) — the
cheapest ISA-adjacent lever, because it feeds exactly the input
SelectOptimize's cost model consumes.

**Single-core:** yes. **Band:** [MODEL, anchored on measured both sides]
±0–5% per kernel from getting the choice right on mispredict-heavy code;
~0% where the predictor already wins. **Cheapest falsification (½ day):** PGO
train a campaign kernel with skewed data, deploy on adversarial data, vs
no-PGO; mispredict-regime delta >5% ⇒ predictability annotation is a real
single-core lever for our harness.

## E-ISA5-5 — Select-merge vs branch in hash/probe kernels: the flagship production branchless rewrite (DuckDB PR #28081) measured ~0 on selective joins — branchless pays only in the mid-selectivity band, and the classic select-vector results explain exactly why [MEASURED, production + ACADEMIC]

**Primary artifacts:** DuckDB PR #28081 *"Branch-free probing for join
hashtable"* (2025), https://github.com/duckdb/duckdb/pull/28081 — the PR's own
honest statement: for selective single-key joins there is **no speedup** (the
bloom filter already resolves most probes); expected gains only where probing
itself was branch-dominated. Classic anchors: Ross, *Efficient Hash Probes on
Modern Processors* (ICDE 2007),
https://raw.githubusercontent.com/tpn/pdfs/master/Efficient%20Hash%20Probes%20on%20Modern%20Processors%20-%202007%20(icde2007).pdf;
Sompolski, *Vectorization vs. Compilation in Query Execution* (Vectorwise),
https://15721.courses.cs.cmu.edu/spring2016/papers/p5-sompolski.pdf;
Polychroniou et al., *Rethinking SIMD Vectorization for In-Memory Databases*,
https://15721.courses.cs.cmu.edu/spring2024/papers/06-vectorization/p1493-polychroniou.pdf

**Mechanism:** in a probe kernel the branch in question is the *key-equality /
slot-occupancy* test — a data-dependent branch whose bias is the join
selectivity. Three regimes fall out of the measured literature: (1) **high
selectivity** (few matches): the branch is ~99%-biased, the predictor eats it
(E-ISA5-1), early-exit is worth more than the merge — branch wins; DuckDB's
measured ~0 confirms it in production. (2) **Mid selectivity** (~10–50%):
mispredict rate × 11–19 cycles is material and early-exit loses its value;
branchless select-merge (selection vectors / masks, holding output density in
dataflow) wins — the Vectorwise/Polychroniou line measured this as the reason
selection-vector execution is robust across selectivities. (3) **The
campaign's own L7 regime**: DRAM-resident OA probes are miss-throughput-bound
at ~1.25 overlapped accesses — a mispredict bubble in a memory-stalled probe
partially overlaps with the miss, so even mid-selectivity gains shrink toward
the memory-bound ceiling. Branchless *removes* a front-end penalty, not a
memory stall.

**Novelty:** D7c-2 logs DuckDB's branch-free probing as an anchor without
pricing its selectivity-dependence; this entry adds the regime boundary —
including the interaction with the campaign's own L7 law, which no literature
source knows about.

**Single-core:** yes. **Band:** [MEASURED, production-anchor + ACADEMIC]
~1.0× at high selectivity (production-measured); 1.05–1.25× at mid
selectivity on cache-resident tables (classic academic band, older silicon —
expect the L7 shrink on DRAM-resident probes); never the 2×+ that "branchless"
folklore suggests. **Cheapest falsification (1 day, E2f harness):** sweep
selectivity 1%→50% on the 32 MB campaign probe kernel, branchy vs select-merge
arms, Sattolo-safe keys; the win band should center ~10–40% selectivity and
vanish at both ends; a flat win across selectivities would refute the
regime-boundary model.

## E-ISA5-6 — A mispredict-pattern taxonomy for ONE core: six patterns decide every branchless rewrite — this is the practitioner-level synthesis the DB lacks [MODEL, anchored on measured at every node]

**Mechanism (the taxonomy):** classify every hot branch by *what its outcome is
a function of*, then look up the ruling:
1. **Value-selection branches** (min/max/clamp/median-of-3; outcome =
   f(unpredictable data)) — predictor-hostile by construction (BranchNet's
   class, D11C-4: even dedicated CNN predictors only recover 7.6–9.6% MPKI).
   **→ csel/csel + arithmetic masks.** Wins: up to 1.5–1.8× on selection-bound
   microkernels (E-ISA5-2's 1.9× wrong-pole confirms the ceiling direction).
2. **Rare-event / flag tests** (error checks, null guards; bias ≥99%) —
   near-perfectly predicted; branch cost ≈ 0–1 cycle. **→ keep the branch.**
   Converting costs the early-exit + can trigger the E-ISA5-2 dependency-chain
   loss pole (up to 2.9× measured).
3. **Key-compare / occupancy tests in probes** — outcome = f(selectivity);
   ruling is regime-dependent per E-ISA5-5 (branchless in the 10–40%
   selectivity band, branch at the ends).
4. **Loop-control / induction branches** — perfectly predicted; **never
   convert** (if-conversion here is strictly negative; MERIT's realistic 1.01×
   shows the whole class nets ~0).
5. **Dispatch / indirect branches** — covered by N-F5-1 & the DBT entries
   (interpreter dispatch 81–98% mispredict on indirect); outside this report's
   scope but listed so the taxonomy is exhaustive for the campaign.
6. **Speculation-sensitive branches** (security-critical paths) —
   Specfuscator (Gruss et al., https://gruss.cc/files/specfuscator.pdf)
   evaluates wholesale *branch removal as a Spectre mitigation*; the
   constant-time lane (D8-OS3) measured the discipline's cost at median <5%.
   **→ branchless is mandated by the threat model, not chosen by performance.**

**Novelty:** the DB has the pieces (BranchNet, constant-time, DuckDB) but no
decision table connecting outcome-function → ruling → expected band. This is
the entry a single-core engineer actually uses.

**Single-core:** yes. **Band:** the taxonomy's total claim — applying it
perfectly to realistic single-core code nets **1.02–1.10×** (mostly from
pattern-1 kernels), vs 1.5–1.8× on selection-bound microkernels, vs
**negative** returns when patterns 2/4 are wrongly converted. The 10× question
does not live in this lane. **Cheapest falsification (1 day):** take any
campaign kernel, classify its top-10 branches by cycle attribution (wall-clock
in the absence of EV-2), apply the ruling table, A/B; if the ruling table is
wrong on ≥2 of 10, the taxonomy fails.

## E-ISA5-7 — The security forcing function: Specfuscator-style wholesale branch removal is the one regime where "always branchless" is argued — and its measured overhead confirms the pattern-2/4 taxes are real [ACADEMIC]

**Primary artifacts:** *Specfuscator: Evaluating Branch Removal as a Spectre
Mitigation* (Gruss et al.), https://gruss.cc/files/specfuscator.pdf (also
https://misc0110.net/files/specfuscator.pdf); constant-time cost evidence in
DB (D8-OS3 entry: median <5%, most implementations <1–4%, outliers to
20–40%).

**Mechanism:** Specfuscator converts branches to conditional moves /
branchless control flow to close Spectre v1/v2 windows (branch-removal as
mitigation; the search layer also surfaced barrier-cost datapoints: retpoline
≤3.1% UnixBench / 8.3% lmbench, IBPB ~9.8% getpid — context-dependent). The
significance for the single-core question: the security community ran the
"convert everything" experiment at scale and its measured aggregate cost
(<5% typical, with the same outlier tail the constant-time lane found) is an
independent replication that patterns 2 and 4 (well-predicted branches) carry
small-but-real costs when forced branchless, while pattern 1 is essentially
free to convert. It is the adversarially-reviewed boundary of the branchless
envelope.

**Novelty:** anchors the existing constant-time entry from the *mitigation*
direction rather than the crypto direction; not previously connected to the
if-conversion profitability lane.

**Single-core:** yes. **Band:** [ACADEMIC] 0–5% typical aggregate cost for
forced-branchless discipline; the value is enabling (speculation-safety +
vectorizability), consistent with the DB's "cheap precondition, not a lever"
verdict. **Cheapest falsification:** the existing D8-OS3 falsifier (strict
constant-time variants of two campaign kernels, paired A/B) covers this; no new
experiment needed.

---

## Explicitly dropped / unverifiable this session

- **Anthoine, *"Adaptive if-conversion: rethinking the branch"* (reported CGO
  2021):** I believe this paper exists (LLVM-based adaptive if-conversion), but
  three targeted searches could not verify the venue, author list, or any
  measured number, and the CGO 2021 accepted-papers list surfaced no match.
  **Dropped per campaign rules.** If located, it would slot into E-ISA5-3
  between NEAT (2016) and MERIT (2026).
- **"Branchless probing removes ~20% branch overhead on L2-resident tables":**
  surfaced in a search summary without a verifiable primary attribution.
  **Dropped** — the E-ISA5-5 band is set by the PR statement and the classic
  academic anchors instead.
- **MERIT's "peak 32×":** verified as reported (toUpper microkernel, ECOOP 2026
  artifact) but explicitly *not* banked as a transferable number; recorded only
  as a shape-specific bound.
- **BranchNet "measured on AMD Zen":** the paper's measurements are
  simulation-based (MTAGE-SC baseline), not on Zen silicon; corrected in
  E-ISA5-1's consistency check.

## TOP-3 for the 10×-single-core question

1. **The branchless lane is a ~1.0× lane on realistic single-core code — and
   now it is measured, not folklore.** MERIT's realistic-workload 1.01×
   geomean (ECOOP 2026) plus DuckDB's own no-speedup admission on selective
   joins close the question: TAGE-class predictors (Firestorm 13–19-cycle
   penalty, six-PHT TAGE-like structure) already recover what if-conversion
   used to buy. Budget it as hygiene, never as a pillar.
2. **The mispredict-pattern taxonomy (E-ISA5-6) is the actionable deliverable:**
   classify the branch by what its outcome is a function of, and the ruling
   (convert vs keep) falls out with an expected band. Its realistic total is
   1.02–1.10×, concentrated in value-selection kernels — but it also protects
   the campaign from the 2.9× *negative* pole of wrongly converting
   well-predicted branches.
3. **The one place branchless composes with the campaign: mid-selectivity
   probe kernels under the L7 law.** Branchless select-merge wins in the
   10–40% selectivity band on cache-resident tables, and the L7 regime law
   predicts the win *shrinks* on DRAM-resident probes because mispredict
   bubbles hide behind misses — a 1-day falsifier on the existing E2f harness
   that would either produce a measured, regime-qualified increment to the C5
   portfolio or confirm the shrink. It is not a 10× contributor either way;
   it is the correct final calibration of this lane.

**Honest summary sentence:** on one modern core, branchless/if-conversion
engineering is a correctness-and-taste discipline with a measured realistic
band of 1.0–1.1× (microkernel ceiling ~1.5–1.8×, negative pole up to −2.9×) —
the predictor already collected this multiplier, and the campaign's 10× must
come from the algorithm and representation lanes, as FINDINGS_MAP already
concluded for other lanes.
