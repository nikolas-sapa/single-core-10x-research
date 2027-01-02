#!/bin/bash
# p8_bdl2_run.sh — E-BDL2 measurement run (standing protocol, amended).
# Protocol (inherited from E-BDL-GEN + amended per the standing rules):
#   - 7 reps x 2 sessions >= 15 min apart; CPU time primary, wall secondary
#   - taskpolicy -c utility; EV-1 QoS clamp in-process (in harness)
#   - ABBA order blocks (P7-G26-1): even reps forward+reversed (A B C C B A),
#     odd reps reversed+forward (C B A A B C), rotation offset = rep index
#     (D8 drift rule retained; linear drift cancels per block)
#   - arm-adjacency deconfound (p7ord amendment): self-warm-then-time — every
#     timed invocation is preceded by ONE untimed invocation of the SAME arm
#     (process-level; p7ord did it in-process — logged as Amendment 1)
#   - sink gate fail-closed on EVERY invocation (warm and timed)
#   - vm.loadavg recorded per rep (named confound; this session's box is
#     heavily loaded — see Amendment 1)
# usage: p8_bdl2_run.sh <session-id> [reps]
# stdout: CSV "arm,rep,cpu_ms,wall_ms"; sinks -> /tmp/p8/sinks_<sid>.csv;
# load  -> /tmp/p8/load_<sid>.csv
set -e
R="$(cd "$(dirname "$0")" && pwd)"
SID=${1:-main}
REPS=${2:-7}
OUT=/tmp/p8
SINKLOG=$OUT/sinks_$SID.csv
LOADLOG=$OUT/load_$SID.csv
: > "$SINKLOG"
echo "rep,loadavg" > "$LOADLOG"

# arm name | binary | arm arg
ARMS=(
  "chase_naive|$OUT/chase_c|naive"
  "chase_manual16|$OUT/chase_c|manual16"
  "chase_canon|$OUT/chase_canon_bin|naive"
  "chase_bdl2_8|$OUT/chase_br8_bin|naive"
  "chase_bdl2_16|$OUT/chase_br16_bin|naive"
  "chase_old8|$OUT/chase_old8_bin|naive"
  "hj_naive|$OUT/hj_c|naive"
  "hj_sel|$OUT/hj_c|sel"
  "hj_manual16|$OUT/hj_c|manual16"
  "hj_canon|$OUT/hj_canon_bin|naive"
  "hj_br4|$OUT/hj_br4_bin|naive"
  "hj_br8|$OUT/hj_br8_bin|naive"
  "hj_br16|$OUT/hj_br16_bin|naive"
  "hj_br32|$OUT/hj_br32_bin|naive"
  "hj_sel8|$OUT/hj_sel8_bin|naive"
  "hj_sel16|$OUT/hj_sel16_bin|naive"
  "hj_par25|$OUT/hj_par25_bin|naive"
  "hj_par50|$OUT/hj_par50_bin|naive"
  "bfs_naive|$OUT/bfs_c|naive"
  "bfs_pf|$OUT/bfs_c|pf"
  "bfs_canon|$OUT/bfs_canon_bin|gather8"
  "bfs_bdlg8|$OUT/bfs_g8_bin|gather8"
  "bfs_bdlg16|$OUT/bfs_g16_bin|gather8"
)
N=${#ARMS[@]}
echo "arms: $N, reps: $REPS, session: $SID"

echo "arm,rep,cpu_ms,wall_ms"
for ((r=0; r<REPS; r++)); do
  LA=$(sysctl -n vm.loadavg | sed 's/[{ }]//g')
  echo "$r,$LA" >> "$LOADLOG"
  # ABBA block with rotation: even rep = fwd+rev, odd rep = rev+fwd
  BASE=()
  for ((i=0; i<N; i++)); do BASE+=( $(( (i + r) % N )) ); done
  SEQ=()
  if (( r % 2 == 0 )); then
    for a in "${BASE[@]}"; do SEQ+=( $a ); done
    for ((i=N-1; i>=0; i--)); do SEQ+=( ${BASE[$i]} ); done
  else
    for ((i=N-1; i>=0; i--)); do SEQ+=( ${BASE[$i]} ); done
    for a in "${BASE[@]}"; do SEQ+=( $a ); done
  fi
  for a in "${SEQ[@]}"; do
    IFS='|' read -r name bin arg <<< "${ARMS[$a]}"
    # self-warm: one untimed invocation of the SAME arm immediately before
    WRES=$(taskpolicy -c utility "$bin" "$arg" "$r" 2>"$OUT/sink.tmp")
    WSINK=$(sed 's/sink=//' "$OUT/sink.tmp")
    RES=$(taskpolicy -c utility "$bin" "$arg" "$r" 2>"$OUT/sink.tmp")
    SINK=$(sed 's/sink=//' "$OUT/sink.tmp")
    echo "$name,$r,$WSINK" >> "$SINKLOG"
    echo "$name,$r,$SINK" >> "$SINKLOG"
    case "$name" in
      chase_*) REFVAR=CHASEREF ;;
      hj_*)    REFVAR=HJREF ;;
      bfs_*)   REFVAR=BFSREF ;;
    esac
    for s in "$WSINK" "$SINK"; do
      if [ -z "${!REFVAR}" ]; then
        declare "$REFVAR=$s"
      elif [ "$s" != "${!REFVAR}" ]; then
        echo "SINK MISMATCH: arm $name rep $r sink $s expected ${!REFVAR}" >&2
        exit 1
      fi
    done
    # Harness-native format, arm-prefixed:
    #   chase arms: name,rep,wall_ms      (e_bdl_chase.c prints wall only —
    #            the SAME metric E-BDL's 1.90x was measured with)
    #   hj/bfs arms: name,rep,cpu_ms,wall_ms (CPU primary per prereg)
    echo "$name,$(echo "$RES" | cut -d, -f2-)"
  done
done
echo "sink gate OK: all reps, both invocations, per-harness gates passed" >&2
echo "chase_ref=$CHASEREF hj_ref=$HJREF bfs_ref=$BFSREF" >&2
