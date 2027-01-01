# P7-C-R1 — The work-deletion stack: a composed-program design for hash-join and BFS, with every pair classified, one link measured, and the cheapest verification run

**Worker:** P7-C (Phase 7 composition/audit lane) · **Date:** 2027-01-01
**Machine:** Apple M3, macOS 27.0.1, Apple clang 21.0.0, `cc -O2 -arch arm64`, one thread, `taskpolicy -c utility`, CPU time primary (x3/d8-os5 protocol).
**Preregistration:** `phase7/raw/p7cr1_prereg.md` — written BEFORE any timing number existed, with fixed arms, fixed PART_BITS, fixed predictions, and fixed decision rules; two dated pre-measurement amendments (F-arm structural identity; bring-up bug log incl. an AddressSanitizer-caught heap overflow in the first build).
**Raw data:** `phase7/raw/p7cr1_runs_{32mb,dram}.csv` + `p7cr1_sinks_{32mb,dram}.txt` (final booked sessions: load1 ≈ 2.5–2.9; an earlier heavily-loaded session at load1 36–43 was re-run and discarded before booking).
**Harness/analysis:** `experiments/benchmarks/p7cr1_comp.c`, `p7cr1_analyze.py`. **No git commands used. This is the only report file written.**

---

## 0. The question

Design (then cheaply verify the one unmeasured link in it) the **composed
program** for hash-join and BFS that layers the campaign's measured levers
without double counting:

- **S7/S8 work-deletion** (perfect-hash probe deletion, 5.42–6.50× marginal
  measured ON the hash-join class by C4; pricing-loops/incremental class,
  e-wdcensus-gated);
- **radix-sort 2.5–3.1×** (P7-X-RADIX, [MEASURED, REPLICATED], LSD8 vs fair
  `std::sort`, **duplicate-fragile**: 0.40× — a 2.5× loss — on SKEW-DUP);
- **Parquet-Select-class selective extraction** (P7DS3-1: select-on-encoded-
  values without decode; 2.2–4.6× typical, 1.8× at selectivity 1.0, up to 10×;
  single-threaded; **x86-conditional** — BMI2 PEXT/PDEP, absent on ARM);
- **batch/prefetch** (E1 successor-prefetch 1.16–1.29× at k=8..16, the one
  qualified Law-2 exception; E-BDL pass 1.90× synthetic but 0.92–1.02× NULL on
  the real probe; manual branchy batch16 1.47× [1.32, 1.87] on the real probe).

Iron rule: never multiply speedups measured on different workloads or
baselines; keep T1/T2/T3 separate; label evidence classes.

## 1. The anchors this design is built from (all carried, none re-derived)

