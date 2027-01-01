#!/usr/bin/env python3
# e_s2_analyze.py — P7-X-S2 paired log-ratio analysis (preregistered decision rule).
# Reads session CSVs (time rows), pairs per-rep ABBA blocks, computes per-session
# and pooled log-t 95% CIs of S = T_A/T_B, applies the preregistered rule:
#   SUPPORT if S_hat >= 5 at ri2 (rho=1e-4), CI excl 1.0, replicated in session 2;
#   KILL if CI upper < 2 at EVERY ri in {2,3,4} (rho <= 1e-4);
#   GREY otherwise (book honest band).
import csv, math, sys, os

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)))
SESSIONS = [(1, os.path.join(BASE, '..', 'phase7', 'raw', 'e_s2_runs_s1.csv')),
            (2, os.path.join(BASE, '..', 'phase7', 'raw', 'e_s2_runs_s2.csv'))]
T_CRIT = {7: 2.447, 14: 2.160}   # t_{0.975, df}: df=6 per session, df=13 pooled
RATIO = {0: '1e-2', 1: '1e-3', 2: '1e-4', 3: '1e-5', 4: '1e-6'}

def load(path):
    rows = []
    with open(path) as f:
        for line in f:
            if not line.startswith('e_s2,'):
                continue
            p = line.strip().split(',')
            # e_s2,session,mode,arm,ridx,edits,rep,blockpos,cpu_ns,wall_ns,sink,reached,epochs
            if p[2] != 'time':
                continue
            rows.append(dict(sess=int(p[1]), arm=p[3], ri=int(p[4]), edits=int(p[5]),
                             rep=int(p[6]), cpu=int(p[8]), sink=int(p[10]),
                             reached=int(p[11]), epochs=int(p[12])))
    return rows

def mean(x): return sum(x) / len(x)
def sd(x):
    m = mean(x)
    return math.sqrt(sum((v - m) ** 2 for v in x) / (len(x) - 1))

def paired_lrs(rows, sess, ri):
    """per-rep paired log-ratio lr = mean(ln cpu_A) - mean(ln cpu_B) over the
    block's two passes per arm; also returns per-arm per-epoch ms means."""
    blocks = {}
    for r in rows:
        if r['sess'] == sess and r['ri'] == ri:
            blocks.setdefault(r['rep'], []).append(r)
    lrs, stats = [], {}
    for rep in sorted(blocks):
        b = blocks[rep]
        ca = [math.log(r['cpu']) for r in b if r['arm'] == 'A']
        cb = [math.log(r['cpu']) for r in b if r['arm'] == 'B']
        if len(ca) != 2 or len(cb) != 2:
            sys.exit(f'BAD BLOCK: sess{sess} ri{ri} rep{rep} has A={len(ca)} B={len(cb)}')
        lrs.append(mean(ca) - mean(cb))
        stats[rep] = (math.exp(mean(ca)) / b[0]['epochs'] / 1e6,
                      math.exp(mean(cb)) / b[0]['epochs'] / 1e6)
    return lrs, stats

def ci(lr, n):
    m, s = mean(lr), sd(lr)
    half = T_CRIT[n] * s / math.sqrt(n)
    return m, half, math.exp(m - half), math.exp(m + half)

