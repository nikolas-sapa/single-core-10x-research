# P7-C-R5 — The higher-order combination program: every legal 3- and 4-technique stack over the MEASURED portfolio, classified pair-by-pair, with two preregistered cheapest experiments (Stack α: BFS, Stack β: duplicate-key directory join)

**Worker:** P7-C-R5 (Phase 7 composition/audit lane) · **Date:** 2027-01-01
**Machine context:** Apple M3, one thread, `taskpolicy -c utility`, CPU-time primary
(C4/d8-os5 protocol). **No git commands used. Report files written: this file +
two preregistration files in `phase7/raw/` (`p7cr5_prereg_alpha.md`,
`p7cr5_prereg_beta.md` — registration artifacts, not reports). No measurements run
this session; every number below is carried from a named source.**

---

## 0. The question, and deconfliction (what I may not re-research)

**Assignment:** design 3- and 4-technique stacks over the campaign MEASURED
portfolio (work-deletion S7/S8, batch/prefetch E1-class, layout/SIMD S1/S4,
radix-sort 2.5–3×, Parquet-Select extraction, representation switches X2-class),
with explicit dependency structure, max()-vs-multiplicative classification per
pair, and preregistered cheapest experiments for the two highest-value stacks.

**Deconfliction against the four prior composition/audit reports:**

- **P7-C-R1** already (a) classified the *subset* of pairs its two stacks needed
  (12 pairs, §2), (b) designed two composed programs (hash-join work-deletion
  stack; BFS layout-led stack), (c) measured the one unmeasured link it found
  cheap (radix-partition-in-join → ≤1.0× end-to-end, falsifying the locality
  prediction), and (d) established the design's central structural law: *after
  work-deletion the segment is locality-immune; before deletion, locality levers
  max()-book against each other.* Its BFS stack explicitly left the S8 slot
  "NOT MEASURED — 1.0 measured-only, if-transfers."
- **P7-C-R2** supplied the shared-budget (byte-account) theory: same-account
  levers add byte-savings, they do not multiply; products are legal only across
  disjoint traffic accounts; everything floors at the phase's non-traffic share.
- **P7-C-R3** covered the automation/tuner integration of the E-BDL measurement
  machinery (not composition design).
- **P7-C-R4** is the saturation meta-audit (coverage census), no stack content.

**Uncovered subproblem I therefore take (nearest UNCOVERED slice):** R1 designed
and partially verified *two* specific stacks but never enumerated the **stack
space itself** — which of the many 3- and 4-technique combinations over the six
portfolio families are legal at all, which are redundant by identity/subsumption,
and which is *highest-value*. Two specific higher-order questions are also open
and are the core of this report:

1. **The pair matrix is incomplete:** R1 classified 12 of 15 unordered pairs of
   the 6 portfolio families; 3 pairs (layout/SIMD × Parquet-Select, batch ×
   Parquet-Select, radix × Parquet-Select) were never classified, and several
   classified pairs gained new evidence since.
2. **Higher-order (third-order) marginals are unmeasured everywhere:** every
   campaign measurement to date prices a *first* marginal (A→B) or one
   composition step (A→B→C). Whether a lever *added later* survives a lever
   *added earlier* — e.g. does prefetch's 1.20× (X-BDL-GEN, BFS) survive once
   S8 frontier deletion changes which loads exist — is exactly the HE13
   non-associativity law at order 3, and only C4's A/B/C/D ladder touches it.
   Stack α and Stack β are designed to measure one third-order marginal each.

---

## 1. The MEASURED portfolio (six families; all carried, none re-derived)

Each family: canonical lever, measured value **on its own workload class**,
evidence class, the *segment* it lives in (the anti-double-count unit), and its
gating condition. No cross-workload products anywhere below.

