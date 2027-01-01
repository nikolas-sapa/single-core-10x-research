# P8-R19 raw source artifacts (fetched 2027-01-01, RESEARCH-ONLY session)

All text below transcribed directly from live fetches this session (curl of
arXiv abstract pages / HTML full text / HF blog / GitHub issue / Ranvier post),
not from memory or search summaries alone. Each block notes the URL and what
was verified in full text vs. search-summary-only.

## S1 — Sisyphus (arXiv:2612.31724, abs page fetched in full)

"In agentic coding workloads, execution alternates between a large language
model (LLM) provider, which serves each LLM call, and a general-purpose CPU,
which executes the harness (i.e., the software around the LLM) and its tools.
Unlike in conventional LLM serving, the CPU thus lies on the critical path and
becomes a bottleneck as LLM serving gets faster: across four real LLM
providers, the median CPU share of the end-to-end latency increases from
13.1-26.2% at the slowest provider to 50.3-67.3% at the fastest. ...
Using Sisyphus, we characterize 36 tasks, two harnesses, two LLMs, and two
high-performance CPUs (x86 and ARM), yielding 19 key observations and five
implications. Unlike in traditional benchmarks, the single-thread frontend,
especially branch prediction, is a key bottleneck: these workloads mispredict
branches 2.8-4.2x more often than server workloads, whereas neither halving
the cores nor SMT changes their median end-to-end latency by more than 0.3%.
Future CPUs should thus strengthen the single-thread frontend, starting with
branch prediction, and treat the harness as a first-order design target."
Authors: Morales Mariciano, Hu, Ferraro, Demiri, Cheng, Zhang, Liu,
Kanellopoulos, Mutlu, Picorel, Bera. Submitted 18 Dec 2026. Open-source:
github.com/Huawei-FroSA/Sisyphus.

## S2 — TokTier (arXiv:2607.29678, abs page fetched in full)

"LLM serving caches prompt KV state, yet most front ends still re-tokenize the
full request on every call. Coding agents pay most: sessions repeatedly submit
a long transcript after a small append, which can shift token boundaries near
the end of the prior sequence. Across 153,951 calls the median append is ~1.4K
characters; only 1.0-3.6% of calls start or rebuild a session, yet those carry
multi-million-character contexts. Fleet prompt-cache hit rate is 94.1%, and as
it approaches 0.99, tokenization grows from 10% to 64% of time to first token
(TTFT) in component measurements. TokTier is a stateful CPU+GPU tokenization
service for this two-mode workload, under one contract: emitted token IDs are
always identical to full reference tokenization. For session continuations it
re-tokenizes a small window around the append and splices only when a
per-request check finds a stable pre-tokenization boundary; failed checks
widen the window or fall back to full reference tokenization. ... Across 17
production tokenizer families, differential campaigns cover 1.5x10^10 split
checks, a 12.4 TB real-text corpus, and 93,000+ replayed agent steps, with
zero divergence. Incremental repair takes 0.5-1.1 ms from 100K to 3M
characters, up to 437x faster than HF tokenization and 2.1x faster at 1M
characters than the strongest cache-based baseline (Gigatoken) fully
prewarmed. GPU tokenization encodes a 1M-character request in 0.87 ms, up to
491x below HF and 23.4x below the fastest published CPU method on the same
protocol. With vLLM, median TTFT drops 16-34% and P99 TTFT 23% under recorded
bursts. Under a 50 ms P99 objective, a four-core repair pool plus one GPU
sustains 1,821 requests/s, where a 16-core stateless front end saturates at
40 requests/s."

## S3 — HF tokenizers v1.0.0 release blog (fetched in full, 2026-12-16)

URL: huggingface.co/blog/tokenizers-v1-release. "version 1.0.0 of the
tokenizers library: up to 50x faster than 0.23, with the same token ids in
99.99% of encodes." Technical deep-dive section headings (fetched): 1. SIMD
bitstreams (bitcannon) & dropping the Unicode dependency; 2. Compact
vocabulary lookups: perfect hashing (PtrHash); 3. Fast added-token matching: a
SIMD first-byte scan; 4. Caching in front of the BPE merge; 5. Faster BPE
merges: internal renumbering, a 512x512 hot grid, and hybrid engines; 6. Zero
memory allocations on the hot path (reusable scratch buffers); 7. Multi-
threading model. Appendix includes reproduction commands for figures 1/3.
Secondary sources (NOT independently verified): explainx/fosspost report
"3-30x single-threaded on Apple M4 Max, peaks to 60x for certain workloads."

## S4 — Ranvier post (fetched in full, 2026-05-25)

