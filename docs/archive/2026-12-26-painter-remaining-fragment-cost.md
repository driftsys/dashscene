# The Unity painter's remaining fragment cost

    status    APPROVED FOR PLANNING 2026-12-26 — specification of step 2b of
              story #1504. Nothing here is implemented. The controller session
              made the rulings that this text marks "ruling", under the owner's
              delegation of 2026-12-25. They are not the owner's words. A
              choice marked "decision" is the author's. The text was revised on
              2026-12-26 with the controller's rulings after an independent
              cross-check.
    scope     the ordered draw path of `unity/com.driftsys.dashscene`:
              `Runtime/Shaders/DashsceneInstance.hlsl` under
              `DASHSCENE_PROCEDURAL`, `UnlitOverlay.shader`,
              `Runtime/DrawRouting.cs`, `Runtime/KindSetKeywords.cs`,
              `Runtime/Engine/BrgPainter.cs`,
              `Runtime/Engine/OrderedDrawPass.cs`; one added function in
              `crates/dashscene-gpu/src/shaders/sdf.wgsl`; the gates of
              section 8 and the records of section 9
    evidence  `probe3-1504/RESULTS.md` ("probe 3"), in
              `driftsys/dashscene-v021-lanes/`, outside this repository. The
              pull request that archives this file archives the probe with it.
              Step 2a: docs/archive/2026-12-24-painter-run-programs/

A name marked **(new)** does not exist yet. Every other symbol was found in the
tree at `67fbd84f`.

## 1. Intent and why

After step 2a the painter's GPU frame time at rest on the Pixel 5 is below the
Canvas's on `layout` and above it on `surfaces` and `typography`. The criterion,
D1 of
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`,
asks for at or below the Canvas on each scene, with no tolerance above.

Probe 3 found what is left:

- **A test for an edge width of zero or less runs for every pixel.** It is in
  `DsScaledDistance`. Without it the six-layer document A6 falls from 3.002 to
  2.575 ms.
- **The text program without a clip box holds the code of every kind of paint.**
- **One gradient program holds four parameterizations.**
- **A stroke shades its empty middle.**

This step removes the four, and gives square solids a program of their own. It
also corrects the policy at the bound on the number of runs, which step 2a left
with a known fault.

## 2. Goals, non-goals, anti-goals

**Goals**

- G1. No program for one kind of paint tests the edge width in its fragment
  stage, and an edge width of zero or less still draws a hard edge.
- G2. Every program of `Text.shader` on the ordered path holds glyph code only.
- G3. Each gradient type is drawn by a program that holds its parameterization
  and no other.
- G4. A stroke does not shade the part of its box that its band cannot reach,
  also when the node is rotated.
- G5. A frame gives up the kind programs only when that saves draws above the
  run bound, and gives up the square program first.
- G6. A solid without a rounded corner is drawn by a program that selects no
  corner radius.
- G7. The change is measured as a whole on the Pixel 5, against the Canvas and
  the empty floor in the same session.

**Non-goals: what is not in step 2b**

- The lit classes and the BatchRendererGroup path (section 6.8).
- The first frame after an entry loads (issue #1513), the read past the end of
  `_DsExtents` (issue #1512), and OpenGL ES devices (issue #1492).
- Faster frames above the bound. **Ruling: accepted.** The general program keeps
  the edge width test, so such a frame gains nothing from section 6.1.
- The six-row retake, and any change of the criterion. The retake follows this
  step. A change of the criterion is the owner's ruling.

**Anti-goals**

- No second copy of a shading formula.
- No picture change except the one section 8.3 names.
- No allocation on a steady document.
- No change to what `dashscene-gpu` draws.

## 3. Constraints

- **P2.** A painter only colours. The hole in a stroke is cut from the box the
  runtime resolved, and changes which pixels are shaded, not what is drawn.
- **R-T5.** `Sdf.hlsl` is generated from `sdf.wgsl` by `just sdf-hlsl`. A
  distance or a coverage formula is added there and not in HLSL.
- **R-E22.** Every material the painter draws a document with has a probed pixel
  in the render gate. This step gives each gradient type its own material, and
  `v03-paint.dsb` has gradient types with no such pixel today.
- **R-E6.** The gate's host keeps every variant, so each keyword name is
  compiled in every combination.
- **D1.** A painter mean at or below the Canvas's meets the clause. One above it
  by more than the band fails. One above it by the band or less is no result.
- **Four storage buffers in the vertex stage**, `MostVertexBuffers` in
  `unity/editor-compat/DashsceneEditorCompat.cs`.
- **Draw order is the picture.** Runs are contiguous and never sorted.
- **No conditional inside an `#ifdef DASHSCENE_PROCEDURAL` block.** The package
  gate reads such a block up to its first `#else` or `#endif`. Use
  `#if DS_ORDERED`.

## 4. The measured basis

All numbers are from probe 3: one APK, Pixel 5, Vulkan, 2340x1080, at rest, GPU
frame time in ms. P is the shipped painter. RAMP has no edge width test. TEXTK
has a text program for glyphs only. SQ adds the square program to P, SG adds the
gradient types to SQ, W adds hollow strokes to SG, and WQ is W with RAMP and
TEXTK. PORT is the shading of probe 2, written by hand.

**Measured**, round 1 / round 2:

