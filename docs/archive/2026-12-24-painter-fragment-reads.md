# The Unity painter's per-instance table reads move to the vertex stage

    status    ARCHIVED 2026-12-24 — specification of step 1 of story #1504,
              implemented. The owner chose the three steps and their order. The
              rest, except where a sentence names the owner, is the session's.
              Amended the same day, after the cause of issue #1509 and a
              cross-check. Its content is owned by "Two draw paths" of
              docs/design/unity-csharp-host.md, and its reading by "The
              vertex-stage reads, an interim reading (2026-12-24)" of
              docs/design/android-toolchain.md.
    scope     `unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl`
              under `DASHSCENE_PROCEDURAL`, its gates in `unity/package-gate`
              and `unity/editor-compat`, and the records named in section 8
    evidence  docs/archive/2026-12-24-painter-fragment-reads/, whose README
              lists what it holds of `probe-1504/` and `step1-1504/`

## 1. Intent and why

A solid pixel costs the painter 1.96 ms per megapixel and the Canvas 0.28. The
probe found that most of that is one read: `DsShade` loads the 80-byte
`_DsInstances` row for every fragment. Every value in that row, and in the table
rows it names, is constant over the instance, so the vertex stage can read them
once and pass them on.

The probe's variant C did this. At rest, `gpu mean` in ms:

| scene        | shipped | variant C | Canvas |
| ------------ | ------: | --------: | -----: |
| `surfaces`   |   11.07 |      6.18 |   2.21 |
| `typography` |    7.49 |      2.86 |   1.63 |
| `layout`     |    6.91 |      3.63 |   2.18 |

The probe alternated its arms inside one launch, not across launches as D1's
procedure asks.

**Step 1 is not expected to meet the GPU clause of D1.** Variant C misses it by
1.22 to 3.96 ms. Story #1504 stays open after this change.

## 2. Goals, non-goals, anti-goals

Goals:

- On the procedural path the fragment stage reads no `_DsInstances`,
  `_DsPaints`, `_DsStrokes` or `_DsGlyphs` row. A plain solid pixel reads no
  buffer.
- The picture does not change, or each difference is explained.
- On the procedural path the fragment stage holds no value at 16 bits, which is
  the cause of issue #1509, and a gate holds that.

Non-goals:

- **Step 2, with its own probe and spec**: the per-corner arithmetic, and one
  fragment program per kind of paint. In the probe, variant D (that arithmetic
  done per vertex) took a rounded fill from 1.03 to 0.40 ms per megapixel and a
  gradient from 1.42 to 0.71. Variant E (only the plain solid path compiled)
  took a solid from 0.60 to 0.29.
- **Step 3**: the owner revisits the criterion if rounded and gradient fills
  cannot reach the Canvas.
- The clip boxes. A clip range has no fixed length, and passing the first box
  flat (variant H) was slower than variant D on `surfaces` and `typography`.
- The BatchRendererGroup path and the lit classes, except the precision of the
  texture declarations they share.
- The GLES capability question of issue #1492.
- The camera size `DashsceneCanvasBaseline` gives documents. The plan files it.

Anti-goals:

- No distance, coverage or gradient arithmetic is written or changed in HLSL
  (R-T5).
- No scratch arm document or measurement keyword enters the product.
- No golden or threshold is changed to absorb a picture difference.

## 3. What the fragment stage reads today

On the procedural path, in `DsShade` and the functions it calls:

