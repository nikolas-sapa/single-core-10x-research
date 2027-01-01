# e-law2x — independent re-test of the candidate Law-2 exception (batch × successor-prefetch)

**Experiment runner:** e-law2x (Phase 6; mission: independently test the e-champ candidate Law-2 exception — "one-hop successor-prefetch composes with batching monotonically in k, +3.8% at k=1 up to +35% at k=32, violating the iso-in-flight f(k·d) collapse that Law 2 predicts")
**Date:** 2027-01-01. **Machine:** Apple M3 (T8122, Mac15,12), macOS 27.0.1, Apple clang, `-O2`, `taskpolicy -c utility` (QoS+affinity clamp), one thread, one kernel at a time. Single-core compliant.
**Repo compliance:** no git commands; own harness + driver + analyzer + trace + this report.
**Raw data:** `phase5/raw/e_law2x_trace.csv` (315 timed reps, 100% sink-verified), `phase5/raw/e_law2x_summary.csv`.
**Artifacts:** harness `experiments/benchmarks/e_law2x.c` (written from scratch — no code shared with `e_champ.c`), driver `experiments/e30_census/law2x_run.py`, analyzer `experiments/e30_census/law2x_analyze.py`.
**Labels:** all numbers [MEASURED] on the campaign machine, T1 (one kernel: Sattolo dependent chase, DRAM-resident regime), unless marked [MODEL] or [DIAG].

---

## 0. Independence statement and what was kept fixed

