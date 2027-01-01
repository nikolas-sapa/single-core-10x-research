#!/usr/bin/env python3
"""P7-C-R1 analyzer: paired per-rep ratios, geomean, 95% log-t CI (df=6),
medians, per arm/cache state, from p7cr1_runs_{32mb,dram}.csv.
Pairs (preregistered): E/A (radix-partition marginal on OA probe loop),
C/A (PH total), E/C (radix on deleted), E_ep/A (episode incl. part pass),
E_part cost as % of episode."""
import csv, math, sys

T6 = 2.447  # 95% t, df=6

def load(path):
    rows = {}
    with open(path) as f:
        for r in csv.DictReader(l for l in f if not l.startswith('#')):
            rows.setdefault((r['arm'], r['cache']), []).append(
                (int(r['rep']), float(r['cpu_ms']), float(r['wall_ms']), float(r['load1'])))
    return rows

def paired(a, b, cache, rows, field=1):
    """per-rep ratios a/b (higher=faster) by rep index, geomean + 95% log-t CI"""
    da = {x[0]: x[1] for x in rows[(a, cache)]}
    db = {x[0]: x[1] for x in rows[(b, cache)]}
    reps = sorted(set(da) & set(db))
    lr = [math.log(da[r] / db[r]) for r in reps]
    n = len(lr)
    m = sum(lr) / n
    sd = math.sqrt(sum((x - m) ** 2 for x in lr) / (n - 1))
    half = T6 * sd / math.sqrt(n)
    geo = math.exp(m)
    lo, hi = math.exp(m - half), math.exp(m + half)
    return geo, lo, hi, n, reps

def med(vals):
    v = sorted(vals); n = len(v)
    return v[n // 2] if n % 2 else (v[n//2-1] + v[n//2]) / 2

def report(path, tag):
    rows = load(path)
    print(f"\n===== {tag} =====")
    arms = sorted({a for a, c in rows})
    for cache in ('warm', 'cold'):
        print(f"\n-- {cache} (CPU ms medians; ns/probe) --")
        npb = {'32mb': 2**21, 'dram': 2**20}[tag]
        for a in arms:
            if a in ('E_episode', 'E_radix_ep'): continue
            v = [x[1] for x in sorted(rows[(a, cache)])]
            w = [x[2] for x in sorted(rows[(a, cache)])]
            print(f"  {a:16s} med {med(v):8.3f} ms  ({med(v)*1e6/npb:6.2f} ns/probe)  "
                  f"wall med {med(w):8.3f}  n={len(v)}")
        print(f"-- paired per-rep ratios (geomean [95% log-t CI], n) --")
        for a, b, label in [('E_radix_part_oa','A_oa_scalar','E/A radix-part marginal (probe loop only)'),
                            ('C_ph_direct','A_oa_scalar','C/A PH total'),
                            ('E_radix_part_oa','C_ph_direct','E/C radix on deleted'),
                            ('E_episode','A_oa_scalar','E_ep/A episode total (incl. part pass)')]:
            if (a, cache) not in rows or (b, cache) not in rows: continue
            g, lo, hi, n, _ = paired(a, b, cache, rows)
            print(f"  {label:46s} {g:6.3f} [{lo:.3f},{hi:.3f}] n={n}")
        # partition pass cost share
        if ('E_partpass', cache) in rows:
            pp = [x[1] for x in sorted(rows[('E_partpass', cache)])]
            ep = [x[1] for x in sorted(rows.get(('E_episode', cache), []))] or None
            pl = [x[1] for x in sorted(rows.get(('E_radix_ep', cache), []))]
            if ep:
                print(f"  partition pass: med {med(pp):.3f} ms = {100*med(pp)/med(ep):.1f}% of episode; "
                      f"episode med {med(ep):.3f} vs probe-loop {med(pl):.3f} ms")
            else:
                print(f"  partition pass: med {med(pp):.3f} ms (episode rows absent)")
    # wall/cpu divergence check
    for cache in ('warm','cold'):
        for a in arms:
            v = rows[(a, cache)]
            cm = med([x[1] for x in v]); wm = med([x[2] for x in v])
            if wm / cm > 1.10: print(f"  WARNING wall/cpu {a} {cache}: {wm/cm:.2f}")

if __name__ == '__main__':
    base = '/Users/nikolassapalidis/single-core-10x-research/phase7/raw/'
    report(base + 'p7cr1_runs_32mb.csv', '32mb')
    report(base + 'p7cr1_runs_dram.csv', 'dram')
