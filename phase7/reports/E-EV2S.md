# E-EV2S — the EV-2 software substitute: a delay-injection slack probe that decides the E1 mechanism question by perturbation, without PMU counters

**Experiment runner:** E-EV2S (Phase 7; mission: EV-2 software substitute per phase6/d11-auto6.md D11F-3 and phase6/e-law2x.md — PMU counters are environment-blocked on this Mac (phase5/EXPERIMENTS.md EV-2), so measure mechanism by PERTURBATION: inject controlled extra latency into the address stream of the e-law2x harness pattern (batch-32 dependent Sattolo chase, DRAM regime) and read the response curves of the batched+prefetched vs bare arms).
**Date:** 2027-01-01. **Machine:** Apple M3 (T8122, Mac15,12), macOS 27.0.1, Apple clang `-O2`, `taskpolicy -c utility` per process, one thread, one kernel at a time. Single-core compliant.
**Repo compliance:** no git commands; own harness + driver + analyzer + this report.
**Pre-registration:** `phase7/reports/E-EV2S_preregistration.md`, written **before** the harness was compiled (09:26Z), with the signatures stated in full before any measurement. This report decides against that wording and does not amend it.
**Raw data:** `phase7/raw/e_ev2s_trace.csv` (180 timed primary reps), `phase7/raw/e_ev2s_diag_trace.csv` (126 DIAG reps), `phase7/raw/e_ev2s_calibration.csv` (72 calibration reps) — 100% sink-verified (two independent integer sinks per rep, see §1).
**Artifacts:** harness `experiments/benchmarks/e_ev2s.c` (written from scratch — new RNG family PCG-XSH-RR, neither e-champ's xorshift64* nor e-law2x's splitmix64, hence an independent permutation; no code shared with `e_champ.c` or `e_law2x.c`), driver `experiments/e30_census/ev2s_run.py`, analyzer `experiments/e30_census/ev2s_analyze.py`.
**Labels:** all timing numbers **[MEASURED, PERTURBATION]** on the campaign machine (measured wall/CPU timings under injected perturbation); all mechanism attributions **[MODEL]** — per EV-2's honest-consequence rule, counter-free attribution stays model-graded; the probe's *decision* between two pre-registered mechanism signatures is a measured fact about response-curve shapes.

---

## 0. The question, the probe, and what was frozen

**The E1 mechanism question (phase6/e-law2x.md §3–§4).** At (batch k=32, dependent chase, DRAM-resident, well-scheduled two-loop class) the maximal-successor prefetch arm beats the bare arm (e-law2x: 3.50 vs 4.15 ns/hop). Two mechanisms were on trial:

- **M-H (lookahead/MSHR-horizon extension)** — the superseded e-champ form: the prefetch keeps ~2 requests in flight per chain, a deeper horizon that raises sustainable memory parallelism.
- **M-S (fill head-start / schedule-heal)** — e-law2x's corrected form: the successor fetch is issued into the otherwise-idle inter-visit window (≈ one batch round), shortening each chain's effective memory exposure; the gain is bounded by the un-prefetched schedule's wasted window, not by extra sustained parallelism.

**The probe (D11F-3's slack probe, implemented as padding hops).** After a chain's staged load returns its value s (the next node index) and BEFORE that chain's next real load, BOTH arms execute a chain of P data-dependent loads through a 16 KiB L1-resident pad table, seeded from s and re-seeded every hop (pads are downstream of the real load in the dependency graph — they cannot run early and cannot be hoisted). Pad results fold into per-chain accumulators verified by the oracle. L1-resident pads inject **serialized load-use latency with zero MSHR occupancy** — pure address-stream latency. In arm ON the prefetch is issued at the earliest legal point (immediately after s arrives, before the pads); the pads then extend the fill window between prefetch issue and demand load. Per visit:

```
OFF:  s = perm[cur] -> pads(P)          -> (next round) perm[s]
ON :  s = perm[cur] -> prefetch(perm+s) -> pads(P)  -> (next round) perm[s]  (L1 hit)
```

**Frozen to e-law2x's discipline:** N = 2²⁴ int32 = 64 MiB (DRAM regime), HOPS = 2²¹ real dependent loads per rep (real-hop basis, so P=0 anchors directly against e-law2x's class-matched numbers), Sattolo with strict j < i, single-cycle property **verified at runtime** (walk from 0 returns in exactly 16,777,216 steps, PASS), kernel class = the two-loop issue-then-use form (e-law2x's matched class; disassembly checked post-hoc: `prfm` present in ON's hot loop only, zero `ldpsw`/pairing pathology in either arm). Injection levels P ∈ {0, 2, 4, 8, 16}; P ≥ 32 was excluded a priori (registered) because it turns the probe into an issue-throughput benchmark that saturates both arms identically.

