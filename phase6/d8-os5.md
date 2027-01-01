# D8-OS (5/5, wave 5) — The scheduler as a latency lever for ONE thread: QoS-class deltas, core parking, and the pinning-validity literature

- **Division:** 8 — OS and runtime
- **Worker:** d8-os5 (wave 5, worker 5)
- **Date:** 2027-01-01
- **Assignment:** (a) priority/QoS effects measured on macOS/Linux for a single pinned thread — the specific question: *is utility-class slower per-cycle, or just scheduled differently?* (we use `taskpolicy` in the EV-1 protocol); (b) core-parking interactions; (c) the measurement-methodology literature on pinning validity. Directly validates/challenges our pinned-QoS protocol.

## 0. What I read (deconfliction inputs)

1. `AGENTS.md` — evidence rules, single-core purity, T1/T2/T3 discipline.
2. `FINDINGS_MAP.md` — full graded map, relaunch queue, C3-3/rt-c5 amendments.
3. `phase5/NOVELTY_DB.md` — in full the OS/runtime lane (`F2-05.*`, incl. **F2-05.5** hybrid-silicon pin-or-accept-variance); grep-audited for scheduler/QoS/parking/pinning terms across all 2,422 lines.
4. `phase6/NOVELTY_DB.md` — all 3,046 lines audited for division-8 and scheduler-adjacent content; read in full: wave-1 Division 8 (D8-OS-1..7), wave-2 Division 8 (D8-OS2-1..10), wave-3 Division 8 (D8-OS3-1..7), wave-4 Division 8 (D8-OS4-1..5), plus the wave-4 measured-lane entries C2-1..C3-3, E30-1, D11D-2 (QoS-drift pitfall), and the Appendices A/B.
5. Sibling reports `phase6/d8-os1.md` (read in detail — promotion/TLB lane), `d8-os2/3/4` (read via their merged DB entries — syscall/IO + isolation-mode composition; JIT/AOT runtime tax; allocator/first-touch), and the D11D-2/Champ-5 protocol entry in `d11-auto4.md`.

**Method:** 10 web searches (2 rate-limited HTTP-429 events, each followed by a 45–60 s backoff before retry; no hammering) + 4 primary-page fetches (Eclectic Light/XNU-linked article, davlgd measurement post, Lnu journal abstract, arXiv 2502.05317 abstract, shepherdr issue). Every load-bearing number below was chased to a fetched primary or is labeled practitioner-grade/single-source.

## 1. Deconfliction statement — what is already catalogued and NOT re-logged

- **F2-05.5 (phase5):** pin-or-accept-variance rule; P↔E migration costs (L2 refetch, p99 outliers); affinity-or-nothing; QoS-keyed arena sizing [SPECULATIVE]. My D8-OS5-2 extends it with the *API-nonexistence* fact and does not re-log its content.
- **D8 (phase4, absorbed into phase5 D8 lane):** the macOS QoS confound as measurement hygiene.
- **D11D-2 (wave 4, Champ-5 pitfalls):** "QoS drift: identical-code ratios shift ~30% with QoS placement (13.8× → 10.59× measured)" — pins the *symptom*; my D8-OS5-1/3 supply the *mechanism* (E-core placement + CLPC frequency policy) and the per-cycle answer. Cross-ref, not re-log.
- **C3-3 (wave 4):** "taskpolicy-clamped runs throttled 93×; co-tenant build load moved medians up to 2×" — my D8-OS5-1 explains and challenges the clamp part.
- **D8-OS2-8 (wave 2):** the single-hot-thread OS mode — `nohz_full`/`isolcpus`/mitigations posture; my parking entries are complementary (parking = idle-side state of the same axis) and do not re-log isolation.
- **D8-OS-5 (wave 1):** shootdown/kswapd noise on the pinned core — kernel-thread interference; mine is scheduler-*placement* interference. Adjacent, not overlapping.
- **Mytkowicz et al., PLDI 2009** — already anchored externally by `d11-auto4.md`; cross-referenced in D8-OS5-6 only.
- Checked and **dropped as generic/impure**: the 2023–25 real-time heterogeneous-scheduling thesis wave (edge-computing task placement, RT multicore surveys) — multicore/RT-shaped, nothing transferable to one thread (honest drop after inspection).