| # | Family | Canonical lever & measured value | Class | Segment | Gate |
|---|---|---|---|---|---|
| L1 | **X2 representation switch** | edge-list→CSR on BFS (C1: A→C with SIMD 3.24×; the switch itself ≈3.1×); edge-list→CSR 5,300× headline (phase5 X2) | MEASURED | whole program | substrate-defining; prerequisite, not marginal |
| L2 | **S1/S4 layout + SIMD** | layout-unlocks-SIMD superadditive (5.46× chained; interaction 1.45×; SIMD-before-layout 0.88–0.97× — order binding) | MEASURED (replicated 4.11–4.2×) | dense/contiguous scan + probe stream | L5 coefficient = vectorizable fraction; layout FIRST |
| L3 | **E1 batch/prefetch** | batch16 branchy on real probe 1.47× [1.32,1.87]; prefetch-only BFS 1.20× [1.10,1.26]; E1 successor-prefetch × batch 1.16–1.29× (dependent chains); batch32+prefetch on BFS-C 1.12× | MEASURED | latency-bearing streams | Law-2 (≤1 latency-hider per bottleneck) with E1 dependent-stream exception; BDL pass NULL on real probes |
| L4 | **S7/S8 work-deletion** | PH probe deletion marginal ON portfolio 5.42× warm / 2.45–2.48× DRAM; total vs fair OA 4.33 [4.02,4.67] / 2.45–2.48 DRAM; C2 KV 4.27× | MEASURED | probe/enumerate | e-wdcensus (dense domain, point-key); subsumes batch after it (0.53–0.98×) |
| L5 | **Radix LSD8** | 2.77–3.08× vs fair std::sort on sort segment; 0.40× on duplicate-heavy | MEASURED, REPLICATED | sort/partition slice only | distribution-gated, duplicate-fragile; NOT a join-partition lever (R1 falsified: ≤1.0× end-to-end, 0.85× loss at DRAM) |
| L6 | **Parquet-Select extraction** | 2.2–4.6× typical, 1.8× at selectivity 1.0, ≤10×; select-on-encoded-values | MEASURED (third-party, x86, single-thread) | scan/filter segment | PEXT/PDEP-only evidence → x86-conditional; on M3 = 1.0 measured-only (R1) |

