# P7-C-R1 preregistration — the radix-partition marginal ON the hash-join class
**Written BEFORE any timing number existed for this program.** Date: 2027-01-01.
Worker: P7-C (Phase 7 composition/audit lane). No git commands used.

## Question

The composed-program design (report `phase7/reports/P7-C-R1.md`) layers the
campaign's measured levers for hash-join and BFS: S7/S8 work-deletion,
radix-sort 2.5–3.1× (P7-X-RADIX, duplicate-fragile), Parquet-Select-class
selective extraction (P7DS3-1), batch/prefetch (E1 / E-BDL / X-BDL-GEN).
Every pair in the stack is either already measured on its class or classified
in advance. **Exactly one dependency link is unmeasured and cheap to close:**
the radix-PARTITION marginal on the hash-join probe class. X-RADIX measured
the sort segment (LSD8 vs std::sort, 2.77–3.08×); C4 measured work-deletion
on the join class (5.42–6.50× marginal); nothing measures what radix
partitioning of build+probe sides adds ON a hash-join probe, per-partition
L2-resident. This program measures that marginal.

## Arms (one program, one data build, identical logical work)

Reuse of `c4_comp.c` discipline: same seed 88172645463325252, same partial
Fisher-Yates dense-domain selection, same probe stream (exact 25% hits,
misses in-domain), same OA table layout, same PH direct-index tables,
same fail-closed sink gates, same QoS clamp / CPU-time-primary protocol.

| Arm | What it is | Lineage |
|---|---|---|
| A | fair OA linear-probe baseline, scalar (LF 0.5, DOM-sized table) | c4 arm A, unchanged |
| C | PH direct-index probe deletion over the dense domain | c4 arm C, unchanged |
| E | **radix-partitioned OA**: build and probe sides partitioned into P = 2^PART_BITS partitions by the TOP PART_BITS of `oa_hash(k)`; per-partition SoA sub-tables (LF 0.5 per partition, capacity = DOM/2^PART slots each); probe loop: sequential scan of probe partition pp, linear probe inside partition pp's sub-table only | radix-join (Balkesen-class) single-threaded, digit = top hash bits |
| F | **radix-partitioned PH**: same probe-side partitioning; per-partition direct-index slices of the same flat PH table (slice = DOM/2^PART entries, contiguous) | partitioning composed ON TOP of S7 deletion |

## Fixed configuration (no post-hoc tuning)

- PART_BITS: chosen so each per-partition SoA sub-table ≤ 2 MB
  (P-core L2 = 16 MB ⇒ partition locality):
  - 32 MB footprint (POOL_BITS 21, DOM 2^22, PH table 16 MB, build SoA 32 MB):
    **PART_BITS = 3** (8 partitions × 4 MB build SoA / 2 MB PH slice).
  - DRAM control (POOL_BITS 25, DOM 2^26, PH table 256 MB, build SoA 256 MB):
    **PART_BITS = 7** (128 partitions × 2 MB build SoA / 2 MB PH slice).
