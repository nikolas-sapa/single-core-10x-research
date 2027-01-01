#!/usr/bin/env python3
# e_radix_analyze.py — E-RADIX analysis per the preregistered decision rule
# (phase7/raw/e_radix_prereg.md). Paired per-rep ratios vs STD (same rep
# index, same session), geomean ratio, 95% CI in log space (t-dist).
# Emits phase7/raw/e_radix_summary.csv
import csv, math, sys, os

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "..", "..", "phase7", "raw")

T_CRIT = {4: 2.776, 5: 2.571, 6: 2.447, 7: 2.365, 8: 2.306, 9: 2.262,
          10: 2.228, 11: 2.201, 12: 2.179}  # two-sided 95%

def load(path):
    rows = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            p = line.split(",")
            if p[0] == "r":
                rows.append({"rep": int(p[1]), "dist": int(p[2]), "N": int(p[3]),
                             "arm": p[4], "cpu": float(p[5]), "wall": float(p[6])})
    return rows

def analyze(rows, label, out):
    cells = {}
    for r in rows:
        cells.setdefault((r["dist"], r["N"], r["arm"]), {})[r["rep"]] = (r["cpu"], r["wall"])
    for (dist, n) in sorted({(d, n) for (d, n, a) in cells}):
        std = cells.get((dist, n, "STD"), {})
        reps = sorted(std.keys())
        for arm in ["LSD8", "LSD16", "MSD", "HYB"]:
            arm_c = cells.get((dist, n, arm), {})
            ratios = []
            for r in reps:
                if r in arm_c and r in std and arm_c[r][0] > 0:
                    ratios.append(std[r][0] / arm_c[r][0])   # speedup vs STD
            if not ratios:
                continue
            logs = [math.log(x) for x in ratios]
            m = sum(logs) / len(logs)
            geo = math.exp(m)
            if len(logs) > 1:
                var = sum((x - m) ** 2 for x in logs) / (len(logs) - 1)
                se = math.sqrt(var / len(logs))
                tc = T_CRIT.get(len(logs) - 1, 2.0)
                lo, hi = math.exp(m - tc * se), math.exp(m + tc * se)
            else:
                lo = hi = geo
            # also absolute ns/key medians for context
            med = lambda k: sorted(v[0] for v in cells[(dist, n, k)].values())[len(reps)//2]
            out.append([label, dist, n, arm, f"{geo:.3f}", f"{lo:.3f}", f"{hi:.3f}",
                        f"{med('STD'):.2f}", f"{med(arm):.2f}", len(ratios)])

def main():
    out = [["session", "dist", "N", "arm", "geo_speedup_vs_STD", "ci95_lo", "ci95_hi",
            "STD_ns_per_key_med", "arm_ns_per_key_med", "n_pairs"]]
    for sess, fn in [("A", "e_radix_runs_A.csv"), ("B", "e_radix_runs_B.csv")]:
        rows = load(os.path.join(RAW, fn))
        analyze(rows, sess, out)
    out_path = os.path.join(RAW, "e_radix_summary.csv")
    with open(out_path, "w", newline="") as f:
        csv.writer(f).writerows(out)
    # print primary cell + all cells readable
    for row in out[1:]:
        print(",".join(str(x) for x in row))
    print(f"\nwritten: {out_path}")

if __name__ == "__main__":
    main()
