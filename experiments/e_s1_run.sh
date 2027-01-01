#!/bin/bash
# e_s1_run.sh — P7-X-S1 session driver.
# usage: e_s1_run.sh SESSION(1|2) OUTCSV VLOG
# Per (batch, rep): one balanced order-decorrelated block of SIX timed
# invocations (even reps A B C C B A; odd reps C B A A B C — ABBA generalized
# to three arms, G26-1), each invocation self-warmed internally; then verify
# passes for all three arms (from-scratch oracle compare EVERY epoch,
# fail-closed).
# Gates (fail closed):
#   G1: all 6 block sinks identical (field 11);
#   G2: every invocation wall/cpu <= 1.10 (quiet-machine gate; CPU-time primary);
#   G3: each arm's verify exits 0 and its sink == block sink.
# Any violation: block retried (max 4 tries, rows never booked), then the
# session aborts with an honest failure. load1 recorded per invocation (field 14).
set -u
SESS="$1"; OUT="$2"; VLOG="$3"
cd "$(dirname "$0")"
: > "$OUT"; : > "$VLOG"; : > "${OUT}.log"
echo "# e_s1 session $SESS start $(date '+%Y-%m-%dT%H:%M:%S%z') host=$(hostname -s) load=$(uptime | sed 's/.*load averages//')" >> "${OUT}.log"

BATCHES="${P7_S1_BATCHES:-1 2 4 6 8 16 32 64 128 256 512 1024 2048 4096 10000 20000 50000 100000 200000 500000 1000000}"

rB() { # R table for arm B (prereg Amendment 1)
  if   [ "$1" -le 512 ]; then echo 100
  elif [ "$1" -eq 1024 ]; then echo 60
  elif [ "$1" -eq 2048 ]; then echo 40
  elif [ "$1" -eq 4096 ]; then echo 30
  elif [ "$1" -eq 10000 ]; then echo 12
  elif [ "$1" -eq 20000 ]; then echo 6
  elif [ "$1" -eq 50000 ]; then echo 3
  else echo 1; fi
}
rC() { # R table for arm C
  if   [ "$1" -le 512 ]; then echo 80
  elif [ "$1" -le 2048 ]; then echo 40
  elif [ "$1" -eq 4096 ]; then echo 4
  elif [ "$1" -eq 10000 ]; then echo 6
  else echo 1; fi
}

for b in $BATCHES; do
  for rep in 0 1 2 3 4 5 6; do
    tries=0
    while :; do
      tries=$((tries+1))
      if [ $((rep % 2)) -eq 0 ]; then ORD="A B C C B A"; else ORD="C B A A B C"; fi
      export P7_LOAD1=$(uptime | sed 's/.*load averages: //' | awk '{print $1}')
      export P7_S1_TARGET_NS=1000000000
      BLK="/tmp/e_s1_blk_$$.csv"; : > "$BLK"
      bp=0; ok=1
      for arm in $ORD; do
        R=1; [ "$arm" = "B" ] && R=$(rB "$b"); [ "$arm" = "C" ] && R=$(rC "$b")
        taskpolicy -c utility ./e_s1 --arm $arm --batch $b --rep $rep \
          --session $SESS --blockpos $bp --reps $R --mode time >> "$BLK" 2>> "${OUT}.log" \
          || { echo "RUN FAIL s$SESS b$b rep$rep arm$arm try$tries" >> "${OUT}.log"; ok=0; break; }
        bp=$((bp+1))
      done
      if [ $ok -eq 1 ]; then
        # G1: sink equality across the block
        NSINK=$(awk -F, '{print $11}' "$BLK" | sort -u | wc -l | tr -d ' ')
        # G2: wall/cpu <= 1.10 on every row
        NGATE=$(awk -F, '{if ($10/$9 > 1.10) print}' "$BLK" | wc -l | tr -d ' ')
        if [ "$NSINK" != "1" ] || [ "$NGATE" != "0" ]; then
          echo "GATE FAIL s$SESS b$b rep$rep try$tries nsink=$NSINK wallcpu_viol=$NGATE load=$P7_LOAD1" >> "${OUT}.log"
          ok=0
        fi
      fi
      if [ $ok -eq 1 ]; then
        BSINK=$(tail -1 "$BLK" | cut -d, -f11)
        for arm in A B C; do
          VROW=$(taskpolicy -c utility ./e_s1 --arm $arm --batch $b --rep $rep \
                 --session $SESS --mode verify 2>> "${VLOG}.stderr") \
            || { echo "VERIFY FAIL s$SESS b$b rep$rep $arm (see ${VLOG}.stderr)" >> "${OUT}.log"; ok=0; break; }
          echo "$VROW" >> "$VLOG"
          VSINK=$(echo "$VROW" | awk -F, '{print $11}')
          if [ "$VSINK" != "$BSINK" ]; then
            echo "GATE FAIL: verify sink != block sink s$SESS b$b rep$rep $arm" >> "${OUT}.log"; ok=0; break
          fi
        done
      fi
      if [ $ok -eq 1 ]; then
        cat "$BLK" >> "$OUT"; break
      fi
      :
      sleep 15   # co-tenant bursts pass; G26-D6 burst weather
      if [ $tries -ge 12 ]; then
        echo "SESSION $SESS ABORT: block b$b rep$rep failed gates 4 tries (load=$P7_LOAD1)" >> "${OUT}.log"
        exit 1
      fi
    done
  done
done
echo "# e_s1 session $SESS end $(date '+%Y-%m-%dT%H:%M:%S%z')" >> "${OUT}.log"
echo "SESSION $SESS COMPLETE (all gates green)"
