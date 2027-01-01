#!/bin/bash
# e_bdl_run.sh — measurement run for the BatchedDependentLoad prototype.
# Campaign protocol (phase5/x3_pinned_rerun.md + D8/EV-1 clamp conventions):
#   - QoS clamp USER_INTERACTIVE set in-process (macOS has no hard pinning;
#     named confound, as in c2/c4/c5)
#   - build untimed, warm cache, sink printed to stderr every rep
#   - 7 reps, arms INTERLEAVED with order rotated per rep (D8 drift rule)
#   - one timed rep per process launch (identical process overhead per arm)
# usage: e_bdl_run.sh [reps] [runid]
#   stdout: CSV "arm,rep,ms"
#   stderr: CSV "arm,rep,sink" (must be constant across all reps and arms)
set -e
R="$(cd "$(dirname "$0")" && pwd)"
REPS=${1:-7}
RUNID=${2:-run}
SINKLOG=/tmp/e_bdl_sinks_$RUNID.csv

/usr/bin/clang -O2 -arch arm64 -o /tmp/e_bdl_bench_naive  "$R/e_bdl_chase_naive.ll" 2>/dev/null
/usr/bin/clang -O2 -arch arm64 -o /tmp/e_bdl_bench_bdl    "$R/e_bdl_chase_bdl.ll"   2>/dev/null
/usr/bin/clang -O2 -arch arm64 -o /tmp/e_bdl_bench_manual "$R/e_bdl_chase.c"        2>/dev/null

ARMS=(naive bdl8 manual8 manual16)
BINS=(/tmp/e_bdl_bench_naive /tmp/e_bdl_bench_bdl /tmp/e_bdl_bench_manual /tmp/e_bdl_bench_manual)
ARGS=(naive bdl8 manual8 manual16)

echo "arm,rep,ms"
for ((r=0; r<REPS; r++)); do
  N=${#ARMS[@]}
  for ((i=0; i<N; i++)); do
    a=$(( (i + r) % N ))                      # rotate order per rep (D8 rule)
    OUT=$("${BINS[$a]}" "${ARGS[$a]}" "$r" 2>/tmp/e_bdl_sink.tmp)
    SINK=$(sed 's/sink=//' /tmp/e_bdl_sink.tmp)
    echo "${ARMS[$a]},$r,$SINK" >> "$SINKLOG"
    echo "$OUT" | awk -F, '{print $1","$2","$3}'
  done
done
