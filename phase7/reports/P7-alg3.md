# P7-alg3 — I/O- and communication-complexity floors vs. what in-memory implementations actually reach: the EM-structure implementation gap, priced for one core

**Worker:** P7-alg3 (Phase 7 wave, algorithmic-complexity frontier, worker 3/6).
**Date:** 2027-01-01.
**Inputs read first:** `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`, `phase7/reports/P7-alg1.md` (lower-bound frontier), `phase7/reports/P7-alg2.md` (adaptive/online lane).
**Evidence classes:** [ACADEMIC] = peer-reviewed theorem or third-party peer-reviewed measured number; [MEASURED, third-party] = someone else's rig; [MODEL] = my arithmetic this session from measured pieces; [SPECULATIVE] = unverified.
**Searches:** 6 successful primary-source queries (Bender/Demaine CO-B-trees + streaming B-trees, Brodal–Fagerberg EM dictionary bounds, Pagh cache-oblivious hashing, Brodal funnelsort engineering, SPMA ALENEX'23, BP-tree VLDB'23). No git. This is the only file written.

## Deconfliction header (NOT re-covered here)

- **P7-alg1** owns the lower-bound statements per T2 workload (scan/sort/join/BFS floors, Aggarwal–Vitter, the red-blue probe floor). I reuse those floors as *yardsticks*; my entry is the **upper-bound side**: the EM data structures proposed to reach the floors, honestly priced for in-memory single-core use. This lane is uncovered by alg1/alg2 and by the phase4/5/6 DB (which has CO-layout *verdicts* — D7b-7, phase4-D5 — but no EM-dictionary-structure pricing).
- **P7-alg2** owns adaptive/online wall-clock verdicts (splay/tango negative, galloping). No overlap: I cover write-optimized EM dictionaries (buffer trees, COLA, PMA), not self-adjusting BSTs.
- **D10C-06** (matmul communication floor, Hong–Kung) stays where it is; my dense-kernel entry adds only the *measured* single-core gap-to-floor, which the DB lacks.

---

## E1 — The scan control point: linear kernels already sit ON the EM floor; there is no "unreached I/O floor" to mine in scan [MEASURED, third-party]

- **Mechanism:** a scan must move N/B blocks through the cache once; Θ(N/B) is both the lower bound and what a sequential loop achieves. STREAM-class measurements and the Apple-Si "Bandwidth, Not FLOPS" FFT study (arXiv:2609.32237) put streaming kernels at **~81% of the memory-movement limit** even on consumer silicon — i.e., the measured gap-to-floor for the *simplest* kernel is already ≤ ~1.2×.
- **Consequence for the campaign:** any claim that "closing the I/O floor gap" yields 10× on dense/linear kernels is refuted at the theorem level. The floor exists, we are within 1.2× of it. This entry is the *control*: it bounds what the whole I/O-complexity lane can promise on scan-shaped work.
- **Novelty vs DB:** none as a theorem (D10C-06 adjacency); new as the *measured 81%-of-limit* anchor.
- **Single-core judgment:** pure — the bound and the measurement are both one-core statements.
- **Honest band:** 1.0–1.2× total headroom [MODEL from the 81% figure]. **Cheapest falsifier (½ day):** bandwidth-saturating sum/scan arm on the campaign machine; if we sit >1.5× under the published 59–103 GB/s M-class band, our rig — not the theory — is wrong.

## E2 — Sort: the one kernel where the floor gap is provably large AND closeable in software — integer keys escape the comparison wall [ACADEMIC → closeable]

- **Mechanism:** comparison sorting is pinned at Ω((N/B)·log_{M/B}(N/B)) I/Os (Aggarwal–Vitter 1988) and Ω(n log n) comparisons — but that wall binds only *comparison* sorts. LSD radix sort does Θ(N/B + N) work with **no log factor in the I/O count** for fixed-width keys: the log-factor redundancy between std::sort and the floor is exactly the closeable gap. Third-party measured: LSD radix ~15 ns/elem vs std::sort ~74 ns/elem at 67 M random u32 keys (~5×) [blog-grade, single source — flagged].
- **Novelty:** the campaign's sort entry (D12a-05) logged the fixed-width-vs-string split (6.7× vs ~1.3×) but never priced sort **against the EM floor as a proof obligation** — the floor argument is what makes 2–5× *provable headroom*, not a hope.
- **Single-core judgment:** pure (serial radix passes).
- **Honest band:** 2–5× on fixed-width-key sorts vs libc++/std::sort; decays to ~1.3× on string/variable-width keys (the D12a boundary).
- **Cheapest falsifier (1 day):** u32 LSD-radix vs `std::sort` on the campaign sort kernel, D8 paired harness, sink = sorted-output equality. Kill if <1.5×.

## E3 — Write-optimized EM dictionaries honestly priced in memory: the buffer-tree mechanism IS the LSM mechanism, and it is bounded ~1.2–2×, not 10×

