# PHASE 6 SYNTHESIS — The Massive Discovery Swarm

**Date:** 2027-01-01. **Input:** 58 research workers + 2 DB editors across 4
waves (all launched, all completed, ledger-verified in `phase5/AGENT_LEDGER.md`);
323-entry novelty DB (`phase6/NOVELTY_DB.md`); 5 measured experiment programs
(C1, C2, C3, C5, F3, E3.0 census) with raw data under `phase5/raw/`.

---

## 1. What Phase 6 changed in the campaign's answer

### 1.1 The 10× existence proof was red-teamed and came back honest
C5's composed portfolio measured **14.78× median** vs the chained-strawman
baseline — but rt-c5 added a fair open-addressing baseline (8.00× faster than
the strawman) and the honest composed gain became **~1.5–2.7× warm /
~3.3–5.9× DRAM-regime**, with the CSR conversion cost unamortized at short
episodes. All three composition laws survived every attack. **Consequence:**
layout+SIMD+batch alone does not clear 10× from fair baselines; the
algorithm lane must supply the rest.

### 1.2 The algorithm lane supplied it — as work DELETION
C2 measured **perfect-hash probe deletion: 4.58× marginal on top of the full
portfolio** (4.27× total), batch subsumed after deletion (0.98×). This is a
Law-3 class mechanism: delete work, don't hide latency. Combined honestly:
fair-baseline portfolio ~2–6× × work-deletion ~4× → **the 10× target is
reachable on representation-friendly workloads**, consistent with the X2
5,300× extreme. The censused boundary: workloads where most time is
enumeration/probing/recomputation.

### 1.3 The dataflow hypothesis is closed — by measurement
E3.0 (from-source Polygeist, 30 PolyBench kernels, 181 loops): **86% of
dense-numeric loops are fully DFG-extractable, 0% loop-carried** — extraction
is not the bottleneck; graph-ILP is (DiAG 1.18×, CG-OoO 0.93×, d9-hist2's
mapper-capture ~20% re-base). The E3.0-lite llvm-mca census agrees statically
(5.3 vs 0.7–1.2 IPC). The central Phase-1/2 open question is answered:
**automatic mapping is feasible; automatic SPEEDUP from mapping is not.**

### 1.4 New measured composition laws (beyond Phase 4's three)
- **Law 4 (residency):** batch-k multiplies the residency requirement of a
  locality layout ~k×; hugepage×batch composes at ~1.2×, not multiplicatively
  (C3, 28 reps/cell, CPU-time protocol).
- **Law 5 (amendment to Law 1):** the layout-unlocks-SIMD interaction
  coefficient is NOT constant — it scales with the vectorizable fraction of
  the post-layout loop (KV 1.52–1.61×, BFS 1.08–1.12×); at LF 0.5 KV SIMD
  measured NEGATIVE (−0.10–0.13×) (C1, C2).
- **Law 6 (ordering):** issue-then-use (batch) beats round-robin interleave
  at high k: 10.6× vs 7.3× at k=32 (X3 pinned re-run, n=7).
- **De-rating law (fidelity):** published single-core numbers degrade ~30%
  under pinned QoS re-measurement (13.8→10.6×) — every external number in the
  DB now carries a pinned-rerun flag.

### 1.5 Front-end and execution floors clarified
- Zen 5's "8-wide decode" is an SMT-pair figure; single-thread sustains
  4-wide; decode-b width buys ~1.1–1.2× (Michaud–Seznec–Jourdan law) (d1-front2).
- Perfect indirect prediction = 10.8% IPC ceiling (d1-front4) — the front-end
  lane is ~1.0× for T1/T2 memory-bound kernels and T3-concentrated otherwise.
- Memory-dependence prediction is already harvested in shipping silicon
  (Conroe MDP + Apple LAP): ~1.0× residual (d2-exec3).
- CD-EDGE (the one unbuilt checkpointed-dataflow hybrid) now has a complete,
  priced hardware bill: 80–120 KB window state, net energy-neutral to −15% vs
  today's OoO windows (d2-exec1 + d2-exec3 + d2-exec4) — the only latency
  lever left that serves T3 without recompilation.

### 1.6 Semiconductor levers re-quantified
Backside power +6–10% measured (not ~5%); FIVR +44% core-burst record;
adaptive clocking 1.05–1.10×; T2 steady-state single-thread ≈1.26–1.33×
nominal; cold CMOS 77K the only ≥2× physical path (1.3–1.8× sustained,
MODEL); stacked SRAM carries a dual cost (+20% latency AND −6–16% boost
clock) (d4-semi2/3/4).

