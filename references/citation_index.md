# Citation Index and Evidence Notes

Maps every citation tag used in this repository to its source, verification status,
and where it is used. Verification legend:
- **V** = verified against publisher/author page during this project
- **P** = well-known canonical source; verify before external publication
- **U** = unverified claim found in secondary press; use only as leads

| Tag | Source | Status | Used in |
|---|---|---|---|
| DEN-1 | Dennard et al., IEEE JSSC 9(5), 1974 | P | baseline, semiconductor, power model |
| WALL-91 | Wall, ASPLOS 1991, ILP limits | P | microarchitecture, papers list |
| PAL-1 | Palacharla et al., ISCA 1997 | P | baseline, microarchitecture |
| INTEL-1 | Intel Optimization Reference Manual, order 248966 | P | baseline (mispredict penalty), pipeline |
| AGNER-1 | Fog, microarchitecture guide, 2024 edition | P | baseline (ROB, caches, widths) |
| 7CPU-1 | 7-cpu.com Skylake latency tables | U→verify | baseline (cache/DRAM latencies); community measurements, widely used, not peer-reviewed |
| ARK-1/2 | Intel ARK product pages (6700K, 13900KS) | V (2025-12) | baseline (frequency), power model calibration |
| AMD-1/2 | AMD Zen 4 / Zen 5 presentations (Hot Chips 2022/2024) | P | baseline cross-checks |
| GB5-1 | Geekbench 5 result database (M1 vs i7-1068NG7) | V (2025-12, secondary) | baseline |
| DOU-1 | Doumergue, "Apple Silicon Microarchitecture," 2021 | U (independent analysis, well-regarded) | existing_architectures, microarchitecture |
| HEN-1 | Hennessy & Patterson, 6th ed., 2017 | P | everywhere |
| WUL-1 | Wulf & McKee, CAN 23(1), 1995 | P | memory wall |
| MUTLU-03 | Runahead, HPCA 2003 | V (2025-12, author copy) | runahead, models |
| CRISTAL-04 | Out-of-order commit processors, HPCA 2004 | V (2025-12) | windows, models |
| BINGO-19 | Bingo, HPCA 2019 | V (2025-12, IEEE/GitHub) | prefetch, models |
| PYTHIA-21 | Pythia, MICRO 2021 | P | prefetch, models |
| SEZNEC-06 | TAGE, JILP 8, 2006 | P | branch prediction |
| CBP-14 | TAGE-SC-L CBP-4 win, 2014 | P | branch prediction |
| BURGER-04 / SANK-07 | EDGE/TRIPS, IEEE Computer 2004 / IEEE Micro 2007 | P | dataflow, proposals |
| SWANSON-03 | WaveScalar, ISCA 2003 | P | dataflow |
| PRABH-17 | Plasticine, ISCA 2017 | P | CGRA |
| LIPASTI-96 | Value prediction, MICRO 1996 | P | value prediction controversy |
| WILL-09 | Roofline, CACM 52(4), 2009 | P | roofline model |
| LATTNER-04 | LLVM, CGO 2004 | P | compiler |
| BOLT-19 | BOLT, CGO 2019 | P (author list flagged in bib) | compiler, software |
| SAK-1 | Sakurai & Newton, JSSC 25(2), 1990 | P | power model |
| HOROWITZ-14 | ISSCC 2014 energy | P | semiconductor, software |
| IRD-1 | IEEE IRDS 2023 | P | semiconductor roadmap |
| SPEC-1 | SPEC CPU 2017 | P | benchmarks |
| INTEL-18A | Intel newsroom: Panther Lake on 18A (2024–25) | V (2025-12) | semiconductor |
| SAMSUNG-GAA | Samsung SF3E production + yield press (2022–24) | U (press numbers contested) | semiconductor, industry research |
| AMD-X3D | AMD 3D V-Cache briefings 2022–2024 | P | stacked cache evidence |
| UPMEM | UPMEM PIM; third-party benchmark studies 2021–23 | P (numbers vary by study) | memory hierarchy, experimental |
| ISCAS-20 | In-cache compute (Seshadri & Mutlu tutorial class) | P | memory, experimental |

