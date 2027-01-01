# The C# host: P/Invoke over the C ABI, lifetime and the tick

    status  as-built at story #1121 (2026-08-21), with the painter added at
            story #1122 and the packed-document load at story #1124
            (both 2026-08-23)
    source  stories #1121, #1122 and #1124, epic #1106. The requirements are
            [../specification/07-embedding-and-distribution.md](../specification/07-embedding-and-distribution.md)
            R-E1, R-E2, R-E10 through R-E17 and R-E19 through R-E20, settled by
            story #1125, and
            [../specification/03-target-hardware-rules.md](../specification/03-target-hardware-rules.md)
            R-T5.
    why     [../decisions/the-native-library-ships-inside-the-unity-package.md](../decisions/the-native-library-ships-inside-the-unity-package.md)
            rules the library name and where it sits;
            [../decisions/host-integration-in-three-layers.md](../decisions/host-integration-in-three-layers.md)
            puts a Unity host at layer 0 in its host-draws form;
            [c-abi.md](c-abi.md) carries the ABI itself;
            [../decisions/unity-painter-uses-brg.md](../decisions/unity-painter-uses-brg.md)
            D1 chooses BatchRendererGroup and names the three material classes,
            and D3 and D4 carry the fallback ladder the painter reads its rung
            off;
            [../decisions/r-e10-is-checked-in-two-halves.md](../decisions/r-e10-is-checked-in-two-halves.md)
            splits the compile gate the painter broke;
            [../decisions/clip-edge-semantics.md](../decisions/clip-edge-semantics.md)
            fixes what a clip contributes;
            [../decisions/the-document-is-mapped-where-it-is-packed.md](../decisions/the-document-is-mapped-where-it-is-packed.md)
            rules how the document's bytes reach memory.

The managed half a Unity host sits on: version negotiation, runtime lifetime,
document load, the tick, the committed frame under a lease, and — since story
#1122 — the painter that draws those tables through `BatchRendererGroup`.