| arm    | A6            | `surfaces`    | `typography`  | `layout`      |
| ------ | ------------- | ------------- | ------------- | ------------- |
| P      | 3.000 / 3.004 | 2.708 / 2.724 | 1.768 / 1.770 | 1.628 / 1.660 |
| RAMP   | 2.570 / 2.580 | not read      | 1.616 / 1.640 | 1.490 / 1.490 |
| TEXTK  | 3.000 / 3.008 | not read      | 1.730 / 1.730 | 1.654 / 1.658 |
| SQ     | 2.540 / 2.530 | 2.720 / 2.720 | 1.660 / 1.662 | 1.620 / 1.644 |
| SG     | 2.530 / 2.534 | 2.500 / 2.510 | 1.660 / 1.668 | 1.640 / 1.640 |
| W      | 2.530 / 2.532 | 2.290 / 2.304 | 1.660 / 1.660 | 1.620 / 1.618 |
| WQ     | 2.530 / 2.516 | 2.080 / 2.080 | 1.586 / 1.536 | 1.500 / 1.500 |
| Canvas | 2.570 / 2.568 | 2.188 / 2.186 | 1.598 / 1.600 | 2.154 / 2.170 |

`typography` was read in six launches. The means are P 1.771, RAMP 1.620, TEXTK
1.730, PORT 1.567, WQ 1.564 and the Canvas 1.615. The range is 0.050 for WQ and
0.038 for the Canvas.

Difference from P, mean of two rounds, with the larger spread in brackets:

| arm   | A6             | `typography`   | `layout`       |
| ----- | -------------- | -------------- | -------------- |
| RAMP  | -0.427 (0.010) | -0.141 (0.024) | -0.154 (0.032) |
| TEXTK | +0.002 (0.008) | -0.039 (0.002) | +0.012 (0.032) |

On `surfaces` the gradient types gave -0.215 (SQ to SG), hollow strokes -0.208
(SG to W), and RAMP with TEXTK -0.217 (W to WQ).

**Inferred**

- That a program without the test costs what RAMP costs when the zero case is
  handled outside it. The fragment text is the same.
- That most of what RAMP leaves on `typography` is the text program.

**Not verified by the probe**

- The exact code of this step. WQ has its set of changes, but draws a stroke's
  ring as four rectangles and not as trapezoids, takes the hole's depth from
  unclamped radii, and does not handle an edge width of zero or less.
- The picture for an edge width of zero or less.
- Rotated strokes, clipped strokes, and translucent pieces of a cut stroke.
- CPU time, transitions, the first frame of a new program, OpenGL ES on a
  device, and the lit classes. One device and one driver were read.

## 5. Alternatives considered

**A. No program for square solids. Rejected by ruling: the program is built.**
An earlier ruling left it out, because RAMP alone brings A6 to 2.575 ms against
the Canvas's 2.569. It was reversed, for three reasons:

- WQ, the arm that was measured below the Canvas on all three scenes, has the
  program. Without it, the set of this step would match no measured arm.
- The margin on `typography` is thin: 0.051 ms, with a range of 0.050.
- The program still gains after the edge width fix: on A6 WQ reads 2.523 and
  RAMP 2.575, and the square program is the only change between them that A6 can
  show.

Without RAMP it gave -0.467 ms on A6 and -0.108 on `typography`. Against it:
PORT has no square program and reads 1.567 on `typography`, where WQ reads
1.564; and on `layout` WQ is 0.010 ms above RAMP, inside the spread. It costs
one keyword name, three materials, a test of four radii per solid and one more
draw on `layout`.

**B. The zero edge width.** Chosen: the cut decides it, section 6.1. The others:

- _In the vertex stage, by dividing by a very small width._ It leaves the
  fragment text the same as RAMP's. At a distance of exactly 0 it gives half
  coverage, so it also needs a bias of half a ramp in the box and the radii. The
  small width must be relative to the coordinates, or float32 loses the bias. It
  is new arithmetic with its own error, for a case that no shipped host asks
  for.
- _By replacing the value in `_DsGlobals.x`._ The same precision problem, and
  the clip loop would lose the exact answer that `coverage` gives it for zero.
- _A keyword._ It doubles the combinations of two shaders.
- _Refusing a width of zero or less in `BrgPainter.EdgeWidth`._ It is a public
  property, and a hard edge is documented behaviour. Refusing it is a break for
  a host and gives nothing that the chosen form does not.

**C. Strokes as four rectangles, as the probe drew them.** Two rectangles span
the full width and two fill the sides, so a corner of a side lies in the middle
of a long edge. A GPU rounds each vertex to a grid, so on a rotated node that
corner can leave the long edge. A pixel there is then missed or blended twice.
Rejected for the form of section 6.5, which has as many vertices.

**D. A smaller hole inset at round corners.** The band clears a corner of radius
`r` at 0.29 `r` along the diagonal, so the hole could be larger. Not measured,
and the probe's inset reaches the result. Rejected.

**E. The policy at the bound. Ruling: section 6.6.** Four others are recorded
and not built:

- _A choice between the full cut and the cut by material key alone_, which was
  the first ruling. A frame of alternating square and rounded solids is one run
  today. It would lose the kind programs above 64 such runs.

- _A budget of extra runs_, keyed minus material, in place of a bound on the
  total. It would remove the cliff at one extra run, but its value needs a
  reading of what an extra draw costs against what the programs save, per
  document.
- _Merging runs inside one material run by a cost model._ It needs an area per
  run and rates per device.
- _Removing the bound._ A document that alternates kinds would cost one draw per
  instance. Step 2a read 400 draws at 4.085 ms of GPU time and one draw at
  0.795.

## 6. The design

### 6.1 An edge width of zero or less is decided by the cut

**What the case is for.** `coverage` in `sdf.wgsl` treats a width of zero or
less as a hard edge, so that a division by zero cannot give a NaN.

**Who can produce it.** Only a host that assigns `BrgPainter.EdgeWidth`, a
public float whose default is 1. The samples and the render gate set it to
`orthographicSize * 2 / pixelHeight`, which is above zero for a usual camera and
zero for an orthographic size of zero. `ds_runtime_set_aa_band` cannot produce
it: it sets the band of the occlusion pass in the runtime, and the painter does
not read that value. The lit classes and the BatchRendererGroup path shade with
`DsShade`, which calls `coverage` itself.

