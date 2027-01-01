#!/bin/bash
# Gated booked-session runner for P7-X-ORDER: waits until load1 <= $3, then
# runs one session of p7ord_comp under taskpolicy -c utility.
# Usage: p7ord_book.sh <dram|primary> <out_csv> <out_sinks> <maxwait_s>
set -e
cd /Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks
MODE="$1"; OUT="$2"; SINK="$3"; MAXWAIT="${4:-3600}"
arg=""; [ "$MODE" = "dram" ] && arg="dram"
waited=0
while :; do
  l=$(sysctl -n vm.loadavg | cut -d' ' -f2)
  q=$(awk -v l="$l" 'BEGIN{print (l<=3.0)?1:0}')
  if [ "$q" = "1" ]; then break; fi
  sleep 30; waited=$((waited+30))
  if [ "$waited" -ge "$MAXWAIT" ]; then echo "TIMEOUT waiting for quiet window (load1=$l)"; exit 2; fi
done
echo "start $(date +%H:%M:%S) load1=$l mode=$MODE"
taskpolicy -c utility ./p7ord_comp $arg > "$OUT" 2> "$SINK"
echo "done $(date +%H:%M:%S) exit=$? "
grep "SINKS OK" "$SINK" || echo "SINK FAIL"
l2=$(sysctl -n vm.loadavg | cut -d' ' -f2)
w=$(awk -F, 'NR>3 && $5+0 > 1.1*$4+0.001 {w++} END {print w+0}' "$OUT")
bad=$(awk -F, 'NR>3 && $6+0 > 4.0 {l++} END {print l+0}' "$OUT")
echo "post-run load1=$l2 wall/cpu-violations=$w load1>4-rows=$bad"
if [ "$w" != "0" ] || [ "$bad" != "0" ]; then echo "GATE_FAIL"; else echo "GATE_PASS"; fi
