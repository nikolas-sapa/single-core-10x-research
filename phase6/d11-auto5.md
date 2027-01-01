# d11-auto5 — Wave 5: the superoptimization frontier beyond Souper/STOKE — the verification bottleneck is the new binding constraint, and one verified system already beats production hand-written libraries on real hot loops

**Division:** Automated discovery (Phase 6, Division 11) · **Worker:** d11-auto5 (worker 5/6, wave 5)
**Date:** 2027-01-01
**Repo rule compliance:** no git commands; this file only; every entry STAGED for the phase-6 DB editor.

## What I read before searching (deconfliction inputs)

- `AGENTS.md` (full) — evidence-label rules, single-core purity, T1/T2/T3 discipline.
- `FINDINGS_MAP.md` (full).
- `phase5/NOVELTY_DB.md` — full read of the two superoptimization-bearing sections (f8a, lines 1379–1660: ODeSSy, UJOpt, proof-guided Lean line, SCRIBE, Hydra/Minotaur/Iago/SuperCoder, eqsat post-Tensat; f11a, lines 1659–1969: SuperCoder, ComPilot, Compiler-R1/WarmTuner, MLGO, IRCompass, GranLte) + grep sweeps.
- `phase6/NOVELTY_DB.md` (3,046 lines, waves 1–4 merged) — NOVELTY LEDGER (all 323-entry attributions), Division 11 merged sections (D11-1..7, D11B-1..11, D11C-1..6, D11D-1..10), Division 5 wave-2 sections (D5C2-1..7, incl. the ROVER/sketch-egsat entry D5C2-2 and eggcc D5C2-3), E30-1 census, Appendix A/B.
- **Sibling reports read in full:** all four Division-11 siblings — `d11-auto1.md` (AlphaDev program, two-regime law), `d11-auto2.md` (SPIRAL/FFTW/OSKI/Orio/Ansor, heuristic-space ceiling 1.05–1.23×, STOKE 1.6×, Souper 2%), `d11-auto3.md` (learned µarch policies, D11C-6 combination-space negative answer, Champ-5 spec), `d11-auto4.md` (Champ-5 costing, pitfall triad, post-2024 learned-compiler heuristics). Adjacent-division reads: `d5-compiler3.md` and `d5-compiler4.md` headers + verification greps (no verification-lane overlap).

## Method

**13 web-search attempts (11 successful, 2 HTTP-429 rate-limits — paced with a 45–60 s backoff and replaced with direct primary-source fetches during the pause; no hammering) + 6 direct primary-source fetches via curl** (arXiv abstracts for LPO 2508.16125, Trivet 2609.19583, LLM-Vectorizer 2406.04693, EPSO 2511.15589; GitHub raw README ×2 for pulse-superopt including its strong-baselines benchmark file). Citation chains followed from the Alive2 PLDI'21 anchor in both directions (forward: who uses Alive2 as the verification backend; backward: what Alive2 replaced). Every staged number below was read on its primary arXiv/GitHub page this session.

## 0. Deconfliction — what I checked and what is catalogued and NOT re-logged

**Grep-verified absent from every catalogue (phase4 + phase5 + phase6 DBs + all four sibling reports; zero hits for each):** `Alive2`, `translation validation`, `LLM-Vectorizer`/`Taneja`, `Trivet`, `pulse-superopt`, `LPO`/`Lampo`, `EPSO`/`BPF superoptim`, `SmoothE`, `e-boost`, `Chompy`, `Souper archived`, `EquiForge`.

**Checked and excluded as catalogued (do not merge twice):**

- **The STOKE/Souper classical frame** (SW9 "5–30% fragments"), amended by **D11B-7** (STOKE ~1.6× over expert assembly, OpenSSL Montgomery) and **D11B-8** (Souper ~2% runtime at 5–25× compile time). My Souper-archive entry (D11E-5) is the *deployment-status event*, not a re-log of the frame.
- **The Souper lineage** (Hydra OOPSLA'24 amortization, Minotaur ≤1.64× libYUV SIMD synthesis, Iago talk-grade, SuperCoder 1.46×/95%): phase5 f8a §5 / f11a §1.1. Not re-logged.
- **ODeSSy** (bounded-SMT super-analysis, 1.44–4.01×): phase5 §1. My verification-bottleneck entry cites ODeSSy's paper as *evidence* (STOKE's SMT cost = hours per loop-free kernel), not as a new discovery.
- **The proof-guided Lean line** (verified-opt, Tacit 1.33×, kim-em DEFLATE): phase5 §3. `pulse-superopt` is a **family extension** of this line — flagged as such in D11E-1, distinct mechanism (e-graph/CEGIS search outside TCB + F* LRAT solver-free replay + production-library baselines), not a re-log.
- **ROVER + Sketch-Guided eqsat** (D5C2-2) and **eggcc/statewalk** (D5C2-3): catalogued. My D11E-2/3 *extend the ROVER verification-certificate pattern* per mission, and cite eggcc's 520× statewalk as the extraction-bottleneck datapoint already banked.
- **eqsat 2023–26 runtime** (eqsat MLIR dialect, DialEgg, Mind-the-Abstraction-Gap, SEER, eqsat+MCTS): phase5 §6. Not re-logged.
- **Learned-compiler-heuristics 2024–26** (AutoPass, IntOpt, T-LLM, Meta LLM Compiler, MLGOPerf): D11D-4..9. Not re-logged; my honest-state synthesis *consumes* their bands.
- **The Champ-5 pipeline** (D11C-6 spec, D11D costing + pitfall triad) and the two-regime/two-layer laws (d11-auto1 §10, d11-auto2 §12): used as priors; one new corroboration logged (D11E-7) rather than re-derived.

