# Phase 4 Synthesis: The Breakthrough Hunt — Final Campaign Position

Integrates all eight divisions (2,378 lines of reports + measured experiments +
interaction graph). Phase 3's `SYNTHESIS.md` preserved; this file supersedes where
they conflict. ~**20 new techniques** entered the novelty DB, three composition
laws were *measured*, one major methodological trap was discovered, and the T2
portfolio was re-measured end-to-end on real silicon.

## 1. The campaign's measured centerpieces

1. **Layout-unlocks-SIMD is real and superadditive [MEASURED]:** SIMD on
   chained layout 1.02× vs on contiguous 1.48× — interaction coefficient
   **1.45×**; combined **5.46×** on the canonical hash join (sink-verified
   identical work). Vectorization is dead weight until layout exists: a strict
   *ordering rule* for composition plans.
2. **Saturation cancellation law [MEASURED, two kernels]:** at most one
   latency-hider per bottleneck (batch×prefetch ≤1.0×; batch×SIMD-after-layout
   = 0.96×). Portfolio arithmetic must use **max() over same-bottleneck
   techniques** and re-measure after every composition step — products are
   only legal across disjoint bottlenecks.
3. **The ρ-cycle benchmark trap [MEASURED, methodological]:** random-mapping
   pointer-chase benchmarks silently self-cache after ~√N hops and under-report
   miss latency by up to ~50× (D7 measured 2 ns/hop on a 4 GB pool). Fix:
   single-cycle permutations. **This retroactively threatens published latency
   measurements** — including some the campaign cited; a retro-audit is queued.
4. **Batch decoupling scales with latency, re-confirmed at DRAM regime
   [MEASURED]:** batch-16 = **14.8×** at ~110 ns/hop on a 2 GB pool (all sinks
   verified). The latent-parallel software lever is the strongest W2 mechanism
   in the entire campaign — but bounded by the saturation law once composed.

## 2. New mechanisms (novelty DB has full entries; highlights)

- **Serial-chain levers (the residual wall) grew from 1 to 3:** speculative
  VA→PA translation (+15.3% measured, Revelator 2025), CHERI-picking (3× on
  traversals, PLOS 2023), and ordered-shred speculation (the never-built
  single-core Swarm reduction — Phase 3's 4.2–5.4× E2f result is its software
  shadow). Direct segments kill 99% of translation overhead separately.
- **The compiler gap got a named target:** the BatchedDependentLoad LLVM pass —
  every component exists in literature (Pai MICRO'99; CASH; Clairvoyance;
  Cimple 1.3–6×), nobody ever composed them for indirect loads; 1-day
  falsifier designed. Automating the measured 4.2–5.5× is the highest-leverage
  compiler contribution possible this year.
- **"BOLT for data" is shippable today:** post-link *heap* layout (PreFix,
  CGO'25: 21.7% avg, up to 74%, open source) — never priced in the compendium,
  applies to **legacy binaries (T3)**, whose ceiling Phase 2/3 may have
  under-stated.
- **Portfolio-safe ML:** error-bounded learned lookup (O(log η) guarantees,
  1.13–1.71× + 83× footprint channel) — the first ML technique that carries no
  correctness risk.
- **Cross-domain transfers:** FMM/hierarchical matrices (2–11× single-threaded,
  exact), zone maps (order-of-magnitude on selective scans), PPJoin exact
  filter-then-verify (2–3×, bit-identical), SWAR parsing (generalized
  simdjson-class), ZDD symbolic enumeration (>4× on enumeration segments).
- **cp.async-class deferred-copy ISA** for CPUs: proven in production on GPUs,
  absent in every CPU ISA; pairs with the measured batch/saturation law.
- **Negative results logged:** CXL-as-scratchpad (unhideable single-thread),
  HLE/RTM, confidence gating, MTA/XMT, Rekursiv, tensor-network LA (~1.3×),
  fractional cascading (often slower).

## 3. Statistics and verification standards (D8 — binding on future phases)

- Medians-only reporting is retired: **paired A/B + Welch testing
  (Kalibera–Jones CIs)** required; latency-bound kernels are load-fragile
  (IQR 54%) while batched kernels are stable (IQR 6%).
- W2's "1.08× compiler-immunity" restated as **1.0–1.25×** (resolution limit);
  W3's 5×-vs-10× remains inconclusive until PMU counters (kperf, EV-2).
- Replication guide committed (`d8_verification.md`): any agent or human can
  re-verify the campaign in ~4 minutes on an M-series Mac.
- The macOS scheduler (E/P-core QoS, no pinning) is now a named confound —
  EV-1 clamps it.

## 4. Portfolio after Phase 4 (measured-where-possible, composition-law-compliant)

| Target | Portfolio | Status |
|---|---|---|
| **T1** (specific workload) | >10× routinely: representation switches, enumeration (ZDD), FMM-class, incremental rebuilds (67×), batch decoupling (14.8× @ DRAM) | MEASURED components |
| **T2** (representative suite) | Layout+batch+SIMD measured **5.46×** on the W2 kernel; compression ~2× (neutral with batch — D7); SWAR parsing ~1.5–2× on parse-heavy segments; heap layout ~1.2×; plus W3's unresolved PMU question. Composition-law-corrected estimate: **~5–7×**, gap to 10× ≈ **1.4–2×** | partly MEASURED |
| **T3** (legacy binaries) | PreFix/heap layout (21.7% avg measured) + DBT-as-optimizer (faster-than-native precedent) + ~3.2–5.0× hardware portfolio → revised T3 ceiling: **~3.5–4.5×** — Phase 2's "2.7–3.6× hard ceiling" was likely under-stated | MODEL + components MEASURED |

**The 10× endgame is now a measurement problem, not a discovery problem:** the
remaining ~1.4–2× gap on T2 must be found by composing measured techniques
under the three composition laws, with the EV-2 PMU cycle accounting deciding
where cycles actually remain. The three serial-chain levers and the
BatchedDependentLoad pass are the highest-value open engineering.

## 5. Ranked path forward (next campaign's mandate)

1. EV-2: kperf PMU cycle accounting of the measured kernels (1 day) — settles
   mechanisms, W3, and the batch-bandwidth question.
2. BatchedDependentLoad pass: 1-day falsifier, then the real pass (~2 weeks) —
   automates 4.2×+ into the compiler.
3. Retro-audit cited latency measurements against the ρ-cycle trap.
4. E3.0 census when the LLVM build lands (still installing at campaign close).
5. F3: GraphBLAS vs hand-tuned CSR (decides the representation-switch class).
6. Ordered-shred emulation in the E2f probe (days) — prices the last
   architectural lever for serial chains.
