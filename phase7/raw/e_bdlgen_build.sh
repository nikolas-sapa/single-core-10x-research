#!/bin/bash
# e_bdlgen_build.sh — build all arms for the E-BDL generalization falsifier.
# Phase 7. No git operations.
#   C arms: Apple clang -O2 (campaign compiler)
#   .ll arms: llvm@18 clang -O0 -emit-llvm -> e_bdl_driver (canon / K=8 / K=16)
#             -> Apple clang -O2 on the transformed .ll
#   hash-join pred arm: opt instnamer -> e_bdlgen_pred.py (hand guard
#             synthesis) -> driver (canon / K=8 / K=16)
# NOTE: the driver's arg order is  in.ll out.ll [K]  (its usage string lies).
set -e
R="$(cd "$(dirname "$0")" && pwd)"
B=/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks
HB=/opt/homebrew/opt/llvm@18/bin
OUT=/tmp/e_bdlgen
mkdir -p "$OUT"

echo "== C builds (Apple clang -O2) =="
/usr/bin/clang -O2 -arch arm64 -o "$OUT/hj_c"  "$B/e_bdlgen_hashjoin.c"
/usr/bin/clang -O2 -arch arm64 -o "$OUT/bfs_c" "$B/e_bdlgen_bfs.c"

for name in hashjoin bfs; do
  echo "== .ll emission ($name) with llvm@18 clang -O0 =="
  $HB/clang -O0 -arch arm64 -Xclang -disable-O0-optnone -S -emit-llvm \
      -o "$OUT/${name}_raw.ll" "$B/e_bdlgen_${name}.c"
  echo "== driver: canon / bdl8 / bdl16 ($name) =="
  EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/${name}_raw.ll" "$OUT/${name}_canon.ll" --no-bdl 2>  "$OUT/${name}_bdl_log.txt" || true
  EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/${name}_raw.ll" "$OUT/${name}_bdl8.ll" 8  2>> "$OUT/${name}_bdl_log.txt" || true
  EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/${name}_raw.ll" "$OUT/${name}_bdl16.ll" 16 2>> "$OUT/${name}_bdl_log.txt" || true
  echo "== final Apple clang -O2 on transformed .ll ($name) =="
  /usr/bin/clang -O2 -arch arm64 -o "$OUT/${name}_canon_bin" "$OUT/${name}_canon.ll" 2>/dev/null
  /usr/bin/clang -O2 -arch arm64 -o "$OUT/${name}_bdl8_bin"  "$OUT/${name}_bdl8.ll"  2>/dev/null
  /usr/bin/clang -O2 -arch arm64 -o "$OUT/${name}_bdl16_bin" "$OUT/${name}_bdl16.ll" 2>/dev/null
done

echo "== hash-join hand-predication (guard synthesis by hand) =="
$HB/opt -S --passes=instnamer "$OUT/hashjoin_canon.ll" -o "$OUT/hashjoin_pred_in.ll"
python3 "$R/e_bdlgen_pred.py" "$OUT/hashjoin_pred_in.ll" "$OUT/hashjoin_pred.ll"
EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/hashjoin_pred.ll" "$OUT/hashjoin_pred_canon.ll" --no-bdl 2>> "$OUT/hashjoin_bdl_log.txt" || true
EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/hashjoin_pred.ll" "$OUT/hashjoin_pred_bdl8.ll" 8  2>> "$OUT/hashjoin_bdl_log.txt" || true
EBDL_VERBOSE=1 "$R/e_bdl_driver" "$OUT/hashjoin_pred.ll" "$OUT/hashjoin_pred_bdl16.ll" 16 2>> "$OUT/hashjoin_bdl_log.txt" || true
/usr/bin/clang -O2 -arch arm64 -o "$OUT/hashjoin_pred_canon_bin" "$OUT/hashjoin_pred_canon.ll" 2>/dev/null
/usr/bin/clang -O2 -arch arm64 -o "$OUT/hashjoin_pred_bdl8_bin"  "$OUT/hashjoin_pred_bdl8.ll"  2>/dev/null
/usr/bin/clang -O2 -arch arm64 -o "$OUT/hashjoin_pred_bdl16_bin" "$OUT/hashjoin_pred_bdl16.ll" 2>/dev/null

echo "== pass accept/reject summary =="
grep -hE "transformed nest|rejected" "$OUT"/*_bdl_log.txt | sort | uniq -c
echo "OK: binaries in $OUT"
