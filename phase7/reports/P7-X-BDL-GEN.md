# P7-BDL-GEN — E-BDL generalization falsifier: the BatchedDependentLoad pass (and its manual form) on REAL kernels

**Phase 7 engineering agent:** E-BDL-GEN · **Date:** 2027-01-01 (session) · **Machine:** Apple M3, macOS 27.0.1, 16 GB, Apple clang 21.0.0, load avg 3.4–4.9 during measurement (shared machine, ~9–10 users — named confound, same as E-BDL §5)
**Mission:** the E-BDL pass measured **1.90x [1.50, 2.21]** on the synthetic straight-line chase (phase7/reports/E-BDL.md). Test GENERALIZATION: apply the pass (or its manual form at K=8/16) to (a) the **hash-join probe WITH key-match branch** (`experiments/benchmarks/hashjoin_variants.c` workload) and (b) **BFS frontier expansion** (`experiments/benchmarks/e2d_sweeps.c` S3 workload), preserving exact semantics, and report where it wins, where it fails to apply, and the honest band vs the synthetic 1.90x.
**Status:** [MEASURED] — every number below is from this session's runs; all raw artifacts in `phase7/raw/e_bdlgen_*`, harnesses in `experiments/benchmarks/e_bdlgen_*`.

---

## 1. Pre-registration

`phase7/raw/e_bdlgen_prereg.md` was written **before any measurement**, with fixed arms, fixed
decision rules (WIN = median paired ratio ≥1.10 AND 95% log-t CI excluding 1.0; NULL otherwise;
PATTERN-ABSENT / PASS-BLOCKED labels defined), fail-closed sink gates, and two dated amendment
blocks (Amendments 1–2) covering arms added and pass-blockers found during bring-up — also all
before the first timed rep. Statistics: 7 reps × 2 sessions (`main`, `rep2`, ~15 min apart) =
14 paired observations per arm pair; CPU time (`CLOCK_PROCESS_CPUTIME_ID`) primary, wall
secondary; run under `taskpolicy -c utility`; EV-1 QoS clamp in-process; D8 rotation (arm order
rotated per rep); one timed rep per process launch; **every one of the 224 timed reps passed the
per-harness sink gate** (hash: `262628`; BFS: `33668670664` — bit-identical across ALL arms,
including every pass-transformed binary).

## 2. Where the pass fails to apply — three blockers found, one workaround that works

The pass's simple-case contract (2-block inner loop, zero stores, straight-line body) meets the
real kernels as follows (driver log: `e_bdlgen_bdl_log_{hashjoin,bfs}.txt`):