| source                   | plain solid   | rounded solid | gradient       | stroke         | glyph          | after step 1      |
| ------------------------ | ------------- | ------------- | -------------- | -------------- | -------------- | ----------------- |
| `_DsInstances` `.Quad`   | yes           | yes           | yes            | yes            | yes            | interpolant       |
| `.Corners`               | yes           | yes           | yes            | yes            | yes, atlas box | interpolant       |
| `.Shade`                 | `.x`          | `.x`          | `.x`           | `.x`           | `.x`           | interpolant, `.x` |
| `.Pivot`                 | no            | no            | no             | no             | no             | not passed        |
| `.Paint`                 | yes           | yes           | yes            | yes            | yes            | interpolant       |
| `_DsPaints`              | colour, 1 row | colour, 1 row | handles, frame | no             | no             | interpolants      |
| `_DsStrokes`             | no            | no            | no             | colour, params | no             | interpolants      |
| `_DsGlyphs`              | no            | no            | no             | no             | colour, params | interpolants      |
| `_DsClipBoxes`           | no            | 2 rows a box  | 2 rows a box   | 2 rows a box   | 2 rows a box   | unchanged         |
| `_DsExtents`             | no            | no            | no             | no             | no             | vertex, as today  |
| strip and atlas textures | no            | no            | strip          | no             | atlas          | unchanged         |

The table states what each kind uses. The compiler may load more than one path
needs. `_DsClipBoxes` is read only with `DS_HAS_CLIPS`, and `_DsStrokes` only
with `DS_HAS_STROKES`. A solid that a clip range names takes the rounded column
whatever its corners are.

## 4. Constraints

**Interpolants: 8, in 25 components.** Two exist today and are interpolated; six
are `nointerpolation`:

| interpolant | type     | value                                      |
| ----------- | -------- | ------------------------------------------ |
| `local`     | `float2` | unchanged                                  |
| `placed`    | `float2` | unchanged                                  |
| `quad`      | `float4` | `_DsQuad`                                  |
| `corners`   | `float4` | `_DsCorners`                               |
| `opacity`   | `float`  | `_DsShade.x`                               |
| `paint`     | `uint4`  | `_DsPaint`                                 |
| `row0`      | `float4` | the kind's first fixed row                 |
| `row1`      | `float4` | the kind's second fixed row, 0 for a solid |

`instance` goes. Variant C had nine: it also passed `Pivot` and all of `Shade`.
`SV_POSITION` adds 4 components. If each interpolant took a whole vector the
count would be 32, or 36 with the position.

| limit                                    | guaranteed | source                                                       |
| ---------------------------------------- | ---------: | ------------------------------------------------------------ |
| Unity `#pragma target 4.5`, interpolants |         15 | Unity 6000.3 manual: 4.5 includes 3.5, 3.5 `interpolators15` |
| GLES 3.1 `MAX_VARYING_VECTORS`           |         15 | OpenGL ES 3.1 specification, section 11.1.2.1 and tables     |
| GLES 3.1 `MAX_FRAGMENT_INPUT_COMPONENTS` |         60 | the same, table of fragment shader limits                    |
| GLES 3.1 `MAX_VERTEX_OUTPUT_COMPONENTS`  |         64 | the same, table 20.43                                        |
| Vulkan `maxVertexOutputComponents`       |         64 | Vulkan specification, "Required Limits"                      |
| Vulkan `maxFragmentInputComponents`      |         64 | the same                                                     |

All four shaders declare `#pragma target 4.5`. No limit was read from the Pixel
5's driver, and none has to be: the count is inside every guaranteed minimum.
Metal's limit was not looked up; variant C's nine were not drawn on Metal, so
the plan's Mac pictures are the check there.

**Vertex-stage buffers: from 2 to at most 4.** `_DsInstances` and `_DsExtents`
are already read there. Reading `_DsPaints`, `_DsStrokes` and `_DsGlyphs` there
is new.

| class, all keywords on | vertex today | fragment today | vertex after | fragment after |
| ---------------------- | -----------: | -------------: | -----------: | -------------: |
| `UnlitOverlay.shader`  |            2 |              4 |            4 |              1 |
| `Text.shader`          |            2 |              4 |            4 |              1 |

