# Phase 3, Lane: Hardware Enablers — Validation Report

Lane scope: validate/refute the Phase 2 hardware-enabler stack, thread by thread,
against primary sources. Method: full-text retrieval of the cited papers (arXiv
HTML/PDF, CARRV proceedings PDF, HAL thesis PDF) plus artifact searches on GitHub
/APIs and 8+ web searches. Every numeric claim below is taken from the paper text
itself, labeled with evidence class, and separated by T1 (single workload) /
T2 (representative suite) / T3 (legacy binary). One unverifiable thread (Sherlok)
was dropped per lane rules rather than cited.

Verification date: 2026-12 (all artifact checks run on this date).

---

## Thread 1 — AMU / asynchronous memory instructions (Wang et al.)

**Papers found (confirmed both exist, confirmed lineage):**
1. CARRV 2022: Luming Wang, Xu Zhang, Songyue Wang, Zhuolun Jiang, Tianyue Lu,
   Mingyu Chen, Siwei Luo, Keji Huang, "Architecture and RISC-V ISA Extension
   Supporting Massively Parallel Asynchronous Memory Access,"
   https://carrv.github.io/2022/papers/CARRV2022_paper_9_Wang.pdf [ACADEMIC —
   full text read].
2. TACO 2024 (extended): same team, "Asynchronous Memory Access Unit: Exploiting
   Massive Parallelism for Far Memory Access," ACM TACO, Sept. 2024,
   doi:10.1145/3663479; arXiv:2404.11044 [ACADEMIC — abstract + full text read].
3. There is also an earlier journal version, "Asynchronous memory access unit for
   general purpose processors," ScienceDirect pii:S2772485922000485 (2022).

**The 2.42× claim — context verified, and the context is decisive:**
- TACO 2024: **2.42× average on memory-bound benchmarks with 1 µs *additional
  far-memory latency***, on a cycle-accurate gem5 model of a RISC-V OoO core,
  AMU re-purposing part of L2 as scratchpad, >130 outstanding async requests;
  max 26.86× on HPCC Random Access (GUPS) at 5 µs latency. [ACADEMIC, MEASURED
  in simulation]
- CARRV 2022 version: **11× average** on memory-sensitive benchmarks at 2 µs
  added latency — but on an **in-order** NutShell RISC-V core (Chisel RTL,
  FPGA prototype on ZYNQ ZU19EG, emulated far-memory path; NutShell runs at
  200 MHz on the board, projected to 2 GHz). HPCC GUPS reaches 238 in-flight
  requests. [ACADEMIC, MEASURED on FPGA]
