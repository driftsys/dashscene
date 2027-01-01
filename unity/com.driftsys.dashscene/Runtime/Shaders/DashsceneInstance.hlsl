// The BRG painter's shading, shared by its three material classes and by the
// text shader beside them.
//
// **The arithmetic is not here.** Every signed-distance, coverage and gradient
// function this file calls comes from `Sdf.hlsl`, which is generated from
// `crates/dashscene-gpu/src/shaders/sdf.wgsl` by the compiler wgpu already runs
// that file through — `docs/specification/03-target-hardware-rules.md` R-T5.
// What is here is the composition: which row an instance names, in what order
// coverage multiplies, and how a clip combines. Adding a function that computes
// a distance or a coverage ramp *here* is the thing R-T5 forbids; add it to the
// WGSL and regenerate.
//
// **There are two compositions, one per draw path** (story #1504). On the
// ordered path, `DASHSCENE_PROCEDURAL`, `DsVertex` calls the per-corner parts
// of `Sdf.hlsl` and `DsShadeOrdered` the per-pixel parts. On the
// BatchRendererGroup path `DsShade` calls the whole functions for every pixel.
//
// **The heap layout mirrors the lean painter's, word for word.** A gradient row
// is twelve `float4`s in the order `paint.wgsl`'s `gradient_colour` reads them,
// a clip box is two, a stroke is two. That is not a coincidence to be tidied
// away later: it is what gives two painters written in different languages a
// chance of drawing the same picture, and it is what issue #828's portable
// conformance suite will be stated over.
//
// Four shaders include this file, each defining exactly one of
// `DASHSCENE_CLASS_UNLIT_OVERLAY`, `DASHSCENE_CLASS_LIT_OPAQUE`,
// `DASHSCENE_CLASS_LIT_CUTOUT` or `DASHSCENE_CLASS_TEXT` before it. The first
// three are `docs/decisions/unity-painter-uses-brg.md` D1's material classes;
// the fourth is **not** a class — MSDF coverage is partial coverage by
// construction, so a glyph cannot be drawn by the non-blending opaque class at
// all, and text is always blended whichever class the NODES take.

#ifndef DASHSCENE_INSTANCE_INCLUDED
#define DASHSCENE_INSTANCE_INCLUDED

// URP's `Core.hlsl` is the only include a BatchRendererGroup pass needs, and
// that is checked rather than assumed: it reaches `Input.hlsl`, which reaches
// `UniversalDOTSInstancing.hlsl` — the file that declares
// `BuiltinPropertyMetadata` and so `unity_ObjectToWorld` as an instanced
// property. URP's own `Hidden/Universal Render Pipeline/BRGPicking` includes
// exactly this and nothing else.
//
// **A draft of this file also included
// `…/universal/ShaderLibrary/UnityInstancing.hlsl`, which does not exist** —
// that file is in `com.unity.render-pipelines.core`. Every variant failed to
// compile, and the editor gate reported all three shaders clean anyway, because
// an import compiles variants lazily and never built the one a
// BatchRendererGroup draws with. `just unity-editor` compiles
// `DOTS_INSTANCING_ON` explicitly for exactly that reason.
#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
#include "Sdf.hlsl"

// 1 on the ordered path and 0 on the BatchRendererGroup path.
//
// Test this, and not the keyword, around code that holds a conditional of its
// own: `unity/package-gate` reads an `#ifdef DASHSCENE_PROCEDURAL` block up to
// its first `#else` or `#endif`.
#ifdef DASHSCENE_PROCEDURAL
#define DS_ORDERED 1
#else
#define DS_ORDERED 0
#endif

// Exactly one class, and the shader that includes this says which. A file
// reached with none defined would compile — silently, as an overlay — which is
// the failure mode `#error` exists for.
#if !defined(DASHSCENE_CLASS_UNLIT_OVERLAY) && !defined(DASHSCENE_CLASS_LIT_OPAQUE) && !defined(DASHSCENE_CLASS_LIT_CUTOUT) && !defined(DASHSCENE_CLASS_TEXT)
#error "define one of DASHSCENE_CLASS_UNLIT_OVERLAY, DASHSCENE_CLASS_LIT_OPAQUE, DASHSCENE_CLASS_LIT_CUTOUT or DASHSCENE_CLASS_TEXT before including DashsceneInstance.hlsl"
#endif
// **Two is as wrong as none**, and a first version guarded only the second: a
// shader defining two compiled, and `unity/package-gate` then read whichever
// appeared first, so a shader could declare the right class and the wrong one
// together and pass.
#if defined(DASHSCENE_CLASS_UNLIT_OVERLAY) && (defined(DASHSCENE_CLASS_LIT_OPAQUE) || defined(DASHSCENE_CLASS_LIT_CUTOUT) || defined(DASHSCENE_CLASS_TEXT))
#error "exactly one DASHSCENE_CLASS_* may be defined"
#endif
#if defined(DASHSCENE_CLASS_LIT_OPAQUE) && (defined(DASHSCENE_CLASS_LIT_CUTOUT) || defined(DASHSCENE_CLASS_TEXT))
#error "exactly one DASHSCENE_CLASS_* may be defined"
#endif
#if defined(DASHSCENE_CLASS_LIT_CUTOUT) && defined(DASHSCENE_CLASS_TEXT)
#error "exactly one DASHSCENE_CLASS_* may be defined"
#endif

// What one instance draws. The same partition `paint.wgsl` uses, renumbered to
// the four this painter emits — a kind it does not emit is not declared here,
// so an instance carrying one would take the fall-through below rather than
// matching a constant that means something else.
//
// The four `paint.wgsl` kinds this painter does not emit — the two shadow
// passes, the backdrop and the image fill — are refused on the C# side
// with a named diagnostic per node, which is P4. They are absent here because
// nothing can reach them.
#define DS_KIND_FILL_SOLID    0u
#define DS_KIND_FILL_GRADIENT 1u
#define DS_KIND_STROKE        2u
// One glyph of one run. Only the text class emits or shades it: MSDF coverage
// is partial coverage by construction, so a glyph cannot be drawn by the
// non-blending opaque class at all, and text is therefore always drawn through
// `Dashscene/Text` whichever class the painter draws its NODES with.
#define DS_KIND_TEXT          3u

// 1 where the stroke arms are compiled: for a document that strokes, and in the
// ordered path's program for strokes, whose instances are all strokes whatever
// `DS_HAS_STROKES` says. `DsShade`'s own arm tests `DS_HAS_STROKES`, because
// that program is not on its path.
#if DS_HAS_STROKES || (DS_ORDERED && DS_ONLY_STROKE)
#define DS_DRAWS_STROKES 1
#else
#define DS_DRAWS_STROKES 0
#endif

// 1 in the ordered path's program for strokes. It draws 24 vertices per instance, a
// ring round the empty middle of the stroke, where every other program draws the
// six of a quad. `DrawRouting.VerticesOf` gives a run the number for its program.
#if DS_ORDERED && DS_ONLY_STROKE
#define DS_DRAWS_A_RING 1
#else
#define DS_DRAWS_A_RING 0
#endif

// 1 in the ordered path's program for one gradient type. There is one for each of
// the four types, and `DsGradientT` evaluates that type's part alone.
//
// **The name does not start with `DS_ONLY_`**, because `unity/package-gate` takes
// each name with that prefix for a keyword that the shader must declare.
#if DS_ORDERED && (DS_ONLY_LINEAR || DS_ONLY_RADIAL || DS_ONLY_ANGULAR || DS_ONLY_DIAMOND)
#define DS_ONE_GRADIENT 1
#else
#define DS_ONE_GRADIENT 0
#endif

// 1 in the general program of the ordered path: the overlay class with no
// `DS_ONLY_*` keyword, which draws every kind of paint.
//
// **It alone tests for an edge width of zero or less**, in `DsScaledDistance`.
// `DrawRouting.CutRuns` gives every node of a frame whose edge width is below
// `DrawRouting.LeastEdgeWidth` to this program, so no program for one kind draws
// such a frame.
#if DS_ORDERED && defined(DASHSCENE_CLASS_UNLIT_OVERLAY) && !(DS_ONLY_SOLID || DS_ONLY_SQUARE || DS_ONE_GRADIENT || DS_ONLY_STROKE)
#define DS_GENERAL 1
#else
#define DS_GENERAL 0
#endif

