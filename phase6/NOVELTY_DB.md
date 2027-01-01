# Phase 6 Novelty DB — merged wave-1 + wave-2 entries

**What this is:** the consolidated novelty database for Phase 6. Every novelty
entry staged by the fourteen wave-1 division/cross-domain reports in `phase6/`
AND by the fourteen wave-2 reports (`c1-comp.md`, `c5-comp.md`, and the twelve
second-worker division reports) is merged here exactly once, with worker
attribution preserved, evidence labels preserved, single-core assessment,
potential band, and the cheapest falsifier carried through. Nothing else in the
repo was touched; the source reports remain the prose record and this file is
the entry record. Wave-1 content below is untouched; the wave-2 merge is one
clearly-marked appended section (entries), plus wave-2 rows added to
Appendix A/B, the ledger, and the counts table.

**Date of merge:** 2027-01-01.
**Deconfliction inputs:** `AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`,
`phase5/NOVELTY_DB.md` (full, incl. all staged-entry sections).

**Source reports, wave 1 (14):**
`d1-front1.md`, `d2-exec1.md`, `d3-mem1.md`, `d4-semi1.md`, `d5-compiler1.md`,
`d7-data1.md`, `d8-os1.md`, `d9-hist1.md`, `d10-xdom1.md`, `d11-auto1.md`,
`d12-alt1.md`, `f9a_crossdomain.md`, `f9b_crossdomain.md`, `f9d_crossdomain.md`.

**Source reports, wave 2 (14):**
`c1-comp.md`, `c5-comp.md`, `d1-front2.md`, `d2-exec2.md`, `d3-mem2.md`,
`d4-semi2.md`, `d5-compiler2.md`, `d6-algo2.md`, `d7-data2.md`, `d8-os2.md`,
`d9-hist2.md`, `d10-xdom2.md`, `d11-auto2.md`, `d12-alt2.md`.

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

