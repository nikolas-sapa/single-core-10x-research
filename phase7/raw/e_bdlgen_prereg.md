# E-BDL-GEN — PRE-REGISTRATION (stated before any measurement)

**Runner:** E-BDL generalization falsifier (Phase 7). **Mission:** test whether the
E-BDL `BatchedDependentLoad` pass (or its manual form at K=8/16), which measured
**1.90x [1.50, 2.21]** on the synthetic straight-line chase kernel
(phase7/reports/E-BDL.md), transfers to the campaign's REAL kernels:
**(a)** the hash-join probe WITH the key-match branch
(experiments/benchmarks/hashjoin_variants.c `probe_one`, the E2c workload) and
**(b)** level-synchronous BFS frontier expansion
(experiments/benchmarks/e2d_sweeps.c S3).

This file is written BEFORE the harness is built and before any timing number
exists. It fixes the decision rule so the verdict cannot be fitted post hoc.

## Hypotheses (fixed before measurement)

- **H1 (hash-join):** the real probe's inner loop contains the key-match
  branch (`if (key[e]==k) s += val[e]`), which the pass's simple case rejects.
  PREDICTION: after the driver's canonicalization pipeline
  (mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,instcombine) the branch
  may be if-converted to a `select`, making the body straight-line; whether
  simplifycfg does this in practice is AN OPEN QUESTION this experiment answers
  (it is the pass's first contact with an internal branch). If accepted, BDL
  speedup vs naive should be BELOW the synthetic 1.90x because the key check
  adds a second load (key[]) and a predicated payload load per hop — more work
  per chain step, same chain parallelism.
- **H2 (BFS):** the frontier-expansion inner loop has (i) STORES
  (`dist[u]=level`, `nxtq[nn++]=u`), (ii) an internal branch, and (iii) NO
  load-fed address recurrence — the neighbor address `col[j]` is derived from
  the induction variable, not from a previous load. The BDL pattern
  (x = A[x] chain pipelining) is structurally ABSENT. PREDICTION: the pass
  rejects every BFS loop; no manual BDL-style transform of the chain kind
  applies. The honest adaptation is a batch-gather (stage K frontier vertices'
  row[] entries, or gather dist[] loads before applying), whose win should be
  SMALL vs the existing prefetch lever (e2d_sweeps already measured
  prefetch > batching on this kernel shape).

## Arms (fixed before measurement)

Hash-join (e_bdlgen_hashjoin.c; NBUCK=2^18, POOL=2^21, NPROBES=2^20, 25% hit
design, exactly E2c's data): six arms —
1. `naive` — E2c code, probe inlined into the probe loop (the pass's input
   shape; inlining is semantics-preserving and is what -O2 does anyway),
   built directly from C with Apple clang -O2 (campaign reference);
2. `canon8` — SAME source, emitted to .ll with llvm@18 clang -O0, run through
   the E-BDL driver with `--no-bdl` (canonicalization-only control), built
   with Apple clang -O2 — isolates the pass's effect from the pipeline's;
3. `bdl8` — same .ll through the driver with BatchedDependentLoad(K=8);
4. `bdl16` — same with K=16;
5. `manual8` / 6. `manual16` — hand-written E2c batch form (issue-then-use),
   built from C with Apple clang -O2.

BFS (e_bdlgen_bfs.c; NV=2^18, DEG=4, exactly e2d_sweeps S3's graph): arms —
1. `naive` — the e2d_sweeps frontier expansion as shipped;
2. `pf` — the e2d_sweeps prefetch variant (existing lever, reference);
3. `batch8` / 4. `batch16` — batch the frontier K vertices at a time, staging
   the K `row[]` boundary loads before processing (the closest legal BDL-style
   manual transform; frontier order and all stores are preserved, so dist[],
   the frontier, and the accumulator are bit-identical to naive);
5. `gather8` / 6. `gather16` — two-pass batch-gather: pass 1 gathers
   `dist[col[q]]` values across the K vertices' edges (exposes MLP on the
   random loads), pass 2 re-checks `dist[u]` and applies updates in the exact
   naive order (re-check preserves exact semantics against intra-batch
   duplicates).
The pass is ALSO run on the BFS .ll; expected result: every loop rejected
(reject reasons captured verbatim with EBDL_VERBOSE=1).

## Correctness gates (fail-closed; a rep with a wrong sink is DISCARDED and the
## arm's whole run is invalidated, not silently accepted)

- Hash-join: all six arms must print the SAME `sink=` (the sum over per-probe
  matches; unsigned addition is associative so it is order-independent).
- BFS: all arms must print the SAME `sink=` (sum of discovered vertex ids
  plus the checksum of dist[]; both are order-independent — every vertex is
  discovered exactly once at a deterministic level, and the batch/`gather`
  variants preserve the naive frontier order by construction).
- Driver-side: LLVM verifier runs in-pipeline on every transformed module.

## Protocol (campaign conventions: phase5/x3_pinned_rerun.md, D8 rotation,
## EV-1 clamp; system-directive additions noted)

- **Primary metric: CPU time** (`CLOCK_PROCESS_CPUTIME_ID`, ms) — system
  directive for this campaign stage; wall time recorded as secondary
  (the machine is shared: load expected ~3-7).
- QoS clamp `QOS_CLASS_USER_INTERACTIVE` in-process (EV-1).
- The whole run executes under `taskpolicy -c utility` (system directive).
- 7 reps per arm per session; arms interleaved, order rotated per rep (D8
  rule); ONE timed rep per process launch (table/graph build untimed outside
  the timed region; timers bracket only the probe/expand loop).
- **Two independent sessions** (`main`, `rep2`), ≥15 min apart. 14 paired
  observations per arm pair total.
- Statistics: per-rep PAIRED ratios within a session and rep index; median
  and IQR over the 14 paired ratios; Welch t on log-ratios for significance.
  Absolute ms are never compared across sessions (E-BDL §5 lesson).

## Decision rules (fixed before measurement)

For each real kernel K and each batch arm A vs the naive reference (primary:
`naive`; secondary: `canon8`):

- **WIN** iff median paired ratio ≥ 1.10 AND the 95% t-CI on log-ratios
  excludes 1.0.
- **NULL** iff the CI includes 1.0, or the median is in (0.95, 1.10).
- **REGRESSION** iff median ≤ 0.95 AND the CI excludes 1.0.
- **PASS-APPLIES** is a separate binary fact from the driver log (transformed
  nest emitted or not, with reject reasons if not).
- Generalization verdict (vs the synthetic 1.90x [1.50, 2.21]):
  - **GENERALIZES** iff BDL (pass or manual at the same K) WINS on a real
    kernel with median ≥ 1.50;
  - **TRANSFERS-PARTIAL** iff it WINS with median in [1.10, 1.50);
  - **DOES-NOT-TRANSFER** iff no batch arm WINS on that kernel;
  - **PASS-BLOCKED** iff the pass rejects the kernel's nest but a manual form
    WINS (automation gap, transform value real);
  - **PATTERN-ABSENT** iff the pass rejects and no manual form WINS (the
    load-fed-recurrence pattern does not exist in the kernel — the strongest
    form of "fails to apply").

— E-BDL-GEN, Phase 7. Raw artifacts will land in phase7/raw/e_bdlgen_*.
No measurement performed as of this file's writing.

## Amendment 1 (still before any measurement)

Added a hash-join arm `sel`: identical to `naive` except the key-match branch
is written as a source-level select (`s += (key[e]==k) ? val[e] : 0`). This
probes the predication-enabler hypothesis (d5-compiler1 guard synthesis)
directly: if the pass rejects `naive` because of the internal branch but
accepts `sel`, the blocker is exactly the branch and the fix is predication.
Hash-join arm list becomes: naive, sel, manual8, manual16 (C builds) +
canon8, canon8sel, bdl8, bdl16, bdl8sel, bdl16sel (.ll builds). Sink rule
unchanged (all arms must print the same sink). No other rule changes.

## Amendment 2 (still before any measurement; bring-up finding, no timing run
## has happened)

Two additional pass-blockers were discovered while bringing up the .ll
pipeline, both recorded as findings and worked around so the pass gets its
best shot at the real probe:

1. **Accumulator merge rejected.** E2c's `s1 += probe(...)` register
   accumulator creates a second outer-header phi (`outer header has multiple
   phis`). The synthetic kernel's array-sink merge (`out[i] = s`) is the only
   merge form the pass accepts. Workaround applied: all hash-join arms use
   the array-sink merge (identical computed values; +1 store/probe, uniform
   across arms). REPORTED as pass limitation L1.
2. **IR-level hand predication required.** Neither the if-form nor the
   source-select form survives to a 2-block inner loop (clang -O0 lowers
   `?:` to a branch; SimplifyCFG will not speculate the `val[e]` load
   because `e`'s range is unprovable). Workaround: `e_bdlgen_pred.py`
   hand-predicates the canonical IR (unconditional `val[e]` load + select)
   — the d5-compiler1 guard-synthesis stage, done by hand. The pass's
   arms on this form are `bdlp8` / `bdlp16`; their no-pass control is
   `canonp`. REPORTED as pass limitation L2 (guard synthesis missing).
   Semantics note: the unconditional `val[e]` load is exact on this workload
   (all chain indices are valid POOL entries); enforced by the sink gate.

Final hash-join arm list: naive, sel, manual8, manual16 (C) +
canonp (hand-predicated, no pass), bdlp8, bdlp16 (hand-predicated + pass) +
canon8 (canonicalization-only control). Pass rejected on naive/sel forms —
recorded from the driver log, no timing arms needed for them on .ll.