// The clip code of the program: the code for one clip box, or the loop, or
// neither.
//
// **The general program takes the loop for one clip box too.** With
// `DS_HAS_STROKES` its vertex stage reads four storage buffers, and four is the
// most that Vulkan guarantees, so it cannot read the clip boxes as well.
// `BrgPainter` never draws with that program and `DS_ONE_CLIP_BOX`, but a player
// ships it, because R-E6 keeps every variant.
//
// No program with `DS_CLIP_BOX` draws a frame whose edge width is zero or less:
// `DrawRouting.CutRuns` gives every run of such a frame the loop or no clip code.
//
// `DS_ONE_CLIP_BOX` has no effect on the BatchRendererGroup path.
#if DS_ORDERED && DS_ONE_CLIP_BOX && !DS_GENERAL
#define DS_CLIP_BOX 1
#else
#define DS_CLIP_BOX 0
#endif
#if DS_HAS_CLIPS || (DS_ORDERED && DS_ONE_CLIP_BOX && !DS_CLIP_BOX)
#define DS_CLIP_LOOP 1
#else
#define DS_CLIP_LOOP 0
#endif

#define DS_GRADIENT_LINEAR  0u
#define DS_GRADIENT_RADIAL  1u
#define DS_GRADIENT_ANGULAR 2u
#define DS_GRADIENT_DIAMOND 3u

// `float4`s per row. Read by the C# packer through the constants in
// `Runtime/PaintHeap.cs`, which carry the same numbers and are what
// `unity/package-gate` holds these to.
#define DS_GRADIENT_WORDS 12u
#define DS_CLIP_WORDS      2u
#define DS_STROKE_WORDS    2u
#define DS_GLYPH_WORDS     2u

// The grow bits of `_DsShade.w` (story #1450): which edges of an occlusion
// piece's quad the vertex stage grows by the margin. `Runtime/PaintHeap.cs`'s
// `GrowLeft` .. `GrowBottom` and `dashscene-gpu`'s `Instance::GROW_*` carry the
// same four values, and `unity/package-gate` holds the three together.
// `DS_EXTENT_INDEX_SCALE` is what the word multiplies the extent row by.
#define DS_GROW_LEFT           1u
#define DS_GROW_TOP            2u
#define DS_GROW_RIGHT          4u
#define DS_GROW_BOTTOM         8u
#define DS_EXTENT_INDEX_SCALE 16u

// The paint heap: solid colours and gradient rows in one buffer, at the two
// bases `_DsGlobals` carries. One buffer rather than two because the lean
// painter uses one, and because a `StructuredBuffer` costs a `t` register
// whether or not it is full.
//
// `DsFixedRows` alone reads `_DsPaints`, `_DsStrokes` and `_DsGlyphs`.
StructuredBuffer<float4> _DsPaints;
StructuredBuffer<float4> _DsClipBoxes;
StructuredBuffer<float4> _DsStrokes;

// The occlusion pieces' quads, `(left, top, right, bottom)` in document space
// (story #1450). **Vertex only**: the vertex stage places a cut quad from its
// row, and the shading is against `_DsQuad` either way, so the fragment stage
// never reads this. Declared for every class, outside the instancing `#if`s,
// because every draw path places its quad in `DsVertex`. `paint.wgsl`'s
// `extents` is the same table in the lean painter.
StructuredBuffer<float4> _DsExtents;

// The baked gradient strip, and the sampler it is read through (story #1449).
// One row per gradient row of the paint heap, 256 texels wide, RGBA8 —
// `dashpaint::gradient_strip` bakes it, `ds_runtime_gradient_strip` hands the
// rows out, and `BrgPainter` uploads them into a `Texture2D`.
//
// **LINEAR, never sRGB.** A stop's components are sRGB-encoded and this project
// blends in that space, so the sampler must hand back the stored code points
// unconverted — exactly what the stop loop this replaced read out of the heap.
// `BrgPainter` constructs the texture with `linear: true` for that reason and
// `paint.wgsl` binds `Rgba8Unorm` for the same one.
//
// **Bilinear and clamped, and that is the whole mechanism.** Between two texel
// centres a filtered read is the linear interpolation the ramp is already made
// of, so this is not an approximation of the ramp along `t` but the same
// piecewise-linear function evaluated by the sampler instead of by a loop; the
// clamp at both ends is what makes the two ends the clamped colours, which is
// the ramp's own `TileMode::Clamp` rule.
//
// **Declared by every class, including text.** On the BatchRendererGroup path it
// costs the text class one `t` register for a texture no glyph fragment samples
// — a run's fill is a solid colour in `_DsGlyphs` and never a gradient — and it
// is declared there anyway because `BindHeapTo` is the one path every material
// goes through, and a material whose shader declares a sampler nothing bound
// reads an unbound one.
//
// **At full precision, which plain `TEXTURE2D` is not on GLES.** There it
// declares a `mediump` sampler, and the compiled GLES text then held a document
// coordinate in the `mediump` temporary that takes the sample. A model of that
// coordinate at 16 bits fits the wrong anti-aliased edges seen on the Pixel 5
// (Refs #1509). `just unity-editor` refuses any `mediump` value in the GLES
// fragment text of the two blended shaders. It cannot refuse one in the lit
// shaders, where URP's own lighting code has them.
TEXTURE2D_FLOAT(_DsGradientStrip);
SAMPLER(sampler_DsGradientStrip);

#ifdef DASHSCENE_CLASS_TEXT
// One row per glyph run: `(r, g, b, a)` then `(1/atlas width, 1/atlas height,
// px range, resolved)`. `Runtime/PaintHeap.cs` carries the other copy of the
// layout, and `unity/package-gate` holds the two together.
//
// **Declared for the text class alone**, so the three node classes compile
// exactly as they did: a `StructuredBuffer` costs a `t` register whether or not
// anything reads it, and none of them can reach `DS_KIND_TEXT`.
StructuredBuffer<float4> _DsGlyphs;

// The MSDF sheet this material's runs sample.
//
// **A texture cannot be bound any other way**, which is one of the reasons
// `PaintMaterialProperties` holds only per-material names. A
// document may name more than one sheet — one per face of the cascade — and a
// texture is a per-material binding, so the painter mints three text materials
// per atlas, one per clip state, and the draw of a run names the one for its
// sheet and its clip state.
//
// The texture is LINEAR and not sRGB: the three channels are distances, not
// colour. Bilinear, no mips. That is the painter's to set up, and
// `Runtime/Engine/AtlasTexture.cs` reads the format back rather than assuming
// it. At full precision for the reason `_DsGradientStrip` states.
TEXTURE2D_FLOAT(_DsAtlas);
SAMPLER(sampler_DsAtlas);
#endif

// **Under `DASHSCENE_PROCEDURAL` no mesh is bound.** The ordered pass draws
// with `DrawProcedural`, so the corner comes from the vertex id and the instance
// from the instance id. An instance has six vertices, and `DsProceduralCorner`
// below rebuilds the unit quad `BrgPainter.UnitQuad` would have supplied. In the
// program for strokes it has 24, and `DsRingCorner` gives each its place in a ring.
// `UNITY_VERTEX_INPUT_INSTANCE_ID` is left out on that variant: it declares its
// own `SV_InstanceID` input when `DOTS_INSTANCING_ON` is also set, and two
// inputs with one semantic do not compile.
struct DsAttributes
{
#ifdef DASHSCENE_PROCEDURAL
    uint vertexID   : SV_VertexID;
    uint instanceID : SV_InstanceID;
#else
    float4 positionOS : POSITION;
    UNITY_VERTEX_INPUT_INSTANCE_ID
#endif
};

struct DsVaryings
{
    float4 positionCS : SV_POSITION;
#if DS_ORDERED
    // What `DsVertex` computed for `DsShadeOrdered` (story #1504). The fragment
    // stage loads no instance row and no paint, stroke or glyph row. Except in
    // the clip loop, it computes nothing that is the same for the whole quad:
    // `DsClipCoverage` reads each clip box and clamps its radii for every pixel.
    //
    // **Lengths are in units of the edge width**, or in document units where
    // that width is zero or less. The general program alone shades a node then,
    // and its `DsScaledDistance` answers that case.
    //
    // Interpolated, because it is linear in the position. A node: the point
    // from the box's centre, then the point in the gradient's handle frame. A
    // glyph: the atlas coordinate, before its clamp.
    float4 position : TEXCOORD0;

