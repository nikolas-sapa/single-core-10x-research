# P7-os6 — Frontier: OS & runtime — scheduler/QoS/timer effects on single-core measurement: macOS timer coalescing quantified, Linux timer slack, cgroup cpu.weight/cpu.max on one thread, cross-OS deltas for identical programs, and what all of it does to THIS campaign's measurement protocol

**Worker:** P7-os6 (Phase 7, OS/runtime frontier, worker 6 of 6 — final wave).
**Date:** 2027-01-01. **Mode:** web research — 10 searches + 8 primary-source
fetch/verifications (XNU source read, two kernel docs read, three GitHub PRs
pulled via API and their measured tables read, one measured practitioner study
read in full, plus a live `sysctl` audit on this campaign's own M3 Pro rig).

---

## Deconfliction header

**Already logged — NOT re-logged here (checked against `phase6/NOVELTY_DB.md`,
`FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`, and P7-os1...os5):**

- **D8-OS5-1..7 (d8-os5, phase 6 wave 5)** owns the macOS QoS *mechanism decomposition*
  (utility ~1.005x idle / background 4.7x / E-core placement / CLPC frequency-lease /
  no-affinity-on-ARM64 / Windows parking / uncore frequency), the **Linux nice-vs-uclamp**
  split (D8-OS5-6: nice is not a frequency lever; SCHED_BATCH/IDLE are hints), and the
  pinning-validity ladder (D8-OS5-7). **None of those entries quantify timer leeway** —
  D8-OS5-1 lists "timer leeway/coalescing" as mechanism (d) with zero numbers and zero
  falsifier. That gap is this report's core.
- **c3-comp / C3-3** owns the measured 93x taskpolicy throttle and the CPU-time-primary,
  load-gating mitigation recipe. This report extends, not repeats, it.
- **D8-OS-nohz entry** (config-only OS knobs) owns `nohz_full`/`isolcpus`/tick cost
  (tick ~0.57 us) and the `mitigations=off` ledger. Timer *slack* and *coalescing* are
  different mechanisms (they delay wakeups, they do not steal the core).
- P7-os2 owns vDSO/syscall-cost and Apple-vs-x86 boundary costs; P7-os5 owns madvise/
  faults. Not touched here.

**Nearest uncovered subtopic claimed by this report:** the *timer-axis* of QoS
(coalescing/slack, quantified), the *cgroup-axis* of Linux QoS for one thread
(hierarchy-cancellation of nice; cpu.max bandwidth throttling), *cross-OS deltas
for identical programs* (compute-delta vs timer-delta decomposition), and the
resulting **amendments to the campaign's own measurement protocol** — none of
which appear in any DB entry or phase-7 sibling report (grep-verified: no
`timer slack`, `cpu.max`, `coalesc`, `leeway`, or cross-OS-identical-binary
entries exist).

---

## Entries

### P7OS6-1 — macOS timer coalescing quantified: `taskpolicy -c utility` puts every timer at tier-3 leeway (~4x interval, 75 ms cap); QoS-class changes and `taskpolicy -l 0 -t 0` do NOT undo it — only a kernel sysctl or THREAD_TIME_CONSTRAINT_POLICY does

- **Staged by:** P7-os6. **Label:** [MEASURED — three independent practitioner
  measurements with published tables + XNU primary source + verified live on this
  rig]. **Tier:** T1 protocol (this is our own rig and our own clamp).
- **Mechanism (primary source):** XNU `osfmk/kern/thread_policy.c` maps QoS classes
  to latency-QoS tiers: `USER_INTERACTIVE -> tier 0`, `USER_INITIATED/LEGACY -> tier 1`,
  **`UTILITY, BACKGROUND, MAINTENANCE -> tier 3`**; `osfmk/kern/timer_call.c`
  (`timer_compute_leeway`) then grants each timer a leeway of
  `2^|scale| x interval`, capped per tier. The tier table is live on this machine
  (verified by `sysctl` on the campaign M3 Pro, 2027-01-01):
  `tier0 1 ms / tier1 5 ms / tier2 20 ms / tier3 75 ms (scale -2 -> 4x) /
  bg 100 ms (scale -5 -> 32x)`, `kern.timer.coalescing_enabled: 1`.
  So the campaign's own D8/EV-1 clamp (`taskpolicy -c utility`) silently moves every
  timer in the measured process to 4x-interval/75 ms leeway. Coalescing delays
  *wakeups only* — it does not slow clock reads or CPU execution — so it is
  invisible to compute-bound kernels and dominates any sleep-paced one.
- **Measured (three independent sources):**
  - **oso#436** (Nov 2026, primary table read via API): macOS GitHub-Actions runner
    (processes run at utility QoS), 200 x `sleep(25 ms)`: mean **66-87 ms** as run;
    `taskpolicy -l 0 -t 0` -> 64-103 ms (**no effect**); user-interactive QoS ->
    62-100 ms (**no effect**); tier-3 leeway capped at 1 ms -> 29.6 ms;
    `kern.timer.coalescing_enabled=0` -> **27.8 ms**. The whole benchmark suite ran
    **3.4-3.6x slower than the identical Linux job** and blew a 45-min timeout; the
    app's own compute latencies were unaffected (p50 1.4 ms) — the loss was all
    harness pacing.
  - **tunl#430** (Sep 2026, primary table read): same-repo CI, timer probe:
    `Thread.sleep(10)` = **32-47 ms (worst 90)** on the macOS runner vs **10.1 ms**
    on Linux; `parkNanos(1 ms)` = 5.0-8.4 ms vs 1.07 ms; `taskpolicy -l 0 -t 0`
    alone -> 33.7 ms (**no effect**); sysctl off -> 10.07 ms. UI test suite
    **652 s -> 149 s** (= Linux's 149 s), i.e. the entire 4x cross-OS gap was
    coalescing.
  - **konCePCja#137** (Oct 2026, primary text read): a process the kernel classifies
    background (headless/launched from a non-front terminal — the App Nap path)
    gets **up to 32x interval as leeway, capped at 100 ms** (`timer_coalesce_bg_scale=-5`,
    `bg_ns_max=100 ms`); a bare `nanosleep(19 ms)` was late **100-132 ms** on average,
    CPU load irrelevant; the same sleep on a `THREAD_TIME_CONSTRAINT_POLICY` thread
    was late **0.01 ms**. CPU load made no difference — this is policy, not contention.
- **Novelty vs the DB:** D8-OS5-1 named the mechanism and prescribed *taskpolicy-class*
  fixes; the measured record shows **taskpolicy cannot fix the timer axis** (its
  `-l/-t` flags and even a QoS raise leave tier-3 leeway in force), and the only
  user-space per-thread escape is `THREAD_TIME_CONSTRAINT_POLICY` (real-time
  constraint, no privileges) or the machine-wide sysctl. This also refines the
  D8-OS5-1 protocol amendment: "default QoS + load-gating" is *necessary but not
  sufficient* for any harness that sleeps.
- **Single-core judgment:** exact — one thread's timers; no parallelism anywhere.
- **Honest expected band:** 0% on compute-bound kernels (and on all existing campaign
  numbers — see P7OS6-6); **2.5-4x on sleep-paced loops** under utility/background
  QoS; single waits inflated up to **75 ms (utility) / 100 ms+ (background-classified)**
  regardless of load. A validity gate, not a compute lever; never book it as a speedup.
- **Cheapest falsifier (~1 h, on this rig):** C program, 200 x `nanosleep(10 ms)`,
  four arms: {default QoS, `taskpolicy -c utility`, utility + `sudo sysctl -w
  kern.timer.coalescing_enabled=0`, `thread_policy_set(THREAD_TIME_CONSTRAINT_POLICY)`}.
  Prediction from the tier table: utility ~ 3-4x stretch vs default; sysctl-off and
  time-constraint ~ default. Kill the entry if utility ~= default.

### P7OS6-2 — Linux timer slack: the default 50 us is most of the wake-up lateness floor (90 -> 13 us median at 1 ns); RT threads get zero slack on 6.12; *inherited* slack is a silent 50 ms-class hazard

- **Staged by:** P7-os6. **Label:** [MEASURED, practitioner, instrumented
  before/after + kernel-documented]. **Tier:** T2 (wake-up-path segments), T1
  protocol for Linux reruns.
- **Mechanism:** `PR_SET_TIMERSLACK` (man7: default **50 us**, inherited by
  `fork`/`clone` children) lets the kernel delay `nanosleep`/`futex`/`epoll_wait`
  expirations to merge wakeups — the Linux analogue of XNU coalescing, but per-thread
  and user-settable without privileges.
- **Measured:** hftlie.com ch35 (full text read; instrumented low-latency host):
  median timer wake-up lateness **~90 us -> ~13 us** after setting slack to 1 ns;
  the slack itself accounts for up to 50 us of the floor, the rest is wake-up cost
  (timer interrupt, C-state exit, hypervisor). Slack does **not** help when the CPU
  is busy (p99 stayed >200 us with a co-tenant; `SCHED_FIFO` fixed that: p99 345 ->
  52 us). On kernel 6.12 the kernel zeroes stored slack when a thread becomes
  real-time. Spinning instead of sleeping: median lateness 0.01 us at the cost of a
  whole CPU. Corroborating hazard (konCePCja#137, measured): an externally raised
  **50 ms slack made sleeps 47-56 ms late**; `PR_SET_TIMERSLACK=1 ns` restored
  normal timing — because slack is inherited, one misconfigured parent (daemon,
  CI harness, container init) poisons every child measurement silently.
- **Single-core judgment:** exact — per-thread, affects only timed waits.
- **Honest expected band:** 0% on CPU-bound kernels; on wake-up-path segments
  median lateness /~7 (90->13 us class); tail hazard from inherited slack up to
  tens of ms. Composes with nothing here (different mechanism class: wakeup latency,
  not CPU speed).
- **Cheapest falsifier (1/2 day):** event-loop microbench on the Linux rig,
  {default 50 us, 1 ns, 50 ms} x {idle, busy co-tenant}; verify the 90->13 us median
  shift and the 50 ms-class inherited-slack pathology; also record
  `/proc/<pid>/timerslack_ns` in the session manifest (see P7OS6-6).

### P7OS6-3 — cgroup membership cancels nice: measured 50/50 where the nice arithmetic predicts 98.7/1.3 — a ~35x share-prediction error; `cpu.weight` is the only inter-cgroup lever

- **Staged by:** P7-os6. **Label:** [MEASURED, practitioner, method fully
  reproducible, physics-consistent with kernel weight table]. **Tier:** T1 protocol
  (Linux rerun), extends D8-OS5-6 (which covered nice-vs-uclamp but not hierarchy
  cancellation).
- **Mechanism:** under group scheduling, a thread's nice competes **only inside its
  own cgroup** (sched(7)); CPU is split between cgroups first, proportionally to
  `cpu.weight` (cgroup-v2 doc: "cpu.weight proportionally distributes CPU cycles to
  active children"; default 100, range 1-10000, `cpu.weight.nice` is an alias).
  systemd puts every login session, service, and container in its own cgroup — so
  on any modern system, nice is *usually* invisible across the boundaries that matter.
- **Measured (prepare.sh, Oct 2026, Ubuntu 24.04.5, kernel 6.8, full text read):**
  two pinned busy loops on one core, same cgroup — nice 1 -> 44.4%, nice 5 ->
  24.6%, nice 10 -> 9.6%, nice 19 -> 1.3% CPU share to the niced loop, matching the
  kernel weight table (820/335/110/15 vs 1024) to ~0.1 pp. **Same two loops across
  two systemd session scopes (both `cpu.weight=100`): nice 19 got 49.6%** —
  nice completely cancelled; the split is 50/50 as if nice did not exist. The same
  applies to containers and systemd services.
- **Single-core judgment:** exact — two threads, one core, no parallelism.
- **Honest expected band:** zero on an idle machine (D8-OS5-6 already holds this);
  under contention, using nice to protect (or penalize) a benchmark across a cgroup
  boundary mispredicts its share by up to ~35x (50% vs the predicted 1.4%). Not a
  speedup lever — a load-control correctness rule for the measurement protocol.
- **Cheapest falsifier (30 min, Linux rig):** two pinned loops, once in one shell
  (same cgroup), once from two `systemd-run` scopes; reproduce 90/10 vs 50/50.
  Kill if nice 19 loses to nice 0 across cgroups.

### P7OS6-4 — cgroup `cpu.max` is a quota, not a speed: exhausting it freezes ALL threads in the cgroup until the next 100 ms period — single-thread tail stalls up to one full period, invisible in average-CPU graphs

- **Staged by:** P7-os6. **Label:** [kernel-documented (primary) + MEASURED
  practitioner cases]. **Tier:** T1 protocol (any containerized/CI measurement);
  no compute-lever value.
- **Mechanism (kernel `sched-bwc.rst`, read in full):** CFS bandwidth control grants
  `quota us` per `period us` (cgroup v2 `cpu.max`, default **"max 100000"** —
  100 ms period). "Once all quota has been assigned any additional requests for
  quota will result in those threads being **throttled**. Throttled threads will not
  be able to run again until the next period." The `cpu.max.burst` feature borrows
  future slack at the price of interference. Counters: `cpu.stat`
  `nr_throttled`/`throttled_usec`.
- **Measured:** nmadiraju.com EKS case (2026, read in full): 8 busy threads on a
  1-CPU quota burn it in **12.5 ms**, then freeze **87.5 ms** every period; node CPU
  graphs sit at ~40% while p99 explodes — "a CPU limit is a 100 ms budget, not a
  speed". Single-thread translation (mechanism-direct): any quota <1 CPU
  (e.g. `--cpus=0.5`) turns one thread into a 50 ms-run/50 ms-frozen sawtooth —
  the mean halves *by design*, but every operation that straddles a quota boundary
  eats a stall of up to 100 ms, so p99/p99.9 wall-clock collapses even though
  average CPU looks exactly as requested.
- **Measurement-protocol consequence (new, not in any DB entry):** CPU-time metrics
  are **immune** (a throttled thread consumes no CPU), but wall-clock throughput and
  all latency percentiles in a quota-limited container carry a 100 ms-period
  sawtooth; sync points (futex/barrier/IO) that land on an exhausted quota align
  whole phases to period boundaries and can distort medians, not just tails.
- **Single-core judgment:** exact — one thread frozen by its own cgroup's budget.
- **Honest expected band:** mean = the quota fraction (intended); tail +up to
  100 ms per stall; benchmark wall-clock medians distorted up to ~2x when phases
  synchronize with the period. Never a speedup; a validity gate for any
  container/CI run.
- **Cheapest falsifier (1 h):** container with `cpu.max=50000 100000`, single-thread
  loop with a periodic futex handoff; compare p50/p99.9 and `cpu.stat nr_throttled`
  vs unlimited; verify wall-clock sawtooth with CPU-time flat.

### P7OS6-5 — Cross-OS deltas for the same program decompose into compute-delta and timer-delta: same Java app measured 1.15x (compute-bound) and 4.4x (timer-gated) on the same runner class — a single "OS multiplier" for a mixed suite is meaningless

- **Staged by:** P7-os6. **Label:** [MEASURED, decomposed, primary tables] +
  [MEASURED, third-party survey]. **Tier:** T1 methodology anchor for every
  cross-OS claim the campaign ever makes or cites.
- **The controlled decomposition (tunl#430, same commit, same CI provider, both
  OS):** non-UI tests **77 s (macOS) vs 67 s (Linux) = 1.15x** — the honest
  compute+runtime delta for CPU-bound work; UI tests **652 s vs 149 s = 4.4x** —
  entirely timer-coalescing on the macOS side (timer probe table in P7OS6-1);
  after `kern.timer.coalescing_enabled=0`: **63 s vs 56 s ~ 1.13x** — the UI gap
  vanishes into the same ~1.15x compute band. One repo, two regimes, factor ~4
  difference between them, and *no compute difference*.
- **The survey anchor (same hardware, recompiled, third-party):** Phoronix's
  first Apple-M6 Linux-vs-macOS comparison (Dec 2026, M6 Mac mini, macOS 27.3.1 vs
  Aurora Linux; read via commandlinux's detailed summary): per-test winners split —
  macOS won 8/10 QuantLib/Z3/simdjson charts, all LZ4/7-Zip, Primesieve, Stockfish,
  Git, x265, all five CPU-only Blender scenes; Linux won 6/7 zstd charts, C-Ray,
  regex, ASTC, PyBench, PHPBench; macOS led the geometric mean. Pattern: per-test
  cross-OS deltas live in the **0-30% band** for compute-bound work, sign
  workload-dependent — consistent with Phoronix's earlier M1/M2 series.
- **The third regime (Windows):** default timer resolution **15.6 ms**; since
  Windows 10 2004 `timeBeginPeriod` is per-process; on Windows 11 24H2 a fine
  resolution is honored **only for the foreground process** — so the same
  sleep-paced benchmark can see three different timer regimes on three OSes
  (macOS: QoS-tier leeway; Linux: 50 us slack; Windows: 15.6 ms/foreground-gated).
- **Single-core judgment:** exact — the decomposition is per-workload-class on one
  core; the 4x term is not a multiplier on the 1.15x term (different segments —
  max()-style accounting, per the campaign's composition laws).
- **Honest expected band:** compute-bound identical-program cross-OS delta:
  **0-30%, sign unstable**; timer/sleep-gated segments: **2-6x**, set entirely by
  QoS/coalescing/timer-resolution policy, erasable by configuration. Never compose
  the two; never quote a suite-level "OS multiplier" without the decomposition.
- **Cheapest falsifier:** already effectively run by the sources themselves
  (sysctl-off collapses the 4.4x to the compute band). Residual check for us: any
  future cross-OS table must tag each row compute-bound vs timer-gated; a row that
  changes >2x when timer policy changes was never a compute measurement.

### P7OS6-6 — Protocol amendment for THIS campaign: the harness is timer-safe today (audit result), and five cheap guards keep it that way

- **Staged by:** P7-os6. **Label:** [MEASURED, audit of our own tree + prior
  measured entries]. **Tier:** T1 protocol; extends D8-OS5-1/2/7 and c3-comp.
- **Audit findings (grep of `experiments/`, this session):** all campaign C
  harnesses time with `clock_gettime(CLOCK_MONOTONIC)` + `getrusage` CPU-time-primary
  (e.g. `c4_comp.c`) and contain **no `sleep`/`nanosleep`/`usleep` in any measured
  region**; drivers wrap runs in `taskpolicy -c utility`. Consequences: (a) timer
  coalescing **cannot** have corrupted any existing compute number (no timed waits
  in the measured regions; coalescing delays wakeups, not clock reads or execution);
  (b) the c3-comp CPU-time-primary mitigation already neutralizes the P7OS6-4
  throttling freeze for means; (c) the *live* exposures are elsewhere: any future
  sleep-paced harness or CI-based timing run (macOS GHA runners run at utility QoS
  -> the measured 3.4-3.6x paced slowdown), and any Linux rerun's environment.
- **Amendments (all cheap, none require re-running old data):**
  1. **Keep CPU-time-primary** for all speedup claims (already policy; now with a
     stated reason: immunity to coalescing, slack, and quota freezes).
  2. **Never pace measurement loops with sleeps on macOS**; if pacing is unavoidable,
     run at default QoS with `kern.timer.coalescing_enabled=0` (CI) or
     `THREAD_TIME_CONSTRAINT_POLICY` (per-thread, unprivileged).
  3. **Environment manifest per session (one line):** QoS class, `kern.timer.coalescing_enabled`,
     `/proc/<pid>/timerslack_ns`, `/proc/self/cgroup`, `cpu.max` of the enclosing
     cgroup, plus the existing load-gating note. Makes every future number auditable
     against P7OS6-1..4 and retro-auditable against D8-OS5-1.
  4. **On Linux, never use nice as a load-control knob across cgroup boundaries**
     (P7OS6-3: void by construction); control co-tenants with `cpu.weight`, cgroup
     isolation, or placement — and record which cgroup the benchmark ran in.
  5. **Any containerized run must log `cpu.stat` `nr_throttled`**; nonzero =>
     wall-clock percentiles from that run are void for tail claims (means survive
     only as CPU-time).
- **Single-core judgment:** n/a (methodology). **Band:** 0% on existing numbers
  (protective result — see audit); the C3-3 93x throttle and its fix are already on
  the books (c3-comp/D8-OS5-1); this entry adds the timer/cgroup axes they missed.
- **Cheapest falsifier:** none (audit + synthesis); its check is the P7OS6-1..4
  probe set, all <=1 day.

---

## Citation chains

**Backward (what this report builds on):** D8-OS5-1/2/6/7 (QoS decomposition,
no-affinity, nice-vs-uclamp, pinning validity — phase6/NOVELTY_DB.md); c3-comp
(93x throttle, CPU-time-primary recipe); F2-05.5 (pinning rule this report further
constrains); the nohz/mitigations entry (tick cost — distinct mechanism).

**Forward (what future work must cite here for):** any entry claiming a macOS
timer/wake-up measurement (P7OS6-1's tier table + taskpolicy-cannot-fix-it
negative); any Linux rerun protocol (P7OS6-2/3/4 environment manifest); any
cross-OS comparison the synthesis quotes (P7OS6-5's compute-delta/timer-delta
decomposition rule); the E-EV2S/E-CH2 engineering agents' harness design
(P7OS6-6 amendments — in particular: do not introduce sleep-paced gating into the
SPRT/champ5b harnesses without the coalescing guard).

**Provenance notes:** all three GitHub PRs were pulled via the GitHub API this
session and their measured tables quoted verbatim (oso/wakamenod #436, 2026-11-22;
dbelokursky/tunl #430, 2026-09-26; ikari-pl/konCePCja #137, 2026-10-18) — each is
a Claude-assisted engineering artifact with recorded probe-workflow run IDs;
treated as practitioner-grade [MEASURED], mutually independent, and consistent with
the XNU source and the live sysctl table on this machine. The XNU QoS->tier mapping
(`thread_policy.c` lines 117-123) and leeway computation (`timer_call.c`
`timer_compute_leeway`) were read from the apple-oss-distributions mirror this
session. hftlie ch35 ran in a VM (author says so); its *ratios* are treated as
robust, its absolute values as machine-specific. The Phoronix M6 numbers are
secondhand (commandlinux summary of the Cloudflare-blocked review) and marked as
such; no number from it is load-bearing.

---

## TOP-3 ranked findings

1. **P7OS6-1 — macOS timer coalescing, quantified, with the protocol-breaking
   negative:** the campaign's own `taskpolicy -c utility` clamp puts every timer at
   tier-3 leeway (~4x interval, 75 ms cap; verified in XNU source and live on this
   rig), measured 2.5-4x stretches on sleep-paced work, and — the expensive
   sentence — *taskpolicy cannot fix it*; only `kern.timer.coalescing_enabled=0` or
   `THREAD_TIME_CONSTRAINT_POLICY` can. Existing campaign numbers are safe (no
   sleeps in measured regions — audited), but this amends D8-OS5-1's protocol and
   bans sleep-paced measurement on macOS.
2. **P7OS6-5 — the compute-delta/timer-delta decomposition rule for cross-OS
   comparisons:** same program, same runner: 1.15x compute-bound vs 4.4x
   timer-gated, collapsing to 1.13x when coalescing is disabled — any suite-level
   "OS multiplier" that mixes the two regimes is meaningless; compute-bound
   cross-OS deltas are 0-30% with unstable sign (M6 survey consistent).
3. **P7OS6-3 — cgroup membership cancels nice (measured 50/50 vs 98.7/1.3
   predicted):** on any systemd/container Linux, nice is void across the cgroup
   boundaries that actually exist; load control for the Linux rerun must use
   `cpu.weight`/isolation, and `/proc/self/cgroup` + `cpu.max` join the session
   manifest (with P7OS6-4's `nr_throttled` check guarding every containerized
   tail-latency claim).
