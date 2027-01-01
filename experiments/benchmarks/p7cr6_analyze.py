#!/usr/bin/env python3
# P7-C-R6 analysis: regime-router grid falsifier.
# Reads phase7/raw/p7cr6_runs.csv (timed reps) + p7cr6_features.csv (features,
# routed arm, feature cost). Computes, per prereg p7cr6_prereg.md §6-§7:
#   - per-cell arm medians (CPU ms, primary metric d8-os5), oracle, DEFAULT (LS),
#     SBS-global (best single arm per workload), router (prereg table)
#   - router value vs DEFAULT and vs SBS-global, per workload (sum-of-medians)
#   - gap closed (SBS-oracle) per cell and aggregate
#   - misselection penalties; K4 cliff guard (router/oracle <= 1.25)
#   - K1 overhead (feature_us vs smallest arm median), K2, K3 kill conditions
#   - predicate separation (f2 vs D label, f3 vs R label)
# No cross-workload multiplication anywhere (iron rule): every band is
# per-workload; the only cross-workload quantity is the count of cells.
import csv, sys, math, json
from statistics import median

RUNS = sys.argv[1] if len(sys.argv) > 1 else '../../phase7/raw/p7cr6_runs.csv'
FEAT = sys.argv[2] if len(sys.argv) > 2 else '../../phase7/raw/p7cr6_features.csv'

def key(w,F,D,R): return (w,F,D,R)

# ---- load runs ----
times = {}   # key -> arm -> [cpu_ms]
load = []
with open(RUNS) as f:
    for row in csv.DictReader(f):
        k = key(row['workload'], row['F'], int(row['D']), int(row['R']))
        times.setdefault(k, {}).setdefault(row['arm'], []).append(float(row['cpu_ms']))
        load.append(float(row['load1']))

# ---- load features ----
feat = {}
with open(FEAT) as f:
    for row in csv.DictReader(f):
        k = key(row['workload'], row['F'], int(row['D']), int(row['R']))
        feat[k] = row

def med(v): return median(v)

cells = sorted(times.keys())
print(f"cells={len(cells)} reps/cell={min(len(v) for a in times.values() for v in a.values())} max load1={max(load):.2f}")

# ---- per-cell table ----
rows = []
for k in cells:
    arms = {a: med(v) for a, v in times[k].items()}
    ft = feat[k]
    routed = ft['routed_arm']
    assert routed in arms, f"routed arm {routed} missing in {k}"
    oracle_arm = min(arms, key=arms.get)
    rows.append({
        'w': k[0], 'F': k[1], 'D': k[2], 'R': k[3],
        'arms': arms, 'oracle_arm': oracle_arm, 'oracle': arms[oracle_arm],
        'routed': routed, 'rtr': arms[routed],
        'f2': float(ft['f2_hops']), 'f3': int(ft['f3_dense']),
        'feat_us': float(ft['feature_us']), 'f1b': float(ft['f1_bytes']),
    })

# ---- SBS-global per workload ----
sbs = {}
for k in cells:
    w = k[0]
    for a, m in ((a, med(v)) for a, v in times[k].items()):
        sbs.setdefault(w, {}).setdefault(a, 0.0)
        sbs[w][a] += m
sbs_arm = {w: min(d, key=d.get) for w, d in sbs.items()}
print("\nSBS-global (best single arm, sum of cell medians, CPU ms):")
for w, d in sbs.items():
    print(f"  {w}: " + ", ".join(f"{a}={m:.0f}" for a, m in sorted(d.items(), key=lambda x: x[1])))

# ---- per-workload aggregates ----
print("\n=== per-workload router value (sum of cell medians, CPU ms) ===")
summary = {}
for w in sorted(set(k[0] for k in cells)):
    cs = [r for r in rows if r['w'] == w]
    tot = lambda sel: sum(sel(r) for r in cs)
    t_oracle = tot(lambda r: r['oracle'])
    # SBS semantics: ship the best single arm where it exists; where that arm is
    # structurally N/A (DEL in sparse cells), a static deploy falls back to DEFAULT
    t_sbs    = sum(r['arms'][sbs_arm[w]] if sbs_arm[w] in r['arms'] else r['arms']['LS'] for r in cs)
    t_def    = tot(lambda r: r['arms'].get('LS', float('nan'))) if all('LS' in r['arms'] for r in cs) else None
    t_rtr    = tot(lambda r: r['rtr'])
    t_rtr_c  = t_rtr + sum(r['feat_us']/1000.0 for r in cs)   # + feature cost (ms)
    val_def  = t_def / t_rtr_c if t_def else None
    val_sbs  = t_sbs / t_rtr_c
    gaps = [ (r['arms'][sbs_arm[w]] if sbs_arm[w] in r['arms'] else r['arms']['LS']) - r['rtr'] for r in cs ]
    denom = [ (r['arms'][sbs_arm[w]] if sbs_arm[w] in r['arms'] else r['arms']['LS']) - r['oracle'] for r in cs ]
    gaps = [ g/d for g, d in zip(gaps, denom) if d > 0 ]
    mis = [r['rtr']/r['oracle'] for r in cs]
    summary[w] = dict(
        oracle=t_oracle, sbs=t_sbs, sbs_arm=sbs_arm[w],
        default=(t_def if t_def else None), router=t_rtr, router_with_feat=t_rtr_c,
        value_vs_default=val_def, value_vs_sbs=val_sbs,
        gap_closed_median=median(gaps) if gaps else 0.0,
        gap_closed_cells=len(gaps),
        worst_misselection=max(mis),
        mis_gt_125=sum(1 for m in mis if m > 1.25),
        exact_oracle=sum(1 for r in cs if r['routed'] == r['oracle_arm']),
        ncells=len(cs),
    )
    s = summary[w]
    print(f"\n{w} (cells={s['ncells']}, SBS arm={sbs_arm[w]}):")
    print(f"  oracle={t_oracle:.0f}  SBS={t_sbs:.0f}  DEFAULT(LS)={t_def:.0f}  router={t_rtr:.0f} (+feat {t_rtr_c:.0f})")
    if val_def: print(f"  value vs DEFAULT: {val_def:.2f}x   value vs SBS: {val_sbs:.2f}x")
    print(f"  gap closed (SBS->oracle): median {s['gap_closed_median']*100:.0f}% over {s['gap_closed_cells']} cells with gap>0")
    print(f"  router/oracle: worst {s['worst_misselection']:.3f}x, cells >1.25x: {s['mis_gt_125']}, exact-oracle picks: {s['exact_oracle']}/{s['ncells']}")