| Anchor | Value | Class | Source |
|---|---|---|---|
| Fair-baseline portfolio (CSR+SIMD+batch16) vs OA, hash-join shape | **0.38× (DRAM) / 0.77–0.80× (32 MB)** — NEGATIVE | MEASURED (quiet, CPU-time) | C4 §4 |
| PH probe-deletion marginal ON the portfolio | **5.42× warm / 6.29× cold / 6.45–6.50× DRAM** | MEASURED on class | C4 §4 |
| Total fair OA → PH | **4.33 [4.02,4.67] warm / 4.82 [4.36,5.33] cold / 2.45–2.48 DRAM** | MEASURED on class | C4 §4 |
| Batch after deletion (subsumption) | **0.93× warm / 0.53× cold / 0.58–0.60× DRAM** | MEASURED on class | C4 §4 |
| Probe regime law (L7) | probes are miss-THROUGHPUT-bound (OA 9.2 ns/probe at 256 MB); latency regime exists only for dependent chases | MEASURED | C4 §5.4 |
| BFS: CSR layout | **2.83–3.10×** | MEASURED on class | C1 |
| BFS: SIMD after CSR / batch32+prefetch / total | 1.05–1.07× / 1.12× / **3.40–3.63× total** | MEASURED on class | C1 |
| BFS: prefetch-only arm | **1.20× [1.10,1.26]**; all batch/BDL-forms NULL (pattern absent) | MEASURED on class | P7-X-BDL-GEN |
| Hash-join real probe: manual branchy batch16 / BDL pass | **1.47× [1.32,1.87]** / 0.92–1.02× NULL | MEASURED on class | P7-X-BDL-GEN |
| E1 successor prefetch × batch, dependent streams | 1.16–1.29× at k=8..16 (qualified Law-2 exception) | MEASURED | e-law2x |
| LSD8 radix vs fair std::sort, random u64 | **2.77–3.08×**; **0.40× on duplicate-heavy** | MEASURED, REPLICATED | P7-X-RADIX |
| Parquet-Select selective scan | 2.2–4.6× typical / 1.8× at σ=1.0 / ≤10×; zero preprocessing; PEXT/PDEP only | MEASURED (third-party, x86, single-thread) | P7DS3-1 |
| Work-deletion census (which segments are deletion-eligible) | probe-shaped: ~100% of hash-join/JSON hot loops; ~0% of affine-DFG kernels | MEASURED (structure + hot-path) | e-wdcensus |
| Serial-chain batch (the other end of the axis) | 18.1× at true DRAM chase | MEASURED, pinned | X3 |

## 2. Pair classification: multiplicative vs max() vs subsumption vs identity

The composition laws used, as demoted by RT-ext2 (measured regularities, not
universal laws): **L3** work-deletion composes multiplicatively forward and
subsumes latency-hiding in reverse; **L2** batch×prefetch ≈ 0.95× with the E1
dependent-stream exception; **L5** layout-unlocks-SIMD coefficient scales with
the vectorizable fraction; **L4/HE13** composition is NOT associative — the
marginal of technique k depends on the set already applied, so re-measure
after every composition step; **L7** probe segments are throughput-bound.
Segment scoping is the anti-double-count device: **levers on DIFFERENT
segments of one program multiply; levers on the SAME segment are max()-booked
(one per bottleneck) unless measured jointly as a marginal.**

| Pair | Composition | Basis |
|---|---|---|
| S7 deletion × (S1,S2,S4) portfolio | **Multiplicative forward** — booked as the on-portfolio marginal, measured jointly in one program (never the 19.64× two-experiment product) | C4 [MEASURED] |
| S7 × S8 (two deletion mechanisms) | **max() within a segment** (both delete the same probe/enumerate work; two deletions of one probe do not stack); **multiplicative across segments** (S8's habitat is update/maintenance episodes the semi-join doesn't have) | L3 + e-wdcensus [MEASURED-census] |
| S7 × batch/prefetch (S2/S3/E1/E-BDL) | **Subsumption in reverse** — batch/prefetch AFTER deletion ≤1.0 (0.53–0.98× measured, twice); batch is booked only on residual chains where deletion did NOT fire | C2, C4 [MEASURED] |
| Radix-SORT (X-RADIX) × pipeline | **Multiplicative across segments** — its 2.5–3.1× applies to the sort/partition time-slice only, distribution-gated (0.40× cell) | P7-X-RADIX [MEASURED] |
| Radix-PARTITION × S7 deletion on a dense domain | **Identity no-op**: partition-by-key-top-bits is bit-congruent to the flat direct index (`pp·PCAP + (k mod PCAP) ≡ k`); there is nothing to compose — proved, then not built | This report [MODEL→proof] |
| Radix-PARTITION × OA probe (non-deleted variants) | **Measured ≤1.0× end-to-end** on this class (§5) — locality lever, max()-booked against batch/prefetch in the same segment, and it loses | This report [MEASURED] |
| Parquet-Select × S5 compressed execution | **max()** — same segment (scan), same mechanism class (read fewer bytes); never both | P7DS3-1 + d6-algo4 boundary |
| Parquet-Select × S7 | **Multiplicative across segments** (scan-byte deletion vs probe-work deletion — different work deleted) with one shared flag: both are Law-3 deletions, so the pipeline-level product is legitimate only because the segments are disjoint | L3 + segment scoping |
| S1 × S4 (layout × SIMD) | **Multiplicative forward**, coefficient gated by L5 (1.52–1.61× KV, 1.08–1.12× BFS); SIMD BEFORE layout is ≤1.0 (0.88–0.97×) — ordering is part of the design | C1, C2 [MEASURED] |
| S2 × S3 (batch × prefetch) | **CON 0.95×** generally; **exception E1**: fused successor-prefetch on dependent streams 1.16–1.29× at k=8..16 — booked only there | e-law2x [MEASURED] |
| Any two locality/latency levers on one probe segment (batch, prefetch, partition) | **max()** — at most one locality-hider per bottleneck (Law-2 signature, 3rd workload confirmation) | C1, C2, C4 [MEASURED] |
| Portfolio composition order | Not associative (S1+S2+S4 = 5.87× vs 5.67× re-ordered, measured) — the design fixes the order: **layout → SIMD → batch → (last) work-deletion**, and re-measures after every step | HE13 restored [MEASURED] |

