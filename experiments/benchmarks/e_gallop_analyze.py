#!/usr/bin/env python3
# e_gallop_analyze.py — E-GALLOP verdict computation (decision rule is in
# phase7/raw/e_gallop_prereg.md, written before measurement).
import csv, math, sys
from statistics import median, mean, stdev

RAW = "/Users/nikolassapalidis/single-core-10x-research/phase7/raw"
SESS = ["A2", "B2"]
T975_6 = 2.447  # t, df=6

def load():
    d = {}  # (sess, cfg, arm) -> [cpu_ns per rep]
    for s in SESS:
        with open(f"{RAW}/e_gallop_s{s}.csv") as f:
            for row in csv.DictReader(f):
                if row["session"] != s: continue
                d.setdefault((s, row["config"], row["arm"]), []).append(float(row["cpu_ns"]))
    return d

def geo_ratio_ci(paired):  # paired = list of (arm_ns, base_ns)
    logs = [math.log(a / b) for a, b in paired]
    m = mean(logs); sd = stdev(logs) if len(logs) > 1 else 0.0
    half = T975_6 * sd / math.sqrt(len(logs))
    return math.exp(m), math.exp(m - half), math.exp(m + half)

def summarize(d):
    cfgs = sorted({k[1] for k in d})
    arms = sorted({k[2] for k in d})
    rows = []
    for cfg in cfgs:
        is_merge = cfg.startswith("m_")
        base_cands = ["stdlib", "trim_bin", "lin_ctrl"] if is_merge else ["stdlib", "binsearch", "lin_ctrl"]
        per_arm = {}
        for arm in arms:
            key = (SESS[0], cfg, arm)
            if key in d:
                per_arm[arm] = median(d[key])
        base_best = min(base_cands, key=lambda a: per_arm.get(a, 1e18))
        res = {"cfg": cfg, "med": per_arm, "base_best": base_best}
        for s in SESS:
            for arm in ("gallop", "gallop_hyb", "binsearch", "trim_bin"):
                if (s, cfg, arm) in d and (s, cfg, base_best) in d:
                    paired = list(zip(d[(s, cfg, arm)], d[(s, cfg, base_best)]))
                    r, lo, hi = geo_ratio_ci(paired)
                    res[f"{arm}@{s}"] = (r, lo, hi)
        # like-for-like: gallop vs lin_ctrl specifically
        if "lin_ctrl" in per_arm:
            for s in SESS:
                for arm in ("gallop", "gallop_hyb"):
                    if (s, cfg, arm) in d:
                        paired = list(zip(d[(s, cfg, arm)], d[(s, cfg, "lin_ctrl")]))
                        r, lo, hi = geo_ratio_ci(paired)
                        res[f"{arm}vsCTRL@{s}"] = (r, lo, hi)
        rows.append(res)
    return rows

def main():
    d = load()
    rows = summarize(d)
    print("=== LIKE-FOR-LIKE: gallop / gallop_hyb vs lin_ctrl (ratio, 95% log-t CI) ===")
    print(f"{'config':<18}" + "".join(f"{c:<26}" for c in
          ("gallop sA2", "gallop sB2", "gallop_hyb sA2", "gallop_hyb sB2")))
    for r in rows:
        line = f"{r['cfg']:<18}"
        for a in ("gallop", "gallop_hyb"):
            for s in ("A2", "B2"):
                v = r.get(f"{a}vsCTRL@{s}")
                line += f"{v[0]:.2f} [{v[1]:.2f},{v[2]:.2f}]   " if v else f"{'—':<26}"
        print(line)
    print("\n=== vs BEST stdlib-family baseline ===")
    print(f"{'config':<18}{'base':<10}" +
          "".join(f"{a+' s'+s:<22}" for a in ("gallop", "gallop_hyb") for s in ("A2", "B2")))
    for r in rows:
        line = f"{r['cfg']:<18}{r['base_best']:<10}"
        for a in ("gallop", "gallop_hyb"):
            for s in ("A2", "B2"):
                v = r.get(f"{a}@{s}")
                line += f"{v[0]:.2f} [{v[1]:.2f},{v[2]:.2f}]   " if v else f"{'—':<22}"
        print(line)
    print("\nMedian CPU ms per config/arm (session A2):")
    for r in rows:
        meds = "  ".join(f"{a}={r['med'][a]/1e6:.2f}" for a in sorted(r["med"]))
        print(f"  {r['cfg']:<20} {meds}")

if __name__ == "__main__":
    main()
