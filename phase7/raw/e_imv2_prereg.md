# E-IMV2 — PRE-REGISTRATION (stated before any measurement)

**Runner:** e-imv2 (Phase 7). **Mission:** re-test the IMV composition claim on its
native design point — a CHAINED (separate-chaining, dependent-address) hash table —
after e-imv (phase6) tested only a linear-probe table, an invalid refutation per
RT-ext2 §2.2 / Addendum 6 item 1.

This file is written BEFORE the harness is built and before any timing number exists.
It fixes the decision rule so the verdict cannot be fitted post hoc.

## Design point (fixed before measurement)

- Chained hash table, u32→u32. Bucket header array of node pointers + node chains;
  every hop after the bucket head is a DEPENDENT load (next-node pointer lives inside
  the current node's line).
- Chained layout with one key per node structurally defeats SIMD (each in-flight
  lookup's node is a separate address — a gather, not a vector). Per the mission, a
  SIMD-friendly chained variant is used: 4-key SoA nodes (IMV's Fig-4 tuple-node
  shape), 64-byte aligned. The dependent structure (chase through `next`) is fully
  preserved. This substitution is declared here, not discovered later.
- Primary table: 2^21 keys, ~2^19.25 4-key nodes ≈ 36 MB nodes + 0.5 MB bucket
  headers ("32 MB-class", above the M3's 16 MB L2 ⇒ DRAM regime).
  Secondary table (RT-ext2 falsifier asks ≥2 table sizes): 2^22 keys ≈ 72 MB nodes.
- 2^21 probes, 25% hit design (hits drawn from inserted keys; misses random u32),
  shuffled probe order; accidental-hit band gate ±5000 (e-imv convention); the real
  correctness gate is exact cross-arm sink+hitcount equality on the identical table.
- Batch structure (issue-then-use, the AMAC/GP/IMV class): probes processed in
  batches of k ∈ {1,4,8,16}; per round, all in-flight lookups stage their pending
  dependent load, then a use phase compares/advances. k=1 is the e-law2x-predicted
  null class (single dependent chain, no window); k≥4 is where the E1 class turned on.
- Arms (four noinline functions, identical structure, differing ONLY in the compare
  mechanism and the prefetch instruction):
  - A  scalar 4-compare, no prefetch
  - B  NEON 4-key compare (one CMEQ per node), no prefetch
  - C  B + software prefetch of the next chain node (successor prefetch, maximal
       legal lookahead = one hop; issued when the next pointer becomes known)
  - D  A + the identical prefetch (prefetch-only control)
- Prefetch semantics documented before measurement (e-law2x discipline): dependent
  traversal ⇒ structural lookahead cap is ONE hop. The arm axis is the equivalence
  class {off, maximal-successor}. Bucket-head prefetch at batch init (independent
  address) is present in ALL arms and is not an arm axis.

## Decision rule (fixed before measurement)

Primary metric: CPU time (CLOCK_PROCESS_CPUTIME_ID) ns/probe; wall recorded
secondary (loadavg-correction question answered offline). Paired per-rep ratios
within a phase (warm/cold), same rep index, per (arm, k) cell.

- **IMV composition SUPPORTED** iff geomean C/B > 1.05 with 95% log-t CI excluding
  1.0 at some k, in the primary run AND replicated in direction+significance in an
  independent confirmation run (different seed ⇒ different table and probes).
  (5% bar = RT-ext2 falsifier §5.2 = D3-3's original flip rule.)
- **Law-2 saturation SUPPORTED** iff C/B ≤ 1.0 point estimate at every k, or every
  CI straddles 1.0 with point estimates ≤ 1.0 — i.e., the composition is never
  resolvable above the bar.
- **GRAY** (neither): point estimates > 1.0 somewhere but ≤ 1.05 or CIs include
  1.0 ⇒ "no resolvable composition at this design point; burden of proof stays
  with the claim." This outcome does NOT validate IMV and does NOT cleanly
  re-confirm Law 2; it is reported as a null.
- Control D/A (same prefetch on scalar) and interaction (C/B)/(D/A) reported; if
  C/B > 1.05 but D/A shows the same gain, the effect is prefetch-generic, not
  IMV's SIMD-composition claim.
- B/A (SIMD effect) secondary: expected modest (compare-work saving on a
  load-latency-dominated walk).

## Protocol (fixed before measurement)

`taskpolicy -c utility` per process (D8/EV-1 clamp; macOS has no hard pinning —
named confound). One thread. 9 timed reps/phase primary + 2 untimed warm reps;
confirmation 7/7. Cold = 256 MB scrub before EVERY timed config run (isolation
between configs, not just reps). Per-rep circular-rotation variant order (stride
coprime with config count). Sink+hitcount gate fail-closed: expected values from an
independent oracle (sequential single-probe scalar walk); any mismatch ⇒ rep
discarded and process exits 2. Verify mode re-runs all arms × k against the oracle
plus chain-integrity (total keys walked == inserted, val[j]==key[j], sentinel lanes
untouchable) before any timed data. Loadavg recorded per launch; quiet-machine
threshold <12 (c2 convention) — if above, CPU-time primary and divergence check.
No Sattolo traversal here: no permutation cycle is walked (shuffles are placement
only, Fisher-Yates, splitmix64, campaign seed) — the Sattolo single-cycle check
does not apply and is not faked. No git commands. Raw → phase7/raw/e_imv2_*.csv.
