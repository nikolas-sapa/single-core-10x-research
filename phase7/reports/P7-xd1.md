# P7-xd1 — Cross-domain: computational biology & chemistry production code (GROMACS / AMBER / RDKit)

**Worker:** P7-xd1 (Phase 7, cross-domain frontier specialist). **Date:** 2027-01-02.
**Frontier:** measured single-core optimization case studies in computational
biology/chemistry production code — what did GROMACS, AMBER, and RDKit actually do
and measure on one core — and which patterns transfer to general kernels.
**Compliance:** no git; this report is my only file in the repo. 10 web searches,
primary sources (peer-reviewed papers + official GROMACS documentation); 429s hit
twice, handled with 45–50 s backoffs.

---

## Deconfliction header

Checked before logging (greps over `FINDINGS_MAP.md`, `phase4/`, `phase5/`,
`phase6/` incl. `NOVELTY_DB.md`, and `phase7/`):

- **Zero prior coverage of this lane.** Grep for `gromacs|amber|rdkit|molecular
  dynamics|cheminformatics|verlet|SPME|nonbonded|conformer` across all phase DBs
  returns no genuine hits (the only two `amber` matches are substrings of
  "chamber" in cooling entries). No re-logging risk.
- **Nearest neighbors, cross-referenced not duplicated:**
  - `d10-xdom1` (event-driven vs timestepped DEM) — discrete-element physics
    simulation, a different regime and mechanism; no overlap with MD force loops.
  - **Layout-unlocks-SIMD** (STRONG, our silicon) and **X2 representation switch**
    (BFS CSR, 5,300×) — the general-kernel findings my entries *corroborate
    out-of-domain*; I log production-code instances, not restatements.
  - **Law-3 work-deletion** (C2 perfect hash, C4) and the C2 observation that
    "the algorithm carried everything (batch subsumed 0.98×)" — RDKit entry
    below is an independent production replication of that *pattern of
    consequence*, not the measurement itself.
- `phase7/RECONCILIATION.md` read; this is a blind-scout lane with no prior
  worker (phase-5 `f9a` chem/robotics failed on the API limit and never ran —
  my lane fills part of its intended ground).

Evidence-label discipline: every claim labeled [MEASURED] / [AUTHOR-REPORTED] /
[ACADEMIC] / [MODEL] / [SPECULATIVE]; one unverified thread was **dropped**
(see §4, Dropped).

---

## 1. What these codes actually did, measured (entries)

Entry format: mechanism · novelty · evidence class · single-core judgment ·
honest band · cheapest falsifier.

### XD1-1 — Cluster-tiled SIMD pair kernels: GROMACS's 2×NN nonbonded restructure
- **Mechanism.** Reorganize the pairwise (i,j) nonbonded force loop into fixed
  M×N clusters of particles matching the SIMD register width, so each pair
  calculation loads M+N coordinates once and reuses them across many partners
  in registers; pair pruning happens per cluster, and per-pair scalar gathers
  disappear. The kernel changes from "loop over pairs, load two atoms each"
  to "loop over cluster pairs, load two tiles each." Ship vehicle: GROMACS's
  Verlet cut-off scheme with buffered pair lists, auto-tuned by an accuracy
  knob (`verlet-buffer-tolerance`, default 0.005 kJ·mol⁻¹·ps⁻¹) that sets list
  radius and update interval.
- **Measured evidence.**
  - Páll & Hess, "A flexible algorithm for calculating pair interactions on
    SIMD architectures," Comput. Phys. Commun. 184 (2013) 2021 (arXiv:1306.1737):
    4×4 cluster kernels give **1.8× (reaction-field) / 1.4×** vs the 1×1
    scalar-style kernel on CPUs, across SSE2/SSE4.1/AVX/AVX+FMA. [MEASURED]
  - GROMACS 5.1 official documentation benchmark (single-node water, same CPU):
    group scheme buffered **75 ns/day** vs Verlet scheme buffered **162 ns/day**
    → **2.16×** from the scheme+kernel combination; group *unbuffered* 104, i.e.
    adding buffering to the *old* kernel class made it slower while the new
    kernel class with buffering won — the kernel, not the buffer, is the effect.
    [MEASURED, vendor docs]