## 2. Revised honest answer to "how far can one core go?"

| lever class | T2 honest band | evidence |
|---|---|---|
| representation/layout (fair baseline) | 1.5–2.7× warm, 3.3–5.9× DRAM | C5+rt-c5 [MEASURED] |
| work deletion (algorithms: perfect hash, CH/HL, incremental, pricing loops) | 2–5× per adoption | C2 [MEASURED], F9D-02/ACADEMIC |
| batching/latency decoupling (max-composed) | up to 18.1× on serial chases at true DRAM (pinned-replicated); ≤2× on real apps | X3 [MEASURED, pinned], d3-mem2 |
| compressed execution | 2–4× | d6-algo4 census [MEASURED/ACADEMIC] |
| managed-runtime tax recovery | 1.05–1.25× steady-state | d8-os3 [MEASURED] |
| frequency/physical | 1.05–1.33× steady-state | d4-semi4 [MEASURED] |
| on-core dataflow/CD-EDGE | ≤1.5× band (T3-only value) | E3.0 + DiAG + CG-OoO |

**Composition (laws 1–6, max() per bottleneck, no double-counting):**
representation-friendly T2 workloads plausibly reach 10–30× (representation ×
work-deletion × per-bottleneck latency levers); the general legacy T3 floor
stays ~3.5–4.5×; the serial pointer-chain endgame is bounded by
predictable-stall fraction 40–70% (d3-mem2) × CD-EDGE ≤1.9×.

## 3. What is still open (ranked)

1. **E3.0b** — time-weighted census (profile-weighted extractable fraction on
   a real app suite, not just loop counts).
2. **DRAM-regime pinned re-measurement** of the batch family (16 MiB+ tables)
   — the 14.8×/18.2× numbers predate pinning discipline.
3. **IMV falsifier** — SIMD-probing × prefetch interleave claim contradicts
   Law 2's measured 0.96×; 2-day test at exactly 32 MB (d7-data3).
4. **Work-deletion census** — what fraction of T2-suite time is
   enumerate/probe/recompute-shaped (F9D-05 gate; decides the F9D class's
   portfolio entry).
5. **CD-EDGE stage-1 falsifier** — 1-day abort-overhead probe (d2-exec1 §F).
6. **Champ-5** — the 50-cell combination-space bandit, costed 5–6 days
   (d11-auto4).
7. **EV-2** — PMU attribution (environment-blocked; unlock paths recorded).

## 4. Provenance

Every number above traces to a committed raw CSV or a cited primary source in
the per-worker reports; the 323-entry DB carries evidence labels, deconfliction
appendices, and ~90 dropped-thread records. Phase 1–5 content is preserved
untouched; amendments are dated and attributed.

---

## ADDENDUM (wave 5, same day) — the three ranked falsifiers ran

1. **IMV falsifier (e-imv): REJECTED.** Prefetch × SIMD-probing at 32 MB
   composes at 0.93–0.95 (the Law-2 signature), 10 configs, 2 independent
   runs, sink-verified. Law-2's exception list remains empty at this design
   point.
2. **Work-deletion census (e-wdcensus): F9D-05 gate PASSES conditionally.**
   The share is bimodal — ≈0% for dense-numeric suites (T1-only there),
   structurally ~100% of hot loops probe-shaped in the data-structure/search
   lane (hash join, JSON parsing). F9D enters the portfolio as a
   workload-predicated entry (third such predicate alongside D10-05, F9A-2).
3. **Champ-5 (e-champ): VALIDATED with a caveat.** The UCB1 bandit found the
   exhaustive optimum (k=32, d=64; 0.5% agreement) using 39% of the exhaustive
   budget — automated combination-space search works. The binding cost is
   environmental drift (all 5 sessions aborted on the 10% guard; code-identical
   cells spread 15.5%), now measured with mitigations staged. **One candidate
   Law-2 exception flagged:** one-hop successor-prefetch composes with
   batching monotonically in k (+35% at k=32, replicated 5×, Welch-significant,
   iso-in-flight contour violation) — CANDIDATE status pending an independent
   falsifier; not yet bookable.
4. **Protocol findings (d8-os5):** utility QoS ≈1.005× idle (our pinned
   numbers stand) but 20–100× under load; no true affinity exists on Apple
   Silicon; the uncore clock is an uncontrolled frequency axis. CPU-time
   primary is now required under load.
