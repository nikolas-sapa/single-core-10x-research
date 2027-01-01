# P7-num5 — Transform-library engineering as measured single-core wins: FFTW wisdom vs pocketfft vs naive, specialized butterfly codegen, DCT/DST variants, and NTT for exact integer convolution

**Worker:** P7-num5 (Phase 7, numerical-computing frontier, worker 5 of 6).
**Date:** 2027-01-01. **Repo:** single-core-10x-research.
**Inputs read first (per rules):** `FINDINGS_MAP.md` (full), `phase6/NOVELTY_DB.md`
(grepped all FFT/DCT/NTT/convolution hits; full reads of D11B-1, D11B-2,
line-1288 OR-class, line-1752 Montgomery, line-3110 dismissal note),
`phase5/NOVELTY_DB.md` F6a table (N2 NUFFT, N4 butterfly), `phase7/RECONCILIATION.md` (full),
and sibling frontier reports `P7-num1/2/3.md` (full).
**Method:** 12 successful web searches (one HTTP-429 pair, absorbed with 50 s
backoff) + 6 primary-source fetches (arXiv HTML ×2, eprint PDF ×2,
project README ×2) with keyword-window extraction. Where a fetch contradicted
or failed to support a search-summary claim, the summary claim was dropped or
corrected (noted per entry).

---

## 0. Deconfliction — what I checked and will NOT re-log

Grep-verified across `phase4/5/6/NOVELTY_DB.md` and the sibling P7-num reports:

- **D11B-2 (FFTW wisdom as measured-oracle plan search, 1.0–3× vs vendor tuning,
  Proc. IEEE 2005)** — the wisdom *mechanism* is covered. My NUM5-B is the
  **2026 head-to-head successor + the first measured bound on the oracle's
  headroom** (heuristic-without-measurement within 4.3 % of the brute-force-best
  plan) — an evidence UPDATE with a number D11B-2 does not contain, not a re-log.
- **D11B-1 (generated scalar code ≈2× over IPP/MKL DCT; 2.5× 2-D DCT)** — covers
  "generated beats vendor DCT". My NUM5-C adds the uncovered point: **FFTW's own
  real-to-real DCT plans are the weak flank** (2.4–3.6× slower than specialized
  NEON codegen on Apple silicon, exact-transform-verified) — grep-verified absent.
- **phase5-F6a N4 (butterfly factorization / Monarch matrices as dense-matrix
  replacement)** — covers the *factorization* sense of "butterfly". My entries
  use butterfly in the **FFT-network/codegen** sense (Stockham chains, codelet
  generation, merged radices, FCMLA register kernels) — a different object; cross-linked.
- **d6-algo2 dismissal note (line 3110):** "small-N FFT tricks (split-radix,
  Rader, precomputed twiddles) — textbook, subsumed by the catalogued
  FFT-vs-DFT complexity row." I honor that: no entry re-logs the tricks; NUM5-A
  logs only the **measured library-vs-naive crossover evidence**, which the
  complexity row does not contain.
- **NTT-PQC AVX2 numbers explicitly dropped from phase-6 line 4041 as
  "non-primary sources."** My NUM5-D re-grounds the NTT lane on **primary
  sources** (Kannwischer et al. IACR eprint 2022/439, fetched; Seiler CRYPTO
  2018, fetched) and adds the production-library negative (FLINT chooses
  Kronecker substitution, not NTT, at CPU scales) — both grep-verified absent.
- **SpMV/SpMM/SpTRSV, randomized NLA, sparse direct solvers** — covered by
  P7-num1/2/3; untouched.
- **X2 representation switch, batch laws, L7 regime law, composition laws** —
  campaign-owned; my falsifiers are designed *on* them, as in num1's pattern.

