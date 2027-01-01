#!/usr/bin/env python3
"""ev2s_analyze.py — response-curve analysis for E-EV2S (pure stdlib).

Reads phase7/raw/e_ev2s_{trace,diag_trace,calibration}.csv; produces the
pre-registered signature tests (SIG-H / SIG-S / SIG-0 per
phase7/reports/E-EV2S_preregistration.md), Welch tests per injection level,
per-arm response slopes, and the delta(P) curve.
"""
import csv, math, os
from collections import defaultdict

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RAW = os.path.join(REPO, "phase7", "raw")
PS = [0, 2, 4, 8, 16]


def median(v):
    s = sorted(v); n = len(s)
    return s[n // 2] if n % 2 else 0.5 * (s[n // 2 - 1] + s[n // 2])


def iqr(v):
    s = sorted(v); n = len(s)
    return s[int(0.75 * (n - 1))] - s[int(0.25 * (n - 1))]


def betacf(a, b, x, MAXIT=300, EPS=3e-12, FPMIN=1e-300):
    qab, qap, qam = a + b, a + 1.0, a - 1.0
    c, d = 1.0, 1.0 - qab * x / qap
    if abs(d) < FPMIN: d = FPMIN
    d = 1.0 / d; h = d
    for m in range(1, MAXIT + 1):
        m2 = 2 * m
        aa = m * (b - m) * x / ((qam + m2) * (a + m2))
        d = 1.0 + aa * d
        if abs(d) < FPMIN: d = FPMIN
        c = 1.0 + aa / c
        if abs(c) < FPMIN: c = FPMIN
        d = 1.0 / d; h *= d * c
        aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
        d = 1.0 / d; h *= d * c
        if abs(d - 1.0) < EPS: break
    return h


def betainc(a, b, x):
    if x <= 0: return 0.0
    if x >= 1: return 1.0
    lbeta = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b)
    front = math.exp(lbeta + a * math.log(x) + b * math.log1p(-x))
    if x < (a + 1) / (a + b + 2):
        return front * betacf(a, b, x) / a
    return 1.0 - math.exp(lbeta + b * math.log1p(-x) + a * math.log(x)) * betacf(b, a, 1 - x) / b


def welch(a, b):
    n1, n2 = len(a), len(b)
    m1, m2 = sum(a) / n1, sum(b) / n2
    v1 = sum((x - m1) ** 2 for x in a) / (n1 - 1)
    v2 = sum((x - m2) ** 2 for x in b) / (n2 - 1)
    se2 = v1 / n1 + v2 / n2
    t = (m1 - m2) / math.sqrt(se2)
    df = se2 ** 2 / ((v1 / n1) ** 2 / (n1 - 1) + (v2 / n2) ** 2 / (n2 - 1))
    p = betainc(df / 2, 0.5, df / (df + t * t))
    return m1, m2, t, df, p


def load_trace(path):
    d = defaultdict(list)   # cell label -> [(sweep-order ts, cpu, wall)]
    with open(path) as f:
        for row in csv.DictReader(f):
            assert row["sink_ok"] == "1"
            d[row["cell"]].append((row["ts_utc"], float(row["ns_hop_cpu"]),
                                   float(row["ns_hop_wall"])))
    return d


def cellstats(d, label):
    rows = d[label]
    cpus = [r[1] for r in rows]
    walls = [r[2] for r in rows]
    sws = sorted(set(r[0] for r in rows))
    per_sw = []
    for s in sws:
        per_sw.append(median([r[1] for r in rows if r[0] == s]))
    return dict(n=len(cpus), med=median(cpus), mean=sum(cpus) / len(cpus),
                iqr=iqr(cpus), wmed=median(walls), per_sweep=per_sw)