    // Not interpolated: every vertex of a quad carries the same values, and the
    // fragment stage gets them unchanged.
    //
    // A node: half the box's size, then for a stroke the two limits of its band
    // as `stroke_band` returns them, and for a gradient the strip's v
    // coordinate in `z`. A glyph: the pixel range in `z`.
    nointerpolation float4 box    : TEXCOORD1;
    // A node: the corner radii after `clamp_radii`. A glyph: the lowest and the
    // highest atlas coordinate its samples may take.
    nointerpolation float4 radii  : TEXCOORD2;
    // The paint's colour, its alpha multiplied by the node's opacity. A
    // gradient's colour is a sample, so there `a` is the opacity alone, and `xy`
    // is `DsAngularTolerance`'s result.
    nointerpolation float4 colour : TEXCOORD3;
    // (kind, gradient parameterization, clip offset, clip count).
    nointerpolation uint4  paint  : TEXCOORD4;
#if DS_CLIP_LOOP
    // The point in document space, ROTATED, for the clip. The other branch
    // states why the clip takes this point and no other.
    float2 placed : TEXCOORD5;
#elif DS_CLIP_BOX
    // The instance's one clip box, so the fragment stage reads no table.
    //
    // Interpolated: the ROTATED point, from the centre of the clip box.
    float2 clipPosition : TEXCOORD5;
    // Not interpolated: half the clip box's size, and its corner radii after
    // `clamp_radii`.
    nointerpolation float2 clipHalfSize : TEXCOORD6;
    nointerpolation float4 clipRadii    : TEXCOORD7;
#endif
#else
    // The point in DOCUMENT space, unrotated. Every SDF below evaluates in the
    // node's own axis-aligned frame, so a rounded rect stays a true rounded
    // rect at an angle rather than an axis-aligned approximation of one. The
    // lean painter's `out.local` is the same value for the same reason.
    float2 local      : TEXCOORD0;

    // The same point ROTATED — where the fragment actually is in document
    // space. **The clip is evaluated here and not at `local`.** A clip box is
    // stated in document space by an *ancestor*, and an ancestor is not
    // rotating; testing the clip against `local` rotates the clip along with
    // the node it clips. `paint.wgsl` carries this as `out.placed` for exactly
    // this reason and passes it to `clip_coverage`, and a first version of this
    // file passed `local` — so every rotated clipped node was cut along the
    // wrong rectangle, and the two painters could not agree on such a document.
    float2 placed     : TEXCOORD1;
    UNITY_VERTEX_INPUT_INSTANCE_ID
#endif
};

// The material's own constant buffer.
//
// A `Properties` block entry must appear in `UnityPerMaterial` or the SRP
// Batcher refuses the shader, so every one of them is declared here.
//
// **And the converse holds for any member a pass actually reads, which is
// measured rather than reasoned.** `_DsGlobals` was moved into this buffer for
// issue #1297 and left out of the four `Properties` blocks; every player draw
// then failed with `A BatchDrawCommand is using a pass from the shader
// "Dashscene/UnlitOverlay" that is not SRP Batcher compatible. Reason:
// "UnityPerMaterial var is not declared in shader property section"`, and the
// frame was blank at all thirteen sampled node centres — `just unity-render`,
// 6000.3.23f1, macOS/Metal, Apple M3, 2026-08-29. Declaring it in the four
// blocks is what fixed it. `_DsCutoff` sat in this buffer and in one
// `Properties` block, and the three shaders that did not declare it drew all
// the same — the explanation the two runs support is that a uniform no pass
// statement reads does not survive that pass's compile, and neither run
// measured that directly. Rather than rest on it, all four shaders now declare
// every member of this block, and `unity/package-gate`'s
// `every_per_material_member_is_declared_by_every_shader` holds them there.
//
// **The five per-instance members are the non-instanced fallback and nothing
// draws with them**: under `DOTS_INSTANCING_ON` the `#define`s below replace
// each name with a metadata load, and a `BatchRendererGroup` always draws with
// that variant. `_DsCutoff` is NOT in that group — it is a real per-material
// value the cutout class reads on the instanced variant too, because the
// painter writes no metadata for it, and `_DsGlobals` is a second such value,
// which every class reads.
//
// **`_DsPaint` is `uint4` here and a `Vector` in the `Properties` block**,
// which is float4: the same sixteen bytes with a different meaning. That
// mismatch is unreachable while the instanced accessor is what reads it — it
// loads raw words and reinterprets them as `uint4`, the layout the C# packer
// writes — but it becomes a real defect the moment something draws this
// material through a MeshRenderer, so it is written down rather than left to be
// rediscovered.
//
// **`_DsCutoff` DOES resolve under `DOTS_INSTANCING_ON`, measured rather than
// reasoned.** URP's own Lit declares its `_Cutoff` as a DOTS instanced property
// with a default rather than relying on this buffer, which was evidence that a
// BatchRendererGroup draw might not read `UnityPerMaterial` at all — so this
// block carried an open question until `just unity-render` drew the cutout
// class twice at two thresholds. Unity 6000.3.22f1, macOS/Metal, Apple M3,
// 2026-08-23: at a cutoff of 0.5 the class inked all 13 sampled node centres,
// and at a cutoff of 2 — above any coverage a fragment can have, so `clip`
// must discard every one — it inked none, with 601144 of 786432 pixels
// differing between the two frames. A value that did not reach the stage would
// have drawn the same picture both times, whatever the stage read instead.
// Issue #1307.
//
// **That is one graphics API.** Metal is a translation of this HLSL, and issue
// #1195 is a measured case of a translation differing from what the source
// says; GLES 3.2 and Vulkan on the target fleet are untested here.
CBUFFER_START(UnityPerMaterial)
    float4 _DsQuad;
    float4 _DsCorners;
    float4 _DsShade;
    float4 _DsPivot;
    uint4  _DsPaint;
    // (aa, solid base, gradient base, gradient strip rows).
    //
    // The fourth component is the height of the bound `_DsGradientStrip`, which
    // is the divisor that turns a gradient row index into a v coordinate.
    // **At least one**, because a frame with no gradient still uploads a
    // one-row placeholder and a zero here would divide by nothing.
    //
    // `aa` is the width in document units over which an edge ramps — one
    // device pixel, resolved by the painter from the document-to-screen scale,
    // because a fragment shader that took it from `fwidth` would disagree with
    // the layer-2 conformance harness, which has no derivatives at all.
    //
    // **In this buffer rather than at global scope, which is issue #1297's
    // half of the fix on the shading side.** A uniform declared outside a
    // CBUFFER lands in `$Globals`, which is one namespace for the process — so
    // two painters shaded from one set of bases, and only a global setter could
    // write it. Here the painter writes it with `Material.SetVector`, and that
    // the value written reaches the fragment stage was measured, when that stage
    // read the solid base on every path. On the `DASHSCENE_PROCEDURAL` path the
    // vertex stage reads the solid base since story #1504, and this measurement
    // was not repeated there. With the solid base written one row high, `just unity-render`
    // inked 11 of 13 sampled node centres instead of 13, its smallest distance
    // from the clear colour fell from 0.514 to 0.420 and the per-instance
    // colour advantage from 0.599 to -0.109 — 6000.3.23f1, macOS/Metal, Apple
    // M3, 2026-08-29. A value that did not reach the stage would have drawn the
    // same picture both times, whatever the stage read instead.
    float4 _DsGlobals;
    // Per material rather than per instance: nothing on boundary B varies it
    // per node, and a per-instance property costs sixteen bytes on every
    // instance whether or not it differs between them. Declared here for all
    // four shaders, and in all four `Properties` blocks, though only the cutout
    // shader reads it — see the note above this block for why the second half
    // is not optional.
    float  _DsCutoff;
CBUFFER_END

// **`DASHSCENE_PROCEDURAL` wins when both keywords are set.** The two blended
// shaders declare both, so Unity compiles the combination, and nothing draws
// with it: a BatchRendererGroup draw never enables the procedural keyword and
// the ordered pass never enables `DOTS_INSTANCING_ON`. Without this guard the
// combination would define each of the five names twice.
#if defined(UNITY_DOTS_INSTANCING_ENABLED) && !defined(DASHSCENE_PROCEDURAL)
    UNITY_DOTS_INSTANCING_START(MaterialPropertyMetadata)
        // The node's box in document space: (x, y, w, h).
        UNITY_DOTS_INSTANCED_PROP(float4, _DsQuad)
        // Corner radii: (top_left, top_right, bottom_right, bottom_left), the
        // order `dashpaint::CornerRadii` and `rounded_box_sdf` both use.
        UNITY_DOTS_INSTANCED_PROP(float4, _DsCorners)
        // (opacity, outset, rotation, extent). `outset` is how far past the box
        // this instance's ink reaches, which the vertex stage grows the quad
        // by; only its lower bound is a correctness property. `extent` is the
        // occlusion piece the quad is cut to, 0 for the whole box (story #1450).
        UNITY_DOTS_INSTANCED_PROP(float4, _DsShade)
        // (pivot.x, pivot.y, unused, unused) in document space.
        UNITY_DOTS_INSTANCED_PROP(float4, _DsPivot)
        // (kind, row, clip offset, clip count).
        UNITY_DOTS_INSTANCED_PROP(uint4, _DsPaint)
    UNITY_DOTS_INSTANCING_END(MaterialPropertyMetadata)

    #define _DsQuad    UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsQuad)
    #define _DsCorners UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsCorners)
    #define _DsShade   UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsShade)
    #define _DsPivot   UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsPivot)
    #define _DsPaint   UNITY_ACCESS_DOTS_INSTANCED_PROP(uint4, _DsPaint)