5. **Canon closures (d6-algo5, d9-hist5, d2-exec5):** BFS/sort/scan/grep
   standard algorithms closed; async/wave-pipelining/TTA lanes saturated at
   ~1.0×; the Soviet/Japanese seams mined to exhaustion — two independent
   hardware validations of the batch/staging topology (NEC SX ADB, Hitachi
   PVP) and one live in-order-regime lever (PVP 1.1–1.3× MODEL).
6. **New mechanism classes (wave 5):** bytecode-dispatch front-end co-design
   (+3.2% IPC CPython), predictor-warming recovery for short-lived processes
   (+43%, Ignite MICRO'23), profile inference (+30% on the PGO class),
   bit-slice LUT elimination (1.5–3× on table-bound paths), scatter-add
   privatization (2–3×), eDRAM LLC (1.1–1.4×, no X3D tax), pulse-superopt
   (verified wins over production libraries).

**Revised open list:** (1) independent falsifier for the candidate Law-2
exception (successor-prefetch × batch); (2) E3.0b time-weighted census;
(3) CD-EDGE stage-1 abort-overhead probe; (4) EV-2 PMU (environment-blocked);
(5) merge wave-5 into the DB (running).

---

## ADDENDUM 2 (wave 5b) — E3.0b closed the dataflow question with time-weighting

E3.0b (phase6/e-e30b.md, 21,358 samples over three programs via
/usr/bin/sample, joined to cgeist loop-class census): the 86% loop-count
extractability INVERTS under time — **17.98% of real time is L0-extractable
(affine.for, no iter_args), 0.0% under the refined L1 criterion (all load
addresses affine)**. The other ~82%: carried loops 46.8%, while-probes 31.0%,
indirect gathers 18.0%. Two methodology finds: the iter_args criterion has a
measured blind spot (batch issue loops look DFG but carry indirect addresses —
L1 must check affine ACCESS, not carried values), and compiler-vectorized
gathers hide as library time (memmove attribution needed).

**Final form of the dataflow verdict [MEASURED, time-weighted]:** automatic
extraction is feasible; the time worth extracting lives in the serial/probe
residue; the measured wins on that residue came from representation +
batching + work-deletion, not from dataflow hardware. The Phase-1/2 central
question is closed on all three axes: structure (E3.0), time (E3.0b), and
payoff (DiAG/CG-OoO/Multiflow).

Also: Law-2 exception **E1 admitted (qualified)** per e-law2x —
dependent-address-specific, k ≥ 4, non-monotone (peak k=16), schedule-keyed;
e-champ's +35%/monotone envelope corrected. DB at 414 entries.

---

## ADDENDUM 3 — the composition model is now executable and honest

`phase6/hypergraph/` ships: `interaction_hypergraph_v2.json` (17 nodes,
12 hyperedges, 6 laws incl. E1) and `composition_model_v2.py` — which
encodes the campaign's iron rule as code: every component is either measured
ON that workload class or explicitly NOT counted (1.0), with transferred
values shown separately and never silently multiplied.

Measured-only bounds (run output, 2027-01-01):

| profile | measured-only | if transfers hold |
|---|---|---|
| hashjoin/representation-friendly DRAM | **4.60×** | 19.64× (KV work-deletion transfer unmeasured) |
| KV probe (LF 0.5) | 4.27× | — |
| serial chain (DRAM) | **27.15×** | — |
| dense numeric | 1.50× | — |
| legacy binary (T3) | 1.48× | 2.81× (CD-EDGE MODEL) |

**The single highest-value unmeasured composition:** work-deletion measured
ON the hash-join/representation-friendly class (C2 measured it on KV only).
If it transfers, the measured portfolio crosses 10× on that class; the
decisive experiment is a C2-style perfect-hash arm on the C5 harness.

---

## ADDENDUM 4 (wave 6) — the decisive composition measured; divisions closed

**C4 (work-deletion ON the hash-join class) — the answer to Addendum 3's
highest-value question:**
1. **The mechanism transfers, stronger than predicted:** perfect-hash probe
   deletion on the hash-join portfolio measures **5.42× marginal (5.16–5.70,
   warm; 6.29 cold; 6.45–6.50 DRAM control)** vs the transferred 4.27×. Law-3
   now measured on two classes; batch-after-deletion subsumption strengthened
   (0.93 warm, 0.53–0.60 cold/DRAM — batch COSTS up to +90% after deletion).
2. **The 19.6× composition does NOT hold:** the portfolio arm alone is
   NEGATIVE vs the fair open-addressing baseline on this workload shape
   (0.38–0.80×) — rt-c5's 3.3–5.9× flips sign under the quiet CPU-time
   protocol (verified not to be a harness artifact: untouched c5_portfolio.c
   reproduces bit-exact on a quiet re-run). Honest composed total:
   **2.4–4.9×. 10× is not crossed on this class** by portfolio ×
   work-deletion.
3. **New regime law (L7):** probe workloads are **miss-throughput-bound**
   (OA 9.2 ns/probe at ~1.25 overlapped accesses/probe), not latency-bound —
   the 175–228 ns/hop DRAM regime exists only for true dependent chases.
   "DRAM-resident" and "latency-bound" are separate axes; every model and
   table in the campaign must now report both.

**Composition model updated in place** (hashjoin profile: measured-only
2.06×, if-transfers 8.79× with the superseded transfer flagged).

**Wave-6 division closures (12/12):** all twelve divisions audited and closed
at mechanism-class granularity — semiconductor (1.05–1.33× steady-state, no
10× path), front-end (closed-modulo-EV2), compilers (saturated; one open
automation gap: BatchedDependentLoad), algorithms (external-memory tier +
HNSW + bit-parallel DP added), data structures (no uncovered hash quadrant),
OS (OS tax ~1–2%, validity infrastructure), history (18-point absorption
continuum; zero new multipliers), execution (retirement stage bounded),
cross-domain (LBM 2–3× representation switch), automated discovery (closed;
SPRT/active-learning measurement infrastructure priced), alternative
computing (1.0× on buyable 2027 silicon).

**Final honest answer to "can one core go 10×?":** on general-purpose
representative workloads with fair baselines, the measured portfolio reaches
**2–5×**; 10×+ is proven only for (a) serial-chain latency-bound
microbenchmark regimes (27×), (b) representation-saturated workloads where
the baseline itself is the bottleneck (X2 5,300×), and (c) work-deletion on
probe-shaped segments when the algorithm changes (4.3–6.5× measured, more
where the deleted work is superlinear). The remaining path to a GENERAL 10×
runs through measured work: per-workload work-deletion discovery (the F9D
class), CD-EDGE for T3, and the unmeasured compositions listed in the model's
_pending fields.

---

## ADDENDUM 5 (Phase 7, RT-ext4) — statistical audit corrections

The external red-team (phase7/reports/RT-ext4.md) recomputed every headline
statistic from raw CSVs. Findings, now canonical:

1. **C5, C1, C4, e_imv: all reported numbers reproduce exactly** from raw
   data (C5's Welch t=7.00/df=6.09 verified; permutation test p=6.6e-4).
2. **C5's two biggest multipliers are protocol-sensitive:** the same-day
   quiet cross-check (c4_provenance_c5_sameday.csv, CPU-time primary) gives
   **S0/S1 = 4.64× (was 9.27×) and S0/S3 = 8.62× (was 14.78×)**, with hider
   signs flipping. Neither rt-c5 nor c4-comp flagged this file. The
   protocol-quiet numbers are now canonical: representation ~4.6×, composed
   ~8.6× (still above the 2–5× general band on this kernel, but the margin
   over 10× claims is gone).
3. **e-champ's p-values are invalid** (pseudo-replication: pooled reps from
   code-identical cells; true df 4.2–10.4 → p ≈ 8e-4…8e-3, not 1e-56-class).
   The qualitative effect (champion region, 5/5 sign wins in 4/5 sessions)
   survives; the stated statistics do not. Any future use must use per-cell
   independent replicates.
4. **Protocol drift documented:** C5 (USER_INTERACTIVE) vs C1–C4
   (utility/CPU-time); cold controls absent in C5/C1; C1's ratio claims lack
   CIs and n=7 is thin for 1.05–1.6× effects. All C1-ratio-class claims
   downgraded to [MEASURED, single-session, no-CI].

**Net effect on the campaign's headline:** unchanged in direction — the
2–5×-general / regime-specific-10×+ answer survives (it was already based on
the fair-baseline numbers) — but the "composed portfolio clears 10× on one
kernel" claim is withdrawn: the best quiet-protocol composed measurement is
8.62× (C5 same-day) and C4's on-class total is 4.33×.

---

## ADDENDUM 6 (Phase 7, RT-ext2) — the composition "laws" are demoted to measured regularities

External red-team findings, accepted after review:

1. **The e-imv IMV refutation is INVALID at its design point:** e-imv ran on a
   linear-probe table; IMV's claim lives on a chained (dependent-address)
   table — verified in IMV's own §3 — exactly the design point where Law 2's
   own logic predicts the composition CAN appear. **Status: the IMV composition
   claim is UNTESTED, not refuted. A re-run on a chained table is the top
   queued experiment.**
2. **E1 is not a discovery:** batch+prefetch fusion on dependent streams is
   Chen et al. TODS'07 group prefetching (1.29–4.04×) and AMAC VLDB'16 (up to
   2.8× over group prefetch). E1's novelty claim is downgraded to
   independent-confirmation-of-prior-art; the campaign's contribution is the
   measured boundary (k≥4, non-monotone, schedule-sensitivity), not the
   mechanism.
3. **"Laws" → "measured regularities":** all seven are measured on three
   workload families, one M3, one compiler point, NEON-only — and the
   campaign's own noise floor (15.5% same-code spread) is the size of several
   coefficients. L1 survives qualitatively; L2/L3/L4/L5/L6 are WEAKENED to
   scoped regularities; none earns universal-law status. L4's headline was
   measured on a hugepage SURROGATE on an OS that cannot allocate hugepages.
4. **The phase-4 non-associativity law was silently dropped** in the v2
   hypergraph — restoration queued.
5. **Corroboration also found:** Böther VLDB'23 independently supports the
   negative-SIMD finding; Zheng–Pai CGO'21 (7.48× SIMD-on-CSR) is above our
   coefficients and flags the SIMD-after-layout band as measured-low.

---

## ADDENDUM 7 (Phase 7, RT-ext3) — the dataflow-closure claim is WEAKENED, not closed

External red-team findings, accepted after verification:

1. **CG-OoO was miscategorized** in the closure argument: it is Mohammadi &
   Aamodt's energy-proportional OoO design, NOT a dataflow-extraction result —
   its 0.93× cannot bound dataflow payoff. The 0.93–1.18× bound reduces to
   DiAG alone.
2. **The E3.0 WHILE row is false as stated:** the shipped Polymer MLIR was
   generated by an old toolchain that lowered ordinary bounded `for` loops to
   `scf.while` — PolyBench kernels have no data-dependent exits. The 85.6%
   denominator also includes init/timer utility loops. The 86% headline
   probably survives (kernel loops are platform-independent SCoPs) but is
   UNVERIFIED on this host.
3. **Selection bias in the 0–18% figure:** count census on dense code, time
   census on pointer-heavy code — the two halves never met on one corpus.
   The "0–18% of real single-core time" generalization is not licensed.
4. **Post-2023 literature contests the fixed ceiling:** Szafarczyk et al. 2023
   report ~3–3.7× on IRREGULAR code with automated dataflow mapping — the
   exact class the census declared un-extractable; plus Graphiti 2025 (2.1×),
   MLIR-CGRA 2025 (2.1×). None is a clean on-core general-code >1.5×-vs-modern-
   OoO result, so the on-core reading survives weakly — but as a QUESTION, not
   a closed case.

**Status change: "dataflow CLOSED" → "dataflow OPEN, narrowed."** DiAG 1.18×
remains the best on-core datapoint; the Szafarczyk line is the highest-priority
new lead for the campaign's central question. The four repairs (fix CG-OoO
framing, correct the WHILE row, time-census a dense corpus, scope L1 to
pointer-latency workloads) are queued as Phase-7 experiments.