**What it draws is a subset, and every gap is a named diagnostic.** Fills, both
solid and gradient, corner radii, strokes, clips, per-node opacity and rotation
— and, since story #1123, text. Not shadows, not blurs, not image fills, not
baked vector nodes and not render-target groups. `PackDiagnostic` names each one
and the painter reports it, which is P4.

    Samples~/FrameLoop --+--> CommitPacer      (when to commit)
    Samples~/Showcase ---+    (both samples)
                         |
                         +--> DocumentRange    (where the .dsb is)
                         |
                         +--> DashsceneRuntime --+--> Native (a forwarder per
                         |    FrameLease --------+     entry point, over a
                         |                       |     private DllImport each)
                         |    TextAtlasSet ------+     NativeText (the atlas)
                         |                       |
                         |                 dashscene_ffi (cdylib)
                         |
                         +--> BrgPainter ---+--> FramePacker  (what to draw)
                              (Runtime/     |    PackDiagnostics
                               Engine/)     |
                                            +--> BatchRendererGroup
                                                 GraphicsBuffer x5
                                                 AtlasTexture (one per sheet)
                                                 Dashscene/* shaders

## Compile territory: three tiers, and why each file sits where it does

`Runtime/` is checked in **two halves**, and where a file goes is a design rule
rather than a filing convention
([../decisions/r-e10-is-checked-in-two-halves.md](../decisions/r-e10-is-checked-in-two-halves.md)).

| where             | references the engine | checked by                             | runs in CI |
| ----------------- | --------------------- | -------------------------------------- | ---------- |
| `Runtime/`        | no                    | `unity/package-compat`, netstandard2.1 | yes        |
| `Runtime/Engine/` | yes                   | `just unity-editor`, a Unity editor    | no         |
| `Samples~/*/`     | yes                   | `just unity-editor`, copied in         | no         |

R-E10 requires every C# type under `Runtime/` to compile against
`netstandard.dll` 2.1.0. `unity/package-compat` carries no Unity reference
assemblies, so a `UnityEngine` type fails there with `CS0246` whatever its API
compatibility level actually is — which is what story #1121 predicted as issue
#1286 and story #1122 met with 26 errors on its first build.

**Three files story #1443 added are placed by the same rule.**
`Runtime/ThreadCostMath.cs` and `Runtime/ThreadCostAccumulator.cs` hold the
thread-time line's arithmetic and its sampling window and reference no engine
type, so they sit in the checked half where `unity/ffi-check` both compiles and
**executes** them — the same argument `CommitPacer.cs` is here for, and the
reason the numeric claims in them (a 240-frame window, a 60-frame warm-up, a
percentile that rounds away from zero, and a steady frame that allocates
nothing) are gated rather than commented.
`Runtime/Engine/DashsceneThreadCost.cs` holds the five `ProfilerRecorder`
handles those two report over; `Unity.Profiling` is an engine namespace, so it
sits in the half an editor checks, and `unity/package-gate`'s
`thread_cost_instrument` scans it as text.

**The split is drawn so that what decides the picture stays in the checked
half.** `FramePacker` reads the committed tables, resolves each rect's kind and
row, packs the paint heap and produces the five per-instance arrays — all of it
engine-independent, all of it compiled on any pull request whose diff is not
documentation-only, and all of it **executed** by `unity/ffi-check`: against a
real committed frame, and against synthetic frames built from pinned managed
arrays, which is what lets a single property be varied at a time.
`Runtime/Engine/BrgPainter.cs` holds the `BatchRendererGroup` lifetime, the
buffer uploads, the culling callback and the material each ordered run names,
and `Runtime/Engine/OrderedDrawPass.cs` the pass that draws those runs; neither
decides anything about what is drawn. Which path each instance takes and where
the ordered runs are cut is `Runtime/DrawRouting.cs`, which also holds the
ordered buffer's capacity arithmetic and its row interleave (`OrderedCapacity`,
`InterleaveRows`, `OrderedRowWords`), and when the pass subscribes to the camera
callback is `Runtime/PainterRegistry.cs`, both executed by `unity/ffi-check`. A
file that could be written without the engine and is not is a defect against
that rule.

**The exclusion is itself asserted**, in `unity/package-gate`: the `Exclude` in
`PackageCompat.csproj` is exactly `Runtime/Engine/**/*.cs` and is the only one,
and every file under that directory references the engine. Without those,
meeting a `CS0246` by widening the exclusion would narrow R-E10 to whatever was
left, with nothing saying so — the repair #1286 predicted.

`Samples~/FrameLoop/` stays a sample for the reason it always was:
`Time.deltaTime` and a component lifecycle need an editor to mean anything, and
the `~` suffix hides the directory from Unity's importer — one of the four
shapes R-E2 enumerates — so it needs no `.meta`.

**No CI job compiles it, and that is the third row's cost.** It was compiled by
nothing at all until issue #1298 put the painter's wiring there.
`just unity-editor` now copies it into its throwaway project's `Assets/` and
asserts it compiled, which is a developer's gate and not CI's.

## The painter, and where each rule it obeys comes from

`BrgPainter` is one `BatchRendererGroup`, one mesh, the materials of the class
it was built with — one for a lit class, twenty-three for the overlay class —
plus three per glyph atlas, six `GraphicsBuffer`s, and a seventh that only the
ordered path reads. Per frame it packs the lease's tables and uploads them; the
lit classes' nodes are drawn by the culling callback, and the overlay class's
nodes and every glyph run by `OrderedDrawPass` — "Two draw paths" below.

**The instance layout is the lean painter's in size and in what it carries, and
that is the point.** Five `float4`-sized per-instance properties — the node's
box, its corner radii, `(opacity, outset, rotation, extent)`, the rotation
pivot, and `(kind, row, clip offset, clip count)` — eighty bytes, the same
eighty `dashscene_gpu::Instance` occupies. **The member order is not the same
and the member set is not identical**: that struct also carries `shape` and
`layer`, which this painter emits nothing for, and puts `kind`/`row` at offset
32 rather than in the last word. What matches is the stride and the meaning of
every field both carry.

**An occlusion piece is the same instance with an extent word (story #1450).**
Each commit cuts every rect into the pieces no later opaque core covers
(`DsFrame.Pieces`), and `FramePacker` emits a rect's fill, stacked fills and
stroke once per piece, every instance on the rect's whole box. `_DsShade.w` is 0
for a piece that is the whole box and otherwise `row * 16 + grow bits`: row
`row - 1` of a per-frame `_DsExtents` buffer holds the piece's
`(left, top, right, bottom)`, and the four bits name the edges that lie on the
box, decided on the CPU by exact `==` against `X + W` and `Y + H` rounded to
`float`. `DsVertex` places the quad from those edges and grows only the named
ones by the margin, so two pieces of one rect meet without overlapping and a
translucent rect does not blend twice along a cut; the fragment stage still
shades against `_DsQuad`, so the SDF, the gradient and the anti-aliased edge are
the box's. A rect with no piece emits nothing, and glyph runs are never cut. The
word is the lean painter's `Instance::extent` written as an exact float, and
`unity/package-gate` holds the four bit values and the index scale across
`PaintHeap.cs`, the shading and `crates/dashscene-gpu/src/instance.rs`. The
extent table is rebuilt whole on every pack, like the heap, and uploaded and
bound like `_DsClipBoxes`; it was the first table the vertex stage read besides
the instance properties. **Both draw paths read the word.** The
`BatchRendererGroup` streams and the ordered path's interleaved `_DsInstances`
rows (`DrawRouting.InterleaveRows`) both copy `_DsShade` as four whole lanes,
and `DsVertex` takes its corner from the mesh on the first and from
`DsProceduralCorner` on the second, then selects each edge the same way, so a
cut `UnlitOverlay` rect draws its pieces through `OrderedDrawPass` exactly as a
cut lit rect does through the culling callback. The stroke program is the
exception: it selects among the eight corners of a ring, by `DsRingCorner`, and
its pieces join exactly only while their edges are horizontal or vertical on the
render target ("Two draw paths" below). Because the extent table is a
vertex-stage `StructuredBuffer` on both paths, the OpenGL ES 3.x concern that
issue #1492 records for the ordered path now applies to the lit classes too.
Spans stay keyed by rect, so a partial pack still abandons on a dirty rect's
instance count rather than its piece count, and it also refuses when any rect's
extent rows start at a different row than in the previous pack: a dirty rect
that gains a cut piece renumbers the rows of every rect behind it, and those
rects are not in the dirty set. `unity/ffi-check` drives both over synthetic
frames. The pass judges cores without knowing the material class, so on the
`LitOpaque` class a rounded, clipped or stroked opaque core — which that class
refuses with `CoverageNotExpressible` — still cuts the rects beneath it. Packed
as pieces, that frame would show the clear colour inside the refused core's
interior, so on that class a frame with any rect that has a corner radius, a
clip, a stroke or an opacity below 1 packs every rect whole, which is the
picture before story #1450. Such a rect still reports `CoverageNotExpressible`,
or `VectorField` or `CorruptRow` when the packer refuses it earlier for a shape
or a corrupt range. The translucent-fill refusal does not trip the fallback,
because a rect whose base fill is translucent is never a core. `unity/ffi-check`
drives the fallback with a core with one rounded corner (each corner in turn), a
clipped core, a stroked core and a core at an opacity below 1.
`just unity-render`'s order phase draws a translucent veil cut by an opaque plug
and reads the cut seam against the same veil away from it, which sees a cut edge
that grew, and reads the pixel just outside the veil's side edge beside the plug
against the same column higher up, which sees a box edge that did not grow;
together they are what sees the vertex stage honour the grow bits. Every host
that sets `BrgPainter.EdgeWidth` hands the same value to
`DashsceneRuntime.SetAaBand`, which is the band the pass shrinks each core by.

The paint heap **is** packed word for word as `paint.wgsl` reads it: a gradient
row is twelve `float4`s in `gradient_colour`'s own order, a clip box is two, and
a stroke is two — colour first, then `(width, align, 0, 0)`, which is the order
`struct Stroke { color, width, align, _pad }` declares. A first version of the
packer wrote those two words the other way round; it was internally consistent
with its own shader and was not the row the other painter reads, which is what
this claim has to mean. One word is deliberately not byte-identical: `align`
crosses as an `f32` here and as a `u32` there, forced by this heap being a
`StructuredBuffer<float4>`. Both painters pass it to the shared library as a
float — to `stroke_coverage`, and on the ordered path to `stroke_band` in
`DsVertex` — so the conversion happens on write here and on read there.

Two painters written in different languages have a chance of drawing the same
picture only if they are stated over the same rows, and issue #828's portable
conformance suite is what will judge whether they do. `unity/package-gate` holds
the gradient row width across all three, the clip and stroke widths between the
C# packer and the Unity shading, the stop bound between the packer and the
generated library, **and the stroke row's field order** against `paint.wgsl`'s
`struct Stroke` — that last one because a width cannot see a permutation, which
is exactly how the reversed stroke row survived the first version of this gate.

**The paint heap is bound per material, so two painters in one process no longer
share one** (issue #1297). `_DsPaints`, `_DsClipBoxes`, `_DsStrokes`,
`_DsGlyphs` and the `_DsGlobals` scalars were bound with
`Shader.SetGlobalBuffer` and `Shader.SetGlobalVector` until 2026-08-29, both of
which are process-wide: the last painter to draw supplied the gradients, strokes
and clip boxes every painter's fragments shaded from, and the painter reported
that with a constructor warning rather than drawing a wrong picture quietly.
`BindHeap` now sets them on the materials this painter owns — the four heap
tables, the baked gradient strip and the scalars on every class material and on
every glyph atlas's materials, and `_DsGlyphs` on the atlas materials alone,
because the shading declares it under `DASHSCENE_CLASS_TEXT` and no other class
can reach a glyph run. So **a second painter in one process is a supported
configuration**, and the live-painter counter that warned about one is gone. It
runs on every frame whose binding has gone stale rather than once, and story
#1445 is what made "which frames" a question. Five reasons raise
`BrgPainter.HeapBindingPending` and `Draw` binds only when it is raised: a heap
buffer is reallocated when its table outgrows it, `SetAtlases` mints text
materials long after the constructor so no earlier moment holds the whole set,
`ReleaseAtlases` drops them again, the gradient strip's ROW COUNT moves — a
`Texture2D` cannot be resized, so a new one leaves every material naming the
previous one (story #1449) — and the scalars
`(EdgeWidth, SolidBase, GradientBase, StripRows)` move with the drawable extent
and the paint table's layout without reallocating anything. On a settled scene
none of the five fires and the six `Material.Set…` calls per material do not
happen; `unity/render-gate`'s settle step reads `HeapBindCount` and fails unless
it moves on a changed extent and on nothing else.

**`_DsGlobals` had to move into `CBUFFER_START(UnityPerMaterial)` and into all
four `Properties` blocks, and the second half of that is measured rather than
reasoned.** A uniform declared outside every CBUFFER lands in `$Globals`, which
is one namespace for the process — so the scalars could not be per material
while they sat there. Moving them into the material's constant buffer alone
produced a blank frame — ink at 0 of 13 sampled node centres — and a player log
in which every draw command was refused for the reason
`UnityPerMaterial var is not declared in shader property section`.
`Runtime/Shaders/DashsceneInstance.hlsl` carries the run. So the rule the
shading states in one direction — a `Properties` entry must appear in
`UnityPerMaterial` — holds in the other for any member a pass reads. `_DsCutoff`
sat in the buffer for all four shaders — three material classes plus
`Dashscene/Text`, which is deliberately not a class — and in one `Properties`
block, and the three that omitted it drew all the same. The explanation those
two runs support is that a uniform no pass statement reads does not survive that
pass's compile, and neither run measured it, so the rule is now held over every
member rather than over the one that was measured: `unity/package-gate`'s
`every_per_material_member_is_declared_by_every_shader` requires each
`UnityPerMaterial` member in every including shader's `Properties` block, and
all four shaders declare `_DsCutoff` and `_DsGlobals` alike.

**A drawn frame is what says the binding reaches the shader, which is why this
could not be fixed when it was filed.** Issue #1297 named its own blocker — a
harness that draws one document and compares it to something — and
`just unity-render` is that harness. On the fixed tree it returns the numbers
the global binding returned: ink at 13 of 13 sampled node centres, five of them
judged against the instance's own packed colour, smallest distance from the
clear colour 0.514, smallest colour advantage 0.599, and 601144 of 786432 pixels
differing between the two cutout thresholds. An unbound `StructuredBuffer` reads
zeros, so those five centres are what says `Material.SetBuffer` reached the
shader. **The same run cannot say it for `_DsGlobals`**, whose `Properties`
default is `(1, 0, 0, 0)` while the solid base really is 0 — so that value was
poisoned instead: written one row high through the same `Material.SetVector`
call, the frame fell to 11 of 13 centres, 0.420, and a colour advantage of
-0.109. Unity 6000.3.23f1, macOS/Metal, Apple M3, 2026-08-29, in a player built
from this package. **One graphics API**, as every other measurement here is.

Those centres show that the binding reaches the stage that reads `_DsPaints`.
For the overlay class they are drawn with, that was the fragment stage at the
time of that run, and is the vertex stage since story #1504.

**No frame has drawn two painters, and the supported-configuration claim rests
on the binding rather than on a picture.** What `just unity-render` measures is
that a painter's own materials carry its own heap; that two painters therefore
do not collide follows from each painter minting its own `Material` in its own
constructor, which is read rather than drawn. The gate keeps exactly one painter
alive by disposing before constructing, so nothing in this repository draws two
documents at once. Settling it needs a harness that builds two painters over two
documents and judges each frame against its own packed colours — the same shape
issue #828's suite has, and the same shape the corner-silhouette gap below
needs.

**The text materials take the same binding in the same loop, and the order phase
of `just unity-render` draws two of them.** Since issue #1402 that phase loads
`unity/render-gate/order.dsb` through a two-face cascade and probes one glyph
pixel per atlas, on the atlas's material without clip code, which is R-E22's
check; until then the gate drew a document with no glyph runs, and the one frame
with text was issue #1389's hand measurement of 2026-08-31. The binding a text
material needs is a gap the global-heap change opened as well as one it
inherited: while the heap was global a text material needed no binding of its
own, and now it needs the loop in `BindHeap` to reach it.

**The transforms are shared, not per instance.** A BatchRendererGroup requires
`unity_ObjectToWorld` and `unity_WorldToObject` as instanced properties, but a
metadata value without the high bit addresses one value every instance reads. A
document is one sheet, so its object-to-world is one matrix — which is what
keeps an instance at eighty bytes rather than a hundred and seventy-six.

**The rung is read from Unity, never inferred** (D4, R-E14, R-E19). The painter
refuses to construct anything when `SystemInfo.graphicsDeviceType` is `Null`,
because a `-nographics` process reports `UnsupportedByUnderlyingGraphicsApi` and
that is not a verdict — it is the hazard D4 names and story #1125 measured.
`RawBuffer` and `ConstantBuffer` are rung 1;
`UnsupportedByUnderlyingGraphicsApi` selects **rung 3**, and there the painter
records the rung on its `Rung` property and draws nothing, on either path,
rather than pretending to be on rung 1. The ordered path does not need
BatchRendererGroup and is still not used on rung 3:
[../decisions/unity-painter-uses-brg.md](../decisions/unity-painter-uses-brg.md)
D3's amendment, and issue #1490. **It warns there as well as recording the
rung** (issue #1326): `Rung` is availability rather than a report, so a host
that never reads it would otherwise get a blank screen and a clean console.
R-E6's default produces a blank frame too, and Unity itself names that one on
every frame, so rung 3 was the blank frame a host could not tell apart from a
defect in its own document. The `Samples~/FrameLoop` component reads `Rung` and
escalates to an error on top of that. `Unknown` is documented as a value Unity
never returns, so D4's table assigns it none: the painter names it and
constructs no group.

**R-E5 is read from `Draw`, not from the constructor** (issue #1317). URP
assigns `GraphicsSettings.useScriptableRenderPipelineBatching` inside its own
pipeline instance's constructor, which Unity runs at the first render — so the
global is `false` in `Awake` of the first frame whatever the project is set to,
and a painter built there warned about every correctly configured host.
`ReportBatcherOnce` guards the read on `RenderPipelineManager.currentPipeline`
and reports once per pipeline instance: while that is null the read decides
nothing and the painter says nothing, and a later instance — a quality-level
switch, a different asset — is decided again rather than latched.

`just unity-render` holds all of this: a pipeline instance is live once a frame
has rendered, and the painter logged no R-E5 warning on a project that meets
R-E5. Restoring the read to the constructor makes that run report one warning
and fail, which is the negative control for it.

**Two hosts this does not decide correctly, and they fail in opposite
directions** — both named in the method's own remarks. A process that draws
every frame but renders through no pipeline is told nothing: the guard never
opens, and nothing says "undecided" (issue #1340). A host on a pipeline that
does not assign the global is told something false — it would warn about a
project that meets R-E5, which is issue #1317 on a different pipeline. The
second is out of scope — this package depends on URP and R-E5 names URP's own
`m_UseSRPBatcher` — and the guard is deliberately not narrowed to a URP type.

**Under `ConstantBuffer` both bounds come from the device** (R-E15). The window
size and the offset alignment are read with `GetConstantBufferMaxWindowSize()`
and `GetConstantBufferOffsetAlignment()` and never compared against a literal;
the batch stride is rounded up to the alignment, and the instances per batch are
what the window holds after the 112-byte shared head — the two transforms plus
the mandatory zero `float4` at offset 0. R-E20's 256 **is** a literal, and
correctly so: it is `unity_DOTSVisibleInstances[256]` in the SRP core shader
library, a property of the shader rather than of the adapter. The painter meets
it by construction: it emits one instance per command (issue #1401), so no
document can approach the bound at all.

**The lease does not cross into the culling callback.** Issue #1267 measured
`OnPerformCulling` on Unity's main thread under `6000.3.22f1`, URP, macOS and
Metal, so acquiring inside it is allowed — and this painter does not need to.
`Draw` copies the borrowed tables into arrays the painter owns, so the caller's
lease can end the moment it returns. Whoever moves that read into the callback
inherits the rule `FrameLease` states: release after Unity completes the
`JobHandle`, not on return from the callback, because the workers are still
reading the borrowed rows when the callback returns.

**A clip contributes anti-aliased coverage and multiplies into the shape's**
([../decisions/clip-edge-semantics.md](../decisions/clip-edge-semantics.md)),
and boxes within one region combine with `min` — which that record leaves open
and `paint.wgsl`'s `clip_coverage` settles by doing. Agreeing with the painter
this one is meant to match is worth more than picking again.

**That `min` is an interim default and issue #1281 says so.** The reference
painter pushes one anti-aliased clip per box and lets Skia's clip stack combine
them; `min` and a clip stack agree wherever at most one box **is listed** and
covers a pixel fractionally, and can differ where two clip edges cross one
pixel.

**The qualifier is load-bearing, and a first version of this sentence did not
carry it.** A `ClipRegion` holds ancestor boxes and is not pre-intersected, so
one distinct box can be listed twice — a pixel that at most one box covers
fractionally — and there the two painters already differ: `min` is idempotent
and reads 128, the product is not and reads 64.

**The crossing case has now been compared**, which it had not when this
paragraph was written: at a pixel two clip edges cross, the true covered area is
0.25, `min` gives alpha 128 and Skia's clip stack gives 64.
`docs/decisions/clip-edge-semantics.md` carries the table and what each option
costs. So this painter is the **third** implementation of a combination rule,
and the ruling is still open — #1281 exists so the choice does not become the
ruling by being the thing that shipped.

**The material class is a host setting, not a document property.** D1 names
three — unlit-overlay, lit-opaque, lit-cutout — and nothing on boundary B says
which node is lit. Inventing a per-node lighting flag would be discovering
vocabulary rather than validating it, which P4 forbids, so `MaterialClass` is
chosen once by whoever constructs the painter. The three differ in render state
as well as in shading: the overlay class blends and writes no depth, so coverage
is its alpha; the opaque class writes depth and does not blend, so it **cannot**
express partial coverage or partial alpha, and the painter refuses five things
rather than drawing them away — a corner radius, a clip, a stroke, a per-node
opacity below one, and a fill whose colour or any gradient stop is not fully
opaque; the cutout class discards below a threshold, so the silhouette survives
and the edge is hard.

## Two draw paths (story #1448)

**Which instances take which path.** `BrgPainter.PathFor` answers it for a
material class: `LitOpaque` and `LitCutout` take `DrawPath.Brg`, and
`UnlitOverlay` takes `DrawPath.Ordered`. `BrgPainter.TextPath` is
`DrawPath.Ordered`, so every glyph run takes the ordered path in every painter.
A glyph is recognised by its paint kind tag, not by its atlas index, which is -1
for a node. Why the blended classes left BatchRendererGroup is
[../decisions/unity-painter-uses-brg.md](../decisions/unity-painter-uses-brg.md)
D1's amendment; this section describes how each path is built.

**The BatchRendererGroup path** draws a lit painter's nodes: one draw command
per visible instance, each carrying `BatchDrawCommandFlags.HasSortingPosition`
and one sorting key, and every command naming the painter's class material.
[../decisions/brg-draw-command-order-is-not-guaranteed.md](../decisions/brg-draw-command-order-is-not-guaranteed.md)
D1 and D5 are the constraints, and
[../technotes/batch-renderer-group.md](../technotes/batch-renderer-group.md) §5d
carries the measurement behind the one-instance shape. An overlay painter
uploads no batch, so its culling callback emits nothing, and no text material is
registered with the group.

**The ordered path draws runs, in instance order.** On every `Draw`,
`DrawRouting.CutRuns` cuts the instances that take the ordered path into runs: a
run is contiguous in instance index and ends where the resolved material
changes. That is a material of the atlas for a glyph, and for an overlay node a
class material whose program draws the node's kind of paint, solid, gradient or
stroke (story #1504). A solid whose four corner radii are 0 has a program of its
own, the square one, and each of the four gradient types has its own. Each of
them exists in more than one clip state, and the paragraph on clip states below
says which an instance takes. `KeyedRun` carries the three parts, a key, an
`OrderedProgram` and an `OrderedClip`, and the painter names each run's material
by them. An instance on the BatchRendererGroup path resolves to no material on
this path, so it ends a run, and a lit painter's glyph runs are cut around the
nodes between them. Runs are never sorted. `OrderedDrawPass` draws each run with
one `RasterCommandBuffer.DrawProcedural` of the run's instance count and the
vertices of its program, `DrawRouting.VerticesOf`: 24 for the stroke program,
whose ring is described below, and the six of a quad for every other. The matrix
is the one that `DocumentToWorld` held at `Draw`. Painters are drawn in the
order they registered, and each painter's runs in the order they were cut.

**An instance that no clip box cuts draws without clip code (story #1504).**
`DrawRouting.ClipStateOf` decides it for each instance of the ordered path, on
every `Draw`, and a document that clips one node no longer gives the loop to
every other. The instance's quad, or the occlusion piece it is cut to, is grown
by the outset and the edge width. When that lies inside each of its clip boxes,
inset by the edge width, and is clear of the squares of the box's rounded
corners on one axis, the clip coverage is 1 over the whole quad and the state is
`None`. The side of each square is the box's largest corner radius. Every other
instance takes `OneBox` if it names exactly one clip box, and otherwise `Loop`,
which is right for any instance. A wrong `None` changes the picture. Clip code
where none is needed changes the cost, and the picture by rounding at most. A
rotated instance, and one with an outset below zero, always takes clip code. So
does a clipped instance whose edge width is not greater than zero, or not
greater than 2^-16 of the largest coordinate among the grown quad's edges, the
clip box's edges and the instance's pivot. Below an edge width of 1e-4 `CutRuns`
does not ask this, and every run takes the clip state of the document (below).
The test's margin against rounding in the shader's distance is half an edge
width, and that rounding grows with the coordinates. The pivot counts because
the vertex stage places each corner relative to it at any rotation. The factor
is a margin chosen from a measurement and not a derived bound. That an instance
in the state `None` has full clip coverage was checked with a float32 port of
the vertex placement and the clip coverage on random inputs, not on a GPU. The
port samples points inside the quad. With multisample anti-aliasing a pixel's
centre can lie up to half a pixel outside the quad, and at an edge width of one
pixel that uses the whole margin, so the check does not hold for a host that
turns it on with a smaller edge width; the demo and the render gate set one
sample. A negative corner radius is not covered either, and
`dashscene-validator` reports one as invalid. Each comparison is one that must
hold for `None`, so a NaN in any value selects clip code, and with one box that
is `OneBox`, whose program treats that box as the loop does, up to the rounding
that the next paragraph describes. The test reads the packer's arrays and the
current `BrgPainter.EdgeWidth`, and its answer is not kept with the packed row:
a host can change the edge width without a commit that dirties an instance.
`unity/ffi-check` executes it.

**The program for one clip box reads the box in the vertex stage.** With
`DS_ONE_CLIP_BOX`, `DsVertex` loads the instance's one box and writes the
rotated point from the centre of the box, half the box's size and its clamped
radii, all divided by the edge width. `DsShadeOrdered` calls the same two
per-pixel parts on them as for the shape, so the clip needs no table in the
fragment stage. The loop divides for each pixel and this interpolates after the
division, so **the two agree up to rounding, not exactly**: on the Pixel 5,
drawing the one-box instances with the loop changed 4 pixels of `surfaces` by 1
level of 255 ([android-toolchain.md](android-toolchain.md), "The run programs,
an interim reading"). Every other statement here and in the code that clip code
changes no picture means this. A float32 port of both forms, and not a GPU, gave
the size of it, in levels of 255: at most 0.069 at an edge width of 0.5 to 1
with coordinates up to 1300, 0.50 at an edge width of 1 with coordinates up to
20000, and 5.6 at an edge width of 0.01 with coordinates up to 1300, where
rounding limits both forms. The difference is accepted, and no routing rule is
added for it. **The general program has no such state**, and `DrawRouting` gives
it the loop for one box: with `DS_HAS_STROKES` its vertex stage reads four
storage buffers already. No material of the painter has that program with
`DS_ONE_CLIP_BOX`, but a player ships the two variants, and the shading compiles
the loop in them. **`Text.shader` has a program for each of the three clip
states, and each holds glyph code only**: on the ordered path `DsKind` returns
the glyph kind as a constant in the text class, because that path draws glyph
runs alone with a text material (`DrawRouting.OrderedKeyOf`). These programs
read no `_DsPaints`, so in the one-box program the clip boxes are the fourth
buffer. Against the programs that held the code of every kind, three pixels on
the edges of glyphs in the seven demo pictures changed by 1 level of 255 on a
Mac with Metal, and no frame of the render gate changed (2026-12-26). On the
Pixel 5 no pixel of `typography` differs from step 2a. The glyph expressions of
the compiled GLES text are the same, so the cause is inferred to be rounding in
the shorter Metal program, which was not read. That difference is accepted.

**The runs that the programs and the clip states add are bounded.** Each run is
one draw, and a document whose programs alternate would otherwise cost one draw
per instance. `CutRuns` has three cuts, and the frame takes the finest one that
has at most B runs:

- by material key, program and clip state;
- the same, with the square solids drawn by the solid program;
- by material key alone. Every run of nodes then names the general program, and
  every run takes the clip state of the document, the loop if
  `ds_runtime_kind_set` reports a clip box.

B is the larger of `DrawRouting.MostOrderedRuns`, which is 64, and the number of
runs of the last cut. So one of the three always applies, and a frame above 64
runs keeps its programs when the last cut would save no draw: 33 rows of a solid
background and a label are 66 runs in the first cut and in the last. The number
of runs of the last cut has no bound of its own: it follows the document's order
of nodes and glyphs. The solid program draws every solid and the general program
draws every kind, so a change of the cut changes the cost, and no pixel but the
rounding of a one-box clip edge above and that of a stroke, which the general
program draws with another geometry (below). The choice needs no hysteresis.

**One walk makes the cut, and each instance is resolved once.** Each run of a
cut is made of whole runs of the finer one, so the excess of a finer cut over
the last one never falls along the frame. The walk writes the runs of the finest
cut and counts those of the last one beside them. At the first run where the cut
has more than 64 runs and more than that count, it changes the runs in its list
into those of the next cut, in place, and goes on from there. `unity/ffi-check`
compares the result over random frames with three separate cuts and the rule.

**A cliff remains above the bound: one run more than the last cut sends the
frame to the next coarser cut.** Merging the square solids can remove that run.
Where it does not, every node of the frame takes the general program, which is
the slowest one. A second clip state or a second kind inside one run of the last
cut is enough: with 66 runs in the last cut, a frame of 66 runs keeps its
programs, and one of 67 loses them. **More than 64 gradients whose types
alternate take the general program too**, because no other program draws two
types. That frame is worse than it was before each type had a program: one
gradient program then drew it in one run. No gate draws a frame above 64 runs,
so `unity/ffi-check` alone holds the two coarser cuts at the bound.

**The value 64 was kept from a measurement on the Pixel 5 on 2026-12-25.** An
extra draw cost about 10.8 µs of CPU on a synthetic document of 400 draws, and
about 22 µs on `surfaces`. That the time on `surfaces` belongs to the draws is
an inference, because the number of materials changes there too and the sampled
thread ran on another core. A draw also cost about 8.2 µs of GPU time on the
synthetic document. At those rates 64 draws cost 0.69 to 1.42 ms of CPU and
about 0.53 ms of GPU. No showcase scene has more than 19 draws. The reading is
in [android-toolchain.md](android-toolchain.md), "The run programs, an interim
reading".

**`DrawRouting.ProgramFor` reads the radii of each solid on every cut.** It
compares the instance's four corner words with 0, so a negative radius and a NaN
take the solid program, and a node whose radius moves away from 0 in a
transition changes its program in the frame that shows it. The solid program
draws a square box correctly too: zero radii are a case of its formula.

**It reads the type of each gradient on every cut too**, from the packed row
that the instance names, at `CutInputs.GradientBase`. A row whose type is none
of the four draws with the general program. That program converts the value to a
whole number, so it draws 1.5 as radial, and it draws as linear a value whose
whole number is no type. No row of a document has such a value, because
`FramePacker` writes the type from an enum. `unity/ffi-check` executes the cut
with six such values, one of them a NaN, and with a type that changes between
two cuts. It also packs `unity/ffi-check/gradients.dsb`, whose gradients are not
in the order of the enum, cuts the packed rows at the packer's own
`GradientBase`, and requires each gradient to take the program of the type that
the frame's tables give it.

Three instances resolve to a program that is not the one of their kind. One is
the gradient of no type above. A glyph whose atlas has no material draws with
the solid program, whose arm the general program also gives it. Its corner words
are a rectangle in atlas texels, so they are not tested. An unknown kind tag
draws with the general program, because a program for one kind does not read the
tag. `CutRuns` runs on every `Draw` and reuses its list, so a steady document
allocates nothing there.

**The package injects the pass; a host adds nothing.** `OrderedDrawPass` is a
`ScriptableRenderPass` at `RenderPassEvent.AfterRenderingTransparents`. **That
is a behaviour change, not an equivalent of the transparent queue**: until story
#1448 the overlay class's BatchRendererGroup commands were sorted by distance
among the scene's own transparent objects in URP's transparent pass, and now
every overlay node and every glyph run, which test no depth, paints over every
transparent object the scene drew, at any distance — particles nearer the camera
than the document included. The painter calls `OrderedDrawPass.Register` at the
end of its constructor, and the first registration subscribes to
`RenderPipelineManager.beginCameraRendering`. For a `Game` or `SceneView` camera
whose culling mask includes `BrgPainter.DocumentLayer`, the layer
BatchRendererGroup's filter uses, and while some painter has a run, the handler
calls `EnqueuePass` on the camera's URP renderer. `Dispose` unregisters the
painter, and the last unregistration unsubscribes; `PainterRegistry` gives both
answers. At `RuntimeInitializeLoadType.SubsystemRegistration` the pass
unsubscribes and forgets every painter, so Enter Play Mode without a domain
reload does not keep drawing a previous session's undisposed painter. **There is
no `ScriptableRendererFeature`**, because a feature takes effect only once it is
added to the host's renderer asset, and the package cannot make that change for
its host. That is the class of defect issue #1313 was, a package that does not
draw as installed (the section below), and `just unity-render` exists to catch
it.

**The instance rows are interleaved, and uploaded by range.** The ordered path
reads `_DsInstances`, a structured buffer of one eighty-byte row per instance
(`OrderedRowWords` words), bound on the painter's `MaterialPropertyBlock` rather
than on its materials. `UploadOrdered` sends every row on a full pack and only
`FramePacker.DirtyRanges` on a partial one, under the same
`InstanceUpload.CanSendRanges` decision the batch upload takes. The buffer has
no batch head, so a dirty range is one `SetData` call, where the stream-major
batch buffer takes at least five. On an overlay painter `LastUpload` reports
this upload.

**The vertex stage reads the tables and computes what is constant or linear over
a quad (story #1504).** Every value of an instance's row, and of the two table
rows its kind reads, is constant over the instance. `DsVertex` loads them once
per vertex, the table rows through `DsFixedRows`, and calls the per-corner parts
of `Sdf.hlsl`. For a node it writes the point from the box's centre, half the
box's size, the clamped radii and a stroke's two limits, all divided by the edge
width, and the point in a gradient's handle frame. For a glyph it writes the
atlas coordinate, the two limits of its clamp and the pixel range. For both it
writes the colour, with the node's opacity multiplied into its alpha. The
fragment stage, `DsShadeOrdered`, calls the per-pixel parts on those values. So
it declares no storage buffer except `_DsClipBoxes`, and that one only with the
clip loop. A clip range has no constant length, so `DsClipCoverage` still loads
the boxes and calls the whole functions for every pixel. The vertex stage reads
up to four storage buffers: `_DsInstances`, `_DsExtents`, `_DsPaints`, and
`_DsStrokes` with `DS_HAS_STROKES` in `UnlitOverlay.shader`. In `Text.shader` it
reads `_DsGlyphs` in place of the last two, which is three. In a program for one
clip box it reads `_DsClipBoxes` and one kind's table, which is four as well. A
`DS_ONLY_STROKE` program reads `_DsStrokes` without `DS_HAS_STROKES`, and not
`_DsPaints`, so it reads three without `DS_ONE_CLIP_BOX`. A `DS_ONLY_SOLID`,
`DS_ONLY_SQUARE` or gradient program reads no `_DsStrokes`, and three as well.

**A stroke is drawn as a ring round its empty middle (story #1504).** A pixel in
that middle costs the fragment stage as much as one in the band, and draws
nothing. So `DsVertex` in the `DS_ONLY_STROKE` program places four trapezoids,
24 vertices, between the outer rectangle, which is the quad of every other
program, and a hole. `DsRingCorner` says which corner of which of the two a
vertex is. The generated `stroke_hole_inset` gives the hole's depth from the
band, the clamped radii and the edge width. Each edge of the hole stops at the
centre of the box, so a box too small for a hole has an empty one, and the hole
is then clamped to the outer rectangle, so an occlusion piece draws its own part
of the ring. The shading is unchanged: every interpolant is computed from the
chosen corner as for a quad.

- **The depth is sufficient and not the least.** A pill or a circle, whose
  radius is half its short side, gets no hole, although its middle can be empty.
  It is shaded over its whole quad, as before.
- **A run that the general program draws has no ring.** That program draws a
  stroke with a quad, and it draws every node of a frame that is cut by material
  key alone. A pixel of a stroke can then differ by 1 level of 255, because its
  distance is interpolated between other vertices. On a Mac with Metal that is
  243 pixels of the first demo picture and 80 of the third, all on the edges of
  strokes, and none of the five others. With two of the glyph pixels above, the
  first picture differs from step 2a's in 245, which is accepted.
- **No pixel on an edge between two trapezoids is missed or drawn twice**,
  because both have the same two corners there, no vertex lies in the middle of
  another edge, and the GPU gives such a pixel to one triangle. It relies on a
  GPU that computes equal positions for equal expressions. The stroke phase of
  the render gate tests that on Metal, and the session of 2026-12-26 compared
  the same fixture on the Adreno 620 of a Pixel 5, at most 1 level apart. That
  proves nothing for another driver.
- **The trapezoids add partly covered 2x2 pixel blocks.** A GPU shades a whole
  block where a triangle covers a part of it, so a block on a trapezoid's
  diagonal, or on the edge between two trapezoids, is shaded for both triangles.
  This cost was not measured separately: the readings below include it.
- **Between two occlusion pieces it holds only while the cut edge is horizontal
  or vertical on the render target.** A hole corner clamped to a cut edge lies
  on the edge that the next piece shares, and that piece may have no vertex
  there. A piece has no rotation of its own, so both edges then have the same
  coordinate. Where the cut edge is neither, a pixel there can be missed or
  drawn twice: under a rotated `DocumentToWorld`, a rolled camera, or a
  perspective view of a tilted sheet. This is by reasoning. No gate draws such a
  sheet.
- **A hole that never opens gives the same picture**, and costs only GPU time.
  `fragment_reads.rs` pins the text of the ring, and no gate reads that the hole
  opens on a device. On the Pixel 5 it opens: large strokes of 8 px took 0.891
  ms and strokes too thick for a hole 1.962
  ([android-toolchain.md](android-toolchain.md), "The remaining fragment cost,
  an interim reading").

On the BatchRendererGroup path nothing moved: `DsShade` calls the whole
functions in the fragment stage, and calls `DsFixedRows` from inside the arm
that draws the kind, so a pixel loads the rows of its own kind only.

**An edge width of zero or less is a hard edge on both paths, and on the ordered
path the cut decides it.** `BrgPainter.EdgeWidth` is a public float. The
per-pixel parts take a distance already divided by it and have no case for zero.
A frame whose width is below `DrawRouting.LeastEdgeWidth`, which is 1e-4, or is
a NaN, is cut by the material key alone, the last of the three cuts above: every
run of nodes names the general program, and every run takes the clip state of
the document. `CutRuns` tests the width once per frame. At a width of zero or
less, or a NaN, `DsVertex` divides by one, and in the general program,
`DS_GENERAL`, `DsScaledDistance` gives the ramps the distance whose coverage is
`coverage`'s own answer for a zero width. In the program of one kind, the
program for one clip box and the glyph program it returns the distance it was
given, so their fragment stages do not read the edge width, except in the clip
loop, which calls `coverage` with the width itself. **The limit is above zero
for two reasons.** `BrgPainter.UploadHeap` binds the scalars again only when
they differ from the bound ones by 1e-5 or more, so after a frame at zero the
shader still reads zero at a width of 5e-6. The limit also keeps the divisions
of `DsVertex` far from overflow in the programs without the test. A width
between zero and the limit is still the divisor once it is bound, so it is drawn
as a ramp of that width. One below 1e-5 after a frame at zero is not bound, and
the edge stays hard. A frame below the limit pays for the general program, and
so does a frame that the bound sends to that cut, which keeps the test. A width
below zero also moves the edge inward: `DsVertex` grows each quad by the outset
plus the edge width, so the quad is then smaller than the shape it draws. This
is the same on both paths. `unity/ffi-check` executes the cut at such widths,
`fragment_reads.rs` pins the text of `DsScaledDistance` for every program, and
`just unity-render` draws the frame `clip-hard` at a width of zero, with the
general program and the clip loop. Among the compiled programs without the clip
loop, `just unity-editor` refuses a general program that does not read the
width, and any other that does. It cannot see a wrong or absent test in a
program with the loop, because the loop reads the width itself. No gate draws a
picture at a width below zero.

**An interpolated point can fall on the wrong side of an angular gradient's
start.** That ramp's last stop is on one side of a line and its first stop on
the other, and a row of pixel centres can lie on the line, as one does in the
showcase's `surfaces` at 640x480. The interpolation gives such a point a
rounding error in place of zero, so `gradient_angular_snapped_from_local` in
`Sdf.hlsl` takes a coordinate nearer zero than a tolerance as zero. Without it,
35 pixels of that scene took the last stop's colour, on the Mac on 2026-12-25
(`docs/archive/2026-12-24-painter-run-programs/step2a-1504/evidence/angular-seam.txt`).
`DsAngularTolerance` computes the tolerance in the vertex stage: 1/64 of the
edge width, which stands for one pixel, in the units of each axis of the handle
frame. That is four steps of the 1/256 pixel grid on which a GPU places a
vertex, and it is too small to see. With an edge width of zero or less the
tolerance is zero and nothing is snapped. The other three parameterizations have
no such line.

**The interpolants are 5, 6 with the clip loop and 8 in a program for one clip
box, in 20, 22 and 28 components, plus the position.** `position` is
interpolated, and so are `placed`, which only the loop reads, and
`clipPosition`; `box`, `radii`, `colour` and `paint` are flat, and so are
`clipHalfSize` and `clipRadii`. They were checked against the guaranteed
minimums, not against a device: 15 interpolants for Unity's `#pragma target 4.5`
and for `MAX_VARYING_VECTORS` in OpenGL ES 3.1, and 60 fragment input components
in OpenGL ES 3.1 and 64 in Vulkan. Four is also the guaranteed minimum of
Vulkan's `maxPerStageDescriptorStorageBuffers`, so the vertex stage has none to
spare.