## 3. The composed programs (dependency structure)

### 3.1 Hash-join: the work-deletion stack

```
 [encoded input columns]                        (Parquet-class storage, zero preprocessing)
        |
  (0) SELECTIVE EXTRACTION  ── segment: scan/filter ── Parquet-Select class
        |    deletes: scan of filtered-out encoded rows. x86-only evidence.
        |    max() with S5. On M3: NOT MEASURED (no PEXT) → 1.0 in measured-only band.
        v
  (1) PARTITION / SORT       ── segment: pre-join ── X-RADIX LSD8, distribution-gated
        |    booked ONLY if the program has a real sort stage; as a join-partition
        |    operator measured ≤1.0× end-to-end (§5) → NOT booked on the probe.
        v
  (2) BUILD: PH direct index over dense domain (S7 structure)   [untimed build, amortization recorded]
        |
  (3) PROBE  ── S7 deletion fires here; measured marginal on portfolio 5.42–6.50×
        |    after deletion: batch/prefetch ≤1.0 — NOTHING to hide (L7).
        v
  (4) RESIDUAL CHAINS  ── only the duplicate-key (directory) variant has these:
        |    manual branchy batch16 1.47× (measured on the real probe form);
        |    BDL pass 1.0× (NULL) — pass form cannot express the branchy shape.
        v
  (5) EPISODE/UPDATE  ── S8 incremental-maintenance slot; unmeasured on this
             program → 1.0 measured-only; if-transfers bucket (≤4× class).
```

Dependency edges that are binding: (0) before (3) — extraction shrinks the
probe stream, so S7's marginal is measured on the POST-extraction stream
(re-measure after composition, HE13); (1) is optional and pays only where a
sort exists anyway; (2) must precede (3) by construction; (4) exists only in
the directory variant; (5) composes with everything (different episodes).

### 3.2 BFS: the layout-led stack (deletion-poor, locality-lean)

```
 [edge list] 
   |
 (1) CSR CONSTRUCTION  ── counting/radix sort by source (S1 structure build)
   |    X-RADIX's 2.5–3.1× applies to THIS build episode if timed; amortized
   |    to ~0 for repeated traversals (steady-state convention) → 1.0 booked.
   v
 (2) TRAVERSAL on CSR  ── S1 layout 2.83–3.10×  [MEASURED]
   |      → SIMD after layout 1.05–1.07× (L5 coefficient ~1.08–1.12 on BFS) [MEASURED]
   |      → prefetch 1.12× (C1 arm D, measured WITH batch32) / 1.20× prefetch-only
   |        [X-BDL-GEN]; batch forms and BDL pass NULL (pattern absent) [MEASURED]
   |      → max(): C1's total 3.40–3.63× IS the measured composed value;
   |        the 1.20× prefetch-only arm is an alternative, NOT stacked on it.
   v
 (3) S8 slot (frontier work-deletion: direction-switching / visited-recheck
     deletion) — NOT MEASURED in campaign → 1.0 measured-only, if-transfers.
```