**Two portfolio members R1 set to 1.0 that this report re-grades:** L6 stays 1.0
on M3 *as measured*, but the x86-wall is now known to be **layout-dependent, not
ISA-fundamental**: FastLanes (VLDB'23) demonstrates ISA-portable bit-unpacking
(>10¹⁰ int/s with *scalar* code that auto-vectorizes on NEON), and Lance ships
aarch64 NEON FastLanes kernels (PR #13098). The *cross-lane extract* Parquet-Select
performs (PEXT/PDEP) has no NEON equivalent, but a representation that pre-shuffles
lanes (FastLanes transposition) moves the same work into per-lane territory — i.e.
**L6-on-ARM is reachable only THROUGH L1 (a representation switch inside the
extraction segment)**. This is a new dependency edge, §3.
**L4-on-BFS (S8)** gets a first literature anchor this session: direction-optimizing
BFS (Beamer, SC'12) reports 3.3–7.8× (synthetic) / 2.4–4.6× (social-graph) vs
top-down BFS — but on *its own* baseline, not on the composed portfolio, and
mostly multi-threaded; the single-thread honest booking is **UNMEASURED-ON-CLASS,
band [1.2–2.5×] pre-registration-only** (Stack α measures it). Corroborating
external anchor for L3's ceiling on this class: data-structure-aware hardware
graph prefetching reaches 1.6× on BFS single-core (Ainsworth & Jones, ICS'16) —
consistent with our 1.20× software prefetch, bounding the software prefetch arm
from above.

---

## 2. The complete pair matrix (15 unordered pairs; classification + basis)

Classification vocabulary: **MULT** (multiplicative forward, measured or
mechanism-bound), **MAX** (same segment/bottleneck — book one, not both),
**SUB** (subsumption — later lever's marginal collapses to ≤1.0 after the
earlier), **ID** (algebraic identity — nothing to compose), **GATED** (legal
only under a named condition), with the direction noted when order is binding
(HE13: non-associative; re-measure after every composition step).

| Pair | Class | Basis / notes |
|---|---|---|
| L1 × L2 | **MULT (ordered)** — L1 first, L2 inside it | CSR construction is the coarse layout act; finer SoA/slice layout multiplies within it. SIMD-before-layout ≤1.0 (C1: 0.97×; C2: 0.88×) |
| L1 × L3 | **MULT (measured on class)** | C1 BFS: batch32+prefetch on CSR+SIMD = 1.12× (D/C); BDL pass-form NULL — the form is a gate |
| L1 × L4 | **MULT (measured on class)** | C4: PH deletion marginal on the (CSR+SIMD+batch) portfolio 5.42× |
| L1 × L5 | **MULT across segments (GATED)** | radix switches the *sort* slice's representation; disjoint from traversal representation. Book only where a sort slice exists |
| L1 × L6 | **PREREQ (new, this report)** | L6-on-ARM requires a FastLanes-class lane-transposed representation = an L1 act inside the scan segment (§1). On x86 L6 composes freely across segments |
| L2 × L3 | **MAX (default) / GATED-MULT (E1)** | saturation-cancellation: batch×prefetch 0.95×, batch×SIMD-after-layout 0.96×; exception E1 (dependent streams 1.16–1.29×); BFS D/C 1.12× is the one on-class mult observation |
| L2 × L4 | **MULT (measured on class)** | C4: deletion measured ON TOP of layout+SIMD; SIMD survives under deletion (the deleted work was not SIMD's work) |
| L2 × L5 | **MULT across segments** | layout on scan/probe vs radix on sort slice; disjoint segments. On hash-join R1 measured the *partition* form ≤1.0 end-to-end — the same-segment attempt loses; the segment separation is what makes it legal |
| L2 × L6 | **MULT across sub-segments (R2-account-gated)** | NEW classification (was unclassified in R1). L6 deletes the *decode of filtered-out rows*; L2 accelerates *decode of surviving rows* — different bytes. R2's byte-account check required: both debit the scan-byte account in part; the product is legal only if the intermediate (post-filter) buffer traffic is debited to exactly one of them. On M3: L6=1.0, so no product exists yet |
| L3 × L4 | **SUB (reverse-ordered) / GATED-MULT (residual chains)** | after deletion batch ≤1.0 (0.53–0.98×, C2+C4, twice); batch earns only on residual work deletion cannot remove (duplicate-key chains: E1-form 1.47× candidate) |
| L3 × L5 | **GATED (C3-law)** | batch-k multiplies the residency requirement of locality restructuring ~k× (C3: hugepage-layout × batch-32 = 1.2×); radix-partition + batch must be co-priced against L2 capacity or it double-books MLP |
| L3 × L6 | **MULT across segments (unmeasured pair)** | NEW classification. Scan-segment extraction vs probe-segment batch are disjoint; no measurement exists on any single workload; booking 1.0 until one exists |
| L4 × L5 | **ID (dense domain) / MAX (otherwise)** | R1: partition-by-top-bits ≡ flat direct index (proved); partition-of-OA ≤1.0× end-to-end (measured). Radix's work is exactly what deletion deletes |
| L4 × L6 | **MULT across segments (both Law-3)** | deletion of scan-bytes × deletion of probe-work — disjoint deletions, product legal by segment separation (R1's classification, carried) |
| L5 × L6 | **MULT across segments (unmeasured pair)** | NEW classification. Sort-slice × scan-slice; no co-measured workload exists; both individually segment-gated |

Self-pairs (L1×L1 etc.): never products — two techniques of one family are
**max()** at best (the S7×S8 rule: two deletions of one probe do not stack),
unless they act on disjoint episodes (S8's update habitat), which is the
cross-segment mult case.

---

## 3. The stack algebra: dependency structure and the legal stack census

**Ordering spine (from the measured order-dependence, all arms on-class):**

```
 L1 representation  ──►  L2 layout  ──►  L2 SIMD  ──►  L3 batch/prefetch  ──►  L4 work-deletion (LAST)
      (substrate)        (order binding:        (L5 coeff)      (Law-2 + E1)          (subsumes L3 behind it;
                          SIMD first ≤1.0)                                             re-measure marginals after)
```

- **Why deletion last:** C4 measured the deletion marginal *on the completed
  portfolio* (5.42×) — that is the only measured direction; composing
  deletion first then adding layout would re-measure from scratch (HE13), and
  R1's result says deletion *removes* the work later locality levers would hide,
  so adding locality after deletion is measured-worse (0.53–0.98×).
- **Why SIMD after layout:** 0.88–0.97× the other way, measured twice.
- **Cross-segment products are legal only with disjoint traffic accounts**
  (R2): every MULT pair above names its two segments.

**Legal stack census (3- and 4-technique), by workload class — with the honest
measured-only bound per class from this session's `composition_model_v2.py` run
(ran as-is; proposals below are NOT merged):**

| Class | Best legal 3-stack | Best legal 4-stack | Measured-only bound today | What a 4-stack still needs |
|---|---|---|---|---|
| **serial_chain_dram** | L3(batch32) + TLB + E1(prefetch) — ALL MEASURED on this one class | + L4? chains have no dense key domain; nearest L4 form is load-reuse deletion (D3M-1 GSL, ≤1.05×, unmeasured on chains) | **27.15×** (model: 18.1 × 1.2 × 1.25) | a chain-work-deletion mechanism (load-reuse or value-prediction — the latter excluded by the d2-exec5 booking rule) |
| **hash-join (semi-join)** | L1+L2+L4 (C4's ladder) = **4.33–4.82×** warm / 2.45–2.48× DRAM (L3 subsumed) | L1+L2+L4+L3-residual: needs the **duplicate-key directory variant** (model `_pending`) — on unique-key semi-joins there is NO residual chain, so the 4th lever has no habitat | 2.06× model composed (0.38 × 5.42); 4.33–4.82× as the A/C total | **Stack β** (below) |
| **hash-join, update-heavy episode** | — | L4+S8+L6+L2: the R1 "if-transfers" band 6–15×, entirely unmeasured; S8 episode is the missing member | (none — no measured episode) | an S8 measurement on ANY class |
| **BFS** | L1+L2+L3 = **3.40–3.63×** measured (C1 total) | L1+L2+L3+L4(S8 frontier deletion) — the S8 slot is the missing member | 3.40–3.63× | **Stack α** (below) |
| **KV point lookup** | L4 alone = 4.27× (portfolio ≈1.0 on this shape — the algorithm carried everything) | L4 + S8 + TLB: TLB measured on chain class only (transfer, not booking) | 4.27× | S8 episode measurement |
| **scan/extraction (L6's habitat)** | L6 alone 2.2–4.6× (x86) / 1.0 (M3) | L6+L2+L5+L3: every pair legal by segment separation, but L6 is x86-gated and no co-measured workload exists | 1.0× on M3 | an x86-hosted falsifier OR the FastLanes-routed ARM variant (L1-inside-scan) — **deferred Stack γ**, third value |
| **dense_numeric** | L2 alone 1.5× (E3.0b) | L2+L5 (if a sort exists)+L3: legal but each ≤1.3×; not value-ranked | 1.5× | — |
| **t3_legacy_binary** | TLB+freq+post-link 1.48× | + batch via CD-EDGE (MODEL 1.9×, not measured) | 1.48× | CD-EDGE stage-1 probe (queued engineering agent) |

**Two design results that bound the whole census (carry these forward):**

1. **The 4-stack is not reachable on the chained-kernel class from the MEASURED
   portfolio.** The class that made the campaign famous (C5's 14.78× vs strawman)
   has no legal 4th portfolio member: no dense key domain (no L4), no sort slice
   (no L5), no scan filter (no L6); its honest fair-baseline value stays
   1.5–2.7× warm. The 4-stack future there belongs to non-portfolio levers
   (CD-EDGE max()-booked against batch — saturating, not multiplying).
2. **Every legal 4-stack's 4th member is an S8-episode, a residual-chain form,
   or a cross-ISA extraction** — i.e. the portfolio's growth axis is now
   *habitat creation* (new segments: update episodes, duplicate-key chains,
   encoded scans), not stacking more onto the same segment. This is the
   higher-order conclusion R1's two stacks pointed at but did not state.

**Proposed model additions (NOT applied — append-only discipline; propose for
the next model revision):**

```python
# PROPOSED profiles (composed by the same rules; nothing here is measured yet):
"bfs_portfolio": {
    "_portfolio_fair": (3.6, "C1 total linked->CSR+SIMD(+batch32+prefetch) 3.40-3.63x, on class", "MEASURED"),
    "_on_top": {},   # S8 pending Stack alpha; booking stays 1.0 until then
    "_pending": ["S8 frontier work-deletion marginal (PR-alpha)"],
},
"hashjoin_directory": {
    "_portfolio_fair": (1.0, "no measurement on the duplicate-key shape yet", "NOT_MEASURED"),
    "_on_top": {},
    "_pending": ["S7-directory marginal (PR-beta)", "residual-chain batch16 (PR-beta)",
                 "S8 update episode (any class)", "rt-c5 S0b-vs-S3 quiet re-measurement"],
},
```

---

## 4. The two highest-value stacks, preregistered

Value ranking over the census: Stack α and Stack β are the only stacks whose
missing members are (a) measurable on the campaign silicon, (b) one
harness-reuse away, and (c) value-bearing (α's S8 is the difference between
BFS's 3.6× ceiling and a 5–9× band; β unlocks the model's registered
`_pending` item and is the only route to compose L3's measured 1.47× with L4's
measured 4.33× on one program). Stack γ (extraction pipeline) has the largest
nominal band but its key member is x86-gated on our silicon and its L6×L2 pair
is measurement-orphaned — deferred, with its cheapest falsifier named (§5.3).

### 4.1 Stack α — BFS grand stack (4-technique)

```
 edge list ─► L1: CSR construction (amortized) ─► L2: layout+NEON SIMD
        ─► L3: batch32+prefetch (D-arm)  ─► L4: S8 frontier work-deletion
        (direction-optimizing: top-down above switch threshold, bottom-up below)
```

- Pair classes along the spine: L1×L2 MULT (ordered), L2×L3 GATED-MULT (1.12×
  measured on class), L3×L4 **third-order question** — measured for the first
  time by this stack: does prefetch survive frontier deletion? Prediction
  (preregistered): the prefetch marginal under deletion ≤1.05× (bottom-up reads
  incidence+bitmap, not adjacency — the prefetch's target stream is deleted),
  so α's band books **max() between L3 and L4, not product**, until the
  measurement says otherwise.
- External priors for S8's band (not bookings): SC'12 direction-optimizing BFS
  3.3–7.8× synthetic / 2.4–4.6× social on *its* baseline; our
  conservative preregistered prediction is 1.5× (RMAT) / [1.2,1.8]× (uniform)
  on the composed program, because batch/prefetch already removed latency the
  deletion would also have hidden (marginal-diminution, HE13 — the same effect
  that collapsed radix-in-join in R1).
- Full preregistration: `phase7/raw/p7cr5_prereg_alpha.md` (arms F1/F2/F3,
  five numbered predictions, decision rules incl. the max()-fallback, sink
  standard = parent-array bit-identity, cost ~1 day on the C1 harness).

### 4.2 Stack β — duplicate-key directory hash-join (4-technique)

```
 encoded columns ─► L1/L2: SoA entry slices inside a PH directory (layout)
        ─► L4: S7 directory deletion (probe work; miss + hash deleted)
        ─► L3: E1-form batch16 on RESIDUAL multi-match chains (deletion can't remove these)
        ─► S8: update-episode maintenance, timed separately (episode class)
```

- The only stack where L3's measured 1.47× (branchy batch16 on the real probe
  form) and L4's measured 4.33× can legitimately meet: they act on **disjoint
  work** (misses/hash vs chain-walk) *within one segment* — so this is not a
  cross-segment product but a **within-segment work-partition product**,
  legal iff the phase-split is measured inside the program (the prereg
  instruments it: C′/B′ wins iff chain-walk share ≥30%, a phase-share rule, not
  a speedup rule). R2's byte-account check: both levers debit the probe stream's
  *different* bytes (directory entry vs payload slice) — no double-booking.
- C4's subsumption law predicts batch-on-misses stays ≤1.0× here too (prereg P3);
  the stack's batch term lives ONLY on the chain-walk residual.
- S8's episode arm measures the class that has never been measured anywhere in
  the campaign (update episodes), census-gated per e-wdcensus.
- Full preregistration: `phase7/raw/p7cr5_prereg_beta.md` (arms A′/B′/C′/D′,
  geometric multiplicity mean-4 frozen, four predictions, closed-as-negative
  rule if the directory fails to transfer, sink standard = matched-pair sum +
  count bit-identity, cost 1–2 days on the C4 harness).

### 4.3 Deferred Stack γ (extraction pipeline) — named, not preregistered

L6(extraction) × L2(decode SIMD) × L5(sort slice) × L3(extraction-stream
prefetch): every pair legal by segment separation (§2), nominal band the
largest of any stack (≈2.2–4.6 × layout-factor × 2.7–3.1 × batch), but it is
**blocked on two prerequisites**: (i) L6 on ARM requires the
FastLanes-class lane-transposed representation first (an L1 act — new
dependency edge, §1/§2); (ii) no co-measured workload exists for L6×L2 or
L6×L3. Cheapest falsifier when capacity allows: an **x86-hosted** two-arm run
(Parquet-Select scan vs full-decode-then-filter scan, selectivity sweep
σ ∈ {0.01, 0.1, 1.0}), plus the ARM FastLanes-routed variant as the
transfer arm. Booked at 0 in every campaign model until one of those runs.

---

## 5. Honest caveats

1. **Nothing was measured this session.** Both preregistrations are
   registrations, not results; their predictions are falsifiable and were
   written before any timing (the files predate this report's arithmetic being
   quoted anywhere). The S8-on-BFS band (1.5×/1.2–1.8×) is a *prediction
   derived from an external, differently-based measurement* (SC'12), booked
   nowhere.
2. **The pair matrix's three new rows (L2×L6, L3×L6, L5×L6) are
   classification-only** — mechanism-legal by segment separation, zero
   measurements. They are the first things Stack γ would measure.
3. **The serial-chain stack's 27.15× is the only ≥10× composed result whose
   every component is measured on one workload class — but its portfolio term
   is the chase itself** (C5's lesson applies: vs the *fair* serial-chain
   baseline the number is the number; it must never be quoted next to the
   hash-join or BFS numbers, and it is latency-regime-bound (e-law2x E1,
   C3 TLB), not transferable to throughput-regime probes).
4. **The E1 exception's non-monotonicity (peak k=16, schedule-keyed)** means
   β's batch arm must re-sweep K or freeze K=16 preregistration-style; the
   prereg freezes the *form* (branchy manual) and defers K to the E-CH2
   lattice convention rather than assuming 16 transfers.
5. **Model provenance:** I ran `composition_model_v2.py` unmodified (values
   above quoted from its output, incl. its `hashjoin_chained_dram` 2.06×
   measured-only bound and its three `_pending` items); my proposed profiles
   are quoted in §3 but NOT written into the model file.

---

## 6. TOP-3

1. **The stack space is closed on the measurement side and open only on the
   habitat side: every legal 4-stack's missing member is an S8-episode, a
   duplicate-key residual chain, or a cross-ISA extraction form — and the
   chained-kernel class (the campaign's flagship) admits NO 4th portfolio
   member at all.** Portfolio growth now requires creating new *segments*
   (update episodes, chain residuals, encoded scans), not stacking onto
   existing ones. [MODEL + MEASURED anchors]
2. **Third-order marginals are the next measurement frontier, and both are
   cheap:** Stack α measures whether prefetch survives frontier deletion
   (predicted ≤1.05× — if so, L3×L4 becomes max()-booked on BFS, capping the
   4-stack's increment); Stack β measures whether batch survives the
   directory's chain-reshaping (predicted phase-gated ≥1.15×). Either result
   refines a law; the pair costs ~2–3 days total. [PREREGISTERED —
   `phase7/raw/p7cr5_prereg_{alpha,beta}.md`]
3. **Parquet-Select's x86 wall is layout-dependent, not ISA-fundamental**
   (FastLanes' ISA-portable unpacking + shipped NEON kernels), so Stack γ's
   blocker is a *representation prerequisite inside the scan segment* — an
   L1-act — not a porting problem; until its two orphan pairs (L6×L2, L6×L3)
   are co-measured on one workload, γ books 0 everywhere regardless of its
   nominal band. [ACADEMIC → needs one co-measured run]

---

## 7. Provenance

**Carried (unmodified) from:** `phase6/c1-comp.md` (BFS/KV ladders),
`phase6/c2-comp.md`, `phase6/c4-comp.md` (incl. §7 directory-variant plan),
`phase6/c5-comp.md`, `phase6/rt-c5.md`, `phase6/e-law2x.md`,
`phase6/e-wdcensus.md`, `phase7/reports/P7-C-R1.md` (pair table, radix
falsification, both stack designs), `P7-C-R2.md` (byte-account rule),
`P7-C-R3.md`, `phase6/hypergraph/composition_model_v2.py` (ran as-is),
`phase7/reports/P7-X-RADIX.md`, `P7-X-BDL-GEN.md`, P7DS3-1 (the Parquet-Select measurement report, as cited in P7-C-R1),
`phase6/d2-exec5.md` (value-prediction booking rule).

**New this session (web-verified):** Beamer, Asanović, Patterson,
"Direction-Optimizing Breadth-First Search," SC'12 (dl.acm.org/doi/10.1109/SC.2012.50;
3.3–7.8× synthetic / 2.4–4.6× social-network graphs); Beamer EECS-2016-153
(PhD thesis, edge-scan reductions 1.5–6.7×); Ainsworth & Jones, "Graph
Prefetching Using Data Structure Knowledge," ICS'16 (1.6× BFS single-core,
data-structure-aware hardware prefetcher — upper anchor for L3-BFS);
Afroozeh et al., "The FastLanes Compression Layout," PVLDB 16 (2023)
(doi:10.14778/3598581.3598587; ISA-portable >10¹⁰ int/s, NEON auto-vectorizes);
lance-format/lance PR #13098 (aarch64 NEON FastLanes kernels, shipped);
ClickHouse issue #148213 (Bloom-filter probe deletion, 21% at 1% hit rate,
single-threaded); Polychroniou & Ross, "Vectorized Bloom Filters for Advanced
SIMD Processors," DaMoN'14 (2.1× vectorized vs scalar probing); Yang et al.,
"Predicate Transfer," CIDR 2024 (cross-join pre-filtering, the query-level
S7 analogue).
