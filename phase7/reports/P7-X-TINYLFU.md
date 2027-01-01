# P7-X-TINYLFU — Falsifier for P7-alg2 OA-5: TinyLFU/Cuckoo-filter cache admission on the C4-class KV harness

**Runner:** P7-X-TINYLFU (Phase 7 falsifier worker). **Date:** 2027-01-01.
**Target claim:** P7-alg2 entry OA-5 — TinyLFU-class online cache admission,
MODEL band **1.5–5×** on working-set-boundary KV streams, statused
SPECULATIVE pending exactly this falsifier ("add a TinyLFU-admission arm to
the C4 KV/probe harness with a Zipf+one-shot-noise access stream, cache sized
at the working-set boundary; kill if <1.3× vs plain LRU at every cache
size").
**Inputs read first:** `FINDINGS_MAP.md` (skim), `phase7/RECONCILIATION.md`,
`phase7/reports/P7-alg2.md` (OA-5/OA-8 in full), `experiments/benchmarks/
c4_comp.c` (the C4 harness this falsifier extends), `phase7/raw/
e_imv2_prereg.md` (preregistration format).
**Preregistration:** `phase7/raw/e_tinylfu_prereg.md`, written and amended
(4 dated amendments, all logged in the file) BEFORE the first official
measurement. Raw data: `phase7/raw/e_tinylfu_s1.csv` (9 reps, seed 0x5EED1),
`e_tinylfu_s2.csv` (7 reps, seed 0xC0FFEE — independent hot set, stream,
one-shot keys). Analysis: `experiments/e_tinylfu_analyze.py`. Harness:
`experiments/ex_tinylfu.c`. This is the only report file written. No git.
**Searches:** none required (pure measured falsifier on a preregistered
design; the claim's academic sources were already vetted by P7-alg2).

## Deconfliction header

- This runner falsifies OA-5 specifically; it does not re-open OA-2
  (galloping) or any other P7-alg2 entry. OA-8's synthesis verdict (frontier
  = supporting lane) is *updated*, not replaced, by the admission half.
- No other Phase-7 worker owns software cache admission (D8-OS-* is kernel
  page promotion — a different layer; the DB's hashing entries are
  probe-side). C4 follow-ups (perfect-directory joins) are a different
  surface.
- Single-core purity: one thread, no atomics, no SIMD dependence in the arm
  axis; launched under `taskpolicy -c utility` (EV-1 clamp); loadavg 2.6–3.7
  throughout (quiet threshold <12); CPU time ≈ wall time per rep to 3
  decimals (no load confound); CPU time (getrusage) is the primary metric.

## XT-1 — What was measured

A KV cache (small, CLOCK eviction, open-addressing) in front of a COMPLETE
64 MB open-addressing backing store (the C4 fair-baseline form, DRAM regime,
M3 P-core L2 = 16 MB). Every accessed key exists in the backing store, so
lookup semantics are exact and arm-invariant: the sink (Σ values) is gated
against an independent build-time oracle on EVERY rep of EVERY arm
(fail-closed, exit 2), plus a full 2^22-key backing-store verification and
sentinel-safety gate at build (exit 3), plus per-rep backing-miss==0 and
hits+misses==NPROBE gates. Arms differ ONLY in the admission decision on a
cache miss; the hit path is identical.

Workload (prereg, fixed): 2^22 accesses = 70% Zipf(s=1.0) over a 2^15-rank
hot set + 30% one-shot noise (uniform over the 2^22-key universe, each key
~once). Cache residency regimes C ∈ {2^13, 2^15, 2^17} entries = {0.25×, 1×,
4×} hot set. 2 sessions × 2 phases (cold = 256 MB scrub before every timed
rep, PRIMARY; warm = no scrub, secondary) × 2 modes × 4 arms.

Arms (admission axis only; CLOCK eviction in all):
- **A `admit_all`** — no admission (baseline).
- **B1 `tinylfu_access`** — TinyLFU Count-Min admission (4×W saturating u8
  counters, W = max(1024, C/8), halving reset every 4W attempts), sketch
  updated on EVERY access (paper/Caffeine read-path convention).
- **B2 `tinylfu_admit`** — same sketch, updated at admission time only
  (write-path convention; hit path free).
- **C `cf_doorkeeper`** — cuckoo-filter doorkeeper (2×4 buckets, 8-bit
  fingerprints, 2^19 buckets, kick ≤500): admit on second miss; hit path
  free.
Admission logic runs only on misses. Modes: **batch** = independent probes
(C4-faithful); **serial** = fully synchronous request-response loop (next
probe index carries an accumulator-masked dependency on the previous
lookup's value — same keys, same stream, same gates, physically serialized).

## XT-2 — Headline results (cold phase, CPU-time primary, paired per-rep geomean [95% log-t CI])

**Batch mode (C4-faithful, independent probes):**

| C (×hot) | ns/probe A | hit rate A→B1/B2/C | S(B1) | S(B2) | S(C) | S_max cap(B2) |
|---|---|---|---|---|---|---|
| 0.25× | 22.6 | 27.8% → 47.3 / 46.1 / 29.5 | 0.822 [0.805,0.839] | 0.938 [0.923,0.954] | 0.801 [0.787,0.815] | 1.34 |
| 1× | 23.0 | 35.8% → 56.9 / 55.5 / 38.2 | 0.847 [0.834,0.859] | 0.990 [0.965,1.015] | 0.814 [0.800,0.829] | 1.44 |
| 4× | 22.0 | 46.1% → 66.8 / 64.4 / 47.6 | 0.877 [0.870,0.885] | **1.071 [1.059,1.083]** | 0.857 [0.837,0.877] | 1.52 |

**Serial mode (synchronous request-response):**

| C (×hot) | ns/probe A | S(B1) | S(B2) | S(C) | S_max cap(B2) |
|---|---|---|---|---|---|
| 0.25× | 47.3 | 1.074 [1.048,1.100] | 1.130 [1.106,1.155] | 0.939 [0.930,0.948] | 1.33 |
| 1× | 48.8 | 1.125 [1.101,1.151] | 1.221 [1.198,1.244] | 0.956 [0.948,0.964] | 1.44 |
| 4× | 48.2 | 1.222 [1.193,1.251] | **1.322 [1.292,1.353]** | 0.963 [0.939,0.987] | 1.52 |

Session 2 (independent seed) replicates every cell in direction and
significance; best cell serial/4×/B2 = **1.393 [1.254,1.547]** (s2) vs
1.322 (s1). Hit rates replicate to ±0.2 points across seeds and are
identical across modes (the cache dynamics are mode-independent; the mode
axis changes only how misses convert to time). Warm-phase results match
cold-phase results within ~2% everywhere (reported in the analysis output;
the ~98 MB/pass miss working set exceeds L2+SLC even warm, so misses stay
mostly DRAM-class in both phases).

## XT-3 — VERDICT: **WEAKENED** (per the preregistered decision rule)

The prereg rule: BAND-SUPPORTED iff some (mode, C) cell reaches S ≥ 1.5 with
CI excluding 1.0, replicated. KILLED iff S < 1.3 at every cell. **Measured:
best S = 1.32 (s1) / 1.39 (s2), both CI > 1, both in [1.3, 1.5) → WEAKENED.**
OA-5's MODEL band 1.5–5× does not survive on its face; the entry downgrades
from a 1.5–5× MODEL candidate to a measured **1.0–1.4×** supporting-lane
mechanism, regime-scoped:

- **[MEASURED] The R premise is refuted on this silicon.** OA-5's
  translation arithmetic priced a miss at raw DRAM latency (100–200 ns vs
  hit ~1–4 ns ⇒ R ≈ 10–50). Diagnostics (throwaway binaries, `diag_bk.c`/
  `diag_chase.c` shapes, not official data): INDEPENDENT random probes into
  the 64 MB backing table cost **~8 ns warm AND cold** — single-thread
  memory-level parallelism hides ~85–94% of DRAM latency — while
  serially-dependent chains cost 48–135 ns. Implied R from the measured
  speedups (R = (S·h_B − h_A)/((1−h_A) − S(1−h_B)), [MODEL] consistency
  quantity): **batch ≈ 1.5, serial ≈ 5.6** — both far below the assumed
  10–50. The campaign's own e-law2x/E1 findings (batch issue/use decoupling
  recovers 10–18×) predicted exactly this; OA-5's arithmetic ignored it.
- **[MEASURED + MODEL] The 5× top of the band is structurally unreachable.**
  Throughput from hit-rate deltas is capped by the miss-fraction ratio
  S_max = (1−h_A)/(1−h_B) at ANY miss/hit cost ratio. Measured caps here:
  1.33–1.63. A 5× would require the admission arm to cut the miss FRACTION
  5-fold (e.g. 46% → 89% hits); the best measured Δh is +21 points
  (46.1% → 66.8%), capping the mechanism at ~1.6× on this workload class no
  matter how expensive misses are.
- **[MEASURED] The win that remains is real but small and regime-scoped.**
  In the serialized request-response regime with heavy one-shot noise,
  admission-time TinyLFU delivers a replicated **1.32–1.39×** (CI > 1). In
  the C4-faithful batch regime it delivers **≤1.08×** — and the
  paper-faithful per-access-recording variant (B1) is NET NEGATIVE there
  (0.82–0.88×): the ~3 ns/access hit-path sketch tax swamps a miss cost
  that MLP already hid.
- **[MEASURED] The cuckoo-filter doorkeeper arm is dead on this shape:**
  S = 0.77–0.98 in every cell, never ≥ 1. A second-miss doorkeeper adds no
  hit rate over CLOCK (+1.5–2 points only) because CLOCK's recency
  dynamics, not one-shot pollution, dominate eviction here; its per-miss
  filter cost then prices strictly negative. Killed as an arm; noted as a
  design lesson (doorkeepers pair with frequency-aware eviction, not
  recency-only).
- **Honesty note on the prereg control:** I predicted the 4×-hot-set regime
  would price ~1.0× ("LRU already adequate"). Measured: it is the BEST
  regime (S 1.07 batch / 1.32–1.39 serial). The prediction was wrong
  because 30% one-shot noise keeps plain CLOCK inadequate even at 4× the
  hot set. The control's real function — artifact detection via mediation
  consistency — still passed: S tracks the miss-fraction cap and implied R
  consistently in every cell, and the sink/hit gates are identical across
  arms.

## XT-4 — What survives, scoped honestly

- **[MEASURED, replicated 2 sessions × 2 seeds]** TinyLFU-class admission
  (CM-sketch, admission-time recording) lifts hit rate **+18–21 points**
  over no-admission CLOCK on Zipf+one-shot streams at 0.25–4× hot-set
  residency, and converts to **1.32–1.39× end-to-end** only in the fully
  serialized request regime; **≤1.08×** in batch-shaped probe loops.
- **[MODEL, measured inputs]** Portfolio credit under max()-not-product:
  ~1.0–1.1× on batch-shaped KV lanes (C4/e-law2x class), ~1.2–1.4× on
  serialized-request KV lanes — a supporting-lane multiplier, strictly
  below P7-alg2 OA-8's already-conservative ≤1.3–2× frontier credit.
- **[MEASURED, third-party, unaffected]** The TOS'17/Caffeine hit-rate
  results stand; what fails is the *translation arithmetic to this
  campaign's silicon and loop shapes*, not the published cache behavior.
- Per-access sketch recording (B1 convention) should not be used on
  latency-hidden workloads — a concrete engineering negative measured at
  −12 to −18% throughput.

## Dropped claims / provenance notes (explicit)

- Smoke runs (NPROBE=2^20, tags smoke/smoke2/smoke3, /tmp CSVs) were
  discarded before official measurement; smoke observations that changed the
  protocol (settle-pass LLC pre-warm confound) and three implementation bugs
  (unmasked cuckoo alternate-bucket index; victim peek during fill; missing
  output plumbing) are logged in prereg Amendments 2–4, all dated before the
  first official measurement.
- The first official session-1 run's data was lost to an output-plumbing bug
  (data rows went to stdout consumed by a `tail` pipe); the binary was
  changed ONLY in output plumbing (printf→file) between that run and the
  re-run, and both runs' wall durations agreed (71.2 s vs 67.6 s). All
  reported numbers come from the re-run.
- No adversarial/sketch-defeating streams were run (prereg: out of scope;
  OA-5 already concedes ≥1.0× there). Exact-LRU list metadata was not built
  (CLOCK substitution declared in the prereg; it is shared by all arms, so
  the admission axis is isolated).
- Sketch/CF sizes, Zipf shape, noise fraction: as preregistered; no
  parameter was tuned after seeing official timing.

## TOP-3 (highest campaign value)

1. **The R-premise refutation [MEASURED]:** OA-5's 1.5–5× band was built on
   R ≈ 10–50 (raw DRAM latency vs hit), but on M3 a single-threaded KV probe
   loop with independent probes realizes **R ≈ 1.5** (batch) to **~5.6**
   (serialized) because MLP hides 85–94% of miss latency. Generalizes into a
   campaign rule: **any hit-rate-mediated MODEL must price miss cost at
   throughput, not latency, whenever the access stream is independent** —
   the same physics that powers the banked batch-decoupling lane (E1,
   10–18×) caps every cache-policy multiplier at the same threshold.
2. **The miss-fraction cap law [MODEL from measured hit rates]:** S ≤
   (1−h_A)/(1−h_B) regardless of R. With the best measured Δh (+21 points),
   TinyLFU admission caps at ~1.6× on this workload class — the 5× top of
   the band was unreachable by construction, and any future admission claim
   should be gated on this ratio before any harness is built.
3. **The variant ranking [MEASURED]:** frequency-compare CM admission at
   admission-time recording is the only surviving configuration
   (1.32–1.39× serialized, ≤1.08× batch, replicated); per-access recording
   is net-negative in batch; the cuckoo doorkeeper never wins over CLOCK
   (0.77–0.98× everywhere). The frontier's "one unmeasured 2×+ candidate"
   (P7-alg2 OA-5/OA-8) is now measured and closes at **supporting lane,
   1.0–1.4×, regime-scoped** — the 10× continues to live in the
   representation/work-deletion lanes.