**Decision: a frame whose edge width is zero, below zero or almost zero is cut
by the material key alone.** `DrawRouting.CutRuns` tests
`!(EdgeWidth >= LeastEdgeWidth)` once per frame, so a NaN takes the same way.
`LeastEdgeWidth` **(new)** is one constant, `1e-4f` (ruling).

**Why the limit is not 0.** `BrgPainter.UploadHeap` binds the scalars again only
when `scalars != _boundScalars`, and Unity's `Vector4` comparison calls two rows
equal when their distance is below 1e-5, as the comment there says. After a
frame at width 0, a width of 5e-6 is therefore not bound: the shader still reads
0, while a cut with the limit 0 would choose programs without the test. A step
from 0 to 1e-4 or more is always bound. The limit also keeps `halfSize / width`
in `DsVertex` far from overflow in the kind programs. A width between 0 and 1e-4
is still drawn as a ramp of that width, by the general program. There a width
near 1e-38 can overflow that division, as today, and this step does not change
it.

**In such a frame** every node draws with the general program and every run
takes the clip state of the document, as in cut (c) of section 6.6. The general
program alone keeps the test:

- A new macro `DS_GENERAL` **(new)** is 1 on the ordered path in the overlay
  class when no `DS_ONLY_*` keyword is set, and 0 otherwise.
- `DsScaledDistance` keeps its present expression under `DS_GENERAL`, and
  returns `d` in every other program.
- `DS_CLIP_BOX` becomes `DS_ORDERED && DS_ONE_CLIP_BOX && !DS_GENERAL`. This is
  the same set of programs as today.

So no kind program, no one-box program and no glyph program meets a width of
zero or less. The clip loop does, and `DsClipCoverage` keeps its call of
`coverage(d, _DsGlobals.x)`, which answers it. The loop is a program of its own,
and no showcase scene has a run in that state.

**R-T5 holds**: no formula is added or repeated. **The picture is that of
today's general program**, which is the same expression as the kind programs'. A
clipped instance with one box now takes the loop in such a frame. The two forms
agree up to rounding, but at a hard edge a point that rounding moves across the
edge changes from full to none. The loop evaluates the whole function and is the
reference.

**The cost.** Such a frame pays for the general program. A frame that section
6.6 gives to the general program keeps the test too, and gains nothing from this
change. Ruling: accepted.

`DsVertex` keeps its guard, `width = _DsGlobals.x > 0.0 ? _DsGlobals.x : 1.0`,
which the general program needs.

### 6.2 The text program

`DsKind` returns `DS_KIND_TEXT` for the text class on the whole ordered path.
Today it does so only with `DS_ONE_CLIP_BOX`. That path draws glyph runs alone
with a text material (`DrawRouting.OrderedKeyOf`). An unresolved glyph takes a
class material or is not drawn. The three programs then read neither `_DsPaints`
nor `_DsStrokes`, and sample `_DsAtlas` only. No keyword and no C# changes. A
lit painter's text gains as well, because it draws with the same materials.

### 6.3 One program per gradient type

- `DS_ONLY_GRADIENT` is replaced by `DS_ONLY_LINEAR`, `DS_ONLY_RADIAL`,
  `DS_ONLY_ANGULAR` and `DS_ONLY_DIAMOND` **(all new)**, in the one group of
  `UnlitOverlay.shader`.
- A macro `DS_ONE_GRADIENT` **(new)** is 1 when any of the four is set. `DsKind`
  returns `DS_KIND_FILL_GRADIENT` under it. The name does not start with
  `DS_ONLY_`, because the package gate reads each name with that prefix as a
  keyword.
- `DsGradientT` returns the one `gradient_*_from_local` of its keyword, chosen
  by the preprocessor, as the probe did. The angular program calls
  `gradient_angular_snapped_from_local` with the tolerance, as today. Without
  such a keyword its body does not change.
- `OrderedProgram` becomes `General`, `Solid`, `Square` (section 6.4), `Linear`,
  `Radial`, `Angular`, `Diamond`, `Stroke`, with the values 0 to 7.
  `KindSetKeywords.ProgramKeyword` maps each to its constant: `OnlyLinear`,
  `OnlyRadial`, `OnlyAngular` and `OnlyDiamond` **(new)** in place of
  `OnlyGradient`, and `OnlySquare` **(new)**.

**No program for all gradient types remains.** Nothing else needs step 2a's one:
an unknown type goes to the general program. Keeping it only for section 6.6
would cost a ninth keyword choice, 24 more combinations and three materials.

**The type comes from the packed row.** `FramePacker` writes the type in the
third float of word 1 of a gradient's twelve words. The cut reads
`Paints[(GradientBase + row * PaintHeap.GradientWords + 1) * 4 + 2]`, where
`row` is the second word of the instance's Paint row. The packer refuses a row
past its table, so the index is in range. The cut reads it on every `Draw`, so a
type that changes without dirtying the instance cannot go stale. **A value that
is none of the four takes the general program**, whose fall-through draws it as
linear, as today.

`ClipInputs` becomes `CutInputs` **(new name)** and gains `Paints`,
`GradientBase` and `Corners`. `ProgramFor` and `OrderedKeyOf` take it with the
instance's index.

### 6.4 A program for square solids

- `DS_ONLY_SQUARE` **(new)** joins the group. `DsKind` returns
  `DS_KIND_FILL_SOLID` under it, as under `DS_ONLY_SOLID`.
- `DsShadeOrdered` passes four zero radii to `rounded_box_sdf_clamped` under it,
  in place of `input.radii`, so the compiler removes the corner select. The
  generated function is called and no formula is added (R-T5). The interpolants
  stay as they are.
