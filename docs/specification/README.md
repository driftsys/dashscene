# specification

Requirements: what the system must do.

Read in order. A new topic takes the next free number; nothing is renumbered to
make room, so gaps and out-of-sequence arrivals are expected and cost nothing.

- [01-goals-and-requirements.md](01-goals-and-requirements.md) — G1-G3, R1-R7
- [02-principles.md](02-principles.md) — P1-P5, binding on all downstream work
- [03-target-hardware-rules.md](03-target-hardware-rules.md) — R-T1..R-T5
- [04-figma-vocabulary-profile.md](04-figma-vocabulary-profile.md) — the
  NOW/LATER/REJECT triage the validator enforces
- [05-qualification.md](05-qualification.md) — E1-E7; requirement → criterion →
  case → proof
- [06-dashc-figma-lowering.md](06-dashc-figma-lowering.md) — the Figma lowering
  spec (stories #139 and #17)
- [07-embedding-and-distribution.md](07-embedding-and-distribution.md) —
  R-E1..R-E22; what an engine host and its package must satisfy (story #1125,
  with R-E22 added by issue #1389)
- [08-svg-vocabulary-profile.md](08-svg-vocabulary-profile.md) — the
  NOW/LATER/REJECT list for SVG icons; requirements on story #774, which is not
  built (story #1242)

See the `sdd-working-memory-lifecycle` rule.