- NPROBE = 2^21 (32 MB) / 2^20 (DRAM), as c4. Reps n=7 per cache state,
  arm order rotated per rep. Warm = resident; cold = 256 MB scrub before
  every timed cold rep. ONE session (T1 single-session — weaker than
  X-RADIX's two; flagged, acceptable for a marginal probe, not a headline).
- Timed regions, fixed in advance:
  1. **probe-loop time** (primary for all marginals) — arm E and F time the
     probe loop only; the probe-side partition pass is timed separately.
  2. **partition-pass time** — timed once per rep for E and F, reported
     separately, and combined into the **episode total** = partition pass +
     probe loop (the honest end-to-end number; the partition pass is
     per-episode work exactly like a sort).
  3. Build-side partitioning (part of data build) is UNTIMED, cost recorded
     to stderr (c1/c2/c4 build convention), reported for amortization.

## Predictions (preregistered, [MODEL] class, from C4's own regime data)

- **E/A** (radix-partition marginal on the OA probe): ≥1.5× at BOTH footprints
  (mechanism: per-partition SoA tables are L2-resident; C4 measured OA
  8.6 ns/probe at 32 MB and 9.2 at 256 MB in the miss-throughput regime —
  the prediction is that grouping probes by partition converts DRAM-random
  into L2-random per probe).
- **F/C** (radix-partition marginal ON TOP of PH deletion): ≤1.1× warm at
  32 MB (C4's C arm already runs 1.9 ns/probe — near issue limit, no
  headroom for better locality); 1.2–2.0× at 256 MB (C4's C is 3.81 ns/probe
  there — DRAM-random, so L2-resident slices have real headroom).
- **E vs C**: C still wins the segment (work-deletion > locality), per C4.

## Decision rules (fixed before measurement)

- Statistics: paired per-rep ratios, geomean, 95% t-CI in log space
  (df=6, t=2.447), CPU time primary.
- **WIN**: geomean ratio ≥ 1.10 AND 95% CI excludes 1.0 from below.
- **NULL**: otherwise. **LOSS**: CI excludes 1.0 from above.
- Booking rule (fixed): the radix-partition marginal is a locality/residency
  lever (L4 class). Whatever it measures, it is booked ON its segment only,
  NEVER multiplied with X-RADIX's sort-segment 2.5–3.1× (different segments),
  and WITHIN the probe segment it is max()-booked against batch/prefetch
  (E1/E-BDL) as same-bottleneck latency/locality levers — at most one
  locality-hider per bottleneck (Law-2 signature, C1/C2/C4 measured).
- If E/A < 1.1 at both footprints: the radix-IN-JOIN lever dies on this
  class; the composed band's radix term reduces to the sort segment only.
- If F/C ≥ 1.2 at 256 MB: the composed 256 MB program gains a measured
  multiplicative link (partition × deletion); at 32 MB the link is max()-booked.
- Duplicate-heavy (SKEW) cells are OUT OF SCOPE here (X-RADIX's inversion is
  already measured on the sort segment; this program has distinct keys by
  construction). Multi-match/directory variant stays in the model's _pending.

## Falsification of the composed band

The composed band in P7-C-R1.md is falsified for the hash-join class if:
(a) E/A < 1.1 AND F/C < 1.1 at both footprints (radix contributes nothing
on the join class), or (b) F/C > 1.1 at 32 MB too (batch/locality composes
multiplicatively even after deletion — amends the Law-3 subsumption reading).

Raw data: `phase7/raw/p7cr1_runs_{32mb,dram}.csv` + sinks files. Harness:
`experiments/benchmarks/p7cr1_comp.c`. No other report file is written by
this run; results land ONLY in `phase7/reports/P7-C-R1.md`.

---
## AMENDMENT 1 (pre-measurement — no timing number exists yet; c4 prereg discipline)

Structural identity found while writing the harness: for the dense-domain
direct index, partitioning by key top-bits is an addressing no-op —
`pp*PCAP + (k & (PCAP-1)) == k` exactly (pp = k >> (DOM_BITS-PART_BITS),
PCAP = DOM/2^PART_BITS). A "radix-partitioned PH" arm (F) is therefore
bit-congruent to flat arm C by construction; it is DROPPED as unbuildable-
as-a-distinct-arm and its prediction (F/C ≤ 1.1× at 32 MB) is settled as
1.0 BY IDENTITY, not by measurement. Radix's only live join-class slot is
on the non-deleted OA segment: arm E. Arms: A, C, E. All other fixed
configuration and decision rules unchanged.

---
## AMENDMENT 2 (bring-up log, before the FINAL sessions)

Two harness bugs found and fixed before the final (booked) runs:
1. `poff` was allocated in BYTES, not elements (129 B for 129 u64) —
   heap overflow at both footprints. Caught by AddressSanitizer on a debug
   build (the 32 MB bring-up run passed its sinks but wrote past the buffer;
   that run is ARCHIVED-INVALID, not booked). Fix verified: ASan clean at
   DRAM, zero ASan errors, sink sum bit-identical to c4's recorded run.
2. The cold episode block initially re-used arm E's probe-loop row label,
   double-counting E cold rows under one label; warm episode rows were
   missing. Fixed: episode-block probe rows are `E_radix_ep`, and warm
   episodes are now emitted (`E_episode,warm`).
All decision rules unchanged. Final booked runs: `p7cr1_runs_32mb.csv`,
`p7cr1_runs_dram.csv` (both produced by the fixed binary; earlier runs
discarded).