Text keeps `_DsPaints` because its shading falls through to the fill path for a
kind that is not text. Four is Vulkan's guaranteed minimum for
`maxPerStageDescriptorStorageBuffers`, so there is no spare one, as there is
none in the fragment stage today. The variant with both `DOTS_INSTANCING_ON` and
`DASHSCENE_PROCEDURAL`, which is compiled and never drawn, may reach five: the
four, and the instance data buffer.

**This widens issue #1492.** GLES 3.1 guarantees 0 shader storage blocks in the
vertex stage. A device that exposes 2 or 3 could draw the ordered path today and
could not after this change. There the overlay class and text could draw nothing
while the painter reports success (`docs/design/unity-csharp-host.md`, "Two draw
paths"). Under Vulkan the Pixel 5 reports
`SystemInfo.maxComputeBufferInputsVertex` as 524288 (the same section), so the
target is not limited. No gate here runs GLES. The Pixel 5's GLES driver
reported 4 to wgpu (`docs/design/android-toolchain.md`, the D3a section), but
wgpu's GLES backend answers with the fragment limit where the vertex one is 0,
so that number does not settle the vertex count.

**Reads past a table's end.** The compiler loads every row a kind could need and
then selects. In variant C's GLES text the vertex stage loads the solid row,
both gradient rows and both stroke rows for every instance, so an index can be
past the buffer's end; the value is discarded. The shipped vertex stage already
does this: it loads `_DsExtents` at index `0xFFFFFFFF` for an instance with no
occlusion piece. The Vulkan Guide ("Robustness") says that such a read returns
zero with `robustBufferAccess` and is undefined behaviour without it. Whether
Unity enables that feature on the Pixel 5 is **unverified**; the plan's phone
session looks for it.

**Shared text.** `unity/package-gate` reads the shader as text. Its
`procedural_blocks` and the span scan in
`the_ordered_row_is_ds_instance_in_field_order` both take the first `#endif` as
the end of a procedural block, so new code must nest no conditional in one.

## 5. Alternatives considered

- **Variant B alone: pass the instance row, keep reading `_DsPaints` per
  fragment.** It equals C on a solid (0.59 and 0.60 ms per megapixel) and drew
  exact pictures on two scenes. Refused: `surfaces` stays at 9.58 ms against
  6.18.
- **Variant C: pass the instance row and the fixed rows.** Chosen.
- **Rely on the flat values alone for issue #1509.** Refused. `local - centre`
  is still computed per fragment. Variants B and C hold no coordinate at 16 bits
  only because of how the compiler allocated their temporaries.
- **Declare only the strip at full precision.** Refused: `_DsAtlas` is a second
  `mediump` texture, and its temporary has the same exposure.
- **Steps 1 and 2 together.** Refused by the owner's order. Step 2 changes
  arithmetic, and so needs the WGSL source changed. One change that moves values
  and changes arithmetic could not attribute a picture difference to either.
- **A second fragment body for the procedural path.** Refused: the two draw
  paths would hold two copies of the composition.
- **A smaller instance row, still read per fragment.** Not measured. The table
  rows would still be read per fragment.

## 6. The design

**One fragment body, two sources of values.**

- A new function reads the kind's two fixed rows from the tables. It is the only
  code that indexes `_DsPaints`, `_DsStrokes` and `_DsGlyphs`. It returns zero
  in `row1` for a solid. The source names one row for a solid; the compiled code
  may load more (section 4).
- On the procedural path `DsVertex` calls it and writes the six flat
  interpolants. `DsShade` restores the values from them and calls neither
  `DsLoad` nor the new function.
- Each arm of `DsShade` takes its rows from a wrapper, `DsShadeRows`, called
  with its own kind. On the BatchRendererGroup path the wrapper calls the new
  function, so a pixel loads the rows of that kind only. The reads stay in the
  fragment stage. On the procedural path it returns the interpolants.
- The expressions in `DsShade`, `DsGradientColour`, `DsMsdfSample` and
  `DsClipCoverage` stay as they are. Only the names their operands come from
  change. The gradient still uses `paint.y` for the strip's row.

| shader                | gets                                                    |
| --------------------- | ------------------------------------------------------- |
| `UnlitOverlay.shader` | the change on its `DASHSCENE_PROCEDURAL` variants       |
| `Text.shader`         | the same                                                |
| `LitOpaque.shader`    | no procedural variant; the same reads in the same stage |
| `LitCutout.shader`    | the same as `LitOpaque.shader`                          |

All four, on every variant, also get the strip at full precision, because they
share its declaration. No reading here covers the lit classes' cost.

No `.shader` file and no C# code changes: `Material.SetBuffer` and the property
block bind by name, not by stage.

**Issue #1509: the cause, and the change that removes it.** The overlay variant
`layout` draws with (`DASHSCENE_PROCEDURAL` and `DS_HAS_STROKES`) holds
`local - centre`, and its distance to the half size, in a `mediump` temporary.
The compiler shares that temporary with the sample of `_DsGradientStrip`, which
`TEXTURE2D` declares as a `mediump` sampler. `Quad` is `highp` in that variant.

- Observed: the compiled GLES text, and that `local - centre` truncated to 16
  bits fits ten edges of the shipped picture within 0.014 of coverage.
- Inferred until the phone session: that the Vulkan binary has the same
  allocation. `CompileVariant` returns no data for a Vulkan fragment stage.
- Metal does not show the defect: the Mac's `layout` edges match the geometry.
- S1, RR1, G1 and A6 were drawn with `DASHSCENE_PROCEDURAL` alone, so their
  exact pictures say nothing about this variant.

`_DsGradientStrip` and `_DsAtlas` are declared with `TEXTURE2D_FLOAT`. In
`ShaderLibrary/API/Vulkan.hlsl`, `GLES3.hlsl` and `Metal.hlsl` of
`com.unity.render-pipelines.core`, it expands to `Texture2D<float4>`. With the
strip alone declared so, no overlay variant has a `mediump` temporary left, and
text keeps only the atlas sample in one.

**The gate forbids every `mediump` value, not only coordinates.** The compiled
text copies a table row into a `highp` temporary before it computes with it, so
a check by operand name would need to follow values through temporaries. After
the change nothing needs 16 bits: colour could be held there at a cost of at
most one level of 255, but one shared temporary is what let a coordinate in.

## 7. Left to the builder

- The names of the new function and of the interpolants, and their semantics'
  order.
- Whether `opacity` shares a vector with another value, if a reading shows it
  matters.
- The form of the restore in `DsShade`: the five existing names, or locals.

- Whether the new function selects between the solid and gradient index before
  the load, which would keep both `_DsPaints` reads inside the table.

## 8. How it is verified

| gate                        | needs            | shows                                                                                                             | cannot show                                                                     |
| --------------------------- | ---------------- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| `unity/package-gate`        | nothing          | which function indexes which table, each interpolant, and both textures' declared precision                       | what the compiler keeps, or that the HLSL compiles                              |
| `just unity-conformance`    | editor           | `Sdf.hlsl` evaluates to the table. The file is not edited, so this only confirms no change                        | the composition in `DashsceneInstance.hlsl`                                     |
| `just unity-editor`         | editor           | the variants compile for Vulkan, GLES and Metal. New: the buffers and the precision in the compiled GLES fragment | the Vulkan binary, which `CompileVariant` returns empty for a fragment          |
| `just unity-render`         | editor           | the order fixture's seven composite pixels and the ink checks, on Metal                                           | a gradient's or an edge's colour; any Vulkan or GLES behaviour                  |
| `just unity-demo … compare` | editor           | that nothing else moved, on Metal; the control is two byte-identical base runs                                    | issue #1509 or its removal; the recipe itself only compares painter with Canvas |
| the Pixel 5                 | editor and phone | cost, and the picture on the target's driver                                                                      | another device, driver or graphics API                                          |

No committed golden image is drawn by the Unity painter, so no golden can catch
a change here.

**Pictures.** Three arms on the phone: `before` (shipped), `float` (shipped,
with the two declarations) and `after-float` (this change complete).

- `float` against `after-float`: equal on every document and scene. Only the
  source of the values differs, and nothing is held at 16 bits in either.
- `before` against `float`: a colour and an alpha that were held at 16 bits can
  each be low by 2^-11, so at most 1 level of 255, except at the edges and
  glyphs below.
- `surfaces`: the probe's B equalled the shipped picture in every pixel. C
  differed on 11,775 px, 11,731 of them exactly +1 in blue, so the difference
  enters with the `_DsPaints` and `_DsStrokes` rows. The plan compares the
  compiled text before the phone session, then names the node and explains or
  bounds every differing pixel.
- `layout`: ten edges are within **0.015 of coverage** of the scene's geometry:
  `wide` top, bottom and right; `one` top and bottom; `two` top and bottom;
  `tall` top, bottom and left (the `grid-*` nodes of
  `corpus/showcase/src/layout.rs`). The shipped picture fails eight of them, and
  variant B passes all ten.
- `typography`: `_DsAtlas` changes precision, so inside a glyph's quad a channel
  may move by at most `floor(255 / 2048 * (P + 2)) + 1` levels, where `P` is the
  largest `TextAtlas.PixelRange` the scene draws with. The sample is low by at
  most 2^-11 and `msdf_coverage` multiplies that by `P`; the stored alpha and
  colour add 2^-11 each. Outside the glyphs the rules above hold.

**Cost.** By D1's procedure: one installed player, interleaved launches, rotated
display, two rounds. S1 (a solid) and G1 (a gradient) are read under all three
arms. The change holds if `after-float` is below `before` on both by more than
the band. If `float` alone costs more than `before` by more than the band, the
report says so first. The three scenes, at rest and in a transition, are
recorded as an **interim reading**. Story #1451's six rows are taken again at
the end of story #1504, not here.

**Records this change makes false or incomplete:**

- `docs/design/unity-csharp-host.md`: "Two draw paths" (the vertex-stage read
  and its GLES bullet), "The shading specialises by the document's kind set"
  (the stroke table read, `DsShade`'s early return) and "What the gates see, and
  what none of them does".
- `docs/technotes/unity-painter-gpu-cost.md`: "What is inference" and "Limits".
- `docs/design/android-toolchain.md`: a new section after "The Unity painter
  beside a faithful Canvas (2026-12-23)".
- `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`:
  "Results against D1", a pointer to the interim reading. The verdicts stay.
- `docs/roadmap.md`, the paragraph on epic #1441.
- `unity/com.driftsys.dashscene/CHANGELOG.md`, "Unreleased".
- Comments in `DashsceneInstance.hlsl`: on `instance` in `DsVaryings`, on
  `_DsInstances`, on `DsLoad` ("each stage calls it once"), and on the stroke
  arm ("gating it gates the read as well"). In `Runtime/PaintBindings.cs`, the
  comment on `Atlas`, which names a `TEXTURE2D` declaration.
- `.claude/skills/project-gates/SKILL.md`: what `just unity-editor` now reads.

`docs/features.md` compares the shipped readings, which are retaken at the end
of the story. It does not change here.

## 9. Trace links

- Satisfies: the first item of story #1504's "What this story does", and one
  reading of the first item of its "Done when".
- Refs: #1504, #1509, #1492, #1441, #1451, #1448, #1449.
- Constrained by: R-T5 in `docs/specification/03-target-hardware-rules.md`; D1
  in
  `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`.
- Precedent: D2 of `docs/decisions/tables-the-vertex-stage-reads.md`, the lean
  painter's test for this route: every value a fragment needs of the table is
  constant across the instance.
