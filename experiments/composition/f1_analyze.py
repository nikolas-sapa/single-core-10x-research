#!/usr/bin/env python3
"""f1_analyze.py — P7-X-F1 analysis. Deterministic, seed-free (pure arithmetic).

Reads the 36 booked session CSVs (phase7/raw/p7xf1_{form}_{variant}_{mode}_{session}.csv).

Pre-registered layer (p7xf1_prereg.md A2/A7/A10/A11):
  - comparisons C1=t(E64)/t(E16), C2=t(E64)/t(L64), C3=t(L64)/t(L16);
  - within-block paired log-ratios (fwd+rev per block -> 14/session, 42 pooled),
    geomean ratio + 95% log-t CI (df = n-1);
  - F1a: measured DRAM ratio within +-20% of the byte-account prediction;
  - F1b: C3 at DRAM <= 3.5x;  F1c: l1 ratios vs L64 all <= 1.15x;
  - A11: degenerate/vacuous-pass honesty rule.

A10 has TWO readings, both reported (the scaling choice is flagged in the
report): UNSCALED — c_a = raw L1 geomean (deflation ~0; the literal text);
SCALED — c_a scaled to the DRAM row count (c_a * n_dram/n_l1), the intended
"deflated by the L1-control floor" reading. If the SCALED fit yields
d <= 0 (traffic price non-positive), the additive model is DEGENERATE on that
form and A11 declares it vacuous there.

Post-hoc layer (labeled POST-HOC in the report; fitted AFTER booking, used
only to explain the fired kill, never to un-fire it):
  saturation model t = max(compute_floor_scaled, read_bytes/BW_sat)
                    + write_bytes/BW_write,
  BW_sat fitted on the wide L64 cell (the one arm that saturates), BW_write
  fitted on the wide E16-vs-compute residual; applied out-of-sample to every
  other cell.
"""
import csv, math, os

RAW = "/Users/nikolassapalidis/single-core-10x-research/phase7/raw"
FORMS = ["uni", "spec", "wide"]
VARIANTS = ["v0", "v1", "v2"]
ARMS = ["E64", "E16", "L64", "L16"]
B = {"uni": {"E64": 12, "E16": 6, "L64": 8, "L16": 2},
     "spec": {"E64": 12, "E16": 6, "L64": 8, "L16": 2},
     "wide": {"E64": 96, "E16": 48, "L64": 64, "L16": 16}}
# write-stream bytes per row (materialized intermediate: write + read-back)
BWR = {"uni": {"E64": 4, "E16": 4, "L64": 0, "L16": 0},
       "spec": {"E64": 4, "E16": 4, "L64": 0, "L16": 0},
       "wide": {"E64": 32, "E16": 32, "L64": 0, "L16": 0}}
SCALE = 2048  # n_dram / n_l1 (rows) — identical for all forms
COMPS = [("C1", "E64", "E16"), ("C2", "E64", "L64"), ("C3", "L64", "L16")]
TCrit = {13: 2.160, 27: 2.052, 41: 2.020}

def load(form, variant, mode, session):
    p = os.path.join(RAW, "p7xf1_%s_%s_%s_%s.csv" % (form, variant, mode, session))
    rows = list(csv.DictReader(open(p)))
    t = {}
    for r in rows:
        assert (r["mode"], r["form"], r["variant"], r["session"]) == (mode, form, variant, session)
        t[(int(r["block"]), int(r["pos"]), r["arm"])] = float(r["cpu_ms"])
    return t

def cell(form, variant, mode, arm):
    """All timed reps of one arm, per session (list of lists) + pooled."""
    per_session = []
    for s in ("s1", "s2", "s3"):
        t = load(form, variant, mode, s)
        per_session.append([v for k in sorted(t) if k[2] == arm for v in [t[k]]])
    return per_session
    return per_session

def gmean(xs): return math.exp(sum(math.log(x) for x in xs) / len(xs))

def paired_logs(form, variant, mode, a, b):
    out = []
    for s in ("s1", "s2", "s3"):
        t = load(form, variant, mode, s)
        for blk in sorted(set(k[0] for k in t)):
            for half in (0, 1):
                ta = t[(blk, half, a)]
                tb = t[(blk, half, b)]
                out.append(math.log(ta / tb))
    return out

def summarize(logs):
    n = len(logs); m = sum(logs) / n
    sd = math.sqrt(sum((x - m) ** 2 for x in logs) / (n - 1)); se = sd / math.sqrt(n)
    tc = TCrit[n - 1]
    return math.exp(m), math.exp(m - tc * se), math.exp(m + tc * se), n

def trip(t): return "%.3f [%.3f, %.3f] n=%d" % t

