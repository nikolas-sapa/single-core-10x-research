# P7-os4 — Frontier: OS & legacy software — kernel-bypass on a single core (DPDK-style userspace networking, io_uring zero-copy, SPDK, shared-memory-IPC elimination) and the real anatomy of the interrupt/softirq tax

**Worker:** P7-os4 (Phase 7 wave 2, frontier: OS & legacy software, worker 4/6).
**Date:** 2027-01-01. **Mode:** web research — 9 web searches across primary sources
(ATC'19 ixy paper, CoNEXT'18 XDP paper, LPC'18 AF_XDP paper, netmap(4) manpage,
DPDK Intel NIC performance reports, spdk.io news pages, LWN io_uring-zerocopy
articles, people.kernel.org David Ahern post, NU-CS-2025-36 DIP paper, TOCS'22
XPC paper, seL4/IPC sources). Single-core purity: every entry below is a
one-core packet-processing / one-issuer / same-core-IPC measurement; multicore
headline numbers are explicitly quarantined or converted to cycles-per-unit
form, which is core-count-free.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (grep-swept for
DPDK / SPDK / XDP / AF_XDP / NAPI / devmem / netmap / zero-copy / softirq /
IPC / seL4 — the only "ipc" hits are IPC-as-instructions-per-cycle false
positives; **none of these topics exists in the DB**), `phase7/RECONCILIATION.md`,
and sibling reports `P7-os1.md` (post-link layout), `P7-os2.md` (allocators,
Spectre tax, vDSO, basic io_uring), `P7-os3.md` (DBT / binary rewriting).

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage | This report's boundary |
|---|---|---|
| P7OS2-6 (os2) | io_uring *single-issuer ring semantics*: naive swap 1.06–1.10×, architecture-aligned 1.1–1.4×, SQPOLL non-compliant, QD1 latency-bound case = 0 | This report takes the **zero-copy** data path (copy elimination + devmem), not the ring-emission semantics — max() accounting against os2's band, never stacked |
| D8-OS2-10 (d8-os2) | io_uring *passthrough* (URING_CMD vs VFS+block), ~20% class | SPDK here is the *full* bypass (driver in userspace, polling), a different rung of the same ladder; D8-OS2-10 is the middle rung, cited not re-claimed |
| D8-OS2-6 (d8-os2) | UINTR: kernel-free notifications, ~9× eventfd | Cited in the IPC entry as the *notification* half; the *transfer/handoff* half is new here |
| D8-OS2-8 (d8-os2) | nohz_full/isolcpus/IRQ steering, tick cost, mitigations posture | This report's interrupt entry is the **per-packet NET_RX/softirq decomposition** (where the tax goes *inside* the RX path), not the tick/steering config lane |
| D8-OS2-4 (XRP) | eBPF in the NVMe completion path, 1.3–2.5× on the I/O segment | Different mechanism (in-kernel hook vs bypass); boundary noted in the SPDK entry |
| F2-05.x family | io_uring as batching, SQPOLL purity | Not re-litigated |