- **Critical scope caveat for the 10× thesis:** both headline numbers are
  measured at **microsecond-scale far memory (CXL/NVMM/disaggregated class)**,
  where per-request latency (1–5 µs ≈ 2,000–10,000 cycles) makes OoO MLP
  collapse. The benefit of asynchronous semantics scales with the latency being
  hidden. At local-DRAM latency (~100 ns), the same mechanism buys far less —
  the paper never claims a DRAM-latency number. **The Phase 2 synthesis's use of
  AMU's 2.42× as an input to the "core-side W2 potential ~2.6–3.6×" (DRAM-latency,
  W2 pointer-workload) stack is a latency-regime transfer that the source does
  not support.** E7' (ChampSim Hermes/AMU validation) must re-derive this from
  scratch; expected honest value at DRAM latency is close to what MLP-window
  widening alone gives (see Hermes numbers, Thread 2, and Zen-5's 58 MSHRs/thread).

**Code/RTL public?** No. Searched GitHub ("asynchronous memory access unit
RISC-V", "AMU far memory gem5") and the paper texts for artifact links: the
Chisel/FPGA prototype is described in detail in the CARRV paper but **no public
repository or RTL release was found as of the verification date**. Strongest
public artifact: the two papers themselves (CARRV PDF is the build/RTL
description: NutShell + AXI delay emulator + coroutine framework).

**Classification: latent-parallel only.** AMU's mechanism (issue without waiting
for response) helps *independent* far-memory requests; a serial pointer chain
(load N+1 needs load N's data) gains nothing from async semantics — you cannot
issue load N+1 before load N returns. Confirmed by the paper's own extremes:
GUPS (massively independent random accesses) 26.86×; serial-dependent codes get
no headline claim. Good fit: T1 far-memory data-parallel workloads. Not a W2
(DRAM-latency serial-chain) lever.

**Verdict: mechanism confirmed and well-measured [ACADEMIC]; transferability to
DRAM-latency core workloads unproven; no public artifact. Downgrade AMU's role
in the 10× projection from "core-side W2 enabler" to "far-memory regime enabler
(T1 data-center), pending E7' re-measurement."**

---

## Thread 2 — Hermes hierarchy bypass (Bera et al., MICRO 2022)

**Paper:** Rahul Bera, Konstantinos Kanellopoulos, Shankar Balachandran,
David Novo, Ataberk Olgun, Mohammad Sadrosadati, Onur Mutlu, "Hermes:
Accelerating Long-Latency Load Requests via Perceptron-Based Off-Chip Load
Prediction," MICRO 2022 (doi:10.1109/MICRO56248.2022.00015); arXiv:2209.00188
[v2 and v4 full texts read]. **"We open-source Hermes" is in the abstract.**

**Source public? Yes — the strongest artifact in this lane:**
- https://github.com/CMU-SAFARI/Hermes — MIT license, 78 stars, actively
  maintained (last push 2026-09), Zenodo DOI 10.5281/zenodo.6909799.
- ChampSim fork; two core models provided: `glc` (Intel Golden Cove-class) and
  `firestorm` (Apple A14-class); trace download scripts for the paper's traces
  (SPEC06/17 via DPC2/3, PARSEC + Ligra via Pythia's open traces, CVP commercial
  traces). Reproducible today.

**IPC gains — corrected against the primary source:**
- Hermes-O alone vs no-prefetching baseline: **+11.5% average** (single-core,
  110 traces) [ACADEMIC, MEASURED in ChampSim].
- Hermes-O combined with the best SOTA prefetcher (Pythia): **+5.4% average
  (up to 23.4%)** over Pythia alone, single-core; **+5.1% (up to 25.7%)**
  eight-core; **+6.2% (up to 32.2%)** bandwidth-constrained. Composition holds
  with every prefetcher tested (SPP +5.1%, Bingo +6.2%, MLOP +7.6%, SMS +7.7%
  avg).
- Per-trace extremes: highest 2.3× (compute_int_539), lowest 0.8× (605.mcf_s).
  Hermes beats Pythia in 51/110 traces (by 7.9% avg); Pythia wins the other 59
  by 26% — they are complementary, and Hermes+Pythia wins in almost every trace.
- Predictor: POPET, 77.1% accuracy / 74.3% coverage off-chip-load prediction,
  4 KB/core storage (Pythia: 25.5 KB); memory-request inflation only 0.5%/1%
  perf vs Pythia's 2%/1%.
- **Correction to this lane's intake: the "34.08% single-core / 24.09%
  multi-core IPC improvement" figures circulating in secondary sources were NOT
  found in either arXiv version of the paper (v2/v4 checked by full-text search)
  and are dropped as unverifiable.** The honest headline is +11.5% standalone /
  +5–8% on top of SOTA prefetching, with a 2.3× best-case trace.

**Where the gains live:** the mechanism removes the *on-chip hierarchy probe
latency* (L1-probe miss → L2/L3 walk) from the critical path of loads that will
miss to DRAM anyway. This is a **constant-term subtraction per long-latency
load**. On a serial pointer chase at DRAM latency, it shaves ~10–20 cycles off a
~200+ cycle hop (~5–10%); on latent-parallel bursts (many independent misses,
e.g. compute_int_539, Ligra/BFS-type traces) it prevents issue/probe
serialization and gives up to 2.3×. So: **small but real for serial chains;
larger for latent-parallel memory storms.** Validates Phase 2's mechanism claim
("only PIM is not the only way to attack the latency term") but does NOT support
stacking Hermes into a multi-x W2 multiplier: its own paper shows it is
additive-on-top-of-prefetching at ~+5–8%.

**Verdict: mechanism confirmed, artifact excellent (best-in-lane), magnitude
corrected downward. Hermes is a ~1.05–1.12× technique on T2, up to ~2.3× on the
most latency-stormed T1 traces, T3 not demonstrated.**

---

## Thread 3 — Address/pointer prediction lineage (Bekerman ISCA 1999 → 2023–2025 revivals)

**Root confirmed:** M. Bekerman, A. Yoaz, F. Gabbay, S. Jourdan, M. Kalaev,
R. Ronen (Intel Haifa), "Early Load Address Resolution via Register Tracking,"
ISCA 1999 (IEEE doc 854400). Mechanism confirmed: non-speculative early
effective-address computation via ESP/register tracking. **The speedup figure
("12–17%") attached to this paper in secondary sources could not be verified
against the primary text and is dropped.** Companion same-year paper:
"Correlated Load Address Predictors," ISCA 1999 (ACM 10.1145/307338.300984).
[ACADEMIC]

**The lineage revived, 2023–2025 (all verified):**
1. **Ravenel, Perais, Dupont de Dinechin, Pétrot, "Architecting Value Prediction
   around In-Order Execution," HPCA 2025** (HAL hal-05032246, full text read).
   Kalray co-authored — industry participation. Value+address prediction with a
   tiny speculative L0 "minicache" on an in-order RISC-V CVA6 core in gem5:
   **+38.4% geomean over CVA6, recovering 86.7% / 46.3% of the gains of
   comparable OoO cores with 32/16-entry and 64/32-entry ROB** [ACADEMIC,
   MEASURED in simulation]. This is the single most direct modern datapoint
   that *predicted addresses can substitute for OoO machinery* — and it is
   in-order-side evidence, i.e., it argues speculation-on-predicted-addresses
   can replace scheduling depth, not just extend it.
2. **MASCOT, "Predicting Memory Dependencies and Opportunities for Speculative
   Memory Bypassing," HPCA 2025** (10.1109/HPCA61900.2025.00016) — store→load
   value bypass on predicted dependencies. [ACADEMIC]
3. **Doppelganger Loads, Själander et al., ISCA 2023** — safe load
   re-execution/replay class; documents why naive predicted-value propagation
   is unsafe (speculative-value propagation security exposure). [ACADEMIC]
4. Sherlok (ISPASS 2022) — **could not be verified by full-text or arXiv API
   search in this lane's budget; DROPPED per rules.**

**Why this thread matters most for the 10× thesis:** this is the **only
mechanism in the entire hardware-enabler stack that attacks the serial
dependence chain itself** — speculative issue of load N+1 with a *predicted*
address before load N returns. Everything else (AMU, Hermes, IMPICA, width) only
removes constant per-access overheads or exploits latent parallelism. The Phase 2
synthesis already marks it "never shipped"; the 2025 revivals show it is active
research, and Doppelganger/Spectre-lineage work prices its security cost. The
recommended E9' experiment (ChampSim, Bekerman-lineage address prediction on W2
traces) remains the right falsification test, and now has a 2025 reference
design (Ravenel et al.) to copy the predictor/validation structure from.

**Strongest public artifact:** Ravenel et al. HPCA 2025 full PDF on HAL (no
public repo found); Bekerman 1999 is paywalled (IEEE). No code artifact for
this thread; it is an experiment to build, not to reuse.

**Classification: serial-chain mechanism (primary); also raises latent-parallel
coverage.** Verdict: lineage confirmed, modern revival confirmed with measured
in-order +38.4% [ACADEMIC]; core-side W2 value on OoO cores still unmeasured —
E9' pending; security tax unpriced (CleanupSpec −5.1% / InvisiSpec-class budget
from Phase 2 applies).

