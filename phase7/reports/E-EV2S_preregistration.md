# E-EV2S — pre-registration (written BEFORE any timed measurement)

**Timestamp of this file:** 2027-01-01T09:26Z (before harness compile, before verify,
before calibration, before any timed rep). Runner: E-EV2S, Phase 7.
**Purpose:** EV-2 software substitute per D11F-3 (phase6/d11-auto6.md): a
delay-injection slack probe deciding the E1 mechanism question (phase6/e-law2x.md
§3–§4) by perturbation, without PMU counters (EV-2 environment-blocked,
phase5/EXPERIMENTS.md).

## Question on trial

At (batch k=32, dependent Sattolo chase, DRAM-resident, well-scheduled two-loop
class), the maximal-successor prefetch arm ON beats the bare arm OFF
(e-law2x class-matched: 3.50 vs 4.15 ns/hop). Two mechanisms are on trial:

- **M-H (lookahead/MSHR-horizon extension)** — the superseded e-champ form:
  ON wins because it keeps ~2 requests in flight per chain, i.e. a deeper
  lookahead horizon / higher MSHR occupancy, raising sustainable memory
  parallelism.
- **M-S (fill head-start / schedule-heal)** — e-law2x's corrected form: ON wins
  because the successor line fetch is issued into the otherwise-idle inter-visit
  window (≈ one full batch round ≈ k·t_iter), shortening each chain's effective
  memory exposure; the gain is bounded by the un-prefetched schedule's wasted
  window, not by extra sustained parallelism.

## The probe

Inject controlled extra latency into the address stream as **padding hops**:
after a chain's staged load returns its value s (the next node index) and BEFORE
the next real dependent load of that chain, execute a chain of P data-dependent
loads through a small L1-resident pad table (4 KiB), seeded from s, result
folded into a per-chain pad accumulator (never into the traversal). Pads are
L1 hits: they add serialized load-use latency (~1–1.5 ns/hop, calibrated
separately) **without consuming MSHR entries** — pure address-stream latency,
identically placed in BOTH arms. In arm ON the prefetch is issued at the
earliest legal point (immediately after s arrives, BEFORE the pads — maximal
successor class, same semantics as e-law2x); the pads then extend the fill
window between prefetch issue and the demand load. In arm OFF the pads sit in
the same window with no prefetch.

- Injection levels P ∈ {0, 2, 4, 8, 16} (injected serial latency per visit
  ≈ P·t_pad; t_pad calibrated by a standalone pad-only dependent chain;
  expected ~2.5–25 ns — the low end of D11F-3's 0/25/50/100 band; the high end
  is excluded a priori because P ≥ 32 pads/visit turns the probe into an
  issue-throughput benchmark that saturates both arms identically — a confound,
  not a signal; noted here before measurement).
- Primary grid: k=32, arms {off, on}, both P grids, 9 timed reps × 2
  time-separated seeded-shuffled sweeps = 18 reps/cell.
- DIAG (single sweep, 9 reps/cell, labeled DIAG, never merged into the primary
  verdict): k=16 at the same P grid; and a DRAM-class single pad load per visit
  (64 MiB second table, P=1-equivalent) at k=32 both arms — this variant DOES
  occupy MSHRs and tests the envelope-pressure interaction.
- Protocol: `taskpolicy -c utility` per process, 2 untimed warm reps, CPU-time
  (CLOCK_PROCESS_CPUTIME_ID) primary metric (machine not quiet: loadavg 2.7 at
  session start; x3 addendum rule 3), loadavg recorded per launch, wall time
  logged, sink-verified fail-closed against a pad-aware chain-by-chain oracle,
  Sattolo single-cycle property verified at runtime, fresh RNG family (PCG-XSH-RR
  — neither e-champ's xorshift64* nor e-law2x's splitmix64) ⇒ independent
  permutation.

## Pre-registered signatures (stated before measurement)

Let delta(P) = ns/hop(OFF, P) − ns/hop(ON, P), and let T = P·t_pad be the
calibrated injected serial latency. Both curves rise with T eventually (pads are
mandatory work); the discriminator is the SHAPE of delta(P) in the
pre-saturation region.

- **SIG-H (horizon-extension mechanism):** the ON arm's response slope is
  strictly smaller than OFF's, and delta(P) GROWS with P — the deeper horizon
  converts injected latency into additional hidden parallelism, so the
  composition gain widens as more latency must be hidden. Decision: SIG-H iff
  delta(P_max) > delta(0) with Welch p < 0.01 AND the fitted ON slope < OFF
  slope over the pre-saturation levels.
- **SIG-S (fill head-start / schedule-heal mechanism):** delta(P) is flat or
  DECREASING in P from the start; the curves converge (delta → 0) as the pads
  fill the idle window — the injected latency occupies exactly the window the
  prefetch was exploiting, so once the window is full of mandatory work both
  arms are window-bound and the prefetch has nothing left to overlap.
  Decision: SIG-S iff delta is monotone non-increasing within noise AND
  delta(P_max) < delta(0) with Welch p < 0.01.
- **SIG-0 (null / parallel):** delta(P) constant ≈ delta(0) at every P (both
  curves parallel). This would mean the injected latency is absorbed identically
  by both arms and the probe does not separate the mechanisms at these levels —
  an honest negative, reported as such.
- Caveat registered in advance: pad issue-throughput cost (≈ P loads/visit × k
  chains per round) grows the round time in BOTH arms identically and pushes
  toward convergence at high P under EITHER mechanism; the calibration kernels
  (standalone serial pad chain; batch-32 pad-only chain) quantify that shared
  component so the arm-discriminating region can be identified honestly. The
  DRAM-pad DIAG arm is the second lens: under M-H, added MSHR pressure should
  erode ON's advantage (the deeper horizon is the thing being contested);
  under M-S it should leave the advantage roughly intact.

Whichever signature the data matches is decided AFTER measurement, in
phase7/reports/E-EV2S.md, against the exact wording above.
