# D2-EXEC — Checkpointed Dataflow: the CPR × EDGE hybrid

**Worker:** d2-exec, worker 1/6 (Phase 6, Division 2 execution-models lane).
**Assignment:** "checkpointed dataflow: hybrid of CPR + EDGE never built? design one."
**Inputs read:** `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`, `phase4/d3_execution_models.md`,
`phase4/d1_forgotten_architectures.md` (grep), `phase2/lane1_microarchitecture.md`,
`phase2/lane3_compiler_mapping.md`, `phase5/NOVELTY_DB.md` (full deconfliction sweep),
`phase5/s4_supercomputers.md`, `phase5/AGENT_LEDGER.md`, `phase5/EXPERIMENTS.md` (grep).
**Method:** 8 web searches (2 rate-limited, retried; 2 queries dropped as unresolvable) +
repo-wide dedup greps. All staged entries below; nothing merged anywhere. No git.
**Honesty ledger:** 1 thread dropped as unverifiable ("Wavescale out-of-order core", ISCA
2005, Srinivasan et al. — repeated searches could not confirm a paper by that exact name;
the CPR MICRO'03 paper and its measured tables are what survives; the "Wavescale" name is
treated as a false lead and dropped per the drop-unverifiable rule).

---

## 1. Dedup verdict — what is catalogued (do NOT re-log)

- **CPR checkpoints** (Akkary, Rajwar, Srinivasan, MICRO 2003) — catalogued as a
  window-scaling entry (`phase4/NOVELTY_DB.md`, window/scheduling; `phase2/lane1 §1`).
- **Kilo-instruction windows / out-of-order commit** (Martinez et al., TACO 2004, +25%;
  Cristal et al., HPCA 2004, 1.17–1.64×; Pajuelo et al. 2006, kilo-window × prefetch
  +49.5% SPECint / +88.9% SPECfp) — catalogued, `phase2/lane1 §1`.
- **EDGE/TRIPS** — catalogued with the measured post-mortem: compiler-generated ~0.6×
  Core 2, hand-optimized ~3×; failure localized to mapping/placement, not extraction
  (Gebhart et al., ASPLOS 2009; Smith et al., CGO 2006; `phase2/lane3`).
