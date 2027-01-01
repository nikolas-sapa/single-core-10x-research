#!/usr/bin/env python3
"""law2x_analyze.py — Welch analysis for e-law2x (pure stdlib)."""
import csv, math, os
from collections import defaultdict

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TRACE = os.path.join(REPO, "phase5", "raw", "e_law2x_trace.csv")

data = defaultdict(lambda: defaultdict(list))   # kernel-class -> (k, arm) -> [(sweep, cpu, wall)]
with open(TRACE) as f:
    for row in csv.DictReader(f):
        k = int(row["k"]); arm = row["arm"]; sweep = int(row["sweep"])
        cpu = float(row["ns_hop_cpu"]); wall = float(row["ns_hop_wall"])
        assert row["sink_ok"] == "1"
        klass = "fused" if arm in ("off", "on") else ("twoloop" if arm.startswith("t-") else "fused1w")
        data[klass][(k, arm)].append((sweep, cpu, wall))

def median(v):
    s = sorted(v); n = len(s)
    return s[n // 2] if n % 2 else 0.5 * (s[n // 2 - 1] + s[n // 2])

def iqr(v):
    s = sorted(v); n = len(s)
    lo = s[int(0.25 * (n - 1))]; hi = s[int(0.75 * (n - 1))]
    return hi - lo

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
        d = 1.0 + aa * d
        if abs(d) < FPMIN: d = FPMIN
        c = 1.0 + aa / c
        if abs(c) < FPMIN: c = FPMIN
        d = 1.0 / d; de = d * c; h *= de
        if abs(de - 1.0) < EPS: break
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
    """two-sided p for mean(a) != mean(b)"""
    n1, n2 = len(a), len(b)
    m1, m2 = sum(a) / n1, sum(b) / n2
    v1 = sum((x - m1) ** 2 for x in a) / (n1 - 1)
    v2 = sum((x - m2) ** 2 for x in b) / (n2 - 1)
    se2 = v1 / n1 + v2 / n2
    t = (m1 - m2) / math.sqrt(se2)
    df = se2 ** 2 / ((v1 / n1) ** 2 / (n1 - 1) + (v2 / n2) ** 2 / (n2 - 1))
    p = betainc(df / 2, 0.5, df / (df + t * t))
    return m1, m2, t, df, p

def stats_cell(pairs):
    cpus = [p[1] for p in pairs]; walls = [p[2] for p in pairs]
    return dict(n=len(pairs), med=median(cpus), mean=sum(cpus) / len(cpus),
                iqr=iqr(cpus), mn=min(cpus), mx=max(cpus),
                wmed=median(walls), wsweeps=sorted(set(p[0] for p in pairs)))

KS = [1, 4, 8, 16, 32]
dep_base = stats_cell(data["fused"][(1, "off")])["med"]   # dependent baseline, warm
dep_wall = stats_cell(data["fused"][(1, "off")])["wmed"]

print("=== dependent baseline (k=1, pf off, fused): med %.2f ns/hop (cpu), %.2f (wall), n=%d" %
      (dep_base, dep_wall, stats_cell(data["fused"][(1, "off")])["n"]))

summary_rows = []
for klass in ["fused", "twoloop", "fused1w"]:
    print("\n=== kernel class: %s ===" % klass)
    for k in KS:
        ca = data[klass].get((k, "off")) or data[klass].get((k, "t-off")) or data[klass].get((k, "f1-off"))
        cb = data[klass].get((k, "on")) or data[klass].get((k, "t-on"))
        if not ca: continue
        sa = stats_cell(ca)
        if not cb:
            print("k=%-3d f1-OFF n=%d med=%7.2f IQR=%5.2f  (diagnostic: no ON pair)" %
                  (k, sa["n"], sa["med"], sa["iqr"]))
            summary_rows.append([klass, k, sa["med"], "", "", "", "", "", sa["iqr"], ""])
            continue
        sb = stats_cell(cb)
        m1, m2, t, df, p = welch([x[1] for x in ca], [x[1] for x in cb])
        speedup = sa["med"] / sb["med"]
        infl_off = dep_base / sa["med"]; infl_on = dep_base / sb["med"]
        infl_on175 = 175.0 / sb["med"]
        s1a = median([x[1] for x in ca if x[0] == min(y[0] for y in ca)])
        s2a = median([x[1] for x in ca if x[0] == max(y[0] for y in ca)])
        s1b = median([x[1] for x in cb if x[0] == min(y[0] for y in cb)])
        s2b = median([x[1] for x in cb if x[0] == max(y[0] for y in cb)])
        print("k=%-3d OFF n=%d med=%7.2f [sw %7.2f|%7.2f] IQR=%5.2f | ON n=%d med=%7.2f [sw %7.2f|%7.2f] IQR=%5.2f | "
              "speedup=%.3fx  Welch t=%6.2f df=%5.1f p=%.2e  infl(base-rel) %.1f->%.1f  infl(on,175ns) %.1f" %
              (k, sa["n"], sa["med"], s1a, s2a, sa["iqr"], sb["n"], sb["med"], s1b, s2b, sb["iqr"],
               speedup, t, df, p, infl_off, infl_on, infl_on175))
        summary_rows.append([klass, k, sa["med"], sb["med"], speedup, t, df, "%.3g" % p,
                             sa["iqr"], sb["iqr"]])

# wall-vs-cpu divergence (confound check)
print("\n=== wall/cpu divergence per cell (worst cases) ===")
allcells = []
for klass, cells in data.items():
    for (k, arm), pairs in cells.items():
        cm, wm = median([p[1] for p in pairs]), median([p[2] for p in pairs])
        allcells.append((abs(wm - cm) / cm, klass, k, arm, cm, wm))
for d, klass, k, arm, cm, wm in sorted(allcells, reverse=True)[:6]:
    print("%-8s k=%-3d %-7s cpu_med=%7.2f wall_med=%7.2f  wall/cpu=%+.1f%%" % (klass, k, arm, cm, wm, 100 * (wm - cm) / cm))

with open(os.path.join(REPO, "phase5", "raw", "e_law2x_summary.csv"), "w") as f:
    f.write("kernel_class,k,med_off_ns_hop,med_on_ns_hop,speedup_off_over_on,welch_t,welch_df,p_value,iqr_off,iqr_on\n")
    for r in summary_rows:
        f.write(",".join(str(x) for x in r) + "\n")
print("\nwrote phase5/raw/e_law2x_summary.csv")