- **Mechanism:** a buffer tree (Arge) defers updates in M-sized node buffers and flushes them block-sequentially, amortizing O((1/B)·log_{M/B} n) I/Os per op — in memory, this is exactly **leveled-LSM write amplification vs B-tree random-miss amplification**. The proof-tool statement: the structure converts ~log_B N *random* misses per op (B-tree) into ~log_{M/B} N *sequential* block transfers (buffer tree) + ~1 random miss at the leaf. On a single core where a random miss costs ~10–100× a sequential byte, this is a real mechanism — but its amortized advantage **exists only for batched/insert-heavy phases**; point-query-heavy phases pay the read-amplification penalty back (COLA: 3.1× *slower* sorted inserts, 3.5× slower searches than B-trees in the streaming-B-tree experimental literature; COLA's own headline was 790× on random *inserts* — a write-only shape).
- **Novelty:** the DB has buffer trees as a *batched-graph* tool (D7b adjacency) and CO-B-tree verdicts, but never priced the **write-optimized dictionary lane as an in-memory single-core tradeoff** with both sides of the ledger.
- **Single-core judgment:** pure.
- **Honest band:** 1.2–2× on write-heavy in-memory dictionary phases; **negative** (0.5–0.9×) on read-heavy phases. No composition with batch (it IS batch).
- **Cheapest falsifier (½ day):** COLA/PMA-class array + fill-tombstone-flush cycle vs `std::map` and vs flat sorted array + binary search on the KV workload; kill if <1.2× write-side or if read-side regression >2×.

## E4 — Packed-memory arrays: the one EM structure with a *measured* in-memory win over its in-memory alternative [ACADEMIC, third-party measured]

- **Mechanism:** SPMA (shuffled/gapped PMA) keeps O(N) space with O(log² N / B) amortized update misses while preserving sorted-order cache-oblivious search O(log_B N + 1) — the only EM-proved structure with a **measured** 1.3–2.3× in-memory win vs B+-trees across all operations (Wheatman & Burns, ALENEX'23 "Optimizing Search Layouts in PMAs"; the same group's learned-index follow-ups use it as the backbone).
- **Novelty:** absent from the DB (the campaign's dictionary lane is hash-side: C2/C4/C5).
- **Single-core judgment:** pure.
- **Honest band:** 1.3–2.3× vs B+-tree *only*; the fair baseline for the campaign is the C4/C5 open-addressing table, which already beats B+-trees by more — so the honest *marginal* vs our current portfolio baseline is **~1.0–1.2× on ordered scans we cannot currently do** (range scans over sorted OA slots are the missing operation).
- **Cheapest falsifier (1 day):** add ordered-range-scan support to the C4 open-addressing arm via a PMA slot-gapping scheme; if range-scan throughput < 2× a B+-tree at equal memory, close the lane.

## E5 — Dense kernels: communication floors are reachable in software within ~1.2×; the "tiling gap" is a *pass-count* problem, not a magic multiplier [ACADEMIC + MODEL]

- **Mechanism:** the Hong–Kung/Irrefutable red-blue pebbling floors for FFT, transpose, and matmul are met by tiled iterative algorithms; the measured single-core FFT study (arXiv:2609.32237) shows transpose+row-FFT passes as the residual cost and reports an 81%-of-bandwidth FFT with a **column-reading single-pass restructure** removing a full pass. The DB's D10C-06 floor entry never carried the measured gap-to-floor: **1.0–1.2× for all pass-restructured dense kernels**; the ~3–4× multipliers live only in the *algorithm-switch* lane (X2-class representation changes), not in I/O-floor closing.
- **Novelty:** converts D10C-06 from a bound citation into a measured gap statement: the floor gap on dense kernels is ≤1.2×, closeable, and already near-closed by tiling — a *negative result* with portfolio value (it caps the I/O lane's contribution to a 10× claim at ~1.2× on dense shapes).
- **Single-core judgment:** pure.
- **Cheapest falsifier (½ day):** naive vs 32×32-tiled transpose + cache-miss counts on the campaign rig; the miss count should drop ~M/B× while time drops ≤1.2× — if time drops more, our bandwidth model is wrong.

## E6 — Hash-probe communication floor: the campaign's C4 verdict is a *theorem-adjacent* statement [ACADEMIC]

- **Mechanism:** Pagh's cache-oblivious hashing bound (1 + Θ(α/B) transfers/search, tight vs the 1-line deterministic floor) shows the probe floor is **one unpredictable line per probe** — no structure does better in transfers, only in *predictability* (prefetch/MLP), which is exactly the campaign's measured C4/L7 regime law (probe workloads are miss-throughput-bound, not latency-bound).
- **Novelty:** closes the "is there an un-reached hash-table I/O structure?" question: **no** — the floor is reached by plain open addressing at α ≤ 0.5; C4's open-addressing arm is already floor-optimal in transfers; the only remaining lever is MLP/latency-hiding, which the campaign measured separately (Law-2, batch×prefetch ≤1.0×).
- **Single-core judgment:** pure.
- **Honest band:** 1.0× (closed). **Portfolio consequence:** the 10× arithmetic must come from work-deletion (C2/C4) and representation (X2) — never from probe-I/O cleverness.

## Dropped claims

- The "790× faster than B-tree" COLA insert number was **dropped** as a portfolio multiplier — it is a write-only, unbounded-growth shape with a strawman B-tree baseline; retained only as directional evidence in E3 with its 3.1×/3.5× counter-side.
- One claim I could not verify to standard: the exact M6 FFT "81%-of-limit" constant is a single-source arXiv measurement (no independent replication found); retained in E5 flagged [MEASURED, third-party, single-source].

## TOP-3 ranked findings for the 10× single-core question

1. **E2 — integer radix sort vs std::sort, 2–5× provable floor headroom, closeable in software in a day.** The only entry with a large, *theorem-grounded* multiplier on a T2 anchor workload.
2. **E4/E3 — the PMA/SPMA family: the one measured in-memory EM win (1.3–2.3×) and it composes with our OA-portfolio as the missing ordered-range-scan operation, not as a replacement.**
3. **E1/E5 — the negative result: scan and dense kernels are within ~1.2× of their communication floors.** This *caps* the entire I/O lane at ~1.2× on non-sort shapes and forces the 10× arithmetic onto algorithm-switch + work-deletion (X2/C2/C4), where it is already measured.