BFS has no dense key domain and no load-fed address recurrence: S7 direct
deletion is inapplicable by structure (not by failure of nerve), and X-BDL-GEN
measured the pass rejecting every BFS loop. BFS's honest composed value is
therefore almost entirely the layout lever — the extreme end of the X2
representation continuum.

## 4. Predicted composed bands (explicit arithmetic, no cross-workload products)

**Hash-join, measured-only, fair OA baseline, quiet CPU-time protocol, M3
(ARM — Parquet-Select = 1.0 by non-measurability, batch = 1.0 by measured
subsumption):**

| Segment | Lever | Multiplier | Segment share of episode |
|---|---|---|---|
| probe (≈100% of C4's timed region) | S7 deletion on portfolio | 4.33–4.82× (32 MB), 2.45–2.48× (DRAM) | ~85–100% |
| sort/partition | X-RADIX (only if a sort stage exists) | 2.77–3.08× | 0% (semi-join: none) |

**Predicted measured-only composed band: 2.4–4.9×** — the probe segment IS
the workload, and C4's on-class total is the bound. There is no radix term and
no batch term left to add on this class (§5: radix-partition ≤1.0× measured;
batch subsumed 0.53–0.98× measured). This session's replication of the C4
anchor: A/C = 5.21 [4.69,5.82] warm / 6.10 [5.77,6.45] cold (32 MB), 2.70
[2.60,2.81] warm / 2.41 [2.18,2.66] cold (DRAM) — direction replicated at both
footprints; the 32 MB warm point sits above C4's CI (named confound: the
uncore/frequency axis is uncontrolled on this OS, d8-os5; use C4's range as
the conservative anchor and this as the same-day replication).

**Hash-join, if-transfers-hold (x86 + extraction + S8 + directory variant),
with all four flags named:** Parquet-Select 2.2–4.6× on the scan segment
(x86-conditional, σ≤25%, never × S5) × probe 2.4–4.9× × residual-chain batch
1.47× only where deletion didn't fire × S8 up to 4× on update-heavy episodes
(census-gated) → **≈ 6–15× on selective, update-heavy episodes**. This is the
honest successor of the retired 19.64×: smaller, because C4 collapsed the
portfolio term (0.38–0.80×) that the old product silently double-counted.

**BFS, measured-only: 3.4–3.7×** (C1 total 3.40–3.63× measured on class;
X-BDL-GEN's 1.20× prefetch arm is consistent, not stacked). **If-transfers
(S8-class frontier work-deletion, MODEL): 4.5–7×**, unmeasured, flagged.

Neither class crosses 10× measured-only. The crossing on the hash-join class
requires the x86 extraction link, an S8-class update episode, or the
unmeasured directory variant — each is a separate experiment, none is a
multiplication of the others' numbers.

## 5. The cheapest verifying experiment — designed, preregistered, and RUN

The stack had exactly one unmeasured link that was cheap: **the
radix-partition marginal ON the join class** (X-RADIX measured the sort
segment; C4 measured deletion; nothing measured radix-in-join). Preregistered
(`phase7/raw/p7cr1_prereg.md`, fixed PART_BITS = 3 (32 MB) / 7 (DRAM) for
≤2 MB per-partition slices, n=7, paired log-t CIs, WIN ≥1.10 with CI excluding
1.0), then run as a C4-derived 3-arm ladder: **A** fair OA (unchanged c4 arm),
**C** PH direct index (unchanged c4 arm), **E** radix-partitioned OA
(build+probe sides partitioned by top hash bits, per-partition L2-resident
sub-tables, probe loop scans probe partition pp and linear-probes only pp's
slice; partition pass timed separately; episode = partition + probe).
Predictions preregistered: E/A ≥1.5× both footprints; partitioned-PH ≡ flat
(identity, amendment 1). Sinks: value-sum + hit-count identical across arms on
every rep; sums bit-identical to C4's recorded runs (same logical stream —
free cross-harness check); ASan-clean build (bring-up caught a real heap
overflow, archived-invalid, re-run).

