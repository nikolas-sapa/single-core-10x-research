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