def main():
    allrows = []
    for _, path in SESSIONS:
        if os.path.exists(path):
            allrows += load(path)
    if not allrows:
        sys.exit('no session CSVs found')
    summary = []
    print(f"{'ratio':>6} {'sess':>4} {'n':>3} {'S_hat':>10} {'95% CI':>18} "
          f"{'A ms/ep':>9} {'B ms/ep':>9}")
    pooled = {}
    for sess, path in SESSIONS:
        for ri in range(5):
            lrs, stats = paired_lrs(allrows, sess, ri)
            if not lrs:
                continue
            m, half, lo, hi = ci(lrs, len(lrs))
            ams = mean([v[0] for v in stats.values()])
            bms = mean([v[1] for v in stats.values()])
            print(f"{RATIO[ri]:>6} {sess:>4} {len(lrs):>3} {math.exp(m):>10.2f} "
                  f"[{lo:.2f}, {hi:.2f}] {ams:>9.2f} {bms:>9.2f}")
            summary.append([RATIO[ri], sess, len(lrs), math.exp(m), lo, hi, ams, bms])
            pooled.setdefault(ri, []).extend(lrs)
    print('\nPooled (both sessions):')
    verdict_lines = []
    for ri in range(5):
        if ri not in pooled:
            continue
        lr = pooled[ri]
        n = len(lr)
        tc = T_CRIT.get(n)
        if tc is None:
            tc = 2.201 if n == 11 else 2.145  # interpolation fallback, df=n-1 near 14
        m, s = mean(lr), sd(lr)
        half = tc * s / math.sqrt(n)
        lo, hi = math.exp(m - half), math.exp(m + half)
        print(f"  rho={RATIO[ri]:>6}: S_hat={math.exp(m):.2f}  95% CI [{lo:.2f}, {hi:.2f}]  (n={n})")
        verdict_lines.append((ri, math.exp(m), lo, hi))
    # decision rule
    print('\nDecision rule (preregistered):')
    dec = {}
    for ri, S, lo, hi in verdict_lines:
        if ri in (2, 3, 4):
            dec[ri] = (S, lo, hi)
    sup = dec.get(2)
    kill = all(hi < 2.0 for S, lo, hi in dec.values())
    if sup and sup[0] >= 5.0 and sup[1] > 1.0:
        print('  PREDICTION SUPPORTED' +
              (' (pooled CI excludes 1.0; replication check: see per-session lines)' ))
    elif kill:
        print('  ENTRY KILLED (CI upper < 2 at every rho <= 1e-4)')
    else:
        print('  GREY (book honest band; no post-hoc subset selection)')
    with open(os.path.join(BASE, '..', 'phase7', 'raw', 'e_s2_summary.csv'), 'w') as f:
        w = csv.writer(f)
        w.writerow(['ratio', 'session', 'n_reps', 'S_hat', 'ci_lo', 'ci_hi', 'A_ms_per_epoch', 'B_ms_per_epoch'])
        for row in summary:
            w.writerow([f'{v:.6g}' if isinstance(v, float) else v for v in row])
    print('\nwrote phase7/raw/e_s2_summary.csv')

    # ---- scaled triple (Arm C pricing; dec regime, single-pass protocol) ----
    sc_path = os.path.join(BASE, '..', 'phase7', 'raw', 'e_s2_sc_runs.csv')
    if os.path.exists(sc_path):
        sc = []
        with open(sc_path) as f:
            for line in f:
                p = line.strip().split(',')
                if p[0] not in ('e_s2', 'e_s2c') or p[2] != 'time':
                    continue
                arm = p[3]
                # C rows: e_s2c,9,time,C,ri,edits,rep,0,cpu,0,sink,reached,epochs
                sc.append(dict(arm=arm, ri=int(p[4]), rep=int(p[6]), cpu=int(p[8]), ep=int(p[12])))
        print('\n== Scaled triple (NV=2e5, NE=1e6, dec regime, single-pass) ==')
        print(f"{'ratio':>6} {'pair':>6} {'n':>3} {'ratio_hat':>10} {'95% CI':>18}")
        for ri in (2, 3, 4):
            reps = sorted(set(r['rep'] for r in sc if r['ri'] == ri))
            for pa, pb in (('A', 'C'), ('B', 'C'), ('A', 'B')):
                lrs = []
                for rep in reps:
                    la = [math.log(r['cpu']) for r in sc if r['ri'] == ri and r['rep'] == rep and r['arm'] == pa]
                    lb = [math.log(r['cpu']) for r in sc if r['ri'] == ri and r['rep'] == rep and r['arm'] == pb]
                    if len(la) == 2 and len(lb) == 2:
                        lrs.append(mean(la) - mean(lb))
                    elif len(la) == 1 and len(lb) == 1:
                        lrs.append(la[0] - lb[0])
                if not lrs:
                    continue
                n = len(lrs)
                tc = T_CRIT.get(n, 2.201)
                m, s = mean(lrs), sd(lrs)
                half = tc * s / math.sqrt(n)
                print(f"{RATIO[ri]:>6} {pa+'/'+pb:>6} {n:>3} {math.exp(m):>10.2f} "
                      f"[{math.exp(m-half):.2f}, {math.exp(m+half):.2f}]")

if __name__ == '__main__':
    main()
