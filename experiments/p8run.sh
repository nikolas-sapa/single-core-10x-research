#!/bin/bash
# P8-XS2 driver. Usage: p8run.sh <session> <stage>
#   stage=scaled : 4 fams x 3 regs x 5 batches x 5 arms, NV=200704 (plus batch-0 state rows)
#   stage=full   : full-scale (NV=1999396/NE~1e7) confirmations
# Fail-closed: any verify failure aborts everything (exit 1).
set -u
SESS=$1; STAGE=$2
DIR=/Users/nikolassapalidis/single-core-10x-research
EX=$DIR/experiments
RAW=$DIR/phase7/raw/p8_xs2
mkdir -p "$RAW/logs"
if [ "$STAGE" = full ]; then
  BIN=$EX/p8xs2_full
  FAMS="r sf road mesh"; REGS="mix"; BATCHES="1000"
  ARMS_FULL="A B S"
else
  BIN=$EX/p8xs2
  FAMS="r sf road mesh"; REGS="mix dec ins"; BATCHES="1 10 100 1000 10000"
fi
CSV=$RAW/runs_s$SESS$([ "$STAGE" = full ] && echo _full).csv
VLOG=$RAW/verify_s$SESS$([ "$STAGE" = full ] && echo _full).log
touch "$CSV" "$VLOG"

run() { # arm fam reg batch rep seq
  local a=$1 f=$2 r=$3 b=$4 p=$5 sq=$6
  echo "=== run arm=$a fam=$f reg=$r b=$b rep=$p seq=$sq sess=$SESS ===" >> "$RAW/logs/drv_s$SESS.log"
  taskpolicy -c utility "$BIN" --arm "$a" --fam "$f" --reg "$r" --batch "$b" \
      --rep "$p" --sess "$SESS" --seq "$sq" --mode time --warm 1 \
      >> "$CSV" 2> >(grep -E '^INIT|^pass' >> "$RAW/logs/tim_s$SESS$([ "$STAGE" = full ] && echo _full).log")
  local rc=$?
  if [ $rc -ne 0 ]; then echo "DRIVER: time run failed rc=$rc arm=$a fam=$f b=$b" >&2; exit 3; fi
}

ver() { # arm fam reg batch rep  — fail-closed
  local a=$1 f=$2 r=$3 b=$4 p=$5
  taskpolicy -c utility "$BIN" --arm "$a" --fam "$f" --reg "$r" --batch "$b" \
    --rep "$p" --sess "$SESS" --mode verify --warm 0 \
    >> "$VLOG" 2>&1
  local rc=$?
  if [ $rc -ne 0 ]; then echo "DRIVER: VERIFY FAILED arm=$a fam=$f reg=$r b=$b rep=$p sess=$SESS — aborting" >&2; exit 1; fi
}

armorder() { # rep -> prints 10 arms in ABBA-ish order
  if [ $(( $1 % 2 )) -eq 0 ]; then echo "A B S 5 2 2 5 S B A";
  else echo "B A S 5 2 2 5 S A B"; fi
}

if [ "$STAGE" = "scaled" ]; then
  # state-maintenance rows (batch 0): A and B only, mix, one set
  for f in $FAMS; do
    for rep in 0 1 2 3 4 5 6; do
      for a in A B; do
        taskpolicy -c utility "$BIN" --arm $a --fam $f --reg mix --batch 0 \
          --rep $rep --sess $SESS --seq 0 --mode time --warm 0 >> "$CSV" 2>/dev/null || exit 3
      done
    done
  done
  for f in $FAMS; do
    for r in $REGS; do
      for b in $BATCHES; do
        for rep in 0 1 2 3 4 5 6; do
          ver B "$f" "$r" "$b" $rep
          ver S  "$f" "$r" "$b" $rep
          ver 5  "$f" "$r" "$b" $rep
          ver 2  "$f" "$r" "$b" $rep
          [ $rep -eq 0 ] && ver A "$f" "$r" "$b" 0
          sq=0
          for a in $(armorder $rep); do
            sq=$((sq+1))
            run "$a" "$f" "$r" "$b" "$rep" "$sq"
          done
        done
      done
    done
  done
else # full
  for f in $FAMS; do
    for b in $BATCHES; do
      for rep in 0 1 2 3 4 5 6; do
        ver B "$f" mix "$b" $rep
        ver S  "$f" mix "$b" $rep
        [ $rep -eq 0 ] && ver A "$f" mix "$b" 0
        sq=0
        for a in A B S S B A; do
          sq=$((sq+1)); run "$a" "$f" mix "$b" "$rep" "$sq"
        done
      done
    done
  done
  # scale-transfer extras on family r
  for b in 100 100000; do
    for rep in 0 1 2 3 4 5 6; do
      ver B r mix "$b" $rep; ver S r mix "$b" $rep
      [ $rep -eq 0 ] && ver A r mix "$b" 0
      sq=0
      for a in A B S S B A; do sq=$((sq+1)); run "$a" r mix "$b" "$rep" "$sq"; done
    done
  done
fi
echo "DRIVER DONE sess=$SESS stage=$STAGE"
