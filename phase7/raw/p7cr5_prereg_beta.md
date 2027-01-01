# PREREQUISITE-FREE PREREGISTRATION — PR-β (P7-C-R5 Stack β)
# Duplicate-key directory hash-join stack, 4-technique:
# S7(PH directory) → E1(residual-chain batch16) → S8(update episode) → S1/S4(layout of entry slices)
# Fills the composition-model _pending item "duplicate-key (directory) variant"
# (phase6/hypergraph/composition_model_v2.py, hashjoin_chained_dram) and C4 §7's
# planned arm set. Written BEFORE any timing number exists; amendments dated only.

## 1. Base (carried, not re-measured)
- Harness: the C4 semi-join program (phase6/c4-comp.md lineage), same data
  generator, same 32 MB and DRAM footprints, same quiet CPU-time protocol.
- MODIFICATION (the point of the experiment): build keys NO LONGER distinct —
  payload multiplicity distribution fixed to geometric with mean 4 (frozen
  before any timing; same realization for every arm — one shared data file).
- C4 anchors carried: A/C (fair OA -> PH) 4.33 warm / 2.45-2.48 DRAM;
  portfolio-vs-OA 0.38-0.80 (negative); batch-after-deletion 0.53-0.98.

## 2. Arms (fixed now)
- A': fair OA hash table, chained duplicates (the fair baseline for this shape).
- B': S7 directory — perfect index over the dense key domain into per-key
  CONTIGUOUS entry slices (SoA payload layout = the S1/S4 layout lever inside
  the directory; no SIMD yet). Chain walk becomes a linear slice scan.
- C': B' + E1-class batch16, branchy manual form (P7-X-BDL-GEN's measured
  form) applied ONLY to the residual multi-match chain walk — the segment
  deletion did not remove.
- D': C' + S8 update episode: interleave k=1000 insert/delete transactions on
  the directory between probe episodes (episode time reported separately from
  probe time; k frozen before timing). This is the S8 slot measurement.

## 3. Preregistered predictions
- P1: B'/A' in [2.5, 4.0]x warm 32 MB (below C4's 4.33 — duplicate keys leave
  chain-walk work that deletion cannot remove; the deletion kills probe/misses,
  not match emission). DRAM band [1.5, 2.6]x.
- P2: C'/B' >= 1.15x iff chain-walk share of B' episode >= 30% (measured via
  per-phase timing INSIDE the program, not inferred); else C'/B' <= 1.05.
  Either way the phase-share rule is the decider, not the speedup.
- P3: batch on the MISS stream after directory deletion <= 1.0x (C4's
  subsumption, replicated on the duplicate-key shape).
- P4: D' update episode vs baseline OA update episode (A' insert/delete)
  in [1.0, 4.0]x — census-gated (e-wdcensus); if < 1.0x, S8 is booked 1.0 for
  this class and the directory's maintenance cost is charged against stack beta.

## 4. Decision rules (fixed now)
- WIN = >= 1.15 with 95% log-t CI excluding 1.0, n >= 7, paired per-rep geomean.
- Stack beta's composed value = A'->C' total (measured, one program), with the
  S8 episode term reported separately (different episode class; product only
  if episode and probe phases coexist in one workload AND both measured on it).
- If B'/A' < 1.5x warm: the directory does not transfer to duplicate keys —
  hash-join stack stays capped at C4's 2.4-4.9x (semi-join shape) and stack
  beta is CLOSED as a negative result (recorded in the model _pending item).

## 5. Verification standard
- Matched-pair output (sum of payload values) + match count identical across
  all arms on every rep; bit-identical to a pre-computed reference from A'
  run 1; program exits 1 on drift. ASan-clean build; bring-up log appended here.
- Data identical across arms: shared serialized input, loaded not generated.

## 6. Cost estimate
~1-2 days: directory structure ~200 LOC on the C4 harness; update episode ~100 LOC.
