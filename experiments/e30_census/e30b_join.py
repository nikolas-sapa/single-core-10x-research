#!/usr/bin/env python3
"""E3.0b — time-weighted version of the E3.0 loop census.

Joins /usr/bin/sample leaf-frame profiles of runnable programs with the
cgeist/Polygeist loop-class census (wd_census.py) to answer: what fraction
of real TIME sits in DFG-extractable loops vs serial/gather/probe loops?

Levels reported per sample:
  L0 (census criterion, phase6/e30_census.md): affine.for with no iter_args.
  L1 (refined): L0 AND every load address affine in the induction variables.
      An indirect (data-dependent) load address or a store->load carried
      across iterations makes a loop serial-by-memory even with no iter_args
      (k2_batch, chase_batch issue loop are the measured examples).
  RELAXED: additionally credits scalar reductions (k3_sum, c1_ladder scrub)
      whose load streams are extractable but whose accumulator is carried.

Per-function classes below were derived from the wd_census JSONs
(e30b_census_raw.json) and verified against the raised MLIR
(e30b_*.mlir); e30b_verify_join.py cross-checks them automatically.
"""
import json, os

D = os.path.dirname(os.path.abspath(__file__))

# function -> (census_source_key, L0_class, L1_class, relaxed_credit, basis)
JOIN = {
    # ---- e30b_lite (kernels.c + e30b_driver.c; census: e30b_lite_all.wd.mlir)
    'k1_chase':  ('e30b_lite', 'AFFINE_CARRIED', 'AFFINE_CARRIED', False,
                  'affine.for iter_args (x = p[x] serial chase)'),
    'k2_batch':  ('e30b_lite', 'AFFINE_DFG', 'AFFINE_GATHER', False,
                  '3x affine_dfg by iter_args; REFINED: affine.load->index_cast->memref.load'
                  ' (indirect address) + store->load carried across r iterations'),
    'k3_sum':    ('e30b_lite', 'AFFINE_CARRIED', 'AFFINE_CARRIED', True,
                  'affine.for iter_args (scalar accumulator); load stream extractable'),
    'k4_probe':  ('e30b_lite', 'WHILE', 'WHILE', False,
                  'scf.while, data-dependent exit'),
    'main':      ('e30b_lite', None, None, False,
                  'driver setup; <5 samples, collapsed by sample tool'),
    # ---- e30b_chase64 (chase_variants.c, HOPS=2^26, -fno-inline; census: e30b_chase_kernels.wd.mlir)
    'chase_dep':    ('e30b_chase64', 'AFFINE_CARRIED', 'AFFINE_CARRIED', False,
                     'affine.for iter_args (serial chase)'),
    'chase_kchains':('e30b_chase64', 'AFFINE_CARRIED', 'AFFINE_CARRIED', False,
                     '1 dfg (init) + 2 carried (hop nest); hot loop = carried'),
    'chase_batch':  ('e30b_chase64', 'AFFINE_CARRIED', 'AFFINE_CARRIED', False,
                     'direct samples = use loop (acc iter_args); issue-loop time appears under memmove/memcpy'),
    '_platform_memmove': ('e30b_chase64', 'AFFINE_DFG', 'AFFINE_GATHER', False,
                     'call graph: called from chase_batch +324 (issue loop "nxt[j]=perm[cur[j]]",'
                     ' compiler-vectorized to memmove); census L0: affine_dfg; L1: indirect load'),
    'DYLD-STUB$$memcpy': ('e30b_chase64', 'AFFINE_DFG', 'AFFINE_GATHER', False,
                     'same call site as memmove'),
    # ---- c1_ladder (hot arms; census from NEON-free raise, e30b_lad_kv/lad_bfs.wd.mlir)
    'kv_a':  ('c1_ladder_kv', 'WHILE', 'WHILE', False,
              'outer affine for + inner while(1) linear probe (census: 1 carried + 1 while)'),
    'kv_b':  ('c1_ladder_kv', 'WHILE', 'WHILE', False, 'same probe shape on SoA arrays'),
    'kv_a2': ('c1_ladder_kv', 'WHILE', 'WHILE', False,
              'lockstep 4-probe while(any): data-dependent exit (census: 1 dfg + 2 carried + 1 while)'),
    'kv_c':  ('c1_ladder_kv', 'WHILE', 'WHILE', False,
              'vector scan while(1) + kv_resolve_soa while(1) (census: 1 carried + 1 while)'),
    'kv_d':  ('c1_ladder_kv', 'WHILE', 'WHILE', False,
              'batch-32 staging + while(1) probes (census: 2 carried + 2 while)'),
    'bfs_a': ('c1_ladder_bfs', 'WHILE', 'WHILE', False,
              'while(cn) level loop + linked edge chase (census: 1 scf_for_carried + 2 while)'),
    'bfs_a2':('c1_ladder_bfs', 'WHILE', 'WHILE', False,
              'same + lockstep while(any) (census: 1 carried + 1 sfc + 4 while)'),
    'bfs_b': ('c1_ladder_bfs', 'SCF_FOR_CARRIED', 'SCF_FOR_CARRIED', False,
              'level while + edge scf.for carrying dist[] updates + fnxt append; edge scan contiguous but not carried-free'),
    'bfs_c': ('c1_ladder_bfs', 'SCF_FOR_CARRIED', 'SCF_FOR_CARRIED', False,
              'census: 2 scf_for_carried + 1 while; dist gather stays scalar'),
    'bfs_d': ('c1_ladder_bfs', 'SCF_FOR_CARRIED', 'SCF_FOR_CARRIED', False,
              'census: 4 scf_for_carried + 1 while; batch + prefetch'),
    'main':  ('c1_ladder_bfs', 'AFFINE_CARRIED', 'AFFINE_CARRIED', True,
              'build loops (kv_build/bfs_build: affine-dfg counting sorts) + scrub reduction inlined;'
              ' dominant direct-sample site is the scrub loop (affine reduction, iter_args)'),
}

