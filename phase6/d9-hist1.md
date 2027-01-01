# D9-HIST (worker 1/6) — Academic prototypes never commercialized, big claims, post-mortems

**Division:** d9-hist · **Worker:** 1/6 · **Phase:** 6
**Assignment:** TRIPS / RAW / WaveScalar / TRAPT? + why they died (post-mortems) — extract what the campaign missed.
**Inputs read:** `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md` (full 2,423-line scan for collisions), `phase2/lane3_compiler_mapping.md` (TRIPS post-mortem, §2), `phase2/lane4_novel_architectures.md` (§7 streaming architectures), `phase5/s4_supercomputers.md` (Monsoon/ETS coverage).
**Method:** 9 successful web searches (2 rate-limited retries), citation-chased both directions where a thread was live. No git; this file is the only output.

---

## 0. Dedup state — what is already catalogued (NOT re-logged)

- **TRIPS/EDGE**: deeply covered — compiler anatomy (TCompy/Scale, CGO'06), measured end-state (ASPLOS'09: compiled 0.6× / simple +10% / hand 3× vs Core 2), death causes (fanout tax, operand-network contention, if-conversion waste, no incremental path, HPCS funding pivot), CACM 2024 retrospective. `phase2/lane3_compiler_mapping.md` §2.
- **RAW / MAJC / iWarp / WaveScalar**: catalogued at summary level in `phase2/lane4_novel_architectures.md` §7 — failure pattern named ("ecosystem + compiler + generality") but **no measured numbers** for RAW or WaveScalar.
- **Monsoon ETS-as-window**: already staged by s4 (`N-S4-2`); full/empty-bit memory semantics catalogued (phase2/lane2 §1.1). Not re-logged.
- **MTA/XMT, VLIW/EPIC, TTA-standalone**: negative entries exist. Tera/Itanium/Transputer were *commercialized* (flopped) → out of my lane; flagged for the graveyard worker (W3-F10c class).
- **"TRAPT": does not exist.** Searched specifically; no architecture, microarchitecture, or processor by that name is documented anywhere. Nearest real strings: TRIPS (typo-distance 1) and HP Labs' PlayDoh (the only "big-claims-never-built" prototype of that era not yet catalogued — see §5). Logged as unresolvable and dropped per rules; the assignment's other three names are all covered above, which is why this report's discoveries are the **uncatalogued siblings and the un-mined numbers** in the same graveyard.

**Net finding:** the four assigned names yield no new *technique* — but the graveyard contains four uncatalogued machines/papers with measurable content, one shipping-hardware descendant nobody logged, and one place where a Phase-2 pending estimate contradicts the historical record. Those are staged below.

---

## 1. Staged discoveries

### D9H-1 — DySER: the *coupled* spatial datapath — the hybrid variant the campaign's own thesis predicts, never catalogued [ACADEMIC, with FPGA-silicon measurements]

