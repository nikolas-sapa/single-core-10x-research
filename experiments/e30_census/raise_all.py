#!/usr/bin/env python3
"""Raise C files to MLIR (stubs + desugar + cgeist). Robust rewrite."""
import subprocess, os, sys

CG = '/Users/nikolassapalidis/p5build/psrc-build/bin/cgeist'
RD = '/Library/Developer/CommandLineTools/usr/lib/clang/21'
STUB = '/tmp/wdcensus/stub'
REAL = '/tmp/wdcensus/real'
OUT = '/tmp/wdcensus'
sys.path.insert(0, '/Users/nikolassapalidis/single-core-10x-research/experiments/e30_census')
from wd_desugar import desugar


def sdk():
    return subprocess.run(['xcrun', '--show-sdk-path'], capture_output=True, text=True).stdout.strip()


def run_cgeist(src, out_mlir, incs, flags, timeout=600):
    cmd = [CG, src] + flags + ['-S', '-o', out_mlir, '--resource-dir=' + RD,
                               '-I' + STUB, '-I' + sdk()]
    for i in incs:
        cmd += ['-I', i]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    ok = os.path.exists(out_mlir)
    errs = [l for l in (r.stderr or '').splitlines() if ' error: ' in l or l.startswith('error')]
    return ok, r.returncode, errs


def pipeline(src, out_mlir, incs=()):
    base = os.path.basename(src).rsplit('.', 1)[0]
    if src.endswith('.i'):
        pp = src
    else:
        pp = f'{OUT}/{base}.pp.i'
        r = subprocess.run(['clang', '-E', '-O2', '-I' + STUB, '-I' + REAL]
                           + sum([['-I', i] for i in incs], [])
                           + ['-I' + sdk(), src, '-o', pp],
                           capture_output=True, text=True, timeout=300)
        if not os.path.exists(pp):
            errs = [l for l in (r.stderr or '').splitlines() if 'error' in l]
            return f'preprocess_failed: {errs[0][:130] if errs else r.stderr[-130:]}'
    text = open(pp).read()
    text, ndes = desugar(text)
    dc = f'{OUT}/{base}_d2.c'
    open(dc, 'w').write(text)
    for flags in (['-O2', '--raise-scf-to-affine'], ['-O1', '--raise-scf-to-affine'], ['-O2']):
        try:
            ok, rc, errs = run_cgeist(dc, out_mlir, incs, flags)
        except subprocess.TimeoutExpired:
            return 'raise timeout'
        if ok:
            return f'OK ndesug={ndes} flags={" ".join(flags)}'
    detail = errs[0][:130] if errs else f'crash rc={rc}'
    return f'raise_failed ({detail})'


if __name__ == '__main__':
    targets = [
        ('sha256', f'{REAL}/sha256.c'),
        ('md5', f'{REAL}/md5.c'),
        ('jsmn', f'{OUT}/jsn_main.c', ),
        ('base64', f'{REAL}/base64.c'),
        ('aes', f'{REAL}/aes.c'),
        ('tinyexpr', f'{OUT}/te2.c'),
        ('sqlite3', f'{OUT}/sqlite3_patched.i'),
        ('sqlite_shell', f'{OUT}/shell2_d.c'),
        ('cJSON', f'{OUT}/cJSON_clean2.c'),
        ('inih', f'{OUT}/inih2.c'),
    ]
    for t in targets:
        nm, p = t[0], t[1]
        incs = t[2] if len(t) > 2 else ()
        if not os.path.exists(p):
            print(f'{nm}: MISSING {p}')
            continue
        try:
            print(f'{nm}: ' + pipeline(p, f'{OUT}/wd_{nm}.mlir', incs))
        except Exception as e:
            print(f'{nm}: EXC {type(e).__name__} {e}')