## Policy

Any number quoted without a tag or without being produced by `modeling/scripts/`
is a defect — if you find one, file it. Press-derived numbers (U) never back
headline claims.

## Volume II tags (multipath family + security costs)

| Tag | Source | Status | Used in |
|---|---|---|---|
| WISH-05 | Kim, Mutlu, Stark, Patt, MICRO 2005 | P | compendium vol2 MP5; cpi_model |
| DPIP-02 | Aragón et al., ICS 2002 | P | vol2 MP4 |
| LDP-97 | Tyson/Lick/Farrens, UMich TR-346, 1997 | P | vol2 MP3 |
| UHT-TAX | Uht multipath-execution taxonomy/chapter | P | vol2 §13 |
| INVISI-18 | InvisiSpec, MICRO 2018 (−21–80% vs fence −74–246%) | V | vol2 X2 |
| CLEANUP-19 | CleanupSpec, MICRO 2019 (−5.1% avg, <1 KB/core) | V | vol2 X3; cpi_model SECURITY_TAX |
| SPECASAN-25 | SpecASan, ISCA 2025 (−1.8–2.6%) | P | vol2 X4 |
| DARK-MATTER | Agner Fog instruction tables; Intel manual; Haswell DSB anomaly (2013) | P | vol2 §15 |
| EMRAM | foundry embedded-MRAM documentation | P | vol2 Y1 |
| OPTANE-END | Intel Optane discontinuation, 2022 | P | vol2 Y2 negative datum |
| UCIe | UCIe specification, 2022+ | P | vol2 Z1 |

## Deep-dive expansion tags (2025-12 second pass)

| Tag | Source | Status | Used in |
|---|---|---|---|
| HP-2019 | Hennessy & Patterson, CACM 62(2) 2019 (Turing lecture) | V | prior_work_on_10x |
| CPUDB-12 | Danowitz et al., ACM Queue 2012 | P | prior_work_on_10x |
| ETIEMBLE-18 | Etiemble, arXiv 1803.00254, 2018 | P | prior_work_on_10x |
| BP-NOT-SOLVED-21 | Lin et al., ISCA 2021 (arXiv:1906.08170): 8→64KB TAGE-SC-L only +2.7% IPC; server mispredict waste 3.6–20% (avg 9.2%) | V | microarchitecture, compendium B1 |
| LOADSLICE-15 | Carlson et al., ISCA 2015 | V | niche_techniques, compendium S4 |
| FSLICE-22 | Forward Slice Core, ACM TOCS 2022 | V (venue) / P (authors to verify) | compendium S5 |
| CPR-03 | Akkary, Rajwar, Srinivasan, MICRO 2003 | V | niche_techniques, compendium S2 |
| KILO-06 | Pericaş, Jiménez et al., HPCA 2006 | V | compendium S3 |
| CRA-16 | Hashemi, Mutlu, Patt, MICRO 2016 (43.3% weighted speedup, their eval) | V | compendium P7 |
| IMPICA-16 | Hsieh et al., ICCD 2016 | V | compendium P8 |
| MORPH-12 | Khubaib et al., MICRO 2012 (22% claim, their eval) | V | compendium E6 |
| MULTI-95 | Sohi et al., ISCA 1995 | P | niche boundary ruling |
| BR-RUNAHEAD-10 | Pruett & Patt, HPCA 2010 | P (year verify) | compendium B5 |
| TBM-22 | Tiny but Mighty, ISCA 2022 | V | compendium S6 |
| DEADUOPS-21 | Ren et al., ISCA 2021 | P | compendium F8 |
| LLBP-24 | EASE lab, MICRO 2024 | P | compendium B3 |
| FETCHBENCH-23 | ACM CCS 2023 | P | niche_techniques |
| RUPP-15 | Karl Rupp trend data | P | prior_work_on_10x |
| PREF-SURVEY-25 | arXiv 2606.09955 intelligent prefetching survey | P | niche_techniques |

Note: Pythia's Google-trace coverage (35.8%) vs Bingo's SPEC2017 coverage (62.6%)
is recorded as a calibration warning against transferring SPEC gains to real
workloads (niche_techniques §9).
