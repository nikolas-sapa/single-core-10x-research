# RT-ext2 — External Red-Team Attack on the Composition Laws

**Reviewer:** RT-ext2 (Phase 7, external red-team researcher). I did not produce this
research; I had no role in any Phase 4/5/6 worker. Attacked targets:
`phase6/SYNTHESIS.md` (the seven laws), `phase6/hypergraph/interaction_hypergraph_v2.json`,
`phase6/hypergraph/composition_model_v2.py`, and the exception evidence
`phase6/e-law2x.md` (+ supporting `e-imv.md`, `e-champ.md`, `c1/c2/c3/c4/rt-c5-comp.md`,
phase-4 law statements).
**Date:** 2027-01-02. **Compliance:** no git; this report is my only file in the repo.
**Method:** full read of the target artifacts; 8 web searches plus 2 primary-source PDF
extractions (IMV PVLDB'13 paper; Chen et al. TODS'07 paper) to verify published
counterexample claims against the primary text, not summaries.

---

## Executive verdict

**The composition laws are honest, replicated micro-measurements that have been
promoted, prematurely, to laws.** Three structural defects drive every per-law
verdict below:

1. **Workload base far too narrow for "law" status.** Every composition measurement
   in the campaign's evidence base sits on **three workload families** — a Sattolo
   pointer chase, an open-addressing/chained hash probe (u32→u32, LF 0.5, 25% hits,
   32–64 MB), and one small BFS (2^20 vertices, avg degree 4) — plus PolyBench used
   for *census* only, never for a composition measurement. One machine (Apple M3),
   one OS (macOS 27.0.1 — which **cannot express hugepages**, so Law 4's headline was
   measured on a surrogate), one compiler (Apple clang 21) at one -O2 point, one ISA
   (NEON, 128-bit only), 16 KB base pages (a 4× TLB-pressure difference vs x86 that
   directly moves Law 4's regime boundary), 7–18 reps/cell.
2. **The campaign's own noise floor is the same size as several booked law effects.**
   e-champ aborted all 5 sessions on its 10% drift guard with 15.5% spread on
   code-identical cells; C4's same-day reproduction of the Sattolo chase gave 228 vs
   the recorded 175 ns/hop (+30%); RT-ext4's Phase-7 audit found the same-day quiet
   re-run of C5 halved the representation multiplier (9.27→4.64×) and cut the
   headline 42% (14.78→8.62×); and the same portfolio measured **0.38–0.80×** vs fair
   baseline in C4's quiet protocol after rt-c5 booked **3.3–5.9×** — a sign flip, not
   a de-rating. Laws whose coefficients move ±30–100% (including sign) between
   same-machine sessions are empirical regularities, not laws.
3. **The published literature contains the exceptions the campaign later
   rediscovered — and the one published contradiction (IMV) was "refuted" at the
   wrong design point** (§3.2 below). The exception list was never actually empty;
   the campaign's Law-2 domain was drawn around a kernel class (independent-address
   probes) that excludes its own flagship workload.

**Bottom line:** as *engineering heuristics for this machine and this kernel family*,
the laws are well-evidenced. As universal single-core composition laws — the claim the
hypergraph and SYNTHESIS actually make — they are not yet earned. Verdicts: L1
SURVIVES (qualitative form), L2 WEAKENED, L3 WEAKENED, L4 WEAKENED, L5 WEAKENED, L6
WEAKENED, De-rating law WEAKENED.

---

## 1. Attack 1 — Are they measured on too narrow a workload set to be called laws?

**Yes.** The complete composition-measurement base (every number that backs L1–L6):

| Source | Workload(s) | Machine/protocol |
|---|---|---|
| phase-4 D7 exp1 | chained hash join, Sattolo chase | M3, -O2 |
| X3 pinned | Sattolo chase (L2 + DRAM regimes) | M3, pinned, n=7 |
| C1 | KV OA linear-probe (LF 0.5, 25% hits) + BFS (2^20 V, deg 4) | M3, 7 reps |
| C2 | same KV point lookup | M3, quiet |
| C3 | Sattolo chase, 256 MiB, block layouts | M3, 16 KB pages |
| C5/rt-c5 | chained hash semi-join, 32 MB | M3 (rt-c5 under loadavg 27–40) |
| e-champ, e-law2x | Sattolo chase, 64 MiB | M3, loadavg 2.8–7.4, never quiet |
| e-imv | KV OA linear probe, 32 MB, 25% hits | M3 |

