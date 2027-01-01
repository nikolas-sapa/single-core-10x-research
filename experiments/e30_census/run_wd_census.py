#!/usr/bin/env python3
"""F9D-05 work-deletion census driver.

Corpora:
  1. PolyBench/EXTRALARGE (30 kernels), shipped Polygeist MLIR (same corpus
     and numbers as E3.0 — cross-checked: 2mm reproduces 6/0/1/9).
  2. Our kernels: experiments/e30_lite/kernels.c (4 regimes) + the campaign's
     benchmark kernels (hash join probe, pointer chases, layouts, IMV).
  3. Real-world open-source C: sqlite3 amalgamation (3.45.1), cJSON, inih.

Method per program: raise to MLIR with cgeist (with the wd_desugar
workaround for the cgeist &&-in-loop-condition segfault), then classify
every loop per function and detect probe/recompute shapes.

Output: wd_census_raw.json (raw per-program + per-function) + printed
summary. STATIC census: structure, not profile weights.
"""
import os
import sys
import json
import traceback

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wd_census as wc

ROOT = '/Users/nikolassapalidis/single-core-10x-research'
PB = '/Users/nikolassapalidis/p5build/Polygeist/tools/polymer/example/polybench'
BENCH = f'{ROOT}/experiments/benchmarks'
REAL = '/tmp/wdcensus'

PB_INC = [f'{PB}/utilities']
SDK_INC = None  # analyze() adds SDK automatically via preprocess


