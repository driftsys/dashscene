# SVGO is not a preprocessor for SVG import

    status   accepted 2027-01-02, ruled in the design session of 2026-08-09
    source   docs/wip/2026-08-09-svg-as-a-second-producer.md, Part 4
    affects  the SVG importer (stories #774 and #848)
    related  docs/specification/08-svg-vocabulary-profile.md
             docs/decisions/figma-importer-deno-plus-dashc-wasm.md

## Context

SVGO is a Node tool that makes SVG files smaller. Its default preset converts
shapes to paths, applies CSS inline and collapses groups. The SVG importer needs
the same kind of normalisation, so SVGO is an obvious candidate for a step in
front of it. This record states why it is not used, so that the proposal does
not return without new evidence.

The facts about SVGO are for version 4.0.2.

## Choice

SVGO does not run on the compile path. Story #774 plans the importer with `usvg`
inside `dashc` for the normalisation. That importer is not built, and it must
read the original file.

SVGO can still be used by hand to prepare a fixture, when the result is
committed and reviewed.

## Why

- **P4 decides it.** SVGO removes content without a report: `removeHiddenElems`,
  `removeUselessStrokeAndFill` and `mergePaths` do this by design. A construct
  that must produce a named diagnostic could disappear before the importer reads
  the file.
- **It does not convert a stroke to a fill.** Story #848 needs that conversion,
  and SVGO has no plugin for it.
- **Its goal is fewer bytes, not fewer commands.** `makeArcs` turns curves into
  arcs and `convertToQ` turns cubics into quadratics. The baker accepts neither.
- **It adds a Node step that `dashc.wasm` cannot call.** What it does that is
  useful here, `usvg` does too.

## Consequences

- `usvg` also drops constructs without an error. The importer must therefore
  check the raw XML before `usvg`; the profile lists the cases.
- New evidence that would reopen this record: an SVGO mode that reports every
  construct it removes, and that runs without Node.
