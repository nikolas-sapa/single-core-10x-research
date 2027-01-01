#!/bin/zsh
# f1_run.sh — build K=3 layout-stratified binaries (A5) and run the F1 matrix:
#   variants v0,v1,v2  x  modes dram,l1  x  forms uni,spec,wide  x  sessions s1,s2
# Sessions launch ONLY when 1-min loadavg < 12 (A6 quiet-bar). No git commands.
# Raw CSVs -> phase7/raw/. Binary hashes recorded before any launch.
set -e
cd "$(dirname "$0")"
SRV=f1_budget_falsifier.c
OUT=/Users/nikolassapalidis/single-core-10x-research/phase7/raw

cc -O2 -arch arm64 -o f1_v0 $SRV
cc -O2 -arch arm64 -falign-functions=64 -o f1_v1 $SRV
cc -O2 -arch arm64 -falign-loops=32  -o f1_v2 $SRV
shasum -a 256 f1_v0 f1_v1 f1_v2 | tee $OUT/p7xf1_binary_hashes.txt

wait_quiet() {
  while true; do
    L=$(sysctl -n vm.loadavg | awk '{print substr($2,1,length($2)-1)}')
    OK=$(echo "$L" | awk '{print ($1<12)?1:0}')
    if [ "$OK" = "1" ]; then echo "launch loadavg=$L"; return 0; fi
    echo "loadavg=$L above bar 12; waiting 60s" >&2
    sleep 60
  done
}

for form in uni spec wide; do
  for variant in v0 v1 v2; do
    for mode in dram l1; do
      for session in s1 s2; do
        wait_quiet
        echo "=== form=$form variant=$variant mode=$mode session=$session $(date +%H:%M:%S) ==="
        taskpolicy -c utility ./f1_$variant $mode $session $variant $form \
          > $OUT/p7xf1_${form}_${variant}_${mode}_${session}.csv
        tail -1 $OUT/p7xf1_${form}_${variant}_${mode}_${session}.csv
      done
    done
  done
done
echo "ALL SESSIONS DONE"