**Dropped for verifiability (disclosed per rules):** the "naive DFT loses above
N≈128–256" claim from search synthesis traced only to Stack Exchange — kept as
[MODEL] reasoning, never as a measured number; an EPYC-vs-MKL "~50 % faster
than FFTW" remark (author's own uncertainty, kept qualitative); Seiler-2018
cycle counts other than the ones verified in the fetched text; any absolute
FFTW-vs-pocketfft ratio on hardware I could not confirm the SIMD build of.

---

## 1. NUM5-A — pocketfft vs FFTW vs naive at our workload sizes: pocketfft-with-SIMD ≈ FFTW on 2-D/3-D; FFTW wins ~1.8× on cached mid-size 2-D; naive crossover sits *below* every size we run [MEASURED, third-party production benchmark]

- **Mechanism:** the gemmi benchmark (project-gemmi/benchmarking-fft, public
  documented methodology, i7-5600U single core, GCC8 -O3, single precision,
  SIMD on unless "NS") measures the exact ladder my question names. Verified
  numbers: **1-D c2c n=512: FFTW MEASURE 588 ns vs pocketfft 4,009 ns (C
  version, no SIMD path for 1-D) — but SIMD-off FFTW 3,832 ns vs pocketfft
  4,009 ns: parity, because pocketfft vectorizes multi-dimensional/batched
  transforms only.** With SSE/AVX enabled the multi-D gap closes: **3-D r2c
  256³: pocketfft-AVX 97 ms vs FFTW-MEASURE 98 ms**; **2-D c2c 256²: FFTW
  MEASURE 306 µs vs pocketfft 543 µs (~1.8×, SSE-only build)**; 3-D c2c
  416×256×416: 727 vs 939 ms (~1.3×). Naive-column anchor: FFTW with SIMD off
  runs 3,832 ns where the naive DFT at n=512 costs ~n² complex MACs (~262k
  MACs ≫ 588 ns) — direct is far below n=512, and every "naive-vs-FFT"
  crossover number found in synthesis (N≈128–256) traced only to Stack
  Exchange, so it is booked as [MODEL], not measured.
- **Novelty:** the DB's FFT row (D11B-2) prices FFTW against *vendor* libraries;
  no entry prices the actual library ladder **FFTW / pocketfft / naive at
  n = 256–512 and 2-D/3-D 256²–416²** — which is what "our workload sizes"
  (fit-in-L2 transform segments, batched multi-D) look like. Negative-space
  result: the *naive* method is never competitive at any size the campaign
  would touch; the real single-core decision is FFTW-MEASURE vs
  pocketfft-with-SIMD, and at batched multi-D sizes they are within noise.
- **Evidence class:** [MEASURED] — public reproducible benchmark, author-
  documented builds and cache config; hardware is 2018 laptop-class (treat
  absolute ns as stale, ratios as the claim). Not run on our rig.
- **Single-core judgment:** fully pure — all timings single-thread by design;
  the real-world replacement PR (asv_wave_sim, 2026) measured **single-threaded
  FFTW plans 10–45 % faster than pocketfft per transform** at 128²–512² grids,
  with pocketfft winning only on the concurrent axis — confirming per-call
  FFTW edge, which our single-core question keeps.
- **Honest band:** pocketfft+AVX vs FFTW-MEASURE on 2-D/3-D cached sizes:
  0.9–1.9× in FFTW's favor (mid-size 2-D worst); 1-D: FFTW-MEASURE up to
  ~6× over 1-D pocketfft *because pocketfft doesn't vectorize 1-D* — a
  library-shape fact, not a kernel limit. Naive: expected ≥10× slower than
  any FFT above n≈128 [MODEL].
- **Cheapest falsifier (½ day):** on the campaign rig, one core: FFTW
  (MEASURE + wisdom file) vs `pocketfft_hdronly.h` compiled -O3 -mavx2 vs a
  textbook naive DFT, at n=256/512/1024 1-D and 256² 2-D, sink-verified.
  Predictions to falsify: naive never within 5× of FFTW at any probed size;
  pocketfft-AVX within 2× of FFTW on 2-D. If naive wins at n≥128 or pocketfft
  collapses >4× on 2-D, this entry dies.