- **Novelty (for this campaign).** This is the flagship *production,
  decades-deployed* instance of **layout-unlocks-SIMD**, and the group→Verlet
  pair (104→75→162) is a natural experiment showing the same interaction shape
  we measured on chained vs contiguous arrays: SIMD on the old layout ~neutral
  (buffered group slower than unbuffered), SIMD after re-layout large. It also
  carries a composition detail worth importing: the re-layout enabled an
  *amortization* lever (buffered lists, update every N steps) that the old
  layout could not absorb profitably.
- **Single-core judgment:** fully compliant — one core, one kernel; nothing in
  the mechanism touches threads/coherence.
- **Honest band.** Kernel-level 1.4–2.2× [MEASURED, third-party + vendor]; whole
  application bounded by the nonbonded time fraction (typically 70–90% of an MD
  step, so ~1.3–2.0× end-to-end is the plausible band on CPU-only runs)
  [MODEL]. Not a 10× lever alone; it is the *enabling layout move*.
- **Cheapest falsifier.** Single-thread GROMACS benchmark run (e.g.
  `benchMEM`/water box, `-nt 1`, `-nb cpu`) with `-DGMX_DOUBLE=OFF` default vs
  built with kernels forced to 1×1 non-SIMD path; or simply re-read the 2013
  paper's tables. ~½ day.

### XD1-2 — SETTLE: closed-form constraint solver replacing iteration on the dominant repeated structure
- **Mechanism.** Biomolecular systems are 80–95% water by atom count, and every
  water carries 3 rigid constraints. SHAKE/RATTLE solve these iteratively
  (per-constraint position corrections, repeat until tolerance). SETTLE
  (Miyamoto & Kollman, J. Comput. Chem. 13 (1992) 952) replaces the iteration
  with a fixed closed-form rotation solution via quasi-Euler angles — a
  bespoke analytic solution for the one substructure that dominates the
  workload.
- **Measured evidence.** The original paper reports SETTLE **3–9× faster than
  RATTLE on scalar machines and 26–98× faster on vector machines**.
  [MEASURED, 1992, widely replicated in production since — SETTLE is the
  default constraint solver for water in GROMACS, AMBER, and NAMD today]
- **Novelty.** This is the campaign's **Law-3 work-deletion / C2
  perfect-hash pattern in exact form**: identify the structure that dominates
  cost, and replace its general-purpose solver with a specialized closed form,
  deleting the work rather than accelerating the loop. C2 measured a 4.58×
  marginal from exactly this move on a KV workload; chemistry production code
  shipped it in 1992 and never looked back.
- **Single-core judgment:** fully compliant — per-molecule arithmetic.
- **Honest band.** 3–9× on the constraint kernel [MEASURED]; system-level
  bounded by the constraint-solver step fraction (single-digit to ~15% of a
  step) → roughly 1.05–1.15× end-to-end *on modern kernels where SETTLE is
  already deployed*. The transferable claim is the mechanism, not the current
  delta: the band is already banked in production. The general-kernel question
  is "what is *our* water?" — the dominant repeated substructure we still solve
  generically.
- **Cheapest falsifier.** On any of our kernels: profile, take the hottest
  fixed-shape sub-computation, and attempt a closed-form/specialized
  replacement; measure. Negative result (no dominant repeated shape) bounds the
  pattern on our workload class in an afternoon.

### XD1-3 — Number-representation transform to unlock SIMD: HMMER3's log-space → odds-ratio rewrite (biology, adjacent lane)
- **Mechanism.** Profile-HMM dynamic programming was classically done in log
  space (probabilities span many orders of magnitude), which forces a
  log-sum-exp at every DP cell — expensive AND inherently non-vectorizable.
  HMMER3 (Eddy, PLoS Comput. Biol. 7(10) 2011) reformulated the recurrences in
  probability/odds space, where the cell update becomes multiply/add — cheaper
  per op and expressible as pure SIMD. Two independent single-core levers
  stacked: the algebraic representation change (~4×) and SSE vectorization of
  the newly expressible kernel (~4×), composing to **~16× on one core** for the
  core search algorithms.