def run():
    out = {'meta': {
        'experiment': 'F9D-05 work-deletion census (e-wdcensus, phase 6)',
        'date': '2027-01-01',
        'tool': 'wd_census.py + wd_desugar.py (E3.0 census.py extended)',
        'toolchain': 'Polygeist cgeist, pinned submodule 26eb428, '
                     '/Users/nikolassapalidis/p5build/psrc-build/bin/cgeist',
        'method': ('static MLIR structure census: raise C->MLIR (-O2, '
                   '--raise-scf-to-affine), classify every loop per function; '
                   'probe shapes = data-dependent-exit loops (scf.while) with '
                   'comparison-driven exit; recompute candidates = loop-re-executed '
                   'invariant mul/div ops (post-O2 residue, a lower bound), '
                   'triangular nests (inner bound = outer IV = prefix/window '
                   'recompute shape), carried-sweep nests. NO profile weights: '
                   'loop counts, not time.'),
        'known_toolchain_issue': (
            'cgeist SIGSEGV in MLIRScanner loop-condition lowering when a '
            'while/for condition contains a top-level &&; workaround: '
            'wd_desugar.py rewrites while(A&&B) -> while(A){if(!(B))break;...} '
            '(semantics-preserving, loop structure preserved; verified by '
            'differential test + minimal repros). SDK headers on this host can '
            'also trip cgeist; real-world programs are raised against a stub '
            'C library header set (signatures only, no bodies — loop structure '
            'of the target program is unaffected).'),
        'honest_limits': [
            'static structure, not profile-weighted time; loop counts != time',
            'recompute candidates measured at -O2 (compiler already hoisted '
            'some loop-invariant work) -> recompute share is a lower bound',
            'polybench MLIR is the shipped old-dialect set (x86_64-linux '
            'provenance); structure is platform-independent',
            'probe counts include utility loops in polybench (init/timer); '
            'per-function split lets kernel functions be separated',
            'while-detection via scf.while: for-loops that cgeist lowers to '
            'while in the old shipped MLIR (init_array loops) count as while; '
            'kernel/kernel_*.c functions are separated by name where present',
        ],
    }}

    # ---- corpus 1: polybench (shipped MLIR, direct analysis)
    pb = {}
    pb_dir = f'{PB}/EXTRALARGE'
    names = sorted(os.listdir(pb_dir))
    for nm in names:
        mlir = f'{pb_dir}/{nm}/{nm}.mlir'
        if os.path.exists(mlir):
            try:
                r = wc.analyze(mlir)
                # keep per-function only for compactness of kernel detection
                pb[nm] = r
            except Exception:
                pb[nm] = {'source': mlir, 'error': traceback.format_exc()[-300:]}
    out['polybench'] = pb

    # ---- corpus 2: our kernels
    ours = {}
    ours['e30_lite_kernels'] = wc.analyze(f'{ROOT}/experiments/e30_lite/kernels.c')
    for f in ['hashjoin_variants.c', 'chase_variants.c', 'e2f_layout.c',
              'c1_ladder.c', 'e_imv.c']:
        p = f'{BENCH}/{f}'
        try:
            ours[f.replace('.c', '')] = wc.analyze(p)
        except Exception:
            ours[f] = {'source': p, 'error': traceback.format_exc()[-300:]}
    out['our_kernels'] = ours

    # ---- corpus 3: real-world open source
    # Raised successfully with the desugar workaround (raise_all.py):
    #   jsmn (MIT JSON parser), sha256 + md5 (B-Con crypto-algorithms, BSD).
    # Blocked by cgest/cgeist crashes: see real_world_blocked below.
    real = {}
    srcs = {
        'jsmn': 'github.com/zserge/jsmn jsmn.h (MIT), via driver',
        'sha256': 'github.com/B-Con/crypto-algorithms sha256.c (BSD-3)',
        'md5': 'github.com/B-Con/crypto-algorithms md5.c (BSD-3)',
    }
    for nm in ['jsmn', 'sha256', 'md5']:
        p2 = '/tmp/wdcensus/wd_%s.mlir' % nm
        if os.path.exists(p2):
            r = wc.analyze(p2)
            r['source'] = srcs[nm]
            r['kind'] = 'real_world_open_source'
            real[nm] = r
        else:
            real[nm] = {'error': 'mlir missing'}
    out['real_world'] = real
    out['real_world_blocked'] = {
        'sqlite3_amalgamation_3_45_1': 'cgeist SIGILL (rc -4) during lowering, zero clang errors; reproduces without --raise-scf-to-affine; global-initializer patch did not help',
        'sqlite_shell_c': 'SIGSEGV in MLIRScanner (VisitMemberExpr/IfStmt) after desugaring 57 loop conditions, zero clang errors',
        'cJSON': 'SIGSEGV in MLIRScanner after global-error VarDecl, zero clang errors; global-initializer patch did not help',
        'inih': 'SIGSEGV in MLIRScanner WhileStmt region after desugar+stub fixes; minimized repros pass, full file fails',
        'tinyexpr': 'SIGSEGV, zero clang errors after stubbing',
        'base64_aes_crypto': 'cgeist emits invalid MLIR (arith.addi/xori operand-type mismatch); -O1 and no-affine fallbacks fail',
        'our_c1_ladder_e_imv': 'crash on arm_neon.h inclusion (rc -5)',
    }

    # ---- summary rollup
    def summary(prog):
        if 'totals' not in prog:
            return {'error': prog.get('error', 'unknown')[:120]}
        t = prog['totals']
        L = t['loops']
        total_loops = sum(L.values())
        # work-deletion-shaped loops: probe (while) + triangular recompute nests
        # (nests counted as shapes, not loops)
        probe_share = (L['while'] / total_loops * 100) if total_loops else 0.0
        return {
            'n_functions': prog['n_functions'],
            'loops': L,
            'total_loops': total_loops,
            'probe': t['probe'],
            'recompute': t['recompute'],
            'probe_loop_share_pct': round(probe_share, 1),
        }

    out['summary'] = {
        'polybench': {k: summary(v) for k, v in pb.items()},
        'our_kernels': {k: summary(v) for k, v in ours.items()},
    }

    dst = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       'wd_census_raw.json')
    with open(dst, 'w') as f:
        json.dump(out, f, indent=1)
    print(f'wrote {dst} ({os.path.getsize(dst)} bytes)')
    return out


if __name__ == '__main__':
    res = run()
    # print a compact console summary
    print('\n=== POLYBENCH (30) ===')
    tl = {'affine_dfg': 0, 'affine_carried': 0, 'scf_for': 0,
          'scf_for_carried': 0, 'while': 0}
    kern_loops = {'affine_dfg': 0, 'affine_carried': 0, 'scf_for': 0,
                  'scf_for_carried': 0, 'while': 0}
    for k, s in res['summary']['polybench'].items():
        if 'error' in s:
            print(' ERR', k, s['error'][:60])
            continue
        for kk, v in s['loops'].items():
            tl[kk] += v
        # kernel-ish function loops
        for fn, fr in res['polybench'][k]['functions'].items():
            if fn.startswith('kernel'):
                for kk, v in fr['loops'].items():
                    kern_loops[kk] += v
    print('ALL loops:', tl, 'total', sum(tl.values()))
    print('kernel_* fn loops:', kern_loops)
    print('\n=== OUR KERNELS ===')
    for k, s in res['summary']['our_kernels'].items():
        if 'error' in s:
            print(f'{k}: ERROR {s["error"][:80]}')
            continue
        print(f'{k}: loops={s["loops"]} probe={s["probe"]} recompute={s["recompute"]}')
    print('\n(real-world results in JSON; console summary skipped for size)')
