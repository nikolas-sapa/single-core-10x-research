#!/bin/zsh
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
for cell in "spec v2 l1" "wide v0 dram" "wide v0 l1" "wide v1 dram" "wide v1 l1" "wide v2 dram" "wide v2 l1"; do
  set -- ${=cell}
  form=$1; variant=$2; mode=$3
  wait_quiet
  echo "=== form=$form variant=$variant mode=$mode session=s3 $(date +%H:%M:%S) ==="
  taskpolicy -c utility ./f1_$variant $mode s3 $variant $form > $OUT/p7xf1_${form}_${variant}_${mode}_s3.csv
  tail -1 $OUT/p7xf1_${form}_${variant}_${mode}_s3.csv
done
echo S3B DONE
