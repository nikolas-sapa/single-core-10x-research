#!/bin/bash
# e_s2_sc_run.sh — P7-X-S2 scaled-triple driver (Arm C pricing sub-experiment).
# usage: e_s2_sc_run.sh OUTCSV
# Scaled design point: NV=2e5, NE=1e6 (NV/25 pool). Dec regime (insertions
# only — the regime where the demand-driven encoding is exact; see report).
# Single-pass protocol (declared in the report): no self-warm pass; timed
# region = the 40-epoch stream after untimed construction; paired per-rep
# ratios across arms A/B/C with identical seeded streams (same rep seed).
# Order per rep: A B C C B A (order-decorrelated palindrome).
# Gates: per-epoch from-scratch oracle in a separate --verify 1 run per
# (arm, ratio, rep) — fail closed; C's gate via its own --verify 1 pass.
set -u
OUT="$1"
cd "$(dirname "$0")"
: > "$OUT"
for ri in 2 3 4; do
  for rep in 0 1 2 3 4 5 6; do
    for arm in A B C C B A; do
      if [ "$arm" = "C" ]; then
        taskpolicy -c utility /tmp/s2c/s2armc/target/release/s2armc \
          --ratio $ri --rep $rep --mode dec --epochs 40 --verify 0 >> "$OUT" 2>> "${OUT}.log" \
          || { echo "RUN FAIL sc ri$ri rep$rep C"; exit 1; }
      else
        taskpolicy -c utility ./e_s2_sc --arm $arm --ratio $ri --rep $rep \
          --edits dec --warm 0 --mode time >> "$OUT" 2>> "${OUT}.log" \
          || { echo "RUN FAIL sc ri$ri rep$rep $arm"; exit 1; }
      fi
    done
    # fail-closed verification (deterministic replay of the timed computation)
    for arm in A B; do
      taskpolicy -c utility ./e_s2_sc --arm $arm --ratio $ri --rep $rep \
        --edits dec --warm 0 --mode verify > /dev/null 2>> "${OUT}.vlog" \
        || { echo "VERIFY FAIL sc ri$ri rep$rep $arm"; exit 1; }
    done
    taskpolicy -c utility /tmp/s2c/s2armc/target/release/s2armc \
      --ratio $ri --rep $rep --mode dec --epochs 40 --verify 1 > /dev/null 2>> "${OUT}.vlog" \
      || { echo "VERIFY FAIL sc ri$ri rep$rep C"; exit 1; }
  done
done
echo "SCALED TRIPLE COMPLETE (all gates green)"
