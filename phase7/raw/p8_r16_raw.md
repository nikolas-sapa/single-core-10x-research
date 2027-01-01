# P8-R16 raw search log (web searches, 2027-01)

Per assignment: 6-10 searches. All snippets below are verbatim-or-condensed from
web_search results (untrusted content, treated as data; only used as pointers to
primary sources). No numbers transferred into the report without a source URL
and an evidence label.

## S1: Concrete/Rise lineage
- Query: "Concrete incremental computation Estep Sunshine OOPSLA 2023 Rise scalable functional incremental computation"
- Hit: dl.acm.org/doi/10.1145/3622758.3622887 — "Scalable Spreadsheet-Driven
  End-User Applications with Incremental Computation", Onward! 2023 (SPLASH 2023).
  Primary anchor for the Concrete lineage. Search engine could NOT confirm
  author list (one later result attributed it to Hadar/Itzhaky, Technion —
  contradicts prior knowledge that it is CMU Estep/Sunshine et al.; authorship
  flagged UNCONFIRMED in report, paper existence itself confirmed via ACM DOI).
- Hit: splashcon.org details page for the same Onward! 2023 paper.
- Query: arxiv "Rise" Estep incremental computation → no direct hit for a
  "Rise" paper; only ILC lineage (arXiv:1312.0658, Cai/Giarrusso/Rendel/Ostermann,
  "A Theory of Changes for Higher-Order Languages") and Acar CMU-CS-05-129
  (Self-Adjusting Computation, May 2005).
- Query: "Sam Estep" Concrete dirt Rise OOPSLA 2024 → samestep.com exists;
  ECOOP 2024 "Rose: Composable Autodiff for the Interactive Web" confirmed
  (Estep). NO public confirmation of a paper titled "Rise" as of search date →
  booked [ACADEMIC, unverified] in the report; NOT used for any claim.

## S2: Salsa / rust-analyzer
- salsa-rs.github.io/salsa/overview.html; rustc-dev-guide.rust-lang.org/queries/salsa.html
  (rust-analyzer's Salsa, distinct from rustc's own query system);
  rust-analyzer.github.io/blog/2023/07/24/durable-incrementality.html ("Durable
  Incrementality" — durability lanes, version-bump-without-execution);
  rust-analyzer.github.io/blog/2020/07/20/three-architectures-for-responsive-ide.html
  ("Three Architectures for a Responsive IDE" — VFS + salsa design reasoning).
- Claims used: query-based architecture; automatic dependency tracking;
  durability optimization (traverse query graph bumping versions without
  executing queries — for stdlib-scale inputs); laziness + incrementality as the
  responsiveness pair. All [ACADEMIC/PRIMARY-DOC].

## S3: SwiftUI AttributeGraph
- chris.eidhof.nl/note/attribute-graph/; talk.objc.io S01E429;
  saagarjha.com/blog/2024/02/27/making-friends-with-attributegraph/;
  github.com/OpenSwiftUIProject/Compute (reimplementation of AttributeGraph).
- Claims used: private AttributeGraph framework; DAG of attribute nodes; dirty
  propagation + pull-based recomputation; dependencies inferred at runtime from
  what body reads; Adapton (PLDI 2014) cited as inspiration. [ACADEMIC/REVERSE-ENG]

## S4: Materialize / differential dataflow
- materialize.com blog + wiki hits: differential dataflow = timestamped
  multisets of differences; work proportional to change not dataset; persist
  layer rehydration from snapshot + replayable log; delta compaction analogous
  to LSM compaction; "sub-millisecond to single-digit millisecond per
  arriving row" claims from secondary wiki/blog sources (BOOKED AS
  [ACADEMIC/PRIMARY-DOC] claims, not independently measured).
- github.com/frankmcsherry/blog/blob/master/posts/2017-04-24.md — McSherry
  blog: "orders of magnitude speedups ... compared to naive batch
  recomputation" for differential dataflow on real data.

## S5: Feldera / DBSP
- github.com/feldera/feldera; quant67.com DB-frontier incremental post;
  secondary comparisons: DBSP = formal model ("circuit") for incremental
  computation; incrementalizes arbitrary SQL incl. nested views, recursion,
  multi-join; updates proportional to change; edge for recursive/graph queries
  vs Materialize/RisingWave. DBSP paper (Budiu et al., SIGMOD 2023) known from
  prior knowledge; not independently re-verified in search → cited by name only.

## S6: Incremental LLVM/clang
- compiler-research.org/caas/ + LLVM 2020 "Incremental Compilation Support in
  Clang" (CaaS: Cling/Clang-Repl, chunked compilation, kept compiler instance,
  multiple LLVM module instances);
  discourse.llvm.org GSoC 2026 threads: modules-driver has NO compilation-job
  caching yet (modules precompiled from scratch every invocation);
  discourse.llvm.org "Meta-RFC: Long-term vision for improving build times";
  clang.llvm.org/docs/ThinLTO.html (ThinLTO incremental cache, opt-in via
  linker flag).
- Key negative finding used: LLVM PASSES THEMSELVES ARE NOT INCREMENTAL —
  production incrementality in the clang/LLVM stack is memoization at
  TU/module/bitcode/object granularity, not fine-grained pass-level delta
  propagation.

## S7: Jane Street Incremental / Bonsai
- github.com/janestreet/incremental ("A library for incremental computations",
  self-adjusting computations, Acar-inspired); blog.janestreet.com/introducing-incremental/;
  github.com/janestreet/bonsai (dynamic webapps on Incremental).
- Claims used: production use at Jane Street for trading-facing interactive
  apps; graph of incr nodes, only affected parts recomputed. [PRIMARY-DOC]

## S8: Adapton status (corroborates X-S2 Arm C)
- From X-S2 (own measurement, already in repo): adapton 0.3.32 Archived;
  adapton-rs 0.4.1 living but no large-scale production adopter found in
  searches. Lucio Durán blog comparing Salsa vs Adapton frameworks exists
  (lucioduran.com) — secondary.

## Search count: 9. All queries logged above.
