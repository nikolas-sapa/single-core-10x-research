#!/bin/bash
# p8_bdl2_arm_build.sh — build every arm binary for the E-BDL2 measurement.
# C arms: Apple clang -O2. .ll arms: Apple clang 21 -O0 -emit-llvm, textually
# repaired for the LLVM 18 parser (captures(none) / inbounds nuw — dated
# amendment 1), then p8_bdl2_driver (canon / K x guard) then Apple clang -O2
# on the transformed .ll. Same two-step pipeline as E-BDL-GEN's measured one.
set -e
R="$(cd "$(dirname "$0")" && pwd)"
B=/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks
OUT=/tmp/p8
mkdir -p "$OUT"

fixll() { sed -e 's/ captures(none)//g' -e 's/inbounds nuw/inbounds/g' "$1" > "$2"; }
bin() { /usr/bin/clang -O2 -arch arm64 -o "$1" "$2" 2>/dev/null; }

echo "== C builds =="
/usr/bin/clang -O2 -arch arm64 -o "$OUT/chase_c" "$R/e_bdl_chase.c"
/usr/bin/clang -O2 -arch arm64 -o "$OUT/hj_c"  "$B/e_bdlgen_hashjoin.c"
/usr/bin/clang -O2 -arch arm64 -o "$OUT/bfs_c" "$B/e_bdlgen_bfs.c"

echo "== IR emission + repair =="
for k in chase hashjoin bfs; do
  case $k in
    chase) SRC=$R/e_bdl_chase.c ;;
    *)     SRC=$B/e_bdlgen_$k.c ;;
  esac
  /usr/bin/clang -O0 -arch arm64 -Xclang -disable-O0-optnone -S -emit-llvm \
      -o "$OUT/${k}_raw.ll" "$SRC"
  fixll "$OUT/${k}_raw.ll" "$OUT/${k}_in.ll"
done

echo "== chase: canon + bdl2 (branchy) K=8/16 + OLD pass cross-check =="
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/chase_in.ll" "$OUT/chase_canon.ll" --no-bdl 2> "$OUT/chase_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/chase_in.ll" "$OUT/chase_br8.ll"  8 branchy  2>> "$OUT/chase_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/chase_in.ll" "$OUT/chase_br16.ll" 16 branchy 2>> "$OUT/chase_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/e_bdl_driver"   "$OUT/chase_in.ll" "$OUT/chase_old8.ll" 8        2>> "$OUT/chase_bdl2_log.txt" || true
bin "$OUT/chase_canon_bin"   "$OUT/chase_canon.ll"
bin "$OUT/chase_br8_bin"     "$OUT/chase_br8.ll"
bin "$OUT/chase_br16_bin"    "$OUT/chase_br16.ll"
bin "$OUT/chase_old8_bin"    "$OUT/chase_old8.ll"

echo "== hash-join: canon + branchy K=4/8/16/32 + select K=8/16 =="
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_canon.ll" --no-bdl 2> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_br4.ll"  4 branchy  2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_br8.ll"  8 branchy  2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_br16.ll" 16 branchy 2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_br32.ll" 32 branchy 2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_sel8.ll" 8 select   2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_sel16.ll" 16 select 2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_par25.ll" 16 partial25 2>> "$OUT/hj_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/hashjoin_in.ll" "$OUT/hj_par50.ll" 16 partial50 2>> "$OUT/hj_bdl2_log.txt"
bin "$OUT/hj_canon_bin"  "$OUT/hj_canon.ll"
bin "$OUT/hj_br4_bin"    "$OUT/hj_br4.ll"
bin "$OUT/hj_br8_bin"    "$OUT/hj_br8.ll"
bin "$OUT/hj_br16_bin"   "$OUT/hj_br16.ll"
bin "$OUT/hj_br32_bin"   "$OUT/hj_br32.ll"
bin "$OUT/hj_sel8_bin"   "$OUT/hj_sel8.ll"
bin "$OUT/hj_sel16_bin"  "$OUT/hj_sel16.ll"
bin "$OUT/hj_par25_bin"  "$OUT/hj_par25.ll"
bin "$OUT/hj_par50_bin"  "$OUT/hj_par50.ll"

echo "== BFS: canon + bdl2 on the one ACCEPT loop (gather) =="
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/bfs_in.ll" "$OUT/bfs_canon.ll" --no-bdl 2> "$OUT/bfs_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/bfs_in.ll" "$OUT/bfs_g8.ll"  8 branchy 2>> "$OUT/bfs_bdl2_log.txt"
EBDL_VERBOSE=1 "$R/p8_bdl2_driver" "$OUT/bfs_in.ll" "$OUT/bfs_g16.ll" 16 branchy 2>> "$OUT/bfs_bdl2_log.txt"
bin "$OUT/bfs_canon_bin" "$OUT/bfs_canon.ll"
bin "$OUT/bfs_g8_bin"    "$OUT/bfs_g8.ll"
bin "$OUT/bfs_g16_bin"   "$OUT/bfs_g16.ll"

echo "== pass verdict summary =="
grep -hE "transformed nest|rejected" "$OUT"/*_bdl2_log.txt | sort | uniq -c
echo "OK: binaries in $OUT"
