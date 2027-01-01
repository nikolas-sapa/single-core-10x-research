# P7-comp1 — Frontier: Compilers — the BatchedDependentLoad design space beyond the E-BDL first rung

**Worker:** P7-comp1 · **Date:** 2027-01-01 · **Phase:** 7, wave 1 (frontier specialist)
**Frontier:** what the FULL BatchedDependentLoad pass needs beyond the E-BDL simple-case
prototype (loop-versioning, runtime checks, profitability model), and what the closest
shipped implementations (GCC if-conversion, the polyhedral backlog, the MLIR pipeliner)
teach about engineering cost.
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`,
`phase7/RECONCILIATION.md`, `phase7/AGENT_LEDGER.md`, `phase7/blind/blind-compiler.md`,
`phase4/d4_compiler_frontier.md`, `phase5/NOVELTY_DB.md` (f8a region),
`phase7/raw/e_bdl_pass.{cpp,h}`, `phase7/raw/e_bdl_chase.c`.
**Searches:** 8 successful web searches (2 early 429s, 30–60 s backoff, all recovered);
plus direct primary-source verification by fetching `tree-if-conv.cc`,
`LoopVersioningLICM.cpp`, and MLIR `Transforms.h` from upstream git (quoted below).

---

## 0. Deconfliction header — already logged, NOT re-logged here

| Existing entry / record | What it covers | This report's boundary |
|---|---|---|
| phase4-D4 (`d4_compiler_frontier.md`) | BDL pass *design*: detect/value-profile/transform/cost-gate, 500–1500 LOC estimate, components (Pai MICRO'99, CASH CGO'03, Clairvoyance CGO'17, Cimple PACT'18), LLVM'22 quick-talk abandonment | I do not re-design detection; I cost the *remaining* rungs against shipped analogs |
| D5C2-3 (phase6) | Measured negative: best existing-pass config recovers ≈6% of the 1.70× manual batch gap on the chained probe; root cause = load→address recurrence no shipped pass restructures | I do not re-run that; I explain *why* the full pass is hard from the implementer side |
| D5C2-4 (phase6) | Polyhedral/SCoP domain wall: non-affine addresses out of scope (Polly/Pluto/CHiLL, Zhao-Kruse-Cohen CC'18) | I use Polly/Graphite only as *engineering-cost* evidence (integration death), not as a scope ruling |
| D10B-1 (phase6) | AArch64 MachinePipeliner upstream (swing modulo scheduling) as BDL substrate | I add the *engineering-cost* reading (MLIR punts schedule+predication; GCC SMS fired on ~zero loops) — no new substrate claim |
| D9H4-x (phase6, wave 4) | Itanium ALAT deferred-fault constants (chk.s NaT 18 cycles, ALAT 32 entries, ~0.09 cycles/hoisted load amortized) | Cited, not re-derived; my fault-hazard entry is about what the *compiler* must prove, not the ISA affordance |
| D10D-1 (phase6) | DSP pipelining record (DSPstone 8× gap; pipeliner trigger as the failure point) | Cited as one calibration point in the engineering-cost table |
| phase5 f8a §1/§2 (ODeSSy, UJOpt, llvm-indirect-prefetch) | Loop-versioning-by-proof (guard synthesis), automatic unroll-and-jam (ICS'25), the indirect-prefetch pass | Cited as the automation baseline; I do not re-log them. New here: the *validity*-check vs *alias*-check distinction, which ODeSSy's guard synthesis does not resolve either |
| E-BDL (phase7, in progress) | 597-LOC simple-case prototype: innermost single-BB chained loop, K independent lanes, sentinel termination, second-chance ring, per-lane epilogue, tail loop | **This report is the specification of what E-BDL's rung +1..n must add**; the prototype itself is not re-described beyond its contract |
| blind-compiler (phase7) | Algorithm-space search, DSL schedules, JIT, superopt, PGO, MLGO, agentic kernels | Zero overlap (grep: no if-conv/version/pipeliner content) |

No prior entry catalogs: (a) the *load-validity* (fault) hazard as the binding constraint
on batched dependent loads, (b) GCC's "always version, no cost model" precedent as a
design template, (c) measured versioning-overhead numbers as the profitability-model
budget, or (d) an engineering-cost calibration table for the full pass. Those are the
four new entries below.

---

## 1. What the E-BDL first rung already assumed away

Reading `e_bdl_pass.cpp` (597 LOC, LLVM 18 New PM): the prototype handles exactly one
shape — innermost loop, single basic block, body = `use(e_j); e_j = A[e_j]` with a
sentinel, K statically-independent lanes, tail via the original scalar nest. Every hard
part of the phase4-D4 design was deliberately out of contract:

1. **No multi-BB bodies.** Any control flow inside the chain body (bounds checks, null
   checks, branchy per-element logic) has to become selects or be hoisted — the
   if-conversion problem.
2. **No alias reasoning.** The prototype assumes the recurrence load `A[e]` and the
   consumer stores never alias; a general pass needs that *proven* (or versioned).
3. **No load-validity story.** The K lane-start loads are cloned from a loop the
   compiler did not prove dereferenceable; the prototype gets away with it because the
   sentinel kernel's starts are in-bounds by construction. A general pass cannot.
4. **No profitability model.** Fire-on-shape only.
5. **No trip-count/epilogue generality.** Static K, peeled epilogue only.

The research question: for each of these, what do the closest shipped implementations
cost, and in what order should the full pass acquire them?

---

## 2. Findings

### 2.1 GCC `tree-if-conv` has NO profitability model — and upstream ships it anyway by always versioning

**Primary source, verified this session from GCC master** (`gcc/tree-if-conv.cc`):

> `/* If-convert LOOP when it is legal.  For the moment this pass has no
>    profitability analysis. */` (line ~4085)
>
> `/* Since we have no cost model, always version loops. ... */` (line ~4165)

Two facts, both [ACADEMIC — primary-source verified]:

- The pass that *enables vectorization* of branchy loops — the single most-shipped
  risky loop transform in production compilers — runs with **zero cost model**. The
  decision structure is: legal → if-convert → version unconditionally → let the
  vectorizer's own cost model pick between the plain and if-converted copies.
- The pattern GCC chose for profitability uncertainty is **unconditional loop
  versioning with the risky transform on one side and the original on the other**,
  cost model deferred (indefinitely — the comment is >15 years old in equivalent form).

**Lesson for the BDL full pass:** the profitability model is *not* the first blocker.
Upstream precedent says: emit the batched fast loop under a version guard against the
original loop, gate the *pass* on a trivial profile counter, and the cost model can
arrive years later. The phase4-D4 "cost gate" step (profiled trip count × latency vs
overhead) is a pass-enablement gate, not a per-loop profitability model — matching how
GCC actually ships.

### 2.2 Runtime-check overhead is measured and it is small relative to the batch gain

- **Scout (Chitre, Kedia & Purandare, OOPSLA 2022, "The Road Not Taken")** — the
  largest measured study of loop-versioning-with-runtime-checks as a *delivery
  mechanism* for missed alias-based optimizations: versioning overhead geomean
  **1.05% CPU / 7.47% memory** on SPEC CPU2017 (0.21%/0.13% on their primary suite),
  **worst-case slowdown 10.15%**, and it enabled versioning for 93/76/55% more loops
  on its three targets. They also show the mitigation set for residual overhead:
  profile-guided disabling of versioning on loops where the fast path rarely fires,
  static-feedback check reduction, and allocation-size/alignment constraints.
  [MEASURED, third-party, peer-reviewed]
- **LLVM SLP vectorizer (PR #227756):** runtime-check cost for vectorized loops is now
  explicitly **bounded at 10% of the guarded scalar region cost**
  (`-slp-vec-loop-rt-checks-cost-percent`) — i.e., LLVM institutionalized a
  *check-budget knob* rather than a full analytical model. [ACADEMIC — primary repo]
- **LLVM LoopVersioningLICM (source verified):** versioning is gated by three simple
  counters, not an analytical model — runtime checks ≤ `RuntimeMemoryCheckThreshold`
  (default **8**), invariant fraction ≥ 25% of load/store count, loop depth ≤
  threshold. The shared `LoopVersioning` utility (built for the vectorizer) is what
  Polly and LoopVersioningLICM both consume. [ACADEMIC — primary-source verified]

**Lesson:** against the campaign's measured 1.70× (batch-16, chained kernel; 4.11–4.8×
composed with layout), a versioning/check budget of ≤10% is a rounding error. The full
pass's profitability question is **fire-rate and transform generality, not check
overhead**. Any engineering estimate that spends most of its budget on "runtime check
cost modeling" is mispriced.

### 2.3 The real hard core: batched dependent loads are a *validity* problem, not an alias problem — and no shipped versioning infrastructure emits validity checks

This is the entry's central mechanism finding.

- Every shipped loop-versioning consumer versions on **alias** (do two address
  expressions overlap?) — the check is a cheap set of range comparisons. BDL's
  hazard is different: to fill the batch, the pass must issue the *next* hop load
  `e_j = A[e_j]` for lanes whose prior hop **has not yet been validated** (or hoist
  loads whose addresses are only known after a chain step). Those addresses are not
  provably dereferenceable at compile time — not because of aliasing, but because the
  *pointer value itself* is produced by an unexecuted load.
- If-converting such loads into predicated/conditional loads (the natural multi-BB
  generalization) hits exactly the wall production compilers keep re-hitting:
  LLVM's LoopVectorize has open, recently-filed correctness bugs precisely here —
  predicated-load dereferenceability ignoring pointer wrap-around on intermediate
  iterations (llvm-project issue #254979) and IR-flags poison leaking into speculated
  loads (#255513) [ACADEMIC — primary repo, 2025-26 filings]; GCC's tree-if-conv
  handles this by *lowering reads to predicated form only where the target allows* and
  otherwise refusing (its `reads_to_lower`/`writes_to_lower` machinery). x86 has no
  fault-suppressing load at all, so on the campaign's reference machine there is **no
  hardware route** to speculation-tolerant batching; the load must never execute with
  an unvalidated address. The LLVM `SpeculativeLoadHardening` doc exists only for the
  Spectre v1 threat model, not as a general compiler affordance.
- The correct general form is therefore the one AMAC/second-chance already implies:
  **the batched loop must consume only addresses that a *validated* prior hop
  produced** (sentinel-or-value gating per lane), which is a *dataflow* constraint on
  lane scheduling, not a check the versioning machinery can emit. The version guard
  remains an *alias* guard (fast-path loads vs. any intervening stores), but the
  per-lane validity gating is bespoke pass machinery.
- The ISA escape hatch is already catalogued and priced: Elbrus deferred faults
  [PROVEN-shipped] and Itanium `chk.s`/ALAT (amortized ≈0.09 cycles per hoisted load,
  ALAT 32 entries — D9H4-x). On non-E2K silicon the software pass must simulate it
  with explicit gating, which is what E-BDL's sentinel contract does. [ACADEMIC]

**Novelty:** prior entries treat "runtime checks" as one undifferentiated cost line
(phase4-D4 step 4). Splitting *alias checks* (commodity, ≤10% budget, infrastructure
exists) from *validity gating* (bespoke, defines the transform's shape, no upstream
utility) re-prices the full pass: the versioning machinery is a small component; the
per-lane gating/state machine is the bulk.

### 2.4 Engineering-cost calibration from the four closest shipped implementations

| Implementation | What it is | Size / fate | Cost lesson for BDL |
|---|---|---|---|
| GCC `tree-if-conv` | tree-level branch→predication for vectorization | ~4,000+ LOC in master; no cost model after ~15 yr; still gaining correctness fixes | The *mechanical* transform is the small part; supporting predication legality for loads across targets is the long tail |
| LLVM `LoopVersioningLICM` | versioning as a standalone optimization | ~450 LOC *on top of* shared `LoopVersioning`/LAA infra (thousands of LOC, vectorizer-funded) | Versioning is cheap **only** when the infrastructure already exists; a BDL pass should consume `LoopVersioning`, not hand-roll checks |
| MLIR SCF pipeliner (`PipeliningOption`, source verified) | software pipelining as a *mechanical* transformer | "doesn't make any decision regarding the schedule", "assumes that the scheduling given by user is valid"; predication supplied by a caller callback — **"if the predication is impossible … pipelining will fail and may leave IR in a partially transformed state"** | Upstream's newest loop transform deliberately punts schedule + predication to clients; the pattern for BDL is a mechanical stage-loop emitter with policy (batch size K, gating, version choice) behind pluggable callbacks |
| GCC Swing Modulo Scheduler (ia64) | modulo scheduling in a production compiler | Evaluation on GCC 4.0: **scheduled zero loops on SPECfp2000/NAS on IA-64** | A shipped pass that fires on ~nothing is the base rate for aggressive loop restructuring without a targeted recurrence engine; matches D5C2-3's measured 6% and D10D-1's trigger-failure diagnosis |
| Polly / Graphite (polyhedral backlog) | full polyhedral stacks in LLVM/GCC | Graphite "not under active development" (GCC list, 2025); Polly integration RFC (2017) rejected on modularity/complexity grounds; chronic developer shortage documented | The graveyard pattern: **theory-complete stacks died of integration cost, not of wrong science**. A BDL pass that accretes its own dependence infra repeats this; one that reuses LoopInfo/LAA/LoopVersioning does not |
| AArch64 MachinePipeliner (D10B-1) | upstream swing scheduling, target-independent | Merged, maintained | The one genuinely reusable substrate — but it does not handle memory-carried recurrences, which is exactly BDL's shape (consistent with D5C2-3) |

[All rows: ACADEMIC, primary-source or peer-reviewed; the SMS zero-loops figure is
from a published GCC-SMS evaluation, single-source → treat the *exact* zero as
[ACADEMIC] not [MEASURED]-by-us.]

**Synthesized engineering estimate for the full pass** [MODEL, this report]:
first rung (E-BDL) ≈ 600 LOC ≈ 10–15% of the full pass. The full pass ≈ 3–6k LOC +
PGO plumbing + a validity-gating story per target, i.e. **1–2 person-months to a
correct narrow version, dominated by load-validity correctness (§2.3), not by
heuristics or checks (§2.1–2.2)**. The phase4-D4 500–1500 LOC estimate priced only
the simple-case rung plus cost gate; it under-priced validity and multi-BB bodies.

### 2.5 What this means for the pass's build order (design synthesis, not a new mechanism)

1. **Rung +1 — versioning first, cost model never (yet).** Emit `LoopVersioning`
   guard { batched fast path ‖ original loop }, pass-enablement via one profile
   counter. Precedent: GCC always-version (§2.1); budget: ≤10% (§2.2).
2. **Rung +2 — validity gating made explicit.** Keep the per-lane
   produced-only-by-validated-hop invariant as a checked invariant of the emitted IR
   (assert-style in the pass, UJOpt-class conditions as the heuristic source).
3. **Rung +3 — multi-BB bodies.** Either select-ify (if-convert) the *non-load* body
   control flow only — loads stay gated per §2.3 — or refuse the loop. Refusing is the
   shipped-compiler norm (tree-if-conv's legality refusals; SCF pipeliner's
   fail-and-maybe-leave-IR state is the cautionary counterexample: **always fail
   before mutating**).
4. **Rung +4 — profitability model** (PGO trip-count × latency vs. batch overhead),
   only after fire-rate is measured on real code.

---

## 3. New novelty entries

### P7C1-1 — The validity/alias check split: batched dependent loads are gated by load-validity, a hazard no shipped versioning infrastructure handles
- **Staged by:** P7-comp1. **Label:** [ACADEMIC — primary-source verified (GCC/LLVM/MLIR sources, LLVM LV bug tracker); the mechanism claim is analysis].
- **Mechanism:** loop-versioning consumers (LAA/LoopVersioning, Polly, tree-if-conv) emit *alias* checks; BDL's hoisted/batched loads along an unresolved pointer chain need *validity* gating (an address is usable only if a validated prior hop produced it). x86 has no fault-suppressing load, so predicated-load if-conversion is not a legal route; production compilers keep filing correctness bugs exactly here (LLVM #254979, #255513). The per-lane gating state machine — not versioning, not cost modeling — is the bulk of the full pass.
- **Novelty:** new distinction; no prior DB entry splits the check classes or names validity as the binding engineering constraint (phase4-D4 folded "runtime checks" into one cost line).
- **Single-core:** fully compliant — pure control of one stream's load issue order; no parallelism.
- **Honest band:** no × of its own; it prices 40–60% of the remaining engineering and forbids the predicated-load shortcut on the reference machine. Everything already measured (1.70× batch; 4.11–4.8× composed) is unaffected.
- **Cheapest falsifier (½ day):** attempt to express the E-BDL batched loads as masked/predicated LLVM loads on the chained kernel and run the pass's own dereferenceability reasoning (or feed a mutated input that makes a not-yet-validated hop fault under the predicated form but not under gated lanes); a fault or a compiler refusal confirms the hazard is real; an always-safe predicated form falsifies the entry.

### P7C1-2 — GCC's "no cost model → always version" precedent as the BDL build-order template
- **Staged by:** P7-comp1. **Label:** [ACADEMIC — quoted from `tree-if-conv.cc` master this session].
- **Mechanism:** the shipped answer to profitability uncertainty for a risky loop transform is unconditional versioning with the transform on one side and the original loop on the other, cost model deferred indefinitely; profitability is delegated to the downstream consumer's (vectorizer's) cost model and the fallback path.
- **Novelty:** reorders the phase4-D4 design: the "cost gate" (step 4) moves from a per-loop analytical model to a version-guard + profile-counter enablement gate — removing "needs a profitability model" from the blocker list for rung +1.
- **Single-core:** compliant; costs code size and I-cache pressure (the versioned copy) — on T1/T2 kernels with one hot loop this is negligible, per D1F-5's front-end accounting only if the binary is already front-end-stressed (T3).
- **Honest band:** 0× new performance; removes an estimated multi-week engineering item (cost model) from the critical path; residual risk: versioned code bloat on T3 binaries (~2× loop code for versioned loops, bounded by the check-count threshold precedent of 8).
- **Cheapest falsifier (½ day):** add the version guard to the E-BDL prototype (no cost model) and confirm the fallback path matches the scalar baseline within noise (≤2%) on the chained kernel — if the versioned-slow-path overhead exceeds the Scout worst case (10%), the always-version template is mispriced for this transform.

### P7C1-3 — Measured versioning-overhead budget: checks cost ≤10% of the guarded region; the batch gain is 70–480% — profitability is fire-rate, not check cost
- **Staged by:** P7-comp1. **Label:** [MEASURED, third-party/peer-reviewed (Scout OOPSLA'22) + primary-repo (LLVM SLP cap, LVLICM thresholds)].
- **Mechanism:** Scout's loop-versioning delivery measured geomean 1.05% CPU / 7.47% memory overhead, worst 10.15%; LLVM caps vectorized-loop RT-check cost at 10% of the guarded scalar region; LoopVersioningLICM gates on three counters (≤8 checks, ≥25% invariant, depth). None of these budgets is binding against a 1.70× batch gain.
- **Novelty:** first entry to bring *measured versioning overhead* into the BDL ledger; re-prices the full pass's hard part away from checks/heuristics toward transform generality and validity (P7C1-1).
- **Single-core:** compliant — these are single-thread loop-transformation measurements.
- **Honest band:** check overhead 0.2–10% of the optimized region; net batch gain after versioning ≈1.55–1.70× on the chained kernel (subtracting worst-case check cost from the measured 1.70×). ρ-trap N/A (no latency claims added).
- **Cheapest falsifier:** already-falsifiable-in-place — the ½-day rung+1 probe of P7C1-2 measures the actual fallback and check overhead on our kernel; numbers outside the 0.2–10% band falsify the transfer of Scout's budget to BDL.

### P7C1-4 — Engineering-cost calibration table: the full BDL pass is 3–6k LOC / 1–2 person-months, dominated by validity correctness; shipped-analog base rates warn that "shipped ≠ harvesting"
- **Staged by:** P7-comp1. **Label:** [MODEL, built from [ACADEMIC] primary-source evidence (§2.4 table)].
- **Mechanism:** five shipped analogs bound the cost axes: mechanical transform ≈600 LOC (E-BDL, actually built); versioning ≈450 LOC given shared infra (LoopVersioningLICM); schedule/predication policy is the part upstream newest loop transform refuses to own (MLIR SCF pipeliner caller-callback contract, quoted); a production aggressive loop pass can fire on ~zero loops without a targeted recurrence engine (GCC SMS on IA-64); theory-complete stacks die of integration cost when they accrete their own infrastructure (Polly/Graphite).
- **Novelty:** first engineering-cost calibration for any campaign-designed pass; converts phase4-D4's "500–1500 LOC" from an estimate of the whole pass into an estimate of rung 1 + gate, and identifies the correctness long tail.
- **Single-core:** the pass is single-core by construction; the calibration is process methodology.
- **Honest band:** the 3–6k LOC / 1–2 person-month figure is a [MODEL] synthesis with ±2× uncertainty; the *ordering* claim (versioning → validity → multi-BB → cost model) is robust to that uncertainty; the fire-rate base-rate warning (SMS) is qualitative.
- **Cheapest falsifier (1 day):** the rung+1 probe (P7C1-2's ½-day) plus a multi-BB variant of the chained kernel (add a bounds check in the body): if select-ifying that body takes more than ~200 LOC of pass changes or breaks, the multi-BB rung is priced above the model and the estimate revises upward.

### P7C1-5 — MLIR's caller-supplies-policy contract as the BDL emission architecture (mechanical emitter, pluggable gating/predication, fail-before-mutate)
- **Staged by:** P7-comp1. **Label:** [ACADEMIC — quoted from `mlir/…/Transforms.h` and `LoopPipelining.cpp` docs this session].
- **Mechanism:** the SCF pipeliner owns only the mechanical prologue/kernel/epilogue restructuring; the schedule, dynamic-loop predication, and per-op predicated forms are caller callbacks, and failure is reported *with* a `modifiedIR` flag so callers know whether the IR changed. BDL's full pass should copy this split: a mechanical stage-loop/second-chance emitter in the pass; K (batch size), gating form (sentinel vs. validated-hop), and version choice as callbacks/flags.
- **Novelty:** an architecture lesson, not a mechanism; no DB entry records the fail-before-mutate requirement for BDL-class transforms (the SCF pipeliner's "may leave IR in a partially transformed state" caveat is the documented anti-pattern).
- **Single-core:** compliant.
- **Honest band:** 0× performance; reduces integration-maintenance cost (the Polly/Graphite death channel) and makes K tunable per workload without pass surgery — the property the composition laws (max()-booking, residency ×k rule) need for per-workload sweeps.
- **Cheapest falsifier:** none beyond adoption experience; it is falsified only if LLVM/NVGPU upstream moves schedule synthesis *into* the pipeliner (check `PipeliningOption` evolution quarterly).

**Dropped during verification (per rules):** a search-surfaced claim that a "Blaze compiler AMAC Interleaved Coroutine Prefetching pass" automatically applies AMAC — sourced only to a GitHub PR summary, not verified to a primary description of an automated pass; dropped rather than logged [SPECULATIVE→dropped]. Also dropped: precise LOC counts for Polly/Graphite (no reliable primary), and the exact GCC-SMS zero-loops figure was downgraded to single-source [ACADEMIC] rather than asserted as measured-by-us.

---

## 4. TOP-3

1. **P7C1-1 (validity/alias check split).** The full pass's true hard core is per-lane
   load-validity gating, which no shipped versioning utility emits and which cannot be
   routed around via predicated loads on x86. This changes what E-BDL's next rung
   builds and forbids the shortcut the "just if-convert it" intuition suggests.
   Falsifiable in half a day against the existing prototype.
2. **P7C1-3 (measured versioning budget) + P7C1-2 (always-version precedent).**
   Together they delete the profitability model from the critical path: checks cost
   ≤10% worst-case measured, GCC ships its riskiest loop transform with no cost model
   by versioning unconditionally. Rung +1 of the full pass is therefore a ~half-day
   increment, not a research item.
3. **P7C1-4 (engineering-cost calibration).** 3–6k LOC / 1–2 person-months, ordered
   versioning → validity → multi-BB → cost model, with the shipped-analog base rates
   (SMS firing on nothing; Polly/Graphite dying of integration) defining the two
   failure modes to design against: fire-rate and infrastructure accretion.

## 5. Honest summary bound

Everything new here is engineering-cost and architecture analysis at [ACADEMIC]/[MODEL]
grade, anchored to primary sources fetched this session; no new performance mechanism
was found and none was measured on our silicon. The performance ledger for BDL is
unchanged: 1.70× standalone batch on the chained kernel, 4.11–4.8× composed, ~6%
recoverable by shipped passes (D5C2-3). What this report adds is the priced path from
the E-BDL rung to a shippable full pass — and the identification that the campaign's
"needs a profitability model" blocker was the wrong worry; the load-validity hazard was
the right one.