---

## ADDENDUM 8 (Phase 7, RT-ext1) — closure-verdict hygiene

External red-team findings, accepted:

1. **The "canon closed" direction survives** (no post-2024 CPU single-core
   ≥2× suite-wide mechanism found independently) but the closure VERDICTS
   over-claimed: d6-algo6's own staged entries (EM tier, HNSW, Myers DP)
   contradict its closing sentence as written; the "suite" was composed by
   the campaign from probe-shaped kernels (true partly by construction).
   Closure verdicts are re-issued as DATED, SCOPED, EXPIRING statements.
2. **Citation repairs (all verified against primaries):** Balkesen TKDE'13's
   2.5–3.5× radix-join numbers are MULTI-THREADED (Fig. 10, 8–64 threads) —
   the single-thread booking is withdrawn; the "~7× Dijkstra" anchor is
   untraceable (primary sources say 3–4×); the Siebert in-place-stable line
   is a thrice-rejected preprint (its own footnote) and cannot back a
   permanent closure — indeed Anchorsort (orlp, 2026-12-31) falsified the
   "in-place stable = negative" closure a day after it was written;
   Zhao SIGMOD'25 RPT geomean attribution corrected (JOB 1.46).
3. **Lesson institutionalized:** closure verdicts expire; every "closed"
   label in this campaign carries a date and scope, and the red-team may
   reopen any of them with a specific counterexample.