That is **3 families (chase / hash probe / small BFS)**. Missing from a claim of
universal single-core composition law: sort/scan/streaming (the SIMD-bandwidth class
that d6-algo4 prices at 2–4× but never composes), string/JSON parsing (the wd-census's
own probe-shaped class, never composition-measured), tree/B-tree/skip-list traversal,
wide keys, miss-heavy probes (hit rate is frozen at 25% in *every* hash measurement —
linear probing's worst case is miss-heavy and untested), any x86/AVX-512 machine, any
other OS or page size, any second compiler. PolyBench's 30 kernels — the campaign's
only diverse suite — contributed **zero** composition measurements (E3.0/E3.0b are
censuses; the `dense_numeric` profile in the model has no composition arms at all).

**Regime confounds specific to the single machine:**

- All composition runs used `taskpolicy -c utility`, which on Apple Silicon steers
  toward efficiency cores, while residency regimes were computed against the **P-core
  16 MB L2** (C4 cites `hw.perflevel0.l2cachesize`). The campaign itself measured
  (d8-os5) that "no true affinity exists on Apple Silicon." The 32 MB "just-past-L2"
  regime on which L2's refutation of IMV and C4's L7 law rest is therefore not a
  controlled regime; it is whatever the scheduler gave the utility-QoS process.
- The 16 KB base page size makes M3 TLB reach ~4× larger than x86-64 at equal page
  count; Law 4's step location ("between 4096 and 16384 pages," d3-mem3) and the 1.2×
  hugepage×batch number are machine constants presented as law constants.
- Law-number churn: phase 4 defined Laws 1–5 with *different content* (its Law 3 =
  compression regime-conditionality, Law 4 = non-associativity, Law 5 = batch-depth-
  scales-with-latency) than phase 6's hypergraph (Law 4 = residency, Law 5 =
  amendment, Law 6 = ordering). Phase-4's "composition is not associative" law —
  a genuinely interesting measured claim (5.87× vs 5.67×) — **silently disappeared
  from the v2 hypergraph** (6 laws listed, non-associativity absent). A law set that
  is renumbered and quietly pruned between phases cannot be cited stably.

**Attack-1 verdict: the "laws" are three-workload, one-machine regularities. The word
"law" is currently unearned; "measured regularity on M3 pointer/hash kernels" is the
defensible claim.**

---

## 2. Attack 2 — Published counterexamples (8 searches + 2 primary-source extractions)

### 2.1 Batch + prefetch on dependent streams composes, superadditively, in print — repeatedly

- **Chen, Ailamaki, Gibbons, Mowry, "Improving Hash Join Performance through
  Prefetching" (ICDE'04 / TODS 32(1), 2007).** Group prefetching — *batching and
  dependent-stream prefetch fused* — achieves **1.29–4.04× on the join phase and
  1.37–3.49× on the partition phase** over GRACE/simple-prefetch baselines
  (primary PDF verified). This is the E1 mechanism class, published 23 years before
  the campaign "admitted" E1 as a new exception. It also contains the closest
  published Law-6 analog: group (issue-then-use) prefetching measured **up to 30%
  faster than software-pipelined (interleaved) prefetching** — supporting Law 6's
  direction on P4-era hardware (see 2.4 for the counter-side).
- **Koçberber et al., "Asynchronous Memory Access Chaining" (PVLDB 9(4), 2016).**
  AMAC — decoupled batched lookups with software prefetch — achieves **4.3× over
  no-prefetch baselines** on uniform lookups and up to **2.8× over group
  prefetching / 2.3× over SPP** on irregular lookups. AMAC is not issue-then-use;
  see Law 6 below.
- **Fang, Zheng, Weng, "Interleaved Multi-Vectorizing" (PVLDB 13(1), 2020).** See 2.2.

### 2.2 SIMD + prefetch/batch composes in print: the IMV refutation was run at the wrong design point

