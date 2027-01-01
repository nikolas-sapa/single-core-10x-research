# P7-ua6 — Register-file and renaming capacity as a batching constraint: PRF sizes on Firestorm/Zen4/Golden Cove, measured RF pressure of batched dependent-load kernels, spill-on-batching, and move elimination

**Worker:** P7-ua6 (Phase 7, frontier-specialist wave, worker 6 of 6, microarchitecture frontier — FINAL wave).
**Date:** 2027-01-01. **Output:** this file only (no git, no other files).
**Assigned question:** is register capacity the hidden ceiling on software batching
depth? — decomposed into (a) shipped PRF/renaming capacities (Firestorm, Zen 4,
Golden Cove), (b) measured RF pressure (live-value counts) of K=8/16 batched
dependent-load kernels, (c) spill-on-batching risk, (d) move-elimination effects.

---

## DECONFLICTION HEADER

**Read before writing:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (D2E3-6's
store-queue sizing, D2E5-5, D3M2-3, D2E4-1/2), `phase7/RECONCILIATION.md`, and
sibling reports `P7-ua1.md`…`P7-ua5.md`.

**Grep-verified absence of my lane in the DB and in all five sibling reports:**
no entry anywhere covers the physical register file, the renaming stage as a
capacity limit, architectural-register pressure of batched code, spill
frequency, or move elimination. The lane partitions cleanly:

| Sibling | Their lane | Why my lane is distinct |
|---|---|---|
| ua1 | branch-prediction accuracy | registers appear only as RUNLTS's *predictor input*, not as a capacity structure |
| ua2 | front-end delivery/width | fusion "fewer ROB/PRF entries" noted in passing; PRF capacity never staged |
| ua3 | speculation/recovery | recovery *arithmetic* (squash costs), not rename capacity |
| ua4 | execution-window scaling | ROB/scheduler capacity; PRF appears only inside D2E5-5/D2E3-7's sensitivities lists (register *reclamation*), never as a shipped-capacity datum |
| ua5 | LSU/queueing | LQ/SQ/SB capacities; explicitly *not* the register side |

**Campaign cross-links (not re-researched, used as anchors):** E-BDL's batched
pass keeps "8 register-resident lane cursors" in SSA and measured **1.13×**
over the stack-array-staged hand form — the in-campaign proof that staging
batch state through memory (i.e., letting it spill) costs real throughput.
E-law2x's two-loop kernel measured a **non-monotone batch-depth peak (k=16)**
that its own §3 could not fully attribute. This report supplies the missing
candidate mechanism for both.

**Dropped for non-verifiability (per rules):**
1. The search-synthesis claim that "spill instructions are 35% of dynamic
   loads/stores on average" — the figure appears only in a search synthesis of
   an unidentifiable measurement study; the underlying primary was not
   retrievable. Dropped; my own asm census below is the spill-frequency datum
   actually booked.
2. Firestorm's exact PRF size — Dougall Johnson's own numbers are estimates he
   marks with "?"; booked with the flag, never without.
3. Zen 5's integer-PRF exact count — only a secondary characterization
   ("~16 more entries than Zen 4, frequently full", Chester Lam, Chips and
   Cheese) exists; booked as flagged secondary, no invented number.