#endif

#ifdef DASHSCENE_PROCEDURAL
// One instance's five per-instance values, in the order of `FramePacker`'s five
// streams: Quad, Corners, Shade, Pivot, Paint. Eighty bytes, one row per
// instance, which is the stride the painter binds `_DsInstances` with.
struct DsInstance
{
    float4 Quad;
    float4 Corners;
    float4 Shade;
    float4 Pivot;
    uint4  Paint;
};

// The rows of every instance the ordered pass draws, and the first row of the
// current draw. `_DsFirstInstance` is set per draw through a
// `MaterialPropertyBlock` with `SetInteger`, so it is an `int`, and it is
// declared outside `UnityPerMaterial`: that buffer must have one layout across
// every variant for the SRP Batcher to accept the BatchRendererGroup variant.
//
// **Read in the vertex stage alone, and OpenGL ES 3.x need not support that.**
// The paint, stroke and glyph tables are read there too on this path. GLES 3.1
// and 3.2 guarantee no shader storage block in the vertex stage, which is why
// BatchRendererGroup's GLES rung uses a constant buffer, and the painter checks
// no such capability. Issue #1492 is the debt;
// `docs/design/unity-csharp-host.md`, "Two draw paths", states the limit.
StructuredBuffer<DsInstance> _DsInstances;
int _DsFirstInstance;

// The row the five names below read from. Static, so it is private to one
// invocation of one stage. `DsLoad` fills it in the vertex stage, and nothing
// fills it in the fragment stage, which reads its interpolants instead.
static DsInstance ds_Instance;

// Load the row for `instanceId`, relative to the draw's first instance, into
// the five names. The vertex stage calls it once before reading any of them,
// which is what `UNITY_SETUP_INSTANCE_ID` does on the DOTS path. The fragment
// stage does not call it.
void DsLoad(uint instanceId)
{
    ds_Instance = _DsInstances[(uint)_DsFirstInstance + instanceId];
}

#define _DsQuad    ds_Instance.Quad
#define _DsCorners ds_Instance.Corners
#define _DsShade   ds_Instance.Shade
#define _DsPivot   ds_Instance.Pivot
#define _DsPaint   ds_Instance.Paint

// The unit-quad corner for vertex `vertexId` of six. The two triangles are
// `BrgPainter.UnitQuad`'s index list `0, 1, 2, 0, 2, 3` over its vertices
// (0, 0), (1, 0), (1, 1), (0, 1), so the winding and the [0, 1] range match the
// mesh the BatchRendererGroup variant draws. `DsRingCorner` calls this for each of
// its trapezoids.
float2 DsProceduralCorner(uint vertexId)
{
    uint q = vertexId < 3u ? vertexId : (vertexId == 3u ? 0u : vertexId - 2u);
    return float2((q == 1u || q == 2u) ? 1.0 : 0.0, q >= 2u ? 1.0 : 0.0);
}
#endif

#if DS_DRAWS_A_RING
// The corner for vertex `vertexId` of the 24 of a stroke's ring. `xy` says which
// corner of a rectangle it is, as `DsProceduralCorner` does, and `z` is 1 for the
// hole and 0 for the outer rectangle.
//
// The ring is four trapezoids of six vertices. Trapezoid `k` has the corners `k`
// and `k + 1` of the outer rectangle, then the corners `k + 1` and `k` of the hole:
//
//     outer 0 ------------------- outer 1
//           | \               / |
//           |  hole 0 --- hole 1|
//           |   |            |  |
//           |  hole 3 --- hole 2|
//           | /               \ |
//     outer 3 ------------------- outer 2
//
// So two trapezoids that meet have the same two corners on the edge between them,
// and the eight triangles have the winding of the quad's two.
float3 DsRingCorner(uint vertexId)
{
    float2 at = DsProceduralCorner(vertexId % 6u);
    uint q = (vertexId / 6u + (at.x > 0.5 ? 1u : 0u)) % 4u;
    return float3((q == 1u || q == 2u) ? 1.0 : 0.0, q >= 2u ? 1.0 : 0.0, at.y);
}
#endif

// One clip box. Its corner radii are as the document states them, before
// `clamp_radii`.
struct DsClipBox
{
    float2 centre;
    float2 halfSize;
    float4 corners;
};

// Load clip box `row`. This function alone reads `_DsClipBoxes`: the loop calls
// it in the fragment stage, and the program for one clip box in the vertex stage.
DsClipBox DsClipBoxAt(uint row)
{
    DsClipBox clipBox;
    float4 bounds = _DsClipBoxes[row * DS_CLIP_WORDS];
    clipBox.corners = _DsClipBoxes[row * DS_CLIP_WORDS + 1u];
    clipBox.halfSize = bounds.zw * 0.5;
    clipBox.centre = bounds.xy + clipBox.halfSize;
    return clipBox;
}

// Coverage of the clip region `[offset, offset + count)` at document point `p`.
//
// **`min` across boxes, multiplied into the shape's coverage by the caller.**
// `docs/decisions/clip-edge-semantics.md` fixes the second half — a clip
// contributes anti-aliased coverage and it multiplies into the shape's own —
// and leaves how overlapping boxes combine open.
//
// **The `min` is an interim default, not a ruling, and issue #1281 is the
// reason it is written down as one.** That issue observes that
// `dashscene-gpu` takes the minimum while `dashscene-skia` pushes one
// anti-aliased clip per box and lets Skia's clip stack combine them. The two
// agree wherever at most one entry of the list covers a pixel fractionally.
// They differ where two clip edges cross the same pixel, and where one box that
// covers it fractionally is listed twice. At half coverage for each entry,
// `min` gives alpha 128 in both cases and Skia's clip stack gives 64. Fixtures
// in `dashscene-gpu` and `dashscene-skia` measure that, and
// `docs/decisions/clip-edge-semantics.md` holds the table. `v03-clips` covers neither, because every box in it
// is integer- and axis-aligned. This painter takes `min` because agreeing with
// a shipped painter beats inventing a third behaviour, and #1281 exists so that
// choice does not harden into the rule by being the thing that shipped.
//
// **The body is compiled out without `DS_CLIP_LOOP`**, which `DS_HAS_CLIPS` turns
// on, as does `DS_ONE_CLIP_BOX` in the general program of the ordered path. Who
// sets `DS_HAS_CLIPS` differs per draw path. On the BatchRendererGroup path it
// follows the document: `ds_runtime_kind_set` says whether the tables of the
// commit this frame draws hold a clip box, so there no instance can name a clip range in a variant built
// without the loop. On the ordered path it follows the run (story #1504): an
// instance that names a clip range draws without the loop when
// `DrawRouting.ClipStateOf` finds that no box cuts it, and the coverage this
// function would return is then exactly 1 over its whole quad. A run whose
// instances have one clip box each that may cut them has `DS_CLIP_BOX` in
// place of the loop, and `DsVertex` and `DsShadeOrdered` hold that code. A run of
// the general program has the loop for one box too.
// `paint.wgsl` removes the same code through an `override` constant, which is
// what a pipeline-specialising painter has where a Unity one has a keyword.
float DsClipCoverage(uint offset, uint count, float2 p)
{
#if DS_CLIP_LOOP
    float cover = 1.0;
    for (uint i = 0u; i < count; i = i + 1u)
    {
        DsClipBox clipBox = DsClipBoxAt(offset + i);
        float d = rounded_box_sdf(p - clipBox.centre, clipBox.halfSize, clipBox.corners);
        cover = min(cover, coverage(d, _DsGlobals.x));
    }
    return cover;
#else
    return 1.0;
#endif
}