**Sink gate, fail-closed (d11-auto4 P3), extended to the pads:** two order-independent integer sums per rep — the real traversal sink (Σ visited node indices) and the pad sink (Σ of final pad values, per-chain wrapped accumulation mirrored exactly in the oracle). `verify` mode checks the single-cycle property + oracle equality for every (k, P, arm) cell and both DRAM-pad arms (24/24 OK); `run` mode takes both expected sinks per process and checks every timed rep. **All 306 timed reps verified** (180 primary + 126 DIAG); a mismatch would exit 2 with the data discarded — it never fired.

**Protocol (x3_pinned_rerun.md addendum):** `taskpolicy -c utility` per process; 2 untimed warm reps; **CPU-time (CLOCK_PROCESS_CPUTIME_ID) primary** — the machine was NOT quiet (loadavg 4.9–5.3 throughout, never < 4); wall time logged per rep; measured wall/CPU divergence ≤ 2.5 ns/hop on the worst (fastest) cell, mean 0.23 — co-tenant load injected negligible scheduling delay. Two time-separated seeded-shuffled sweeps of the full 10-cell primary grid (18 reps/cell pooled); one DIAG sweep (k=16 grid + DRAM-pad variant, 9 reps/cell, labeled DIAG, never merged into the primary verdict). One kernel at a time; all comparisons same-harness paired.

---

## 1. Calibration — the injected-latency axis

Standalone pad-only kernels define the x-axis **before** the response curves are read (both [MEASURED, PERTURBATION]):

- **Serial pad chain (`cal`):** t_pad = **1.50 ns/pad-hop** (medians 1.485–1.533 across P ∈ {2,4,8,16} — flat in P, as a pure serialized L1 load-use latency must be). Injected serial latency per visit: T = P·t_pad ≈ {0, 3, 6, 12, 24} ns.
- **Batch-32 interleaved pad-only chain (`calb`):** **0.30–0.45 ns/pad-hop** — in batch context the pads' *throughput* component is ~4–5× cheaper than their serial latency; this is the arm-independent round-lengthening component the pre-registration flagged as a caveat.

So the probe spans T ≈ 0–24 ns of injected serialized latency per visit — the low-to-mid part of D11F-3's 0/25/50/100 ns band, at pad counts small enough not to become an issue benchmark.

## 2. Primary result — the response curves (k=32, n=18/cell pooled, both sweeps)

Median ns/real-hop (CPU-time), Welch tests OFF vs ON per level:

| P | T (ns inj.) | OFF | ON | speedup | delta (OFF−ON) | Welch p | OFF [sw1\|sw2] | ON [sw1\|sw2] |
|---|---|---|---|---|---|---|---|---|
| 0 | 0 | 6.11 | 3.86 | 1.58× | +2.25 | 2.3e-27 | 5.76 \| 7.27 | 4.24 \| 3.75 |
| 2 | 3.0 | 7.65 | 5.40 | 1.42× | +2.25 | 1.0e-34 | 8.17 \| 6.71 | 6.02 \| 5.17 |
| 4 | 6.0 | 10.31 | 5.42 | 1.90× | +4.89 | 2.2e-23 | 13.22 \| 8.93 | 5.89 \| 5.18 |
| 8 | 12.3 | 19.40 | 5.10 | **3.80×** | +14.30 | 5.8e-17 | 18.80 \| 19.88 | 4.64 \| 6.30 |
| 16 | 23.8 | 32.95 | 8.15 | **4.05×** | +24.81 | 1.6e-18 | 31.69 \| 34.19 | 9.27 \| 6.43 |

**Response slopes** (least squares of cell medians vs injected ns, levels P>0):

- **OFF slope = 1.24 ± 0.04** ns/real-hop per injected ns (pre-saturation P=2–8: 1.30). Reference points: **0.031** (= 1/32) would be perfect cross-chain hiding; **1.0** is zero hiding (every injected ns exposed 1:1 per real hop). The bare batch hides **none** of the injected latency — it exposes it *super-linearly* (~1.24× worse than full exposure).
- **ON slope = 0.134 ± 0.056** (pre-saturation P=2–8: **−0.04**, i.e. flat). The prefetched batch **absorbs ~90–100%** of the injected latency up to T ≈ 12 ns and ~85% at T ≈ 24 ns. ON is statistically flat through P=8 (5.40 / 5.42 / 5.10) and only bends at P=16 (8.15).
- The **composition delta grows monotonically and steeply**: +2.25 → +2.25 → +4.89 → +14.30 → +24.81 ns/real-hop; the speedup goes 1.58× → 4.05×.