- `ProgramFor` gives `Square` to an instance of the kind `FillSolid` whose four
  words in `_packer.Corners` are all equal to 0. A NaN or a negative radius is
  not, and gives `Solid`.
- **A glyph without an atlas stays `Solid`.** The kind `Text` comes to
  `ProgramFor` only then, and its `_DsCorners` words hold a rectangle in atlas
  texels and not radii. They must not be tested.

**The solid program draws a square correctly**: zero radii are a case of its
formula. Probe 3's pictures of SQ and P are identical. Section 6.6 relies on it.

**The radii are read on every `Draw`**, so a node whose radius moves away from 0
in a transition changes its program in the frame that shows it. The frame's runs
can change with it.

### 6.5 Strokes without their empty middle

**The hole.** A point deeper inside the box than the band, the largest corner
radius and one edge width has no stroke coverage. A new function in `sdf.wgsl`
gives that depth:

    stroke_hole_inset(band_lo, radii, margin)     (new)
        = max(-band_lo, 0) + the largest of the four radii + margin

`band_lo` is `stroke_band(...).x`, `radii` is the result of `clamp_radii`, and
`margin` is the edge width. **Why it is right**: that far from every edge the
point is outside the squares of the round corners, so its distance is minus its
depth. Both ramps of the band are then 1, and their difference is 0. Half an
edge width is left against rounding. The function is in `sdf.wgsl` because it
states where a coverage formula is zero (R-T5), and so that the conformance
harness can check it. The native painter does not call it.

The probe used the radii before `clamp_radii`. Both give the same answer: a box
whose radii are scaled has no hole by this formula. The clamped radii are passed
because they are the function's contract.

**The depth is sufficient and not the least.** A stroked pill or circle, whose
largest radius is at least half its short side, gets no hole from this formula,
although its middle can be empty. Such a stroke gains nothing from this section.

**The geometry. Decision: a ring of four trapezoids with 24 vertices.** Each
trapezoid joins two neighbouring corners of the outer rectangle to the two
matching corners of the hole:

    outer 0 ------------------- outer 1
          | \               / |
          |  hole 0 --- hole 1|
          |   |            |  |
          |  hole 3 --- hole 2|
          | /               \ |
    outer 3 ------------------- outer 2

- The outer rectangle is today's `lo` and `hi`, with the outset, the edge width
  and the cut edges of an occlusion piece.
- The hole is the box inset by the depth. Each of its edges stops at the box's
  centre, so a box too small for a hole gives an empty one. The hole is then
  clamped to `[lo, hi]`, so a piece keeps its part of the ring.
- `DsRingCorner(vertexID)` **(new)** gives the corner and whether it is of the
  hole. The trapezoid is `vertexID / 6`, and `vertexID % 6` goes through the
  index list of `DsProceduralCorner`.
- **Every shared edge has the same two end points**, computed by the same
  expressions, and inside one instance no vertex lies in the middle of another
  edge. The GPU's fill rule then gives each pixel on a shared edge to one
  triangle, at any rotation.
- The rotation, `local` and every interpolant are computed as today, from the
  selected corner.

**The limit of that rule is between two occlusion pieces.** A hole corner that
is clamped to a cut edge lies on the edge which the next piece shares, and that
piece may have no vertex there. A piece is never rotated by its node, so with an
axis-aligned sheet both edges have the same coordinate and the join is exact.
Under a rotated `DocumentToWorld` the rounding of that corner can miss a pixel
or draw one twice. No gate draws such a sheet.

`DsVertex` loads the stroke's rows before it chooses the corner, so
`DsFixedRows` moves up on the ordered path. The rows are loaded once.

**All of it is under `DS_ORDERED && DS_ONLY_STROKE`.** The general program draws
a stroke with six vertices over its whole box, with the same picture up to
rounding. By section 6.1 the stroke program never meets an edge width of zero or
less.

**The vertex count.** `DrawRouting.VerticesOf(OrderedProgram)` **(new)** returns
24 for `Stroke` and 6 for any other. `OrderedRun` gains `Vertices` **(new)**,
which `BrgPainter.CutRuns` fills and `OrderedDrawPass` hands to
`DrawProcedural`. A wrong pair is a wrong picture: the general program with 24
vertices draws its quad more than once, and the stroke program with 6 draws one
side.

### 6.6 Three cuts and one bound

**Ruling.** Let M be the number of runs of the cut by material key, and B =
max(`MostOrderedRuns`, M). The frame uses the finest of these cuts that has at
most B runs:

- **(a)** by material key, program and clip state;
- **(b)** the same, with `Square` merged into `Solid`;
- **(c)** by material key alone, with the general program and the clip state of
  the document.

Cut (c) has M runs, so one of them always applies. Gradient types are not merged
in (b), because no program draws all of them but the general one.

**One walk makes the cut.** Each run of (c) is made of whole runs of (b), and
each run of (b) of whole runs of (a). So on any first part of the frame the
counts are in that order, and the excess of (a) or (b) over (c) never falls. A
cut is rejected for the whole frame at the first run where its count is above
`MostOrderedRuns` and above the count of (c) so far. **Decision:**

- The walk writes the runs of (a) and counts those of (c) beside them. The count
  of (b) is the length of the list after the merge into (b). A run of (c) ends
  where the material key changes and at an instance with the key `NotOrdered`.
- When (a) is rejected, the runs already in the list are merged in place into
  those of (b): `Square` becomes `Solid`, and a run joins the one before it when
  key, program and clip state are equal and no instance lies between them. The
  walk goes on in (b) from the same instance.
- When (b) is rejected, the list is merged into the runs of (c) in the same way,
  and the walk goes on by key alone, without the clip test.