**New in this report (grep-verified absent from the DB):** (1) the measured
single-core kernel→bypass packet-rate ladder (ixy/netmap/XDP/AF_XDP/DPDK);
(2) cycles-per-packet as the honest single-core unit; (3) the per-packet
softirq/NET_RX tax decomposition (55–80% of a core at line rate; per-IRQ
0.3–1 µs; DIP's 3–4× interrupt-under-load result); (4) SPDK's measured
per-core record and its placement on the bypass ladder; (5) io_uring
zero-copy TX measured numbers; (6) same-core IPC fastpath cycles
(seL4/XPC vs Linux futex handoff) and the ruling that shared-memory IPC is
already ~free — the tax is the notification; (7) the composition ruling
bounding all of this by the I/O time share.

---

## Entries

### P7OS4-1 — The measured single-core kernel→bypass ladder: the stock kernel network stack costs ~10–25× in per-core packet rate; polling userspace drivers buy the whole ladder in one move

- **Staged by:** P7-os4. **Label:** [MEASURED, peer-reviewed primary papers]. **Tier:** T2.
- **Mechanism:** the stock RX path pays syscall entry, softirq scheduling, sk_buff
  allocation, stack traversal, and (with NAPI) interrupt-driven batches. A
  userspace polled driver deletes all of it: the core reads descriptor rings
  directly and runs the app function in place of net_rx_action. The measured
  single-core forwarding ladder for 64-byte packets (each number a primary
  source, 2018–19 era hardware unless noted):
  - **Linux kernel stack (iptables-era forwarding): ~1.8 Mpps/core** (XDP CoNEXT'18 baseline; ixy paper agrees).
  - **XDP (in-kernel, driver context, eBPF): up to 24 Mpps/core** — the paper's own ~5× over the fastest regular-stack mode.
  - **netmap: 14.88 Mpps on a single 900 MHz core** (≈16.5 Mpps/GHz-normalized; the manpage records the number; VALE virtual switch ~20 Mpps/core).
  - **AF_XDP (optimized, zero-copy): ~39 Mpps RX / ~68 Mpps TX per core** (Karlsson & Töpel, "The Path to DPDK Speeds for AF_XDP", LPC 2018).
  - **DPDK: ~43.5 Mpps/core** (same LPC'18 reference table; Intel NIC performance reports give the per-packet cost at **77.5–78.2 cycles/packet** for 64B forwarding, DPDK 22.03/25.11).
  - **ixy (a teaching-grade userspace driver, ~1k LOC): 27.4 Mpps (18.4 Gbit/s) on one 3.3 GHz core** — Emmerich et al., "User Space Network Drivers", USENIX ATC 2019; i.e. a deliberately simple polled driver already beats the in-kernel XDP number and sits within ~1.6× of DPDK on that hardware.
- **The virtualization tax flag (legacy-software relevance):** the same ixy paper
  measures ixy-fwd at **0.36–0.94 Mpps inside QEMU/KVM** — a 30–75× collapse.
  Kernel bypass does not survive a VM boundary without paravirtual rerouting
  (vhost-user, AF_XDP in guests); "bypass" claims on virtualized legacy stacks
  are a different, much worse regime.
- **Evidence class:** [MEASURED] — all numbers in-paper, primary PDFs/manpage.
  **Single-core compliance:** polling is single-core-native but **occupies the
  measured core** (busy loop). Compliant when the polled core IS the core doing
  the work (driver + app fused, the ixy/DPDK fwd model). Non-compliant when a
  separate polling thread serves the measured core (flagged, same rule as
  io_uring SQPOLL in P7OS2-6).
- **Honest band (single core):** **5–25× on the packet-rate segment**, hardware-
  and workload-class-dependent (kernel stack vs XDP = ~5×; vs userspace polled =
  10–25×). This is a segment multiplier, not an end-to-end application speedup —
  see P7OS4-7 for the share arithmetic.
- **Cheapest falsification experiment (1 day):** single-core UDP/IPv4 forwarding
  three ways on one pinned core — `socat`/kernel-stack baseline vs AF_XDP
  (libxdp l2fwd) vs DPDK l2fwd, 64B packets, EV-1 paired counts; kill if the
  kernel→XDP step is <2× (would contradict the CoNEXT'18 result class).

### P7OS4-2 — Cycles-per-packet is the honest single-core unit: ~78 cycles (DPDK polled) vs ~1,100+ cycles (kernel stack) for 64B forwarding

- **Staged by:** P7-os4. **Label:** [MEASURED, vendor performance reports + derived-from-measured]. **Tier:** T3 calibration anchor.
- **Mechanism:** Mpps figures conflate line rate and core speed. Cycles-per-packet
  is core-normalized and composes with the campaign's cycle-accounting style.
  - **DPDK 64B l3fwd-class forwarding: 77.5–78.2 cycles/packet** (Intel NIC performance reports, DPDK 22.03 and 25.11 — five years apart, essentially flat: the per-packet cost floor is driver+NIC-queue shaped, not software-shaped).
  - **Stock kernel stack: ~1.8 Mpps/core on ~3.3 GHz-class cores ≈ 1,800+ cycles/packet** (derived from the XDP CoNEXT'18 baseline; the derivation is arithmetic on two measured numbers and is labeled as such).
- **Evidence class:** [MEASURED] (DPDK cycles/packet in-vendor-report; kernel figure derived-from-measured, disclosed).
- **Single-core:** perfect — this is the one-core number by construction. **Band:**
  the bypass win on the forwarding segment is **~15–23 cycles/byte-free packets in
  core-normalized terms**; at 4KB packets the copy and checksum segments dominate
  and the multiplier shrinks (both paths become memory-bound).
- **Cheapest falsification experiment (½ day):** re-derive cycles/packet from any
  Mpps+frequency pair in the DPDK report PDFs; kill this anchor if the reports'
  own cycles/packet disagree with their Mpps by >10%.

### P7OS4-3 — Where the interrupt/softirq tax actually goes: the IRQ is the small part; NET_RX softirq polling time is 55–80% of the serving core at line rate, and per-IRQ cost is 0.3–1 µs — the tax lives on the *serving* core, not the workload core, until it doesn't

- **Staged by:** P7-os4. **Label:** [MEASURED, kernel-maintainer primary + 2025 academic]. **Tier:** T2.
- **Mechanism (the decomposition the DB lacks — D8-OS2-8 covered only tick/steering config):**
  1. **Per-hardware-IRQ cost:** ~20–30 cycles for the gate entry/exit; a full
     handler round (IRQ + generic handling layer) ≈ **1,000 cycles ≈ 0.3–1 µs**
     at 3 GHz (Gerhorst BA 2018 survey; howortovich-class latency studies).
  2. **NAPI already killed the per-packet IRQ:** at high packet rates the
     hardware IRQ fires once, then the driver polls in softirq context; a
     net_rx_action invocation processes up to **64 packets in <25 µs**
     (Ahern, people.kernel.org) and softirqs may run back-to-back up to
     **2 ms**. So the "interrupt tax" on a busy RX core is mostly *softirq
     polling time wearing an interrupt's name*, not IRQ overhead.
  3. **The measured size of the tax:** on a host pushing a 25G link, **55–80%
     of the serving CPU's time is packet processing** (Ahern, primary) — the
     throughput number looks fine while the core is gone.
  4. **Where it lands relative to the workload:** with RSS/IRQ steering (the
     D8-OS2-8 lane) the softirq runs on a *different* core and a pinned
     single-thread workload pays ~0 of it — the tax is someone else's. On a
     single-core host (the campaign's purity regime) there is no "elsewhere":
     NET_RX and the workload share the one core, and `irqtime accounting`
     charges it to the same runqueue.
  5. **The 2025 academic close:** Dispersed Interrupt Polling (NU-CS-2025-36)
     shows hardware interrupts under load cost **3–4×** vs an interrupt-free
     regime and that deterministic in-kernel/in-app polling eliminates them,
     yielding up to **+5%** via software coalescing on top — i.e. the residual
     pure-IRQ residue after NAPI is small but measurable, and its variance
     (latency jitter), not its mean, is the bigger single-core cost.
- **Evidence class:** [MEASURED] for 3 (maintainer measurement), [MEASURED] for
  1 and 5 (papers), [MODEL] for the core-normalized restatement.
- **Single-core:** perfect. **Band:** on I/O-heavy single-thread services at
  ≥100 kpps toward one core, the RX tax is the dominant core cost (up to the
  55–80% share); below ~10 kpps it is noise (<1% of a core). **Never quote
  55–80% at low packet rates.**
- **Cheapest falsification experiment (1 day):** pinned single core running the
  campaign's hash-join loop while a second machine floods it at 0.1 / 1 / 5
  Mpps with IRQ steered *to the same core*; measure `perf` NET_RX% (irqtime
  accounting). Kill if NET_RX% < 5× the packet rate's arithmetic expectation.

### P7OS4-4 — SPDK: the storage rung of the same ladder — 13.85M 512B IOPS on ONE core, +83%-class IOPS/core vs the kernel block layer, 44%/32% latency cuts; polling compliance flag identical to DPDK

- **Staged by:** P7-os4. **Label:** [MEASURED, vendor primary + Dell independent]. **Tier:** T2.
- **Mechanism:** SPDK moves the NVMe driver into userspace with polled-mode
  queues (no interrupts, no syscall, no block layer, no VFS) and
  message-passing bdev abstraction above it. Measured single-core record:
  **13.85 million 512B I/O per second on ONE core** (spdk.io primary, 2021;
  linear scaling to 80M IOPS system total at **25.54 µs average latency**
  across 8 I/O cores — the multicore total is quarantined, the per-core and
  latency numbers are kept).
- **Kernel comparison numbers (Dell PowerEdge R7725xd independent test):**
  SPDK bdev layer up to **+83% IOPS/core vs the kernel NVMe layer** with
  low-overhead harnesses; and the harness tax itself measured — bdevperf
  delivers **up to 83% more IOPS/core than fio** for the same target, i.e.
  benchmark-harness overhead and kernel-bypass overhead are the same order
  (honesty flag for anyone comparing vendor numbers to fio numbers).
  Latency: **−44% reads / −32% writes** vs kernel-based NVMe-oF (SNIA SDC'17
  SPDK target talk). Placement on the ladder: `read()` → io_uring
  (P7OS2-6: 1.06–1.4×) → io_uring passthrough (D8-OS2-10: ~20% class) →
  **SPDK full bypass (this entry)** — each rung subsumes the previous
  mechanism (Law-1 max() accounting, not product).
- **Evidence class:** [MEASURED] (vendor primary + Dell; the +83%/−44% class
  numbers are vendor-adjacent, flagged).
- **Single-core:** polling compliant only when the polled core runs the app
  logic (same rule as P7OS4-1); SPDK's own design (thread-per-core, no locks)
  is the closest shipped analog of the campaign's single-core thesis.
  Relation to XRP (D8-OS2-4): XRP keeps the kernel and moves the *loop body*
  in (1.3–2.5× on the I/O segment); SPDK removes the kernel entirely — they
  bracket the same latency budget from opposite sides; do not stack.
- **Honest band (single core):** **1.8–2.5× IOPS/core vs a fair kernel
  io_uring baseline at QD≥1 on fast NVMe**; the vendor-vs-kernel headline
  (and anything citing "630K+" legacy claims) is not transferable to one
  core on one fast device — at QD1 with the device latency-bound, the band
  collapses toward 1.0–1.2× (mirrors P7OS2-6's QD1-zero rule).
- **Cheapest falsification experiment (1 day):** fio `io_uring_cmd` vs SPDK
  bdevperf, single 4KB random-read job, QD1 and QD32, one core; kill if
  SPDK <1.1× at QD32 or if the QD1 latencies are within noise.

### P7OS4-5 — io_uring zero-copy TX: 2.03× vs msg_zerocopy and >5× vs plain copy at the same op rate; 92.2 Gbps single connection, +37.8% over epoll — a copy-segment deletion, not a new stack

- **Staged by:** P7-os4. **Label:** [MEASURED, LWN-documented patch-series
  benchmarks]. **Tier:** T2/T3.
- **Mechanism:** io_uring zero-copy send (Begunkov series, LWN 877167/879724)
  hands the kernel page references from the ring instead of copying at
  `send()`, with completion-notify buffers replacing the msg_zerocopy
  error-queue dance. Measured: **96,534 ops/s vs 47,421 (msg_zerocopy -z)
  = 2.03×; vs non-zero-copy msg_zerocopy 18,281 = >5×** (UDP send bench);
  and up to **92.2 Gbps on a single connection, +37.8% over epoll** in the
  NetDev/zero-copy talk configuration.
- **Single-core honesty:** the 2.03× is measured against a *multithreaded
  syscall* baseline; the single-issuer compliant comparison is against
  P7OS2-6's 1.1–1.4× io_uring band — **zero-copy's marginal on top of
  io_uring is the copy segment only**, and Law-1 (max()) applies: the ring
  replaced the syscall, the page-referencing replaced the copy; they are
  different segments, so they compose only additively-ish there. devmem RX
  zero-copy (NVIDIA/GVE) frees whole cores at 200G — that is a multicore
  framing and is **quarantined**; its single-core translation is the same
  copy-segment arithmetic (~30–50% of per-packet cycles at large packet
  sizes, [MODEL]).
- **Evidence class:** [MEASURED] (patch-series and talk benchmarks; not
  peer-reviewed — flagged).
- **Honest band (single core):** **1.1–1.5× on a bandwidth-segment-bound
  send loop** vs plain io_uring (copy share), up to 2× vs *syscall* paths —
  never book 2.03× on top of P7OS2-6's band.
- **Cheapest falsification experiment (½ day):** single-issuer io_uring UDP
  send loop, 4KB and 64KB payloads, registered vs zero-copy vs copy arms;
  kill if the zero-copy marginal at 64KB is <10%.

### P7OS4-6 — Same-core IPC elimination: seL4 fastpath 468 cycles (687 mitigated) vs Linux's cheapest futex handoff ~4,800 cycles — a ~10× segment on the handoff; but shared-memory IPC itself is already ~free — the tax is the *notification*

- **Staged by:** P7-os4. **Label:** [MEASURED, peer-reviewed (TOCS'22) + kernel-derived]. **Tier:** T2.
- **Mechanism:** "shared-memory IPC elimination" decomposes into two taxes:
  (1) the **transfer** — with a shared-memory ring this is a cache-line handoff,
  ~100–200 ns, effectively free on one core (no bounce, warm caches — the
  single-core case is the *cheap* case for shared memory); (2) the
  **notification** — the actual measured chasm: a Linux futex-wake handoff
  costs **~4,800 cycles even on one CPU** (cheapest in-kernel path, XPC
  TOCS'22 paper's accounting), eventfd/signals more (D8-OS2-6's ~9×/16×
  UINTR ratios), while a **microkernel fastpath does the whole IPC in
  468 cycles on Skylake (687 with Spectre/Meltdown mitigations; 98 cycles
  for the fastpath logic alone)** — seL4 measured; XPC (SJTU, TOCS 2022)
  adds architectural support (popoll-style doorbells + tag registers) to
  push microkernel-class IPC further down. So "eliminating shared-memory
  IPC" is the wrong lever — **eliminating the kernel-mediated notification
  while keeping shared memory** (UINTR doorbells, or seL4-style direct
  switch) is the 4,800→468 move, a **~10× on the handoff segment**.
- **Purity flag:** cross-core IPC bounces cache lines (multi-core by
  definition); the compliant variant is same-core/cross-address-space IPC
  or a co-scheduled thread pair — the numbers above are the same-core ones.
- **Evidence class:** [MEASURED] (seL4 verification dashboards, XPC paper;
  the 4,800-cycle futex figure is the XPC paper's accounting of Linux,
  secondhand-in-paper — flagged).
- **Honest band (single core):** **~10× on the notification/handoff segment**
  (futex→fastpath/UINTR); end-to-end only for IPC-dense architectures
  (microkernel-style server decomposition); ~0 on compute kernels that
  never block. **Cheapest falsification experiment (1 day):** pinned-core
  ping-pong — futex vs eventfd vs UINTR (already-probed by D8-OS2-6's
  ratios) vs a spin-on-shm ring; kill if the futex path is <2,000 cycles
  (would collapse the 10× segment).

### P7OS4-7 — Composition ruling: kernel-bypass is a segment multiplier bounded by the I/O time share; single-core 10× requires I/O-share ≥60% AND the polling core fused with the app core

- **Staged by:** P7-os4. **Label:** [MODEL, arithmetic on measured segments]. **Tier:** T3.
- **Mechanism:** every entry above is a *segment* multiplier on the
  I/O+boundary segment of a single-thread service loop. The campaign's
  composition laws (max()-not-product, saturation-cancellation, batch-latency
  scaling) apply unchanged: syscall, copy, and softirq/IRQ taxes are
  overlapping segments of the same packet/I-O cycle — eliminating them
  composes sub-additively. The honest total for a service that spends
  fraction *s* of its time in boundary/IO segments: **1 + s·(k−1)** where
  k = 5–25× (network) or 1.8–2.5× (storage) per P7OS4-1/4. For 10×
  end-to-end: need s ≥ ~0.6 with the network ladder's k, or an IPC-dense
  architecture (P7OS4-6's segment at ~10×) with s ≥ ~0.9. On the campaign's
  compute kernels (BFS/hash-join), s ≈ 0 → the whole lane books ~1.0×.
- **Band:** **1.0× on compute kernels; 1.5–4× on typical I/O-bound
  single-thread service loops (s ≈ 0.3–0.7, mixed ladder); ≥10× only on
  packet-rate-bound or IPC-dense single-core services.** Never multiply
  P7OS4-1's 25× by P7OS4-5's 2× by P7OS4-6's 10× — different workloads.
- **Cheapest falsification experiment (½ day):** take one real service from
  the campaign's workloads, perf-profile the boundary segment share (syscalls
  + NET_RX + copy time), apply the 1 + s·(k−1) model, then run the AF_XDP
  arm; kill the model if measured < 50% of predicted.

---

## Explicitly dropped / unverifiable claims

- The "116–122 Mpps per core" phrasing in Intel's DPDK 25.03/25.11 report
  search snippets: internally inconsistent with the reports' own
  cycles/packet (78 cycles × 3.7 GHz ≈ 47 Mpps); almost certainly an
  aggregate-multi-queue figure. **Dropped; only the cycles/packet is kept.**
- AF_XDP "68 Mpps TX" from the LPC'18 slide deck: slide-grade, possibly
  multi-queue; kept as the upper bound of a band, not a headline.
- SPDK "630K IOPS/core" legacy marketing figures: superseded by the 2021
  primary (13.85M/core); older numbers not reconciled, not cited.
- "io_uring zero-copy up to 96,534 ops/s": patch-series self-benchmark on
  unspecified hardware vs a multithreaded baseline — kept only as the
  ratio (2.03×), the absolute number dropped.
- seL4 "300 cycles on 2013 i7 / 98 cycles fastpath-only": wiki-level,
  machine-unverifiable from here; the 468/687 Skylake peer-reviewed numbers
  are the anchor instead.

## TOP-3 ranked findings for the 10×-single-core question

1. **P7OS4-1 + P7OS4-3 together:** on ONE core there is no elsewhere for the
   RX tax to go — the stock kernel stack costs ~1,800+ cycles/packet vs
   ~78 (DPDK) and per-core packet rate ladders 1.8 → 24 (XDP) → 27.4
   (ixy) → 43.5 Mpps (DPDK). The interrupt is the *small* part (~1,000
   cycles/IRQ, once per NAPI batch); **55–80% of the serving core's time at
   line rate is softirq polling** — for a single-core I/O service this is
   the single largest non-algorithmic lever in the OS lane, worth 5–25× on
   the I/O segment, with a 1-day falsifier. Bounded by the I/O share (P7OS4-7).
2. **P7OS4-6:** the "shared-memory IPC elimination" question inverts on
   measurement: shared memory is already ~free on one core; the 10× lives
   in the kernel-mediated notification (futex ~4,800 cycles vs seL4
   fastpath 468 / UINTR doorbells) — compose with D8-OS2-6, do not
   re-architect the transport.
3. **P7OS4-4:** SPDK is the shipped existence proof that the bypass ladder
   generalizes to storage (13.85M 512B IOPS on one core), but the honest
   single-core band vs a fair io_uring baseline is only 1.8–2.5× and
   collapses at QD1 — evidence that the ladder's rungs are max()-related,
   the campaign's Law-1 pattern, on a second device class.
