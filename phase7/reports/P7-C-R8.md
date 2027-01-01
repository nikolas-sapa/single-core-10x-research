# P7-C-R8 — Roadmap synthesis: the revised, measured, ranked engineering path to 10× (T1/T2/T3)

**Worker:** P7-C-R8 (Phase 7 composition/audit lane; frontier: composition/audit —
roadmap synthesis). **Date:** 2027-01-01.
**Inputs (deconfliction pass done first, per instructions):** `FINDINGS_MAP.md`,
`phase6/NOVELTY_DB.md` (headings skimmed — 446 entries; not re-researched),
`phase7/RECONCILIATION.md`, `phase7/AGENT_LEDGER.md`, `phase6/SYNTHESIS.md`
incl. Addenda 1–8, `phase6/c1..c5-comp.md`, the composition model
(`phase6/hypergraph/composition_model_v2.py` read, not modified), and ALL Phase-7
measured artifacts: waves 1–7 specialist reports (72 frontiers + 12 blind), the
five engineering experiments (E-EV2S, E-CH2, E-BDL, E-CD1, E-IMV2), the four
falsifiers (P7-X-RADIX, P7-X-GALLOP, P7-X-BDL-GEN, P7-X-TINYLFU), and the two
prior composition-band reports (P7-C-R1, P7-C-R2), plus sibling C-R3 (build plan)
and C-R4 (saturation audit).
**This report does not re-research any covered topic.** Its exclusive job is
integration: one revised ranked path per track (T1/T2/T3), measured-vs-if-transfer
bands, explicit blockers, a repricing register, and the top-10 cheapest decisive
experiments.
**New external searches (8, primary sources):** Szafarczyk 2023/2025 lineage
(FPL/ICFPT 2023 + Glasgow PhD thesis 2025 — confirms the HLS/FPGA lineage
P7-SZ23 deflated); Acar self-adjusting-computation measurement record (ABBT06:
3–5× from-scratch overhead, 22–600× change propagation at crossover);
PtrHash (SEA 2025, arXiv:2502.15539: single-thread MPHF build at RAM throughput,
~26–27 ns/key ≈ 37–38 M keys/s, 2.4 bits/key); Roaring bitmaps (Lemire et al.:
4–5× vs sorted arrays at all densities); Ramalingam–Reps dynamic SSSP practical
record; partial cross-compilation / mixed-execution DBT (arXiv:2512.00487, Dec
2025: geomean 3.03×/3.18×, peak 13–19× vs emulated baseline); perfect-hash-join
duplicate-key practice (DataFusion EPIC #17635, Komira PR #1928: duplicate build
keys fall back — the C4 directory variant is a real gap, not an invented one);
LLVM guard/predication/loop-versioning state of the art (LoopPredication,
LoopVersioning, Vx guarded-load batching — none does branchy dependent-load
batching, so E-BDL2's B1 rung stays open).
**No git commands used. This is the only file written.**

---

## 1. Integration method (how bands are combined — the anti-double-count rules)

Everything below composes under the campaign's measured discipline, as demoted by
RT-ext2 ("laws" → measured regularities):

- **T1 / T2 / T3 never mix.** A number measured on one track's workload class
  prices levers on that track only. The two known exceptions (both flagged,
  neither multiplied silently): X2's 5,300× representation extreme (T1, grounds
  the algorithm-first thesis, is not a portfolio term anywhere); the E1
  batch×successor-prefetch band 1.16–1.34×, now measured on TWO dependent
  structures (Sattolo chase, chained table — E-IMV2) and transferable only
  within the dependent-address class, null at k=1 (replicated twice).
- **Segment scoping:** levers on different segments of one program multiply;
  levers on the same segment max()-book (one latency-hider per bottleneck),
  except the measured E1 exception; levers that debit the same byte account
  compose by **account sum** capped at the non-traffic floor 1/s_c (P7-C-R2's
  result — the rule that repriced the whole T2 family).