URL: ranvier.systems/2026/05/25/tokenization-is-the-bottleneck-youre-not-
measuring.html. Key transcribed numbers: proxy-layer tokenization via HF
tokenizers FFI "blocks for 5-13 milliseconds"; "At 20 concurrent users, we
measured tokenization accounting for 10.6ms of total routing overhead, while
the actual routing decision (a radix tree lookup) took 0.01ms" (tokenizer
~1000x the cost of the thing it feeds). LRU tokenizer cache measured hit rates
by content type: role tags 95%+, system messages 80-90%, user queries 10-30%.
Cap lesson: "refusing [>8KB texts] reintroduced a 5-7ms P50 regression at 20+
concurrent users"; raised cap to 64KB (~64MB/shard worst case). Thread-pool
offload pattern: one tokenizer instance per worker thread (crate not
thread-safe per instance). Single-source blog — mechanism real, numbers
discounted like the campaign's csveee handling.

## S5 — Don't Break the Cache (arXiv:2601.06007, abstract fetched in full)

Evaluation of prompt caching across OpenAI, Anthropic, Google on DeepResearch
Bench (multi-turn web-search agents), >500 agent sessions, 10,000-token system
prompts: "prompt caching reduces API costs by 41-80% and improves time to
first token by 13-31% across providers. We find that strategic prompt cache
block control, such as placing dynamic content at the end of the system
prompt, avoiding dynamic traditional function calling, and excluding dynamic
tool results, provides more consistent benefits than naive full-context
caching, which can paradoxically increase latency." Ablations over prompt
sizes 500-50,000 tokens and tool call counts 3-50: universal linear cost/TTFT
benefits after the provider caching token minimum.

## S6 — MCPGAUGE (arXiv:2508.12566, HTML v1 fetched in full)

Overhead dimension (RQ4) verified in full text: "Tool calls come with a steep
price: integrating MCP context expands the input token by 3.25x to 236.5x,
inflating FLOPs, memory footprint, latency, and API usage fees." 160-prompt
suite, 25 datasets, six commercial LLMs, 30 MCP tool suites, ~20,000 API calls.
NOTE: the per-call 311 ms MCP-layer mean latency figure seen in search
synthesis was NOT found in the fetched text and is NOT booked; search-summary
figures for per-call transport overhead (median 12.4 ms stdio / 23.7 ms
HTTP-SSE, attributed to arXiv:2601.17549 in search results; in-host stdio/HTTP
well under 1 ms per arXiv:2610.30157) are [ACADEMIC, author-reported,
search-summary only] and labeled accordingly.

## S7 — XGrammar (arXiv:2411.15100, abs page fetched in full)

"...executing context-free grammar requires going through several stack states
over all tokens in vocabulary during runtime, bringing non-negligible
overhead... XGrammar accelerates context-free grammar execution by dividing
the vocabulary into context-independent tokens that can be prechecked and
context-dependent tokens that need to be interpreted during runtime...
Evaluation results show that XGrammar can achieve up to 100x speedup over
existing solutions. Combined with an LLM inference engine, it can generate
near-zero overhead structure generation in end-to-end low-LLM serving."
(MLSys 2025.) The ~36 us/token vs 4,000-9,000 us/token for Outlines/llama.cpp
figures seen in search synthesis are paper-body numbers NOT verified in this
session's fetch — carried as [ACADEMIC, author-reported, search-summary only].

## S8 — vLLM issue #52471 (fetched in full, opened 2026-08-15)

Title: "Streaming input: per-chunk arrival cost is O(cumulative prompt),
making long multimodal sessions quadratic." Body: "in a live multimodal chat
session, sending a constant-size delta (~300-600 tokens + 0-1 image) per turn
costs ~150 ms more on every successive turn — ~130-600 ms on turns 1-6 rising
to 1.4-3.5 s by turn 16 (three independent runs), i.e. O(everything) per
arrival and O(n^2) for a whole conversation. The same client protocol driving
SGLang's session API stays flat (~410 ms at turn 16), so the growth is
engine-side, not client- or workload-side." vLLM v0.25.1, gemma-4-31B-it,
TP=4. Single-source field measurement (issue, not paper) — labeled as such.

## Search-summary-only items (NOT fetched; cited with discount or dropped)

- TokTier-related press (aimodels/AILog) repeating the 64% TTFT figure —
  consistent with fetched S2 abstract; no independent number taken.
- "Dynamic Tool Gating and Lazy Schema Loading..." (arXiv:2604.21816) —
  mechanism claim only (lazy schema loading eliminates the tools tax);
  abstract not fetched; used as [ACADEMIC, mechanism-level].
- "Characterizing CPU-Induced Slowdowns in Multi-GPU LLM Inference"
  (arXiv:2603.22774) — CPU-side tokenization threads competing with the
  serving engine; abstract not fetched; [ACADEMIC, search-summary only].
- Harness phase-split numbers ("container init 31-48%, tool execution 13-24%,
  LLM reasoning 40-45%") from harness-engineering.ai blog — single source,
  NOT booked; mentioned only as an open-falsifier target in E7.
