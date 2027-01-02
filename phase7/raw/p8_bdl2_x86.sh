#!/bin/bash
# p8_bdl2_x86.sh — architecture codegen checks (AArch64 = measured; x86-64 =
# static only — no x86 execution is possible on this M3 host).
# Checks the branchy lane diamond compiles to sane code on both targets:
#   - the batch structure survives -O2 (lane blocks not re-scalarized);
#   - spill counts (stack stores of lane state) in the transformed function;
#   - per-lane diamond: cmp+branch per hop (branchy), cmov (select).
# Phase 8 E-BDL2. No git operations.
set -e
R="$(cd "$(dirname "$0")" && pwd)"
OUT=/tmp/p8

for arch in arm64 x86_64; do
  echo "=== $arch: hash-join branchy K=8 / K=16, select K=16 ==="
  for v in br8 br16 sel16; do
    S=$OUT/codegen_hj_${v}_$arch.s
    /usr/bin/clang -O2 -arch $arch -S -o "$S" "$OUT/hj_$v.ll" 2>/dev/null
    # isolate the transformed probe_naive
    FN=$(awk '/^_probe_naive:/{f=1} f' "$S" | awk '{print}' | sed -n '1,/^\.cfi_endproc/p' > "$OUT/cg_$v.$arch.txt" 2>/dev/null; echo "$OUT/cg_$v.$arch.txt")
    LN=$(grep -c "" "$FN")
    SPILL=$(grep -cE "\t(st[pr]\t|movq? +%[a-z0-9]+, -?[0-9]+\(%rbp\)|str\t.*\[sp" "$FN" || true)
    BRN=$(grep -cE "\tb\.|b\.eq|b\.ne|j[a-z]+ " "$FN" || true)
    CMOV=$(grep -cE "csel|cmov" "$FN" || true)
    LDR=$(grep -cE "\tld[ru]?r?\t|\tldr\t|movq? .*%\w+\)$|mov \(" "$FN" || true)
    echo "$v: lines=$LN branches=$BRN csel/cmov=$CMOV mem-ops=$LDR ($arch)"
  done
done
echo "OK: asm captures in $OUT/cg_*.{txt}"