**So no frame is cut twice.** Today a frame above the bound walks up to 65 runs
and then the whole frame again. Now each instance is resolved once, and a merge
reads the runs in the list once, at most twice in a frame. The added work on a
frame below the bound is one counter, the radii of each solid and the type of
each gradient. Section 8.4 measures it.

**A steady document allocates nothing.** The merges write into the list they
read, and the list is reused and keeps its capacity.

**What it gives:**

- 33 rows of a solid and a label have 66 runs in (a) and in (c), so B is 66 and
  the frame keeps its programs. Today it loses them.
- 100 alternating square and rounded solids have 100 runs in (a) and one in (b).
  The frame is one draw with the solid program, as today.

**The cliff that remains.** Above 64 runs, one run more than M in cut (b) gives
every node of the frame to the general program, the slowest one, with the edge
width test. A clip state or a second kind inside one material run is enough: 66
runs against M = 66 keep the programs and 67 against 66 lose them. **Gradient
types make one case worse than today**: 65 alternating linear and radial
gradients are one run of the gradient program today, and fall to the general
program after this step.

**The forced general cut gets its own argument.** The render gate forces it with
a bound of 0. Under the new rule a frame whose (a) has M runs would keep its
programs at that bound. `CutRuns` takes `bool general = false` **(new)**, which
`GateCut.General` and `GateCut.GeneralWithoutClips` set. It starts the walk in
(c), as a width below `LeastEdgeWidth` does.

| draws        | step 2a | probe 3, WQ | this step |
| ------------ | ------: | ----------: | --------: |
| `surfaces`   |      18 |          19 |        19 |
| `typography` |      12 |          12 |        12 |
| `layout`     |       3 |           4 |         4 |

The gradient types add the draw on `surfaces` and the square program the one on
`layout`. The hollow strokes add none.

### 6.7 Keywords, variants and materials

| quantity                                               | today | this step |
| ------------------------------------------------------ | ----: | --------: |
| choices of the program keyword line                    |     4 |         8 |
| keyword combinations of `UnlitOverlay.shader`          |    96 |       192 |
| keyword combinations of `Text.shader`                  |    12 |        12 |
| class materials of an overlay painter                  |    11 |        23 |
| ordered programs the editor gate reads, `Text`         |     3 |         3 |
| ordered programs the editor gate reads, `UnlitOverlay` |    15 |        27 |

192 is 2 (`DOTS_INSTANCING_ON`) x 3 (clip) x 2 (`DS_HAS_STROKES`) x 2
(`DASHSCENE_PROCEDURAL`) x 8. 23 is 2 general materials and 7 programs in 3 clip
states. 27 is 6 sets of the general program and 7 programs in 3 clip states. The
first four rows are also probe 3's counts. `DrawRouting.ClassMaterials` derives
its number from the last value of `OrderedProgram`, which stays `Stroke`.

**Nothing strips the unused combinations.** The shaders are in `Resources` and
the keywords are `multi_compile_local`, so a player compiles all 192. The build
time and the APK size at that count are not known. The planner records both
before and after. All materials are made in the constructor, as today, so none
can miss a binding.

### 6.8 What each path gets

- **The BatchRendererGroup path gets nothing.** It draws lit nodes only, with
  `DsShade`, one mesh quad per instance and one class material. The new macros
  and keywords are all behind `DS_ORDERED`. Its edge width test is inside
  `coverage`, and what it costs there was not measured.
- **OpenGL ES gets the same source.** The editor gate reads the compiled GLES
  text. **No GLES device has drawn this path**, and issue #1492 still holds. The
  vertex stage reads no more than its present four buffers.

### 6.9 The first frame of a new program

A scene with several gradient types now creates more pipelines. Issue #1513
records a first frame of 35 to 50 ms after an entry loads. That pipeline
creation causes it is an inference. More programs can make that frame longer, or
add one when a transition first shows a new gradient type or moves a square's
radius away from 0. This step does not warm programs. The phone session records
the first window of each entry on a cleared application, and posts it on issue
#1513 as evidence, without a verdict.

## 7. Left to the builder

- The order of the tasks. Recommended: 6.2; then 6.3 and 6.4, which change one
  signature; then 6.6 with 6.1, because cut (b) needs the square program; then
  6.5. All but 6.5 change no pixel on the three scenes, so a difference there is
  a defect.
- How the render gate finds the pixels of section 8.2.
- The names marked new, except the keywords.

## 8. How it is verified

### 8.1 Gates without a picture

`just test`, `just lint`, `just build`, `just unity-ffi`, `just unity-editor`,
`just unity-conformance`, `just unity-render`, `just unity-demo`. Each check
below is mutated once, and the mutation must turn it red.

