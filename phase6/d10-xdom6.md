# D10-xdom (worker 6/6, FINAL) — Closure Audit: Cross-Domain Transfer Division

**Division:** 10 — Cross-domain transfer (DB/HPC/DSP/codecs/crypto/bio/OR/econ/physics/graphics).
**Worker id:** d10-xdom6 (wave 6, worker 6 — the final planned worker of this division).
**Date:** 2027-01-01.
**Repo:** /Users/nikolassapalidis/single-core-10x-research.
**Output:** this file only. No git commands run; no other file modified. Entries **STAGED** for the phase-6 DB editor; nothing merged.

---

## 0. What I read (deconfliction inputs, per rules)

1. `AGENTS.md` (106 lines, full) — evidence labels, T1/T2/T3 discipline, single-core purity, no-overwrite rules.
2. `FINDINGS_MAP.md` (101 lines, full) — all-phase graded map, C5/rt-c5 status, E3.0/E3.0b census status, relaunch queue.
3. `phase6/SYNTHESIS.md` (203 lines, full, incl. all three addenda) — laws 1–6, the E1 Law-2 exception, the executable composition model, the ranked open list.
4. `phase6/NOVELTY_DB.md` (4,072 lines) — full read of: ledger + per-division counts (lines 1–612); Divisions 1–12 wave-1 sections in full (613–1325); Cross-disciplinary f9a/f9b/f9d entries in full (1170–1325); Meta/governance (1295–1325); wave-2 merge sections for Divisions 1–8 and C1-1/C5-1 incl. the rt-c5 amendment (1326–2010); the wave-2 Division-10 section (D10B, 2011–2040); wave-3 Division-10 section (D10C, 2578–2610); wave-4 Division-10 section (D10D, 2900–2920); wave-5 Division-10 section (D10E, 3787–3835); Appendix A/B + all merge reports + wave-5b/e-law2x (3032–4072, full). The remaining non-D10 wave-3/4/5 sections were heading-swept; their content is already reflected in the SYNTHESIS addenda I read in full.
5. **My division's five sibling reports, full reads:** `d10-xdom1.md` (290 lines — event-driven simulation, KDS, kMC, delta tracking, block timesteps, D10-05 crossover law), `d10-xdom2.md` (409 lines — modulo scheduling, BLIS packing, occupancy rule, warp-specialization ruling, alias speculation, WFA), `d10-xdom3.md` (531 lines — DB internals: staged fusion, specialization ladder, copy-and-patch, LSM compaction, LSM-bush, communication-avoiding theory, X100 grain, portability layers), `d10-xdom4.md` (443 lines — DSP/codec/controls: DSPstone, TriMedia, polyphase, codec ledger, bounded-error approximation), `d10-xdom5.md` (487 lines — crypto: bitslicing, AES-NI ladder, calibration bound, constant-time discipline, in-register LUT, CLHASH, bio refuse-the-semantics).
6. The division's wave-1 ancestors: `f9a_crossdomain.md`, `f9b_crossdomain.md`, `f9c_crossdomain.md`, `f9d_crossdomain.md` (via the merged DB entries read in full; f9c's FastSLAM/SMC content cross-checked by grep).
7. `phase4/d6_cross_domain.md` targeted reads (D6.4 graphics HiZ, D6.11 multigrid) — the division's only prior graphics/solver content.
8. Targeted greps for gap terms across phase3/4/5/6, `optimization_techniques/`, `literature_review/` (see §2).

**Method:** 5 web searches issued, all successful, zero 429s (no backoff needed). For the one entry that anchors a number, the primary PDF was downloaded and text-searched directly (ONERA postprint, HAL-04091897) — the specific factors below were verified in the paper's own abstract and results text, not from search synthesis. Claims that could not be pinned to a primary are labeled or dropped.

---

## 1. Deconfliction — what the five prior waves covered, and what I will NOT re-log

The division's five waves produced 34 merged entries (D10-01..05, D10B-1..6, D10C-01..08, D10D-1..5, D10E-1..7) plus 4 f9-lane entries each for chemistry (F9A), robotics/RL (F9B), and econ/OR (F9D). By domain:

- **Databases:** d10-xdom3 (staged fusion, specialization ladder, copy-and-patch, LSM compaction/bush, X100 grain, portability layers) + the entire d7 lane (13+ entries: Swiss/F14, IcebergHT, dense-key tables, MultiTable, funnel/elastic, SuRF/Proteus, learned-index negative wave, SIP/TIP, FSST, learned sort, adaptive-BST negative, cache-oblivious). **Saturated** — d10-xdom3's own deconfliction table calls it the most-overlapped assignment.
- **HPC:** d10-xdom2 (modulo scheduling, packing, occupancy rule), d10-xdom3 D10C-06 (Hong–Kung/Ballard floor + s-step Krylov), f6a ancestors (Laplacian solvers, fast transforms). **Saturated** for this campaign's purposes.
- **DSP:** d10-xdom2 D10B-1 (MachinePipeliner upstream), d10-xdom4 D10D-1/2 (DSPstone 8× FIR gap, TI 90–95% contract, TriMedia graveyard), D10D-3 (polyphase). **Saturated.**
- **Codecs/media:** d10-xdom4 D10D-4 (the measured hand-optimization ledger: x264 4.6–5.4× no-asm, HEVC stage 5–8×, dav1d gather fix, Maleki 18–30% coverage) + D10D-2's CABAC serial-chain datum. **Saturated.**
- **Cryptography:** d10-xdom5 D10E-1..6 (bitslicing/LUT-elimination, AES-NI absorption ladder, c/B calibration bound, constant-time forcing function, in-register LUT, CLHASH). **Saturated** (d10-xdom5's own verdict, which I confirmed by grep).
- **Bioinformatics:** d10-xdom2 D10B-6 (WFA, 200–300×), d10-xdom5 D10E-7 (pseudoalignment/sketch-first/filtered search), D7e-1 (succinct structures), D12a-04 (FPGA SW offload), F9A (chemistry). **Saturated.**
- **OR/econ:** F9D-01..05 (pricing loop, reduced-cost fixing, dual stabilization, Frank–Wolfe, class verdict: 5,300× algorithms-only MILP). **Saturated.**
- **Physics simulation:** d10-xdom1 (event-driven classes + D10-05 activity-crossover law), phase4 D6.11 (multigrid), d3-mem5 (PIC deposition), f9b (learned surrogates), phase4 D6 (Barnes-Hut/FMM note). **Largely saturated — but see §3.2/§3.3: two restructuring classes were still missing.**
- **Graphics:** **NOT saturated — essentially never entered.** The entire campaign catalogue of ~414 entries plus phase-1 compendium contains exactly one graphics item: phase4 D6.4's hierarchical-Z software occlusion culling (Munkberg et al., HPG 2016). No rasterization entry of any kind (grep: `rasteriz|z-buffer|tile render|deferred shading` — zero hits outside D9H5-8's ray-tracing-ASIC graveyard note and the HiZ entry). The coordinator's suspicion in this assignment's mandate was correct.

Everything the siblings staged is cross-linked, not repeated. The three staged/ruled items below are the residue after that check.

---

## 2. Coverage audit — how the audit was run

Two passes over the whole catalogue:

1. **Domain pass:** map the mission's domain list (DB/HPC/DSP/codecs/crypto/bio/OR/econ) onto merged entries, per the table above. Verdict: every mission-named domain has ≥2 dedicated merged entries with at least one measured anchor. **No mission-named domain is unscouted.**
2. **Mechanism-shape pass:** for each of the campaign's measured mechanism classes (representation switch X2; work deletion Law-3/F9D; event-vs-time D10-05; batch/staging; lookup elimination; layout production; preprocessing amortization), grep the catalogue for fields that plausibly contain uncatalogued instances. Candidate fields tested by grep and/or search:
   - **graphics rasterization** (tile binning, quad/SIMD rasterization, early-Z beyond HiZ, sort-middle) — **gap confirmed** → §3.1;
   - **lattice-Boltzmann-style PDE-solver reformulation** — **gap confirmed** → §3.2;
   - **spatial adaptivity (AMR/LOD)** as the space-axis twin of D10-04's time-axis block timesteps — **gap confirmed** (zero grep hits) → §3.3;
   - **semi-Lagrangian advection / CFL-constraint removal** — zero grep hits; named but **not staged** (no clean measured single-core number surfaced in budget; the mechanism is timestep-constraint removal, a constant-factor reshaping whose honest band depends entirely on interpolation cost — flag for any future relaunch, do not book);
   - **integral images / summed-area tables** — zero hits; ruled a *member* of the catalogued preprocess↔query amortization class (D6b-1's CH/Hub-Labeling axis), not a new class;
   - **spatial indexes (R-tree/quadtree) for CPU** — zero hits; **ruled out of division**: single-core point/range-query economics are d7's lane and its verdicts (layout beats pointer structure; D7b-6 negative result) already bound the family;
   - **mesh generation/Delaunay** — zero hits; ruled not-a-lever for this campaign (offline preprocessing, rarely the hot path of the T2 suite; no ≥2×-end-to-end story);
   - **network packet processing (DPDK-class batch)** — partially covered; batch-at-the-network-edge is an instance of the catalogued batch-decoupling law, no new mechanism.

Everything else the mandate's space could contain reduces to catalogued classes; the rulings are recorded per-item in §3.1 and §4.

---

## 3. Staged entries and rulings

### 3.1 D10F-1 — RULING: graphics rasterization tricks decompose into already-catalogued classes — a boundary entry that closes the coordinator's named gap

- **Staged by:** d10-xdom6. **Label:** [ACADEMIC, mechanism-level; no new multiplier banked]. **Tier:** boundary ruling (same species as D10B-4's warp-specialization ruling).
- **Mechanism (what the field does, itemized):** the CPU software-rasterization literature (Abrash's Larrabee rasterization series, Game Developer/Dr. Dobb's 2009; tile-based sort-middle designs, e.g. Kayhan 2019; half-space/edge-function rasterization, Mileff et al.; Intel's software occlusion lineage) consists of: (a) **tile binning** — a first pass bins primitives into screen tiles, a second pass rasterizes tile-resident work with a cache-resident working set; (b) **quad-based SIMD rasterization** — 2×2 quads / 8×8 blocks evaluated with per-lane edge tests so the inner loop is branch-light vector code; (c) **early-Z / hierarchical-Z rejection** — conservative per-block depth discard before shading (already catalogued: phase4 D6.4, measured 3× on the culling segment); (d) **sort-middle vs sort-last** — a staging-granularity choice.
- **Decomposition against the catalogue:** (a) is D10C-01's staged-materialization/D10B-2's packing mechanism (bin = pack to a working-set-sized staging domain; the occupancy inequality D10B-3 predicts the tile size); (b) is the layout-unlocks-SIMD law's vector-legal-shape requirement (and D10D-4's ledger says compilers will *not* produce it automatically); (c) is catalogued D6.4; (d) is the staging-grain axis of D10C-07 (X100 lesson). **Every member reduces. No rasterization-specific mechanism class remains.**
- **Why it still deserved a ruling:** the mandate named this space explicitly; without the decomposition a future worker re-opens it blind, and the catalogue carries a coverage-hole flag it should share with regex (D12a-03/D6b-8): **the T2 suite contains no graphics kernel, so even the catalogued HiZ win has no hook in the portfolio** — the lane is T1-narrow by suite construction, not because the tricks are weak.
- **Single-core applicability:** fully pure (software rasterizers are the original single-thread SIMD workloads). **Band:** 0× new; the members' bands live in D10C-01/D10B-2/D10B-3/D6.4.
- **Cheapest falsification of the ruling (½ day):** implement tile binning over the E2f probe's build side (bin keys into cache-sized tiles, probe within tiles) — prediction to falsify: no binning width beats the already-contiguous layout arm by ≥5% at the same footprint; a win here would re-open the entry as a distinct "spatial-domain packing" class.

### 3.2 D10F-2 — DISCOVERY: lattice Boltzmann as a PDE-solver representation switch — the measured 2–3× per-cell-update win, and the folklore-10× audit

- **Staged by:** d10-xdom6. **Label:** [MEASURED, primary verified this session]. **Tier:** T1 (CFD/fluid-simulation segments), T2-narrow.
- **Mechanism:** for fluid problems on uniform Cartesian grids, the finite-volume Navier–Stokes (FV-NS) route recomputes fluxes, pressure coupling, and (explicitly or via a solve) the nonlinearity every step, with an irregular stencil-shaped memory pattern; the **lattice Boltzmann method (LBM)** replaces the macroscopic PDE with a discrete kinetic equation whose step is **collide-and-stream over a fixed stencil** — no linear system, no flux reconstruction, fixed regular memory pattern (pull scheme, unit-stride streaming), perfectly SIMD-legal, with 2–5× fewer floating-point operations per cell update. This is a representation switch in exactly the X2/D10B-6 class: same physical object, representation chosen so the operator's structure becomes the data structure.
- **Evidence (primary, verified in the PDF this session):** Suss, Mary, Le Garrec & Marié (ONERA/DynFluid), *"Comprehensive comparison between the lattice Boltzmann and Navier–Stokes methods for aerodynamic and aeroacoustic applications,"* **Computers and Fluids 257 (2023) 105881** (HAL-04091897 postprint, text-searched): abstract conclusion (2): *"a cell update using the lattice Boltzmann method is 2 to 3 times faster than with the Navier–Stokes method dedicated to Cartesian grids"* — measured per-core (their §results: ~2.3–2.8× on Cartesian; **5–10× vs curvilinear-grid NS**, which is partly an implementation-grain artifact of the curvilinear variant); the paper explicitly re-derives the **folklore "LBM is 10× faster" number as largely baseline-embedded** ("the speedup of 10 in favor of the LBM classically reported is recovered but" is attributable to implementation/roofline positioning, not the method per se) — an independent instance of the campaign's recurring baseline-embeddedness disease (F3 GraphBLAS, rt-c5), from a field nobody grepped. Roofline analysis in the paper attributes the residual 2–3× to the operation-count reduction and the regular streaming pattern; they also document NS's cache-blocking as the countermeasure on the NS side (i.e., part of the gap is a blocking gap, cross-link D10B-2).
- **Novelty vs the DBs:** grep across all catalogues: zero LBM entries. The solver-representation lane held multigrid (phase4 D6.11), s-step Krylov (D10C-06), and purification (F9A-1) — but never the **equation-set reformulation** class, of which LBM is the flagship (directly analogous to "compile-the-interpreter-away" but at the *equation* level). Also novel as a **second calibration of the crossover-honesty rule** (F9A-2): a field-famous 10× deflated to 2–3× under a fair same-grid same-hardware protocol.
- **Single-core applicability:** fully pure — the 2.3–2.8× number is per-core (MCUPS-per-core reported in the paper's Fig. 6); LBM's fame is parallel scalability, but the mechanism survives alone on one core. **Purity: clean.**
- **Honest gain band:** **2–3× per cell update vs a fair same-grid FV-NS baseline** [MEASURED, in-paper]; 5–10× only vs curvilinear/unfair baselines (do not bank); end-to-end bounded by the fluid-solve phase share, and the paper's own conclusion (3) is that *time-to-solution* relevance is physics- and error-target-dependent — treat as a T1 segment lever, not a suite multiplier. Transfer beyond CFD (any lattice/regular-grid update loop — lattice gases, cellular automata, image-field propagation): [SPECULATIVE], same shape.
- **Implementation cost:** high to adopt (different solver lineage); **low to falsify** — an open 2D LBM (e.g., a D2Q9 cavity flow) vs a compact NS flux kernel at matched grid, one thread, EV-1 paired.
- **Cheapest falsification experiment (1 day):** D2Q9 LBM vs a simple explicit FV kernel on the same 2D uniform grid, single core, identical update count and accuracy tier, EV-1 paired + sink (field moments compared at tolerance). Kill: if the measured ratio is <1.5× on Apple silicon — then the 2–3× is x86/vector-unit-dependent and the entry shrinks to a calibration note.

### 3.3 D10F-3 — Spatial adaptivity (AMR/LOD): the space-axis twin of D10-04's block timesteps — thin entry, honest low-confidence band

- **Staged by:** d10-xdom6. **Label:** [THEOREM (work-deletion identity) + ACADEMIC (measured, multithreaded/pipeline-coupled — de-rated)]. **Tier:** T1 (localized-feature simulation), T2-narrow.
- **Mechanism:** D10-04 (d10-xdom1) split the *time* axis — per-object timesteps so work concentrates where dynamics are fast. The *space*-axis twin is adaptive mesh refinement / level-of-detail: represent the field (or geometry) hierarchically and **compute only the cells/primitives whose error bound demands resolution** — spatial work deletion, the F9D-05/"compute only the promising" shape applied to discretization. It composes orthogonally with D10-04 (time adaptivity × space adaptivity, different active-set axes).
- **Novelty vs the DBs:** zero grep hits for AMR anywhere in the catalogue. Missed because AMR's literature is domain-embedded (astrophysics/climate/combustion codes) and its measured headlines are cluster-scale — the same failure shape that buried kMC (D10-02) and delta tracking (D10-03) in wave 1.
- **Evidence (honest):** mechanism-level evidence is strong (the op-count identity is arithmetic: refined-cell fraction ≪ 1 for localized features ⇒ proportional work reduction [THEOREM]). End-to-end numbers found in budget are confounded: RAMSES-GPU-class GPU runs (~40×, pipeline-coupled), a 12-core phase-change study (~10× wall, multicore), an NWP study (≥2× CPU-time at 7× fewer cells at matched accuracy — the closest to a per-core figure, but secondary-surfaced). **No clean single-core measured number was found in budget; per rule 2 nothing is banked beyond the identity.** Recorded as a gap-closure entry with an explicit unmeasured band.
- **Single-core applicability:** fully pure in mechanism (hierarchical representation + per-cell error gating are serial-friendly); **flag:** the cited measurements are multicore/GPU — the honest single-core band is the *work-fraction* reduction, not the published wall-clock ratios.
- **Honest gain band:** **2–10× on simulation segments with localized features** (the refined-fraction term), ~1.0× on globally-uniform-feature problems (where AMR is pure overhead — the same activity-crossover predicate as D10-05 applies) [SPECULATIVE until measured].
- **Implementation cost:** high to adopt (mesh management is the cost AMR is infamous for — this is the honest boundary the entry records); low to falsify at toy scale.
- **Cheapest falsification experiment (1 day):** 2D heat/diffusion with one localized hot spot: uniform fine grid vs a two-level quadtree refinement at matched max-error, single core, EV-1 paired. Prediction to falsify: ≥3× when the refined-cell fraction is <10%; collapse toward 1.0× when the feature covers the domain — if the measured curve does not track the refined fraction, the mechanism claim is wrong and the entry dies.

---

## 4. Dropped / named-but-not-staged threads (honesty ledger)

- **Semi-Lagrangian advection (CFL-constraint removal)** — real mechanism (unconditional stability ⇒ timestep chosen by accuracy, not Courant number), zero catalogue coverage, but no clean measured single-core number surfaced in 1 search of primary venues; the honest band is dominated by interpolation cost, which the campaign has no harness for. **Named in §2, not staged** — recorded so a relaunch does not re-open it blind; if staged later, it must carry a measured interpolation-cost/step-size tradeoff.
- **Rasterization as a source of *measured* CPU speedup numbers** — the sources found (Abrash's Larrabee series; tile-rasterizer engineering posts) are mechanism-grade, not benchmark-grade; per rule 2, no factor banked (D10F-1 is a ruling, not a claim).
- **"SIMD rasterizer beats GPU" comparisons** — out of scope (comparative-systems, not single-core technique).
- **Mesh generation/Delaunay, spatial indexes (R-tree/quadtree), integral images** — ruled in §2 (out of division / class members / not hot-path); no entries.
- **Ray tracing beyond D9H5-8** — the graveyard worker already closed the hardware line (TRaX, SC-REJECTED); software ray tracing's acceleration structures (BVH) are pointer-chasing data structures whose economics are d7's lane (layout/successor-prefetch entries apply). No new entry.
- **econ/OR, crypto, bio, DSP, codec, DB, HPC "second looks"** — after the domain pass above, every one of these fields has dedicated, deconflicted, at-least-one-measured-anchor coverage; a sixth look would stage class members, not classes. The division's discovery well is empty at this grain.

---

## 5. Coverage table (closure record)

| Domain in the mission | Merged entries (location) | Strongest measured anchor | Verdict |
|---|---|---|---|
| Databases | D10C-01..08 + d7 lane (13+) | LSM planner 1.5–3× @ 0.18-vs-0.62 cores (D10C-04) [MEASURED] | Saturated |
| HPC | D10B-1..3, D10C-06 | Hong–Kung floor + s-step Krylov; packing/occupancy rule | Saturated |
| DSP | D10B-1 + D10D-1/2/3 | DSPstone 8× FIR gap; TI 90–95% contract [MEASURED/VENDOR] | Saturated |
| Codecs | D10D-4 (+D10D-2) | x264 4.6–5.4× no-asm ledger [MEASURED, third-party] | Saturated |
| Crypto | D10E-1..6 | AES-NI ladder + VPCONFLICTD boundary rule [MEASURED] | Saturated |
| Bio | D10B-6, D10E-7, D7e-1, D12a-04 | WFA 200–300× [MEASURED]; kallisto/Mash/MMseqs2 class [MEASURED, author-reported] | Saturated |
| OR/econ | F9D-01..05 | 5,300× algorithms-only MILP; Concorde 85,900 cities [MEASURED, class] | Saturated |
| Physics simulation | D10-01..05, F9A/B, D6.11, d3-mem5 | Event-crossover law; kMC 1/acceptance; delta tracking 7–11× | Saturated except §3.2/§3.3 |
| Graphics | D6.4 only (HiZ) + **D10F-1 (this wave)** | HiZ 3× culling segment | **Was a gap — now closed by ruling** |
| PDE-solver reformulation | *(none)* + **D10F-2 (this wave)** | LBM 2–3× per-cell vs fair FV-NS [MEASURED, C&F 2023] | **Was a gap — now staged** |
| Spatial adaptivity | *(none)* + **D10F-3 (this wave)** | Work-deletion identity [THEOREM]; numbers unbanked | **Was a gap — now staged thin** |
| Named-only (no entry) | semi-Lagrangian, integral images, spatial indexes, mesh generation, packet batching | — | Ruled in §2/§4; none warrant an entry |

**Closure verdict.** The cross-domain transfer space is **closed at the mechanism-class grain**: after six waves, the division has produced 37 merged entries + 3 staged items covering every mission-named domain, and every remaining candidate technique in the fields the campaign can reach reduces to one of the catalogued classes (representation switch, work deletion, event-vs-time crossover, batch/staging, lookup elimination, layout production, preprocessing amortization) or falls outside single-core purity. The two genuine residuals the audit found (LBM equation-level representation switch; spatial adaptivity) are now staged with honest, mostly SPECULATIVE bands and half-day-to-one-day falsifiers; both are T1-segment levers, and neither changes the composed portfolio arithmetic (which the SYNTHESIS already places at 10–30× on representation-friendly T2 workloads via measured components). Recommended DB action: merge D10F-1 as a boundary ruling, D10F-2 and D10F-3 as T1 entries, and add the two coverage-hole flags (graphics kernel; lattice/grid update loop) to the suite-construction watch list alongside the regex flag (D12a-03/D6b-8).

---

## 6. TOP-3

1. **D10F-2 — LBM as the missing equation-level representation switch [MEASURED, primary verified: Suss et al., Computers & Fluids 257 (2023) 105881].** 2–3× per-cell-update vs a fair same-grid FV-NS baseline, per core, with the field-famous 10× explicitly re-attributed to implementation baseline-embeddedness — a second independent calibration of the crossover-honesty rule (F9A-2) from a field the campaign never grepped. One-day falsifier with an open D2Q9 solver.
2. **D10F-1 — the rasterization boundary ruling.** Closes the coordinator's named gap: tile binning, quad-SIMD rasterization, early-Z, and sort-middle all decompose into catalogued classes (D10C-01 staging, D10B-2 packing, D10B-3 occupancy, D6.4 HiZ, D10C-07 grain); no new mechanism, one honest ½-day falsifier for the only candidate residual (spatial-domain packing), plus a permanent suite coverage flag.
3. **D10F-3 — spatial adaptivity (AMR/LOD) as the space-axis twin of D10-04 [THEOREM identity + honestly unbanked measurements].** Zero prior coverage across ~414 entries; the op-count identity is exact and the entry ships with its own crossover predicate (gain tracks refined-cell fraction; collapses on uniform-feature workloads) and a one-day toy-grid falsifier.

---

*End of report. Division 10 — cross-domain transfer — closed at mechanism-class grain by this audit. Entries STAGED for the phase-6 DB editor; nothing merged, no git commands run, no other files touched.*