The P=0 cell anchors against the prior harnesses: ON 3.86 matches e-law2x's t-on (3.50) and e-champ's prefetched envelope (3.45–3.61); OFF 6.11 sits between e-law2x's t-off (4.15) and its fused-OFF (12.83) — inside e-law2x's measured schedule-dependence band for the un-prefetched arm. Same-harness paired comparisons only, as e-law2x ruled.

## 3. Signature verdict — decided against the pre-registered wording

The pre-registration defined three outcomes on delta(P) and the slopes:

- **SIG-H (horizon-extension):** delta GROWS with injected latency AND ON's slope < OFF's slope. — **Requires: delta(P_max)=24.81 > delta(0)=2.25 (p < 1e-16 at every level), ON slope 0.13 < OFF slope 1.24. MATCHED.**
- **SIG-S (fill head-start / schedule-heal):** delta non-increasing; curves converge as the injected latency consumes the idle window the prefetch was exploiting. — **REFUTED in direction.** The opposite happened: injecting latency made the prefetch *more* valuable, monotonically, by an order of magnitude of delta.
- **SIG-0 (null):** constant delta. Refuted.

**Verdict [MEASURED, PERTURBATION]: the probe's discriminating signature is SIG-H.** The batch×successor-prefetch composition behaves as a *latency-absorption-capacity* difference, not a fixed window subsidy.

## 4. DIAG lenses (single sweep, 9 reps/cell, not merged into the primary verdict)

- **k=16 grid — same shape, attenuated:** delta grows +1.98 → +2.31 → +3.41 → +8.83 → +18.27; speedup 1.31× → 3.24× (Welch p ≤ 1.1e-9 everywhere). The absorption asymmetry is not a k=32 peculiarity; it scales with batch width, as a horizon-class mechanism predicts.
- **DRAM-pad variant (1 MSHR-occupying pad load/visit, second 64 MiB table):** k=32: OFF 9.74 vs ON 7.39 (1.32×, delta 2.35); k=16: 10.49 vs 8.34 (1.26×, delta 2.15). The registered secondary lens read the *other* way: added MSHR pressure did **not** erode ON's advantage (delta ≈ the P=0 baseline). Honest reading: one DRAM pad load per visit adds 32 outstanding requests, but in the ON arm the demand loads are L1 hits (prefetched), so the added pressure lands mostly on the arm that had headroom; at this single coarse level the envelope-pressure test is uninformative rather than contradictory. The primary signature stands on the P-sweep.

## 5. Mechanism reading [MODEL, perturbation-supported]

- **The bare batch-32 loop is already at its scheduling limit.** Its per-hop demand load is a DRAM miss that must be issued and tracked within the same window that would otherwise overlap other chains' work; measured, any serialized latency added to a visit is exposed ~1:1 (slope 1.24 — the extra 0.24 [MODEL]: the pads also interfere with the demand misses' memory/scheduling service). There is no spare horizon left to hide anything with.
- **The prefetched loop has freed capacity.** Because its demand loads land on prefetched lines (L1 hits), the OOO window stays free of memory stalls, and serialized pad latency overlaps across the 32 chains almost ideally (slope 0.13 vs the 0.03 perfect-hiding reference; flat to T≈12 ns). The prefetch does not merely pay a fixed head-start subsidy — it **converts spare scheduling capacity into latency hiding, and that capacity's value grows with the amount of latency to hide.**
- **Consequence for the E1 entry (e-law2x §4):** the corrected amendment's *magnitude clause* ("bounded by the un-prefetched schedule's wasted head-room") needs one refinement — the head-room is not a fixed subsidy that added latency consumes; it is *freed issue/scheduling capacity that scales with latency demand*. The old e-champ horizon picture ("extends the MSHR/lookahead horizon") was wrong about k-dependence (k=1 effect dead, monotone-in-k dead — e-law2x) but right in kind at high k: at k ≥ 8 the composed arm hides injected latency the bare arm cannot, which is operationally a deeper effective horizon. Proposed one-line synthesis for the Law-2 exception entry: *the composition gain is the arm-level difference in latency-absorption capacity — the prefetched batch hides added latency (slope ≈ 0.13 vs 1.24, k=32), so its advantage grows with the latency content of the stream rather than being consumed by it.*
- **What this buys against the EV-2 block:** D11F-3's purpose — deciding E1's mechanism before any PMU unlock — is met at software cost. The probe is reusable: any harness pair (arm A vs arm B) can be difference-graded by injecting the same calibrated pad chain and comparing response slopes; a flat-vs-steep slope pair is a counter-free mechanism attribution.