| kernel / form | pass verdict | blocker |
|---|---|---|
| hash-join probe, as written (`if (key[e]==k) s += val[e]`) | **REJECTED** | `inner loop is not {header, body}` — the key-match branch makes a 4-block loop |
| hash-join probe, source-level select (`s += (key[e]==k) ? val[e] : 0`) | **REJECTED** | same — clang -O0 lowers `?:` to a branch, and SimplifyCFG will not speculate the `val[e]` load (`e`'s range unprovable) |
| hash-join probe, **hand-predicated IR** (`e_bdlgen_pred.py`: unconditional `val[e]` load + select, body/latch fused) | **APPLIED** (K=8 and K=16, verifier clean) | — the d5-compiler1 "guard synthesis" stage, done by hand |
| hash-join probe, register accumulator (`s1 += probe(...)`, E2c's actual form) | **REJECTED** | `outer header has multiple phis` — only the array-sink merge (`out[i] = s`) is accepted (limitation **L1**; all arms below use the array-sink form, same values) |
| BFS frontier expansion (naive / prefetch / batch variants) | **REJECTED** (every loop) | stores in the inner loop (`dist[u]`, `nxtq[]`) + no load-fed recurrence |
| BFS, batch-gather arm's pure gather loop (`(void)dist[col[q]]`) | **APPLIED** (K=8, K=16, verifier clean) | — see §5: the pass's pattern is broader than `x = A[x]`; it auto-batched a **two-level dependent-load gather** (`col[] → dist[]`) when the loop is store-free |

So the pass is **structurally blocked on the real hash-join code as shipped** and blocked on BFS
in its original form. The one legitimate route to the real probe — predication — was force-built
by hand and measured (arms `canonp`, `bdlp8`, `bdlp16`).

## 3. Measured results (14 paired observations each; CPU time; sink-gated)

**Hash-join probe (real, key check, 2^20 probes, 25% hits, chain ~8):**

| arm | what it is | speedup vs naive (median, IQR) | 95% log-t CI | verdict (prereg rule) |
|---|---|---|---|---|
| `hj_naive` | E2c code, probe inlined (pass input shape), Apple -O2 | 1.00 | — | reference |
| `hj_sel` | same, source-level select form | 1.06 | [0.95, 1.33] | **NULL** — the production compiler does not win from the select form alone |
| `hj_manual8` | hand issue/use batch, K=8 | **1.37** | [1.19, 1.73] | **WIN** |
| `hj_manual16` | hand issue/use batch, K=16 | **1.47** | [1.32, 1.87] | **WIN** |
| `hj_canon` | driver canonicalization only (control) | 1.15 | [1.07, 1.41] | pipeline control, not a pass effect |
| `hj_canonp` | hand-predicated, no pass | 0.49 | [0.46, 0.62] | predication alone **halves** performance (speculative `val[]` loads on 75% misses) |
| `hj_bdlp8` | hand-predicated + **pass K=8** | 0.92 | [0.79, 1.13] | **NULL** (regression-trending) vs naive |
| `hj_bdlp16` | hand-predicated + **pass K=16** | 1.02 | [0.89, 1.22] | **NULL** vs naive |

Isolated pass effect (same predicated IR, pass vs no-pass): **bdlp8 = 1.77x [1.65, 1.89],
bdlp16 = 2.03x [1.78, 2.15]** — the pass does its mechanical job on the transformed IR, but the
predicated IR starts from a 2.06x deficit, so the **net** effect vs the real naive code is NULL.
The hand batch form that keeps the BRANCH (no speculative loads) is the one that wins — and that
form is exactly what the pass cannot express. Manual vs pass at equal K: manual is 1.5x faster
(manual8/bdlp8 = 0.69, manual16/bdlp16 = 0.66).

**BFS frontier expansion (random CSR, NV=2^18, DEG=4):**

| arm | speedup vs naive (median, IQR) | verdict |
|---|---|---|
| `bfs_pf` (prefetch, the existing e2d lever) | **1.20** [1.11, 1.24], CI [1.10, 1.26] | **WIN** |
| `bfs_batch8` / `batch16` (stage K rows, then process in order) | 1.08 / 1.09 | **NULL** (medians < 1.10 rule) |
| `bfs_gather8` / `gather16` (two-pass dist-gather) | 0.95 / 1.03 | **NULL** (slightly negative) |
| `bfs_bdlg8` / `bdlg16` (**pass-batched** gather loop) | 1.00 / 1.05 | **NULL** |

## 4. Verdict against the pre-registered decision rules

- **Hash-join: PASS-BLOCKED + DOES-NOT-TRANSFER (as a pass).** The pass cannot see the real
  probe's code (branch + accumulator merge), and even when handed the code in the only form it
  can accept (hand-predicated), its output is statistically indistinguishable from naive
  (0.92–1.02) because predication itself costs ~2x here. The **manual branchy form WINS at
  1.47x [1.32, 1.87]** — the transform's benefit is real on the real workload, but it lives in
  the branch-preserving shape the pass's simple case forbids.
- **BFS: PATTERN-ABSENT.** No load-fed address recurrence exists; the pass rejects everything;
  every manual BDL-form is NULL (≤1.09); the only lever that clears the bar is the known
  prefetch (1.20x). BDL's mechanism (staging dependent chains) has nothing to stage here.
- **Band vs the synthetic 1.90x [1.50, 2.21]:** the best REAL-kernel result of the whole
  technique family is **1.47x — below the synthetic band**. The synthetic 1.90x required a
  branch-free chain (every hop's load useful); the real probe spends a load+compare per hop on
  the key check and a mostly-wasted payload load under predication. Honest transfer estimate for
  the BDL family on real chained-probe code: **~1.4–1.6x (manual, branchy) / ~1.0x (any
  current-pass form)** — roughly 60–80% of the synthetic number, and **0x** on BFS.

## 5. Unexpected positive: the pass generalizes beyond `x = A[x]`

The pass's detection (phi advanced from body + pure loop) is broader than the literal
recurrence: on the BFS batch-gather arm it **automatically batched a two-level dependent-load
gather** (`addr1 = col[j]; x = dist[addr1]`), 16 lanes, verifier-clean, sink-identical
(`e_bdlgen_bdl_log_bfs.txt`). It gained nothing here (dist[] is 1 MB = L2-resident on M3; the
gather is already near the MLP the load/store unit provides), but this is the first MEASURED
evidence that the pass's pattern covers dependent-gather loops generally, not just chain walks.

## 6. Honest scope and confounds

1. **One kernel shape per family, one machine, shared load** (avg ~4): mitigated by CPU-time
   primary metric, D8 rotation, paired medians, 2 sessions, sink gates. Absolute ms are not
   cross-session comparable (hj_naive: 91 ms main vs 141 ms rep2); only paired ratios used.
2. The manual arms are hand-written issue/use loops (E2c form), not pass output — the
   comparison "manual vs pass" is therefore a comparison of FORMS (branchy vs predicated), not
   of implementation quality.
3. `hj_canon` (1.15x) shows the driver's canonicalization pipeline itself speeds up the naive
   shape; pass-vs-naive conclusions use the pass's own control (`canonp`), so this does not
   affect the pass verdict, but it inflates any naive-vs-`.ll`-binary comparison.
4. The hand predication (`e_bdlgen_pred.py`) is one specific guard synthesis; other forms
   (e.g., hoisting only the key load, partial predication) are untested. The 0.49x cost of full
   predication is a measured property of THIS workload's miss rate (75%).
5. Chain length here is ~8 (POOL/NBUK=8). Longer chains would favor the pass form; the
   K-sensitivity of the crossover is unmeasured here (pre-registered scope: fixed E2c shape).

## 7. TOP-3 takeaways

1. **The synthetic 1.90x was a best-case artifact.** On the real hash-join probe the same
   technique family delivers **1.47x [1.32, 1.87]** (manual, K=16, branchy) — real and
   significant, but ~78% of the synthetic point estimate, and the automated pass delivers
   **1.0x** (NULL). Generalization is partial and form-dependent. [MEASURED]
2. **Predication is the make-or-break stage, and it is not free.** Hand guard-synthesis
   (a) unlocks the pass mechanically, (b) costs 2.06x on its own at 75% miss rate, and (c) nets
   NULL even after the pass recovers 2.03x of it. Any d5-compiler1 successor must gate guard
   synthesis on miss-rate/profitability, or batch the BRANCHY form (which needs multi-block
   lane diamonds, i.e., the full design's guard-synthesis-for-control-flow, not `select`).
   [MEASURED]
3. **BFS kills the pattern claim cleanly.** No load-fed recurrence → pass rejects → all
   BDL-forms NULL → prefetch (1.20x [1.10, 1.26]) remains the only memory-parallelism lever
   there. The BDL pattern's applicability boundary is exactly the load-fed address recurrence,
   now measured on both sides. [MEASURED]

— E-BDL-GEN, Phase 7. Raw artifacts: `phase7/raw/e_bdlgen_*` (prereg with dated amendments,
build/run scripts, .ll pipeline incl. hand-predicated form, driver accept/reject logs, 2-session
timed CSVs with per-rep sinks, analysis). Harnesses: `experiments/benchmarks/e_bdlgen_hashjoin.c`,
`e_bdlgen_bfs.c`. No git operations performed.