4. The historical "Apple M1 PRF = ROB" blog conflations — dropped (same class
   as ua4's dropped 2300-entry-ROB artifact).

**Search log:** 11 successful web searches (3 HTTP-429s, retried after backoff)
+ 4 primary documents fetched and read locally: Farkas/Jouppi/Chow HPCA'96 PDF
(full read), AMD Zen 4 Software Optimization Guide PDF 57647 (full read of the
renaming/PRF sections), Chips and Cheese "Zen 4 Part 1" (full read), Dougall
Johnson's Firestorm overview (full read). All quantitative claims come from
those primaries, from the sibling reports, or from the local measurement below.

---

## THE PICTURE IN ONE PARAGRAPH

The answer to the assigned question is **no — physical register capacity is not
the hidden ceiling on batching depth — but only because a smaller, more visible
ceiling fires first: the *architectural* register file, through the compiler's
register allocator.** Shipped physical register files are enormous relative to
what batched dependent-load kernels demand: Zen 4's integer PRF is 224 entries
(AMD SOG), Golden Cove's 280 (Chips and Cheese), Firestorm's estimated ~380–394
(Johnson) — while a K-lane batched chase needs only ~2K+5 live values, i.e. 37
at K=16. Renaming cannot rescue the gap because spills are *compiler-chosen*
stack traffic that renaming never sees. Measured on this machine (Apple clang,
arm64 + x86-64 cross-compile, K-sweep of the campaign-shaped chase kernel):
the hot loop is **spill-free at K=4 and K=8 on AArch64**, has **14 stack ops at
K=16**, and **102 at K=32** — while x86-64, with 16 GPRs, **already spills 5 of
8 accumulators at K=8**. So register-resident batching saturates at
K≈12–13 lanes on AArch64 and K≈5–6 on x86-64, and everything beyond that pays a
per-iteration spill tax that competes with the very MLP the batching is buying.
This lines up with the campaign's unexplained non-monotone k=16 batch-depth peak
(E-law2x) and explains why E-BDL's SSA-register form beat stack-array staging by
1.13×. Move elimination (shipped on all reference cores) makes lane-setup moves
free and PRF-charge-free but does not move the architectural ceiling. Practical
consequence for BatchedDependentLoad: K is register-budgeted, not heuristic —
and the three known batching-depth constraints (latency-bandwidth k·d, C3's
residency k×, and now register pressure 2K+5) should be checked in that order,
because registers bind first.

---

## ENTRIES

### P7U6-1 — The 2026 shipped renaming-capacity map: PRFs are 224–394 entries, generously sized, and demonstrably NOT what binds batched kernels — but they do bind giant-window code before the ROB does

- **Staged by:** P7-ua6. **Label:** [SPEC (AMD SOG) + MEASURED (third-party reverse engineering on real silicon)]. **Tier:** reference-capacity anchor (the report's hardware half).
- **Mechanism/findings (per-core, all single-core-pure):**
  - **AMD Zen 4** (Software Optimization Guide 57647, primary): integer PRF **224 registers**, "up to 38 per thread mapped to architectural state or micro-architectural temporary state; the remaining registers are available for out-of-order renames"; flags in a **separate** flag PRF (~108 free for out-of-order flag renames, renamed separately since Zen 3); FP/vector PRF 192. Zen 3: int 192, FP 160. Zen 5: modest int growth (~+16 entries per the secondary characterization) with an 8-wide renamer; the same source notes Zen 5's int RF "frequently full."
  - **Intel Golden Cove** (Chips and Cheese dissection): int PRF **280**, FP/vector 332, ROB 512 — and the key measured insight: Golden Cove's **measured reordering capacity for dependent integer adds is limited by lack of integer registers** ("more likely to have its reordering capacity limited by lack of integer registers… and less efficient at using its physical register file"); Zen 4's measured reordering capacity was 202 integer adds (ROB 320 — so 22 non-speculative results + capacity split between RF and ROB).
  - **Apple Firestorm** (Dougall Johnson, M1 buffer-size tool, estimates flagged "?"): int PRF **~380–394**, FP/SIMD ~432, flags ~128; in-flight renames ~623, coalesced retire queue ~330. Firestorm's PRF is *larger* than its retire structures — i.e., Apple sized renaming above commit, the opposite of AMD.
  - **The general law** (Travis Downs, "Performance Speed Limits"): each destination-producing instruction holds a physical register until retirement, so a core whose whole ROB produces destinations needs PRF ≈ ROB; **in practice the rename/PRF limit is hit before the nominal ROB limit** whenever live-value density is high — which is precisely the batched-kernel shape (every lane's cursor and accumulator is a long-lived destination).
- **Novelty vs DB:** ua4 catalogued the ROB timeline (224→630) and D2E3-6 the store-queue sizing; the *register*-file capacities, the flags-PRF split, the AMD-vs-Apple sizing-direction difference, and the "PRF binds before ROB" law were never staged.
- **Single-core:** exact — all structures per-core; nothing here needs a second thread.
- **Honest band:** not a speedup entry — a capacity anchor. It caps every future "grow the PRF" proposal: vendors already ship 224–394 int entries, and the Farkas cycle-time law (P7U6-5) says growing further is self-defeating. For batched-kernel live-value counts (P7U6-2: ≤ ~37 at K=16), **physical capacity is ~6–10× over-provisioned ⇒ 1.0× as a lever**.
- **Cheapest falsifier:** none for the quoted capacities (primary/vendor sources); the "PRF binds before ROB" law is falsified on our kernels by the P7U6-2 census if spilled code never appears at any K the campaign uses (it does at K=16+ on AArch64 — but from the *architectural* allocator, not the PRF; that distinction is the whole point).

### P7U6-2 — MEASURED (this session, campaign silicon class): RF pressure of K=4/8/16/32 batched dependent-load kernels — spill onset between K=8 and K=16 on AArch64, between K=4 and K=8 on x86-64

- **Staged by:** P7-ua6. **Label:** [MEASURED — local asm census, Apple clang 21 -O2, arm64 + x86-64 cross-compile; one kernel class (hash-bucket → linked-list chase with K lanes), campaign-shaped]. **Tier:** the report's core measurement; first quantitative RF-pressure profile of the batching transform.
- **Method:** the campaign-shaped batched chase (outer probe loop; per-group init of K cursors from `head[hash(probs[i+j])]`; batched walk `if (cur_j != -1) { s_j += val0[cur_j]; cur_j = nxt[cur_j]; }` with live-or backedge — the same shape as E-BDL's transformed loop, written with per-lane scalars via an X-macro so every lane state is an SSA-visible variable). Compiled at K ∈ {4, 8, 16, 32}, disassembled, and the innermost (Depth-2) batched walk loop isolated by label+back-edge tracing; counted stack-relative (sp/x29 on arm64, %rbp/%rsp on x86-64) load/store ops inside it.
- **Results (hot-loop census):**
  - **AArch64 (arm64):** K=4: **0 spill ops**, 8 memory loads (4×val0 + 4×nxt). K=8: **0 spill ops**, 16 loads — all 8 cursors and 8 accumulators register-resident (cursors w14/w16/w0/w3/w5/w7/w27/w10 + shared scratch x20), and clang additionally fused the live-or test into 8 conditional back-edges. K=16: **14 stack ops** (7 spill/reload slot pairs plus pointer reloads) — the allocator ran out of architectural GPRs. K=32: **102 stack ops** — the batched loop is now partly memory-staging code.
  - **x86-64 (cross-compiled):** K=4: **0 spills**. K=8: **5 of 8 accumulators spilled** (stack slots −72/−80/−88/−96/−104(%rbp), reload+spill per lane per iteration); all 8 cursors still register-resident.
- **The live-value model that predicts it:** a K-lane batched chase holds **K cursors (int32) + K accumulators (int64) + 4–6 pointer/base/invariant values ≈ 2K + 5** live values. AArch64's allocatable integer pool is ~27–29 (31 GPRs minus SP/x29/x30 and platform reservations) ⇒ spill onset at **K ≈ 12–13**; x86-64's is ~14–15 (16 GPRs minus RSP/RBP) ⇒ onset at **K ≈ 5–6**. Measured onset (between 8 and 16 on arm64; between 4 and 8 on x86-64) brackets both predictions exactly.
- **Novelty:** the DB prices batching's *benefit* extensively (11.6–18.2×; k-sweeps) but never its *register cost*. This is the first measurement of where the campaign's own transform changes codegen character, and it splits the K-axis into a register-resident regime (K ≤ ~12 arm64 / ~5 x86-64) and a spill-taxed regime.
- **Single-core:** exact (compiler codegen on one thread).
- **Honest band:** the census itself is not a speedup; it *prices a risk*. In the spill-taxed regime each lane-iteration adds 2 stack memory ops (L1-resident, 4–5 cycles pipelined) against the batched loop's ~6 useful ops/lane — a meaningful issue-slot and load-port tax **when the loop is not already miss-stalled** (consistent with the L7 law: in miss-throughput-bound regimes spilled loads hide under the misses; in the L1/L2 regime they don't). Expected end-to-end effect: 0 in the register-resident regime; **up to ~5–15% on the batched loop in the L1/L2 regime at K > onset** [MODEL from the op mix; not measured end-to-end this session].
- **Cheapest falsifier (½ day, rides any existing A/B):** recompile the campaign's existing K=16 arms with the accumulator type narrowed (int64→int32 where semantics allow — halves accumulator pressure) or K=12, and check the same census: predicted spill-count drop to ~0 at K=12 on arm64; if K=12 still spills, the 2K+5 model is wrong and the census must be redone per kernel.

### P7U6-3 — VERDICT: register capacity IS a real ceiling on batching depth — but it is the *architectural* register file acting through the register allocator, not the physical PRF, and it is neither hidden nor unfixable

- **Staged by:** P7-ua6. **Label:** [MODEL on MEASURED anchors (P7U6-1, P7U6-2) + campaign measurements (E-BDL, E-law2x)]. **Tier:** the assigned question, answered.
- **Mechanism (the full causal chain):** software batching at depth K converts K independent chains into K live register values (×2 for cursor+accumulator). Hardware renaming can compress *false* dependences but can do nothing about *compiler spills*: a spilled value is stack traffic, and the hardware never renames stack slots — the 224–394-entry PRF is unreachable to a value the allocator has already written to memory. So the effective batching-depth ceiling is **⌊(allocatable architectural registers − loop state)/2⌋ ≈ 12–13 lanes on AArch64, 5–6 on x86-64**, and beyond it the transform's cost side grows (spill loads/stores per lane per iteration) while its benefit side saturates (MLP bounded by MSHR/queue capacity, L7 law; latency-bandwidth k·d).
- **Three independent confirmations that the ceiling is architectural, not physical:**
  1. **P7U6-2's census** — spills appear exactly where the architectural pool runs out, two ISA-widths apart (arm64 vs x86-64), on identical source.
  2. **E-BDL's measured 1.13×** — the automated pass's SSA-register-resident form beat the hand-written stack-array-staged form *at the same K=8*: staging batch state through memory (the manual C form) is measurably worse than keeping it in architectural registers. That is the spill tax measured from the other side.
  3. **E-law2x's unexplained non-monotone batch-depth peak** — the class-matched two-loop kernel's composition gain peaked at k=16 and *fell* at k=32 (1.29×→1.19×) with no attribution in its §3. P7U6-2's census gives a candidate mechanism: k=32 sits deep in the spill-taxed regime (102 stack ops in my census), so part of the k>16 loss is register pressure, not only MLP saturation [MODEL — their kernel was not censused; flagged as hypothesis].
- **What it means for BatchedDependentLoad (the designed pass):** K must be a **register-budgeted parameter**: K_max ≈ ⌊(allocatable GPRs − live loop state)/2⌋ for the target ISA and kernel shape (≈12 on AArch64 for this kernel class, ≈5 on x86-64), not a fixed 8/16. The campaign's measured-best K=16 (manual form) sits *just past* AArch64's onset — consistent with it winning anyway in the DRAM regime (spill loads hide under misses) and with the k=16 peak being schedule-dependent (E-law2x's finding d).
- **Relation to the other batching-depth constraints — the ordering law:** batching depth is bounded from three independent sides: (1) **latency-bandwidth** (k·d, the iso-in-flight criterion), (2) **cache residency** (~k×, C3's law), (3) **architectural registers** (~2K+5, this report). For L1/L2-regime kernels on x86-64, registers bind first (K≈5); for DRAM-regime kernels on AArch64, registers bind around K≈12–13, residency and bandwidth bind later. **Do not multiply the three; take the min of the implied K bounds, then the max of the (already measured) speedups at that K.**
- **Honest band:** correctness of the K choice is worth the difference between the register-resident and spill-taxed regimes: **≤1.0–1.15× on top of already-measured batching** (the campaign mostly already operates in the resident regime); choosing K beyond the budget on x86-64-class ISAs can forfeit **5–15% of the batching gain** in non-DRAM regimes [MODEL].
- **Cheapest falsifier (1 day):** take the campaign's K=16 arm on the x86-64 box (where K=16 is deep in the spill-taxed regime), rebuild at K=6 and K=16, and compare under the campaign protocol in the L1-regime table size. Prediction: K=6 ≥ K=16 there, while K=16 ≥ K=6 in the DRAM regime. A violation (K=16 wins everywhere) means spills hide under misses even at L1 — the band collapses to ~1.0× and the constraint only matters for x86-64 small-K cases.

### P7U6-4 — Move elimination in 2026: shipped on every reference core, PRF-charge-free, throughput-limited on Intel — and worth ~1.0× to batching

- **Staged by:** P7-ua6. **Label:** [SPEC (AMD SOG) + MEASURED (third-party microbenchmarks: Travis Downs / Agner Fog lineage, Chips and Cheese). **Tier:** mechanism-state entry (the DB has zero move-elimination entries; grep-verified).
- **Mechanism/findings:** register-to-register moves are eliminated at rename: Intel since Ivy Bridge (integer + vector; Skylake→Redwood Cove only when src≠dst), AMD Zen 1–4 for integer and vector (the Zen 4 SOG's own "Dependency removal" section instructs compilers to use it), Apple Firestorm issues register-renamed `mov` as **zero uops** (Johnson's dissection, already cross-referenced in ua2's fusion entry). The cost side, often unstated: elimination resources are finite on Intel — eliminated moves are handled via a **move-defect/move-elimination-capable renaming mechanism with limited per-cycle and per-window capacity** (Downs: "limited by microarchitectural resources"; eliminations can be lost), while AMD's is "generally always applied" and **carries no PRF charge at all** (multiple architectural registers point at one physical register — Zen 4 SOG; C&C confirms zeroing idioms likewise allocate no register, with the Zen-3+ exception that 128-bit XMM zeroing *does* eat a vector register). Golden Cove additionally eliminates `mov r,0` and folds small-immediate adds without ALU use.
- **Effect on batching specifically:** lane setup/teardown in the batched form is a handful of register copies per group (not per iteration), and zeroing/phi-setup idioms at group boundaries are exactly the idioms the renamers eliminate — so the batched loop's *steady state* (the 2K+5 live values) is untouched by move elimination. The one place it matters: x86-64's spilled accumulators add reload→use moves that are *not* eliminable (memory operands), so move elimination does not soften the spill tax either.
- **Honest band:** **1.0×** on the campaign's batched kernels — the mechanism is shipped, already harvested by the compilers we benchmark against, and orthogonal to the architectural ceiling (it saves PRF entries and issue slots, never architectural registers). Its campaign value is defensive: it caps any future proposal that prices lane-setup moves as a cost.
- **Cheapest falsifier:** none needed beyond the primaries quoted; a measurable batching-relevant effect would require lane-setup moves *inside* the hot loop, which the SSA form does not generate (verifiable in the P7U6-2 census artifacts — zero `mov`-class ops per lane in the arm64 walk loop).

### P7U6-5 — The hardware-side law that explains the 224–394 PRF sizes: Farkas/Jouppi/Chow (HPCA'96), read as the reason "grow the PRF" is a dead lever — and the 32-register rename-deadlock bound that makes the architectural ceiling hard

- **Staged by:** P7-ua6. **Label:** [ACADEMIC, primary PDF read in full]. **Tier:** bounding-law entry (regulates every future register-capacity proposal in the DB).
- **Mechanism/findings (from the primary):**
  1. **The deadlock bound:** "there are at least 32 live registers… with fewer than 32 physical registers, the system will become deadlocked" for a 32-virtual-register program — renaming needs headroom to kill a mapping (two physical registers for one virtual at some point). This is why *every* ISA register added buys ~1 physical entry of mandatory floor and why the architectural pool, not the PRF, is where register pressure actually bites.
  2. **Live registers grow with window size** (dispatch-queue growth → more out-of-order issue → destinations held longer for precise exceptions), and the **precise-exception overhead in registers vanishes above 80 entries (4-issue) / 160 entries (8-issue)** — 2026 cores (224–394) are past both points for *conventional* code.
  3. **The cycle-time law:** BIPS-vs-PRF-size curves have an interior maximum — "for register files larger than these maxima, the increasing register file cycle time negatively impacts the machine cycle time"; and 8-issue buys only ~20% over 4-issue *because* the RF access time grows. This is why vendors stopped at 224–394: PRF access latency sits on the wake-up/forwarding critical path, and the two-level-RF line (MICRO'01, Cornell — 80 active L1 registers reach IPC 1.63 vs 1.65 at 140 single-level) confirms only ~80–140 entries are *hot* at any instant for conventional code.
- **Novelty:** the DB's register-reclamation material (D2E5-5, D2E3-7) covers *mechanisms*; the sizing *laws* (deadlock floor, 80/160 precise-exception points, cycle-time maxima) and their implication for 2026 silicon were never recorded. They explain the observed capacities (P7U6-1) as optima, not accidents — and thereby close "bigger PRF" as a campaign lever with the literature's own numbers, exactly as ua4 closed "bigger window."
- **Single-core:** exact.
- **Honest band:** **1.0×** — no unharvested capacity. The bound's active content for us is negative: since the PRF is sized at its cycle-time optimum, *software* (batch depth, spill hygiene) is the only knob on the register axis.
- **Cheapest falsifier:** none for the historical claims (primary-read); the 80/140-hot-entries figure would be falsified by a modern profiling study showing >200 simultaneously-hot physical registers on conventional code — none found in 1996–2026.

### P7U6-6 — SYNTHESIS: the batching-depth constraint stack, now complete — and the answer to "is register capacity the hidden ceiling?"

- **Label:** [MODEL composed from MEASURED parts, booked per house rules (min of K-bounds; max of speedups; no products)]. **Tier:** the assignment's synthesis, with the constraint stack the campaign should encode in BatchedDependentLoad.
- **The stack (batching depth K is bounded by, in order of typical first-binding for the campaign's kernels):**
  1. **Architectural registers (this report): K ≤ ⌊(allocatable GPRs − state)/2⌋ ≈ 5–6 (x86-64) / 12–13 (AArch64) per live accumulator set.** Hard, compiler-visible, measurable in 5 minutes by an asm census; violating it silently converts lanes into stack traffic. [MEASURED + MODEL]
  2. **Latency-bandwidth (k·d, iso-in-flight):** binds in the DRAM regime; measured non-monotone peak ~k=16 (E-law2x). [MEASURED]
  3. **Cache residency (~k×):** C3's law — hugepage-class layout × batch-32 composes at only ~1.2×. [MEASURED]
  4. **MLP/MSHR/queue capacity:** ua5's LSU map — the asymptote batching approaches but never exceeds. [MEASURED]
- **The verdict, stated plainly:** **register capacity is *a* ceiling on batching depth and it is real, measurable, and currently unpriced by the campaign's pass — but it is not hidden (it shows up as spill instructions in any disassembly) and it is not the *physical* register file (which is 6–10× over-provisioned for batched kernels).** It is the architectural register file acting through the allocator. On the ISA the campaign mostly measures on (Apple silicon, AArch64), the measured K=8 pass and K=16 manual form both sit at or just past the onset — so the constraint is *live* for BatchedDependentLoad's parameterization, worth up to ~1.15× of recovered batching efficiency in non-DRAM regimes and a correctness-of-expectation fix everywhere. On x86-64 targets it binds at K≈5–6 and changes the optimal K by 2–3×.
- **Portfolio consequence:** no new multiplier — this entry *protects* the measured batching numbers from being over-extrapolated (the 13.7×/14.8× claims were all taken at K≤16 on AArch64 where spills are zero-or-thin) and adds one parameter rule to the designed pass. Consistent with the ua-frontier's converging verdict: the register axis, like prediction, delivery, windows, and LSU queues, offers caps and hygiene rules — the multipliers live in the algorithm/representation lanes.

---

## TOP-3

1. **P7U6-2 — The measured spill-onset profile of the campaign's own transform: batched dependent-load loops are spill-free at K=8 on AArch64 (16 register-resident lane values) but spill at K=16 (14 stack ops) and heavily at K=32 (102); x86-64 already spills 5 of 8 accumulators at K=8.** First quantitative RF-pressure profile of software batching; measured live-value model 2K+5 matches architectural-register pools at both ISA widths.
2. **P7U6-3 — The verdict: register capacity IS a real ceiling on batching depth, but it is the *architectural* register file (via the allocator), not the physical PRF (224–394 entries, 6–10× over-provisioned) — so renaming cannot help, K must be register-budgeted per ISA (≈12–13 AArch64 / 5–6 x86-64), and this constraint plausibly explains part of the campaign's unexplained non-monotone k=16 batch-depth peak (E-law2x) while independently confirming E-BDL's measured 1.13× SSA-vs-stack-staging win.**
3. **P7U6-5 — The Farkas HPCA'96 sizing laws, finally in the DB: the 32-register rename-deadlock floor, the 80/160-register precise-exception saturation points, and the cycle-time interior maximum that explains why vendors ship 224–394 entries and no more** — closing "grow the PRF" as a lever with the literature's own numbers and making software batch-depth hygiene the only remaining knob on the register axis.

---

## Sources

- ● Farkas, Jouppi, Chow, *Register File Design Considerations in Dynamically Scheduled Processors*, HPCA 1996 (PDF fetched and read in full: 32-register deadlock bound, live-register vs dispatch-queue growth, 80/160 precise-exception points, cycle-time maxima, 4→8-issue ~20%).
- ● AMD, *Software Optimization Guide for AMD Zen 4 (57647)* (PDF fetched and read in relevant part: int PRF 224, ≤38/thread architectural, separate flag PRF ~108 free, FP PRF 192, "Dependency removal"/move-elimination section).
- ● Chips and Cheese, *AMD's Zen 4, Part 1: Frontend and Execution Engine* (fetched and read: int RF 224/192/280 Zen4/Zen3/GoldenCove table; FP 192/160/332; ROB 320/256/512; Zen 4 measured reordering capacity 202 int adds; Golden Cove register-limited reordering; renamer tricks incl. no-PRF-charge eliminated moves and zeroing; Zen 3+ 128-bit XMM zeroing exception; 6-wide renamer).
- ● Dougall Johnson, *Apple M1: Firestorm Overview* (dougallj.github.io/applecpu/firestorm.html, fetched and read in full: int PRF ~380–394? (estimate, author-flagged), FP/SIMD ~432?, flags ~128, in-flight renames ~623, coalesced retire queue ~330, register-renamed mov = zero uops).
- Travis Downs, *Performance Speed Limits* (PRF≈ROB requirement, "rename limit hit before ROB limit", Intel move-elimination resource limits) — cross-referenced from P7UA2's citation, re-verified for the renaming-limit content.
- Chester Lam (Chips and Cheese), *AMD's Ryzen 9950X: Zen 5 on Desktop* (secondary, flagged: Zen 5 int RF ≈ Zen 4 + 16 entries, frequently full; 8-wide renamer; vector RF 384).
- Cornell (Aboulenein et al. line), *Reducing the Complexity of the Register File in Dynamic Superscalar Processors*, MICRO 2001 (two-level RF: 80 L1 registers ≈ 140 single-level at IPC 1.63/1.65).
- Move-elimination shipping map: Agner Fog/Travis Downs/Stack Overflow cross-checked syntheses (Intel IB+; AMD Zen 1–4 int+vector; eliminations src≠dst; movzx not eliminated).
- Search-synthesis register-pressure material (unrolling tradeoffs, spill-frequency percentages) — used for direction only; unverifiable numbers dropped per rules.
- **Local measurement (this session):** `/tmp/rf_pressure/batch{4,8,16,32}.s` + `x86_batch{4,8,16}.s` — Apple clang 21.0.0, -O2, arm64 + x86-64 cross-compile of the campaign-shaped K-lane chase kernel; asm census of stack-relative memory ops inside the Depth-2 batched walk loop (method: label + back-edge tracing). Scratch artifacts only; not committed to the repo.
- Campaign internal: `phase7/reports/E-BDL.md` (K=8 pass, SSA cursors, 1.13×); `phase6/e-law2x.md` (k-sweep, non-monotone k=16 peak); `phase6/c3-comp.md` (residency law); `FINDINGS_MAP.md` (L7 law); sibling reports P7-ua1…ua5 (deconfliction + ROB/LSU capacity maps).
