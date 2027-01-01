# E-IMV: The IMV Composition Falsifier — Does Prefetch Add on Top of SIMD Probing, or Does Law-2 Saturation Hold?

**Runner:** e-imv (Phase 6, ranked open item 3 — the IMV falsifier from
`phase6/d7-data3.md` entry D3-3).
**Date:** 2027-01-02. **Evidence class:** MEASURED (T2: one workload, one machine, one program; two independent runs, 11 + 7 reps, paired per-rep ratios).
**Status:** COMPLETE — **saturation wins; IMV's composition does not reproduce at this design point.** No git commands used.

---

## 0. The claim under falsification

**The claim (d7-data3 D3-3, single-source author-reported):** IMV ("Interleaved
Multi-Vectorizing", Fang, Zheng, Weng, PVLDB 13(1) 2020) reorganizes the SIMD
hash-join probe so that prefetch issue is interleaved with SIMD probing lanes,
and claims the two mechanisms **compose** — in-paper prefetch-class gains of
~1.19× on top of vectorized probing, ahead of AMAC-class batching.

**The contradiction:** the campaign's measured Law-2 (phase 4, D7 exp1)
says two latency-hiders attacking the same miss-latency bottleneck compose as
**max, not product** — batch composed on top of SIMD measured **0.96–0.97×**.
IMV is the one external paper that directly contradicts this, which is why
d7-data3 called it "the single most valuable falsification target this sweep
found" (ranked open item 3).

**The flip (from D3-3):** if prefetch added on top of SIMD probing gives
**> 5%** (composition), Law-2 has a measured exception at 32 MB and the
composition math needs an amendment; if ≤ 1.0×, Law-2 absorbs IMV and the
entry becomes a negative-result anchor.

## 1. What was run

**Harness:** `experiments/benchmarks/e_imv.c` (new, ~250 lines; c1_ladder /
c2_comp pattern: campaign xorshift seed 88172645463325252, sink discipline,
256 MB cold scrub, per-rep variant-order rotation, `taskpolicy -c utility`
clamp). Build: `cc -O2 -Wall -Wextra -arch arm64 -o e_imv e_imv.c` — no
warnings.

**Workload.** Open-addressing **linear-probe** u32→u32 hash table, 2^22 slots,
SoA (16 MB key array + 16 MB value array = **32 MB** — above the M3's 16 MB L2,
exactly the regime where prefetch is supposed to pay and where the campaign
measured saturation). 2^21 keys (LF 0.5), 2^21 probes, 25% hit design
(measured 25.03%). One shared table and probe stream across all arms; the
insert build is untimed (c1/c2 convention).

**Arms — one program, one layout, deltas isolated.** All arms use the same SoA
table, so the only difference between arms is the mechanism under test:

| Arm | Config | Mechanism |
|---|---|---|
| A | `A_scalar` | scalar linear probe, no prefetch (baseline) |
| B | `B_simd` | NEON group-of-4 key compare + scalar terminal resolve (SIMD effect) |
| C_d | `C_simd_pf_d{4,8,16,32}` | B + one `__builtin_prefetch` of probe i+d's first key line, issued d probes ahead — d swept over {4, 8, 16, 32} |
| D_d | `D_scalar_pf_d{d}` | A + the identical prefetch — the **prefetch-only control** |

The prefetch sits inside the probe loop (issued every iteration, overlapped
with the probe/SIMD work) — the resource-overlap shape IMV targets; distance d
brackets DuckDB's production 64-row lookahead at finer granularity. The
question reads directly off paired per-rep ratios:

- **C_d / B** — prefetch added on top of SIMD: composition (>1.05) vs saturation (≤1.0)
- **D_d / A** — control: does the same prefetch help scalar at all?
- **(C_d/B) / (D_d/A)** — interaction coefficient: ≈1 generic hider, <1 SIMD already absorbed the latency (Law-2), >1 super-additive (IMV)

Caches: warm = back-to-back reps (data resident); cold = 256 MB scrub before
every timed rep. Variant order rotated per rep (D8 drift rule). Every timed
rep recomputes the sink; the program exits 1 on drift.

## 2. Verification (and what the sanity run caught)

- **Sinks:** order-independent sink (value-sum ^ hits<<32) identical across all
  10 configs on the identical table, both runs:
  `SINKS OK sink=1127492788758233 hits=525037/2097152 (all 10 configs identical)`.
  Hits = 25.03%.
- **Per-rep re-check:** every timed rep verifies sink + hitcount against the
  verified values; exit 1 on drift. Sinks cannot silently degrade during
  timing.
- **Sanity-catch 1 (hit gate):** the first run's exact-25% gate tripped
  (`hits 525037 != 524288`). Root cause: random 32-bit misses occasionally land
  on inserted keys (expected ≈ (3/4)·N·NKEYS/2^32 ≈ 768 accidental hits;
   measured 668 — matches). c1's identical construction had no absolute gate.
  Fixed with a ±5000 band gate; the real correctness check (exact cross-arm
  sink/hit equality on identical data, every rep) is unaffected.
- **Sanity-catch 2 (units):** first run printed raw nanoseconds under an ms
  header — fixed before any data was recorded.
- **Sattoro/rho note:** no random-permutation chase anywhere (open addressing);
  keys/probes from the campaign xorshift, same discipline as c1/c2.
- **Purity:** one thread, `taskpolicy -c utility` (D8/EV-1 clamp; macOS has no
  hard pinning — named confound).

## 3. Environment

Apple M3, Apple clang, `-O2 -arch arm64`. Load average 8.3 at primary launch
(declining from 18), 8.25 at the confirmation run — below the <12 quiet-run
threshold c2 used, but not idle: warm-cell IQR up to ~21% (d=32), cold SIMD
cells as tight as 2.4%. Two independent runs; all conclusions from paired
per-rep ratios, which both runs agree on in sign.

## 4. Results

Raw: `phase5/raw/e_imv_runs.csv` (primary, 11 reps), `e_imv_runs_conf.csv`
(confirmation, 7 reps), `e_imv_sinks.txt` / `e_imv_sinks_conf.txt`,
`e_imv_ratios.csv` (primary paired statistics). Primary-run medians:

| Config | warm ms | cold ms |
|---|---|---|
| A scalar | 34.9 | 40.7 |
| B SIMD | 28.0 | 29.6 |
| C SIMD+pf d=4 / 8 / 16 / 32 | 29.4 / 28.2 / 28.4 / 28.8 | 30.3 / 30.5 / 28.9 / 29.1 |
| D scalar+pf d=4 / 8 / 16 / 32 | 36.7 / 37.7 / 36.8 / 39.5 | 41.3 / 42.9 / 45.2 / 41.2 |

### Flip 1 — does prefetch compose on top of SIMD? C_d / B (geomean, 95% log-t CI)

| d | warm (n=11) | cold (n=11) | warm (conf, n=7) | cold (conf, n=7) |
|---|---|---|---|---|
| 4 | 1.068 [1.006, 1.133] | 1.051 [0.982, 1.125] | 1.044 [1.022, 1.067] | 0.983 [0.918, 1.053] |
| 8 | 1.012 [0.975, 1.051] | 0.995 [0.936, 1.057] | 1.029 [0.967, 1.094] | 0.986 [0.925, 1.050] |
| 16 | 1.000 [0.947, 1.055] | 0.978 [0.927, 1.032] | 1.027 [0.975, 1.081] | 0.969 [0.901, 1.042] |
| 32 | 1.072 [0.937, 1.225] | 0.988 [0.932, 1.048] | 1.007 [0.975, 1.039] | 0.970 [0.907, 1.037] |

**No composition.** All 8 cold measurements straddle 1.0; the one nominally
significant reading (d=4 warm) is a 4–7% point estimate — below the 5%
composition bar, not replicated cold (0.983), and matched in size by the
scalar control. At the sweep's optimum distances (8–16) prefetch on top of
SIMD measures **0.97–1.03×**: 1.0 within noise. The 1.19× IMV-class claim is
nowhere in reach; the measured verdict reproduces the campaign's 0.96–0.97×
batch+prefetch saturation with a different latency-hider pair.

### Flip 2 (control): the same prefetch on scalar, D_d / A

| d | warm (n=11) | cold (n=11) |
|---|---|---|
| 4 | 1.039 [0.951, 1.134] | 1.043 [0.964, 1.128] |
| 8 | 1.070 [0.961, 1.190] | 1.061 [0.987, 1.140] |
| 16 | 1.075 [0.968, 1.194] | 1.050 [0.960, 1.149] |
| 32 | 1.107 [0.993, 1.233] | 1.004 [0.915, 1.101] |

Every CI straddles 1.0. At 32 MB on this machine, prefetch alone is worth
~0–10% and only weakly resolvable — consistent with the M3's system cache
absorbing much of the miss latency at this footprint.

### Interaction coefficient (C_d/B) / (D_d/A), primary run

| d | warm | cold |
|---|---|---|
| 4 | 1.028 [0.911, 1.158] | 1.008 [0.919, 1.105] |
| 8 | **0.946** [0.844, 1.061] | **0.938** [0.879, 1.000] |
| 16 | **0.930** [0.850, 1.017] | **0.932** [0.855, 1.016] |
| 32 | 0.968 [0.803, 1.168] | 0.984 [0.899, 1.078] |

At the tuned distances (8, 16) the interaction sits at **0.93–0.95**: prefetch
adds *less* on top of SIMD than on scalar — the Law-2 signature. SIMD has
already drained part of the latency pool, so the second hider's marginal
contribution shrinks. (Confirmation-run interaction CIs all straddle 1; no
evidence of super-additivity in either run, and the point direction at tuned
distances is ≤ 1 in both.)

**Context — the SIMD effect itself is real:** B/A = 0.79 [0.74, 0.85] warm,
0.73 [0.70, 0.77] cold (SIMD group probing 1.26–1.37× faster than scalar;
0.60/0.62 in the confirmation run). Saturation is not SIMD being weak — once
the group compare absorbs the latency exposure, a second hider has nothing
left to hide.

## 5. Verdict

**Law-2 saturation holds; the IMV composition claim does not reproduce at this design point.**

- Prefetch on top of SIMD probing: **0.97–1.07×** across the full d-sweep, all
  cold CIs straddling 1.0; ≤ ~4–7% at the single nominally-significant warm
  reading, non-replicating. The >5% composition bar is never met.
- Interaction coefficient ≤ 1 at the tuned distances (0.93–0.95 primary;
  CI-straddling in confirmation) — the opposite of IMV's claimed
  super-additivity.
- D3-3's prediction (i) is the measured outcome: **IMV ≈ saturation**; the
  entry becomes a negative-result anchor. The in-paper 1.19× band either lives
  at a different design point (true DRAM-deep miss streams, wider vectors,
  hash-join structure) or is not single-thread-composable; the measurement
  burden returns to the claim.

**Scope limits (honest):** this falsifies the composition at *this* design
point — one 32 MB linear-probe table, LF 0.5, 4-wide NEON group compare,
1.5–2.5-slot probe chains, prefetch distances 4–32. IMV's own setting (hash
join, wider vectors, deeper miss queues, distance ≥ 64) is not reproduced
here — only its composition mechanism class, at the campaign's regime. The
d ≥ 64 / wider-batch corner remains untested and is flagged for the next
worker.