IMV's own paper (primary text extracted and verified): the probe is on a **chained
hash table** ("The probe works on a chained hash table, where each hash bucket may
contain many nodes… each node is composed of one tuple and a pointer of its next
node," §3; Fig. 4 caption). IMV reports prefetch-class gains composing **on top of
vectorized probing at up to 4.23× over scalar and 3.17× over pure vectorization**,
and beats AMAC 1.34–1.42× on build/probe.

The campaign's falsifier (`phase6/e-imv.md`) tested IMV on an **open-addressing
linear-probe table** (16+16 MB SoA, LF 0.5, 25% hits) and measured 0.93–0.95 — then
concluded "saturation wins; IMV's composition does not reproduce at this design
point" and "Law-2's exception list remains empty." This is a **design-point
mismatch**: a linear probe's next address is computed from the key (independent of
prior loads), which is precisely the class where the campaign's *own* E1 boundary
predicts no composition — while IMV's claim lives on the chained, dependent-address
class where E1 (and Chen'04, AMAC, and Kohout et al.'s multi-chain prefetching)
predict composition. **The campaign refuted a claim at the one design point where
its own law predicts the refutation, and used that to declare the published
counterexample absorbed.** The honest statement is: Law 2 holds on independent-
address probes (measured), and on dependent-address streams the published record
(IMV, GP, SPP, AMAC) says batching/pipelining composes with prefetch — which the
campaign measured itself in e-law2x and then filed as a novel "exception."

### 2.3 Layout + SIMD: published composition is at least consistent with, and on real corpora far larger than, the campaign's coefficients

- **Zheng & Pai, "Efficient Execution of Graph Algorithms on CPU with SIMD
  Extensions" (CGO 2021):** enabling SIMD on CSR-graph implementations gives an
  average **7.48× additional speedup** across 10 benchmarks × 3 inputs (8-core
  machine). The campaign's layout-unlocks-SIMD coefficients (KV 1.52–1.61×, BFS
  1.08–1.12×) and its "≤1.5× band" for X1-style classes do not bracket what the
  published record reports when layout meets SIMD on indirect-access code —
  consistent with the *direction* of Law 1 but at magnitudes its measured band
  never reaches.
- **Böther et al., "Analyzing Vectorized Hash Tables Across CPU Architectures"
  (PVLDB 16, 2023):** vectorized linear probing with 128-bit registers **loses to
  scalar SoA probing** on short probe sequences (setup overhead + validity loads) —
  independent published corroboration of the campaign's most distinctive finding,
  the *negative* SIMD coefficient at LF 0.5 (C2: 0.87–0.90×). This is the strongest
  external support found anywhere in this attack.

### 2.4 Ordering (issue-then-use vs interleaved): published comparisons do not uniformly support Law 6

Chen TODS'07 found group (batch) prefetching up to 30% faster than SPP on Pentium 4 —
supporting the direction. But the AMAC paper found the pipelined/decoupled form
beating group prefetching by up to 2.3× on irregular lookups on a modern core, and
IMV's interleaved multi-vectorizing beats both. The published record reads as
**schedule- and workload-dependent**, not as a law that issue-then-use wins and the
gap widens with latency — which is, ironically, what e-law2x's own schedule-keyed
finding says (§4).

### 2.5 TLB-reach levers: published ceilings far exceed the campaign's bundle

FlexPointer (TACO 2023) reports up to **2.8×** (14% average) from range-TLB reach on
pointer-based workloads; Trail-style temporal TLB prefetching adds single-core gains
the campaign's 1.2–1.3× TLB bundle doesn't anticipate. These don't directly contradict
Law 4's *batch-conditional* claim, but they show the TLB-lever magnitude on pointer
workloads is regime- and mechanism-dependent well beyond the single measured cell.

### 2.6 What I could not find