- **CRIB** (Gunadi & Lipasti, ISCA 2011), **CFP** (ASPLOS'04/ISCA'08 slice line),
  **Freeway** (HPCA'19), **Forward Slice Core** (TOCS'22), **CFD** (MICRO'12, +43%),
  **DiAG** (ASPLOS 2021, 1.18× @ 512 PEs) — all catalogued, `phase2/lane3 §5`,
  `phase4/d3 D2/D8`.
- **Monsoon ETS as window-in-memory** (Papadopoulos & Culler, ISCA 1990) — catalogued
  by s4 (N-S4-2). Do not re-log; CD-EDGE below cites it as the third commit-side pole.
- **Ordered-shred speculation** with emulated task-granular aborts (phase4/D1) — the
  abort-overhead probe design already exists; reused, not re-claimed.

**Lane status:** worker f4a ("dataflow window management, dependency elimination beyond
catalogued") **FAILED on the API limit** (`phase5/AGENT_LEDGER.md`, row W1-F4a) — the
dataflow-window-management sweep this report covers was never completed. Everything below
is new relative to all catalogues.

---

## 2. Headline answer: was the CPR + EDGE hybrid ever built?

**No — the fine-grained fusion has never been built, and the two halves were never
revisited together after 2009.** The record, checked at each pole:

| Prior instance | Checkpoint granularity | Dataflow firing? | Why it is not the hybrid |
|---|---|---|---|
| **TRIPS** (Gebhart et al., ASPLOS 2009; confirmed by search) | Checkpoint/rollback **per 128-instruction hyperblock**; whole-block flush on mispredict, per-block LSQ, two-step block-exit prediction | Yes (EDGE firing inside the block) | Commit and recovery are block-atomic: the three measured taxes (block-launch overhead on under-filled blocks, if-conversion waste, register crossover at block boundaries) are exactly what killed compiled TRIPS at 0.6× |
| **DiAG** (ASPLOS 2021) | In-order instruction assignment, conventional precise-interrupt path | Yes (dynamic DFG via register lanes) | Sidesteps checkpointing entirely by staying in-order — and lands at 1.18× vs aggressive OoO, i.e., the dynamic-DFG mechanism alone does not pay |
| **Trace Processors** (Rotenberg, Jacobson, Sazeides, Smith, MICRO 1999 — confirmed by search) | **Trace-granular commit with checkpoint recovery**; multiple concurrent instruction windows | **No** — von Neumann issue inside each window | The commit side of the hybrid exists here (1999), but nobody ever added dataflow firing to trace windows; the lineage predates EDGE and was never revisited |
| **WaveScalar** (Swanson et al., MICRO 2003 / TOCS 2007 — confirmed by search) | Checkpoints mentioned only for deadlock avoidance / coarse-grained speculation | Yes (placed-and-routed dataflow, STEER control) | No fine-grained speculation/recovery model; and it is a spatial array, not a core-internal hybrid |
| **CPR / CPROB** (MICRO 2003; CPROB, IEEE 2009) | Selective checkpoints at low-confidence branches (≤8 checkpoints, 2K-entry windows, COVHD ≈ 9–32 instructions) | **No** — conventional OoO issue | The recovery side of the hybrid exists here — for a *superscalar* window; the CPR lineage (CPROB is its last descendant in the record) died ~2009, before dynamic-DFG cores matured |

**The unbuilt intersection, stated precisely:** a core that (a) extracts DFG regions
*at runtime* from an ordinary instruction stream (DiAG/CRIB-style, no static placement,
no recompilation), (b) fires them EDGE-style (direct-target delivery, no scheduler CAM
on the wakeup path — the Palacharla complexity wall), but (c) commits and recovers at
**checkpoint granularity, not block granularity** — CPR-style selective checkpoints,
region-granular out-of-order commit, no block-atomic launch, no if-conversion of both
paths, no architectural register save/restore at region boundaries. Every pairwise
combination in this 2×2 exists; the fine-grained corner does not. It is a 15-year-old
open intersection: the EDGE literature committed at block granularity, the CPR
literature fired in program order, and both lines stopped being published before the
other's mechanism was cheap enough to matter.

---

## 3. THE DESIGN — CD-EDGE: Checkpointed Dataflow execution for an OoO core

**Label: [THEORETICAL] as a system (nothing built); every component [ACADEMIC] with
measured antecedents.** T-class: primarily **T3** (legacy binaries — this is the
design's reason to exist), secondarily T2.

### 3.1 Mechanism

The core is a conventional OoO pipeline whose back-end window is replaced by a
**checkpointed dataflow window** of 2K–4K micro-operations:

1. **Region formation, at runtime, from ordinary fetch** (DiAG/CRIB mechanism,
   unchanged): instructions enter in program order; register-lane tags construct the
   DFG dynamically; arbitrary control flow is legal; precise interrupts preserved.
   No compiler involvement, no static PE placement — the two properties TRIPS lacked
   and the reason compiled TRIPS lost.
2. **EDGE firing:** an instruction fires the moment its operands arrive, via direct
   target delivery into consumer slots (CRIB's combinational datapath / TRIPS's
   dataflow delivery without the spatial array). This deletes wakeup/select — the
   O(W²)-ish CAM that is the frequency wall at width ≥8 (Palacharla, ISCA 1997;
   confirmed as binding by the 2024 design-space restudy in `phase2/lane1 §7`) —
   from the critical path. The *point* of the hybrid is exactly here: EDGE firing is
   the only known mechanism that makes a 4K-entry window cheap; CPR checkpoints are
   the only known mechanism that makes a 4K-entry window recoverable. Each half was
   proposed as the other's missing piece and nobody assembled them.
3. **Checkpointed commit instead of block-atomic commit:** CPR-style selective
   checkpoints at low-confidence branches *and* at region heads (≤8 live checkpoints,
   rename-map snapshots only — not architectural state). Instructions commit to
   architected state **in program order at checkpoint granularity**, but regions
   complete and free their firing slots independently — so a long-latency region's
   slots free as soon as its values land, and the next region issues without waiting
   for the window to drain (phase4/D8's chain-retire observation, now with a
   mechanism that does not need a CAM to exploit it).
4. **Recovery = checkpoint restore + region re-fire.** On mispredict or load-violation:
   restore the nearest checkpoint (register map only, ~9–32-instruction COVHD per
   CPR's measured table), and re-fire only the DFG wave between checkpoint and fault.
   The critical deletion vs TRIPS: the *whole region does not flush* — only the
   in-flight wave between checkpoints. TRIPS's measured design (confirmed: entire
   hyperblock discarded, per-block LSQ flushed, two-step block-exit prediction) pays
   recovery at 128-instruction granularity; CD-EDGE pays it at wave granularity with
   the DFG structure itself still resident and valid, because a checkpointed region's
   edges (register-lane tags) survive the rollback — only operand *values* are
   re-fetched/re-produced. Store buffering: hierarchical store queue per CPR's own
   design (catalogued as part of the CPR entry) at checkpoint, not per-block, so no
   per-block LSQ quota (TRIPS's 32-LSID limit was a measured mapping constraint).
5. **Control flow keeps its own path** (CFD, MICRO'12, +43% — catalogued): the
   in-order control pipe predicts/executes branches; data-dependent values flow in
   the dataflow window. No if-conversion, so no waste on untaken paths (TRIPS's
   second tax) and no dataflow-predication blow-up on branchy W1 code.

### 3.2 Why every prior design missed it (the specific reasons, per pole)

- **TRIPS never needed it to work — it needed it to *win*.** Block-atomic commit was
  an ISA-level simplification (Robatmili's 2011 dissertation reframes it as the
  mechanism that made the compiler tractable). Once block-atomic was chosen, region
  = commit unit = recovery unit, and checkpointed recovery at finer granularity was
  structurally impossible. The ASPLOS'09 post-mortem documents the cost (block-launch
  overhead on under-filled blocks, register save/restore at block boundaries) but the
  response was to abandon the ISA, not to decouple execution granularity from commit
  granularity. The CACM 2024 retrospective does not pose the question either.
- **DiAG deliberately has no speculation machinery to checkpoint** (in-order
  assignment, precise interrupts by construction). Its 1.18× result is therefore a
  data point about *in-order* dataflow, and cannot be cited against a checkpointed,
  out-of-order-commit dataflow window — a distinction no follow-up work drew.
- **CPR/CPROB died before the question existed.** The checkpoint-scaling line's last
  published descendant in the record is CPROB (IEEE, 2009). By then EDGE was
  post-mortemed (2009) and considered dead; nobody working on checkpoints had a
  reason to think about dataflow firing, and vice versa.
- **Trace processors are the ancestor that proves the commit half.** Trace-level
  commit with checkpointed recovery, multiple concurrent windows (MICRO 1999,
  confirmed) is exactly "region-granular commit + checkpoint recovery" — but with
  von Neumann issue inside each trace, and pre-EDGE. The repo catalogues Multiscalar
  as a boundary entry but never logs Trace Processors at all (see entry D2E-1).
- **Campaign-internal reason:** CPR sits in the catalogue's *window-scaling* section
  and EDGE in its *execution-model* section; phase 2's lane1 covered both under
  different headings (§1 vs §6) with no cross-connection; phase 2's lane3 (the EDGE
  compiler post-mortem) fixed on mapping as the binding uncertainty; phase 4's D2/D8
  advanced the slice/CRIB line but never asked what recovery/commit looks like in a
  dataflow window. And f4a — the one worker assigned to exactly this intersection —
  died on the API limit before launching a single search.

### 3.3 Evidence for the components (each antecedent measured or peer-reviewed)

| Component | Antecedent | Evidence class |
|---|---|---|
| Checkpoint commit, ≤8 checkpoints, 2K window, COVHD 9–32 insn | CPR, Akkary/Rajwar/Srinivasan, MICRO 2003 (measured tables retrieved this session) | [ACADEMIC] |
| Checkpoint-commit lineage viability | CPROB, "Checkpoint Processing with Opportunistic Minimal Recovery", IEEE 2009 | [ACADEMIC] |
| Region-granular commit + checkpoint recovery | Trace Processors, Rotenberg et al., MICRO 1999 | [ACADEMIC] |
| Dynamic DFG from ordinary instruction stream, precise interrupts | DiAG, ASPLOS 2021 (1.18× @ 512 PEs is the *in-order* bound); CRIB, ISCA 2011 | [ACADEMIC]/[PROVEN as eval] |
| EDGE firing removes wakeup from critical path | Palacharla, ISCA 1997 (complexity wall); TRIPS hand-optimized 3× shows the kernel prize once mapping taxes are gone | [ACADEMIC]/[PROVEN] |
| Kilo-window × prefetch composition (what the window is for) | Pajuelo et al., 2006: +49.5% SPECint, +88.9% SPECfp on their baseline | [ACADEMIC] |
| Whole-block flush cost (the tax being deleted) | TRIPS block-atomic recovery, confirmed by search; emulable in the E2f probe | [ACADEMIC] + probe |
| Deferred-fault pairing | Elbrus E2K commit-time fault resolution (PROVEN-shipped; `phase5/s3`) — same affordance CD-EDGE's commit-time checkpoint resolution needs | [PROVEN-shipped] |

### 3.4 Single-core compliance

Exact. One instruction stream, one core; checkpoints are core-private rename-map
snapshots; firing is a single-pipeline ILP mechanism; CFD's control pipe is the same
thread. No coherence, SMT, or second core anywhere. Monsoon's ETS (catalogued N-S4-2)
remains the "window in memory" pole; CD-EDGE keeps the window on-chip but CAM-free.

### 3.5 Gain estimate (honest, law-constrained)

- **As an enabler (its real role):** EDGE firing is the mechanism that makes the
  4K-entry window cheap; the window's payoff when composed with prefetching is
  measured at +49.5/+88.9% (Pajuelo 2006, their baseline) → **~1.5–1.9× band on
  memory-latency-bound code**, consistent with `phase2/lane1 §1`'s recommendation to
  model kilo-window+memory-side at 1.5–1.9×.
- **Saturation-law warning (binding):** a kilo-window is a *latency hider*. Our own
  software batch lever is also a latency hider, measured at 14.8× at true DRAM
  (batch16, hash join). Per the saturation-cancellation law (phase4/D7, ≤1
  latency-hider per bottleneck, batch×prefetch ≤1.0×), **CD-EDGE does not compose
  multiplicatively with the software batch route — it *replaces* it on the same
  bottleneck.** Expected marginal gain on top of an already-batched T2 kernel:
  **~1.0–1.3×** [THEORETICAL]. The claim is not "1.5–1.9× more", it is "the same
  class of latency-hiding, available where software batching cannot go".
- **Where the band is real: T3.** Software batching (BatchedDependentLoad pass,
  phase4/D4) requires recompilation — dead for legacy binaries; DBT-as-optimizer
  alone books 10–25% (Dynamo lineage). A DBT front end that emits into a CD-EDGE
  core converts the kilo-window+latency-hiding composition into a **legacy-binary
  lever at ~1.5–1.9× on serial-chain-heavy segments** [THEORETICAL, composed from
  catalogued measured components] — i.e., this is a hardware endgame lever for E9',
  the one place the campaign still prices unique hardware value, and the only
  latency-hiding mechanism in the portfolio that needs no source code.
- **Kernel-level upside (do not bank):** TRIPS hand-optimized hit ~3× vs Core 2 —
  the prize when mapping taxes vanish. CD-EDGE deletes block-atomic overhead and
  if-conversion waste by construction, but its mapping is runtime-heuristic (DiAG
  class), not hand work; treat anything above the 1.9× band as speculative until the
  census (E3.0) says what fraction of real time is DFG-mappable. DiAG's 1.18×
  in-order bound is the standing warning.

### 3.6 Cheapest falsifier

Two-stage, mirroring the campaign's existing probe discipline:

1. **Day 1 — abort-overhead bound (E2f probe).** Emulate checkpoint-granular vs
   block-granular recovery on the W2 hash-join harness: checkpoint at every k-th
   dynamic instruction (k = 32/128/512), inject a measured mispredict/violation rate,
   compare re-execution cost of "wave between checkpoints" vs "whole region" against
   the 4.16× batch16 anchor (the ledger's tightest big claim). Decision rule (reuse
   phase4/D1's): if wave-granular recovery overhead ≤15% of the composition gain and
   beats whole-region flush by ≥25% on the injected-trap workload, the commit-side
   advantage is real; if the two are within noise, CD-EDGE loses its differentiator
   vs simply running a DiAG-class in-order dataflow core → negative entry.
2. **Days 3–5 — window-scaling bound (gem5/ChampSim).** The SAFARI-group
   checkpointed variants exist in ChampSim (noted in phase4/D2). Configure: (i)
   baseline OoO 224-entry window, (ii) checkpoint-commit core with 2K window and
   *conventional* issue, (iii) checkpoint-commit core with 2K window and
   dataflow firing (wakeup removed). Kill criteria: if (ii) already captures ≥80% of
   (iii)'s IPC on W2 traces, EDGE firing adds nothing beyond CPR itself → log the
   hybrid as redundant with checkpointed kilo-window (which the catalogue already
   prices); if (iii) ≥1.3× over (i) on memory-bound traces *without* software
   batching, the T3 band is confirmed. ρ-cycle protocol (Sattolo permutations) and
   EV-1 paired A/B apply to any pointer-chase segment.

### 3.7 Staged novelty entries

**D2E-1 (new catalogue entry, [ACADEMIC]):** Trace Processors (Rotenberg, Jacobson,
Sazeides, Smith, MICRO 1999) — region-granular commit, multiple concurrent instruction
windows, checkpointed recovery; absent from every phase's catalogue (only "Multiscalar
(boundary)" is logged). Value: the commit-side prior art for CD-EDGE and for
phase4/D8's chain-retire proposal; also a T3-relevant note (trace-granular commit
under DBT is the natural commit model for a DBT-emitting core). No × of its own
beyond catalogued kilo-window numbers; logged to prevent re-hunting and to anchor
D2E-2's dedup.

**D2E-2 (new catalogue entry, [ACADEMIC]):** WaveScalar (Swanson et al., MICRO 2003;
TOCS 2007) — the third pole of the dataflow-architecture triangle the DB never drew
(static mapping: TRIPS; dynamic DFG: CRIB/DiAG; spatial dataflow cache:
WaveScalar, with STEER control and wave ordering; checkpoints only for coarse
speculation/deadlock avoidance). Value: negative-space completion — even with runtime
placement *and* dataflow execution, WaveScalar's own evaluation claims
OoO-processor-class performance, reinforcing lane3's verdict that dataflow firing
alone is not the multiplier. Prevents re-logging; cited as the in-order/DiAG-witness
from the spatial side.

**D2E-3 (THE discovery, [THEORETICAL]):** **CD-EDGE — checkpointed dataflow
execution**: dynamic-DFG (DiAG/CRIB-class) firing + CPR selective checkpoints +
checkpoint-granular out-of-order commit; block-atomic commit, if-conversion, register
crossover, and static placement all deleted by construction. Never built; every
component individually measured/peer-reviewed (§3.3). T3-first (the only
latency-hiding lever that needs no recompilation), T2-secondary; expected band
~1.5–1.9× on memory-latency-bound segments as a *replacement* for software batch
(saturation law), ~1.0–1.3× marginal over already-batched T2 code; falsifier in §3.6.

**D2E-4 (measurement entry, [ACADEMIC] + [MEASURED-by-probe-when-run]):** TRIPS
whole-block flush cost as a priced design constant. The block-atomic recovery tax is
named in every post-mortem but was never quantified as a number the portfolio can
book. Stage it as the Day-1 probe output (§3.6.1); it also prices phase4/D1's
ordered-shred abort emulation (shared harness) — one probe, two ledger entries.

**D2E-5 (strengthening citation, [ACADEMIC]):** CPROB — Checkpoint Processing with
Opportunistic Minimal Recovery (IEEE, 2009) — extends the CPR entry; establishes that
the checkpoint-commit lineage was alive until at least 2009 and its silence afterward
is a *field-level abandonment*, not a demonstrated dead end. Feeds the why-missed
argument for D2E-3 and dates the open intersection precisely.

### 3.8 Composition-law integration

- CD-EDGE × layout-unlocks-SIMD: orthogonal (window mechanism vs data representation)
  → clean product expected, subject to the memory-cap booking rule (layout must be
  booked inside the memory factor, phase4/D7 warning).
- CD-EDGE × software batch / prefetch: **max(), not product** — same bottleneck
  (latency hiding). This must be stated in the portfolio math or C5 double-books the
  single biggest latency-hider in the ledger.
- CD-EDGE × CFD (control pipe): designed-in synergy (§3.1.5), the one pairing the
  EDGE literature measured (+43%) and the checkpoint literature never touched.
- CD-EDGE × Elbrus deferred-fault: commit-time fault resolution (PROVEN-shipped) is
  the ISA affordance that makes checkpoint-granular precise exceptions cheap; the
  pairing needs no new ISA mechanism, only the E2K speculation-bit pattern applied at
  checkpoint granularity instead of instruction granularity.

---

## 4. Dropped / unverifiable threads

- **"Wavescale out-of-order core" (Srinivasan et al., ISCA 2005)** — could not be
  confirmed as a distinct paper across three targeted searches; only CPR (MICRO'03)
  and its measured tables are real. **[DROPPED]** — do not cite "Wavescale" in any
  campaign document.
- **"In-core composable accelerators via ISA extension (Interweave)", Intel ~2023–24**
  — already flagged verify-before-citing in phase2/lane3 ref 28; no new evidence
  found this session; stays [ACADEMIC, unverified], not re-logged.
- **Checkmate / FlowUnits / edge-cloud dataflow checkpointing** (2024–26 search hits)
  — distributed-systems fault tolerance, same vocabulary, different field; no
  single-core CPU content. **[DROPPED as out-of-domain]**
- **CN118245116B hybrid-checkpoint OoO patent (2023–24)** — checkpoint allocation
  heuristics for conventional OoO; incremental over CPR/CPROB, no dataflow content;
  noted only as evidence industry still files in the checkpoint space. **[No entry]**

## 5. Search log

1. TRIPS EDGE block-atomic speculation checkpoint rollback → confirmed block-granular
   checkpoint/rollback, whole-block flush (§2 table).
2. Wavescale ISCA 2005 Srinivasan → rate-limited, retried ×2 → not confirmable → dropped.
3. CPR MICRO 2003 → confirmed + measured COVHD/coverage tables (§3.3).
4. WaveScalar speculation/trap handling → confirmed STEER/wave ordering, no fine-grained
   speculation checkpoints (§2 table, D2E-2).
5. Large-window checkpoint recovery post-CPR → found CPROB (IEEE 2009) (D2E-5).
6. EDGE/dataflow hybrid revival 2023–25 → only out-of-domain (edge-cloud) hits; one CN
   patent; nothing in CPU architecture space.
7. Checkpoint-based recovery in dataflow architectures → only distributed-systems and
   fault-tolerance literature; confirms no CPU-side instance.
8. TRIPS block-flush LSQ recovery cost → confirmed whole-block discard, per-block LSQ.
9. Trace Processors MICRO 1999 → confirmed trace-level commit, multiple windows,
   checkpointed recovery (D2E-1).

## 6. Top-3

1. **D2E-3 — CD-EDGE, the checkpointed-dataflow design:** the CPR × EDGE intersection is
   genuinely unbuilt — every pairwise combination exists (TRIPS: block checkpoints +
   dataflow; DiAG: dynamic DFG, no recovery machinery; Trace Processors: checkpointed
   region commit, no dataflow; CPR: checkpoints, program-order issue) and the
   fine-grained corner does not. It is the only latency-hiding lever in the portfolio
   that reaches T3 legacy binaries without recompilation, which is exactly E9''s
   serial-chain endgame. Band ~1.5–1.9× as a software-batch *replacement* (saturation
   law: max(), never product); ~1-day + 3-day staged falsifier with kill criteria.
2. **D2E-1 — Trace Processors are missing from every catalogue** (MICRO 1999;
   trace-granular commit + checkpointed recovery + multiple windows): the commit-side
   prior art phase4/D8's chain-retire proposal needs, and the natural commit model for
   a DBT-emitting T3 core. Logged to prevent re-hunting; zero-cost dedup win.
3. **The saturation-law booking rule for CD-EDGE:** kilo-window/dataflow firing and
   software batch are the *same bottleneck class* (latency hiding) — the portfolio must
   book them with max(), not product, or the T2/T3 composition math double-counts the
   campaign's single biggest measured lever (14.8× batch16). This rule, stated in
   phase4/D7, has never been applied to the window-scaling family; it changes the
   arithmetic of every kilo-window entry already in the DB.
