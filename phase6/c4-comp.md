# C4 — Work-Deletion ON the Hash-Join Class: Perfect-Hash Probe Deletion vs the c5 Portfolio, Measured on the Same Program

**Worker:** C4 (Phase 6 wave-6 composition lane; Addendum 3's "single highest-value
unmeasured composition").
**Date:** 2027-01-01. **Evidence class:** MEASURED, T1 (one workload shape, one
machine, one program; primary run quiet, CPU-time primary per the x3/d8-os5
protocol addendum). **Status: COMPLETE.** No git commands used.

## 0. The question this experiment answers

SYNTHESIS Addendum 3: the hashjoin/representation-friendly profile booked
**measured-only 4.60×** (portfolio over fair baseline, from rt-c5's DRAM arm)
and **19.64× if-transfers-hold** (× C2's KV perfect-hash total 4.27×). The
composition model's own iron rule flags the second factor as TRANSFERRED:
C2 measured work-deletion on a KV point lookup, never on a hash join. This
program measures it **on** the hash-join class. Two sub-questions fall out:

1. Does the perfect-hash probe-deletion marginal (~4.3–4.6× on KV) transfer
   to a hash-join probe workload? **Yes — and it exceeds the transfer: 5.4–6.5×.**
2. Does the composed total cross 10× on the class? **No.** The portfolio term
   itself, measured against the FAIR open-addressing baseline on the quiet
   pinned protocol, is **negative** (0.38–0.80×), which collapses the
   composed total to **2.4–4.9×** and exposes a sign flip vs rt-c5's
   loaded-session number that the model had booked (§5.3).

## 1. What was run

**Harness:** `experiments/benchmarks/c4_comp.c` (new; c2_comp.c discipline —
same xorshift seed 88172645463325252, Sattolo-lineage stream, sink-verified
fail-closed gate on every rep, 256 MB cold scrub, per-rep order rotation).
Build: `cc -O2 -arch arm64 -o c4_comp c4_comp.c`.

**Workload — hash-join probe, build side 32 MB:** 2²¹ DISTINCT build keys
(selected from a KNOWN DENSE DOMAIN [0, 2²²) by deterministic partial
Fisher-Yates — a selection shuffle, not a chase), SoA u32 key+val = 16+16 MB.
2²¹ probes/rep/arm, exact 25% hits, misses also in-domain. All arms insert and
probe the SAME keys — the baselines are not handicapped; what is priced is the
value of exploiting the domain.

**Residency, stated honestly:** 32 MB build side > 16 MB P-core L2
(`hw.perflevel0.l2cachesize` = 16,777,216), so the probe phase is
partial-DRAM (SLC+DRAM), not L2-resident and not "true DRAM-latency"
either — see §5.4 for what that means here (probe workloads are
miss-THROUGHPUT-bound, not latency-bound). A DRAM-scale control
(POOL=2²⁵, 256 MB SoA build side, 2²⁰ probes) is built in and was run
(`dram` argument).

**Four arms, one program, one data build, identical logical work:**

| Arm | What it is | Lineage |
|---|---|---|
| A | fair baseline: open-addressing linear probe (LF 0.5), SoA, scalar | rt-c5's "reasonable baseline" shape |
| B | **the measured c5 portfolio**: CSR contiguous buckets (2^POOL_BITS−3, chain ≈8) + NEON SIMD scan + batch-16 issue-then-use | c5's S3 arm, its best portfolio |
| C | **B-side + perfect-hash direct-index probe deletion** (ph[k]=v over the dense domain; no hash, no probe loop, no collision branches) | C2's E arm construction |
| D | C + batch-32 + prefetch staging | C2's F arm (subsumption check) |

Join semantics: build keys distinct ⇒ each probe matches ≤1 build row (a
semi-join / point join). Boundary: multi-match joins need a perfect
*directory*, not a direct value index — carried to §7.

## 2. Verification standard (and what the gate caught)

- **Sinks:** value-sum AND hit-count checked separately (c2's lesson), identical
  across all 4 arms on the warm-up pass and on every timed rep; program exits 1
  on drift. Primary run: `SINKS OK sum=1390882729966931 hits=524288/2097152
  (all 4 arms identical)`; DRAM control internally consistent
  (sum=694884856562776, hits=262144/1048576).
- **Cross-harness consistency check (free, unplanned):** the sink sum is
  bit-identical to C2's recorded KV run — same seed, same selection/probe/value
  construction — confirming the two harnesses share one logical workload stream.
- **Hits gate:** `hits == NPROBE/4` exactly (guards a can't-fail equality).
- **The gate failed closed twice during bring-up — both real, logged:**
  1. The sink-verification block passed **uninitialized** hit counters to the
     increment-only arms (hj_oa/hj_ph/hj_ph_batch do `(*hits)++`); arm B's
     `*hits = h` assignment masked the hole. The mismatch printed
     (arm-A hits 1,572,864 ≠ 524,288 with sums equal) localized the bug to the
     *check*, not the workload — an equality check whose operand is garbage is
     not a check. C2 initialized `hv[v]=0` before its sink calls; the port
     dropped it. Fixed: counters zero-initialized.
  2. A harness summary bug (caught by inspection after the first full run):
     warm and cold passes wrote the same `csum[a][r]` slots — every warm cell
     was silently overwritten by cold (warm==cold to 3 decimals was the tell).
     Raw per-rep CSV rows were printed before overwrite and stayed valid; the
     stderr summary was wrong. Fixed ([cache][arm][rep] indexing); primary
     re-run.
- **Latency-model audit (brought on by a suspicious DRAM number):** the DRAM
  control's OA arm measured 9.2 ns/probe on a 256 MB table, vs rt-c5's
  loaded-session OA ≈ 61 ns/probe. Before booking anything: (a) micro-benchmarked
  random independent reads (13.2 ns/read at 256 MB, MLP-overlapped) and a naive
  random-walk chase (15.9 ns/hop — **invalid: ρ-cycle collapse**, the exact
  Sattolo issue the campaign documents — discarded); (b) re-ran the campaign's
  own `chase_variants_dram` today: dependent Sattolo chase = 228 ns/hop,
  replicating its recorded 175±13. Conclusion: **OA probes are independent
  random accesses — throughput-bound (~9–13 ns/probe even at 256 MB), not
  latency-bound**; the 175–228 ns/hop serial-latency regime applies only to a
  true dependent chase. The 9.2 ns/probe is real, not a bug. This also resolves
  the *direction* of the rt-c5 DRAM discrepancy (§5.3).
- **Repetitions:** 7 per cache state per run; arm order rotated per rep (D8).
  Warm = resident; cold = 256 MB scrub before every timed cold rep.
- **Purity:** one thread, no OpenMP, no atomics. PH build untimed (c1/c2 CSR-
  build convention): 2.9–5.6 ms (32 MB), 268 ms (DRAM control); OA/CSR builds
  17–21 ms / 11–13 ms recorded to stderr for amortization accounting.
- **Two latent-bug fixes over c2_comp.c, for the record:** (i) OA slots store
  the *transformed* key KVAL(k) (never 0 for k < 2^31), so key 0 is
  representable — c2's raw-key slots with KEMPTY=0 cannot represent key 0 (its
  50%-likely selection would silently lose that entry; its hits gate cannot
  distinguish this post hoc). (ii) fail-closed build gates: abort if any key
  transforms to the empty encoding or the SENT marker.

## 3. Environment and protocol

Apple M3, macOS 27.0.1, Apple clang, `-O2 -arch arm64`. All runs under
`taskpolicy -c utility` (D8/EV-1 clamp; no hard affinity on Apple Silicon —
named confound). **CPU time (getrusage) is the primary metric** per the
x3/d8-os5 addendum (utility QoS ≈1.005× idle but placement/frequency-loaded
under contention); wall time and 1-min loadavg recorded per rep in every CSV.
Loadavg during the primary run ≈ 1.9–2.2 (1-min), declining; DRAM control ≈ 1.9.

**Archived run (provenance, not used for conclusions):** `c4_comp_run1_reps.csv`
— rep 3 warm B printed cpu 62.7 ms / wall 235 ms (descheduling / E-core
migration event; wall≫cpu), reps 2–3 mildly elevated across arms. Sign of every
verdict identical to the primary in both runs (ratios in
`c4_comp_ratios.csv`, tag `quiet32_run1_archived`).

## 4. Results (primary, quiet 32 MB; paired per-rep geomeans, 95% t-CI df=6)

Per-arm CPU-time medians (ms / 2²¹ probes; IQR% on the 7 reps):

| Arm | warm | cold | ns/probe (warm) |
|---|---|---|---|
| A fair OA baseline | 17.96 (6.7%) | 17.85 (5.7%) | 8.6 |
| B c5 portfolio (CSR+SIMD+batch16) | 22.24 (10.4%) | 21.90 (7.3%) | 10.6 |
| C portfolio + PH direct index | 4.01 (12.2%) | 3.75 (15.7%) | 1.9 |
| D PH + batch32 + prefetch | 4.14 (35.6%) | 6.33 (33.0%) | 2.0 |

Ladder readout (paired geomean [95% CI]):

| Quantity | warm | cold |
|---|---|---|
| portfolio over FAIR baseline (A/B) | **0.799 [0.750, 0.852]** | **0.767 [0.698, 0.843]** |
| **PH marginal ON portfolio (B/C)** | **5.421 [5.160, 5.696]** | **6.287 [5.483, 7.210]** |
| batch on PH — subsumption (C/D) | 0.926 [0.745, 1.150] | **0.527 [0.423, 0.657] — batch LOSES** |
| **TOTAL fair baseline → PH (A/C)** | **4.333 [4.019, 4.671]** | **4.820 [4.363, 5.326]** |
| PH marginal on full portfolio (B/D) | 5.018 [3.934, 6.402] | 3.315 [2.871, 3.827] |
| total on full portfolio (A/D) | 4.011 [3.085, 5.214] | 2.541 [2.248, 2.873] |

DRAM control (256 MB build side, same protocol, n=7; medians warm, ns/probe):
A 9.17 | B 24.47 | C 3.81 | D 6.30.

| Quantity | warm | cold |
|---|---|---|
| portfolio over FAIR (A/B) | 0.379 [0.370, 0.389] | 0.381 [0.357, 0.406] |
| **PH marginal ON portfolio (B/C)** | **6.453 [6.357, 6.550]** | **6.498 [6.254, 6.753]** |
| batch on PH (C/D) | 0.597 [0.574, 0.622] | 0.576 [0.562, 0.590] |
| **TOTAL (A/C)** | **2.447 [2.372, 2.524]** | **2.477 [2.240, 2.739]** |

## 5. The verdicts

### 5.1 The work-deletion mechanism TRANSFERS to the hash-join class — and exceeds the transferred value

C2's marginal of probe deletion on the full portfolio was 4.58× warm / 4.84×
cold (KV). Measured **on** the hash-join portfolio, same construction, one
program: **5.42× warm / 6.29× cold (32 MB), 6.45× / 6.50× (DRAM control)** —
every 32 MB cold rep > 5.3×, every DRAM rep > 6.3×, and the DRAM CIs are tight
(±1.5%). The transfer holds with margin. Mechanically: on the join shape the
portfolio it replaces does strictly more work per probe (hash + bucket-range
staging + SIMD scan over ≈8 candidate keys + scalar resolve) than the KV
portfolio did, so deleting the probe deletes a larger absolute cost.

### 5.2 Batch is subsumed by deletion on this class too — more strongly than on KV

Batch-32+prefetch on top of PH (D): 0.93× warm (≤ neutral, C2 measured 0.98×)
and **0.53× cold — staging costs up to +90% time** once the dependent chain is
gone; at DRAM 0.60× / 0.58×. C2's "latency hiding is subsumed by work
deletion" replicates on a second workload class and *strengthens* in the
anti-additive direction. C2's T1 caveat ("needs a second workload before it
amends the rulebook") is now satisfied: **the Law-3/Law-2 reading — probe
deletion is a work-deletion mechanism that composes multiplicatively forward
and is ≤ neutral-to-negative in reverse — is measured on two classes.**

### 5.3 The portfolio term is NEGATIVE vs the fair baseline — a major amendment to the hashjoin profile

- On this program, quiet and pinned: **A/B = 0.80× warm / 0.77× cold (32 MB);
  0.38× (DRAM control, CI ±1.5%).** The measured c5 portfolio loses to plain
  open addressing on this workload at every footprint tested. The portfolio's
  per-probe traffic (row[] + staged ranges + ~8-key SIMD scan ≈ 3+ cache
  lines) is 2–3× the OA probe's (≈1.25 lines), and at 25% hits / LF 0.5 the
  SIMD scan does more work than the scalar walk it replaces — C2's LF-0.5
  SIMD finding, now extended to the full portfolio and to the DRAM regime.
- **Consistency checks:** (a) same-day quiet re-run of the untouched
  `c5_portfolio.c` reproduces ITS claims — S0/S3 = 8.62× (sink 262628,
  bit-identical to the recorded run) and S3 = 10.6 ns/probe vs my B arm's
  10.6–11.4 ns/probe — so my portfolio arm is faithful; what fails is the
  portfolio-vs-OA comparison booked from rt-c5. (b) rt-c5's OA-vs-portfolio
  numbers (61 ns/probe OA; composed-vs-OA 3.3–5.9×) were taken at load 27–40
  with the compressor active and all layouts live; under the quiet
  CPU-time-primary protocol the sign flips. rt-c5's own caveat
  ("ratios within one run are usable") was too generous for this comparison.
  **Flag: rt-c5's S0b-vs-S3 DRAM comparison (3.3–5.9×) should be re-measured
  quiet before being cited; my measurement supersedes it for this workload
  shape.**
- Consequence for the composition model (updated in
  `phase6/hypergraph/composition_model_v2.py`, hashjoin profile):
  `_portfolio_fair` 4.6 → **0.38 (DRAM) / 0.80 (32 MB), MEASURED**; the
  work-deletion term moves from `_transferred` to `_on_top` (MEASURED on
  class). Model output: **measured-only bound 2.06×** (DRAM composition),
  **if-transfers 8.79×** — down from 4.60 / 19.64.

### 5.4 The regime insight that explains the DRAM discrepancy — probes are throughput-bound, chases are latency-bound

The DRAM control's OA arm runs at **9.2 ns/probe on a 256 MB table** — barely
slower than its 32 MB self (8.6 ns). This is not a bug (audited three ways,
§2): an OA probe stream is ~1.25 *independent* random line accesses per probe,
and the OoO core overlaps misses across probes — the measurement regime is
miss-throughput (~17 GB/s of random line traffic at ~3.8–9 ns/probe), not
DRAM latency. The 175–228 ns/hop "DRAM regime" (x3, replicated today at
228 ns/hop) exists only for *dependent* chases with one load in flight.
**Protocol consequence: "DRAM-resident" does not imply "latency-bound" for
probe workloads; residency and latency-binding must be reported as separate
axes.** It also explains why the total A→C *shrinks* at DRAM (2.45× vs 4.33×):
the OA baseline gets *relatively stronger* (its overhead amortizes into the
throughput-bound regime) while the PH marginal gets *stronger* (6.5×).

### 5.5 The composed answer to the mission question

- **Does the hashjoin profile's IF-TRANSFERS-HOLD number (19.64×) hold? NO —
  measured composed total on the class is 2.4–4.9×, not 19.6×.** The error was
  structural, and the iron rule predicted it: the 4.6× portfolio term was
  measured against a different baseline (chained) and under a different
  protocol (loaded, wall-time) than the 4.27× work-deletion term; multiplied,
  they double-count the same table-organization gain and inherit a sign flip.
  Measured on one program with one fair baseline: portfolio ≤1×, work-deletion
  5.4–6.5× on top, total **2.4–4.9×**.
- **Does the work-deletion TRANSFER verdict hold? YES** — the marginal measured
  on the class (5.4–6.5×) meets or exceeds the transferred 4.27–4.58×. The
  mechanism is not the weak link; the *portfolio term of the model* was.
- **Does the class cross 10×? Not with this mechanism and this fair baseline.**
  The honest statement for the hash-join/representation-friendly profile is
  now: **measured-only 2.06× (DRAM) with the portfolio term negative; total
  vs fair OA 2.4–4.9×.** What remains open for the class: the duplicate-key
  (perfect-directory) variant, and whether a fair baseline exists that is
  *worse* than OA for join shapes where the portfolio's batch pays (e.g.
  high-selectivity multi-match joins, where bucket scans do real work — the
  c5 shape's original habitat).

## 6. Confirmation runs (all archived, sign-consistent)

| Run | Conditions | A/B | B/C | C/D | A/C |
|---|---|---|---|---|---|
| **quiet 32 MB (PRIMARY)** | utility QoS, load ≈2, CPU-time primary, n=7 | 0.80 / 0.77 | 5.42 / 6.29 | 0.93 / 0.53 | 4.33 / 4.82 |
| quiet 32 MB run 1 (archived) | same; rep-3 descheduling event (B warm wall 235 ms) | 0.67 / 0.75 | 6.84 / 6.43 | 0.69 / 0.49 | 4.60 / 4.85 |
| DRAM 256 MB control | utility QoS, load ≈1.9, n=7 | 0.38 / 0.38 | 6.45 / 6.50 | 0.60 / 0.58 | 2.45 / 2.48 |

(warm / cold paired geomeans, CPU time.) Every verdict — PH marginal ≥ 4.27×,
batch ≤ neutral after deletion, portfolio ≤ 1.0 vs fair OA — holds in all runs
and both cache states.

## 7. Honest caveats and follow-ups

- **Semi-join shape is the mechanism's friendly case.** Distinct build keys
  make the direct value index exact. A duplicate-key join needs a perfect
  *directory* (PH → entry list), one indirection deeper; the marginal there is
  unmeasured. Follow-up: multi-match join, {CSR+SIMD+batch, PH directory,
  PH directory + batch}.
- **Dense-domain predicate** (C2's boundary, unchanged): real join keys are
  rarely dense; the mechanism prices the "domain known, dense, static"
  predicate. Wide-domain keys (the campaign's W2 join) get nothing.
- **The cold≈warm equality on the DRAM control (A 9.17 vs 9.05) repeats C1's
  KV anomaly** — at n=7 the warm/cold difference is below the noise floor for
  the throughput-bound regime; only the 32 MB warm/cold pairs (B, D) resolve it.
- **D arm is noisy** (IQR up to 36% warm): the prefetch pipeline occasionally
  pays (one warm rep at 1.14×) — same signature as C2's warm-F outlier. Never a
  portfolio term; reported as subsumption with CI.
- **T1:** one machine, one compiler, one workload family (semi-join probe);
  footprint axis (2) and cache states (2) measured. The rt-c5 supersession
  (§5.3) should be confirmed by re-running rt-c5's instrumented harness quiet
  before amending *its* report file (this report only amends the model).
- EV-2 PMU attribution of C's remaining ~1.9 ns/probe remains
  environment-blocked.

## 8. Provenance

- Harness: `experiments/benchmarks/c4_comp.c` (binary `c4_comp` left in tree,
  uncommitted). No git commands used.
- Raw data: `phase5/raw/c4_comp_quiet.csv` + `c4_comp_sinks_quiet.txt`
  (primary); `c4_comp_dram.csv` + `c4_comp_sinks_dram.txt` (DRAM control);
  `c4_comp_run1_reps.csv` + `c4_comp_run1_sinks.txt` (archived, descheduling
  event); `c4_comp_ratios.csv`, `c4_comp_summary.csv` (derived statistics,
  all three runs); `c4_provenance_c5_sameday.csv` (same-day c5_portfolio
  cross-check, sink 262628).
- Model updated: `phase6/hypergraph/composition_model_v2.py` (hashjoin profile:
  portfolio_fair superseded, work-deletion moved to measured-on-class;
  measured-only 2.06×, if-transfers 8.79×).
- Prior conclusions untouched; this file is an append-only amendment record.
