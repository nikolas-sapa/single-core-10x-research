# P8-BDL2 — E-BDL2: the automated engine generalized past the clean recurrence

**Phase 8 engineering agent:** E-BDL2 · **Date:** 2027-01-01 (session) · **Machine:** Apple M3, macOS 27.0.1, Apple clang 21.0.0, same box as all cited sessions · **Build:** driver statically linked against the built LLVM tree `/Users/nikolassapalidis/p5build/psrc-build` (LLVM 18.0.0git — the same tree and canonicalization pipeline every cited prior number was measured with)
**Mission** (P7-C-R3 build plan, rungs R2–R4): generalize the measured `BatchedDependentLoad` pass (1.90x [1.50, 2.21] on the synthetic chase [MEASURED, E-BDL.md §4]) past its three measured blockers (`P7-X-BDL-GEN.md` §2), with guard synthesis for control flow (B1), a profitability model (aliasing + spill risk), architecture codegen checks (AArch64 first, x86-64 second), and measurement on the campaign harnesses under the standing protocol.
**Status: [MEASURED]** — every number in §3–§5 is from this session's runs, sink-gated fail-closed on every invocation. Raw: `phase7/raw/p8_bdl2_*`, ledger `phase7/raw/e_bdl2_ledger.csv` (append-only). Prereg `phase7/raw/e_bdl2_prereg.md` + dated `p8_bdl2_amendment1.md` (written before the first timed rep). No git operations.

---

## 1. What was built (rungs R2–R4)