| change | gate                                     | check                                                                                                                                                                                                                                                                                                                                                       | mutation                                                                                  |
| ------ | ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| 6.1    | `unity/ffi-check`                        | at an edge width of 0, -1, NaN, 5e-6 and the float below `LeastEdgeWidth` every run names `General` and the document's clip state; at `LeastEdgeWidth` it does not                                                                                                                                                                                          | remove the test; write it as `EdgeWidth <= 0`, which misses NaN and 5e-6                  |
| 6.1    | editor gate                              | the GLES fragment text of each kind and glyph program without the loop does not name `_DsGlobals`; the general program's does                                                                                                                                                                                                                               | restore the test in every program; remove it from the general                             |
| 6.1    | package gate, `fragment_reads.rs`        | `DsScaledDistance` and `DS_GENERAL` have the pinned text                                                                                                                                                                                                                                                                                                    | the same two                                                                              |
| 6.2    | editor gate                              | a glyph program reads neither `_DsPaints` nor `_DsStrokes` in either stage, and samples exactly `_DsAtlas`                                                                                                                                                                                                                                                  | restore the `DS_ONE_CLIP_BOX` condition                                                   |
| 6.3    | `unity/ffi-check`                        | each type gives its program, an unknown value gives `General`, and the type is read from the instance's own row past a solid base above 0                                                                                                                                                                                                                   | exchange two types; read row 0                                                            |
| 6.4    | `unity/ffi-check`                        | four zero radii give `Square`; one radius above 0, in each of the four places, gives `Solid`; a glyph without an atlas gives `Solid`, also with four zero words; a radius that moves from 0 to 4 and back between two cuts changes the program with no other change                                                                                         | test three radii; test the radii of a glyph; keep the program with the packed row         |
| 6.4    | `fragment_reads.rs`                      | `DsShadeOrdered` calls `rounded_box_sdf_clamped` with zero radii under `DS_ONLY_SQUARE` alone                                                                                                                                                                                                                                                               | exchange the two calls                                                                    |
| 6.3    | editor gate, `kind_set_keywords.rs`      | 27 sets are read; each gradient program loads two rows and samples `_DsGradientStrip`, the square one loads one row and samples nothing; the eight choices are on one line                                                                                                                                                                                  | drop one name from the shader                                                             |
| 6.5    | `layer2_conformance.rs`                  | over random boxes, radii, alignments and widths, `stroke_coverage` is 0 at every sampled point of the hole; the samples include a hole edge, and some boxes have a hole                                                                                                                                                                                     | leave out the radius; leave out the band                                                  |
| 6.5    | editor gate                              | the stroke program's vertex stage still loads two rows and at most four buffers                                                                                                                                                                                                                                                                             | load the row a second time                                                                |
| 6.5    | `fragment_reads.rs`                      | the ring in `DsVertex` has the pinned text: the result of `clamp_radii`, the edge width as margin, the hole clamped to `[lo, hi]`                                                                                                                                                                                                                           | pass the raw radii; add the box's size to the depth, so the hole never opens              |
| 6.5    | ffi-check, `single_instance_commands.rs` | 24 vertices for `Stroke` and 6 for the others, and the pass draws `run.Vertices`                                                                                                                                                                                                                                                                            | return 6; draw a literal 6                                                                |
| 6.6    | `unity/ffi-check`                        | for each of (a), (b) and (c), a frame that must take it: 66 against M = 66 keeps (a); 65 against M = 1 with squares gives (b); 65 alternating linear and radial gradients give (c); 64 against 1 keeps (a); the rejecting run in the last instance; a rejection of (a) and later of (b) in one frame; a lit node between glyph runs ends a run in every cut | drop either condition; do not merge at the rejection; join across a `NotOrdered` instance |
| 6.6    | `unity/ffi-check`                        | over random frames the result equals that of three separate cuts and the rule, written plainly in the check                                                                                                                                                                                                                                                 | count (c) wrongly by one                                                                  |
| 6.6    | `unity/ffi-check`                        | a second cut into the same list allocates 0 bytes, for each of (a), (b) and (c)                                                                                                                                                                                                                                                                             | make a new list in the cut                                                                |

`sdf.wgsl` goes from 26 functions to 27, so `stroke_hole_inset` also needs its
entry in `conformance/layer2-probes.json`, its kernels in `conformance.wgsl` and
`SdfConformance.compute`, and its pin in `DashsceneHlslConformance.cs`.

Only the pinned text of `fragment_reads.rs` can catch the mutation "pass the raw
radii". The raw and the clamped radii differ only for a box that has no hole
with either, so no picture and no coverage check changes (section 6.5).

**Present checks that this step makes false, all to be edited:**

- `unity/ffi-check/Program.cs`: "past the most runs, the frame is cut by
  material alone and its nodes drawn with the general program", whose frame of
  66 alternating nodes and glyphs now keeps its programs; "the bound that a
  caller gives replaces the recorded one", which forces the general program with
  a bound of 0; "past the most runs, every run takes the clip state of the
  document"; and the checks of the material indices and keyword names.
- `single_instance_commands.rs`: the literal
  `DrawProcedural(..., MeshTopology.Triangles, 6, run.Count, d.Block)`, the call
  of `DrawRouting.CutRuns` with `ClipInputs`, the construction of `OrderedRun`,
  the start of `BrgPainter.CutRuns` and its count of the word `most`.
- `ordered_draw_path.rs`: it pins that `Draw` calls `CutRuns();` directly after
  it sets `_orderedSheet`. That stays true. Only its comment on the material
  index is read again.
- `procedural_variant.rs`: `RequiredOnlySets`, `RowsPerPath`, `ProgramTextures`
  and `ForeignBuffers`, with the same tables in `DashsceneEditorCompat.cs`, and
  its `GlesTextSets`.
- `kind_set_keywords.rs`: the list of names and the pragma line.
- `fragment_reads.rs`: the bodies of `DsKind`, `DsScaledDistance`,
  `DsGradientT`, `DsShadeOrdered` and `DsVertex`, `DS_CLIP_BOX`, the count of 7
  uses of `DS_ONLY_`, the count of uses of `DS_ONE_CLIP_BOX`, and
  `an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path`.
- `sdf_hlsl_is_generated.rs`, and the counts in `DashsceneRenderGate.cs`.

### 8.2 The render gate

- **A hard-edge frame (new).** `clip.dsb` is drawn once more with an edge width
  of 0. The gate finds a pixel whose centre is inside an edge of a solid, a
  stroke and a clip box by less than 0.4 of a document unit. It requires the
  node's full colour there within 0.016. **This pixel is the check**: without
  the zero case the ramp is one document unit wide and gives between half and
  full coverage there, while a point in the middle of a node looks right. The
  gate fails if it finds no such pixel. Two mutations, each alone, must fail it:
  the cut ignores the edge width, and the general program loses the test.