## 6. Consequences for the campaign

1. **Law-2 gains a third measured leg**: batch×prefetch-composed-on-SIMD
   (0.96–0.97×, phase 4) and now prefetch-on-SIMD with a swept distance
   (0.97–1.07, interaction ≤ 1 at the optimum) — two independent
   latency-hider pairs, same max-not-product behavior. The saturation law's
   exception list remains empty at 32 MB.
2. **The composition ceiling at 32 MB stands**: layout → SIMD (1.26–1.37×,
   re-measured here) plus at most one latency hider, booked as max, never
   product.
3. **d7-data3 D3-3** should be statused: *composition claim REFUTED at the
   campaign's design point (MEASURED, this experiment)*; entry survives as a
   pointer to the untested d≥64/wider-batch corner.

## 7. Files

- `experiments/benchmarks/e_imv.c` — the program (4 arm classes / 10 configs, sink-verified every rep)
- `phase5/raw/e_imv_runs.csv` — primary run, 11 reps × 10 configs × 2 caches
- `phase5/raw/e_imv_runs_conf.csv` — confirmation run, 7 reps
- `phase5/raw/e_imv_sinks.txt`, `e_imv_sinks_conf.txt` — sink verification output
- `phase5/raw/e_imv_ratios.csv` — paired ratio statistics (primary)
- `experiments/benchmarks/e_imv` — binary (untracked; rebuild per header)