- **Measured-only vs if-transfer:** every band below is split. "Measured" = the
  arithmetic uses only values measured on that class (transfers shown as 1.0).
  "If-transfer" = adds flagged, unmeasured links; never booked as evidence.
- **Fair-baseline rule:** every portfolio is priced against the fair baseline
  for its class (open addressing for probes, std::sort for sorts, a modern
  columnar engine for T2), never against the campaign's own strawmen.

---

## 2. The consolidated Phase-7 measured ledger (what changed this phase)

| # | Result | Value | Class | Source |
|---|---|---|---|---|
| M1 | BatchedDependentLoad LLVM pass, straight-line chase | **1.90× [1.50,2.21]**, recovers ~100% of the manual gap; beats hand-batch at equal K by 1.13× | MEASURED, T1 | E-BDL |
| M2 | Same pass on the REAL hash-join probe | pass NULL 0.92–1.02× (blocked + predication halves perf 0.49×); **manual branchy batch16 1.47× [1.32,1.87]**; BFS: pass rejects every loop, prefetch-only 1.20× [1.10,1.26] | MEASURED, T1 | P7-X-BDL-GEN |
| M3 | IMV composition on its native chained design point | **C/B 1.16–1.29× at k=16** (CI>1, both seeds); batch-carried (interaction ≈1.0), SIMD neutral (B/A ≈1.0); Law-2 max-not-product does NOT extend to dependent-address probes | MEASURED, T1 | E-IMV2 |
| M4 | E1 mechanism (perturbation probe) | prefetched batch absorbs ~90–100% of injected latency (slope 0.134 vs bare 1.24); advantage GROWS with stream latency content 1.58×→4.05× | MEASURED (PERTURBATION), T1 | E-EV2S |
| M5 | CD-EDGE stage-1 commit overhead | ≤2% dep / ≤7% batch ckpt / ≤12% at fp=0.20 — inside the 1.5–1.9× band with 3–4× margin; wave-vs-block differentiator NOT established | SIMULATED | E-CD1 |
| M6 | LSD8 radix vs fair std::sort | **2.77–3.08× random u64 [REPLICATED]**; **0.40× (LOSS) on duplicate-heavy**; MSD/HYB lose in this implementation class | MEASURED | P7-X-RADIX |
| M7 | Galloping (OA-2) | FALSIFIED as stated: 18–23% LOSS on dense random merge; surviving win 1.6–2.7× only in Timsort-regime (gap ≥16–32) shapes; codegen-swing methodology finding (±2.5×) | MEASURED, REPLICATED | P7-X-GALLOP |
| M8 | TinyLFU admission (OA-5) | WEAKENED 1.5–5× → **1.0–1.4× regime-scoped** (serialized 1.32–1.39×; batch ≤1.08×; doorkeeper dead); R-premise refuted (MLP hides 85–94% of DRAM latency on independent probes) | MEASURED | P7-X-TINYLFU |
| M9 | Radix-partition in the join (C-R1's run link) | probe-loop 1.15× at 32 MB, **0.85–0.97× end-to-end (LOSS at DRAM)**; partitioned-PH ≡ flat PH (identity) — after work-deletion the segment is locality-immune | MEASURED | P7-C-R1 §5 |
| M10 | C4 anchor replication + composed bands | A/C PH-deletion 5.21/6.10 (32 MB), 2.70/2.41 (DRAM) — direction replicated; **hash-join composed measured-only 2.4–4.9×**; if-transfers 6–15× (4 named flags) | MEASURED + MODEL | P7-C-R1 §4 |
| M11 | T2 representation+compression+SIMD band | **≈2.3–3.3× suite geomean (central 2.9×)**, floor-capped at 1/s_c ≈ 2.7–5.2×; Phase-4's 5–7× over-booked by a cross-workload product; falsifier F1 staged + pre-registered, NOT run | MODEL (calibrated on AUDITED 2.02×) | P7-C-R2 |
| M12 | E-BDL2 build plan | skeleton + prereg; branchy guard synthesis is the one rung between manual 1.47× and an automated pass; kill rule <1.15× vs canon | PLAN | P7-C-R3 |
| M13 | Saturation audit | ~103 blind classes, 63 [MATCH]; capture–recapture N̂ ≈ 310, ~40–150 classes uncatalogued; incremental computation (SAC/differential/dynamic repair) the largest in-scope hole | AUDIT | P7-C-R4 |
| M14 | Measurement engine | champ5b SPRT+anchor: 3/4 sessions converged under weather that killed 5/5 champ5 sessions; 56% rep saving; region-exact 4/4 | MEASURED, T1 | E-CH2 |

Plus the four specialist-lane bounds carried from waves 1–7: compiler-internal
techniques 2024–26 **1.15–1.45×** stacked over fair baselines; front-end
headroom **10–20% (T3) / ≤2–5% (hot loops)**; OS/DRAM software levers
**low-single-digit ×**; the 10× frontier lives in problem redefinition (matches
the measured ≥5× results above).

---

## 3. The repricing register — every place a prior estimate was repriced

*The instruction's core ask. Old value → new value, with the repricing agent.*

| Prior estimate | Repriced to | By |
|---|---|---|
| C5 composed portfolio 14.78× median (95% CI 8.0–15.5×) | **8.62×** quiet CPU-time protocol (same-day re-measure) | RT-ext4 (Addendum 5) |
| Representation step 9.27× | **4.64×** (same protocol correction) | RT-ext4 |
| rt-c5 fair-baseline composed 1.5–2.7× warm / 3.3–5.9× DRAM | portfolio term measured **0.38–0.80× (negative)** on the hash-join class; composed total **2.4–4.9×** | C4 + C-R1 §4 |
| Composition-model hashjoin measured-only 4.60× | **2.06×** DRAM (if-transfers 19.64× → retired) | Addendum 4 + RT-ext4 |
| Phase-4 T2 portfolio "~5–7×" | representation/compression/SIMD family **2.3–3.3×**; the 5–7× was an illegal cross-workload product (T1 5.46× × suite 2×) | P7-C-R2 |
| OA-5 TinyLFU 1.5–5× (SPECULATIVE) | **1.0–1.4×** regime-scoped | P7-X-TINYLFU |
| OA-2 galloping 1.3–2× with ~0 insurance | FALSIFIED as stated; **1.6–2.7×** Timsort-regime only; insurance is −18–23% on dense random | P7-X-GALLOP |
| Radix LB-2 band 2–5× (blog-grade datum) | **2.5–3.1× random-only, distribution-fragile (0.40× on dup-heavy)** | P7-X-RADIX |
| e-imv "Law-2 exception list empty" | OVERTURNED: exception measured on the chained design point (**1.16–1.34×**) | E-IMV2 |
| e-law2x e-champ "+35%/monotone envelope" | corrected to **1.16–1.29×, k=8..16, schedule-keyed, non-monotone** | e-law2x + E-IMV2 |
| e-champ p ≈ 1e-56-class | invalid (pseudo-replication; true df 4.2–10.4); qualitative region result survives | RT-ext4 |
| d5-compiler2 kill "no pass recovers >6% of the manual gap" | OVERTURNED for the simple case (E-BDL 1.90×, ~100% of gap); re-narrowed on the real probe (pass NULL, manual 1.47× stands) | E-BDL + X-BDL-GEN |
| "Dataflow CLOSED" | **OPEN, narrowed** (CG-OoO miscategorized; WHILE row false; 0–18% selection-biased) | RT-ext3 (Addendum 7) |
| Szafarczyk 3.7× as top dataflow lead | deflated: **vs dynamic HLS, no CPU baseline in lineage** (FPL/ICFPT 2023, 2025 thesis — HLS/FPGA only); Phase-6 dataflow conclusion survives *strengthened* | P7-SZ23 + this report's search |
| E1 promoted as campaign discovery | downgraded to **prior-art confirmation** (Chen TODS'07, AMAC VLDB'16); campaign value = measured boundary | RT-ext2 (Addendum 6) |
| E1 magnitude clause "fixed head-start subsidy" | refined: freed scheduling capacity whose value **grows** with latency content (slope 0.13 vs 1.24) | E-EV2S |
| Phase-4 T3 "~3.5–4.5×" | composition-model legacy profile **1.48× measured / 2.81× with CD-EDGE (MODEL)** | composition_model_v2 run |
| Balkesen TKDE'13 radix-join 2.5–3.5× (single-thread booking) | withdrawn — numbers are **multi-threaded** (8–64 threads) | RT-ext1 (Addendum 8) |
| Backside power ~5% | **6–10% measured** (repriced UP) | phase6 d4-semi |

Net direction of all repricings: **downward at the portfolio level, upward in
mechanism precision.** Every withdrawn or inflated number was replaced by a
fairer-baseline, better-protocol one; no measured mechanism was lost.

---

## 4. The revised ranked path — T1 (probe/enumeration-shaped kernels, our silicon)

**Measured-only composed band: 2.4–4.9×** (hash-join class, C-R1 §4 — the probe
segment IS the workload; KV 4.27× C2; BFS 3.4–3.7× C1). **If-transfer band:
6–15×** on selective update-heavy episodes (four named flags: x86 extraction,
S8 episodes, directory variant, distribution gate). 10× is NOT crossed from
measured parts; the crossing is one unmeasured link per path, not a product.

Ranked levers (per-unit-gain order):

1. **Work deletion (Law-3), applied LAST.** The largest measured marginal in the
   campaign: PH probe-deletion 4.33–4.82× on-class total (C4, replicated
   5.21/6.10 by C-R1), 4.58× marginal on top of a portfolio (C2). Costs one
   build episode (see blocker B2 / experiment X6). After deletion the segment is
   locality-immune — batch (0.53–0.98×), BDL pass (1.0×), radix-partition
   (0.85–1.15×) are all measured dead there. This subsumption is now measured on
   a third class (C-R1 §5) and is the design's cheapest lever per unit of gain.
2. **Dependent-stream batch + successor prefetch, applied ONLY where deletion
   did not fire.** 1.16–1.34× at k≥8 on chained/dependent structures (E-IMV2,
   two structures), 1.47× manual branchy on the real probe (X-BDL-GEN), up to
   4.05× under heavy injected latency (E-EV2S — the lever's value scales with
   the stream's latency content). E1's mechanism is settled: latency-absorption
   capacity, not window subsidy.
3. **Layout → SIMD ordering (never reversed).** 2.83–3.10× CSR on BFS, 1.29×
   SoA on KV; SIMD after layout 1.05–1.07× (BFS) to 1.36–1.42× (KV); SIMD
   before layout is ≤1.0 (0.88–0.97×, measured twice). The interaction
   coefficient scales with vectorizable fraction (1.08–1.61×).
4. **Radix in the sort segment only, distribution-gated.** 2.5–3.1× on random
   keys; 0.40× on duplicate-heavy — a distribution check or dispatch-level
   hybrid is mandatory before adoption (experiment X7). Radix-as-partition in
   the join is measured dead end-to-end (C-R1 §5).
5. **Frontier work-deletion for BFS (S8 class)** — unmeasured if-transfer slot,
   4.5–7× MODEL; experiment X4.
6. **Dropped from the path (measured dead):** TinyLFU-class admission as a
   primary lever (1.0–1.4×, batch ≤1.08×); galloping as stated; MSD/HYB radix
   in this implementation class; radix-partition on dense domains; any batch/
   prefetch/prefetch-hider AFTER work deletion.

**Blockers (T1):** no PMU (EV-2 environment-blocked) — mechanism attributions
are perturbation-models; the macOS uncore frequency axis is uncontrolled (the
32 MB warm replication point sits above C4's CI; use C4's range as the
conservative anchor); shared-machine load (CPU-time-primary protocol mandatory);
the duplicate-key directory variant is unmeasured (the one residual-chain arm
that could add 1.47× honestly); Parquet-Select extraction is x86-conditional
and unmeasurable on M3 (slot = 1.0).

---

## 5. The revised ranked path — T2 (analytics suites, fair columnar baselines)

**Measured-only composed band (representation+compression+SIMD family):
≈2.3–3.3× suite geomean** (P7-C-R2; floor-capped 1/s_c ≈ 2.7–5.2×; Phase-4's
5–7× for this family is repriced away in §3). The family CANNOT reach 10× on
its own — it saturates at the non-traffic floor.

Ranked path to close the remaining gap (all from *different* accounts):

1. **Run falsifier F1 first** (staged, pre-registered, one day — X1 below). The
   2.3–3.3× band is MODEL; F1's three kill conditions decide it before any
   engineering is spent.
2. **Work deletion on probe-shaped segments.** e-wdcensus: ~100% of hash-join/
   JSON hot loops are deletion-eligible, ~0% of affine-DFG kernels. The suite
   share is bimodal, so the portfolio entry is workload-predicated: on
   probe-heavy T2 suites the 2.4–4.9× on-class total composes multiplicatively
   across segments with the scan family (different accounts). **This — not more
   representation work — is where the T2 gap to 10× lives.**
3. **Update-episode incremental maintenance (S8 class)** — the if-transfer's
   biggest term (≤4× class). Priced by no campaign measurement; the literature
   anchor (SAC: 3–5× from-scratch overhead, 22–600× propagation at crossover)
   makes it real but crossover-dependent (X5 below). The 6–15× if-transfer band
   on selective update-heavy episodes (C-R1 §4) already contains this flag.
4. **Sort/pipeline segment: distribution-gated LSD8 (2.5–3.1×)** — booked only
   on random-key sorts; hybrid dispatch otherwise (X7).
5. **Scan segment on x86: Parquet-Select class (2.2–4.6×, ≤10×)** — third-party
   MEASURED, PEXT/PDEP-conditional; max()-booked against compressed execution
   (same segment, same mechanism class); 1.0 on this ARM machine.
6. **Latency-family levers** (batch/prefetch/TLB): max()-booked, ≤2× on real
   apps, ≤1.0 after any deletion. Supporting lane only.

**If-transfer total (all flags hold): ~6–15× on selective, update-heavy,
probe-shaped suites.** General T2 suites: measured 2.3–3.3× + predicated
work-deletion — plausibly 4–8×, 10× only on the subset where deletion-eligible
work dominates AND an update episode exists.

**Blockers (T2):** F1 unrun (the whole band hangs on it); no x86 machine in the
loop (extraction link unmeasurable); suite-level baselines are third-party
(published-number de-rating ~30% applies); the per-query sort-order
precondition (I1's 26% regression tail) bounds suite-level adoption.

---

## 6. The revised ranked path — T3 (legacy binaries, no recompilation)

**Measured-only: ~1.48×. If-transfer (CD-EDGE, MODEL): 2.81×.** Phase-4's
"3.5–4.5×" is repriced down in §3. Ranked path:

1. **DBT-as-optimizer pipeline** (SCRIBE + PreFix + DBT): the T3 workhorse.
   New external lead found this session: **partial cross-compilation / mixed
   execution DBT measures geomean 3.03× (AArch64) / 3.18× (x86-64), peak
   13–19×** [ACADEMIC, Dec 2025, arXiv:2512.00487] — but the baseline is an
   *emulated* execution, so this is a translation-overhead elimination number,
   NOT comparable to native. De-rate per the fidelity law and gate adoption on
   an on-class falsifier (X8). If it transfers at ~2× over native, the T3 band
   rises above 2.81× for closed-source binaries — the first T3 lead above the
   phase-6 model's line.
2. **E-BDL2's automated engine** (C-R3 build plan): on-binary value requires the
   DBT integration; its source-level rungs (R2–R4) are the T1 prerequisite.
   Expected automated band if P1 holds: 1.25–1.45× on the probe class —
   T3-relevant only through the pipeline.
3. **CD-EDGE** — the only latency lever serving T3 without recompilation. E-CD1
   passed the overhead gate (≤12% at fp=0.20, 3–4× margin inside the 1.5–1.9×
   band) but FAILED to establish the wave-vs-block differentiator in the
   software model; the claim now rests entirely on gem5 stage-2 terms (ready-work
   discard, LSQ flush, block relaunch — the terms the model cannot price).
   Status: overhead-retired, differentiator-unproven.
4. **Compiler-internal stack (PGO/BOLT/eqsat/polyhedral): 1.10–1.25× stacked**
   (P7-comp2; context-sensitive PGO is the binding variable, naive defaults
   regress); eqsat is a *detector* routing to the T2/algorithm lane, not an
   optimizer; polyhedral successors fight on an island our workloads aren't on.
5. **Front-end + OS levers: 10–20% front-end headroom on T3, ≤2–5% hot loops;
   OS tax ~1–2%.** Supporting only.

**Honest T3 verdict: ~1.5× measured today; ~2.8–3.2× with the DBT lead if it
transfers; 3.5–4.5× was over-optimistic.** No measured path to 10× on legacy
binaries exists; the lane's value is coverage, not multiplier.

**Blockers (T3):** gem5 stage-2 is a heavy build (queued, not started); the
DBT lead's baseline is unfair-by-construction (needs a native-baseline falsifier);
no DBT prototype exists in-repo; front-end claims are third-party.

---

## 7. Explicit blockers register (campaign-wide)

| # | Blocker | Effect | Cheapest unlock |
|---|---|---|---|
| B1 | EV-2 PMU environment-blocked (no kperf/xctrace/sudo) | all mechanism attribution stays MODEL | Linux box with `perf` (one session) |
| B2 | PH build amortization: C4's build cost didn't amortize at 1M-probe DRAM episodes | caps work-deletion on short episodes | PtrHash-class MPHF (37 M keys/s single-thread) — X6 |
| B3 | macOS uncore frequency axis uncontrolled; shared machine | cross-session absolute values invalid; CIs must be paired | quiet-machine re-runs (the x3 protocol already handles it) |
| B4 | Parquet-Select x86-conditional (PEXT/PDEP absent on M3) | extraction link = 1.0 in all measured bands | one x86 session |
| B5 | gem5/ChampSim stage-2 not built | CD-EDGE differentiator unprovable | scheduled heavy build; or accept SIMULATED ceiling |
| B6 | E-BDL2 emitter (branchy guard synthesis) is stubbed | automated 1.25–1.45× band unproven | C-R3 R2 (2–3 d, preregistered) |
| B7 | Directory (duplicate-key) join variant unmeasured | residual-chain 1.47× arm unbooked | c4_comp.c derivative — X3 |
| B8 | Incremental-computation lane absent from DB and corpus (C-R4 #1 gap) | S8 if-transfer band has no on-class price | SAC/differential falsifier — X5 |
| B9 | T2 band MODEL-only until F1 runs | all §5 engineering premised on it | F1 — X1 |
| B10 | Capture–recapture: ~40–150 mechanism classes uncatalogued; numerical lane weakest | closure verdicts must stay dated/scoped/expiring | merge F6a randomized-NLA; scope algorithm-lane closures (C-R4's repair) |

---

## 8. Top-10 cheapest decisive experiments (ranked by information-per-day)

Each reuses a debugged harness lineage; all are single-core, preregistration-
gated, sink-fail-closed. Cost = engineering-days on this machine class.

| # | Experiment | Decides | Cost | Kill rule (pre-register before running) |
|---|---|---|---|---|
| 1 | **F1 byte-account falsifier** — already compiled + pre-registered (C-R2 §5): 4 arms early/late × u64/u16, DRAM + L1 control | the entire T2 band (2.3–3.3× vs naive-product vs account-sum) and the shared-budget interpretation of the quantization lane | **0.5–1 d** (staged) | F1a: any ratio off the account prediction ±20% → band collapses; F1b: L16/L64 > 3.5× → widen; F1c: L1 control > 1.15× → quantization isn't (only) traffic |
| 2 | **C4 directory variant** (duplicate-key perfect-directory join) — c4_comp.c derivative, adds the directory build arm + residual-chain batch16 arm | the hash-join class's honest ceiling: does 1.47× residual batch exist where deletion didn't fire; is the 6–15× if-transfer reachable measured | 1 d | if directory total ≤ 4.9× upper band → hash-join 10× path is closed measured; if ≥ 6× → first measured >6× on-class portfolio |
| 3 | **E-BDL2 R2 regression gate + R3 champ5b tuning** (C-R3's preregistered plan) — branchy emitter on the real probe, SPRT over (K, guard) | whether the 1.47× manual win automates (the only measured >1.2× single-pass compiler candidate) | 4–5 d | F1 of C-R3: best branchy cell < 1.15× vs canon → BDL reverts to manual-only |
| 4 | **S8-class frontier work-deletion on BFS** (direction-switching / visited-recheck deletion on the C1 harness) | BFS's if-transfer 4.5–7× (C-R1 §4); the largest unmeasured T1-model number | 1–2 d | < 1.2× → BFS closed at 3.4–3.7× measured, S8 model retired |
| 5 | **Self-adjusting-computation / differential-dataflow C2-style falsifier** (small-delta update workload, change-propagation arm vs recompute arm) — closes C-R4's #1 corpus gap | the S8/incremental family's on-class price (≤4× class); literature: 22–600× at crossover vs 3–5× from-scratch overhead | 2 d | if propagation never beats recompute at realistic deltas → S8 if-transfer slot drops to 1.0 and the 6–15× band deflates proportionally |
| 6 | **PtrHash-class MPHF build-amortization arm** — swap C4's PH build for a modern MPHF (37 M keys/s, 2.4 bits/key), re-run the episode-length sweep | blocker B2: the episode length at which work-deletion amortizes in the DRAM regime (C4's 59.8 ms build vs ~0.06 s per M keys → ~1 ms for 2^20 keys) | 1 d | if amortization crossover stays > 1M probes even at 30× cheaper builds → work-deletion is long-episode-only, T2 entry predicated harder |
| 7 | **Distribution-gated radix dispatch** (LSD8 vs std::sort on a dup-fraction sweep; hybrid dispatcher) | converts X-RADIX's 0.40× fragility into a safe sort-segment lever; prices the gate's inspection cost | 1 d | if the dup-fraction crossover is below ~10% duplicates, the lever is unusable on real distributions |
| 8 | **DBT mixed-execution falsifier** — run one partial-cross-compilation DBT arm (or reproduce its harness) on a campaign kernel vs NATIVE baseline | the T3 band (2.81× MODEL vs the new 3.03–3.18× ACADEMIC lead, whose baseline is emulated) | 2 d | < 1.5× over native → T3 stays ≤2.8× and the lead is booked as translation-overhead elimination only |
| 9 | **E3.0 host-verification time census on a dense corpus** (RT-ext3 repair #3: time-census a dense-numeric suite on this host, memmove attribution) | whether the 86%-extractable / 0% L1 figures survive verification; closes the dataflow OPEN-narrowed question's structural half | 0.5–1 d | if dense-corpus time-extractability ≫ 18%, the dataflow question re-opens materially (Szafarczyk-class mapping becomes a live T1 lane) |
| 10 | **gem5 stage-2 CD-EDGE window-scaling probe** (the queued heavy item; ONLY the wave-vs-block terms: ready-work discard, LSQ flush, block relaunch) | CD-EDGE's 1.5–1.9× T3 claim (the differentiator E-CD1 could not price) | 5–10 d | differentiator < 25% in sim → CD-EDGE loses its commit-side claim vs block-atomic, T3 stays at the DBT line |

Ranking logic: 1–2 are pure information (staged or one-day derivatives of
debugged harnesses); 3–6 each unlock one named if-transfer flag (B6, B7, B8, B2);
7–8 de-risk adoption of two measured-but-fragile levers; 9–10 close the two
remaining structural questions (dataflow scope, CD-EDGE claim).

---

## 9. The one-line answer to "how far can one core go?" (post-Phase-7 state)

On fair baselines: **T1 ≈ 2.4–4.9× measured (6–15× if-transfer on selective
update-heavy episodes), T2 ≈ 2.3–3.3× measured family + predicated work-deletion
(plausibly 4–8× suite-level, 10× only on the deletion-dominant subset), T3 ≈
1.5× measured (2.8–3.2× if the DBT lead transfers).** 10× is proven only for
regime changes against unfair baselines (X2's 5,300×; the 27× serial-chain
microbenchmark) and lives, as a *general* target, in problem redefinition —
the measured regularities all say the same thing: delete the work, don't hide
it; and after deletion, nothing locality-shaped is left to hide.

---

## TOP-3

1. **The composed-program map is now measured end-to-end on three classes, and
   it converges on one design: work-deletion LAST, locality levers only on
   segments deletion didn't reach.** Hash-join 2.4–4.9× measured (C4+C-R1),
   KV 4.27× (C2), BFS 3.4–3.7× (C1); batch/prefetch after deletion measured
   dead three times (0.53–0.98×, 1.0× pass, 0.85–1.15× partition); the one
   measured Law-2 exception (batch×successor-prefetch, 1.16–1.34×, E-IMV2 +
   E-EV2S's absorption-capacity mechanism) lives only on dependent streams
   where deletion can't fire. The 6–15× if-transfer band is one unmeasured
   link per path (x86 extraction, directory variant, S8 episodes), never a
   product. [MEASURED synthesis of waves 1–7 + E-*/X-* + C-R1/C-R2]

2. **Every prior-phase over-estimate died the same way — a cross-workload or
   unfair-baseline product — and every repricing in the register (§3) points
   the path at the same place: T2's gap to 10× lives in work-deletion and
   update episodes, NOT in more representation/compression work (C-R2: family
   capped at 1/s_c ≈ 2.7–5.2×); T3's 3.5–4.5× was over-booked (1.48× measured,
   2.81× MODEL).** The repriced path's first three moves are already staged:
   F1 (pre-registered, compiled, unrun — 0.5–1 d), the C4 directory variant
   (1 d), and E-BDL2 R2 (preregistered, 4–5 d). [AUDIT + MODEL]

3. **The saturation verdict is per-lane real and globally incomplete — and the
   biggest uncatalogued lever is incremental computation at the system level
   (SAC / differential dataflow / dynamic graph repair), absent from both
   corpora (C-R4 #1).** The literature anchor (3–5× from-scratch overhead,
   22–600× propagation at crossover) plus the campaign's S8 if-transfer slot
   make it the single highest-value unpriced mechanism class: experiment X5
   (2 d) decides whether the 6–15× band's update-episode flag is real before
   any closure claim about the algorithm lane is renewed. Capture–recapture
   says ~40–150 mechanism classes remain uncatalogued — closure verdicts stay
   dated, scoped, expiring. [AUDIT + ACADEMIC anchors]

## Provenance

- All measured values trace to committed raw CSVs and preregistrations cited in
  §2's source column; repricings trace to phase6/SYNTHESIS.md Addenda 5–8 and
  the listed Phase-7 reports. No number in this report is newly measured.
- External (this session, 8 searches): Szafarczyk FPL/ICFPT 2023 + Glasgow thesis
  2025; Acar ABBT06 (CMU); PtrHash SEA 2025 (arXiv:2502.15539); Roaring bitmaps
  (arXiv:1402.6407); Ramalingam–Reps (J. Algorithms '96 + follow-ups); partial
  cross-compilation DBT (arXiv:2512.00487); DataFusion EPIC #17635 / Komira PR
  #1928; LLVM LoopPredication/LoopVersioning/Vx guarded-load batching.
- Files read for deconfliction: FINDINGS_MAP.md, phase7/RECONCILIATION.md,
  phase7/AGENT_LEDGER.md, phase6/SYNTHESIS.md (+Addenda), phase6/c1..c5-comp.md,
  phase6/hypergraph/composition_model_v2.py (read only), all phase7/reports
  listed in §0. No git commands used; this is the only file written.