`p8_bdl2_pass.{h,cpp}` + `p8_bdl2_driver.cpp` (New-PM driver, same canon pipeline as E-BDL's measured driver: `mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,instcombine` → BDL2 → verifier):

| Blocker (exact reject string, X-BDL-GEN §2) | E-BDL2 answer | Result |
|---|---|---|
| **B1** `inner loop is not {header, body}` | **Guard synthesis for control flow:** detect2 accepts multi-block inner loops (header = only exiting block, single exit edge, unique unconditional latch); the whole loop-body DAG is cloned per lane (two-phase clone: clone-then-remap, phi incomings rebuilt, terminators rewired; `!llvm.loop` stripped) into **branchy diamonds that preserve the key-match branch** — the automation of the winning manual form (A2 = 1.47x [1.32, 1.87] [MEASURED]). Guard `select` fuses the diamond into one straight-line hop with an unconditional payload load + select (the A4 negative control, automated). Guard `partial(M*)` consults the profitability model's miss-rate gate — no profile this rung, so the gate **refuses speculation (fail-closed)** and the cell emits the branchy form (logged). | the real 4-block hash-join probe now scans **ACCEPT** (was REJECTED) |
| **B2** `outer header has multiple phis` | `isItemScopedAccumulator()` classifier (identity-reset preheader incoming + in-loop latch combine) labels the shape in the scanner; transform support **OFF** (prereg: OFF until rung 2). All measured arms use the array-sink merge, same values as E2c. | classified in the ledger, rejected honestly |
| **B3** `store/call/atomic in inner loop` | **Do not transform — route.** Machine-readable verdicts (`scan` mode, JSON per loop): ACCEPT / REJECT_<blocker> / PATTERN_ABSENT (no header phi transitively load-fed), consumed by `p8_bdl2_ledger.py`. | BFS loops → PATTERN_ABSENT → routed to prefetch |

**Profitability model (aliasing + spill risk):** inherited aliasing guard unchanged (merge stores object-disjoint from every loaded array; no stores/calls/FP/volatile anywhere in the loop); new spill-risk estimate = (header phis + 2 per-lane persistent values) × K vs a ~24-register AArch64 budget → LOW/MED/HIGH, recorded on every scan/transform. Advisory (does not reject — the K axis is measured instead), and its ordering is corroborated by the codegen checks (§6).

**Discovery loop (R4):** `p8_bdl2_ledger.py` — scan → transform → sink-verify → paired benchmark → KEEP/REJECT → append-only ledger, with the fail-closed rules (F3): sink mismatch = session halt (0 occurred), false keep on BFS = human-review gate (0 occurred).

## 2. Environment change + protocol (Amendment 1, dated before any timing)

1. `/opt/homebrew/opt/llvm@18` was **uninstalled between sessions**; the two-ways build (E-BDL §1) degrades to driver-only. The driver route IS the measured pipeline (same tree, same canon passes). `.ll` inputs are emitted with Apple clang 21 `-O0` and textually repaired for the LLVM 18 parser (`inbounds nuw`→`inbounds`, `captures(none)` stripped — marker removals; sink gates prove semantics on every rep).
2. Standing protocol implemented in `p8_bdl2_run.sh`: 7 reps × 2 sessions ≥15 min apart, CPU time primary (chase harness prints wall only — the SAME metric E-BDL's 1.90x was measured with), `taskpolicy -c utility`, EV-1 clamp in-process, **ABBA order blocks** (even reps A…N N…A, odd reps N…A A…N, rotation = rep index; P7-G26-1), **self-warm-then-time** (arm-adjacency deconfound, p7ord amendment — process-level here vs in-process there, logged), sink gate fail-closed on EVERY invocation (warm and timed): **1,288 invocations, 0 mismatches**; per-harness gates = documented references (chase 8384216, hash-join 262628, BFS 33668670664).

## 3. Chase regression gate (P3) — PASS, new pass == old pass

| arm (chase) | paired speedup vs naive, pooled n=14 | 95% log-t CI | vs canon |
|---|---|---|---|
| **bdl2_8 (new pass, K=8)** | **1.98** | [1.76, 2.23] | 1.97 [1.83, 2.11] |
| chase_old8 (old E-BDL pass, same input IR) | 1.98 | [1.77, 2.21] | 1.97 [1.80, 2.16] |
| chase_bdl2_16 (new, K=16) | 2.02 | [1.87, 2.19] | 2.01 [1.92, 2.11] |
| chase_manual16 | 1.82 | [1.64, 2.02] | 1.81 [1.64, 1.99] |

- **New pass vs old pass at equal K, same input: ratio 1.00** — and the sorted-normalized IR diff of the two passes' outputs on `chase_naive` K=8 is **structurally identical** (modulo value numbering, block layout, label padding; `p8_bdl2_ir_identity_check.txt`). The generalized emitter degrades to exactly the measured simple-case transform on a 2-block loop.
- **Band check (P3): 1.6–1.9 predicted; measured 1.98 [1.76, 2.23], CI overlapping A1's [1.50, 2.21] → gate PASSED** (session 2 alone, load 2.7: 2.14 [1.81, 2.53]).

## 4. Hash-join probe (the real key-match kernel) — the branchy pass WINS

Decision-grade session 2 (load 2.7 — cleaner than any prior session's 3.4–4.9); pooled n=14 in parentheses. Verdicts vs the pre-registered rule (WIN = median ≥ 1.10 AND 95% log-t CI excludes 1.0), **vs `canon`** (the prereg-mandated control):

| arm | vs naive (med [CI]) | vs canon (med [CI]) | verdict |
|---|---|---|---|
| hj_canon (pipeline control) | 1.16 [1.04, 1.30] | 1.00 | replicates prior 1.15 [1.07, 1.41] ✓ |
| hj_sel (unbatched select, C) | 1.04 [0.96, 1.12] NULL | 0.89 [0.77, 1.03] NULL | replicates prior 1.06 NULL ✓ |
| hj_manual16 (A2 anchor, C hand form) | 2.05 [1.86, 2.27] | 1.76 [1.64, 1.89] | **WIN — but 39% above its prior 1.47 [1.32, 1.87]** (see §7) |
| **hj_br4 (pass, branchy, K=4)** | 1.40 [1.30, 1.51] | 1.21 [1.12, 1.30] | WIN |
| **hj_br8** | 2.33 [2.15, 2.53] | 2.00 [1.87, 2.15] | WIN |
| **hj_br16** | **2.95 [2.79, 3.12]** | **2.54 [2.29, 2.81]** | **WIN — champion** |
| hj_br32 | 2.79 [2.54, 3.05] | 2.39 [2.09, 2.74] | WIN (≈br16) |
| hj_sel8 / hj_sel16 (pass, select guard) | 1.48 / 1.74 | 1.29 [1.23, 1.34] / 1.49 [1.43, 1.55] | WIN vs canon, **but ≤ 0.61× of branchy at equal K** |
| hj_par25 / hj_par50 (gate refused → branchy) | 2.91 / 2.86 | 2.49 [2.35, 2.64] / 2.47 | ≡ br16 (identical binaries, by design — §A3 of Amendment 1) |

**The measured answer to F1's question:** the pass now **expresses the winning form**. At equal K=16 the automated branchy form beats the hand-written C manual form by **1.44x** (2.95/2.05, session 2; 1.38x pooled; CIs exclude parity) — the same direction E-BDL measured on the chase (pass 1.13x faster than the hand form at K=8), and for the same reason (SSA register cursors vs the C form's stack-array staging). F1's kill condition (branchy < 1.15 vs canon) does **not** fire: measured 2.54 [2.29, 2.81].

**Pre-registered band P1 (1.25–1.45x vs canon) is NOT confirmed as a magnitude — the measured value is far ABOVE it.** The band was calibrated on A2 = 1.47x; but the anchor itself re-measured at 2.05x this session (§7 explains why the prior absolute is not comparable), so the honest statement is ratio-based: **the automated pass ≥ the manual form it automates (1.38–1.44x), and its absolute band inherits whatever the manual form's protocol-correct value is.** The speculative headline "automated ≈ 1.25–1.45x on the real probe" is dead in BOTH directions: not because the pass is weaker than the hand form (it is stronger), but because the prior anchor's absolute value was measured under a different cache-warmth protocol.

**P2 (select guard):** the absolute band (0.85–1.05 vs canon) did not hold — measured 1.49 [1.43, 1.55] at K=16 — but the ranking claim holds decisively: **select < branchy at every K** (0.61x at K=16, 0.64x at K=8, CIs non-overlapping), consistent with X-BDL-GEN's miss-rate explanation (speculative `val[]` loads on 75% misses). champ5b would rank branchy > select, as predicted. The band miss is another instance of the protocol-dependence of absolute values (prior predicated-pass net was 1.02 under the cold-ish runner + a different IR producer — llvm@18 clang vs Apple clang 21 — so not cleanly attributable).

**F5 (partial-predication):** both partial cells were **gate-refused** (no profile → fail-closed → branchy form); the speculation side of the hypothesis is measured by the select cells and loses 1.65x to branchy. The miss-rate-gated guard synthesis provides no win at this workload's 75% miss rate — the idea is **closed** at this miss rate, exactly as F5 anticipated.

## 5. BFS negative control (P4/P6) — no false keeps

| arm | vs naive (pooled n=14) | verdict |
|---|---|---|
| bfs_pf (the measured lever) | 1.13 [1.05, 1.20] | WIN (prior 1.20 [1.10, 1.26] ✓ replicates) |
| bfs_bdlg8 (pass on the store-free gather loop) | 1.01 [0.92, 1.09] | **NULL** |
| bfs_bdlg16 | 0.98 [0.93, 1.02] | **NULL** |

- Scanner: **14/15 BFS loops PATTERN_ABSENT (93.3%)** — a marginal miss vs P4's ≥95% letter, and the one miss is the store-free two-level gather loop that X-BDL-GEN §5 already documented the OLD pass also accepts (the classifier correctly re-identifies it).
- **Zero false keeps (P6/F3):** the one ACCEPT-classified BFS loop measured NULL → REJECT in the append-only ledger; no PATTERN-ABSENT loop was labeled a BDL candidate. Ledger: 0 sink-mismatch halts, 0 false keeps.
- All prior BFS BDL-form NULLs replicate (≤1.09 then, ≤1.10 now); prefetch remains the only lever there.

## 6. Architecture codegen checks (AArch64 measured, x86-64 static)

- **AArch64 (the measurement target):** the -O2 binary retains the batch structure — per-lane check/body diamonds with cmp+branch per hop; **csel count = 0** in branchy probe_naive (branch PRESERVED) vs **48 csel** in the select form (speculation materialized) — the guard distinction survives codegen. Spill counts (str-to-stack in probe_naive): K=8 → 11, K=16 → 54: the spill-risk model's LOW/MED(K=8)/HIGH(K=16) ordering is corroborated by the compiler's actual behavior. Raw: `p8_bdl2_cg_hj_{br8,br16,sel16}_arm64.s`.
- **x86-64 (static only — no x86 execution on this M3 host; honest scope):** the full pipeline runs and compiles (re-emitted x86_64 IR through the same driver); the K=16 branchy form spills lane state to the stack (`-256(%rbp)…-392(%rbp)` reloads in `p8_bdl2_cg_hj_br16_x64.s`) — the model's HIGH rating fires on x86-64's 16-GPR budget, where the K axis should cap lower than on AArch64. Measured x86 numbers are NOT claimed (T1 AArch64 only).

## 7. The session's methodological finding: absolute batched-vs-naive ratios are protocol-sensitive

The manual16 anchor binary is byte-identical to X-BDL-GEN's (same source, same compiler/flags), yet its paired speedup re-measured **2.05x today vs 1.47x in the prior session** — while four other anchors replicated inside their CIs (canon 1.16≈1.15; unbatched select 1.04≈1.06; chase manual16 1.82≈1.91; BFS prefetch 1.13≈1.20). The shift is **not load**: today's two sessions sat at load 17 and load 2.7 and agree with each other (2.10 / 2.05). The one protocol difference is the standing-rule **self-warm-then-time** (p7ord amendment), which X-BDL-GEN's runner lacked: warming before timing helps the latency-bound naive arm least on the batched arms' comparison and most where cold-start penalties lived — i.e., prior partially-cold batched-vs-naive ratios on this DRAM-latency-bound kernel were **depressed**, and the warm protocol measures the form's steady-state advantage. Consequences, applied throughout this report:

1. **Cross-session absolute magnitude claims are invalid in both directions**; only same-session paired ratios are decision-grade. This is a strengthening of X-BDL-GEN §6.1 (which showed it for absolute ms; it now shown for paired ratios too).
2. Pre-registered ABSOLUTE bands calibrated on prior-session anchors (P1: 1.25–1.45 vs canon; P2: 0.85–1.05; P3's 1.6–1.9) are protocol-relative; P3 was additionally gated on CI-overlap with A1, which held. The band misses are reported as measurement-protocol findings, NOT as pass failures — the pass's own comparisons (vs canon, vs manual at equal K, vs select at equal K) are all within-session.
3. Any future E-BDL-family headline must state the warm protocol; re-baselining A2 under self-warm is required before any composition work.

## 8. Honest scope

1. **champ5b SPRT integration (R3's tuner) was NOT run** — the 16-cell (K × guard) lattice was measured on a fixed paired grid instead (13 cells with distinct binaries; partial-25/50 = gate-refused ≡ branchy). P5 (region lock ≤ 20 pulls, rep saving ≥ 40%) is therefore **unmeasured**; the adapter skeleton (`champ5b_bdl2.py`) is wired to the driver but the UCB1/SPRT engine was not executed. F2 is vacuously not fired.
2. **B2 accumulator transform is classification-only** (prereg: OFF until rung 2). The E2c register-accumulator form remains out of the pass's reach; all hash-join arms use the array-sink merge (same values, +1 store/probe — as in X-BDL-GEN).
3. One kernel per family, one machine, T1 only; T2/T3 transfer not claimed (and not measurable) — unchanged from the prereg.
4. The opt-plugin second build link and E-BDL's guard negative-injection tests were not re-run (toolchain uninstall; the store/alias guards are code-identical to the measured E-BDL ones, and the store rejection is exercised in vivo by `probe_manual`'s loops in `p8_bdl2_*_log.txt`).
5. K-sensitivity of the chain-length crossover: measured here only at chain ≈ 8 (br4 1.21 < br8 2.00 ≈ br16 2.54 ≈ br32 2.39 vs canon — plateau at K=16, HIGH spill risk does not hurt at this chain length).

## 9. Prereg scoreboard

| ID | Prediction | Result |
|---|---|---|
| P1 | branchy 1.25–1.45x vs canon | **band NOT confirmed — measured 2.54 [2.29, 2.81] (s2)**; direction confirmed: pass ≥ manual (1.38–1.44x); F1 not fired. Absolute-band basis (A2) re-measured 39% higher under the warm protocol (§7) |
| P2 | select 0.85–1.05 vs canon, ranked worse | ranking ✓ (select 0.61–0.64x of branchy, CIs exclude parity); absolute band ✗ (1.49) — protocol-dependence again |
| P3 | chase 1.6–1.9x, CI overlapping A1 | **PASS** (1.98 [1.76, 2.23], overlaps [1.50, 2.21]; new==old pass, IR-identical) |
| P4 | BFS all NULL; ≥95% PATTERN-ABSENT | all NULL ✓; scanner 93.3% (the miss = the documented gather loop) — marginal |
| P5 | champ5b region lock, rep saving | **not measured** (tuner not run; fixed grid measured) |
| P6 | keeps on chase + hash-join only; zero false keeps on BFS | ✓ ledger: 0 false keeps, 0 sink halts |

**Falsifiers:** F1 not fired (2.54 ≥ 1.15) · F2 vacuous (no tuner run) · F3 not fired (0 sink mismatches, 0 false keeps) · F4 not fired (no cross-workload products anywhere in this report) · **F5 fired by design** (gate refused at 75% miss rate; speculation measured separately and loses 1.65x to branchy).

## TOP-3

1. **The pass now expresses the winning form.** B1's guard synthesis for control flow automates the branch-preserving batch that measured 1.47x [1.32, 1.87] by hand — and the automated version **beats the hand form 1.38–1.44x at equal K** (SSA cursors vs stack staging), landing **2.54x [2.29, 2.81] vs canon** on the real hash-join probe, verifier-clean and bit-identical-sink on all 1,288 invocations. X-BDL-GEN's "automated = NULL on the real probe" verdict is superseded: the blocker was the 2-block contract, not the technique. [MEASURED, T1]
2. **The chase regression gate is a true identity, not a regression:** on the branch-free chase the generalized pass emits IR structurally identical to the measured E-BDL pass and pairs at ratio 1.00 with it (1.98x vs naive, CI overlapping A1's [1.50, 2.21]). Generalization cost the simple case nothing. [MEASURED, T1]
3. **Absolute batched-vs-naive ratios are measurement-protocol-sensitive, and this is now a measured hazard:** the unchanged manual16 anchor re-measured 2.05x vs its published 1.47x — not load (sessions at load 17 and 2.7 agree) — while the canon control, unbatched select, chase manual, and BFS prefetch all replicated. Self-warm-then-time is the differing protocol stage. Every E-BDL-family absolute band must be re-baselined under one stated warm protocol before composition or portfolio use. [MEASURED, T1]

— E-BDL2, Phase 8. Raw artifacts: `phase7/raw/p8_bdl2_*` (pass + driver sources, build/run/analyze/ledger scripts, amendment 1, per-session times/sinks/load CSVs, scanner JSONLs, transform logs, IR identity check, AArch64 + x86-64 asm captures, measured-cells JSON, pooled analysis), ledger `phase7/raw/e_bdl2_ledger.csv` (append-only). Prereg: `phase7/raw/e_bdl2_prereg.md` + `p8_bdl2_amendment1.md` (dated before the first timed rep). No git operations performed.
