# P7-X-F1 — F1, the composed-representation falsifier: the byte-account SUM dies; the band dies with it in one direction and is UNDER-stated in the other

**Worker:** P7-X-F1 (Phase 7 experiment lane — falsifier F1 exactly as
pre-registered by P7-C-R2 §5).
**Date:** 2027-01-01.
**Assignment:** run F1 (4-arm filtered-aggregate scan: early/late
materialization × u64/u16; DRAM + L1-resident control; byte-account
verification) and produce the MEASURED verdict on the 2.3–3.3× composed T2
band. Kill conditions (pre-registered in P7-C-R2 §5 BEFORE any measurement):
account-sum deviation > ±20% (F1a); composed ceiling > 3.5× (F1b); L1
control ≠ ~1.15× (F1c).
**Compliance:** no git commands used. This is my ONLY report file. Sources:
`experiments/benchmarks/f1_budget_falsifier.c` (+ `f1_run.sh`, `f1_run_s3.sh`,
`f1_run_s3b.sh`), analysis `experiments/composition/f1_analyze.py`. Raw: 54
booked session CSVs + `phase7/raw/p7xf1_prereg.md` (amendments A1–A12, logged
before measurement) + `p7xf1_analysis_out.txt` + `p7xf1_binary_hashes.txt`.

---

## 0. Deconfliction header

- **P7-C-R2 §5 owns the falsifier design and the decision rule** — adopted
  verbatim, not re-derived. The staged file
  `experiments/benchmarks/c_r2_budget_falsifier.c` was compile-checked but
  never run; my run harness implements it with protocol amendments, all
  logged in `p7xf1_prereg.md` BEFORE the first booked rep.
- **P7-G26 owns the measurement protocol adopted here** (ABBA-interleaved
  blocks, log-t gates, layout-stratified binaries, quiet-bar, no
  sleep-pacing). **P7-X-ORDER owns self-warm-then-time** (its Amendment 1),
  applied to the L1 control. **P7-X-GALLOP G5 owns the unified same-body
  flag-toggled arm rule**, applied as amendment A1.
- No overlap with other lanes: this run touches no other worker's code or
  DBs; `composition_model_v2.py` was NOT edited (append-only discipline).

## 1. What was run

- **Kernel (primary, unchanged semantics from the staged file):** filtered
  aggregate over one column, `mix(v) = v·2654435761` (exact u64), selectivity
  25% by construction (`(i&3)==0`), dense u16 value domain disclosed (exact in
  both representations), sink = exact u64 sum of `mix(v)` over matches + hit
  count, fail-closed on every rep of every arm in both regimes (A8; one
  dev-scale bug — late arms reporting hits=0 — was caught by the smoke's sink
  gate BEFORE booking and fixed; the gate did its job).
- **Arms/byte accounts (from the layout, no free parameters):** E64 12, E16 6,
  L64 8, L16 2 B/row → account ratios C1 = S(E64/E16) = 2.0, C2 = S(E64/L64)
  = 1.5, C3 = S(L64/L16) = 4.0. 2^25 rows (256 MB) DRAM regime; 2^14 rows L1
  control.
- **Protocol:** Apple clang -O2 -arch arm64; `taskpolicy -c utility`; CPU time
  primary (wall recorded per rep); 7 ABBA blocks/session (fwd 0123, rev 3210 —
  A2), 3 time-separated sessions (s3 added as A12) → 42 paired log-ratios per
  comparison; per-arm 256 MB scrub before EVERY DRAM exec (A4); self-warm-
  then-time in L1 (A3, X-ORDER); K=3 layout-stratified binaries (A5:
  plain/-falign-functions=64/-falign-loops=32; hashes on file); quiet-bar
  1-min loadavg < 12 at every launch (A6; all launches 6.3–10.9); no sleeps
  (A4 note).
