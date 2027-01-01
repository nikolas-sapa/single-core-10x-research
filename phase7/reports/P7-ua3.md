# P7-ua3 — Speculation beyond branches on one core: value speculation, memory-dependence speculation, runahead/lookahead engines, and the price of recovery

**Worker:** P7-ua3 (Phase 7, frontier-specialist wave, worker 3 of 6, microarchitecture frontier).
**Date:** 2027-01-01.
**Assigned question:** speculation beyond branches on one core — status of value speculation, memory-dependence speculation in shipping cores, hardware ELF/runahead for latency-bound code, checkpointing/recovery costs; what is honestly recoverable in software-visible terms, and what did hardware research abandon and why.

---

## DECONFLICTION HEADER

**Read before writing:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division-2 execution sections in full: D2E-3/D2E-5, D2E2-1…9, D2E3-1…7, D2E5-4/5, D3M-1/D3M-2, D3M2-1…3, D9H2-6), `phase7/RECONCILIATION.md`, `phase7/AGENT_LEDGER.md`, sibling reports `P7-ua1.md` / `P7-ua2.md`.

**Already in the DB — NOT re-logged here, only cross-referenced:**

| Existing entry | Content | Relation to this report |
|---|---|---|
| D2E2-1…9 | Runahead family, AVD deltas, DVR/SVR revival, iCFP, Sun Rock, Apple LAP (SLAP) | My runahead lane is covered at mechanism level; I add only the industry-absence verification and the security-abandonment datum |
| D2E3-1…5 | Store sets, successors, Bloom-filtered disambiguation, shipped-MDP bounding claim ("shipped since 2006, gain never isolated") | U3-1 supplies the isolation that entry says is missing (measured-by-subtraction costs + silicon dissections) |
| D2E3-7 | Checkpoint recovery: TACO'04/'10 four sensitivities | I add the value-speculation recovery ladder (HPCA'14) and shipping-silicon flush/window measurements |
| D2E5-4 | Value-prediction exclusion-zone audit (post-2015 VP = single digits; Apple LVP existence) | My value lane goes past it: the *death mechanism* (recovery arithmetic) and the internals of the two surviving instantiations (FLOP, Ravenel); no re-litigation of the zone |
| D2E5-5 | Firestorm 3-cycle load→load forwarding | Treated as the reference-silicon baseline throughout |
| D3M-1/D3M-2 | Stable-load reuse (Constable), in-flight duplicate merging | Value *reuse* (architectural), distinct from value *speculation*; boundary cross-referenced |
| D10B-5 | HLS speculative versioning transposed to software | The compiler-side sibling of U3-7; cross-referenced, not re-logged |
| E9' (pending, FINDINGS_MAP) | "speculative dependent load, Ravenel HPCA'25" | U3-3 supplies the primary source: "Ravenel" is a *person* (P. Ravenel), first author of the HPCA'25 in-order VP paper |

**Dropped-for-verifiability disclosures (per rules):**
1. **"ELF" resolved, not guessed:** the only architecture mechanism named ELF in the literature is *Elastic Instruction Fetching* (Perais et al., HPCA 2019) — a front-end delivery mechanism (+3.7–5.2% IPC), **not** a latency-tolerance engine. It belongs to ua2's delivery lane and is already subsumed by its ≤5% front-end residual cap. No pre-execution/runahead mechanism named ELF exists in the searched 1996–2026 literature (the acronym also appears unresolved in `phase6/d1-front3.md`'s overlap check, where the fetch-delivery reading is the only one that resolves). Entry U3-6, not silently dropped.
2. The search-synthesis claim that JIT deoptimization *events* cost "2–20× per function invocation" — only blog/documentation phrasing, no primary measurement found; dropped. The primary-measured guard-check overhead (~8%, IISWC 2021) is kept.
3. Exact LVP table sizes on M4: kept at verified granularity (72 addresses, ≤4-byte loads, ~250-load training); no guessed table sizes.
4. E-CD1's checkpoint-abort raw data exists (`phase7/raw/e_cd1_ckpt_abort*.csv`) but its report has not landed per the ledger; per campaign rules I derive no numbers from it — flagged as the campaign's own pending datum on the recovery ladder.