- **Measured evidence.** Eddy 2011 (peer-reviewed, author-measured, the search
  tool of Pfam/InterPro in production for 15 years). [MEASURED]
- **Novelty.** The campaign's X2 (representation switch, 5,300× on BFS) and
  layout-unlocks-SIMD findings are *structure*-level. XD1-3 is the
  **value-representation** analogue from a fifth domain: change how numbers are
  encoded so that (a) each op is cheaper and (b) the loop becomes SIMD-expressible
  at all. It extends the campaign's "representation" family with a lever type
  (algebraic domain transformation) not otherwise in the DB.
- **Single-core judgment:** fully compliant — explicitly a single-core result
  in the source.
- **Honest band.** ~16× on the DP kernel [MEASURED]; ~4× of it is the
  representation change alone — that sub-band is the transferable number.
  End-to-end bounded by DP time fraction in any given workload. [MODEL] for
  transfer bands; the source numbers are not.
- **Cheapest falsifier.** Reimplement a 20-line DP recurrence both ways
  (log-space vs odds-space, scalar then SIMD) on our M3-class silicon; ~1 day.
  This is directly runnable as a Phase-7 E-lane probe and would give the
  campaign its first measured data point on the value-representation lever.

### XD1-4 — Filter-then-verify at 99.97% deletion: RDKit substructure screening
- **Mechanism.** Chemical substructure search is graph isomorphism — expensive,
  irregular, pointer-heavy (a worst-case kernel for everything the campaign
  measured). RDKit's production answer: a cheap bitset prefilter (pattern
  fingerprint: the query's required features as bits) rejects candidates before
  the expensive matcher runs; full isomorphism verification only on survivors.
  Deletion, not acceleration.
- **Measured evidence.** Landrum (RDKit blog, Nov 2013, measured benchmarks):
  fingerprint screening reduces the number of expensive substructure searches
  by **99.97%** on his benchmark set; even a deliberately poor fingerprint cuts
  99.7%. Follow-up (2019): after version tuning, generating the fingerprint
  itself (24.9 s → 16.1 s for 50K molecules) became the visible cost — the
  filter is now the hotspot. [MEASURED, author-run benchmarks, production
  code]
- **Novelty.** Two things. (a) A production replication of **Law-3
  work-deletion** on a genuinely irregular/pointer-chasing workload — the
  workload class where the campaign's layout/SIMD levers measured ~1.0× and
  only the algorithm lane carried (C2: portfolio ≈0.9–1.1×, algorithm 4.58×).
  (b) An independent confirmation of the **C2 consequence pattern**: once the
  dominant work is deleted, the filter's own cost becomes the frontier —
  exactly what C2 saw when batch became subsumed (0.98×) after the perfect
  hash. Chemistry shipped the phenomenon before we measured it.
- **Single-core judgment:** fully compliant.
- **Honest band.** End-to-end speedup is workload-dependent (bounded by
  screen-out rate and true match rate); on typical screening sets tens-to-hundreds
  of ×, vs naive matching [MEASURED-adjacent; the *deletion fraction* is
  measured, the naive-vs-screened total speedup number is not in a single
  citable figure]. vs a *reasonable* baseline (e.g. an index prebuilt on
  fingerprint bits) the marginal is far smaller — the honest framing is "the
  prefilter is table stakes; the marginal over it is where new work lives."
- **Cheapest falsifier.** Run RDKit's own substructure benchmark
  (`rdkit/Chem/` benchmark scripts, single thread) with screening disabled vs
  enabled on a 50K-molecule set. ~2 hours.

### XD1-5 — The regime flip: tabulated potentials lost to analytic SIMD evaluation (and both were once right)
- **Mechanism.** Pre-SIMD GROMACS (and era-typical AMBER) evaluated
  short-range forces via spline **lookup tables** — memory-backed compute
  avoidance: spend a cache-resident table read to skip sqrt/exp. As SIMD width
  and FMA throughput grew, evaluating the same functions analytically,
  lane-parallel, became faster *and* more accurate; GROMACS's modern
  documentation states user tables are substantially slower than analytic
  potentials on SIMD hardware, and the fast-path kernels are analytic-only.