- **Codegen + regime controls (A9):** `uni` (primary — ONE flag-toggled body,
  X-GALLOP rule), `spec` (the staged file's four specialized loops verbatim —
  codegen control), `wide` (DIAG regime probe: W=8-element rows, sink =
  Σ mix(XOR of row), accounts 96/48/64/16 B/row — SAME ratios 2.0/1.5/4.0;
  never merged into primary verdicts).
- **Why A9 was needed (logged pre-booking):** the DRAM smoke showed the staged
  1-element-row kernel is NOT in the "DRAM bandwidth-stream regime" its design
  names: L16 ≈ L64 (Δ < 0.5%) — scalar compiled code at ~1.4 cycles/row hides
  its read stream entirely. The `wide` form gives the traffic term a chance to
  bind; the `spec` form rules out unified-body codegen artifacts.

## 2. Results (n=42 paired log-ratios per comparison; 95% log-t CI; full tables in `p7xf1_analysis_out.txt`)

**PRIMARY (uni), DRAM, pooled over 3 variants (all three agree within their
CIs; layout band of every verdict ≤ 6%):**

| comparison | account | measured (range over v0/v1/v2) | unscaled dev | scaled dev |
|---|---|---|---|---|
| C1 = S(E64/E16) | 2.0 | 0.99–1.01 | −49% FAIL | degenerate |
| C2 = S(E64/L64) | 1.5 | 1.05–1.10 | −27..−30% FAIL | degenerate |
| C3 = S(L64/L16) | 4.0 | 1.01–1.03 | −74% FAIL | degenerate |

- **F1a: KILLED on the primary form.** Under the literal A10 reading
  (unscaled L1 floors) 0/9 cells fall within ±20%. Under the sympathetic
  reading (floors scaled to DRAM row count) the anchored traffic price
  d ≤ 0 on every variant — the additive model has NO positive traffic term
  on this kernel: A11 declares it degenerate/vacuous there. Either way the
  byte-account sum does not describe the primary kernel; the pre-registered
  consequence fires: **the §4 band collapses with it.**
- **F1b: HOLD trivially** (C3 = 1.01–1.03 ≪ 3.5) — but only because the
  kernel never entered the regime the band prices (below).
- **F1c: HOLD** — all L1-control ratios vs L64 in 0.91–1.03 (bar 1.15). The
  mechanism claim (quantization buys nothing without a traffic budget)
  survives its dedicated kill on the primary form.

**`spec` codegen control:** replicates uni cell-for-cell (0/9 unscaled; C3 =
1.00–1.04; F1c ≤ 1.09). The kill is not a unified-body codegen artifact.

**`wide` DIAG (the only form that actually reaches the bandwidth-stream
regime; DRAM effective bandwidths ~30 GB/s on the u64 arms, ~50 GB/s on the
u16 arms):**

| comparison | account | measured (range) | unscaled dev | scaled dev |
|---|---|---|---|---|
| C1 = S(E64/E16) | 2.0 | 3.31–3.37 (CIs exclude 2.0) | +65..+68% FAIL | +93..+98% FAIL |
| C2 = S(E64/L64) | 1.5 | 1.22–1.32 | −12..−19% PASS | −9..−16% PASS |
| C3 = S(L64/L16) | 4.0 | 3.94–4.26 | −2..+6.5% PASS | +79..+90% FAIL |

- **F1b: KILLED on the regime-true form** — C3 = 3.94/4.20/4.26, all three
  variants above the 3.5× ceiling with CIs excluding it (e.g. v0 4.26
  [4.02, 4.51]). Per the pre-registered rule: s_c < 0.15 on this
  T2-representative kernel; the §4 plausibility filter was wrong in the low
  direction; the band is under-stated where its regime actually holds.
- **F1a also fails here**, in BOTH readings, via C1: the early-materialized
  u64 arm costs ~2× its byte account. The hidden cost the pre-registration
  named is visible: the u64 arms' 64 B/row streams from a 256 MB column run
  at ~30 GB/s while the u16 arms' 16 B/row streams from 64 MB reach ~50 GB/s
  — TLB/page-walk pressure scaling with footprint, unbooked by any per-byte
  account. And C3's scaled-reading failure (+79..+90%) shows the additive
  form OVER-charges sub-saturation streams (the u16 stream adds ≈ nothing to
  its compute floor: 2.4–2.5 ms measured vs 2.4–2.8 ms scaled floor).