**Search log:** 12 successful web searches (2 HTTP-429s, retried with backoff) + 6 primary PDFs fetched and read locally (Ravenel HPCA'25, MASCOT HPCA'25, SSBench 2026, FLOP USENIX Sec'25, Perais & Seznec HPCA'14 — full reads; plus venue/metadata checks). All quantities below come from those primaries or from the DB.

---

## THE PICTURE IN ONE PARAGRAPH

Speculation beyond branches has exactly one mechanism class that ever shipped broadly and cheaply — memory-dependence prediction (MDP) — and its shipping value is now measurable by subtraction: turn it off (SSBD/SSBS) and SPECint drops 10.7–13.9% on x86 and 4.3% on Arm, so the order-side speculation dividend on a modern OoO core is a ~1.1× lever every reference machine already pays for — and AMD even *removed* half of it (Zen 4/5 dropped the store-indexed MDP their Zen 3 had). Value prediction, the only mechanism that attacks *true* data dependencies, died in OoO cores on recovery arithmetic, not prediction quality: the same predictor that gains with 5–7-cycle selective reissue *loses* outright with 20–50-cycle squashes, and below ~85% accuracy the gain nullifies; the only shipped instantiation (Apple's LVP) is deliberately confined to the corner where validation is cheap — constants only, ≤4-byte loads, pointers excluded — while the 2025 design that makes VP viable again (Ravenel et al., HPCA'25) does so only by abandoning OoO execution (in-order + address-validated, structurally zero recovery: +38.4% on an in-order core = 86.7% of a small OoO — it emulates OoO, it does not beat it). Hardware runahead shipped nowhere, ever (Sun Rock cancelled 2009; verified absent through 2026), and its 2020s revival survives precisely because it amputated recovery and became a prefetch daemon whose band is max()-redundant with software batching. The recovery-cost ladder is now measured end to end: 5–7 / 16–20 / 20–50 cycles by mechanism, 330-cycle speculation windows in shipped silicon, ~8% guard overhead for the software analogue that actually ships. **Honest software-visible recovery: no multiplier on the reference core from anything in this lane; the recoverable value is (a) measured caps that bound every E9'/CD-EDGE claim, (b) the recovery-cost design law that software speculation must obey, and (c) confirmation that the campaign's recovery-free levers (batching, BDL) already dominate everything this research line proposed.**

---

## ENTRIES

### P7U3-1 — The value of memory-dependence speculation on shipping cores, isolated at last: turn it off and lose 4–14%; and AMD *removed* half of theirs

- **Staged by:** P7-ua3. **Label:** [MEASURED (subtraction on real CPUs + reverse-engineered shipping silicon) + ACADEMIC (residual)]. **Tier:** honesty anchor for the whole serial-chain portfolio; supplies the number D2E3-5 said was missing.
- **Mechanism:** MDP lets loads issue before prior store addresses resolve; its shipped value was never isolated (D2E3-5: "shipped since 2006, gain never isolated"). Two 2025–26 primaries isolate it from both directions:
  - **Subtraction (shipping tax).** Disabling MDP via SSBD/SSB forces loads to wait for all prior store addresses. On SPECint2017, single-core slowdown of **10.7% (Intel i9-13900K), 13.9% (AMD Zen 3), 4.3% (Arm Cortex-A76)** [SSBench, measured]. This is a *lower* bound on MDP's shipped value (SSBD stalls harder than any real predictor) and the first software-visible number for what memory speculation is worth on the exact silicon class this campaign measures on.
  - **Dissection (what actually ships).** SSBench automatically characterized MDPs on >30 CPUs (Intel, AMD, Arm, Apple, RISC-V). Apple M-series: **SL-S type** (indexed by store *and* load), 3-bit saturating counter, hashed-load-IP tag, table entries **doubled every Apple generation** (8→9+ index bits), MDP state updated even during speculative execution. AMD Zen 3 shipped **two** MDPs (one L-S, one SL-S that also predicted store→load forwarding); **Zen 4 and Zen 5 ship only the L-S one** — a shipped-silicon *removal* of speculation capability, consistent with the forwarding predictor not paying for its verification. AMD's MDP needs 3 mispredictions before it activates (anti-speculation startup bias). Cortex-A72/A73 have no state machine at all (predict dependent until eviction); A76 initializes its counter at 14 and only decrements on independence.