**Results (final booked sessions, load1 ≈ 2.5–2.9; speedups, paired per-rep
geomean, 95% log-t CI, n=7, CPU-time primary):**

| Quantity | 32 MB warm | 32 MB cold | DRAM warm | DRAM cold |
|---|---|---|---|---|
| E/A radix-partition marginal (probe loop only) | **1.152 [1.085,1.223]** | 1.143 [1.103,1.184] | 0.970 [0.920,1.022] | **0.900 [0.855,0.947] LOSS** |
| E/A episode total (incl. partition pass) | 0.985 [0.933,1.041] | 0.971 [0.936,1.005] | **0.880 [0.842,0.922] LOSS** | **0.852 [0.805,0.901] LOSS** |
| A/C PH total (C4 replication) | 5.21 [4.69,5.82] | 6.10 [5.77,6.45] | 2.70 [2.60,2.81] | 2.41 [2.18,2.66] |
| E/C (radix-partitioned vs deleted) | 0.221 | 0.187 | 0.358 | 0.413 |
| partition pass share of E episode | 15.2% | 15.3% | 8.1% | 8.0% |

Per-arm ns/probe (32 MB warm): A 8.17, C 1.54, E 7.02 (probe loop); DRAM warm:
A 9.86, C 3.54, E 10.44.

**Verdicts (per the preregistered rules):**

1. **The locality prediction is FALSIFIED.** Prereg predicted E/A ≥1.5× at
   both footprints; measured: 1.15×/1.14× at 32 MB (probe loop only — real,
   significant, but half the prediction) and 0.97×/0.90× at DRAM (no gain, or
   a loss). L7 explains it: probe streams are miss-THROUGHPUT-bound; the OoO
   core already overlaps DRAM misses (A: 9.86 ns/probe at 256 MB ≈ its 32 MB
   self), and partitioning adds no memory-level parallelism — it can only add
   digit-recompute and wrap arithmetic.
2. **End-to-end, radix-partitioning is ≤1.0× on the hash-join class at both
   footprints** (0.985/0.971 at 32 MB; 0.880/0.852 LOSS at DRAM): the
   partition pass eats the entire probe-loop gain at 32 MB and overshoots at
   256 MB. Booked: **not a composed-program lever on this class.** The X-RADIX
   2.5–3.1× lever stays confined to the sort segment, distribution-gated.
3. **Partitioned-PH ≡ flat PH** (identity, not measurement): on a dense domain
   there is no locality left to buy after deletion — S7 already deleted the
   work that locality levers would hide. E remains 2.7–5.3× SLOWER than C.
   This is the composition design's cleanest structural result: **after
   work-deletion, the segment is locality-immune, and before deletion,
   locality levers max()-book against each other.**
4. **C4's A/C anchor replicates** at both footprints (direction; DRAM within
   CI; 32 MB warm point above C4's CI, frequency-axis confound named).

## 6. Honest caveats

- **T1 everywhere:** one machine, one compiler, one workload family per
  anchor; BFS numbers from C1/X-BDL-GEN are single-session-class (RT-ext4
  downgraded C1 ratio claims to [MEASURED, single-session, no-CI]). This
  session adds a single-session marginal (n=7, CIs given); X-RADIX's
  two-session replication discipline was not applied here.
- **No PMU** (EV-2 environment-blocked): the L7 throughput-bound reading is
  mechanism inference from C4's audited numbers, not counter-verified here.
