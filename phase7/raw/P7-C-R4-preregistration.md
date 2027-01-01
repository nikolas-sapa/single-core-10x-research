# P7-C-R4 pre-registered audit rules (written before matching/measuring)

1. Deconfliction match rule: a blind mechanism counts as COVERED if NOVELTY_DB.md
   or phase7/reports/ contains an entry about the same mechanism class — judged by
   the named lineage (e.g. "self-adjusting computation", "Acar"), or an explicit
   description of the same underlying idea. Grep hits are only leads; each hit is
   confirmed by reading surrounding lines. If the DB matches only the surface
   keyword but not the mechanism (e.g. "FFT" mentioned for a different purpose),
   it counts as PARTIAL and is listed as such.
2. Evidence classes in this audit: [MATCH-confirmed] (read context, same mechanism),
   [MATCH-partial] (related but distinct mechanism), [MISS] (no hit on any
   reasonable keyword).
3. Capture-recapture rule: unit of analysis = mechanism class (not individual
   citations, not speedup claims). n1 = mechanism classes in the 12 blind reports;
   n2 = mechanism classes in the specialist corpus (phase6/NOVELTY_DB.md entries +
   phase7 P7-* specialist reports, deduplicated by class); m = classes found by
   both. N-hat = n1*n2/m (Lincoln-Petersen), with Chapman and CI also reported.
   Assumptions and biases stated in the report body.
4. Iron rule: no speedups multiplied across workloads/baselines; T1/T2/T3 kept
   separate where the source reports separate them.
