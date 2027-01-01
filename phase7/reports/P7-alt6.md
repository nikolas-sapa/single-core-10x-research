# P7-alt6 — Bulk bit-logical compute in DRAM (Ambit / SIMDRAM / Dracc / MIMDRAM / ComputeDRAM): what honestly survives the single-core sequential bar

**Worker:** P7-alt6 (Phase 7, frontier: alternative execution models, worker 6/6 — FINAL wave).
**Date:** 2027-01-01.
**Exclusive question:** which bulk operations (mass AND/OR/popcount over MBs) would help general
single-core workloads; what are the measured throughput/precision costs; and is there ANY
end-to-end sequential workload where in-DRAM bulk ops beat CPU+SIMD on the same total
energy/time budget.

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (skim headings; Division 12
sections in full), `phase7/RECONCILIATION.md`, sibling reports `P7-alt1..5.md`. **Not re-logged
here (already in the DB):**

- **blind-alt §3** (one paragraph: Ambit MICRO'17 "32×/35× vs Skylake, bulk-bitwise only,
  not generalizable") — this report is the full treatment that paragraph gestures at; its
  32× number is re-contextualized in E2, not repeated as a claim.
- **phase4 D2.5** (RowClone/Ambit/CROW as *bulk copy/zero*, memcpy-class; single-core ~1.05×,
  "dies as a pillar") — copy/zero is NOT re-opened here; this report covers **compute**, the
  lane D2.5 explicitly left open.
- **d12-alt2 (D12b-1..6)** owns UPMEM single-DPU constants, HBM-PIM single-bank mode, the
  analog-CIM precision wall, NeuroPilot, and DIVA. Those are PIM (in-bank cores/MAC units);
  this report covers **PUD — Processing-Using-DRAM** (computation via multi-row activation,
  no in-bank ALU), a different mechanism class with different constants.
- **P7-alt3** owns shipping CIM chips (RRAM/SRAM), photonic, thermodynamic — 2024–26 shipping
  PIM hardware (Samsung HBM-PIM, SK hynix AiM) is MAC-class and stays with them; no bit-logic
  lane exists in shipping DRAM (verified in E1).
- **phase6 d12-alt6** owns ISCAS/in-cache/MIMDRAM-adjacent grep sweeps at survey level.

**Nearest UNCOVERED subtopic claimed here:** the DRAM bit-logic compute lane itself — the
Ambit/SIMDRAM/Dracc/MIMDRAM mechanism census, the scalar→SIMD honest-baseline shrink, the
bit-serial arithmetic cost wall, real-chip precision measurements, and the end-to-end
sequential-workload verdict vs CPU+SIMD. Nothing in the DB prices any of these.

**Search log:** 15 successful web searches (4 HTTP-429 rate-limit events with 50–55 s backoff;
all retried successfully). Primary papers pulled at abstract/HTML level (arXiv, ACM, IEEE,
vendor pages); two claims are secondhand-from-survey and labeled. One candidate paper
("Geminus", a recalled SIMD+PUD hybrid) could not be verified in three attempts — **dropped
and disclosed** below. Dracc's quantitative results could not be pinned to a primary source —
flagged in E5, no numbers invented.

---

## The verdict up front

1. **The honest baseline ladder collapses the headline.** Ambit's famous 32×/35× is against
   a CPU running scalar code; against **SIMD-optimized** baselines on the same real
   applications, the measured-in-simulation win is **3×–7×** (Ambit's own journal
   version). SIMDRAM's 88× vs CPU becomes **5.8× vs a high-end GPU** — i.e., the field's own
   papers already contain the correction; the 10×+ headline numbers are scalar-baseline
   artifacts plus bank-parallel aggregates, exactly the pattern the campaign priced in
   rt-c5 and D12c-2.
2. **The op class that survives is narrower than the op class claimed.** Bit-serial
   *arithmetic* (add/mul/popcount-as-count) costs ~8 DRAM row-operations per bit-iteration
   (SIMDRAM's adder: 5 AAP + 3 AP per bit), which lands in-DRAM integer-add throughput *per
   bank* at scalar-CPU parity [MODEL from cited constants] — only bank-parallelism (16–32
   banks) rescues it, and a single sequential thread can command that parallelism only when
   the whole op chain needs no CPU round-trip. What survives for sequential work: bulk
   AND/OR/NOT/XOR, TCAM-style exact match, and bulk copy/zero (already covered by D2.5).
3. **The end-to-end sequential answer: yes in simulation, never on silicon, and only for
   MB-scale filter/count/select chains whose result is consumed once.** Measured-in-sim
   end-to-end evidence: bitmap-index queries 3×–7× vs SIMD-optimized baseline (Ambit
   journal); SSB analytics 4.65× vs MonetDB (bulk-bitwise DB paper, 2023). **No shipping
   DRAM supports these commands; every number is Ramulator/gem5 simulation or timing-violation
   hacks on hacked DDR3.** On the same *energy* budget the case is much stronger (35×–257×
   energy classes) — an energy win, not a time win, for anything the CPU must also see.

---

## Entries

### E1 — Mechanism census 2017–2026: nothing ships; the evidence class of the entire lane is simulation
- **Evidence class:** [ACADEMIC — verified across primary papers; the absence claim verified
  by search]. Ambit (MICRO'17, Seshadri et al., <1% DRAM area, no interface change);
  SIMDRAM (ASPLOS'21, Hajinazar et al., MAJ/NOT compiler framework, 0.2% CPU-area
  equivalent); Dracc (ISCA'20, Ambit-derived in-DRAM TCAM/associative compute — mechanism
  only here, see E5); MIMDRAM (HPCA'24, Oliveira/Gómez-Luna/Ghose/Mutlu lineage — partial-
  row MIMD execution, 34× perf / 14.3× energy over SIMDRAM-class PUD); ComputeDRAM
  (MICRO'19, Gao et al. — **real unmodified DDR3**, timing-violation triple-row activation);
  Simultaneous Many-Row Activation (DSN'24, 120 COTS chips — up to 32 rows reliably
  co-activated); ReDRAM (≈5× over Ambit on some ops, per the 2024 survey).
- **Mechanism/novelty:** PUD computes by activating 2–3 (up to 32) rows that share sense
  amps; charge sharing performs MAJ/NOT; sense-amp amplification **restores full digital
  levels** — the output is digital-correct by construction (this is what separates the lane
  from analog CIM, D12b-4). No DRAM vendor ships any of these commands as of this session's
  searches; shipping PIM (HBM-PIM, AiM, UPMEM) is all in-bank-core/MAC class (alt3's lane).
- **Single-core judgment:** in form, PUD is single-core-pure — one thread issues commands;
  there is no independent instruction stream. It passes the D12a-08 consistency rule on
  paper. But every performance number in the lane is simulated; the lane has zero measured
  end-to-end silicon results, unlike UPMEM (which at least shipped and was then measured
  honestly, D12b-1).
- **Honest band:** 1.0× today (nothing to run on); simulated-class bands below.
- **Cheapest falsifier:** search any DRAM-vendor datasheet/DDR5/LPDDR5 spec for multi-row
  activation commands (none found this session, 15 searches).

### E2 — The scalar→SIMD baseline shrink: 32× vs scalar is 3×–7× vs SIMD on the same applications
- **Evidence class:** [MEASURED, in-paper — Ambit MICRO'17 headline; Ambit journal version
  (In-DRAM Bulk Bitwise Execution Engine, arXiv:1905.09822) for the SIMD number]. The
  journal version states the real-application results (database bitmap indices, BitWeaving,
  bit-vector sets) as **3×–7× over state-of-the-art SIMD-optimized baselines**; the MICRO
  paper's 32× throughput / 35× energy averages are across seven bulk bitwise ops vs a
  Skylake CPU (its evaluation includes vectorized baselines for some ops; the 44× number is
  8-bank aggregate vs a GTX 745).
- **Mechanism/novelty:** the DB's existing one-liner (blind-alt §3: "~30×, not generalizable")
  is now corrected *in the direction of honesty against the CPU too*: the 32× figure embeds
  a scalar-baseline artifact, the same pattern as rt-c5's strawman-vs-fair-baseline finding
  and D12c-2's in-order-baseline census. Per-op mechanics: one AAP (Act-Act-Precharge)
  processes an entire row (~8 Kb per bitline plane) in roughly the time of one activation —
  the win is data-movement deletion (Law-3 class), not faster logic.
- **Single-core judgment:** the 3×–7× band is the honest *time* band for MB-scale bulk
  bitwise segments on single-core-equivalent terms — and it is bank-parallel inside the DRAM
  while being commanded by one thread, so it is "single-core" only in the D12a-08 sense.
  The remaining 3–7× is real headroom on the workload slice where bitmaps are the natural
  representation — precisely the representation-switch thesis (X2) applied to data layout
  rather than data structure.
- **Honest band:** 3×–7× vs SIMD-optimized CPU on bulk-bitwise-bound applications
  (simulated); 32×–44× only vs scalar/GPU-in-2017 comparisons. Energy: 35× class.
- **Cheapest falsifier:** the Ambit paper's own evaluation tables (bitmap-index and
  BitWeaving rows, SIMD-baseline columns) — read directly; also reproducible in software:
  measure our rig's AVX2 bitmap-AND GB/s vs the modeled per-bank AAP rate.

### E3 — The bit-serial arithmetic wall: in-DRAM add/mul is scalar-CPU-parity per bank
- **Evidence class:** [MEASURED op counts, in-paper (SIMDRAM ASPLOS'21)] + [MODEL — my
  derived arithmetic from their cited constants; no numbers invented].
- **Mechanism/novelty:** SIMDRAM compiles arbitrary ops to MAJ/NOT; a 1-bit full-adder
  iteration costs **5 AAPs + 3 APs**. An AAP is ~two activations + precharge (tens of ns
  each). At ~45–90 ns/AAP-class [MODEL from DRAM timing constants in the Ambit/SIMDRAM
  papers], a 64-bit add over one row-vector costs ~500+ DRAM row-ops ≈ tens of µs —
  ~0.1–0.3 G element-adds/s **per bank**, i.e., scalar-CPU-class throughput, rescued only by
  multiplying by 16–32 banks. Each bank's result column is bit-serial: latency per element
  is hundreds of DRAM ops, useless for anything dependent.
- **Novelty:** the DB prices PUD only at the "bulk bitwise" granularity (blind-alt) and
  nowhere records that *arithmetic inside PUD is per-bank scalar-parity* — the decisive
  fact for whether popcount/add/mul workloads transfer. They do not.
- **Single-core judgment:** for a single sequential thread, SIMDRAM-class arithmetic is a
  bank-parallel aggregate masquerading as a per-element win: it composes with nothing
  dependent, and every op needs the result routed through sense amps to wherever the next
  op reads it (in-array) or the channel (CPU) — the µs-scale interface walls of D12b-1
  apply the moment control flow touches the data.
- **Honest band:** ~1.0× per bank on integer add/mul/popcount-as-value vs scalar code;
  16–32× per-chip *aggregate* on embarrassingly parallel element-wise arithmetic
  (SIMDRAM: 88×/5.8× vs CPU/GPU with 16 banks) — a parallel machine the sequential thread
  can only exploit for fire-and-forget kernels.
- **Cheapest falsifier:** implement a software bit-serial adder at DRAM-op granularity using
  the published AAP/AP counts and Ramulator's timing table; compare per-bank throughput to
  one core's scalar add rate (predicted: within ~2×, MODEL claim dies if >10× apart).

### E4 — Precision and robustness: digital-correct on modified DRAM; timing-violation hacks on real chips; refresh/RowHammer conflicts unpriced
- **Evidence class:** [MEASURED, real chips — ComputeDRAM MICRO'19 (works on unmodified
  DDR3 by violating tRAS/tRP-class timings; reliability varies per module/die, some
  columns/rows unreliable); DSN'24 (120 COTS chips: up to 32 rows co-activatable, i.e.,
  the raw physics exists at scale)] + [ACADEMIC — the modified-DRAM designs (Ambit/SIMDRAM/
  MIMDRAM) claim digital correctness by sense-amp restoration, with robustness fixes
  (Pan-class mat-level isolation, per the 2024 survey) existing only in simulation].
- **Mechanism/novelty:** two distinct precision regimes the DB never separated:
  (a) **modified-DRAM PUD** — output restored to full logic levels each op; the reported
  errors are not precision loss but *operational* hazards: refresh scheduling must not
  clobber held rows, RowHammer mitigation (TRR) interacts with multi-row activation, and
  row-copy/operate latencies change standard timing budgets — all unpriced in the
  end-to-end numbers; (b) **COTS-hack PUD** (ComputeDRAM lineage) — real chips, but with
  per-module reliability maps and timing violations that a shipping system could not
  ethically or safely standardize on.
- **Single-core judgment:** exactness-critical campaign kernels (keys, pointers, traversal
  IDs — the T2 class) are safe under regime (a) *in principle* (digital outputs) but have
  no silicon to test on; regime (b) is a laboratory phenomenon. The "precision cost" of this
  lane is therefore not an error rate but an *engineering-unpriced risk*: every end-to-end
  number in the lane omits refresh/RowHammer-mitigation interference.
- **Honest band:** not quantifiable without silicon; flag as the lane's standing caveat.
- **Cheapest falsifier:** run a ComputeDRAM-style AAP under an active TRR/refresh stream on
  one DDR4 module and count disturbed cells adjacent to co-activated rows (hours of
  lab time; no new hardware).

### E5 — Dracc-class in-DRAM TCAM: the associative-search lane is the one shaped like our KV kernels — and its numbers are unverifiable
- **Evidence class:** [ACADEMIC — existence and mechanism verified at search level;
  quantitative results NOT verified this session and NOT reproduced here]. Dracc
  (ISCA'20): builds an in-DRAM ternary-CAM from Ambit's multi-row-activation primitives,
  giving associative (parallel match) compute; search-level summaries of the paper record
  its evaluation baselines as Ambit, DRISA, and a Kaby-Lake CPU. **Numbers withheld per
  rule (4):** I could not reach a primary source for its speedup figures in three attempts.
- **Mechanism/novelty:** associative match is the one PUD primitive whose *work unit*
  matches the campaign's probe kernels (D7/L7: probe = find). An in-DRAM TCAM answers
  "does this key's bit-pattern exist in this row" in one multi-row activation — a
  work-deletion (Law-3) mechanism on the probe itself, not a latency-hide. This is the
  only PUD shape that could in principle interact with the campaign's miss-throughput-bound
  probe regime (L7) rather than its latency regime.
- **Single-core judgment:** same D12a-08 form-compliance; but the mimetic boundary applies
  exactly as in D12b-3 (NeuroPilot): the key space must be physicalized into rows (hash
  tables with pointer chains do not map; fixed-shape open-addressing tables might), and
  every *result* (a row index) still travels back through the channel. Warm-cache probe
  rates of a fair OA table (~9 ns/probe, L7) vs a multi-row-activation class op (tens of
  ns + controller sequencing) means the TCAM win, if real, is on table-scale parallel
  matches, not single sequential probes.
- **Honest band:** unknown — numbers unverifiable this session; prior from the lane's
  pattern (E2/E3): expect the headline to shrink several-fold under a SIMD/OA-hardware
  baseline. Flagged, not banded.
- **Cheapest falsifier:** obtain the ISCA'20 PDF; extract the vs-Kaby-Lake baseline
  configuration (clock, SIMD use) and apply the D12c-2 conversion protocol.

### E6 — End-to-end sequential workloads: the honest existence proof, and its two non-negotiable conditions
- **Evidence class:** [MEASURED, in-paper, simulation environment]. Three independent
  end-to-end results: (a) Ambit journal: database bitmap-index queries **up to 6× avg /
  3×–7× vs SIMD-optimized baselines** under gem5 full-system simulation including
  coherence/copy overheads; (b) bulk-bitwise DB analytics (arXiv:2307.00658, ISPASS-lineage
  2023): **7.46× geomean vs MonetDB-reg** and **4.65× vs MonetDB on the Star Schema
  Benchmark**; (c) PIMDB (arXiv:2203.10486): a full DBMS with bulk-bitwise filter ops.
- **Mechanism/novelty:** the answer to the exclusive question is **yes — in simulation**:
  there are real, end-to-end, sequential-commanded workloads (bitmap index scans, set
  operations, Bloom-filter conjunctions over MB-scale inputs) where in-DRAM bulk ops beat a
  SIMD-optimized CPU baseline on time, not just energy. But the win carries two conditions
  the DB never recorded: (1) **the result must be consumed once** (select/count/aggregate) —
  any feedback into address computation or arithmetic returns the data to the CPU and
  re-collapses the win (E3); (2) **the op chain must run entirely in-DRAM** — a k-filter
  AND-chain issued as one command stream executes bank-parallel with no channel traffic;
  interleaved CPU↔DRAM phases pay the interface walls (D12b-1). The campaign's own batch
  lever measures the same phenomenon in software (batch-k decouples the CPU from latency);
  PUD batch decouples the CPU from *data movement* — Law-3 work-deletion on the
  bandwidth term, so it composes by max() with batch on the throughput axis but is NOT
  redundant with it.
- **Single-core judgment:** honest expected band for a single sequential core on
  general-purpose work: **1.0× for pointer-chasing and arithmetic code** (bit-serial wall,
  E3; dependency wall, E6 condition 1); **~3–7× on the narrow slice** where the program
  spends its time in MB-scale bulk-bitwise filter/set/count phases — DB filter scans,
  Bloom-filter joins, bitset graph operations, sieve-class work — and only if the runtime
  emits whole op-chains. Multiply nothing: the 3–7× is the band *after* the SIMD correction,
  end-to-end, in simulation, on redesigned DRAM.
- **Honest band:** 3–7× [MEASURED-in-sim, three independent papers] on the slice; 1.0×
  general code; energy 35×–257× class [MEASURED-in-paper] — the energy win is robust, the
  time win is conditional.
- **Cheapest falsification experiment (1 day, no hardware):** on the campaign rig, build the
  bulk-bitwise slice of T1/T2 (BFS frontier as bitmap; OA-table Bloom prefilter AND-chain +
  popcount; bitset transitive-closure step). Measure achieved single-core AVX2 GB/s and
  time. Model the in-DRAM arm with published constants (AAP ~45 ns, 8-Kb row, 32 banks,
  SIMDRAM op counts, Ramulator timing) under the two conditions above. Prediction: the
  modeled PUD arm wins only where ≥90% of phase time is bulk-bitwise AND the output is a
  count/select; if the modeled end-to-end gain on our kernels exceeds 2× for a
  control-flow-coupled workload, E3/E6's condition story is wrong.

### E7 — [DROPPED/FLAGGED] "Geminus" (recalled SIMD+PUD hybrid, 2024–25)
- Three search attempts failed to surface any paper by this name. **Dropped per rule (4)** —
  disclosed here so a later worker knows the lane "hybrid CPU-SIMD / in-DRAM op scheduling"
  was attempted and did not verify. The closest verified hybrid is MIMDRAM's MIMD-within-
  subarray + SIMD-within-row-segment model (E1), whose gains (34×/14.3×) are again
  **vs prior PUD**, not vs a CPU — the intra-lane-leaderboard pattern P7-alt1 documented
  for CGRA mappers (E2/E3 there) recurs here: the PUD field's success metric is
  PUD-vs-PUD, and only Ambit's journal version ever priced the SIMD CPU honestly.

---

## TOP-3

1. **The honest vs-CPU+SIMD band for in-DRAM bulk bitwise is 3×–7×, not 32× — and it is
   end-to-end, in simulation, on three independent DB workloads (E2 + E6).** The DB's
   existing Ambit entry ("~30×, not generalizable") is corrected at the source: the 32×
   embeds a scalar baseline; the field's own journal version measured the SIMD-corrected
   number. This is the same strawman-to-fair-baseline collapse the campaign measured in
   rt-c5, now found in the PIM/PUD literature. [MEASURED-in-paper, simulation environment]
2. **The bit-serial arithmetic wall (E3): in-DRAM add/mul is per-bank scalar-CPU parity**
   (5 AAP + 3 AP per bit-iteration, ~hundreds of DRAM row-ops per 64-bit add) — so the
   lane's value for general single-core work is confined to exact bulk logic + match +
   copy, i.e., bitmap/set/Bloom/TCAM-shaped phases whose result is consumed once. General
   single-core code: 1.0×. The MB-scale filter/count slice: ~3–7×. [MEASURED op counts +
   MODEL derived arithmetic]
3. **The lane's decisive weakness is institutional, not technical: nothing ships, every
   end-to-end number is simulated, and the field's own comparisons are PUD-vs-PUD (E1/E7).**
   On the same energy budget the case is strong (35×–257× classes) — a genuine energy win —
   but for *time* on a single sequential core, the only existence proof is a DRAM redesign
   that no vendor has announced. The one-day falsifier in E6 (modeled PUD arm vs measured
   AVX2 on our own kernels) is the cheapest way to convert this from literature claims to
   campaign evidence.

## What I could not verify (dropped or flagged)

- **Dracc's quantitative results** (ISCA'20) — no primary source reachable in three
  attempts; mechanism logged, numbers withheld (E5).
- **"Geminus"** — recalled but unverifiable; dropped (E7).
- **The "up to 4.1× even when the working set fits in cache" Ambit figure** — appears in the
  2024 survey's summary; the underlying paper context could not be re-derived this session;
  carried as [ACADEMIC, secondhand] and deliberately not used in any band.
- **Refresh/RowHammer-interference costs of multi-row activation** — existence argued from
  mechanism and the ComputeDRAM/DSN'24 literature; no quantified interference number found;
  flagged in E4 rather than banded.