def main():
    print("P7-X-F1 analysis — 54 booked sessions (36 primary + 18 time-separated s3) (quiet-bar launches, sink gates passed)")
    print("=" * 108)
    rollup = {}
    for form in FORMS:
        print("\n### FORM %s (%s) — byte accounts %s, write-stream %s" %
              (form, {"uni": "PRIMARY", "spec": "SECONDARY codegen control",
                      "wide": "DIAG regime probe"}[form], B[form], BWR[form]))
        for variant in VARIANTS:
            c_raw = {a: gmean([x for ss in cell(form, variant, "l1", a) for x in ss]) for a in ARMS}
            c_scl = {a: c_raw[a] * SCALE for a in ARMS}
            t1 = {a: gmean([x for ss in cell(form, variant, "dram", a) for x in ss]) for a in ARMS}
            per_s = {a: [gmean(ss) for ss in cell(form, variant, "dram", a)] for a in ARMS}
            print("\n-- %s --" % variant)
            print("   L1 floors raw (ms): %s" % {a: round(c_raw[a], 4) for a in ARMS})
            print("   L1 floors x2048 (ms): %s" % {a: round(c_scl[a], 3) for a in ARMS})
            print("   DRAM geomeans (ms): %s   per-session: %s" %
                  ({a: round(t1[a], 3) for a in ARMS},
                   {a: [round(x, 3) for x in per_s[a]] for a in ARMS}))
            d_uns = (t1["L64"] - c_raw["L64"]) / B[form]["L64"]
            d_scl = (t1["L64"] - c_scl["L64"]) / B[form]["L64"]
            print("   anchored traffic price d: UNSCALED %.5f | SCALED %.5f ms/B-row-unit" % (d_uns, d_scl))
            preds = {}
            for tag, cc, dd in (("unscaled", c_raw, d_uns), ("scaled", c_scl, d_scl)):
                preds[tag] = {nm: (cc[a] + B[form][a] * dd) / (cc[b] + B[form][b] * dd)
                              for nm, a, b in COMPS}
            meas = {nm: summarize(paired_logs(form, variant, "dram", a, b)) for nm, a, b in COMPS}
            for nm, a, b in COMPS:
                m, lo, hi, n = meas[nm]
                dev_u = (m - preds["unscaled"][nm]) / preds["unscaled"][nm] * 100
                dev_s = (m - preds["scaled"][nm]) / preds["scaled"][nm] * 100
                ok_u = abs(dev_u) <= 20; ok_s = abs(dev_s) <= 20
                rollup.setdefault((form, "F1a"), []).append((variant, nm, ok_u, ok_s))
                print("   %s (%s/%s): meas %s" % (nm, a, b, trip(meas[nm])))
                print("        pred unscaled %.3f (dev %+.1f%% %s) | pred scaled %.3f (dev %+.1f%% %s)"
                      % (preds["unscaled"][nm], dev_u, "PASS" if ok_u else "FAIL",
                         preds["scaled"][nm], dev_s, "PASS" if ok_s else "FAIL"))
            degenerate = d_scl <= 0
            if degenerate:
                print("        A11: scaled fit DEGENERATE (d<=0): additive model has no traffic term here — vacuous")
            m3 = meas["C3"][0]
            rollup.setdefault((form, "F1b"), []).append((variant, m3))
            print("   F1b: C3 = %.3f -> %s (bar 3.5)" % (m3, "HOLD" if m3 <= 3.5 else "KILL"))
            for a in ["E64", "E16", "L16"]:
                st = summarize(paired_logs(form, variant, "l1", a, "L64"))
                rollup.setdefault((form, "F1c"), []).append((variant, a, st[0]))
                print("   F1c l1 %s/L64: %s -> %s (bar 1.15)" % (a, trip(st), "HOLD" if st[0] <= 1.15 else "KILL"))

    # ---- post-hoc saturation fit (wide form only has a saturating cell) ----
    print("\n" + "=" * 108)
    print("POST-HOC saturation-model fit (t = max(compute_scaled, read/BW_sat) + write/BW_write)")
    for variant in VARIANTS:
        c_scl = {a: gmean([x for ss in cell("wide", variant, "l1", a) for x in ss]) * SCALE for a in ARMS}
        t1 = {a: gmean([x for ss in cell("wide", variant, "dram", a) for x in ss]) for a in ARMS}
        # fit 1: BW_sat from wide L64 (reads only): t = max(c, 64/BW_sat)
        bw_sat = B["wide"]["L64"] / max(t1["L64"] - c_scl["L64"], 1e-9)          # B-rows per ms
        # fit 2: BW_write from wide E16 residual: t_E16 - max(c, 16/bw_sat) = 32/BW_write
        resid = t1["E16"] - max(c_scl["E16"], B["wide"]["L16"] / bw_sat)
        bw_write = BWR["wide"]["E16"] / max(resid, 1e-9)
        print("\n-- %s: fitted BW_sat = %.1f B-row-units/ms (%.1f GB/s-equiv), BW_write = %.1f (%.1f GB/s-equiv)"
              % (variant, bw_sat, bw_sat, bw_write, bw_write))
        for form in FORMS:
            cc = {a: gmean([x for ss in cell(form, variant, "l1", a) for x in ss]) * SCALE for a in ARMS}
            tt = {a: gmean([x for ss in cell(form, variant, "dram", a) for x in ss]) for a in ARMS}
            pred = {a: max(cc[a], B[form][a] / bw_sat) + BWR[form][a] / bw_write for a in ARMS}
            devs = {a: (tt[a] - pred[a]) / pred[a] * 100 for a in ARMS}
            print("   %s: pred %s" % (form, {a: round(pred[a], 2) for a in ARMS}))
            print("        meas %s   dev %s"
                  % ({a: round(tt[a], 2) for a in ARMS}, {a: "%+.0f%%" % devs[a] for a in ARMS}))

    # ---- roll-up ----
    print("\n" + "=" * 108)
    print("ROLL-UP (per form, across 3 layout variants x 3 comparisons)")
    for form in FORMS:
        f1a = rollup[(form, "F1a")]
        print("  %s F1a: unscaled %d/9 PASS, scaled %d/9 PASS" %
              (form, sum(ok for _, _, ok, _ in f1a), sum(oks for _, _, _, oks in f1a)))
        print("       F1b: %s" % {v: round(x, 2) for v, x in rollup[(form, "F1b")]})
        print("       F1c: %s" % {(v, a): round(m, 3) for v, a, m in rollup[(form, "F1c")]})

if __name__ == "__main__":
    main()