No published source states a universal "max() not product" composition law, and my
targeted search for superadditive batch/SIMD/prefetch composition counterexamples
returned no literature using that framing — i.e., **no one else has generalized these
measurements into laws either.** The saturation intuition is folklore (it motivates
GP/SPP/AMAC's existence); the campaign's contribution is measuring it cleanly on two
kernel families — which is real but does not support universal quantification.

---

## 3. Attack 3 — Is E1's schedule-keyed explanation sound, or post-hoc?

Verdict components, in order of how much they damage the entry:

**(a) The phenomenon is real and well-measured — by the campaign's standards.** Two
independent implementations, Welch p ≤ 1e-7 at every k ≥ 4, 315/315 sink-verified
reps, iso-in-flight separation (1.48×) replicated. No integrity complaints.

**(b) But the numbers entered into the law set are the post-hoc ones.** The
pre-registered primary A/B (fused kernel) produced the anomalous envelope the
exception then abandoned: its k=32 OFF cell (12.83 ns/hop) was *worse than k=16*
(10.66) — a red flag the report itself names. The "class-matched two-loop" kernel
that rescued monotonicity and produced the 1.16–1.29× band entered in the JSON is a
**post-hoc diagnostic arm: n=9, one sweep, labeled DIAG, designed after seeing the
pre-registered result** (admitted in e-law2x §5, integrity log). Yet
`interaction_hypergraph_v2.json` books E1's band (1.16–1.29×) and
`composition_model_v2.py` books a **point value of 1.25×** as `e1_successor_prefetch:
MEASURED` in the serial-chain profile — laundering a DIAG-grade, schedule-dependent
quantity into the model as a fixed measured multiplier. This violates the campaign's
own iron rule in spirit: the model multiplies a number that the same report says is
"a property of the batch loop's code schedule, not of (k, prefetch)" — i.e., not a
function of the workload profile the model keys on.

**(c) The schedule-keyed explanation is unfalsifiable as stated.** §4's wording —
"magnitude bounded by the un-prefetched schedule's wasted head-room" — has no
independent metric. No PMU attribution was possible (EV-2 is environment-blocked per
SYNTHESIS's open list), so the causal story for the central anomaly (fused-OFF
12.83 vs two-loop-OFF 4.15, blamed on `ldpsw`/`stp` store-forwarding coupling) is an
inference from **disassembly reading alone** — tagged [MODEL] in one sentence and
then used with [MEASURED] confidence in the exception's structure. As written, *any*
future composition magnitude can be retro-classified as "wasted head-room," making
E1 untestable. A law exception that cannot lose an experiment is not a law exception.

**(d) The explanation is also post-hoc in the strict sense: it was reverse-engineered
to fit three anomalies at once** (non-monotonicity, the 3.63× fused tail, the k=1
null). Each rescue is individually plausible — the k=1 null is genuinely well
explained (a single dependent chain has no work between issue and use for the
prefetch to overlap, so the fill-head-start mechanism correctly predicts zero) — but
a theory constructed after the data, with no out-of-sample prediction, no second
kernel family beyond the Sattolo chase, no second machine, and no counter metric, is
a **rationalization that happens to be consistent**, not a validated explanation.
The honest bookkeeping is: E1 phenomenon [MEASURED]; E1 mechanism [MODEL/DIAG];
E1's "schedule-keyed" scope [SPECULATIVE pending a PMU-verified schedule-quality
metric and at least one non-Sattolo dependent structure (linked list, B-tree,
skip list)].

**(e) And E1 is 20-year-old published knowledge (§2.1),** so even its "exception"
status is bookkeeping: Law 2's domain was simply drawn to exclude the class every
prefetching paper since Chen'04 works on. The literature does not treat
batch×prefetch-on-dependent-streams as saturation-violating; it treats it as the
*only* way to get MLP on pointer structures. Framing it as an exception to a law
rather than as the law's actual domain boundary is the deeper error.

---

## 4. Per-law verdicts