def parse_tos(path):
    out, in_sec = {}, False
    for ln in open(path):
        if ln.startswith('Sort by top of stack'):
            in_sec = True; continue
        if in_sec:
            if ln.startswith('Binary Images') or not ln.strip():
                break
            import re
            m = re.match(r'\s+(\S+)\s+\(in\s+([^)]+)\)\s+(\d+)', ln)
            if m:
                out[m.group(1)] = {'samples': int(m.group(3)), 'binary': m.group(2)}
    return out

def parse_total(path):
    import re
    for ln in open(path):
        m = re.match(r'\s+(\d+)\s+Thread_\d+', ln)
        if m:
            return int(m.group(1))
    return None

SAMPLE_FILES = {
    'lite_k1': 'e30b_samples_lite_k1.txt',
    'lite_k2': 'e30b_samples_lite_k2.txt',
    'lite_k3': 'e30b_samples_lite_k3.txt',
    'lite_k4': 'e30b_samples_lite_k4.txt',
    'chase64': 'e30b_samples_chase64_ni.txt',
    'c1_ladder': 'e30b_samples_c1ladder.txt',
}

def main():
    results = {}
    for prog, f in SAMPLE_FILES.items():
        p = os.path.join(D, f)
        tos = parse_tos(p)
        total = sum(v['samples'] for v in tos.values())
        rows, agg = [], {}
        for fn, v in sorted(tos.items(), key=lambda kv: -kv[1]['samples']):
            if fn not in JOIN:
                l0 = l1 = 'UNMAPPED'
            else:
                _, l0, l1, _, _ = JOIN[fn]
            rows.append({'function': fn, 'samples': v['samples'],
                         'share': round(v['samples'] / total, 4),
                         'L0': l0, 'L1': l1})
            for lvl, cls in (('L0', l0), ('L1', l1)):
                agg.setdefault(lvl, {})
                agg[lvl][cls] = agg[lvl].get(cls, 0) + v['samples']
            # relaxed: same as L0 but reductions credited
            rel = 'RELAXED_REDUCTION' if (fn in JOIN and JOIN[fn][3]) else l0
            agg.setdefault('REL', {})
            agg['REL'][rel] = agg['REL'].get(rel, 0) + v['samples']
        def pct(lvl, *classes):
            n = sum(agg[lvl].get(c, 0) for c in classes)
            return round(100 * n / total, 2)
        results[prog] = {
            'total_tos_samples': total,
            'thread_total': parse_total(p),
            'rows': rows,
            'extractable_pct': {
                'L0_census_iter_args_only': pct('L0', 'AFFINE_DFG'),
                'L1_refined_pure_affine': pct('L1', 'AFFINE_DFG'),
                'relaxed_plus_reductions': pct('REL', 'AFFINE_DFG', 'RELAXED_REDUCTION'),
            },
            'class_samples': agg,
        }

    tot = sum(r['total_tos_samples'] for r in results.values())
    def comb(lvl, *classes):
        return round(100 * sum(sum(r['class_samples'][lvl].get(c, 0)
                                   for c in classes)
                               for r in results.values()) / tot, 2)
    combined = {
        'total_samples': tot,
        'class_share_pct': {lvl: {c: comb(lvl, c) for c in
                                  ['AFFINE_DFG', 'AFFINE_GATHER', 'AFFINE_CARRIED',
                                   'SCF_FOR_CARRIED', 'SCF_FOR', 'WHILE',
                                   'RELAXED_REDUCTION', 'UNMAPPED']}
                            for lvl in ('L0', 'L1', 'REL')},
        'extractable_pct': {
            'L0_census_iter_args_only': comb('L0', 'AFFINE_DFG'),
            'L1_refined_pure_affine': comb('L1', 'AFFINE_DFG'),
            'relaxed_plus_reductions': comb('REL', 'AFFINE_DFG', 'RELAXED_REDUCTION'),
        },
    }
    out = {'samples': results, 'combined': combined}
    with open(os.path.join(D, 'e30b_results.json'), 'w') as f:
        json.dump(out, f, indent=1)
    print(json.dumps({'per_program': {k: v['extractable_pct'] for k, v in results.items()},
                      'combined': combined}, indent=1))

if __name__ == '__main__':
    main()