**The vertex stage loads only table rows of the instance's own kind.**
`DsFixedRows` chooses the row of `_DsPaints` before it reads: a gradient's first
row and the one after it, or a solid's one row twice, the second read being
unused. With a pair of reads in each arm the compiler did the loads of both arms
and then selected, so a solid's row number indexed the gradient rows and could
pass the end of the buffer. In the compiled GLES text the stroke and glyph rows
are loaded inside a branch on their own kind. The editor gate counts the rows of
nested blocks in the vertex stage, not the rows of a whole path. `FramePacker`
refuses a solid, gradient or stroke row past its table, and `unity/ffi-check`
holds each of the three refusals.

**The extent index is clamped before the load.** `DsVertex` reads row 0 of
`_DsExtents` for a whole box and discards the value on both draw paths.
`BrgPainter.Upload` allocates at least one row even when no rect is cut. The
editor gate checks the index in the vertex programs of both draw paths.

**The gradient strip and the glyph atlas are declared `TEXTURE2D_FLOAT`, because
of issue #1509.** Plain `TEXTURE2D` declares a `mediump` sampler on GLES. In the
variant `layout` draws with, the compiler gave the strip's sample and
`local - centre` one `mediump` temporary, so a document-space coordinate was
held at 16 bits and anti-aliased edges were drawn wrong. The Pixel 5 confirmed
the cause on 2026-12-24: the two declarations alone remove the defect
([android-toolchain.md](android-toolchain.md), "The vertex-stage reads, an
interim reading"). That its Vulkan binary shares the temporary as the GLES text
does is inference, because the binary was not read. All four shaders share the
strip's declaration, and `Text.shader` alone has the atlas's; the cost on the
lit classes was not measured. The editor gate, `just unity-editor`, refuses a
16-bit value in the compiled GLES text of the two blended shaders' fragment
stages ("What the gates see" below).

**Reading buffers in the vertex stage is something not every OpenGL ES 3.x
device allows.** The Pixel 5 reports `SystemInfo.maxComputeBufferInputsVertex`
as 524288 under Vulkan (2026-10-11). No GLES device has been read, and the
painter makes no capability check for it; issue #1492 carries that.

**The shading takes a procedural variant.** `UnlitOverlay.shader` and
`Text.shader` declare `#pragma multi_compile_local _ DASHSCENE_PROCEDURAL`, and
the painter enables that keyword through a `LocalKeyword` on every overlay class
material and on every text material. Under it `DashsceneInstance.hlsl` binds no
mesh: the corner comes from `SV_VertexID`, and the row is
`_DsInstances[_DsFirstInstance + SV_InstanceID]`. Where `DOTS_INSTANCING_ON` is
also defined, `DASHSCENE_PROCEDURAL` wins. The pass sets `_DsFirstInstance` to
each run's first row with `MaterialPropertyBlock.SetInteger`. The deprecated
`SetInt` was measured not to change the picture on Metal with editor
6000.3.23f1, in story #1448's mutation run, so only `unity/package-gate`'s scans
pin that choice.

**What the gates hold.** `just unity-editor` compiles the procedural variant,
alone and with `DOTS_INSTANCING_ON`, for every shader that declares it.
`just unity-render`'s order phase draws its overlay fixture through the ordered
pass, and iterating the runs in reverse turned five of its seven probes wrong in
story #1448's mutation run on Metal. `unity/ffi-check` executes the routing, the
run cut and its bound, the ordered buffer's capacity and row interleave, and the
registry's subscription answers, and fails when the runs are reversed or a run's
start is misplaced. `unity/package-gate`'s `single_instance_commands.rs` and
`ordered_draw_path.rs` pin by reading the source that the painter and the pass
delegate to those, and pin the injection and the upload.

**What this does not do.**

- **URP Compatibility Mode draws no overlay node and no text.** The pass
  implements only `RecordRenderGraph`, so with the render graph disabled it
  records nothing. This is read from the code; no run has measured it.
- **Rung 3 is unchanged**: the painter draws nothing there on either path (issue
  #1490).
- **GLES 3.x need not support the procedural variant's vertex read.** The
  variant reads `_DsInstances`, a `StructuredBuffer`, in the vertex stage, where
  every per-instance read of the blended classes was in the fragment stage until
  story #1448. OpenGL ES 3.1 and 3.2 guarantee no shader storage block in the
  vertex stage, which is why BatchRendererGroup's GLES rung uses a constant
  buffer, and the painter accepts that rung with no capability check. On a GLES
  device that exposes none, the overlay class and text could draw nothing while
  the painter reports success; no gate here runs GLES. Issue #1492 is the debt.
  Since story #1450 the lit classes read one too: `_DsExtents`, the occlusion
  pieces' quads, is a vertex-stage `StructuredBuffer` declared for every class,
  so on such a device a `LitOpaque` or `LitCutout` node may draw nothing as
  well. **Story #1504 widened the limit on the ordered path**: the variant needs
  up to four there where it needed two, so a device that exposes two or three
  could draw this path before and may not now. No capability check was added, by
  a ruling of the session's controller under delegation from the owner.
- **The ranged branch of `UploadOrdered` runs in no gate.** `just unity-render`
  draws one static document, so every frame takes the whole branch. This is the
  gap issue #1482 names for the batch upload, on a second buffer.

### Considered and not built (story #1504, step 2b)

The arguments in full, with the probe's numbers, are in section 5 and section
6.3 of
[`../archive/2026-12-26-painter-remaining-fragment-cost.md`](../archive/2026-12-26-painter-remaining-fragment-cost.md).

- **No program for square solids.** A first ruling left it out, because the
  solid gap closes without it. It was reversed: the measured arm that was below
  the Canvas on all three scenes had the program, the margin on `typography` was
  thin, and the program still gained once the edge width test was gone. It costs
  one keyword name, three materials, a test of four radii per solid and one more
  draw on `layout`.
- **Other ways to keep a hard edge.** Dividing by a very small width in the
  vertex stage needs a bias in the box and the radii, and a width relative to
  the coordinates, or float32 loses the bias: new arithmetic with its own error,
  for a case that no shipped host asks for. Replacing the width in
  `_DsGlobals.x` has the same precision problem, and the clip loop would lose
  `coverage`'s exact answer for zero. A keyword doubles the combinations of two
  shaders. Refusing the width in `BrgPainter.EdgeWidth` breaks a host, because a
  hard edge is documented behaviour of that public property.
- **One program for all gradient types, kept for the bound.** It would add a
  ninth keyword choice, 24 combinations and three materials.
- **Strokes as four rectangles**, as the probe drew them. A corner of a side
  rectangle lies in the middle of a long edge, and on a rotated node a GPU's
  vertex rounding can move it off that edge, so a pixel is missed or blended
  twice. The trapezoids have as many vertices.
- **A deeper hole at round corners.** A band clears a corner of radius `r` at
  0.29 `r` along the diagonal, so the hole could be larger. It was not measured,
  and no showcase stroke needs it.
- **Other policies at the bound.** A choice between the full cut and the cut by
  material key alone would lose the kind programs on more than 64 alternating
  square and rounded solids. A budget of extra runs over that last cut would
  move the cliff, but its value needs the cost of a draw against what the
  programs save, per document. Merging runs by a cost model needs an area per
  run and rates per device. Without a bound, a document whose kinds alternate
  costs one draw per instance.

## Where the package's shaders live, and why (issue #1313)

**Every `.shader` the package ships sits under `Runtime/Resources/Dashscene/`,
named by the shader's own `Shader "…"` name, and `BrgPainter` loads each with
`Resources.Load<Shader>`.** That is the whole of the layout rule, and a shader
added later goes there too.

**It is a fix, not a preference.** Unity strips a shader that no scene and no
material references out of a **player** build. The painter resolved its three
with `Shader.Find` until 2026-08-23, which finds a shader in an editor — where
nothing is stripped — and returns null in a player. Measured twice on
`6000.3.22f1`, macOS/Metal: a throwaway probe hit it first and worked around it
host-side by adding the three shaders to the host project's Always Included
Shaders list; `just unity-render` then reproduced it against the package as
installed, with the painter throwing

    the shader 'Dashscene/UnlitOverlay' was not found

A `Resources` folder is included in a build whether or not anything references
it, so the load succeeds with the host configuring nothing. URP's own core
package ships a runtime `Resources` folder inside the package and loads from it
the same way, so this is the ordinary arrangement rather than a novelty.

**The shader's name doubles as the load path**, so `PaintShaders.For` is the
only string involved: `Dashscene/UnlitOverlay` is what `Shader "…"` declares,
what `Resources.Load<Shader>` is handed, and where the file sits under
`Runtime/Resources/`. `unity/package-gate`'s
`every_shader_sits_where_resources_load_will_find_it` holds all three together,
in both directions — a shader a class names and that is not at its path, and a
shader at a path no class names.

**The `.hlsl` files stay in `Runtime/Shaders/`.** They are `#include`d at
compile time and never loaded at run time, so they need no `Resources` folder;
`just sdf-hlsl` still writes `Runtime/Shaders/Sdf.hlsl`. The three `.shader`
files reach them through the absolute
`Packages/com.driftsys.dashscene/Runtime/Shaders/…` include form, which is what
URP's own shaders use for their library.

**Issue #1313's four candidates were not four alternatives**, and this is the
correction the run produced. Candidate 3 — a material asset per class, shipped
in the package — is a _shape_, and it cannot stand alone: nothing loads a loose
asset out of a package at run time, so it needs candidate 1's `Resources` folder
or candidate 2's preloaded-asset reference to be reachable at all. With
candidate 1 in place, candidate 3 adds an asset per class and buys a material
whose render state a human can inspect; it is not needed to make the shader
reachable, and this design takes the shader route because it is the same
mechanism with one fewer asset kind. Candidate 4 — documenting the defect — was
never a fix. The diagnostic's own half of it is done: it named `.meta` files and
nothing else, which sent the first investigation the wrong way, and it now names
the path the shader ships at and the mechanism that loads it before it gets to
the two `.meta` causes. Those two causes are still what makes the file absent,
so they stay.

**No tree-derived check can catch this class**, which is why `unity/render-gate`
exists: `unity/package-gate`'s own comment said "a gate over the files alone
would pass while nothing drew", and it passed while nothing drew. Both sides of
every assertion there are read out of this repository, and stripping happens at
build time in someone else's project.

## The shading specialises by the document's kind set (story #1449)

Three of the fragment stage's costs are now paid only by a document that incurs
them, and the mechanism is a shader keyword where the lean painter's is an
`override` constant. `ds_runtime_kind_set` reports a two-bit census of the
tables the last commit produced — bit 0 the document clips, bit 1 it strokes —
and `BrgPainter.ApplyKindSet` toggles `DS_HAS_STROKES` on the general class
materials, and `DS_HAS_CLIPS` on a lit painter's class material, **only on a
frame whose bits moved**. On the ordered path `DS_HAS_CLIPS` does not follow the
document since story #1504: each material is made for one clip state, and each
run takes the one its instances need. Without the clip loop `DsClipCoverage`
returns the unclipped answer as a literal and its loop, its box loads and its
distances are compiled out; with `DS_HAS_STROKES` undefined the stroke arm goes,
and so does the read of the stroke table in `DsFixedRows`, which is in the
vertex stage on the ordered path. The `DS_ONLY_STROKE` program below is the
exception: it keeps both. The set is read on **every drawn frame and not once
per load**, because a commit that interns the document's first stroke moves it.

`Text.shader` declares no `DS_HAS_STROKES`: its arm shades a glyph run and
returns before that branch, so the keyword would remove no code there and R-E6's
`KeepAll` would compile both halves of it anyway.
`unity/package-gate/tests/kind_set_keywords.rs` reads the `DS_HAS_*` names out
of `DashsceneInstance.hlsl` and holds each shader to the pragma its class needs
and to the absence of the one it does not.

**The overlay class also has seven programs for one kind of paint each, and each
run draws with the one for its nodes (story #1504).** `UnlitOverlay.shader`
declares
`#pragma multi_compile_local _ DS_ONLY_SOLID DS_ONLY_SQUARE DS_ONLY_LINEAR DS_ONLY_RADIAL DS_ONLY_ANGULAR DS_ONLY_DIAMOND DS_ONLY_STROKE`,
one group whose names exclude each other. With one of them, on the ordered path,
`DsKind` returns that kind as a constant to `DsVertex` and to `DsShadeOrdered`,
so the compiler removes the arms of the other kinds from both stages.
**`DS_ONLY_SQUARE` is the second program for solids**, for those whose four
corner radii are 0. `DsKind` returns the same constant there, and
`DsShadeOrdered` passes four zero radii to `rounded_box_sdf_clamped` in place of
the interpolated ones, so the compiler removes the choice of a corner. It calls
the same generated function, so no formula is added (R-T5). **The four gradient
programs hold one type each**: `DsKind` returns the gradient kind in all of
them, and in `DsGradientT` the preprocessor keeps the one generated
`gradient_*_from_local` part of the type, so its fragment stage does not read
the type and has no branch on it. A solid, square or stroke program samples no
texture. In the compiled GLES text a solid or square program loads its table row
once. So does the general program without `DS_HAS_STROKES`, whose second load is
inside the test for a gradient. With `DS_HAS_STROKES` the general program has
both loads of `_DsPaints` in one block, so a solid loads its row twice.
`DS_ONLY_STROKE` compiles the stroke arms whether or not `DS_HAS_STROKES` is
set, and the two clip keywords keep their meaning in all seven. With no such
keyword the program is the general one, which draws every kind. An overlay
painter has twenty-three class materials, two for the general program and three
for each other program, one per clip state, all made in its constructor, which
also sets the keywords of each and throws if the shader does not declare one.
`SetAtlases` makes three text materials per atlas, one per clip state, in the
same way. `ApplyKindSet` never sets `DS_HAS_STROKES` on a material of one kind,
a combination the editor gate does not compile. A lit painter has one class
material, because the group has no effect on the BatchRendererGroup path, and
its text materials are the same as an overlay painter's. `UnlitOverlay.shader`
has 192 keyword combinations and `Text.shader` 12, and R-E6 keeps them all, so a
player build compiles each. Against the 96 of step 2a, one Android build of the
demo each on a shared machine, the 192 took 7.92 s to compile and not 3.08, the
editor run that builds the APK 327 s and not 310, and the APK is 38,991,144
bytes and not 38,949,232. The 17 s are within what the machine's load can cause.
`Text.shader` draws glyphs alone and declares none of the seven.
`Runtime/KindSetKeywords.cs` spells the names and maps each program to its own,
and `kind_set_keywords.rs` holds them to the pragma and to the shading.

**A solid or a gradient drawn with the general program looks the same**, as does
a square solid drawn with the solid program, and so does a run with a clip loop
it does not need, up to the rounding that "Two draw paths" describes. So no
frame shows a material that lost its program's keyword or has a clip loop by
mistake. (A stroke material that lost it draws strokes as fills, because it has
no `DS_HAS_STROKES`.) `BrgPainter.KindSetKeywordAgreement` reads the keywords
back from every material and compares them with those of the material's own
program and clip state and of the document's kind set. `just unity-render` fails
on any difference, twice: on `v03-paint.dsb`, whose strokes make a wrong
`DS_HAS_STROKES` on the material of one kind a difference, over the twenty-three
class materials, and in its order phase over twenty-nine, the twenty-three and
the two atlases' six. `BrgPainter.OrderedRunAgreement` reads which material each
run draws with and counts the runs of each program, those with the clip loop and
those with the code for one clip box. It also adds up the vertices of the stroke
runs and of the others. The gate reads it after the first drawn overlay frame of
`v03-paint.dsb` and again on each drawn frame of its clip phase and its stroke
phase. Each time it fails when a run's material does not carry the keywords of
the run's program and clip state. On the overlay frame it also fails when every
run is general, when no run or every run has the loop, or when any run has the
code for one clip box. The two phases require exact counts, given below, and 24
vertices for each stroke run and six for each other run. It is for that gate
alone: no frame calls it. A material left out of `BindHeap` is caught by
`paint_heap_binding.rs`, and on the frame by the ink check for a solid or a
gradient and by the stroke probes for a stroke.

**A gradient drawn with the program of another type has another colour**, so the
gate reads one point of each of the four gradients of `v03-paint.dsb`, and fails
unless all four types are read. The points and their positions on the ramp are
constants in the gate, and the colour is the one between the packed stops there.
The gate has no formula of a gradient type. `unity/package-gate`'s
`order_fixture.rs` derives the positions from `conformance/layer2-probes.json`,
and requires that each other type gives a colour further away than the gate's
tolerance at the point. The origin of the gradient would not do, because the
four types agree there.

Before those probes the gate passed without the stroke material there, although
17105 pixels differed (2026-12-25,
`docs/archive/2026-12-24-painter-run-programs/step2a-1504/evidence/stroke-not-bound.txt`).

**A third document holds the one-box programs.** The node that a clip box cuts
in `v03-paint.dsb` names two boxes and takes the clip loop, and the clip box of
`order.dsb` cuts no instance, so every instance of `order.dsb` takes the "none"
state. Neither has a run in the one-box state. The gate's clip phase draws
`unity/render-gate/clip.dsb`, in which one box cuts a solid, a gradient, a
stroke and a glyph run, and two boxes clip one more solid. These nodes have
square corners, as the backdrop has, which nothing cuts. Three solids with
rounded corners follow: one that nothing cuts, one that one box cuts and one
that two boxes cut. A radial, an angular and a diamond gradient come last, each
cut by one box, so the linear gradient above and these hold the one-box program
of each type. The phase requires eight runs in the one-box state and two with
the loop, and reads points of each node against the colour there: one that its
boxes keep, and one that each box cuts, where the backdrop shows. **Each of the
four gradients has two colours, and its points are on the ramp between them**,
so a one-box or a loop program that evaluates another type fails at the point
that the box keeps. `order_fixture.rs` holds those points as it holds the ones
of `v03-paint.dsb`. Each of the two boxes of a solid cuts a point that the other
keeps, so a loop that leaves out either box fails a point. Each rounded solid is
also read at a point inside its box and its clip boxes and outside the arc of
its bottom left corner. That corner lies below the backdrop, so the frame must
keep the clear colour there. **That point is what tells the two programs for
solids apart**: the square one in the place of the solid one draws there, and
the other points look the same. A one-box program that clips nothing, that clips
everything, or that reads another node's box fails a point.

**The clip phase draws that document five times**, and judges the same points
each time, because at a usual edge width no document of the gate selects the
general program on the ordered path, or the loop in the gradient or glyph
program. The first frame has the painter's own cut. The second is cut by
material key alone, which the gate asks for, so the general program draws every
node but the glyphs and the glyph program draws the glyphs, both with the loop.
The third is that cut without clip code, and a point outside a box must then
have the node's own colour. In the fourth the eight one-box runs take the loop.
The fifth has the painter's own cut at an edge width of zero, for which the
painter chooses the runs of the second. **In that frame the gate also reads one
pixel just inside an edge** of the solid, of the stroke and of the solid's clip
box. The pixel's centre is less than 0.4 of a document unit inside, where a ramp
would have between half and nine tenths of full coverage, and the gate fails if
it finds no such pixel. The gate requires each frame's exact runs:

| frame                    | general | solid | square | linear | radial | angular | diamond | stroke | one box | loop |
| ------------------------ | ------: | ----: | -----: | -----: | -----: | ------: | ------: | -----: | ------: | ---: |
| `clip`                   |       1 |     3 |      3 |      1 |      1 |       1 |       1 |      1 |       8 |    2 |
| `clip-general`           |       3 |     0 |      0 |      0 |      0 |       0 |       0 |      0 |       0 |    3 |
| `clip-general-unclipped` |       3 |     0 |      0 |      0 |      0 |       0 |       0 |      0 |       0 |    0 |
| `clip-loop`              |       1 |     3 |      3 |      1 |      1 |       1 |       1 |      1 |       0 |   10 |
| `clip-hard`              |       3 |     0 |      0 |      0 |      0 |       0 |       0 |      0 |       0 |    3 |

A glyph run counts as general, although the glyph program draws it. The painter
takes the forced cut from `BrgPainter.CutForGate`, which is compiled only under
`DASHSCENE_RENDER_GATE`. The build of the gate's player defines that symbol and
no other build does, so the package has no such member for a host.

**A fourth document compares the stroke program with the general program.**
`unity/render-gate/stroke.dsb` has white strokes on black. At each of 64 angles
it has an opaque stroke and one at half opacity, over the three alignments and
square, round and mixed corners. The strokes that are not rotated are one
thicker than half its box, one of width 0, one on a box of no size, a pill with
radii above its size, one that a clip box cuts, one that two cut, and two that
the occlusion pass cuts, one of them at half opacity. The gate's stroke phase
draws the document three times and requires each frame's exact runs:

| frame         | general | square | stroke | one box | loop |
| ------------- | ------: | -----: | -----: | ------: | ---: |
| `stroke`      |       0 |      2 |      4 |       1 |    1 |
| `stroke-loop` |       0 |      2 |      4 |       0 |    2 |
| `stroke-full` |       4 |      2 |      0 |       0 |    2 |

The first frame has the painter's own cut. In the second the one-box run takes
the loop. In the third `GateCut.FullQuadStrokes` gives each stroke run to the
general program, with the loop for the one-box run, because that program has no
code for one box. **No pixel of the last two may differ by more than one level
of 255 on any channel**, and both use the loop so that the two ways to clip add
no difference. A pixel that the stroke program missed would show on every
stroke. In the middle of a band, one that it drew twice would show only on a
stroke at half opacity, because an opaque colour drawn twice is the same colour.
In each frame the gate also reads a point in the band of each stroke, at half
opacity too, and in each occlusion piece of a cut one, two points of the one-box
stroke, and every pixel of the box of the stroke of width 0, which must stay
black. It counts the cases in the packing, with the three occlusion pieces of
the opaque cut stroke and the three of the one at half opacity among them, and
it refuses to compare two frames unless the stroke program drew runs in the
first and none in the second. On 2026-12-26, on a Mac with Metal, 3387 of the
786432 pixels differed, each by 1 level: the stroke program draws a ring and the
general program a quad ("Two draw paths" above).

**The third cost is the gradient ramp, and it is not a keyword.** The gradient
shading used to read eight offsets and up to eight colours out of the paint heap
and walk them per fragment; `DsStripColour`, which both draw paths call, now
takes one filtered texel of `_DsGradientStrip`, a 256-texel row per gradient row
of the heap, baked by `dashpaint::gradient_strip` at the commit whose gradient
rows changed and copied into a `Texture2D(256, rows, RGBA32, linear)` by
`BrgPainter.UploadStrip`. The strip is **not baked twice**: no C# evaluates a
ramp, which is what makes the two painters' gradients one function rather than
two. Bilinear filtering is the whole mechanism — between two texel centres a
filtered read is the linear interpolation the ramp is already made of — and
`unity/ffi-check` re-derives `bake_row` from the stops the ABI hands back and
compares EVERY row byte for byte — four of them on `v03-paint.dsb`, because a
baker that wrote gradient 0's ramp into every row leaves row 0 correct.
`ds_runtime_gradient_strip`'s generation is what decides whether to copy, so a
scene animating a box position copies nothing; a row count that moved mints a
new texture, which is the fifth reason `HeapBindingPending` is raised.

A fourth saving is on the BatchRendererGroup path alone since story #1504:
`DsShade` returns early for a solid fill on a sharp box that nothing clips,
which is the commonest instance in every scene measured for epic #1441. It
computes the general path's own arithmetic in the same grouping — with no clip
range `DsClipCoverage` is exactly 1.0 — and what it saves is what a literal zero
radius lets the compiler fold. `DsShadeOrdered` has no such return, because its
vertex stage has already clamped the radii.

## The SDF math is generated, not ported (R-T5)

[../specification/03-target-hardware-rules.md](../specification/03-target-hardware-rules.md)
R-T5 asks for the SDF shader math to be single-sourced into both product
painters' shading languages. This painter is the first consumer of
`crates/dashscene-gpu/src/shaders/sdf.wgsl` that is not WGSL, so the mechanism
that carries it across is what makes R-T5 true rather than aspirational.

**It is compiled, by the compiler that already compiles it.**
`unity/package-gate` runs `naga` — wgpu's own shader translator, the one the
lean painter's WGSL goes through on its way to Metal, Vulkan and GLES — over
`sdf.wgsl` with its HLSL backend, and writes `Runtime/Shaders/Sdf.hlsl`.
`just sdf-hlsl` regenerates it; a test re-derives it on every run and fails if
the committed file is not byte-identical. So the HLSL a Unity shader includes is
not a port of the WGSL: it is the WGSL, compiled.

    sdf.wgsl ──naga(wgsl-in)──> module ──naga(hlsl-out, SM 5.0)──> Sdf.hlsl
        │                                                             │
        └──include_str!──> dashscene-gpu pipelines            #include ─┘
                           layer-2 compute harness         DashsceneInstance.hlsl

**naga's options are its defaults, with one departure.** `shader_model` is 5.0
rather than 5.1, because `#pragma target 4.5` is Unity's spelling of Shader
Model 5.0 and that is what R-E11 requires of the shaders that include this.
Nothing else is changed — `restrict_indexing` and `force_loop_bounding` stay on,
because they are on for the lean painter too, and turning either off here would
make the generated code _differ_ from what the same module compiles to for the
other painter.

**Two names differ, and both are naga's namer rather than a port.** `median3` is
emitted as `median3_` and `msdf_coverage`'s `sample` parameter as `sample_`.
They come from two different clauses of one condition in
`naga::proc::Namer::call` (`src/proc/namer.rs`), which appends an underscore
when the sanitized base **ends with a digit**, is in the backend's reserved set,
is in its case-insensitive reserved set, or is in its builtin set:

- `median3` ends with a digit. It is in none of naga's reserved lists —
  `grep -c '"median3"'` over `back/hlsl/keywords.rs` returns 0.
- `sample` is reserved; that same grep returns 2.

**The fourth clause is empty for HLSL**, which is why it does not appear above
as a third possibility: `back/hlsl/writer.rs`'s `reset` passes
`proc::KeywordSet::empty()` in the `builtin_identifiers` position. A backend
that populated it would rename more.

**And a suffix is not the only rewrite.** `Namer::sanitize` runs first and
changes the **front** of a name as well: it drops leading digits, keeps only
alphanumerics and `_`, collapses runs of `_` — so a legal WGSL `a__b` becomes
`a_b` — and rewrites a name beginning with a reserved prefix to `gen_<name>`.
Separately, a base already used gets a `_<n>` suffix rather than a bare
underscore.

**One of those four reserved prefixes is `naga_`**, plain, from
`back/hlsl/writer.rs:54`; the others are `naga_query_init_tracker_for_`,
`LoadedStorageValueFrom` and `__dynamic_buffer_offsets`. So a WGSL function
called `naga_anything` is emitted as `gen_naga_anything` — the only one of these
rules whose trigger is a string somebody might plausibly choose. None of them
fires on this library today. They are named so that a reader meeting a third
renamed symbol can tell which rule produced it instead of assuming this record's
two are the whole set — **re-derive against whatever naga version is in the
lockfile rather than trusting this paragraph.**

All of the above was read out of the pinned `naga-30.0.0` source. An earlier
revision of this paragraph, and of the generated file's own banner, attributed
both renames to a reserved word — false for one of them, and caught by issue
#828's lane rather than here.

A test asserts every function the library declares — 27 today — is present under
the name the HLSL uses — without it, two empty files would satisfy the byte
comparison.

**What is NOT single-sourced, and why.** The composition around the math — which
row an instance names, the order coverage multiplies in, the clip loop — is
hand-written in `DashsceneInstance.hlsl`, because `paint.wgsl` is a pipeline
with bindings, entry points and texture samples and none of that survives
translation into a Unity `.shader`. The line is exactly where
`docs/decisions/shader-library-and-layer-2.md` draws it: `sdf.wgsl` is float
arithmetic over its arguments with no texture sample, no derivative and no
uniform, which is what makes it both compute-testable and translatable. Adding a
function that computes a distance or a coverage ramp to `DashsceneInstance.hlsl`
is what R-T5 forbids; it goes in the WGSL and is regenerated.

## Text: the sheet crosses on its own call, and the six rules it obeys

Story #1123. `ds_runtime_acquire_frame` hands over the glyph runs and their
quads, and a quad is a glyph id and a pen position — from that alone neither the
quad's corners nor its texture coordinates can be computed. The other half
crosses through `ds_runtime_atlas_count` and `ds_runtime_atlas`, which
`DashsceneRuntime.ReadAtlases` wraps.

**Once per load, not once per frame.** An atlas set is installed by a load and
replaced only by another, which is why it is a call rather than three more
`DsSlice` members on `DsFrame` — that shape would say the set can change per
tick, and would change `DsFrame`'s layout besides.
[../decisions/the-glyph-atlas-crosses-the-c-abi-as-a-call.md](../decisions/the-glyph-atlas-crosses-the-c-abi-as-a-call.md)
carries all of it, including why the **sheet** crosses as well as the glyph
table: an atlas index is the typesetter's font slot, the cascade groups faces by
family — trimmed and ASCII-case-insensitive — before flattening, and a host
pairing sheets by its own array index samples another face's glyphs rather than
failing.

    DashsceneRuntime.LoadDocumentWithText(bytes, faces)   the cascade
    DashsceneRuntime.ReadAtlases()  -> TextAtlasSet       the sheets
    BrgPainter.SetAtlases(set)                            one texture and
                                                          three materials per sheet

**Read the atlases and install them on the frame that reports
`DocumentReplaced`, before `Draw`** — which is what the two calls' own doc
comments describe, though neither spells out the ordering against `Draw`.
**`Samples~/FrameLoop` does not**: it loads without a font cascade and installs
no atlas set, so it demonstrates none of this (issue #1337). `Samples~/Showcase`
does both, on the entries its manifest marks as carrying text. `Draw` drops a
set that was installed for a previous document, and what tells the two apart is
whether `SetAtlases` has been called since the last `Draw`, not the flag alone:
the flag is raised by every load and cleared by the acquire that reports it, so
a painter keying on it alone would destroy the set the host had just minted.

`NativeText` declares its two imports in a private nested type and reaches them
through a forwarder each, calling `Native.SymbolMissing` — the shape `Native`'s
own documentation prescribes for a sibling file and `unity/ffi-check` requires
of every import in the package (story #1308).

**`LoadDocumentWithText` had to land with it.** The package wrapped only the
loaders that pass no cascade, so nothing on this side could produce a document
carrying glyph runs at all — the seam would have had no reachable input.

**The row split is per run and per glyph, and it is the lean painter's.** A
run's fill and its screen-pixel MSDF range are one value for every glyph it
places, so they are a row in `_DsGlyphs` that the instance's `_DsPaint.y`
indexes. Which texels one quad samples is per glyph, so it rides on that
instance's own `_DsCorners` — the member the other kinds spend on corner radii,
and which a glyph has no use for. `dashscene-gpu` spends `Instance::corners` the
same way on the same kind, and writes a **different value**: a top-left
rectangle, because wgpu's texture coordinates are top-left. Both reference
painters flip; Unity's coordinates and `atlas_px` are both bottom-left, so this
one does not, which is why rule 2 says copying either of them is wrong.

**`PaintHeap.GlyphWords` is 2 where the lean painter's row is three words**, and
the difference is stated rather than tidied: that row carries the atlas
payload's own rectangle inside a shared residency texture, and this painter
gives each sheet its own `Texture2D`, so the origin is structurally `(0, 0)` and
only the scale survives.

**Text is not a fourth `MaterialClass`.** A class decides how a node is drawn —
blended, opaque, or thresholded — and MSDF coverage is partial coverage by
construction, so a glyph cannot be drawn by the non-blending opaque class at
all. `Dashscene/Text` is therefore blended whichever class the painter draws its
nodes with, and `PaintShaders.For` does not answer it because no class selects
it. It carries **its own materials for each atlas**, one per clip state, because
a sheet is a texture and a texture is a per-material binding.

**Two consequences are worth stating rather than discovering, and both are on
the two lit classes rather than on the overlay class a UI takes.**

`EmitRun` applies none of `PackRect`'s coverage refusals, because those are the
class's and text does not take a class. So under `MaterialClass.LitOpaque` a
text node whose anchor rect is refused — a corner radius, a clip, an opacity
below one — still has its glyphs drawn: the text appears and its background does
not, and the missing background is reported by name. That is the intended
reading of "text is always blended whichever class the nodes take", and it is
the one place a class's refusal applies to half a node.

And `Dashscene/Text` draws on the ordered pass in every painter, after the
transparent queue ("Two draw paths" above). Against the overlay class that
changes nothing: both draw on that pass, in document order. Against `LitOpaque`
(geometry) or `LitCutout` (alpha test) it does: their nodes draw through
BatchRendererGroup in their own queue, before the pass, so every glyph is drawn
after every node fill whatever order the document put them in. A later node that
overlaps a text node covers its glyphs in both reference painters and does not
here. Before story #1448 the text shader's transparent queue had the same
effect. It is a property of drawing blended text beside opaque geometry rather
than of this painter.

**Until story #1448 glyph runs drew through BatchRendererGroup**, one draw
command per visible instance with one sorting key each, which is the shape "Two
draw paths" above now describes for the lit classes alone. The figures below
were taken on that shape, on the overlay painter the showcase builds, which
draws on the ordered pass since. The Pixel 5 was read before and after the
change on 2026-10-11, and presents all three scenes at the panel rate in both,
so that reading bounds the change and does not measure it
(`android-toolchain.md`, "The panel rate is reached, and what stories #1448 and
#1450 cost").

**What that shape costs against R-T4, and what the figure does not cover.** On
the showcase typography scene the command count rose from 11 to 381 per view,
one per instance. `Samples~/Showcase/DashsceneFrameCost.cs` reported these two
lines on the 20,000-frame soaks of 2026-09-03 — macOS/Metal, Apple M3, Unity
6000.3.23f1, the last reporting window of each run, wrapped here and one line
each in the log:

    [showcase] frame cost — scene typography at 3024x1832 over 240 frames —
    tick 0.07 ms, draw mean 0.19 p50 0.16 p95 0.41 max 1.02 ms
    (3848.2 fps if unpaced)      dd20a18

    [showcase] frame cost — scene typography at 3024x1832 over 240 frames —
    tick 0.09 ms, draw mean 0.19 p50 0.15 p95 0.42 max 1.15 ms
    (3558.2 fps if unpaced)      3a39728

Both runs were the probe-instrumented soak builds — the camera rendering into an
explicit 1024x768 `RenderTexture` rather than the window directly — so the
figures bracket packing and upload either way.

A command count 34.6 times higher left the **mean** where it was, at 0.19 ms.
The median moved 0.01 ms down, the 95th percentile 0.01 ms up and the maximum
0.13 ms up — run-to-run noise, and well inside the spread one run shows against
itself: the before run's last two windows report a maximum of 2.49 ms and then
1.02 ms.

The same pair on the Pixel 5 over Vulkan is in
[the technote's §5e](../technotes/batch-renderer-group.md), and held there too.

**What that pair does not measure is the loop that grew.** The figure covers the
frame lease, `BrgPainter.Draw` and the release; Unity runs `OnPerformCulling`
after `Update` returns, so the emission loop is outside it, and so is the GPU's
execution of 381 draw commands rather than 11. What the pair bounds is the
packing and the upload, which the command shape does not change at all. The
emission loop's own cost, and the GPU's, were **bounded** on the Pixel 5 on
2026-09-06 (story #1447, issue #1406) by building this shape against the run
shape and reading both. Bounded rather than measured, and the difference
matters: the render-thread counter does not register on that player, so neither
term was read directly. What was read is that no thread term and no compositor
cadence moved outside the run-to-run spread between the two builds — and the
compositor's own gap, read one build after the other, pointed the wrong way and
disappeared when the builds were interleaved, so the bound rests on the
interleaved arms. `docs/design/android-toolchain.md`, "The per-command term",
carries the rows, the caveats and the arithmetic; it is the one place those
figures live.

### The six rules, and where each one is held

`#851` verified six mechanical rules for this seam on 2026-08-09, and each is
silent when broken — thin stems, upside-down glyphs, or text at the wrong
baseline is a plausible wrong picture rather than a failure. **Five of the six
are held by something that runs in CI. The exception is rule 1**, whose guard is
a run-time check inside `Runtime/Engine/`, which no CI job compiles and only a
device runs — so a mutation to it reaches hardware before it reaches a gate. The
list says which each one is rather than implying they are alike:

1. **The sheet is linear, bilinear, no mips.** `AtlasTexture.Decode` **reads the
   format back** and refuses an sRGB one, rather than trusting the
   `linear: true` it asked for — the same posture the painter takes to
   `BatchRendererGroup.BufferTarget`. **Nothing here runs it**: that file is
   `Runtime/Engine/`, so a mutation to `mipChain` or `filterMode` reaches a
   device before it reaches a gate.
2. **`atlas_px` is bottom-left and so is a Unity UV, so nothing is flipped.**
   `unity/ffi-check`'s geometry check asserts the bottom edge is the bottom edge
   and not `height - top`, which is `dashscene-skia`'s convention and would flip
   every glyph.
3. **`plane_em` is y-up from the baseline while document space is y-down.** The
   same check, on all four components of the quad.
4. **`px_range = distance_range_px * size / px_per_em`.** The same check,
   against the row the packer wrote.
5. **The resolve is `median3(sample) - 0.5` then
   `clamp(sd * px_range + 0.5, 0, 1)`, with `px_range` a uniform.** Not written
   here at all: `DashsceneInstance.hlsl` calls `msdf_coverage` out of the
   generated `Sdf.hlsl`, and `unity/package-gate` re-derives that file from the
   WGSL on every run of the sanity tier — which is in CI. **What is not held is
   the caller**: a text arm rewritten to take its range from `fwidth` would
   leave every gate green, and rule 5 exists because that form has a documented
   failure where `fwidth` returns zero and the division paints a hole.
6. **`GlyphRun::opacity` reaches the fill alpha.** The same check, on
   `_DsShade.x`, which `DsVertex` multiplies into the colour's alpha.

Two of those were **mutated** rather than reasoned about, on 2026-08-23 against
`just unity-ffi` on the branch that landed them: reverting the y-up flip fails
with `quad y: expected 36.40625, got 58.71875`, and adopting Skia's atlas flip
fails with `atlas bottom: expected 153.5, got 74.5`. Each fails on its own.

**What the sampling composition is, and why it is not generated.** R-T5
single-sources the _resolve_; `paint.wgsl`'s `msdf_sample` — the map from a
point in the glyph's quad to a texel in the sheet — has no generated twin,
because a texture sample's binding does not survive translation. `DsMsdfMap` in
`DashsceneInstance.hlsl` is that mapping rewritten, and the section above draws
the line it stays on: the mapping is composition, the resolve is arithmetic, and
only the second is generated.

## Decisions in the binding, each of which is a defect if reversed

**Every `[DllImport]` is private, and every caller goes through a same-named
forwarder that translates a missing entry point.** .NET binds an import lazily,
at the first call, so a package built after a symbol arrived and loaded against
a library from before passes the `ds_abi_version` handshake — adding a symbol
deliberately does not move `DS_ABI_VERSION` — and then fails at that call with
an `EntryPointNotFoundException`, which is neither a `DashsceneException` nor a
`DashsceneAbiMismatchException` and escapes every catch a host is told to write.
The forwarder turns it into `DashsceneSymbolMissingException`. Story #1124 wrote
that catch by hand for the one symbol it added; issue #1308 was the other
fourteen, which had the same exposure and no catch at all.

Three details are the design rather than the mechanism:

- **A forwarder per import, not one wrapper taking a delegate.** The issue asked
  for the second, and it allocates: a call passed as a closure costs a display
  class and a delegate, and `Tick`, `AcquireFrame` and the lease release are
  per-frame calls. R-T4 bounds a frame's CPU cost and this document tracks the
  allocation half of it, so a per-frame allocation to serve a first-call failure
  is the wrong trade. **The trade is an allocation against a call frame, not
  against nothing**: a `try` block entered and not thrown through allocates
  nothing and adds no work at run time, but a method carrying one may not be
  inlined, so each of these is a real call. Neither side of that is measured
  here, and the runtime that ships this package is not the one any gate here
  runs (issue #1322).
- **The symbol name comes from `[CallerMemberName]`**, so it is the forwarder's
  own name. A literal per forwarder is one copy-paste from naming a symbol that
  resolved perfectly well, and nothing downstream could tell.
- **`Actual` is read from the library, and a library that exports neither the
  symbol nor `ds_abi_version` gets no translation at all.** That one is not a
  build of this library, so there is no version to report and no disagreement to
  describe; its `EntryPointNotFoundException` travels beside the
  `DllNotFoundException` a host already handles, which is this package's shipped
  state.

`Dispose` is the one place the translation must not surface as a throw, and two
routes had to be closed for that to be true. A `ds_runtime_free` that never
reached the library is recorded on `LastDisposeDetail` with `LastDisposeStatus`
left at `Ok`, because no call answered a status — and `LastMessage`, the channel
`Dispose` asks for the text of a free the library **did** refuse, absorbs the
same failure rather than raising it. A diagnostic channel that throws replaces
the diagnosis: without that, a library refusing the free and exporting no
`ds_last_error_message` hands a host a symbol-missing exception where its
`DsStatus` should be, out of a method running during unwinding.

**`LastDisposeStatus` is not a "was it freed" flag**, and the lease is why: a
lease release that fails records its own status there and the free that follows
can still succeed. What holds in every case is that `Dispose` may be called
again — it returns at once when the runtime was freed and retries when it was
not.

**A host needs the R-E16 catch wherever it calls, not only around the
constructor**, and that is the cost of this shape rather than a detail.
`DashsceneAbiMismatchException` derives from `Exception`, so a
`catch (DashsceneException)` does not see it — and the translation now reaches
every entry point, so a tick and a frame acquire can raise it where only a load
could before. `Samples~/FrameLoop/` carries the catch in all three places —
around the constructor, around the load and around the frame loop. The third was
issue #1315, filed when that file belonged to another lane and fixed by that
lane's own pull request.

**Every `bool` on the surface binds as `byte`.** C's `bool` is one byte and
.NET's default marshalling for `bool` is the four-byte Win32 `BOOL`, so an
out-parameter left to the default writes three bytes past its target. Binding
them as `byte` also keeps every type blittable, so nothing on the surface needs
a `[MarshalAs]` and `DsFrame` crosses with no marshalling at all.

**`ds_runtime_release_frame`'s `drawn` binds as `int`, not `bool`.** The header
spends a paragraph on it: a `bool` crossing _into_ the library has two valid bit
patterns and any other is undefined behaviour where the arguments bind, before
anything in the library can turn it into a status. The `bool`s above are ones
the library writes through an out-pointer, which is the opposite direction and
not the same hazard.

**`DashsceneRuntime` is not a `SafeHandle` and has no finalizer.** A
`SafeHandle` releases on the GC's finalizer thread, and the runtime is
thread-affine — that `ds_runtime_free` answers `DS_WRONG_THREAD` and the runtime
leaks with nothing reported. A type that cannot be collected correctly should
not carry the machinery that claims it can, so `Dispose` is explicit and
documented as owning-thread-only.

**`Dispose` reports and does not throw, and clears the handle only when the free
succeeded.** It runs during unwinding, so a throw there replaces whatever fault
caused it — and the sample's own teardown runs inside a `catch` for the
`DsStatus.Panic` that makes a free most likely to fail. The status goes to
`LastDisposeStatus` with the library's text on `LastDisposeDetail`, and the
handle is left live so a later `Dispose` on the owning thread can retry; zeroing
it would make that retry hit the `_handle == 0` guard and do nothing, turning a
reported failure into an unrecoverable leak.

Every status the FREE answers means the runtime was not freed — `WrongThread`
from a foreign thread, `FrameLeased` from a release that did not complete,
`BadHandle` from a double dispose — and all of them are recorded. A status the
lease release answered is a different thing and reads the same, which is why the
property above is not a "was it freed" flag. An earlier form reported only
`WrongThread` and discarded the rest, and a later one threw, which contradicted
the reason written beside it. A failing lease release is caught rather than
propagated for the same reason, and its detail is kept alongside the free's
rather than overwritten, because it is the usual cause of a `FrameLeased` free.

**The stride table is derived from `frame_of`, not from the member names.** Two
of the frame's arrays do not hold the type their name suggests: `extra_fills`
holds `PaintKind` and `shapes` holds `VectorField`. Most of the rest are what
they look like — `strokes` holds `Stroke`, `shadows` holds `Shadow`, `blurs`
holds `Blur` — with two carrying primitives rather than boundary-B rows, `dirty`
a `uint` and `image_payload` a `byte`. The seven `*Range` types are rows of no
array here at all: five are index ranges inside `PaintEntry`, and `StopRange`
and `GlyphRange` sit inside `Gradient` and `GlyphRun`. A table written from the
names would have compared two arrays against the wrong size and reported a
mismatch on a correct build.

**A stride mismatch releases the lease before it throws.** The acquire has
already succeeded at that point, so throwing straight out would leave the lease
held and refuse every later tick for the life of the runtime — turning a
diagnosable version mismatch into a runtime that never advances again.

## How the document's bytes reach memory

**Three managed entry points, and the third is why this section exists.**
`LoadDocument(byte[])` copies. `LoadDocumentMapped(string, uint)` maps a file
and costs the artboard rather than the file.
`LoadDocumentMapped(DocumentRange, uint)` maps a byte range **inside** a file.

**Only the third loads a `StreamingAssets` document on Android**, and that is a
statement about paths rather than about the others being unavailable. The byte
loader works there — a host reads the asset with `UnityWebRequest` and hands
over the bytes — and it is rejected on cost, not on capability:
[../decisions/the-document-is-mapped-where-it-is-packed.md](../decisions/the-document-is-mapped-where-it-is-packed.md)
costs it as giving up demand paging, which is what R5 asks for. The string
loader is the one that genuinely cannot: there is no path.

**`Application.streamingAssetsPath` is not a directory there.** It resolves to
`jar:file:///data/app/<pkg>/base.apk!/assets`, and the document is an
uncompressed entry inside that APK, so the whole-file mapped loader answers
`DsStatus.Map`. That was the state the frame-loop sample shipped in — issue
#1288 — with the sample's own default of `documentPath = "scene.dsb"`.

`DocumentRange` is the value that says which of the two shapes a document is in:
`WholeFile(path)`, which routes to the path loader, or
`Window(container, offset, length)`, which routes to
`ds_runtime_load_document_mapped_range`. **They are separate C entry points
rather than one with a sentinel length**, so the routing is a branch on
`IsWholeFile` and not a magic zero — the library refuses a zero length with
`DsStatus.Map`.

**The split between `Runtime/` and the sample is drawn at what a gate can
execute.** `DocumentRange` and the loader over it are in `Runtime/`, where
`unity/ffi-check` builds a container holding the fixture at a deliberately
unaligned offset, loads it against the real library, and compares **every slice
count** against the same document loaded from its own path. That comparison is
what proves the two `ulong` slots cross correctly; an earlier form asserted only
that the frame had rows, which any range that happens to parse satisfies. The
JNI query that asks the APK where the entry is needs `UnityEngine`, so
`StreamingAssetDocument` sits in `Runtime/Engine/`, the half `just unity-editor`
compiles.

**It was in `Samples~/FrameLoop` when story #1124 wrote it**, because
`Runtime/Engine/` did not exist and no gate here could compile a `UnityEngine`
reference at all. Story #1122's two-halves ruling landed in the same slice and
made that both unnecessary and wrong, so the resolver moved before #1124 merged
— a package whose Android path a customer has to copy out of a sample is not the
package this story set out to ship.

**The compile is a gate; the behaviour is not.** Whether `openFd` reports the
offset an APK actually holds is answered by a device, and the decision above
records the run that answered it.

**Two things the resolver does that are not obvious**, and both were measured
rather than assumed:

- **It reads the container path off `/proc/self/fd/<n>` rather than taking
  `Application.dataPath`.** The two were the same `base.apk` on the install
  measured, and they do not have to be: `AssetManager` serves an asset out of
  whichever APK holds it, which for a split install is not the base.
- **It closes the file descriptor before the load is issued**, and that is safe
  because no descriptor of the host's is ever the one mapped: the resolver hands
  back a path, and the library opens that path itself. That is also why the C
  ABI takes a path rather than a descriptor at all. `AndroidJavaObject.Dispose`
  is not what closes it — that releases the JNI global reference — so the
  resolver calls `close()` explicitly, in a `finally`, logging rather than
  throwing so a cleanup failure cannot discard a range already built.

**One build setting this depends on, and a stock Unity build already satisfies
it.** `AssetManager.openFd` refuses a compressed entry, and Unity's shipped
`mainTemplate.gradle` sets `noCompress` from `unityStreamingAssets`, so a
`StreamingAssets` file is `Stored`. Measured on a built APK: `assets/scene.dsb`
was `Stored` where every one of Unity's own `assets/` entries was `Defl:N`. A
custom gradle template that drops that list breaks the Android path, and the
resolver lets `openFd`'s exception through rather than falling back to a copy.

## What the gates see, and what none of them does

| gate                                                                                    | question                                                                                                                                                                                                                                                                                                                                                                                         | recipe                   | in CI  |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------ | ------ |
| `unity/abi-check`                                                                       | do boundary B's C# types match the Rust ones?                                                                                                                                                                                                                                                                                                                                                    | `just unity-abi`         | yes    |
| `unity/package-compat`                                                                  | would Unity compile the engine-free half at netstandard2.1?                                                                                                                                                                                                                                                                                                                                      | `just unity-abi`         | yes    |
| `unity/ffi-check`                                                                       | do the P/Invoke declarations match the library?                                                                                                                                                                                                                                                                                                                                                  | `just unity-ffi`         | yes    |
| `unity/package-gate`                                                                    | is the HLSL the WGSL's? do the shaders carry the pragmas? is the R-E10 split intact? does the painter still take R-E5's read behind its guard and report rung 3? does each shipped library's `.meta` and header match D3's row, per R-E21? and does the prose over the editor-only gates still match the code in them — R-E7/E8/E9's recorded status **and whether every committed Android build |                          |        |
| script still sets the three they name** — `android_player_settings.rs` holds            |                                                                                                                                                                                                                                                                                                                                                                                                  |                          |        |
| that half and `host_project_status.rs` the status half —                                |                                                                                                                                                                                                                                                                                                                                                                                                  |                          |        |
| `unity-android-negative`'s mutation table, and what `just unity-editor` is said to ask? | `just test`                                                                                                                                                                                                                                                                                                                                                                                      | yes                      |        |
| `unity/editor-compat`                                                                   | does the WHOLE package compile, shaders included? what do the compiled GLES stages read, and at which precision does the fragment stage hold it? and what does this runtime do with a `[DllImport]` naming a symbol no library exports?                                                                                                                                                          | `just unity-editor`      | **no** |
| `unity/hlsl-conformance`                                                                | does the generated HLSL evaluate to the committed probe table?                                                                                                                                                                                                                                                                                                                                   | `just unity-conformance` | **no** |
| `unity/render-gate`                                                                     | does the package DRAW, in a player, as a consumer installs it?                                                                                                                                                                                                                                                                                                                                   | `just unity-render`      | **no** |
| `unity/android-probe`                                                                   | on a device: which rung does `BufferTarget` select, does the APK carry only arm64-v8a with the shipped `.so` inside it, and does that library load?                                                                                                                                                                                                                                              | `just unity-android`     | **no** |

`unity/editor-compat` and `unity/package-gate` are story #1122's,
`unity/hlsl-conformance` is issue #1312's and `unity/render-gate` is issue
#1298's. Since issue #1297 `unity/package-gate` also holds the paint heap's
binding — that no `SetGlobal…` setter survives in the compiled half, that each
name reaches a setter through a static property id, that the bindings sit inside
`Draw`'s own call to `BindHeap` and after the upload that can replace the
buffers, and that every `UnityPerMaterial` member is declared in every shipped
shader's `Properties` block. `unity/package-gate` is Rust and rides in the
sanity test tier deliberately: the .NET gates are outside `just check` because
bootstrap installs no SDK, and an editor is outside CI entirely, so it is the
only check over the package that runs on every pull request without a
prerequisite. `unity/editor-compat` is the only thing in this repository that
compiles a Unity `.shader` **without building a player**, and the only thing
whose **purpose** is to compile `Runtime/Engine/` — `unity/hlsl-conformance`
imports the same package into an editor and so compiles that assembly
incidentally, which is why a compile error there stops it too, and
`unity/render-gate` compiles both as a side effect of
`BuildPipeline.BuildPlayer` and costs tens of minutes, so neither is a
substitute; it needs an editor install, which
[../decisions/the-native-library-ships-inside-the-unity-package.md](../decisions/the-native-library-ships-inside-the-unity-package.md)
D4 records no CI runner here can host. `unity/render-gate` needs one too, and
also builds and runs a player.

**`unity/editor-compat` compiles the variant rather than trusting the import.**
Unity builds a shader's variants lazily, so `ShaderUtil.GetShaderMessages` after
an import reports on whatever the editor happened to need — which does not
include `DOTS_INSTANCING_ON`, the one variant a BatchRendererGroup actually
draws with, or `DASHSCENE_PROCEDURAL`, the one the ordered pass draws with. The
gate calls `ShaderData.Pass.CompileVariant` with `DOTS_INSTANCING_ON`, and for
every shader whose `#pragma` lines declare `DASHSCENE_PROCEDURAL` also with that
keyword alone and with both. In the same two ways it compiles each `DS_ONLY_*`
keyword the shader declares, without `DS_ONE_CLIP_BOX` and with it, and
`DS_ONE_CLIP_BOX` with no such keyword, alone and, in `UnlitOverlay.shader`,
beside `DS_HAS_STROKES`. It compiles all of them for Vulkan and GLES3x on
Android and Metal on macOS, and refuses a `Success` that produced no bytes,
because the API reports success for a variant it declined to build as well as
for one it built. It also fails unless the declaring shaders are exactly
`Text.shader` and `UnlitOverlay.shader`, and unless each of the two procedural
keyword sets yields bytes for each of them, and each of the twenty-eight sets
with a `DS_ONLY_*` keyword, fourteen of them with `DS_ONE_CLIP_BOX`, and of the
four of the general program with `DS_ONE_CLIP_BOX`, for `UnlitOverlay.shader`,
and each of the two with `DS_ONE_CLIP_BOX` for `Text.shader`, so a declaration
scan that matched nothing, or a keyword set dropped from the compile list,
cannot pass having compiled nothing. **An error in the Vulkan fragment stage
alone is not reported**: with an error seeded for Vulkan and Metal in both
stages of one program, `CompileVariant` reported it for both stages on Metal and
for the vertex stage alone on Vulkan (2026-12-25).

**Since story #1504 it also reads the compiled GLES text**, which Unity returns
for both stages from the vertex compile. On the BatchRendererGroup path it reads
every combination of the `DS_HAS_*` keywords a shader declares. On the ordered
path it reads every program that path can draw with: those combinations of the
general program, and each `DS_ONLY_*` program and the glyph program in the three
clip states. It also reads the general program with `DS_ONE_CLIP_BOX`, with and
without `DS_HAS_STROKES`, which no material uses and a player ships. That is 27
for `UnlitOverlay.shader` and 3 for `Text.shader`, and another count fails.
Seven checks read the text:

- **Precision.** `PrecisionFaults` refuses any `mediump` or `lowp` value, a
  sampler not declared `highp`, and an absent `highp` default in the fragment
  stage of `UnlitOverlay.shader` and `Text.shader`, on both draw paths (issue
  #1509). **The lit shaders are not checked**: URP's own lighting code declares
  `mediump` values in them, so the refusal cannot hold there. A correct blended
  shader reports nothing, as a parser that finds nothing would, so the check
  also runs on one faulty and one clean sample whose reports are stated.
- **Buffers.** `CheckGlesText` refuses any storage buffer, whatever its name, in
  the ordered path's fragment stage except `_DsClipBoxes` in a program with the
  clip loop, and more than four in its vertex stage. It also refuses a vertex
  stage that reads `_DsClipBoxes` outside a program for one clip box, or does
  not in one. The parser runs on a sample with every buffer the shading
  declares, which `unity/package-gate` compares with the declarations, and with
  two buffers whose names do not start with `_Ds`. In either stage of a
  `DS_ONLY_*` program it also refuses another kind's table: `_DsStrokes` and
  `_DsGlyphs` for a solid, a square or a gradient program, `_DsPaints` and
  `_DsGlyphs` for a stroke. `UnlitOverlay.shader` never declares `_DsGlyphs`, so
  that refusal is shown on the sample. It refuses `_DsPaints` and `_DsStrokes`
  in a glyph program.
- **Textures.** `SampledTextures` lists the textures the ordered path's fragment
  stage samples. A solid, a square or a stroke program must sample none, a
  gradient program exactly `_DsGradientStrip`, and a glyph program exactly
  `_DsAtlas`. The parser runs on a sample with a known list. The list is logged
  for the general program, and not checked.
- **Row count.** `MostRowLoads` counts the paint, stroke and glyph rows that a
  block loads together with the blocks around it, and the gate requires the
  largest such count that `RowsPerPath` states for the program: one for a solid
  or a square program and two for every other. It counts in the fragment stage
  under `DOTS_INSTANCING_ON`, in all four shaders (`CheckDotsGlesText`), and in
  the vertex stage of the ordered path (`CheckGlesText`). **It is not the count
  of a whole path.** Blocks that follow each other are not added, because the
  correct text has an `if (x)` and then an `if (!x)`, so a path that loads two
  rows in one block and a third in the next passes. It checks only the maximum,
  so in a general program a kind that needs one row and loads two is not
  reported, and it does not read an index. The counter runs on a sample in which
  it counts four; a path through the last block of that sample loads five.
- **Extent index.** `ExtentIndexClamped` requires each load of `_DsExtents` in
  the vertex stage to use an index that the statement before it clamps to zero,
  on both draw paths and in all four shaders, and refuses a vertex stage with no
  such load. It runs on one correct sample and ten that it must refuse.
- **Interpolants.** `InterpolantLocations` counts the locations the vertex stage
  of the ordered path writes, and the gate refuses more than nine in a program
  for one clip box and more than six in any other. The compiled one-box programs
  have eight. The counter runs on a sample in which it counts four.
- **Edge width.** `FragmentReadsScalars` looks for `_DsGlobals`, whose first
  component is the edge width, in the ordered path's fragment stage. The general
  program and every program with the clip loop must name it, and no other
  program may. In a program with the clip loop the loop itself names it, so
  there the check says nothing about the test in `DsScaledDistance`;
  `fragment_reads.rs` pins that. The check runs on two samples, one in which the
  vertex stage alone reads it and one in which the fragment stage alone does.

**None of the seven sees the Vulkan binary**, because `CompileVariant` returns
no data for a Vulkan fragment stage, and none draws a picture. The buffer check
does not read the BatchRendererGroup variants. No picture taken on a Mac can
replace them: Metal does not show issue #1509.

`unity/package-gate`'s `fragment_reads.rs` holds the source half on every pull
request: which functions each stage of the ordered path runs, that no fragment
function names a part of the instance row, that the fragment stage calls the
per-pixel parts of `Sdf.hlsl` and no whole function, except in the clip loop
and, in the general program, for an edge width of zero or less, which
interpolants are flat, that `DsVertex` computes each from its own source and
that none is assigned again, that the two shaders' entry points are the stage
functions that add nothing to `DsVertex` and `DsShade`, and that `DsFixedRows`
alone reads the paint, stroke and glyph tables. The storage buffers the shading
declares are a stated list, whatever their names, and the ordered path's vertex
stage reads at most four of them. No other shading file may name the instance
row, a table or a loader of them. The seven macros that are the per-instance
names may, and no macro may under another name; no macro may define a name that
is not the package's own. The gradient strip has one declaration, for all four
shaders, and the glyph atlas has one, in `Text.shader` alone, each at full
precision. It reads text, so it cannot see what the compiler keeps.

`unity/ffi-check` is the one story #1121 added. Before it, nothing compiled a C#
P/Invoke against `crates/dashscene-ffi/include/dashscene.h` — issue #1266
item 2. It is not, however, the only gate that executes: `abi-check` declares
sixty `[DllImport]`s and round-trips structs by value through `dashpaint-abi`.
`package-compat` is the one that only compiles.

`just unity-ffi` reports the count it ran, and `unity/ffi-check/Program.cs` is
the list. **No enumeration of them lives here**: one did, it was wrong about
which statuses the gate produces, and it was falsified by an edit in the same
pass that wrote it.

**Since story #1342 it runs the whole program twice.** The second pass sets
`-p:DemoProducer=true` and points at `unity/demo-producer`, and it is the only
thing that compiles or binds `Runtime/DemoProducer.cs`'s P/Invokes — they sit
behind a `#if` the shipped pass never defines, so without it they would be read
by no gate at all, which is issue #1308's class. That pass drives the nine
`ds_demo_*` through the missing-symbol context alongside the shipped set and
adds checks over the producer itself.

**The pass refuses to run vacuously.** Misspell the MSBuild property or the
symbol and the program compiles with every demo block removed, runs the shipped
checks a second time and exits 0 — measured during the review of PR #1365, which
reported "49 checks passed" against a comparison that never happened. The recipe
now sets `DASHSCENE_FFI_EXPECT_DEMO=1` on that pass and the program refuses when
the two disagree, in both directions.

**`unity/package-compat` gained a second pass for the same file**, because that
project is the one that asks the netstandard2.1 question. `unity/ffi-check`
compiles `DemoProducer.cs`'s real body at net10.0, a superset of what Unity
accepts; before story #1342 the only thing that compiled it the way Unity will
was `just unity-demo`'s player build.

**Two of them perform the mutation their requirement's own _Check_ asks for.**
R-E16 says "build a host against a mismatched value and assert it refuses" and
R-E17 says "mutate a row type's size and assert the host refuses rather than
drawing" — so the gate does exactly that, rather than a developer doing it once
by hand and the record claiming the gate does it. `CompareAbiVersion` exists as
the seam for the first, because `Native.AbiVersion` is a `const` the compiler
inlines and no reflection can move it; the second mutates `FrameLease.RowSizes`
in place, since the field is readonly and the array's contents are not.

**Every entry point is declared, including the four a Unity host never calls.**
`ds_runtime_attach_surface`, `ds_runtime_detach_surface`, `ds_runtime_resize`
and `ds_runtime_draw` belong to a host that hands dashscene a surface. They are
declared because an unbound symbol is an ungated one — but **.NET binds a
`DllImport` lazily, at the first call**, so declaring them gates nothing on its
own. The symbol-resolution check is what makes it real: it looks every
declaration up in the loaded library, so a rename fails now rather than in the
story that first calls one. A lookup proves the name and not the signature; the
behavioural checks prove the signatures of what they exercise.

`ds_runtime_set_aa_band` (story #1450) is wrapped as
`DashsceneRuntime.SetAaBand`, and every host in the package and the render gate
calls it beside each `BrgPainter.EdgeWidth` assignment, before the tick.
`unity/ffi-check` drives it through the wrapper against a library that lacks it,
like every other wrapped entry point, and checks that a changed band moves
`DsFrame.Pieces` on the next tick.

**And the lazy bind is provoked rather than argued about.** `just unity-ffi`
compiles `unity/ffi-check/older-library.c` several ways and hands each build to
its own copy of the package assembly in its own `AssemblyLoadContext`. A
resolver is consulted once per library name per assembly and the module is
cached, and `SetDllImportResolver` throws on a second call for one assembly, so
the copy that already resolved the real library can never be shown a different
one; a second context is what can, and a second process would do as well and
costs more. Each reaches a different failure — a package newer than its library,
one reporting a version it was not built against, one exporting nothing at all,
one whose free refuses while the channel describing the refusal cannot bind, one
whose lease release fails while the free succeeds. **That file is where they are
enumerated**, and this record deliberately does not count them.

**Two of them read a shipped binary, both since story #1334.**
`unity/render-gate` was de-staged, so the player it builds loads the library the
package ships and runs the version handshake and the per-array stride comparison
against it; and `package-gate` reads each shipped library's header far enough to
compare its architecture and container against D3, and refuses one that names a
home directory. The ones that build a Rust half still build both halves from one
tree, and the others read this repository's own sources — so those observe only
a disagreement it already contains, the older libraries above included: those
are built here too, from a C file in this tree.

**What none of them does is compare a shipped binary against the sources of the
commit that carries it.** An architecture match is not a freshness check. A
stale committed library is what `DsSlice::stride` catches at run time, which is
why R-E17 makes that check mandatory in the host rather than advisory.

**One of them draws, and it is the last row.** The rest compile, link or execute
on the CPU; `unity/hlsl-conformance` executes on a graphics device, but as a
compute dispatch over the shader library's arithmetic — there is no rasteriser,
no blend and no picture in it, which is what makes layer 2 meaningful on
whatever adapter a machine offers. `unity/render-gate` builds a player, runs it,
renders through `RenderPipeline.SubmitRenderRequest` into a `RenderTexture` and
reads that back.

**At a usual edge width no document of the gates selects the general program on
the ordered path, or the clip loop for a gradient or a glyph** (story #1504).
The render gate probes them by forcing the cut of the runs of `clip.dsb`:
`clip-general` and `clip-general-unclipped` draw every node but the glyphs with
the general program, with the loop and without clip code, and the glyphs with
the glyph program; `clip-loop` draws the gradients, the stroke and the glyphs
with the loop. `stroke-full` draws the strokes of `stroke.dsb` with the general
program. `clip-hard` has the runs of `clip-general` without a forced cut,
because its edge width is zero. Each frame of `clip.dsb` is read at the same
points as `clip`, the frame with the painter's own cut, and held to R-E22's
tolerance there. The overlay frame of `v03-paint.dsb` also has one run with the
loop, and only the ink check below reads its node, at the centre, which holds no
colour to a tolerance. **The one-box and loop materials of a second atlas have
no probe**, as [R-E22](../specification/07-embedding-and-distribution.md)
states. No gate draws on a phone with a forced cut. Pictures with a bound of 0,
and with the clip states forced to the loop, were taken on the Mac and on the
Pixel 5 for story #1504 (`docs/archive/2026-12-24-painter-run-programs/`), and
with full-quad strokes too
(`docs/archive/2026-12-26-painter-remaining-fragment-cost/`). On the phone no
entry draws a solid, with either kind of corner, a linear gradient or a diamond
gradient with the program for one clip box, and the stroke fixture alone draws a
stroke with it.

**What it asserts is weaker than "the picture is right", and differs by frame
and by instance.** Every sampled centre is asked whether it differs from the
frame's own clear colour — "something drew here". Some centres are also asked
the stronger "THIS node drew": the centre must be nearer that node's own colour
than the clear colour, so a parent frame's fill behind it will not do.

**Three things exclude a centre from the stronger question, and the run prints
how many reached it.** The count matters because a change that quietly emptied
that set would print an otherwise identical report.

- **The material class.** Only `UnlitOverlay` puts the node's albedo on the
  pixel. `DsLit` multiplies the albedo by the light, which moves the pixel
  toward the clear colour while leaving both references where they are — so the
  two cutout frames are judged by the weak question alone. So the low-cutoff
  frame's "13 of 13" reads "something drew at each centre" and not "each node
  drew" — and the high-cutoff frame is required to be 0 of 13, which is the
  discriminator rather than a weaker pass.
- **The paint.** A gradient's colour at its centre is the shading arithmetic
  issue #828's suite judges, and a translucent fill's centre is a composite.
  Neither is predictable here.
- **A later instance's quad reaching the centre**, taken over the quad rather
  than over its inked shape — so a solid whose centre merely falls inside a
  later node's box is excluded too. That is over-broad on purpose: narrowing it
  means evaluating each later instance's silhouette, which is the shading
  arithmetic this gate exists not to re-implement. The cost is a smaller
  stronger-form set, which the run prints.

## The demonstration, and what it is not

`just unity-demo` builds a windowed player from this package and runs it. It is
the fourth throwaway Unity project in this repository and a fourth copy of the
bring-up the other three carry, which issue #1316 factors out together rather
than any one of them doing it to the others.

**What it draws**, in one list the page keys walk: the three `corpus/showcase`
scenes first, then committed documents staged into `StreamingAssets` with a
manifest, with the font cascade — `corpus/fonts/inter/Inter-Regular.otf` and the
`corpus/atlas/inter-ascii` sheet and metrics — beside them for the document that
carries text. A `-cycle <seconds>` argument advances without a key press.

**The sample implements the shared showcase surface**, which is why the page
keys walk the list and the arrow keys do not.
`docs/decisions/the-showcase-hosts-share-one-surface.md` is the contract: every
host drawing the `corpus/showcase` scenes presents the same entry order, the
same input vocabulary, the same extent policy and the same readout rule, and the
left and right keys mean the showing scene's own signal on all of them. This
sample may extend it and does — the committed `.dsb` documents append after the
three scenes — but it may not disagree with it, and until 2026-08-29 it did:
`Samples~/Showcase/DashsceneShowcase.cs` bound the arrow keys to the previous
and next entry while `demo/src/input.rs` bound them to the two ends of the
signal range. What the sample gained with the contract is a touch vocabulary
(the scenes were reachable only from a keyboard, which a phone does not have), a
readout suppressed by a flag rather than by disabling the behaviour that draws
it, and capture mode. `docs/design/android-toolchain.md` carries the other
host's half and the two hosts' first compared captures.

**The scenes arrive through a native producer** (story #1342). They are Rust,
built into a live arena by `dashlang`, and their motion is host-driven — so a C#
host cannot animate them while layers 1 and 2 are `v1`, and re-authoring them in
C# would be a second definition that drifts from the one `demo-android` draws.
`unity/demo-producer` is `dashscene-ffi` linked as an rlib plus nine `ds_demo_*`
entry points; `just unity-demo` builds and stages it in place of the shipped
library and defines `DASHSCENE_DEMO_PRODUCER` for the player build.
`docs/decisions/the-demo-producer-links-the-abi-rather-than-shipping-in-it.md`
carries why it is a separate crate rather than a feature of the shipped one, and
`just demo-exports` is what holds it to being the shipped library's exports plus
a set carrying only the `ds_demo_` prefix. **That recipe pins the prefix, not
the cardinality**: `unity/ffi-check`'s demonstration pass is what names the nine
and drives each one.

**The camera is framed per entry class, and it was not at first.** A scene is
built for the drawable in physical pixels, as the three Rust hosts build it, so
its extent is the window's; a committed document carries a fixed extent of a few
hundred units, and `unity/demo/DemoBuild.cs` picks a size that frames those. The
sample framed only the second, so a scene drew at the ratio between the two —
**measured at 2.25x on a 2994x1802 drawable against a camera showing 800
units**, and found by a person opening the window rather than by any gate.
`cycle` asserts that every entry reached the painter and says in its own output
that it asserts nothing about pixels, so the whole branch passed with the scenes
at that size. A scene is now framed at one document unit per pixel, from the
size it was built at rather than from `Screen`, and the drawable is printed
beside the census so the two numbers exist somewhere.

**The scenes have motion; the documents do not**, and the difference is the
boundary rather than the sample. A scene's scripted pulse runs on
`demo/src/shell.rs`'s own 2500 ms cadence and its variant switch is on the space
bar, both through `ds_demo_*`. A document has neither, because no **shipped**
entry point mutates a document — that is layer 1, `v1` for every host (issues
#1261 and #1262).

**What a viewer will see missing from `surfaces`, and why that is P4 working.**
`PackDiagnostic` names six refusals, five of them paint kinds both Rust painters
draw (the sixth, a layer blur, both of them skip as well), so the image fill,
the baked vector field and the shadows do not arrive; the backdrop blur is
outside boundary B for a Unity host whatever this painter gains
(`a-backdrop-blur-snapshots-the-target-it-draws-into.md` D3). The readout names
what was refused for whatever is showing, so the difference from `demo-web` is
visible in the demonstration instead of surprising. Issue #1344 is the painter
request.

**Measured on 2026-08-24**, `6000.3.22f1`, macOS/Metal, Apple M3, in a player
built by `just unity-demo 6000.3.22f1 cycle`. **It covers the document half
only** — the scenes were added on 2026-08-26 by story #1342 and this run
predates them, so it is four entries of what is now a longer list rather than
the whole of it: `v03-paint.dsb` packed 16 instances on rung `RawBuffer` and
reported its one image fill refused; `v07-variant-topology.dsb` 2 instances;
`v018-variant-shelf.dsb` 3; and `v07-text-hug-in-fill.dsb` 16 with **no
diagnostic at all**, which is the text seam of story #1123 shading glyphs
through the cascade in a player rather than in an editor.

**Measured on 2026-08-26**, same editor, machine and API, in a player built by
`just unity-demo 6000.3.22f1 cycle` — the whole list this time:

    scene surfaces      56 instances, rung RawBuffer, five kinds refused
                        over 9 rects: shadows, backdrop blurs, image fills,
                        baked vector nodes and render-target groups
    scene typography   381 instances, no diagnostic
    scene layout        29 instances, no diagnostic
    v03-paint.dsb       16 instances, its one image fill refused
    v07-variant-…       2 instances
    v018-variant-shelf   3 instances
    v07-text-hug-…      16 instances, no diagnostic

`typography`'s 381 instances are the seam this producer exists to cross: the
scene's own solver carries a typesetter and its atlases, so the glyphs shade
here without the document-side cascade the last entry in the table above needs.
`surfaces`'s five refusals are P4 working and are what issue #1344 is for.

**The `cycle` action re-derives that** rather than leaving it to a person
watching: the player walks every entry once, quits, and the recipe fails unless
the log carries the line the sample writes when all of them have drawn. It is
bounded in two stages — up to 90 s for the player's own census line, then three
seconds per entry plus thirty — because an entry that never draws and a player
that never exits look the same from outside — the foreground shape it replaced
drew the first document and then sat for one hour and fifty-four minutes.

**It is a demonstration and not a gate.** `cycle` asserts that every entry
reached the painter and nothing more: there is no negative control, no ink
predicate, and a person still decides whether the picture is right.
`unity/render-gate` is what puts a frame through an ink predicate and fails on a
frame the painter did not draw. A green `unity-demo run` says a player built and
ran; a green `cycle` adds that every entry reached the painter, and nothing
about what landed on the screen.

**One thing it deliberately does not do, and two properties worth naming.**

- **It runs on a staged library.** The recipe copies the cdylib into the
  project. The form a customer installs is the library under `Runtime/Plugins/`
  with its `.meta`, at a release tag, and this demonstration does not exercise
  it. `unity-render` loads the macOS library from that folder, in the checkout
  rather than at a tag.
- **It draws the scenes through a library a customer does not install.** The
  producer's nine entry points are not on the shipped ABI and are not proposed
  for it: when layers 1 and 2 land, the demonstration moves to C# and
  `unity/demo-producer` stops existing. Until then a C# demonstration would
  advertise a capability the product does not ship.
- **Its motion is the scenes' own script, not a host's.** The scene declares the
  signal and owns the variant switch; this host binds a key to them and
  constructs nothing, which is the seam `showcase::Showcase` exists to give it.
  A document in the same list still shows only the runtime's own time.

**One thing it did not find, and the correction is the point.** A first run of
this demo logged `the SRP Batcher is off` on a project that meets R-E5, and that
was written up here as issue #1317 reproducing in a player. It was measured
against `463febd5`, before the fix for #1317 landed — commit `937e539a`, merged
as `539096ed`, which moved the read into `ReportBatcherOnce` behind
`RenderPipelineManager.currentPipeline` and which `unity/package-gate`'s
`r_e5_is_latched_on_the_pipeline_instance_not_on_a_flag` pins. On a tree
carrying that fix the warning does not appear — measured rather than inferred:
the `cycle` run above logged no R-E5 line at all, on a project configured by the
same sequence that produced the original observation. The paragraph that said
otherwise would have sent the next reader to reopen a closed issue.

**And one coincidence worth keeping.** Its text document and the cascade beside
it are the ones `crates/dashscene-android/harness/build.sh` already stages, so
that harness and this demo draw the same file with the same fonts through two
different painters — the lean one on Android, the BRG one here. Track B of epic
#1107 wants exactly that comparison, and this is the shared content it can be
taken over.

### The Canvas baseline: what it shades, and how it clips

`-renderer canvas` draws the entries through `CanvasScene`, a uGUI hierarchy
built from the same committed frame, to the fairness rules of
[`../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`](../decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md)
D2. A transparent pixel costs a Canvas what any other does, so three things
reduce the shaded area; the border and the clip also change the picture
(2026-12-27).

- **A stroke's `Image` has `fillCenter` off.** `CanvasSprites.Border` is the
  larger of the corner radius and the stroke's inward reach, plus the padding,
  so the sprite's one-texel centre holds no stroke ink.
- **A solid fill with a solid stroke is one `Image`**, whose sprite holds both
  colours, blended as the painter blends them. The rect's opacity is in the two
  colours. The first commit that changes a colour or the opacity makes the rect
  two tinted `Image`s (`SplitImage`), because a new bake per frame would cost a
  readback where a team tints two sprites. No showcase scene does that.
- **A clip region takes the first of these that is right** (`ClipInk`):

| The clip boxes                                           | What the Canvas does                 |
| -------------------------------------------------------- | ------------------------------------ |
| leave nothing of the fill and the stroke                 | the `Image`s are disabled            |
| cut the ink by no more than the anti-aliasing band       | nothing                              |
| only one cuts, a gradient with no stroke and no rotation | the gradient is baked cut to the box |
| cut other ink with their straight edges alone            | one `RectMask2D` for all of them     |
| one cuts other ink with a rounded corner                 | a `Mask`                             |

A box that the others make needless is left out, and a rotated node is tested by
the box round it. Elements that follow one another under the same masks and clip
region share the objects, which are moved and not made again while every element
under them takes the same new region and each box cuts the same way. Siblings
that parted do not share masks again. **A gradient whose clip box moves over it,
or whose node changes size, is a mask from the first change on** (`StillBaked`),
because a bake per frame would cost a readback per frame.

The three clipped nodes of the showcase at 2340x1080:

- `clip-overflow` and `mask-content` of `surfaces` are baked. A team exports a
  gradient under a round clip as a round image. A `Mask` gives the same circle
  with a hard edge and draws it twice more: 4,488,389 pixels for the scene where
  the bake gives 4,175,672.
- `clip-text` of `typography` takes nothing: its line ends inside the box, and a
  `Mask` there changed no pixel. At 640x480 the line runs past the box, and the
  node takes a `RectMask2D`. For text the test is per glyph, on the glyph's own
  box. `DrawRouting.ClipStateOf` answers the same question for the painter by a
  stricter test, on the drawn quad.

**The shaded area is the sum over the triangles that each `CanvasRenderer`
holds** (`CanvasScene.Census`), in pixels at 2340x1080, at rest:

| Scene        | Before 2026-12-27 |     After | Change |
| ------------ | ----------------: | --------: | -----: |
| `surfaces`   |         4,888,710 | 4,175,672 | -14.6% |
| `typography` |         3,141,384 | 3,141,384 |      0 |
| `layout`     |         5,468,473 | 5,452,090 |  -0.3% |

A judged run photographs a scene at rest, after the first pulse, and after four
pulses, when a showcase scene is back at its first state and the fixture is in
its second. A Canvas run logs that line at each photograph. The line ends with
the number of strings set since load and the number of strings compared with the
producer's at that moment; a string that differs fails the run.

**A text is set again when its glyphs change.** For each dirty rect,
`CanvasScene.Apply` hashes the glyph ids of the node's runs and the places of
the glyphs from the node's first one. After the lease has ended, `RefreshText`
fetches the string of each node whose hash changed, sets it if it differs, and
works out the node's clip again. A node that had no text at load gets its object
then. This is inside the measured draw. For a document, the baseline uses the
camera framing that `DashsceneShowcase` saved at start. Under `-renderer` that
component builds no painter and shows no entry.

`just unity-demo <version> compare` holds the lines at 640x480 and at 2340x1080
to `unity/demo/canvas-census.txt`, each entry's picture to the painter's within
a band of its own, and single pixels at the clips and strokes that a band is too
wide for. **`unity/demo-producer`'s `canvas_fixture` is an entry of that action
alone.** It drives what no showcase scene reaches: a `Mask`, two boxes, a
rotated node, a gradient outside its box, colours and clips that change in later
commits, `SplitImage` among them, and strings that a clip cuts, that are empty
at load, that become empty, or that keep their glyphs. The render gate's
`clip.dsb` is in the run at 2340x1080 alone, for its census: it is the one entry
whose clipped gradients are baked at a scale other than 1.

**What still differs in the pictures** is text spacing, edges that fall between
two pixels, and the edge of a mask: a `RectMask2D` fades its outermost pixel and
a `Mask` has no anti-aliasing. In `surfaces`, three gradients differ too: the
inside of `tile-radial` by 3 to 4 levels, and pixels at the centre of
`tile-angular` and of `mask-content`, where the angle turns within one pixel, by
up to 58 and 12. The paint document differs at its edges, which its framing puts
between pixels, inside its radial and diamond gradients, and at the centre of
its angular one. The cause inside the gradients was not looked for.

**`-load-entry <n>`, with `-renderer`, reads one load.** The player draws the
empty floor for three seconds, shows entry `n` once from `Update`, and writes
the time from the request to `cpuTimePresentCalled` of that frame, the parts of
it that it can time, and the bytes of the textures, buffers and font atlases
that the renderer made. An argument that it cannot obey fails the run. Unity
reports no size for a Canvas's buffers, so that field reads `uncounted`.
`measure/android/unity-load-memory.sh` runs the session on the phone.

Read on the Pixel 5 on 2026-12-30, as means of five launches:

| Scene        | Load, painter | Load, Canvas | Memory, painter | Memory, Canvas |
| ------------ | ------------: | -----------: | --------------: | -------------: |
| `surfaces`   |      368.1 ms |     415.6 ms |       213.7 MiB |      230.2 MiB |
| `typography` |      216.3 ms |     325.9 ms |       208.9 MiB |      217.6 MiB |
| `layout`     |      203.2 ms |     159.8 ms |       202.4 MiB |      196.9 MiB |

Memory is the process's proportional set size. The load times of `surfaces` are
not separable: the painter was the faster by 47.5 ms on average, but that
difference ranged over 66.0 ms in the five rounds. The painter is slower and
larger on `layout`, which has no text; the cause was not looked for. The scenes
are small, and a product's screens hold more distinct shapes, each of which is a
texture of the Canvas, so these are not a forecast. The ranges, the parts and
the other limits are in [`android-toolchain.md`](android-toolchain.md), "Memory
and load time beside the Canvas (2026-12-30)".

**What the Canvas still does not draw**: a fill stacked over the first
(`PaintEntry.ExtraFills`), which no entry has and issue #1464 holds, and the
text of a committed document, because the producer answers no string for one.
The text document shows its boxes without its glyphs, so `compare` leaves it
out.

## The `.meta` files, and how they were made

R-E2 requires a committed `.meta` beside every path Unity imports, because a
Git-URL package lands in `Library/PackageCache` immutable, where Unity ignores
an asset with no `.meta` rather than generating one. The package ships one per
imported path; `the_unity_package_meta_files_are_all_or_nothing` counts them so
this record does not have to.

**They were generated by an editor**, on `6000.3.22f1`, by importing the package
into a throwaway project as a `file:` dependency — a local package is mutable,
so Unity writes the `.meta` beside each asset. Hand-writing them would have
meant guessing an importer class per extension, and the guid is the load-bearing
part: it is what an asset reference resolves through, and nothing can mint one
later inside an immutable package.

**A script's `.meta` is two lines, and that is canonical rather than a truncated
write.** Unity emits `fileFormatVersion` and `guid` with no `MonoImporter` block
for a script in a package; two independent batchmode passes produced
byte-identical files, and 1119 of the 4805 `*.cs.meta` files in the editor's own
`BuiltInPackages` carry exactly those two keys and nothing else.

## Known gaps, named

- **Draw order is document order on the ordered path and the sorting keys' rank
  on the BatchRendererGroup path; only the first is pinned by a gate.** A
  document is drawn back to front, so order is the property that decides the
  picture. The overlay class and text draw their runs in document order, and
  `just unity-render`'s order phase pins that composite ("Two draw paths"
  above). A lit painter's nodes draw in the keys' rank, measured on one graphics
  API while the overlay class still took that path (issue #1402, 2026-09-05,
  Metal), and no gate draws a lit document whose order decides the composite.
  `docs/decisions/brg-draw-command-order-is-not-guaranteed.md` D1 carries that
  claim, `docs/technotes/batch-renderer-group.md` §5b the four arms.

  `unity/render-gate`'s stronger per-instance assertion excludes a node's centre
  when a HIGHER-indexed instance's quad reaches it, which is sound exactly under
  that order; the same run's order phase measures the order on its own fixture,
  so the assumption is checked in the run that makes it rather than assumed.
  What is not measured is the same order on GLES and Vulkan, where no player
  build has drawn the order fixture.
- **The corner silhouette is checked by nothing.** `unity/render-gate` probes a
  point inside a node's box and outside its rounded corner, and skips any probe
  another instance's quad can reach — because a document is drawn back to front
  and a parent frame's fill sits under every child, so "outside this node's
  corner" is not "background". On `v03-paint.dsb` no probe survives that test,
  so the run says so and asserts nothing. A fixture with one isolated rounded
  node would change it; issue #828's suite is where that belongs.
- **No frustum culling.** `OnPerformCulling` reads one field of its
  `BatchCullingContext` — `localToWorldMatrix.GetColumn(3)`, the view's
  position, which issue #1389's sorting keys are built from, so the command
  stream is camera-dependent — and uses none of the culling planes. Not
  `lodParameters.cameraPosition`, which the painter's own comment rejects by
  name and which appears nowhere in it. It emits every instance on its path for
  every camera, and the ordered pass draws every run for every camera it is
  enqueued on. For a full-screen overlay that is the right answer and costs
  nothing; for a document placed in a 3D scene it is work per camera
  proportional to the whole document.
- **R-T4's dirty-range upload is implemented, and this is what the full repack
  cost before it.** Issue #1306 is what carried the gap; story #1446 answered
  it. Since that story a commit that keeps every rect's instance count rewrites
  only the rows its dirty rects name and uploads them as coalesced ranges; any
  other commit is packed and uploaded whole. `FramePacker.Spans` records where
  each rect's rows sit, `LastPackWasPartial` says which path a pack took,
  `DirtyRanges` is what the painter uploads, and `BrgPainter.LastUpload` reports
  the transfer that actually happened — derived from the words that reached
  `GraphicsBuffer.SetData` rather than hand-set. **The heap tables are still
  rebuilt and uploaded whole on every commit**, and deliberately: a changed
  paint earns a new interned row rather than rewriting one, and the solids sit
  before the gradients in the one heap array, so a new solid moves
  `GradientBase` and every gradient row behind it — there is no stable heap slot
  to rewrite. `dashscene-gpu` writes the paint heap in full every frame for the
  same reason. Since story #1445 `BrgPainter.Upload` also skips a table's
  `SetData` where its live floats and its live length both match the last
  upload, so a draw that did not move a table sends none of it.

  **What the whole path costs, which is what every commit cost before.** For the
  document `just unity-render` draws, `goldens/dsb/v03-paint.dsb`, every commit
  walks all fourteen of its rect entries and sends one instance batch. **On the
  `RawBuffer` rung** — the only rung any device has ever reported here — that
  batch is the 64-slot floor `InstancesPerBatch` chooses: the shared head plus
  sixty-four eighty-byte slots, 112 + 5120 = **5232 bytes**, of which 112 + 16 ×
  80 = **1392** carried the sixteen instances the frame's draw commands read
  until story #1450. Since that story each rect is drawn once per occlusion
  piece and the document packs to 42 instances (`just unity-render`'s
  "instances:" line), so 112 + 42 × 80 = **3472** of the same 5232 bytes carry
  them; 42 still fits the 64-slot floor. Before #1446 all of it was uploaded on
  a commit whose dirty set was empty as much as on any other. The
  `ConstantBuffer` rung sizes its batch from the device's own window instead, so
  the same document costs more there: a 16 KB window with 256-byte alignment
  fits `(16384 - 112) / 80` = 203 slots, and `BatchStrideBytes` rounds
  `112 + 203 x 80` = 16352 **up** to the alignment — so the stride the buffer is
  sized from, and a whole upload sends, is **16384 bytes**. That arithmetic has
  run on no device, which is why the figure to quote is the `RawBuffer` one.
  Since story #1448 these figures hold for the gate's two cutout steps alone:
  its overlay steps draw on the ordered path, and the gate reports that path's
  whole upload of the same document as one call of 42 rows and 840 words, which
  is 3360 bytes.

  **The fourteen is two tests, not one.**
  `crates/dashc/tests/figma_lowering.rs`'s
  `the_fixture_compiles_loads_and_renders` asserts fourteen rects over the scene
  compiled from `corpus/figma-fixtures/v03-paint.json`, and
  `the_fixture_emits_the_golden_dsb` in the same file asserts that compiling
  that fixture reproduces `goldens/dsb/v03-paint.dsb` byte for byte. Neither
  alone says the file the painter loads holds fourteen rects.

  **What the ranged path costs on a device is measured, and it depends on the
  document's size.** On the showcase's `typography` scene — 381 instances, a
  512-slot batch, a 41072-byte whole upload — it HALVES the `draw` term, 0.14 to
  0.15 ms against 0.26 to 0.29. On `surfaces` (56 instances) and `layout` (16
  to 29) it is at or about 0.01 ms ABOVE the whole upload it replaces. Both
  replicate across three interleaved rounds. The mechanism is one trade: the
  buffer is stream-major, so a ranged upload is at least five `SetData` calls
  per dirty range where a whole upload is one call at any size — so the calls
  cost more than the bytes saved at 5232 bytes and far less at 41072. The
  crossing point is between 56 and 381 instances on this device.
  `docs/design/android-toolchain.md`'s "The dirty-range instance upload, and
  where it starts paying" carries the tables; issue #1483 carries narrowing the
  crossing point. R-T4 is met throughout — it bounds the transfer, which fell on
  every entry.

  **What no gate renders is a partial pack**, and that is issue #1482. This
  player loads one static document and never mutates it, so every frame
  `just unity-render` draws re-packs the same generation and the partial path
  cannot be reached there. What covers it instead: `unity/package-gate`'s
  `dirty_range_upload` scans the painter's branch structure and holds its byte
  constants to `StreamLayout`'s word constants; `unity/ffi-check` executes the
  span, coalescing, layout and decision arithmetic and drives the demo producer
  through two consecutive commits, asserting that the partial pack's arrays
  equal a full pack of the same commit row by row and that every row that moved
  lies inside a dirty range; and the showcase on a device runs it end to end
  while a scene ANIMATES, which is evidence rather than a verdict.

  **Not during a scene change**, and the distinction matters to anyone reading
  this for how much informal coverage the ranged path already has: switching
  scenes calls `BuildDemoScene`, which raises `DocumentReplacedFlag` and takes
  the whole path by construction. What reaches the ranged path is the pulse loop
  inside one scene.
- **Five code paths have never been exercised by any gate or any device**, and
  they are worth naming as a class rather than one at a time. Three of them are
  `AddBatches`'s rung split, added by issue #1389: the `window` local and both
  `AddBatch` window arguments have a `ConstantBuffer` arm no measured adapter
  reaches, Their `RawBuffer` arms DO run on every measured adapter; what no
  adapter reaches there is a non-zero `b`, because `InstancesPerBatch` doubles
  until one batch covers the document. The other two are the `ConstantBuffer`
  rung (**two** adapters now report `RawBuffer` — Metal on an Apple M3, and
  Vulkan on an Adreno 620 measured 2026-08-28 — so the `ConstantBuffer`
  **branch** of `InstancesPerBatch` and `BatchStrideBytes` has still never run.
  Both methods run on every capacity change and take an early return when the
  rung is not `ConstantBuffer`; it is the windowed arithmetic behind that return
  which is unexercised. A second agreeing adapter lowers the chance of reaching
  it rather than raising it) and the opaque material's alpha handling. A defect
  in either looks like a plausible picture rather than a failure — the
  window-size clamp in `BatchStrideBytes` was one, found by reading rather than
  by running. **The cutout material's `clip()` threshold was another and is now
  measured**: `just unity-render` draws that class at 0.5 and at 2 — the second
  above any coverage a fragment can have — and got 13 of 13 sampled node centres
  inked at the first and none at the second, with 601144 of 786432 pixels
  differing. A `_DsCutoff` that did not reach the fragment stage would have
  drawn the same picture twice, whatever the stage read instead, so **it
  resolves**, on Metal, and issue #1307 is answered. GLES 3.2 and Vulkan are
  untested.
- **The painter draws, and what checks it is `unity/render-gate`.** Measured on
  `6000.3.22f1`, macOS/Metal, Apple M3, 2026-08-23, in a player built from this
  package: `goldens/dsb/v03-paint.dsb` packs to 16 instances on rung
  `RawBuffer`, and all 13 of them whose box centre the gate may assert on carry
  ink. **Two numbers, because two thresholds govern them.** The smallest
  distance any of the 13 kept from the frame's own clear colour was 0.514, on a
  scale where that threshold is 0.016; **5 of the 13** also cleared the stronger
  per-instance question, and the smallest amount by which one of those was
  nearer its own instance's colour than the clear colour was 0.599, where the
  threshold is zero. The other 8 are excluded by the paint rule or the
  later-quad rule — the class rule excludes nothing on an `UnlitOverlay` frame,
  which is the whole reason this is the frame the stronger form is asked on —
  and the run prints the split so that a change which quietly emptied that set
  would not read as an identical report. The three instances not asserted on at
  all are strokes, which ink a band around a box and not its middle. The one
  rect carrying an image fill is refused and reported, which is P4.

  **The corner probes were vacuous on this run**, and the gate says so rather
  than passing quietly: `0 of 0` reached the assertion, so the run states that
  it says nothing about whether corner radii are drawn round. Two guards can
  produce that zero — a radius outside the band a probe is meaningful in, and a
  point another instance's quad reaches — and the printed report does not
  distinguish them, so this run does not say which emptied it. That is the gap
  named below, measured rather than assumed.

  **What that is not** is an oracle. It says ink landed where the committed
  tables place a node, on one graphics API, over one document; whether the ink
  is the right colour is issue #828's portable conformance suite, except at the
  points of three strokes and four gradients, which are held to the colour of
  the document's tables since story #1504. And a screenshot is still not the
  substitute story #1122's text warns about — what makes this a check rather
  than a screenshot is that its predicate is evaluated on a frame the painter
  deliberately did not draw first, and the run fails if that frame passes.
- **Six paint constructs are not drawn, each by name.** Shadows, layer blurs,
  backdrop blurs, image fills, baked vector nodes and render-target groups.
  `PackDiagnostic` names each, the painter reports the set when it changes, and
  P4 is what makes reporting mandatory rather than optional. **Backdrop blur is
  the one that is not merely unbuilt**: it reads what the painter itself
  composited, and a Unity host's target also holds the engine's own scene, so
  frosted glass over Unity 3D is a host material effect outside boundary B
  whatever this painter does.
- **The SDF library's arithmetic is checked in this language on one backend, in
  an editor.** `just unity-conformance` evaluates every probe of
  `conformance/layer2-probes.json` through the generated `Sdf.hlsl` as a compute
  shader and compares against the recorded expectations — issue #1312, and it is
  what makes R-T5's single-sourcing a measured property here rather than a byte
  comparison over a generated file. What it has run on is Metal, on the
  developer's machine; neither GLES 3.2 nor Vulkan has evaluated a probe, no
  player build has, and no CI job runs the gate because it needs an editor.
  Issue #1314 carries all three. Two narrower gaps sit beside it: nothing holds
  the harness's own pinned probe counts against the table (issue #1323), and
  layer 2's properties are not ported alongside its table (issue #1324).
- **Glyphs from two atlases are drawn and probed by a gate since issue #1402 —
  `just unity-render`'s order phase, on the developer's Metal — and the half CI
  checks is still the half with no Unity type in it.** Issue #1389 drew glyphs
  from three atlases by hand on 2026-08-31; R-E22 is met by the gate. Story
  #1123 landed the seam: the atlas crosses, the packer turns runs into
  instances, and `unity/ffi-check` executes the geometry, the run heap and the
  atlas lookup on any pull request whose diff is not documentation-only. The
  material, the texture and the draws are `Runtime/Engine/`, which only a Unity
  editor compiles and only a player runs. So no CI job runs the sampling, the
  linear texture or each run's choice of atlas material, and `just unity-render`
  is the one check of them.
- **The `px_range` formula has two copies and nothing compares them.**
  `dashscene-gpu`'s `gpu_glyph_run` computes
  `distance_range_px * size / px_per_em` in Rust and `TextAtlas.PixelRange`
  computes it in C#. The same shape the heap row widths had before
  `unity/package-gate` held those together; issue #828's portable conformance
  suite is where the comparison belongs.
- **The C ABI has no `samples` channel.** `dashpaint::Painter::samples` is how a
  painter declares which image formats it can be handed, and the default —
  `format.is_encoded()` — is what makes a silent painter pay a decode. A Unity
  host sits behind `ds_runtime_acquire_frame` rather than behind the Rust trait,
  so it cannot declare anything: `crates/dashscene-ffi` holds a `GpuPainter` and
  that painter's declaration is the one in force. It costs nothing today because
  this painter uploads no image FILL at all — story #1123's atlas is a sheet the
  host decodes itself with `ImageConversion.LoadImage`, which asks the library
  nothing about formats — and it is the first thing an image-fill story meets.
  Issue #1292 carries it.
- **Every forwarder is driven against a library that does not export it**, and
  watched reporting its own symbol — so one that rethrows untranslated, or
  catches and swallows, fails whichever entry point it belongs to, including the
  five no managed code calls. `ds_abi_version`'s is the one whose absence is
  handed back rather than translated, because translating needs a version read
  from the library and it IS the read; that hand-back is driven too, and it is
  asserted to name the symbol that failed rather than the version read. Which
  library stages which absence is `unity/ffi-check/older-library.c`. Measured on
  pull request #1319: before this drive existed, a bare rethrow in
  `ds_runtime_draw`'s forwarder, a swallow in `ds_runtime_attach_surface`'s and
  an import called outside its own `try` in `ds_runtime_resize`'s each left the
  gate green, and each turns it red now.
- **The translation is verified on Mono and CoreCLR, and not on IL2CPP, which is
  what ships.** `unity/ffi-check` runs under the .NET SDK. `just unity-editor`
  calls into the shipped library since 2026-08-29 and observes Mono raising
  `EntryPointNotFoundException` — the paragraphs below carry that reading — so
  what is left is the AOT backend. **`just unity-render` is the one that now
  could**: since story #1334 its player loads the shipped library, so a Unity
  runtime reaches the C ABI for the first time. **Which runtime is not
  recorded** — that project sets no scripting backend, and issue #1360 is what
  makes it set one and report it, and R-E7's IL2CPP requirement is stated for
  Android while this gate builds a macOS standalone player. So the gap is
  narrower than it was and is not closed, and naming the backend needs a reading
  nobody has taken. If IL2CPP raises a different type, or resolves at load
  rather than at the first call, every forwarder's catch is dead code on the
  target that ships. It cannot be closed while the package ships no native
  library for a platform a player runs on. **Story #1334 met that condition** on
  2026-08-24, so issue #1322 became reachable rather than blocked: a player can
  load a shipped library. Mono has since answered its half; IL2CPP has not.

  **An IL2CPP player reached the C ABI on a device on 2026-08-28**, through
  `just unity-android` (story #1367). That recipe sets the scripting backend
  explicitly and reports it, so "which runtime is not recorded" is answered
  **for this recipe**: IL2CPP, because R-E7 requires it and because Unity ships
  no arm64 Mono runtime. On a Pixel 5 the shipped `libdashscene_ffi.so` loaded
  and the runtime constructed, so a **present** library resolves under IL2CPP.

  **That is a gated claim rather than an observation**, and it took two review
  rounds to become one. The recipe's first verdict was the read line alone —
  which the probe emits _before_ constructing the runtime — so a library that
  failed to load gave a green run. Requiring the **absence** of the error line
  was the second version, and it was still fail-open: a native abort inside
  `ds_runtime_new` raises no managed exception, so no error line is written at
  all. The verdict is now three **positive** markers — the read, the runtime
  line and `DONE` — plus a refusal when the process reported `api=Null`, which
  is R-E14's premise rather than a decoration.

  **What it catches is a missing library or an ABI-version mismatch**, not
  staleness in general. `DashsceneRuntime`'s constructor runs `ds_abi_version`
  and `ds_runtime_new` only; R-E17's per-array `DsSlice::stride` comparison —
  which `unity/README.md` names as what catches a stale library of the right
  architecture — runs in `AcquireFrame`, and this probe acquires no frame. A
  library rebuilt from another commit with an unchanged `DS_ABI_VERSION` still
  constructs. The **painter** line stays non-fatal, because rung 3 and a
  stripped shader are answers this probe reports rather than failures of it.

  **The APK's own contents are asserted too**:
  `lib/arm64-v8a/libdashscene_ffi.so` present, and no other ABI directory. That
  is R-E8 read off the artifact rather than off a value the build script
  assigned itself, and it is the Android half of what
  `AssertLibraryReachedThePlayer` does for macOS — where the importer reported a
  plugin compatible, the build produced no errors, and Unity copied nothing.

  **That run does not change the claim above**, and the distinction is the whole
  of issue #1322: nothing has yet removed a symbol from a library an IL2CPP
  player loads. What was shown is that a present symbol resolves, which is not
  what the forwarders' catches are written for. `just unity-render` still builds
  a macOS standalone player, so its backend remains unrecorded and issue #1360
  stands for it.

  **Mono answers its half, measured on 2026-08-29.** `just unity-editor` makes
  two `[DllImport("dashscene_ffi")]` calls of its own against the library the
  package ships: `ds_abi_version`, which returned `2`, and one naming
  `ds_no_library_exports_this_symbol`, which raised
  `EntryPointNotFoundException`. The editor is a Mono runtime, and the check
  REFUSES a runtime these records do not name rather than assuming one — so
  Unity's move to CoreCLR cannot leave this paragraph false and the gate green.
  So the behaviour every forwarder in `Native.cs` catches is now observed on a
  runtime Unity ships, and not on CoreCLR alone.

  **The positive control is what makes that a statement about the symbol.** A
  library that did not load raises `DllNotFoundException`, and a check that only
  caught `EntryPointNotFoundException` would report the same pass whether the
  library was there or not. Mutated by pointing the second import at
  `ds_abi_version`: the gate reported that the call RETURNED and exited 1.

  **It does not exercise the package's own forwarders**, because `Native` is
  internal to the package assembly and the two imports are declared in the gate.
  What was unmeasured was the runtime, not the `catch`; `unity/ffi-check`
  executes the translation itself on every pull request.

  **IL2CPP is what is left, and it is the backend that ships.** It AOT-compiles
  each P/Invoke through a generated resolver, so it may resolve at build or at
  load rather than at the first call — and an editor is Mono whatever its player
  is. Two routes reach it. `just unity-android` builds an IL2CPP player and
  needs an attached device. A macOS standalone player built with
  `ScriptingImplementation.IL2CPP` needs none, and **Mac Build Support (IL2CPP)
  is present**: `mac-il2cpp` is selected in the editor's `modules.json` and
  `Unity.app/Contents/PlaybackEngines/MacStandaloneSupport/Variations/` carries
  the `il2cpp` player variations. An earlier version of this paragraph said that
  module was absent; it was read from `Editor/<version>/PlaybackEngines/`, which
  holds the Android and Linux players and never holds macOS support. So the
  cheapest route to closing issue #1322 is open, and it is a player build rather
  than a prerequisite.
- **The editor-side gate sources are compiled by nothing that runs on a pull
  request** — issue #1350. **Eight C# files, 5,743 lines at `0e818315`**, under
  `unity/android-probe/`, `unity/demo/`, `unity/editor-compat/`,
  `unity/hlsl-conformance/` and `unity/render-gate/`. The issue names two of
  them and its own correction names three.

  **Two populations, and the difference is that issue's own scope.** #1350 says
  in terms that it is "not issue #1331", which is about files that ship to a
  customer; these eight ship to nobody and are gate code. Widening the criterion
  to "every `.cs` under `unity/` no `.csproj` compiles" adds five more — the
  package's `Runtime/Engine/` and its `Samples~/`, 3,327 lines — for a union of
  thirteen files and 9,070 lines, and those five are #1331's. Both counts are
  derived with `git show 0e818315:<path> | wc -l`; a first version of this
  paragraph published a ten-file middle set that belonged to neither, with one
  row's line count taken from the working tree rather than from `0e818315`. They
  compile only inside the throwaway projects `just unity-editor`,
  `just unity-render`, `just unity-conformance`, `just unity-demo` and
  `just unity-android` build, so a file that stops compiling is found by a
  developer minutes or tens of minutes into an editor run rather than on the
  pull request that broke it.

  **One of the three shapes is refused**, by the owner's ruling of 2026-09-05:
  no Roslyn as a library, parsed on a pull request.
  [`../decisions/a-second-c-sharp-compiler-is-not-a-gate.md`](../decisions/a-second-c-sharp-compiler-is-not-a-gate.md)
  carries it and the measurement behind it — Unity bundles a Roslyn four
  language versions behind the one a `PackageReference` resolves, so the gate
  would accept syntax the editor rejects. It rules nothing about NuGet in
  general and nothing about the other two shapes.

  **What that leaves is not a path to this gap's own criterion.** The
  requirement is a job on every pull request; shape 1 needs an installed editor
  and shape 2, a vendored facade, is the only remaining candidate that could run
  on one — unruled, and the size the paragraph below measures. Issue #1316's
  factoring would give a job compiling these files inside a real Unity project,
  with the right compiler and therefore binding errors too, and it runs locally
  rather than on a pull request. Better than nothing; not the criterion.

  **Three measurements narrowed the choice, and none of them closed it.**
  Referencing an editor's own managed assemblies makes CI depend on an installed
  editor, which
  [`../decisions/the-native-library-ships-inside-the-unity-package.md`](../decisions/the-native-library-ships-inside-the-unity-package.md)
  D4 rules out, and those assemblies are Unity's to license rather than this
  repository's to vendor. A formatter is not a syntax gate:
  `dotnet format whitespace --verify-no-changes` runs over these files with no
  reference assemblies at all and reports formatting drift, and it exits **0**
  over a copy of `DashsceneAndroidProbe.cs` carrying `error CS1026: ) expected`
  — so the cheap form of a Roslyn pass would need Roslyn as a library, which the
  ruling above refuses. And a vendored facade is not a small one: these files
  reach `UnityEngine`, `UnityEditor`, `UnityEditor.Build`,
  `UnityEditor.Build.Reporting`, `UnityEditor.SceneManagement`,
  `UnityEngine.Rendering`, URP's `UnityEngine.Rendering.Universal` — which lives
  in a package assembly rather than in the editor install — and the package's
  own `Runtime/Engine/` types. With no references the compiler stops after about
  a hundred errors, so that surface cannot even be enumerated in one pass.

- **The tag comes after the release merges.** Story #1334 landed the library on
  2026-08-24: the package ships macOS arm64 and Android arm64 under
  `Runtime/Plugins/`, each with a committed `.meta`, and **R-E21 is met**.
  **R-E18 is met** since `v0.2.0` was pushed on 2027-01-01, the name composed
  from `package.json`'s `0.2.0`.
  [`07-embedding-and-distribution.md`](../specification/07-embedding-and-distribution.md)
  says what R-E3 still lacks.

  **The committed binaries measured 3,118,792 and 6,541,424 bytes**, which is
  9,660,216 together against D4's estimate of 9,598,896 — 0.64 % over it, not
  under. Two rows ship because two have a consumer; the Windows and Linux editor
  rows have none, and committing them would spend a public repository's
  permanent history on nothing.

  **A committed binary can go stale, and nothing here catches that.** It is
  refreshed by `just unity-plugins` and the defences are the ones already named
  in this document: `ds_abi_version`'s handshake, and `DsSlice::stride` read per
  array at run time.
- **The two mapped loaders still pass `(null, 0)` for their cascade.** Story
  #1123 wrapped `ds_runtime_load_document_with_text`, so the byte-taking path
  can load a document with fonts and sheets — and it is driven against a library
  that lacks it, like the other five. The mapped pair cannot take a cascade at
  all, which is the path a shipped document takes: a host that wants both a
  bounded load and text has neither call.
- **`ReleaseLease` clearing its managed handle only after the library has
  released is pinned by nothing**, and `Dispose` is pinned for both of its
  failing frees. Both need `ds_runtime_release_frame` or `ds_runtime_free` to
  fail with a live handle, which the older libraries now supply: one where the
  free never reaches the library, one where it answers a refusal while the
  channel describing it cannot bind, and one where the lease release answers a
  failure and the free that follows succeeds. What stays out of reach is
  `ReleaseLease`'s ordering itself and `DsStatus.WrongThread`, which IS
  reachable by disposing from a second thread — so a check can be written and
  has not been. An earlier draft of this bullet said it could not, which was
  wrong. Mutating the release ordering back leaves the gate green, measured
  rather than assumed. Issue #1289 carries the threaded harness it needs.
- **No CI job compiles `Samples~/`, and three developer gates do** —
  `just unity-editor`, whose purpose it is, and `just unity-demo` and
  `just unity-demo-android`, which compile the Showcase sample while building
  their players. Not because of the `~`, which only hides it from Unity's
  importer: `package-compat` and `ffi-check` glob `Runtime/**/*.cs`, so anything
  outside `Runtime/` is out of scope wherever it sits, and no CI job runs an
  editor. That is why `CommitPacer` sits in `Runtime/` rather than in the
  sample: the pacing arithmetic carries a numeric claim, so it lives where a
  gate can reach it. A numeric claim in a sample stays there with a scan over
  it: `DashsceneFrameCost.TimingSample`, held equal to the other hosts' sample
  size by `frame_cost_instrument.rs`, and the frame-rate target of
  `Samples~/Showcase/DashsceneFramePacing.cs` (issue #1408), the sample's own
  policy, held by `frame_pacing.rs`. Story #1124's Android resolver briefly
  carried one too, and moved to `Runtime/Engine/` once the two-halves ruling
  gave engine-referencing code a gate.

  **The sample stopped being claim-free at issue #1298**, which put the
  painter's construction, the `Draw`-then-`MarkDrawn` ordering inside the
  lease's `using`, and the dispose order into it. Until then a syntax error in
  the file would have survived every gate this repository has — measured. So
  `just unity-editor` now copies it into its throwaway project's `Assets/` and
  asserts it compiled. That is a compile and nothing more: the ordering it
  carries is still pinned by nothing, because the render gate drives its own
  component rather than this one.
- **The thread-affinity question is narrowed, not closed.** Story #1125 measured
  `OnPerformCulling` on the main thread under `6000.3.22f1` with URP on macOS
  and Metal, so a host can bracket its job dispatch — but the target is Android,
  where no reading has been taken. Issue #1267 question 2, whether
  `DS_WRONG_THREAD` should distinguish a dead thread from a foreign one, was
  **ruled by the owner on 2026-08-23**: it stands for both, and the header says
  it does not report which
  (`docs/decisions/ds-wrong-thread-stands-for-a-dead-thread-too.md`). What
  remains open is the Android reading, not that question.

  **Issue #1346 did not take the Android reading either, and the reason is
  mechanical.** The only place the callback's own thread can be observed is
  inside `OnPerformCulling`, which is in `Runtime/Engine/BrgPainter.cs` — a file
  another lane held for the whole of that work. A probe `BatchRendererGroup`
  registering no batch is not a substitute: Unity is not obliged to call the
  callback of a group with nothing to cull, so an absent reading would be
  indistinguishable from a reading of "not the main thread". One line beside the
  `Malloc` calls there is what it costs, and it is put to the owner on #1346.
- **A `StreamingAssets` file is not a file on Android, and the sample met that
  on a device.** Measured on a Pixel 5 on 2026-08-29 (issue #1346's run):
  `Application.streamingAssetsPath` is
  `jar:file:///data/app/<pkg>/base.apk!/assets`, so `File.Exists` answered false
  for a manifest that was present, the sample reported it missing, `Awake` ended
  — and the showcase SCENES, which need no manifest at all, never loaded either.
  The manifest read now goes through `StreamingAssetDocument.Resolve`, which
  asks the APK's own `AssetManager` where the entry is.

  **The cascade reads now go through the same resolver** (issue #1469):
  `Samples~/Showcase/StreamingAssetText.cs`'s `ReadBytes` resolves the font,
  sheet and metrics through `StreamingAssetDocument.Resolve`, reading them into
  an owned buffer rather than mapping them — `LoadDocumentWithText` still takes
  owned bytes, so a cascade cannot itself be mapped. `just unity-demo-android`
  still stages the three mapped documents and not the text one, because issue
  #1332 is a separate gap: the two mapped loaders take no cascade parameter at
  all, so a host cannot have both a bounded load and text through them, and that
  overload is still unwritten.