# ---- kill conditions ----
print("\n=== preregistered kill conditions ===")
# K1 overhead
k1 = []
for r in rows:
    smallest = min(r['arms'].values())
    k1.append((r['feat_us']/1000.0) / smallest * 100)
print(f"K1 feature cost as % of smallest arm median per cell: max {max(k1):.3f}% (kill if >2%)  -> {'KILL' if max(k1)>2 else 'PASS'}")
# K2 no-selector-needed: any single arm within 10% of oracle on >=90% of cells
k2 = []
all_arms = sorted(set(a for r in rows for a in r['arms']))
for a in all_arms:
    n = sum(1 for r in rows if a in r['arms'] and r['arms'][a] <= 1.10 * r['oracle'])
    tot = sum(1 for r in rows if a in r['arms'])
    k2.append((a, n, tot, n/tot))
for a, n, tot, frac in sorted(k2, key=lambda x: -x[3]):
    print(f"K2 arm {a}: within 10% of oracle on {n}/{tot} cells ({frac*100:.0f}%)")
best_k2 = max(k2, key=lambda x: x[3])
print(f"K2 verdict: {'KILL (no selector needed)' if best_k2[3] >= 0.9 else 'PASS'}")
# K3 gap closed
for w, s in summary.items():
    if s['gap_closed_median'] is not None:
        print(f"K3 {w}: gap closed {s['gap_closed_median']*100:.0f}% {'KILL (<60%)' if s['gap_closed_median'] < 0.6 else 'PASS'}")
# K4 cliff guard
viol = [(r['w'],r['F'],r['D'],r['R'],r['rtr']/r['oracle']) for r in rows if r['rtr']/r['oracle'] > 1.25]
print(f"K4 misselection cliffs (>1.25x oracle): {len(viol)} {'KILL' if viol else 'PASS'}")
for v in viol: print(f"   {v}")

# ---- predicate separation ----
print("\n=== predicate separation (feature vs grid label) ===")
for r in rows:
    if r['w'] in ('hj','kv'):
        d_meas = r['f2'] > 2.0
        r['sep'] = (d_meas == (r['D'] == 1))
d_dis = [(r['w'],r['F'],r['D'],r['f2']) for r in rows if r['w'] in ('hj','kv') and (r['f2']>2.0) != (r['D']==1)]
print(f"f2 depth disagreements with D label: {len(d_dis)}: {d_dis}")
r_dis = [(r['w'],r['F'],r['D'],r['f3']) for r in rows if r['w'] in ('hj','kv') and r['f3'] != (r['R']==1)]
print(f"f3 range-test disagreements with R label: {len(r_dis)}: {r_dis}")

# ---- per-cell detail ----
print("\n=== per-cell detail (CPU ms medians) ===")
for r in rows:
    arms_s = " ".join(f"{a}={m:.0f}" for a, m in sorted(r['arms'].items(), key=lambda x: x[1]))
    print(f"{r['w']} F={r['F']} D={r['D']} R={r['R']} | {arms_s} | oracle={r['oracle_arm']} routed={r['routed']} ({r['rtr']/r['oracle']:.3f}x oracle)")

# ---- 2-arm static pair comparator: DEL where legal + LS elsewhere ----
# The minimal non-adaptive deploy that still needs ONE cheap predicate (f3, the
# dense-domain range test). Router value ABOVE this pair = value of the F and D
# predicates.
print("\n=== 2-arm static pair (DEL where legal, LS elsewhere) vs router ===")
pair = {}
for r in rows:
    if 'DEL' in r['arms']:
        pair.setdefault(r['w'], [0.0, 0.0])
        pair[r['w']][0] += r['arms']['DEL']
        pair[r['w']][1] += r['rtr']
    else:
        pair.setdefault(r['w'], [0.0, 0.0])
        pair[r['w']][0] += r['arms'].get('LS', r['oracle'])
        pair[r['w']][1] += r['rtr']
for w, (t_pair, t_rtr) in pair.items():
    print(f"  {w}: pair={t_pair:.0f} router={t_rtr:.0f} router/pair={t_rtr/t_pair:.3f}x (pair/router={t_pair/t_rtr:.3f}x)")

# ---- write summary json ----
out = {'summary': {w: s for w, s in summary.items()}, 'kill': {'K1_max_pct': max(k1), 'K2': best_k2, 'K4_violations': len(viol)}}
with open('../../phase7/raw/p7cr6_summary.json', 'w') as f:
    json.dump(out, f, indent=1, default=str)
print("\nwrote phase7/raw/p7cr6_summary.json")
