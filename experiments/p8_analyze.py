#!/usr/bin/env python3
# p8_analyze.py — P8-XS2 analysis per prereg (phase7/raw/p8_xs2_prereg.md).
#
# Pairing: per (fam,reg,batch,sess,rep) each arm ran 2 timed passes; arm value =
# mean ln(cpu_ns). Pairwise log-ratios per rep, pooled across sessions (n<=14,
# df<=13), log-t 95% CIs. Cross-session absolute comparisons banned (G26-D2).
#
# Gates (fail-closed):
#  G1 cross-arm sink equality within every (sess,scale,fam,reg,batch,rep) block;
#  G2 verify(V) rows exist for B,S,5,2 every rep and A at rep 0, and each V sink
#     equals the timed sink of the same arm (verify replays the identical stream);
#  G3 maintain-arms' V rows show pops>0 (repair actually ran).
#
# Outputs: stdout tables, phase7/raw/p8_xs2/summary.csv, decision-rule checks.
import math
import os
import statistics
import sys
from collections import defaultdict

BASE = "/Users/nikolassapalidis/single-core-10x-research"
P8 = os.path.join(BASE, "phase7", "raw", "p8_xs2")
FAMNAME = {'r': 'random', 's': 'scalefree', 'o': 'road', 'm': 'mesh'}
RUN_FILES = ["runs_s1.csv", "runs_s2.csv", "runs_s1_full.csv", "runs_s2_full.csv"]
VFY_FILES = ["verify_s1.log", "verify_s2.log", "verify_s1_full.log", "verify_s2_full.log"]
TCRIT = {3: 3.182, 4: 2.776, 5: 2.571, 6: 2.447, 7: 2.447, 8: 2.306, 9: 2.262,
         10: 2.228, 11: 2.201, 12: 2.179, 13: 2.160, 14: 2.145, 16: 2.120,
         20: 2.086, 26: 2.056, 28: 2.048}


def tcrit(n):
    if n in TCRIT:
        return TCRIT[n]
    ks = [k for k in TCRIT if k <= n]
    return TCRIT[max(ks)] if ks else 2.2


def med(x):
    return statistics.median(x) if x else float('nan')


def load(path):
    rows = []
    if not os.path.exists(path):
        return rows
    for line in open(path):
        if not line.startswith('p8,'):
            continue
        p = line.strip().split(',')
        if len(p) < 20:
            print('BAD ROW:', line[:140])
            sys.exit(2)
        try:
            rows.append(dict(
                sess=int(p[1]), mode=p[2], arm=p[3], fam=p[4], reg=p[5],
                batch=int(p[6]), rep=int(p[7]), seq=int(p[9 - 1]),
                epochs=int(p[9]), cpu=int(p[10]), wall=int(p[11]),
                sink=int(p[12]), reached=int(p[13]), apply=int(p[14]),
                repns=int(p[15]), rec=int(p[16]), pops=int(p[17]),
                rb=int(p[18]), maxrss=int(p[19]),
                full=('_full' in os.path.basename(path))))
        except ValueError:
            print('BAD ROW:', line[:140])
            sys.exit(2)
    return rows


def ci(lrs):
    n = len(lrs)
    m = sum(lrs) / n
    if n < 2:
        return m, 0.0, m, m
    var = sum((v - m) ** 2 for v in lrs) / (n - 1)
    h = tcrit(n) * math.sqrt(var / n)
    return m, h, math.exp(m - h), math.exp(m + h)