---

## Thread 4 — Near-memory pointer traversal (IMPICA ICCD 2016; MIMDRAM)

**IMPICA:** K. Hsieh, S. Khan, N. Vijaykumar, K.K. Chang, B. Nikolic, O. Mutlu,
S. Devadas, "Accelerating Pointer Chasing in 3D-Stacked Memory: Challenges,
Mechanisms, Evaluation," **ICCD 2016** (venue re-confirmed; authors corrected —
Hsieh et al., not Ahn) [ACADEMIC, numbers from paper]:
- linked-list traversal **+92%** (1.92×), hash-table **+29%**, B-tree **+18%**
  (pointer-chasing microbenchmarks, latency-limited);
- end-to-end DBx1000 transactions: **+16% throughput / −13% latency** (T2-ish,
  whole-application).
This confirms Phase 2's correction that whole-app IMPICA gains are 1.2–1.9× at
best, not more. The per-hop win is bounded: 3D-stacked memory roughly halves
the per-hop latency by removing the CPU round trip; a serial chain's speedup
≤ (hop latency)/(near-mem hop latency) ≈ ~2× even ideally — the measured 1.92×
on linked lists is essentially that bound.

**MIMDRAM — venue and scope correction:** G.F. Oliveira et al., "MIMDRAM: An
End-to-End Processing-Using-DRAM System for High-Throughput, Energy-Efficient
and Programmer-Transparent Multiple-Instruction Multiple-Data Processing," is
**HPCA 2024, not ISCA 2024** (arXiv:2402.19080). Reported numbers: **34× perf /
14.3× energy vs a state-of-the-art PUD (processing-using-DRAM) framework;
30.6×/6.8× energy efficiency vs high-end CPU/GPU; +19% throughput when
co-running applications** [ACADEMIC, MEASURED in simulation]. Scope warning:
MIMDRAM is bulk **MIMD data-parallel** PUD — it is NOT a pointer-traversal
mechanism; its gains are vs *other PUD frameworks* on data-parallel kernels,
not vs a CPU on serial pointer chains. It belongs to the algorithmic/data-parallel
lane, and citing it as a pointer-chasing enabler would be a category error.