// The kind an instance is drawn as on the ordered path. `tag` is `_DsPaint.x`.
//
// **A `DS_ONLY_*` keyword makes it a constant** (story #1504). `DsVertex` and
// `DsShadeOrdered` both take the kind from here, so the compiler removes the
// arms of the other kinds from both stages, and the program holds one kind's
// code. `UnlitOverlay.shader` declares the keywords as one group. With none of
// them the overlay's kind is the instance's own, and that program draws every
// kind.
//
// **Two of them are for solids.** `DS_ONLY_SQUARE` also makes the corner radii
// zero, in `DsShadeOrdered`. **Four are for gradients**, one per type, and
// `DsGradientT` does not read the type under them.
//
// **The tag is not read under such a keyword**, so an instance of another kind
// draws with the wrong table. Whoever enables one draws only that kind with it,
// with `DS_ONLY_SQUARE` only solids whose radii are all 0, and with the keyword
// of a gradient type only gradients of that type.
//
// **The text class has one kind too, in each of its clip states.** The ordered
// path draws glyph runs alone with a text material: `DrawRouting.OrderedKeyOf`
// names one for a glyph and for no other kind. A program that holds every kind
// can draw a pixel on a glyph's edge 1 level of 255 differently, as measured on
// Metal.
uint DsKind(uint tag)
{
#if DS_ORDERED && (DS_ONLY_SOLID || DS_ONLY_SQUARE)
    return DS_KIND_FILL_SOLID;
#elif DS_ONE_GRADIENT
    return DS_KIND_FILL_GRADIENT;
#elif DS_ORDERED && DS_ONLY_STROKE
    return DS_KIND_STROKE;
#elif DS_ORDERED && defined(DASHSCENE_CLASS_TEXT)
    return DS_KIND_TEXT;
#else
    return tag;
#endif
}

// The two rows of its kind's table one instance is shaded from. Every pixel of
// the instance uses the same two.
struct DsRows
{
    float4 row0;
    float4 row1;
};

// Load them. `row` is `_DsPaint.y`. `kind` is `DsKind(_DsPaint.x)` on the
// ordered path, and on the BatchRendererGroup path the constant of the arm that
// calls this.
//
// The vertex stage calls this on the `DASHSCENE_PROCEDURAL` path. `DsShade`
// calls it on the BatchRendererGroup path, where the reads stay in the fragment
// stage.
//
// **`DsShade` calls it inside the arm that draws `kind`, with `kind` a
// constant.** The compiler then keeps that kind's reads alone, once per pixel.
// Where the kind is not known at the call, the compiled code can load a
// gradient's two rows and a solid's one, and select.
//
// A solid has one row. Its `row1` is that row again, and nothing reads it.
//
// **The row of `_DsPaints` is chosen before the read.** Where `kind` is a
// variable and each arm has its own reads, the compiled code does the reads of
// both arms and then selects. A solid's row number then indexes the gradient
// rows, which can be past the end of the table. `just unity-editor` counts the
// rows the compiled vertex stage loads.
DsRows DsFixedRows(uint kind, uint row)
{
    DsRows rows;
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        // The run's fill, then `(1/atlas width, 1/atlas height, px range,
        // resolved)`.
        rows.row0 = _DsGlyphs[row * DS_GLYPH_WORDS];
        rows.row1 = _DsGlyphs[row * DS_GLYPH_WORDS + 1u];
    }
    else
#endif
#if DS_DRAWS_STROKES
    if (kind == DS_KIND_STROKE)
    {
        // Colour first, then `(width, align, 0, 0)` — the order
        // `paint.wgsl`'s `struct Stroke { color, width, align, _pad }` declares.
        // A first version had the two words the other way round: internally
        // consistent, and not the row the other painter reads, which is what
        // the "word for word" claim in this file's header has to mean.
        rows.row0 = _DsStrokes[row * DS_STROKE_WORDS];
        rows.row1 = _DsStrokes[row * DS_STROKE_WORDS + 1u];
    }
    else
#endif
    {
        uint first = (uint)_DsGlobals.y + row;
        uint next = 0u;
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            // The first two of the twelve words, in the order `paint.wgsl`'s
            // `gradient_colour` reads them: the handles, then the frame.
            first = (uint)_DsGlobals.z + row * DS_GRADIENT_WORDS;
            next = 1u;
        }
        rows.row0 = _DsPaints[first];
        rows.row1 = _DsPaints[first + next];
    }
    return rows;
}

// A gradient's three handles in document space.
struct DsHandles
{
    float2 origin;
    float2 primary;
    float2 secondary;
};

// The handles are stored normalised to the node's box, `bounds`, which is what
// makes a gradient row shareable between nodes of different sizes.
DsHandles DsGradientHandles(float4 handles, float4 frame, float4 bounds)
{
    DsHandles axes;
    axes.origin = bounds.xy + handles.xy * bounds.zw;
    axes.primary = bounds.xy + handles.zw * bounds.zw;
    axes.secondary = bounds.xy + frame.xy * bounds.zw;
    return axes;
}

// The v coordinate of gradient `row`'s own row centre in the strip.
// `_DsGlobals.w` is the strip texture's height and is never zero — a frame
// with no gradient uploads a one-row placeholder that no instance names, for the
// same reason `paint.wgsl` binds one.
float DsStripRow(uint row)
{
    return ((float)row + 0.5) / _DsGlobals.w;
}

// One sample, in place of the walk over eight offsets and up to eight colours
// this used to do per fragment (story #1449). `dashpaint`'s `bake_row`
// evaluated `gradient_ramp`'s own rules at 256 positions on the CPU, so this is
// the same ramp read back rather than a second one.
//
// `t` addresses the row's 256 texels directly: the strip is baked at texel
// centres and the sampler is filtering, so a `t` between two centres reads the
// linear interpolation between them, which is what the ramp is there.
float4 DsStripColour(float t, float v)
{
    return SAMPLE_TEXTURE2D_LOD(
        _DsGradientStrip, sampler_DsGradientStrip, float2(t, v), 0);
}

// One gradient row's colour at document point `p`, on the BatchRendererGroup
// path. The ordered path computes the same in two stages: `gradient_local` in
// `DsVertex`, and `DsGradientT` for every pixel.
//
// `handles` and `frame` are the row's first two words, which `DsFixedRows`
// reads, and `row` addresses the ramp itself in the baked strip.
//
// **The ten stop words are still in the heap and are no longer read**
// (story #1449). The row's layout is boundary B's and is what the lean painter
// packs, so this reads fewer of its words rather than the packer writing fewer.
float4 DsGradientColour(uint row, float4 handles, float4 frame, float4 bounds, float2 p)
{
    DsHandles axes = DsGradientHandles(handles, frame, bounds);

    uint kind = (uint)frame.z;

    float t;
    if (kind == DS_GRADIENT_RADIAL)
    {
        t = gradient_radial_t(p, axes.origin, axes.primary, axes.secondary);
    }
    else if (kind == DS_GRADIENT_ANGULAR)
    {
        t = gradient_angular_t(p, axes.origin, axes.primary, axes.secondary);
    }
    else if (kind == DS_GRADIENT_DIAMOND)
    {
        t = gradient_diamond_t(p, axes.origin, axes.primary, axes.secondary);
    }
    else
    {
        // Linear, and the fall-through rather than a fourth branch, so an
        // unknown kind draws a wrong picture rather than an undefined one —
        // the posture `paint.wgsl` takes at the same point.
        t = gradient_linear_t(p, axes.origin, axes.primary, axes.secondary);
    }

    return DsStripColour(t, DsStripRow(row));
}

// How near zero a component of the interpolated handle-frame coordinate is taken
// as zero, for the angular parameterization: 1/64 of a pixel, in the units of
// each axis of that frame.
//
// `gradient_angular_snapped_from_local` states why. The showcase's `surfaces`
// scene has a row of pixel centres on the line it describes.
//
// **1/64 is above the error and below what is visible.** A GPU places a vertex
// on a grid of 1/256 of a pixel, and the interpolated coordinate is wrong by
// about that much, so the tolerance is four steps of the grid. The angle it
// removes is what a move of the point by 1/64 of a pixel makes.
//
// `_DsGlobals.x`, the edge width, stands for one pixel: it is the width in
// document units that a host sets to about one. `gradient_local` is linear in the
// point, so its result for a point one edge width from the origin is that step
// along each axis of the frame, and the length over the two document axes is the
// largest step in any direction. A division by a handle's length instead is
// right only for perpendicular handles.
//
// An edge width of zero or less gives a tolerance of zero, and nothing is
// snapped. So does a frame with no area, whose coordinate is zero everywhere.
float2 DsAngularTolerance(DsHandles handles)
{
    float edge = max(_DsGlobals.x, 0.0);
    float2 across = gradient_local(
        handles.origin + float2(edge, 0.0),
        handles.origin, handles.primary, handles.secondary);
    float2 down = gradient_local(
        handles.origin + float2(0.0, edge),
        handles.origin, handles.primary, handles.secondary);
    return sqrt(across * across + down * down) / 64.0;
}