- **A probe per gradient type (R-E22).** The overlay frame of `v03-paint.dsb`
  gets one point for each type it draws. The point is one where the other three
  parameterizations give another colour, by more than 0.016 in a channel. The
  origin is not such a point, because linear, radial and diamond agree there.
- **The clip fixture** gets a radial, an angular and a diamond gradient, each
  cut by one box, so each new one-box program has a probe, and by the frame
  `clip-loop` each new loop program has one. `ClipTakes` states the new exact
  run counts, per program.
- **Square and rounded solids (R-E22).** Each has a probed pixel in each of the
  three clip states: six probes, four of them for an instance that a box cuts or
  may cut. The rounded ones have a second point just outside a corner's arc,
  which must keep the clear colour, or the square program in its place would
  pass.
- **A radius in a transition is checked by the ffi-check and not here**, because
  this gate loads a static document and changes nothing in it.
- **Two more gate cuts.** `GateCut.FullQuadStrokes` **(new)** gives each stroke
  run to the general program, with the loop where the run has the one-box state,
  because the general program has no such material. `GateCut.LoopForOneBox`
  exists. **The two are compared with each other**, so both sides use the loop
  and a clip edge cannot add a difference.
- **A stroke fixture (new)**, `stroke.json` and `stroke.dsb`, checked by
  `order_fixture.rs` as the other two are. **It is how rotated strokes are
  verified.** White on black, so that a fault is far above 1 level. It holds:
  - at least 64 angles, and at each an opaque stroke and one at 50 % opacity.
    The opaque one shows a missed pixel. **Only the translucent one shows a
    pixel drawn twice**, because an opaque colour drawn twice is the same
    colour;
  - all three alignments; square, round and mixed corners; a pill with radii
    above its size; a stroke thicker than half its box, which has no hole;
  - one stroke with one clip box and one with two;
  - one stroke cut into occlusion pieces, which is unrotated and `Inside`, the
    only kind the pass cuts.
- **The rule (ruling):** hollow against full-quad strokes of the same build, at
  most 1 level of 255 on any pixel, any number of pixels, on this fixture. The
  gate also requires stroke runs with 24 vertices in the first picture and 6 in
  the second, and that the strokes inked. The fixture's own cut is drawn too,
  and the one-box stroke has the R-E22 points there. Mutations: the four
  trapezoids overlapped by a quarter of a pixel; a hole without the radius; one
  trapezoid left out.
- `OverlayClassMaterials` becomes 23 and `OrderMaterials` 29.

**A hole that never opens gives the right picture**, so no comparison above can
fail on it. The pinned text of section 8.1 and the timing of section 8.4 are
what detect it. No device-free check that the hole is not shaded was found: the
package has no access to a count of shaded pixels, and `UnlitOverlay.shader`
fixes its blend state. One idea was not tried: a stroke with an infinite colour,
where zero coverage times infinity is not a number, would mark each shaded
pixel. A compiler may fold that product, and the loader may refuse the colour.

This is Metal. It shows the geometry and not Adreno's rasteriser, so section 8.4
repeats the comparison on the phone.

### 8.3 Pictures on the Mac

Base pictures are taken from `main` before the first task.

- With full quads forced (`GateCut.FullQuadStrokes`), against the base pictures:
  at most 200 pixels per scene and at most 2 levels, the rule of step 2a
  (ruling). No difference is expected but on the edge of a one-box stroke, which
  takes the loop.
- **Hollow against full-quad strokes of the same build (ruling)**: at most 1
  level on any pixel, any number of pixels, on each scene. No mask is computed.
  Where a scene has a one-box stroke, the hollow side is drawn with
  `GateCut.LoopForOneBox`. The cause of a difference is that a value is
  interpolated between other vertices.
- `edges.py` as in step 2a.

The number of pixels has no limit there because the probe showed what the number
means: on `layout` 207 pixels changed by 1 level, 199 of them on one row, and on
`surfaces` 25 by 1 level. The trapezoids can give other numbers.

### 8.4 The phone session

One player: the branch, plus a session patch as in step 2a (the documents S1,
RR1, G1 and A6, the arguments, strict variant matching). The patch adds the
documents below, launch arguments for the gate cuts, and a timer around
`BrgPainter.CutRuns`. D1's procedure holds: rotated display, installed hash
checked, launches interleaved, order reversed in every second round, at least
three counted windows per reading.

| reading                                   | entries                                          | launches of each renderer or arm                        |
| ----------------------------------------- | ------------------------------------------------ | ------------------------------------------------------- |
| GPU at rest                               | the three scenes                                 | painter and Canvas, 6; floor, 2                         |
| GPU at rest                               | G1, A6                                           | painter and Canvas, 2                                   |
| CPU per presented frame at rest           | the three scenes                                 | the same launches: painter and Canvas, 6                |
| GPU and CPU in a transition, `-pulse 0.5` | the three scenes                                 | painter and Canvas, 2                                   |
| GPU, hollow and full-quad strokes         | the two stroke documents                         | 2                                                       |
| GPU and CPU, product and general cut      | the 33 rows of a solid and a label               | 2                                                       |
| time of `CutRuns` per call                | the three scenes, the 33 rows and step 2a's K400 | at rest with `-draw-every-frame`, and with `-pulse 0.5` |
| pictures                                  | the scenes and the stroke fixture                | product, `LoopForOneBox`, `FullQuadStrokes`             |
| draws, first window                       | every entry                                      | every launch                                            |

- **`typography` on the GPU is reported as the paired difference of each
  launch**, painter minus the Canvas of the same round, beside the means. Its
  margin in the probe, 0.051 ms, is about as large as the range of its readings,
  0.050. D1 decides on the means.