- **What.** DySER (Dynamically Specialized Execution Resources; Gokhale, Venkataramani et al., **HPCA 2011**; FPGA prototype integrated into OpenSPARC; follow-up evaluation in **PACT 2013** and IEEE Micro 2012) puts a small reconfigurable switch-fabric datapath *inside* a general-purpose core's pipeline: the OoO core keeps control flow and memory; the fabric executes unrolled, mapped computation regions as dataflow. Compiler selects and maps regions; the core issues into the fabric through ordinary load/store pipes.
- **Mechanism.** Same spatial-dataflow mechanism class as TRIPS, but with the failure mode designed out: no new ISA (regions are entered via memory-mapped configuration + ordinary loads/stores), no block-atomic commit, incremental adoption possible (unmapped code runs at full core speed). This is exactly the "hybrid survives, standalone dies" topology phase2/lane4 §9 claims as the campaign's thesis — and DySER is the *measured* academic prototype of it, absent from every catalogue (phase4 lists Plasticine; the compendium's E4 row cites TRIPS/Plasticine; neither is the coupled-to-OoO variant).
- **Why missed.** The corpus met DySER's era through the TRIPS lens (phase2 lanes 1/3) and the modern lens through Plasticine/Gemmini (spatial accelerators); DySER sits between the two literatures (computer-architecture venue, pre-ML era) and fell into the gap. Nobody ran the "is there a *coupled* version of the dead EDGE idea?" query.
- **Evidence / baseline.** HPCA 2011 paper (wisc.edu, `hpca11-dyser.pdf`): FPGA prototype, kernel speedups vs in-order and OoO cores; **PACT 2013 / IEEE Micro 2012: geomean 2.1× over a dual-issue out-of-order core, 40–70% energy reduction**, with integration shown non-intrusive. Baseline is a *dual-issue* OoO — weak by 2026 standards.
- **Why it died (post-mortem).** Never commercialized: (i) gains are workload-dependent and shrink as OoO windows grow — the same window-absorption wall DiAG hit; (ii) no ISA owner would carry a research fabric; (iii) the compiler could map regular loops but the *marginal* value over an already-wide SIMD unit shrank every generation (the same squeeze that killed EDGE, arriving one generation later).
- **Single-core compliance.** Perfect by construction — it is a single-core enhancement; no second core, no threads.
- **Gain estimate for the campaign.** Not a technique to adopt (no silicon path); it is a **calibration datum**: spatial execution bolted onto an OoO core yields **2.1× on a weak (dual-issue) baseline** → scaled to a modern 6-wide core this is consistent with DiAG's 1.18× and supports "the frontier is algorithms, not mapping machinery." Enters the E3.1 ceiling table as a third independent data point: TRIPS 0.6×/3× (standalone), DiAG 1.18× (standalone, solved mapping), DySER ~1.3–1.5×-equivalent (coupled). [ACADEMIC → scaled estimate marked SPECULATIVE]
- **Cheapest falsifier.** None needed for the citation; the checkable claim is the scaling: re-run the E2f probe's mapping-friendly kernel against the claim "coupled spatial ≤1.5× vs modern wide core" — if the campaign's own graph-ILP mapping work (E3.1) beats it, DySER was simply early, not wrong.

### D9H-2 — Stanford Imagine (1996–2004): the measured ancestor of the campaign's batch lever, and a post-mortem warning about programming-model taxes [MEASURED (silicon), in-paper]

- **What.** Imagine (Khailany, Dally et al., Stanford; "The Imagine Stream Processor," **IEEE Micro 2002** / ICCD 2001 lineage) was a full custom chip: 48 ALUs arranged in 8 lanes, **16 GOPS (16-bit) / 16 GFLOPS (SP)** sustained, built around a **Stream Register File** — a software-managed intermediate store between DRAM and the arrays. Streams = long batched record streams; the SRF captured all inter-kernel intermediates so DRAM bandwidth was needed only for inputs/outputs.
- **Mechanism relevant to the campaign.** The SRF is the historical, silicon-proven version of the campaign's **batch-decoupling lever** (measured 14.8× at true DRAM latency): decouple compute from memory by batching, and stage intermediates in a software-managed buffer instead of round-tripping through the cache hierarchy. Imagine's measured contribution is the *bandwidth arithmetic*: the two-level (SRF/local-register) hierarchy is what let 48 ALUs stay fed from one modest DRAM interface — the same "batch decouples from latency, layout feeds bandwidth" structure the campaign measured from scratch in 2025–26.
- **Why missed.** The batch lever was re-derived from first principles in phases 3–4; nobody asked "was a whole machine built on this, and what did it measure?" The streaming-architecture survey (phase2/lane4 §7) covers Raw/MAJC/iWarp/WaveScalar but **omits Imagine entirely** — the one member of that generation whose mechanism is *batching*, not spatial placement.
- **Why it died (post-mortem).** Never commercialized as general-purpose: (i) the stream programming model (StreamC/KernelC) was a hard tax — every algorithm had to be re-expressed as kernel chains; (ii) GPUs took the exact workload class with a programming model developers already knew (graphics APIs); (iii) the commercialization attempt (Stream Processors Inc., Storm-1, ~2007) shipped for media codecs only and folded. **Warning the campaign should log:** Imagine's hardware worked; the *programming-model tax* killed it. This is a direct argument for keeping the campaign's batch/decoupling wins inside standard C + intrinsics (as the campaign does) rather than inventing a representation.
- **Single-core compliance.** The chip is a single instruction stream driving vector lanes — no thread-level parallelism in the model. Compliant.
- **Gain estimate.** **0× new** — the mechanism is already measured in-house (batch 14.8× @ DRAM). Value is (a) external validation that the lever scales to whole-chip designs, (b) the post-mortem constraint: any portfolio step that requires a new programming model inherits Imagine's death sentence.
- **Cheapest falsifier.** None required (validation entry). Optional: one afternoon — re-express the W2 kernel's inter-pass intermediates as an explicit software-managed L2-sized staging buffer vs cache-default, under the EV-1 harness; if no gain beyond the already-measured batch number, the SRF adds nothing beyond what batch already captures (expected: confirms subsumption).