// Where a pixel is on a gradient's ramp, on the ordered path: `at` is
// `gradient_local`'s result, interpolated, and `tolerance` is
// `DsAngularTolerance`'s, which only the angular part takes.
//
// **In the program of one gradient type the preprocessor chooses the part**, and
// `shape` is not read. `DrawRouting.ProgramFor` gives that program only gradients
// of its type.
//
// In the general program linear is the fall-through, as in `DsGradientColour`.
// `[branch]` keeps the arctangent out of the other three. Without it the
// compiled code evaluates several arms for every pixel, and selects.
float DsGradientT(uint shape, float2 at, float2 tolerance)
{
#if DS_ONLY_LINEAR
    return gradient_linear_from_local(at);
#elif DS_ONLY_RADIAL
    return gradient_radial_from_local(at);
#elif DS_ONLY_ANGULAR
    return gradient_angular_snapped_from_local(at, tolerance);
#elif DS_ONLY_DIAMOND
    return gradient_diamond_from_local(at);
#else
    float t;
    [branch]
    if (shape == DS_GRADIENT_ANGULAR)
    {
        t = gradient_angular_snapped_from_local(at, tolerance);
    }
    else if (shape == DS_GRADIENT_RADIAL)
    {
        t = gradient_radial_from_local(at);
    }
    else if (shape == DS_GRADIENT_DIAMOND)
    {
        t = gradient_diamond_from_local(at);
    }
    else
    {
        t = gradient_linear_from_local(at);
    }
    return t;
#endif
}

#ifdef DASHSCENE_CLASS_TEXT
// Where document point `p` is in a glyph's atlas rectangle, and the range its
// samples may take: the lowest coordinate, then the highest.
//
// `uv` is linear in `p` and `limits` is constant over the glyph, so the ordered
// path computes both in the vertex stage.
struct DsAtlasMap
{
    float2 uv;
    float4 limits;
};

// The atlas mapping of one glyph.
//
// **This is composition and not arithmetic, which is why it is here.** R-T5
// single-sources the RESOLVE — `median3` and `msdf_coverage` — into `Sdf.hlsl`,
// generated from the WGSL, and this file calls it. A texture sample cannot be
// generated from WGSL at all, because its binding is not portable, so
// `paint.wgsl`'s `msdf_sample` has no generated twin and its mapping is
// rewritten here. What is rewritten is the mapping and never the resolve.
//
// `rect` is the glyph's rectangle in NORMALISED texture coordinates,
// `[u, v, du, dv]`, all four positive. `quad` is the document-space rectangle
// it covers, `[x, y, w, h]`, y-DOWN. `half` is half a source texel in the same
// normalised units, and it is the parameter named `half_texel` below —
// `half` is an HLSL type keyword.
//
// **The v axis runs opposite to `t.y` and nothing is flipped to make it do
// so.** `dashpaint::AtlasGlyph::atlas_px` has a bottom-left origin and so does
// a Unity texture coordinate, so the rectangle crosses unchanged and `rect.y`
// is the glyph's BOTTOM edge; document space is y-down, so `t.y` is 0 at the
// glyph's top, which is `rect.y + rect.w`. `dashscene-skia` subtracts from the
// sheet's height instead, because Skia's images are top-left — copying that
// line here would flip twice and draw every glyph upside down in a way that
// looks like a transform bug.
//
// **The clamp is what keeps the sample inside this glyph.** The quad is
// deliberately grown by the antialiasing width, so without it every glyph would
// read its neighbour along a one-unit fringe. Half a texel in is also exactly
// what makes filtering safe: a bilinear footprint taken from a texel's own
// centre weights that texel alone at the edge, so no gutter is needed.
// `min`/`max` around the bounds rather than the bounds themselves, as
// `paint.wgsl` does: a rectangle under two texels wide has `lo` past `hi`, and
// `clamp` with a reversed range is not defined to do anything sensible.
// `DsMsdfTexel` does the clamp, after the interpolation.
DsAtlasMap DsMsdfMap(float4 rect, float4 quad, float2 half_texel, float2 p)
{
    DsAtlasMap map;
    float2 t = (p - quad.xy) / quad.zw;
    map.uv = float2(rect.x + t.x * rect.z, rect.y + rect.w - t.y * rect.w);
    float2 lo = rect.xy + half_texel;
    float2 hi = rect.xy + rect.zw - half_texel;
    map.limits = float4(min(lo, hi), max(lo, hi));
    return map;
}

// One MSDF sample at a coordinate of `DsMsdfMap`, inside its limits.
float3 DsMsdfTexel(float2 uv, float4 limits)
{
    uv = clamp(uv, limits.xy, limits.zw);
    return SAMPLE_TEXTURE2D_LOD(_DsAtlas, sampler_DsAtlas, uv, 0).rgb;
}

// One MSDF sample for the fragment at document point `p`, on the
// BatchRendererGroup path. The ordered path calls the two parts in two stages.
float3 DsMsdfSample(float4 rect, float4 quad, float2 half_texel, float2 p)
{
    DsAtlasMap map = DsMsdfMap(rect, quad, half_texel, p);
    return DsMsdfTexel(map.uv, map.limits);
}
#endif