--- wave 2 merges (2027-01-01) ---
merged C1-1     from c1-comp          — edited (amends D7 Law 1 interaction coefficient)
merged C5-1     from c5-comp          — edited (confirms D7 laws; new composed multiplier)
merged D1F2-1   from d1-front2        — edited (de-rates compendium F3 single-core attribution)
merged D1F2-2   from d1-front2        — unchanged
merged D1F2-3   from d1-front2        — unchanged
merged D1F2-4   from d1-front2        — unchanged
merged D1F2-5   from d1-front2        — unchanged (scoped negative)
merged D1F2-6   from d1-front2        — edited (family-dedup with D1F-1/2, no summing)
merged D1F2-7   from d1-front2        — edited (family-dedup with D1F-1)
merged D1F2-8   from d1-front2        — edited (family-dedup with D1F-3)
merged D1F2-9   from d1-front2        — edited (sub-family with D1F-4)
merged D2E2-1   from d2-exec2         — unchanged
merged D2E2-2   from d2-exec2         — unchanged
merged D2E2-3   from d2-exec2         — edited (max() booking vs batch lever)
merged D2E2-4   from d2-exec2         — unchanged
merged D2E2-5   from d2-exec2         — edited (cross-linked to D2E-3)
merged D2E2-6   from d2-exec2         — unchanged
merged D2E2-7   from d2-exec2         — unchanged (methodological)
merged D2E2-8   from d2-exec2         — edited (cross-ref probe_report / D3M-1 evidence-update)
merged D2E2-9   from d2-exec2         — unchanged (anchor for D2E-3)
merged D3M2-1   from d3-mem2          — unchanged
merged D3M2-2   from d3-mem2          — unchanged (lineage/patent)
merged D3M2-3   from d3-mem2          — edited (boundary note vs value-prediction negative)
merged D3M2-4   from d3-mem2          — edited (evidence-update to D7 laws)
merged D3M2-5   from d3-mem2          — edited (mTHP part → existing D8-OS-2)
merged D3M2-6   from d3-mem2          — unchanged
merged D3M2-7   from d3-mem2          — unchanged
merged D4S2-1   from d4-semi2         — unchanged (de-rating)
merged D4S2-2   from d4-semi2         — unchanged
merged D4S2-3   from d4-semi2         — unchanged
merged D4S2-4   from d4-semi2         — edited (amends compendium T2)
merged D4S2-5   from d4-semi2         — edited (upgrades compendium vol2 Y3)
merged D4S2-6   from d4-semi2         — unchanged
merged D5C2-1   from d5-compiler2     — edited (executes phase4-D4 falsifier; supplements D5C-1)
merged D5C2-2   from d5-compiler2     — unchanged
merged D5C2-3   from d5-compiler2     — edited (voids phase4 Discovery-5 empty-quadrant verdict)
merged D5C2-4   from d5-compiler2     — unchanged (negative)
merged D5C2-5   from d5-compiler2     — edited (corroborates phase4 AutoFDO ceiling)
merged D5C2-6   from d5-compiler2     — unchanged (negative)
merged D5C2-7   from d5-compiler2     — unchanged
merged D6b-1    from d6-algo2         — unchanged
merged D6b-2    from d6-algo2         — unchanged
merged D6b-3    from d6-algo2         — unchanged
merged D6b-4    from d6-algo2         — unchanged
merged D6b-5    from d6-algo2         — unchanged
merged D6b-6    from d6-algo2         — unchanged
merged D6b-7    from d6-algo2         — unchanged
merged D6b-8    from d6-algo2         — edited (cross-ref D12a-03 FPGA regex)
merged D6b-9    from d6-algo2         — unchanged
merged D6b-10   from d6-algo2         — merged-with-D7b-4 (FSST half; ALP half already in phase3 lane)
merged D7b-1    from d7-data2         — unchanged
merged D7b-2    from d7-data2         — unchanged (negative/completion)
merged D7b-3    from d7-data2         — unchanged
merged D7b-4    from d7-data2         — merged-with-D6b-10
merged D7b-5    from d7-data2         — unchanged
merged D7b-6    from d7-data2         — unchanged (negative)
merged D7b-7    from d7-data2         — edited (extends phase4-D5 cache-oblivious verdict)
merged D8-OS2-1 from d8-os2           — unchanged
merged D8-OS2-2 from d8-os2           — merged-with-D8-OS-2 (same mechanism, second source)
merged D8-OS2-3 from d8-os2           — edited (cross-linked to D8-OS-4)
merged D8-OS2-4 from d8-os2           — edited (evidence-update to page-fault line)
merged D8-OS2-5 from d8-os2           — unchanged
merged D8-OS2-6 from d8-os2           — unchanged (purity-flagged)
merged D8-OS2-7 from d8-os2           — unchanged
merged D8-OS2-8 from d8-os2           — unchanged (purity-flagged)
merged D8-OS2-9 from d8-os2           — unchanged
merged D8-OS2-10 from d8-os2          — edited (extends phase5 F2-05.3)
merged D9H2-1   from d9-hist2         — edited (extends D9H-0 with a fifth calibration point)
merged D9H2-2   from d9-hist2         — unchanged (closure/null)
merged D9H2-3   from d9-hist2         — unchanged (calibration)
merged D9H2-4   from d9-hist2         — unchanged
merged D9H2-5   from d9-hist2         — merged-with-D2E-1 (same paper; adds control independence)
merged D9H2-6   from d9-hist2         — unchanged (exclusion reconfirmation)
merged D10B-1   from d10-xdom2        — edited (substrate for phase4-D4 pass)
merged D10B-2   from d10-xdom2        — unchanged
merged D10B-3   from d10-xdom2        — edited (formalizes D7 laws into a knob rule)
merged D10B-4   from d10-xdom2        — unchanged (boundary/negative)
merged D10B-5   from d10-xdom2        — unchanged
merged D10B-6   from d10-xdom2        — unchanged
merged D11B-1   from d11-auto2        — unchanged
merged D11B-2   from d11-auto2        — unchanged
merged D11B-3   from d11-auto2        — unchanged
merged D11B-4   from d11-auto2        — unchanged
merged D11B-5   from d11-auto2        — unchanged
merged D11B-6   from d11-auto2        — unchanged (negative-space boundary)
merged D11B-7   from d11-auto2        — edited (amends SW9 superoptimization frame)
merged D11B-8   from d11-auto2        — edited (baseline pairing for catalogued Hydra)
merged D11B-9   from d11-auto2        — unchanged (negative-space boundary)
merged D11B-10  from d11-auto2        — unchanged
merged D11B-11  from d11-auto2        — unchanged (boundary note)
merged D12b-1   from d12-alt2         — edited (absorbs D12b-07's D7 cross-ref)
merged D12b-2   from d12-alt2         — unchanged (negative/taxonomy)
merged D12b-3   from d12-alt2         — unchanged
merged D12b-4   from d12-alt2         — unchanged (negative + niche)
merged D12b-5   from d12-alt2         — unchanged (quantified negative)
merged D12b-6   from d12-alt2         — unchanged (historical bound)
merged D12b-7   from d12-alt2         — merged-with-D12b-1
```

**Entry counts per division** (staged → merged; "merged" = final entries in this file):

| Division / section | Wave-1 source | Staged | Merged | Wave-2 source(s) | W2 staged | W2 merged |
|---|---|---|---|---|---|---|
| 1 — Front end / fetch bandwidth | d1-front1 | 6 | 6 | d1-front2 | 9 (+1 context note) | 9 |
| 2 — Execution models | d2-exec1 | 5 | 5 (one merged-with D9H-4) | d2-exec2 | 9 | 9 |
| 3 — Memory (load reuse) | d3-mem1 | 2 | 2 | d3-mem2 | 7 | 7 |
| 4 — Semiconductors / 3D packaging | d4-semi1 | 4 | 4 | d4-semi2 | 6 | 6 |
| 5 — Compiler (heap layout) | d5-compiler1 | 1 | 1 | d5-compiler2 | 7 | 7 |
| 6 — Algorithms | *(no wave-1 report)* | 0 | 0 | d6-algo2 | 10 | 9 (D6b-10 merged into D7b-4) |
| 7 — Data structures (hashing) | d7-data1 | 5 | 5 | d7-data2 | 7 | 7 (D7b-4 absorbs D6b-10) |
| 8 — OS / translation tax | d8-os1 | 7 | 7 | d8-os2 | 10 | 9 (D8-OS2-2 merged into D8-OS-2) |
| 9 — History / graveyard | d9-hist1 | 7 | 5 (D9H-4 merged into D2E-2; D9H-0 in meta) | d9-hist2 | 6 | 5 (D9H2-5 merged into D2E-1) |
| 10 — Cross-domain physics | d10-xdom1 | 6 | 4 (D10-05 in meta; D10-06 dropped) | d10-xdom2 | 6 | 6 |
| 11 — Auto-discovery (RL/LLM) | d11-auto1 | 7 | 7 | d11-auto2 | 11 | 11 |
| 12 — Alternative computing (FPGA) | d12-alt1 | 8 | 7 (D12a-08 in meta) | d12-alt2 | 7 | 6 (D12b-7 merged into D12b-1) |
| Measurement reports | — | 0 | 0 | c1-comp, c5-comp | 2 | 2 |
| Cross-disciplinary | f9a, f9b, f9d | 13 | 12 (F9A-2 in meta) | — | 0 | 0 |
| Meta / governance | D9H-0, D10-05, F9A-2, D12a-08 | — | 4 | — | 0 | 0 |
| **Total** | | **70 staged** | **69 merged** | | **97 staged** | **93 merged (incl. 2 absorbed into wave-1 entries)** |

**New DB total after wave-2 merge: 69 + 93 = 162 entries.**

**Deconfliction status vs phase4/5 DBs:** no wave-1 staged entry was a pure
restatement of an existing DB entry — all fourteen workers pre-deconflicted
against `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md`, and the phase-1
compendium, and the check was re-run at merge time. Several staged items are
*extensions/amendments* to existing entries (D4S-01/02 → F12a-02; D9H-3 →
phase2/lane4 Raw stub; D9H-4 → D2E-2; D3M evidence-update → probe_report/Apple
LVP; D5C-1 → phase4-D4 PreFix); these are merged with cross-references, not
dropped. See Appendix A. Dropped threads are in Appendix B.

**Wave-2 deconfliction status (checked at merge time against phase4/5 DBs and
the wave-1 entries above):** no wave-2 staged entry is a pure restatement of an
existing DB entry. Four cross-report merges were made: D8-OS2-2 (d8-os2's
mTHP/contpte entry) merged into wave-1 **D8-OS-2**; D9H2-5 (trace processors /
control independence) merged into wave-1 **D2E-1** (same paper); D6b-10's FSST
half merged into **D7b-4** (its ALP half is already catalogued in
`phase3/lane_compressed_execution.md` — Appendix A); D12b-7 merged into
**D12b-1**. Extensions/amendments to existing DBs (compendium F3, T2, vol2 Y3;
phase4 D4/D5/Discovery-5/SW9; phase5 F2-05.3; wave-1 D8-OS-2/D2E-1/D9H-0/D7
laws) are merged with cross-references — see Appendix A (wave-2 additions).
Worker-dropped threads are in Appendix B (wave-2 additions).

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

# ═══ WAVE 2 MERGE (2027-01-01) ═══

The fourteen wave-2 reports (`c1-comp.md`, `c5-comp.md`, and the twelve
second-worker division reports `d1-front2.md` … `d12-alt2.md`) merged below in
the same entry format. Wave-1 content above is untouched. Every entry carries:
worker attribution · evidence label · tier · mechanism · evidence · single-core
assessment · potential band · cheapest falsifier. The two MEASURED experiment
reports are entries too, with pointers to the raw CSVs in `phase5/raw/`.

---

## Measurement reports (wave 2) — c1-comp, c5-comp [MEASURED]

Both reports executed on Apple M3, single thread, sink-verified, per the
campaign's EV-1/D8 discipline. Raw data: `phase5/raw/c1_ladder_kv_bfs_runs.csv`
(140 timed rows), `phase5/raw/c1_ladder_summary.csv`,
`phase5/raw/c1_ladder_sinks.txt`, `phase5/raw/c5_portfolio_reps.csv` (42 rows),
`phase5/raw/c5_portfolio_summary.csv` (medians + Welch); harnesses
`experiments/benchmarks/c1_ladder.c` and `c5_portfolio.c`.

### C1-1 — Composition laws replicated on two NEW workloads: the interaction coefficient is NOT a constant — D7 Law 1 amended [MEASURED]
- **Staged by:** c1-comp (W3-C1 row of `phase5/AGENT_LEDGER.md`). **Label:** [MEASURED, T1 — two workloads, one machine]. **Tier:** evidence amendment.
- **Mechanism:** 4-arm composition ladder (AoS scalar / +SIMD control / layout / layout+SIMD / +batch32+prefetch) run on a KV point-lookup (open addressing, 32 MB) and BFS (linked adjacency vs CSR) — neither the canonical hash join. Sink gate failed closed twice during bring-up (both real bugs, logged as provenance: uninitialized-`dist[]` self-agreeing check; A2's NEON marking path missing the visit counter). 7 reps/arm/state, order-rotated, QoS-clamped (`taskpolicy -c utility` — named confound).
- **Evidence:** KV: layout 1.28–1.29×, SIMD-on-AoS **0.88–0.89× (negative)**, SIMD-on-SoA 1.36–1.42×, interaction (C/B)/(A/A2) **1.52–1.61×** — superadditivity replicates on a second table family and a second regime (DRAM-resident open addressing), stronger than the hash join's 1.45×. BFS: interaction only **1.08–1.12×** — direction replicates, coefficient does not (post-CSR loop is dominated by the random `dist[]` gather, which has no NEON gather on this ISA). Saturation-cancellation (Law 2): batch32+prefetch on top = 0.94–0.97× on KV (confirms ≤1.0×), 1.12× on BFS (not violated; CIs overlap). Total A→D: 1.63–1.78× KV, 3.40–3.63× BFS.
- **Amendment (binding, dated 2027-01-01):** D7 Law 1's interaction coefficient is not a constant ~1.45×; **it scales with the vectorizable fraction of the post-layout loop.** The *ordering rule* (layout first; SIMD alone neutral-or-worse) replicated on both new workloads. Third workload class needed before calling the coefficient law a law.
- **Single-core:** fully (one thread; no random-permutation chase, ρ-trap not applicable).
- **Band:** confirms the phase-4 T2 portfolio arithmetic; BFS's large layout step is the X2 representation result seen from the linked-adjacency end — the ~5,300× is the extreme of a continuum whose linked-AoS end is ~3×.
- **Cheapest falsifier:** none needed (it *is* a measurement); third-workload replication is the open step.

### C5-1 — The composed portfolio measured on ONE program: 14.78× median (paired mean 11.77×, 95% CI 8.0–15.5×) — the 10× target is cleared at the central estimate [MEASURED]
- **Staged by:** c5-comp. **Label:** [MEASURED, one kernel, one machine, 7 reps/stage]. **Tier:** portfolio anchor.
- **Mechanism:** one binary stacking the non-overlapping measured winners on the hash-join probe under the three phase-4 composition laws, each stage measured incrementally, sink accumulator **262628** identical in every stage/rep (exits 1 on drift). Ladder: chain 243.19 ms → +CSR 26.24 (**9.27×**, Law 3) → +NEON 17.46 (**1.50×**, Law 1 — reproduces the 1.48× contiguous-SIMD number; illegal before S1) → +batch16 16.45 (**1.06×**) → +prefetch **0.85× (hurts)** → both latency-hiders **0.83×** (Law 2 confirmed: max(batch, prefetch), never multiply — prefetch was negative here because the bucket array is L2-resident).
- **Evidence:** median-of-medians **14.78×**; paired per-rep S0/S3 mean **11.77×**, geomean 11.12×, 95% t-CI **8.0–15.5×**; Welch t=7.00, p<0.01. Phase-4's T2 estimate (~5–7×) is exceeded because the representation multiplier prices at 9.27× here (vs the 3.7–5.4× red-team anchor). "The 10× endgame is a measurement problem, not a discovery problem" is now measured true on one kernel.
- **Honest bounds:** pessimistic CI end (8.0×) sits below 10×; a DRAM-resident table would shift the max() to batch and needs re-measurement (follow-up queued in the report). Load fragility large and predicted (S0 IQR 41%, S3 IQR 83%); absolute times session-specific (bench.c header rule) — only intra-run ratios valid.
- **Single-core:** fully (one thread; the only concurrency is the MLP the laws price).
- **Band:** 11.1–14.8× on the hash-join probe; dominates the *systemic* evidence for the whole portfolio.
- **Cheapest falsifier:** re-run at POOL=2^25 (DRAM-resident) to test the max() shift; BFS-kernel ladder for law transfer; EV-2 accounting of the residual 1/14.78.

---

## Division 1 (wave 2) — d1-front2: µop-cache miss handling, predecode, loop buffers, wide-supply purity, large BTBs, L2I policy

Lane context: sibling d1-front1 owns fetch bandwidth/BTB prefetch; d1-front2
covers everything else front-end. Shared falsifier with front1: one EV-2 PMU
topdown (front-end slots, L1I/L2I MPKI, iTLD, BTB/µop-cache-miss events) prices
or kills every entry below.

**Context note (N-F2-10, not an entry):** the FTB/FDP lineage (Reinman, Calder,
Jouppi, ISCA'99 → Neoverse fetch-target buffer) is catalogued-adjacent under
compendium F5 ("decoupled fetch/branch unit") + branch runahead; logged here
only to keep the BTB-cure family's lineage intact, not as a novelty.

### D1F2-1 — Zen 5's "8-wide decode" is SMT-pair-wide; a single thread sustains 4-wide — compendium F3's single-core attribution is wrong [MEASURED, third-party silicon]
- **Staged by:** d1-front2. **Label:** [MEASURED, third-party silicon-level analysis (Chips and Cheese); Skymont cluster-merging vendor-documented]. **Tier:** correction/T2.
- **Mechanism:** Zen 5's 8-wide decode = two 4-wide clusters, each dedicated to one SMT thread; single-thread (SMT off) sustains only 4-wide — the blocker is re-serializing two OoO cluster streams into one µop queue. Intel's E-cores (Crestmont/Skymont) *do* merge clusters for one thread (6-wide single-thread); Apple Firestorm reaches 8-wide single-thread via the 82.6% µop-cache hit rate (see D1F2-3's census), not via decoders.
- **Evidence:** Chips and Cheese, "Disabling Zen 5's Op Cache and Exploring its Clustered Decoder" (Jan 2025, Ryzen 9950X); Skymont vendor docs.
- **Single-core:** the point — it *corrects* single-core accounting: compendium F3 books wide decode ("~1.5× component") as single-core evidence; the flagship x86 figure is not single-thread-achievable. The unshipped mechanism is a merged dual-cluster decoder serving ONE thread.
- **Band:** not a speedup — a de-rating. Single-thread decode-width gain bounded by D1F2-2's sqrt law; the shipped wide-supply mechanism is the µop cache.
- **Cheapest falsifier (1 hour):** counter-example search — any performance core sustaining ≥6-wide decode per single thread from decoders (Skymont's 6-wide already bounds the claim).

### D1F2-2 — The sqrt-bandwidth sizing law for wide fetch (Michaud–Seznec–Jourdan): the DB has no model of how much fetch bandwidth one thread needs [MODEL/THEOREM]
- **Staged by:** d1-front2. **Label:** [MODEL/THEOREM, in-paper SIMULATED validation (2002-era; re-validate against modern traces)]. **Tier:** bounding law.
- **Mechanism:** a single OoO thread's required fetch bandwidth scales as the **square root of the distance between mispredicted branches**; with TAGE-class accuracy the binding constraint shifts to *taken-branch boundaries per cycle* (one basic block per cycle unless multiple branches resolve per fetch block) — the quantitative link between the branch-accuracy lane (f1a) and the bandwidth lane (front1 + this report) that neither had.
- **Evidence:** Michaud, Seznec, Jourdan, MICRO-35 2002 (HAL inria-00077111); journal version IJPP 2003.
- **Single-core:** perfect — explicitly a one-thread model. Caps every wide-supply mechanism: past ~6–8 fetch/cycle the marginal need is dominated by mispredict distance; high-value levers are fewer taken-branch boundaries (multi-branch fetch blocks, D1F2-7) and prediction, not decoder width. De-rates D1F2-1's merged-8-wide idea to a small band.
- **Band:** single-thread fetch-width gains **≤1.1–1.2×** vs 4-wide supply for compute kernels [MODEL]; larger only where mispredict distances are long (server code).
- **Cheapest falsifier (½ day):** add the sqrt term to the D7/CPI model and check it against any measured wide-front-end IPC dataset (e.g., Zen 5 single-thread vs SMT-pair decode).

### D1F2-3 — µop-cache management family: CLASP+compaction (MICRO'20), FURBYS (HPCA'25), Alternate-Path prefetch (ISCA'24); naive µop prefetch DOESN'T work [SIMULATED, MEASURED motivation]
- **Staged by:** d1-front2. **Label:** [SIMULATED] throughout (no silicon implements any of these); motivation [MEASURED, real silicon]. **Tier:** T2/T3 polish lane.
- **Mechanism:** three cure classes for the decode-bypass structure's weak spot (µop-cache misses re-engage legacy decode): (a) CLASP + compaction (Kotra & Kalamatianos, AMD, MICRO 2020; US patents 11,016,763 et al.) — relax line-boundary termination + repack uop groups; (b) FURBYS (HPCA 2025) — replacement + insertion-bypass tuned to data-center miss frequency; (c) Alternate-Path µop-cache prefetching (ISCA 2024) — prefetch along not-taken/mispredicted paths (naive prefetching fails on capacity pressure — recorded as a negative sub-entry).
- **Evidence:** UC-Check (MICRO 2021, SNU): first systematic characterization of shipping x86 µop caches — miss = *decoder-re-engagement* penalty, utilization far below nominal, capacity wasted on partial lines; Kotra & Kalamatianos MICRO'20 fragmentation; FURBYS: −14.34% misses vs LRU (= 1.5–2× larger effective cache), **+0.47% IPC geomean, +3.10% perf/W**; Alternate-Path: ~1.9–2% avg IPC, up to ~12% on µop-cache-sensitive server traces. Dougall Johnson's Firestorm census: **82.6% of instructions from the µop cache, 14.6% decoders, 2.1% loop buffer** — the decoder is becoming the front end's exception handler.
- **Single-core:** perfect (per-core front-end structures).
- **Band:** +0.5–3% IPC; ~3% perf/W; up to ~12% only on µop-cache-sensitive server traces. Polish, not 10×.
- **Cheapest falsifier (½ day, shared with front1):** Apple `idfa.uop_cache_hit`-class counters on T2 kernels + one large legacy binary; if µop-cache miss-bound fraction <2%, the sub-lane is bounded at <0.5% IPC.

### D1F2-4 — Loop buffers under SMT-off: SKL150 proves loop-capture correctness is SMT-bound; the SMT-off upsizing is unshipped [MEASURED vendor+third-party; SPECULATIVE translation]
- **Staged by:** d1-front2. **Label:** tiers: [MEASURED, vendor] (SKL150), [VENDOR] (A77), [MEASURED, third-party] (Apple 2.1%), upsizing [SPECULATIVE]. **Tier:** T2 (perf/W).
- **Mechanism:** Intel killed the LSD on Skylake via microcode for erratum **SKL150** — an SMT-*only* correctness bug; with SMT off the whole LSD bug class is void, and no second thread competes for the buffer — so an SMT-off design can afford a much larger loop buffer (A77 ships a 23-entry loop buffer in an SMT-off design; Apple Firestorm's loop buffer serves only ~2.1% of instructions because the µop cache absorbed the role).
- **Evidence:** SKL150 (microcode withdrawal, 2017); Arm Cortex-A77 loop buffer; Dougall Johnson Firestorm census.
- **Single-core:** perfect — it only exists in SMT-off, the campaign's regime.
- **Band:** honest expectation **IPC ~1.0–1.02×** (tight loops are already µop-cache-captured); **perf/W +5–10% on loop-dominated phases** (skips µop-cache tag+lookup) — à la E2K loop mode (phase5 s3) without owning induction. Do not book IPC.
- **Cheapest falsifier (1 hour):** count T2-kernel loops whose bodies exceed µop-cache coverage (>64 uops / conflicted); <1% of dynamic iterations outside µop-cache reach ⇒ no hardware needed.

### D1F2-5 — Predecode / instruction-boundary machinery: staged as a scoped NEGATIVE [MEASURED, historical silicon]
- **Staged by:** d1-front2. **Label:** [MEASURED, historical] for the P6 mechanism; [ACADEMIC] for scaling claims. **Tier:** negative/boundary.
- **Mechanism:** predecode metadata (start/length marks) stored with instruction bytes — the P6-class design (US 5,689,672; US 5,970,235; WO 1997/013192). On 2020s silicon the boundary problem was *bypassed*, not solved: fixed-length A64, the 82.6% µop-cache bypass, and Zen 5's cluster split keep predecode off the critical path; **no 2020–26 peer-reviewed revival exists** (searched).
- **Single-core:** perfect but pointless: [SPECULATIVE] band ~1.0× for any design that also has a µop cache.
- **Cheapest falsifier:** only if D1F2-1's merged 8-wide single-thread decode is ever built — predecode earns an entry if boundary resolution shows ≥5% of front-end cycles.

### D1F2-6 — Boomerang (HPCA'17): metadata-free predictor-directed joint I$+BTB prefetch — the missing ANCESTOR of front1's BTB family [SIMULATED, peer-reviewed]
- **Staged by:** d1-front2. **Label:** [SIMULATED, server traces, peer-reviewed HPCA]. **Tier:** T3. **Dedup:** same *family* as D1F-1 (BTB-X) / D1F-2 (PDIP) — distinct mechanism (joint I$+BTB prefill, no prefetch metadata); **family max(), no summing**; the +27.5% is the family's largest number and predates BTB-X by 6 years.
- **Mechanism:** branch-predictor-directed prefetcher fills both I-cache blocks *and* missing BTB entries; decouples target discovery from fetch timing.
- **Evidence:** Kumar, Huang, Grot, Nagarajan, HPCA 2017: front-end stall cycles **−50–75%**, BTB-related flushes ~eliminated, **+27.5% average** on server/scale-out workloads.
- **Single-core:** perfect. **Band:** T3/datacenter-shaped binaries +10–25% class (envelope with BTB-X's 39%, not additive); T1/T2 ~1.0×.
- **Cheapest falsifier:** the shared front1/front2 EV-2 topdown — if front-end-bound fraction <5% on the tier, family gains vanish there.

### D1F2-7 — Large-BTB organization at 10K+ entries: PDelta-style encoding (PDede, MICRO'21) + block-based organizations (Perais & Sheikh, MICRO'23) [SIMULATED, peer-reviewed]
- **Staged by:** d1-front2. **Label:** [SIMULATED, peer-reviewed]; PDede additionally has an AMD patent trail. **Tier:** T3. **Dedup:** one "large-BTB organization" family with Boomerang (D1F2-6) and BTB-X (D1F-1) — no summing.
- **Mechanism:** (a) PDede — partitioned, deduplicated, delta-encoded BTB: iso-miss-rate at **42–49% lower storage** (≈2× effective capacity/mm²); (b) Perais & Sheikh's systematic organization study — block-based BTBs (multiple branch slots per fetch block) let wide front ends resolve *multiple taken branches per cycle*, directly attacking the one-basic-block-per-cycle limit D1F2-2 identifies as binding, at a fraction of the entry count.
- **Single-core:** perfect. **Band:** +5–20% on large-footprint binaries (family envelope shared — do not compose); ~1.0× on T1/T2.
- **Cheapest falsifier:** shared EV-2 run — PDede/BTB-Org earn entries only where BTB-miss events are ≥5% of front-end stalls.

### D1F2-8 — AsmDB (ISCA'19): the fleet front-end census + compiler-driven CODE prefetching — the measured precursor of D1F-3's software-hint family [MEASURED, production fleet + sim]
- **Staged by:** d1-front2. **Label:** [MEASURED, production fleet + simulator validation, peer-reviewed]. **Tier:** T3. **Dedup:** same software-hint family as D1F-3 (Hierarchical Prefetching) — AsmDB is the diagnostic + measured cure; 90–96% is *miss-reduction*, D1F-3's +6.6% is IPC — complementary, one class, no double-counting.
- **Mechanism:** assembly-level database of Google fleet code: **up to 13.8% of performance potential wasted to front-end stalls** on web-search leaf servers; a large share of I-misses come from *distant branches/calls* (jump tables, indirect dispatch, cold code fetched with hot) that streaming prefetchers structurally cannot cover; their compiler-inserted code prefetching cuts I-cache misses **90–96%** at negligible overhead.
- **Evidence:** Nagendra, Ayers, Nagarakatte et al. (Princeton/Rutgers + Google), ISCA 2019.
- **Single-core:** perfect (per-core stalls; the pass is offline).
- **Band:** several % IPC on distant-branch-heavy binaries (server/VM/JIT hosts); ~1.0× on tight kernels. Never quote 90–96% as IPC.
- **Cheapest falsifier (1 day):** distant-branch-miss census (L1I miss sampling + source correlation) on T2/T3 binaries; <5% of I-misses from distant control flow ⇒ no target there.

### D1F2-9 — Instruction-side L2 policy family: EMISSARY cost-aware L2I replacement (ISCA'23) + L2I bypass (TACO'24) [SIMULATED, peer-reviewed]
- **Staged by:** d1-front2. **Label:** [SIMULATED, peer-reviewed]. **Tier:** T3. **Dedup:** one sub-family with D1F-4 (TRRIP): EMISSARY = *cost-aware* replacement (stall-cost signal, not recency/temperature); the TACO'24 bypass = policy-free structural claim; three rows, no summing.
- **Mechanism:** (a) EMISSARY replaces the line whose *refill would cause the costliest front-end stall*; (b) "Second-Level Caches: Not for Instructions" — instructions bypass L2 entirely; unified L2 serves data better.
- **Evidence:** EMISSARY (Nagendra et al., ISCA 2023): **+3.24% IPC geomean (max +23.7%), −2.1% energy** on large-footprint server workloads; L2I bypass (TACO 2024, DOI 10.1145/3769080): **−0.9% to +8.6%**, "Always-Bypass" captures nearly all of it.
- **Single-core:** perfect. **Band:** +1–9% on large-footprint binaries; ~1.0× on our T1/T2 kernels.
- **Cheapest falsifier:** shared EV-2 run — L2I miss MPKI per tier; <2 MPKI ⇒ family bounded out there.

---

## Division 2 (wave 2) — d2-exec2: runahead variants, address-delta prediction, iCFP, scheduling honesty

Lane context: covers part of the failed f4a hole (dependency elimination beyond
value prediction). Sibling d2-exec1's CD-EDGE/Trace-Processor entries not
re-logged; two entries below cross-reference them.

### D2E2-1 — AVD: Address-Value Delta prediction makes runahead survive pointer chasing [ACADEMIC]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, primary PDFs read (MICRO'05 + IEEE TC'06)]. **Tier:** T2.
- **Mechanism:** runahead stalls on dependent misses — the next chase address isn't returned yet. AVD exploits `next_pointer = this_pointer + delta` stability for pointer loads: a small per-PC delta table predicts the next chase address *during runahead*, so dependent misses issue in parallel. Dependency elimination without algorithm change; NOT value prediction (only address deltas, only prefetching consumes them — side-steps the excluded class).
- **Evidence:** Mutlu, Kim, Patel, MICRO 2005: **−12.1% execution time on pointer-intensive apps on top of runahead** (mcf 32%, tsp 27%); runahead+AVD beats no-runahead by 27%+ on the pointer set.
- **Single-core:** pure (runahead is single-thread; the table is per-PC). ρ-trap caveat flagged on its pointer-workload latencies.
- **Band:** +10–15% on pointer-chasing segments on top of runahead; composes with the E9' family (it is effectively lever #1: predict the address, don't wait).
- **Cheapest falsifier:** ChampSim/lane-2 harness, runahead knob on, Sattolo-corrected chase kernels; kill if <2% delta where hop addresses are delta-stable (heap lists usually are; if our allocator layouts break delta stability, the mechanism dies on T1 code).

### D2E2-2 — The runahead variant family: filtering, runahead buffer, abort economics — what made runahead deployable [ACADEMIC]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, primary PDFs read]. **Tier:** deployability modifier (no new multiplier).
- **Mechanism:** vanilla runahead wastes energy on short/unproductive periods and re-fetches after abort. Variants: enter only on predicted-productive loads; limit spans; pre-process only load-feeding instructions; a **runahead buffer** lets the front end clock-gate (energy −20.8%/−22.5%/−19.9% in MICRO'15 with increased MLP); the runahead buffer/chain cache decouples speculative stores.
- **Evidence:** Hashemi, MICRO 2015 (primary PDF); Mutlu TR-HPS-2006-007; HPCA'03 ablations (runahead cache lifts avg IPC gain 11%→22%).
- **Single-core:** pure. **Band:** performance = the catalogued runahead band (1.4–1.8× W2 class); the family's contribution is energy/deployability — the historical "runahead is a power-hog" objection was answered by 2015 and never entered the DB.
- **Cheapest falsifier:** same harness as D2E2-1; kill if filtering cuts the coverage behind runahead's measured benefit by >10%.

### D2E2-3 — Decoupled Vector Runahead (MICRO'23) / Scalar Vector Runahead (2024): the 2020s runahead revival — 2.4× avg, up to 6.4× on indirect-access code [ACADEMIC, recent]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, primary PDF read (MICRO'23); SVR existence search-confirmed]. **Tier:** T2. **Booking rule:** max() against the measured batch lever (same latency bottleneck; also *assumes* the vector unit the campaign already counts separately).
- **Mechanism:** an in-core runahead engine that infers loop bounds, recognizes striding loads, **vectorizes the indirect-access chain (gather-style) and issues it far ahead** of the stalled OoO core, adapting vectorization degree at runtime; SVR replicates the scalar stream for in-order cores. Hardware daemon of the campaign's batch-decoupling transform — no source changes.
- **Evidence:** Naithani et al. (Ghent), MICRO 2023: **2.4× average, up to 6.4×** vs baseline OoO on indirect/irregular workloads; earlier Vector Runahead was trigger-limited — decoupling from the ROB is what unlocks it.
- **Single-core:** pure (speculative context within one core; SIMD-unit purity flag noted).
- **Band:** 1.5–2.4× realistic on our latency-bound kernels (their 2.4× is on an aggressive-baseline indirect-heavy suite; the Sattolo-corrected 13.7× batch ceiling bounds the high end).
- **Cheapest falsifier:** software-emulate DVR's semantics (compiler-issued software pipeline over gather prefetches, one core) vs software batch (E2f); kill if emulated DVR < batch by >20% — the hardware adds nothing over the measured lever.

### D2E2-4 — Front-End Dependence Chain Extraction (2026) — and its coverage hole, which bounds ALL history-based pre-execution [ACADEMIC, recent]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, abstract/figures from primary]. **Tier:** T2 minor; the negative datum is durable.
- **Mechanism:** extract at the front end only the dependence chain feeding delinquent loads/branches and pre-execute it (vs pre-executing everything): beats an idealized 768-instruction-history baseline by **up to 19.1%, 6.0% average**, in ~2 KB.
- **The durable negative:** in ~10% of loop iterations (up to >40%) the required chain instructions are **absent from the recorded history window** — a structural coverage hole that bounds every "use the window as a prefetch oracle" scheme, including catalogued branch runahead and Continuous Runahead.
- **Single-core:** pure. **Band:** +5–10% on loop-ish pointer workloads over runahead-class baselines; the coverage-hole number is the lasting contribution.
- **Cheapest falsifier (1 day):** instrument E2f/Sattolo chains — what fraction of the 8-hop chain sits in a 768-instruction history? <60% ⇒ DCE-class dead for us.

### D2E2-5 — iCFP (HPCA'09): the in-order, all-level-miss CFP descendant the catalogue skipped [ACADEMIC]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, primary PDF read]. **Tier:** T3-adjacent (in-order core play). **Cross-ref:** the only mechanism in this family that reaches T3 legacy binaries on an in-order pipeline — same property that makes d2-exec1's CD-EDGE (D2E-3) interesting, at 2009-era (i.e. buildable) complexity.
- **Mechanism:** on a miss, checkpoint the register file, divert miss-DEPENDENT instructions into a slice buffer while miss-INDEPENDENT instructions keep executing and updating architectural state (poison bit marks speculation); on miss return, a **rally** merges the slice back. "Runahead with commit rights" on an in-order core.
- **Evidence:** Hilton, Nagarakatte, Roth, HPCA 2009: **+11% over runahead, +9% over SLTP** (SPECint); several benchmarks ≥40%; tolerates all cache levels (runahead targets L2-class).
- **Single-core:** pure (slice buffer is a pipeline structure). **Band:** in-order +11–40% on missy pointer code (T3); converges with OoO at LLC misses — an in-order-core play, not an OoO +×.
- **Cheapest falsifier:** in the E9' sim (ChampSim in-order), add slice-buffer-on-miss + rally; kill if <10% over in-order+prefetcher at 110 ns-class latencies.

### D2E2-6 — Speculative scheduling engineering: schedule shifting + load-hit/miss-aware issue [ACADEMIC, small but nearly free]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, primary PDF read]. **Tier:** minor (baseline definition).
- **Mechanism:** every OoO core already speculates on scheduling (issue assuming L1 hit); the two dominant replay causes engineered away: shift the second dual-issued load's dependents one cycle (bank conflict) and gate dependent issue on hit/miss prediction.
- **Evidence:** "Cost-Effective Speculative Scheduling," ISCA 2015 (Inria): bank-conflict replays **−74.8%**, replay µops −59.3%/−44.7%, **+3.4–3.7% perf, −13% energy**.
- **Single-core:** pure. **Band:** +2–4% — below report threshold on its own; logged because it defines the baseline every scheduling paper must beat and is the division's cheapest win.
- **Cheapest falsifier:** PMU replay/flush counters (EV-2/kperf) on our kernels; <1% of cycles ⇒ already harvested in the reference machine.

### D2E2-7 — RED-TEAM: dependence-based scheduling's measured gains were baseline-fragile (≈6× overstated) [ACADEMIC, methodological]
- **Staged by:** d2-exec2. **Label:** [ACADEMIC, replicated-negative (their re-implementation; not independently replicated here)]. **Tier:** methodology.
- **Mechanism/finding:** Salverda & Zilles, WDDD 2007: the low-CAM lane-scheduler's reported few-% loss is really **≈30%**; memory disambiguation alone halves it (30%→15%) and modern microarchitecture reduces it to ~11%; more lanes asymptotically re-create the monolithic scheduler. Every low-complexity scheduler/slice-core gain in the DB (S4, S5, WIB) carries baseline-sensitivity risk proportional to its disambiguation dependence. Related to but distinct from phase4/D8's scheduler confound (runtime statistics vs architectural baseline).
- **Single-core:** pure. **Band:** n/a — a discount rule: report scheduling gains must be annotated with the baseline's disambiguation quality.
- **Cheapest falsifier:** when E9'/CD-EDGE sims run, evaluate each scheduler variant under conservative vs aggressive-disambiguation baselines; if rankings flip, existing scheduling entries need baseline annotations.

### D2E2-8 — A Load Address Predictor ships in Apple M2/A15+ silicon (SLAP, S&P 2025): the E9' "second lever" already exists in the silicon we measure on [MEASURED, shipping silicon]
- **Staged by:** d2-exec2. **Label:** [MEASURED, shipping] for existence/behavior; performance contribution **not publicly quantified**. **Tier:** evidence anchor. **Cross-ref:** probe_report.md and D3M-1's evidence-update already record SLAP/FLOP as attack evidence — this entry is the *campaign-planning* consequence, merged as an extension, not a duplicate.
- **Mechanism/finding:** Apple's LAP guesses the next load's address from history and performs the load speculatively, rolling back on mismatch — proven by exploitability (side-channel observability), not vendor disclosure.
- **Consequence:** the E9' "speculative dependent-load issue" lever is *implemented* in the highest-IPC consumer core there is; E9' headroom must be re-derived from the **unshipped remainder** (checkpoint-structured pre-issue of dependent *computations*, not just loads) — and Apple has already harvested part of the band.
- **Single-core:** pure (per-core speculation). **Band:** unknown (unquantified by Apple); bounds residual E9' claims.
- **Cheapest falsifier (1 day, reuses EV-2):** M3 microbench — Sattolo-corrected chase with delta-predictable vs delta-random hop addresses; a measurable effective-latency gap is positive evidence of LAP exploitation.

### D2E2-9 — Sun Rock's hardware scout / SST: the abandoned commercial runahead+early-retirement merge [VENDOR/ACADEMIC, cancelled project]
- **Staged by:** d2-exec2. **Label:** [VENDOR/ACADEMIC; no independent performance numbers exist (chip cancelled 2009–10)]. **Tier:** evidence anchor.
- **Mechanism:** on a miss, checkpoint registers and switch the stalled thread into a scout that runs ahead prefetching; Rock also **retired miss-independent instructions during runahead** (CFP/SLICC-class) — the runahead/CFP merge implemented at commercial-RTL scale, then cancelled. Second abandoned-commercial datum (with Elbrus as the shipped counter-example) for the checkpoint/speculation family.
- **Single-core:** the scout is per-thread on one core (SST used spare thread slots of the *same* core; Rock itself was 8/16-core — flagged).
- **Band:** unquantifiable [SPECULATIVE]; value = implementation-feasibility anchor for D2E-3 (CD-EDGE).
- **Cheapest falsifier:** none needed (evidence anchor).

*Also staged by d2-exec2 as a **correction, not an entry** (Appendix A):* the
canonical critical-path prediction citation is **Tune, Liang, Tullsen, Calder,
HPCA 2001** ("Dynamic Prediction of Critical Path Instructions") — compendium
row S9 cites "scheduling literature" generically.

---

## Division 3 (wave 2) — d3-mem2: dependent-load acceleration, chase-prediction lineage, TLB co-bottleneck

Lane context: sibling d3-mem1 owns duplicate-load merging; the probe report
already records the shipped-silicon endpoint (LAP/SLAP, Revelator). This worker
catalogs the 1996–2025 *lineage* behind that endpoint and the quantification
E9' needs. Acronym note: "ABP", "D-AI", "SLW" from the assignment resolved to
no primary sources (Appendix B).

### D3M2-1 — The chase-prediction lineage 1996–2005: jump pointers → DGP/CPROB → push prefetching; the honest historical band for pure chase prediction [ACADEMIC]
- **Staged by:** d3-mem2. **Label:** [ACADEMIC, simulator, 1996–2005 baselines — predate the ρ-cycle fix; treat stall-reduction figures as upper-biased, ratios among variants survive]. **Tier:** E9' scope anchor.
- **Mechanism:** break the serial chase by giving the mechanism lookahead into chain shape: jump pointers (Luk & Mowry, ASPLOS'96); hardware jump-pointer prefetching (Roth & Sohi, ISCA'98); dependence-graph precomputation with completion-probability gating (DGP/CPROB, Annavaram et al., ISCA'01); push prefetching from each hierarchy level (TACO'05); long-range delinquent-load precomputation (Collins et al., ISCA'01) + DDMT (HPCA'00).
- **Evidence:** Roth & Sohi: memory-stall time **−72% (SW) / −83% (coop) / −55% (HW)**; speedups **+15/+20/+22%**. DGP/CPROB: +7% over tagged next-line, +13% over no-prefetch (SMT-context flag — the mechanism as published needs a second thread context; the single-thread translation is the staged BatchedDiscoveredLoad software slice).
- **Single-core:** yes for (a),(b),(e),(d); DGP flagged. **Band:** pure chase prediction **~1.1–1.3× on pointer-chase segments** [MODEL, discounted ~20% for methodology bias]; max() against the batch lever.
- **Cheapest falsifier:** in the E2f probe, add two chain-shaped jump pointers at build time vs the measured batch-16 baseline; kill if jump-pointer gain ≤5% of the batch gain (mechanism strictly dominated ⇒ E9' should spend on address prediction, not chase-following).

### D3M2-2 — Pointer-load identification patents: chase prediction reached issued claims [PATENT, no ×]
- **Staged by:** d3-mem2. **Label:** [PATENT — issued claims, not measured results]. **Tier:** lineage/provenance.
- **Mechanism:** identify pointer loads (TLB-range match / fill-contents analysis) and prefetch from them: US7093077B2 (Intel, 2006), US20030105940A1 (2003), UIUC US5694568A (1995).
- **Significance:** vendor teams considered content-derived pointer prediction buildable; also the safety ancestor of Apple's LAP/SLAP — every speculative pointer-following mechanism creates the speculative-address side-channel surface; any E9' variant must budget that cost.
- **Single-core:** fully. **Band:** none claimed. **Cheapest falsifier:** none (cite in E9' related-work + threat model; zero-cost).

### D3M2-3 — Learned-delta prefetch statistics: 50% of future misses coverable with ~5k unique deltas — and the exact boundary against the value-prediction negative [ACADEMIC]
- **Staged by:** d3-mem2. **Label:** [ACADEMIC; ISCA'18/TECS'19 measured in simulation; arXiv-only member flagged]. **Tier:** T2. **Boundary note (binding):** address/delta prediction for *prefetch* is NOT the value-prediction negative (a wrong prediction wastes bandwidth only); variants that *feed the datapath* ARE value-prediction-adjacent and inherit its verification burden.
- **Mechanism/evidence:** Hashemi, Ghodsi, Mutlu, Moscibroda, "Learning Memory Access Patterns," ISCA 2018: LSTM over miss deltas beats stream/GHB; **50% of future misses covered by ~4,613 unique deltas (omnetpp) / 5,186 (websearch)** — the only direct measurement of "how much of the miss stream is predictable in principle." Peled–Weiser (ACM TECS 2019); survey arXiv:2606.09955; arXiv-only Pointer-Chase Prefetcher (1801.08088: up to 30% IPC, energy ≈60% of processor — chase-following hardware is expensive).
- **Single-core:** fully. **Band:** prefetch coverage ≠ stall removal; over ρ-trap-corrected chains the predictable core overlaps the batch lever ⇒ portfolio **max()**; standalone on unbatched pointer-heavy code ~1.1–1.4× [MODEL].
- **Cheapest falsifier (1 day, doubles as D3M2-7's data):** unique-delta 50%-coverage census on our kernels via kperf/EV-2; if our vocabulary exceeds ~10⁴ (vs ~5×10³ in the literature), the lever is weaker here — log the number either way.

### D3M2-4 — Ainsworth–Jones software-prefetch line: external confirmation of the saturation law + a possible SIMPLIFICATION of the flagship batch pass [MEASURED, real hardware]
- **Staged by:** d3-mem2. **Label:** [MEASURED, author-reported on real x86/Arm/KNC — the only real-hardware dependent-load measurements in this report]. **Tier:** evidence-update to D7 laws.
- **Mechanism/evidence:** (a) TOCS 2019: compiler-scheduled prefetches for indirect accesses (distance = f(chain depth), event-triggered) — **1.3× Haswell / 2.1× Cortex-A53 / 2.7× Xeon Phi**; core finding: software prefetches must be scheduled against hardware-prefetcher occupancy and MSHR limits — the literature mirror of the measured batch×prefetch ≤1.0× law (D7 should cite it). (b) Event-triggered programmable prefetcher (ASPLOS'18); (c) graph prefetching via data-structure knowledge (ICS'16); (d) dissertation UCAM-CL-TR-923.
- **Significance:** the E2f batch result (1.35–1.6× hash join, 14.8× microbench) sits *inside* Ainsworth's band — our numbers are not anomalous; and if scheduled prefetch recovers ~80% of the manual transform at a fraction of the engineering cost, the BatchedDependentLoad pass should be **downgraded to "schedule prefetches + unroll"**.
- **Single-core:** fully (core-attached engine; one core).
- **Band:** 1.3–2.7× on indirect-access segments on their hardware; on our suite ≈ the measured batch result minus overlap (portfolio max()).
- **Cheapest falsifier (2 days):** port the TOCS'19 scheduling rule into the E2f probe vs the manual batch transform's 4.11×; ≥80% recovery ⇒ downgrade the flagship pass.

### D3M2-5 — The TLB is an unclaimed SECOND serial stage on every pointer-chase segment [MEASURED anchors + MODEL]
- **Staged by:** d3-mem2. **Label:** [MEASURED] (Basu; kernel docs; third-party benchmarks) + [ACADEMIC] (Kandiraju). **Tier:** T2 (T1 large-footprint).
- **Mechanism:** a pointer hop on a 4 KiB mapping can pay a page-table walk *before* paying DRAM latency — the chase is a two-serial-chain problem. Per the saturation law's per-stage reading, walk latency is a **different bottleneck stage** than DRAM latency, so this lever is *not* max()'d away by the batch lever. Heap-layout law interacts: node co-location determines how many hops stay within one TLB entry.
- **Evidence:** Basu (Wisconsin PhD thesis; ISCA'12 lineage): **up to 51% of execution cycles** on pointer-rich workloads are TLB-miss cost; Kandiraju & Sivasubramaniam, ISCA 2002 (TLB prefetching): **14% average, up to 2.8× best case, miss rate −6–77%**; Linux 6.8 mTHP third-party TLB-miss reductions up to ~6× (mTHP itself is catalogued at D8-OS-2 — cross-referenced, not re-logged; direct segments are catalogued at phase4 D2).
- **Single-core:** fully (page size is per-address-space). **Band:** ~1.1–1.5× on out-of-cache chases at 4 KiB pages [MODEL, discounted for our smaller footprints]; ~1.0× in-cache.
- **Cheapest falsifier (hours):** E2f probe + hash join at 2 GB under {4 KiB madvise-nohuge, THP 2M, mTHP 64K/256K} on a Linux box, EV-1 paired; kill if <3% end-to-end delta — then log the number as the TLB term of the latency model.

### D3M2-6 — Memory-side address generation: DX100 (ISCA'25) programmable-indirection accelerator [ACADEMIC, shared-accelerator FLAG]
- **Staged by:** d3-mem2. **Label:** [ACADEMIC, author-reported simulation]. **Tier:** T2-conditional (reduced confidence).
- **Mechanism:** a programmable accelerator performing `A[B[i]]`-class indirections *at the memory side* — reordering, coalescing, interleaving, results injected without polluting the core cache. Related: SmartDIMM (HPCA'24). The closest 2025 literature to "the memory system executes the chase."
- **Purity flag:** as-published a shared accelerator; a core-private variant would be compliant but is not what was measured. Per the F12a-01 precedent, expect max()-redundancy with the batch lever on batched indirection; on serial chases ~1.0× (the per-hop interface latency remains).
- **Band:** competes with software batch on batched indirect accesses (probe-side, SpMV) ⇒ max(); 1.0× on serial chases.
- **Cheapest falsifier (1 day):** in the D7 batch harness, software-model DX100 (sort/cluster indices before the gather loop) vs plain batch-16; if software reordering recovers most of the DRAM-side benefit, the mechanism is software-extractable — the compliant version of the finding.

### D3M2-7 — Quantification: 40–70% of DRAM-stall cycles are predictable/recoverable in principle on structure-known-or-learnable pointer-rich single-core phases [MODEL from MEASURED/ACADEMIC parts]
- **Staged by:** d3-mem2. **Label:** [MODEL, assembled from cited primary numbers]. **Tier:** scope anchor for E9'.
- **The table (per regime):** chain shape known to software → ~100% of chain latency subject to the MLP envelope (14.8× microbench; 1.35–1.6× real hash join) [MEASURED, campaign]; learnable deltas → 50% of future misses within ~5k vocabulary [ACADEMIC]; jump-pointer/precomputation → 55–83% of stall time [ACADEMIC-sim]; scheduled prefetch on real hardware → 1.3–2.7× [MEASURED]; batched lookups → up to 2.3× (AMAC, catalogued); value side caps double-counting (34.2% stable loads; 33–67% redundant at -O3, via d3-mem1); adversarial ρ-regime chains → **<10%**.
- **Consequence:** these are *union* ceilings under the saturation law, not products. Hardware chase prediction (E9') competes inside a ceiling software batching already reaches on structure-known workloads; its residual value concentrates on structure-hidden chains and the real-kernel 1.35–1.6× regime.
- **Single-core:** all figures single-thread. **Band:** the ceiling itself. **Cheapest falsifier:** D3M2-3's census on our kernels (same measurement supplies both).

---

## Division 4 (wave 2) — d4-semi2: physical levers for single-thread latency on a fixed process

Lane context: sibling d4-semi1 owns 3D-crossing latency constants (D4S-01..04);
this worker owns frequency/cooling/memory-tier physics. Frequency levers
(D4S2-4/5/6 + the catalogued thermal wall) fight one bottleneck ⇒ max();
latency levers (D4S2-2, D4S2-5's DRAM term) are separate bottlenecks.

### D4S2-1 — Stacked SRAM charges TWO measured costs and the portfolio booked one: +20% L3 latency AND −6…−16% clock [MEASURED, shipping SKUs]
- **Staged by:** d4-semi2. **Label:** [MEASURED, vendor specs + multiple reviews]. **Tier:** de-rating constant.
- **Mechanism:** the stacked tier's voltage envelope (~1.1–1.25 V, bond-interface oxide + tier-2 BEOL) caps the whole core's V-F point — the cache die's reliability limit becomes the core's clock limit, independent of cooling. Same physical envelope expressing itself twice.
- **Evidence:** Ryzen 7 7800X3D boosts 5.0 GHz vs identical 7700X at 5.4 GHz (**−7.4%**); 5800X3D 4.5 vs 4.8 GHz (**−6.3%**); worse under all-core thermal load. The +20% L3 latency term is the catalogued X3D number (not re-claimed).
- **Single-core:** fully — penalty and win both accrue to the single thread.
- **Band:** de-rating: for frequency-bound serial-chain kernels (pointer-chase/translate lanes) X3D is **net negative** (−6…−16% clock buys latency those kernels never touch); positive only for cache-bound segments. Portfolio arithmetic must carry the clock term.
- **Cheapest falsifier (2 h):** clock-normalized E2f probe on 7700X vs 7800X3D — X3D must be ≥1.0× on serial kernels or the tax is mispriced; cache-bound arm confirms +10–20%.

### D4S2-2 — L2-in-3D was quantified 20 years ago and left at simulation: −21.5% cache latency, ~12% IPC from caches alone [SIMULATED/ACADEMIC — prototype class]
- **Staged by:** d4-semi2. **Label:** [SIMULATED, 2005-era wire models]; discounted band [MODEL]. **Tier:** T2 anchor (missing expected-gain anchor for the L2 lane).
- **Mechanism:** SRAM arrays are wire-limited; a 2-tier split halves the longest bank perimeter and bitline/sense-amp span. Black et al. (ICCD 2004, Intel/CMU): 3D floorplan **eliminates ~25% of pipeline stages** → +15% perf at −15% power (−34% power at +8% via voltage scaling).
- **Evidence:** Puttaswamy & Loh, ICCD 2005: stacked caches cut cache latency **21.5%**, energy 30.9%; caches-only 3D ≈ **+12% IPC**. Today's coarser hybrid pitch shaves the band to **1.05–1.10×** [MODEL].
- **Single-core:** fully (single-core floorplanning studies). L2 latency sits directly on dependent-load paths — compounds with the E9' thesis.
- **Cheapest falsifier (1 day):** CPI-model reprice of L2 access with the D4S-02 hybrid-bond crossing; if L2 misses are <5% of our kernels' stall time, workload-bounded — log and move on.

### D4S2-3 — Intel Clearwater Forest: Foveros-class cache stacking with the stack INVERTED (SRAM below, logic above) — 5× L3, zero public latency data [SPEC-stage]
- **Staged by:** d4-semi2. **Label:** [VENDOR spec (capacity) / latency UNPRICED]. **Tier:** taxonomy/falsifiable prediction.
- **Mechanism:** AMD stacks SRAM *above* logic (the hot, voltage-capped top tier — D4S2-01's frequency tax); Intel stacks SRAM *below* the bond. The top-tier position is the plausible cause of the 1.1–1.25 V cap; base-die SRAM removes it in principle — the missing link between "shipped 3D cache costs latency+frequency" and "hybrid bonding is latency-neutral."
- **Evidence:** Intel white paper 2024 + Tech Tour 2025: 18A compute dies hybrid-bonded at 9 µm pitch over an Intel-3 base die carrying L3+mesh; up to **576 MB L3 (5× prior gen)**. No ns-level crossing or cache-access latency published.
- **Single-core:** compliant (capacity — and possibly latency — per-core; 5× L3 is per-socket, flagged).
- **Band:** capacity 5× [VENDOR]; latency **do not book anything** until a Chips-and-Cheese-class measurement exists.
- **Cheapest falsifier (½ day, post-launch):** L3-latency pointer chase (single-cycle permutation) on Clearwater Forest vs Granite Rapids at normalized clock; penalty ≤ +5% with no V-F cap supports "latency-neutral"; >+10% falsifies.

### D4S2-4 — Backside power delivery is measured FREQUENCY headroom, not just "IR-drop relief": +6% (Intel test chip), +8–10% (TSMC A16) [MEASURED, test-chip/vendor]
- **Staged by:** d4-semi2. **Label:** [MEASURED, test chip + vendor iso-power claims]. **Tier:** enabler constant (amends compendium T2's "~5%").
- **Mechanism:** two channels: (a) *droop headroom* — a single boosting core produces the worst di/dt transient; front-side grid + package inductance force conservative Vmin guardbands that clamp boost clocks; a backside grid with near-zero rail inductance converts guardband into boost frequency (the same channel that gave Bow +40%, D4S-03); (b) *metal release* — the entire top metal stack becomes signal routing: lower-RC paths for wire-limited serial chains.
- **Evidence:** Intel PowerVia (Blue Sky Creek, Hot Chips 2022): **+6% frequency**, IR drop 142 mV (18.9%) → 31 mV (4.1%), droop >30% better; TSMC A16 SPR (VLSI 2026, production Q4'26): **+8–10% speed at iso-power** or −15–20% power at iso-speed, +8–10% density; imec DTCO study: 7× IR-drop reduction, ~6% system-level frequency.
- **Single-core:** fully — and *disproportionately* single-core-favorable (lone-core droop is the binding case).
- **Band:** **1.06–1.10× frequency** at fixed power; a one-time node-generation gain that moves the frequency wall's achievable clock without removing the wall.
- **Cheapest falsifier:** none for direction (independent anchors); price = take 6% off the frequency-wall model's achieved-clock term and re-run the portfolio.

### D4S2-5 — Cold CMOS (77 K): +50% speed at iso-power, >70% "single-thread prioritized", and −4× DRAM latency — the strongest fixed-process physical lever found [MEASURED, device/test-chip + prototype]
- **Staged by:** d4-semi2. **Label:** [MEASURED, device/test-chip (imec VLSI'20; 4 K prototype lines)] + [MEASURED, lab] (DRAM) + [MODEL] for sustained-system bands. **Tier:** T1-conditional physical lever; upgrades compendium vol2 Y3 from SPECULATIVE.
- **Mechanism:** steeper subthreshold swing, higher mobility, lower Cu interconnect resistance — device *and* wiring levers; the heat sink absorbs orders of magnitude more flux, so both terms of the thermal wall move. Attacks the campaign's binding latency directly: raw serial DRAM latency drops ~4× at 77 K, and batch recovery scales with latency (14.8× at 110 ns/hop) — the DRAM term compounds with the batch lever (separate stages).
- **Evidence:** Beckers et al. (imec), VLSI 2020: **~+50% speed at constant power / −73% power at constant speed; >70% speed boost when single-thread prioritized**; Delft 4.2 K CMOS lines; GaTech MEMSYS 2017: **DRAM latency −4× at 77 K**; CryoGuard (ISCA 2021): near-free refresh with a required controller fix; cryo-SRAM margin asymmetries (FDSOI recovery +25%/+12%).
- **Single-core:** fully — no parallelism in the mechanism; cooling one core is cheaper than a die. DRAM-in-cryostat is a system property, not a second processor.
- **Band:** records ~2× over the air-cooled wall (9.1–9.2 GHz LN2/He) — not sustained; sustained-workload estimate **1.3–1.8×** [MODEL]; memory ≥2× realistically [MODEL]. The only lever here a single person can partially demonstrate this year on consumer silicon.
- **Cheapest falsifier (1 weekend):** E2f probe + hash join on a consumer LN2 rig at 77 K sustained vs 4 GHz air, pinned per D8 rules; sustained clock gain <1.15× or DRAM latency <−2× ⇒ MODEL band collapses to records-only.

### D4S2-6 — In-silicon microfluidic cooling: 3× heat removal, 65% lower temp rise — capacity lever, frequency effect SPECULATIVE [MEASURED prototype]
- **Staged by:** d4-semi2. **Label:** [MEASURED, prototype (GPU test silicon)] / frequency [SPECULATIVE]. **Tier:** capacity/efficiency.
- **Mechanism:** microchannels etched into the backside of the die (Microsoft + Corintis/Corning, Sept 2025), AI-directed to hotspots — removes the external package's thermal resistance; a single boosting core's localized hotspot is exactly what manifolded steering can serve and fixed cold plates cannot.
- **Evidence:** up to **3× better heat removal** than cold plates, up to **65% lower peak temperature rise**.
- **Single-core:** mechanism pure; demonstration vehicle GPU (nothing in the physics needs parallelism — flagged).
- **Band:** sustained-boost frequency **1.05–1.15×** [SPECULATIVE] — the perf/W knee (a voltage/efficiency property) is not moved; the part just sits closer to it longer.
- **Cheapest falsifier (1 day, when hardware exists):** same die, cold plate vs microfluidic at fixed ambient; sustained single-core boost gain <3% ⇒ capacity/efficiency-only.

---

## Division 5 (wave 2) — d5-compiler2: automation gaps — the executed falsifier, e-graph enablers, and three negative results

Lane context: sibling d5-compiler1 owns the PreFix-successor pass design (D5C-1);
this worker executes phase-4's falsifier, catalogs the search-substrate
enablers, and closes three lanes with measured negatives.

### D5C2-1 — F-D5-1 pre-falsifier EXECUTED: no shipped compiler pass performs the batched-dependent-load transform [MEASURED]
- **Staged by:** d5-compiler2. **Label:** [MEASURED, this session, on the replicated e2f harness; sinks verified (262628); Apple clang 21, arm64, single thread]. **Tier:** evidence-update to phase4-D4 (BatchedDependentLoad) + supplement to D5C-1.
- **Mechanism/result:** the phase-4 designed falsifier, run: naive chained probe under `-O2` / `-O3` / `-O3 + unroll-and-jam` / `-O3 + pipeliner` / both flags — best existing-pass config recovers **≈6% of the manual 1.70× batch gap** (vs the 50% kill threshold and the <10% prediction). Root cause: the loop's carried dependence is a **load→address recurrence** (`e = nxt[e]`) that no shipped pass restructures. Manual transform and CSR composition reproduced (1.70× / 4.6× this session; campaign band 4.11–4.2×).
- **Verdict:** the phase-4 "gap is real" hypothesis **survives its falsifier**. Gain if the gap is closed: 1.2–1.7× on pointer-chase apps [MODEL]; ~1.1–1.25× representative — the only single-pass candidate in this report plausibly clearing 1.2×.
- **Single-core:** pure ILP/MLP. **Caveats:** Apple `-mllvm` pipeline ≠ upstream LLVM 23; session variance high (IQR ~8–15%, the D8 E/P confound) but the 69-vs-41 ms separation is far outside it.
- **Cheapest falsifier:** HeapSiteSplit P1 (D5C-1's own, still staged as specified) — this result bounds only the *compiler-side* claim.

### D5C2-2 — ROVER + Sketch-Guided Equality Saturation: the verification-certificate pattern for the batching search space [ACADEMIC]
- **Staged by:** d5-compiler2. **Label:** [ACADEMIC (peer-reviewed); CPU transfer SPECULATIVE]. **Tier:** enabler.
- **Mechanism:** ROVER (Imperial/Intel, TCAD 2024): e-graph rewriting over RTL datapaths with ILP extraction and a **machine-checkable proof obligation per extraction** (up to 63% area reduction); Sketch-Guided eqsat (PLDI 2023): sketches filter the e-graph so eqsat scales to long rewrite sequences — the scaling trick the batching search space needs (enumerate batched/unrolled/pipelined variants as rewrites; the manual E2f transform is the sketch).
- **Novelty:** neither appears in phase4/phase5 DBs (f8a has the Hydra/Minotaur/Iago/SuperCoder line and the MLIR eqsat dialects, not this). Also recorded: the mission's "PLDI'23 ROVER for DNN/TensorIR" pointer resolves to no such paper — it was this RTL line.
- **Single-core:** yes (compile-time machinery). **Band:** 0× direct; de-risks D5C2-1's pass. **Cheapest falsifier (1 day):** encode the E2f batch16/stage-loop variants as sketches in egglog and check extraction selects the measured-best variant.

### D5C2-3 — eggcc / effectful e-graphs (OOPSLA'25): the phase-4 "empty quadrant" verdict is VOID [ACADEMIC]
- **Staged by:** d5-compiler2. **Label:** [ACADEMIC, peer-reviewed]. **Tier:** enabler (amends phase4 Discovery-5).
- **Mechanism:** programs lifted to **RVSDG** (region/value-state dependency graphs) where memory/order are explicit *values*; equality saturation runs over effectful code **including loop rules**; extraction replaced by a "statewalk DP" (up to **520× faster** than ILP extraction), code comparable to LLVM's.
- **Consequence:** the campaign's highest-leverage compiler mechanism (batched-dependent-load staging) is precisely an *effectful-rewrite* problem; the phase-4 quadrant was empty because the representational substrate didn't exist until 2025 — what remains empty is *nobody has encoded memory-recurrence restructuring rules*.
- **Single-core:** yes. **Band:** 0× direct; enables D5C2-1's 1.2–1.7×. **Cheapest falsifier (1–2 days):** lift `probe_chain`'s inner loop to RVSDG in eggcc's framework, write the stage-loop rewrite, check the extractor finds the batch16 form; if the rewrite can't be stated, the enabler dies and the pass stays hand-written.

### D5C2-4 — Polyhedral compilation on irregular code: the domain wall is real and measured — NEGATIVE for this campaign [ACADEMIC, negative-leaning]
- **Staged by:** d5-compiler2. **Label:** [ACADEMIC, standard + verified abstracts]; PolyJIT number upper-bound-flavored (primary unreachable). **Tier:** negative.
- **Mechanism/verdict:** Polly/Pluto/CHiLL require SCoPs (affine bounds + accesses); pointer chasing and dependent-load recurrences are non-affine by construction — no affine schedule can express "next = *next". The best extension line (Zhao, Kruse & Cohen, CC 2018 + thesis) reaches *data-dependent trip counts*, NOT *data-dependent addresses* — the campaign's frontier stays outside the model. PolyJIT's 2.07× is baseline-unverified. Campaign anchor: phase5 X1 already showed -O3 gives nothing on the CSR scan, exactly polyhedral's output zone.
- **Band:** 1.0–1.1× end-to-end [MODEL]. Do not spend campaign budget; parallelization output out of scope.
- **Cheapest falsifier (½ day):** run Polygeist→Polly on the W2 kernels; prediction: zero SCoPs in `probe_chain`-class loops, <5% suite-wide. Nonzero detection falsifies.

### D5C2-5 — PGO+LTO measured gaps on real apps: the AutoFDO ceiling confirmed from six independent fleets [MEASURED, production — corroboration]
- **Staged by:** d5-compiler2. **Label:** [MEASURED, vendor/community, single-thread-relevant components]. **Tier:** corroboration of phase4's AutoFDO entry (do not double-count).
- **Evidence:** Chromium M85 (up to +10% page loads; Speedometer 2.0 +11.4%/+7.7%); PostgreSQL+ClickBench (scan queries +10–17%; **AutoFDO ~nothing without LBR/BRS** — a counter-datapoint on sampling-PGO hardware dependence); Go 1.21+ (2–14% CPU); Linux kernel sampling-PGO (~5–10%); LLVM WPD+ThinLTO (+0.4–0.6%).
- **Reading:** the PGO+LTO class on real apps is **1.05–1.15×**, tails to ~1.2× on database scans — the >1.2× hope must come from passes *consuming* the profile differently (D5C2-1, D5C2-7), not the layout/inlining class.
- **Cheapest falsifier:** none needed (the campaign's own standard: cap PGO-class at +10% net of baseline).

### D5C2-6 — Whole-program devirtualization: rates are HIGH (59%/53%), end-to-end gain is ≤1.5% — killed as a lever, kept as an oracle [MEASURED, mixed grade]
- **Staged by:** d5-compiler2. **Label:** [MEASURED, primary GCC instrumentation dumps + production commit data]. **Tier:** negative + enabler.
- **Evidence:** Hubička's GCC FDO-devirt writeup (2014, raw `-fdump-ipa-profile` dumps from a Firefox/libxul training run): of 29,162 indirect calls trained, **59.07% have a single common target; 53.48% produced speculations**; statically, of 109,280 polymorphic calls: **0 fully devirtualized, 3,184 speculatively, 85,942 cold** — profile-driven speculation is where the 53% comes from. But end-to-end: **LLVM WPD + ThinLTO = +0.4–0.6%** on large-scale services.
- **Why rate ≠ gain:** an indirect call costs ~1–2 cycles over direct on modern OoO; the real win would need the inlining/unswitching cascade, capped by the same cost machinery PGO already uses.
- **Single-core:** yes. **Band:** 0.5–1.5% end-to-end. Value: the rates are an **oracle for how much monomorphic structure hides in "polymorphic" code** — input to BatchedDependentLoad's guard synthesis and ODeSSy's guard cloning.
- **Cheapest falsifier (1 day):** virtual-heavy kernel (interpreter-style dispatch) with `-fprofile-instr-use` devirt + strict-vtable-pointers; <2% ⇒ kill final (predicted).

### D5C2-7 — Profile-guided STRUCTURE-layout automation: Hundt et al. (PLDI 2006) is the missing field-granularity ancestor — dead 20 years, re-derivable on memprof [ACADEMIC]
- **Staged by:** d5-compiler2. **Label:** [ACADEMIC, full text read; GCC removal PROVEN from docs]. **Tier:** T2 (T1 on hot-struct kernels).
- **Mechanism:** the field-level automation layer (struct splitting, peeling, field reordering, dead-field removal — profile-driven, in a production compiler) exists as *one published generation*: Hundt, Mannarswamy & Chakrabarti (HP Labs), PLDI 2006: measured **−1.5% to +78.2%** per benchmark (179.art +78.2%, moldyn +21.8–30.9%, 181.mcf +16.7–17.3%); legality analysis blocks many types; the *advisory* tool recovered wins the automatic transform couldn't legally take (+40% developer-applied split). The line died with HP's compiler; GCC's `-fipa-struct-reorg` never went LTO-compatible; **no LLVM successor exists** — while the enabling infrastructure (memprof callstack profiles + post-link rewriting) now does. Same "died before profiles were good" pattern as poolalloc (D5C-1's note) — this is the *field-layout* twin.
- **Campaign fit:** the field layer decides whether the hot working set crosses the L2 boundary the 1.45× (now D1-amended) interaction coefficient is about; a `FieldHotSplit` pass (memprof consumer → split/peel/reorder) makes the layout law default-on. Composes with HeapSiteSplit (object level vs field level — different mechanisms, near-additive until the same bottleneck saturates).
- **Single-core:** yes (pure cache-line economics). **Band:** 3–10% suite-average, 20–70% on hot-struct kernels [MODEL, anchored on Hundt's band + the PreFix class].
- **Cheapest falsifier (2 days):** hand-apply Hundt transforms on a fat-node W2-class kernel (interpreter object graph/trie) vs EV-1 harness; then check memprof + clang-reorder-fields recover ≥half automatically. <3% on all three kernels ⇒ field layer already harvested by object-level tools.

---

## Division 6 (wave 2) — d6-algo2: algorithmic classes absent from every catalogue

Lane context: no wave-1 report existed for Division 6 (the f9a chem-lane
failure left it open). All ten entries passed a ≥2× end-to-end bar and a
full deconfliction sweep; D6b-10's FSST half merges into D7b-4.

### D6b-1 — Preprocessed distance-query family: Contraction Hierarchies / CRP / Hub Labeling — the preprocess↔query amortization axis [MEASURED, production]
- **Staged by:** d6-algo2. **Label:** [MEASURED, production + peer-reviewed]; all headline query numbers single-core. **Tier:** T1 (query-heavy segments).
- **Mechanism:** split "answer many point-to-point distance queries on a fixed graph" into one-time preprocessing (node contraction + shortcut arcs, or 2-hop labels per vertex) and queries that are bidirectional upward searches or hub-list intersections — bit-exact distances. The third species of graph speedup after representation and layout; the census never asked the preprocess↔amortization axis.
- **Evidence:** CH: <0.1 ms vs multi-second Dijkstra on continental networks (**>10⁴×**), shipped in OSRM since 2012 (Geisberger/Sanders lineage); Hub Labeling/PLL: **>10⁶× vs Dijkstra** on road networks, ~10²–10⁴× on social graphs (Abraham et al. MSR TR-2010; arXiv:1304.4661; Storandt ISAAC 2022).
- **Single-core:** queries fully; preprocessing is parallelizable but single-core forms exist (minutes-to-hours, one time) — book only query-side ratios.
- **Band:** 10⁴–10⁶× (road scale) / 10²–10⁴× (social) on query-heavy segments; not a suite multiplier.
- **Cheapest falsifier (1 day):** bidirectional Dijkstra + CH on a 10⁶-node road graph (DIMACS) vs serial Dijkstra, exact-output sink; kill if <100×.

### D6b-2 — Bit-parallel multi-source graph traversal (SWAR-BFS): 64 frontiers per machine word [MEASURED, engineering-grade + ACADEMIC]
- **Staged by:** d6-algo2. **Label:** [MEASURED, engineering-grade, bit-identical outputs] + [ACADEMIC]; thread-parallel headline numbers NOT booked. **Tier:** T1 (enumeration/centrality/closure segments).
- **Mechanism:** pack one source's frontier per bit of a 64-bit word; one per-node operation advances 64 searches (AND with adjacency bitset); same trick gives bitset Warshall at O(V³/64). Phase4's SWAR class (parsing) generalized to graph frontiers — a mechanism no DB entry states for graphs; orthogonal to GraphBLAS and direction-optimizing BFS.
- **Evidence:** 6× less CPU time for closeness centrality in production PRs (ursa #422/#482; pg_warren #48); ALENEX 2025 Cluster-BFS: the bit-level component alone ≈ **20×** (its 500–1119× headline needs threads — excluded).
- **Single-core:** fully (the ~20× term is one core, one instruction stream).
- **Band:** 10–20× on multi-source/centrality/closure segments; composes with CSR (different bottleneck).
- **Cheapest falsifier (½ day):** 64-source batched BFS vs 64 sequential runs on the campaign's traversal kernel, Sattolo-safe graph, identical visited-sets as sink; kill if <3×.

### D6b-3 — Vectorized branchless partitioning/selection: vqsort-class sorting [MEASURED, vendor + peer-reviewed]
- **Staged by:** d6-algo2. **Label:** [MEASURED, vendor + peer-reviewed (ACM JEA 2023)]. **Tier:** T1 (sort-heavy segments).
- **Mechanism:** SIMD partition — compare a full vector against the pivot, compress-store matches to both sides (`vpcompressb`-class): a branchless partition with zero mispredicts and ~width× fewer compare operations; quicksort recursion + sorting-network base case. Branch elimination by *data-movement substitution* — distinct from predication and ODeSSy's check-deletion.
- **Evidence:** Google vqsort (2022): ~**10× vs std::sort on AVX-512**; Blacher, Giesen, Kuehne, "Vectorized and performance-portable Quicksort" (arXiv:2205.05982 / ACM JEA 2023), portable to ARM.
- **Single-core:** fully. **Band:** 5–10× (AVX-512) / 2–4× (AVX-2) vs std::sort on sort segments; exact-same output.
- **Cheapest falsifier (½ day):** sort 10⁷ int64 + 10⁷ uint16 keys single-thread vs std::sort, identical sinks; kill if <2× on AVX-512.

### D6b-4 — Eytzinger-layout branch-free search with prefetch: batched binary search [MEASURED, academic, widely replicated]
- **Staged by:** d6-algo2. **Label:** [MEASURED, academic, widely replicated]. **Tier:** T1/T2 (search-bound segments).
- **Mechanism:** store the sorted array implicit-heap-style (Eytzinger) so a search reads cache lines in BFS order of the search path; issue k-ahead prefetches from already-known branch outcomes; eliminate the data-dependent branch (arithmetic index update). Distinct from learned lookup (predicts positions) and FAST B-trees (node-structured) — Eytzinger is the flat-array design point that *beats* B-tree layouts head-to-head.
- **Evidence:** Khuong & Morin, "Array Layouts for Comparison-Based Searching," ACM JEA 2019 (arXiv:1509.05053): fastest layout/search combination for large n; **~2–3× vs classic binary search out-of-cache**.
- **Single-core:** fully; composes with batched probing (k queries through one prefetched path).
- **Band:** 2–3× out-of-L2; ~1.0–1.2× in-cache (the ρ-trap warns: the out-of-cache numbers are the honest ones — layout effects are real, self-caching probe sequences are not).
- **Cheapest falsifier (½ day):** 10⁸-element sorted array, lower_bound vs Eytzinger+prefetch, out-of-L2, EV-1 paired; kill if <1.3×.

### D6b-5 — Invariant-divisor arithmetic: fastmod/libdivide/Montgomery — the reciprocal-domain transform [MEASURED, blog-grade, widely replicated]
- **Staged by:** d6-algo2. **Label:** [MEASURED, blog-grade + widely replicated; Montgomery ACADEMIC-standard]. **Tier:** T1 (div/mod-heavy segments).
- **Mechanism:** for a divisor fixed across a batch, precompute one magic multiplier; per element, multiply-high + shift replaces the multi-cycle `div` whose latency no scheduler can hide across a dependency chain; zero branches. Montgomery form generalizes to modular rings (crypto, NTT, big-int). The FFT-adjacent transform idea applied to integer division — re-express arithmetic in a domain where the expensive op becomes multiplies.
- **Evidence:** Lemire–Kurz–Rupp fastmod (2019): ~2×+ over compiler-emulated division and libdivide on Skylake-class; caveat: Cannonlake+ hardware dividers shrink the margin (generation-dependent). libdivide in production.
- **Single-core:** fully. **Band:** 2–5× (older dividers) / 1.1–1.5× (recent cores) on mod/div-heavy segments; never suite-wide.
- **Cheapest falsifier (hours):** mod-partition kernel A/B at fixed divisor, PMU div-stall counters; kill if div-stall cycles <5% of the kernel.

### D6b-6 — CRC/checksum via carry-less-multiply folding: the realization gap behind compendium row E3 [MEASURED, production]
- **Staged by:** d6-algo2. **Label:** [MEASURED, production (zlib-ng/zlib PRs), independent benchmarks]. **Tier:** T1/T3 (checksum-bound segments).
- **Mechanism:** CRC-32 = polynomial remainder over GF(2); `PCLMULQDQ`/`pmull` folds 64-byte blocks into the running CRC (Barrett final reduction) — a table-lookup+carry-chain loop becomes ~2 CLMULs per 16 bytes, fully pipelined. Same GF(2)-transform gives erasure coding (ISA-L) and GHASH.
- **Evidence:** ~8 bytes/cycle on Skylake-class vs ~1–1.5 for slicing-by-8 tables; 12→30→61→81 GB/s (portable→CLMUL→AVX2→AVX512) in independent 2024–25 benchmarks; shipped in zlib-ng/zlib #1366 — legacy zlib byte-tables still leave **2.5–8×** on the table (a drop-in library swap = T3-adjacent).
- **Single-core:** fully. **Band:** 2.5–8× on checksum-bound segments (baseline-dependent).
- **Cheapest falsifier (hours):** benchmark the campaign build with table CRC vs CLMUL-folded CRC at 1 MiB/4 KiB buffers, identical CRC outputs; kill if the segment isn't checksum-bound.

### D6b-7 — Xor / Binary Fuse filters: the 2020–24 measured upgrade of the catalogued Bloom row [MEASURED, peer-reviewed]
- **Staged by:** d6-algo2. **Label:** [MEASURED, peer-reviewed (ACM JEA 2020/2023)]. **Tier:** component-level (free swap where Bloom exists).
- **Mechanism:** invertible-hash fingerprint filter: n keys → one fingerprint per key, XOR-distributed into slots; a query checks 3 fingerprint loads branchlessly. Binary Fuse (2022) constructs via a peeling solve so storage lands within **~13% of the information-theoretic lower bound** (vs 44% Bloom overhead, 23% Xor). Distinct from zone maps (ordering pruning vs membership) — disjoint mechanisms that compose, then re-measure.
- **Evidence:** Graf & Lemire: Xor filters **~1.5–2× faster lookups than Bloom at 40% less space**; Binary Fuse: within 13% of the bound, construction >2× faster than Xor, query speed maintained.
- **Single-core:** fully (the two campaign channels: fewer cache lines per query + footprint→cache-residency).
- **Band:** 1.5–2× on membership-check segments + footprint −30–45%; ≥2× end-to-end only in filter-dominated workloads.
- **Cheapest falsifier (hours):** drop-in replace a Bloom gate in a campaign kernel; kill if <1.2× segment gain and no footprint effect.

### D6b-8 — Hyperscan-class SIMD automata matching: shufti/truffle sieves + hybrid NFA/DFA [MEASURED, production + peer-reviewed]
- **Staged by:** d6-algo2. **Label:** [MEASURED, production + peer-reviewed (NSDI'19)]. **Tier:** T1 (multi-pattern-scan segments). **Cross-ref:** the FPGA regex wins (D12a-03) are the fabric-side twin; Hyperscan is the *CPU-side champion* they were measured against — the CPU lane was never logged.
- **Mechanism:** two-layer transform: (1) SIMD character-class sieves (shufti/truffle) disqualify most stream positions with one shuffle/compare before any automaton step; (2) survivors reach an NFA/DFA engineered so transitions fit a few cache lines; literal/automaton decomposition amortizes across thousands of patterns.
- **Evidence:** Intel Hyperscan, NSDI 2019 (Wang et al.): **>10 Gbps single core, thousands of patterns** vs few-hundred-Mbps traditional engines (10–100× class).
- **Single-core:** fully (per-core streaming throughput).
- **Band:** 10–100× vs conventional regex engines on scan segments; T2 only if the suite gains a scan segment (coverage-hole flag: string matching is a top-tier real-world kernel class absent from the census).
- **Cheapest falsifier (½ day):** 1 GB log scan, PCRE vs Hyperscan, identical match sets as sink; kill if the segment isn't scan-bound.

### D6b-9 — Sparse k-clique enumeration via degeneracy orientation + recursion [ACADEMIC→MEASURED, in-paper]
- **Staged by:** d6-algo2. **Label:** [ACADEMIC→MEASURED, in-paper]; core paper 2018 (WWW) — anchored as a 2020+ practical wave the census never screened. **Tier:** T1 (motif/counting segments).
- **Mechanism:** orient the graph by degeneracy order, recurse on induced subgraphs with effective-degeneracy-bounded lists — lists stay tiny on power-law graphs; each clique visited once, exactly (output-identical to naive/pivot enumeration). The *explicit* counterpart of the catalogued ZDD/symbolic enumeration (phase4 D5).
- **Evidence:** Danisch, Balalau, Sozio, "Listing k-cliques in Sparse Real-World Graphs" (WWW 2018; hal-02085353): single-threaded version ~**an order of magnitude faster** than prior SOTA on real graphs.
- **Single-core:** fully (the sequential version already wins).
- **Band:** 5–20× vs prior enumerators on clique/motif-counting segments (graph-dependent).
- **Cheapest falsifier (1 day):** k=3,4 on a campaign-scale graph vs pivot-based baseline, identical output lists; kill if <2×.

### D6b-10 → **merged into D7b-4** (FSST); ALP half deconflicted-out
- **Staged by:** d6-algo2. **Disposition:** the string-codec half (FSST) is merged with d7-data2's E4 into D7b-4 below (same mechanism, two sources). The float-codec half (ALP, SIGMOD 2024) is **already catalogued** in `phase3/lane_compressed_execution.md` (audited there: ~10× kernel-only vs uncompressed scan, Parquet adoption) — deconflicted out, see Appendix A (wave-2). The merged entry keeps both workers' falsifier suggestions.

---

## Division 7 (wave 2) — d7-data2: learned indexes, range filters, interpolation search, FSST, adaptive-BST negative

Lane context: Swiss/F14, Iceberg, rank/select wave, Elias-Fano, ART, Maple
Tree, FAST B-trees, Qd-tree, BitWeaving/ALP all catalogued (phase3/phase5) —
not re-logged. E4 absorbs d6-algo2's FSST entry.

### D7b-1 — SuRF / Proteus: range-capable succinct filters — the filter lane's ordered-workload member [MEASURED, third-party]
- **Staged by:** d7-data2. **Label:** [MEASURED, third-party (RocksDB), SIGMOD'18/SIGMOD'22 + TODS'20; primary PDFs]. **Tier:** T1 (range-heavy selective scans).
- **Mechanism:** Bloom answers only membership; SuRF is a fast succinct trie (LOUDS-dense/ sparse) that also answers *range* predicates and range counts at Bloom-comparable size; Proteus is a self-designing range filter composing interpolative-model + trie/bloom layers to hit a target FPR on the observed distribution; Rosetta (VLDB'22) is the MLM-backed sibling.
- **Evidence:** SuRF in RocksDB: up to **5× faster closed-range queries** at Bloom-equal size (point-FPR slightly higher — fixable with bits/key); Proteus: **up to 5.3× end-to-end over SuRF/Rosetta** on its claimed regime.
- **Single-core:** fully (per-lookup/per-scan filter probe); composes with zone maps by construction (block-granularity vs key-granularity pruning — distinct bottlenecks).
- **Band:** 1.5–5× on range-heavy selective scans; ~1.0× where the workload is uniform-hash point lookups (Bloom is right there).
- **Cheapest falsifier (1–2 days):** SuRF/Proteus above the E2f zone-map layer on a range segment; predicted ≥1.5× on selective ranges; if Bloom-equal-bits matches it on points AND zone maps capture >80% of the range win, close as duplicate of phase4-D6.

### D7b-2 — The learned-index 2022–2025 negative-result wave: the phase-3 rebuttal completed, with one live residual (PGM++ ≤2.31×) [MEASURED, third-party]
- **Staged by:** d7-data2. **Label:** [MEASURED, third-party studies 1–3; ACADEMIC for PGM++]. **Tier:** negative/completion (removes a phantom gain, pins the surviving band).
- **Evidence:** (1) Li et al., PVLDB 16(8) 2023: no learned index beats traditional indexes across all datasets; **fail on string keys**; dataset-dependence is the headline. (2) "Are Updatable Learned Indexes Ready?" (PVLDB 2022): throughput **collapses at write ratio >50%**; PGM's insert advantage is its LSM-style delta store, not learning; LIPP costs 4–5× ALEX's memory. (3) SIGMOD 2023 disk-resident audit: advantages shrink further off DRAM. Residual: PGM++ family (PVLDB 18(9), 2025) — **up to 2.31×** on distribution-stable regimes, owned by phase4-D5's error-bounded class; lineage completion: RadixSpline (VLDB 2019).
- **Single-core:** fully (the whole wave is single-core lookup economics).
- **Band:** none new — the DB-side check is one line: any portfolio entry carrying a learned-lookup multiplier >2.31× is deleted.
- **Cheapest falsifier:** none needed beyond the three studies (already performed). Patent note inside the entry: Microsoft/Google learned-index patents exist, no perf content evaluated.

### D7b-3 — SIP/TIP interpolation search: the model-based lookup that beat the B-tree *before* learned indexes [MEASURED, primary PDF]
- **Staged by:** d7-data2. **Label:** [MEASURED, SIGMOD 2019 primary PDF; Lemire variant practitioner-graded]. **Tier:** T1 (uniform-key in-memory search).
- **Mechanism:** interpolate the key's expected position (one-step linear model) instead of the middle; SIP adds guard steps (worst case O(log n)); TIP interleaves tree + interpolation probes; a sampling meta-algorithm switches interpolation/binary per dataset/hardware. Pre-neural ancestor of learned indexes with a *cleaner* evidence story: no training, no distribution commitment, in-array (no pointer chasing — satisfies the phase5-D10 layout-beats-prefetch ranking rule by construction).
- **Evidence:** Van Sandt, Chronis, Patel, SIGMOD 2019 (DOI 10.1145/3299869.3300075): beats branchless binary search *and* B-tree-class on uniform keys; Lemire's SIMD quaternary variant (2026) beats branchless binary search in its narrow regime.
- **Single-core:** fully. **Band:** 1.2–2× on uniform/ near-uniform keys; ~1.0× on skew (guards neutralize it); string keys: worse (same failure mode as E2). Suite-level <1.2×.
- **Cheapest falsifier (hours):** E2f probe, SIP on uniform + Sattolo-safe Zipf keys; predicted ≥1.5× uniform, ≤1.1× skew; <1.05× uniform ⇒ the B-tree already captures the locality, entry dies.

### D7b-4 — FSST: compression-first computation for *strings* — the compressed-execution audit's missing column type [MEASURED; merged entry: d7-data2 E4 + d6-algo2-10]
- **Staged by:** d7-data2 (primary) + d6-algo2 (merged-with). **Label:** [MEASURED, PVLDB 13(12) 2020 + production adoption]. **Tier:** T1 (string-scan segments).
- **Mechanism:** static symbol table (1–2-byte symbols → 8-bit codes) learned per block from the strings themselves; compresses 2–3×; **random access to any string without block decode**; decode ~1–3 cycles/byte ≈ **1–3 GB/s single core** (SIMD only helps compression side). FSST+ (2023) tunes for similarity search. Inherits the phase-5 D4 carve-out: FSST is *decompress-in-loop* (decode IS the scan), so the measured batch × compression = 1.007 neutrality for BDI-class decode-then-use does NOT automatically apply — must be re-measured, not assumed either way (the merged entry carries both workers' falsifier).
- **Evidence:** PVLDB 13(12) p2649; production in DuckDB (string dictionary hybrid), Akumuli, Kùzu; DuckDB scan measurements 10–21% single-thread (modest E2E — the headline is decode rate).
- **Single-core:** fully. **Band:** 1.2–2.5× end-to-end on string-scan workloads [MODEL from decode numbers + the footprint channel]; ratio claims (2–3× compression) [MEASURED].
- **Cheapest falsifier (1 day):** E2f key/value column as FSST-compressed storage, decode in the probing loop, in- vs out-of-cache: predicted ≥1.3× out-of-cache; <1.05× ⇒ space-only lever (band collapses to footprint).

### D7b-5 — Learned Sort: the index-as-distribution-oracle trick, measured against the RIGHT baseline [MEASURED]
- **Staged by:** d7-data2. **Label:** [MEASURED, SIGMOD 2020]. **Tier:** T1 (large integer-key sorts).
- **Mechanism:** a sampled RMI approximates the input's CDF; the sort scatters elements near their predicted final position, then insertion-sort fix-up. The RMI is a *per-input* distribution oracle (rebuilt each run, seconds) — evading the phase-3 learned-lookup rebuttal (no distribution commitment to fail). Same shape as D7b-3, in sorting.
- **Evidence:** "The Case for a Learned Sorting Algorithm," SIGMOD 2020: **1.49× over highly-optimized sequential radix sort** (1B items, single thread) — the honest baseline; 3.38×/5.54× over std::sort/Timsort are baseline-embedded (cite the radix number only).
- **Single-core:** fully. **Band:** 1.3–1.6× vs radix on 10⁸+-element integer keys; negligible suite-wide; max() against other sort legs.
- **Cheapest falsifier (1–2 days):** sort 2²⁷–2³⁰ 64-bit keys, learned sort vs tuned radix (ρ-trap-safe inputs); predicted 1.4–1.6×; <1.1× on our silicon ⇒ baseline-embedded, close.

### D7b-6 — NEGATIVE RESULT: adaptive pointer BSTs (tango/multi-splay/zip/zip-zip/splay) — the working-set lane never converted theory into wall-clock [MEASURED, third-party]
- **Staged by:** d7-data2. **Label:** [MEASURED, third-party comparison; ACADEMIC for zip-lineage; MODEL for the extrapolation]. **Tier:** negative (lane closure).
- **Evidence:** Tango trees (FOCS 2004) and multi-splay trees are O(log log n)-competitive with the offline working-set optimum; zip trees/zip-zip trees (TALG 2019 / Algorithmica 2026) are space-lean treap isomorphs. But the 2024 experimental comparison (arXiv:2405.18825): multi-splay beats tango ~5×, **and plain splay beats multi-splay ~30×** — the preferred-path machinery costs constant factors that dwarf the asymptotic win at any realistic n. Zip-tree depth is parity-with-treap — wins are space/metadata, not wall-clock. All are pointer-chasing structures: under the phase5-D10 Chilimbi rule, none beats a layout-fixed array/B-tree at single-core scope, and no measured publication claims one.
- **Single-core:** yes — which is the lane's problem: its only documented single-core wins are space and skew robustness.
- **Band:** 1.0× wall-clock vs tuned array/B-tree index; space up to ~2× node-size reduction (zip-zip metadata — already-owned footprint channel).
- **Cheapest falsifier (1 day, only if disputed):** Sattolo-safe skewed working set, zip-zip vs ART vs sorted-array+SIP (D7b-3); predicted zip-zip loses at every scale; a surprise >1.3× win upgrades the lane instantly.

### D7b-7 — Cache-oblivious layout, the measured carve-out completion + the T3 emulation path [MEASURED + MODEL]
- **Staged by:** d7-data2. **Label:** [MEASURED (SODA 2002 study); SPECULATIVE (streaming-B-tree scan claims); MODEL (T3 path)]. **Tier:** extension to the phase4-D5 "cache-oblivious: mixed, dropped" verdict (phase5 D10 already added Yotov SPAA'07 — not re-logged).
- **Evidence:** Brodal, Fagerberg, Jacob (SODA 2002): van Emde Boas-layout trees **beat standard B-trees but lose to tuned cache-aware trees** — measured on real hardware, matching Yotov. Bender et al.'s cache-oblivious streaming B-trees (SPAA 2007) claim up to ~an order of magnitude range-scan wins — [SPECULATIVE], baseline-embedded, audit before any credit.
- **The residue worth logging:** CO structures need no tuning constants, so on legacy binaries (T3) a DBT-as-optimizer can *emulate* CO layout (van Emde Boas re-layout of hot pointer structures) without the hardware constants cache-conscious layouts require — the only single-core-relevant residue of a lane otherwise correctly dropped.
- **Single-core:** yes throughout. **Band:** 1.0–1.5× vs standard B-tree (measured), ≤1.0× vs tuned cache-aware (measured); T3-emulation path unmeasured [MODEL].
- **Cheapest falsifier (2–3 days):** E2f probe, hand-veb-layout the B-tree node pool: predicted ≥1.2× over naive, ≤1.0× over FAST-class; if CO ≥ FAST-class, phase5-D7's "optimized B-tree IS FAST-class" claim needs a correction note.

---

## Division 8 (wave 2) — d8-os2: kernel/syscall engineering beyond the wave-1 promotion lane

Lane context: wave-1's D8-OS-1..7 (promotion policies, THP policy space,
pkeys, walk-share audit) own the translation-tax core; this worker covers
syscall/I-O paths, warmup, and OS-mode composition. OS2-2 below merged into
the existing D8-OS-2 (same mechanism, second source). Honest ceiling unchanged:
OS tax ~1–2% for steady-state compute kernels; the deltas are setup/TLB line
items, I/O segment, warmup, and confound removal.

### D8-OS2-1 — XRP: in-kernel storage functions with eBPF — the third syscall-elimination mechanism [ACADEMIC, MEASURED in-paper]
- **Staged by:** d8-os2. **Label:** [ACADEMIC, in-paper MEASURED, peer-reviewed OSDI'22, open source]. **Tier:** T1 (storage-resident, I/O-shaped segments).
- **Mechanism:** a user-registered eBPF hook executes *inside the NVMe driver's completion path*: an index lookup (B+tree internal-node reads) chains back into the driver without returning to userspace or re-entering block/VFS/syscall — the kernel stack itself nearly doubles NVMe latency at µs device times. Not boundary removal (library OS) nor submission batching (io_uring): **move the loop body into the kernel.**
- **Evidence:** Zhong et al., OSDI 2022: **up to 2.5× throughput / −49% latency** on small-read index workloads.
- **Single-core:** compliant (hook runs in the hot core's softirq/IRQ context; pin IRQs — flagged). **Band:** 1.3–2.5× on the I/O segment; ~0 in-cache compute; doesn't move the 10× endgame.
- **Cheapest falsifier (1 day):** single-threaded B+tree-point-lookup-over-NVMe three ways — read() loop / io_uring single-issuer / XRP — EV-1 paired + Welch, sink-verified bytes; kill if XRP <1.1× over io_uring.

### D8-OS2-2 → **merged into existing D8-OS-2** (mTHP + arm64 contpte)
- **Staged by:** d8-os2. **Disposition:** same mechanism as wave-1's D8-OS-2 (mTHP 16K–1M folios, contpte 64K TLB reach, LWN 954094/955575/974826, LPC 2024) — merged as a second source, no double-counting. D8-OS-2's entry is extended in place with: (a) the sysfs per-size enable knob (`hugepage-XXkb/enabled`, opt-in); (b) kernel-build gains "up to ~10%" (largest on high-core ARM64 rigs — the single-thread share is the transferable part, single-thread numbers [MODEL] until re-measured); (c) memory ±1–2%. The per-worker falsifier is identical to D8-OS-1/2's half-day rig run (hash-join, 2–8 GB heap, {4K, mTHP 64K, THP 2M}, dTLB counters).

### D8-OS2-3 — The THP dark side: khugepaged stalls and synchronous compaction as a hidden single-thread tax [MEASURED, practitioner-grade + ACADEMIC anchor]
- **Staged by:** d8-os2. **Label:** [MEASURED, practitioner/blog-grade for p99 numbers; ACADEMIC for the mechanism (Panwar et al., ASPLOS 2018 — the d8-os1 Appendix-B "re-check the PDF" item, here anchored as mechanism, not as numbers)]. **Tier:** de-rating/guardrail (cross-linked to D8-OS-4).
- **Mechanism:** THP=always makes every anonymous fault attempt a 2 MiB allocation; on failure it can run **synchronous memory compaction in the faulting process's context** (ms-class stalls), and the khugepaged scanner runs on the same cores holding locks. Practitioner measurements across DB stacks report p99 regressions with THP-on and **up to ~60% p99 reduction from THP=never** in worst cases; counters `compact_stall`, `thp_fault_alloc`, `thp_collapse_alloc` expose it.
- **Significance:** the DB logged huge pages only as a win (compendium C6) until D8-OS-4 (CBMM) and this entry — the *anti-lever* is uncatalogued; without it, every D8-OS-1/2/3 measurement on a fragmented host is flattered. Complements D8-OS-4 (which prices promotion economics; this prices the tail tax on the hot thread).
- **Single-core:** total (the stalls execute on the hot core). **Band:** 0 direct (preventive); removes ms-class stalls and a 1–30% tail tax.
- **Cheapest falsifier (1 hour):** E2f probe, 4 GB heap, THP {always, madvise, never}, `compact_stall` deltas, paired A/B; stall-free under `always` on our rig ⇒ demote to T3/legacy concern.

### D8-OS2-4 — MADV_POPULATE_READ/WRITE + the large-heap first-touch budget [MEASURED, LKML] + [MODEL] arithmetic
- **Staged by:** d8-os2. **Label:** [MEASURED, kernel-mailing-list grade] for the flags; [MODEL] for the budget. **Tier:** evidence-update to the catalogued page-fault-avoidance line (compendium: "pre-faulting, MAP_POPULATE" — predates these flags, no numbers).
- **Mechanism/evidence:** MADV_POPULATE_READ/WRITE (Linux 5.14, Hildenbrand/Red Hat) prefault a range with fault-batching inside the kernel: **~2.5× faster than MAP_POPULATE / manual touching** (0.064 vs 0.159/0.167 ms per 2 MiB anonymous mapping).
- **The budget arithmetic [MODEL]:** a 100 GB heap first-touched at 4 KiB ≈ 25 M faults × ~1 µs ≈ **25 s of pure fault tax**; at 2 MiB THP ~50 k faults ≈ 50 ms; POPULATE+THP amortizes to ~3 s. Any single-thread T1 workload with a large heap pays one of these — the cost model had no line item.
- **Single-core:** total (single-threaded prefault). **Band:** removes up to tens of seconds of setup tax on large heaps; steady-state ~0.
- **Cheapest falsifier (1 hour):** allocate+touch a 64 GB heap via {manual, MAP_POPULATE, MADV_POPULATE_WRITE} × {4K, THP}; verify the 2.5× and the /proc/vmstat fault counts.

### D8-OS2-5 — VMFUNC/EPTP switching: a 134-cycle system-call-class transition [MEASURED mechanism; SPECULATIVE as OS feature]
- **Staged by:** d8-os2. **Label:** [MEASURED, transition cost] / [SPECULATIVE, OS-feature design — no shipping kernel does this]. **Tier:** T2 niche.
- **Mechanism:** Intel VMFUNC(0) EPTP switching changes the active EPT from ring 3 in **~122–134 cycles** (i7-6700K: 134 cyc EPTP switch vs 301 cyc VM exit; LKML KVM measurement ~122 cyc) — vs the catalogued 700–1,400-cycle syscall with KPTI-era mitigations. An OS could map a read-only "kernel-lite" EPT (vDSO-like fast paths, per-thread stats pages) behind a VMFUNC and turn a class of syscalls into 134-cycle user-mode calls with a hypervisor-enforced boundary. Lineage: Dune (OSDI'12), SkyBridge (EuroSys'19).
- **Significance:** the vDSO pattern is catalogued; EPT-switch-as-syscall with a measured cycle price is not. Adjacent to F2-05.4 (library OS) but no substrate swap — the kernel stays.
- **Single-core:** compliant (pure transition-cost reduction; requires VT-x + hypervisor, or a kernel change on bare metal — flagged). **Band:** syscall-share-bounded: <1–2% for compute kernels (per the catalogued OS-tax verdict), 10–30% on syscall-heavy segments.
- **Cheapest falsifier (1 day):** KVM host, toy EPT-switch pair, ring-3 round trips vs `getppid`±mitigations, EV-1; kill if the saving <3× per transition.

### D8-OS2-6 — UINTR (user interrupts): kernel-free notifications, with a purity flag [MEASURED]
- **Staged by:** d8-os2. **Label:** [MEASURED, peer-reviewed SIGMETRICS/POMACS'25 + LWN 871113]. **Tier:** T2 niche (purity-flagged).
- **Mechanism/evidence:** Intel UINTR (Ice Lake+) delivers interrupts to user-mode handlers without kernel mediation: **~9× faster than eventfd, ~16× faster than signals, up to 6× faster than sigprocmask-class calls** for notification-shaped transitions.
- **Purity flag:** the headline use is cross-thread notification (multi-core by definition). The single-thread use is narrow: timer-armed user interrupts replacing sleep/poll/futex-wait in single-thread event loops. Do not book into portfolio math.
- **Band:** up to the syscall-tax share of event-loop wait paths (<2%); ~0 for compute kernels.
- **Cheapest falsifier (½ day):** single-thread timer loop, `clock_nanosleep` vs UINTR timer wake on Ice Lake+, EV-1 paired.

### D8-OS2-7 — Warmup-tax elimination for tiered runtimes: checkpoint/restore, code caches, AOT caches [MEASURED, vendor/production]
- **Staged by:** d8-os2. **Label:** [MEASURED, vendor/production-grade; startup numbers, not steady-state]. **Tier:** T1 (short-lived runs), T3-adjacent.
- **Mechanism:** the catalogued tier-ladder floors (phase5 F2a §3) price *steady-state*; the **warmup tax** (interpreted-tier execution + compile cycles stolen from the measured core) was never priced as *removable*. Four measured eliminations: **CRaC/OpenJDK checkpoint-restore** (53 ms vs 4,352 ms cold start; AWS SnapStart up to ~10× faster Java startup); **JEP 483 AOT cache** (Java 24 / Leyden: 42% faster startup, PetClinic 4.486→2.604 s); **V8 code cache** (20–40% parse/compile reduction, ~80% hit rate); GraalVM PGO native images (the catalogued ceiling side).
- **Significance:** warmup is the one managed-runtime cost that is *removable* rather than amortizable — and it matters exactly for short-lived single-thread workloads (CLI, per-request fork/exec, CI jobs, batch-of-many-small-runs). The tier ladder prices the floor; this entry prices the door.
- **Single-core:** compliant — the tax is inherently single-core (JIT compile threads steal the measured core); caches need a training run (amortized elsewhere, fine).
- **Band:** 2–10× on the warmup segment for short-lived runs; steady-state ~0.
- **Cheapest falsifier (1 hour):** JVM microbench: cold start vs warmed steady-state vs CRaC-restored, EV-1; verify the warmup share of total runtime exceeds 30% before crediting the class.

### D8-OS2-8 — The single-hot-thread OS mode: the composed isolation policy [MODEL over MEASURED parts]
- **Staged by:** d8-os2. **Label:** parts [MEASURED], composition [MODEL]. **Tier:** T2 composition (confound-removal entry).
- **Mechanism:** what an OS could change *today, config-only*, for one hot thread: (1) `nohz_full`+`isolcpus`+`rcu_nocbs`+IRQ steering — on-core interference from 11.5 ms-class interruptions down to 2.5–15 µs; the timer tick is ~0.57 µs and most ticks are sub-µs (folklore overstates it); a ~1 Hz residual tick is irreducible. (2) Mitigation posture: syscall-heavy single-thread workloads carry **5–30%** overhead (KPTI worst; PCID/hardware-fixed ≈5%); `mitigations=off` recovers 15–30% on those segments. (3) Intel RDT/CAT LLC-way partitioning — measured **incomplete** (shared data, bandwidth side effects; RTNS'22) and near-worthless on an idle core: negative-leaning sub-entry, co-tenanted deployments only. (4) Pinning (catalogued F2-05.5) as precondition.
- **Purity flag:** `nohz_full` needs ≥1 housekeeping core — the *measured thread* stays single-threaded; state as "one hot thread, OS-supported by a background core."
- **Band:** +1–3% on an idle dedicated machine; +15–30% on syscall-heavy segments with mitigations off; latency-tail (not mean) improvements of 2–3 orders under load. Composes with everything (touches no measured bottleneck).
- **Cheapest falsifier (½ day):** E2f probe under {default, full isolation, isolation+mitigations=off} on Linux x86, paired A/B, EV-2 decomposition.

### D8-OS2-9 — FUSE over io_uring (Linux 6.14): per-core shared-memory rings for user-space filesystems [MEASURED, kernel]
- **Staged by:** d8-os2. **Label:** [MEASURED, kernel-tree + LWN 997400/1004358]. **Tier:** T1 niche.
- **Mechanism/evidence:** replaces the FUSE /dev/fuse context-switch+copy channel with per-CPU shared-memory request/response rings: **2.42× single-job direct-I/O read throughput** (2.83× at 2 jobs), ~50% latency reduction at depth.
- **Single-core:** partial — single-job numbers exist; the daemon may want its own core (flagged); on one CPU the win shrinks toward the context-switch-elimination share.
- **Band:** 1.2–2.4× on FUSE-backed segments only (network FS, custom FS).
- **Cheapest falsifier (½ day):** FUSE passthrough FS, /dev/fuse loop vs 6.14 fuse-over-io_uring, single job, EV-1.

### D8-OS2-10 — io_uring passthrough (IORING_OP_URING_CMD): bypassing VFS+block for NVMe [MEASURED, blog-grade rigor]
- **Staged by:** d8-os2. **Label:** [MEASURED, blog/vendor-grade — weakest evidence class in this division]. **Tier:** extension to phase5 F2-05.3 (same submission machinery, deeper bypass).
- **Mechanism/evidence:** raw NVMe command submission through io_uring passthrough bypasses VFS and the block layer; reported **~20% throughput gains** / reduced per-I/O CPU cost and sub-10 µs single-thread read latencies in DBMS-class setups. The arXiv DBMS paper behind F2-05.3 discusses but does not headline passthrough numbers.
- **Single-core:** compliant (single submitter). **Band:** I/O-segment only.
- **Cheapest falsifier (1 day):** fio `io_uring_cmd` vs `io_uring` engine, 4 KiB random reads, single job, QD1/QD8; kill if <5% at QD1.

---

## Division 9 (wave 2) — d9-hist2: graveyard sweep 2 — Multiflow, LISP machines, HEP/MTA arithmetic, trace processors

Lane context: iAPX 432 / tagged memory, Tera MTA-as-machine, HEP full/empty
bits, Monsoon, VLIW/EPIC-class — all catalogued; d9-hist1's entries untouched.
One cross-wave merge: D9H2-5 merges into D2E-1 (same paper).

### D9H2-1 — Multiflow TRACE: the measured capture rate of a static scheduler — 41.6% of peak, the graveyard's HIGHEST — extends D9H-0 [MEASURED, in-paper]
- **Staged by:** d9-hist2. **Label:** [MEASURED, in-paper (SIGMETRICS/PDID-era 1991 performance analysis) + vendor/spec sources]. **Tier:** calibration (extends D9H-0).
- **Mechanism:** TRACE 7/300 issues 7 ops/cycle (TRACE series at 7/14/28 peak); the compiler ran trace scheduling + speculation + compensation code across basic-block boundaries.
- **Evidence:** sustained average **~5.8 ops/cycle on integer scientific code = 41.6% of the 14-op peak** — exceeding the sustained IPC of essentially every shipping OoO CPU on similar code today; TRACE/28 sustained >50 ops in flight on compute kernels.
- **What it changes:** a *fifth* calibration point for the capture debate, and it **splits D9H-0's regime**: the ~20% historical mode is for *spatial/dataflow mapping*; *temporal static scheduling on regular loops* measured **40%+**. Any E3.1 mapper-capture estimate must split the two regimes. Death causes decomposed: binary incompatibility (relaxed — recompilation is normal, DBT exists), code-size blowup (relaxed — modern caches), market squeeze (not mechanism), static-vs-OoA-absorption (**still binding** — the triad stands).
- **Single-core:** fully (VLIW is one instruction stream).
- **Band:** 0× new as a machine; the surviving form (trace scheduling inside the T3 DBT optimizer) gains a measured ceiling anchor — consider naming trace scheduling explicitly as the T3 pass.
- **Cheapest falsifier (½ day):** `llvm-mca` (or an MIR trace-scheduling pass) on E2f hash-join/BFS kernels at a synthetic 7-wide model; if a modern static scheduler can't reach ≥30% of peak on irregular branchy kernels (Multiflow's number is regular loops), the 41.6% anchor is regime-locked and the T3 plan down-prices.

### D9H2-2 — Convex / Alliant: market deaths, mechanism survivals — closing the minisuper question [ACADEMIC/MEASURED, minor — null entries]
- **Staged by:** d9-hist2. **Label:** [ACADEMIC, Wikipedia/DeadSuper + LANL benchmark reports]. **Tier:** closure/null.
- **Mechanism/evidence:** Convex C-series (1983–95): auto-vectorizing Fortran compiler was the actual product; died between Cray above and RISC workstations below. Alliant FX/8 (1985): CE ≈ 11.75 MFLOPS scalar / 23.5 vector; 69.3 MFLOPS LINPACK 1000×1000 across 8 CEs; vector loops concurrent with scalar code [MEASURED, LANL].
- **Ruling:** SC-REJECTED as machines. Two honest extractions: (1) "concurrent scalar+vector within one pipeline" *is* what every modern core does — the mechanism shipped and was absorbed; (2) their vector-compiler DNA is the ancestor of the catalogued auto-vectorization baseline — no double-counting. Nothing mechanism-level that no longer applies: the graveyard's null-entry class, logged to close the lane.
- **Band:** 0×. **Cheapest falsifier:** none (closure entry).

### D9H2-3 — Horizontal threading as single-context latency tolerance: the 1/N arithmetic dead end, with calibration numbers [MEASURED, pipeline specs]
- **Staged by:** d9-hist2. **Label:** [ACADEMIC, published pipeline depths and specs]. **Tier:** calibration/negative.
- **Mechanism:** interleaving tolerates latency by *fixed-rate rotation*: every context gets 1/N of issue slots. Denelcor HEP (8-stage): a single process ran at **1.25 MIPS of a 10 MIPS machine (1/8 of peak)**; Tera MTA (21-stage): one stream issues **1 instruction per 21 cycles**, ≥21 streams needed even with zero memory references. For the campaign's ~110 ns/hop (≈330 cycles at 3 GHz), latency hiding by interleaving would need **~330 streams** — it cannot serve one context *by construction*. The only single-context substitutes are the OoO window and explicit batching — exactly the measured batch lever (14.8×).
- **Significance:** unifies HEP (N=8) and MTA (N=21) as one measured law — *interleaving is latency tolerance with an architecturally fixed per-context tax of N* — so no future worker re-derives "add lightweight threads to hide latency" (two measured refutations; the compliant alternative is already owned).
- **Single-core:** the entry IS the compliance ruling. **Band:** 0× new; calibration for the batch lever's demand model.
- **Cheapest falsifier:** none (arithmetic + published pipeline depths).

### D9H2-4 — LISP machines → the hardware GC barrier lineage: a twice-proven single-core mechanism managed runtimes lost to silicon economics, not physics [VENDOR + ACADEMIC]
- **Staged by:** d9-hist2. **Label:** [VENDOR (Azul, InfoQ GC-in-detail) + ACADEMIC (Moon LFP'84; Pauseless GC VEB'05; RIT 2025 survey)]; the reclaim-band is [MODEL]. **Tier:** T2 enabling (managed runtimes only).
- **Mechanism:** LISP machines (Symbolics 3600/Lambda/Ivory, LMI, TI Explorer) ran type checks *and* GC support (forwarding pointers, read/write barriers, ephemeral GC) in microcode. The shipping descendant nobody logged: **Azul Vega** (2005–2010) implemented a hardware **Loaded Value Barrier** — one fused check-and-fixup instruction per reference load — enabling the pauseless C4 collector at **<1% mutator overhead**. On commodity x86 the same logical barrier became a software sequence: **~5–10% CPU (ZGC)**, more for Brooks-pointer designs.
- **Why it earns a slot:** answers the assignment's "LISP machines — revival case for managed runtimes?" with a sharper claim than the catalogued tagged-memory story (phase4 D1): the *barrier* channel. The catalogued managed-runtime floor names "GC pauses + write barriers" as tax item #1 of the 2–10× pointer-chasing gap; here is proof the load-barrier slice was bought down to <1% **twice**, and the modern critical-path objection is disproven by the catalogued MTE data (tag-class checks are affordable when checked in parallel — arXiv:2601.11786). A fused LVB is an MTE-shaped ISA feature, not a custom chip.
- **Single-core:** fully (the barrier executes on the one core's load path; GC concurrency is irrelevant to the measured barrier cost).
- **Band:** 1.05–1.15× on managed pointer-chasing kernels, 1.0× elsewhere [MODEL]; named, twice-proven slice of the catalogued 2–10× managed gap.
- **Cheapest falsifier (2 h, on the M3):** write the software LVB sequence around the E2f pointer-chase kernel; <3% ⇒ no hardware room either; 5–10% ⇒ the <1% hardware claim has a real reclaimable delta and the entry graduates.

### D9H2-5 → **merged into existing D2E-1** (Trace Processors; adds the control-independence sub-mechanism)
- **Staged by:** d9-hist2. **Disposition:** same paper (Rotenberg et al., MICRO 1999 / UW-Madison PhD 1999) as wave-1's D2E-1 — merged as a second source. **D2E-1 is extended in place** with: (a) the full proposal (trace rows = local scheduled window partitions with local register handling; per-trace prediction; data prefetch along the trace's address stream; predicted 3–6 IPC [SIMULATED, weak baseline]); (b) the **uncatalogued sub-mechanism**: "Control Independence in Trace Processors" (MICRO'99) — reconvergent control-flow paths share execution; a mispredict squashes only the divergent prefix, post-reconvergence independent code keeps running; the same author's later Control-Flow Decoupling (MICRO'12, catalogued) is this idea's descendant, minus data-reconvergence; (c) the overlap ruling vs CRIB (window-*partitioning* lever, not entry-ordering) and CFP (decouples wakeup from entry AND adds trace-granular dispatch relief + cross-mispredict reuse) — price *after* CFP-class effects, not on top; (d) the falsifier: PMU decomposition of mispredict cost into squashed-before vs squashed-after reconvergence on BFS/hash-join (EV-2); <5% of mispredict cycles post-reconvergence ⇒ closes as negative. Honest modern band: 1.1–1.3× [MODEL], CFP-class.

### D9H2-6 — Superspeculation (Lipasti 1997): the exclusion reconfirmed with a ceiling datum [ACADEMIC → EXCLUSION-RECONFIRMED]
- **Staged by:** d9-hist2. **Label:** [ACADEMIC; excluded-class reconfirmation]. **Tier:** negative/exclusion.
- **Mechanism/finding:** the dissertation + "Approaching 10 IPC via Superspeculation" (IEEE Computer 1997) predicted **9 IPC harmonic mean (up to 19)** by composing value prediction, memory-dependence speculation, and dependence relaxation. Never built; Lipasti's own later value-locality work undercut the premise.
- **Datum:** the never-built composition claimed ~9 IPC in 1997; **25+ years of shipping silicon deliver ~4–6 IPC on comparable code** — the exclusion was right, and the claim/realized gap (~0.5) joins the realized/claimed ledger, below even the 20% mode (never reached 20% capture).
- **Purpose:** do not let any future worker re-derive "predict dependences away" without this citation.
- **Cheapest falsifier:** none (exclusion reconfirmation).

---

## Division 10 (wave 2) — d10-xdom2: GPU/DSP/HPC/ML-systems transfers to one core

Lane context: generic software pipelines (L5), blocking (A2), Cimple, batch
decoupling + saturation laws, dual-path branches, event-driven sim — all
catalogued; cross-links below, no re-logging. Warp specialization is ruled
out as a negative entry (D10B-4).

### D10B-1 — The modulo-scheduling machine finally landed on general-purpose cores (AArch64 MachinePipeliner upstream, 2024) — infrastructure for dependency-breaking transforms [PROVEN-shipped / ACADEMIC]
- **Staged by:** d10-xdom2. **Label:** [PROVEN-shipped (LLVM upstream) + ACADEMIC, in-paper numbers]. **Tier:** T2 standalone; substrate for phase4-D4.
- **Mechanism:** Iterative Modulo Scheduling (Rau, MICRO'94 — II-exact kernel schedule, rotating registers, explicit prologue/epilogue; the algorithm behind every serious DSP/VLIW compiler) — LLVM's target-independent `MachinePipeliner` (swing modulo scheduling) shipped enabled only for Hexagon/PowerPC; **AArch64 support merged upstream (PR #79589, late 2023/early 2024, Fujitsu/Linaro)**. Phase-4 d4 noted the pass as "dormant on x86"; the new fact: it is no longer dormant — it is upstream, target-independent, maintained: the prologue/epilogue/rotating-register infrastructure the BatchedDependentLoad pass would otherwise hand-build.
- **Evidence:** authors' evaluation: **5 llvm-test-suite tests >5% on Neoverse V1**.
- **Single-core:** fully (one instruction stream).
- **Band:** standalone on an OoO core ~1–3% suite-level; >5% on loops the window couldn't overlap (in-order/small-window regimes historically pay 2–4× [ACADEMIC, VLIW DSP]); as *substrate* for the batch pass: unpriced.
- **Cheapest falsifier (½–1 day):** upstream LLVM + AArch64 pipelining on the W2 probe kernels; prediction to falsify: "modulo scheduling adds nothing beyond -O2 on pointer-chase loops but >5% on at least one stream/compute loop."

### D10B-2 — BLIS/Goto *packing*: a layout transform class of its own (copy-to-packed-buffer + TLB co-sizing + packed base-case casting), never catalogued outside matmul [MEASURED (matmul) / SPECULATIVE transfer]
- **Staged by:** d10-xdom2. **Label:** [MEASURED, matmul domain] / transfer [SPECULATIVE]. **Tier:** T1/T2 (reuse-rich segments).
- **Mechanism:** the BLAS lineage separates compute from layout with an explicit **packing step**: copy sub-panels into contiguous padded buffers sized so all simultaneously-live operands fit in the TLB together (Goto & van de Geijn, TOMS 2005: mc/kc bounded by total TLB reach); BLIS (TOMS 2015) casts every special case into one packed base case served by one microkernel. Extensions: SpeedSparse (packed semi-structured sparsity, ~50% fewer loads at 50% sparsity); BLIS-style partitioning beating Apple Accelerate up to 1.23× on M1-AMX GEMM; BLASFEO (small-matrix regime).
- **Novelty:** compendium A2 catalogs *blocking* (in-place tiling), not (a) packing as explicit copy-then-compute, (b) the TLB co-sizing rule, (c) the base-case casting, (d) packing on sparse/irregular operands. Packing is *runtime* layout (amortized over reuse) vs static layout (SoA/PreFix) — a distinct design point; distinct bottleneck from PreFix (access order vs allocation order).
- **Single-core:** fully (per-core transform; all cited numbers single-core).
- **Band (transfer hypothesis):** 1.1–1.5× on reuse-rich non-matmul segments [SPECULATIVE]; **sharp boundary: at one-pass use, packing strictly loses** (the pack costs a pass).
- **Cheapest falsifier (1 day):** pack-the-build-side variant in `hashjoin_variants.c` vs the already-contiguous build; prediction to falsify: "packing adds ≤5% on top of static layout in this regime" — true ⇒ negative annotation, subsumed here.

### D10B-3 — "Occupancy" is a CPU-cache design rule: S independent streams × footprint ≤ cache capacity, co-tuned with MLP — the closed-form knob policy for batch decoupling [ACADEMIC anchor + MEASURED components]
- **Staged by:** d10-xdom2. **Label:** [ACADEMIC (primary anchor, multithreaded-eval caveat); MEASURED campaign components]. **Tier:** T1/T2 tuning rule.
- **Mechanism:** GPU occupancy tuning's CPU analogue: choose S (independent streams/coroutines/batched chains) and B (batch size) subject to **S · footprint(item, B) ≤ L2 capacity** while S·B·(loads in flight) saturates MSHR/MLP. Too few streams: latency unhidden; too many/too big: the working set spills and the win inverts — the mechanism behind the campaign's own batch-benefits-peak-then-decay sweeps.
- **Evidence:** Tang et al., "Co-optimizing Memory-Level Parallelism and Cache-Level Parallelism," PACT 2019: MLP-first +11.31%, MLP+CLP balanced **+17.32%** over an LLC-miss-minimized baseline [caveat: 12 *multithreaded* applications — single-core transfer plausible, not replicated]; Cimple (catalogued) supplies the single-thread MLP evidence; the campaign's own batch sweeps supply the measured single-core half.
- **Significance:** the DB had the ingredients (batch decoupling, Cimple, saturation law) but never the *unified predictive rule* — it converts the E2f/E2d sweep into a closed-form 2-D knob policy.
- **Single-core:** fully (S streams on ONE core are software-interleaved, not threads).
- **Band:** ~5–20% recovered on batched kernels near the cache boundary; nothing far from it [MODEL + MEASURED components].
- **Cheapest falsifier (½ day):** (S, B) grid sweep on `hashjoin_variants.c`; the optimum should lie on the S·footprint ≈ L2 line — if it sits well inside, the capacity constraint is wrong.

### D10B-4 — Warp specification → boundary RULING: no uncatalogued single-core content [ACADEMIC, ruling]
- **Staged by:** d10-xdom2. **Label:** [ACADEMIC, ruling]. **Tier:** negative/boundary.
- **Mechanism:** warp specialization (Singe, PPoPP'14; revived by FlashAttention-3 and Tawa 2024–25) assigns producer/stage/compute/epilogue roles to different warps. Piece-by-piece single-core reduction: producer/consumer split → catalogued decoupled access-execute + the measured E2f batch (collapses); staging → the catalogued cp.async-class ISA gap (collapses); epilogue → BLIS packing epilogue (D10B-2, collapses); per-role private state → needs multiple concurrent contexts = SMT (excluded) or TLP (impure).
- **Verdict:** the GPU name for a bundle the campaign already owns, plus one genuinely multicore piece. Logged to close the assigned question and record *why*.
- **Cheapest falsifier of the ruling:** the E2f role-rotated pipeline configuration is already measured (1.35–1.6× = the ceiling, priced).

### D10B-5 — Software versioned alias speculation (HLS speculative loop pipelining, transposed to software) [ACADEMIC source; SPECULATIVE CPU instantiation]
- **Staged by:** d10-xdom2. **Label:** [ACADEMIC (HLS lineage 2020–25, actively published)] / [SPECULATIVE, CPU instantiation — never published as such]. **Tier:** T1/T2 niche.
- **Mechanism:** in HLS, loop-carried *memory* dependences of unknown aliasing block pipelining; the fix (Vanderbauwhede group, Glasgow; Szafarczyk et al., FPT 2023; arXiv:2311.08198): **assume alias-freedom, schedule at the minimal initiation interval, verify at runtime, recover on violation** — speculation on *independence*, not values. Software transposition on one core: interleave two iterations' memory ops with an explicit version/alias check (sequence-lock style) and redo on failure. On big OoO cores this overlaps hardware memory disambiguation — the niche is the *beyond-window* regime (in-order cores, dependence distances past the window — the campaign's serial-chain regime).
- **Single-core:** pure (one thread). **Band:** 1.1–1.3× on alias-ambiguous streaming loops; ~1.0× on true-dependence (pointer-chase) loops [SPECULATIVE]. Also ruled here: the "compute both outcomes" flavor reduces to the catalogued dual-path/wish-branch family — closed.
- **Cheapest falsifier (1 day):** hand-write the versioned pipelined form of an alias-ambiguous hash-join probe loop + a pointer-chase control; prediction: ≥10% ambiguous, ≤3% chase.

### D10B-6 — Wavefront Alignment (WFA) + the anti-diagonal wavefront: the DP-recurrence representation switch — 200–300× measured, single-core [MEASURED, third-party, published]
- **Staged by:** d10-xdom2. **Label:** [MEASURED, single-core, third-party, published (Bioinformatics 2021)]. **Tier:** T1 (alignment/gapped-matching segments).
- **Mechanism:** two siblings from bioinformatics: (1) **WFA** exploits the sparsity of the furthest-reaching-point set per DP diagonal — computes only the O(s) points actually reachable (s = alignment score) instead of the O(m·n) grid; exact output, not approximate. (2) Anti-diagonal wavefront SIMD (Huang; Farrar lineage; Edlib/Parasail): reindex the DP matrix by anti-diagonal so the within-diagonal recurrence is data-parallel — a *layout* fix, not an exponent fix.
- **Evidence:** Marco-Sola et al., Bioinformatics 37(4) 2021 (ISMB 2020): **200–300× vs full DP, 20–40× vs adaptive-banded DP** on HiSeq reads; 28–200× and 6–7× on long noisy ONT reads; WFA-Adapt adds ~1.6×. WFA2-lib is open source.
- **Significance:** the DB prices representation switches (X2, event-driven, GraphBLAS/CSR) but has **no DP-recurrence entry at all** (grep-verified) — this is the missing class ("sparse-recurrence recasting of DP"); generalizes to diff/patch alignment, 3-way merge, regex/gapped-search in log processing wherever divergence is low relative to length. The divergence-crossover is a second measured instance of the D10-05 activity-crossover shape.
- **Single-core:** fully (all headline numbers single-core CPU).
- **Band:** 20–300× on the alignment segment [MEASURED vs the field's own strong baselines]; degrades to length-proportional at high divergence (banded DP wins there).
- **Cheapest falsifier (½ day):** WFA2-lib vs Parasail (striped SIMD) on the campaign rig at matched error rates, single core, exact-output equivalence; <5× vs banded ⇒ transfer band inflated.

---

## Division 11 (wave 2) — d11-auto2: the classical search lineage — measured ceilings per search space

Lane context: the LLM/RL branch is d11-auto1's (AlphaDev/AlphaEvolve/Presage/
FunSearch and the two-regime law — not re-logged); f11a's MLGO/cost-model/
autotuning entries — not re-logged. This worker prices the *classical* search
space layer by layer, and the result independently re-derives the two-regime
law from pre-2023 data: **heuristic/parameter space caps at 1.05–1.23× (D11B-6);
representation/formula/schedule space reaches 1.5–4× over vendor-tuned code
(D11B-1..5)** — the pipeline that beats human tuning must search the second
space with measured runtime as the final judge.

### D11B-1 — SPIRAL: search over the formula space beats vendor hand-tuned libraries ~2× (up to 4×), scalar [MEASURED]
- **Staged by:** d11-auto2. **Label:** [MEASURED, Proc. IEEE 93(2) 2005 + primary PDFs]. **Tier:** T1 (transform-dominated segments).
- **Mechanism:** transforms expressed in a matrix-operator algebra (SPL); SPIRAL *searches the space of recursive factorizations* — algorithm formulas, not heuristic weights — generates code per candidate, measures runtime on the target machine, keeps the winner. The space includes different asymptotic decompositions AND different memory-access shapes of the same O(n log n) transform.
- **Evidence:** generated scalar code ≈ **2× faster than Intel IPP/MKL** on average; up to 2.5× vs MKL (2-D DCT); up to 4× vs IPP (DCT-II); scalar single-thread throughout (~1500 Mflops scalar).
- **Single-core:** full. **Band:** 1.5–4× on transform segments; near-zero elsewhere; X2-class (representation change found by search).
- **Cheapest falsifier (½ day):** FFTW wisdom vs hand-written -O3 on a transform-segment campaign kernel; <20% over hand code ⇒ the representation-search band fails to transfer.

### D11B-2 — FFTW wisdom: the production proof that measured-oracle plan search beats vendor tuning by up to 3× [MEASURED, production]
- **Staged by:** d11-auto2. **Label:** [MEASURED, production, Proc. IEEE 2005]. **Tier:** T1/T2 (FFT-class segments).
- **Mechanism:** "wisdom" = dynamic programming over plan space (decomposition × memory-access pattern) with *measured* execution time as the oracle, cached across runs — exploits hardware-specific non-monotonic behavior no static cost model predicts (exactly why heuristic schedulers fail there).
- **Evidence:** FFTW faster than all public DFT software; documented **"factor of three contrast" vs IBM ESSL** on specific hardware (ESSL = expert vendor-tuned). Sequential plans, single-thread.
- **Single-core:** full. **Band:** 1.0–3× on FFT segments, decaying to 1×; plan choice IS a layout/batch choice — expect saturation-law overlap, not addition.
- **Cheapest falsifier (½ day):** FFTW3 vs hand-rolled -O3 radix-2 (and vs vDSP single-thread) on a campaign kernel under the D8 harness; search ≤ hand code ⇒ log negative.

### D11B-3 — OSKI: automated per-matrix format selection on sparse kernels — the automated twin of X2/CSR [MEASURED]
- **Staged by:** d11-auto2. **Label:** [MEASURED, SciDAC/JOP 2005 + Berkeley primary PDFs]. **Tier:** T1/T2.
- **Mechanism:** at matrix-install time, benchmark alternative sparse storage formats/transformations (CSR vs blocked vs register-blocked, symmetry) and kernel parameters *for the specific matrix and machine*, dispatch the winner. OpenTuner-style search applied to a *data-structure choice* — the automated twin of the campaign's X2 finding (which was human insight).
- **Evidence:** up to **4×** on SpMV vs standard CSR; ~31% of machine peak where standard implementations reach <10%; ~2× in commercial use; honest geomean ~1.3–1.5×.
- **Significance caveat:** saturates against the campaign's own layout lever (same axis as the 5.46× layout×SIMD result) — composition capped.
- **Single-core:** full (sequential SpMV/SpMM/triangular solve). **Band:** 1.2–1.5× geomean, up to ~4× where the default format misses.
- **Cheapest falsifier (1 day):** run the campaign's kernels through a cloned OSKI recipe (format bandit with measured reward); check it rediscovers the manual layout choice and the marginal gain ≈ 0 (an informative null).

### D11B-4 — Orio: annotation-driven empirical tuning — 1.51–2.33× sequential on real sparse kernels [MEASURED, baseline-flagged]
- **Staged by:** d11-auto2. **Label:** [MEASURED, primary PDF; stencil 22× is against a naive reference — excluded]. **Tier:** T1.
- **Mechanism:** annotate a kernel's search space (variants, unroll factors, tile sizes, data-layout transformations) in source; the tool generates, compiles, *measures* every candidate, emits the fastest. The SpMV work included explicit data-structure transformations and temporal-reuse rewrites — representation-level moves again.
- **Evidence:** PETSc SpMV sequential speedups **51–133% (1.51–2.33×)** over the already-optimized reference implementation.
- **Single-core:** full (explicitly sequential). **Band:** 1.2–1.6× on hot loops with layout/structure in the deployable search space; 1× outside.
- **Cheapest falsifier (1 day):** apply the Orio recipe to the W2 kernel variants; predicted: finds nothing beyond the hand-derived composition (saturation law) — or finds an unexplored cell, which would be the interesting outcome.

### D11B-5 — Ansor/Chameleon: surrogate-rank + measure-top-K — the learned cost model is a search ACCELERATOR, not the judge [MEASURED, purity-flagged]
- **Staged by:** d11-auto2. **Label:** [MEASURED, OSDI 2020 / ICLR 2020 primary PDFs; purity flag: GPU/multithreaded baselines in the headline numbers]. **Tier:** T2 (architecture pattern).
- **Mechanism:** sketch schedules, random extension, learned cost model *ranks* candidates, only top-K get real measurement — the surrogate accelerates, the measured oracle decides. Chameleon: adaptive heterogeneous surrogate, **4.45× tuning-time reduction** vs AutoTVM at equal quality.
- **Evidence:** Ansor 1.1–14.2× vs manual libraries and other auto-schedulers (14.2× never quoted in single-core math); honest single-thread CPU band vs well-scheduled human baselines: **1.1–2.6×**.
- **Significance:** f11a catalogued learned cost models and agentic autotuning but not this *architecture* (surrogate-ranks, measurement-decides) — the transferable piece, distinct from everything catalogued.
- **Single-core:** partial-flag (nothing *requires* multicore; SPIRAL/OSKI/Orio/FFTW prove the pattern without learned models). **Band:** 1.1–1.6× vs well-tuned scalar code; larger on regime-transfer (T3).
- **Cheapest falsifier (2 days):** surrogate-rank/measure-top-K over the campaign's 5-lever config space vs pure bandit (f11a's falsifier); if the surrogate never beats pure measured search on final quality, learned cost models are pure accelerators — confirming the two-regime law from a second angle.

### D11B-6 — The measured ceiling of heuristic-space search: 9–23% GA, 12% oracle bound — this layer CANNOT reach 1.5× [MEASURED, three independent sources]
- **Staged by:** d11-auto2. **Label:** [MEASURED, JILP 2005 + CGO 2005 + PACT 2000]. **Tier:** negative-space boundary.
- **Evidence:** (1) Cooper, Schielke, Subramanian, "Compiler Optimization Space Exploration," JILP 7 (2005): GA over pass-sequence + regalloc-heuristic space → **+9% over -O2** (one global choice), **+23%** with per-benchmark specialization. (2) Stephenson & Amarasinghe, CGO 2005: learned unroll prediction +5–9% — and **the perfect oracle is worth only 12%** (SPECfp): the sharpest number here — even an omniscient unroll-picker leaves 12% on the table; learned heuristics cannot exceed their oracle. (3) Kisuki et al., PACT 2000: iterative compilation over tile×unroll — optima are wildly non-monotonic (tile 17/unroll 18), near-best within ~50 measurements.
- **Significance:** five independent systems over 25 years (this + MLGO +1.5% + IRCompass 1.09% + Souper ~2% + stochastic RA ≤5%) fix the heuristic-space band at **1.05–1.23×** — a measured negative: no pipeline searching only this layer reaches 1.5×.
- **Single-core:** full (all sequential). **Band:** 1.05–1.23×.
- **Cheapest falsifier (1 day):** exhaustively enumerate the campaign kernels' unroll×pass-order space; the hand-tuned settings should sit within ~1.1× of the exhaustive optimum — a >1.3× gap upgrades the entry.

### D11B-7 — STOKE's production-kernel number: ~1.6× over EXPERT handwritten assembly on OpenSSL Montgomery multiplication — amends the SW9 frame [MEASURED, caveated]
- **Staged by:** d11-auto2. **Label:** [MEASURED, ASPLOS'13/CACM'16; exact multiplier needs re-verification — the primary texts phrase the result with some variance; the ≥1.5×-class win is well-supported either way]. **Tier:** T1 (short latency-bound kernels).
- **Mechanism:** MCMC search over x86-64 instruction sequences, SMT-equivalence correctness, cost = measured runtime of correctness-candidates. The DB's SW9 frame records STOKE as "5–30% fragments, toy workloads" — the production-kernel magnitude (vs *expert handwritten assembly*) is not in any DB.
- **Significance:** direct evidence that "code humans already tuned" is not a ceiling for instruction-sequence search on **dependency-chain-dominated** kernels — the serial-chain thesis, evidenced by MCMC (complementing d11-auto1's LLM branch, which collapses STOKE's search cost).
- **Single-core:** perfect (scalar x86-64). **Band:** 1.0–1.6× on hot, short, latency-bound loops; ~1.0–1.1× on ordinary code (the SW9 frame holds there).
- **Cheapest falsifier (1 day):** run STOKE (or the catalogued SuperCoder harness) on the campaign's serial-chain kernel at -O3; geomean <5% ⇒ the production band fails to transfer, stays crypto-specific.

### D11B-8 — Souper's production reality check: ~2% runtime at 5–25× compile time — the baseline the catalogued Hydra entry must be read against [MEASURED, negative datapoint]
- **Staged by:** d11-auto2. **Label:** [MEASURED, production experiments in the paper]. **Tier:** baseline anchor.
- **Evidence:** "A Synthesizing Superoptimizer" (arXiv:1711.04422 / STTT): ~**2% average runtime** over -O2/-O3 (sometimes negative: 4.4% smaller but ~2% slower), at 5–25× compile cost — hence the catalogued Hydra amortization entry (OOPSLA'24); this entry supplies its baseline number.
- **Single-core:** full. **Band:** 1.0–1.03× as-is; not a pipeline.
- **Cheapest falsifier:** none beyond the already-staged Hydra/Minotaur falsifiers.

### D11B-9 — Stochastic/evolutionary register allocation: big static wins, small runtime wins — explains MLGO's +1.5% [MEASURED, negative-space boundary]
- **Staged by:** d11-auto2. **Label:** [MEASURED, CGO 2015 + survey arXiv:1409.7628; BitEA demoted to a supporting line (no retrievable numbers)]. **Tier:** negative-space boundary.
- **Evidence:** stochastic RA improves **static spill cost ~40% over Appel–George greedy** and ~5% over other strong approaches, but **runtime gains are modest** (spill-cost models mispredict; later stages interact). Evolutionary RA papers report spill reductions; runtime deltas in the few-percent band. This *explains* MLGO's small number: RA's residual runtime headroom is ~1–5%, not 1.5×.
- **Single-core:** full. **Band:** 1.0–1.05× runtime [MEASURED]. Do not spend campaign effort here.
- **Cheapest falsifier (½ day):** LLVM MLGO regalloc + exhaustive heuristic variants on one kernel; confirm ≤1.05× under D8.

### D11B-10 — Optimal instruction scheduling by ILP: beating the list-scheduler heuristic is worth ≤8% end-to-end [MEASURED]
- **Staged by:** d11-auto2. **Label:** [MEASURED, PLDI 2000]. **Tier:** negative-space boundary.
- **Evidence:** Wilken, Liu, Heffley et al., "Optimal Instruction Scheduling Using Integer Programming," PLDI 2000: on hard traces, 87%/83% of schedulable cases improve — **end-to-end performance improves ≤8%, in ~12% of programs**. Even *optimal* scheduling within the fixed program representation is ≤8% — the third measured boundary (with D11B-6 and D11B-9).
- **Single-core:** full. **Band:** 1.0–1.08× [MEASURED]. **Cheapest falsifier:** none needed; doubles as the exhaustive-optimum sanity check for D11B-6's falsifier.

### D11B-11 — Patent history of the measured-oracle compile loop — prior art, not novelty [SPEC boundary]
- **Staged by:** d11-auto2. **Label:** [SPEC boundary; no × claimed]. **Tier:** boundary note.
- **Content:** US20060236310A1 (Sun, iterative compilation to measured criteria), US7895585B2 (IBM, automatic code tuning via measured metrics), US6345384B1 (Sun, cost-estimated instruction-sequence selection) — the measured-oracle compile loop is 20+ years old and patent-encumbered in its day; expired now. The *pipeline pattern* is prior art; novelty lives in the search space (D11B-1..5), not the loop.
- **Cheapest falsifier:** none (boundary note).

---

## Division 12 (wave 2) — d12-alt2: in-memory compute, single-DPU/single-bank measurement, analog error walls, optical-for-latency

Lane context: sibling d12-alt1 owns the FPGA lane; phase5 F12a owns the PIM/CIM
families — this worker adds the *unit-level* measurements (one DPU, one bank)
that close the single-thread question, two quantified negatives, one genuinely
new mechanism (D12b-3), and the historical bound (D12b-6). D12b-7 merged into
D12b-1. Co-processor consistency rule (D12a-08) governs D12b-3.

### D12b-1 — UPMEM measured single-DPU constants: a weak in-order core behind µs-scale host walls — no single-thread path [MEASURED, shipping hardware]
- **Staged by:** d12-alt2. **Label:** [MEASURED, real UPMEM hardware (Gómez-Luna et al., arXiv:2105.03814 / ICCD'22 lineage; IRISA GenoPIM 2024; OLTPim VLDB'25)]. **Tier:** negative with numbers (closes the question).
- **Constants:** DPU clock **350–466 MHz** (in-order 64-bit core — 10–20× slower per instruction than the host); per-DPU MRAM **470.5 MB/s** sustained (WRAM 2.8 GB/s); CPU↔DPU transfers **0.33 GB/s host→DPU, 0.12 GB/s DPU→host** (2× asymmetry); 266 KB broadcast to 2304 DPUs ≈ **23 µs**; sync and small transfers µs-scale; **inter-DPU communication only through the host**.
- **The single-thread arithmetic:** one host-thread index lookup pays a µs-class offload round trip vs a ~0.3–0.5 µs host-side chase — the offload *loses* even against an uncached traversal. OLTPim (VLDB'25, real deployment) confirms: offloading a single PIM operation "incurs large latency"; the design exists to **batch** across threads/transactions; the 1.71× headline win is 64-thread throughput. **Every published UPMEM speedup secretly needs the DPU army.**
- **Single-core:** honestly priced ≤1.0× for one thread (net negative after dispatch); batch-parallel segments are max()-redundant with the measured batch lever.
- **Bound placed:** any future PIM-single-thread proposal must beat DIVA-on-silicon (D12b-6) AND UPMEM-on-silicon (this entry). *(Absorbs D12b-7: OLTPim's required batching is an independent-silicon confirmation of the saturation-cancellation law — cross-ref D7.)*
- **Cheapest falsifier:** none needed beyond the arithmetic; if disputed, one afternoon timing a single host-thread B+tree lookup vs a `dpu_alloc(1)` offload on the UPMEM SDK (predict: offload loses until ≥~100 queries are batched per round trip).

### D12b-2 — HBM-PIM single-bank mode: the hardware itself concedes the single-thread case [ACADEMIC/SPEC — mode taxonomy on a taped-out design]
- **Staged by:** d12-alt2. **Label:** [ACADEMIC/SPEC (Samsung ISCA'21 paper + Hot Chips'21); the 6.0–17.5× AB-mode band is [SIMULATED] (PIMSys MEMSYS'24, SparsePIM ICS'25)]. **Tier:** negative/taxonomy.
- **Mechanism:** HBM-PIM puts 32-wide FP16 SIMD units at each bank. In **single-bank (SB) mode** — the mode a single thread's serial request stream drives — it **behaves identically to normal HBM2**; PIM compute gains exist only in **all-bank (AB) mode** where one command is broadcast to all 32 banks. A single thread activating one bank at a time gets nothing: the silicon contains no mechanism by which one dependent chain gets faster. The catalogued 3.01× decode figure is the AB-mode, batched-kernel shape.
- **Significance:** sharpens the F12a-01 keep into: *PIM = bank-parallel throughput machine; null on any single-thread stream.*
- **Single-core:** fully honest — SB mode IS the single-core mode, and its behavior is "same as DRAM."
- **Band:** 1.0× for one thread; 2× (vendor demo) to 6–17.5× (simulated, AB) for bank-parallel segments — max()-redundant with software batch.
- **Cheapest falsifier (1 day, no hardware):** in PIMSys (open virtual prototype), run one dependent-load chain through PIM-SB vs normal HBM2; identical cycle counts expected.

### D12b-3 — NeuroPilot (ISSCC 2025): the first search-shaped (non-MAC) CIM macro — 0.22 ns/node — with a hard mimetic boundary [MEASURED macro; MODEL comparisons]
- **Staged by:** d12-alt2. **Label:** [MEASURED, ISSCC 2025 paper 14.7 (Xin Si et al., BUAA/NTU lineage); comparisons MODEL]. **Tier:** T1-conditional (the division's one genuine new mechanism).
- **Mechanism:** a 32×32 SRAM CIM macro that *mimics the search space*: graph connectivity encoded in the array, a dynamic-logic pilot PE sweeps it, dual-direction (forward+backward) A*-style search at **0.22 ns/node, 3670 M nodes/s, 69.4 fJ/node** (28 nm). Every other catalogued CIM macro is a MAC/GEMV throughput engine; this is the only latency-shaped, search-shaped unit found in the whole sweep — its unit of work (node expansion) is a campaign work unit.
- **The boundary:** "mimetic" means the graph's adjacency must be **re-physicalized into the array** (grid-like, local-neighborhood, ≤32×32 nodes per macro); a hash table or linked-list graph does not map; multi-macro stitching re-introduces the interface hops the campaign priced (multicore-drift flag on composed use — judged per the D12a-08 consistency rule).
- **Single-core:** in form, compliant (one thread commands the macro; no independent instruction stream). **Band:** tight single-core CPU A*/BFS expands ~5–50 M nodes/s [MODEL] ⇒ paper-vs-paper up to ~10–100×; honest post-interface band **≥3–10× on grid pathfinding segments, T1 only**; 1.0× for non-mimetic graphs; **no T2 number** (capacity wall).
- **Cheapest falsifier (½ day, no hardware):** measure the campaign rig's node-expansion rate on a grid-A*/maze benchmark (the X2 BFS harness, grid-ified) vs 0.22 ns + modeled per-macro IO; if the workload's graph doesn't fit a 32×32 mimetic layout, the entry dies as T1-irrelevant — record the ruling either way.

### D12b-4 — Analog CIM's precision wall: ~4-bit states, ADC = 60–80% of array cost, DIMC beats AIMC on latency at low unroll [MEASURED, multiple groups]
- **Staged by:** d12-alt2. **Label:** [MEASURED, multiple groups (npj Unconventional Computing 2025; arXiv:2405.14978; arXiv:2611.08693)]. **Tier:** negative + T1 niche.
- **Numbers:** ReRAM device states ≈ **4-bit effective resolution**; unmitigated, pretrained models lose **5–13% accuracy**; **ADCs dominate: ~60–80% of area/energy/latency**; quantitative AIMC-vs-DIMC modeling: **digital CIM beats analog on latency for layers with limited spatial unrolling** — analog's win is energy/throughput on fully-unrolled dense MVM (same law as FPGA: lane count vs clock).
- **Significance:** converts the catalogued analog-as-CPU exclusion (phase4) from taste to measurement. Analog can only serve error-bounded value computations — a 4-bit-noisy pointer is a segfault; the T2 kernels (keys, traversal IDs, parsing) are exactness-critical. The one in-bounds niche mirrors the catalogued error-bounded learned-lookup precedent: approximate filter/sketch leaf segments before exact verify (the PPJoin filter-then-verify shape).
- **Single-core:** bounded as stated. **Band:** ≤2–4× on error-tolerant leaf segments, Amdahl-limited, T1-only; ~1.0× (or negative via ADC latency) on low-unroll shapes. **Energy wins are not time wins.**
- **Cheapest falsifier (hours):** in a filter-then-verify harness, replace the filter's arithmetic with 4-bit-truncated values (simulating analog output) and measure end-to-end segment gain after verify cost; <1.5% ⇒ drop the thread permanently.

### D12b-5 — Optical for memory latency: the SPECULATIVE rejection quantified — 10 ns chiplet latency vs <2 ns UCIe [MEASURED, vendor + academic]
- **Staged by:** d12-alt2. **Label:** [MEASURED, vendor data (Ayar Labs TeraPHY) + physics + academic (OCM, SBAC-PAD 2020)]. **Tier:** quantified negative (upgrades the repo's SPECULATIVE optical rejection).
- **Numbers:** TeraPHY (shipping-class in-package optical I/O): **~10 ns per-chiplet latency** + time-of-flight, vs UCIe's **<2 ns PHY** (catalogued) and sub-ns-to-few-ns on-package copper; the "10× lower latency" marketing figure is vs pluggable-optics + SerDes at datacenter distance. Physics: light in fiber ≈ 5 ns/m — a 2–3 cm DRAM run is ~100–150 ps of flight; repeater overhead optics could remove is sub-ns at that distance. Where optics *does* win (measured): memory *disaggregation at distance* (OCM: up to 5.5× vs NIC-based disaggregation) — vs network baselines, not the core's own DRAM.
- **Verdict:** optical latency ≥ electrical at every distance a single core cares about; 1.0×; do not spend further search budget here.
- **Cheapest falsifier:** none beyond the constants (a two-line inequality from vendor/consortium data); only an on-package optical prototype could change it — none exists.

### D12b-6 — The abandoned 1995–2002 single-processor-per-bank generation: the single-thread PIM ceiling was measured at 3.3× two decades ago [ACADEMIC, historically measured on fabricated silicon + SIMULATED]
- **Staged by:** d12-alt2. **Label:** [ACADEMIC; DIVA = prototype-measured; Active Points/FlexRAM = SIMULATED/multicore-flagged]. **Tier:** historical bound.
- **Content:** EXECUBE (IBM, 1994–95, Kogge et al.): 4 MB DRAM + 8 in-bank CPUs, fabricated and functional. **DIVA** (USC ISI, ICS 2002): full PIM chip, 256-bit datapaths, on-chip address translation — **3.3× average speedup over host-only execution with a single PIM chip** (the measured-on-silicon single-chip number for the whole generation). Active Pages (ISCA'99): 5–19×, SimpleScalar-simulated, baseline-embedded. FlexRAM (ISCA'00): 25–40× with **4 PIM chips** — parallelism by construction, flagged.
- **Lesson:** all four projects died on the same walls re-measured in 2025 (D12b-1): host-interface latency + weak in-bank cores; the failure mode repeated identically across 25 years. The measured single-chip ceiling is **3.3×**; every larger number in that literature is simulated-on-weak-baseline or multicore-shaped.
- **Single-core:** the 3.3× DIVA figure is genuinely single-thread-shaped but 2002-era methodology — a historical bound, not a modern claim.
- **Cheapest falsifier:** none needed (bound entry); any new proposal claiming >3× single-thread PIM must explain why it beats both DIVA-on-silicon and UPMEM-on-silicon (retro-audit hook).

---

## Wave-2 appendix additions

*(The wave-2 additions to Appendix A and Appendix B are integrated directly into
those appendices below, marked "(wave 2)".)*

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

**Wave-2 additions (same rule: extensions/amendments merged with cross-references; no pure restatements found):**

| Staged item | Extends | Disposition |
|---|---|---|
| C1-1 (c1-comp) | D7 Law 1 (layout-unlocks-SIMD) | Amendment: interaction coefficient scales with vectorizable fraction; ordering rule confirmed |
| C5-1 (c5-comp) | D7 laws 1–3 + phase4 T2 estimate | Amendment: laws confirmed in one run; composed multiplier 14.78×; T2 estimate revised upward |
| D1F2-1 (d1-front2) | compendium F3 (wide decode) | De-rating: Zen 5's 8-wide is SMT-pair-wide; single thread = 4-wide |
| D1F2-6/7/8/9 (d1-front2) | D1F-1/2/3/4 (wave-1 front-end families) | Family cross-links: BTB family (no summing), software-hint family, L2I sub-family |
| D2E2-8 (d2-exec2) | probe_report.md SLAP/LAP + D3M-1 evidence-update | Extension: the campaign-planning consequence (E9' remainder) of the shipped LAP |
| D2E2-9 (d2-exec2) | D2E-3 (CD-EDGE) | Merged as feasibility anchor, not a separate technique |
| d2-exec2 citation correction (Tune et al., HPCA'01) | compendium S9 (critical-path scheduling) | Citation fix: "scheduling literature" → Tune/Liang/Tullsen/Calder HPCA'01 |
| D3M2-1 (d3-mem2) | D2E-5 (CPROB) / phase4 runahead entries | Lineage entry with cross-refs; DGP/CPROB not re-logged |
| D3M2-4 (d3-mem2) | D7 laws (batch×prefetch ≤1.0) | Evidence-update: external ACADEMIC corroboration (Ainsworth–Jones TOCS'19) |
| D3M2-5 (d3-mem2) | D8-OS-2 (mTHP), D8-OS-7 (walk-share), phase4-D2 (direct segments) | Cross-linked; the mTHP component not re-logged; the walk-as-second-stage framing is the new content |
| D4S2-4 (d4-semi2) | compendium T2 (backside power) | Amendment: "~5% IR-drop relief" → measured +6%/+8–10% frequency anchors |
| D4S2-5 (d4-semi2) | compendium vol2 Y3 (cryogenic DRAM) | Upgrade: SPECULATIVE row → MEASURED device/lab numbers + MODEL system band |
| D4S2-6 (d4-semi2) | compendium T8 (cooling) | Extension: in-die microfluidics is a new class beyond "vapor chamber, direct die" |
| D5C2-1 (d5-compiler2) | phase4-D4 BatchedDependentLoad falsifier; D5C-1 | Falsifier EXECUTED (gap confirmed); HeapSiteSplit falsifier unchanged |
| D5C2-3 (d5-compiler2) | phase4 Discovery-5 (empty e-graph quadrant) | Verdict voided: effectful e-graphs (eggcc, OOPSLA'25) remove the representational objection |
| D5C2-5 (d5-compiler2) | phase4 AutoFDO ceiling | Corroboration (six independent fleets); no double-counting |
| D6b-10 / E4 (FSST) | phase3 lane_compressed_execution (compression audit) | FSST merged (two sources → D7b-4); ALP half deconflicted-out (already audited in phase3) |
| D7b-7 (d7-data2) | phase4-D5 cache-oblivious verdict; phase5-D10 Yotov | Extension: measured CO-vs-aware results + the T3 DBT-emulation carve-out |
| D8-OS2-2 (d8-os2) | D8-OS-1/2 (wave-1) | Merged into D8-OS-2 (same mechanism, second source; sysfs knob + single-thread-share caveat added) |
| D8-OS2-3 (d8-os2) | D8-OS-4 (CBMM guardrail) | Complementary guardrail (tail tax on the hot thread); ASPLOS'18 item from d8-os1's Appendix-B line anchored as mechanism |
| D8-OS2-10 (d8-os2) | phase5 F2-05.3 (io_uring) | Extension: passthrough op-code, deeper bypass, blog-grade evidence flagged |
| D9H2-1 (d9-hist2) | D9H-0 (mapper-capture re-basing) | Amendment: regime split — spatial/dataflow ≈20% vs temporal/scheduled ≈40%+ |
| D9H2-5 (d9-hist2) | D2E-1 (Trace Processors, wave-1) | Merged into D2E-1: same paper; adds the control-independence sub-mechanism + falsifier |
| D9H2-6 (d9-hist2) | value-prediction exclusion (phase4) | Reconfirmation with a historical ceiling datum (9 IPC claimed, 4–6 shipped) |
| D10B-1 (d10-xdom2) | phase4-D4 BatchedDependentLoad; phase4 d4 "dormant pipeliner" note | Substrate cross-link: AArch64 MachinePipeliner now upstream — one line, not two entries |
| D10B-3 (d10-xdom2) | D7 laws (saturation + batch sweeps) | The predictive inequality over the same measured surface |
| D10B-4 (d10-xdom2) | catalogued decoupling/ISA-gap/packing entries | Boundary ruling (negative) |
| D12b-1 (d12-alt2) | phase5 F12a-01; phase4 PIM list | Unit-level constants added; F12a-01's keep sharpened (bank-parallel only) |
| D12b-7 (d12-alt2) | D7 laws / F12a-01 | Merged into D12b-1: independent-silicon confirmation of the saturation law |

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

**Wave-2 additions (one line per wave-2 worker; worker-dropped threads, not staged entries):**

- **c1-comp:** none dropped — both sink-gate bring-up failures were fixed and logged as provenance inside C1-1 (uninitialized-`dist[]` self-agreeing check; missing NEON visit counter).
- **c5-comp:** none dropped; three follow-ups queued in the report (DRAM-resident re-run, BFS ladder, EV-2 residual accounting) — not entries.
- **d1-front2:** a modern (2015–2026) peer-reviewed trace-cache revival — none found (the trace cache survives only as the µop cache; honest statement logged); "LBAs" assignment acronym — no established front-end mechanism by that name (resolved as loop-buffer family, staged as D1F2-4); DATE'17 CGRA decode/scheduling-reuse paper — purity-violating (reconfigurable array), dropped; JetStream (IBM BTB-history prefetch, POWER9-era attribution) — venue/results unverifiable in budget, mechanism space covered by verified Boomerang/BTB-X entries; Springer 2024 embedded loop-buffer energy paper — embedded-only regime, folded into D1F2-4 as [ACADEMIC, embedded].
- **d2-exec2:** "SPS-ADL: Self-Pointer Speculation with Address Delta Learning" (attr. ~ISCA'17/18, Koppula/Mutlu circle) — absent from Mutlu's own publication index and all databases; **do not cite**; "SLA: Speculative Load Address Prediction," HPCA 2019 — search-engine attribution, no primary source (D2E2-8 covers the shipping form); "Wavescale" (ISCA 2005) — independent concurrence with d2-exec1's drop; Springer LNCS "Maintaining Thousands of In-Flight Instructions" (2004) — likely the CPR/Cristal lineage in journal form, pointer only; DEER (arXiv 2504, 2025) — instruction-side runahead, out-of-scope-adjacent; MERE (arXiv 2504.01582) — embedded in-order focus, pointer only; NVIDIA/CMU EMC (ISCA'16) — evaluated multicore only, single-core analogue ≈ catalogued Continuous Runahead, 13% not banked.
- **d3-mem2:** assignment acronyms "ABP" and "D-AI" — no primary source in 6 combined searches (mechanisms covered by the verified lineage, D3M2-1/3); "SLW" (speculative load widening) — unverified, not cited; a search-synthesis author attribution ("Srinivasan, Mutlu, Wenisch 2019" perceptron prefetcher) — unverifiable artifact, rejected; the verified perceptron anchors are Peled–Weiser (TECS'19) and Hashemi (ISCA'18).
- **d4-semi2:** Foveros Direct per-crossing ns / stacked-SRAM access latency (shipping) — unpublished (d4-semi1 concurrence; staged as a falsifiable *absence* in D4S2-3 instead of invented); Akash Systems diamond-substrate cooling — thermal-conductivity claims only, no CPU clock evidence; thermoelectric (on-die Peltier) — COP limits make net gain dubious at >100 W; two-phase immersion / mineral oil — sustained TDP only, no single-core clock evidence; superconducting RSFQ/JJ logic — different device family, adjacent to the catalogued quantum-as-CPU exclusion; "boost droop as a second wall" — folded into D4S2-4 (the BSPDN droop channel IS that wall's measured relaxation; separate entry would double-count).
- **d5-compiler2:** "GCC 15 reworked struct-reorg" — searched, not found in release notes or Hubička's blog; the opposite (dead/removed) is documented; CompPoly "up to 8.66×" — no attributable primary; PolyJIT's 2.07× — primary PDF unreachable, kept in D5C2-4 with an explicit upper-bound-flavored caveat; a "PLDI'23 ROVER for DNN/TensorIR" — does not exist (the pointer resolves to the RTL line, D5C2-2), noted so future workers don't chase it.
- **d6-algo2:** personalized-PageRank forward-push (SIGMOD'21 PowerPush) — no quotable ≥2× end-to-end number; GHTree / Gomory-Hu practical min-cut — measured single-core ratios unverifiable in budget; "CORE-BFS"/XBFS — multicomponent/GPU, purity violation; delta-stepping — parallel-orientation literature, no good serial-baseline measurement; small-N FFT tricks (split-radix, Rader, precomputed twiddles) — textbook, subsumed by the catalogued FFT-vs-DFT complexity row; Monarch-on-CPU — already staged [SPECULATIVE] by phase5 f6a N4, not duplicated.
- **d7-data2:** "CoCoScan" (compositional compressed-scan framework) — no primary source found, dropped per the drop-unverifiable rule; Microsoft/Google learned-index patents — existence verified, performance content not evaluated (one-line freedom-to-operate note inside D7b-2).
- **d8-os2:** Telekinesis (VMFUNC user/kernel fast calls, 2019) — exact measured numbers not re-verified; mechanism carried in D8-OS2-5 via the verified 122–134-cycle VMFUNC measurements only; generic "batched page-fault syscall" research proposals — nothing primary found beyond mTHP/POPULATE (what shipped is what's logged); per-VMA lock (Linux 6.4) — mmap_lock *contention* is a multi-core win, excluded on purity; io_uring SQPOLL — catalogued as single-core-non-compliant (F2-05.3), not re-litigated; "Making Huge Pages Actually Useful" (ASPLOS'18) as a technique — folded into D8-OS2-3 as the mechanism anchor; mimalloc/jemalloc single-thread config knobs — no new measured result, covered in spirit by F2-05.1.
- **d9-hist2:** none dropped — all candidate machines resolved by deconfliction rulings (iAPX 432/tagged memory and Tera MTA-as-machine catalogued; Monsoon and HEP full/empty bits already staged; VLIW/EPIC excluded class; Multiflow logged for its capture numbers only, D9H2-1).
- **d10-xdom2:** polyphase/multirate signal processing as loop restructuring — duplicates catalogued streaming pipelining + blocking; speculative decomposition in constraint solving / parallel B&B — every primary source is thread-level (impure); "Co-optimizing MLP and CLP" (PACT'19) as a standalone single-core technique — the paper's suite is multithreaded, folded into D10B-3 as the anchor with the caveat; LLM-era GPU kernel autotuning machinery — needs GPU timers/profilers, impure; "Singe-style named barriers on CPU" — no ISA analog, futex/spin barriers cost more than the specialization saves; a 2026 "Tawa CPU port" — does not exist (Tawa is GPU-only), recorded so nobody claims the transfer unexamined.
- **d11-auto2:** BitEA (evolutionary register allocation, 2024) — no retrievable primary numbers, demoted to a supporting line in D11B-9; "STOKE 1.6×" precision — multiplier consistent across secondary sources but primary phrasing varies, caveat carried in D11B-7 rather than dropped; ATLAS — wins are "matches vendor" not "beats vendor", implicit in catalogued BLAS coverage; USPTO autotuning patents beyond the three cited — generic family clusters, no additional mechanism, stopped at D11B-11's boundary note.
- **d12-alt2:** "14 ns per 64-bit MRAM word" in-DPU hop latency — secondhand only, unverifiable in budget; even at face value it cannot survive the µs host walls and 10–20×-slower DPU core (dropped as a mechanism, logged in D12b-1 for the retro-audit queue); third-party single-bank HBM-PIM silicon measurements — none exist (PIMSys/SparsePIM are simulation); UPMEM MRAM random-access latency in ns (primary) — unpublished, mooted by the transfer walls; optical NoC on-chip latency work — dominated by the same time-of-flight inequality as D12b-5; analog compute for control flow / pointer-rich work — structurally impossible (4-bit-noisy addresses), dropped rather than argued.

---

## MERGE REPORT

### Wave 1 (original merge)

- **Total staged entries:** 70 (from 14 source reports).
- **Total entries merged into this DB:** 69 (one cross-report merge: D2E-2 + D9H-4 → D2E-2).
- **Ledger counts:** unchanged 38 · edited 32 · **merged-with 2** (one pair: D2E-2/d2-exec1 × D9H-4/d9-hist1) · dropped 0 of 70 at merge time.
- **Dropped staged entries:** 1 (D10-06, Time Warp single-core — dropped by its own worker before staging; listed in Appendix B).
- **Deconflicted out (pure restatements of phase4/5):** 0 (see Appendix A; 7 staged items are extensions/amendments, merged with cross-references).
- **Worker-dropped threads logged in Appendix B:** 33 (unverifiable, out-of-domain, or no-entry notes; none were staged entries).

### Wave 2 (this merge)

- **Total wave-2 staged entries:** 97 (from 14 source reports: c1-comp 1, c5-comp 1, d1-front2 9, d2-exec2 9, d3-mem2 7, d4-semi2 6, d5-compiler2 7, d6-algo2 10, d7-data2 7, d8-os2 10, d9-hist2 6, d10-xdom2 6, d11-auto2 11, d12-alt2 7). One additional context note (d1-front2's N-F2-10, FTB/FDP lineage) merged as a non-entry note.
- **Wave-2 entries merged (final):** 93 — 91 new entries appended + 2 merged into existing wave-1 entries (D8-OS2-2 → D8-OS-2; D9H2-5 → D2E-1), plus 2 wave-2-internal merges (D6b-10 → D7b-4; D12b-7 → D12b-1).
- **Wave-2 ledger counts:** unchanged 63 · edited 30 · **merged-with 4** (D6b-10×D7b-4, D8-OS2-2×D8-OS-2, D9H2-5×D2E-1, D12b-7×D12b-1) · dropped 0 of 97.
- **Deconflicted out (pure restatements of phase4/5/phase-3):** 0 entries; 1 sub-entry-level deconfliction (the ALP half of d6-algo2's D6b-10 — already audited in `phase3/lane_compressed_execution.md`). 29 wave-2 staged items are extensions/amendments to existing DBs — merged with cross-references (Appendix A, wave-2 additions).
- **Worker-dropped threads logged in Appendix B (wave-2 additions):** 13 worker lines (~55 individual threads; several "does not exist"/unverifiable names recorded to prevent re-hunting).
- **New DB total:** 69 (wave 1) + 93 (wave 2) = **162 entries**.
- **Files touched:** `phase6/NOVELTY_DB.md` only. No git commands run.