- **F1c on wide:** E64/L64 = 1.23/1.10/1.29 — 2/3 variants nominally over the
  1.15 bar, but these are µs-scale cells (±25% CIs) and the excess traces to
  the early arms' unbooked second-pass ISSUE work (T store pass + recompute
  pass), not to traffic; the pre-registered F1c form (uni) holds. Reported,
  not booked.

**Mechanism reading [POST-HOC — fitted after booking; explains the fired
kills, never un-fires them]:** a simple two-price saturation model
`t = max(compute_floor, read_bytes/BW_sat) + write_bytes/BW_write` fits the
uni/spec cells to ±5% (reads free below saturation; the T write+read-back
stream is the ONLY priced traffic term — C2's +5..+10% on top of compute) and
the wide late cells qualitatively (L64 saturates at BW_sat, L16 rides its
compute floor → C3 lands near the byte ratio 4.0, slightly above because L64
pays the TLB tax). It misprices wide E16 (−40..−50%) — the u16 write stream
achieves ~2× the u64 arms' effective bandwidth; no per-byte account captured
that. The honest statement: **same-account traffic levers compose by
saturation (max per stream class), not by additive byte sums, and stream
prices themselves are representation-dependent (TLB).**

## 3. The MEASURED verdict on the 2.3–3.3× composed T2 band

**FALSIFIED AS STATED — killed in both directions, replaced by a bimodal
picture.** Two of the three pre-registered kill conditions fired:

1. **F1a fired (primary + codegen control):** the additive byte-account sum —
   the arithmetic that PRODUCED the 2.3–3.3× band (§4's
   `S = 1/(s_c/v + (b_in+b_idx)/q + b_mid·0)`) — is falsified as the
   composition rule. Measured ratios 1.01–1.10 against predictions of
   1.5–4.0; the fitted marginal price of base-stream read bytes is ≤ 0 on the
   staged kernel.
2. **F1b fired (on the regime-true DIAG form):** composed
   quantization-on-late-materialization reaches 3.94–4.26× — ABOVE the 3.5×
   ceiling. Where the bandwidth-stream regime actually holds, the band
   UNDER-states the composed gain; the s_c < 0.15 corner is live.
3. **F1c held (primary):** with no traffic budget, quantization wins nothing
   (0.91–1.03) — the shared-budget MECHANISM survives its dedicated kill;
   what died is the additive arithmetic and the band's unconditional scope.

Net: the composed family's per-kernel outcome is governed by whether the
COMPILED LOOP saturates DRAM bandwidth — sub-saturated scalar kernels price
the whole representation+compression family at ≈ 1.0–1.1×; genuinely
streaming kernels price it at ≈ 3.9–4.3× on the L16/L64 axis (with a
+65..+98% TLB-class penalty lurking on the early-u64 composition). The
2.3–3.3× "middle" is not where kernels land; a suite geomean can only pass
through it as a MIXTURE of bimodal per-kernel outcomes. **s_c is a property
of the compiled form (bytes demanded per issued instruction vs the machine's
BW ceiling), not of the workload class** — Stage 0's regime gate cannot be
evaluated from workload labels; it must be evaluated per compiled binary.

## 4. What this does NOT claim

- No SIMD/NEON arms were run: the measured composed gains are SCALAR-form
  prices. The audited I1 (2.02× suite) and I3 (1.3–1.6×) anchors involved
  engines with vectorized decode; this falsifier neither replicates nor
  refutes them — it shows the SCALAR compiled price of the same family is
  ≈ 1.0–1.1×, i.e., that regime membership, not the lever, is what the band
  mis-modeled.
- The `wide` DIAG form's sink (mix of row-XOR) differs from the staged sink
  (per-element mix); it is a regime probe, never merged into primary
  verdicts (A9).
- The L1 control at 2^14 rows is only marginally resident for the u64 arms
  (128 KB column + T + v16 > 128 KB P-core L1); F1c's bar still held on the
  primary form, but the control is weaker than designed for u64-heavy pairs.
- The 256 MB dirty scrub may leak write-back traffic into early-exec DRAM
  time; it is applied identically before every arm execution (A4), and the
  uni conclusions (traffic price ≤ 0) are conservative under it.
- Absolute times are session-fragile (wide L64 swung 8.8–12.6 ms across
  sessions under co-tenant load); every verdict is a within-block paired
  ratio — the ABBA design absorbed one visible co-tenant burst (spec/v2/s3)
  without moving a verdict.
- No git commands used; `composition_model_v2.py` untouched.

## Provenance

- Pre-registration + amendments A1–A12 (all logged before measurement):
  `phase7/raw/p7xf1_prereg.md`; donor rule: P7-C-R2 §5; protocol donors:
  P7-G26 (items 1/3/5/6), P7-X-ORDER Amendment 1, P7-X-GALLOP G5, c4_comp.c
  lineage (sink gate, scrub, rotation).
- Code: `experiments/benchmarks/f1_budget_falsifier.c` (run),
  `f1_run.sh`/`f1_run_s3.sh`/`f1_run_s3b.sh`,
  `experiments/composition/f1_analyze.py` (deterministic).
- Raw: `phase7/raw/p7xf1_{uni,spec,wide}_{v0,v1,v2}_{dram,l1}_{s1,s2,s3}.csv`
  (54 booked sessions), `p7xf1_analysis_out.txt`, `p7xf1_binary_hashes.txt`.
- Machine: Apple M3 (E-core QoS under taskpolicy -c utility), 16 GB,
  Apple clang 21.0.0; 2027-01-01 17:37–17:50 EET.

---

## TOP-3 ranked findings

1. **F1a KILLS the additive byte-account composition rule — the arithmetic
   that produced the 2.3–3.3× composed T2 band [MEASURED, n=42 paired,
   3 sessions × 3 layout variants, 0/9 cells within ±20%; replicates on the
   staged-loop codegen control].** The failure mode is the opposite of the
   anticipated hidden costs: base-stream READ bytes have a fitted marginal
   price ≤ 0 below bandwidth saturation (S(L64/L16) = 1.01–1.03 vs account
   4.0); only the materialized-intermediate WRITE stream is priced
   (S(E64/L64) = 1.05–1.10). Per the pre-registered consequence, the §4 band
   collapses with the arithmetic that generated it.
2. **F1b KILLS the band's 3.5× ceiling in the regime the band assumes
   [MEASURED, DIAG form]: composed quantization-on-late-materialization
   reaches 3.94–4.26× (> 3.5, CIs exclude the bar) on a filtered-aggregate
   scan that actually saturates DRAM (~30 GB/s u64 / ~50 GB/s u16 streams),
   and C1 exposes a +65..+98% TLB-class penalty on the early-u64 composition
   that no per-byte account books.** The honest replacement is bimodal:
   ≈ 1.0–1.1× on sub-saturated compiled forms, ≈ 3.9–4.3× on saturated ones;
   the 2.3–3.3× middle exists only as a suite mixture, and stream prices are
   representation-dependent (TLB), so even byte ratios are not portable
   across footprints.
3. **F1c SURVIVES on the primary kernel (L1 ratios 0.91–1.03 ≤ 1.15): with
   no traffic budget, quantization wins nothing — the shared-budget
   MECHANISM stands even though the band's arithmetic died [MEASURED].** The
   load-bearing variable is shown to be regime membership of the compiled
   binary (s_c measured at 1.0 and ≈ 0.1 on two forms of the same workload),
   so Stage-0 regime gating must be evaluated per compiled form, not per
   workload class — and the G26/X-ORDER protocol upgrades are validated in
   production: ABBA pairing absorbed a co-tenant burst with zero verdict
   drift, and self-warm + per-arm scrub removed the adjacency class entirely.
