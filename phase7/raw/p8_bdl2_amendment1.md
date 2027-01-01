# E-BDL2 — PREREG AMENDMENT 1 (dated before the first timed rep of this session)

**Date:** 2027-01-01, session E-BDL2 (Phase 8). This amendment is written BEFORE
the first timed rep of the E-BDL2 measurement. Nothing in it changes the
decision rules, lattice, bands, or falsification criteria of
`phase7/raw/e_bdl2_prereg.md` (which remain binding); it records environment
changes and protocol conformance items found during bring-up.

## A1 — Toolchain change (environment, not choice)

`/opt/homebrew/opt/llvm@18` (18.1.8) — the second proven build link of E-BDL §1
(opt-plugin against homebrew LLVM) — was **uninstalled between sessions**;
only homebrew llvm 23.1.8 remains. Consequences:

1. The pass build is **driver-only this session** (route 1: statically linked
   against the built tree `/Users/nikolassapalidis/p5build/psrc-build`, LLVM
   18.0.0git — the SAME tree and canonicalization pipeline every cited
   number was measured with). The independent opt-plugin validation is not
   rerun; the in-pipeline LLVM verifier runs on every transformed module as
   before.
2. `.ll` inputs are emitted with **Apple clang 21** (`-O0 -emit-llvm`) and
   textually repaired for the LLVM 18 parser: `inbounds nuw` → `inbounds`
   (GEP flags) and stripping ` captures(none)` (intrinsic declarations).
   Both repairs are marker removals that do not change semantics of any
   instruction in these kernels; every timed rep is sink-gated fail-closed
   regardless (the sink values are bit-identical to the documented
   references: chase 8384216, hash-join 262628, BFS 33668670664).

## A2 — Standing protocol conformance (P7-G26-1 / p7ord amendments)

The runner (`p8_bdl2_run.sh`) implements:

1. **ABBA order blocks** (P7-G26-1): even reps emit forward+reversed
   (A B C C B A, generalized to N arms), odd reps reversed+forward
   (C B A A B C), rotation offset = rep index (D8 retained). Linear drift
   cancels per block. Paired unit = per-rep mean of the block's TWO timed
   invocations per arm, on log CPU ms; n = 7 reps × 2 sessions = 14.
2. **Arm-adjacency deconfound** (p7ord Amendment): **self-warm-then-time** —
   every timed invocation is preceded by ONE untimed invocation of the SAME
   arm. Implementation is process-level (two launches), not in-process as in
   p7ord; the table build inside each launch re-warms the working set, and
   the sink gate covers BOTH invocations. Logged as a known difference.
3. **Load confound, named:** at analysis bring-up the box load average is
   93–103 (13 users) versus 3.4–4.9 in E-BDL-GEN. All absolute ms are
   inflated (naive hash-join ~560–710 ms vs 91–141 ms in X-BDL-GEN). CPU
   time is primary and all verdicts are same-session paired ratios, but
   memory-system contention inflates the batched form's advantage: any
   result OUTSIDE its pre-registered band will be treated as
   load-contaminated, and a confirm block will be run when load permits.

## A3 — Lattice cells measured this session

- Guard `select` is emitted structurally (fused hop, unconditional payload
  load + select) — the A4 negative control, automated.
- Guard `partial25`/`partial50` cells: the profitability model's miss-rate
  gate **refuses speculation** (no profile data this rung — fail-closed);
  both cells emit the branchy form. The ledger records `gate-refused` for
  both. The speculation side of the miss-rate-gate hypothesis is measured
  by the `select` cells (same speculation, no gate). F5 is evaluated on
  that evidence.
- BFS: one ACCEPT-classified loop (the store-free two-level gather of the
  `bfs_gather` arm — the same loop X-BDL-GEN §5 measured the OLD pass
  applying to). It is measured (K=8, K=16) and must NULL (P4/P6); a KEEP
  would be a false keep (F3 human-review gate).

## A4 — Cross-checks added

- `chase_old8`: the OLD E-BDL pass (existing `e_bdl_driver` binary) on the
  same input IR as the new pass, K=8 — the P3 regression gate reads it
  directly (new pass vs old pass, same input).
- IR-level check: normalized (renumbered) new-pass chase output is compared
  with the old pass output for structural identity.

No other changes. — E-BDL2, Phase 8.