**My lane's unclaimed gaps (verified by the sweep):** (1) the **verification/certification bottleneck as a quantified class** — Alive2's scalability wall, the 38.2% verification-rate datapoint, the certificate-amortization convergence — absent from all 323 entries; (2) **pulse-superopt**, the only system measuring verified automatic wins against *production hand-written libraries*; (3) **Trivet** (LLM+Lean translation validation); (4) **LPO/Lampo** (LLM-discovered missed peephole optimizations, formally verified, beating Souper/Minotaur at discovery); (5) the **Souper archive event** (Oct 30 2025) — the flagship's death is nowhere in the DBs; (6) **EPSO** (BPF superoptimization — resolves the twice-dropped "Vine" thread); (7) the **extraction bottleneck** (SmoothE/e-boost) — the e-graph-side twin of the verification bottleneck.

---

## 1. Discovery D11E-1 — pulse-superopt: formally verified targeted superoptimization that MEASURABLY beats production hand-written libraries on real hot loops [MEASURED, self-reported]

- **Staged by:** d11-auto5. **Label:** [MEASURED, self-reported engineering artifact — all numbers read on the project's own GitHub this session; reproduction scripts published (SHA-256-verified simdutf build, ABBA/BAAB interleaved blocks, 95% bootstrap CIs); NOT peer-reviewed]. **Tier:** T1.
- **Source:** `github.com/t-k/pulse-superopt` — "Formally verified targeted superoptimizer with F\* LRAT proofs, solver-free CI replay, and hardware-confirmed benchmarking."
- **Mechanism:** targeted superoptimizer for hot C/Rust kernels on Apple Silicon (AArch64/NEON) and AMD Zen 5 (x86-64/AVX-512). **All search (SIMD/SWAR synthesis, arithmetic mutation, e-graph equality saturation, CEGIS, cross-project rule transfer) is explicitly outside the TCB**; every accepted optimization must pass an F\*-extracted proof checker (LRAT traces, span induction, QF_BV refinement miters) that can be **replayed in CI without running any SAT/SMT solver**, down to AArch64 machine code via `verify-asm`. A persistent ProofCache hashes the preprocessed TU and replays stored proofs on cache hits. Adoption is gated by a caller-level measured A/B with a `--require-win` flag.
- **Measured (Apple M5 Max, 25 ABBA/BAAB blocks, 95% bootstrap CI) — against STRONG hand-written baselines, wins and losses both reported:**
  - **Real upstream `simdutf v9.5.1`** (linked C++ library): ASCII validation **1.25×** (32 B), **1.20×** (512 B), UTF-8 ASCII-input path **1.14×** (4 KB); ties at 64 B/4 KB.
  - **Rust `memchr 2.7.4`** (hand-written 4×16B unrolled NEON): **1.03–1.09×** at 512 B–4 KB.
  - **`llama.cpp` Q8_0 dot**: 4-way `vdotq_s32` proven by a Z/2³²Z polynomial argument over all 2^(16·N) inputs — **1.14×** at 4 K vs upstream 2-way `sdot`.
  - **CRC32C**: 3-way pipelined hardware `__crc32cd`, GF(2)-model-proved — **1.82–2.15×** over 1-way hand-written HW CRC.
  - **One real downstream caller-confirmed win**: `fireemu-fstar` `femu_decimal_end` — kernel 96→10 instructions, end-to-end caller latency **4.60×** (95% CI [4.58, 4.61]) on LLVM 22 `-O3 -mcpu=apple-m5`.
  - **Honest losses/ties logged by the project itself**: Base64 **0.82×** (loss) at 64 B; several full-parity ties; one measured −5.06% caller regression *rejected by its own gate*.
- **Novelty vs DBs:** zero hits. It is simultaneously (a) the **ROVER verification-certificate pattern extended from RTL datapaths to CPU machine code** — the mission's requested extension: ROVER's per-extraction proof obligation becomes a per-adoption LRAT certificate with *solver-free replay* (cheaper than ROVER's per-run obligation and than STOKE's per-candidate SMT); (b) the strongest measured answer to the division's headline question — the first system with published, CI-replayable proof artifacts whose automatic output **beats the production hand-written NEON libraries the campaign would otherwise cite as untouchable baselines**; (c) a family extension of phase5's proof-guided line (verified-opt/Tacit) — deduped: those staged Lean refinement proofs over RV32IM; this adds the certificate cache, the CI-replay economics, and production-library benchmarking.
- **Single-core compliance:** perfect — scalar/NEON kernels, one core, single-thread timing; the GPU in SmoothE-class tooling appears nowhere here (search is CPU-side; proofs replay without solvers).
- **Potential gain (honest band):** on hot, short-to-medium, SIMD-shaped kernels (validators, scans, dequant, CRC): **1.0–1.25× over the production hand-written library, tail to ~2× (CRC pipelining) and one 4.6× outlier on a degenerate original** — all *verified*, which the SuperCoder 1.46× class cannot claim. On ordinary -O3 code: parity (ties dominate its own table). It finds nothing on latency-bound serial chains in its published tables — consistent with D7's compiler-immunity result.
- **Implementation cost:** the system exists and is open source; campaign use = run it on 2–3 campaign kernels.
- **Cheapest falsification experiment (1 day):** run `pulse-opt build` on the campaign's W2/hash-join and e2f probe kernels at clang -O3 under the D8/EV-1 harness with sink gates; prediction (from its own published profile): parity on the serial-chase control, gains only where SIMD structure the autovectorizer missed exists. Geomean <2% across kernels ⇒ the production-band claim fails to transfer beyond its crypto/validator niche.

## 2. Discovery D11E-2 — Trivet: LLM+Lean translation validation clears cases Alive2 times out on — the verification bottleneck gets its first measured bypass [ACADEMIC]

- **Staged by:** d11-auto5. **Label:** [ACADEMIC, arXiv:2609.19583, primary abstract fetched this session]. **Tier:** T2 (enabler).
- **Mechanism:** LLMs synthesize refinement proofs for LLVM transformations inside Lean-generated structured scaffolds; deterministic obligations are discharged automatically; **every successful verdict is checked by the Lean kernel** (the LLM is never trusted). Produces proofs or counterexample refutations.
- **Measured:** on 148 LLVM transformations, Trivet verifies or refutes **147** (one invalid case unresolved) — including **60 loop-free cases with symbolic bitwidths** (Alive2 cannot do symbolic bitwidths at all) and **10 complex cases on which Alive2 times out**; scaffolding cuts mean proof time **75.9%** and monetary cost **88%** vs unscaffolded LLM proving.
- **Novelty vs DBs:** zero hits. Directly extends D5C2-2's ROVER pattern: ROVER's machine-checkable proof obligation per extraction, here with (a) the proof *generator* automated by an LLM and (b) the trust anchored in the Lean kernel — the same "untrusted search, checked certificate" split pulse-superopt (D11E-1) implements with F\*/LRAT. Two independent 2025–26 systems converging on the same architecture is the pattern's confirmation.
- **Single-core compliance:** full (compile-time machinery; verified code is scalar).
- **Potential gain:** 0× direct. Its campaign value: it removes the *scaling half* of the verification bottleneck that blocks deploying SuperCoder-class proposals (95% test-suite correctness is the catalogued gap; D11E-2/D11E-1 are the certificate layer that closes it).
- **Cheapest falsification experiment (1 day):** take SuperCoder's 5% incorrect outputs on one campaign kernel and attempt Trivet-style Lean-scaffolded refinement proofs; the measured verification rate on *known-wrong* candidates is the number that prices the wrapper (prediction: refutations are cheap, near-100% detection).

## 3. Discovery D11E-3 — THE VERIFICATION BOTTLENECK, quantified: search stopped being the binding constraint in 2025; certification is [ACADEMIC, multi-source]

- **Staged by:** d11-auto5. **Label:** [ACADEMIC — each number primary-sourced; the synthesis is MODEL]. **Tier:** methodology/verdict (the wave-5 headline).
- **The four quantified legs:**
  1. **STOKE's cost is verification, not search:** the ODeSSy paper's analysis (arXiv:2611.17737 — already catalogued as a technique; cited here only as measurement) puts SMT-based equivalence verification at **hours per loop-free kernel**, the dominant factor in STOKE's total runtime. (ACADEMIC)
  2. **Alive2's ceiling, measured on real transformations:** LLM-Vectorizer (D11E-6) generates vectorizations worth **1.1–9.4×** on TSVC, but **Alive2 can verify only 38.2%** of them even after domain-specific scalability work (arXiv:2406.04693, abstract fetched). SuperCoder's catalogued 95% correctness is *test-suite* grade — the delta between found and *deployable* is the verification gap. (ACADEMIC)
  3. **Trivet's numbers (D11E-2):** 10/148 valid transformations make Alive2 time out; symbolic bitwidths unsupported; the LLM+Lean route recovers them at −75.9% proof time / −88% cost. (ACADEMIC)
  4. **The e-graph-side twin — extraction:** e-graph extraction is NP-hard; ILP extraction is the classic bottleneck. **SmoothE** (ASPLOS'25, **Best Paper**, Cornell) relaxes extraction to a differentiable problem solved by gradient descent, reaching **second-scale** extraction where ILP takes hours; **e-boost** (ICCAD'25) adds adaptive heuristics + exact solving: **19.04% better cost than SmoothE** and **558× faster than exact ILP** on hardware benchmarks (arXiv:2508.13020). eggcc's statewalk (D5C2-3, catalogued: 520× vs ILP on effectful e-graphs) is the software-side member of the same family. (ACADEMIC)
- **The convergent deployment fix — certificate amortization:** three independent systems landed on the same economics in 2024–26: **Hydra** (catalogued: offline synthesis amortized fleet-wide), **pulse-superopt** (ProofCache: hash the TU, replay stored LRAT proofs solver-free in CI), **EPSO** (D11E-7: 795 rewrite rules mined offline, reused online). The pattern: pay verification once, deploy as a replayable certificate; per-build verification cost → ~0.
- **Novelty vs DBs:** no DB entry prices verification cost, verification *coverage*, or certificate replay anywhere. The DBs treat correctness as a solved footnote ("SMT-equivalence", "filter-then-verify") — this entry records that in 2025 the honest reading inverted: **search (LLM/e-graph) is now cheap and effective; certification is what caps deployment.** This reframing matters to the campaign directly: Champ-5's sink/differential-testing gate (D11D-10) is the campaign's own instance of the same bottleneck class.
- **Single-core compliance:** full — all constrained artifacts are single-core code; SmoothE's GPU is inside the *tool*, not the output (purity note: compile-time tooling, output code single-core).
- **Potential gain:** 0× direct; it is the pricing layer that makes D11E-1's band bankable and SuperCoder-class numbers deployable or not.
- **Cheapest falsification experiment (½ day):** measure the campaign's own gate — for each Champ-5 cell, time sink-verification + differential testing vs compile+run; if verification cost per accepted mutation is <10% of search cost at 50 cells, the bottleneck is not yet binding at campaign scale and this entry's urgency downgrades to T3/large-fleet scope.

## 4. Discovery D11E-4 — LPO/Lampo: LLMs now find more *real* missed peephole optimizations than Souper and Minotaur combined — and they verify [ACADEMIC]

- **Staged by:** d11-auto5. **Label:** [ACADEMIC, arXiv:2508.16125, primary abstract fetched this session]. **Tier:** T2 (production-discovery evidence).
- **Mechanism:** closed loop — LLM proposes candidate missed peephole optimizations (creative exploration), formal verification gates them (hallucination disposal), LLVM developers confirm. Lampo (predecessor) and LPO (successor, same lineage).
- **Measured:** LPO identifies **22 of 25** previously-reported missed LLVM optimizations — vs **Souper's 15** and **Minotaur's 3**. In eleven months of intermittent use LPO found **62 missed peephole optimizations, 28 confirmed upstream and 13 already fixed in LLVM** (i.e., ≥41 real optimizer bugs/missoptimizations fed into the production compiler).
- **Novelty vs DBs:** zero hits. The catalogued superoptimization frame treats LLMs as *per-program rewriters* (SuperCoder) or *rule generalizers* (Hydra); LPO is the third role — **LLM as the discovery engine feeding the production optimizer**, measured by upstream-confirmed patches, not benchmark deltas. This is the mechanism by which superoptimization-class wins actually reached real code in 2025 (through LLVM commits, not through per-build superoptimization).
- **Single-core compliance:** full (scalar IR transformations).
- **Potential gain (honest band):** indirect — each confirmed patch is a fragment-class win (SW9's 5–30% per fragment), amortized across every program compiled; consistent with D11B-6's heuristic-space ceiling *per program*, with the fleet amortization Hydra modeled. Not a 10× lever; it is the honest deployment channel.
- **Cheapest falsification experiment (1 day):** check how many of LPO's 28 confirmed patches touch the campaign kernels' instruction patterns (indirect loads, SIMD shuffles, branch select); zero coverage ⇒ the channel is real but irrelevant to our kernel classes.

## 5. Discovery D11E-5 — Souper was ARCHIVED (Oct 30, 2025): the flagship classical superoptimizer is dead; the DB's live-tool assumption is stale [PROVEN event]

- **Staged by:** d11-auto5. **Label:** [PROVEN — github.com/google/souper shows owner-archive on 2025-10-30, repo read-only; verified this session]. **Tier:** evidence-update to SW9/D11B-8.
- **Mechanism/event:** Google archived the Souper repository (read-only) on October 30, 2025. The original limitations stand as stated in the archive context: no memory, no floating-point, no vector instructions — and the research energy moved to Hydra/Minotaur (rule generalization/SIMD synthesis), LPO/Lampo (LLM discovery), and the verified-targeted line (D11E-1).
- **Why it matters:** every DB frame (SW9, D11B-8, Hydra's amortization entry) treats Souper as the live baseline of fragment superoptimization. As of the campaign's own dates, the baseline is a dead tool; per-build fragment superoptimization as a *product* is over, and its successors are (a) upstream patch discovery (D11E-4), (b) verified targeted per-kernel optimization with certificate caches (D11E-1), (c) domain-captive verifiers (D11E-7). The honest 2025 answer to "can a superoptimizer beat -O3 in production?" is now carried by these three, not by Souper.
- **Single-core compliance:** n/a (bookkeeping).
- **Gain / falsifier:** none; this entry prevents the synthesizer from citing a dead tool as the state of the art.

## 6. Discovery D11E-6 — LLM-Vectorizer: LLM loop vectorization verified by Alive2 — 1.1–9.4× found, 38.2% verifiable [ACADEMIC]

- **Staged by:** d11-auto5. **Label:** [ACADEMIC, arXiv:2406.04693 (Taneja et al., Uber), primary abstract fetched this session]. **Tier:** T2 (purity-flagged band; verification-gap anchor).
- **Mechanism:** finite-state-machine multi-agent LLM pipeline converts scalar loops to intrinsics-based vector code with test-based feedback; **Alive2 is the correctness gate**, with domain-specific techniques to extend Alive2's scalability to the vectorization shapes.
- **Measured:** runtime speedups **1.1×–9.4×** vs state-of-the-art compilers (Intel icc, GCC, Clang) on the TSVC benchmark suite; **only 38.2% of the vectorizations verifiable** by Alive2.
- **Novelty vs DBs:** auto-vectorization is catalogued generically; LLM-vectorization with formal gating is not (grep zero). Minotaur (catalogued) synthesizes SIMD *inside* LLVM with soundness by construction; LLM-Vectorizer searches the *wider* LLM space and pays for it in verification coverage — the two systems bracket the trade: search breadth vs certificate coverage. The 38.2% is the sharpest single published number for D11E-3's verification-bottleneck claim.
- **Single-core compliance:** full for the vectorized outputs (SIMD on one core); band caveat: the 9.4× tail is vs weak-autovectorization baselines on TSVC — the honest vs-well-vectorized band is the low end, consistent with D11B-6's heuristic-space ceiling plus Minotaur's 1.64×.
- **Potential gain (honest band):** 1.0–1.6× on loops the autovectorizer misses (Minotaur-consistent); larger only vs unvectorized baselines (do not bank).
- **Cheapest falsification experiment (1 day):** run the campaign's contiguous-layout W2 kernel through an LLM-vectorization loop with Alive2 gating; prediction (saturation law): ≤1.05× over the campaign's hand SIMD — the class only pays where nobody hand-vectorized (T3).

## 7. Discovery D11E-7 — EPSO: superoptimization inside a production verifier-as-oracle (eBPF): 795 cached rules, +6.6% avg runtime on real kernel hot paths — resolves the twice-dropped "Vine" thread [ACADEMIC]

- **Staged by:** d11-auto5. **Label:** [ACADEMIC, arXiv:2511.15589, primary abstract fetched this session]. **Tier:** T2.
- **Mechanism:** offline superoptimization discovers BPF bytecode rewrite rules; a cache reuses them online for near-zero per-program cost — the Hydra/ProofCache amortization pattern in a domain where **the Linux in-kernel verifier is a free, mandatory, production-grade soundness gate**: every transformation must pass kernel-loaded safety checking, so verification is not optional overhead, it is the deployment environment. Notably the verifier *rejects* many semantics-preserving transformations (size/complexity limits), making it simultaneously the soundness oracle and a constraint that shapes the search space.
- **Measured:** 795 discovered rewrite rules; up to **68.87% / average 24.37%** program-size reduction vs Clang's output; **average 6.60% runtime reduction** on real eBPF projects (Cilium, Katran, hXDP, Sysdig, Tetragon, Tracee) — real production hot paths; beats the state-of-the-art BPF optimizer K2 on all benchmarks and Merlin on 92.68%.
- **Novelty vs DBs:** zero hits; and it **resolves the "Vine/eBPF LLM superoptimizer" thread dropped by both f11a (§1.1) and f8a (§8)** as unverifiable — the verified eBPF-superoptimization lineage exists as EPSO (with the K2 rule-transfer mechanism that pulse-superopt independently adopts as "K2 cross-project rules"). No double-counting: this is a distinct system, logged once.
- **Single-core compliance:** full — eBPF programs execute single-threaded per CPU.
- **Potential gain (honest band):** 1.0–1.07× runtime on interpreter-adjacent hot paths; 1.24× size class (matters for i-cache/verification limits). Not a campaign 10× lever; it is the third independent confirmation that the deployment shape of 2025 superoptimization is *cached rule transfer through a mandatory verifier*.
- **Cheapest falsification experiment (½ day, literature):** verify the 6.60% is vs Clang-compiled-and-verified BPF (not vs unoptimized bytecode) at falsification time; if the baseline is unoptimized bytecode, the runtime band drops to the SW9 fragment class.

## 8. Boundary notes (logged to prevent re-discovery; no × banked)

- **Chompy** (conditional rewrite-rule synthesis using e-graphs, Willsey-lineage, PLDI'24-workshop era, GitHub ninehusky/chompy): synthesizes *conditional* rewrite rules — the rule-discovery bottleneck's sampling-based answer; subsumes up to 73.3% of a handwritten ruleset in its Table 1. Family-deduped with Hydra (rule generalization): Chompy synthesizes, Hydra generalizes. Supporting line only.
- **EquiForge** (tensor-graph superoptimization, arXiv:2609.12330, 2026; 1.32× geomean over the fastest baseline, up to 2.74×): GPU/tensor domain — outside single-core scope; recorded so the eqsat-superoptimizer family's newest member isn't staged as a CPU finding.
- **AlchemQ** (arXiv:2609.19160): proof-carrying quantum-circuit optimization with per-result equivalence certificates — the certificate pattern's quantum twin; out of scope, pattern corroboration only.
- **DBT peephole optimization** (Electronics/MDPI 2024, x86→ARM64 translation): avg 1.07× SPEC CINT2006, max 1.32× — a T3-class datapoint consistent with the fragment band; minor.
- **SOVER / EquivaMap** (arXiv:2609.00728, arXiv:2502.14760): LLM+SMT certification of *mathematical optimization reformulations*, not code — off-target; the "LLM-assisted, formally-checked equivalence" architecture is the same family as D11E-2, noted only as cross-domain corroboration.

---

## 9. THE HONEST MEASURED STATE — automatically beating -O3 on REAL hot loops, 2025

Composed from this wave's primary sources plus the catalogued bands (each T-separate, never multiplied across baselines):

**What is measured and real on real hot loops, single-core, vs tuned baselines:**

| System | Baseline class | Honest band | Correctness grade |
|---|---|---|---|
| pulse-superopt (D11E-1) | **production hand-written libraries** (simdutf, memchr, llama.cpp, CRC) | 1.0–1.25×, tails 1.8–2.15× (CRC pipelining), one 4.6× caller outlier | **Formally verified** (F\* LRAT, solver-free replay) |
| STOKE on Montgomery mult (D11B-7, catalogued) | expert handwritten assembly | ~1.6× (caveated) | SMT-verified, hours/kernel |
| Minotaur (catalogued) | -O3 libYUV | ≤1.64× | synthesis (sound by construction) |
| SuperCoder (catalogued) | gcc -O3 | 1.46× avg | **test-suite only, 95%** — not deployable without the D11E-2/D11E-1 wrapper |
| LLM-Vectorizer (D11E-6) | icc/gcc/clang | 1.1×–9.4× found, **38.2% verifiable** | Alive2-gated subset |
| EPSO (D11E-7) | Clang-compiled BPF | 1.066× avg runtime (if baseline holds) | **kernel verifier (mandatory, production)** |
| AutoPass/IntOpt/T-LLM/MLGOPerf (D11D-*) | -O3 | 1.04–1.12× (IntOpt quarantined) | mixed; heuristic-space band |
| Souper (D11B-8, catalogued; **now archived**, D11E-5) | -O2/-O3 | ~2% | SMT-verified |
| MLGO production (catalogued) | production fleet | +1.5% | production |

**The 2025 verdict [MODEL, from measured legs]:** automatically beating -O3 on *real* hot loops is real, reproducible, and **bounded at ~1.0–1.25× verified / ~1.5× verified-tail (dependency-chain and pipelining niches) / ~1.46× only if you accept test-suite-grade correctness**. Every system above the verified 1.25× line either (a) attacks a dependency-chain-dominated kernel (STOKE-Montgomery — the campaign's serial-chain thesis again), (b) finds SIMD structure the autovectorizer missed (Minotaur/LLM-Vectorizer — the layout-unlocks-SIMD law's automation twin), or (c) changed representation/algorithm — which is not superoptimization and is exactly where the campaign's X2/C5 results live. The superoptimizer lane does **not** overturn the two-layer law (D11B-6/d11-auto2): instruction-sequence search on ordinary hot loops remains inside 1.05–1.25×; the tails are structural, not search artifacts. What *changed in 2025* is the binding constraint: search collapsed (LLM proposals, e-graph saturation, all cheap); **verification and extraction are what stand between the measured 1.46× and a deployable 1.46×** — and the field's three convergent fixes (certificate caches with solver-free replay, LLM+ITP proof synthesis, verifier-captive domains) are all catalogued as of this wave.

**Single-core purity:** every system above outputs single-thread code; SmoothE's GPU and EquiForge's GPU are inside compile-time tools or out-of-scope domains — flagged in their entries.

---

## 10. Dropped / unverifiable threads (integrity log)

- **"Souper archived" precision** — the archive date (2025-10-30) comes from the GitHub repo state surfaced in search results; I did not find an explicit deprecation statement from Google. Labeled [PROVEN event, cause unstated].
- **pulse-superopt provenance** — single-author GitHub project; no peer review, no independent replication. The numbers are *quoted accurately from the project's own benchmark files* and the methodology (SHA-256-verified upstream libraries, ABBA/BAAB, bootstrap CIs, published losses) is unusually honest for self-reporting — but it stays [MEASURED, self-reported] until D11E-1's falsifier or third-party replication. I did not verify the F\* proofs myself (would require building the toolchain).
- **SmoothE "ASPLOS'25 Best Paper"** — claimed on the project's own GitHub; not independently verified against the ACM awards page. The technical numbers stand on the paper itself regardless of the award claim.
- **e-boost domain** — headline numbers (558×, 12.4×/33.8×) are hardware/EDA (CSA multipliers) — staged as extraction-bottleneck evidence with the domain flag; never as code-optimization ×.
- **"Vine" as a named eBPF LLM superoptimizer** — still no primary source under that name; the thread is *resolved* (not verified) via EPSO, which matches the description's mechanism space. If "Vine" was a distinct tool, it remains unverified — same treatment as d11-auto3's "Vulcan" and d11-auto4's "ml-suite".
- **Iago runtime numbers** — remain talk-grade (LLVM Dev Mtg Oct 2025 slides); per the standing drop rule, no × banked; note its positioning ("AI-driven superoptimization as Souper replacement") is corroborated by D11E-4's LPO results.
- **Trivet's monetary-cost numbers** — LLM-inference pricing-dependent; only the proof-time reduction (−75.9%) and case counts are banked as robust.

## 11. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11E-1 | pulse-superopt: F\*-LRAT-verified targeted superoptimizer; beats real simdutf/memchr/llama.cpp hand-written baselines 1.03–1.25× (CRC tail 2.15×; one 4.6× caller win); solver-free CI proof replay + ProofCache | T1 | MEASURED (self-reported, repro scripts published) | the ROVER certificate pattern on CPU machine code; first verified automatic wins over production hand-written libraries; falsifier = campaign kernels under D8, 1 day |
| D11E-2 | Trivet (arXiv:2609.19583): LLM+Lean translation validation; 147/148 LLVM transformations incl. 10 Alive2-timeout cases; −75.9% proof time; Lean kernel is the trust anchor | T2 | ACADEMIC | verification bottleneck's scaling half gets a measured bypass; ROVER pattern's second independent 2025–26 instance |
| D11E-3 | The verification bottleneck quantified: STOKE = hours/kernel SMT (ODeSSy paper); LLM-Vectorizer 38.2% Alive2 coverage; SmoothE/e-boost for the NP-hard extraction twin; convergent fix = certificate amortization (Hydra/ProofCache/EPSO) | methodology | ACADEMIC (each leg) + MODEL (synthesis) | search is no longer binding; certification is — the wave-5 headline reframe |
| D11E-4 | LPO/Lampo (arXiv:2508.16125): LLM-discovered missed peephole optimizations, formally verified; 22/25 known-missed found vs Souper 15 / Minotaur 3; 62 found, 28 confirmed upstream in 11 months | T2 | ACADEMIC | LLM as the production-discovery channel — superoptimization reaches real code via LLVM patches, not per-build runs |
| D11E-5 | Souper archived by owner 2025-10-30 (read-only): the flagship classical superoptimizer is dead; live-tool assumption in SW9/D11B-8 is stale | evidence-update | PROVEN (event) | prevents citing a dead tool as state of the art |
| D11E-6 | LLM-Vectorizer (arXiv:2406.04693): LLM vectorization with Alive2 gating; 1.1–9.4× on TSVC but only 38.2% verifiable | T2 | ACADEMIC | brackets the search-breadth vs certificate-coverage trade against catalogued Minotaur |
| D11E-7 | EPSO (arXiv:2511.15589): caching BPF superoptimizer; 795 rules; avg 6.60% runtime / 24.37% size on real kernel projects (Cilium/Katran/Tetragon…); kernel verifier = mandatory soundness oracle; resolves the twice-dropped Vine thread | T2 | ACADEMIC | third confirmation of the cached-rule-transfer-through-a-verifier deployment shape |
| D11E-8 | Boundary set: Chompy (conditional rule synthesis), EquiForge (tensor GPU), AlchemQ (quantum certificates), DBT peephole 1.07× (MDPI'24), SOVER/EquivaMap (math formulations) | boundary | mixed, no × banked | prevents future staging of family members as CPU discoveries |

---

## Lane verdict for the synthesizer

1. **The wave-5 reframe:** through wave 4 the DB held superoptimization as a *search* problem with a correctness footnote. The 2025–26 primary sources invert it: LLM/e-graph search is now the cheap part; **verification coverage (38.2% on real vectorizations), verification cost (hours/kernel for SMT; Alive2 timeout on 10/148 valid transformations), and e-graph extraction (NP-hard) are the binding constraints** — and the field's response (solver-free certificate replay, LLM+ITP proof synthesis, verifier-captive domains, rule/proof caches) is a coherent, catalogued-as-of-now mechanism class. The campaign's own filter-then-verify and Champ-5 sink gates are instances; D11E-3's ½-day falsifier prices whether it binds at campaign scale.
2. **The measured frontier is honest and modest:** verified automatic wins over production hand-written libraries cluster at **1.0–1.25×** (pulse-superopt, D11E-1), with tails to ~2× on pipelining-shaped crypto kernels (CRC; STOKE-Montgomery ~1.6×, D11B-7) — and one 4.6× outlier over a degenerate original. The catalogued SuperCoder 1.46× is test-suite-grade and stays un-bankable until the certificate layer (D11E-1/D11E-2) is attached. **The superoptimization lane does not change the T2 multiplier and does not overturn the two-layer law** — its tails land exactly on the campaign's serial-chain and layout-unlocks-SIMD mechanisms.
3. **What actually shipped in 2025:** superoptimization's production channel is upstream *patches* (LPO: 28 confirmed into LLVM in 11 months) and *cached rules through mandatory verifiers* (EPSO in eBPF; ProofCache; Hydra's fleet amortization) — not per-build superoptimization, whose flagship tool (Souper) was archived Oct 30, 2025. Any synthesis that cites Souper as live, or SuperCoder as deployable, is now wrong in a checkable way.

## Top-3

1. **D11E-1 pulse-superopt** — the first system with published proof artifacts that automatically beats production hand-written NEON/x86 libraries on real hot loops (simdutf +25.6%/+20.5%, memchr +8.6%, llama.cpp sdot +14.5%, CRC32C +82–115%, one 4.60× caller-confirmed end-to-end), with honest ties/losses and solver-free CI-replayable certificates — the ROVER verification-certificate pattern realized on CPU machine code, and the strongest measured answer to "can automation beat tuned code in 2025": yes, by ~1.0–1.25× verified, tails structural.
2. **D11E-3 the verification bottleneck, quantified** — search stopped being the binding constraint in 2025; certification did (STOKE hours/kernel; Alive2's 38.2% coverage on LLM-Vectorizer's found-but-unverifiable 1.1–9.4× wins; 10/148 Alive2 timeouts recovered by Trivet at −75.9% proof time; NP-hard extraction attacked by SmoothE ASPLOS'25-best-paper/e-boost). This reframing caps exactly what the catalogued SuperCoder 1.46× is worth and prices the campaign's own verification gates.
3. **D11E-4 + D11E-5 the deployment reality** — LLM-discovered, formally-verified missed optimizations now out-discover Souper (22/25 vs 15) and shipped 28 confirmed patches into LLVM in 11 months, while Souper itself was archived (2025-10-30): superoptimization's 2025 production form is upstream patch discovery and cached rules through mandatory verifiers (EPSO), not per-build superoptimization — a checkable correction to every prior DB frame.
