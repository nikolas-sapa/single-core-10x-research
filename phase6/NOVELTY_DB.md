# Phase 6 Novelty DB — merged wave-1 entries

**What this is:** the consolidated novelty database for Phase 6, wave 1. Every
novelty entry staged by the fourteen wave-1 division/cross-domain reports in
`phase6/` is merged here exactly once, with worker attribution preserved,
evidence labels preserved, single-core assessment, potential band, and the
cheapest falsifier carried through. Nothing else in the repo was touched; the
source reports remain the prose record and this file is the entry record.

**Date of merge:** 2027-01-01.
**Deconfliction inputs:** `AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`,
`phase5/NOVELTY_DB.md` (full, incl. all staged-entry sections).

**Source reports (14):**
`d1-front1.md`, `d2-exec1.md`, `d3-mem1.md`, `d4-semi1.md`, `d5-compiler1.md`,
`d7-data1.md`, `d8-os1.md`, `d9-hist1.md`, `d10-xdom1.md`, `d11-auto1.md`,
`d12-alt1.md`, `f9a_crossdomain.md`, `f9b_crossdomain.md`, `f9d_crossdomain.md`.

## NOVELTY LEDGER (one line per merge)

```
merged D1F-1   from d1-front1        — unchanged
merged D1F-2   from d1-front1        — unchanged
merged D1F-3   from d1-front1        — unchanged
merged D1F-4   from d1-front1        — unchanged
merged D1F-5   from d1-front1        — unchanged
merged D1F-6   from d1-front1        — unchanged
merged D2E-1   from d2-exec1         — edited
merged D2E-2   from d2-exec1         — merged-with-D9H-4
merged D2E-3   from d2-exec1         — edited
merged D2E-4   from d2-exec1         — edited
merged D2E-5   from d2-exec1         — edited
merged D3M-1   from d3-mem1          — edited
merged D3M-2   from d3-mem1          — edited
merged D4S-01  from d4-semi1         — edited
merged D4S-02  from d4-semi1         — edited
merged D4S-03  from d4-semi1         — edited
merged D4S-04  from d4-semi1         — edited
merged D5C-1   from d5-compiler1     — edited
merged D7D-1   from d7-data1         — unchanged
merged D7D-2   from d7-data1         — unchanged
merged D7D-3   from d7-data1         — unchanged
merged D7D-4   from d7-data1         — unchanged
merged D7D-5   from d7-data1         — unchanged
merged D8-OS-1 from d8-os1           — edited
merged D8-OS-2 from d8-os1           — edited
merged D8-OS-3 from d8-os1           — edited
merged D8-OS-4 from d8-os1           — edited
merged D8-OS-5 from d8-os1           — edited
merged D8-OS-6 from d8-os1           — edited
merged D8-OS-7 from d8-os1           — edited
merged D9H-0   from d9-hist1         — unchanged
merged D9H-1   from d9-hist1         — unchanged
merged D9H-2   from d9-hist1         — unchanged
merged D9H-3   from d9-hist1         — unchanged
merged D9H-4   from d9-hist1         — merged-with-D2E-2
merged D9H-5   from d9-hist1         — unchanged
merged D9H-6   from d9-hist1         — unchanged
merged D10-01  from d10-xdom1        — edited
merged D10-02  from d10-xdom1        — edited
merged D10-03  from d10-xdom1        — edited
merged D10-04  from d10-xdom1        — edited
merged D10-05  from d10-xdom1        — edited
merged D11-1   from d11-auto1        — unchanged
merged D11-2   from d11-auto1        — unchanged
merged D11-3   from d11-auto1        — unchanged
merged D11-4   from d11-auto1        — unchanged
merged D11-5   from d11-auto1        — unchanged
merged D11-6   from d11-auto1        — unchanged
merged D11-7   from d11-auto1        — unchanged
merged D12a-01 from d12-alt1         — unchanged
merged D12a-02 from d12-alt1         — unchanged
merged D12a-03 from d12-alt1         — unchanged
merged D12a-04 from d12-alt1         — unchanged
merged D12a-05 from d12-alt1         — unchanged
merged D12a-06 from d12-alt1         — unchanged
merged D12a-07 from d12-alt1         — unchanged
merged D12a-08 from d12-alt1         — unchanged
merged F9A-1   from f9a_crossdomain  — edited
merged F9A-2   from f9a_crossdomain  — edited
merged F9A-3   from f9a_crossdomain  — edited
merged F9A-4   from f9a_crossdomain  — edited
merged F9A-5   from f9a_crossdomain  — edited
merged F9B-1   from f9b_crossdomain  — edited
merged F9B-2   from f9b_crossdomain  — edited
merged F9B-3   from f9b_crossdomain  — edited
merged F9D-01  from f9d_crossdomain  — unchanged
merged F9D-02  from f9d_crossdomain  — unchanged
merged F9D-03  from f9d_crossdomain  — unchanged
merged F9D-04  from f9d_crossdomain  — unchanged
merged F9D-05  from f9d_crossdomain  — unchanged
```

**Entry counts per division** (staged → merged; "merged" = final entries in this file):

| Division / section | Source report(s) | Staged | Merged |
|---|---|---|---|
| 1 — Front end / fetch bandwidth | d1-front1 | 6 | 6 |
| 2 — Execution models | d2-exec1 | 5 | 5 (one merged-with D9H-4) |
| 3 — Memory (load reuse) | d3-mem1 | 2 | 2 |
| 4 — Semiconductors / 3D packaging | d4-semi1 | 4 | 4 |
| 5 — Compiler (heap layout) | d5-compiler1 | 1 | 1 |
| 6 — *(no wave-1 report staged in `phase6/`)* | — | 0 | 0 |
| 7 — Data structures (hashing) | d7-data1 | 5 | 5 |
| 8 — OS / translation tax | d8-os1 | 7 | 7 |
| 9 — History / graveyard | d9-hist1 | 7 | 5 (D9H-4 merged into D2E-2; D9H-0 in meta) |
| 10 — Cross-domain physics | d10-xdom1 | 6 | 4 (D10-05 in meta; D10-06 dropped) |
| 11 — Auto-discovery (RL/LLM) | d11-auto1 | 7 | 7 |
| 12 — Alternative computing (FPGA) | d12-alt1 | 8 | 7 (D12a-08 in meta) |
| Cross-disciplinary | f9a, f9b, f9d | 13 | 12 (F9A-2 in meta) |
| Meta / governance | D9H-0, D10-05, F9A-2, D12a-08 | — | 4 |
| **Total** | | **70 staged** | **69 merged** |

**Deconfliction status vs phase4/5 DBs:** no wave-1 staged entry was a pure
restatement of an existing DB entry — all fourteen workers pre-deconflicted
against `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md`, and the phase-1
compendium, and the check was re-run at merge time. Several staged items are
*extensions/amendments* to existing entries (D4S-01/02 → F12a-02; D9H-3 →
phase2/lane4 Raw stub; D9H-4 → D2E-2; D3M evidence-update → probe_report/Apple
LVP; D5C-1 → phase4-D4 PreFix); these are merged with cross-references, not
dropped. See Appendix A. Dropped threads are in Appendix B.

Entry format per entry: ID · title · staged-by · evidence label · tier ·
mechanism · evidence · single-core compliance · potential band · cheapest
falsifier.

---

## Division 1 — Front end / instruction-fetch bandwidth (d1-front1)

Lane context: phase-5 front-end worker `f1a` failed on the API limit and never
ran; the fetch **bandwidth** wall (as opposed to prediction accuracy) was in
nobody's assignment before this report.

### D1F-1 — BTB-X: storage-effective BTB organization + BTB prefetching
- **Staged by:** d1-front1. **Label:** [MEASURED, simulator on server traces]. **Tier:** T3.
- **Mechanism:** split the BTB into a small first-level structure sized for the fetch loop plus a larger, prefetched second level; the predictor runs on the small BTB and misses are absorbed asynchronously. Attacks *fetch bubbles from BTB misses* — a capacity/latency limiter no accuracy improvement (TAGE-class) can touch. Decouples BTB capacity from fetch timing; wrong-path work shrinks while fetch keeps streaming.
- **Evidence:** Asheim et al. (NTNU), BTB-X, HPCA 2023 (arXiv:2301.03899): **geomean 39% speedup over FDIP on server workloads (up to 83%)** at fixed storage, vs 32% for conventional BTB organizations.
- **Why missed:** every DB branch entry is an *accuracy* entry; BTB capacity/latency as a fetch-bandwidth limiter was never catalogued; "branch runahead" was logged without its industrial form (FDIP + BTB prefetch) ever being priced.
- **Single-core:** perfect — pure front-end structure.
- **Band:** T3-concentrated (30–40% class on large-footprint binaries); ~1.0× on tight T1/T2 kernels.
- **Cheapest falsifier (~½ day):** EV-2 kperf topdown (`frontend_retired.l1i_miss`-class, BTB-miss-class events) on our T2 kernels + one large legacy binary. If total front-end bound <5% on the T2 suite, the lane is bounded there and concentrates in T3.

### D1F-2 — PDIP: priority-directed instruction prefetching
- **Staged by:** d1-front1. **Label:** [MEASURED, simulator + real server workloads]. **Tier:** T3.
- **Mechanism:** plain FDIP prefetches every predicted path; PDIP ranks prefetch candidates by branch-prediction confidence + branch density, spending a scarce prefetch queue only on paths that will actually be fetched — prefetch-slot allocation as a scheduling problem.
- **Evidence:** Godala et al. (Princeton/CMU), ASPLOS 2024: **+3.2% IPC geomean across 16 server workloads, up to +5.1% (Cassandra)** over FDIP at a 43.5 KB budget.
- **Single-core:** perfect. **Band:** T3 secondary to D1F-1 (they compose: BTB-X fixes lookup, PDIP fixes queue allocation); ~+3% class; T1/T2 ~1.0×.
- **Cheapest falsifier:** the same half-day PMU topdown as D1F-1.

### D1F-3 — Hierarchical Prefetching: SW–HW cooperative instruction prefetch
- **Staged by:** d1-front1. **Label:** [MEASURED, simulator, 11 server workloads]. **Tier:** T3.
- **Mechanism:** compiler emits prefetch/prioritization metadata along cold→hot transitions; hardware prefetches at L1I/L2I with the hints. Software knows control flow ahead of hardware and hands it over as hints — the front-end analogue of "algorithm gives structure to hardware." **Not code layout** (BOLT/Propeller move code; this passes flow knowledge).
- **Evidence:** ASPLOS 2025: **+6.6% average over FDIP** on 11 server workloads.
- **Single-core:** perfect. **Band:** strongest software-side fetch lever found; only one that composes with the T3 pipeline (hints insertable in the DBT pass): +5–7% segment on T3; T1/T2 ~1.0×.
- **Cheapest falsifier:** the same half-day PMU topdown as D1F-1.

### D1F-4 — TRRIP: temperature-based i-cache replacement
- **Staged by:** d1-front1. **Label:** [ACADEMIC — venue unconfirmed]. **Tier:** T3.
- **Mechanism:** RRIP-style recency replaced by per-line *temperature* (hot/cold from fetch behavior) for i-cache insertion/replacement; targets the "footprint exceeds L2I" regime created by 30%/yr footprint growth. Instruction-side variant of the catalogued data-side RRIP/Hawkeye — the DB never carried the I-side.
- **Evidence:** arXiv:2509.14041 (2025); not chased to final venue/numbers within budget.
- **Single-core:** perfect. **Band:** low single digits, T3-only.
- **Cheapest falsifier:** the D1F-1 PMU topdown; kill if L2I miss-bound fraction <3%.

### D1F-5 — The measured front-end wall (methodology anchor)
- **Staged by:** d1-front1. **Label:** [MEASURED, third-party]. **Tier:** methodology.
- **Mechanism:** front-end stalls occupy **15–30% of all pipeline slots** on production fleet code (Kanev et al., ISCA 2015); many jobs show 5–10% of cycles completely starved; instruction footprints grow **~30%/year**. On SPEC CPU2017, L1I MPKI is 0–11 with low geomean (Song et al., HPCA 2021) — the wall is **real-code-shaped, not SPEC-shaped**, which is why a SPEC-kernel campaign never tripped it. Decode decomposes into three sub-walls: fetch bandwidth, decode bandwidth, branch accuracy.
- **Portfolio consequence:** a front-end stall fraction *f* caps every core-side lever at (1−f) — add *f* to the D7 serial-fraction accounting like the serial-chain wall. T1/T2 expected small; T3 expect 10–30% → new composable member for the T3 pipeline (D1F-3 hints via DBT, D1F-1 for any large-footprint binary).
- **Cheapest falsifier:** the D1F-1 half-day kperf topdown sets *f* per tier and prices/kills D1F-1..4 in one run. ρ-trap N/A (no memory-latency claims); F2-05.5 pinning rule applies.

### D1F-6 — Beyond-TAGE accuracy pointers (f1a relaunch fodder)
- **Staged by:** d1-front1. **Label:** [ACADEMIC]. **Tier:** T2 (not priced).
- **Mechanism/evidence:** Bullseye predictor (arXiv:2506.06773, 2025; 28 KB subsystem on top of 159 KB TAGE-SC-L); IP-CaT (ISCA 2026, arXiv:2605.12433; I$+TLB orchestration around L1I prefetching, +1.8%, confirms the prefetch class).
- **Single-core:** perfect (accuracy side). **Band:** pointer entries for the failed `f1a` lane relaunch; not portfolio material.
- **Cheapest falsifier:** belongs to the f1a relaunch, not this DB.

---

## Division 2 — Execution models (d2-exec1)

Lane context: phase-5 worker `f4a` (dataflow window management) failed on the
API limit and never ran. Dedup verdicts from the worker: CPR, kilo-instruction
windows, EDGE/TRIPS, CRIB, CFP, Freeway, Forward Slice Core, CFD, DiAG,
Monsoon ETS (s4 N-S4-2), ordered-shred probe design — all catalogued, not re-logged.

### D2E-1 — Trace Processors: the missing commit-side catalogue entry
- **Staged by:** d2-exec1. **Label:** [ACADEMIC]. **Tier:** — (catalogue completion).
- **Mechanism:** trace-granular commit with checkpointed recovery and multiple concurrent instruction windows (Rotenberg, Jacobson, Sazeides, Smith, MICRO 1999) — von Neumann issue inside each trace. Absent from every phase's catalogue (only "Multiscalar (boundary)" is logged).
- **Evidence:** MICRO 1999, confirmed by search this session.
- **Single-core:** yes. **Band:** no × of its own beyond catalogued kilo-window numbers; logged to prevent re-hunting; commit-side prior art for D2E-3 and phase4/D8's chain-retire proposal; trace-granular commit under DBT is the natural commit model for a DBT-emitting T3 core.
- **Cheapest falsifier:** none (dedup/anchor entry).

### D2E-2 — WaveScalar: the third dataflow pole + the serial-code null result
**Merged entry: D2E-2 (d2-exec1) + D9H-4 (d9-hist1) — same mechanism, merged at deconfliction.**
- **Staged by:** d2-exec1 (negative-space completion) and d9-hist1 (measured serial-code record). **Label:** [SIMULATED, in-paper]. **Tier:** — (evidence/negative-space entry).
- **Mechanism:** spatial dataflow cache with STEER control and wave ordering (Swanson et al., MICRO 2003 / TOCS 2007); checkpoints only for coarse speculation/deadlock avoidance — the third pole the DB never drew (static mapping: TRIPS; dynamic DFG: CRIB/DiAG; spatial dataflow cache: WaveScalar). Its memory system (wave-ordered memory / timestamp ordering) gives dataflow *sequential semantics* — solved-then-forgotten, simulation-only.
- **Evidence (the number that matters):** on **single-threaded SPECint-class code the WaveCache matched a Pentium-4-class OoO core — ≈1.0×, not more** — at lower area (ACM TOCS 25(2), 2007). The headline wins (up to 47× average) are all 128-thread multithreaded, outside the campaign's constraint by construction.
- **Why it matters:** the cleanest **null result** in the dataflow literature for single-thread performance; with DiAG (1.18×) and TRIPS compiled (0.6×) it makes **three independent confirmations that OoO absorbs essentially all single-thread ILP** — the empirical foundation of "the frontier is not mapping machinery," now citable as a triad.
- **Single-core:** the single-thread result is exactly the relevant regime; compliant. **Band:** 0× (null result by design); warns against any proposal expecting dataflow firing to beat OoO on serial code without changing the workload's structure.
- **Cheapest falsifier:** 10-minute citation check that the TOCS'07 baseline is a same-era aggressive OoO (per the paper's config tables, it is) before the synthesis quotes it.

