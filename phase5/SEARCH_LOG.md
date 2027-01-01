# SEARCH LOG — campaign-wide search methodology and coverage

*Aggregated from every worker report (each carries its own per-session method
section); this file is the cross-campaign index. Created Phase 6 close.*

## Protocol (evolved, final form)

1. **Deconfliction-first:** every worker reads FINDINGS_MAP.md + all NOVELTY_DBs
   (and sibling reports) BEFORE searching; grep-verifies its lane is empty;
   states what it checked in the report header.
2. **Primary-source rule:** every number traced to a primary source (paper PDF,
   patent, spec, production commit) or dropped. Search-synthesis claims are
   never booked without a primary.
3. **Rate-limit discipline:** HTTP 429 → 30–60 s backoff, single retry, never
   hammer. Across ~89 workers, ~700+ successful web searches; fewer than 40
   429 events, all recovered.
4. **Verify-or-drop:** unverifiable threads are logged (DB Appendix B, ~120
   entries across phases) with the reason — never silently dropped, never
   invented. Caught fabrications: "TRAPT", "Vulcan", "SPS-ADL", "UPSCALE",
   "2.7× BMSSP", "swing/split sort", "Intel CECP", "SF-line", "ASPERR" — all
   resolved as nonexistent/garbled and recorded to prevent re-hunting.

## Coverage by wave (workers × searches, from ledger + reports)

| Wave | Workers | Completed | Domain focus |
|---|---|---|---|
| Phase 2 | 5 | 5 | adversarial re-verification of Phase 1 |
| Phase 3 | 5 | 5 | evidence campaign, benchmark forensics |
| Phase 4 | 8 divisions | ~20 techniques | breakthrough hunt, composition laws |
| Phase 5 W1 | 16 planned | 10 (+2 recovered) | 12 frontiers first pass |
| Phase 5 W2 | 16 planned | 1 (r4 stats audit) | red team |
| Phase 6 W1 | 16 | 16 | 12 divisions + cross-domain |
| Phase 6 W2 | 14 | 14 | divisions #2 + composition C1/C5 |
| Phase 6 W3 | 12 | 12 | divisions #3 |
| Phase 6 W4 | 15 | 15 | divisions #4 + C2/C3 + rt-c5 |
| Phase 6 W5 | 15 | 15 | divisions #5 + e-imv/e-wdcensus/e-champ |
| Phase 6 W5b | 2 | 2 | e-law2x, e-e30b |
| Phase 6 W6 | 13 | 13 | division closure audits + c4-comp |
| **Total** | **131 launched** | **121 completed** | rest blocked on API/plan limits, all logged |

## Saturation evidence (why the campaign stopped expanding)

- All 12 divisions closed at mechanism-class granularity by their own wave-6
  auditors, each with a coverage table and residual list (phase6/d*-6.md).
- Canon audits closed BFS/sort/scan/grep standard algorithms (d6-algo5/6).
- Historical seams mined to exhaustion; 18-point absorption continuum
  (d9-hist6); zero new multipliers in the last two discovery waves.
- The remaining work is a queue of DESIGNED falsifiers and unmeasured
  compositions (phase6/SYNTHESIS.md Addendum 4; composition_model_v2.py
  _pending fields) — execution, not discovery.