DsVaryings DsVertex(DsAttributes input)
{
#ifdef DASHSCENE_PROCEDURAL
    DsLoad(input.instanceID);
    DsVaryings output = (DsVaryings)0;
#else
    UNITY_SETUP_INSTANCE_ID(input);
    DsVaryings output = (DsVaryings)0;
    UNITY_TRANSFER_INSTANCE_ID(input, output);
#endif

    float4 quad = _DsQuad;
    float4 shade = _DsShade;
    float outset = shade.y;

    // The mesh is the unit quad [0, 1] x [0, 1], so a corner is the box's
    // origin plus its extent, grown on every side by the outset. The outset is
    // resolved by the packer rather than here, as it is in the lean painter, so
    // this stage does not compute it from a stroke's width and alignment.
    //
    // **The margin is the outset PLUS the antialiasing width**, and leaving the
    // second term out is a defect in every edge the painter draws.
    // `coverage(d, aa)` reaches zero at `d = +aa/2` — half the ramp lies
    // OUTSIDE the box — so a quad that stops at the box never rasterises those
    // fragments and every fill, corner, stroke and clip edge steps from half
    // coverage straight to nothing instead of ramping. `paint.wgsl` grows by
    // `globals.aa + instance_outset(inst)` for exactly this reason and says so.
    float margin = outset + _DsGlobals.x;
    float2 lo = quad.xy - margin.xx;
    float2 hi = quad.xy + quad.zw + margin.xx;

    // An occlusion piece (story #1450): the quad is the piece's own edges, and
    // only the edges that lie on the box grow by the margin. A cut edge is
    // where another piece of the same rect begins, so growing it would overlap
    // that piece and a translucent rect would blend twice there. The two
    // pieces carry that edge as the same `float`, so their quads meet exactly.
    // The packer set the bits by comparing each piece edge with the box's on
    // the CPU; nothing here recomputes `x + w`, which a backend may reassociate.
    //
    // **`quad` itself is unchanged**, and so is `local`'s frame: every SDF,
    // gradient and image coordinate is still the box's, so a piece shades
    // exactly the pixels of its quad with the colour the whole rect gives them.
    // `paint.wgsl`'s `vs_main` uses the same edge placement.
    //
    // The word is `row * 16 + bits`, a whole number below 2^24 carried in a
    // float stream, so the conversion to `uint` is exact. 0 is the whole box.
    uint piece = (uint)shade.w;
    // Choose a valid row before loading it. Whole boxes discard row 0.
    int extentRow = max((int)(piece / DS_EXTENT_INDEX_SCALE) - 1, 0);
    float4 edges = _DsExtents[extentRow];
    if (piece != 0u)
    {
        uint grow = piece % DS_EXTENT_INDEX_SCALE;
        lo = float2(
            (grow & DS_GROW_LEFT) != 0u ? edges.x - margin : edges.x,
            (grow & DS_GROW_TOP) != 0u ? edges.y - margin : edges.y);
        hi = float2(
            (grow & DS_GROW_RIGHT) != 0u ? edges.z + margin : edges.z,
            (grow & DS_GROW_BOTTOM) != 0u ? edges.w + margin : edges.w);
    }

#if DS_ORDERED
    // The instance's two table rows, and the two results that both the ring below
    // and the shading take. A glyph's corner words are no radii, and its arm reads
    // neither result.
    uint4 paint = _DsPaint;
    uint kind = DsKind(paint.x);
    float4 corners = _DsCorners;
    DsRows rows = DsFixedRows(kind, paint.y);
    float2 halfSize = quad.zw * 0.5;
    float4 clamped = clamp_radii(halfSize, corners);
    float2 band = float2(0.0, 0.0);
#if DS_DRAWS_STROKES
    if (kind == DS_KIND_STROKE)
    {
        // The stroke's second row is `(width, align, 0, 0)`.
        band = stroke_band(rows.row1.x, rows.row1.y);
    }
#endif
#endif

    // **Selected, not interpolated.** The mesh is the unit quad, so a corner
    // is 0 or 1 on each axis, and `lo + corner * (hi - lo)` at 1 is `hi` only up
    // to rounding. Two pieces of one rect meet where one's `hi` is the other's
    // `lo`, so each corner takes the edge value itself, as `paint.wgsl`'s
    // `select` does — the two quads then share the edge bit for bit.
    //
    // The corner comes from the mesh on the BatchRendererGroup path and from
    // `DsProceduralCorner` on the `DASHSCENE_PROCEDURAL` path; both are exactly
    // 0 or 1 on each axis, so the selection below is the same on both. The program
    // for strokes chooses among eight corners, by `DsRingCorner`.
#if DS_DRAWS_A_RING
    // A stroke is a ring between `[lo, hi]` and a hole in which it covers nothing.
    // `stroke_hole_inset` says how deep inside the box that hole begins.
    //
    // **The depth is sufficient and not the least**, so some strokes with an empty
    // middle get no hole. One is a pill, whose radius is half its short side.
    //
    // Each edge of the hole stops at the centre of the box, so a box too small for
    // a hole has an empty one, and the four trapezoids then cover the whole quad.
    // The hole is then clamped to `[lo, hi]`, so an occlusion piece draws its own
    // part of the ring.
    //
    // **The GPU gives a pixel on an edge between two triangles to one of them only
    // where both have the same two end points.** Inside one instance they do: a
    // corner has one expression, whichever trapezoid it is in, and no vertex lies in
    // the middle of another edge. This needs a GPU that computes equal positions for
    // equal expressions. Between two pieces it does not hold: a hole corner clamped
    // to a cut edge lies on an edge of the next piece, which may have no vertex
    // there. A piece has no rotation of its own, so the two are exact while the cut
    // edge is horizontal or vertical on the render target. Where it is neither, a
    // pixel on it can be missed or drawn twice: under a rotated `DocumentToWorld`, a
    // camera that is rolled, or a perspective view of a tilted sheet.
    float depth = stroke_hole_inset(band.x, clamped, _DsGlobals.x);
    float2 centre = quad.xy + halfSize;
    float2 holeLo = clamp(min(quad.xy + depth.xx, centre), lo, hi);
    float2 holeHi = clamp(max(quad.xy + quad.zw - depth.xx, centre), lo, hi);
    float3 corner = DsRingCorner(input.vertexID);
    float2 low = corner.z > 0.5 ? holeLo : lo;
    float2 high = corner.z > 0.5 ? holeHi : hi;
    float2 local = float2(corner.x > 0.5 ? high.x : low.x, corner.y > 0.5 ? high.y : low.y);
#else
#ifdef DASHSCENE_PROCEDURAL
    float2 corner = DsProceduralCorner(input.vertexID);
#else
    float2 corner = input.positionOS.xy;
#endif
    float2 local = float2(corner.x > 0.5 ? hi.x : lo.x, corner.y > 0.5 ? hi.y : lo.y);
#endif

    // Rotation about the document-space pivot. `local` keeps the UNROTATED
    // point, so every SDF below evaluates in the node's own frame; only the
    // position handed to the rasteriser turns.
    float angle = shade.z;
    float2 pivot = _DsPivot.xy;
    float s, c;
    sincos(angle, s, c);
    float2 d = local - pivot;
    float2 placed = pivot + float2(d.x * c - d.y * s, d.x * s + d.y * c);

#if DS_ORDERED
    // Everything the shading needs that is constant over the quad or linear in
    // the position, by the per-corner parts of `Sdf.hlsl` (story #1504).
    // `DsVaryings` states what each member holds.
    //
    // **The divisor is never zero or negative.** `BrgPainter.EdgeWidth` is a
    // public float, and a division by zero gives an infinity or a NaN that the
    // interpolation spreads over the quad. Lengths stay in document units then,
    // and the general program, which draws such a frame, gives the hard edge in
    // `DsScaledDistance`.
    float width = _DsGlobals.x > 0.0 ? _DsGlobals.x : 1.0;
    float4 position = float4(0.0, 0.0, 0.0, 0.0);
    float4 box = float4(0.0, 0.0, 0.0, 0.0);
    float4 radii;
    float4 colour = float4(rows.row0.rgb, rows.row0.a * shade.x);
    uint shape = 0u;
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        // `_DsCorners` carries the glyph's rectangle in atlas texels, scaled
        // here into normalised coordinates.
        float4 msdf = rows.row1;
        float2 scale = msdf.xy;
        float4 rect = float4(corners.xy * scale, corners.zw * scale);
        DsAtlasMap map = DsMsdfMap(rect, quad, 0.5 * scale, local);
        position.xy = map.uv;
        radii = map.limits;
        box.z = msdf.z;
        // **A row nothing resolved draws nothing.** Its pixel range is zero,
        // and `msdf_coverage` is then 0.5 whatever the sample was, so the alpha
        // is what removes the glyph.
        if (msdf.w == 0.0)
        {
            colour.a = 0.0;
        }
    }
    else
#endif
    {
        position.xy = (local - (quad.xy + halfSize)) / width;
        box.xy = halfSize / width;
        radii = clamped / width;
#if DS_DRAWS_STROKES
        if (kind == DS_KIND_STROKE)
        {
            box.zw = band / width;
        }
#endif
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            DsHandles handles = DsGradientHandles(rows.row0, rows.row1, quad);
            position.zw = gradient_local(
                local, handles.origin, handles.primary, handles.secondary);
            shape = (uint)rows.row1.z;
            box.z = DsStripRow(paint.y);
            colour = float4(DsAngularTolerance(handles), 0.0, shade.x);
        }
    }

    output.position = position;
    output.box = box;
    output.radii = radii;
    output.colour = colour;
    output.paint = uint4(paint.x, shape, paint.zw);
#if DS_CLIP_LOOP
    output.placed = placed;
#elif DS_CLIP_BOX
    // An instance drawn with this program has exactly one clip box, so its
    // first is the only one. The lengths are in the units of the shape's own.
    DsClipBox clipBox = DsClipBoxAt(paint.z);
    output.clipPosition = (placed - clipBox.centre) / width;
    output.clipHalfSize = clipBox.halfSize / width;
    output.clipRadii = clamp_radii(clipBox.halfSize, clipBox.corners) / width;
#endif
#else
    output.local = local;
    output.placed = placed;
#endif
    // URP's own transform rather than `mul(UNITY_MATRIX_VP, mul(UNITY_MATRIX_M,
    // …))`: it resolves the DOTS instanced object-to-world where one is bound
    // and the per-draw matrix where one is not, so the shader draws the same
    // whether or not `DOTS_INSTANCING_ON` is set.
    output.positionCS = TransformObjectToHClip(float3(placed, 0.0));
    return output;
}

#if DS_ORDERED
// A distance in `DsVaryings`' units, as `coverage_ramp` and
// `stroke_band_coverage` take it.
//
// Those two have no case for an edge width of zero or less. There `d` is in
// document units, and `coverage` with a zero width says whether the point is
// inside. `0.5 - c` is the distance at which the ramp is exactly `c`, for a `c`
// of 0 or 1, so the two functions then give the hard edge that `coverage` and
// `stroke_coverage` give.
//
// **The general program alone tests the width.** `DrawRouting.CutRuns` gives it
// the nodes of every frame whose edge width is below `DrawRouting.LeastEdgeWidth`,
// so in another program the test would have one answer for every pixel. The clip
// loop has no need of this function: it calls `coverage` with the width itself.
float DsScaledDistance(float d)
{
#if DS_GENERAL
    return _DsGlobals.x > 0.0 ? d : 0.5 - coverage(d, 0.0);
#else
    return d;
#endif
}

// The shaded colour on the ordered path. It evaluates what changes from pixel
// to pixel, from the values `DsVertex` computed. It reads no table but the clip
// boxes, and those with the loop alone.
//
// `DsShade` states what each kind draws; the arms here are the same ones. This
// has no early return for a plain fill, because the radius clamp that one saves
// is not in this stage.
float4 DsShadeOrdered(DsVaryings input)
{
    uint kind = DsKind(input.paint.x);
    float4 colour = input.colour;
    float shape;
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        shape = msdf_coverage(DsMsdfTexel(input.position.xy, input.radii), input.box.z);
    }
    else