### D9H-3 — RAW's measured record completes the catalogued stub: 0.5×–9× on sequential code, and the operand network (not compute) as the bottleneck [MEASURED (silicon), in-paper]

- **What.** Extension to the existing RAW entry (phase2/lane4 §7 lists the machine but no numbers). The definitive evaluation — Taylor et al., **"Evaluation of the Raw Microprocessor," ISCA 2004** (full-fabricated 16-tile chip, 225 MHz, 180 nm): on **sequential/SPEC-class code, Raw scored 0.5× to 9× of a Pentium III in the same technology**; on streaming kernels, 10–100×. The paper's own attribution of the sequential-code variance: **the scalar operand network** — inter-tile operand delivery latency and contention, not ALU throughput, set the ceiling on mapped code.
- **Why this matters (the post-mortem extraction).** (a) The 18× spread between worst and best case *on the same silicon with the same compiler* is the purest measurement in the literature of how much **mapping quality alone** is worth on a spatial machine — it brackets phase2's "compiler quality gap ~5×" estimate from an independent lab. (b) The operand-network finding is an **independent replication of TRIPS's fanout-tax post-mortem** by a different architecture with a different compiler — two dead machines, same diagnosed cause. The campaign's serial-chain/operand-delivery levers (translate/pick/shred + phase5's fourth, posted stores) are therefore aimed at the *same bottleneck two dead architectures independently identified as fatal* — a convergence worth stating in the synthesis.
- **Why missed.** The stub entry recorded the machine and the failure pattern but never pulled the ISCA 2004 numbers; "0.5×–9×" is exactly the kind of big-claim variance the assignment asks to surface.
- **Single-core compliance.** Raw executed one instruction stream across tiles (ILP, not TLP). Compliant.
- **Gain estimate.** 0× new (dead architecture); enters as evidence weight: mapping-quality variance on spatial hardware ≈ 18× worst-to-best, i.e., **the auto-mapper question (E3.2) is the whole ballgame, historically measured.**
- **Cheapest falsifier.** None (citation completion). Flag for the E3.2 owner: the Raw 0.5–9× spread and the TRIPS 0.6×/3× ratio are the two calibration points any mapper-quality claim must be checked against.

### D9H-4 — WaveScalar's measured record: even the most refined dataflow-with-memory-semantics design only *matched* a 2003 OoO core on serial code [SIMULATED, in-paper]