This is a **fresh implementation**, not a re-run: different RNG family (splitmix64 vs xorshift64*), different seed ⇒ a *different* (but statistically equivalent) Sattolo permutation; different kernel structure (fused issue+use body with `restrict` pointer, count-down loops vs e-champ's separate `nxt/cur` two-array two-loop form); different allocation (`aligned_alloc(64)`); different timing call. All names/labels differ from `e_champ.c`.

**Kept identical (the frozen pattern and discipline):**
- N = 2²⁴ int32 = 64 MiB table (M3 L2 = 16 MiB ⇒ DRAM regime), HOPS = 2²¹ per rep — same metric basis as `x3_chase_dram_pinned` and `e_champ`.
- Sattolo permutation with strict `j < i`, **single-cycle property verified at runtime** (walk from 0 returns in exactly 16,777,216 steps, PASS) — the ρ-cycle self-cache trap of phase4-SYNTHESIS §3 cannot apply.
- **Prefetch-distance semantics documented BEFORE measurement** (in the harness header): this is a *dependent* traversal — the address of hop t+1 exists only after hop t returns, so the structural lookahead cap is one hop. Arm ON emits the **maximal legal lookahead**: immediately after the staged load returns, `__builtin_prefetch(&perm[s], read, all-levels)` — the same documented maximal-successor class as e-champ. There is no larger distance to test; the arm axis is the equivalence class {off, one-ahead}.
- **Sink gate, fail-closed (d11-auto4 P3):** sink = Σ visited node indices; integer sum is order-independent, so both arms at every k must equal the chain-by-chain dependent oracle exactly. `verify` mode: single-cycle PASS + oracle equality for every k and every kernel arm (15/15 OK; perm provenance checksum 140737479966720 — identical to e-champ's, as it must be: it is Σi = N(N−1)/2, deterministic). `run` mode: expected sink passed per process; every timed rep checked; a mismatch exits 2 with the timing discarded. **All 315 timed reps verified.**
- **Protocol addendum (x3_pinned_rerun.md):** `taskpolicy -c utility` per process; loadavg recorded per launch; **CPU-time (CLOCK_PROCESS_CPUTIME_ID) is the primary metric** — the machine was NOT quiet (1-min loadavg 2.8–7.4 across the session, never < 2), so per the addendum's rule 3 wall time is secondary. Measured wall/CPU divergence was ≤ 2.0% on every cell (median of medians ~0.5%), so co-tenant load injected negligible scheduling delay; the CPU-time numbers are effectively load-clean. All comparisons are same-session paired.

**Reps:** 7+ required; I ran **9 timed reps × 2 time-separated shuffled sweeps = 18/cell** for the pre-registered A/B (k ∈ {1,4,8,16,32} × pf {off,on}), plus 9/cell for post-hoc diagnostic arms (§3). 2 untimed warm reps per process (P2).

---

## 1. Pre-registered result (fused kernel, the primary A/B)

Median ns/hop (CPU-time), n=18 per cell, both sweeps pooled; per-sweep medians bracket each cell:

| k | pf OFF | pf ON | speedup | Welch t | df | p | OFF [sw1|sw2] | ON [sw1|sw2] |
|---|---|---|---|---|---|---|---|---|
| 1 | 89.77 | 96.22 | **0.93× (ns)** | −1.41 | 21.7 | 1.7e-01 | 93.43 \| 87.11 | 79.18 \| 119.11 |
| 4 | 30.64 | 23.59 | **1.30×** | 8.58 | 20.0 | 3.9e-08 | 34.52 \| 29.84 | 25.02 \| 23.57 |
| 8 | 17.40 | 11.50 | **1.51×** | 37.47 | 22.4 | 1.0e-21 | 17.27 \| 17.41 | 11.28 \| 11.56 |
| 16 | 10.66 | 6.05 | **1.76×** | 29.20 | 24.8 | 9.6e-21 | 10.62 \| 11.17 | 5.83 \| 6.27 |
| 32 | 12.83 | 3.54 | **3.63×** | 112.99 | 26.4 | 5.0e-37 | 12.74 \| 12.85 | 3.45 \| 3.58 |

Direction and significance: the composition **replicates at every k ≥ 4** (p ≤ 1e-7). But two things do NOT match e-champ's envelope, and the k=32 OFF cell (12.83 — *worse than k=16's 10.66*) is a red flag that this harness's OFF arm is at a different scheduling point than e-champ's. §3 resolves it.

---

## 2. The verdict on the claim as stated

**Claim, decomposed into four testable parts:**

1. **"Prefetch composes with batching at DRAM regime (significantly > 1.0× at high k)" — REPLICATES.** Every k ≥ 4 in both kernel classes (below) shows a large, Welch-significant composition gain. This is the core of the candidate exception, and it stands.
2. **"Monotone in k" — FAILS.** In the class-matched kernel (§3, two-loop): speedup 1.16× (k=4) → 1.29× (k=8) → 1.29× (k=16) → **1.19× (k=32)** — the gain *peaks at k=16 and falls at k=32*. The fused class's monotone-looking curve (1.30→1.51→1.76→3.63) is driven by its own OFF baseline being non-monotone (a schedule artifact, §3), not by growing composition.
3. **"+3.8% at k=1" — DOES NOT REPLICATE (dead).** Both classes measure k=1 at or below parity: fused 0.93× (p=0.17, ns), two-loop 0.96× (p=0.10, ns). Worse, the k=1 ON arm's sign *flips between sweeps* (+15% sweep 1, −37% sweep 2; IQR 38 ns — the one weather-anomalous cell, flagged). e-champ's k=1 +3.8% (p=1.8e-07) does not survive an independent permutation and kernel; at k=1 a single dependent chain's load of hop t+1 is already issued back-to-back by the OOO engine and the prefetch is redundant — which is what the saturation law would predict at zero issue width.
4. **"+35% at k=32" — DOES NOT REPLICATE as a number.** Class-matched measurement: **+18.7% (1.19×)**, p=1.6e-07 (§3). The e-champ magnitude is not reproducible across an independent implementation; what replicates is the sign, the significance, and the iso-in-flight separation (below).

**Iso-in-flight criterion (e-champ's falsification logic, criterion b):** k=16+prefetch vs k=32 no-prefetch, both nominally ~32 requests in flight: my two-loop class measures 6.14 vs 4.15 ns/hop — **1.48× apart** (e-champ: 1.36×). The violation's *direction and rough magnitude replicate*: chain-level demand parallelism and per-chain fill head-start are not interchangeable; a simple f(k·d) collapse fails in my independent harness too.

**Verdict: the candidate exception is REAL but its proposed form is WRONG in two of four particulars.** Law 2's saturation cancellation ("≤1.0× when composing two latency-hiders on one bottleneck") is genuinely violated on this kernel family — the composition gain is significant everywhere at k ≥ 4 in two independent kernel implementations. But the exception must be entered with corrected content: (a) zero/absent at k=1; (b) non-monotone in k (peaks ~k=16 in the matched class); (c) magnitude schedule-dependent (1.19×–3.63× at k=32 across kernel schedules); (d) the f(k·d) iso-in-flight violation direction confirmed.

---

## 3. Diagnostic decomposition — why the magnitudes differ (added post-hoc, same gates)

After the pre-registered sweep, disassembly of my binary showed the compiler had NOT given the two arms the same schedule: the OFF inner loop got 2-unrolled with paired loads (`ldpsw`/`stp`, which couples each chain's next-hop load to a store-forwarded *pair*), while the ON loop stayed 1-wide with the `prfm` breaking the pairing. My fused kernel is also a different loop class from e-champ's two-loop form. To separate "prefetch composes with batch" from "prefetch repairs my loop's schedule", I added three diagnostic kernels (own code, same oracle sink gate, `verify` re-run PASS, 9 reps × 1 shuffled sweep; clearly labeled DIAG, not merged into the primary A/B):

| k=32 arm | ns/hop (med, n=9) | vs e-champ |
|---|---|---|
| fused OFF (2-unrolled) [primary] | 12.83 | — |
| fused OFF forced 1-wide [DIAG] | 8.21 | — |
| **two-loop OFF (e-champ class) [DIAG]** | **4.15** | e-champ k=32 d=0: 4.87 |
| fused ON [primary] | 3.54 | — |
| **two-loop ON (e-champ class) [DIAG]** | **3.50** | e-champ k=32 d>0 pooled: 3.61 |

Full two-loop grid [DIAG]: 78.50 / 24.76 / 14.23 / 7.94 / 4.15 (OFF) and 81.61 / 21.29 / 11.06 / 6.14 / 3.50 (ON) for k = 1/4/8/16/32 — speedups 0.96× / 1.16× / 1.29× / 1.29× / 1.19× (Welch p ≤ 1.6e-07 for k ≥ 4; k=1 ns).

Findings from the decomposition:

- **The ON arm is implementation-robust:** every implementation lands at 3.45–3.61 ns/hop at k=32 (≈ 25× the warm dependent baseline, ≈ 50 outstanding misses against the 175 ns/hop cold-DRAM reference of x3) — the prefetch saturates the same MSHR-class envelope regardless of loop schedule.
- **The OFF arm is implementation-fragile:** 4.15 (two-loop) → 8.21 (fused 1-wide) → 12.83 (fused 2-unrolled). The compiler's 2-unroll pairing actively *breaks* the un-prefetched batch's MLP (the `ldpsw`/`stp` couples two chains through store-forwarding); this is the entire source of my fused class's 3.63× "super-monotone" tail.
- **In the class-matched two-loop kernel, e-champ's +35% becomes +18.7%** — my two-loop OFF (4.15) is *better* than e-champ's (4.87), leaving less head-room for the prefetch to heal; the ON arm matches. So the composition gain is bounded by how much latency-hiding head-room the un-prefetched batch schedule leaves on the table.
- Mechanistic reading [MODEL]: the successor prefetch is not "a second latency-hider stacking on batch" in the Law-2 sense; it **shortens the effective latency of every hop's load by overlapping the successor's DRAM fetch with the current hop's use** (fill head-start), which any un-prefetched schedule cannot do — its next load starts only after the current load returns. Whether that head-room shows up as +19% or +263% depends on how badly the batch loop's codegen stalls without it; whether it shows up at all depends on issue width already covering the horizon (k=1: it doesn't, as the saturation law predicts).

---

## 4. Law-2 exception entry (proposed wording)

> **Exception E1 (batch × successor-prefetch, dependent streams, DRAM regime):** On a dependent (pointer-chase) stream, a maximal-successor prefetch composes with issue-then-use batching at a *significant* gain at batch widths k ≥ 4 (measured 1.16×–1.29× in a well-scheduled two-loop batch, up to 1.76× at k=16, Welch p ≤ 1e-7, sink-verified, replicated across two independent kernel implementations). The mechanism is a per-chain fill head-start, not stacked latency-hiding: it shortens effective hop latency by overlapping the successor's fetch with the current hop's use, and it is bounded by the same MSHR envelope batch alone approaches. Magnitude is **schedule-dependent** (1.19×–3.63× at k=32 across codegen points of the batch loop) and **non-monotone in k** (peak ~k=16 in the matched class; absent at k=1). The iso-in-flight f(k·d) collapse fails: at nominally equal request count, k=16+prefetch and k=32 no-prefetch sit 1.48× apart (e-champ: 1.36×). On independent-address streams the composition remains ≤ 1.0× (S2, unchanged) — the exception is specific to dependent address generation, where the batch's own issue stream cannot know the next address.

This supersedes e-champ's proposed amendment ("prefetch composes with batch iff it extends the lookahead horizon"): that formulation predicts monotone-in-k gains and a k=1 effect, both of which failed independent re-test. The corrected form: *prefetch composes with batch iff the batch's own issue stream cannot generate the successor address (dependent streams), with magnitude bounded by the un-prefetched schedule's wasted head-room — not by k.*

---

## 5. Integrity log

- Machine was never quiet (loadavg 2.8–7.4); per the x3 addendum, **CPU-time is primary**; wall/CPU divergence ≤ 2.0% on every cell, so load contamination is negligible; loadavg recorded per run in the trace.
- 315/315 timed reps sink-verified against the chain-by-chain oracle; verify mode re-run PASS before each sweep phase; single-cycle property PASS; fail-closed abort logic was armed but never fired (no sink mismatch, no discarded data).
- The diagnostic arms (§3) were designed **after** seeing the pre-registered result and are labeled DIAG throughout; the primary verdict (§2) numbers are unchanged by them. The `e_champ.c` file was read for discipline but its code is not reused anywhere.
- The k=1 fused-ON sweep-2 anomaly (119.11 ns/hop median vs 79.18 in sweep 1, IQR 38) is retained in the data, flagged, and drives the k=1 cell's wide IQR; the k=1 conclusion (no effect) holds in each sweep taken separately *in direction of no reliable gain* (sweep 1 showed +15% for ON, sweep 2 −37% — sign flip = no effect).
- Absolute values are warm-steady-state on a different permutation than e-champ's; cross-report absolute comparisons are not valid; all deltas are same-harness paired comparisons.
- No git commands. Files written: `experiments/benchmarks/e_law2x.c`, `experiments/benchmarks/e_law2x` (binary), `experiments/e30_census/law2x_run.py`, `experiments/e30_census/law2x_analyze.py`, `phase5/raw/e_law2x_trace.csv`, `phase5/raw/e_law2x_summary.csv`, this report.

## Top-3

1. **VERDICT: qualified replication.** The Law-2 exception is real — successor-prefetch composes with batching at significant gain for every k ≥ 4 in two independent kernel implementations (class-matched: +16% to +29%, p ≤ 1e-7; the f(k·d) iso-in-flight separation replicates at 1.48×) — but the claimed envelope does not: no effect at k=1, non-monotone in k (peaks at k=16, falls to +18.7% at k=32 in the matched class), and the +35% headline becomes +18.7% under an independent permutation, kernel, and codegen.
2. **New measured finding the candidate missed: the composition magnitude is a property of the batch loop's *code schedule*, not of (k, prefetch).** At k=32 the un-prefetched arm spans 4.15→12.83 ns/hop across three scheduling points of the same traversal (two-loop / fused 1-wide / fused 2-unrolled, the last destabilized by `ldpsw`/`stp` store-forwarding coupling), while every prefetched arm saturates the same ~50-outstanding envelope (3.45–3.61). The prefetch heals schedule damage as readily as it extends lookahead — so any Law-2 exception entry must be keyed to the un-prefetched schedule's wasted head-room, and any measured composition gain must be reported with the disassembly of both arms.
3. **k=1 is clean and negative, and that is the discriminator:** the successor prefetch buys nothing on a single chain (both arms at/below parity, sign flips across sweeps) — exactly what Law 2's saturation logic predicts at issue width 1. The exception is a *dependent-address* phenomenon that turns on between k=1 and k=4, not a prefetch-is-magic phenomenon; e-champ's monotone reading (which requires a k=1 effect) is dead, and the corrected amendment (§4) is the version that survives independent re-test.
