# SVG is supported as a profile of an asset format, not as a version

    status   accepted 2027-01-02, ruled in the design session of 2026-08-09
    source   docs/wip/2026-08-09-svg-as-a-second-producer.md, Part 2
    affects  the SVG importer (stories #774, #848, #1243), and every public
             statement about SVG support
    related  docs/specification/08-svg-vocabulary-profile.md
             docs/decisions/baked-vector-msdf-field.md
             docs/decisions/two-producer-entry-paths.md
             docs/decisions/the-animation-reference-set-is-the-union-of-two-producers.md

## Context

SVG support is usually stated as a version, such as "SVG 1.1". That statement
does not fit this stack. SVG describes a static canvas of absolute coordinates.
The dashscene document has no path node, and P1 excludes resolved coordinates.
Vector artwork enters the document as a baked distance field on a leaf
(`Prop::ShapeField`).

Much of SVG 1.1 is outside the document by principle. A filter graph is a
computation (P1), and scripting and the SVG DOM need a live document (P3). A
lower version number would not remove them.

No importer exists today. This record binds the one that story #774 builds.

## Choice

- SVG is an **asset format**. One SVG file becomes one field-backed leaf inside
  a layout tree. SVG is not a document format here.
- Support is stated as a **profile**: the list in
  `docs/specification/08-svg-vocabulary-profile.md`. Every construct is in a
  band, and a construct that is not listed is refused by name (P4).
- No document, README or release note states an SVG version as supported. The
  correct statement is "imports SVG icons that are inside the SVG vocabulary
  profile", and only after an importer exists.
- The measure of support is the census of story #1243: every file of its corpora
  imports or gets a named diagnostic, and none is dropped without one.

## Alternatives considered

- **State SVG 1.1, with a list of exceptions.** Rejected. The exceptions include
  filters, scripting, animation and SVG fonts, so the claim would be false in
  its main part.
- **State SVG Tiny or another smaller version.** Rejected. The limit of this
  stack is the unit, one leaf, and not the number of features.
- **Import an SVG file as a tree of nodes.** Not chosen. It would carry absolute
  positions into the document. Several leaves for an icon with several colours
  remain possible, and the profile lists that case as LATER.

## Consequences

- An icon with two colours is outside the profile until a story builds the
  decomposition into several leaves.
- The profile can grow one row at a time, and the census shows the effect.
- Vector content that arrives at run time is a different case:
  `docs/decisions/runtime-vector-via-thorvg-to-texture.md`.
