#!/bin/zsh
# f1_run_s3.sh — third, time-separated session per cell (session-independence check)
set -e
cd "$(dirname "$0")"
OUT=/Users/nikolassapalidis/single-core-10x-research/phase7/raw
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
      wait_quiet
      echo "=== form=$form variant=$variant mode=$mode session=s3 $(date +%H:%M:%S) ==="
      taskpolicy -c utility ./f1_$variant $mode s3 $variant $form \
        > $OUT/p7xf1_${form}_${variant}_${mode}_s3.csv
      tail -1 $OUT/p7xf1_${form}_${variant}_${mode}_s3.csv
    done
  done
done
echo S3 DONE
