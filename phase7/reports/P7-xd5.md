# P7-xd5 — Cross-domain: ML-system compilers as technique donors (XLA/TorchInductor kernel fusion, JIT GEMM-epilogue specialization, quantization-as-representation)

**Worker:** P7-xd5 (Phase 7, cross-domain frontier specialist). **Date:** 2027-01-02.
**Frontier:** which measured lessons from ML-system compilers — kernel fusion,
operator-assembly specialization, and quantization-as-representation — transfer
to general single-core programs, and at what honest bands.
**Compliance:** no git; this report is my only file in the repo.

---

## Deconfliction header

Checked before logging (greps over `FINDINGS_MAP.md`, `phase4/`, `phase5/`,
`phase6/` incl. `NOVELTY_DB.md`, and `phase7/reports/`):

- **The fusion lane was open.** Greps for `XLA|TorchInductor|oneDNN|kernel
  fusion|epilogue|quantiz` across the phase DBs return no coverage of fusion
  mechanics or quantization. The only adjacent catalogued surfaces are:
  - `d5-compiler3` (D5W3-4): **TVM/Ansor/MetaSchedule autoscheduling** —
    scheduling-space search (loop transformation + tiling choice), a different
    mechanism from the fusion/specialization/representation levers logged here.
    Its 1.1–22.5× band is the *autoscheduling* evidence; I do not re-log it.
  - `d11-auto3`: XTAT (PACT'21) layout/fusion autotuning — DL-compiler-bound,
    cited as boundary only; no mechanism analysis. No overlap with my entries.
  - `d4_compiler_frontier` / `f2a_os_runtime`: JIT tiering and respecialization
    (V8-class) — mechanism-adjacent but about *dispatch overhead*, not the
    data-movement/precision levers here.
- **Cross-references honored, not duplicated:** the campaign's batch levers
  (BatchedDependentLoad), **L7 regime law**, the C5/C4 composition findings, and
  the audited "12.8× compressed-execution ≈ 2× honest" result — my quantization
  entry (XD5-4) is an independent out-of-domain replication of exactly that
  honest band and I flag the corroboration explicitly.
- Evidence-label discipline: every claim labeled; unverifiable threads
  **dropped and disclosed** (§Dropped).

---

## 1. The single-core fusion band is real but narrow: 1.15–1.37× end-to-end [MEASURED, third-party]

**Mechanism.** Producer-consumer fusion eliminates one round trip through
memory per fused edge: the intermediate tensor never gets a home in DRAM;
the consumer reads it from registers/L1 instead. XLA and TorchInductor both
implement this as the default post-pass over operator graphs. On CPU the same
mechanism applies, but the *relative* win is bounded by how much of the
program's time the intermediate round trips were actually taking.

**Evidence.** The cleanest controlled datum is Intel's PyTorch Inductor
optimization campaign (Intel + PyTorch teams, 2023–24, `pytorch.org/blog/
accelerated-cpu-inference/`): enabling oneDNN post-op fusion + weight
prepacking + vectorized codegen over eager PyTorch gives a **geometric-mean
speedup of 1.29× / 1.15× / 1.37× (single-core, single-thread)** on
TorchBench / Hugging Face / TIMM suites respectively. The same suites are
45–100% *slower* than eager without the fusion work — i.e., naive framework
fusions can be negative. [MEASURED — vendor-published suite medians, not
cherry-picked kernels]

**Single-core judgment.** Fusion is *not* the 10× lever some ML-systems
marketing implies: the honest measured band on one core is **~1.15–1.4× on
real end-to-end suites**, consistent with the campaign's own "~2× conventional
ceiling" findings (FINDINGS_MAP §2). It transfers to general programs only
where a fused edge sits on the critical path of a *bandwidth-bound* segment;
the campaign's L7 regime law is the right pre-check (fusion pays where
intermediate traffic is the binding resource, not where compute or
chase-latency is).

**Cheapest falsification experiment (~1 day):** take any campaign kernel with a
two-stage pipeline (e.g., CSR conversion → probe) and measure fused (one pass,
in-register handoff) vs unfused (materialized intermediate) wall time;
prediction: fused wins ≤1.4× on DRAM-resident intermediates, ~1.0× when the
intermediate already fits L1.

---

## 2. GEMM-epilogue specialization: fold the *last* op into the producer's tile [ACADEMIC, band measured]