def slope(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    sxy = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    b = sxy / sxx
    a = my - b * mx
    # residual std
    res = [y - (a + b * x) for x, y in zip(xs, ys)]
    se = math.sqrt(sum(r * r for r in res) / (n - 2) / sxx)
    return a, b, se


def main():
    prim = load_trace(os.path.join(RAW, "e_ev2s_trace.csv"))
    diag = load_trace(os.path.join(RAW, "e_ev2s_diag_trace.csv"))
    cal = defaultdict(list)
    with open(os.path.join(RAW, "e_ev2s_calibration.csv")) as f:
        for row in csv.DictReader(f):
            cal[(row["mode"], int(row["P"]))].append(float(row["ns_padhop_cpu"]))

    # ---- calibration: the injected-latency axis ----
    print("=== calibration (injected-latency axis) ===")
    t_pads = {}
    for P in PS:
        if P == 0: continue
        tp = median(cal[("cal", P)]); tb = median(cal[("calb", P)])
        t_pads[P] = tp
        print("  P=%-2d serial t_pad=%.3f ns/padhop -> injected serial latency T=%.1f ns/visit"
              % (P, tp, P * tp))
        print("       batch-32 interleaved cost = %.3f ns/padhop (throughput component)" % tb)
    T_P = {P: 0.0} | {P: P * t_pads[P] for P in PS if P > 0}
    print("  injected-latency axis T(P):", {p: round(v, 1) for p, v in T_P.items()})

    # ---- primary k=32 grid ----
    print("\n=== primary grid k=32 (ns/real-hop, CPU-time, n=18/cell pooled) ===")
    cells = {}
    hdr = "  %-10s %8s %8s %7s %8s %7s %s"
    print(hdr % ("P", "OFF med", "ON med", "speedup", "delta", "Welch p", "per-sweep medians OFF|ON"))
    for P in PS:
        o = cellstats(prim, "k=32:off:P%d" % P)
        n = cellstats(prim, "k=32:on:P%d" % P)
        m1, m2, t, df, p = welch([r[1] for r in prim["k=32:off:P%d" % P]],
                                 [r[1] for r in prim["k=32:on:P%d" % P]])
        sp = o["med"] / n["med"]
        cells[P] = (o, n, p)
        print(hdr % (P, "%.3f" % o["med"], "%.3f" % n["med"], "%.2fx" % sp,
                     "%+.3f" % (o["med"] - n["med"]), "%.1e" % p,
                     "%s | %s" % (["%.2f" % x for x in o["per_sweep"]],
                                  ["%.2f" % x for x in n["per_sweep"]])))
        print("            IQR off=%.3f on=%.3f  wall-med off=%.3f on=%.3f"
              % (o["iqr"], n["iqr"], o["wmed"], n["wmed"]))

    # ---- response slopes vs injected latency ----
    print("\n=== response slopes d(ns/real-hop)/d(injected ns), levels P>0 ===")
    xs = [T_P[P] for P in PS if P > 0]
    yo = [cells[P][0]["med"] for P in PS if P > 0]
    yn = [cells[P][1]["med"] for P in PS if P > 0]
    a, bo, se_o = slope(xs, yo)
    _, bn, se_n = slope(xs, yn)
    print("  OFF slope = %.4f +- %.4f ns/hop per injected ns  (intercept %.3f)"
          % (bo, se_o, a))
    print("  ON  slope = %.4f +- %.4f ns/hop per injected ns  (intercept %.3f)"
          % (bn, se_n, a))
    print("  (reference: 1/32 = %.4f would be 'fully hidden across the 32 chains';"
          % (1 / 32))
    print("   1.0 would be 'zero hiding, injected latency exposed 1:1 per real hop')")
    # slope over pre-saturation region (lowest three nonzero levels)
    xs3 = xs[:3]; yo3 = yo[:3]; yn3 = yn[:3]
    _, b3o, _ = slope(xs3, yo3)
    _, b3n, _ = slope(xs3, yn3)
    print("  pre-saturation (P=2,4,8) slopes: OFF %.4f, ON %.4f" % (b3o, b3n))

    # ---- delta(P) curve and signature decision inputs ----
    print("\n=== delta(P) = OFF - ON (ns/real-hop) ===")
    deltas = {}
    for P in PS:
        o, n, p = cells[P]
        d = o["med"] - n["med"]
        deltas[P] = d
        print("  P=%-2d delta=%+7.3f  (p=%.1e)" % (P, d, p))
    mono_dec = all(deltas[PS[i + 1]] <= deltas[PS[i]] + 0.15 for i in range(len(PS) - 1))
    mono_inc = all(deltas[PS[i + 1]] >= deltas[PS[i]] - 0.15 for i in range(len(PS) - 1))
    print("  delta monotone increasing: %s | monotone non-increasing: %s" % (mono_inc, mono_dec))

    # ---- DIAG grids ----
    print("\n=== DIAG k=16 grid ===")
    for P in PS:
        o = cellstats(diag, "DIAG k=16:off:P%d" % P)
        n = cellstats(diag, "DIAG k=16:on:P%d" % P)
        _, _, t, df, p = welch([r[1] for r in diag["DIAG k=16:off:P%d" % P]],
                               [r[1] for r in diag["DIAG k=16:on:P%d" % P]])
        print("  P=%-2d off %.3f  on %.3f  speedup %.2fx  p=%.1e" %
              (P, o["med"], n["med"], o["med"] / n["med"], p))
    print("\n=== DIAG DRAM-pad variant (1 MSHR-occupying pad load/visit) ===")
    for k in (32, 16):
        o = cellstats(diag, "DIAG drampad k=%d:off" % k)
        n = cellstats(diag, "DIAG drampad k=%d:on" % k)
        print("  k=%-2d off %.3f  on %.3f  speedup %.2fx  delta %.3f"
              % (k, o["med"], n["med"], o["med"] / n["med"], o["med"] - n["med"]))

    # ---- pre-registered signature verdicts ----
    print("\n=== pre-registered signature tests (E-EV2S_preregistration.md) ===")
    dmax, d0 = deltas[16], deltas[0]
    print("  delta(0)=%.3f  delta(P_max=16)=%.3f  ON slope < OFF slope: %s"
          % (d0, dmax, bn < bo))
    print("  SIG-H requires: delta grows AND ON slope < OFF slope")
    print("  SIG-S requires: delta non-increasing AND delta(P_max) < delta(0)")


if __name__ == "__main__":
    main()