#endif
    {
        // A constant in place of `input.radii`, so the compiler removes the choice
        // of a corner. `DrawRouting.ProgramFor` gives this program a solid only
        // where its four radii are 0.
#if DS_ONLY_SQUARE
        float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, float4(0.0, 0.0, 0.0, 0.0));
#else
        float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, input.radii);
#endif
#if DS_DRAWS_STROKES
        if (kind == DS_KIND_STROKE)
        {
            shape = stroke_band_coverage(
                DsScaledDistance(d - input.box.w), DsScaledDistance(d - input.box.z));
        }
        else
#endif
        {
            shape = coverage_ramp(DsScaledDistance(d));
        }
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            float t = DsGradientT(input.paint.y, input.position.zw, colour.xy);
            float4 stop = DsStripColour(t, input.box.z);
            colour = float4(stop.rgb, stop.a * colour.a);
        }
    }
#if DS_CLIP_LOOP
    shape *= DsClipCoverage(input.paint.z, input.paint.w, input.placed);
#elif DS_CLIP_BOX
    float past = rounded_box_sdf_clamped(
        input.clipPosition, input.clipHalfSize, input.clipRadii);
    shape *= coverage_ramp(DsScaledDistance(past));
#endif
    return float4(colour.rgb, colour.a * shape);
}
#endif

// The shaded colour, premultiplication left to the class that includes this.
//
// Coverage multiplies in one order on the BatchRendererGroup path and it is the
// reference painter's: the shape's own coverage, then the clip's, then the
// node's opacity, then the paint's own alpha. The ordered path multiplies the
// opacity and the paint's alpha first, in the vertex stage, which differs in
// rounding only.
float4 DsShade(DsVaryings input)
{
#if DS_ORDERED
    return DsShadeOrdered(input);
#else
    UNITY_SETUP_INSTANCE_ID(input);

    float4 quad = _DsQuad;
    uint4 paint = _DsPaint;
    float aa = _DsGlobals.x;

    uint kind = paint.x;
    uint row = paint.y;

    float4 colour;
    float shape;
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        // The run's fill, which the coverage below modulates, then the atlas
        // terms `DsFixedRows` names.
        DsRows rows = DsFixedRows(DS_KIND_TEXT, row);
        colour = rows.row0;
        float4 msdf = rows.row1;

        // The glyph's own rectangle, in texels on `_DsCorners` and scaled here
        // into normalised coordinates. `_DsCorners` carries the atlas rectangle
        // on a text instance because a glyph has no rounded box — the same
        // member the lean painter's `Instance::corners` spends the same way.
        // Hoisted, as `quad` and `paint` are above: under
        // `DOTS_INSTANCING_ON` the name is a macro expanding to a metadata
        // load, so two swizzles of it are two loads of the same sixteen bytes,
        // per fragment, on the one hot path this story adds.
        float4 corners = _DsCorners;
        float2 scale = msdf.xy;
        float4 rect = float4(corners.xy * scale, corners.zw * scale);

        // **A row nothing resolved draws nothing, and it is the gate rather
        // than the colour that says so.** A zeroed row has a zero `px_range`,
        // and `msdf_coverage` is then 0.5 whatever the sample was — the run's
        // colour at half alpha over the whole quad, in a picture that is meant
        // to be empty. `paint.wgsl` carries the same gate on both its MSDF
        // arms.
        shape = 0.0;
        if (msdf.w != 0.0)
        {
            shape = msdf_coverage(
                DsMsdfSample(rect, quad, 0.5 * scale, input.local),
                msdf.z);
        }
    }
    else
#endif
    {
    // The plain fill: a solid colour on a sharp box that nothing clips. The
    // commonest instance in every scene measured for epic #1441, and the one
    // the general path below charges the most for relative to what it draws —
    // a stroke branch it does not take, a gradient branch it does not take, and
    // a clip call whose loop runs zero times.
    //
    // **It is the general path's own arithmetic, not an approximation of it.**
    // With no clip range `DsClipCoverage` returns exactly 1.0, so the general
    // path computes `coverage(d, aa) * 1.0 * _DsShade.x` and this computes
    // `coverage(d, aa) * _DsShade.x` — the same product, since multiplying by
    // one is exact. The distance is computed from the same centre with the same
    // half-size, and the alpha is bound in the same order: floating-point
    // multiplication does not associate, so a different grouping would move the
    // last bit of a channel and the goldens with it.
    //
    // What it saves is what a literal zero radius lets the compiler fold:
    // `rounded_box_sdf`'s corner select and its radius arithmetic reduce before
    // the shader runs, which is why the distance is recomputed here rather than
    // the one below being reused.
    //
    // **No baked-vector condition, unlike `paint.wgsl`'s twin.** That shader
    // tests `in.shape == 0u` because a baked vector's silhouette IS its
    // coverage mask and its box says nothing about where it inks; this painter
    // refuses such a node outright — `FramePacker` reports `VectorField` and
    // emits no instance — so no fragment here can carry one.
    //
    // **No `discard`, also unlike that twin.** Returning early is what saves
    // the work; discarding a zero-coverage fragment as well would change what
    // the opaque and cutout classes do with it, and those two decide that in
    // their own fragment stages.
    if (kind == DS_KIND_FILL_SOLID && paint.w == 0u && all(_DsCorners == 0.0))
    {
        float2 plainHalf = quad.zw * 0.5;
        float plainD = rounded_box_sdf(
            input.local - (quad.xy + plainHalf), plainHalf, float4(0.0, 0.0, 0.0, 0.0));
        float plainCover = coverage(plainD, aa) * _DsShade.x;
        float4 plainColour = DsFixedRows(DS_KIND_FILL_SOLID, row).row0;
        return float4(plainColour.rgb, plainColour.a * plainCover);
    }

    // **The rounded box, computed only where a rounded box is what is drawn.**
    // `_DsCorners` carries the glyph's rectangle in ATLAS TEXELS on a text
    // instance, so on the text arm above this would evaluate `rounded_box_sdf`
    // against radii of a few hundred texels for a box a few document units
    // across — per fragment, in the one hot path text adds, for a value that
    // arm never reads. `paint.wgsl` computes it unconditionally because one
    // shader there serves every kind; here the text class serves exactly one.
    float2 halfSize = quad.zw * 0.5;
    float2 centre = quad.xy + halfSize;
    float d = rounded_box_sdf(input.local - centre, halfSize, _DsCorners);

    // **Compiled out for a document whose paint table interned no stroke**,
    // which is `DS_HAS_STROKES`. The set is a census of that table, taken at
    // the commit this frame draws, so no instance can name a stroke row in a
    // variant built without the arm.
    //
    // **What a frame that somehow held one would draw, and it is NOT what
    // `paint.wgsl` draws.** Here the instance falls into the fill arm below, and
    // `DsFixedRows` read `_DsPaints[solid base + row]` for it — but `row` on a
    // stroke instance names a row of the STROKE table, so this is another
    // table's row read as a colour, which is the failure class
    // `a_kind_this_shader_cannot_draw_is_black_not_another_tables_row` exists
    // for on the other painter. `paint.wgsl` reaches its final `else` and
    // discards instead, which
    // `crates/dashscene-gpu/tests/kind_set.rs::a_stroke_under_a_stroke_free_pipeline_draws_nothing`
    // pins. The difference is left standing rather than closed: matching it
    // needs a `kind == DS_KIND_STROKE` compare on the variant this story exists
    // to make cheap, for a state the kind set makes unreachable, and this
    // painter has no `force_kind_set` seam to reach it from a test either.
    //
    // **Both halves go together, and here they already are one branch**: this
    // arm carries the stroke's colour AND its coverage. `DsFixedRows` gates the
    // read of the stroke table with `DS_DRAWS_STROKES`, which on this path is 1
    // exactly where `DS_HAS_STROKES` is set.
#if DS_HAS_STROKES
    if (kind == DS_KIND_STROKE)
    {
        // The colour, then `(width, align, 0, 0)`.
        DsRows rows = DsFixedRows(DS_KIND_STROKE, row);
        colour = rows.row0;
        float4 params = rows.row1;
        shape = stroke_coverage(d, params.x, params.y, aa);
    }
    else
#endif
    {
        shape = coverage(d, aa);
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            DsRows rows = DsFixedRows(DS_KIND_FILL_GRADIENT, row);
            colour = DsGradientColour(row, rows.row0, rows.row1, quad, input.local);
        }
        else
        {
            colour = DsFixedRows(DS_KIND_FILL_SOLID, row).row0;
        }
    }
    }

    float cover = shape * DsClipCoverage(paint.z, paint.w, input.placed) * _DsShade.x;
    return float4(colour.rgb, colour.a * cover);
#endif
}

#endif // DASHSCENE_INSTANCE_INCLUDED
