#!/bin/bash
# e_s2_run.sh — P7-X-S2 session driver.
# usage: e_s2_run.sh SESSION(1|2) OUTCSV VERIFYCSV
# Per (ratio, rep): one ABBA block of 4 timed invocations (even reps A,B,B,A;
# odd reps B,A,A,B), each invocation self-warmed internally; then verify passes
# for both arms (from-scratch oracle compare EVERY epoch, fail-closed).
# Gates (fail closed): all 4 block sinks identical; each verify sink identical
# to its block sink; verify exit 0. Any violation aborts the session.
set -u
SESS="$1"; OUT="$2"; VLOG="$3"
cd "$(dirname "$0")"
: > "$OUT"; : > "$VLOG"
echo "# e_s2 session $SESS start $(date '+%Y-%m-%dT%H:%M:%S%z') host=$(hostname -s) load=$(uptime | sed 's/.*load averages//')" >> "${OUT}.log"

for ri in 0 1 2 3 4; do
  for rep in 0 1 2 3 4 5 6; do
    if [ $((rep % 2)) -eq 0 ]; then ORD="A B B A"; else ORD="B A A B"; fi
    bp=0
    for arm in $ORD; do
      taskpolicy -c utility ./e_s2 --arm $arm --ratio $ri --rep $rep \
        --session $SESS --blockpos $bp --mode time >> "$OUT" 2>> "${OUT}.log" || { echo "RUN FAIL s$SESS ri$ri rep$rep $arm"; exit 1; }
      bp=$((bp+1))
    done
    # gate 1: block sink equality (last 4 rows, field 10)
    NSINK=$(tail -4 "$OUT" | awk -F, '{print $11}' | sort -u | wc -l | tr -d ' ')
    if [ "$NSINK" != "1" ]; then echo "GATE FAIL: block sink mismatch s$SESS ri$ri rep$rep"; tail -4 "$OUT"; exit 1; fi
    BSINK=$(tail -1 "$OUT" | awk -F, '{print $11}')
    # gate 2: verify passes (oracle compare EVERY epoch, exit 1 on mismatch)
    for arm in A B; do
      VROW=$(taskpolicy -c utility ./e_s2 --arm $arm --ratio $ri --rep $rep --session $SESS --mode verify 2>> "${VLOG}.stderr") \
        || { echo "VERIFY FAIL s$SESS ri$ri rep$rep $arm (see ${VLOG}.stderr)"; exit 1; }
      echo "$VROW" >> "$VLOG"
      VSINK=$(echo "$VROW" | awk -F, '{print $11}')
      # gate 3: verify sink == block sink (deterministic replay of timed computation)
      if [ "$VSINK" != "$BSINK" ]; then echo "GATE FAIL: verify sink != block sink s$SESS ri$ri rep$rep $arm"; exit 1; fi
    done
  done
done
echo "# e_s2 session $SESS end $(date '+%Y-%m-%dT%H:%M:%S%z')" >> "${OUT}.log"
echo "SESSION $SESS COMPLETE (all gates green)"