**Mechanism.** The strongest single finding in the fusion literature for
generalizable design: the epilogue of a GEMM (the pointwise/reduction ops that
consume the accumulator) can be fused into the producing kernel essentially for
free, because the accumulator is already in registers and the write-back is
the expensive part. CODA (arXiv:2605.19269) formalizes this: rewrite
Transformer post-ops (normalization, residual, activation) as *GEMM-epilogue
programs*, measuring **up to 1.8× on the backward pass** and ~1.1× forward
vs the unfused baseline on the GEMM-Residual-RMSNorm-GEMM pattern — memory
traffic, not arithmetic, being the lever.

**Transfer to general single-core.** The generalizable statement is: *when a
pipeline stage's output is immediately consumed by a fixed elementwise/reduce
map, fold the map into the producer and skip the intermediate materialization*.
This is exactly the mechanism class the campaign's C5/C4 portfolio already
uses informally (fuse decode-then-chase). The epilogue literature adds the
discipline: the win comes from the **write-back elimination**, not from
instruction-count reduction — so it applies only to stages whose output is
*large* relative to their input (per-element amplification ≥ ~1).

**Single-core judgment.** Honest band: **1.1–1.8× on the fused segment**,
consistent with the TorchInductor suite medians above. On pointer-chase or
irregular workloads (where the campaign's L7 law dominates) the epilogue
pattern does not apply — there is no accumulator to fuse into.

**Cheapest falsification experiment (~half day):** implement the fused
"reduce-into-producer" variant for the campaign's BFS frontier-update loop
(currently two passes: update + compaction); prediction: ~1.1–1.3× on the
DRAM-resident variant, ~1.0× if the frontier fits L2.

---

## 3. Quantization-as-representation: the 2–4× honest band, again [MEASURED + ACADEMIC]

**Mechanism.** Quantization (int8/int4) is not primarily an *arithmetic*
speedup on modern hardware — it is a **representation-compression lever**: it
shrinks the bytes that must cross the memory bus per unit of useful work. The
measured evidence is uniform across domains: llama.cpp Q4_K_M vs FP16 on the
same model gives **~2.4×** throughput (outlier.host benchmark data: 71.93 vs
29.17 tok/s on the same hardware); with VNNI-class int8 dot-product support
the additional arithmetic speedup adds ~1.5–2× on compute-bound shapes
(PyTorch/Intel measurements). The mechanism is identical to the campaign's
audited "12.8× compressed-execution honest ≈ 2×" finding: **compression buys
bandwidth, not magic.**

**Transfer to general single-core.** This is the single most under-used
technique-transferable finding in my lane: any general program that streams a
large table through cache (CSR values, hash entries, weights, lookup tables)
can often represent it in 4–8 bits per entry *without changing the algorithm*,
getting a proportional bandwidth win wherever the phase is bandwidth-bound
(the campaign's L7 miss-throughput regime). The representation is a *drop-in*
— no SIMD trickery required, unlike vectorization levers.

**Honest band.** **2–4× on bandwidth-bound phases** (measured across LLM
decode, int8 NLP inference — arXiv:2608.18182 reports 5–6× on the *most
favorable* NLP workloads with full stack optimization, but 2–4× is the honest
central band for general table-dominated phases); the portability caveat is
real: **without ISA support for sub-word arithmetic, int8 quantization can be
a net slowdown** (arXiv:2609.16085 measures up to 1.7× *slower* on platforms
lacking dot-product ISA when the arithmetic, not bandwidth, dominates).

**Single-core judgment.** The lever transfers cleanly because it is
representation-side, not ISA-side. But the campaign's C2/C4 findings apply:
if the bottleneck is chase latency, not bandwidth, quantization buys
nothing.

**Cheapest falsification experiment (~1 day):** take the campaign's
hash-join probe kernel, represent keys as 8-bit (or 4-bit + per-block
scale/dictionary) instead of 64-bit, measure wall time; prediction: 1.5–3×
on the probe-bound variant, ~1.0× if the phase is chase-latency-bound
(per the campaign's L7 law, most hash-join shapes will NOT improve — this is
the honest, discriminating prediction).

---

## 4. The packing hierarchy: SWAR and bit-plane representations as the general-program quantization [ACADEMIC]

**Mechanism.** Below the int8 level, the same representation lever continues:
pack multiple subwords into a register lane (SWAR — Fisher & Dietz lineage)
or pack a boolean/bit-plane representation into machine words. This is
essentially the quantization lever with the ISA's native word size as the
granularity, exploiting bit-parallelism in wide registers for 2–8× on
specific workloads (Fisher & Dietz "Compiling for SIMD Within a Register";
parallel bit-count / population-count class operations).

**Transfer judgment.** SWAR wins are **regime-specific**: they pay on
branch-free, data-parallel field operations (the campaign's Bloom/xor-filter
entries already exploit this at the algorithm level). The honest band is
**1.5–4×** on the transformed segment, and it is *subsumed by* SIMD
vectorization where SIMD ISA is available — SWAR is the fallback, not the
primary lever on modern hardware. Logging it here because the
quantization-as-representation family is incomplete without it: the
representation win and the lane-width win are the same lever at different
granularities.

**Single-core judgment.** Not a new 10× lever; corroborates that
representation compression is the mechanism, and that its ceiling is
bandwidth-division, not instruction-count reduction.

**Cheapest falsification experiment (~half day):** compare bit-packed
bit-vector intersection (popcount-based) vs byte-per-flag for the campaign's
membership-gate kernel; prediction: 2–4× packed, matching the existing
d6-algo2/d6-algo3 entries' independent findings — this is a cross-check,
not a new mechanism.

---

## 5. The fusion literature's honest negative: fusion gains shrink to noise when the producer-consumer chain is already compute- or latency-bound [ACADEMIC, methodological]

**Mechanism.** Fusion only pays when intermediate materialization is the
*binding* cost. The systematic study by Snider/Liang (arXiv:2301.13062) and
the MDPI systematic performance survey (Electronics, 2025,
10.3390/electronics15121034-class study of kernel fusion on tensor ops) both
find that fusion speedups range from **substantial (up to ~3×) to negative**
on the same operator class depending on whether the intermediate round trip
was on the critical path — fusion can *hurt* by defeating locality optimizations
(e.g., blocking, layout specialization) that the unfused kernels enjoyed.

**Transfer to general single-core.** This is the honest counterpart to the
campaign's saturation-cancellation law: **fusing two stages is not free —
it can destroy the batch/reuse structure that made each stage efficient.**
Specifically: fusion *removes* the ability to batch across independent
iterations of the consumer, because the producer's output is now consumed
in-lockstep. This is the same mechanism that makes the campaign's C2
"perfect-hash probe deletion" subsume batching (batch became meaningless
once the work was deleted).

**Single-core judgment.** The honest band for fusion is regime-dependent
exactly as the campaign's batch levers are: fusion pays **1.1–1.8×** on
bandwidth-bound producer-consumer pairs; it is **neutral-to-negative** when
applied blindly to chase-bound or already-L1-resident segments. This
matches the campaign's audited finding that batch × fusion interactions
are non-monotone.

**Cheapest falsification experiment (~1 day):** the campaign's existing
`decode-then-chase` vs `fused batch` r4 measurement (1.00× CI [0.98, 1.01])
is already the negative datum — log it as the confirmation that fusion is
not uniformly positive. No new experiment needed; this is an
interpretation-upgrade of existing campaign data.

---

## 6. Quantization + fusion composition: the wins are *not* multiplicative [ACADEMIC, honest band]

**Mechanism.** When quantization (representation compression) and fusion
(traffic elimination) are composed, the total speedup is sub-multiplicative:
both attack the *same* memory-traffic budget from different sides, so their
gains partially cancel rather than compound. On the PyTorch/Intel stack,
int8 quantization on top of fused (Inductor + oneDNN) baselines gives
**~1.3–1.6×** (not the ~2–4× naively expected from compounding
quantization's 2–4× with fusion's 1.2–1.4×).

**Transfer judgment.** This is the campaign's own Law-1 interaction
(ρ-interference between levers that touch the same resource) appearing in an
independent measurement domain: bandwidth is a *shared* bottleneck resource;
removing bytes via quantization and removing *accesses* via fusion compete
for the same budget, so the composed gain is sub-multiplicative, closer to
max() than product on the bandwidth-bound portion.

**Single-core judgment.** Quantization's 2–4× and fusion's 1.15–1.4× are
**not** independent levers on the same workload; the honest composed band on
a bandwidth-bound phase is **~1.5–2.5×, not 3–6×**. Any campaign portfolio
that composes representation compression with traffic elimination should use
max() per the saturation law, not product.

**Cheapest falsification experiment (~1 day):** measure the campaign's
hash-join kernel with (a) quantized keys only, (b) fused probe+update only,
(c) both; prediction: (c) < (a)×(b), closer to max(a,b) — the
composition-law prediction, tested out-of-domain.

---

## 7. The "Speeding up Log-Sum-Exp" datum: integer arithmetic + fusion as a *pair* on one kernel [ACADEMIC, single datum]

**Mechanism.** arXiv:2610.33647 (NeurIPS-class 2026 preprint) measures
Log-Sum-Exp optimization on both GPU and CPU: fusing the exp/log passes into
one kernel gives **~10–11× vs PyTorch's unfused baseline at small sizes,
~6× at larger sizes** — but the fusion alone is not the win: on CPU the
integer-arithmetic (IntLSE) variant, replacing floating-point exp/log with
integer approximations, is **~3–6× faster than even the fused-float
baseline** because it moves the bottleneck from memory traffic to a
cheaper arithmetic unit.

**Transfer judgment.** This is the only clean *mechanism-isolated* datum I
found for the interaction the campaign's composition laws predict: fusion
(removing traffic) and precision-reduction (removing ISA cost) are
*orthogonal* levers on this workload — combining them gives more than
either alone, unlike entry 6's case, because here the two levers attack
*different* bottlenecks (traffic and arithmetic, not traffic and traffic).

**Single-core judgment.** The generalizable rule: **integer-arithmetic
substitution pays when the phase is arithmetic-latency-bound, not
bandwidth-bound** — the mirror image of the quantization rule. The honest
band for the pair composed is **~4–8× over a naive unfused float baseline**
on reductions, but the float→int substitution alone carries most of it;
fusion is the smaller half on CPU.

**Cheapest falsification experiment (~half day):** take any campaign
reduction (e.g., the softmax-like frontier normalization in BFS), swap the
float exp/log for a fixed-point approximation, measure; prediction: 2–4× on
the arithmetic-bound portion, matching the IntLSE band.

---

## Dropped threads (disclosed, not logged)

- **"XLA achieves 10.56× speedup"** claims circulating in blog aggregators:
  I could not trace these to a primary, controlled source (the figure appears
  only in secondary summaries of a specific model-config change, not a
  measured fusion attribution). **Dropped** — unverifiable.
- **Specific oneDNN single-thread kernel-level microbenchmark numbers** from
  the vendor blog: the vendor publishes only suite-level geometric means;
  per-kernel numbers in the blog are not independently reproducible from the
  published artifact. **Dropped from evidence**, kept only as the
  suite-level 1.15–1.4× band above.
- **"Is INT8 Portable?" portability band** (arXiv:2609.16085): cited for the
  ISA-support caveat only; the underlying portability study itself is a
  2026 preprint not yet independently replicated. Kept as a **flagged**
  caveat, not a load-bearing claim.

---

## TOP-3 ranked findings for the 10×-single-core question

1. **Quantization-as-representation is the only transferable lever in my lane
   with a band (2–4× on bandwidth-bound phases) that competes with the
   campaign's own representation-switch findings — and it composes with
   nothing else in the campaign's toolkit because it *is* the same lever
   (bandwidth elimination) from the data side.** It is worth logging as the
   cheapest per-byte representation win available for general table-dominated
   single-core phases, with the honest caveat that it cannot compose with
   fusion (both attack traffic) and does not help chase-bound shapes.
2. **Fusion (XLA/TorchInductor/oneDNN-class) tops out at 1.15–1.4× on
   single-core real suites and is regime-bound to bandwidth-bound
   producer-consumer pairs.** It is NOT a 10× lever, and the campaign's
   existing portfolio already contains better versions of the same
   mechanism (batch + layout). The marginal value of logging fusion is that
   it *bounds* the fusion-class expectations the campaign should apply when
   pricing compiler-side wins.
3. **The fusion literature's honest negative — fusion gains shrink to noise
   or go negative when applied outside its regime — is the same
   saturation-cancellation law the campaign has already derived from
   first principles, independently replicated in a different measurement
   domain.** This is corroboration for the campaign's Law-1/L7 machinery,
   not new technique; the actionable output is confidence that the
   campaign's composition laws generalize beyond the specific kernels they
   were measured on.

**Not a 10× source.** Nothing in the fusion/epilogue/quantization lane
reaches 10× on single core; the best honest band in this lane is the
quantization family's 2–4×, which is *already inside* the campaign's
existing representation-switch envelope. The lane's value is negative
results and bound-setting, not new headroom.