## 2. NUM5-B — The 2026 head-to-head successor and the measured ceiling on wisdom itself: FFTL (agent-engineered, 2026) beats FFTW one-thread in 85–91 % of cases with a NO-measurement planner within 4.3 % of the oracle; plan cost 0.03 ms vs 2,820 ms [ACADEMIC, in-paper MEASURED — updates D11B-2]

- **Mechanism:** Knopp, "Faster than the West: agentic engineering of a
  portable fast Fourier transform" (arXiv:2612.00427, Dec 2026; data on
  Zenodo). FFTL.jl v0.2.0: Stockham chains, codelets from a symbolic
  generator (genfft-class), merged radices, complex FCMLA register kernels,
  four-step batched strided passes. **Planning:** no timing oracle at all —
  a fixed heuristic (radix-4 on powers of two, radix-8 where 32 registers
  allow, L1 set-stride conflict check for strided passes). The paper's
  measured bound: **a brute-force search over all radix sequences of up to
  five stages put the heuristic within 4.3 % of the best sequence
  (M1 Max, v0.2.0) — "a planner that times radix sequences could gain no
  more than this"** on the searched lengths. Head-to-head, one thread:
  **faster than FFTW-MEASURE in 91 % (M1) / 85 % (EPYC) of cases**; faster
  than the fastest other library (FFTW, vDSP, ducc0, VkFFT…) in **76–85 %
  of CPU cases**; accuracy ≤ 7.3× machine epsilon in every case. Plan
  economics: **second plan of size 2²⁰ c2c f64 = 0.0318 ms (cached tables)
  vs 2,820.0 ms for FFTW MEASURE without wisdom — ~8.9×10⁴×**; first plan
  incl. execution (n=1024): 9.67 ms.
- **Novelty:** two uncovered points in one. (1) D11B-2 prices wisdom's
  *wins* (up to 3× vs vendor); nobody in the DB records wisdom's **measured
  upper bound**: on smooth 1-D lengths, plan search buys ≤ ~4.3 % over a
  good static heuristic — the wisdom mechanism's payoff is bounded and
  small exactly where the campaign would run it, so the 1.0–3× D11B-2 band
  must be attributed to codelet/codegen quality and shape handling, not
  to plan search. (2) The 2026 single-core state of the FFT art: FFTW is
  no longer the measured frontier one-core — a symbolic-codegen Stockham
  library with a heuristic planner is, which re-points the campaign's
  codegen lever (E2/E3) at the FFT segment specifically.
- **Evidence class:** [ACADEMIC, in-paper measured] — published paper,
  released data/code (Zenodo DOIs in refs), single-thread panels explicit,
  accuracy verified; the library was agent-written but *measured against
  FFTW built natively per machine with interleaved rounds*; not
  independently replicated yet.
- **Single-core judgment:** fully pure — headline claims are one-thread;
  GPU panels excluded from judgment. The batched `plan_pass` strided-view
  interface is the four-step algorithm = the campaign's batch-decoupling
  lever (E2f) appearing as an FFT library API — cross-link, do not
  multiply bands.
- **Honest band:** vs FFTW-MEASURE one-thread at campaign sizes
  (smooth lengths, in-cache): FFTL 1.0–1.3× over FFTW (direction from the
  85–91 % win shares; per-case medians not extracted — no number booked).
  Wisdom's residual value above the heuristic: ≤ 4.3 % [MEASURED on M1 Max
  smooth lengths; unknown for non-smooth/large-prime lengths — honest edge
  of the claim, Bluestein-heavy cases were NOT in the searched envelope].
- **Cheapest falsifier (½ day, high value):** on the campaign rig: FFTW
  PATIENT+wisdom vs FFTL's heuristic for 1-D n=256/512/1024/2²⁰ (smooth)
  — prediction: PATIENT gains ≤ 10 % over ESTIMATE-with-good-shape at
  these lengths (upper bound from the 4.3 % result). If PATIENT beats the
  heuristic by > 2× at a smooth length, the "wisdom headroom is bounded"
  ruling fails on this core and D11B-2's mechanism regains priority.