**Strongest public artifact: CMU-SAFARI/IMPICA** — public gem5-based simulator
modeling 3D-stacked memory plus the IMPICA workloads. Reusable today.
MIMDRAM has no public RTL/simulator found.

**Classification: IMPICA = serial-chain mechanism (the hardware analog of the
serial-chain thesis), bounded by ~2× per-hop physics on T1, 1.16× at
whole-app T2. MIMDRAM = latent-parallel/data-parallel only.**

---

## Thread 5 — 16-wide clustered issue (Michaud/Mondelli/Seznec, TACO 2015)

**Paper confirmed:** "Revisiting Clustered Microarchitecture for Future
Superscalar Cores: A Case for Wide Issue Clusters," ACM TACO 12(3), 2015
(10.1145/2800787); authors Pierre Michaud, Andrea Mondelli, André Seznec.
Follow-up: Andrea Mondelli, "Revisiting Wide Superscalar Microarchitecture,"
Inria PhD thesis, 2017 (HAL tel-01597752, 136 pp, full text read — it contains
the definitive numbers) [ACADEMIC].

**Numbers, from the primary text (thesis Ch. 3; these supersede the Phase 2
"+25–40%" paraphrase):**
- Baseline: Haswell-inspired x86 OoO with **8 INT + 3 FP execution ports**
  (INT/FP already split), 128 phys regs — i.e., a Firestorm-class wide core.
- Clustered config: INT cluster duplicated → **16 INT-side issue/execute
  ports total (8 ALUs + 6 AGUs), 4 FP**, banked L1D, DL1 latency 3→4 cycles,
  2-cycle (or 3-cycle) intercluster delay, Mod-N steering.
- **With the same total instruction-window capacity as baseline: clustering
  brings NO IPC gain at 3-cycle intercluster delay** — the load-bearing
  condition is window size, not width.
- **With doubled window (RBWiiﬀccw): +14.3% IPC on SPEC INT, +29.6% on SPEC FP
  at 2-cycle intercluster delay (Mod-64); +12.9%/+28.0% at 3 cycles; adaptive
  steering +14.1%/+28.8% at 3 cycles.**
