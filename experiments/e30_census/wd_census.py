#!/usr/bin/env python3
"""F9D-05 work-deletion census tool.

Extends the E3.0 loop census (census.py) with:
  * per-function classification (kernel vs utility functions separable)
  * loop-nesting depth (via MLIR indentation)
  * PROBE shapes: while loops (data-dependent exit = probe/search shape),
    comparison ops driving them, early-decision scf.if inside loops,
    binary-search signature (arithmetic shift in a loop)
  * RECOMPUTE candidates: mul/div ops inside loops whose operands are all
    defined outside the innermost loop (loop-re-executed invariant work),
    partially-invariant ops, and outer-carried inner-sweep nests
    (prefix/window recompute shape).

Handles both current (arith.*, func.func) and old (`constant`, `func`,
bare addf) Polygeist MLIR dialects, since the shipped polybench MLIR is
old-dialect.

STATIC census: loop counts and shapes, not profile weights.
"""
import json
import os
import re
import subprocess
import sys

CGEIST = "/Users/nikolassapalidis/p5build/psrc-build/bin/cgeist"
RD = "/Library/Developer/CommandLineTools/usr/lib/clang/21"
STUBS = "/tmp/wdcensus/stub"
TMP = "/tmp/wdcensus/_raise"

LOOP_RE = re.compile(r'^(\s*)(?:%[\w$.#:-]+\s*(?::\d+)?\s*=\s*)?(affine\.for|scf\.for|scf\.while)\b')
DEF_RE = re.compile(r'^(\s*)%([\w$.-]+?)(?::(\d+))?\s*=\s*(\S.*)$')
BBARG_RE = re.compile(r'^\s*\^[bB\d]+\(([^)]*)\)')
FUNC_RE = re.compile(r'^\s*(?:func\.func|func)\s+(?:(?:private|public|internal|nested)\s+)?@([\w$.:-]+)\s*\(')
CMP_RE = re.compile(r'\bcmp[fi]\b|\barith\.cmp[fi]\b')
MULDIV_RE = re.compile(r'\b(?:arith\.|std\.)?(mulf|muli|divf|divsi|divui|remf|remsi|remui)\b')
ANY_ARITH_RE = re.compile(r'\b(?:arith\.|std\.)?(addf|mulf|subf|divf|remf|addi|muli|subi|divsi|divui|remsi|remui|andi|ori|xori|shli|shri|shrsi|shru i|addf|fpext|fptrunc|sitofp|uitofp|fptosi|select)\b')
LOAD_RE = re.compile(r'\b(affine\.load|memref\.load|std\.load)\b')
STORE_RE = re.compile(r'\b(affine\.store|memref\.store|std\.store)\b')
APPLY_RE = re.compile(r'\baffine\.apply\b')
SHR_RE = re.compile(r'\b(?:arith\.)?shr[su]?i\b')
SCF_IF_RE = re.compile(r'\bscf\.if\b')
ITERARGS_RE = re.compile(r'iter_args\s*\(')
OPERAND_RE = re.compile(r'%([\w$.-]+?)(?:#(\d+))?(?!\w)')

NEW_LOOPS = {'affine_dfg', 'affine_carried', 'scf_for', 'scf_for_carried', 'while'}
EMPTY = {
    'loops': {'affine_dfg': 0, 'affine_carried': 0, 'scf_for': 0,
              'scf_for_carried': 0, 'while': 0},
    'probe': {'while_loops': 0, 'while_with_cmp': 0, 'while_with_call': 0,
              'decision_ifs_in_loops': 0, 'shr_in_loop': 0},
    'recompute': {'invariant_muldiv_in_loops': 0, 'partial_invariant_in_loops': 0,
                  'invariant_ops_total': 0, 'outer_sweep_nests': 0, 'triangular_nests': 0,
                  'arith_ops_in_loops': 0},
    'memops': {'loads_in_loops': 0, 'loads_total': 0, 'stores_in_loops': 0,
               'stores_total': 0, 'affine_apply_in_loops': 0},
    'depth_hist': {},
}


def split_functions(mlir_text):
    """Split module text into functions: list of dicts (name, sig, lines)."""
    lines = mlir_text.split('\n')
    funcs = []
    cur = None
    for ln in lines:
        if cur is None:
            m = FUNC_RE.match(ln)
            if m:
                cur = {'name': m.group(1), 'sig': ln, 'lines': [ln]}
                stripped = ln.rstrip()
                last_open = stripped.rfind('{')
                last_close = stripped.rfind('}')
                if last_close > last_open >= 0:
                    # whole function on one line
                    funcs.append(cur)
                    cur = None
        else:
            cur['lines'].append(ln)
            if ln.strip() == '}' and (len(ln) - len(ln.lstrip())) <= 2:
                funcs.append(cur)
                cur = None
    if cur:
        funcs.append(cur)
    return funcs