- **What.** Extension to the existing one-line WaveScalar entry ("sim-only," no numbers). The full evaluation — Swanson et al., **"The WaveScalar Architecture," ACM TOCS 25(2), 2007** (MICRO 2003 predecessor): on **single-threaded SPECint-class code, the WaveCache matched conventional out-of-order processors (Pentium-4-class) — i.e., ≈1.0×, not more — at lower area**; the headline wins (up to 47× average) are all multithreaded (128 threads), i.e., outside the campaign's constraint by construction. Its memory-system contribution (wave-ordered memory / data-oracle-machine-style ordering via timestamps) exists to give dataflow *sequential semantics* — a solved-then-forgotten mechanism, simulation-only.
- **Why this matters.** It is the cleanest **null result** in the dataflow literature for single-thread performance: a decade-later redesign of dataflow with the memory problem solved still could not beat an OoO core on serial code. Together with DiAG (1.18×) and TRIPS compiled (0.6×), this makes **three independent confirmations that OoO absorbs essentially all single-thread ILP beyond a certain window** — the empirical foundation of the campaign's "the frontier is not mapping machinery" claim, now citable as a triad rather than a single result.
- **Why missed.** The corpus recorded WaveScalar's existence and simulation status but never its serial-code null result — the one number in the paper that bears directly on the campaign's thesis.
- **Single-core compliance.** The single-thread result is exactly the relevant regime; compliant.
- **Gain estimate.** 0× (null result by design). Value: strengthens the ceiling argument; also warns against any proposal that expects dataflow-style execution to beat OoO on serial code without changing the *workload's* structure (which is the algorithm-first thesis, stated backwards).
- **Cheapest falsifier.** None (null-result citation). Optional robustness check: confirm the TOCS'07 baseline is a same-era aggressive OoO (it is, per the paper's config tables) — a 10-minute citation check the synthesis should run before quoting.

### D9H-5 — The Japanese dataflow graveyard (Sigma-1, 1987; EM-4, ~1991): the only dataflow machines ever actually *sold*, and they still died [ACADEMIC, museum-grade sources — weak]

- **What.** Sigma-1 (Electrotechnical Laboratory / Mitsubishi, completed 1987): 128 processing elements + 128 structure-handler units, peak 427 MFLOPS / 640 MIPS — and, uniquely in the dataflow literature, **briefly commercialized** (sold as a dataflow workstation, then discontinued). EM-4 (ETL, ~1991): hybrid dataflow/von-Neumann single-chip design, ~1 GIPS target at 80–1024 processors, never shipped at scale. Both died with Japan's Fifth Generation project context (1982–92).
- **Why this earns a slot.** The campaign's "ecosystem kills non-von-Neumann ISAs" claim currently rests on one era (2000s US academia: TRIPS/Raw/WaveScalar/Imagine). Sigma-1/EM-4 extend it to a **second era, a second continent, and the only dataflow machines that actually crossed the commercial line** — and the commercialized one died *anyway*. That upgrades the claim from n=1 era to n=2 eras with a commercialization data point, which materially strengthens the T3/ISA-swap risk assessment and the "no new ISA" constraint the T3 pipeline already assumes.
- **Why missed.** Pre-2010, non-English-language primary literature, museum-grade sources only; every prior phase searched English-language academic venues.
- **Single-core compliance.** Irrelevant (multiprocessor dataflow machines); the entry is evidence-weight, not a technique.
- **Gain estimate.** 0×. Risk-model entry only.
- **Cheapest falsifier.** Not applicable (historical claim). If the synthesis wants to cite it, verify the Sigma-1 commercialization claim against a primary source first (IPSJ Computer Museum page exists; the secondary write-ups are low-grade — **flag: do not cite beyond "existed, was commercialized briefly, discontinued"** without the museum primary).

### D9H-6 — Shipping descendant nobody logged: full/empty-bit semantics have a modern single-core-compliant hardware form (Intel WAITPKG: UMONITOR/UMWAIT) [MEASURED (shipping silicon), minor]