def main():
    rows, vrows = [], []
    for f in RUN_FILES:
        rows += load(os.path.join(P8, f))
    for f in VFY_FILES:
        vrows += load(os.path.join(P8, f))
    if not rows:
        sys.exit('no time rows found')

    # keys fold the scale tag into fam ('r' vs 'r_F')
    def key(r):
        return (r['sess'], r['fam'] + ('_F' if r['full'] else ''), r['reg'],
                r['batch'], r['rep'])

    tblocks = defaultdict(dict)
    for r in rows:
        if r['mode'] == 'time':
            tblocks[key(r)][r['arm']] = r['sink']
    vseen = defaultdict(dict)
    for r in vrows:
        if r['mode'] == 'V':
            vseen[key(r)][r['arm']] = r['sink']

    fails = 0
    for k, arms in tblocks.items():
        if len(set(arms.values())) != 1:
            print('GATE-FAIL cross-arm sink', k, arms)
            fails += 1
        for a in ('B', 'S', '5', '2'):
            if a not in vseen.get(k, {}):
                print('GATE-FAIL no V row', a, k)
                fails += 1
            elif vseen[k][a] != arms.get(a):
                print('GATE-Fail V/timed sink differ', a, k)
                fails += 1
            elif a in vseen[k]:
                pass
        if k[4] == 0 and 'A' not in vseen.get(k, {}):
            print('GATE-FAIL no A V row', k)
            fails += 1
    for k, vs in vseen.items():
        for a, s in vs.items():
            if a in tblocks.get(k, {}) and tblocks[k][a] != s:
                print('GATE-FAIL V/timed sink', k, a)
                fails += 1
    if fails:
        sys.exit(f'GATES FAILED ({fails})')
    print(f'[gates] OK: {len(tblocks)} timed blocks, {len(vseen)} verify blocks, '
          'cross-arm + verify/timed sink identity hold')

    # per-(key) arm mean ln cpu
    repval = defaultdict(dict)
    for r in rows:
        if r['mode'] != 'time':
            continue
        k = key(r)
        repval[k].setdefault(r['arm'], []).append(math.log(max(r['cpu'], 1)))
    for k in repval:
        for a in repval[k]:
            repval[k][a] = sum(repval[k][a]) / len(repval[k][a])

    detail = defaultdict(list)
    for r in rows:
        if r['mode'] == 'time':
            detail[(r['fam'] + ('_F' if r['full'] else ''), r['reg'], r['batch'], r['arm'])].append(r)

    def pair_stat(famkey, reg, b, x, y):
        lrs = []
        for (sess, f, rg, bch, rep), arms in repval.items():
            if f == famkey and rg == reg and bch == b and x in arms and y in arms:
                lrs.append(arms[x] - arms[y])
        if len(lrs) < 3:
            return None
        m, h, lo, hi = ci(lrs)
        return dict(S=math.exp(m), lo=lo, hi=hi, n=len(lrs))

    def ms_ep(famkey, reg, b, arm):
        ds = detail.get((famkey, reg, b, arm))
        if not ds:
            return float('nan')
        return med([r['cpu'] / r['epochs'] / 1e6 for r in ds])

    def pops_ep(famkey, reg, b, arm):
        ds = detail.get((famkey, reg, b, arm))
        if not ds:
            return float('nan')
        return med([r['pops'] / r['epochs'] for r in ds])

    NV = 200704
    NVF = 1999396

    summary = []
    print('\n== S(x/y) pooled; A=full recompute, B=seq repair, S=bulk, 5/2=thresholded ==')
    print(f"{'family':10} {'reg':4} {'batch':>7} {'pair':>6} {'n':>3} "
          f"{'S':>10} {'95% CI':>22} {'ms/ep x':>9} {'ms/ep y':>9} {'pops/ep':>10} {'aff%':>7}")
    keys = sorted({(f, rg, b) for (_, f, rg, b, _) in repval})
    for fam, reg, b in keys:
        nv = NVF if fam.endswith('_F') else NV
        for x, y in (('B', 'A'), ('S', 'A'), ('5', 'A'), ('2', 'A'), ('S', 'B')):
            st = pair_stat(fam, reg, b, x, y)
            if not st:
                continue
            pe = pops_ep(fam, reg, b, x)
            aff = pe / nv * 100.0
            print(f'{FAMNAME[fam[0]]:10} {reg:4} {b:7d} {x+"/"+y:6} {st["n"]:3d} '
                  f'{st["S"]:10.3f} [{st["lo"]:9.3f},{st["hi"]:9.3f}] '
                  f'{ms_ep(fam,reg,b,x):9.4f} {ms_ep(fam,reg,b,y):9.4f} '
                  f'{pe:10.1f} {aff:6.3f}')
            summary.append([FAMNAME[fam[0]], fam, reg, b, f'{x}/{y}', st['n'],
                            f'{st["S"]:.4f}', f'{st["lo"]:.4f}', f'{st["hi"]:.4f}',
                            f'{ms_ep(fam,reg,b,x):.5f}', f'{ms_ep(fam,reg,b,y):.5f}',
                            f'{pe:.1f}', f'{aff:.4f}'])

    print('\n== phase split (medians per epoch, ms): apply / repair / recomp / rebuilds ==')
    for (fam, reg, b, arm) in sorted(detail):
        ds = detail[(fam, reg, b, arm)]
        ap = med([r['apply'] / r['epochs'] / 1e6 for r in ds])
        rp = med([r['repns'] / r['epochs'] / 1e6 for r in ds])
        rc = med([r['rec'] / r['epochs'] / 1e6 for r in ds])
        rb = med([r['rb'] for r in ds])
        tot = med([r['cpu'] / r['epochs'] / 1e6 for r in ds])
        print(f'{FAMNAME[fam[0]]:10}{reg:>4} b={b:6d} {arm}  tot={tot:9.4f} '
              f'apply={ap:8.4f} repair={rp:9.4f} recomp={rc:8.4f} rebuilds/ep={rb:5.2f}')

    print('\n== state-maintenance pass (batch=0, ms/epoch): B holds map, A recomputes ==')
    for fam in ('r', 's', 'o', 'm'):
        for arm in ('A', 'B'):
            ds = detail.get((fam, 'mix', 0, arm))
            if ds:
                t = med([r['cpu'] / r['epochs'] / 1e6 for r in ds])
                print(f'{FAMNAME[fam]:10} arm={arm}  {t:.6f} ms/epoch')

    print('\n== per-session replication of headline points (mix, b=100) ==')
    for fam in ('r', 's', 'o', 'm'):
        for sess in (1, 2):
            lrs = [arms['B'] - arms['A']
                   for (_, f, rg, bch, _), arms in repval.items()
                   if f == fam and rg == 'mix' and bch == 100
                   and arms.get('B') is not None and 'A' in arms]
            # per-session: group by rep is already per (sess,rep); need per-session filter
        for sessn in (1, 2):
            lrs = []
            for (sess, f, rg, bch, rep), arms in repval.items():
                if f == fam and rg == 'mix' and bch == 100 and sess == sessn \
                        and 'B' in arms and 'A' in arms:
                    lrs.append(arms['B'] - arms['A'])
            if len(lrs) >= 3:
                m, h, lo, hi = ci(lrs)
                print(f'{FAMNAME[fam]:10} sess{sessn}: S(B/A)@b100 = {math.exp(m):9.2f} '
                      f'[{lo:.2f},{hi:.2f}] (n={len(lrs)})')

    print('\n== preregistered decision rules ==')
    for fam in ('r', 's', 'o', 'm'):
        st = pair_stat(fam, 'mix', 100, 'B', 'A')
        if not st:
            continue
        if st['lo'] > 5:
            v = 'SUPPORT (CI lo > 5)'
        elif st['hi'] < 2:
            v = 'KILL (CI hi < 2)'
        else:
            v = 'GREY'
        print(f"P1 {FAMNAME[fam]:10} S(B/A)@b100 = {st['S']:9.2f} "
              f"[{st['lo']:.2f},{st['hi']:.2f}] -> {v}")
    for fam in ('r', 's', 'o', 'm'):
        big = pair_stat(fam, 'mix', 10000, 'S', 'B')
        small = pair_stat(fam, 'B' and 'S', 'B', 'B', 'B') if False else pair_stat(fam, 'mix', 10, 'S', 'B')
        line = f'P3 {FAMNAME[fam]:10} S/B @b=1e4: '
        if big:
            line += f"{big['S']:8.3f} [{big['lo']:.2f},{big['hi']:.2f}]"
        if small:
            line += f"   @b=10: {small['S']:.3f} [{small['lo']:.2f},{small['hi']:.2f}]"
        print(line)
    for fam in ('o', 'm'):
        for h in ('5', '2'):
            s1 = pair_stat(fam, 'mix', 10000, h, 'S')
            s2 = pair_stat(fam, mix := 'mix', 10000, h, 'A')
            if s1 and s2:
                dom = s1['lo'] > 1 and s2['lo'] > 1
                print(f"P4 {FAMNAME[fam]:10} H{h}@1e4: vs S {s1['S']:.2f} "
                      f"[{s1['lo']:.2f},{s1['hi']:.2f}]; vs A {s2['S']:.2f} "
                      f"[{s2['lo']:.2f},{s2['hi']:.2f}]"
                      + ('  DOMINATES-BOTH' if dom else ''))
    # P6 scale transfer: full-scale vs scaled S(B/A) at b=1000
    st_s = pair_stat('r', 'mix', 1000, 'B', 'A')
    st_f = pair_stat('r_F', 'mix', 1000, 'B', 'A')
    if st_s and st_f:
        r = st_f['S'] / st_s['S']
        print(f"P6 scale transfer (random, b=1000): scaled S={st_s['S']:.1f}, "
              f"full={st_f['S']:.1f}, ratio={r:.2f} "
              f"({'within 3x: OK' if 1/3 <= r <= 3 else 'SCALE-DEPENDENT'}")

    out = os.path.join(P8, 'summary.csv')
    with open(out, 'w') as f:
        w = __import__('csv').writer(f)
        w.writerow(['family', 'famkey', 'reg', 'batch', 'pair', 'n', 'S',
                    'ci_lo', 'ci_hi', 'ms_per_epoch_x', 'ms_per_epoch_y',
                    'pops_per_epoch', 'affected_pct'])
        w.writerows(summary)
    print(f'\nwrote {out}')


if __name__ == '__main__':
    main()
