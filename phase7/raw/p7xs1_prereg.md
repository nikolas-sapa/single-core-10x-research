# E-S1 — PRE-REGISTRATION (written BEFORE any timing number exists)

**Runner:** P7-X-S1 (Phase 7 experiment-engineer slot, S1 falsifier).
**Mission (P7-C-R7 §G3, cheapest falsifier, as amended by P7-G21's measured anchors):**
price dynamic-graph repair against the fair baseline — the campaign's per-epoch
CSR-BFS full recompute — on a 1e7-edge directed CSR graph, sweeping the update
batch size b from 1 to 1e4, and measure the repair-vs-rebuild crossover k*.
This file fixes the design point and the decision rule so the verdict cannot be
fitted post hoc. No timing has been run; only repo reading (P7-C-R7, P7-G21,
P7-G26, P7-X-ORDER, sibling `experiments/e_s2.c` harness), toolchain checks, and
compiles have occurred.

## Design point (fixed before measurement)

- **Graph + stream: byte-identical to the S2 sibling harness** (`experiments/e_s2.c`,
  shared per C-R7's "S1/S2 share harness code" ruling): NV = 2,000,000,
  NE = 10,000,000 directed edges (regular out-degree 5, random dst, xorshift64*
  fixed-seed), out-CSR + dual in-CSR + per-edge bookkeeping, edge liveness by
  per-slot flag byte, 4e5-edge pre-deleted insertion pool. One source s = 0,
  unit hop distances. Each epoch applies b random edits (50/50 insert/delete
  mixed stream; insertions revive a pool slot with a NEW random dst).
- **Epochs.** EPOCHS = 40 per pass; identical epoch/seed schedule per (b, rep)
  for every arm (paired identical edit streams).
- **Batch axis.** b ∈ {1, 2, 4, 6, 8, 16, 32, 64, 128, 256, 512, 1024, 2048,
  4096, 10000} edits/epoch (log-spaced 1..1e4 per the task; b = 6 included
  explicitly because the preregistered prediction names it). Delta ratio
  ρ = b/NE: the tested band spans ρ = 1e-7 .. 1e-3.
- **Arms (ONE unified flag-toggled binary, shared body — P7-G26-6 layout
  control; both repair arms and the oracle read the same CSR arrays):**
  - **A (rebuild-once):** apply the whole batch with no repair, then ONE full
    campaign-style CSR BFS re-run per epoch (level-synchronous queue swap,
    dead slots skipped). This is the task-specified fair baseline: "rebuild-once
    + batched edge-updates replayed with full re-run per epoch".
  - **B (hybrid-threshold dynamic repair):** per-edit incremental repair using
    the S2 change-propagation machinery (deletion: parent-edge break → FIFO
    label-correcting increase repair over the affected subtree with boundary
    in-CSR seeds; insertion: monotone FIFO decrease cascade), with the batch
    threshold rule: if b > k*, rebuild instead (arm A's path). The measured
    k* is located by the crossover sweep, not assumed.
  - **C (Even–Shiloach-class repair, optional per task; implemented):** per-edit
    repair with the classic ES level-decay wavefront for the decremental
    direction — on a tree-edge deletion the broken vertex is invalidated into a
    per-level bucket; buckets processed in increasing level; each vertex
    reattaches via an alive in-neighbor at level−1 or is invalidated and pushes
    its tree-children to the next bucket (each vertex reprocessed once per level
    increase, the ES work shape); insertions use the same monotone decrease
    cascade as B (ES incremental = decrease relaxation at unit weights). Same
    hybrid threshold rule as B. C's ratios are reported; C never decides the
    A-vs-B rule.
- **Exact-output gates (fail-closed, every epoch).** Mode `verify` replays the
  identical seeded stream and, after EVERY epoch (and the initial state),
  runs a from-scratch oracle BFS (independently structured: full dist re-init,
  frontier-copy sweep, no shared inner-loop code) into a fresh array and
  requires exact equality of the full 2e6-entry dist map. Any mismatch →
  diagnostics + exit 1; no timing is booked without a green verify. Every timed
  pass prints a final-pass dist sum + reached count; the driver asserts
  cross-arm sink equality within each block and verify-sink == block-sink for
  every arm (same stream ⇒ identical dist trajectory ⇒ identical sink,
  independent of arm or inner repeat count).

## Decision rule (fixed before measurement)

Primary metric: CPU time (`CLOCK_PROCESS_CPUTIME_ID`), whole pass, divided by
the preregistered inner-repeat count R (below) → per-pass CPU time. Wall clock
secondary (contamination gate only). Per (b, rep) one balanced order-decorrelated
block of SIX invocations: even reps A B C C B A, odd reps C B A A B C (ABBA
generalized to three arms; linear drift cancels per block; P7-G26-1). Each
invocation self-warms (one full untimed pass immediately before its timed pass —
X-ORDER Amendment-1, predecessor-free warm states). Paired unit = per-rep
difference of mean log per-pass CPU over the block's two invocations per arm.
n = 7 reps/session × 2 independent sessions (separate driver batches, spaced
≥ 10 min; identical seeds per rep index). Report per-session and pooled log-t
95% CIs (df = 6 / 13).

Let S_X(b) = T_A / T_X (X ∈ {B, C}) per-pass CPU ratio; T_A = arm A per-pass CPU.

1. **P1 (G21: ≥4× over full recompute at b ≤ 6): SUPPORTED iff S_B(b) ≥ 4 at
   EVERY b ∈ {1, 2, 4, 6} with 95% CI excluding 1.0 in the primary session AND
   direction + significance replicated in the confirmation session.**
   FALSIFIED at any tested b ≤ 6 where the CI includes values below 4 with
   point estimate < 4 (honest band booked). Note b = 1 in arm A is per-update
   rebuild (the literature's most naive baseline); the prediction is evaluated
   exactly as written against A as defined above, no baseline swapping.
2. **P2 (G21: dynamic LOSES vs rebuild at large batches; G21's measured 0.77×
   was against end-of-stream rebuild-once, a weaker baseline than our per-epoch
   A — declared mapping: our largest cell b = 10000): SUPPORTED iff there
   EXISTS a tested b with S_B(b) < 1 significantly (95% CI excluding 1.0), and
   the crossover is interior (repair wins at some smaller tested b).
   FALSIFIED if S_B(b) > 1 significantly at EVERY tested b (the 0.77×
   end-of-stream loss does not transfer to per-epoch-consumption BFS on this
   graph); GREY if no cell resolves (CIs all spanning 1.0).**
3. **Measured k\*: the crossover location = the largest tested b with S_B(b) > 1
   (CI excluding 1.0), bracketed by its tested neighbors; reported as a band
   [largest significant win, smallest significant loss] or "k* > 10000" /
   "no crossover" per P2's outcome. The G21-3 hybrid-threshold claim (interior
   optimum beats both pure strategies) is VALIDATED iff repair wins at some
   tested b1 and loses at some tested b2 > b1; KILLED if repair wins everywhere
   or loses everywhere in the tested range.**
4. **Arm C:** report S_C(b) and T_C/T_B per b with CIs. C is bookkeeping for the
   named-class comparison (does the classic wavefront beat/cost vs the FIFO
   label-correcting repair); the A-vs-B verdict is C-independent.
- MDE honesty (P7-G26-2): n = 7 paired resolves ≈ ±18%; all decision cells
  here expect multi-x effects; any cell whose CI spans 1.0 is reported
  unresolvable, never "≈1.0×".
- Layout band check (P7-G26-6): all arms share one binary body; claimed ratios
  are expected multi-x (far outside the ±2.5% codegen-swing band). If ANY
  decision ratio lands inside 0.9–1.1, a K ≥ 3 layout-stratified rebuild is
  mandatory before booking that cell; multi-x claims are exempt.
- No post-hoc subset selection of batch sizes or reps to decide. The full grid
  is reported.

## Inner-repeat schedule (clock-resolution control, fixed by shakeout)

Arm A passes cost ~40 full BFS runs (~2–3 s): R_A = 1. Arms B/C passes at small
b cost microseconds-to-milliseconds; to keep every timed window ≫ clock noise,
each B/C invocation repeats the WHOLE pass R(b) times (snapshot-restored,
identical seeded stream each repeat, real timed work throughout) and reports
total/R. R(b) is sized by an UNBOOKED shakeout pass (declared here) so each
timed window lands in ~0.2–1.5 s, then frozen into the driver table before
session 1 and identical for both sessions and all arms' pairing; shakeout
numbers are used ONLY to set R and are disclosed in the report. The sink gate
compares the final pass of each invocation, so cross-arm equality holds at any R.

## Amendment 0 (dated 2027-01-02, BEFORE any timing; applies to arm C only)

Bring-up on the sanitizer build found plain bucket-ES's documented pathology: a
disconnected subtree's candidate levels climb one level at a time to NV (the
O(n·m) worst case; observed as `ES level overflow` at 20k-vertex bring-up).
This is the exact phenomenon P7-G21-3 books ("ALL algorithms benefitted
considerably from introducing recomputation thresholds"). Arm C is therefore
implemented as the literature's practical ES-class form, SI/SES-style: each
single-edit ES repair carries a work counter (dequeues + in-edge scans) capped
at **CAP_C = NE/10 = 1e6 work units (~8% of one full rebuild)**; on breach the
repair aborts, the affected region stays invalidated, repairs are skipped for
the rest of that epoch, and ONE full rebuild restores exactness at epoch end
(deterministic; identical in verify and timed modes, so all gates hold). Arm B
keeps NO cap: its label-correcting repair terminates in one pass per affected
vertex (no level-climb exists in that formulation). The cap is part of C's
mechanism (a threshold-hybrid ES), disclosed here before measurement, and C
still never decides the A-vs-B rule.

## Amendment 1 (dated 2027-01-02, BEFORE session 1; derived ONLY from the declared unbooked shakeout, applied uniformly to all arms)

The unbooked shakeout (single invocations, rep 9, sizes only — disclosed in the
report) measured per-pass costs and showed the repair-vs-rebuild crossover does
NOT sit inside the task's stated 1..1e4 band on this workload (repair wins at
every shakeout cell ≤ 1e4), so the sweep is extended to LOCATE the measured k*:

- **Grid.** Decision cells (task band, unchanged): b ∈ {1, 2, 4, 6, 8, 16, 32,
  64, 128, 256, 512, 1024, 2048, 4096, 10000}. Crossover-localization cells
  (added): b ∈ {20000, 50000, 100000, 200000, 500000, 1000000}. The decision
  rules P1/P2 are evaluated on the decision cells; the localization cells feed
  only the k* bracket (rule 3), which now reads: k* = largest tested b (either
  cell class) with S_B(b) > 1 (95% CI excluding 1.0), bracketed by the smallest
  tested b with S_B < 1.
- **EPOCHS = 20** (was 40): halves session wall-time on the co-tenanted machine;
  the inference unit is the paired rep (n = 7 × 2 sessions), each pass still
  contains 20 consumption epochs, and the A-vs-B comparison is within-cell
  paired at identical epochs. Binary default updated to match.
- **Inner-repeat table R(b)** (window target ~0.2–1.5 s; frozen before session 1;
  identical both sessions; R_A = 1 at every b):
  - R_B: b ≤ 512 → 100; 1024 → 60; 2048 → 40; 4096 → 30; 10000 → 12; 20000 → 6;
    50000 → 3; b ≥ 100000 → 1.
  - R_C: b ≤ 512 → 80; 1024–2048 → 40; 4096 → 4; 10000 → 6; b ≥ 20000 → 1.
  (C's 4096 entry is smaller than its 10000 entry because capped-ES breach
  rebuilds make C's per-pass cost non-monotone in b — measured in the shakeout,
  reported as-is.)
- Batch limit in the binary raised 10000 → 2000000 (mechanical, no semantics).

## Amendment 3 (dated 2027-01-02, BEFORE any booked session; correctness fix found by the run's own gates)

First session-1 attempt (unbooked, discarded) hit a fail-closed gate violation at
b = 500000 rep 3: arm B's dist map diverged from the oracle (repair 9 vs oracle
11 at one vertex). Root cause (traced with the integrity checker + event trace,
kept in `experiments/e_s1.c` under `E_S1_CHK`/`E_S1_EDGE`/`E_S1_VERT`): when a
deleted tree edge's child reattaches via a PARALLEL edge from the same source
vertex, the same-level swap branch compared only the parent VERTEX
(`bw != par[x]`) and skipped the write, leaving `psl[x]` pointing at the deleted
edge; the stale slot surfaced as a wrong distance many epochs later. Fix: the
branch now fires on vertex OR slot mismatch (`bw != par[x] || bsl != psl[x]`).
The same latent defect exists in the sibling `e_s2.c` (del_repair is shared
lineage) — NOT touched by this worker (one-report rule); X-S2's own per-epoch
oracle gates protect its booked data (any fired instance would have failed their
gate), but the fix should be ported there. All session-1 rows booked before this
fix are VOID; session 1 restarts from scratch on the fixed binary. Arm C was
never affected (its reattach path writes par/psl unconditionally).

## Protocol (fixed before measurement)

- `taskpolicy -c utility` on every process; one thread; Apple clang `-O2`,
  single TU; no sleep-paced warm-up (warm passes are real work).
- **Quiet-machine gates (fail closed):** a block is booked only if EVERY
  invocation in it has wall/cpu ≤ 1.10 (CPU-time primary discipline); load1 is
  recorded per block. Co-tenant load on this shared machine is high at writing
  time (other agent sessions active, including sibling X-S2 runs); reps that
  fail the wall/cpu gate are RE-Run, never booked (max 4 tries per block, then
  the session pauses and the block is reported invalid). No load1 threshold is
  claimed beyond the wall/cpu gate; the measured load distribution is disclosed
  verbatim in the report. If the machine never yields gated reps, the session
  is reported blocked rather than booked contaminated.
- Sessions: two driver invocations ≥ 10 min apart; absolute cross-session
  comparisons banned (G26-D2); paired ratios are the only currency.
- Raw CSVs: `phase7/raw/e_s1_runs_s{1,2}.csv` (one row per invocation:
  session, mode, arm, batch, rep, blockpos, reps, cpu_ns, wall_ns, sink,
  reached, epochs, load1); verify log `e_s1_verify_s{1,2}.log` (per-epoch gate
  lines); session logs `e_s1_runs_s{1,2}.csv.log`.
- Analysis: `experiments/e_s1_analyze.py` — paired log-ratio stats, log-t CIs,
  per-b verdicts against the rules above; output booked in the report.
- No git commands. This prereg is amended only by dated logged addenda applied
  uniformly to all arms BEFORE the deciding measurement (X-ORDER Amendment-1
  discipline).