- **Novelty vs DB:** D2E5/D2E3 entries established shipment without numbers; this is the number, plus the Zen 4/5 removal — the order-side echo of AMD's perceptron demotion (P7UA2-4): when vendors had to choose, they shrank speculation machinery.
- **Single-core:** exact — per-core predictor state, one stream.
- **Honest band:** shipping MDP value ≈ **1.04–1.16× on integer code** (inverse of the disable tax; upper-biased by SSBD over-stalling). Research residual above shipped SOTA (MASCOT, HPCA'25): **+1.9% avg IPC, peak 26%** on SPEC2017 — the shipped state is within ~2% of the best known. **Book 1.0× on reference silicon; the 4–14% tax is a cap on any E9'/CD-EDGE claim that treats memory-order speculation as unharvested.**
- **Cheapest falsifier (1 day, rides E-EV2S):** run the campaign kernels with SSBD pinned on vs off. Expected <2% on our store-sparse kernels → lane closed for our class; >10% would reveal hidden store-ambiguity stalls worth a software lever.

### P7U3-2 — The death certificate of value prediction in OoO cores: recovery arithmetic, not prediction quality; below ~85% accuracy the gain nullifies outright

- **Staged by:** P7-ua3. **Label:** [ACADEMIC, primary read in full (HPCA'14); consistent with D2E5-4's post-2015 record]. **Tier:** mechanism-of-abandonment entry — the *why* behind the DB's value-prediction negative.
- **Mechanism:** VP breaks true data dependencies; its killer was never predictor capacity but **what a wrong prediction costs**. Perais & Seznec (HPCA 2014) priced the recovery mechanisms explicitly, same predictor, same pipeline:
  - **Selective reissue** (replay only the dependent wave): ≈ **5–7 cycles** per misprediction; measured benefit **+64 cycles/KI**.
  - **Pipeline squash at execute:** ≈ **20–30 cycles**; the same configuration becomes a net **−86 cycles/KI loss**.
  - **Squash at commit:** ≈ **40–50 cycles**; **−286 cycles/KI**.
  - And the field rule: below **~85% accuracy**, speedup nullifies regardless of coverage.
  Selective reissue inside an OoO core requires cancelling wakeups down the dependence chain faster than the speculative wavefront executes it (the "replay tornado" problem Ravenel et al. recount) — the same machinery D2E3-7/TACO price as the most sensitive mechanism in checkpointed windows. So the mid-2000s abandonment of VP was a *recovery-structure* verdict: the OoO window VP was meant to help is the very structure that makes its recovery unaffordable.
- **Evidence:** primary read (full); headline potential up to ~65% speedup on an aggressive pipeline *with* selective reissue and good predictors — and the sign-flips above with the same predictors. Post-2015 record (D2E5-4): ≤~4% avg IPC, never escaping the arithmetic.
- **Novelty:** the DB holds the verdict (D2E5-4) and the superspeculation ceiling (D9H2-6) but never the causal account. This is it, and it doubles as the design law that explains every surviving instantiation (U3-3, U3-4).
- **Single-core:** exact.
- **Honest band:** on OoO reference silicon, **1.0× — closed**; the recovery-arithmetic band is the reason, now measured.
- **Cheapest falsifier:** none for the historical claim (primary-read); transferable form is U3-3's falsifier.

### P7U3-3 — The two surviving instantiations of value speculation: Apple shipped the validation-free corner; Ravenel (HPCA'25) made recovery structurally zero by abandoning OoO — and still only reaches 86.7% of a small OoO

- **Staged by:** P7-ua3. **Label:** [MEASURED (reverse-engineered shipping silicon, USENIX Sec'25) + ACADEMIC (HPCA'25, full read)]. **Tier:** evidence anchors bounding E9'.
- **(a) Apple LVP — the shipped corner.** The FLOP paper (USENIX Security 2025) reverse-engineered Apple's LVP (M3/A17+): predicts **only constant (repeating) values — not strides**; only for loads **≤4 bytes wide — 8-byte (pointer) loads are excluded by design**; per-PC state for ~72 addresses; reliable activation needs ~250 training loads (confidence spikes at 60/120/180); and a wrong prediction can be consumed for a **speculation window of up to 330 cycles** before detection/rollback. Read as a design confession: industry shipped value speculation only where (i) validation is a constant-compare, (ii) predicted values are never pointers (no speculative address formation — yet stale small values still broke memory safety under speculation, which is the FLOP attack), and (iii) consumers are short chains. The most aggressive speculation mechanism in shipping silicon is the least ambitious member of the 1997–2014 research agenda.
- **(b) Ravenel et al., HPCA 2025** — the paper behind FINDINGS_MAP's pending "Ravenel" lever ("Ravenel" is a person, not a machine): VP built around an in-order 4-issue CVA6-class core (32-entry scoreboard). Address-predicted loads validate **at issue** by comparing addresses (value-cache + address predictor), so the common case has **zero recovery cost**; the direct value predictor (LVP) recovers by replaying **from the scoreboard** — the in-order property makes the replay wavefront trivially outrun speculation. Result: **+38.4% geomean** over the in-order baseline, reaching **86.7% of a 32/32-entry OoO and 46.3% of a 64/32-entry OoO**. Recovery-policy sensitivity measured: flush-based recovery yields 6.1% geomean vs 8.9% with replay — the recovery mechanism alone is worth ~46% relative on the VP gain. META predictor: 54.2% coverage, 97.8% accuracy — coverage-favored, because recovery is cheap.
- **Novelty:** neither the Apple internals nor the Ravenel mechanism is in the DB. Ravenel's design is the E9' "speculative dependent-load" lever reduced to a buildable design point, and the third member of the recovery-family triangle: Elbrus = resolve at commit, Ravenel = validate at issue, CD-EDGE = checkpoint-granular commit.
- **Single-core:** exact for both.
- **Honest band:** on the campaign's OoO reference silicon, **1.0×** — Ravenel's +38% is an in-order core catching up toward, not past, a small OoO. The honest claim for hardware value speculation on serial code is that the best-known design *still lands below a modest OoO window* — so the serial-chain hardware endgame is bounded by the residual between small-OoO and big-window behavior (the DB's 1.5–1.9× CD-EDGE band), never a new multiplier. On in-order/low-power/T3 targets without recompilation, Ravenel-class VP is the strongest known lever: **~1.2–1.4×** [ACADEMIC, sim].
- **Cheapest falsifier (1 day, rides E2f):** on the Sattolo chase kernel, emulate the Ravenel point in software: in-order execution with software-predicted constant node fields and guarded replay, vs the OoO baseline and vs batch-16. If the software-emulated VP recovers <10% of the gap to batching, the design point holds no value for our kernels — whose loads are pointers, exactly the class Apple excluded and address prediction covers only partially.

### P7U3-4 — The recovery-cost ladder, completed: 5–50 cycles by mechanism, 13–17 cycles for control flushes, 330-cycle shipped-speculation windows, ~8% software guard tax

- **Staged by:** P7-ua3. **Label:** mixed [MEASURED] (shipping silicon, third-party microbenchmarks) / [ACADEMIC] (simulator-priced). Extends D2E3-7 (window-management sensitivities) to the speculation-recovery axis.
- **The ladder, in cycles, all single-core:**
  1. **Selective reissue of a dependence chain** (ideal recovery for VP/MDP violations): **5–7** (HPCA'14, sim).
  2. **Control-mispredict flush, shipping silicon, measured:** **~13–14** (Apple M1, third-party microbenchmarks); **~16–17** (Skylake-class; uarch-bench, 10 mispredicts ≈ +360 cycles). Apple's shorter flush = shallower speculative depth behind predictions.
  3. **VP squash at execute / at commit:** 20–30 / 40–50 (HPCA'14) — the sign-flipping region of U3-2.
  4. **Shipped speculative windows:** Apple's LVP consumes a wrong value for up to **330 cycles** before detection — shipping speculation pays at detection, not prediction, and tolerates hundred-cycle error horizons on the narrow corner where it is safe.
  5. **Software analogue, shipped and universal:** JIT guard checks cost **~8% of execution on average** in V8 (IISWC 2021, up from 2–4% in the 2016 study of the older engine — the guard tax *grew* as speculation got more aggressive); deopt events are engineered to be rare because they are expensive (the "2–20× per invocation" folklore figure was dropped for lack of a primary measurement).
  - Campaign-internal: E-CD1's checkpoint-vs-block-abort probe data (`phase7/raw/e_cd1_ckpt_abort*.csv`, fault rates 0–0.2, L2 and DRAM regimes) exists but its report is pending per the ledger — flagged, not derived from.
- **Novelty:** the DB prices checkpoint *window* machinery (D2E3-7) and counts wrong-path work (ua1 P7U-8), but never assembled the recovery ladder itself. It is the binding design law of this lane: every surviving design makes either validation cheap (Apple, Ravenel) or recovery structurally free (Elbrus commit-time resolution, in-order replay, batch-validate), or keeps mispredictions rare enough to amortize (JITs).
- **Single-core:** exact throughout.
- **Honest band:** not a multiplier — a design law: **any speculation whose misprediction rate × penalty exceeds its latency savings is negative**, and shipping silicon operates exactly at that edge.
- **Cheapest falsifier:** E-CD1's report (in flight) is precisely this for the campaign's own design point; the ua1 P7U-8 mispredict-count rider prices the control-flush term on our kernels.

### P7U3-5 — The runahead graveyard, made airtight: shipped nowhere ever; killed by energy economics, now also by security posture; the revival survived only by amputating recovery

- **Staged by:** P7-ua3. **Label:** [MEASURED absence (industry record)] + [ACADEMIC] revival. Cross-ref D2E2-2/3/9, D2E-5; mechanisms not re-logged.
- **Findings:**
  - **Absence verified:** no commercial CPU core ships runahead execution. The one commercial-scale implementation — Sun Rock's hardware scout (checkpoint + scout-thread runahead + early retirement of miss-independent work) — was cancelled with the project in 2009, before tape-out (DB D2E2-9; re-verified against contemporaneous coverage). Nothing in 2010–2026 shipping silicon (Intel, AMD, Arm, Apple, IBM, RISC-V) implements runahead or slice pre-execution. The mechanism with the strongest academic pedigree for latency-bound code (HPCA'03 ~23% IPC on small-window OoO; +27% with AVD on pointer code) has zero shipped instantiations in 20+ years.
  - **Why it died:** the 2000s objection (energy/complexity of a second speculative context) was answered by 2015 — the runahead-buffer family cut runahead energy ~20% with no perf loss (D2E2-2) — but by then the industry's answer to the same problem was simply building bigger windows (Firestorm-class ~600+ entry ROB), which delivered the same hiding cheaper per IPC than a second execution context. Post-2018 a new kill reason appeared that runahead's original literature never faced: **security**. Runahead executes past faults/fences by construction — precisely the property transient-execution attacks exploit — and the modern literature treats uncontrolled runahead as its own hazard class (SPECRUN, arXiv:2312.01832, 2023). A mechanism defined by running past the precise-state boundary is structurally aligned against the post-Spectre mitigation posture every vendor ships.
  - **The revival amputated recovery:** the still-publishing 2020s line (Vector / Decoupled Vector Runahead, MICRO'23, 2.4× avg — D2E2-3) issues no architectural work and needs no recovery: runahead reduced to a prefetch daemon. That is exactly why it survived the graveyard — and why its band collides with software batching (max() booking, already in the DB).
- **Novelty:** adds to the DB the verified shipping absence, the security kill-reason (new since the family's literature was written), and the amputation insight.
- **Single-core:** pure (per-core scout; Rock's multicore flag already noted in D2E2-9).
- **Honest band, software-visible:** **1.0× on all shipping silicon — nothing to recover.** Residual value lives in the CD-EDGE bet (D2E-3, band 1.5–1.9× as a *replacement* for batch on latency-bound segments), while the software substitutes already measured by this campaign dominate on structure-known chains: batching 13.7× (Sattolo-corrected) and E-BDL's automated dependent-load batching at 1.90× recovering ~100% of the manual gap (`phase7/reports/E-BDL.md`).
- **Cheapest falsifier:** absence claims falsify only by counterexample (a shipping runahead core). CD-EDGE's band falsifier remains D2E-3's two-stage design, with E-CD1's report pending.

### P7U3-6 — "ELF" resolved and de-scoped: Elastic Instruction Fetching (HPCA'19) is a front-end delivery mechanism (+3.7–5.2%), not a latency-tolerance engine

- **Staged by:** P7-ua3. **Label:** [ACADEMIC, metadata + abstract figures verified]. Resolution/negative entry, per the dropped-claims discipline (precedent: ua1's "TTT" ruling).
- **Finding:** the only architecture mechanism named ELF in the literature is **Elastic Instruction Fetching** (Perais, Sheikh et al., HPCA 2019): a decoupled front end that lets prediction run ahead of instruction retrieval without the full bubble cost of decoupled fetch; measured up to **+3.7% / +5.2%** IPC over a decoupled-fetch baseline on relevant workloads. That is a *delivery-bandwidth* mechanism: it belongs to ua2's lane, where the measured delivery cap (P7UA2-5/6: entire front-end delivery residual ≤~5% of cycles) already prices it at ~1.0× for T1/T2. Multiple targeted searches found **no** pre-execution/runahead/latency-tolerance mechanism named ELF in MICRO/ISCA/HPCA/ASPLOS 1996–2026; the same acronym sits unresolved in `phase6/d1-front3.md`'s overlap check, where the fetch-delivery reading is the only resolution. The assignment's grouping "hardware ELF/runahead for latency-bound code" therefore resolves as: ELF → front-end delivery (de-scoped to ua2, closed ≤5%); the latency-tolerance substance of the grouping = the runahead family, closed in P7U3-5.
- **Novelty:** prevents a future duplicate hunt for a mechanism that does not exist under that name.
- **Single-core:** pure. **Band:** ≤1.05× on branchy code (ua2's cap); 1.0 on our kernels.
- **Cheapest falsifier:** none (resolution entry); falsified only by a primary source defining ELF as a latency-tolerance mechanism.

### P7U3-7 — SYNTHESIS: what speculation-beyond-branches can honestly recover, in software-visible terms

- **Label:** MODEL composed from the measured anchors above, booked per house rules (max across same-bottleneck levers, no products of unrelated bands).
- **Per mechanism class, on the campaign's reference silicon (Apple-class / modern OoO):**
  1. **Memory-order speculation (MDP):** shipped and worth **1.04–1.16×** on integer code (measured by SSBD/SSBS subtraction); best research predictor adds ~2% over shipped. Residual for the campaign: **1.0×**. AMD's Zen4/5 removal of the SL-S MDP is the field's own revealed verdict on the marginal slice.
  2. **Value speculation:** dead on OoO by recovery arithmetic (sign flips at 20–50-cycle recoveries; <85% accuracy nullifies); shipped only in Apple's deliberately narrow corner (constants, ≤4 B, no pointers, ~250-load training, 330-cycle tolerated windows); the viable 2025 design buys +38% *on an in-order core to reach 86.7% of a small OoO*. **On the reference core: 1.0×. On in-order/low-power targets: 1.2–1.4×.**
  3. **Runahead / pre-execution hardware:** zero shipped instantiations ever; security posture now structurally opposes it; the surviving revival is a prefetch daemon max()-redundant with software batching. **Software-visible recovery: 1.0× — while the software versions of pre-execution (batching 13.7×, automated BDL 1.9×) are measured, on-the-path levers that dominate every hardware proposal in this lane on structure-known chains.**
  4. **What software can honestly recover from this research line — three things:**
     (a) **The recovery-cost ladder as a design rule** for every software speculation the campaign touches (HLS-style versioning D10B-5, guard-and-deopt in runtimes, speculative vectorization): make validation cheap (address/constant compares — the Apple/Ravenel lesson), or make recovery structurally free (validate-after / batch-commit — the campaign's own pattern, and Elbrus' deferred-fault shape), or keep mispredictions rare enough that the ~8%-class guard tax amortizes (the JIT model, shipped).
     (b) **Measured caps for the honesty ledger:** MDP-off tax 4–14%; control-flush 13–17 cycles; VP nullification below ~85% accuracy; shipped-speculation windows up to 330 cycles. These bound every remaining E9'/CD-EDGE claim, joining D3M-1's duplicate-load cap and D2E5-5's 3-cycle-hop baseline as strawman-guards on the serial-chain portfolio.
     (c) **Confirmation that the campaign already occupies the winning corner of this design space:** recovery-free (batch-then-validate, not speculate-and-squash), software-controlled, zero new silicon — the same conclusion ua1 and ua2 reached for prediction and delivery, now extended across the whole speculation lane.
- **Portfolio consequence:** no new multiplier; the lane contributes caps, a design law, and one pending campaign measurement (E-CD1).

---

## TOP-3 FINDINGS FOR THE 10×-SINGLE-CORE QUESTION

1. **The memory-dividend is now a measured number, and it is small: disabling MDP costs shipping cores 4–14% on SPECint (SSBench, 2026), and the best research predictor (MASCOT, HPCA'25) adds only ~1.9% average over what already ships — AMD even removed half its MDP in Zen 4/5.** Every serial-chain hardware claim in the campaign (E9', CD-EDGE) must be booked against a machine that already harvests this ~1.1× — the quantitative version of the bounding move D2E3-5 could only state qualitatively.

2. **Value prediction died of recovery arithmetic, not prediction failure — 5–7 cycles of selective reissue makes the same predictor a win that 20–50-cycle squashes make a loss, below ~85% accuracy any gain nullifies — and every surviving design confirms the law: Apple ships only the validation-free corner (constants, ≤4 B, no pointers, 330-cycle tolerated windows), and the 2025 design that makes VP viable (Ravenel, HPCA'25) works only by abandoning out-of-order execution, and even then reaches only 86.7% of a small OoO.** Hardware speculation past data dependencies can emulate the reference core, never beat it — so the 10× must come from deleting dependencies (algorithms/representation), not from speculating past them.

3. **The runahead graveyard is airtight and its kill reasons updated: shipped nowhere in 20+ years (Rock cancelled 2009; verified absent through 2026), killed first by bigger-windows economics, now structurally opposed by post-Spectre security posture — and the 2020s revival survives only by amputating recovery, i.e. by becoming a prefetch daemon whose band is max()-redundant with measured software batching (13.7× Sattolo-corrected; 1.90× automated via E-BDL).** Software-visible recovery from this entire lane: caps and a design law, not multipliers — with CD-EDGE's checkpointed-window band (1.5–1.9×, E-CD1 pending) the only unmeasured remainder, and it is a replacement for batch, not a product with it.

---

## Sources (● = PDF fetched and read in full this session)

- ● Ravenel, Perais, Dupont de Dinechin, Pétrot, "Architecting Value Prediction around In-Order Execution," HPCA 2025, pp. 72–84, doi:10.1109/HPCA.2025.00017 (HAL: hal-05032246).
- ● Mose, Kim, Ros, Jones, Mullins, "MASCOT: Predicting Memory Dependencies and Opportunities for Speculative Memory Bypassing," HPCA 2025 (cl.cam.ac.uk/~tmj32/papers/docs/mose25-hpca.pdf).
- ● Liu et al. (Tsinghua/NUS/Zhongguancun), "SSBench: Automated Characterization of Memory Dependence Prediction Mechanisms on Modern CPUs," 2026 (author PDF, comp.nus.edu.sg/~tcarlson; venue per filename ACM SAC 2026 OM track — flagged).
- ● Kim, Kim, et al., "FLOP: Breaking the Apple M3 CPU via False Load Output Predictions," USENIX Security 2025; companion: Kim et al., "SLAP: Data Speculative Load Attacks on Apple Silicon," IEEE S&P 2025 (predictors.fail).
- ● Perais & Seznec, "Practical Data Value Speculation for Future High-End Processors," HPCA 2014 (hal-00904743).
- Perais et al., "Elastic Instruction Fetching," HPCA 2019 (IEEE Xplore / Semantic Scholar records; headline +3.7%/+5.2%).
- Travis Downs, uarch-bench wiki ("Memory Disambiguation on Skylake") and uarch-bench mispredict measurements (~16–17 c); ocxtal/insn_bench_aarch64 Apple M1 notes (~13–14 c) — third-party measured microbenchmarks.
- IISWC 2021, "The Cost of Speculation: Revisiting Overheads in the V8 JavaScript Engine" (records: ~8% check overhead); IISWC 2016, "Overhead of Deoptimization Checks in the V8 JavaScript Engine" (2–4% figure, older engine).
- Sun Rock cancellation: contemporaneous coverage (CRN, InfoWorld) + Wikipedia; cross-checked against DB D2E2-9.
- SPECRUN, "The Danger of Speculative Runahead Execution in Processors," arXiv:2312.01832 (2023) — title/abstract-level citation [existence verified, content not read].
- Naithani et al., Vector Runahead (ISCA'21) / Decoupled Vector Runahead (MICRO'23) — cross-referenced, already catalogued as D2E2-3.
- Campaign internal: `phase7/raw/e_cd1_ckpt_abort*.csv` (E-CD1, report pending); `phase7/reports/E-BDL.md` (measured 1.90×); cross-referenced DB entries per the header table.
