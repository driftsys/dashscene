# Issue #1509: why the painter's edges on `layout` are wrong (step 1 of #1504, 2026-12-24)

**Stop A, with the operand corrected.** The overlay variant that `layout` draws
with (`DASHSCENE_PROCEDURAL + DS_HAS_STROKES`) holds `local - centre` in a
`mediump` temporary. The original wording, that `Quad` is loaded into one, is
wrong for this variant. The phone has not confirmed it: Task 5's `float` arm does.

## What the compiled GLES text shows

`gles/base/UnlitOverlay-DASHSCENE_PROCEDURAL-DS_HAS_STROKES.glsl`, fragment
stage. `Quad` is loaded into `u_xlat1`, which is `highp`. Then:

    u_xlat3.xy = u_xlat1.wz * vec2(0.5, 0.5) + u_xlat1.yx;            // centre, highp
    u_xlat16_3.xy = (-u_xlat3.xy) + vs_TEXCOORD0.yx;                  // local - centre, mediump
    u_xlat16_3.zw = (-u_xlat1.zw) * vec2(0.5, 0.5) + abs(u_xlat16_3.yx); // |..| - half, mediump
    ...
    u_xlat16_3 = textureLod(_DsGradientStrip, u_xlat7.xy, 0.0);       // the reason it is mediump

`TEXTURE2D(_DsGradientStrip)` compiles to `uniform mediump sampler2D`. The
compiler reuses the temporary that takes the sample, so the coordinate is
`mediump` too.

What each overlay variant assigns to its `mediump` temporary, apart from the
strip sample and the output colour:

| keywords beside `DASHSCENE_PROCEDURAL` | assigned from | a coordinate? |
| --- | --- | --- |
| none | `Quad` | yes: `Quad` itself |
| `DS_HAS_CLIPS` | `_DsPaints` (solid colour) | no |
| `DS_HAS_STROKES` (`layout`) | `local - centre`, its distance to the half size, `_DsStrokes` colour | **yes** |
| both (`surfaces`) | `_DsPaints` and `_DsStrokes` colours | no |

`Text.shader` holds glyph colours, the atlas and strip samples and one
comparison mask there, and no coordinate, in both of its variants.

**With `_DsGradientStrip` declared `TEXTURE2D_FLOAT`** (`gles/float-strip/`), the
overlay has no `mediump` temporary left in any variant. The edit was made in a
scratch copy of the package, not in the worktree.

## The numeric prediction

`local - centre` held at 16 bits and truncated toward zero, everything else at 32
bits. From `crosscheck/table-1509.md`; `mac-edges.py` recomputes the model from
`corpus/showcase/src/layout.rs` and prints the same values.

| edge | exact | model | A (shipped) | B |
|---|---|---|---|---|
| wide top | 0.304 | 0.362 | 0.349 | 0.296 |
| wide bottom | 0.296 | 0.300 | 0.290 | 0.284 |
| wide right | 0 | 0, or 0.5 when `local.x` is just under | 0 and 0.491 | 0 |
| one top | 0.704 | 0.737 | 0.736 | 0.705 |
| one bottom | 0.896 | 0.925 | 0.930 | 0.899 |
| two top | 0.704 | 0.719 | 0.721 | 0.705 |
| two bottom | 0.296 | 0.312 | 0.310 | 0.295 |
| tall top | 0.304 | 0.350 | 0.346 | 0.307 |
| tall bottom | 0.896 | 0.975 | 0.974 | 0.889 |
| tall left | 0 | 0, or 0.062 when just under | 0 and 0.065 | 0 |

Independent check, `precision-search.py`, run before the strokes-only text was
read: of all 2,048 combinations of ten intermediate values held at 16 bits,
rounded to nearest or truncated, 16 fit the red rect's four edges. All 16
truncate `local - centre`. None holds `Quad`, the half size, the centre or
`local` at 16 bits. The compiled text's own combination, `local - centre` and the
distance, is one of the 16.

## Observed, and inferred

Observed: the text above; the pictures; that the model fits all ten edges within
0.014.

Inferred: that the phone runs the same allocation. It draws with Vulkan, and
`CompileVariant` returns no data for a Vulkan fragment stage. That the Adreno
driver evaluates `mediump` at 16 bits and truncates is read from the pictures,
not from a document or a disassembly.

## Why the cause is not in what both stages share (stop C)

B and C use the same vertex positions, `local` interpolant and C# rows as A, and
B matches the geometry within 0.012 on the ten edges. Both were compiled again
here with `DS_HAS_STROKES` (`gles/probe-b-c/`): neither holds a coordinate in a
`mediump` temporary. This is the text the probe had not captured.

## What this changes for the later tasks

- **Passing the row flat does not remove the cause by design.** `local - centre`
  is still computed in the fragment stage. B and C escape because the compiler
  allocated its temporaries differently, and any later edit can change that. The
  direct removal is `TEXTURE2D_FLOAT` for the strip. For `Text.shader`, the
  atlas is a second `mediump` texture with the same exposure.
- **Task 2's check, that the fragment stage declares no `_DsInstances`, does not
  test this defect.** The check that does is that no `mediump` temporary takes a
  coordinate. The gate now logs what is needed for it.
- **S1, RR1, G1 and A6 were drawn with `DASHSCENE_PROCEDURAL` alone, not with
  the strokes-only variant that `layout` uses.** The spec's statement that they
  drew with "this same variant" is corrected in the spec's amendment. The
  probe's logs read back `DASHSCENE_PROCEDURAL` alone for all four, the variant
  with `Quad` in the `mediump` temporary. Their exact pictures say nothing about
  the strokes-only variant. That those boxes are exact at 16 bits would explain
  them; their coordinates were not checked here.

## `surfaces`

A and B load the solid colour from `_DsPaints` into a `mediump` temporary; C
reads its red, green and blue from a `highp` interpolant. B equals A on every
pixel and C differs from B on 11,775, of which 11,731 are exactly +1 in blue.
That is consistent with the colour's precision being the source. It was not tested.

## `DOTS_INSTANCING_ON`

No fragment text (all four shaders, every kind keyword) loads a `_Ds*` instance
value, or a value computed from `local` or `placed`, into a `mediump` temporary.
The lit classes do load `unity_DOTSInstanceDataRaw` into `mediump` temporaries,
but those are URP's spherical-harmonics coefficients, the operands paired with
`unity_DOTS_SHAr` to `unity_DOTS_SHC`. `LitOpaque` and `LitCutout` also keep the
result of comparing `_DsCorners` with zero in one, as a mask and not as a
coordinate.
So the lit classes do not show this defect in the GLES text. The allocation is
not guaranteed there either. This text reads instance data from a constant
buffer; the Vulkan variant was not read.

## Does Metal show the defect?

No. `base/compare/02.png` is `layout` from the Mac comparison, 640x480, Metal.
On the red rect the picture reads 0.319, 0.346, 0.335 and 0.335 at the top,
bottom, left and right edges. The geometry gives 0.320, 0.347, 0.333 and 0.333;
the 16-bit model gives 0.333, 0.365, 0.333 and 0.333. `mac-edges.py` prints the
other three rects, which also follow the geometry: the largest difference is
0.005, apart from rows of the small rect that cross its rounded corners. So no
picture taken on this Mac can test the defect or its removal.

