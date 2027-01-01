# E-BDL — BatchedDependentLoad LLVM pass prototype: first rung built and measured

**Phase 7 engineering agent:** E-BDL · **Date:** 2027-01-01 (session) · **Machine:** Apple M3, macOS 27.0.1, 16 GB, Apple clang 21.0.0 (clang-2100.3.34.2), load avg 4.8–5.1 during measurement (shared machine — named confound, see §5)
**Design sources:** `phase6/d5-compiler1.md` (HeapSiteSplit/BatchedDependentLoad successor design), `phase6/d5-compiler2.md` §1 (executed falsifier: no shipped pass recovers >6% of the 1.70x manual batch gap)
**Status:** [MEASURED] — the falsifier's open half ("can a pass be built?") is now answered for the simple case: yes, and it recovers ~100% of the manual gap on the test kernel.

---

## 1. What was built

A minimal LLVM **New-PM** pass, `BatchedDependentLoadPass` (C++, LLVM 18-era
APIs), in `phase7/raw/`:

| File | What |
|---|---|
| `e_bdl_pass.h` / `e_bdl_pass.cpp` | The pass. Plugin entry point included (`-load-pass-plugin`, pipeline element `bdl`). |
| `e_bdl_driver.cpp` | Minimal driver hosting the New-PM pipeline (the built tree ships no `opt` binary). |
| `e_bdl_build.sh` | Builds two ways (below). |
| `e_bdl_chase.c` / `e_bdl_chase.ll` | Standalone chase kernel (pass input). |
| `e_bdl_chase_naive.ll` | Canonicalized naive form (driver, `--no-bdl`). |
| `e_bdl_chase_bdl.ll` | Pass-transformed form (K=8). |
| `e_bdl_run.sh` | Measurement runner (campaign protocol). |
| `e_bdl_times.csv`, `e_bdl_times_rep2.csv`, `e_bdl_summary.csv` | Raw timings (7 reps × 2 sessions) and summary stats. |

**Build provenance (two independent links of the same pass source):**
1. **Driver statically linked against the built tree** `/Users/nikolassapalidis/p5build/psrc-build` (LLVM **18.0.0git**, the Polygeist build; static archives — no `opt` ships there, hence the driver, which runs `function(mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,instcombine)` → `BatchedDependentLoadPass(K)` → verifier).
2. **opt plugin dylib against `/opt/homebrew/opt/llvm@18`** (18.1.8 release), run with homebrew `opt -load-pass-plugin ... -passes='...,bdl'` — an independent confirmation that the transform is a genuine New-PM pass, not driver magic. Both links used the identical source.

API notes for later workers: this 18.0.0git tree has a reduced `IRReader.h`
(only `getLazyIRModule` — no `parseAssemblyFile`), `ValueMap` is
non-copyable/non-movable, and `BasicBlock::getInstList()` is private (use
`Instruction::insertInto`). Apple clang's `-O0 -S -emit-llvm` output is LLVM-21
syntax (`inbounds nuw`) that LLVM-18 tools cannot parse — emit the pass input
with llvm@18's clang.

## 2. The transform (simple case only, as scoped)

Target pattern (exactly the campaign's E2f chained probe minus the key-match
branch, so the inner body is straight-line):

```c
for (i = 0; i < NPROBES; i++) {        // outer loop, independent items
    int e = head[HASH(p[i])];          // pure start computation
    unsigned s = 0;
    while (e != -1) { s += val0[e]; e = nxt[e]; }   // x = A[x] load-fed chain
    out[i] = s;                        // per-item merge (store)
}
```

The pass detects the nest (inner loop = {header, body}, pointer/int induction
phi advanced by a load — the `x = A[x]` recurrence) and rewrites it into the
software-pipelined batch form at **K=8**:

- outer loop steps **8 items per group**; the start computation is cloned per
  lane (`i → i2+j`), so the 8 chain starts are independent loads in flight;
- the batch loop contains 8 fully-unrolled **predicated lane diamonds**:
  per lane, load cursor target → sentinel check → (use payload, advance
  cursor) — the "stage K cursors, then use" staging of the manual transform;