## 6. Integrity log

- Pre-registration written and saved **before** compile/verify/calibration/any timed rep (09:26Z; harness, driver, analyzer, all data after it). The signatures in §3 are quoted against it verbatim; nothing was amended post hoc.
- One bug was found and fixed **in verify, before any timed measurement**: the first oracle build summed pad values per-hop unwrapped in 64-bit while the kernels wrap per-chain in int (mismatched padsinks on all P>0 cells). Fix: oracle mirrors the kernels' per-chain wrapped accumulation. The real-traversal sink (the latency-relevant gate) passed from the first compile. After the fix, verify = 24/24 OK + single-cycle PASS.
- Machine never quiet (loadavg 4.9–5.3, all recorded per launch); CPU-time primary per the x3 addendum; wall/CPU divergence mean 0.23 ns/hop, max 2.51 on the fastest cell. Sweep-to-sweep drift on the OFF arm is real and retained (e.g. P=4: 13.22 vs 8.93; P=0: 5.76 vs 7.27) — the delta-growth signature holds **in each sweep separately** (sweep 1: 1.52/2.15/7.33/14.15/22.42; sweep 2: 3.52/1.55/3.75/13.58/27.76; both monotone-increasing end-to-end), and every level's Welch p ≤ 1e-16 pooled.
- The pads are L1-resident by design: they inject serialized load-use latency with zero MSHR occupancy (the clean injector for the window/absorption question). The one MSHR-occupying variant (DRAM-pad) is DIAG, single-level, and reported as uninformative rather than fitted to a conclusion (§4).
- Disassembly check (e-law2x lesson 2): `prfm pldl1keep` exactly once, inside ON's inner loop, immediately after the staged load; zero `prfm` in OFF; zero `ldpsw` in both (no store-forwarding pairing pathology).
- Calibration defined the x-axis before the curves were read; the P ≥ 32 exclusion (issue-throughput saturation confound) was registered before measurement.
- Absolute values are warm steady-state on a fresh permutation; cross-report absolute comparisons not valid; all deltas same-harness paired.
- No git commands. Files written: `experiments/benchmarks/e_ev2s.c`, `experiments/benchmarks/e_ev2s` (binary), `experiments/e30_census/ev2s_run.py`, `experiments/e30_census/ev2s_analyze.py`, `phase7/raw/e_ev2s_trace.csv`, `phase7/raw/e_ev2s_diag_trace.csv`, `phase7/raw/e_ev2s_calibration.csv`, `phase7/reports/E-EV2S_preregistration.md`, this report.

## Top-3

1. **VERDICT: the pre-registered SIG-H signature matched — the batch×successor-prefetch composition is a latency-absorption-capacity difference.** Injecting calibrated serialized latency (T ≈ 0–24 ns/visit, L1 pads, zero MSHR occupancy) into the batch-32 dependent chase, the bare arm exposes it super-linearly (slope **1.24 ± 0.04** ns/real-hop per injected ns — worse than zero hiding) while the prefetched arm absorbs ~90–100% of it (slope **0.134 ± 0.056**, flat to T ≈ 12 ns). The composition delta grows monotonically +2.25 → +24.81 ns/real-hop (speedup 1.58× → 4.05×, Welch p ≤ 1.6e-18, n=18/cell, all 306 reps sink-verified). The fixed-window head-start prediction (delta consumed by injected latency) is refuted in direction.
2. **The E1 mechanism decision is now made at software cost, ahead of any EV-2 unlock** — D11F-3's stated purpose. E1's magnitude clause should be refined: the un-prefetched schedule's head-room is not a fixed subsidy but freed issue/scheduling capacity whose value *grows* with the stream's latency content; e-champ's horizon picture was wrong in kind at low k (e-law2x: k=1 dead, non-monotone) but right at high k, where the prefetched batch hides what the bare batch cannot.
3. **The probe itself is the transferable artifact:** a calibrated, oracle-verified pad-chain injector turns any A/B harness pair into a counter-free mechanism experiment by comparing response slopes (flat vs steep = who has hiding capacity left). This is the reusable form of the EV-2 substitute on this PMU-blocked machine — and the k=16 DIAG grid (same signature, attenuated 1.31×→3.24×) shows it grades batch width, not just arms.