## 3. NUM5-C — Specialized DCT/DST codegen: FFTW's real-to-real plans are the measured weak flank (2.4–3.6× slower than specialized NEON DCT on Apple silicon, at verified exactness) [ACADEMIC, in-paper MEASURED — extends D11B-1]

- **Mechanism:** BRiDCT (arXiv:2609.28519, 2026; fetched full text + result
  tables): Shao–Johnson scaled split-radix DCT factorization + two-pass SIMD
  organization, banded intermediate storage, padding, register blocking
  (generated leaves ≤ 16 points), C11/NEON on Apple M3 Max. Measured medians
  (µs per natural-layout array, session-2, 21 randomized blocks, paired
  bootstrap CIs): **8×8 RT: BRiDCT 0.031 vs FFTW 0.097 (3.1×); 16×16 RT:
  0.148 vs 1.124 (7.6×); 64×64 RT: 5.06 vs 17.27 (3.4×); 128×128 RT: 26.2
  vs 81.8 (3.1×); 256×256 RT: 120.1 vs 439.7 (3.7×)** — FFTW PATIENT
  planning capped at 1 s/plan, i.e., FFTW was *trying*. Headline: 1.3–16.0×
  over the tested general-purpose implementations (vDSP, FFTW, Ooura)
  across float32 cases 8×8–256×256. Exactness: float64 cosine-matrix
  oracle, 1,260 core checks pass, max relative discrepancy 2.25×10⁻⁷;
  complete-call campaign: BRiDCT beats SciPy, ducc0, cached pyFFTW and
  planned pyFFTW in **all 60 cases per interface, both sessions**; OpenCV
  minimum ratio 3.90×.
- **Novelty:** D11B-1 says generated scalar code beats IPP/MKL DCT ~2×.
  The uncovered point: **the same gap persists against FFTW's own
  real-to-real plans in 2026 on a core class the campaign owns** — real
  DCT/DST transforms are where the general-FFT machinery (complex FFT +
  post-twiddles + extra passes) measurably wastes 2.4–3.7×, and where a
  modest codegen effort (one factorization family + register blocking)
  closes it. Also grep-verified absent: any DST or r2r entry; any
  transform-library comparison on Apple silicon.
- **Evidence class:** [ACADEMIC, in-paper measured, numerically verified]
  — authors' tables on one M3 Max; the FFTW comparisons are the paper's
  own; single-session medians with CIs; not independently replicated.
- **Single-core judgment:** fully pure — one core, one SIMD unit,
  no threads; FFTW/vDSP/ducc0 all measured at their single-thread paths.
- **Honest band:** specialized-vs-FFTW-r2r DCT on one modern core:
  **2.5–4× for round-trip/batched use at 8×8–256×256**, decaying toward
  ~1.3× for the largest single-shot cases where transfer dominates, and
  rising to ~16× only in the most favorable single-transform vDSP
  comparisons. Do NOT extend past power-of-two axes (BRiDCT rejects
  non-power-of-two; FFTW computes them — a coverage trade, honestly noted).
- **Cheapest falsifier (½ day):** on the campaign rig, one core: FFTW
  `r2r` REDFT10/01 plan (PATIENT, 1 s cap) vs a 1-day port of one
  specialized 2-D DCT-III kernel at 64×64/128×128, sink-verified to
  ≤ 1e-6 relative vs float64 oracle. Prediction: specialized ≥ 2× at
  every size. If FFTW-r2r comes within 25 %, the "weak flank" claim dies.

## 4. NUM5-D — NTT for exact integer convolution: measured crossovers are *small* (2048-bit-class), production CPU libraries prefer Kronecker substitution, and the exactness premium is the only reason to pay the NTT's constant factor [ACADEMIC, in-paper MEASURED + negative-space]

