#!/usr/bin/env python3
"""E3.0 census: classify loops in C programs via Polygeist-raised MLIR.

Classes per loop:
  AFFINE_DFG   : affine.for, no iter_args -> fully extractable dataflow graph
  AFFINE_CARRIED: affine.for with iter_args -> loop-carried dependency (serial residue inside affine shell)
  SCF_FOR      : scf.for (not raised to affine; typically data-dependent bounds)
  WHILE        : scf.while / data-dependent exit loop
Also counts loads feeding load addresses (pointer-chain shape) per function.
"""
import re, subprocess, sys, os, json, glob

CGEIST = "/Users/nikolassapalidis/p5build/psrc-build/bin/cgeist"
SDK = subprocess.run(["xcrun","--show-sdk-path"],capture_output=True,text=True).stdout.strip()
RD = "/Library/Developer/CommandLineTools/usr/lib/clang/21"

def raise_to_mlir(cfile, out):
    r = subprocess.run([CGEIST, cfile, "-O2", "--raise-scf-to-affine", "-S", "-o", out,
                        f"--resource-dir={RD}", "-I", f"{SDK}/usr/include"],
                       capture_output=True, text=True, timeout=120)
    return os.path.exists(out)

def census(mlir_text):
    funcs = re.findall(r'func\.func @([\w$.-]+)\(.*?\{', mlir_text)
    # split per function roughly: track brace nesting is overkill; count globally + per-loop attributes
    loops = {
        "affine_dfg": 0,       # affine.for without iter_args
        "affine_carried": 0,   # affine.for with iter_args
        "scf_for": 0,
        "while": 0,
    }
    for m in re.finditer(r'affine\.for[^{]*\{', mlir_text):
        seg = mlir_text[m.start():m.start()+400]
        if 'iter_args' in seg: loops["affine_carried"] += 1
        else: loops["affine_dfg"] += 1
    loops["scf_for"] = len(re.findall(r'\bscf\.for\b', mlir_text))
    loops["while"] = len(re.findall(r'\bscf\.while\b', mlir_text))
    loads = len(re.findall(r'(affine\.)?memref\.load\b', mlir_text))
    # pointer-chain shape: index_cast from a loaded value appears before a load
    chain = len(re.findall(r'memref\.load[^\n]*\n[^\n]*index_cast', mlir_text))
    return {"loops": loops, "loads": loads, "load_then_cast": chain,
            "nfuncs": len(re.findall(r'func\.func @', mlir_text))}

def main():
    targets = sys.argv[1:] if len(sys.argv) > 1 else []
    results = {}
    for c in targets:
        base = os.path.basename(c).split('.')[0]
        if c.endswith('.mlir'):
            text = open(c).read()
        else:
            out = f"/tmp/e30_{re.sub(r'[^a-z0-9_]','_',base)}.mlir"
            if not raise_to_mlir(c, out):
                results[base] = {"error": "raise_failed"}
                continue
            text = open(out).read()
        results[base] = census(text)
    print(json.dumps(results, indent=1))

if __name__ == "__main__":
    main()