- **CPU, D1's rule as the decision record words it:** "A painter mean below the
  Canvas's by more than the band meets the clause; one above it by more than the
  band fails it; a difference of the band or less, in either direction, is not a
  result either way, and the table says so." The band is the larger of the two
  renderers' spreads between rounds. So on CPU a mean equal to the Canvas's does
  not meet the clause, where on GPU it does. In step 2a `surfaces` at rest read
  7.20 against 7.24 with a band of 0.07, and `layout` 6.80 against 6.79 with
  0.05: no result on either. That is why both get six launches. **Nothing in
  this step is expected to turn that into a pass**: it adds one draw to each
  scene, about 0.01 to 0.02 ms at step 2a's 10.8 to 22 µs per draw. More
  launches make the means firmer, but cannot narrow a band that is a maximum
  minus a minimum.
- **The two stroke documents (new)** hold nothing but large strokes. The first
  has thin ones. The second has the same boxes with strokes thicker than half
  the box, so no hole can open. Hollow must be clearly below full-quad on the
  first. That alone is not enough, because full-quad uses the general program,
  which is slower for its own reasons. **The first must also be clearly below
  the second, both hollow**: they run the same program over the same boxes, so
  equal times mean that the hole did not open.
- **Pictures, two rules (ruling).** Hollow against full-quad strokes of this
  build: at most 1 level on any pixel, any number, on every scene and on the
  stroke fixture, both sides with the loop for one box. This build with full
  quads against step 2a's pictures, which equal those of arm P of probe 3: at
  most 200 pixels per scene and at most 2 levels.
- The log is searched for shader, variant and pipeline errors, as in step 2a.

### 8.5 The expected result

WQ of probe 3 has the set of changes of this step, and differs in the three
points of section 4. The values are expectations and not acceptance values.

| scene        | expected, ms | Canvas in probe 3 | from                     |
| ------------ | ------------ | ----------------: | ------------------------ |
| `surfaces`   | about 2.080  |             2.187 | WQ, two rounds           |
| `typography` | about 1.564  |             1.615 | WQ, mean of six launches |
| `layout`     | about 1.500  |             2.162 | WQ, two rounds           |

**If `surfaces` is above the Canvas**, the step has missed its purpose. The
cause is looked for before the pull request merges.

**On `typography` D1 decides**: a painter mean at or below the Canvas's meets
the GPU clause. If it is above, the reading is recorded as it is, and the scene
goes to the six-row retake with the others. This story does not add a tolerance
and does not change the criterion.

The result is an interim reading, as that of step 2a.

## 9. Trace links and records

**Satisfies:** story #1504; the GPU clause of D1 in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`, as
far as an interim reading can; R-T5 in
`docs/specification/03-target-hardware-rules.md`; R-E22 in
`docs/specification/07-embedding-and-distribution.md`.

**Related:** epic #1441; issues #1492, #1512 and #1513;
`docs/decisions/unity-painter-uses-brg.md`;
`docs/decisions/shader-library-and-layer-2.md`; step 2a,
`docs/archive/2026-12-24-painter-run-programs.md`.

**Records to change in the same pull request:**

- `docs/design/unity-csharp-host.md`: "Two draw paths" (the zero width, the
  bound and its known fault, the vertex count), "The shading specialises by the
  document's kind set" (programs, counts, the clip table), "The SDF math is
  generated" (27 functions) and "What the gates see". In "Two draw paths" three
  sentences become false: that `OrderedDrawPass` draws each run "of six
  vertices"; that "no gate draws a picture with such a width"; and the reason it
  gives for `DsKind` being a constant in the one-box program of `Text.shader`,
  which is now one of three such programs.
- `docs/decisions/unity-painter-uses-brg.md`, D1's amendment: "When that gives
  more than 64 runs, neither ends a run in that frame".
- `docs/decisions/brg-draw-command-order-is-not-guaranteed.md`: "except in a
  frame where that gives more than 64 runs".
- `.claude/skills/project-gates/SKILL.md`: "only the gradient one may sample a
  texture", and the count of one row "for the solid program", which now holds
  for the square one too.
- R-E22's paragraph: "The gradient shapes other than linear have no such point",
  and "No document of the gate has a run of the general program on the ordered
  path", which the hard-edge frame makes false.
- `docs/technotes/unity-painter-gpu-cost.md`, with what probe 3 settled, and
  without "The last painter arm is not shipped";
  `docs/design/android-toolchain.md`, with the reading; the decision record's
  list of interim readings; `docs/roadmap.md`, with the state of the step;
  `docs/features.md`.
- The package's `CHANGELOG.md`, and the comments in `DrawRouting.cs`,
  `KindSetKeywords.cs`, `BrgPainter.cs`, `DashsceneInstance.hlsl` and
  `UnlitOverlay.shader` that name three kinds, eleven materials, the bound, or a
  frame that is cut again.

## 10. Limits that nobody has verified

The cross-check of 2026-12-26 closed the questions that stood here. These stay
open, and are stated so that no record claims them:

1. **Equal positions for equal corners.** Section 6.5 relies on the GPU giving
   the same position for the same expression and input under different vertex
   ids in one draw. The stroke fixture tests it on two GPUs, Adreno among them,
   and does not prove it.
2. **The GPU cost of the trapezoids.** They shade the same area as the probe's
   rectangles, and their diagonals add partly covered 2x2 pixel blocks.
3. **The build time and the APK size** at 192 combinations.
4. **The first frame of a new program** (issue #1513).
5. **OpenGL ES on a device** (issue #1492).

Approved for planning by the controller on 2026-12-26 under the owner's
delegation of 2026-12-25, after the cross-check.