So Phase 2's "+25–40% IPC" is accurate only for FP/mean-mix; the integer
half of a representative suite sees ~+13–14%. Blended honest figure:
**~+15–25% at constant clock, at the price of ~2× scheduling/register state
and a doubled window.** Amdahl-capped: this multiplies only the compute-bound
fraction of memory-bound code, so on W2-class traces its end-to-end contribution
is second-order next to the memory threads.

**Silicon follow-up: none found.** Checked current production frontier: Apple
Firestorm-class (8-wide) is the widest shipped core; Intel Golden Cove-class is
6-wide; no 16-wide or clustered-scheduler production core exists as of the
verification date; 2023–2024 follow-up activity remains academic. The Inria line
has no public simulator (internal model) — strongest public artifact is the
**Mondelli thesis PDF (HAL tel-01597752)** with full configuration tables and
per-benchmark figures, sufficient to re-implement in gem5 (est. 2–4 weeks).

**Classification: latent-parallel only.** Adds issue/execute width and window;
does nothing for serial dependence chains. **Verdict: numbers confirmed and
corrected [ACADEMIC, simulation-only]; no silicon follow-up; keep as
"clustered 12–16-wide costs ~2× state for ~1.25–1.4× blended IPC" (H7
amendment), and demote the FP-side +30% from suite-level claims.**

---

## Cross-cutting synthesis for the 10× thesis

**Serial-chain vs latent-parallel assignment (the decisive split):**

