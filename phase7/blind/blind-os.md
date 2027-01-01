# Blind Scout Report: OS & Runtime Overhead Between Program and Metal

**Scout:** blind-os
**Date:** 2026-02-27
**Angle:** Operating systems and runtimes — the overhead the OS/runtime adds between a program and the metal, and measured ways to remove it.

---

## Method

- **Web searches performed:** 11 successful searches (2 additional attempts hit rate limits and were retried after backoff).
- **Citation chasing:** Followed search-result chains into primary sources where accessible: MIT PDOS exokernel papers (SOSP'95, SOSP'97), Arrakis (OSDI'14 / TOCS'15), Unikraft (EuroSys'21), USENIX ATC'22 managed-language study, Red Hat low-latency tuning briefs, SPDK vendor/engineering benchmarks, Brendan Gregg's KPTI measurements, Netflix KPTI tests via ZDNet, kernel-internals and independent benchmark write-ups for io_uring.
- **Blindness rule honored:** No repository conclusion files (FINDINGS_MAP, EXECUTIVE_SUMMARY, NOVELTY_DB*, SYNTHESIS*, phase2..7 dirs other than my own output, AGENTS.md) were read; no repository-specific web searches.

**Framing judgment up front (honest):** The OS adds ~100–500 ns per syscall, ~1–2 µs direct context-switch cost, and 10–100+ µs of indirect cache/TLB pollution [MEASURED]. On a pure compute-bound workload (tight loop, no I/O), OS overhead is typically a few percent — **no OS technique delivers 5–100x there**. The big multipliers live in workloads where the OS *is* the bottleneck: syscall-heavy I/O, networking, storage, server loops, and interpreted/managed runtimes. That boundary shapes every judgment below.

---

## Strongest Mechanisms

### 1. Kernel-bypass datapaths: user-space poll-mode drivers (DPDK for network, SPDK for storage)

**Mechanism:** Map the NIC/NVMe queues into user space (VFIO/UIO + IOMMU), drive the device with a polling loop instead of interrupts, use huge pages and zero-copy. Every packet or I/O crosses zero kernel boundaries; the application *is* the driver. The companion architectural move is thread-per-core shared-nothing (Seastar/ScyllaDB style): pin one thread per core, give it exclusive queues and memory, so the poll loop owns the whole core with no locks, no cache-line bouncing, no syscalls on the hot path.

**Evidence:** Linux kernel network stack saturates at ~1–5 Mpps per core; DPDK reaches 10–40+ Gbps / 100–148 Mpps per core — a **4–10x per-core throughput gain in normal deployments, up to 10–100x for small packets** [MEASURED]. SPDK delivers 4.2M IOPS on 5 cores and 50–57M IOPS on 6–12 cores; kernel QD=1 latency carries 15–25 µs of added software overhead vs <2 µs for SPDK, whose poll call itself costs ~80 ns [MEASURED, vendor + research sources]. ScyllaDB attributes stable 1M+ TPS with predictable tails to the same per-core ownership model [PRODUCTION].

**Single-core judgment:** The strongest verified OS-removal multiplier for I/O-bound work. On one core, moving a packet/IO loop from kernel to user-space polling plausibly frees 5–20x more cycles for real work. Does nothing for compute-bound code. Cost: you give up the kernel's protection, buffering, and tooling; polling burns 100% of a core.

**Honest band:** 5–50x on the I/O fraction of the workload; overall application speedup bounded by the I/O share. 0x for pure compute.

**Sources:** lbenicio.dev kernel-bypass writeup; Accton/Intel DPDK brief; Dell PowerEdge SPDK report; muratkarslioglu.com io_uring/SPDK comparison; VLDB'23 "What Modern NVMe Storage Can Do" (p2090-haas.pdf); seastar.io/shared-nothing.

---

### 2. Exokernels / library OSes: application-level resource management

**Mechanism:** Reduce the OS kernel to a minimal multiplexing layer (secure bindings, visible resource claims) and push abstractions — page tables, scheduling, IPC, buffering — into an application-tailored library OS. Applications then implement algorithms the general kernel can't know (e.g., app-specific page replacement, zero-copy IPC).

**Evidence:** The MIT exokernel papers measured primitive operations (exception handling, protected control transfer) **10–100x faster than Ultrix**, application-level VM and IPC primitives **5–40x faster**, and the Cheetah web server **up to 8x faster than the best UNIX server on the same hardware** — gains explicitly attributed to application-specific control over kernel resources [MEASURED, SOSP'95/SOSP'97].

**Single-core judgment:** The principled ancestor of every mechanism on this list. The measured 10–100x primitive speedups are real but from 1990s hardware vs a weak baseline (Ultrix); the honest end-to-end number is the 8x web server. The idea's modern descendants (DPDK, io_uring, unikernels, Demikernel-style libOSes) prove the mechanism while softening the purity.

**Honest band:** 5–10x end-to-end on I/O-shaped workloads historically; the primitive-level 10–100x is real but rarely survives end-to-end.

**Sources:** Engler et al., "Exokernel: An Operating System Architecture for Application-Level Resource Management" (pdos.csail.mit.edu, SOSP'95); "Application Performance and Flexibility on Exokernel Systems" (SOSP'97).

---

### 3. Control/data-plane separation: keep the kernel as control plane only (Arrakis)

**Mechanism:** Use SR-IOV + IOMMU to give each application its own virtual device instance; the kernel configures and manages but never touches the data path. All steady-state I/O is direct hardware access from the application, with isolation preserved by hardware rather than kernel mediation.

**Evidence:** Arrakis (OSDI'14) measured **up to 9x higher write throughput for Redis vs Linux**, and even a POSIX-compatible build outperformed Linux in both latency and throughput, attributed to elimination of kernel crossings and better cache behavior of user-level I/O stacks [MEASURED]. The paper notes the gap *widens* as storage gets faster — i.e., kernel overhead becomes a larger fraction of the critical path, which is exactly the modern NVMe/NIC regime.

**Single-core judgment:** The cleanest conceptual statement of the angle: the OS's steady-state job should be zero. Per-core gains of ~2–9x on server workloads, and the trend line favors the mechanism as devices accelerate.

**Honest band:** 2–9x on server/I-O workloads; 0x for compute-bound; requires hardware virtualization support and forfeits kernel services on the data path.

**Sources:** Peter, Li et al., "Arrakis: The Operating System is the Control Plane" (USENIX OSDI'14 paper PDF; TOCS'15 version).

---

### 4. Batching and de-syscall-ization of the I/O interface (io_uring: shared rings, SQPOLL, registered fds/buffers, multishot)

**Mechanism:** Replace one-syscall-per-operation with shared-memory submission/completion rings; batch many operations behind one syscall or none (SQPOLL kernel-side thread); register files/buffers once so the hot path needs no kernel crossings at all. Same philosophy underlies vDSO (gettimeofday became a user-space read).

**Evidence:** Same workload measured at **40,797 syscalls with epoll vs 856 with io_uring** [MEASURED]; echo-server microbenchmarks show ~80% syscall reduction with SQPOLL; throughput benchmarks report epoll 142.5K req/s vs io_uring 398K req/s (~2.8x) at high concurrency, ~40% tail-latency reduction, 20–40% p99 improvement with SQPOLL; DBMS studies report ~30% lower CPU utilization [MEASURED]. Context: a minimal syscall costs ~80–500 ns (up to 1–2 µs with mitigations) [MEASURED], so the win is large exactly when syscall *rate* is high.

**Single-core judgment:** The pragmatic, shippable version of bypass: keeps the kernel, kills the per-operation boundary crossing. On a single core at high syscall rates (proxies, gateways, DBs), 2–4x is realistic; it compresses toward 1x as the workload becomes compute-bound. Also removes KPTI's 1–30% syscall-heavy penalty as a side effect of crossing less.

**Honest band:** 2–4x on syscall-bound single-core workloads; ≤1.5x mixed; 0x compute-bound. Do not believe claims of 10x+ from this mechanism alone — the per-syscall cost caps it once batching amortizes.

**Sources:** howtech.substack.com epoll-vs-io_uring syscall counts; hackernoon/DEV empirical gateway benchmarks; kernel-internals.org; arXiv 2512.04859 (DBMS with io_uring); gms.tf "On the Costs of Syscalls"; Brendan Gregg KPTI measurements.

---

### 5. Programmable in-kernel fast path (eBPF/XDP) — handle work at the earliest hook, before the kernel pays for abstractions

**Mechanism:** Attach JIT-compiled programs at the NIC driver level, before sk_buff allocation; drop/redirect/steer packets at ~38 ns invocation cost instead of letting the full stack pay for allocations, copies, and context switches. Middle ground between full bypass and stock kernel.

**Evidence:** XDP measured at up to **24 Mpps per core (~10x over the stack for container networking)**; 4x vs conventional kernel packet filtering; line-rate DDoS scrubbing >14 Mpps/core on 10GbE where Netfilter saturates the CPU on sk_buff churn; XDP invocation 38 ns vs >1 µs for SK_SKB-level hooks [MEASURED, academic + industry].

**Single-core judgment:** Demonstrates a subtle and important principle: a large fraction of "OS overhead" is the kernel paying for generality (allocations, copies, layered abstractions) before any useful work. Deciding *early* with a small program recovers most of the bypass win while keeping the kernel. For a single core doing packet handling, 5–20x on the packet-processing fraction is credible.

**Honest band:** 4–20x on packet-handling workloads; bounded by the fraction of the app that is network bookkeeping; not a general-purpose mechanism.

**Sources:** TUM NET-2025-11-3 XDP firewall comparison; ITC30 eBPF packet-filtering paper; HAL thesis tel-05467830 on eBPF container networking; APNIC blog performance analysis.

---

### 6. Unikernels / specialization of the OS image itself (Unikraft)

**Mechanism:** Compile the OS down to a link-time-specialized library OS: only the code paths the app uses, no syscall boundary (direct function calls), no protection-domain crossings, dead-code-eliminated, single address space.

**Evidence:** EuroSys'21 Unikraft paper: **1.7–2.7x performance on off-the-shelf applications (nginx, SQLite, Redis) vs Linux guests, 30–80% over equivalent containers**, boot in ~1 ms on top of VMM (total 3–40 ms) [MEASURED, Best Paper]. Independent ARM edge-device study: unikernels boot in ~¼ the time of Docker (~230–250 ms vs 977 ms) [MEASURED].

**Single-core judgment:** Honest and important negative result inside this mechanism: removing *all* syscall boundaries and protection crossings buys only ~2x on real off-the-shelf apps — evidence that for already-compiled C apps, the kernel boundary is a smaller tax than folklore suggests, and the big unikernel win is boot/footprint, not steady-state speed. Steady-state gains concentrate in I/O-heavy serving.

**Honest band:** 1.5–3x on networked serving workloads; ~1x on CPU-bound; the strongest verified statement of "the OS boundary tax is real but ~2x, not 10x, for general apps."

**Sources:** Kuenzer et al., "Unikraft: Fast, Specialized Unikernels the Easy Way" (dl.acm.org/10.1145/3447786.3456248); eurosys21-artifacts repo; pith.science ARM edge study (2412.03030).

---

### 7. Remove the runtime's own interpreter tax: JIT/AOT compilation replacing bytecode dispatch

**Mechanism:** The language runtime is a mini-OS between program and metal. Its biggest overhead is the interpreter's fetch-decode-dispatch loop (branch-predictor-hostile indirect dispatch) and dynamic checks. JIT compilation compiles hot paths to native code and eliminates dispatch; ahead-of-time/profile-guided compilation removes warmup and some dynamic-check costs; deoptimization guards are the residual tax.

**Evidence:** V8 with JIT disabled runs **7.4x slower** on the same code [MEASURED]; interpreter overhead vs native is broadly **5–50x** depending on language and instruction mix [MEASURED, academic + practitioner]; disabling dynamic type/bounds checks in V8 yielded up to 8x in some benchmarks [MEASURED]. USENIX ATC'22 work on managed-language performance (Lion et al.) documents where the remaining overheads concentrate [ACADEMIC].

**Single-core judgment:** The largest *general-purpose* multiplier on this list, because it applies to any code currently running interpreted (Python, Ruby, early-tier JS, Lua). Moving one core's workload from interpreter to optimizing-JIT/native is the single most reliable way to get 5–30x on real application code. It is also fully orthogonal to hardware and composes with every OS mechanism above.

**Honest band:** 5–50x interpreter→JIT on hot loops; 1.5–5x JIT→native/AOT for already-JITted code; 0x for already-native compiled code.

**Sources:** DEV benchmarks of V8 JIT-off; USENIX ATC'22 "Klon" paper (usenix.org/system/files/atc22-lion.pdf); USENIX ;login: managed-runtime investigation; jucs.org Java JIT evaluation.

---

### 8. Starve the OS of opportunities to interfere: CPU isolation (isolcpus + nohz_full + rcu_nocbs), tickless operation, noise elimination

**Mechanism:** Give the running core to the application exclusively: remove it from the scheduler's load balancer (isolcpus), stop the periodic timer tick when one task runs (nohz_full), offload RCU callbacks (rcu_nocbs), steer IRQs away. The OS keeps its functions but performs none of them on the critical core.

**Evidence:** Red Hat low-latency tuning briefs and practitioner measurements show tick-induced interrupts (100–1000/s) removed, latency spikes flattened, and tail percentiles improved [MEASURED, production]. The HPC OS-noise literature quantifies individual OS intrusions at ~7.7 µs each [MEASURED, IPDPS'11 "A Quantitative Analysis of OS Noise"] — small per event, but they are the source of worst-case tail behavior, and HPC experience shows noise impact scales with how often the run is disturbed.

**Single-core judgment:** For mean throughput on a dedicated core this is worth only ~1–10% (ticks are cheap); its real value is tail latency and determinism — removing the *variance* the OS injects. For "make one core dramatically faster" in the average case this is the weakest mechanism here; for making one core *reliably* fast, it is a prerequisite for every other mechanism's measurements to be reproducible.

**Honest band:** 1–10% mean; large reductions in p99.9/jitter; effectively mandatory hygiene for the other mechanisms.

**Sources:** Red Hat RHEL7 low-latency tuning briefs; rigtorp.se low-latency guide; yuqz.dev low-latency kernel tuning; milek.blogspot.com tickless microbenchmarks; Red Hat Research osnoise tracer; IPDPS'11 OS-noise paper.

---

## TOP-3

1. **User-space poll-mode kernel bypass (DPDK/SPDK + thread-per-core ownership).** The only mechanism with production-proven **10x+ per-core** multipliers on real workloads, at the exact layer (per-operation kernel crossing + interrupt overhead) where the tax is largest and growing as devices accelerate. Band: 5–50x on the I/O fraction. [MEASURED]

2. **JIT/AOT replacing interpreter dispatch in the runtime.** The largest *general-purpose* single-core multiplier available today (5–50x on interpreted code, verified in production VMs like V8), because it attacks the runtime-as-mini-OS tax on any workload, not just I/O. If the target system runs interpreted or low-tier code, this dwarfs every OS trick. [MEASURED]

3. **Application-level resource management in a thin kernel (exokernel → Arrakis → libOS lineage).** The principled architecture that generates the other bypass mechanisms and keeps paying off as hardware accelerates: primitives measured 10–100x faster, end-to-end 8–9x, and the gap widens with NVMe/100GbE-class devices. As a forward-looking design rather than a deployed default, it is the highest-upside direction on this angle. [MEASURED historically; SPECULATIVE that it reaches 10x+ on modern end-to-end workloads without hardware support]

**Cross-cutting honest caveat:** Every 5–100x claim above lives in the I/O or interpreter fraction of a workload. For a compute-bound single core running compiled code, the OS/runtime angle honestly offers single-digit percentages (isolation tuning, io_uring adoption) — the dramatic multipliers require either changing what the workload waits on (bypass) or changing how it executes (JIT/AOT/specialization).