- **Evidence.** GROMACS reference manual (performance/cut-off sections:
  tables prevent the SIMD kernels and are slower); van der Spoel et al. 2005
  ("GROMACS: Fast, flexible, and free," J. Comput. Chem. 26 (2005) 1701)
  documents the SSE-era force-loop design. No single published head-to-head
  number exists at the crossover. [MEASURED, qualitative, production docs +
  papers — the direction is production-settled, the crossover point is not
  priced]
- **Novelty.** A clean **technique-has-a-crossover** datapoint for the DB: the
  same mechanism class (compute-avoidance via memory) was the *right* answer on
  scalar cores and the *wrong* answer on SIMD cores, and production code
  migrated back. This is the pattern-level warning for every entry in our
  portfolio with a regime predicate (L7's "miss-throughput-bound ≠
  latency-bound", the batch×locality non-composition of C3): **book the
  crossover, not the technique.**
- **Single-core judgment:** fully compliant (both variants are).
- **Honest band.** Unpriced — the crossover (function cost vs table-hit
  latency vs SIMD width) is exactly measurable and nobody has published it for
  modern cores.
- **Cheapest falsifier.** ½-day microbenchmark on our silicon: inline
  `sqrt/exp`-based force evaluation vs 2×64 KB L1/L2-resident spline table
  lookup, scalar and NEON, at realistic pair-loop intensity. This would give
  the campaign a priced crossover constant in the spirit of D4S-02's
  capacitance ladder.

### XD1-6 — pmemd vs sander: the pure-implementation band, measured on a production chemistry code
- **Mechanism.** AMBER's pmemd is a from-scratch rewrite of the sander MD
  engine — same physics, same PME algorithm — with cache-friendly data layouts
  and tighter inner loops. No new algorithm: implementation quality only.
- **Evidence.** Amber developers' release communications (Case, 2003; Walker,
  2004/2012, archive.ambermd.org): pmemd is **1.9–3.6× faster than sander 6**
  and **1.5–3.8× faster than sander 7** in their published comparisons, with
  lower memory use. [AUTHOR-REPORTED, single-source, developer-communications
  grade — not a peer-reviewed table]
- **Novelty.** An independent, fifth-domain measurement of the campaign's
  **~2× conventional implementation ceiling** (≤2.1× SPECint suite-dependent):
  a decade-long production rewrite bought ~2–3.6× on the engines' own
  benchmarks, top of the band at the older, worse baseline (sander 6).
- **Single-core judgment:** compliant (parallel scaling was also a goal, but
  the cited factors are per-node performance on identical hardware).
- **Honest band.** 1.5–3.6× [AUTHOR-REPORTED]; treat the top of the band with
  caution (sander 6 was a poor baseline). Consistent with, and does not
  threaten, the 2× ceiling claim.
- **Cheapest falsifier.** Literature cross-check only (pmemd is not open
  source); or run AMBER *Tools* (sander) against any published pmemd ns/day
  figure on identical hardware — weeks of setup, low value. Mark as
  permanently [AUTHOR-REPORTED] in the DB.

### XD1-7 — The Ewald→PME big-O swap (boundary/classic entry, logged to close the lane)
- **Mechanism.** Direct Coulomb summation is O(N²); particle-mesh Ewald
  (smooth PME, Essmann et al., J. Chem. Phys. 103 (1995) 8577) moves the
  reciprocal-space work to an FFT grid: O(N log N). The enabling trick is
  splitting the potential into a short-range piece (real space, cheap cutoff)
  and a smooth long-range piece (mesh-interpolated) — a *decomposition* that
  makes the expensive part compressible, then compresses it.
- **Evidence.** [ACADEMIC] — standard, textbook, universally deployed.
- **Novelty for us:** it is the chemistry-domain instance of the campaign's
  algorithm-first thesis at its most extreme (asymptotic, not constant-factor),
  and its real-space/mesh split is the same "isolate the expensive fraction,
  transform it" shape as C2's perfect hash. Logged as a boundary entry so
  future workers do not "rediscover" it.
- **Single-core judgment:** the direct-space and FFT mechanisms are
  single-core-native (the production FFT is often parallelized, which is a
  purity footnote only — [MODEL] single-core bands exist in the FFTW
  single-thread record, not re-derived here).
