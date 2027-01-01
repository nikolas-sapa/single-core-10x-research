#!/bin/bash
cd /Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks
R=/Users/nikolassapalidis/single-core-10x-research/phase7/raw
book() {  # mode csv sink label
  for t in 1 2 3 4 5 6 7 8; do
    while :; do l=$(sysctl -n vm.loadavg | cut -d' ' -f2); q=$(awk -v l="$l" 'BEGIN{print (l<=2.8)?1:0}'); [ "$q" = "1" ] && break; sleep 25; done
    taskpolicy -c utility ./p7ord_comp $1 > "$2" 2> "$3"
    s=$(grep -c "SINKS OK" "$3" || true)
    w=$(awk -F, 'NR>3 && $5+0 > 1.1*$4+0.001 {w++} END {print w+0}' "$2")
    ld=$(awk -F, 'NR>3 && $6+0 > 4.0 {l++} END {print l+0}' "$2")
    echo "$4 try$t: sinks=$s wallcpu=$w load=$ld"
    if [ "$s" = "1" ] && [ "$w" = "0" ] && [ "$ld" = "0" ]; then echo "$4 BOOKED"; return 0; fi
    mv "$2" "$2.try${t}_INVALID" ; mv "$3" "$3.try${t}_INVALID"; sleep 15
  done
  echo "$4 FAILED-8-TRIES"; return 1
}
book primary $R/p7ord_runs_32mb_s1.csv $R/p7ord_sinks_32mb_s1.txt 32mb-s1
book primary $R/p7ord_runs_32mb_s2.csv $R/p7ord_sinks_32mb_s2.txt 32mb-s2
book dram $R/p7ord_runs_dram_s1.csv $R/p7ord_sinks_dram_s1.txt dram-s1
book dram $R/p7ord_runs_dram_s2.csv $R/p7ord_sinks_dram_s2.txt dram-s2
echo ALLDONE