### Law 1 — Layout unlocks SIMD (enabler-first). **SURVIVES** (qualitative form only)
Measured on three families (chained hash 1.48×, KV 1.52–1.61×, BFS 1.08–1.12×), same
direction each time; SIMD-negative-at-LF-0.5 independently corroborated by Böther
VLDB'23; the enabler pattern is the oldest result in the SIMD-database literature
(column layout → SIMD-scan) and Zheng–Pai CGO'21 confirms it at far larger magnitude.
Survives **as a qualitative rule**. What does not survive: any quantitative claim —
the coefficients span 0.87–9.27×→4.64× (RT-ext4's same-day halving of C5's
representation step) depending on session, and the JSON's `measured_speedup: [1.5,
9.27]` for S1 still carries the unreproduced 9.27 with only a caveat string.

### Law 2 — Saturation: max() not product for same-bottleneck latency hiders. **WEAKENED**
The measured core replicates (batch×SIMD 0.93–0.97 on two table families; batch×
prefetch ≤1.0 on independent-address probes, twice). Three defects: (1) the
**universal statement is refuted by the campaign's own E1** on the dependent-stream
class, so the law's true domain is "independent-address streams," a restriction
fitted post-hoc; (2) the e-imv "exception list remains empty" conclusion is unsound —
IMV was tested at a design point (linear probe) that the campaign's own boundary
predicts cannot reproduce it, while IMV's actual claim (chained table) is exactly
E1-class and was never falsified (§2.2); (3) the published record (Chen'04, AMAC'16,
IMV'20) supplies the exceptions the list was declared free of. Saturation is real;
Law-2-as-booked is a domain-mislabeled regularity with a hole where its flagship
workload (the pointer chase) lives.

### Law 3 — Representation/work-deletion is a separate multiplier. **WEAKENED**
The marginal replicates across two classes (KV 4.27/4.58×, hash-join 5.42×) — the
best-replicated mechanism in the set. But "separate **multiplier**" is precisely what
failed: C4 measured the portfolio term at 0.38–0.80× (negative) vs rt-c5's 3.3–5.9×
on the same shape, and RT-ext4's same-day re-run halved C5's representation multiplier
(9.27→4.64×). A multiplicative law whose base factor flips sign between same-day
protocol regimes, rescued by a **post-hoc new law (L7, miss-throughput-bound probes)**
invented to explain the flip — also single-machine, single-table-family — is not a
law; it is an open measurement-stability problem. The work-deletion *mechanism*
survives; the multiplication does not yet.

### Law 4 — Residency: batch-k multiplies locality-layout residency ~k×; hugepage×batch ~1.2×. **WEAKENED**
Single harness (Sattolo chase), two batch widths, and the headline hugepage number was
**not measured on a hugepage**: macOS exposes no hugepage API (C3 §1, verified against
the SDK), so the 1.2× came from a 2 MB block-layout *surrogate* whose author concedes
defeats effect (c) (cache residency) in the batched regime — i.e., the surrogate is
not the mechanism on one of the three channels a real hugepage delivers. 16 KB base
pages make the regime boundary an M3 constant; FlexPointer's 2.8× published ceiling
shows the lever's magnitude is mechanism-dependent well outside the measured cell.
Direction plausible; law status unearned.

### Law 5 — Amendment: layout×SIMD coefficient scales with vectorizable fraction; can be ≤1. **WEAKENED**
Fitted on **three points in two families** (KV at two LFs, BFS). A scaling law through
three points is a curve fit. The ≤1 tail is the well-corroborated part (Böther); the
"coefficient scales with LF" functional form has no second test anywhere in the
corpus — no other load factor, key width, probe mix, or hit rate was varied.

### Law 6 — Ordering: issue-then-use beats round-robin at high k; gap widens with latency. **WEAKENED**
One kernel (Sattolo chase), one k (32), n=7, two latency points, one machine. The
published GP-vs-SPP-vs-AMAC-vs-IMV record is schedule- and workload-dependent with
wins on both sides (Chen'04 supports; AMAC'16 and IMV'20 contradict in spirit) — and
e-law2x itself then demonstrated the measurement is **codegen-keyed**, which converts
Law 6 from a scheduling law into a compiler-behavior observation unless the schedule
is controlled, which no law-level protocol here does.

### De-rating law — published single-core numbers degrade ~30% under pinned re-measurement. **WEAKENED**
n=1 (13.8→10.6×). The campaign's own data shows the effect is not a constant de-rate:
C4 found a **sign flip** (3.3–5.9×→0.38–0.80×) and a +30% chase-drift in the other
direction, RT-ext4 found a 42% cut, and e-champ's drift guard aborted 5/5 sessions at
15.5% code-identical spread. The true finding the data supports is: **cross-session
cross-protocol variance on this machine is large, uncontrolled, and sometimes
sign-changing** — an uncertainty statement, not a 30% law.

---

## 5. What would make these laws (the falsifiers this attack implies)

1. **Cross-machine/cross-ISA replication** of L1/L2/L6 on one x86 machine with
   AVX-512 and 4 KB pages, one non-Apple compiler. Any coefficient that moves
   >20% demotes the law to a machine constant.
2. **IMV re-test at its actual design point:** chained-bucket probe, SIMD de-
   interleaved compare + batch + successor prefetch, ≥2 table sizes. If ≥1.05×
   composes, the exception list is non-empty and Law 2's domain must be rewritten
   around the dependent/independent boundary *before* it is cited.
3. **A schedule-quality metric for E1** (e.g., PMU MLP counters, or pinned-ISA
   schedules via handwritten asm for both arms) replacing "wasted head-room";
   plus one non-Sattolo dependent structure (B-tree or linked list). Until then,
   downgrade the model's `e1_successor_prefetch: 1.25 [MEASURED]` to
   [MODEL/DIAG, schedule-dependent 1.19–1.76×].
4. **Quiet-machine reproduction of C5/rt-c5's fair-baseline portfolio** with the
   L7 taxonomy reported per the SYNTHESIS addendum's own requirement, on ≥3 table
   families, before any composed total is printed.
5. **Restore phase-4's non-associativity law** (or explicitly retract it with a
   reason) — its silent disappearance from the v2 hypergraph is the only measured
   composition result in the campaign that was dropped rather than amended.

## 6. Sources

Primary sources fetched and read (PDF text extracted):
- Fang, Zheng, Weng, "Interleaved Multi-Vectorizing," PVLDB 13(1), 2020. https://www.vldb.org/pvldb/vol13/p226-fang.pdf (chained hash table confirmed §3/Fig.4; 3.17× over pure vectorization; AMAC comparison)
- Chen, Ailamaki, Gibbons, Mowry, "Improving Hash Join Performance through Prefetching," TODS 32(1), 2007. https://www.shimin-chen.com/papers/hashjoin_tods_preliminary.pdf (1.29–4.04× join phase; GP up to 30% faster than SPP)

Web-verified:
- Koçberber, Grot, Picorel, Falsafi, Lim, "Asynchronous Memory Access Chaining," PVLDB 9(4), 2016. http://www.vldb.org/pvldb/vol9/p252-kocberber.pdf (4.3×; up to 2.8× over GP)
- Zheng, Pai, "Efficient Execution of Graph Algorithms on CPU with SIMD Extensions," CGO 2021. https://www.cs.rochester.edu/u/spai4/papers/zheng-cgo21.pdf (7.48× average additional from SIMD on CSR)
- Böther et al., "Analyzing Vectorized Hash Tables Across CPU Architectures," PVLDB 16, 2023. https://www.vldb.org/pvldb/vol16/p2755-bother.pdf (128-bit VLP loses to scalar SoA on short probes)
- FlexPointer, ACM TACO 2023, https://dl.acm.org/doi/10.1145/3579854 (up to 2.8× TLB-reach gains on pointer workloads)
- Trail (temporal TLB prefetching), arXiv 2610.08483; Kohout, Choi, Kim, Yeung, "Multi-chain prefetching," ASPLOS 2001 (inter-chain prefetch as the dependent-stream mechanism class)

Repo files attacked: `phase6/SYNTHESIS.md` (+ addenda), `phase6/hypergraph/interaction_hypergraph_v2.json`, `phase6/hypergraph/composition_model_v2.py`, `phase6/e-law2x.md`, `phase6/e-imv.md`, `phase6/e-champ.md`, `phase6/c1-comp.md`, `phase6/c2-comp.md`, `phase6/c3-comp.md`, `phase6/c4-comp.md`, `phase6/rt-c5.md`, `phase6/e-wdcensus.md`, `phase4/d7_interaction_graph.md`, `phase4/SYNTHESIS.md`; cross-referenced `phase7/reports/RT-ext4.md` (independent statistical audit).

**Search count for §2: 8 web searches + 2 primary PDF extractions.**