- **Honest band.** Asymptotic; at biomolecular N (~10⁴–10⁵ atoms) it is not a
  constant factor but an enabler (direct sum at those N is simply not run).
  **0× as a kernel multiplier; ∞ as an enabler** — book it as the latter.
- **Cheapest falsifier:** none needed (textbook).

---

## 2. Transferable patterns for general kernels (the frontier's actual deliverable)

| # | Pattern (as shipped in chem/bio production code) | Maps to campaign finding | Transfer delta |
|---|---|---|---|
| T1 | **Cluster-tile the pair loop to the SIMD register file** (XD1-1) | Layout-unlocks-SIMD, superadditivity (STRONG) | Corroborates at production scale; adds the detail that re-layout *unlocks* amortization levers that the old layout cannot absorb profitably (group+buffer was slower) |
| T2 | **Closed-form replacement for the dominant repeated substructure** (XD1-2 SETTLE) | Law-3 work-deletion / C2 (4.58× marginal) | Production replication from 1992; the diagnostic question to import: "what is our water?" |
| T3 | **Value-representation transform so the kernel becomes SIMD-expressible and cheaper** (XD1-3 HMMER) | X2 representation switch (structure-level) | Extends the representation family to *number encoding*; ~4× of a 16× measured single-core stack; unmeasured on our silicon — cheapest new E-lane probe in this report |
| T4 | **Cheap bitset prefilter before an expensive irregular matcher** (XD1-4 RDKit) | Law-3 / C4 filter-then-verify | Works on exactly the irregular/pointer-heavy class where our layout levers measured ~1.0×; plus replicates the post-deletion hotspot-shift consequence |
| T5 | **Techniques have crossovers: book the crossover, not the technique** (XD1-5 tables vs analytic) | Regime thinking (L7; C3 non-composition) | First chemistry-domain regime-flip on record in the DB; falsifier is a ½-day microbenchmark that prices a portable constant |
| T6 | **Pure rewrite band ≈ 2–3.6× on a real production engine** (XD1-6 pmemd) | ~2× conventional ceiling (STRONG) | Fifth-domain corroboration of the ceiling; upper end came from a bad baseline |

**Honest synthesis.** This domain's measured history agrees with the campaign's
central structure: the big single-core wins came from **representation,
algorithm, and layout** (T1–T4), while pure implementation effort landed in the
**2–3.6×** band (T6), and no entry here exceeds the campaign's existing
composition results. The one genuinely new lever type for our DB is **T3
(value-representation transform)**: measured 4× of a 16× stack in biology,
absent from every prior phase, and cheaply runnable on our harness.

---

## 3. TOP-3

1. **XD1-3 — Value-representation transform (HMMER3 log→odds space).** Only
   entry offering a lever class the campaign has never catalogued, with a
   measured 4×-of-16× single-core provenance and a 1-day falsifier we can run
   ourselves. Highest information-per-cost for Phase 7.
2. **XD1-1 — Cluster-tiled SIMD pair kernels (GROMACS 2×NN).** The strongest
   production-scale corroboration of layout-unlocks-SIMD (1.4–2.2× kernel,
   2.16× engine-level, shipped for a decade), plus the novel composition detail
   that re-layout gates amortization levers.
3. **XD1-2 — SETTLE closed-form work deletion.** The 1992 production
   existence proof of Law-3 on the dominant-repeated-structure shape, with a
   reusable diagnostic ("what is our water?") and an afternoon-sized falsifier.

---

## 4. Dropped / unverified threads (stated, per rules)

- **"Tuned GROMACS CPU SIMD kernels reach ~1 ms/step without GPU"** (from the
  2020 JCP heterogeneous-parallelization paper, as summarized in search
  results): I could not verify the exact workload/conditions behind the
  millisecond figure from the search snippets alone, and it is a
  context-dependent throughput claim, not a mechanism. **Dropped** rather than
  logged with a guessed regime.
- **AMBER MIC/Xeon Phi port (CPC 2016) compiler-flag numbers**: offload/manycore
  context, marginal single-core content found; not logged.
- **pmemd 1.9–3.6×**: kept, but explicitly [AUTHOR-REPORTED] — flagged as the
  weakest evidence class in this report; do not promote without a peer-reviewed
  table.