- backedge while **any lane** stepped (live-or test); lanes drain
  automatically (a dead lane's cursor is frozen at the sentinel);
- per-lane merge epilogue (`out[i2+j] = sum_j`), replicating the original
  merge with item index shifted;
- the **original nest is retained as a scalar tail loop** entered when fewer
  than K items remain — correct for any N, no divisibility assumption;
- state lives in SSA phis (registers), unlike the hand-written C reference
  which stages through stack arrays.

**Legality guards (all implemented; pass bails out cleanly otherwise):**
stronger than the mission's "no stores to A in the loop" — (a) **zero stores,
calls, volatile/atomic ops, or FP arithmetic anywhere in the inner loop**;
(b) start computation and merge restricted to pure code (merge stores
allowed); (c) **merge stores must be object-disjoint from every array the
loop or its start computation loads** (the transform reorders per-item chain
walks against per-item merge stores, so overlap would change results); (d)
outer loop must be single-header/latch with induction step +1 and an
invariant guard bound; LCSSA form required.

## 3. Correctness evidence

- LLVM module **verifier passes** on the transformed module (run in-pipeline).
- **Sink check**: all arms, all reps, both sessions → `sink=8384216`,
  identical (order-independent sum over `out[]`, per campaign convention).
- **Tail-path test**: same kernel with `NPROBES=1000003` (not divisible by 8,
  so the scalar tail loop executes) → naive 91.4 ms vs transformed 40.1 ms,
  **sinks identical (7994632)** — the O2-exit→tail rewiring is correct.
- **Guard negative tests**: injecting a store into the inner loop → rejected
  (`store/call/atomic in inner loop`); making the merge store target `nxt[]`
  → rejected (`merge store aliases an array loaded by the loop`). No
  transform applied in either case.
- **Codegen check**: the final `-O2` binary (Apple clang) retains the
  structure — 8 register-resident lane cursors, per-lane check/body diamonds
  (`ldrsw`+sentinel compare+branch per lane) — the optimizer did not
  re-scalarize the batching.

## 4. Measurement (campaign protocol)

Protocol: QoS clamp `QOS_CLASS_USER_INTERACTIVE` in-process (macOS has no
hard pinning — the campaign's named confound), build untimed, warm cache,
sink verified every rep, **7 reps**, arms interleaved with order rotated per
rep (D8 drift rule), one timed rep per process launch. Two independent
sessions (`main`, `rep2`) → 14 paired observations per arm. Median-of-reps
statistics; paired per-rep ratios to cancel the (large) session noise.

| arm | median ms (main) | median ms (rep2) | pooled median | paired speedup vs naive (median, IQR) |
|---|---|---|---|---|
| naive (-O2) | 180.1 | 173.4 | 176.8 | 1.00x |
| **bdl8 (pass, K=8)** | 85.3 | 103.6 | 92.4 | **1.90x** [1.50, 2.21] |
| manual8 (hand batch-8) | 103.4 | 113.9 | 110.7 | 1.53x [1.28, 1.92] |
| manual16 (campaign's manual form) | 86.4 | 84.4 | 85.4 | 1.91x [1.51, 2.35] |

Naive vs bdl8 Welch t ≈ 4.69 (n=14 each) → significant despite the noise.

## 5. Verdict against the campaign's thresholds

| Check | Threshold | Result |
|---|---|---|
| d5-compiler2 kill: shipped passes recover **<6%** of the manual 1.70x gap | ≥50% → novelty dead; <10% → gap confirmed | **The gap is real** (re-confirmed here: naive/`-O2` leaves ~1.9x on the table) — and **E-BDL closes it for the simple case: ~99.9% of the manual16 latency gap recovered** |
| Campaign manual target 1.70x (K=16, in-harness) | pass should approach it | pass at K=8 reaches **1.90x paired** on this kernel — statistically indistinguishable from the hand-written batch16 form here (paired bdl8/manual16 = 0.94x, IQR [0.86, 1.11]) |
| vs the hand transform **at equal K=8** | pass should at least match | pass is **1.13x faster** than manual8 (IQR [1.06, 1.48]) — SSA register cursors beat the C reference's stack-array staging |

[MEASURED] claims: all §4 numbers, §3 correctness results. The 1.70x/4.6x
campaign anchors are from d5-compiler2's session and are not re-measured
here; this kernel (no key-match branch) is structurally the probe_chain
while-loop with the same `e = nxt[e]` recurrence and same chain-length
distribution (POOL=2^21, NBUCK=2^18 → ~8 entries/bucket).

## 6. Honest scope — what this rung does NOT claim

1. **Simple case only.** Internal control flow in the inner body (the real
   probe's `if (key0[e]==k)`), multi-block inner loops, FP accumulators
   (reassociation legality), calls, volatile/atomics — all rejected, by
   design. The full d5-compiler1 design (profile oracle, cost model,
   guard synthesis, HeapSiteSplit composition) is untouched.
2. **Session noise is high** (load avg ~5, 11 users, per-rep swings up to
   8x on naive). Mitigations used: interleaved rotated arms, paired medians,
   two independent sessions, sink verification. Absolute milliseconds are
   NOT comparable across sessions (this session's naive median 176.8 ms vs
   d5-compiler2's 75.9 ms — different conditions); only same-session paired
   ratios are interpreted.
3. **One kernel, one shape, one machine.** Generalization (multi-nest
   functions, outer loops with side effects, non-constant bounds) is
   untested beyond the tail-path test. The K=8 choice follows the mission;
   the campaign's measured best was K=16 — the pass parameterizes K.
4. The pass returns `PreservedAnalyses::none()` and does not update
   LoopInfo/DomTree (driver re-verifies; fine for a prototype, not for a
   pipeline insertion point).
5. This is the **first rung**: it converts d5-compiler2's "nobody has built
   this" into "the first rung is built and recovers the measured manual gap
   on its target shape." Whether a productionized version generalizes to
   the key-check probe and real hash-join code remains open — that needs
   the guard-synthesis stage of the d5-compiler1 design (devirtualization-
   class branch predication), which is exactly what d5-compiler2 §6 priced
   as the follow-on enabler.

## 7. Queue recommendation

- Keep `BatchedDependentLoad` in the portfolio as the **only measured
  >1.2x single-pass compiler candidate** — now with a working prototype,
  not just a falsifier.
- Next rung (staged): (a) accept a single internal `if` in the body via
  select/predication for the key-match case; (b) cost-model gate (chain
  length ≥ K/2 heuristic) and profile hotness oracle; (c) re-measure on
  the exact E2f harness (with key check) under a quiet machine for a
  clean 1.70x-target comparison.

— E-BDL, Phase 7. Raw artifacts: `phase7/raw/e_bdl_*`. No git operations performed.
