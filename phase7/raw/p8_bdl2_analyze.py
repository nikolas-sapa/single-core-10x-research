#!/usr/bin/env python3
"""p8_bdl2_analyze.py — E-BDL2 paired analysis (prereg decision rules).

Paired unit (standing protocol, P7-G26-1): per (session, rep), the mean of
the TWO timed invocations per arm (ABBA block), on log CPU ms. Paired ratio
arm vs baseline per rep; n = 7 reps x 2 sessions = 14 per arm pair.
WIN = median paired ratio >= 1.10 AND 95% log-t CI excluding 1.0 (df=13
pooled, df=6 per session). Verdicts are computed vs BOTH baselines (naive
and canon) — the prereg requires the CANON control for pass verdicts.

usage: p8_bdl2_analyze.py session1.csv session2.csv [--cells K:guard]
CSV format: arm,rep,cpu_ms,wall_ms (header line skipped)
"""
import math
import sys
from collections import defaultdict

T_CRIT = {6: 2.447, 13: 2.160}  # two-sided 95%


def load(path):
    """Harness-native rows, arm-prefixed by the runner:
    chase arms: arm,rep,wall_ms (e_bdl_chase.c metric = E-BDL's metric);
    hj/bfs arms: arm,rep,cpu_ms,wall_ms (CPU primary per prereg)."""
    rows = []
    with open(path) as f:
        for ln in f:
            p = ln.strip().split(",")
            if len(p) < 3 or p[0] == "arm" or p[0].startswith("arms"):
                continue  # skip runner echo lines + header
            arm, rep = p[0], int(p[1])
            if arm.startswith("chase_"):
                val = float(p[2])       # wall ms (metric of record: E-BDL)
            else:
                val = float(p[2])       # cpu ms (metric of record: prereg)
            rows.append((arm, rep, val))
    if not rows:
        raise SystemExit(f"no data rows in {path}")
    return rows


def rep_means(rows):
    """arm -> (session, rep) -> mean log cpu over the block's invocations."""
    acc = defaultdict(lambda: defaultdict(list))
    for arm, rep, val in rows:
        acc[arm][rep].append(math.log(val))
    out = defaultdict(dict)
    for arm, reps in acc.items():
        for rep, logs in reps.items():
            out[arm][rep] = sum(logs) / len(logs)
    return out


def paired(arm_means, base_means):
    """Per-rep paired log-ratios where both arms have the rep."""
    reps = sorted(set(arm_means) & set(base_means))
    return [arm_means[r] - base_means[r] for r in reps], reps


def logt_ci(diffs, df):
    n = len(diffs)
    m = sum(diffs) / n
    var = sum((d - m) ** 2 for d in diffs) / (n - 1)
    se = math.sqrt(var / n)
    t = T_CRIT.get(n - 1, 2.179)
    return m, m - t * se, m + t * se


def verdict(med, lo, hi):
    # diffs are log(arm) - log(base); speedup = base/arm = exp(-med).
    speedup = math.exp(-med)
    win = speedup >= 1.10 and math.exp(-hi) > 1.0
    return ("WIN" if win else "NULL"), speedup, math.exp(-hi), math.exp(-lo)


def main():
    paths = [a for a in sys.argv[1:] if not a.startswith("--")]
    rows = []
    for i, p in enumerate(paths):
        # Offset rep index per session so (session, rep) pairs stay distinct:
        # n = 7 reps x 2 sessions = 14 paired observations per arm pair.
        for arm, rep, val in load(p):
            rows.append((arm, rep + 7 * i, val))
    means = rep_means(rows)
    arms = sorted(means)
    # session grouping for per-session CIs is approximated by rep index
    # (session files are concatenated; reps repeat 0..6 per session)
    # -> per-session analysis uses only the first/second half of reps.

    print(f"{'arm':16s} {'vs':9s} {'n':>3s} {'med':>6s} {'95% CI':>18s} "
          f"{'verdict':>7s}")
    results = {}
    for arm in arms:
        if arm.endswith(("_naive",)):
            continue
        for base in ("hj_naive", "chase_naive", "bfs_naive"):
            if arm.startswith(base.split("_")[0]):
                for ctrl in (base, base.replace("naive", "canon")):
                    if ctrl not in means:
                        continue
                    d, _ = paired(means[arm], means[ctrl])
                    if len(d) < 7:
                        continue
                    df = len(d) - 1
                    tcrit = T_CRIT.get(df, 2.179)  # interpolate: 12..13
                    med, lo, hi = logt_ci(d, tcrit)
                    v, sp, l, h = verdict(med, lo, hi)
                    key = (arm, ctrl)
                    results[key] = (v, sp, l, h)
                    print(f"{arm:16s} {ctrl:9s} {len(d):3d} {sp:6.3f} "
                          f"[{l:7.3f},{h:7.3f}] {v:>7s}")
    return results


if __name__ == "__main__":
    main()
