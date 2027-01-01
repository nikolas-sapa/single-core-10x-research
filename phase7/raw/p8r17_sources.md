# P8-R17 raw search log (kept as campaign raw artifact source)

Queries run (web_search), all successful, 2027-01 session:
1. QEMU XBZRLE compression live migration numbers
2. KVM PML hardware-assisted dirty logging overhead
3. Firecracker snapshot restore lazy restore userfaultfd milliseconds
4. KSM dedup overhead scan rate COW faults
5. FastSnap microVM snapshot dirty pages
6. post-copy vs pre-copy Hines convergence numbers
7. Hyper-V live migration compression SMB Direct RDMA
8. QEMU multifd zstd/QPL IAA throughput
9. Dejavu / Snowflock VM fork numbers
10. REAP record-and-prefetch working set numbers
11. QEMU dirty bitmaps incremental backup qcow2
12. Fortunas KVM VM forking
13. Sabre OSDI 2024 snapshot compression numbers
14. Firecracker snapshot memcpy domination
15. Checp content-based page sharing checkpoints

Key extracted numbers with sources:
- XBZRLE: sustained 2–2.5 GB/s delta encoding on typical workloads; default cache 64 MB; overflow → full page sent. [VENDOR] QEMU docs devel/migration/xbzrle.html; original patch series v17 (Ben-Hur, IBM).
- PML: hardware logs dirty GPAs into 512-entry buffer on EPT A/D bit set; avoids first-write VM exit; ~no measurable overhead (arXiv:2001.09991, PML study/improvement for working-set estimation, [ACADEMIC]). KVM docs (dedekind-share dirty-page-tracking notes) confirm design.
- Firecracker: snapshot create = full memcpy of guest memory, latency ∝ RAM / memcpy bandwidth [VENDOR, docs/snapshotting/snapshot-support.md]. Restore = MAP_PRIVATE mmap + (optionally) UFFD lazy page serving; restore latency tens of ms, does not scale with RAM; practitioner reports 25.8 ms restore, warm-path ≤40 ms snapshot step, p50 <200 ms request-to-serve [VENDOR blogs — weak, practitioner-grade].
- Sabre (OSDI'24, Lazarev et al., Cornell): IAA DEFLATE compression of microVM snapshots up to 4.5× ratio, negligible decompression cost; restore (memory restoration) sped up up to 55% (70% synthetic); cold start −~20%. [ACADEMIC]
- REAP (ASPLOS'21, Ustiugov et al., EPFL): 76–99% page overlap across invocations/inputs; record+prefetch of working set → 1.04–9.7× faster invocations, 3.7× avg. [ACADEMIC]
- IAA/QPL in QEMU multifd (Intel patch series 2023–24, merged): 1 IAA device = 4 GB/s compress, 30 GB/s decompress; multifd 2 channels measured ~60 Gbps aggregate (CPU-bound, ~100% per-channel CPU). [VENDOR patch series + qemu.org docs]
- KSM: dedup via scan+COW; >70% of mergeable pages modified under aggressive workloads (CMD paper, ICT/CAS 2022); scan overhead the dominant cost; COW faults add latency (kernel docs). KSM++ (RESOLVE'12) / XLH (ATC'13) reduce scan cost via hints. [ACADEMIC]
- Checp / content-based sharing for checkpoints: up to 86% stored-checkpoint-data reduction for some VM types (SoCC'13 lineage, Zhang et al. ATC'13 paper "Endure"/related; VMware checkpoint restoration). [ACADEMIC — exact title attribution mixed across sources; treat 86% as class-level, single-paper]
- Hines & Deshpande post-copy (ACM SIGOPS OSR 2009): pre-copy non-convergence example — dirty rate 1200 MB/s, 2.4 GB working set, 1 Gb/s link ⇒ never converges; forced switch after 18.408 s, 18,408 MB transferred = 4.6× VM memory, downtime ~2.408 s. Post-copy: demand-paged, bounded downtime independent of dirty rate. [ACADEMIC]
- Snowflock (EuroSys'09/TOCS'10): VM fork clone ≈800 ms to a running clone; clones generate their own working set, so most state never fetched. [ACADEMIC]
- Hyper-V live migration: SMB Direct/RDMA = near-zero CPU, near wire speed at ≥10 GbE; compression only wins on bottlenecked links (<10 GbE) and costs CPU; TCP/IP fallback. Production checkpoints use VSS/saved-state (two checkpoint families). [VENDOR docs/practitioner — no peer-reviewed numbers found]
- QEMU dirty bitmaps: persisted in qcow2, drive-backup sync:incremental, migrated with VM; libvirt creates checkpoint bitmaps before overlay writes. [VENDOR docs — mechanism-level]
- FastSnap (arXiv 2206.04026, Zhang et al. 2022): hybrid dirty-page-tracked snapshot for microVMs; restores only changed pages since base. [ACADEMIC — found via secondary mentions; numbers not re-extracted this session]
- Fortunas (KVM forks): primary not retrieved this session; NOT used as numeric evidence.

Deconfliction notes: no prior DB entry found for VM snapshot/resume domain in the sampled reports read (P7-R9 header table read in full; targeted reads only). Assignment text explicitly places this as a NEW domain (P8-R17).
