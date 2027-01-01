#!/bin/bash
# e_bdlgen_run.sh — measurement run for the E-BDL generalization falsifier.
# Campaign protocol (phase5/x3_pinned_rerun.md + D8/EV-1 conventions):
#   - QoS clamp USER_INTERACTIVE in-process (EV-1); run under taskpolicy -c utility
#   - build untimed, warm cache, sink printed to stderr every rep
#   - 7 reps, arms INTERLEAVED with order rotated per rep (D8 drift rule)
#   - one timed rep per process launch
#   - fail-closed: if ANY sink differs from the first rep's, abort nonzero
# usage: e_bdlgen_run.sh [reps] [runid]
#   stdout: CSV "arm,rep,cpu_ms,wall_ms"
#   /tmp/e_bdlgen/sinks_<runid>.csv: "arm,rep,sink"
set -e
R="$(cd "$(dirname "$0")" && pwd)"
REPS=${1:-7}
RUNID=${2:-run}
OUT=/tmp/e_bdlgen
SINKLOG=$OUT/sinks_$RUNID.csv
: > "$SINKLOG"

# arm name | binary | arm arg   (order = run order base; rotated per rep)
ARMS=(
  "hj_naive|$OUT/hj_c|naive"
  "hj_sel|$OUT/hj_c|sel"
  "hj_manual8|$OUT/hj_c|manual8"
  "hj_manual16|$OUT/hj_c|manual16"
  "hj_canon|$OUT/hashjoin_canon_bin|naive"
  "hj_canonp|$OUT/hashjoin_pred_canon_bin|naive"
  "hj_bdlp8|$OUT/hashjoin_pred_bdl8_bin|naive"
  "hj_bdlp16|$OUT/hashjoin_pred_bdl16_bin|naive"
  "bfs_naive|$OUT/bfs_c|naive"
  "bfs_pf|$OUT/bfs_c|pf"
  "bfs_batch8|$OUT/bfs_c|batch8"
  "bfs_batch16|$OUT/bfs_c|batch16"
  "bfs_gather8|$OUT/bfs_c|gather8"
  "bfs_gather16|$OUT/bfs_c|gather16"
  "bfs_bdlg8|$OUT/bfs_bdl8_bin|gather8"
  "bfs_bdlg16|$OUT/bfs_bdl16_bin|gather16"
)
N=${#ARMS[@]}

echo "arm,rep,cpu_ms,wall_ms"
HJREF=""; BFSREF=""   # per-harness sink gates (different workloads)
for ((r=0; r<REPS; r++)); do
  for ((i=0; i<N; i++)); do
    a=$(( (i + r) % N ))                      # rotate order per rep (D8 rule)
    IFS='|' read -r name bin arg <<< "${ARMS[$a]}"
    RES=$("$bin" "$arg" "$r" 2>"$OUT/sink.tmp")
    SINK=$(sed 's/sink=//' "$OUT/sink.tmp")
    case "$name" in
      hj_*) if [ -z "$HJREF" ]; then HJREF=$SINK; fi
            if [ "$SINK" != "$HJREF" ]; then
              echo "SINK MISMATCH: arm $name rep $r sink $SINK expected $HJREF" >&2; exit 1; fi ;;
      bfs_*) if [ -z "$BFSREF" ]; then BFSREF=$SINK; fi
             if [ "$SINK" != "$BFSREF" ]; then
               echo "SINK MISMATCH: arm $name rep $r sink $SINK expected $BFSREF" >&2; exit 1; fi ;;
    esac
    echo "$name,$r,$SINK" >> "$SINKLOG"
    echo "$name,$(echo "$RES" | cut -d, -f2-)"
  done
done
echo "sink gate OK: all $((REPS * N)) reps, per-harness gates passed" >&2