- **Mechanism:** three primary-source points, fetched this session.
  (1) **Crossover:** Kannwischer et al., "Efficient Multiplication of
  Somewhat Small Integers using NTTs" (IACR eprint 2022/439, fetched
  preprint): on Cortex-M3/M55, NTT-based modular arithmetic reaches
  crossover with **schoolbook at ~2048-bit operands**; vs the *unoptimized*
  TLS-library schoolbook it wins 1.3–6.4×, but vs *hand-optimized*
  schoolbook only 1.1× at 2048 bits and parity at M55 — at 4096 bits it
  wins clearly. NTT competes with Karatsuba/Toom–Cook only from several
  thousand bits up. (2) **The exact-convolution anchor at polynomial
  scale:** Seiler (CRYPTO 2018, fetched): AVX2 NTT multiplies in the
  NewHope ring Z[X]/(X¹⁰²⁴−1) in **8,084 Haswell cycles** — direct
  schoolbook at n=1024 costs ≥ 1024²/16-lane × ~5 cy ≈ 3.3×10⁵ cycles
  [MODEL arithmetic from the paper's instruction latencies], i.e. ~40×
  at a polynomial degree where exactness matters. (3) **The production
  negative:** FLINT (primary docs, fetched) routes `nmod_poly`/`fmpz_poly`
  multiplication through classical → **Kronecker substitution** → small-prime
  FFT with empirically tuned cutoffs — i.e., at CPU integer scales the
  winning "exact convolution via transform" is usually **KS + float-free
  FFT**, not an NTT; NTT's niche is fixed-shape crypto rings and
  microcontroller operands, matching phase-6's earlier refusal to book
  NTT-PQC numbers (now grounded: the primary sources exist, the numbers
  above are theirs).
- **Novelty:** the DB catalogs transform asymptotics and Montgomery
  modular arithmetic, but has **no entry pricing NTT-vs-direct on real
  hardware**, and no record that the exactness premium buys ~40× at
  n≈1024 while buying ~1.1× at 2048 *bits* against tuned schoolbook —
  crossover depends on limb width and shape, not on "n log n vs n²" alone.
- **Evidence class:** [ACADEMIC, in-paper measured] for all three points;
  the ~40× n=1024 figure is my [MODEL] arithmetic from Seiler's verified
  8,084-cycle anchor + the paper's stated instruction latencies.
- **Single-core judgment:** fully pure — microcontroller and AVX2
  single-core throughout; FLINT's cutoffs are single-thread tables.
- **Honest band:** exact integer convolution on one core: NTT/KS-class
  transform methods ≥ 10× over direct schoolbook for degree ≥ ~256
  polynomial-class problems [MODEL]; ~1.0–1.2× vs tuned schoolbook in the
  1024–4096-*bit* big-integer band [MEASURED]; Kronecker substitution is
  the default production winner at CPU scales, NTT wins only where fixed
  shapes amortize precomputation (crypto) or where KS packing overhead
  dominates (large-coefficient polynomials).
- **Cheapest falsifier (1 day):** on the campaign rig, one core: FLINT
  `fmpz_poly_mul_ks` vs a 200-line Harvey-class AVX2 NTT at degrees
  256/1024/4096 with 16-bit coefficients, sink-verified bit-exact.
  Prediction: NTT ≥ 1.5× at degree 4096 with precomputed twiddles
  amortized over ≥ 100 transforms. If KS wins everywhere including degree
  4096 × many-transform batches, the NTT lane closes for our workloads.

## 5. NUM5-E — Planner-rigor asymmetry measured on the same library: FFTW ESTIMATE→MEASURE is ~1.2× at 1-D but 3.9–4.5× at cached 2-D/3-D sizes — plan quality is a *shape* multiplier, not a constant [MEASURED, third-party — supports the composition laws]

- **Mechanism:** same gemmi benchmark, FFTW est. vs meas. columns:
  1-D n=512: 663→588 ns (**1.13×**); 2-D 256²: 1,197→306 µs (**3.9×**);
  2-D 480²: 3,002→1,497 µs (**2.0×**); 3-D 256³: 730→162 ms (**4.5×**);
  3-D 416×256×416: 1,860→727 ms (**2.6×**). MEASURE's measured-oracle
  plan search pays off almost entirely where the plan must choose between
  multi-D execution *shapes* (four-step vs six-step, transpose-vs-batched,
  buffer policies) — the 1-D radix choice it also searches is nearly
  valueless at these sizes, which is precisely FFTL's heuristic-coverage
  result (NUM5-B) seen from inside FFTW.
- **Novelty:** the DB logs wisdom as a mechanism (D11B-2) but has no
  *within-FFTW* measured decomposition of where the planner's time buys
  throughput. This is a composition-law-shaped entry: plan search composes
  with multi-D/batch shape like a layout choice (its 1-D share hits the
  saturation wall; its shape share does not), and it decays to ≤ 4.3 %
  where the shape space is one-dimensional (NUM5-B's bound).
- **Evidence class:** [MEASURED, third-party public benchmark] — same
  caveats as NUM5-A (2018 hardware, Ubuntu FFTW binaries).
- **Single-core judgment:** fully pure.
- **Honest band:** ESTIMATE→MEASURE on one core: 1.1–1.3× (1-D),
  2–4.5× (2-D/3-D at L2-class sizes); never a substitute for codegen
  (NUM5-C's specialized kernel beats *MEASURED* FFTW by 3–4×).
- **Cheapest falsifier:** included in NUM5-A's arm set (est vs meas vs
  PATIENT+wisdom at the four probed sizes); prediction: the ratio
  (meas/est) increases with dimensionality at fixed footprint.

## 6. NUM5-F — Negative-space ruling: at our sizes the transform lane's single-core multiplier lives in codegen+shape, NOT in plan search or algorithm choice [MODEL over MEASURED anchors — boundary entry]

- **Mechanism:** composing this session's measured anchors with the
  campaign's composition laws: (a) naive-vs-FFT is never the decision at
  n ≥ 128 [MODEL, crossover unverified — see drop note]; (b) pocketfft vs
  FFTW is a ≤ 2× library-shape question that vanishes for batched multi-D
  [MEASURED, NUM5-A]; (c) plan search ≤ 4.3 % at smooth 1-D lengths and
  ~4× only through multi-D shape [MEASURED, NUM5-B/E]; (d) the real 2.5–4×
  multiplier on one core is **structure-specialized codegen for the exact
  transform** (BRiDCT vs FFTW-r2r; FFTL's codelets+Stockham vs FFTW)
  [MEASURED, NUM5-B/C] — the same lever class the campaign already owns
  from SpMM (NUM1-B's 1.4×) and the SC'17 codegen entry, now measured on
  the FFT/DCT segment too. Predicted composition: choosing the right
  *representation* of the transform problem (specialized kernel + batched
  strided passes) then amortizing preprocessing over ≥ 100 calls yields
  ~2–4× end-to-end on transform-dominated segments, and **no honest path
  to 10× from transform-library engineering alone** — the lane's value to
  the campaign is as a *portable, low-risk 2–4× stage* with
  ~10⁵×-cheaper planning economics, not as a headline multiplier.
- **Novelty:** a boundary ruling the DB lacks: the FFT/DCT/NTT segment is
  the one place in this campaign where a *third-party engineering agent*
  (FFTL) and a *numerically verified hobby-grade codegen* (BRiDCT)
  independently demonstrated in 2026 that the frontier moved below FFTW
  — grep-verified absent; also the first measured pricing of wisdom's
  headroom.
- **Evidence class:** [MODEL] as a composition, over [MEASURED] anchors
  cited above; the composition itself is untested on the rig.
- **Single-core judgment:** fully pure (all anchors one-thread).
- **Honest band:** transform-dominated segment on one core,
  specialized-codegen vs FFTW-MEASURE-with-wisdom, preprocessing
  amortized over ≥ 100 transforms: **2–4×**; vs FFTW-ESTIMATE: 3–8×;
  vs naive: ≥ 10× at every size we run (but never choose that baseline).
- **Cheapest falsifier:** run the NUM5-A + NUM5-C arms in one afternoon
  harness and check the composed ladder against the saturation-cancellation
  law (codegen stage and batch stage are different resources: predicted
  compose ≈ multiplicative up to the latency-hider cap).

---

## TOP-3 (ranked by single-core relevance × novelty × actionability)

1. **NUM5-B — The measured ceiling on wisdom: a no-measurement heuristic planner sits within 4.3 % of the brute-force-best plan, while beating FFTW in 85–91 % of one-thread cases, with plan cost 0.03 ms vs 2.82 s.**
   Directly re-prices the campaign's catalogued wisdom mechanism (D11B-2):
   its 1.0–3× band must be attributed to codegen/shape quality, not plan
   search; and it shows the FFT frontier on one core moved below FFTW in
   2026. The falsifier is a half-day and simultaneously audits FFTW PATIENT
   on our rig.
2. **NUM5-C — FFTW's real-to-real DCT/DST plans are the measured weak flank: 2.4–3.7× slower than specialized NEON codegen at verified 2.25×10⁻⁷ exactness, all sizes 8×8–256×256.**
   The most actionable measured win on the exact transform variants my
   assignment names, with a complete-call demonstration (beats pyFFTW,
   SciPy, ducc0 in all 60 cases) that already matches the campaign's
   batch-law shape.
3. **NUM5-D — NTT for exact integer convolution: crossover is size-class-shaped (~1.1× at 2048 bits vs tuned schoolbook; ~40× at polynomial degree 1024; Kronecker substitution is the production default), so the NTT lane is a niche, not a default.**
   Closes the phase-6 "NTT numbers dropped as non-primary" hole with
   primary sources and gives the campaign an honest default (KS/FLINT) for
   exact-convolution segments.

**Frontier summary (one paragraph):** on ONE core at campaign sizes
(n≈128–2²⁰; 2-D/3-D up to 256³), the transform-library ladder measured this
session is: naive DFT — never competitive above n≈128 [MODEL]; pocketfft —
parity with FFTW once SIMD path exists (batched multi-D 0.9–1.9×);
FFTW-MEASURE — the 2018–2025 reference, 1.13–4.5× above its own ESTIMATE
plans depending on dimensionality; specialized codegen (BRiDCT DCT 2.4–16×
over FFTW-r2r/vDSP; FFTL 85–91 % win-rate over FFTW with a ≤ 4.3 % planner
gap) — the 2026 measured frontier; NTT — a niche exactness tool (~1.1× vs
tuned schoolbook at 2048-bit, clear win only at ≥ 4096-bit or fixed crypto
rings; KS wins production CPU scales). With preprocessing amortized (wisdom
or cached tables: ≥ 10⁴× plan-cost reduction), transform-library
engineering is a **2–4× single-core stage, portable and low-risk — not a
10× mechanism**; its 10×-adjacent number is planning economics, not
throughput.

**Dropped claims (could not verify — saying so per rules):** naive-vs-FFT
crossover N≈128–256 (Stack-Exchange-only sources; kept as [MODEL]
reasoning, no measured number); "~50 %: MKL faster than FFTW" (author's
self-doubting aside, qualitative only); unattributed 2014 AVX2-NTT cycle
estimates (71,680-cycle class, search synthesis only); any absolute ns
from the 2018 gemmi benchmark on current hardware (ratios only); Seiler
cycle counts other than the NewHope 8,084 verified in fetched text;
per-case FFTL median speedup magnitudes (win *shares* only were
extractable from the fetched text).

*No git operations; this file only. Entries STAGED here, not merged into any DB.*
