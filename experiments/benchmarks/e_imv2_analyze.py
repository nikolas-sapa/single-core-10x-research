#!/usr/bin/env python3
"""e_imv2 analyzer — paired per-rep ratio statistics for E-IMV2 (Phase 7).

Reads the e_imv2 CSVs, computes per-rep paired log-ratios C/B, D/A, B/A and
the interaction (C/B)/(D/A) per (phase, k), reports geomean with 95% t-CI on
the logs, plus a Welch t test (Welch-Satterthwaite df) arm-vs-arm on logs.
Pure stdlib.

usage: e_imv2_analyze.py <csv> [<csv> ...]
"""
import math, re, sys
from collections import defaultdict

def t_p_two_sided(t, df):
    """two-sided p for Student t via regularized incomplete beta (NR betacf)."""
    if df <= 0: return float('nan')
    x = df / (df + t * t)
    a, b = df / 2.0, 0.5
    def betacf(a, b, x):
        MAXIT, EPS, FPMIN = 200, 3e-12, 1e-300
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
            d = 1.0 + aa * d
            if abs(d) < FPMIN: d = FPMIN
            c = 1.0 + aa / c
            if abs(c) < FPMIN: c = FPMIN
            d = 1.0 / d; de = d * c; h *= de
            if abs(de - 1.0) < EPS: break
        return h
    def ibeta(a, b, x):
        if x <= 0: return 0.0
        if x >= 1: return 1.0
        lbeta = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) \
                + a * math.log(x) + b * math.log(1 - x)
        if x < (a + 1) / (a + b + 2):
            return math.exp(lbeta) * betacf(a, b, x) / a
        return 1.0 - math.exp(lbeta) * betacf(b, a, 1 - x) / b
    return ibeta(a, b, x)

def t_crit_975(df):
    """two-sided 95% critical value by bisection on the p function."""
    lo, hi = 0.5, 100.0
    for _ in range(200):
        mid = (lo + hi) / 2
        if t_p_two_sided(mid, df) > 0.05: lo = mid
        else: hi = mid
    return (lo + hi) / 2

def welch(xs, ys):
    nx, ny = len(xs), len(ys)
    mx, my = sum(xs)/nx, sum(ys)/ny
    vx = sum((v-mx)**2 for v in xs)/(nx-1)
    vy = sum((v-my)**2 for v in ys)/(ny-1)
    se2 = vx/nx + vy/ny
    if se2 <= 0: return 0.0, float('inf'), 1.0
    t = (mx-my)/math.sqrt(se2)
    df = se2*se2 / ((vx/nx)**2/(nx-1) + (vy/ny)**2/(ny-1))
    return t, df, t_p_two_sided(abs(t), df)

def paired_ci(logs):
    n = len(logs)
    m = sum(logs)/n
    sd = math.sqrt(sum((v-m)**2 for v in logs)/(n-1))
    se = sd/math.sqrt(n)
    tc = t_crit_975(n-1)
    return math.exp(m), math.exp(m-tc*se), math.exp(m+tc*se)

def welch_ci_diff(xs, ys):
    """CI for mean(log x) - mean(log y), Welch."""
    nx, ny = len(xs), len(ys)
    mx, my = sum(xs)/nx, sum(ys)/ny
    vx = sum((v-mx)**2 for v in xs)/(nx-1)
    vy = sum((v-my)**2 for v in ys)/(ny-1)
    se2 = vx/nx + vy/ny
    se = math.sqrt(se2)
    df = se2*se2 / ((vx/nx)**2/(nx-1) + (vy/ny)**2/(ny-1))
    tc = t_crit_975(df)
    return math.exp(mx-my), math.exp(mx-my-tc*se), math.exp(mx-my+tc*se)

def main():
    # data[launch][phase][k][arm] = list over rep index of ns/probe (CPU), and wall
    cells = defaultdict(lambda: defaultdict(lambda: defaultdict(list)))
    walls = defaultdict(lambda: defaultdict(lambda: defaultdict(list)))
    cur_launch = 0
    for path in sys.argv[1:]:
        for line in open(path):
            line = line.strip()
            if line.startswith("# launch"):
                cur_launch += 1
            if not line.startswith("rep,"): continue
            _, phase, r, arm, k, nsc, nsw, sink, hits = line.split(",")
            key = (cur_launch, path.split("/")[-1], phase, int(k))
            cells[key][arm][int(r)] = (float(nsc), float(nsw), int(sink), int(hits))
    print(f"{'cell':<34}{'n':>3} {'ratio':>7} {'95% CI':>17}  {'Welch t':>8} {'p':>9}")
    ratios_out = []
    for key in sorted(cells, key=lambda t: (t[0], t[1], t[2], t[3])):
        launch, fname, phase, k = key
        d = cells[key]
        # sanity: sink/hit equality across all reps and arms
        sinks = set(); hits = set()
        for arm in d:
            for r in d[arm]:
                sinks.add(d[arm][r][2]); hits.add(d[arm][r][3])
        gate = "OK" if len(sinks) == 1 and len(hits) == 1 else "FAIL"
        # wall/CPU divergence
        divs = []
        for arm in d:
            for r in d[arm]:
                c, w, _, _ = d[arm][r]
                divs.append(abs(w-c)/c)
        div = max(divs)
        for pair, name in ((("C","B"), "C/B"), (("D","A"), "D/A"),
                           (("B","A"), "B/A")):
            xs, ys = d.get(pair[0], {}), d.get(pair[1], {})
            rs = sorted(set(xs) & set(ys))
            if not rs: continue
            logs = [math.log(xs[r][0]/ys[r][0]) for r in rs]
            g, lo, hi = paired_ci(logs)
            lx = [math.log(xs[r][0]) for r in rs]; ly = [math.log(ys[r][0]) for r in rs]
            t, df, p = welch(lx, ly)
            star = " *" if (lo > 1.0 and g > 1.05) else (" !" if hi < 1.0 else "")
            print(f"{fname.split('_')[0].replace('e.csv','')}/{launch} {phase:<5} k={k:<3} "
                  f"{name:<4}{gate}{'':<2} n={len(rs):<3} {g:7.4f} "
                  f"[{lo:.4f},{hi:.4f}]  t={t:8.2f} p={p:9.2e}{star}")
            ratios_out.append((fname, launch, phase, k, name, g, lo, hi, p, div, gate))
        # interaction (C/B)/(D/A)
        rs = sorted(set(d.get("C",{})) & set(d.get("B",{})) & set(d.get("D",{})) & set(d.get("A",{})))
        if len(rs) == len(d.get("C",{})) and rs:
            li = [math.log((d["C"][r][0]/d["B"][r][0])/(d["D"][r][0]/d["A"][r][0])) for r in rs]
            g, lo, hi = paired_ci(li)
            print(f"{fname.split('_')[0].replace('e.csv','')}/{launch} {phase:<5} k={k:<3} "
                  f"INT{gate}{'':<2} n={len(rs):<3} {g:7.4f} [{lo:.4f},{hi:.4f}]")
        print(f"    [sink/hits gate {gate}; max wall/CPU divergence {div*100:.1f}%]")
    print("\nVerdict inputs (geomean C/B):")
    for fname, launch, phase, k, name, g, lo, hi, p, div, gate in ratios_out:
        if name == "C/B":
            print(f"  {fname} launch{launch} {phase} k={k}: {g:.4f} [{lo:.4f},{hi:.4f}] p={p:.2e}")

if __name__ == "__main__":
    main()