def analyze_function(fname, sig, lines):
    defs = {}
    for nm in re.findall(r'%([\w$.-]+)\s*:', sig):
        defs[nm] = (-1, 0)

    counts = dict(EMPTY['loops'])
    probe = dict(EMPTY['probe'])
    recompute = dict(EMPTY['recompute'])
    memops = dict(EMPTY['memops'])
    depth_hist = {}
    loop_stack = []
    while_loops = []  # entries of while loops for post-processing

    for no, line in enumerate(lines[1:], start=1):
        indent = len(line) - len(line.lstrip())
        stripped = line.strip()

        mloop = LOOP_RE.match(line)
        if mloop:
            raw = mloop.group(2)
            has_ia = bool(ITERARGS_RE.search(line))
            # triangular/recompute nest: inner loop header references an outer IV
            outer_ivs = set()
            for st in loop_stack:
                outer_ivs |= set(st.get('ivs', []))
            toks = set(re.findall(r'%([\w$.-]+)', line))
            tri = bool(outer_ivs & toks)
            if raw == 'affine.for':
                kind = 'affine_carried' if has_ia else 'affine_dfg'
            elif raw == 'scf.for':
                kind = 'scf_for_carried' if has_ia else 'scf_for'
            else:
                kind = 'while'
            entry = {'kind': kind, 'indent': indent, 'line': no,
                     'depth': len(loop_stack), 'has_iter_args': has_ia,
                     'body_ops': 0, 'contains_loop': False,
                     'cmps': 0, 'calls': 0}
            miv = re.search(r'(?:affine|scf)\.for\s+%([\w$.-]+)', line)
            entry['ivs'] = [miv.group(1)] if miv else []
            if tri and loop_stack:
                recompute['triangular_nests'] = recompute.get('triangular_nests', 0) + 1
            if kind == 'while':
                while_loops.append(entry)
            counts[kind] += 1
            d = len(loop_stack)
            depth_hist[d] = depth_hist.get(d, 0) + 1
            if loop_stack:
                loop_stack[-1]['contains_loop'] = True
            loop_stack.append(entry)
            for nm in re.findall(r'%([\w$.-]+)', line):
                defs.setdefault(nm, (no, indent))
            continue

        if stripped.startswith('}'):
            if stripped.startswith('} do'):
                continue  # while before->do region transition
            while loop_stack and loop_stack[-1]['indent'] >= indent:
                closed = loop_stack.pop()
                if closed['has_iter_args'] and closed['contains_loop']:
                    recompute['outer_sweep_nests'] += 1
            continue

        if not stripped or stripped.startswith('//'):
            continue

        bm = BBARG_RE.match(line)
        if bm:
            for nm in re.findall(r'%([\w$.-]+)\s*:', bm.group(1)):
                defs[nm] = (no, indent)
            continue

        in_loop = bool(loop_stack)
        inner = loop_stack[-1] if in_loop else None

        # defs on this line (used after analysis)
        dm = DEF_RE.match(line)
        def_names = []
        if dm:
            base = dm.group(2)
            nres = dm.group(3)
            if nres:
                def_names = [f'{base}#{k}' for k in range(int(nres))]
            else:
                def_names = [base]

        if in_loop:
            inner['body_ops'] += 1
            if SCF_IF_RE.search(line):
                probe['decision_ifs_in_loops'] += 1
            if SHR_RE.search(line):
                probe['shr_in_loop'] += 1
            if LOAD_RE.search(line):
                memops['loads_in_loops'] += 1
            if STORE_RE.search(line):
                memops['stores_in_loops'] += 1
            if APPLY_RE.search(line):
                memops['affine_apply_in_loops'] += 1
            if ANY_ARITH_RE.search(line):
                recompute['arith_ops_in_loops'] += 1
            if MULDIV_RE.search(line):
                op_part = line.split(':', 1)[0]
                # drop the result name if line starts with %x =
                body_part = op_part
                if dm:
                    body_part = op_part.split('=', 1)[1] if '=' in op_part else op_part
                operands = OPERAND_RE.findall(body_part)
                invar = []
                for onm, osuf in operands:
                    key = onm + (('#' + osuf) if osuf else '')
                    d = defs.get(key)
                    if d is None:
                        invar.append(True)  # unknown (block arg): assume outer
                        continue
                    dl, di = d
                    # invariant w.r.t. innermost loop: defined before the loop
                    # header line, or at an indent strictly above the header
                    invar.append(dl < inner['line'] or di < inner['indent'])
                if operands:
                    if all(invar):
                        recompute['invariant_ops_total'] += 1
                        if MULDIV_RE.search(body_part):
                            recompute['invariant_muldiv_in_loops'] += 1
                    elif any(invar):
                        recompute['partial_invariant_in_loops'] += 1

            if loop_stack and loop_stack[-1]['kind'] == 'while':
                if CMP_RE.search(line):
                    loop_stack[-1]['cmps'] += 1
                if re.search(r'\b(func\.call|std\.call|call)\b', line):
                    loop_stack[-1]['calls'] += 1

        if LOAD_RE.search(line):
            memops['loads_total'] += 1
        if STORE_RE.search(line):
            memops['stores_total'] += 1

        for dn in def_names:
            defs[dn] = (no, indent)

    for w in while_loops:
        probe['while_loops'] += 1
        if w['cmps'] > 0:
            probe['while_with_cmp'] += 1
        if w['calls'] > 0:
            probe['while_with_call'] += 1

    return {'loops': counts, 'depth_hist': depth_hist, 'probe': probe,
            'recompute': recompute, 'memops': memops}


