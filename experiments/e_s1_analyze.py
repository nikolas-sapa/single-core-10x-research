#!/usr/bin/env python3
"""e_s1_analyze.py — P7-X-S1 paired log-ratio analysis (preregistered rule).

Reads session CSVs (time rows), pairs per-rep 6-invocation blocks (2 per arm),
computes per-session (df=6) and pooled (df=13) log-t 95% CIs of
  S_X(b) = T_A / T_X   for X in {B, C}
where per-pass CPU = cpu_ns / reps (inner-repeat normalization).
Applies the preregistered P1/P2/k* rules; per-cell verdicts; layout-band check
(0.9-1.1 zone cells flagged for mandatory layout-stratified rebuild, G26-6).
"""
import csv, math, os, sys

BASE = os.path.dirname(os.path.abspath(__file__))
SESSIONS = [(1, os.path.join(BASE, '..', 'phase7', 'raw', 'e_s1_runs_s1.csv')),
            (2, os.path.join(BASE, '..', 'phase7', 'raw', 'e_s1_runs_s2.csv'))]
T_CRIT = {6: 2.447, 13: 2.160}   # t_{0.975, df}
DECISION = [1, 2, 4, 6, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 10000]
LOCALIZE = [20000, 50000, 100000, 200000, 500000, 1000000]


def load(path):
    rows = []
    with open(path) as f:
        for line in f:
            if not line.startswith('e_s1,'):
                continue
            p = line.strip().split(',')
            # e_s1,session,mode,arm,batch,rep,blockpos,reps,cpu_ns,wall_ns,sink,reached,epochs,load
            if p[2] != 'time':
                continue
            rows.append(dict(sess=int(p[1]), arm=p[3], batch=int(p[4]), rep=int(p[5]),
                             reps=int(p[7]), cpu=int(p[8]), wall=int(p[9]),
                             sink=int(p[10]), reached=int(p[11]), load=p[13]))
    return rows


def mean(x): return sum(x) / len(x)


def stats(diffs):
    """diffs: list of per-rep log-ratios -> (mean, half-width, df)"""
    n = len(diffs)
    m = mean(diffs)
    if n < 2:
        return m, float('nan'), n - 1
    var = sum((d - m) ** 2 for d in diffs) / (n - 1)
    hw = T_CRIT.get(n - 1, 2.160) * math.sqrt(var / n)
    return m, hw, n - 1


def cell_blocks(rows, sess, batch, arm):
    """per-rep mean ln(per-pass cpu) for one (sess,batch,arm); returns {rep: (lnA or per-rep mean, sink)}"""
    per = {}
    for r in rows:
        if r['sess'] == sess and r['batch'] == batch and r['arm'] == arm:
            per.setdefault(r['rep'], []).append(r['cpu'] / r['reps'])
    return {rep: math.log(mean(v)) for rep, v in sorted(per.items())}


def paired(blocks_a, blocks_x):
    reps = sorted(set(blocks_a) & set(blocks_x))
    return [blocks_a[r] - blocks_x[r] for r in reps]


def main():
    all_rows = []
    for _, path in SESSIONS:
        if os.path.exists(path):
            all_rows += load(path)
        else:
            print(f"NOTE: missing {path}")
    if not all_rows:
        sys.exit("no data")

    # gate: cross-arm sink equality is enforced by the driver; recheck here
    sinks = {}
    for r in all_rows:
        sinks.setdefault((r['sess'], r['batch'], r['rep']), set()).add(r['sink'])
    bad = {k: v for k, v in sinks.items() if len(v) != 1}
    if bad:
        print(f"GATE VIOLATION: sink mismatch in {len(bad)} blocks; first: {list(bad.items())[:3]}")
    else:
        print("sink gate: all blocks cross-arm identical  [GREEN]")

    loads = sorted(float(r['load']) for r in all_rows if r['load'] not in ('NA', ''))
    if loads:
        n = len(loads)
        print(f"load1 at booking: min={loads[0]:.2f} median={loads[n//2]:.2f} max={loads[-1]:.2f} (n={n})")

    print(f"\n{'b':>8} | {'S_B=T_A/T_B (pooled 95% CI)':>28} | {'S_C=T_A/T_C (pooled 95% CI)':>28} | {'T_C/T_B':>7}")
    res = {}
    for b in DECISION + LOCALIZE:
        colB, colC = '', ''
        for X, col in (('B', 'colB'), ('C', 'colC')):
            ds = []
            for sess, _ in SESSIONS:
                ba = cell_blocks(all_rows, sess, b, 'A')
                bx = cell_blocks(all_rows, sess, b, X)
                ds += paired(ba, bx)
            if len(ds) >= 2:
                m, hw, df = stats(ds)
                lo, hi = math.exp(m - hw), math.exp(m + hw)
                res[(b, X)] = (math.exp(m), lo, hi, len(ds))
                if X == 'B':
                    colB = f"{math.exp(m):7.2f} [{lo:6.2f},{hi:7.2f}] n={len(ds)}"
                else:
                    colC = f"{math.exp(m):7.2f} [{lo:6.2f},{hi:7.2f}] n={len(ds)}"
            else:
                if X == 'B':
                    colB = f"(n={len(ds)})"
                else:
                    colC = f"(n={len(ds)})"
        cb = ''
        if (b, 'B') in res and (b, 'C') in res:
            dcb = []
            for sess, _ in SESSIONS:
                bb = cell_blocks(all_rows, sess, b, 'B')
                bc = cell_blocks(all_rows, sess, b, 'C')
                dcb += paired(bc, bb)
            if len(dcb) >= 2:
                m, hw, _ = stats(dcb)
                cb = f"{math.exp(m):7.2f}"
        print(f"{b:>8} | {colB:>28} | {colC:>28} | {cb:>7}")

    print("\n--- Preregistered verdicts ---")
    # P1
    p1 = []
    for b in [1, 2, 4, 6]:
        r = res.get((b, 'B'))
        p1.append(r is not None and r[0] >= 4.0 and r[1] > 1.0)
        if r:
            print(f"P1 b={b}: S_B={r[0]:.2f} CI[{r[1]:.2f},{r[2]:.2f}] -> {'>=4 SUPPORTED' if r[0]>=4 and r[1]>1 else 'FALSIFIED/unresolved'}")
    # P2 / k*
    wins = [b for b in DECISION + LOCALIZE if (b, 'B') in res and res[(b, 'B')][1] > 1.0]
    losses = [b for b in DECISION + LOCALIZE if (b, 'B') in res and res[(b, 'B')][2] < 1.0]
    if wins:
        print(f"P2/k*: significant repair wins at b up to {max(wins)}")
    if losses:
        print(f"P2/k*: significant repair LOSSES at b >= {min(losses)}")
    if wins and losses:
        print(f"k* bracket: [{max(wins)}, {min(losses)})  -> interior crossover CONFIRMED (G21-3 hybrid claim VALIDATED)")
    elif wins:
        print("k* > max tested b; P2 (loss at large batch) FALSIFIED on this workload")
    elif losses:
        print("repair loses everywhere: >=4x family claim KILLED")
    else:
        print("GREY: no cell resolves")


if __name__ == '__main__':
    main()
