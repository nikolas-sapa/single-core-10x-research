#!/usr/bin/env python3
"""Budget compose — byte-account composition for T2 analytics phases.

Companion to phase6/hypergraph/composition_model_v2.py (I do NOT edit that
file). Difference: composition_model_v2 composes DISJOINT-account components
by product (legal, iron-rule-compliant); this script composes levers that
debit the SAME memory-traffic account, where products double-book bytes.

Account decomposition for one phase, per unit of output work:
  T = s_c                      (non-traffic cycles: decode, issue, branch)
    + b_in                     (base column bytes streamed)
    + b_mid                    (materialized intermediate bytes)
    + b_idx                    (index/pointer/selection bytes)
  with s_c + b_in + b_mid + b_idx = 1  (normalized cycle account).

Lever actions:
  quantization/compression: b_in, b_idx -> /q      (bytes per element shrink)
  fusion / late materialization: b_mid -> 0        (intermediate never lands)
  SIMD: s_c -> s_c / v                             (issue width on residual)

Key quantity  phi = b_mid / (b_in + b_mid + b_idx)
  = materialized-intermediate share of traffic = the Q∩F overlap.
  phi ~ 1  -> composed ~ max()   (xd5's ML-stack datum, 1.3-1.6x vs 2.4-5.6x)
  phi ~ 0  -> product legal      (columnar late-materialization engines)

Calibration anchor (the only suite-level number measured on real BI):
  audited compressed execution = 2.02x geomean, query-agnostic layout
  [AUDITED, phase3/lane_compressed_execution.md §6/§7].

Usage: budget_compose.py  (prints calibration family + composed T2 band)
"""
import itertools

AUDIT_S = 2.02   # audited compression effect, real BI, query-agnostic layout

def calibrate(q, phi):
    """Given bytes/element ratio q and mid share phi, solve the cycle account
    implied by the audited 2.02x. Returns (s_c, u) or None if infeasible."""
    if q <= AUDIT_S:          # compression speedup can never exceed its own
        return None           # traffic ratio on a purely traffic-bound phase
    u = (1 - 1/AUDIT_S) / (1 - 1/q)      # u = b_in + b_idx (q-targeted bytes)
    s_c = 1 - u - phi
    # Plausibility bound: the audit's 26%-of-queries-REGRESS finding implies a
    # substantial non-traffic share (s_c) -- a near-pure-traffic account
    # (s_c < 0.15) cannot produce 26% regressions under a query-agnostic
    # layout. Filter those calibrations out.
    if s_c <= 0.15:
        return None
    return s_c, u

def compose(s_c, u, phi, q, v):
    """Composed speedup: compression (q on u) + fusion (phi deleted) +
    SIMD (v on residual compute). Byte-account sum, NOT product."""
    return 1.0 / (s_c / v + u / q)

def naive_product(sq, sf, v):
    return sq * sf * v

print(f"Anchor: audited compressed execution {AUDIT_S}x [AUDITED, real BI, "
      "query-agnostic layout]\n")

print("== Calibration family (q = bytes/element ratio, phi = mid share) ==")
print(f"{'q':>3} {'phi':>5} {'s_c':>6} {'floor 1/s_c':>11} {'u=b_in+b_idx':>12}")
calibs = []
for q, phi in itertools.product((3, 4, 6, 8), (0.05, 0.15, 0.25)):
    c = calibrate(q, phi)
    if c is None:
        print(f"{q:>3} {phi:>5} {'-':>6} {'-':>11}  infeasible")
        continue
    s_c, u = c
    calibs.append((q, phi, s_c, u))
    print(f"{q:>3} {phi:>5} {s_c:>6.3f} {1/s_c:>10.2f}x {u:>12.3f}")

print("\n== Composed T2 band (compression + fusion + SIMD on residual) ==")
print("fusion removes phi of traffic; SIMD v in {1.0, 1.2} on residual s_c")
lo, hi = 1e9, 0.0
for (q, phi, s_c, u) in calibs:
    for v in (1.0, 1.2):
        s = compose(s_c, u, phi, q, v)
        lo, hi = min(lo, s), max(hi, s)
        print(f"q={q} phi={phi:.2f} v={v:.1f}: composed {s:.2f}x")
print(f"\nCOMPOSED T2 BAND: {lo:.2f}x - {hi:.2f}x suite geomean")
print("Naive product of the booked bands would claim "
      f"{2.02*1.4*1.5:.1f}x (2.02 x fusion 1.4 x SIMD 1.5) -- not legal.")

print("\n== Consistency check: reproduce xd5's measured ML-stack point ==")
print("(marginal-on-improved-baseline saturation: int8 measured ON TOP of an")
print(" already-fused baseline sees a smaller traffic share, so its marginal")
print(" is below its standalone 2-4x band -- the shared-budget mechanism)")
# Two-layer account. Baseline0 cycle shares (s_c, s_b=1-s_c); fusion f on the
# traffic term; quantization q on the same traffic term.
#   standalone S_q0 = 1/(s_c + s_b/q)
#   fused baseline T1 = s_c + s_b/f
#   marginal of q on fused baseline = T1 / (s_c + s_b/(f*q))
for s_c, S_q0, f in ((0.35, 2.0, 1.5), (0.35, 2.0, 2.0), (0.45, 2.0, 2.0),
                     (0.45, 2.4, 2.0)):
    s_b = 1 - s_c
    q = s_b / (1/S_q0 - s_c)
    if q < 2 or q > 8:   # unphysical: int8/int4 bytes ratio lives in [2,8]
        print(f"s_c={s_c:.2f} standalone S_q0={S_q0:.1f}: needs q_eff={q:.1f} "
              "-> outside int4..int8 byte ratios; that standalone band would "
              "have to be partly arithmetic (VNNI), not bytes -- excluded")
        continue
    T1 = s_c + s_b/f
    marg = T1 / (s_c + s_b/(f*q))
    print(f"s_c={s_c:.2f} q_eff={q:.2f} f={f}: standalone S_q0={S_q0:.1f}x, "
          f"fused-baseline marginal={marg:.2f}x "
          f"(xd5 measured band 1.3-1.6x [third-party MEASURED])")
print("-> the marginal shrinks below the standalone band purely from shared-")
print("   account saturation (no interaction term needed); at f*q -> inf the")
print("   phase floors at 1/s_c. Same shape as the campaign's Law-2 max()")
print("   reading, now with a continuous budget form.")
