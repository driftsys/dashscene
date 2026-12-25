# The checks added after the review of the pull request

Each check, the mutation it was shown to fail on, and the first message
unless the row says otherwise. Some messages are shortened. Every file was
restored after its run. The checks of the step itself are in
`../task7/mutations.md`.

| gate | mutation | message |
| --- | --- | --- |
| ffi-check | `ClipStateOf` grows an occlusion piece by nothing | an occlusion piece one step past the left limit has the clip state None, not OneBox |
| ffi-check, package gate | `MostOrderedRuns` is 18, and 100000 | MostOrderedRuns is 18, not the recorded 64 |
| package gate | `DsShade` without `DsClipCoverage` | the clip's coverage does not multiply the shape's |
| package gate | `DsShade` without the opacity | the node's opacity does not multiply the coverage |
| package gate | the plain fill's coverage without the opacity | the node's opacity does not multiply a plain fill's coverage |
| package gate | the plain fill's return without `paint.w == 0u` | a clipped fill takes the plain fill's return, which has no clip |
| package gate | `centre = quad.xy` in `DsShade` | the shape is not placed about the centre of its box |
| package gate | the radial arm calls `gradient_diamond_t` | a radial gradient is drawn with another parameterization |
| package gate | the angular arm calls `gradient_radial_t` | an angular gradient is drawn with another parameterization |
| package gate | the diamond arm calls `gradient_radial_t` | a diamond gradient is drawn with another parameterization |
| package gate | the parameterization read from `frame.w` | the gradient's parameterization is not read from its own word |
| package gate | `clamp_radii` called in `rounded_box_sdf_clamped` | a value that is constant or linear over the quad is computed for every pixel |
| package gate | `_kindSet = bits;` deleted | `ApplyKindSet` does not store the bits it applied |
| package gate | the early return tests `_kindSetApplied` alone | `ApplyKindSet` does not return early for an unchanged set alone |
| package gate | `SetAtlases` does not destroy its materials when it throws | `SetAtlases` no longer destroys the materials and the sheets it made when it throws |
| package gate | the general program without the loop under `DS_ONE_CLIP_BOX` | a program with clip boxes to test has no clip code |
| package gate | the general program reads a clip box in the vertex stage under `DS_ONE_CLIP_BOX` | the file names a `DS_ONLY_*` keyword outside `DsKind`, `DS_DRAWS_STROKES` and `DS_CLIP_BOX`; a second test then fails with: a program that draws every kind can read a clip box in the vertex stage, as a fifth storage buffer |
| package gate | `CutForGate` outside `#if DASHSCENE_RENDER_GATE` | names `CutForGate` outside `#if DASHSCENE_RENDER_GATE` |
| package gate | the build of the render gate's player defines another symbol | the render gate's player is built without `DASHSCENE_RENDER_GATE` |
| package gate | the `clip-loop` take removed from `ClipTakes` | `DashsceneRenderGate.cs` does not contain the list of the four takes |
| package gate | `BeginClipTake` does not set `CutForGate` | `bool BeginClipTake(` does not contain the assignment of `_painter.CutForGate` |
| package gate | `CutRuns` called without the frame's bound | `BrgPainter.cs`'s `CutRuns` no longer cuts this frame's instances with the stated call, which ends in `most` |
| package gate | a bound of 0 outside `#if DASHSCENE_RENDER_GATE` | `BrgPainter.cs`'s `CutRuns` does not begin with `var most = DrawRouting.MostOrderedRuns;` |
| editor gate | the shading as it was before the review | with `DS_ONE_CLIP_BOX` alone, the vertex stage of `UnlitOverlay.shader` declares [_DsClipBoxes, _DsExtents, _DsInstances, _DsPaints], and only a program for one kind of paint or for glyphs may read `_DsClipBoxes` there; a later message for the set with `DS_HAS_STROKES`: the vertex stage declares 5 storage buffers |
| render gate | the general program draws a gradient as a solid | clip-general: gradient probe, kept: the point reads (0.000, 0.000, 1.000), not (0.000, 1.000, 0.000) |
| render gate | the clip loop returns 1 in the gradient, stroke and glyph programs | clip-general: glyph probe, cut: the point reads (0.000, 0.000, 0.000), not (0.000, 0.000, 1.000); later the clip-loop frame fails at the gradient, stroke and glyph probes, cut |
| render gate | `OneBox` and `Loop` exchanged in `OrderedRunAgreement`'s result, in one run with a second mutation that fails first at three strokes | 0 of 10 ordered run(s) of the UnlitOverlay frame have the clip loop, and 1 the code for one clip box |
| package gate | `all(_DsCorners == 0.0)` as `any(...)`, and as `true` | a rounded fill takes the plain fill's return, which has square corners |
| package gate | the plain fill's distance taken from `quad.xy` | a plain fill is not placed about the centre of its box |
| package gate | the linear arm calls `gradient_radial_t` | a linear gradient is drawn with another parameterization |
| package gate | the paint's alpha dropped from the final return | the paint's own alpha does not multiply the coverage |
| package gate | the paint's alpha dropped from the plain fill's return | a plain fill's own alpha does not multiply its coverage |
| package gate | `shape = 1.0` for a fill in the general arm | a fill does not take its coverage from the distance to its box |
| package gate | `DsStripRow(0u)` | a gradient does not read its own row of the strip |
| package gate | the two axes of the radial gradient exchanged | a radial gradient does not take its two axes in order |
| package gate | the two axes of the angular gradient exchanged | an angular gradient does not take its two axes in order |
| package gate | the two axes of the diamond gradient exchanged | a diamond gradient does not take its two axes in order |
| package gate | the distance to the rounded box with radii of 0 in place of `_DsCorners` | the shape does not have the corners of its node |
| package gate | `halfSize = quad.zw` | the shape does not have half the size of its box |
| package gate | `plainHalf = quad.zw` | a plain fill does not have half the size of its box |
| package gate | the gradient points deleted from `JudgeClip`; the stroke points; the glyph points | `JudgeClip` does not read exactly the stated points |
| package gate | `#define DASHSCENE_RENDER_GATE` in `BrgPainter.cs`; the symbol in the scripting defines of `DemoBuild.cs` | `DASHSCENE_RENDER_GATE` is named outside an `#if` by more than the build of the render gate's player |
| ffi-check | `ClipStateOf` grows an occlusion piece by nothing on the top edge; on the right; on the bottom | an occlusion piece one step past the top limit has the clip state None, not OneBox; the same for the right and the bottom |
| ffi-check | `CutRuns` passes `MostOrderedRuns` to `TryCut` in place of `most` | with a bound of 0 a solid draws with Solid, not General |

One mutation of `ClipStateOf` survives and is accepted: a piece grown by the
edge width without the outset. A node with an outset above zero is never cut
into pieces, so no frame shows a difference.