### D2E-3 — CD-EDGE: checkpointed dataflow execution (THE division discovery)
- **Staged by:** d2-exec1. **Label:** [THEORETICAL] as a system (never built); every component [ACADEMIC] with measured antecedents. **Tier:** T3-first, T2-secondary.
- **Mechanism:** a core that (a) extracts DFG regions *at runtime* from an ordinary instruction stream (DiAG/CRIB-class: register-lane tags build the DFG dynamically; no static placement, no recompilation; precise interrupts preserved), (b) fires them EDGE-style (direct-target delivery into consumer slots — deletes wakeup/select, the Palacharla O(W²) CAM wall, from the critical path), and (c) commits/recovers at **checkpoint granularity, not block granularity**: CPR-style selective checkpoints at low-confidence branches and region heads (≤8 live rename-map snapshots, measured COVHD 9–32 instructions), program-order commit, recovery = nearest-checkpoint restore + re-fire of only the in-flight DFG *wave* (no block-atomic flush, no per-block LSQ, no if-conversion; control flow keeps its own CFD-style pipe). **Every pairwise combination in this 2×2 exists (TRIPS: block checkpoints + dataflow; DiAG: dynamic DFG, no recovery machinery; Trace Processors: checkpointed region commit, no dataflow; CPR: checkpoints, program-order issue) — the fine-grained corner was never built.** Both parent lines stopped publishing (~2009) before the other's mechanism was cheap enough to matter.
- **Evidence:** CPR MICRO 2003 measured tables; CPROB IEEE 2009; Trace Processors MICRO 1999; DiAG ASPLOS 2021 (in-order bound 1.18×); Palacharla ISCA 1997; Pajuelo 2006 kilo-window×prefetch (+49.5% SPECint / +88.9% SPECfp); TRIPS ASPLOS'09 post-mortem; Elbrus E2K deferred-fault [PROVEN-shipped] as the commit-time fault-resolution affordance.
- **Single-core:** exact — one stream, one core; checkpoints are core-private rename-map snapshots; no coherence/SMT/second core anywhere.
- **Band (honest, law-constrained):** ~**1.5–1.9×** on memory-latency-bound segments as a *replacement* for software batch — a kilo-window is a latency hider, so per the saturation-cancellation law CD-EDGE × batch/prefetch is **max(), not product** (booking it as product would double-count the 14.8× batch16 lever). Marginal over already-batched T2 code: ~1.0–1.3× [THEORETICAL]. **T3 is where the band is real:** the only latency-hiding lever in the portfolio that needs no recompilation (DBT front end emits into the CD-EDGE core) — an E9' serial-chain-endgame lever. Kernel upside above 1.9× (TRIPS hand-optimized hit ~3×) is speculative until the E3.0 census.
- **Composition:** × layout-unlocks-SIMD orthogonal (clean product, memory-cap booking rule); × software batch/prefetch = max(); × CFD designed-in synergy; × Elbrus deferred-fault = E2K speculation-bit pattern at checkpoint granularity.
- **Cheapest falsifier (two stages):** **Day 1** — E2f-probe abort-overhead bound: checkpoint at every k-th dynamic instruction (k=32/128/512) on the W2 hash-join harness, inject a measured mispredict/violation rate, compare wave-granular vs whole-region re-execution against the 4.16× batch16 anchor. Kill: if wave-granular recovery is within noise of whole-region flush, CD-EDGE loses its differentiator → negative entry. **Days 3–5** — ChampSim/gem5: (i) baseline OoO 224-entry, (ii) checkpoint-commit 2K window + conventional issue, (iii) checkpoint-commit 2K + dataflow firing. Kill if (ii) captures ≥80% of (iii)'s IPC (hybrid redundant with checkpointed kilo-window); confirm T3 band if (iii) ≥1.3× over (i) on memory-bound traces *without* software batching. Sattolo protocol + EV-1 paired A/B on any pointer-chase segment.

### D2E-4 — TRIPS whole-block flush cost as a priced design constant
- **Staged by:** d2-exec1. **Label:** [ACADEMIC + MEASURED-by-probe-when-run]. **Tier:** measurement entry.
- **Mechanism:** the block-atomic recovery tax (whole 128-instruction hyperblock discard, per-block LSQ flush, two-step block-exit prediction) is named in every post-mortem but never quantified as a bookable number. Stage it as the D2E-3 Day-1 probe output; the shared harness also prices phase4/D1's ordered-shred abort emulation — **one probe, two ledger entries**.
- **Single-core:** yes. **Band:** defined by the probe. **Cheapest falsifier:** the D2E-3 Day-1 probe itself.

### D2E-5 — CPROB: the checkpoint-commit lineage was alive until 2009
- **Staged by:** d2-exec1. **Label:** [ACADEMIC]. **Tier:** — (strengthening citation; extends the catalogued CPR entry).
- **Mechanism/evidence:** "Checkpoint Processing with Opportunistic Minimal Recovery" (IEEE, 2009) — the last published descendant of the CPR line. Establishes that the checkpoint-commit lineage's silence after 2009 is a *field-level abandonment*, not a demonstrated dead end; feeds the why-missed argument for D2E-3 and dates the open intersection precisely.
- **Single-core:** yes. **Band:** none (citation). **Cheapest falsifier:** none.

---

## Division 3 — Memory: in-flight duplicate-load merging / load reuse (d3-mem1)

Division verdict: the mechanism class is real and uncatalogued, but the 2020–26
state of the art is measured and its gain class is single-digit percent, not 10×.
The genuinely missed part is the **audit value**: duplicate-load frequency caps
how much "load-bound time" the serial-chain levers (E9', batch, Ravenel-class)
can claim.

### D3M-1 — Constable-class load-execution elimination (safe stable-load reuse)
- **Staged by:** d3-mem1. **Label:** [ACADEMIC, author-reported simulation]. **Tier:** T2 candidate.
- **Mechanism:** a Stable Load Detector builds confidence (increment on address+value match, halve otherwise, threshold 30) that a PC's load always returns the same value; once confident, subsequent dynamic instances are **never executed** — the result is forwarded from a tracked copy until a source-register write or store/snoop invalidates it. Correctness is *architectural* (reuse, not speculation) — the safe middle ground between the catalogued value-prediction **negative entry** and standard MSHR miss-coalescing (which merges misses only; same-address *hits* still fully execute).
- **Evidence:** Constable (Bera et al., ISCA 2024; Intel+ETH/IISc/KAUST/Bilkent; arXiv:2406.18786): **5.1% avg / 8.8% SMT over 90 workloads** (PC-relative 1.1%, stack 2.6%, register 1.8%). Headroom: **34.2% of dynamic loads are global-stable** (IISWC 2025 census); **33–67% of loads redundant even at -O3** (LoadSpy, Su et al., IISWC 2019) — aliasing proofs fail through opaque pointers; only runtime address knowledge removes them.
- **Single-core:** perfect — core-local; needs no SMT/SIMD/threads; composes with software levers because it acts on loads the compiler already failed to remove.
- **Band:** 1.05–1.09× standalone [ACADEMIC]; ~1.02–1.05× after composition [SPECULATIVE]. Not a 10× lever. Portfolio role: (a) energy, (b) LQ-pressure relief extending window-scaling levers, (c) an **honesty cap on load-bound claims**.
- **Honesty cross-link (constraint on existing STRONG findings):** duplicate-load frequency is the upper bound on double-counting in serial-chain estimates — E9'/Ravenel-style gains on pointer-chasing kernels partially bank the same latency multiple times when the same address is re-loaded within one chain. The Sattolo correction fixed the *permutation* trap but does **not** deduplicate value-identical re-loads; subtract the census fraction from claimed load-bound time before X3. [MEASURED-capable, not yet run]
- **Cheapest falsifier (1 day):** perf/LDQ-instrumented census on OUR kernels (Sattolo-corrected chains included): dynamic loads whose address+value match a previous instance. Expected-GSL-fraction × Constable per-class gain <2% ⇒ drop from every portfolio; >5% ⇒ stage next to AMU-class.
- **Evidence-update (append to probe_report/Apple LVP reading, not a new entry):** Apple's LVP (M3/A17 Pro+, SLAP/FLOP, USENIX Sec'25) is shipped proof that *value-side load reuse is in production silicon*, not just an attack surface; FLOP doubles as its mispredict-rate oracle. Shipped LVP already absorbs part of the GSL fraction on Apple cores ⇒ Constable-class gains there are *smaller than ISCA'24 reports on non-Apple baselines*.

### D3M-2 — Same-window in-flight duplicate-load merging for HITS (minor, likely closed)
- **Staged by:** d3-mem1. **Label:** [THEORETICAL/SPECULATIVE]. **Tier:** minor.
- **Mechanism:** merge a load onto an earlier same-address in-flight load inside the LDQ (extends miss-only MSHR coalescing to hits), PC-agnostic — catches unrolled loops, vectorized tails, different-PC pointer aliases, and first-ever duplicates where Constable's confidence (threshold 30) has not built — and on ρ-cycle-prone short-phase kernels confidence may never build. No 2020–26 CPU paper does this at window scope for hits (GPUs do it by construction).
- **Single-core:** perfect — pure LSU change. **Band:** ≤ Constable's, likely a fraction — window-scope duplicates are the tail of the 34.2%; likely ≤1.02× on our suite.
- **Cheapest falsifier:** in the D3M-1 census, additionally count same-address loads *co-resident in the window* (replay-window timestamps via an open OoO model); if <1% of loads, close the thread permanently.

---

## Division 4 — Semiconductors / 3D packaging (d4-semi1)

Extends phase5 F12a-02's vertical-wire latency anchors (MIV 40 ps / TSV 720 ps /
X3D +2.35 ns / UCIe <2 ns — all catalogued, not re-logged). The gap filled: the
DB inferred "shipped 3D ≈ 2–3 ns/crossing" from bump-bonded X3D alone; the
hybrid-bonding class was built and measured in 2021 and sits far below that.

### D4S-01 — Real-silicon hybrid-bond logic-over-logic crossing latency: ~0.1–0.4 ns
- **Staged by:** d4-semi1. **Label:** [MEASURED]. **Tier:** physics budget (constant).
- **Mechanism:** face-to-face Cu-Cu hybrid wafer bonding at BEOL top-metal pitch replaces bump+underfill+TSV stacks; the inter-tier path degenerates to two short local vias plus the bond interface — electrically a global-wire segment at the core's clock, no PHY needed.
- **Evidence:** Arm Research + imec + GlobalFoundries, high-density logic-on-logic 3DIC, 5.76 µm-pitch face-to-face hybrid bonding on 12 nm FinFET (VLSI Technology Symposium 2021, IEEE 9372120; measurements at IEDM 2021): a **synchronous Neoverse CMN-600 cache-coherent mesh closed timing at 2.4 GHz across the bond** (417 ps period ⇒ per-crossing ~100–400 ps, single-cycle class), bandwidth density **3.4 TB/s/mm²**, **0.02 pJ/bit**, RC "comparable to on-chip global wires."
- **Why missed:** indexed under packaging terms, never under "latency"; the DB's "latency play must wait for M3D" ruling silently applied the bump-bonded X3D number to the hybrid-bonded future — a 5–25× error in that direction.
- **Single-core:** fully compliant — wiring, not parallelism; shortens wire-delay-dominated dependent chains (the serial-chain endgame premise).
- **Band:** not a standalone multiplier — a **budget constant**. A 3D-partitioned tag/data L2 or core-attached SRAM-CIM tier pays ~0.1–0.4 ns/crossing instead of ~2–3 ns; M3D ~40 ps when it matures. Moves F12a-02's maturity estimate from "5–10 yr out" to "demonstrated 2021; shipping-class roadmaps (Foveros Direct, SoIC-3D, imec CMOS 2.0) 2025–2030" [SPECULATIVE roadmap part].
- **Cheapest falsifier (~½–1 day):** pull the VLSI'21/IEDM'21 timing tables; if any inter-tier path is declared multi-cycle/retimed, revise to ~0.8–1.2 ns/crossing — conclusion survives weakened.