- **Parquet-Select is x86-conditional**; on this ARM machine the extraction
  link is unmeasurable as specified (software PEXT emulation ~100× slower per
  P7DS3-1). Its slot in the measured-only band is 1.0, honestly.
- **Semi-join shape:** distinct build keys; the duplicate-key directory
  variant remains unmeasured (C4's queued follow-up) — the 1.47× residual-batch
  figure transfers from the branchy-probe form, not from a measured directory.
- **Load confound handled but present:** an earlier session ran at load1
  36–43 (rt-c5's exact poisoned regime); it was discarded and re-run at load1
  ≈2.5–2.9 before booking. CPU-time primary + wall/CPU divergence ≤1.1 in all
  booked sessions.
- The radix-PARTITION result is scoped to THIS partition width (≤2 MB slices,
  prereg-fixed); a partition-count sweep was out of scope — the ≤1.0×
  end-to-end verdict with a 15%/8% pass cost is robust to moderate width
  changes only in the direction of smaller passes (pass cost scales down,
  probe-loop gain measured ≤1.2× bounds the upside at ~1.15× even free).

## 7. TOP-3

1. **Radix-in-join is measured dead on the hash-join class — the composed
   band's radix term reduces to the sort segment.** Partitioning build+probe
   sides (single-threaded radix-join shape) buys 1.15× on the probe loop at
   32 MB, ≤1.0× end-to-end at both footprints, and an outright 0.85–0.88× LOSS
   at 256 MB; partitioned-PH is an algebraic identity with flat PH. The
   2.5–3.1× X-RADIX lever is real but segment-confined and distribution-gated.
   [MEASURED, this session]
2. **The stack's law, now measured on a third class: after work-deletion the
   probe segment is locality-immune; before deletion, locality levers
   max()-book against each other.** Deletion removes the work locality would
   hide (batch 0.53–0.98× after deletion, C2+C4; BDL pass 1.0× and partition
   1.0× on the deleted segment, X-BDL-GEN + this session); deletion composes
   multiplicatively forward only. The design consequence is the fixed order:
   layout → SIMD → batch → work-deletion LAST, and it is the cheapest lever in
   the stack per unit of gain.
3. **The honest composed bands: hash-join 2.4–4.9× measured-only (6–15×
   if-transfers on x86 with selective extraction + update-heavy S8 episodes,
   four named flags); BFS 3.4–3.7× measured-only (4.5–7× if S8-class frontier
   work-deletion transfers, MODEL).** Neither crosses 10× from measured parts;
   the crossing paths are each one separate experiment (x86 extraction link,
   directory variant, S8 on BFS), not multiplications of existing numbers.

## 8. Provenance

- Harness: `experiments/benchmarks/p7cr1_comp.c` (derivative of c4_comp.c;
  ASan-verified final build; bring-up bugs and the archived-invalid loaded
  session logged in prereg amendments 1–2). Analyzer:
  `experiments/benchmarks/p7cr1_analyze.py`.
- Raw: `phase7/raw/p7cr1_runs_{32mb,dram}.csv`, `p7cr1_sinks_{32mb,dram}.txt`,
  `p7cr1_prereg.md` (with pre-measurement amendments).
- Anchors carried, not re-derived: C4, C1, X3, P7-X-RADIX, P7-X-BDL-GEN,
  P7DS3-1, e-wdcensus, e-law2x, phase6 SYNTHESIS addenda 5–8, and
  `phase6/hypergraph/{composition_model_v2.py, interaction_hypergraph_v2.json}`.
- Recommended model amendment (NOT applied here — one-report-file rule): move
  the hashjoin profile's radix-partition question from unexamined to measured
  ≤1.0× end-to-end / 0.85–0.88× DRAM, and record the dense-domain
  partitioned-PH identity as a composition-law corollary of L3+L7.
