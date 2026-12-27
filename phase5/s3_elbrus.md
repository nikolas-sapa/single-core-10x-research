# S3 Scout Report — Soviet/Russian Computing: Elbrus E2K, BESM/BK Heritage, Setun

Phase 5 scout • Scout: Soviet/Russian computing lineage
Dedupe baseline: `phase4/SYNTHESIS.md` + `phase4/NOVELTY_DB.md` (`phase5/NOVELTY_DB.md` not yet present at scout time — first writer will merge).
Method: 8 web searches + full-text pulls of DeMone's RWT teardown (pp. 1–6) and Babayan's own E2K article (elbrus2k.wikidot.com mirror). Nothing here is catalogued in the Phase 4 DB except where explicitly cross-referenced.

---

## 1. The verdict up front

Elbrus E2K is the **only EPIC-family architecture that (a) still ships silicon today and (b) pairs a statically-scheduled wide core with production x86 binary translation**. The campaign excluded "VLIW/EPIC" as a class and used Denver as the translation-ceiling evidence. Both exclusions are slightly wrong at the edge, and the edge is where the value is:

1. E2K is not textbook EPIC/VLIW — it is a **"VLI-CISC" hybrid** (DeMone's term): variable-length wide instructions with per-syllable *explicit speculation flags* and *hardware deferred-fault checking*, which is the statically-scheduled answer to exactly the problem Phase 4's D2/D3 entries attack (how do you hoist/speculate without an OoO window?).
2. E2K is a **second, production-shipped data point on the DBT ceiling** — one that *confirms* Denver but with harder numbers (a full SPEC CPU 2017 comparison).
3. Everything else (BESM-6, BK, Setun) is heritage/curiosity with one historical gem: **Elbrus-1 (1979) claims superscalar RISC + OoO + speculative execution + register renaming + capability security — a decade before Western OoO chips**.

---

## 2. Elbrus E2K: what the machine actually does

### 2.1 Variable-length wide instructions ("syllables") — [ACADEMIC] + [MEASURED-by-teardown]

Mechanism. An E2K instruction is 2–16 32-bit "syllables". The **first syllable is a header that self-describes the length and which optional syllable classes follow** (up to 6 ALU, 3 prepare-to-branch, 2 extended-ALU chain, 4 load-from-prefetch-buffer, 4 immediates, 3 predicate-logic, 3 predicate/unit mask — max possible 26 > max 16, so the encoding is non-orthogonal). The compiler explicitly controls every hardware resource ("ELBRUS = Explicit Basic Resource Utilization Scheduling"). Decode therefore requires partial CISC-style sequential analysis before length/composition is known, and field positions move instruction-to-instruction — DeMone argues this forces a dedicated scatter pipeline stage and defeats the usual VLIW justification (fixed-position decode).

- Why missed: Phase 4's "VLIW/EPIC" exclusion covered fixed-format EPIC (IA-64) and embedded VLIW (C62xx). Self-describing variable-length wide packets were not examined as a front-end/codesize lever.
- Strongest evidence: DeMone, "From Russia, With Skepticism", Real World Tech, Aug 13 2000, p.3 (full instruction-format anatomy); Babayan, "E2K Technology and Implementation", Springer LNCS (ICCS 2001).
- Single-core compliance: total (it is a single-core ILP machine).
- Cheap falsifier: none needed for the format itself — the measured shipped chips (§2.4) already show the cost side: variable decode bought little and hurt frequency (never above ~2 GHz in 20 years of shipping).
- **Verdict: log as an evidence note on the VLIW exclusion, not a new lever.** The interesting child is the *speculation* mechanism, below.

### 2.2 Explicit speculation + hardware deferred-fault checking — the statically-scheduled OoO substitute — [ACADEMIC]

Mechanism. **Every 32-bit syllable carries a per-operation speculation flag** set by the compiler. Speculatively-executed operations (hoisted loads especially) that would fault *do not trap*; faults are recorded and resolved at the architecture's commit/check point with precise register context. Combined with: 32 predicate registers (4 predicates per packet, true or inverted), "prepare to branch" split-branch ops (target address + instruction prefetch issued early; up to 3 outstanding; mispredict bubble 8→4 cycles), icache pre-load, "unzipping" (removing control-transfer conditions from the critical path), and output-dependence elimination. The claim: a **short-pipeline, statically scheduled, in-order core achieves OoO-class ILP** because the compiler does the scheduling the reorder buffer otherwise would, and the hardware only does checking.

This is the *dual* of two Phase 4 serial-chain levers and the missing bridge between them:
- D2's speculative VA→PA (Revelator 2025) predicts *addresses* in hardware; E2K instead makes *faults* deferrable in hardware and lets software do the prediction. Same goal (hoist loads past branches/barriers), opposite division of labor.
- D4's BatchedDependentLoad pass needs exactly this ISA affordance to hoist dependent/possibly-faulting loads without correctness risk.

- Why missed: the campaign's ISA section catalogued SVE/RVV, AMX/SME, scatter/gather — i.e. vector ISAs — and excluded EPIC wholesale, so the one shipped CPU where *check-deferred scalar speculation is the core mechanism* was never priced.
- Strongest evidence: Babayan ICCS 2001 (mechanism, vendor); DeMone RWT 2000 p.2 ("Each syllable … has a special flag bit which is explicitly set to invoke speculative execution"; predication/register-window/pipeline anatomy); lineage claim that the mechanism runs in *every shipped Elbrus chip from Elbrus-1 (1979) to Elbrus-16C* [VENDOR, consistent across the MCST literature].
- Single-core compliance: pure ILP; no TLP crutch.
- Cheap falsifier (1–2 days, E2f probe): software-emulate deferred faults — compile the probe kernel with loads hoisted across branches using LLVM's `!nontemporal`/recoverable-load trick or `sigsetjmp`-guarded batched loads, compare against the measured BatchedDependentLoad baseline. If hoisted-speculative ≈ batched-dependent results hold, the ISA affordance is priced.
- **Verdict: STAGE as novelty entry N-1 (high value).**

### 2.3 Register windows with hardware hidden spill/fill stack — [ACADEMIC] + [VENDOR]

Mechanism. Circular register windowing in the AMD-29K style (not SPARC overlapping windows): an extra pipeline stage translates logical→physical register numbers by base+offset; procedure entry/exit auto-adjusts the window and an **autonomous hardware spill/fill engine moves data to a separate hidden stack** (IA-64 RSE analog), removing saves/restores from the executed instruction stream. Babayan's feature list: "increased number of registers in a single procedure context window with variable size", "HW implemented spill/fill mechanism (in separate hidden stack)", three register files (int/FP, predicates, plus per-window sizing), scoreboarded issue.

- Why missed: register windows are pre-catalogued as *abandoned history*; nobody re-examined them as a **spill-elimination lever for deep software pipelining** — which is precisely what a statically scheduled wide machine needs (unrolled loops + hoisting consume registers fast).
- Strongest evidence: DeMone RWT 2000 p.2 (AMD-29K-style circular windowing, extra pipeline stage, RSE-like autonomous fill/overflow). Counter-evidence is equally strong: IA-64's RSE became a latency/complexity liability and windowed ISAs lost the market; E2K pays a pipeline stage for it forever.
- Single-core compliance: yes, but it is an ISA change — not reachable from software on shipping x86/ARM.
- Cheap falsifier: emulate the *effect* in software: leaf-function aggregation (physically inlining call chains into one giant window) + aggressive register allocation to defer spills; measure on the E2f probe. If call-overhead elimination is <2–3% on the T2 suite, the lever is dead for software-only work.
- **Verdict: STAGE as a minor entry N-3 (low expected value, cheap to kill).**

### 2.4 Loop support: hardware loop mode with recurrence "shift-register" — [VENDOR] (mechanism), [ACADEMIC] (anatomy)

Mechanism. E2K's loop-support block: loop overlapping, based register/predicate references (loop-invariant register remapping), automatic array-element address forwarding, array prefetch buffer, unroll support, and **"recurrent loop support (shift-register)"** — i.e. the hardware loop mode captures a loop body once (loop buffer) and re-executes it with loop control, induction variables, and recurrences handled by dedicated hardware. Later-document claims of up to ~23 operations/cycle issue inside loop mode [VENDOR, unverified].

- Why missed: the front-end list has µop cache / LSD / trace cache — which capture *instruction bytes/uops* — but not a loop mode that also owns **loop control, induction variables, and recurrences in hardware at VLIW width**. Closest Western analog is Blackfin/Xtensa zero-overhead loops, which are narrow, single-level, recurrence-free.
- Strongest evidence: Babayan's own feature list (elbrus2k.wikidot.com "Elbrus 2000"); DeMone's pipeline anatomy. The 23-ops figure is vendor-only — treat as ceiling not datum.
- Single-core compliance: total.
- Cheap falsifier (E2f probe, hours): pin the loop body in the icache, precompute induction registers in a custom schedule, and see how much of the claimed loop-mode gain survives without hardware support. If a plain unroll+pin schedule recovers ≥80% of it, no ISA needed.
- **Verdict: STAGE as novelty entry N-2 (medium value; unifies with the measured loop-heavy T2 kernels).**

### 2.5 Tagged data / hardware dynamic type checking — cross-reference, not new

E2K keeps Elbrus-1's hardware-checked pointers/dynamic typing as its security story (Babayan: "full, strong and efficient dynamic control of pointer handling"). Phase 4 D1 already has tagged-memory resurrection (Arm MTE, arXiv:2601.11786) and CHERI-picking. **No new entry** — but note the heritage datum: Elbrus-1 shipped hardware-checked pointers in 1979; E2K is the longest-running deployment of that idea, useful as adoption evidence in any future write-up of the D1 entries.

### 2.6 The measured numbers — the campaign's honesty anchors

| Datum | Value | Label |
|---|---|---|
| 1999 paper design claims | 135 SPECint95 / 350 SPECfp95 @ 1.2 GHz, 0.18 µm, 126 mm², 28 M transistors, 35 W | [VENDOR — never validated; DeMone's independent area estimate ~235 mm², clock "remote"] [ACADEMIC] |
| Shipped silicon | Elbrus-2C+ 500 MHz dual-core; Elbrus-4C ~800 MHz; Elbrus-8C 1.2 GHz 8-core 28 nm; Elbrus-16C 2.0 GHz 16-core 16 nm (taped out 2020; samples/limited supply trickling 2025–2026) | [MEASURED (product specs)] |
| **SPEC CPU 2017, quad-chip Elbrus-8C vs dual Xeon Gold 6230** | Elbrus **2.62× (base) – 3.15× (peak) slower** — testers expected 20–30× | [MEASURED, 2021, third-party] |
| Sberbank platform trial | Rejected: insufficient memory bandwidth, low frequency, weak integration | [MEASURED (customer trial), 2021] |
| x86 DBT | MCST-era claims 85–90% of native for translator [VENDOR, unverified]; real-world 8S x86-class throughput ~old-Core-Duo tier | [MEASURED (informal), 2020s] |
| Load-use latency | 2 cycles from 8 KB direct-mapped split L1 halves | [ACADEMIC (DeMone teardown of spec)] |

Reading for the campaign: the one hard head-to-head shows a wide statically-scheduled 8-core at 1.2 GHz landing within ~3× of a modern 20-core Xeon *system* — i.e. per-core it is far behind, and the failure modes Sberbank named (bandwidth, frequency) are the campaign's own composition-law territory: static scheduling bought nothing where the memory subsystem was the bottleneck. This is confirmatory, not contrary, evidence.

### 2.7 DBT data point — strengthen D4/Denver, don't duplicate

Phase 4 holds "Denver (translation ceiling evidence)" and "DBT-as-optimizer for T3 (Dynamo faster-than-native 10–25%)". Elbrus adds a **third, production-shipped, harder data point**: 20 years of continuous x86-translation engineering on a statically scheduled target, still materially below native (informal measurements) and never hitting the 85–90% vendor claim in visible third-party testing. **Action for merger:** append to the existing Denver entry as corroborating evidence; do not create a new entry. E2K's *hardware* DBT supports (two virtual spaces, call/return cache, self-modifying-code detection, LOCK prefix, precise-interrupt register context) are a neat enumerated checklist of "what a translator needs the ISA to provide" — worth citing when the T3 DBT-as-optimizer plan is written.

---

## 3. Heritage: BESM-6 and the Elbrus lineage

### 3.1 BESM-6 (Lebedev, ITM&VT, 1967) — [HISTORICAL→[MEASURED]]

- "Water pipe" principle: up to **14 instructions simultaneously in flight across separate control and arithmetic pipelines**; ~1 MIPS at 10 MHz on 48-bit words; **16-word buffer store for data — an explicit operand cache in 1967**; separate I-stream/operand paths; ferrite core 32→128 K words, 7 parallel I/O buses.
- Value to the campaign: a one-paragraph priority note — data buffering *ahead of the ALU* was understood in 1967; the 16-word buffer is the spiritual ancestor of the prefetch-buffer syllables E2K still carries. No lever, no entry.

### 3.2 BK-0010/BK-0011 (PDP-11 clone home computers, 1984+) — curiosity ruling

16-bit PDP-11-compatible home machines; no architecture novelty beyond the clone itself. **Ruling: curiosity, no entry.** (Sole footnote: the BK line is why "Elbrus" shares DNA with LSI-11-compatible SM EVM machines — the Soviet ecosystem had both a cloned PDP-11 track and an indigenous Elbrus track, which explains the dual "compatibility + native ISA" obsession in MCST's later design.)

### 3.3 Elbrus-1/2/3 lineage — [VENDOR, historically significant]

Babayan/MCST's own claim: **Elbrus-1 (1979): "a superscalar RISC processor with out-of-order execution, speculative execution and register renaming. Capability-based security with dynamic type checking."** Elbrus-2 (1984, 10-CPU SMP); Elbrus-3 (1991, EPIC VLIW, 16-CPU SMP) — the direct ancestor of E2K. If even partially accurate, Elbrus-1 is a decade-ahead OoO+capability machine built in TTL. Only one independent-ish scholarly treatment exists (Smirnov's Sorucom papers cover BESM; Elbrus-1 details remain largely vendor-attested) — label the whole claim [VENDOR] and treat as heritage context. **No novelty entry; feeds the §2.5 cross-reference.**

---

## 4. Setun — curiosity ruling

**Setun (MSU, Brusentsov & Sobolev, 1958): the only mass-produced balanced-ternary computer** (digits −1/0/+1, ~50 units built; Setun-70 followed in 1970 as a stack machine).

- Claims worth recording: ~63% digit-count of binary (log₃2 ≈ 0.63); negative numbers free by symmetry; vendor-era claims of ~1/7 the component count of contemporary binary machines and exceptional reliability (ran "without debugging" after assembly); 2.5× cheaper than the binary machine that replaced it at MSU; ~27,500 rubles/unit; magnetic elements at 3.5 rubles.
- **Ruling: curiosity, no novelty entry.** The information-density argument is a red herring at the gate level — binary two-input devices dominate because a trit needs ~1.58 bits of state reliability, and every "fewer wires" claim was measured against 1958 ferrite-diode economics, not transistors. Knuth's famous aside (balanced ternary as "the prettiest number system") is aesthetic, not a single-core lever. If the campaign ever needs a one-liner: *Setun proves economics, not arithmetic, pick the radix.*

---

## 5. T1 / T2 / T3 separation

- **T1 (specific workload, measured-portfolio >10×):** E2K adds nothing measured; §2.4's loop-mode emulation test could matter if the T1 workload is loop-dominated. Minor.
- **T2 (representative suite, ~5–7× measured portfolio):** N-1 (deferred-fault speculation) is the relevant one — it is the ISA-level enabler for the BatchedDependentLoad pass and the speculative-VA→PA lever; N-2 (loop mode) plausibly worth 5–15% on loop-heavy T2 segments *if* the falsifier shows the hardware does something a schedule cannot. Both cheap to test; neither yet measured.
- **T3 (legacy binaries, ~3.5–4.5× revised ceiling):** E2K is confirmatory on both sides — DBT works for compatibility (shipping 20 years) but the ceiling is real (2.62–3.15× system-level deficit against a modern Xeon is mostly clock/core-count/memory, *not* translation overhead; the translation-specific overhead remains unquantified in public data — flag as an open measurement). Merger action: append to Denver/D4 DBT entries.

---

## 6. Novelty entries staged (DO NOT merge — for the phase-5 DB editor)

### N-1 — Deferred-fault explicit speculation (E2K-class): statically-scheduled OoO substitute
- **Mechanism:** per-syllable speculation flag set by the compiler; hardware records faults of speculative ops and resolves them at commit with precise register context; combined with 32 predicate regs and split prepare-to-branch. Lets an in-order short-pipeline wide core hoist loads/ops past control flow without an OoO window or fault-squashing machinery.
- **Why missed:** Phase 4 excluded "VLIW/EPIC" as a class; E2K is the one shipped EPIC-descendant where *scalar check-deferred speculation is the central mechanism*, and it is still deployed in 2025/2026 silicon.
- **Strongest evidence:** Babayan, "E2K Technology and Implementation", Springer LNCS 2001 (mechanism [VENDOR]); DeMone, Real World Tech, 2000 (independent instruction/pipeline anatomy [ACADEMIC]); Elbrus-1 (1979) lineage claim [VENDOR]. No third-party IPC measurements exist — the performance claim itself is [SPECULATIVE] until someone runs one.
- **Single-core compliance:** total.
- **Relation to existing entries:** dual of D2 speculative VA→PA (predict address in HW vs defer faults in HW); prerequisite affordance for D4 BatchedDependentLoad. Cross-link, don't double-count.
- **Cheap falsifier:** 1–2 days in the E2f probe — hoisted loads + deferred fault handling (recoverable loads / signal-guarded batch) vs the measured 4.2× batched baseline.

### N-2 — Wide hardware loop mode with induction/recurrence support (E2K loop buffer + "shift-register")
- **Mechanism:** loop body captured once in a loop buffer and re-executed at full width with hardware loop control, based-register/predicate remapping, automatic array-address forwarding, and hardware recurrence shift-registers. Claims up to ~23 ops/cycle in loop mode [VENDOR, unverified].
- **Why missed:** front-end catalogued LSD/µop-cache/trace-cache (instruction capture) but not loop-*execution* capture with induction and recurrences owned by hardware at VLIW width.
- **Strongest evidence:** Babayan's own architecture feature list (elbrus2k mirror) [VENDOR]; mechanism consistent with DeMone's pipeline description [ACADEMIC]. Zero independent measurements.
- **Single-core compliance:** total.
- **Cheap falsifier:** hours in E2f probe — unroll + icache-pinned loop + precomputed induction regs; if ≥80% of the conceptual gain is recovered by scheduling alone, the hardware is unnecessary.
- **Expected value:** 5–15% on loop-heavy T2 segments, *conditional on the falsifier*.

### N-3 — Register windows with autonomous hidden spill/fill stack (29K-style circular windows)
- **Mechanism:** circular windowing + base-offset logical→physical register translation stage + hardware spill/fill engine to a hidden stack, removing call/return save-restore from the executed stream.
- **Why missed:** treated as abandoned history; not re-examined as the spill-relief lever that deep software pipelining requires.
- **Strongest evidence:** DeMone RWT 2000 p.2 [ACADEMIC]; counter-evidence: IA-64 RSE latency/complexity; windowed ISAs extinct in mainstream.
- **Single-core compliance:** yes, but ISA-level — software can only emulate the effect (call-chain inlining + deferred spills).
- **Cheap falsifier:** leaf-aggregation experiment, ~1 day; kill threshold <2–3% on T2 suite.
- **Expected value:** low. Stage for completeness; expect to mark dead.

### Evidence-updates (append to existing entries, no new entries)
- **Denver translation-ceiling (D1/excluded):** append Elbrus as a second, production-shipped, 20-year data point; note the 85–90% translator claim [VENDOR] vs informal measured reality.
- **D4 DBT-as-optimizer for T3:** append the enumerated E2K hardware-DBT support list (two virtual spaces, call/return cache, SMC detection, LOCK prefix, precise-interrupt context) as the "what the ISA must provide" checklist.
- **D1 tagged memory/CHERI-picking:** append Elbrus-1 (1979) + E2K as the longest-running hardware-checked-pointer deployment.

### Dropped threads
- Setun ternary (radix choice is economics-bound, no single-core lever). BESM-6 (priority footnote only). BK-0010 (clone, nothing). Self-resetting/differential circuit logic (25–30% clock-frequency claim is 1990s board-era design, unverifiable, not an architecture lever).

---

## 7. Sources

1. B. Babayan, *E2K Technology and Implementation*, Springer LNCS (ICCS 2001) — mechanism, feature lists (mirror: elbrus2k.wikidot.com "Elbrus 2000", Babayan's own text).
2. P. DeMone, *From Russia, With Skepticism*, Real World Tech, Aug 13 2000 (pp. 1–6) — independent anatomy, area/power critique, "VLI-CISC" framing.
3. K. Diefendorff, *The Russians Are Coming*, Microprocessor Report, Feb 15 1999 — original claims (135/350 SPEC95).
4. Tom's Hardware (2021): Elbrus-8C SPEC CPU 2017 quad-chip vs dual Xeon Gold 6230 (2.62–3.15×); Sberbank trial ("completely unacceptable platform"); gaming benchmarks (RX 580, ~2010-era titles).
5. Wikipedia: Elbrus-8S, BESM-6, Setun, Register window (shipping-spec cross-check).
6. A. Smirnov, *Some Hardware Aspects of the BESM-6 Design*, Sorucom 2006 (HAL hal-01568415) — BESM-6 "water pipe", 16-word buffer.
7. Brusentsov & Malinovsky, *Ternary Computers: The Setun and the Setun 70* (HAL hal-01568401) — Setun economics/claims.
8. MCST/TAdviser 2025–2026 news lines — Elbrus-16C samples, Elbrus-2C3/4C production status (low confidence, conflicting reports; treat as [SPECULATIVE] status, not performance).