### D4S-02 — The crossing-capacitance ladder: one calibrated constant per 3D class
- **Staged by:** d4-semi1. **Label:** [MEASURED parasitics / THEORETICAL delay]. **Tier:** constants.
- **Mechanism:** delay tracks capacitance as driver-loads. The fifth, previously missing rung — the one all shipping 3D logic will use: **MIV ~1 fF** (CoolCube-class, [MEASURED]) | **hybrid bond pad 0.17–7.2 fF** (7.2 fF for 10/20 µm, Ansys Q3D; sub-fF at 9 µm) [MEASURED] | **µbump ~21.8 fF** | **C4 ~70 fF** [VENDOR] | **µm-scale TSV 80–122+ fF** [MEASURED]; bond density ~12,346/mm² at 9 µm hybrid pitch vs ~772/mm² at 36 µm µbump (**16×**) [MEASURED].
- **Why missed:** packaging literature reports capacitance, architecture literature reports ns — the rung fell between the vocabularies. Retro-check: the catalogued 720 ps TSV anchor is *consistent* with the measured 80–122 fF; the 40 ps MIV anchor stands.
- **Single-core:** constants; feeds every future core-attached-unit pricing (F12a's stated purpose).
- **Band:** converts F12a-02's falsifier to a three-way (M3D 40 ps / hybrid 0.1–0.4 ns / µbump 2–3 ns): a vertical SRAM-CIM tier with ~10 dependent crossings contributes 0.4–4 ns (hybrid) vs 23 ns (µbump) — the hybrid-bond class is already near-latency-neutral.
- **Cheapest falsifier:** none beyond D4S-01's (same numbers from the other direction). ρ-trap not applicable (RC parasitics, not pointer-chase latencies).

### D4S-03 — Graphcore Bow: first shipping hybrid-bond processor; win channel is power delivery
- **Staged by:** d4-semi1. **Label:** [MEASURED]. **Tier:** taxonomy (extends F12a-02's single X3D datapoint to two).
- **Mechanism:** two-die wafer-on-wafer (SoIC-class), top die = power delivery; inductance of package-level power routing limits Vdd droop headroom — moving power delivery one die down stiffens the supply. No logic signal crosses the bond in the hot path; no serial-chain claim.
- **Evidence:** Bow-2000 IPU (2022): **1.85 GHz vs 1.325 GHz (+40%) clock, up to +40% performance, 16% better perf/W** vs identical-logic GC200 (EE Times / IEEE Spectrum / Graphcore).
- **Taxonomy finding:** every shipped 3D logic part to date (X3D, Bow, Lakefield) monetizes capacity, bandwidth, or power delivery — **none yet shortens a dependent signal path** — while the latency-grade technology was demonstrated in silicon in 2021 (D4S-01). The DB currently conflates "shipped" with "demonstrated."
- **Single-core:** compliant (frequency gain accrues to the single thread), but the win channel is the catalogued frequency-wall axis, not a new mechanism.
- **Band:** one-time ~1.4× *inside* the catalogued perf/W knee (~4.5–5 GHz); not additive.
- **Cheapest falsifier:** none needed (vendor-measured, multiple outlets).

### D4S-04 — CFET is cell-internal stacking: NOT a vertical-wire technology (boundary ruling)
- **Staged by:** d4-semi1. **Label:** [MEASURED roadmap / boundary]. **Tier:** negative/boundary.
- **Mechanism:** CFET = nMOS tier stacked over pMOS tier *inside one standard cell* (separation ~tens of nm; crossings are local contacts, sub-ps [THEORETICAL]). Status: functional stacked nanosheet FETs demonstrated; <450 °C top-tier thermal budget (low-temp gate stacks, hydrogen-plasma SiO₂ treatment); bottom-pFET access resistance 1,753 → 378 Ω·µm, survival 45% → 85%; adoption targeted ~A3 node, ~2033 (imec roadmap 2024–26).
- **Ruling:** CFET's payoff is density/cell height, not wire latency; it adds no macro-scale routing dimension and must **not enter F12a-02's vertical-wire math**. Boundary flag: tier separation must reach routing scale (bond pitch µm, not nm) before crossings become wires — that is hybrid bonding (D4S-01) and M3D, not CFET.
- **Single-core:** compliant but no direct chain-shortening claim; contribution 0 direct (standard scaling multiplier already priced in Phase 1's GAA entry).
- **Cheapest falsifier:** none — a classification; falsified only if someone builds cell-scale CFET *routing* between functionally separate tiers (that would be M3D by another name).

**Amendment note (append to F12a-02, not a new entry):** re-run F12a-02's EV-2
falsifier ("drop if <1.2×") at **+0.1–0.4 ns/hop (hybrid bond, silicon-demonstrated)**
and **+40 ps/hop (M3D)**; the +2.35 ns branch priced the µbump class for a
hybrid-bonded future and is dead. Predicted close-rate of the T2 gap (~1.4–2×)
by a monolithic-3D vertical SRAM-CIM tier improves in the hybrid-bond case;
shorten the maturity clause to "hybrid-bond class 2025–2030, M3D 2030+"
[SPECULATIVE]. All original anchors stand.

---

## Division 5 — Compiler: profile-guided heap layout (d5-compiler1)

Deconfliction: the PreFix *headline* (21.7% avg, 2.77–74% band, beats HDS 7.3%
/ HALO 14%) is already catalogued (phase4 D4) — not re-logged. The staged
novelty is the **successor pass design** and the honest replication estimate,
which nobody had specified.

### D5C-1 — PreFix successor as concrete LLVM passes (HeapSiteSplit → ContextHeapID → ColocateAndRecycle)
- **Staged by:** d5-compiler1. **Label:** design [THEORETICAL]; PreFix numbers [AUTHOR-REPORTED] (demoted from [MEASURED] until our falsifier runs). **Tier:** T2 (T1 for allocation-dominated kernels).
- **Mechanism:** PreFix internals = dynamic object identifiers (site × call-path context), context-sensitive hot-site selection (<10 sites own most accesses), colocation into a preallocated region at deterministic offsets, lifetime-based slot recycling. The successor, ordered by cost:
  - **P1 `HeapSiteSplit`** (post-devirt ModulePass): clone hot allocation sites into hot/cold versions; hot version allocates from a per-site-group bump arena; cold keeps the general allocator. No linker support; poolalloc transform re-derived on modern infrastructure (poolalloc gave 10–25% on heap-intensive code even in 2005).
  - **P2 `ContextHeapID`** (the actual novelty): refine the hotness oracle from "site is hot" to "site *in call-path context C* is hot," consuming LLVM's existing memprof callstack-profile infrastructure — a new consumer pass, not new infrastructure. This is where most of PreFix's 21.7% lives (same site hot in one context, cold in another).
  - **P3 `ColocateAndRecycle`** (defer until P1 passes): link-time region, profile-determined offsets, lifetime-recycled slots; pure cache effect — if the hot group drops below the L2 boundary the phase-3/4 laws predict superadditivity with SIMD.
- **Composition predictions ([THEORETICAL], from measured laws):** layout × SIMD superadditive below L2 (the 5.46× law); layout × batch/bandwidth **sub-additive** (saturation-cancellation — do not promise stacking); P1 × allocator choice: measure per allocator — mimalloc's per-thread arenas already give ~half of P1's grouping benefit, so the *residual* win over mimalloc is the honest number.
- **Honest replication estimate:** on Google's workload class the mechanism likely replicates (internally consistent lineage 7.3% → 14% → 21.7%) but the numbers are author-reported and never independently replicated; on a representative general suite **no** — expected honest suite-average **3–10%**, with 20%+ confined to allocation-dominated kernels (interpreters, sparse traversal, graph analytics).
- **Single-core:** trivially — static placement transform; no ISA, no parallelism.
- **Cheapest falsifiers:** **F-D5-1 (1–2 days):** P1 prototype on 3 `experiments/benchmarks/` kernels with allocation >20% of cycles (one kperf session to pick them), paired-Welch vs mimalloc baseline; **kill if <2% median on all three** — the whole colocated-successor line dies for our workloads and PreFix's 21.7% is demoted to workload-specific. **F-D5-2 (3 days):** P2 consumer pass over a memprof profile — the actual successor novelty. **Defer P3** (region-allocator ABI, least novel).

---

## Division 6 — (no wave-1 report)

No `d6-*.md` report was staged in `phase6/` this wave; nothing to merge. (The
cross-domain assignments that touched adjacent territory ran as f9a/f9b/f9d —
see the Cross-disciplinary section.)

---

## Division 7 — Data structures: hashing beyond Swiss/F14 (d7-data1)

Deconfliction: Swiss/F14 metadata-first class (f7a-D1), IcebergHT (f7a-D2),
vectorized hash joins/AMAC, killed learned-lookup class — all catalogued, not
re-logged. **Composition note (binding):** all five entries attack the probe
cache-touch/miss-latency bottleneck ⇒ **max() against the catalogued Swiss/F14
and Iceberg entries and against each other, not sum**; the space-saving channels
(D7D-2, D7D-3) are the only separable second term, via the footprint→cache-residency
channel. Realistic portfolio addition: ~2× on the probe segment plus footprint
headroom — not 2× on the suite.

### D7D-1 — Unchained dense-key hash tables for join processing (TUM/HyPer, DaMoN 2024)
- **Staged by:** d7-data1. **Label:** [MEASURED]. **Tier:** T2. (Worker ID: D7-data-1.)
- **Mechanism:** delete the chain *and* the open-addressed slot array's coupling: keys in a dense insertion-ordered array, values in a parallel array, per-bucket **head index + count** (adjacency-array encoding of the collision list). A probe = one cache line of dense key-segment scan + one metadata line; skew/duplicates degrade gracefully (bucket keys contiguous); Bloom-filter/CRC hash integrated into the probe path. The dense key array makes the value path SIMD-legal — the campaign's layout-unlocks-SIMD law (phase4 D7) rediscovered from the join side. A **third design point** beyond Swiss (metadata-first open addressing) and Iceberg (bucketed fingerprint).
- **Evidence:** Birler, Schmidt, Fent, Neumann, *"Simple, Efficient, and Robust Hash Tables for Join Processing,"* DaMoN 2024, DOI 10.1145/3662010.3663442: **2× on average over open addressing** on relational queries, **up to 20× over chaining** on graph-processing queries; robust under skew/duplicates.
- **Single-core:** fully — single-threaded probe is the hot path.
- **Band:** probe segment ≥2× over open addressing on skewed real data [MEASURED, author-reported]; ~1.3–2× on our permutation-clean hash join [SIMULATED] — the win there is cache-touch reduction only.
- **Cheapest falsifier (1 day):** in the E2f hash-join harness, swap in a head+count dense-key table; single-cycle-permutation keys (ρ-trap-safe), load sweep 0.5→0.9, EV-1 paired A/B + Welch, sink bytes verified. Kill if <1.05× at load 0.7 on clean keys.

### D7D-2 — MultiTable: Swiss-class throughput at load factor up to 1.0
- **Staged by:** d7-data1. **Label:** [MEASURED, author-reported; single-source — red-team flag]. **Tier:** T2. (Worker ID: D7-data-2.)
- **Mechanism:** bucketed layout with SIMD-scanned **8-bit byte filters** (uses all 8 bits Swiss wastes on the occupancy bit); lookups probe at most one bucket per level with slowly-growing level count → no performance cliff near full load; exact capacity at physical load 0.9999 (SwissTable/hashbrown must resize at ~0.78 slot load).
- **Evidence:** arXiv:2609.39233 (2026), vs hashbrown/Abseil-class baselines: **2.1× mean throughput** at equal raw-byte hashing (1.9× vs hashbrown's best, native-integer keys); **3.2× on negative lookups**; 18% smaller plain / 12% filtered at equal mixed throughput; **66% less space** at load 0.97 vs hashbrown at 75% saturation.
- **Single-core:** fully. **Band:** 1.9–2.1× lookup segment vs Swiss [MEASURED, author]; second channel = space (18–66% smaller ⇒ more of the working set in cache ⇒ composes with the footprint→cache-residency channel, not with SIMD directly).
- **Cheapest falsifier (2 days):** port the bucket+byte-filter layout into the E2f probe, load sweep 0.7→0.99 vs Swiss-style, EV-1; the 2.1× must survive on negative lookups and at high load or the entry dies. Retro-audit for the ρ-trap (probe sequences self-cache): single-cycle-permutation keys.

### D7D-3 — Tiny Pointer Hash Tables: O(1)-bit metadata, SIMD-fast
- **Staged by:** d7-data1. **Label:** [ACADEMIC — numbers not yet extracted; mechanism verified]. **Tier:** T2. (Worker ID: D7-data-3.)
- **Mechanism:** per-key location metadata in O(1) bits ("tiny pointer," 2–3 bits/slot regime) instead of Swiss's full byte/slot, then SIMD-scan fingerprints exactly like the metadata-first class; theory says displacement metadata compresses below one byte without losing the one-cache-line probe property. Built on Tiny Pointers (Bender, Conway, Farach-Colton et al., SODA 2023); same lineage as Iceberg.
- **Evidence:** Tang, Mai, Kuszmaul, Conway, arXiv:2607.28892 (2026).
- **Single-core:** fully. **Band:** unknown until numbers are pulled — price at 1.0× for portfolio math; the space channel (metadata footprint down) is the likely measurable effect (same second channel as D7D-2). [SIMULATED expectation only]
- **Cheapest falsifier (½ day, literature first):** read the paper's measured section; if it benchmarks vs hashbrown/abseil single-threaded, extract numbers and re-grade [MEASURED]; if simulation-only, drop to a one-line pointer entry.

### D7D-4 — Funnel & elastic hashing: Yao's conjecture disproved
- **Staged by:** d7-data1. **Label:** [THEORETICAL core + community-measured implementations]. **Tier:** T2. (Worker ID: D7-data-4.)
- **Mechanism:** table split into geometrically decreasing levels; insertions cascade down levels; probe distance snaps back instead of running long. Greedy funnel hashing: O((log(1/δ))²) worst-case expected probes; non-greedy elastic hashing: O(1) amortized / O(log(1/δ)) worst-case at load 1−δ — **disproving Yao's 1985 conjecture that uniform hashing is optimal without reordering**; first new probe-sequence design space in 40 years.
- **Evidence:** Farach-Colton, Krapivin, Kuszmaul, arXiv:2501.02305 (Jan 2025); CACM coverage; open implementations (KarpelesLab/elastichash, open-elastic-hash).
- **Single-core:** fully — a serial probe-sequence redesign. **Band:** no rigorous vs-Swiss measurement on production silicon (community Go benchmarks beat only Go's map); price at 1.0× until measured; upside concentrated at load ≥0.9, where geometric levels are small and cache-resident — a ρ-trap-*friendly* property (bounded self-caching probe prefix) our own measurement law would reward. [THEORETICAL + SIMULATED]
- **Cheapest falsifier (1 day):** elastichash's FunnelHash ported to the E2f probe; load sweep 0.85→0.95 vs Swiss-style, paired A/B. Kill if no win in the high-load band — the theory pays only there.

### D7D-5 — rapidhash: the hash-function layer lever (minor)
- **Staged by:** d7-data1. **Label:** [MEASURED, community-benchmark-grade; ±30% honesty band; not peer-reviewed]. **Tier:** T2 minor. (Worker ID: D7-data-5.)
- **Mechanism:** wyhash-lineage rewrite — fewer multiplies per 64-byte chunk, latency-optimized final avalanche; relevant because metadata-first tables reduced everything else, so the hash function is a growing fraction of probe cost at in-cache table sizes. **No DB entry covers the hash-function layer at all.**
- **Evidence:** rapidhash (2025): 71 GB/s on Apple M4; faster than XXH3 and wyhash on large inputs in community benches (HN 43981971 / 44012871, May 2025).
- **Single-core:** fully. **Band:** 0–3% E2E, only in-cache regimes.
- **Cheapest falsifier (trivial):** swap the hash in the E2f probe, single-threaded; kill if <2% on the probe hot path.

---

## Division 8 — OS / page-table walk elimination (d8-os1)

Deconfliction: huge pages as a generic TLB lever (phase-1 compendium), direct
segments + speculative VA→PA (phase4 D2), Maple Tree (f7a-D6), F2a's OS-tax
ledger — all catalogued, not re-logged. Verdict: the *OS-side translation-tax
lane* (promotion policies, their costs, shootdown elimination, userspace
promotion interfaces) is absent from every catalogue and genuinely unscouted.
Stakes anchor: production DB profiling shows **20–35% of CPU cycles in
`dtlb_load_misses.walk_duration`** before THP; enabling huge pages cut TLB
misses 60–70% and gave 15–35% throughput on large-table scans [MEASURED,
production/blog-grade]. A page walk is a pointer chase through 4–5 levels of
pinned memory — exactly the compiler-immune serial-chain shape.

### D8-OS-1 — HawkEye: fine-grained promotion policies beat Linux THP itself
- **Staged by:** d8-os1. **Label:** [ACADEMIC, in-paper measured]. **Tier:** T2 (T1 memory-heavy).
- **Mechanism:** Linux THP promotes at 2 MB / fault-time / all-or-nothing. HawkEye (Panwar, Bansal, Gopinath, ASPLOS 2019, IISc) manages huge pages at *similarity-grouped sub-page granularity*: contiguously-accessed 4 KB sub-regions grouped; promotion/demotion decided asynchronously per group on access similarity, off the fault path — removes huge-page fault-latency spikes and the bloat that makes THP net-negative on fragmented systems.
- **Evidence:** up to **2× over Linux THP, geomean 1.3×, TLB miss rate −2.9× average** (paper's own end-to-end runs).
- **Single-core:** total — kernel policy for one thread's address space. **Band:** vs untuned THP 1.3× geomean; vs tuned madvise-mode THP expect much less — stage at **+5–15%** on DRAM-bound kernels.
- **Cheapest falsifier (½ day):** Linux arm64 box: probe with {THP never/always/madvise} × {khugepaged on/off}; `perf stat -e dTLB-load-misses,dtlb_walk`; EV-1 paired A/B. If tuned madvise captures ≥90% of HawkEye's delta, the lever reduces to "turn THP on properly" (still real — see D8-OS-3).

### D8-OS-2 — mTHP + arm64 contpte (Linux 6.8/6.9): the middle sizes nobody knew shipped
- **Staged by:** d8-os1. **Label:** [MEASURED, kernel-tree/vendor benchmarks]. **Tier:** T2, T1 on arm64.
- **Mechanism:** multi-size THP (mTHP, Ryan Roberts/Arm): anonymous large folios at 16K–1M between 4K and 2M; **contpte** (Linux 6.9): 16 adjacent 4K PTEs marked contiguous = one TLB entry per 64 KB on arm64 — **16× TLB reach from 4K-granularity allocation** without 2M commitment or its fragmentation cost; promotion happens at allocation granularity instead of khugepaged sweeps.
- **Evidence:** kernel build on Ampere Altra: **−4.6% wall / −38% kernel time** (Roberts; Hubbard/Nvidia reported up to 5.4%/38%); **−33% page faults with 64K mTHP** on arm64 [LWN 954094/955575/974826; LPC 2024]. Caveat (Hildenbrand): not yet safe as automatic default — opt-in.
- **Single-core:** total. **Band:** **+5–15% end-to-end** on out-of-cache working sets at 4K page granularity; on Apple silicon (16K native pages) part of the 4K-linux tax it removes doesn't exist (see D8-OS-7's portability warning).
- **Cheapest falsifier (½ day):** same rig as D8-OS-1, add {mTHP anon=64K} × {contpte on/off}; count faults + dTLB events. Kill if <2% on the probe.

### D8-OS-3 — MADV_COLLAPSE: userspace-directed promotion — the allocator owns the policy
- **Staged by:** d8-os1. **Label:** [MEASURED, vendor + kernel]. **Tier:** T2, **T3 via LD_PRELOAD**.
- **Mechanism:** MADV_COLLAPSE (Linux 6.1; Zach O'Keefe, Google) lets the *process* synchronously collapse a 4K-backed range into a THP on demand, bypassing khugepaged heuristics and even THP=madvise/never. The party that knows which region is hot — allocator, JIT, workload — owns the promotion policy instead of the kernel guessing from access-bit samples.
- **Evidence:** Google production motivation ~20% of CPU cycles in dTLB stalls pre-collapse; KVM post-migration first-read **~1084 ms → ~432 ms** with collapse [LWN 887753/897115].
- **Why missed:** F2a priced the allocator as kernel-traffic source and layout producer but never as **promotion-policy controller**; the composition with Exgen-Malloc's deferred-OS-commit (F2-05.1 hands out 4K pages, then collapses the arena when hot) was visible to neither worker — predicted **superadditive/clean-multiplicative** (red-team flag: both touch the fault path).
- **Single-core:** total. **Band:** **+10–20%** on GB-scale pointer-heavy kernels under THP=madvise with a non-cooperating allocator; ~0 under THP=always pre-collapsed.
- **Cheapest falsifier (1 day):** LD_PRELOAD shim: `madvise(MADV_HUGEPAGE)` + periodic `MADV_COLLAPSE` over the probe's hot arena after warmup; paired A/B under EV-1; sink-identical output. Kill if <3%. **T3 note:** the only promotion lever reachable from unmodified legacy binaries — the T3 portfolio currently books nothing from the translation axis.

### D8-OS-4 — The promotion-policy cost function: when promotion is worse than nothing (CBMM)
- **Staged by:** d8-os1. **Label:** [ACADEMIC, measured]. **Tier:** constraint/guardrail on D8-OS-1/2/3.
- **Mechanism:** CBMM ("Cost-Benefit Memory Management," USENIX ATC 2022) prices promotion per event: huge-page alloc+zero ≈ **10⁶ cycles**; fault latencies in the 100s of ms under fragmentation; its cost-benefit scheduler cuts the worst soft-fault costs **2–3 orders of magnitude** vs Linux and HawkEye and runs **~35% faster than Linux** on fragmented systems.
- **Why it earns an entry:** the composition laws have no *negative-cost* memory-management entry; every catalogued technique is assumed non-regressive. THP=always on a fragmented host can *slow down* the exact kernels it is meant to speed up — the DB's first measured negative-cost guardrail.
- **Single-core:** total (policy economics). **Band:** not a gain — a **guardrail**: portfolio math must carry a "promotion is defrag-conditional" clause, and the D8-OS-1/2/3 falsifiers must include a fragmented-memory arm or their numbers are flattered.
- **Cheapest falsifier:** included in D8-OS-1's run (fragmented arm: fill/fragment memory before the probe). If THP=always regresses vs never, the DB gets its first measured negative-cost entry.

### D8-OS-5 — Shootdown elimination/batching: the kernel's own translation noise, priced and reducible
- **Staged by:** d8-os1. **Label:** [ACADEMIC/MEASURED; Hydra magnitude secondhand — verify PDF before banking]. **Tier:** T2 tail / measurement hygiene.
- **Mechanism & evidence:** (1) Amit & Tai, "Don't Shoot Down TLB Shootdowns!", EuroSys 2020 (VMware): deferred, batched, recoverable invalidations, userspace-safe. (2) Hydra (USENIX ATC 2024, Gao et al.): page-table-*sharer*-precise invalidation, reported slowdown reductions up to 40× [magnitude secondhand]. (3) Linux mainline 2024–25: arm64 batched/deferred shootdown for reclamation/migration (LWN 928643); folio-migration batching cutting TLB/interrupt traffic **>90%** with **>5% runtime improvement** (LWN 970197).
- **Why it matters to a single-core campaign:** a pinned single-threaded process still eats shootdown IPIs and local flushes from kswapd reclaim, page migration, khugepaged, and its own mprotect/fork/CoW — background kernel threads share the core and evict the working set. On the latency-critical kernels (IQR 54% load-fragile per phase4 D8) this is tail noise the EV-1 harness has been quietly absorbing.
- **Single-core:** total — batching reduces interrupts to the one core. **Band:** mean **0–5%**; tail larger; tightens the campaign's own variance.
- **Cheapest falsifier (hours):** probe with working set fully faulted in and `MADV_POPULATE_READ`+mlock'd (≈zero shootdowns) vs reclaim-pressured; compare p99 and mean. The delta prices the kernel's translation noise on one core.

### D8-OS-6 — Permission-flip elimination via protection keys: mprotect's shootdown, deleted
- **Staged by:** d8-os1. **Label:** [MEASURED]. **Tier:** T2 (JIT/sandbox segments), T3-adjacent.
- **Mechanism:** `mprotect()` writes PTEs → TLB shootdown → µs-class stall per flip. Intel MPK (`pkey_mprotect`) moves per-page permissions into the per-thread PKRU register — **one WRPKRU, no PTE write, no shootdown**. libmpk (Park et al., USENIX ATC 2019 — venue corrected from assumed OSDI) adds key virtualization + lazy sync, making pkeys a drop-in mprotect replacement.
- **Evidence:** **up to 8.1× over mprotect-based secure equivalents** (OpenSSL, JS-JIT guards, Memcached) [MEASURED].
- **Campaign translation:** every runtime permission-flip idea — ODeSSy-style guard-page fast-loop cloning (F8a), W^X JIT tiers, heap quarantine — pays mprotect's serial shootdown chain unless it uses pkeys; the DB prices mprotect nowhere.
- **Single-core:** total (a register write on one core). **Platform caveat:** no pkeys on Apple silicon; arm64 FEAT_S1POE only reaching new server cores (2025+) — x86-linux-first.
- **Band:** flip-heavy segments only — up to the libmpk 8.1× there; ~0 on compute kernels unless guard-flipping is in the hot loop. Segment-level, not suite-level.
- **Cheapest falsifier (½ day):** microbench: flip a guard page 10⁶×/s via mprotect vs pkey_mprotect, single thread, Linux x86; verify the µs→ns transition; then decide if any campaign kernel flips permissions in-loop.

### D8-OS-7 — Walk-share audit: the 110 ns/hop anchor conflates DRAM latency with dTLB-walk time
- **Staged by:** d8-os1. **Label:** [SPECULATIVE → ½-day checkable]. **Tier:** methodology (extends D8/EV-2).
- **Mechanism:** all batch-decoupling measurements (14.8× at ~110 ns/hop) ran on Apple M-series (16K pages, no user-controllable promotion policy). The same experiment on Linux x86-64 with 4K pages and THP=never adds a page-walk term to every hop — the *ported* ratio is not the *measured* ratio until promotion policy is set. Conversely, part of the measured "DRAM latency" on M-series may itself be dTLB-refill walk time; the two are conflated in the current accounting and kperf's DTLB-miss counters can split them. Same self-cache shape as the ρ-cycle trap (a random mapping self-caches TLB entries) — nobody audited TLB-walk self-pollution.
- **Single-core:** total. **Band:** not a technique — a **de-risking of the campaign's most-cited constant**: if walks are ≥20% of the 110 ns, the batch-lever ceiling at true DRAM is higher than reported (good news); if <5%, the anchor stands.
- **Cheapest falsifier (½ day):** re-run the 2 GB batch-decoupling harness under kperf with DTLB_MISS/page-walk counters (EV-2); on Linux, same harness with {THP never, madvise+collapsed}. Report walk-share of hop latency. Add walk-share to the pending published-latency retro-audit checklist (IMPICA, 7-cpu).

---

## Division 9 — History / graveyard (d9-hist1)

Deconfliction verdict: TRIPS/EDGE, RAW/MAJC/iWarp (summary level), Monsoon ETS
(s4 N-S4-2), MTA/XMT, VLIW/EPIC, TTA — all catalogued; "TRAPT" does not exist.
The discoveries are the uncatalogued siblings and the un-mined numbers in the
same graveyard.

### D9H-1 — DySER: the *coupled* spatial datapath, measured
- **Staged by:** d9-hist1. **Label:** [ACADEMIC, with FPGA-silicon measurements]. **Tier:** T2 (calibration datum).
- **Mechanism:** a small reconfigurable switch-fabric datapath *inside* a general-purpose core's pipeline: OoO core keeps control flow and memory; the fabric executes unrolled, mapped computation regions as dataflow, entered via memory-mapped configuration + ordinary loads/stores. The failure modes that killed TRIPS are designed out: no new ISA, no block-atomic commit, incremental adoption (unmapped code runs at full speed). The measured academic prototype of the campaign's own "hybrid survives, standalone dies" topology — absent from every catalogue (phase4 lists Plasticine; neither is the coupled-to-OoO variant).
- **Evidence:** Gokhale, Venkataramani et al., HPCA 2011 (FPGA prototype on OpenSPARC); **PACT 2013 / IEEE Micro 2012: geomean 2.1× over a dual-issue out-of-order core, 40–70% energy reduction**, non-intrusive integration. Baseline is a *dual-issue* OoO — weak by 2026 standards.
- **Post-mortem:** never commercialized — gains shrink as OoO windows grow (the window-absorption wall DiAG hit); no ISA owner; marginal value over already-wide SIMD shrank every generation.
- **Single-core:** perfect by construction. **Band:** 0× to adopt (no silicon path); a **calibration datum** — spatial execution bolted onto an OoO core yields 2.1× on a weak baseline → ~1.3–1.5×-equivalent vs a modern 6-wide core [SPECULATIVE scaling]; enters the E3.1 ceiling table as a third data point (TRIPS 0.6×/3× standalone; DiAG 1.18× standalone-solved-mapping; DySER coupled).
- **Cheapest falsifier:** none for the citation; checkable claim is the scaling — re-run the E2f probe's mapping-friendly kernel against "coupled spatial ≤1.5× vs modern wide core."

### D9H-2 — Stanford Imagine: the silicon-proven ancestor of the batch lever, and its programming-model death sentence
- **Staged by:** d9-hist1. **Label:** [MEASURED (silicon), in-paper]. **Tier:** T2 (validation entry).
- **Mechanism:** 48 ALUs in 8 lanes fed through a **Stream Register File** — a software-managed intermediate store between DRAM and the arrays; streams = long batched record streams; all inter-kernel intermediates captured in the SRF so DRAM bandwidth is needed only for I/O. The historical, chip-proven version of the campaign's **batch-decoupling lever** (measured in-house at 14.8× at true DRAM): decouple compute from memory by batching, stage intermediates in a software-managed buffer.
- **Evidence:** Khailany, Dally et al., IEEE Micro 2002 / ICCD 2001 lineage: 16 GOPS (16-bit) / 16 GFLOPS sustained from the SRF-mediated bandwidth hierarchy.
- **Why missed:** the batch lever was re-derived from first principles in phases 3–4; nobody asked whether a whole machine was built on it; the phase2/lane4 streaming survey (Raw/MAJC/iWarp/WaveScalar) omits Imagine — the one member of that generation whose mechanism is *batching*, not spatial placement.
- **Post-mortem warning (the design constraint):** the hardware worked; the *programming model* (StreamC/KernelC — every algorithm re-expressed as kernel chains) killed it; GPUs took the workload class with a familiar model; the commercialization attempt (Stream Processors Inc., Storm-1) shipped for media codecs only and folded. **Any portfolio step requiring a new programming model inherits Imagine's death sentence** — keep batch/decoupling wins in standard C + intrinsics.
- **Single-core:** single instruction stream driving vector lanes; compliant. **Band:** **0× new** (subsumed by measured batch 14.8×); value = external validation + the constraint.
- **Cheapest falsifier:** none required (validation entry). Optional afternoon: re-express the W2 kernel's inter-pass intermediates as an explicit software-managed L2-sized staging buffer vs cache-default under EV-1; expected to confirm subsumption.

### D9H-3 — RAW's measured record completes the catalogued stub: 0.5×–9×, operand network as bottleneck
- **Staged by:** d9-hist1. **Label:** [MEASURED (silicon), in-paper]. **Tier:** — (extension to the phase2/lane4 §7 RAW stub).
- **Mechanism/evidence:** Taylor et al., "Evaluation of the Raw Microprocessor," ISCA 2004 (full-fabricated 16-tile chip, 225 MHz, 180 nm): on **sequential/SPEC-class code, Raw scored 0.5× to 9× of a same-technology Pentium III** (streaming kernels: 10–100×); the paper attributes the variance to the **scalar operand network** — inter-tile operand delivery latency and contention, not ALU throughput.
- **Post-mortem extraction:** (a) the 18× worst-to-best spread *on the same silicon with the same compiler* is the purest measurement of how much **mapping quality alone** is worth on a spatial machine — it brackets phase2's "compiler quality gap ~5×" estimate from an independent lab; (b) the operand-network finding is an **independent replication of TRIPS's fanout-tax death cause** by a different architecture with a different compiler — the campaign's serial-chain/operand-delivery levers are aimed at the bottleneck two dead architectures independently identified as fatal.
- **Single-core:** Raw executed one instruction stream across tiles (ILP, not TLP); compliant. **Band:** 0× new (dead architecture); evidence weight: **the auto-mapper question (E3.2) is the whole ballgame, historically measured.**
- **Cheapest falsifier:** none (citation completion). Flag for the E3.2 owner: the Raw 0.5–9× spread and TRIPS 0.6×/3× are the two calibration points any mapper-quality claim must be checked against. (See D9H-0.)

### D9H-5 — The Japanese dataflow graveyard: Sigma-1 sold-then-discontinued, EM-4 never shipped
- **Staged by:** d9-hist1. **Label:** [ACADEMIC, museum-grade sources — weak]. **Tier:** — (risk-model entry).
- **Mechanism/evidence:** Sigma-1 (ETL/Mitsubishi, completed 1987; 128 PEs + 128 structure handlers, peak 427 MFLOPS/640 MIPS) — uniquely in the dataflow literature, **briefly commercialized** (dataflow workstation, then discontinued). EM-4 (ETL, ~1991): hybrid dataflow/von-Neumann single chip, ~1 GIPS target, never shipped at scale. Both died with Japan's Fifth Generation context (1982–92).
- **Why it earns a slot:** the "ecosystem kills non-von-Neumann ISAs" claim currently rests on one era (2000s US academia); Sigma-1/EM-4 extend it to a **second era, a second continent, and the only dataflow machines that crossed the commercial line — and the commercialized one died anyway**, upgrading the claim from n=1 era to n=2 eras with a commercialization data point. Strengthens the T3/ISA-swap risk assessment and the "no new ISA" constraint.
- **Single-core:** irrelevant (multiprocessor machines); evidence-weight entry. **Band:** 0×; risk model only.
- **Cheapest falsifier:** if cited, verify the Sigma-1 commercialization claim against the IPSJ Computer Museum primary first; do not cite beyond "existed, was commercialized briefly, discontinued."

### D9H-6 — UMONITOR/UMWAIT (Intel WAITPKG): the shipping full/empty-bit descendant
- **Staged by:** d9-hist1. **Label:** [MEASURED (shipping silicon)]. **Tier:** T3 (enabling), minor.
- **Mechanism:** user-space **wait-on-memory-address without spinning** — the hardware blocks the core until the monitored line is written (UMONITOR/UMWAIT/TPAUSE; Tremont+/Ice Lake-server+). Replaces poll-and-recheck loops (which burn the front end and pollute the cache with re-reads) with a single monitored wait; the modern, ISA-sanctioned form of "load that waits on a flag instead of polling" — the Monsoon full/empty-bit idea's shipping descendant. (Phase5/f5a catalogued the *store* side — MOVDIRI/MOVDIR64B posted stores; this is the *wait* side.)
- **Single-core:** yes — reduces busy-waiting; no second core needed (SMT-helper variant flagged out-of-scope for strict single-core). **Band:** ≈0 on single-thread compute kernels (you never wait on your own flag) — honestly priced **1.0× for T1/T2**; value is (a) closing the full/empty-bit thread with shipping silicon, (b) T3/enabling use on event-driven and inter-process coordination segments, and any ordered-shred software emulation with helper threads.
- **Cheapest falsifier (1 hour):** UMWAIT-vs-poll microbench on any Ice Lake+ machine; expected: UMWAIT wins on power, ties on latency — confirming the "enabling, not throughput" classification. Logging it prevents a future worker re-deriving "we need a full/empty-bit ISA" when the mechanism ships.

---

## Division 10 — Cross-domain physics: event-driven simulation classes (d10-xdom1)

Deconfliction: EDMD hard-sphere event-driven + event-calendar engineering,
Event-Chain MC, r-RESPA, and the generic "timestepped → event-driven"
principle — all catalogued (phase3 rank 3/4, phase4 D6); not re-logged.
Everything below is a class or criterion the catalogue does not contain.

### D10-01 — Kinetic Data Structures: the certificate-failure event class
- **Staged by:** d10-xdom1. **Label:** [ACADEMIC + MEASURED (in-paper experiments)]. **Tier:** T1 (geometry-heavy segments), T2 narrow.
- **Mechanism:** Guibas's KDS framework maintains a geometric attribute (collision status, closest pair, hull, proximity order) under continuous motion by storing **certificates** — O(1)-per-object algebraic conditions that *prove* the attribute holds — with an event scheduled at the exact root of each certificate. Between certificate failures, zero work: the campaign's "never revisit the unchanged world" mechanism made *provably complete* (certificates are a proof of idleness, not a heuristic skip).
- **Evidence:** KDS Handbook chapter [ACADEMIC]; Guibas et al., "Kinetic collision detection: algorithms and experiments," ICRA 2001: measured event counts strictly below fixed-timestep collision-check counts, speedup tracking the event deficit [MEASURED, in-paper]. No widely-deployed engine ships KDS — engineering-census gap.
- **Why missed:** the DB logs event-driven *particle* dynamics (event = solved collision root or sampled clock) but never the *geometric-attribute* class (event = certificate failure, payload = local repair); it also fell between divisions (comp-geometry vs solvers).
- **Single-core:** fully — serial event loop, local repairs. **Band:** event-count reductions multi-× to order-of-magnitude at low relative motion, but end-to-end ratios vs a *tuned* sweep-and-prune baseline are not established → **price at 1.0× until falsified**. [SIMULATED estimate]
- **Cheapest falsifier (~1 day):** kinetic sorting / kinetic AABB-overlap certificates on a moving neighbor-list kernel vs per-timestep sweep-and-prune rebuild, single core, paired A/B; kill if event overhead exceeds the skipped checks (i.e., D10-05 says activity is too high).

### D10-02 — Rejection-free kinetic Monte Carlo (n-fold way): the stochastic-clock event class
- **Staged by:** d10-xdom1. **Label:** [MEASURED, in-paper + replicated across the field]. **Tier:** T1 (sparse-stochastic-clock workloads), T2 narrow.
- **Mechanism:** for lattice systems with exponential event clocks, advance *directly* to the next event by sampling from the total rate (Bortz, Kalos & Lebowitz, J. Comput. Phys. 17, 1975) — every step is productive; the wasted-rejection channel is deleted *exactly* with correct master-equation time. Speedup over rejection-based stepping is arithmetically 1/acceptance-rate, **unbounded as temperature falls** — the cleanest "event-driven beats timestepping because the clock is analytically known" case, in stochastic form (event time *sampled*, not root-solved — a distinct subclass from EDMD).
- **Evidence:** BKL 1975; Voter tutorial arXiv:0904.2556; every production kMC code (SPPARKS, kmos, Zacros) is n-fold-class; rejection-based stepping survives only in pedagogy [MEASURED, operational ubiquity].
- **Why missed:** the campaign's simulation entries are all *mechanical-dynamics*; kMC is the chemical/lattice-statistics event class, and it fell into wave-1's dead f9a chem lane.
- **Single-core:** fully — canonical implementations are serial. **Band:** 1/acceptance-rate on rejection baselines (10–1000× at low T [MEASURED per-system]); ~1.0× vs an already event-driven baseline — class definition, not an incremental trick.
- **Composition note:** D10-02, D10-03 (and null-collision variants) attack the *same* bottleneck (rejection/idle-step overhead) → per the saturation-cancellation law, **max(), never product**.
- **Cheapest falsifier (≤1 day):** Ising/Glauber kMC at two temperatures: naive rejection-time-step vs n-fold, statistically identical trajectories (sink: same observables + time-rescaled history), OMP_NUM_THREADS=1. Kill: <2× at the workload's actual acceptance rate (which predicts the exact factor).

### D10-03 — Delta/Woodcock tracking: event-driven Monte Carlo transport
- **Staged by:** d10-xdom1. **Label:** [MEASURED, in-paper]. **Tier:** T1 (transport/volume/rendering segments), T2 narrow.
- **Mechanism:** surface-tracking/fixed-march methods step through cells and look up boundaries; **Woodcock/delta tracking** instead *samples the next event time* from a majorant cross-section (exponential clock) — the ray advances by events (real interactions or null collisions), so geometry-lookup work is paid only at actual boundaries and step count adapts to optical density. The transport incarnation of "advance by sampled events, not fixed steps."
- **Evidence:** hybrid delta tracking **7–11×** on continuous-energy reactor benchmarks (Morgan et al., MCATK, arXiv:2306.07847); weighted delta tracking beats plain Woodcock in absorbing regions (Morgan & Kotlyar, Ann. Nucl. Energy 85, 2015).
- **Why missed:** transport (neutronics) is an unscouted cross-domain field — same wave-1 f9a failure — published in nuclear-engineering venues the campaign never greps.
- **Single-core:** fully — standard single-thread Monte Carlo transport. **Band:** 7–11× on the transport-tracking segment; **regime-bounded** — degrades toward 1× or worse in optically thin homogeneous regions where the majorant is tight and null events dominate (D10-05's activity-crossover logic with "null-event fraction" as the activity).
- **Cheapest falsifier (≤1 day):** voxelized attenuation/ray-march workload (any volume renderer reproduces the physics): fixed-Δt march vs delta tracking at matched bias, single core, paired A/B. Kill: <2× at the workload's optical-depth profile.

### D10-04 — Block/individual timesteps: the measured middle class between timestepping and event-driven
- **Staged by:** d10-xdom1. **Label:** [ACADEMIC analytic + MEASURED operational (shipping codes)]. **Tier:** T1 (multi-rate simulation), T2 narrow.
- **Mechanism:** Aarseth's individual-timestep scheme with hierarchical **block** refinement (Makino, A&A 1991: timesteps quantized to powers of two so same-Δt particles integrate together; sync cost amortized to O(log N); time-symmetric variants recover reversibility at the same cost structure — Mikkola & Tanikawa 2007; Dehnen MNRAS 2017). Per-*object* timestep quantization is a different mechanism from the catalogued r-RESPA: RESPA splits **forces by timescale** (same objects, split operators); block steps split **objects by timescale** (same operators, split active set).
- **Evidence:** shipping-standard in every modern N-body code (NBODY6/phiGRAPE) [MEASURED, operational]; Makino 1991 analytic optimality [ACADEMIC].
- **Why missed:** stellar dynamics is outside the campaign's grep radius, and the class sits in an uncatalogued middle — not event-driven (no exact event times) yet strictly generalizing fixed timestepping.
- **Single-core:** fully — canonical implementations single-threaded. **Band:** ~N/log N-class force-evaluation reduction on wide-timescale-range systems [ACADEMIC, analytic]; end-to-end **price 2–10× on multi-rate T1 workloads, honest band** [MEASURED operationally, no single canonical ratio]. Fails when all dynamical times are comparable (then it is overhead — D10-05's predicate again). [SPECULATIVE] transfer beyond simulation: per-entity adaptive refresh (tiered polling).
- **Composition:** D10-04 changes the *active-set size* (a different bottleneck axis from step count) → plausibly multiplicative with D10-02/03 on genuinely multi-rate workloads; re-measure per the laws.
- **Cheapest falsifier (≤1 day):** synthetic multi-rate ODE system (timescale spread 10³), global RK4 vs block-step, count force evals at matched accuracy; kill if the eval-count ratio does not track the timescale spread.

*(D10-06, Time Warp rollback as single-core speculative event processing: **dropped** — no measured single-core evidence; optimistic PDES's measured record is multi-core. See Appendix B.)*

---

## Division 11 — Auto-discovery: the AlphaDev program (d11-auto1)

Deconfliction: superoptimization (STOKE/Souper frame), LLM superoptimization
(SuperCoder), MLGO bound, agentic/RL schedule search (ComPilot et al.), RL pass
ordering, learned cost models, ODeSSy, RL-class prefetchers, PreFix/HALO — all
catalogued (phase4 + f11a), not re-logged. **The gap:** the entire *AlphaDev
program* — RL/evolutionary search that **discovers the kernel body itself** and
has **shipped in production** — is absent from every DB (grep
`alphadev|alphatensor|alphaevolve` across all catalogues: zero hits).
**Lane verdict:** this lane changes *process*, not the T2 multiplier; its
strategic content is the production existence proof (D11-1), the two-regime law
(D11-6), and three uncatalogued search applications (D11-7).

### D11-1 — AlphaDev: the only AI-discovered routine shipped in a mainstream language runtime
- **Staged by:** d11-auto1. **Label:** [MEASURED, production]. **Tier:** T2 (polish + existence proof).
- **Mechanism:** sorting reframed as a single-player "AssemblyGame": AlphaZero-lineage RL (deep network + MCTS) plays moves = x86 instructions against reward = correctness + latency; human-unknowable instruction sequences emerge. Discovered short-sorting networks and a `var`-sorting routine were reverse-engineered to C++ and **merged into LLVM libc++ (production since LLVM 16, 2023)** — the first AI-discovered algorithm in a mainstream C++ standard library, executed trillions of times daily.
- **Evidence:** Mankowitz, Michi et al., *Nature* 618:257–261 (June 2023): up to **70% faster for short sequences** (the partition base cases that dominate real sorts) and **~1.7% on sequences >250k** vs the previously shipped hand-tuned libc++ routines.
- **Why missed:** phase4 catalogued superoptimization in its STOKE frame ("too slow, toy") and moved on; f11a covered the 2025+ LLM branch and treated the RL branch as implicitly subsumed. Nobody recorded that the RL branch *shipped* — the existence proof the "humans+compilers leave instruction-level moves on the table" thesis rests on, with a production timestamp.
- **Single-core:** perfect — scalar sequential x86. **Band:** sort kernel ≈1.7% (large) to ~1.7× (partition-dominated runs); small T2 portfolio contribution; the *mechanism class* (RL finds serial-chain/branch/copy eliminations in hot kernels) matches the campaign's serial-chain thesis.
- **Cheapest falsifier (½ day):** build the W2 kernels with post-LLVM-16 libc++ vs pre-AlphaDev libc++ `std::sort` on sort-heavy workloads; verify the deltas reproduce on Apple silicon under the D8 paired-A/B harness.

### D11-2 — AlphaDev networks as sort base cases: up to ~2× from a base-case substitution
- **Staged by:** d11-auto1. **Label:** [ACADEMIC, authors-measured, baseline flag]. **Tier:** T2.
- **Mechanism:** classical merge/quick sorts call insertion sort at the recursion bottom; substituting AlphaDev's discovered sorting networks as base cases lifts the whole recursion. A composition pattern no DB entry captures (discovered kernels and algorithms are logged separately).
- **Evidence:** arXiv:2503.05934 (March 2025): up to **2× on random arrays ~10k**, ~1.5× held at 10⁶ elements (merge sort); ~1.5× on sorted arrays (quick sort). **Baseline caution:** the 2× is against an unoptimized baseline, not libc++'s already-AlphaDev-patched sort — marginal gain over modern libc++ unknown, plausibly small-to-moderate.
- **Single-core:** full. **Band:** 1.0–1.3× over current libc++ on sort-segment workloads (honest marginal); saturates under D7's laws with any other sort-side lever.
- **Cheapest falsifier (1 day):** plug the published networks into the campaign's sort-heavy kernel under the D8 harness vs current libc++.

### D11-3 — AlphaEvolve: search-found tiling (23% in production) + a Strassen-beating decomposition
- **Staged by:** d11-auto1. **Label:** [MEASURED (production, GPU) / mechanism single-core-compliant]. **Tier:** T1/T2.
- **Mechanism:** evolutionary program search (Gemini ensemble proposing mutations, automated evaluators on real hardware, best-so-far program database): (1) optimized a matrix-multiplication kernel used in Gemini training by **23%** (~1% total training time); scheduling work recovering **0.7% of Google-wide fleet compute**; (2) first improvement over **Strassen's 1969** for 4×4 complex matrices — **48 scalar multiplications vs 49**, independently verified.
- **Why missed:** the DB's search-lane entries are heuristics/configs or classical superoptimizers; an evolutionary agent finding both tiling wins *and* new asymptotic-constant decompositions, in production, has no entry.
- **Single-core:** **partial** — the 23%/0.7% numbers are GPU/datacenter (out of scope as-is); the *mechanism* (search over kernel decompositions scored by real single-thread measurement) is fully compliant; the Strassen-class result is device-independent.
- **Band:** unknown on CPU kernels; honest prior is the f11a polish band (1–9%) for tiling, with a fat tail where search finds a *decomposition* and the gain jumps to the X2/CSR class (10×+ on that segment) — **the first mechanism with published evidence of crossing that band by search alone.**
- **Cheapest falsifier (1–2 days):** run an AlphaEvolve-recipe loop (any frontier LLM + measurement oracle) on the hash-join/scan kernels at clang -O3 under the D8 harness; classify every accepted mutation as heuristic-polish vs serial-chain/representation change — the taxonomy split is the informative output, not the mean gain.

### D11-4 — Presage: agent-guided search over the software-prefetch space
- **Staged by:** d11-auto1. **Label:** [ACADEMIC]. **Tier:** T2.
- **Mechanism:** profiles a program, then an LLM-agent harness autonomously searches software-prefetch insertions in large codebases (handling prefetch codependence and interference), emits patches with manual review + LLM-as-judge correctness gating, and contributes a taxonomy of discovered transforms. The DB's prefetch entries are *hardware online predictors*; software prefetch placement was assumed manual — no entry covers *search over prefetch policy*. The AlphaDev pattern applied to the campaign's largest measured axis (latency hiding, 14.8× batch class).
- **Evidence:** Giordano, Ranganathan, Kasikci, Jain, arXiv:2609.22636 (Sept 2026).
- **Single-core:** full — software prefetch hints on one thread. **Band:** unknown; bounded by the batch-lever class — under D7's saturation law it will *overlap* batch16/prefetch rather than add. Campaign value: non-obvious placements on pointer-chasing kernels where manual batching is hard, plus automation for the ρ-cycle-safe re-measurement loop.
- **Cheapest falsifier (1 day):** reproduce the Presage recipe on the W2 traversal kernel; compare found placements vs the campaign's manual batch16. If found placements ≤ manual under D8 measurement, log negative — the hand search already saturated this kernel.

### D11-5 — FunSearch: discovered packing/allocation policy ~0.03% off optimum
- **Staged by:** d11-auto1. **Label:** [MEASURED, in-paper]. **Tier:** T2 (segment-level).
- **Mechanism:** LLM proposes heuristic programs; automated evaluator keeps the best (island-based evolution). On online bin packing it discovered "pack into the least-remaining-capacity bin **only when the fit is very tight**," beating first-fit/best-fit, within **~0.03% of optimum** on 100k-item instances. The campaign catalogues allocation *throughput* (f2a) and *layout* (PreFix) but never policy *quality* for packing-shaped decisions (work partitioning, buffer bin-packing, batching-granularity selection).
- **Evidence:** Romera-Paredes et al., *Nature* 625:468–474 (Jan 2024). (Cap-set results out of scope.)
- **Single-core:** full — the discovered heuristic is a plain serial function. **Band:** segment-level only; small E2E contribution but zero-cost composition with f2a's allocator findings (packing quality and allocation throughput are disjoint bottlenecks — product likely legal under the laws).
- **Cheapest falsifier (½ day):** implement the published bin-packing heuristic on any campaign segment with bin-packing structure vs first-fit; verify the published gap class (≈0.1–1% bins saved).

### D11-6 — KernelEvolve / CUDA-L2 / MaxCode: agentic-RL kernel discovery in production (boundary entry)
- **Staged by:** d11-auto1. **Label:** [MEASURED, production — out of single-core scope as-built; pattern transfer only]. **Tier:** boundary.
- **Mechanism:** Meta's KernelEvolve (ISCA 2026 / arXiv:2512.23236): agentic RL generates and validates kernels in production with a **self-evolving skill library** (successful optimizations become reusable skills). Same family: CUDA-L2 (RL, beats cuBLAS matmul), MaxCode (max-reward RL), OpenAI's reported autonomous production-kernel rewrites.
- **Why logged at all:** it converts f11a's "polish layer" verdict into a **two-regime law**: learned *heuristics* = polish (MLGO +1.5%); learned *discovery with measurement in the loop* = production wins at 23% (AlphaEvolve) and unbounded kernel-space coverage. The difference is the oracle: heuristic models generalize badly; search-with-measurement doesn't need to. This rescues "ML is only polish" from over-generalization.
- **Single-core:** as-built systems are accelerator-bound → **excluded from portfolio math**; the skill-library mechanism is the transferable piece (feeds D11-7). **Cheapest falsifier:** none needed (boundary bookkeeping).

### D11-7 — Forward search applications: RL shred-policy, representation-switch search, heap-layout policy search
- **Staged by:** d11-auto1. **Label:** [SPECULATIVE] until run. **Tier:** T1/T2 proposals.
- **Mechanism:** the pattern across D11-1/3/4/6: search+measurement finds (a) serial-chain/branch eliminations (AlphaDev's wins are all dependency-shortening moves — the serial-chain thesis confirmed from the production side), (b) tiling/decompositions (AlphaEvolve), (c) placement policies (Presage, FunSearch). Campaign-grounded open applications, none catalogued:
  1. **RL search for ordered-shred policy** — feeds phase4-D1's falsifier: nobody specified *who picks the shred boundaries*; an RL/agent loop over shred granularity with measured reward is the natural engine (Presage shape).
  2. **Search over representation switches (the X2 class)** — the campaign's largest result (BFS CSR ≈5,300×) was found by human insight; no system searches data-structure choice with a measurement oracle. An agent over {struct-of-arrays, CSR, bitmask, succinct, ZDD…} per kernel is concrete, novel, single-core-compliant; AlphaEvolve's Strassen result shows search can cross representation boundaries.
  3. **Search over heap-layout policy** — composes with PreFix/D5C-1; note the config-space-search mechanism is catalogued (ComPilot), so this is an application note, not a new class.
- **Single-core:** all compliant. **Band:** unquantified until run; each inherits an existing falsifier slot from D1/D4/D7.
- **Cheapest falsifier:** the inherited falsifier slots themselves.

---

## Division 12 — Alternative computing: coupled CPU–FPGA (d12-alt1)

Deconfliction: f12a (phase 5) KILLED "FPGA-overlay processors as core-attached
units" (T2/T3 kill; narrow T1 keep "only if fabric is on-die"). **Corrected
class verdict (staged by d12-alt1):** the kill is correct for what it tested
(soft processors, PCIe cards, naive HLS) but over-general as a class verdict —
it never priced coherent attach (measured 355 ns, not 1–2 µs), hand-pipelined
datapath offload for non-ML kernels, or on-die eFPGA clock reality. The kill
stands for T2/T3 software-only portfolios; the T1 remnant is now **quantified**:
"conditional, quantified, unshipped." Governing law of the division: **the
fabric wins on parallel lane count, loses on clock, and the win survives exactly
as far as the workload is regular.** ρ-cycle discipline has an FPGA-flavored
variant: published FPGA speedups systematically use stale CPU baselines — every
FPGA entry must state its CPU baseline's provenance.

### D12a-01 — Coherent CPU–FPGA attach is memory-like, not I/O-like: 355 ns measured
- **Staged by:** d12-alt1. **Label:** [MEASURED]. **Tier:** T1 (conditional enabler).
- **Mechanism:** on Intel HARP (Xeon + FPGA sharing QPI, cache-coherent between CPU LLC and an FPGA-side cache), a CPU→FPGA message round trip measures **355 ns at 7.0 GB/s**, vs ~160 µs / 1.6 GB/s for a PCIe-attached card on the same workloads. Coherence removes explicit copies; the FPGA reads host cache-line-granular state.
- **Evidence:** Choi et al., IEEE FPL 2019 / ACM TRETS 2019 (doi:10.1145/3294054), measured on real HARP hardware.
- **Why missed:** f12a priced only the PCIe number (~3 orders above L1) and concluded fine-grained coupling is dead. 355 ns is ~3.5× DRAM latency and ~100× L1 — at that latency a core-attached engine can do *per-record* handoff, not just bulk DMA.
- **Caveats riding with the entry:** HARP is discontinued; no shipping CPU exposes a coherent FPGA port (CXL 1.1/2.0 device-coherence is I/O-coherent, and CXL's 1.5–4× latency is already a DB negative entry, phase4 D2). Real and measured; the shipping path does not exist in 2027.
- **Single-core:** compliant as a hardware co-processor invoked from the single thread — the same class the DB grants AMX/SME and AMU. **Band:** not a standalone multiplier — the *precondition* that converts D12a-02/04/06 from batch-DMA designs into fine-grained coupled designs.
- **Cheapest falsifier:** zero-hardware first — re-read the TRETS'19 tables and confirm the 355 ns figure and methodology; then, optionally, a CXL.mem round-trip measurement (~1 afternoon) bounds the shipping-technology version from above.

### D12a-02 — Hash join on a coupled CPU–FPGA: ≤11.3× over their software (baseline unaudited)
- **Staged by:** d12-alt1. **Label:** [ACADEMIC with in-paper measurement]. **Tier:** T1.
- **Mechanism:** hash-join build/probe partitioned between CPU and FPGA; the winning configuration keeps hash tables **BRAM-resident** on the fabric (built with FPGA-side bandwidth, probed with FPGA parallelism) while the CPU handles irregular overflow; the coupled link keeps handoff per-partition, not per-tuple. On the campaign's flagship kernel.
- **Evidence:** Chen et al., "Is FPGA Useful for Hash Joins? Exploring Hash Joins on Coupled CPU-FPGA," CIDR 2020: up to **11.3× over the software version** on the coupled platform.
- **Baseline caution (ρ-cycle discipline):** "software version" is the authors' implementation on the platform's Xeon — **not** the campaign's tuned 5.46× software composition; quote "vs their software," not vs best-known, until audited (same audit class as GraphBLAS/AMU).
- **Single-core:** same definitional question as AMX — if AMX/SME are in-bounds as core-attached engines invoked from one thread, this is in-bounds (no independent instruction stream in the winning configuration); see D12a-08.
- **Band (honest):** **2–6× over best-known software hash join** post-audit (11.3× de-rated for the unaudited baseline and BRAM-capacity table-size limits); per-kernel only, Amdahl-limited in a suite.
- **Cheapest falsifier (1 day, no hardware):** extract the CIDR'20 software baseline's throughput; compare against the campaign's measured hash-join numbers (E2f lineage, sink 262628) per-byte; if our software is already within 2× of their FPGA number, the entry dies as "baseline-embedded."

### D12a-03 — Regex/string matching: 8–75× vs the best-of-class CPU engine (Hyperscan)
- **Staged by:** d12-alt1. **Label:** [MEASURED, multiple independent groups]. **Tier:** T1.
- **Mechanism:** NFA/DFA state transition laid out as parallel hardware — hundreds of independent character-stream lanes at 200–400 MHz beat a 4–5 GHz core because the CPU's limit is per-byte branch/state work while the fabric's limit is byte-lane count. The cleanest instance of the division's governing law.
- **Evidence:** XAV (arXiv:2403.16533, 2024): **75 Gbps on Snort rules vs ~1 Gbps for Hyperscan** (Intel's best-of-class CPU engine — like-for-like rulesets, no straw man); OD-REM (TRETS 2025/26): 41.18 Gbps on VU9P; STRIDE: 2.97 Gbps vs ~1.2 Gbps single-core Xeon (4.2–7×); YARA-pattern engines: 21.8 vs 1.35–1.45 Gbps (8.8–14.5×); Pigasus (SIGMOD'21): 100 Gbps DPI hybrid.
- **Why missed:** regex never appears in any phase as a workload class at all — the T2 suite has no string-matching member, so the largest published non-ML FPGA win category had no hook. **Coverage-hole flag:** string matching is a top-tier real-world kernel class.
- **Single-core:** as D12a-02; Hyperscan itself is the CPU-side champion, making this the **best-audited** FPGA win category. **Band:** 8–75× per-kernel vs best-of-class CPU, credibility high; near-zero for the current T2 suite (no regex segment).
- **Cheapest falsifier (½ day, no FPGA hardware):** run Hyperscan on the campaign rig (pinned, EV-1) on Snort rules; normalize published FPGA numbers per-clock and per-node; check the ratio survives normalization.

### D12a-04 — Smith–Waterman / sequence alignment: 10–100× vs single-core CPU
- **Staged by:** d12-alt1. **Label:** [MEASURED, in-paper, multiple groups]. **Tier:** T1.
- **Mechanism:** the DP anti-diagonal parallelizes perfectly in hardware; hundreds of PE cells at low clock give cell-update throughput a single SIMD lane chain cannot reach. Classic non-ML, exact-output workload.
- **Evidence:** single-FPGA implementations at **16.5–58.8 GCUPS** (OpenCL-on-FPGA line; biorxiv 2021 at 58.5), up to **465 GCUPS** on Virtex-6-class (specialized-literature high-water mark — quote separately); single-core CPU baselines a few GCUPS even with striped-SIMD (Farrar lineage).
- **Why missed:** bioinformatics was f9a's assigned lane — that worker failed unrecovered (f9a-r2 FAILED); a coverage artifact, not a judged dead end. (Partially filled on the algorithm side by f9a's relaunch; the *offload* side is this entry.)
- **Single-core:** as D12a-02. **Band:** **10–30× vs a good SIMD single-core baseline** (de-rated from paper-vs-paper ratios that sometimes use unoptimized CPU code); T1-only.
- **Cheapest falsifier (½ day, no hardware):** baseline audit — Farrar-style striped SIMD on the campaign rig, honest single-core GCUPS, compare per-clock against the published FPGA numbers.

### D12a-05 — Sorting boundary: 6.7× for fixed-width keys vs ~1.3× for strings
- **Staged by:** d12-alt1. **Label:** [MEASURED, both directions, independent groups]. **Tier:** T1.
- **Mechanism:** sorting networks/merge trees in fabric give high records-per-second for **fixed-width keys**; record-level variability (variable-length strings, pointer chasing) destroys the pipeline and the win collapses.
- **Evidence (positive):** TopSort (arXiv:2205.07991, 2022): 15.6 GB/s on Alveo U280, **6.7× vs state-of-the-art CPU sorters**; FPGA samplesort (FCCM'19) competitive at scale. **Evidence (negative/boundary):** *"How Many CPU Cores is an FPGA Worth? Lessons Learned from Accelerating String Sorting on a CPU-FPGA System"* (J. Signal Processing Systems, 2021): string sorting on the coupled system reached only **~33% over a single Xeon core** despite the clock handicap — a self-published negative from the FPGA community itself.
- **Why missed:** sorting appears only as an algorithms topic (asymptotics); nobody priced the FPGA boundary — and the boundary paper is the more valuable find. **Book the keyed/string split, not the headline.**
- **Single-core:** as D12a-02. **Band:** 5–7× on fixed-width-key sort segments (T1); ≤1.3× on string/pointer-heavy sorts.
- **Cheapest falsifier:** none needed beyond reading — the boundary is already measured from both sides; optionally rerun the campaign's sort workload against published per-byte numbers (hours).

### D12a-06 — FPGA DEFLATE: 2–10× vs libdeflate-class (100×+ figures are zlib artifacts)
- **Staged by:** d12-alt1. **Label:** [MEASURED, baseline-sensitive]. **Tier:** T1/T2-segment.
- **Mechanism:** LZ77 match search parallelized across hardware hash lanes + parallel Huffman encode; bytes/cycle at low clock beats single-core software, which serializes match search.
- **Evidence:** FPGA DEFLATE engines at **3.9–12+ GB/s** (Gzip-on-a-Chip IWOCL'14; Microsoft FCCM'15; MetaZip DAC'22; UCLA/SFU tightly-coupled FCCM 2018). Against stock zlib (~38 MB/s single-thread) that is 100–300×; against **best-of-class CPU** (libdeflate/ISA-L, ~0.5–2 GB/s single-core) it is roughly **2–10×**.
- **Convergence note:** both branches of the compression literature agree the *algorithmic* ceiling of DEFLATE-class compression is modest — the FPGA win is a throughput/parallelism win, consistent with the campaign's bandwidth-regime findings and its ≈2× software-compression verdict.
- **Single-core:** as D12a-02. **Band:** 2–10× per-kernel vs best-of-class CPU; decompression less (~1.5–3×; software decompression already fast); T1/T2-segment only.
- **Cheapest falsifier (hours, no hardware):** compare published FPGA throughput against libdeflate on the campaign rig at matched compression ratio.

### D12a-07 — On-die eFPGA clock reality: 500 MHz–1 GHz silicon; deficit updated 7–9× → 4–8×
- **Staged by:** d12-alt1. **Label:** [MEASURED, vendor silicon; vendor claims at face value only for the validated figure]. **Tier:** enabler constant.
- **Mechanism:** embedded FPGA fabric (Achronix Speedcore, Flex Logix EFLX) on 16/7 nm runs **500–750 MHz** (Achronix production-silicon-validated at 500 MHz across corners at 16 nm; up to 750 MHz claimed for 7 nm) and ~1 GHz for Flex Logix single-stage logic. f12a's kill used the 550 MHz *overlay soft-processor* figure — the slowest thing you can build on an FPGA — as the class ceiling; the right number for a custom datapath is the eFPGA-IP datasheet fabric speed.
- **Consequence for the ledger:** the serial-clock deficit for an on-die custom datapath is **4–8×**, not 7–9×; combined with D12a-01's coherent-attach number, f12a's re-test condition ("fabric on-die, attach not PCIe-class") is *quantified now*: the lane-parallelism multipliers in D12a-02..06 clear it by 1–2 orders on the right kernels. The re-test condition is **met on paper, unmet in shipping silicon** (no CPU today ships core-attached eFPGA; Versal's AIE is a vector array).
- **Single-core:** as D12a-02 — an on-die fabric clocked from the same thread is the AMX analogy taken to its limit. **Band:** enabler constant; the falsifiable claim is the composed one (D12a-02..06).
- **Cheapest falsifier:** none needed — vendor silicon data.

*(D12a-08 — the co-processor consistency rule — is a governance meta-entry; see Meta/governance.)*

---

## Cross-disciplinary section (f9a, f9b, f9d)

### From f9a_crossdomain — linear-scaling electronic structure (chemistry → CPU)

Deconfliction: phase4 D6 has FMM/hierarchical matrices (the *interaction* stage)
and event-driven MD; phase5 f6a has Laplacian/elliptic direct solvers and fast
transforms. Nobody priced the *eigensolve* stage, density-matrix methods, or
fragment decomposition. Grep for DFT/electronic structure/linear-scaling across
phases 2–5: zero hits.

### F9A-1 — Density-matrix purification (TC/TRS/SP2) replacing diagonalization via SpGEMM
- **Staged by:** f9a_crossdomain (worker ID N1). **Label:** [ACADEMIC, with in-paper MEASURED tables]. **Tier:** T1.
- **Mechanism:** the dominant cost of Kohn-Sham DFT/SCF is the **O(N³) eigensolve**. Linear-scaling methods replace it with a polynomial fixed-point iteration on the density matrix — trace-correcting (TC) / trace-resetting (TRS) purification (Niklasson, JCP 2003), SP2 Fermi-operator expansion — whose only primitive is **sparse matrix–matrix multiplication (SpGEMM)**. O(N³)→O(N) *iff* the density matrix is sparse, which it provably is for gapped systems (exponential decay, Ismail-Beigi & Arias, PRL 1999). A **representation switch in exactly the X2 sense** (edge-list→CSR, ~5,300×): same mathematical object, representation chosen so the operator's structure becomes the data structure.
- **Evidence:** Niklasson TC/TRS demonstrated to **11,650 atoms / 67,204 basis functions** [MEASURED, in-paper]; CP2K sparse-SCF linear-scaling regime begins **>20,000 basis functions**; swSpAMM kernel **up to 14.5× vs xMath**; crossovers: BigDFT-class ~**200 atoms** (water/insulators), metals ~**500 atoms** (arXiv:1711.10993).
- **Why missed:** phase4 D6 covered the interaction build; phase5 f6a the Poisson side; nobody priced the eigensolve — the single largest cubic cost.
- **Single-core:** fully — TC/TRS/SP2 are serial sparse-block algorithms; parallelization is opportunistic. **Honesty flag:** single-core end-to-end wall clocks at crossover sizes are essentially unpublished (codes are cluster-built) — any portfolio claim must be grounded by our own falsifier.
- **Band:** T1 (gapped-SCF-reducible workloads): unbounded with N above crossover — at 10⁴ atoms the ratio vs cubic is ≥10³× by arithmetic; T2: flips one segment from intractable to feasible; T3: none.
- **Cheapest falsifier (~½ day, fully controlled):** 1D gapped tight-binding chain (known localization length), N = 2k–20k: `numpy.linalg.eigh` vs SP2/TC purification with block-sparse SpGEMM at fixed truncation tolerance, OMP_NUM_THREADS=1, EV-1 paired, sink = density-matrix trace + energy. **Kill:** purification not ≥5× at N=10⁴ or error >1e-6. Second stage if it survives: PySCF O(N) add-ons vs default SCF on a 1,000-atom water cluster (one day).

### F9A-3 — FMO / many-body expansion: the fragment strategy loses on one core below crossover (de-rating)
- **Staged by:** f9a_crossdomain (worker ID N3). **Label:** [MEASURED, in-paper tables + critical review]. **Tier:** boundary/negative.
- **Mechanism:** FMO splits a molecule into fragments, runs ab initio on monomers + pair/triple corrections with an embedding field, and totals. Wins only above a crossover with genuinely weak inter-fragment coupling — and the win mechanism is parallel fan-out, which the single-core constraint forbids.
- **Evidence:** water hexamer: FMO3 **no time savings vs full MP2** — fragmentation is *more expensive* at small/moderate size (Herbert, "Fantasy versus reality in fragment-based quantum chemistry," JCP 151, 170901, 2019); EFMO 2–5× over conventional for polypeptides but with 2–6 kcal/mol errors [author-reported]; fragment methods carry accuracy/stability problems and headline scalability that assumes massive parallelism.
- **Why staged:** "divide into near-independent local regions + boundary corrections" is the campaign's own compositional pattern and *looked* already-covered — but chemistry is the only field with a **published adversarial audit of when the decomposition fails end-to-end**. That audit is the import.
- **Single-core:** **fails** at small/mid N on one core. **Band:** 1.0× (not a win) below crossover on 1 core. **De-rating:** do not let C5/C6 book fragment-style decomposition as a single-core lever without Herbert-style accounting (aggregate-vs-supersystem cost ratio + error bound).
- **Cheapest falsifier:** Herbert's tables already falsify the naive claim; the check for the campaign is procedural — any staged divide-and-conquer entry must publish its aggregate-vs-supersystem cost ratio and error bound.

### F9A-4 — Kohn's nearsightedness: the missing *theory* behind the sparse-representation wins
- **Staged by:** f9a_crossdomain (worker ID N4). **Label:** [THEORETICAL, with MEASURED support]. **Tier:** theory.
- **Mechanism:** Kohn (PNAS 2005): local properties of electronic matter depend only on a neighborhood; influence decays **exponentially**, **gated by a spectral gap** (metals/zero-gap systems destroy locality and with it every O(N) method). Ismail-Beigi & Arias (PRL 1999) measured the density-matrix decay directly. The conditions under which a locality representation switch is *legitimate*: (a) exponential off-diagonal decay of the relevant operator, (b) a spectral gap gating it, (c) truncation with an explicit error bound from the decay rate. Failure mode demonstrated: diffuse basis sets destroy the sparsity the method depends on (arXiv:2502.04631) — improve the basis, lose the algorithm.
- **Why missed:** the campaign's X2-class wins are *empirical*; nothing states when a locality switch is exact within tolerance.
- **Single-core:** N/A (theory entry). **Feeds:** F3's GraphBLAS-vs-CSR framing (predict from decay/gap where CSR-style truncation is exact); the ρ-cycle retro-audit (random pointer chases on poor-locality graphs are the "gapless metal" failure case); a design rule for BatchedDependentLoad-class transforms (only chase dependencies whose coupling decays).
- **Band:** indirect; governs which other entries survive. **Cheapest falsifier:** synthetic — plot off-diagonal decay of a controlled operator family (gap vs no gap); verify the O(N) win correlates exactly with the gap (½ day, piggybacks F9A-1's falsifier).

### F9A-5 — Stochastic DFT: sketching's measured end-to-end existence proof (extension to D5 sketching)
- **Staged by:** f9a_crossdomain (worker ID N5). **Label:** [ACADEMIC, measured at system level; single-core evidence thin]. **Tier:** T1. (Extension to the catalogued phase4-D5 "sketching" entry.)
- **Mechanism:** replace "compute all orbitals" with "estimate the density at controlled variance from random vectors" (second-order Newton–Schulz on random samples; Baer/Neuhauser/Rabani lineage). Wall-clock advantage grows with system size and temperature — exactly where deterministic diagonalization is most hopeless.
- **Evidence:** Fabian et al., WIREs Comput. Mol. Sci. 2019 (arXiv:1809.08307): sDFT is the practical tool for 10³–10⁴-atom finite-temperature systems where diagonalization cannot run at all — the baseline is *infeasible*, not just slower: the strongest form of a complexity-reduction claim.
- **Single-core:** compliant in mechanism (random-vector parallelism opportunistic; serial variants work); end-to-end single-core wall clocks unpublished. **Band:** T1 feasibility-class; T2/T3 none.
- **Cheapest falsifier:** same harness as F9A-1; add a stochastic-purification arm and check variance/error vs the deterministic purification arm.

### From f9b_crossdomain — RL/robotics learned dynamics models as computation elimination

New species: **iteration-count elimination by amortization** — a learned model
predicts in one forward pass what an iterative numerical method would compute
over K iterations; the gain scales with the *iteration count of the replaced
solver* (grows with stiffness/accuracy demand) — the exponent-flipping property,
arriving from the RL/control literature with its own measured numbers.

### F9B-1 — Learned simulators replace iterative physics stepping
- **Staged by:** f9b_crossdomain (worker ID N1). **Label:** [MEASURED]. **Tier:** T1.
- **Mechanism:** a graph-network simulator learns the per-step state transition from solver-produced trajectories, then rolls forward autoregressively; the replaced computation is the sparse iterative solve the classical simulator performs every step. Not "a faster solver" — **the solver is skipped entirely, replaced by trained inference.**
- **Evidence:** Sanchez-Gonzalez et al., ICML 2020: **4×–22× vs ground-truth CFD solvers on the same CPU hardware** with roll-out fidelity retained. FNO lineage (Li et al., ICLR 2021): 256×256 Navier–Stokes inference 0.005 s vs 2.2 s pseudo-spectral (~440×) — but the honest de-rating: against a *well-optimized* finite-difference solver on identical hardware, FNOs can be **slower** (arXiv:2508.11119) — the win evaporates outside multi-query/parametric regimes.
- **Single-core:** fully — inference is one thread. **Band:** 4–22× on the replaced segment, only in the **multi-query / repeated-simulation** regime where training cost amortizes. T1; T3 no.
- **Cheapest falsifier (~1 day):** take an E2d kernel with a physics-flavored inner loop (or a small 2D diffusion stepper); train the GNS surrogate on 20 solver trajectories; measure single-thread CPU forward-pass vs solver at matched tolerance. Kill if <2× or if accuracy-tolerance scaling forces a solver fallback in the hot path.

### F9B-2 — PINN-MPC: learned prediction on the control critical path
- **Staged by:** f9b_crossdomain (worker ID N2). **Label:** [MEASURED]. **Tier:** control-loop segment.
- **Mechanism:** physics-informed networks replace the numerical integration step inside nonlinear-MPC's prediction loop — each controller tick is a forward pass instead of an adaptive-step ODE solve.
- **Evidence:** arXiv:2502.01916 (articulated soft robots): prediction **up to 466× faster** than the physics-driven model with slight accuracy loss; IK surrogate **4.2× over the analytical solver** at 0.41° mean joint error; TD-MPC2 (Hansen et al., TMLR 2024): learned latent dynamics let MPPI planning run with **up to 50% fewer iterations at inference, no performance drop** — a directly measured iteration-halving on the decision loop.
- **Why missed:** the DB has no control/decision-loop section at all.
- **Single-core:** yes — single-thread control-loop measurements by construction. **Band:** 10–500× on the control-loop segment only; negligible for T1/T2 batch kernels unless the suite contains a decision loop. Small but defines a new cheap lever class.
- **Cheapest falsifier:** inherited from F9B-3's CG warm-start test family (no standalone falsifier staged).

### F9B-3 — Amortized-iteration elimination as a general single-core law
- **Staged by:** f9b_crossdomain (worker ID N3). **Label:** [ACADEMIC] for class evidence, [SPECULATIVE] for T2-suite transfer. **Tier:** T2-conditional.
- **Mechanism:** any hot loop of the form "iterate a numerical fixed point / rejection sample / Krylov solve to tolerance ε" can be amortized into one forward pass **plus a residual solver for the tail**: forward pass (constant cost) + 1–2 tail iterations instead of K. A *K-elimination* lever: composes with batch/layout levers multiplicatively under the saturation law only where the eliminated iterations were the latency bottleneck — exactly where batch decoupling measured 14.8× at DRAM.
- **Composition prediction (falsifiable):** largest measured gains on iterative-solver kernels; **near zero on the campaign's pointer-chasing kernels** — that asymmetry is itself the test.
- **Single-core:** yes for the class; unmeasured on the campaign's suite. **Band:** segment-level, K-dependent; [SPECULATIVE] until run.
- **Cheapest falsifier (~½ day):** conjugate-gradient on the campaign's Laplacian-class workload with a learned preconditioner/warm-start; kill if tail iterations don't drop ≥2×.

### From f9d_crossdomain — econ/OR: the iterative, certified "compute only the promising" class

Deconfliction: phase4 D6.3 (PPJoin/zone maps) is the **static** bounding rule —
one-shot filtering, no feedback loop, no dual prices, no optimality certificate.
The econ/OR class is the *iterative, certified* generalization: a cheap
relaxation runs first, its dual prices tell the solver which work is promising,
and the bounds tighten during the run, with termination carrying an optimality
certificate for the full (unfiltered) problem. Cross-link (no double-counting):
D6.3 = static-filter special case; F9D-01 = price-feedback loop; F9D-02 =
retroactive tightening. ZDD symbolic enumeration (phase4 D5) is compositional
(ZDD as the pricing oracle's data structure).

### F9D-01 — The pricing loop (column generation): dual-price-driven lazy work generation with an optimality certificate
- **Staged by:** f9d_crossdomain. **Label:** [MEASURED, in-paper vs standard-formulation baselines; one figure secondhand-flagged]. **Tier:** T1 / T2-census.
- **Mechanism:** (1) solve the *restricted* problem over a small candidate subset (cheap); (2) extract its **dual variables** (shadow prices — free byproduct of the LP solve); (3) run a cheap **pricing oracle** that finds only candidates whose *reduced cost* (own cost − Σ dual-prices of resources consumed) is negative — mathematically identified as worth computing; (4) add just those; (5) repeat. When no candidate has negative reduced cost, the restricted solution is **provably optimal for the complete, exponentially-large candidate set** — the pruning is the termination proof. Duals *retarget* the expensive computation every iteration.
- **Evidence:** Gilmore & Gomory (OR/Econometrica lineage, 1961) — combinatorially many (≥10⁹ implicit) columns solved by pricing only the promising ones; Lübbecke & Desrosiers, Operations Research 53(3), 2005 (canonical survey; hundreds of industrial deployments); Aloise et al., Mathematical Programming 2012 — exact k-means instances **>10× larger** than previously solvable (a "~19× CG+DCA" figure is secondhand — do not bank without the primary); Vinyes & Obozinski, ICML 2017 (pattern ported into ML training).
- **Why missed:** the OR literature never entered the campaign's citation graph (grep: zero mentions of column generation / reduced costs / Dantzig-Wolfe); phase4 D6.3 imported B&B's bounding rule but framed it as one-shot filtering; the home-field name maps to nothing in systems vocabulary.
- **Single-core:** fully — CG is a serial algorithm by construction; all cited measurements single-machine CPU-era. **Band:** vs naive full enumeration, not a factor but a phase change ("the unpriced baseline is unrunnable"); vs the catalogued static-filter class: expected **2–3×** on enumeration-shaped segments [SIMULATED estimate anchored on measured class evidence].
- **Cheapest falsifier (1 day):** take an enumerate-all-candidates segment (subset/path enumeration under a cost constraint, or synthetic at 10⁷–10⁹ candidates); four variants: (a) enumerate-all, (b) static filter (D6.3 shape), (c) best-first B&B with admissible bound + incumbent pruning, (d) B&B + reduced-cost-style fixing; count candidate evaluations + wall time (EV-1 paired + Welch, sinks verified). **Kill:** if (c) beats (b) by <1.2× end-to-end on campaign-shaped inputs → demote to "D6.3 corroborated, no new class."

### F9D-02 — Reduced-cost fixing / retroactive bound tightening: bounds that delete not-yet-executed work
- **Staged by:** f9d_crossdomain. **Label:** [MEASURED, benchmark-suite studies + in-paper]. **Tier:** T1 / T2-census.
- **Mechanism:** once a dual bound and an incumbent exist, every remaining candidate whose cheap lower bound exceeds the incumbent's value is **provably absent from every optimal solution** and is deleted *before being computed*; as the incumbent improves, the deletion criterion tightens — an initially-live candidate can be killed mid-run ("fixing"). The filter set is not fixed; it grows as evidence accumulates, and it operates on *not-yet-executed* work.
- **Evidence:** Bixby, Documenta Mathematica 2012: MILP solver speedup 1988–2004 ≈ **5,300× from algorithms alone** (hardware ~2,000×; combined >10⁶×), dominated by bound technology (cuts, presolve, reduced-cost fixing, branching rules); Leitner, EURO J. Comput. Optim. 2022 (arXiv:2206.09787): 2001–2020 hardware 20×; algorithms 9× on LP vs **50× on MIP** — the 5× delta is precisely the bound-tightening machinery (total MIP ≈1,000× in two decades); Pecin et al., Math. Prog. Computation 2017: reduced-cost **arc elimination** made exact CVRP with hundreds of customers tractable; Concorde (Math. Programming 2003) + Espinoza et al. (ORL 2009): an **85,900-city TSP tour proven optimal** (~10^(10⁵) search space) by lazy cutting-plane separation + B&B pruning.
- **Why missed:** campaign analogs for bound-tightening are all *hardware* (branch prediction, speculation) or *static software filters*; the idea of retroactively certifying unexecuted work as unnecessary, with the certificate improving during the run, appears nowhere — the compiler lanes optimize execution of work that *is* executed and never ask "what fraction of scheduled work is provably skippable at run time."
- **Single-core:** fully — single-node CPU-era evidence; bound evaluation is cache-resident integer/float comparisons; the deleted work is bandwidth never spent (composes with layout law). **Band:** class-level 5,300×/50×-vs-LP are the measured yield in its home domain; on campaign-shaped workloads expect the same work-deletion structure — on monotone-partial-cost segments, **>90% of candidates typically die to the bound** [MEASURED class / SIMULATED transfer].
- **Cheapest falsifier (½ day, shares harness with F9D-01):** instrument variants (c)/(d) to count candidate evaluations avoided by dynamic bounds vs by the static filter; if the dynamic certificate avoids <2× the work of the static filter on campaign-shaped inputs, the retroactive half is redundant → fold into D6.3 as an extension.

### F9D-03 — Dual stabilization: damp the price signal, up to ~10× on the same algorithm
- **Staged by:** f9d_crossdomain. **Label:** [MEASURED, in-paper]. **Tier:** T1-bundled with F9D-01.
- **Mechanism:** naive column generation oscillates — early duals are extreme, so the pricing oracle wastes rounds rediscovering columns ("tailing off"). Dual stabilization (box constraints or penalization around the dual trajectory) keeps the "which work is promising" signal stable. Systems translation: **a feedback-driven lazy-evaluation loop is only as fast as its controller is stable — the cheapest fix is damping the signal, not computing more.**
- **Evidence:** Lübbecke & Desrosiers OR 2005 §acceleration, citing du Merle et al. 1999 and Ben Amor 2002: speedups **up to ~10×**, or much larger manageable instance sizes, vs unstabilized CG.
- **Why missed:** the composition laws reason in bottleneck-sharing and have no vocabulary for **iteration-count as the cost unit** — a convergence-rate lever is orthogonal to every catalogued mechanism.
- **Single-core:** fully — a modification of the serial loop. **Band:** up to ~10× on CG-segment iteration count; bundled (no standalone campaign segment).
- **Cheapest falsifier:** add box-stabilized duals to F9D-01's variant (d); count pricing rounds. Kill if rounds reduced <2×.

### F9D-04 — Frank-Wolfe / block-coordinate FW as column generation inside ML training
- **Staged by:** f9d_crossdomain. **Label:** [ACADEMIC, authors-measured]. **Tier:** T2-conditional (needs a training-shaped kernel in the census).
- **Mechanism:** Frank-Wolfe over a huge (or infinite) candidate set calls a **linear minimization oracle** returning only the currently-most-promising atom; everything else is never computed. Block-coordinate FW for structured SVMs + **gap sampling + oracle-call caching** visits each "easy" example once and spends the budget on hard ones — reduced-cost fixing over constraints instead of columns.
- **Evidence:** Lacoste-Julien, Jaggi, Schmidt & Pletscher, ICML 2013 (outperforms one-shot SGD/SDCA-class solvers on structured SVMs at matched accuracy); gap-sampling variant reported **min{n, K}×-class** constraint-visit reduction (ICML 2016 lineage — cited at venue level only, authorship not independently re-verified).
- **Why missed:** no phase-1–5 kernel included a training loop; no entry treats training-phase lazy constraint/atom generation as a speedup class.
- **Single-core:** yes — BCFW serially scheduled in reference implementations; caching makes it cache-friendly (working set = active atoms only). **Band:** min{n,K}-class visit reduction **if** the T2 census contains a training-shaped segment; else dormant.
- **Cheapest falsifier (1 day, only if census finds a training kernel):** BCFW + caching vs full-gradient reference on that kernel, EV-1 paired; kill if <1.5×.

### F9D-05 — CLASS VERDICT: bound-certified lazy generation is the highest-yield measured algorithmic class on record — and it is exact
- **Staged by:** f9d_crossdomain. **Label:** [MEASURED class / SIMULATED transfer]. **Tier:** class verdict.
- **Mechanism (meta):** across its home domain the bound-certified lazy pattern delivered: **5,300× algorithms-only** (1988–2004, Bixby); **~1,000× total with only 20× from hardware** (2001–2020, Leitner); exact optimality on an 85,900-city TSP (Concorde); exact k-means 10×+ beyond prior reach (Aloise); GOSDT-style optimal sparse decision trees — B&B with hierarchical lower-bound guesses solves in **~1.6 s** what was published as intractable, beating greedy CART on the accuracy-sparsity frontier (arXiv:2006.08690).
- **Why it matters to the campaign's thesis:** the measured winners (layout→SIMD, batch decoupling) are constant-factor levers fighting latency walls; the OR class is the **complexity-changing** species (like F6a's Laplacian/NUFFT findings, F9A-1's purification) and additionally produces *certificates* — outputs provably identical to exhaustive computation, satisfying the campaign's sink-verification discipline **by construction**. The single-core ceiling analysis (residual serial wall ~1.3–1.6×) caps executing a fixed stream of work; it does **not** cap work-avoidance — the saturation law explicitly does not bind complexity-reduction. This entry is the econ/OR completion of that observation.
- **Single-core:** all evidence single-machine; inherently serial (sequential bound tightening). **Band:** T1: 10×–10⁶× on enumerate/decide-shaped segments; T2: bounded by the census (below); T3: none (algorithm swap needs source; weak positive — SCRIBE-class decompile→recompile *could* expose it if the original algorithm already had the shape).
- **Cheapest falsifier (the T2 census itself):** classify each suite kernel's time by shape {fixed-work, enumerate, decide-with-monotone-partial-cost}. If the enumerate/decide share is <5% of suite time, the class is T1-only and this entry says so; if >20%, F9D-01/02 belong in the composed portfolio.
- *(Supporting member, held not staged: Fagin/Lotem/Naor threshold algorithms (JCSS 2003) — instance-optimal exact top-k; promoted if the census shows ranking-shaped segments. One-line note: CDCL-SAT extends the same lazy-certificate pattern (~10⁶× since the 1990s) but is outside the econ/OR lane.)*

---

## Meta / governance section

### D9H-0 — The historical record contradicts the E3.2 estimate "auto-mapper captures 50–70% of the ceiling"
- **Staged by:** d9-hist1. **Label:** [MEASURED (historical), methodological]. **Tier:** methodology (correction to a live planning number).
- **Mechanism:** every *built* spatial/dataflow machine measured far worse mapper capture than 50–70%: TRIPS 3× hand vs 0.6× compiled vs Core 2 (**~20% captured** [PROVEN]); Raw 9× best-placement vs 0.5× typical vs Pentium III (18× spread [MEASURED, D9H-3]); WaveScalar ≈1.0× vs P4-class OoO, never exceeded [SIMULATED, D2E-2]; DySER 2.1× geomean vs dual-issue OoO, gains halved+ vs kernel claims once integrated [MEASURED]. Four machines, four labs, two decades: **realized/claimed ≈ 0.2 on average, never 0.5.**
- **Action:** re-base the E3.2 planning estimate (phase2 `lane3_smallest_experiment.md`) to **~20–40% with 20% as the historical mode**, or shrink the E3.1/E3.2 projected ceilings accordingly. Derivable from sources the repo already cites plus two it does not (Raw ISCA'04; DySER PACT'13).
- **Why everyone missed it:** each phase read one machine deeply or one shallowly; nobody put the four realized/claimed ratios in one table — the comparison is the finding.
- **Cheapest falsifier:** none (it is the calibration); any mapper-quality claim must now be checked against the Raw spread and the TRIPS ratio.

### D10-05 — The activity-rate crossover law: event-driven beats timestepping only when event density per object per tick is low
- **Staged by:** d10-xdom1. **Label:** [MEASURED, third-party, cross-field]. **Tier:** methodology — a *predicate*, not a multiplier; attach as a boundary condition to phase3 rank 3 (event-driven sim) and to D10-01/02/03/04.
- **Mechanism:** cost of timestepping ≈ T_ticks·N·c_step (paid every object every tick); cost of event-driven ≈ E_events·(c_solve + c_calendar). Crossover: event-driven wins iff events/(object·tick) < c_step/(c_solve+c_calendar) — empirically a few-percent activity rate. **Negative side, measured at production scale (EDA):** at high activity, cycle-based *compiled* simulation (Verilator-class) beats interpretive event-driven simulation **10–40×** (event-queue overhead per event exceeds the compiled per-element step cost); within the event-driven class, compiled event-driven (LECSIM, DAC 1990 lineage) beats interpretive event-driven **8–77×** — the DuckDB-class engine-switch move applies to simulators. **Positive side, regime-bounded (granular DEM):** event-driven DEM resolves a collision in **1 basic operation vs ~100 integration steps** (Luding 2008) — but only in the dilute regime; persistent multi-particle contact networks violate the rigidity assumption and ED becomes *inapplicable*, not just slower.
- **Consequence for the catalogued entry:** it bounds "event-driven 4–10×" (phase3 rank 3) to low-activity segments — do **not** book it suite-wide — and it *adds* the high-activity opposite lever (compiled cycle simulation, 10–40×) to the T1 simulation lane, a lever the campaign never logged under simulation. It also explains our own data: EDMD wins on hard spheres (sparse events); r-RESPA wins on dense continuous systems because RESPA is *not* event-driven — it keeps the O(T·N·c_step) shape and shrinks the constant by force splitting.
- **Single-core:** fully — both classes are single-core; the criterion is a workload predicate. **Band:** de-rating/applicability entry; no direct ×.
- **Cheapest falsifier (≤1 day):** toy workload with tunable event density (N objects, event rate λ per object·tick), both engines (fixed-Δt sweep vs event calendar), measure the crossover λ* and check it matches the cost-ratio prediction within 2× under the EV-1 paired protocol. If λ* is not stable across N, the criterion is not generalizable → demote to anecdote.

### F9A-2 — The crossover honesty rule: every complexity-reduction entry must carry its measured N*
- **Staged by:** f9a_crossdomain (worker ID N2). **Label:** [MEASURED, synthesized across five independent code families]. **Tier:** methodology.
- **Mechanism:** O(N) methods pay large constants; the crossover N* scales with localization length (gap-dependent: insulators ≪ metals), basis diffuseness (diffuse functions destroy the sparsity the method depends on, arXiv:2502.04631), and SCF iterations needed to amortize setup. Measured crossovers: BigDFT ~200 atoms; tungsten ~500; CP2K >20k basis functions; ONETEP's own docs concede ~100 atoms conventional on a workstation.
- **Why staged:** the campaign has an honesty-infrastructure pattern (ρ-cycle trap; honest ~2× compression ceiling; AMU regime audit) but never imported the *crossover concept* from chemistry, where publishing the N* at which a new algorithm becomes worth using is table stakes. **Portable rule: every complexity-reduction technique in the novelty DB should carry a measured N* or its equivalent** (e.g., GraphBLAS's crossover vs hand-tuned CSR is exactly F3's pending question).
- **Single-core relevance:** N/A as a rule, but it *sharpens* single-core claims — on one core, constants hurt more (no parallelism to amortize), so crossover sizes shift upward, plausibly 2–5× the published parallel-tuned values [SIMULATED estimate from constant-factor reasoning].
- **Band:** de-rating entry — caps where F9A-1/F9A-3-class claims apply. **Cheapest falsifier:** not needed for the rule; the rule is a requirement imposed on other entries. (Kindred rule: D10-05 is the same shape for representation switches — regime predicate before porting; the two are distinct predicates in different domains and are cross-linked, not merged.)

### D12a-08 — The co-processor consistency rule (governance meta-entry)
- **Staged by:** d12-alt1. **Label:** —. **Tier:** governance.
- **Mechanism (the rule):** the campaign already admits core-attached fixed-function engines invoked from the single thread (AMX/SME "ISA baseline", AMU, HBM-PIM, MIMDRAM). Either those are all out of bounds — which would delete measured entries from the DB — or a core-attached FPGA datapath is in bounds **on the same terms**. f12a's kill treated the FPGA by a *stricter* rule than the DB applies to AMX. **Pick one rule and apply it to both.** Under the inclusive rule, the coupled-FPGA class enters as **T1, per-kernel, Amdahl-limited, no shipping path** — a real but presently-unreachable lever, same epistemic status as the 9.2 GHz helium record.
- **Scope of the standing kill (unchanged):** overlay-as-soft-processor, PCIe-attached cards, naive C-to-HLS, and **all of T2/T3** (software-only portfolios on existing machines). Nothing in D12a-01..07 changes those.
- **Cheapest falsifier:** none — a governance decision for the synthesizer; falsified only by an inconsistent DB.

---

## Appendix A — Deconflicted out (restatements of phase4/5 DBs)

**Count: 0.** No wave-1 staged entry was a pure restatement of an existing
phase4/5 DB entry — every worker pre-deconflicted against the catalogues and
the check was re-run at merge time. The following staged items are
*extensions/amendments* to existing entries; they were merged with
cross-references (not dropped, not double-counted):

| Staged item | Extends | Disposition |
|---|---|---|
| d4-semi1 §5 amendment | F12a-02 (phase5) vertical-wire anchors | Amendment note under D4S-01/02 |
| D9H-3 (Raw measured record) | phase2/lane4 §7 RAW stub (one line, no numbers) | Merged as extension entry |
| D9H-4 / D2E-2 (WaveScalar) | phase2/lane4 §7 WaveScalar stub | Merged into D2E-2 |
| d3-mem1 evidence-update (Apple LVP) | phase6/probe_report.md / value-prediction negative | Note under D3M-1 |
| D5C-1 (PreFix successor) | phase4-D4 PreFix headline | Headline not re-logged; successor design staged as D5C-1 |
| F9A-5 (stochastic DFT) | phase4-D5 "sketching" generic entry | Merged as extension entry |
| F9D-01/02 vs D6.3 (PPJoin/zone maps) | phase4-D6.3 static bounding rule | Merged with explicit static→iterative cross-link |

## Appendix B — Dropped threads (per worker, one line each; unverifiable, out-of-domain, or no-entry)

- **d1-front1:** decode-width scaling proposals with no measured ratio beyond historical (post-2001) data — framing only; a "42%" BTB figure from one secondary source superseded by the paper's own 39%/83%.
- **d2-exec1:** "Wavescale out-of-order core" (Srinivasan et al., ISCA 2005) — unconfirmable across three searches; **do not cite "Wavescale" in any campaign document**; Interweave in-core composable accelerators (Intel ~2023–24) — no new evidence, stays [ACADEMIC, unverified]; Checkmate/FlowUnits/edge-cloud dataflow checkpointing — distributed-systems field, no CPU content; CN118245116B hybrid-checkpoint OoO patent — incremental over CPR/CPROB, no dataflow content.
- **d3-mem1:** "CoRT" as a load-reuse table — no such paper found (4 searches); negative evidence logged.
- **d4-semi1:** Intel Lakefield/Foveros gen-1 latency penalty — no clean number, confounded by process immaturity; Foveros Direct/SoIC-3D exact per-crossing ns — vendor briefs publish no ns figure; AMD 3.5D/MI300 XCD cache-latency deltas — no isolated figure, µbump class already priced; TSMC 6 µm SoIC shipping claims (2026) — density only.
- **d5-compiler1:** none dropped; the PreFix headline itself deconflicted to phase4-D4.
- **d7-data1:** "Turbine" hash table — no such systems paper (name resolves to an ANL dataflow engine); VarFun — traces to Thorup's multiply-shift lecture notes, not a 2024–26 design; Turbine/SIGMOD-2024 misattribution — the real 2024 find is D7D-1; concurrent/PMEM-flavored 2024–26 tables (Dash follow-ups, Alleviate class) — concurrent-first framing, single-core probe wins already captured by the catalogued IcebergHT max()-class.
- **d8-os1:** Remix / "Making Huge Pages Actually Useful" (ASPLOS'18) — end-to-end numbers unretrievable, mechanism partially covered by D8-OS-1, re-check the PDF before staging; Hydra's 40× figure — single secondhand hit, mechanism retained in D8-OS-5, magnitude not banked; xHeap — offloading context, no clean single-core number; blog THP claims ("10× from mTHP", Nvidia anecdote) — only sourced LWN/LPC figures kept.
- **d9-hist1:** "TRAPT" — no such architecture exists (probable garbling of TRIPS); PlayDoh (HP Labs) — never built, no numbers; Tilera / Tera / MTA-2 / Itanium / Transputer — commercialized-then-flopped, outside the "never commercialized" lane (MTA/XMT already a negative entry); Monsoon ETS — already staged (s4 N-S4-2), only its commercialization post-mortem noted in passing, do not double-count; Berkeley IRAM/VIRAM — PIM class catalogued, tape-out failure is anecdote; Sigma-1/EM-4 performance claims beyond "existed, commercialized-briefly, died" — museum/secondary sources only.
- **d10-xdom1:** **D10-06 Time Warp rollback as single-core speculative event processing — dropped** (the one staged-entry-level drop of this wave): optimistic PDES's measured evidence is multi-core; single-core use ("run events speculatively between wall-clock anchors") has no measured single-core evidence; recorded so no later worker re-opens it blind. Also: KDS-as-shipped-engineering (kept inside D10-01 at honest 1.0×); "Wigner-line" time-reformulations (dropped in phase3 §3(c), nothing new); calendar-queue priority-queue structures as a standalone entry (catalogued via Smallenburg's calendar/prefetch work; mentioned in D10-05's cost model only); asynchronous variational integrators / async Leapfrog — no credible measured single-core gain vs adaptive timestepping.
- **d11-auto1:** AlphaChip (Nature 2021) as "RL discovers layouts humans can't" — production-benefit claims publicly contested (Dean vs Markov); cited only as the physical-design twin, no × claimed; AIMO DRL OS memory-layout framework (2025) — single non-archival venue, kept as one supporting line only; "AI-discovered kernels in OpenAI production" — blog-level, GPU-bound, folded into D11-6 as context; arXiv:2601.15727 — survey-grade, GPU-centric, corroboration only.
- **d12-alt1:** CXL-attached FPGA acceleration as a shipping path — D2's CXL negative entry (1.5–4× latency) stands; do not re-litigate; overlay soft processors revisited (Nymble/SNAPEA-class) — f12a's kill stands; "FPGA beats GPU" energy literature — out of scope (campaign optimizes single-core time); reconfigurable-ISA CPUs (REAGES-class) — no measured single-core-vs-baseline ratio findable; one blog-level claim (FPGA JSON parsing >10×) — insufficient source quality.
- **f9a_crossdomain:** single-core published wall clocks for ONETEP/Conquest/SIESTA at 10³–10⁴ atoms — the field does not publish them (itself the honest answer to the assignment; covered by F9A-1's falsifier); HONPAS/RESCU parallel tables — parallel-only, mechanism covered by F9A-1; "divide-and-conquer DFT" (Yang 1991) as a distinct entry — same fragment family and single-core failure profile as F9A-3, folded to avoid double-logging; machine-learned potentials reusing fragment data — ML application, not a CPU-speed technique.
- **f9b_crossdomain:** "learned world models eliminate environment compute" (Dreamer/MBPO 25×) — *sample* efficiency on GPU training rigs, not single-core CPU runtime; origin of F9B-1/2 only; neural operators as a general replacement — flagged dead by arXiv:2508.11119 for time-domain work on matched hardware; only the multi-query regime survives (kept inside F9B-1).
- **f9d_crossdomain:** "~19× CG+DCA over prior exact state of the art" — search-synthesis only, primary table not opened; keep flagged, do not bank; ICML 2016 "Minding the Gaps" authorship — venue confirmed, authorship not re-verified, cited at venue level only; column generation for database query optimization — no clean single-core measured find; CDCL-SAT as the same lazy-certificate pattern — outside the econ/OR lane, one-line note under F9D-05; Fagin/Lotem/Naor threshold algorithms — verified but held as a *supporting member* of the class (adjacent to catalogued zone-map/early-discard), promoted only if the census shows ranking-shaped segments.

---

## MERGE REPORT

- **Total staged entries:** 70 (from 14 source reports).
- **Total entries merged into this DB:** 69 (one cross-report merge: D2E-2 + D9H-4 → D2E-2).
- **Ledger counts:** unchanged 38 · edited 32 · **merged-with 2** (one pair: D2E-2/d2-exec1 × D9H-4/d9-hist1) · dropped 0 of 70 at merge time.
- **Dropped staged entries:** 1 (D10-06, Time Warp single-core — dropped by its own worker before staging; listed in Appendix B).
- **Deconflicted out (pure restatements of phase4/5):** 0 (see Appendix A; 7 staged items are extensions/amendments, merged with cross-references).
- **Worker-dropped threads logged in Appendix B:** 33 (unverifiable, out-of-domain, or no-entry notes; none were staged entries).
- **Files touched:** `phase6/NOVELTY_DB.md` only. No git commands run.