def census_mlir_text(mlir_text):
    funcs = split_functions(mlir_text)
    per_func = {}
    totals = {k: dict(v) for k, v in EMPTY.items()}
    for fn in funcs:
        r = analyze_function(fn['name'], fn['sig'], fn['lines'])
        per_func[fn['name']] = r
        for sec in ('loops', 'probe', 'recompute', 'memops'):
            for k, v in r[sec].items():
                totals[sec][k] = totals[sec].get(k, 0) + v
        for d, c in r['depth_hist'].items():
            totals['depth_hist'][d] = totals['depth_hist'].get(d, 0) + c
    return {'n_functions': len(funcs), 'functions': per_func, 'totals': totals}


def raise_c_to_mlir(cfile, out_mlir, desugar=True, include_dirs=()):
    os.makedirs(TMP, exist_ok=True)
    base = re.sub(r'[^A-Za-z0-9_]', '_', os.path.basename(cfile).rsplit('.', 1)[0])
    sdk = subprocess.run(['xcrun', '--show-sdk-path'],
                         capture_output=True, text=True).stdout.strip()
    if cfile.endswith('.mlir'):
        return 0, None
    if cfile.endswith('.i') or cfile.endswith('.c'):
        src_for_cgeist = cfile
        nd = 0
        if desugar:
            sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
            from wd_desugar import desugar
            text = open(cfile).read()
            newtext, nd = desugar(text)
            if nd:
                src_for_cgeist = f'{TMP}/{base}_d.c'
                open(src_for_cgeist, 'w').write(newtext)
        cmd = [CGEIST, src_for_cgeist, '-O2', '--raise-scf-to-affine', '-S',
               '-o', out_mlir, f'--resource-dir={RD}',
               '-I', f'{sdk}/usr/include', '-I', STUBS]
        for d in include_dirs:
            cmd += ['-I', d]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
        except subprocess.TimeoutExpired:
            return nd, 'raise_timeout'
        if not os.path.exists(out_mlir):
            tail = (r.stderr or '')[-200:].replace('\n', ' | ')
            return nd, f'raise_failed rc={r.returncode}: {tail}'
        return nd, None
    # preprocessed-only path: caller passes .i
    return 0, 'unsupported'


def preprocess(cfile, out_i, include_dirs=()):
    sdk = subprocess.run(['xcrun', '--show-sdk-path'], capture_output=True,
                         text=True).stdout.strip()
    cmd = ['clang', '-E', '-O2', f'-I{STUBS}', f'-I{sdk}/usr/include']
    for d in include_dirs:
        cmd += ['-I', d]
    cmd += [cfile, '-o', out_i]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
    if not os.path.exists(out_i):
        return f'preprocess_failed: {(r.stderr or "")[-200:]}'
    return None


def analyze(path, desugar=True, include_dirs=()):
    if path.endswith('.mlir'):
        text = open(path).read()
        return {'source': path, 'kind': 'mlir_direct', 'desugared_conds': 0,
                **census_mlir_text(text)}
    base = re.sub(r'[^A-Za-z0-9_]', '_', os.path.basename(path).rsplit('.', 1)[0])
    pre = f'/tmp/wdcensus/{base}.pre.i'
    err = preprocess(path, pre, include_dirs)
    if err:
        return {'source': path, 'kind': 'preprocess_error', 'error': err}
    out = f'/tmp/wdcensus/{base}.wd.mlir'
    nd, err = raise_c_to_mlir(pre, out, desugar=desugar)
    if err:
        return {'source': path, 'kind': 'raise_error', 'error': err,
                'desugared_conds': nd}
    text = open(out).read()
    return {'source': path, 'kind': 'raised_from_c', 'desugared_conds': nd,
            **census_mlir_text(text)}


def main():
    targets = sys.argv[1:]
    out = {}
    for t in targets:
        print(f'census: {t}', file=sys.stderr)
        try:
            out[os.path.basename(t)] = analyze(t)
        except Exception as e:  # noqa
            out[os.path.basename(t)] = {'source': t,
                                        'error': f'{type(e).__name__}: {e}'}
    print(json.dumps(out, indent=1))


if __name__ == '____main__' or __name__ == '__main__':
    main()