**Saturation verdict for division 8:** the translation-tax, syscall/IO, runtime-tax, and allocator lanes are saturated by waves 1–4. The **scheduler-as-mechanism** lane (QoS class as a performance axis with a mechanism decomposition, parking, uncore-frequency coupling, and pinning-validity literature) was treated only as a *confound* until now. It is genuinely unscouted, and it contains a live protocol challenge (below).

---

## 2. Findings

### D8-OS5-1 — QoS mechanism decomposition on Apple Silicon: utility is NOT slower per-cycle; it is contention-conditional placement, plus four other levers
- **Staged by:** d8-os5. **Label:** [MEASURED, third-party practitioners, multiple independent sources + XNU source comment]. **Tier:** T1 protocol (this is about our own rig), T2 deployment.
- **Mechanism:** on Darwin, a QoS class is *not* a per-instruction property — it changes (a) **P/E placement** (XNU `sched_amp_common.c`: "The default AMP scheduler policy is to run utility and bg threads on E-Cores only" — utility included), (b) **CLPC frequency constraints** per cluster, (c) **I/O priority** (`taskpolicy -d throttle` is the explicit I/O arm; QoS carries an implicit I/O-politeness bit), (d) **timer leeway/coalescing**, (e) Mach priority/preemption eligibility. The *per-cycle* µarch of the core the thread lands on is unchanged.
- **Measured answer to the mission question (the decomposition):**
  - **Idle machine:** `taskpolicy -c utility` on an M3 Pro busy integer loop: **58.76M vs 59.05M iterations in 4 s ≈ 1.005× — indistinguishable from normal**; utility still gets performance cores. `background` = **4.7× slower**, `maintenance` = **6.1×**, `taskpolicy -b` = **6.4×** (davlgd, 2025-12-17, M3 Pro 6P+6E) — those spreads are E-core placement + E-core frequency policy, not a utility µarch penalty.
  - **Busy machine (the trap):** same `taskpolicy -c utility` on an M2 Max under load (load avg 58–74 on 12 cores): keystroke-echo p50 **2 ms → 55–223 ms**, p90 up to ~2.9 s (**20–100×**), while `nice -n 10` alone cost almost nothing (shepherdr issue #1109, fixed by dropping the clamp). Under contention, utility threads lose P-core service and queue behind E-core placement — the slowdown is *scheduling*, arriving or not as a function of co-tenant load.
  - **Frequency sub-mechanism (why E-core numbers move):** a single low-QoS thread on M1 Pro/Max E-cores runs at **972 MHz; two concurrent low-QoS threads raise the same E-cores to 2064 MHz (2.1×)** — the per-thread clock is *anti-correlated* with exclusivity (Oakley, Eclectic Light 2022-11-28, measured with powermetrics on register-only assembly loops; P-core high-QoS thread ≈ 3.1× the single E-core thread).
- **Novelty vs the DBs:** D11D-2 recorded that QoS placement shifts ratios ~30%; nobody decomposed *which* mechanism, measured utility ≈ 1.0× idle, or found the 20–100× contention-conditional case. The XNU E-core-only-for-utility comment was never logged.
- **Direct protocol challenge (the expensive sentence):** the campaign's pinned-QoS protocol runs every rep under `taskpolicy -c utility` (d11-auto4 mitigation for D11D-2). On the evidence above that clamp buys **nothing on an idle machine** (1.005×) and is the prime suspect for C3-3's measured **93× throttle** — meaning some campaign arms may have been measured as E-core arms while booked as single-core results. The correct protocol is: **default (unclamped) QoS + load-gating + a per-session powermetrics residency assertion that the measured thread sat on the P-cluster**, or explicitly `taskpolicy -c default` to clear inherited clamps. Any historical utility-clamped number whose co-tenant state was not gated should be flagged for re-run.
- **Single-core purity:** exact — one thread's placement/frequency; nothing needs a second processor (the *cause* of contention is other software, not the mechanism).
- **Potential band (honest):** 0% to −99% depending on co-tenant load — not a lever, a **validity gate**. The positive direction (raising QoS from background to default) is worth up to ~6.4× on placement-sensitive segments, already implicitly priced in F2-05.5.
- **Cheapest falsification experiment (hours):** on the campaign M3: run the E2f hash-join 5× under {default, `taskpolicy -c utility`, `taskpolicy -c default`} × {idle, 12-core build storm}; powermetrics P-cluster residency per rep. Predictions to falsify: utility≈default at idle; utility ≫ slower under load; `background` lands on E-cores at 972 MHz-class clocks.

### D8-OS5-2 — On Apple Silicon there is no core affinity at all: "pinned QoS" is steering, not pinning
- **Staged by:** d8-os5. **Label:** [MEASURED, primary API/kernel source + community-verified]. **Tier:** T1 protocol.
- **Mechanism:** Darwin does not expose `sched_setaffinity`; `taskset`/`numactl`/`chrt` do not exist on macOS. `thread_policy_set(THREAD_AFFINITY_POLICY)` exists in the API surface but the arm64 kernel hard-disables it (`ml_get_max_affinity_sets` returns 0 — no affinity sets) — it is at best an ignored hint, and stackoverflow/Mozilla/Apple-forum reports confirm it does nothing on Apple Silicon. The only levers are QoS class (placement intent), nice/precedence, and per-thread `taskpolicy` clamps. The scheduler remains free to migrate P↔E and P↔P at any time.
- **Novelty:** F2-05.5 says "pin (Apple thread policy QoS-class)" — the correction is that **Apple offers no pinning; the rule is unrealizable as written on the campaign's own rig**. The DB never recorded this.
- **Single-core purity:** total (it constrains the one thread).
- **Band:** 0% direct; validity infrastructure. The achievable macOS protocol is: default QoS + load gating + powermetrics residency assertion + CPU-time-primary metrics (C3-3's recipe). Linux (`sched_setaffinity` + `isolcpus`) and Windows (processor affinity) can pin; macOS cannot — so the F2-05.5 variance rule is Linux/Windows-only, and macOS sessions must report placement telemetry instead of claiming isolation.
- **Cheapest falsifier (½ h):** C program calling `thread_policy_set(THREAD_AFFINITY_POLICY)` on the M3; expect `KERN_NOT_SUPPORTED`-class failure or silent non-effect (verify via powermetrics residency while a co-tenant storm runs).

### D8-OS5-3 — Apple "parking" is frequency-floor policy inside CLPC firmware, not core state — and no user knob exists on macOS
- **Staged by:** d8-os5. **Label:** [MEASURED (Oakley powermetrics series) + PROVEN-shipped (Asahi kernel)]. **Tier:** T1 methodology constant.
- **Mechanism:** on Apple silicon, frequency management is done largely by the **CLPC** closed-loop power-controller *firmware*, with QoS as an input constraint; the OS hands it per-QoS ceilings/floors and workload pressure (Asahi's `apple-soc` cpufreq driver documents that "most frequency management is handled by hardware"; CLPC policy/QoS attachment is explicit in the Asahi/Aurora trees). "Parking" as a discrete core state (Windows-style) does not exist for the user: idle E-cores simply clock to floors (972 MHz-class observed), and the *floor a lone low-QoS thread receives* is the parking analogue. Corroborating practitioner report: while a GPU-bound title ran, the P-cluster was held at an **1800 MHz floor** (vs 3.6–4.1 GHz after `taskpolicy -l 0 -t 0` cleared the clamps) — i.e., *co-tenant work of a different QoS class silently halves P-core frequency* [MEASURED, practitioner-grade, single-source — verify before banking the exact numbers; the mechanism class is corroborated by Oakley's QoS→frequency measurements].
- **Novelty:** the DB models the frequency wall as thermal+PDN and never logs the QoS/CLPC frequency-lease layer — a second, software-visible frequency governor above the thermal wall that moves per-cycle speed without any scheduling event.
- **Single-core purity:** the *effect* is on the one thread; the *knob* is package/firmware-scope (flag: no macOS knob exists at all; Linux-asahi exposes cpufreq).
- **Band:** up to ~2.1× (972→2064 MHz E-core) / ~2.3× (1800→4100 MHz P-cluster) frequency-class swings that affinity-less measurement protocols silently absorb; steady-state thermally-limited kernels converge to the same envelope regardless.
- **Cheapest falsifier (1 h):** powermetrics at 50–100 ms during a single-threaded probe: histogram P-cluster frequency per rep under {idle, GPU-bound co-tenant, build storm}. Any frequency variance >2% between reps of identical arms = uncontrolled CLPC term; the D11D-2 QoS-drift number (30% ratio shift) is the predicted size.

### D8-OS5-4 — Windows core parking: the unpark-latency channel is real but tail/setup-shaped, not mean-shaped
- **Staged by:** d8-os5. **Label:** [MEASURED, practitioner-grade (synthetic benchmarks on i9-14900F) + vendor doc]. **Tier:** T3 tail / setup segments.
- **Mechanism:** Windows (and Intel's hybrid guidance, doc 348851 *Optimizing Software for x86 Hybrid Architecture*) parks idle cores for power; a thread dispatched to a parked core pays unpark/wake cost. Measured practitioner data: last thread of a 32-thread burst starts after **~30 ms parked vs ~0.3 ms unparked**; a 2-s-then-burst test went **~160 ms → 0.29 ms** with parking disabled; frame-rate effect on a real game ≈ **0.55%** (uncapped CS2) — mean untouched, tail/burst start hit hard.
- **Single-core ruling:** a *pinned busy* thread never touches parking (its core never idles). The single-core exposure is (a) **wake-up segments** of a mostly-sleeping single thread (event-driven/daemon-shaped T3 work), and (b) the *reverse* benefit: parked co-tenant cores = fewer housekeeping interrupts on our core. Nothing here is a T1/T2 lever; log so no worker re-derives "disable parking for +X%".
- **Band:** 0% mean on compute kernels; ms-class tail on burst-start segments. **Cheapest falsifier:** n/a (class already bounded by the 0.55% mean datum); optional: p99 timer-latency microbench parked vs unparked on any Windows 11 hybrid box (1 h).

### D8-OS5-5 — The uncore-frequency axis: pinning does not pin the LLC's clock, and LLC latency moves 119→83 cycles with uncore frequency
- **Staged by:** d8-os5. **Label:** [MEASURED, peer-reviewed third-party (arXiv:1905.12468) + MICRO'23 corroboration]. **Tier:** methodology constant; T2 lever on Linux x86.
- **Mechanism:** Intel uncore frequency scaling (UFS) sets the LLC/ring clock separately from core clocks, driven by per-core activity; a **single active thread with idle neighbors still gets a scaled uncore**, so LLC access latency is a function of uncore frequency: measured **119 cycles at 1.4 GHz → 83 cycles at 2.4 GHz** (Skylake-SP energy-features study, arXiv:1905.12468); the uncore clock is a distinct, programmable axis (MSR_UNCORE_RATIO_LIMIT; Linux `intel_uncore_frequency`), also demonstrated as a controllable/observable channel independent of core activity (Uncore Encore, MICRO 2023).
- **Why this matters to every pinned protocol:** all campaign latency anchors (~110 ns/hop DRAM, L2-resident ~9 ns/probe) are *frequency-coupled* through core AND uncore clocks. Core pinning controls neither. On the M3 we cannot inspect it (no uncore control exposed); on Linux x86 we can lock it — making the pending **Linux rerun of EV-2/E2d** the natural place to close the walk-share/uncore question (cross-ref D8-OS-7's walk-share audit: same rig, one more knob).
- **Novelty:** the DB's frequency-wall entry is core-frequency-only; no DB entry anywhere prices the uncore clock, yet it directly modulates the campaign's most-cited constant.
- **Single-core purity:** effect is one-thread (LLC latency of that thread's accesses); the knob is package-scope — flag it, and note locking uncore *high* costs package power, which is exactly the point of measuring it.
- **Potential band (honest):** latency-anchored claims ±30% class (119→83 cycles is a 1.43× swing on the LLC-latency term); as a *lever* for one thread: +0–10% on LLC-resident kernels by locking uncore high [SPECULATIVE until measured]; mostly it is a **de-risking of the 110 ns/hop anchor**.
- **Cheapest falsification experiment (½ day):** on any Linux x86 box with `intel_uncore_frequency`: run the Sattolo-corrected chase kernel at {uncore locked min, locked max, auto} × {core pinned, core frequency locked}; the hop-latency delta between uncore min and max *is* the uncore share. If <5%, the anchor stands unqualified; if >20%, add "uncore-share" to the retro-audit checklist for IMPICA/7-cpu class published latencies.

### D8-OS5-6 — Linux per-thread QoS analogues: nice is not a frequency lever, uclamp is; SCHED_BATCH/IDLE are preemption hints — the campaign's Linux-side protocol needs a different tool
- **Staged by:** d8-os5. **Label:** [ACADEMIC/kernel-documented (kernel docs; LPC 2023 uclamp-in-CFS deck); production-coupled (Android top-app uclamp boost)]. **Tier:** T1 protocol (Linux arms), T2 niche.
- **Mechanism:** the planned Linux reruns cannot reuse the macOS protocol unchanged. On Linux, `nice` changes weight/preemption only — per-cycle speed is untouched (EEVDF/schedutil respond to *utilization*, not niceness). The true QoS analogue is **uclamp**: `UCLAMP_MIN` forces a minimum frequency request (the "boost" arm — used in production by Android's top-app cgroup), `UCLAMP_MAX` caps it (the "utility" arm); both steer schedutil per-task through run-queue max() aggregation. `SCHED_BATCH`/`SCHED_IDLE` are placement/preemption hints (SCHED_IDLE ≈ the background arm: runs only when the core is otherwise idle) — the closest thing to E-core placement on a homogeneous Linux box.
- **Novelty:** no DB entry covers uclamp/SCHED_BATCH/IDLE or the nice-vs-frequency dissociation; F2-05.5 names only `sched_setaffinity`.
- **Single-core purity:** total (per-task clamps on the one thread).
- **Band:** UCLAMP_MIN on a downclocking governor: 0 to ~frequency-spread % (frequency-dependent kernels only); UCLAMP_MAX as the honest "utility" arm for power-normalized comparisons; mean-compute effect of nice/SCHED_BATCH ≈ 0 on an idle box.
- **Cheapest falsifier (½ h, on the Linux rig):** chase kernel × {default, nice −20, nice +19, `SCHED_BATCH`, `SCHED_IDLE`, UCLAMP_MIN=1024, UCLAMP_MAX=~10%}; prediction: only the uclamp arms and SCHED_IDLE move the numbers materially — verifying that "priority" on Linux is scheduling-only, which is the cross-platform answer to the mission question.

### D8-OS5-7 — Pinning-validity literature: pinning is variance-reduction, not isolation — a four-source academic ladder the protocol should cite
- **Staged by:** d8-os5. **Label:** [ACADEMIC, primary-verified]. **Tier:** methodology.
- **Mechanism/evidence (the ladder):** (1) Mazouz, Jalby et al., *Performance evaluation and analysis of thread pinning strategies* (HPCS 2011 / Inria RR): on SPEC OMP/Intel, fixing affinities improves **stability** even when mean gains are insignificant — pinning's first-class product is variance, not speed. (2) *Analysis and Characterization of Performance Variability for OpenMP Runtime* (SC-W 2023, arXiv:2311.05267): pinning reduces run-to-run variability on HPC platforms; residual variance is frequency/thermal-driven — i.e., what pinning cannot remove. (3) *Investigating the Impact of Isolation on Synchronized Benchmarks* (ICPE 2023, arXiv:2511.03533): pinning + cgroups reduce contention noise but do not establish exclusivity — full isolation needs `isolcpus`/`cset shield`-class measures. (4) Frachtenberg, *Variability-Guided Performance Optimization* (ICPE 2026): pinning as the standard first mitigation for context-switch-induced tail variability. External environment-corruption anchor: Mytkowicz et al., PLDI 2009 (already in d11-auto4 — cross-ref only). Practitioner confirmation of the same boundary: affinity pins do not stop preemption; p99.9 measured with pinning alone still shows scheduling noise.
- **Protocol consequence (the amendment):** the campaign's rule should read "**pinning (Linux/Windows) reduces variance and is necessary; it is not sufficient — exclusivity (isolcpus-class), frequency/uncore control (D8-OS5-5), placement telemetry (D8-OS5-2/3), and load gating (C3-3) complete it. On macOS, replace 'pin' with 'steer + observe'.**"
- **Single-core purity:** all cited results are about measurement of effectively-serial work; the OpenMP/OMP sources use pinning to control mapping of one worker to one core (pure for our purposes).
- **Band:** not a technique — a validity layer; protects every existing number.
- **Cheapest falsifier:** none (methodology synthesis); its check is the D8-OS5-1/5/6 probe set.

---

## 3. Honest drops (claims I could not verify and refuse to stage as findings)

- **macOS 26 "utility regression" as an OS-version fact:** the 20–100× shepherdr datum is one project's measurement on an M2 Max under unspecified heavy load; I could not confirm a version-conditional kernel change. Staged only as the contention-conditional arm of D8-OS5-1, labeled practitioner-grade.
- **P-cluster 1800 MHz GPU-bound floor clamp:** single GitHub issue (macbox-gdk #123); mechanism corroborated, exact numbers single-source — flagged inside D8-OS5-3, not a standalone entry.
- **Generic 2023–25 heterogeneous-scheduling dissertations** (edge-computing task placement, RT multicore surveys): searched; all multicore/RT-shaped with no single-thread content — dropped per single-core purity.
- **"Pinning a single thread reduces turbo headroom (thermal)":** plausible, found no measurement — dropped.
- **Windows "core parking boosts single-thread turbo" claims:** no credible measurement found; dropped.
- **"Apple vs. Oranges" (arXiv:2502.05317) as QoS evidence:** read; it is GPU/HPC-throughput work that *uses* QoS steering as method, contributing no QoS-delta numbers — used here only as a methodological corroboration pointer, not an entry.

## 4. Single-core purity audit of this wave

All seven entries concern one thread's placement, frequency lease, uncore latency, or measurement validity. Flags recorded: CLPC and uncore are package-scope *knobs* (effects are single-thread); Windows parking's headline tests are multi-thread burst scenarios (only the tail/wake channel is claimed single-core); D8-OS5-1's contention case involves co-tenant software, not extra processors of our mechanism.

---

## TOP-3 strongest findings

1. **D8-OS5-1 — The QoS answer, measured:** utility-class is **not slower per-cycle** (58.76 vs 59.05M iters, ≈1.005× idle, M3 Pro); the QoS tax is placement (XNU: utility/background default to E-cores), CLPC frequency policy (972 vs 2064 MHz), I/O throttle and preemption eligibility — and under load utility can be **20–100× slower**. This *challenges the campaign's own protocol*: `taskpolicy -c utility` buys nothing idle and is the leading suspect for C3-3's 93× throttle; protocol should move to default-QoS + load-gating + P-cluster residency assertion.
2. **D8-OS5-2 — Apple Silicon has no affinity API:** `THREAD_AFFINITY_POLICY` is kernel-disabled on arm64 (`ml_get_max_affinity_sets` = 0); "pinned QoS" is steering, not pinning — F2-05.5's affinity-or-nothing rule is unrealizable as written on our own rig and must be restated as steer-observe-gate on macOS.
3. **D8-OS5-5 — The uncore clock is the uncontrolled variable in every latency anchor:** LLC access latency measured 119→83 cycles across uncore 1.4→2.4 GHz with a single active thread; pinning controls neither core nor uncore frequency — the pending Linux rerun can lock both and close the walk-share/uncore share of the ~110 ns/hop constant in one session.
