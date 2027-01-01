#!/usr/bin/env python3
# e_tinylfu_analyze.py — paired per-rep log-ratio geomeans + 95% log-t CIs
# for P7-X-TINYLFU (prereg: phase7/raw/e_tinylfu_prereg.md)
import csv, math, sys

def load(path):
    rows = []
    with open(path) as f:
        for r in csv.reader(f):
            if r[0].startswith('#') or r[0] == 'tag': continue
            rows.append(dict(tag=r[0], seed=int(r[1]), C=int(r[2]), mode=r[3],
                             arm=r[4], phase=r[5], rep=int(r[6]),
                             cpu=float(r[7]), wall=float(r[8]),
                             hits=int(r[9]), misses=int(r[10]), load=float(r[11])))
    return rows

rows = load(sys.argv[1]) + load(sys.argv[2])

def t95(n):  # two-sided 95% t critical values (small n table)
    return {5:2.571,6:2.447,7:2.365,8:2.306,9:2.262,10:2.228,11:2.201,12:2.179}.get(n, 1.96)

def analyze(session, rows, phase):
    print(f"\n=== session {session} / phase {phase} (CPU-time primary; paired per-rep A/arm) ===")
    cells = {}
    for r in rows:
        if r['phase'] != phase: continue
        cells.setdefault((r['mode'], r['C']), {}).setdefault(r['arm'], {})[r['rep']] = r
    for (mode, C) in sorted(cells):
        d = cells[(mode, C)]
        repsA = d['A_admit_all']
        nA = len(repsA)
        # hit rates (mean over reps)
        hr = {a: sum(x['hits'] for x in d[a].values())/sum(x['hits']+x['misses'] for x in d[a].values()) for a in d}
        # per-arm absolute ns/probe (median)
        med = {a: sorted(x['cpu']*1e6/4194304 for x in d[a].values())[len(d[a])//2] for a in d}
        print(f"\n-- mode={mode} C={C} ({C//32768}x hot set; n={nA} reps) --")
        print(f"   median ns/probe: " + "  ".join(f"{a}={med[a]:.1f}" for a in ['A_admit_all','B1_tinylfu_access','B2_tinylfu_admit','C_cf_doorkeeper']))
        print(f"   hit rates:       " + "  ".join(f"{a}={hr[a]*100:.1f}%" for a in ['A_admit_all','B1_tinylfu_access','B2_tinylfu_admit','C_cf_doorkeeper']))
        hA = hr['A_admit_all']
        for a in ['B1_tinylfu_access','B2_tinylfu_admit','C_cf_doorkeeper']:
            ratios = []
            for rep, x in d[a].items():
                if rep in repsA:
                    ratios.append(repsA[rep]['cpu'] / x['cpu'])
            n = len(ratios)
            lg = sum(math.log(x) for x in ratios)
            m = lg / n
            sd = math.sqrt(sum((math.log(x)-m)**2 for x in ratios) / (n-1)) if n > 1 else 0
            se = sd / math.sqrt(n)
            tc = t95(n)
            g = math.exp(m); lo = math.exp(m - tc*se); hi = math.exp(m + tc*se)
            # structural cap: miss-fraction ratio (R->infty limit)
            smax = (1-hA) / (1-hr[a])
            sig = "CI>1" if lo > 1 else ("CI~1 (straddles)" if hi > 1 else "CI<1")
            print(f"   {a:20s} speedup {g:.3f} [{lo:.3f},{hi:.3f}]  {sig}  S_max(missfrac cap)={smax:.3f}")

for session in ['s1','s2']:
    analyze(session, [r for r in rows if r['tag']==session], 'cold')
for session in ['s1','s2']:
    analyze(session, [r for r in rows if r['tag']==session], 'warm')