| Mechanism | Serial chain (W2 chase, ~30 cyc/hop, 1.08× measured wall) | Latent-parallel (independent misses) | Regime it was measured in |
|---|---|---|---|
| AMU async loads | ✗ no effect (dependence blocks issue) | ✓✓ (GUPS 26.86×) | **far memory, 1–5 µs** — NOT DRAM |
| Hermes bypass | ~ (+5–10%, constant-term shave) | ✓✓ (up to 2.3×/trace) | DRAM, normal hierarchy |
| Address prediction (Bekerman → HPCA'25) | ✓✓ only mechanism that attacks the chain | ✓ | in-order CVA6, DRAM |
| IMPICA near-mem PIM | ✓✓ but bounded ~2× per-hop physics | ~ | 3D-stacked memory |
| MIMDRAM | ✗ | ✓✓ (34× vs PUD framework) | bulk data-parallel kernels |
| 16-wide clustered | ✗ | ✓ (+14.3% INT / +29.6% FP) | compute-bound ILP, constant clock |

**T1/T2/T3 ledger:**
- **T1:** >2× confirmed repeatedly on single memory-bound workloads (AMU GUPS
  26.86× far-memory; Hermes 2.3×/trace DRAM; IMPICA 1.92× linked lists).
  Hardware enablers are credible for targeted 10× only when the workload is
  latent-parallel AND the latency regime matches.
- **T2:** every validated mechanism contributes ~1.05–1.35× at suite level
  (Hermes +11.5% standalone, +5–8% on SOTA prefetching; clustered 16-wide
  ~+15–25% blended; IMPICA 1.16× whole-app). Consistent with Phase 2's
  conclusion: no purely hardware portfolio reaches 10× on a representative suite.
- **T3:** no thread demonstrated legacy-binary (no-ISA-change) gains beyond
  Hermes-class ~1.1×; AMU/IMPICA/MIMDRAM all require new ISA/runtime or new
  memory subsystems.

**Corrections this lane forces on Phase 2 (SYNTHESIS.md §2/§3):**
1. **AMU 2.42× must be tagged "far-memory regime (1 µs)" wherever it appears.**
   Using it for the DRAM-latency "core-side W2 ~2.6–3.6×" stack is a regime
   transfer the source does not license. E7' re-derivation required; the honest
   prior is now much lower.
2. **Hermes headline figures corrected to +11.5% standalone / +5.4–6.2% on top
   of SOTA prefetching (max +23.4–32.2%, one trace 2.3×).** The "34.08%/24.09%"
   figures from secondary sources are unverifiable and dropped. Hermes remains
   the best *validated* hierarchy-latency attack with the best artifact, but it
   is a ~1.1× technique, not a multiplier.
3. **16-wide clustered: +14.3% INT / +29.6% FP at 2-cycle ICD with a doubled
   window; no gain at all without window doubling.** "+25–40%" should be
   restated as "+15–25% blended, FP-skewed."
4. **MIMDRAM: HPCA 2024 (not ISCA 2024); data-parallel PUD, not pointer
   traversal** — move it out of this lane's stack into the algorithmic lane.
5. **IMPICA authorship: Hsieh et al.** (venue ICCD 2016 already corrected in
   Phase 2 — confirmed).
6. Dropped as unverifiable: Sherlok (ISPASS 2022) full-text presence, Bekerman
   1999 "12–17%" speedup figure, AMU public code.

**Revised core-side W2 stack judgment:** with AMU demoted to far-memory regime
and Hermes honestly priced at ~1.1×, the Phase 2 "2.6–3.6× core-side W2
potential" currently rests on (a) 58-MLP-class window/MSHR growth, (b) Hermes
~1.1×, (c) Bekerman-lineage address prediction (unmeasured on OoO, E9'). Only
(c) attacks the serial chain; without it the stack's plausible DRAM-latency
ceiling is closer to ~1.3–1.6×, reinforcing the Phase 2 position that the 10×
must be algorithm-first with hardware as enabler, not multiplier.

---

## Strongest public artifacts (ranked)

1. **CMU-SAFARI/Hermes** — MIT-licensed ChampSim fork (glc + firestorm models),
   78★, maintained 2026-09, Zenodo DOI, public trace download scripts. Directly
   reusable for E7'. https://github.com/CMU-SAFARI/Hermes
2. **CMU-SAFARI/IMPICA** — public gem5 3D-stacked-memory simulator + IMPICA
   workloads. Reusable for a pointer-traversal bound study.
   https://github.com/CMU-SAFARI/IMPICA
3. **Mondelli thesis (HAL tel-01597752)** — complete configuration tables and
   per-benchmark clustered-issue results; sufficient to port to gem5.
   https://inria.hal.science/tel-01597752
4. **Ravenel et al. HPCA 2025 (HAL hal-05032246)** — full paper, modern
   VP+AP-on-in-order reference design for E9'. No public repo found.
5. **AMU papers (CARRV 2022 PDF + arXiv:2404.11044)** — CARRV paper documents
   the Chisel/NutShell FPGA prototype in enough detail to rebuild; code/RTL
   not released.

---

## Top-3: what most moves or kills the 10× thesis

1. **Kills: the AMU 2.42× cannot be imported into the DRAM-latency W2 stack.**
   Both AMU headline numbers (2.42× TACO 2024; 11× CARRV 2022 on an in-order
   FPGA core) were measured at 1–5 µs far-memory latency, a regime where async
   semantics legitimately harvest hundreds of independent requests; at ~100 ns
   DRAM latency the mechanism's headroom collapses, and it cannot touch serial
   chains at all. Phase 2's 2.6–3.6× core-side W2 potential loses its largest
   input; the honest DRAM-latency stack now tops out near ~1.3–1.6× unless E9'
   (address prediction) delivers. This strengthens, not weakens, the
   "10× is algorithm-first" conclusion.
2. **Moves: speculative dependent-load issue from predicted addresses is the
   only serial-chain mechanism left standing — and it now has a modern, measured
   reference design.** Ravenel et al. (HPCA 2025, Kalray-co-authored) show
   VP+address-prediction with a speculative L0 minicache recovers +38.4% geomean
   on an in-order CVA6 — evidence the mechanism carries real weight in 2025
   research, at a priced security tax. E9' on W2 traces is the highest-value
   experiment in this lane and the last chance for a hardware path to a
   serial-chain multiplier.
3. **Moves (cheapest): Hermes is a production-grade, reusable lever to price
   hierarchy-latency removal honestly.** With public code on Goldencove/Firestorm
   core models and the paper's own numbers (+11.5% standalone, +5–8% on SOTA
   prefetching, 2.3× best trace), E7' can be run on an existing artifact in days,
   giving the thesis a defensible, reproducible number for "what does removing
   on-chip hierarchy latency buy at DRAM latency" — and a hard upper anchor for
   all core-side W2 projections.