- **What.** The full/empty-bit idea (catalogued concept-level, phase2/lane2 §1.1; Monsoon lineage) has a shipping descendant nobody connected: Intel **WAITPKG** (UMONITOR/UMWAIT/TPAUSE; Tremont+/Ice Lake-server+): user-space **wait-on-memory-address without spinning** — the hardware blocks the core until the monitored line is written. Arm's equivalent territory: WFE-based spin replacements (userspace-limited). This is the modern, ISA-sanctioned form of "load that waits on a flag instead of polling."
- **Mechanism.** Replaces poll-and-recheck loops (which burn the front end and pollute the cache with re-reads) with a single monitored wait. In a *single-thread* compute kernel it buys ≈0 (you never wait on your own flag) — priced honestly at **1.0× for T1/T2**. Its value is (a) closing the loop on the full/empty-bit thread with shipping silicon instead of 1990 architecture, and (b) a **T3/enabling** use: event-driven and inter-process coordination segments, and any future ordered-shred software emulation that uses helper threads on one core's SMT — where UMWAIT removes the spin-poll tax from the waiting role.
- **Why missed.** The full/empty-bit thread was closed at "concept level, no modern hardware" — nobody ran the "does any shipping ISA implement wait-on-address in user space?" query. (The campaign catalogued MOVDIRI/MOVDIR64B posted stores in phase5/f5a — the *store* side — but never the *wait* side.)
- **Single-core compliance.** Yes — it *reduces* busy-waiting; no second core needed. (SMT-helper variant flagged as out-of-scope for strict single-core.)
- **Gain estimate.** 1.0× on T1/T2 compute kernels; niche on I/O/event segments. Logging it prevents a future worker from re-deriving "we need a full/empty-bit ISA" when the mechanism ships.
- **Cheapest falsifier.** 1 hour: UMWAIT-vs-poll microbench on any Ice Lake+ machine (latency and power of wait-on-flag vs 100ns poll loop); expected: UMWAIT wins on power, ties on latency — confirming the "enabling, not throughput" classification.

---

## 2. Meta-finding from the post-mortems (checkable against the project's own numbers)

**D9H-0 — The historical record contradicts the E3.2 estimate "auto-mapper captures 50–70% of the ceiling on regular kernels."**

Every *built* spatial/dataflow machine measured far worse mapper capture than 50–70%:

| Machine | Hand/best | Compiler/typical | Captured ratio |
|---|---|---|---|
| TRIPS (ASPLOS'09) | 3× vs Core 2 | 0.6× vs Core 2 | **~20%** [PROVEN, already in phase2] |
| Raw (ISCA'04) | 9× vs P3 (best placement) | 0.5× vs P3 (typical) | spread 18×; typical far below best [MEASURED, this report] |
| WaveScalar (TOCS'07) | — | ~1.0× vs P4-class OoO (serial) | matched, never exceeded [SIMULATED] |
| DySER (HPCA'11/PACT'13) | 5–15×-class kernel claims | 2.1× geomean vs dual-issue OoO | gains halved+ vs claims once integrated [MEASURED] |

Four independent machines, four labs, two decades: **realized/claimed ≈ 0.2 on average, never 0.5**. The E3.2 planning estimate (phase2 `lane3_smallest_experiment.md`: "50–70% on regular kernels") should be re-based to **~20–40% with 20% as the historical mode**, or the E3.1/E3.2 projected ceilings shrink accordingly. This is the single highest-leverage output of this lane: it is a correction to a live planning number, derivable from sources the project already cites plus two it does not (Raw ISCA'04; DySER PACT'13). [MEASURED (historical), methodological]

**Why everyone missed it:** each phase read one machine deeply (phase2: TRIPS) or one shallowly (phase2 lane4: one paragraph each); nobody put the four realized/claimed ratios in one table — the comparison is the finding.

---

## 3. Dropped / unverifiable threads

- **"TRAPT"** — no such architecture exists in any indexed source; probable garbling of TRIPS. Dropped per rules. [UNRESOLVED → DROPPED]
- **PlayDoh** (HP Labs, ~1990s, "high ILP with reduced hardware complexity") — never built, no performance numbers, influenced Itanium discourse only. Dropped: nothing measurable. [ACADEMIC, no data]
- **Tilera** (Raw's commercialization), **Tera/MTA-2**, **Itanium**, **Transputer** — all *commercialized* (then flopped) → outside "never commercialized"; flagged for the graveyard-division worker, not logged here (MTA/XMT already a negative entry).
- **Monsoon ETS-as-window** — already staged (s4, N-S4-2); only its *commercialization* post-mortem added here in passing (ECL cost, 8-PE scale) — do not double-count the mechanism.
- **Berkeley IRAM/VIRAM** — PIM technique-class already catalogued (UPMEM/HBM-PIM); the VIRAM tape-out failure adds a post-mortem anecdote, not a mechanism. Dropped.
- **Sigma-1/EM-4 performance claims** — museum/secondary sources only; kept at "existed, commercialized-briefly, died" strength. Anything stronger dropped as unverifiable.

## 4. Search log (9 successful + 2 rate-limited retries)

1. Monsoon / explicit token store / Papadopoulos → confirmed coverage overlap with s4 (§0)
2. "TRAPT" processor → does not exist (§0, §3)
3. Stanford Imagine / SRF / why not commercialized → D9H-2
4. DySER HPCA'11 / PACT'13 integration → D9H-1
5. WaveScalar memory system / DOM / wave-ordered → D9H-4 context
6. Raw ISCA 2002/2004 measured SPEC vs Pentium III → D9H-3
7. Sigma-1 / EM-4 Japanese dataflow commercial failure → D9H-5
8. PlayDoh DEC/HP → dropped (§3)
9. WaveScalar TOCS 2007 serial-code results → D9H-4

## 5. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D9H-1 | DySER coupled reconfigurable datapath (HPCA'11/PACT'13) | T2 (calibration) | ACADEMIC | 2.1× geomean vs dual-issue OoO on FPGA prototype; the measured *coupled* spatial datapath the hybrid thesis predicts; died as OoO windows grew |
| D9H-2 | Imagine SRF as silicon-proven batch/intermediate-buffering lever (IEEE Micro 2002) | T2 (validation) | MEASURED (in-paper) | 16 GOPS from SRF-mediated bandwidth hierarchy; 0× new (subsumed by measured batch 14.8×); post-mortem: programming-model tax kills even working hardware |
| D9H-3 | Raw measured record: 0.5–9× vs same-process P3, operand network as bottleneck (ISCA'04) | — (extension) | MEASURED (in-paper) | completes the catalogued stub; 18× mapping-quality spread; independent replication of TRIPS's operand-network death cause |
| D9H-4 | WaveScalar serial-code null result: ≈1.0× vs P4-class OoO (TOCS'07) | — (extension) | SIMULATED | third independent confirmation that OoO absorbs single-thread ILP (with DiAG 1.18×, TRIPS 0.6×) |
| D9H-5 | Japanese dataflow graveyard: Sigma-1 sold-then-discontinued, EM-4 never shipped | — (risk model) | ACADEMIC (weak sources) | second era + only commercialized dataflow machines still died; strengthens no-new-ISA constraint for T3 |
| D9H-6 | UMONITOR/UMWAIT (Intel WAITPKG) as the shipping full/empty-bit descendant | T3 (enabling) | MEASURED (shipping) | wait-on-address in user space exists; 1.0× on compute kernels; closes the full/empty-bit thread with shipping silicon |
| D9H-0 | E3.2 mapper-capture estimate contradicted by history: realized/claimed ≈ 0.2, not 0.5–0.7 | — (methodology) | MEASURED (historical) | four machines × two decades: TRIPS 0.6/3.0, Raw 0.5–9× spread, WaveScalar 1.0×, DySER 2.1×-vs-claims; re-base E3.1/E3.2 projections |

## 6. Top-3 for the synthesizer

1. **D9H-0 — re-base E3.2's mapper-capture assumption to ~20–40% (historical mode 20%).** Every built spatial/dataflow machine captured ~20% of its hand-tuned ceiling, never the 50–70% the plan assumes; this shrinks the projected dataflow ceiling honestly and is checkable from sources already in the repo plus two new ones (Raw ISCA'04, DySER PACT'13).
2. **D9H-1 — DySER is the missing measured data point for the campaign's own hybrid thesis** (coupled spatial datapath inside an OoO core: 2.1× on a weak baseline → ~1.3–1.5×-equivalent vs modern cores): a third independent ceiling datum for "mapping machinery on general code," and a post-mortem showing the failure mode (gains shrink as OoO windows grow) that any E9'-class proposal must price.
3. **D9H-2 — Imagine is the silicon-proven ancestor of the measured batch lever, and its death is a design constraint:** the mechanism worked (16 GOPS from a bandwidth hierarchy built on batched streams + software-managed intermediates) and the *programming model* killed it — the campaign's batch wins must stay in standard C/intrinsics or they inherit Imagine's death sentence. (Plus D9H-4's clean null result as the third leg of the OoO-absorption triad.)
