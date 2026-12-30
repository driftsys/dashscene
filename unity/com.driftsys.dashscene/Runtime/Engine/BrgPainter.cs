// The engine painter: the committed tables drawn through BatchRendererGroup,
// for the two lit classes, and through `OrderedDrawPass`, for the overlay class
// and text (story #1448).
//
// **Everything under `Runtime/Engine/` references UnityEngine**, which is what
// separates it from the rest of `Runtime/`. R-E10's netstandard2.1 check cannot
// compile a Unity-referencing type, so this directory is checked by a Unity
// editor instead — `docs/decisions/r-e10-is-checked-in-two-halves.md`, and
// `just unity-editor` is the recipe. Nothing that can be written without the
// engine belongs here: what the picture IS lives in `Runtime/FramePacker.cs`,
// where a check with no editor can execute it.
//
// **The lease does not cross into the culling callback.** Issue #1267 measured
// `OnPerformCulling` on Unity's main thread, so acquiring inside it is allowed
// — and this painter does not, because it does not need to. `Draw` packs the
// borrowed tables into arrays this object owns and the caller's lease can end
// the moment `Draw` returns. Whoever later moves that read into the callback
// inherits the rule the lease's own remarks state: release after Unity
// completes the `JobHandle`, not on return from the callback, because the
// workers are still reading the borrowed rows when the callback returns.

using System;
using System.Collections.Generic;
using Unity.Collections;
using Unity.Collections.LowLevel.Unsafe;
using Unity.Jobs;
using UnityEngine;
using UnityEngine.Rendering;

namespace Driftsys.Dashscene
{
    /// Which rung of `docs/decisions/unity-painter-uses-brg.md` D3's ladder the
    /// painter is on.
    ///
    /// **Read from Unity rather than inferred** — D4. The value comes from
    /// `BatchRendererGroup.BufferTarget`, taken in a process that has a
    /// graphics device, which is R-E14.
    public enum BrgRung
    {
        /// Rung 1, instance data in a storage buffer. `RawBuffer`.
        RawBuffer,

        /// Rung 1, under the window and alignment the device reports.
        /// `ConstantBuffer`.
        ConstantBuffer,

        /// Rung 3 — instanced draws without BatchRendererGroup.
        /// `UnsupportedByUnderlyingGraphicsApi`.
        ///
        /// **The painter draws nothing on it.** `OrderedDrawPass` does not
        /// depend on BatchRendererGroup, so it is this rung's mechanism, but
        /// the painter does not take it here: it reports this rung and draws
        /// nothing on either path rather than pretending to be on rung 1
        /// (D3's amendment of story #1448; issue #1490 is the debt).
        /// Descending below rung 1 is D3's trigger to raise the R-T4 conflict.
        InstancedWithoutBrg,
    }

    /// The painter could not be constructed, or could not draw.
    ///
    /// Separate from `DashsceneException`, which carries a `DsStatus` from the
    /// C ABI: nothing here comes from the library.
    public class DashscenePainterException : Exception
    {
        internal DashscenePainterException(string message)
            : base(message)
        {
        }
    }

    /// Draws committed dashscene frames.
    ///
    /// **Two paths, chosen per instance.** A lit class's nodes are drawn
    /// through `BatchRendererGroup`; the overlay class's nodes and every glyph
    /// are drawn by `OrderedDrawPass`, one draw per run in document order —
    /// [`PathFor`] and [`TextPath`] say which. The group is built for every
    /// class, and its rung decides whether the painter draws at all.
    ///
    /// One painter draws one document with one material class. Create it after
    /// the runtime and before the first `Draw`; dispose it before the runtime.
    public sealed class BrgPainter : IDisposable
    {
        /// Bytes one instance occupies across the five per-instance properties.
        ///
        /// Five `float4`-sized properties. The same eighty bytes the lean
        /// painter's `Instance` occupies, which is not a coincidence: the
        /// layouts are the same because the pictures are meant to be.
        ///
        /// **Stated a second time as words, in `Runtime/StreamLayout.cs`**,
        /// which is where a gate can execute it — nothing compiles this file.
        /// The two are held to each other by `unity/package-gate`'s
        /// `dirty_range_upload`.
        private const int BytesPerInstance = 5 * 16;

        /// The property ids the per-frame binding uses, resolved once.
        ///
        /// **`Material.SetBuffer(string, …)` hashes the name on every call**,
        /// and [`BindHeap`] makes six of those calls per material on a frame it
        /// runs on, plus one more for each text material — so an overlay painter
        /// with a cascade of four faces, which has twenty-three class materials
        /// and twelve text materials, would pay 222 name lookups, where the
        /// process-wide binding paid five. R-T4 bounds what a frame may spend, and this is
        /// the same `Shader.PropertyToID` the metadata builders below already
        /// use.
        ///
        /// **Static, and what makes that safe is the order rather than the
        /// storage.** This class declares no static constructor, so it is
        /// `beforefieldinit` and the runtime may run the initializer at any
        /// point up to the first static access — which is the constructor's,
        /// on the host's thread. `OnPerformCulling` touches a static of this
        /// class too — the generic `Malloc` — and could therefore trigger it
        /// from a job thread; it cannot run first, because a `BatchRendererGroup`
        /// exists only once a painter has been constructed.
        /// `Shader.PropertyToID` needs no graphics device, which is why a
        /// rung-3 painter can be constructed with these already resolved.
        private static readonly int PaintsId =
            Shader.PropertyToID(PaintMaterialProperties.Paints);
        private static readonly int ClipBoxesId =
            Shader.PropertyToID(PaintMaterialProperties.ClipBoxes);
        private static readonly int StrokesId =
            Shader.PropertyToID(PaintMaterialProperties.Strokes);
        private static readonly int ExtentsId =
            Shader.PropertyToID(PaintMaterialProperties.Extents);
        private static readonly int ScalarsId =
            Shader.PropertyToID(PaintMaterialProperties.Scalars);
        private static readonly int GlyphsId =
            Shader.PropertyToID(PaintMaterialProperties.Glyphs);
        private static readonly int CutoffId =
            Shader.PropertyToID(PaintMaterialProperties.Cutoff);
        private static readonly int AtlasId =
            Shader.PropertyToID(PaintMaterialProperties.Atlas);
        private static readonly int GradientStripId =
            Shader.PropertyToID(PaintMaterialProperties.GradientStrip);
        private static readonly int InstancesId =
            Shader.PropertyToID(OrderedDrawProperties.Instances);

        /// The path a glyph takes in every painter, whatever its class.
        ///
        /// **Decided in `Runtime/DrawRouting.cs`**, where `unity/ffi-check`
        /// executes it: text is not a `MaterialClass` and is always blended,
        /// so it takes the ordered path.
        public const DrawPath TextPath = DrawRouting.TextPath;

        /// The keyword that selects the procedural variant of the two blended
        /// shaders: no mesh, the corner from the vertex id, the instance row
        /// from `_DsInstances`. Declared `multi_compile_local` in both.
        private const string ProceduralKeyword = "DASHSCENE_PROCEDURAL";

        /// Words one instance occupies in the `_DsInstances` buffer: the five
        /// streams interleaved, Quad, Corners, Shade, Pivot and Paint, four
        /// words each — the 80-byte `DsInstance` the shading reads.
        private const int OrderedRowWords = DrawRouting.OrderedRowWords;

        /// The Unity layer a document draws on, on both paths.
        ///
        /// **One constant for the two filters.** The culling callback's
        /// `BatchFilterSettings.layer` puts every command on it, so a camera
        /// whose `cullingMask` excludes it draws none of the document;
        /// `OrderedDrawPass` tests the same mask with the same constant, so a
        /// camera that culls the document's layer — a stacked overlay camera,
        /// say — does not draw the ordered runs either.
        internal const int DocumentLayer = 0;

        /// The strip's width in texels, which `dashpaint::gradient_strip`
        /// fixes.
        ///
        /// Not read from the slice: the stride below is what the library
        /// reports and this is what the texture is created at, and a build
        /// whose two disagreed would be uploading rows of one width into a
        /// texture of another. `StripRowBytes` is what holds them together.
        private const int StripWidth = 256;

        /// One baked row's size in bytes: [`StripWidth`] texels of RGBA8.
        ///
        /// **Compared against `DsSlice.Stride` before any byte is read**, which
        /// is R-E17's rule applied to a slice that does not travel in `DsFrame`
        /// and so is not covered by `FrameLease.ValidateStrides`. A library
        /// that baked a wider row would otherwise be read at this width and
        /// draw every gradient's colours shifted along `t`.
        private const int StripRowBytes = StripWidth * 4;

        /// Bytes of shared, non-per-instance data at the head of every window:
        /// a zero `float4` and the two transforms.
        ///
        /// **The first sixteen bytes must be zero.** A metadata value of 0
        /// addresses byte 0, and that is what a property Unity asks for and
        /// this painter does not supply resolves to.
        private const int HeadBytes = 16 + 48 + 48;

        /// R-E20's bound, and a literal because it is one: the SRP core shader
        /// library declares `DOTSVisibleData unity_DOTSVisibleInstances[256]`
        /// against `kBRGVisibilityUBOShaderArraySize`, so it is a property of
        /// the shader rather than of the adapter — unlike R-E15's two, which
        /// are read from the running device below.
        private const int MaxInstancesPerDrawCommand = 256;

        private readonly FramePacker _packer = new FramePacker();
        private readonly MaterialClass _materialClass;

        private BatchRendererGroup _brg;

        /// The class materials, indexed by `DrawRouting.ClassMaterialAt`: for an
        /// overlay painter two general ones, without clip code and with the
        /// clip loop, and one per [`OrderedClip`] for each other program.
        ///
        /// **All made in the constructor**, so [`BindHeap`]'s next run covers
        /// every one of them: a material made when a document first draws its
        /// kind would draw from unbound tables. A lit painter has a general one
        /// alone, and `DrawRouting.ClassMaterials` says so. Empty on rung 3 and
        /// after [`Dispose`].
        private Material[] _classMaterials = Array.Empty<Material>();
        private Mesh _mesh;
        private BatchMeshID _meshId;
        private BatchMaterialID _materialId;

        /// Allocated GPU buffer storage in bytes and objects.
        public (long Bytes, int Count) CreatedBuffers
        {
            get
            {
                long bytes = 0;
                int count = 0;
                AddBuffer(_instanceBuffer, ref bytes, ref count);
                AddBuffer(_paintBuffer, ref bytes, ref count);
                AddBuffer(_clipBuffer, ref bytes, ref count);
                AddBuffer(_strokeBuffer, ref bytes, ref count);
                AddBuffer(_extentBuffer, ref bytes, ref count);
                AddBuffer(_glyphBuffer, ref bytes, ref count);
                AddBuffer(_orderedBuffer, ref bytes, ref count);
                return (bytes, count);
            }
        }

        private static void AddBuffer(GraphicsBuffer buffer, ref long bytes, ref int count)
        {
            if (buffer == null || !buffer.IsValid()) return;
            bytes += (long)buffer.count * buffer.stride;
            count++;
        }

        /// Atlas sheets and gradient strip storage in bytes and objects.
        public (long Bytes, int Count) CreatedTextures
        {
            get
            {
                long bytes = 0;
                int count = 0;
                foreach (var texture in _atlasTextures)
                    AddTexture(texture, ref bytes, ref count);
                AddTexture(_stripTexture, ref bytes, ref count);
                return (bytes, count);
            }
        }

        private static void AddTexture(Texture2D texture, ref long bytes, ref int count)
        {
            if (texture == null) return;
            bytes += (long)UnityEngine.Experimental.Rendering.GraphicsFormatUtility
                .ComputeMipmapSize(texture.width, texture.height, texture.graphicsFormat);
            count++;
        }

        private GraphicsBuffer _instanceBuffer;
        private GraphicsBuffer _paintBuffer;
        private GraphicsBuffer _clipBuffer;
        private GraphicsBuffer _strokeBuffer;
        private GraphicsBuffer _extentBuffer;
        private GraphicsBuffer _glyphBuffer;

        /// The document's MSDF sheets, or [`TextAtlasSet.Empty`] until a host
        /// installs them.
        ///
        /// **`Empty` and not `null`**, so `Draw` has one shape to hand the
        /// packer: a document with no text and a host that has not called
        /// [`SetAtlases`] produce the same picture, and only the second is a
        /// mistake worth reporting — which `PackDiagnostic.GlyphRun` does, and
        /// only when the frame actually carries runs.
        private TextAtlasSet _atlases = TextAtlasSet.Empty;

        /// One texture per atlas, in atlas order, and three materials per atlas,
        /// one for each [`OrderedClip`], indexed by
        /// `DrawRouting.TextMaterialAt`.
        ///
        /// **Materials per sheet rather than per class.** A texture is a
        /// per-material binding, so a document naming two faces needs separate
        /// materials over one shader, and [`CutRuns`] cuts a run where an
        /// instance's atlas picks a different one.
        ///
        /// **None is registered with the group.** Text takes the ordered path
        /// in every painter ([`TextPath`]), so no draw command names a text
        /// material.
        private Texture2D[] _atlasTextures = Array.Empty<Texture2D>();
        private Material[] _textMaterials = Array.Empty<Material>();

        /// Whether [`SetAtlases`] has been called since the last [`Draw`].
        ///
        /// **What tells a set installed FOR this document from one left over
        /// from the last.** `DsFrame.DocumentReplaced` says a load has happened
        /// and is cleared by the acquire that reports it, so it cannot say
        /// which side of that load a set came from — and the order the package
        /// documents puts the install on the reporting frame itself. This bit
        /// is what makes the drop in [`Draw`] fire on a stale set and not on a
        /// fresh one.
        private bool _atlasesInstalledSinceDraw;

        private BatchID[] _batches = Array.Empty<BatchID>();
        private int _batchCount;

        /// How many draw commands the last [`Draw`] laid out.
        ///
        /// Computed once per frame, equal to the number of instances that take
        /// the BatchRendererGroup path — every node instance of a lit painter,
        /// and none of an overlay painter, which registers no batch — and read
        /// by every camera's culling callback. It has to be exactly what the
        /// emission loop produces: Unity allocates the command array from it
        /// and that loop writes into it.
        private int _commandCount;

        /// Whether the short-frame warning has been reported.
        ///
        /// Latched: `OnPerformCulling` runs per camera per frame, and the
        /// condition it reports persists until a `Draw` completes.
        private bool _reportedShortFrame;

        private int _instancesPerBatch;
        private int _batchStrideBytes;

        /// The pieces one dirty range cuts into, and the word ranges one piece
        /// uploads.
        ///
        /// **Reused across frames and never returned**, so a partial commit
        /// allocates nothing — the allocation half of R-T4, which the ranged
        /// upload would otherwise give back on every frame it saves a transfer
        /// on. `StreamLayout` writes into them rather than answering with a
        /// list of its own for the same reason.
        private readonly List<(int Batch, int Row, int Rows)> _pieces =
            new List<(int Batch, int Row, int Rows)>();

        private readonly List<(int First, int Count)> _wordRanges =
            new List<(int First, int Count)>();

        /// How many words and how many calls the last [`UploadInstances`] sent.
        private int _uploadedWords;
        private int _uploads;

        /// The generation whose rows the instance buffer holds, once one has
        /// been uploaded.
        ///
        /// **The packer's own bookkeeping is not enough**, and the difference is
        /// not hypothetical: `Draw` packs, then uploads the strip, applies the
        /// kind set and uploads the heap, and any of those can throw. A host
        /// that caught that and drew again would have a packer holding commit N
        /// and a device holding N-1 — and the next commit's dirty ranges are a
        /// delta against N, so every row that moved in N would never be sent.
        /// `dashscene-gpu` keeps this on the upload side for the same reason.
        private ulong _uploadedGeneration;

        private bool _haveUploaded;

        /// The document-to-world the batch heads in `_staging` were written
        /// with, once any have been.
        ///
        /// **[`DocumentToWorld`] is the host's, not the commit's**, and that is
        /// what makes this a field rather than an assumption. A ranged upload
        /// rewrites instance rows and leaves every batch head alone; the head
        /// is where the two transforms live. So a host that repositioned the
        /// document and then drew a commit the other conditions admit would
        /// keep drawing at the previous transform, with nothing reporting it,
        /// until a growth or a full pack happened to rewrite the heads.
        ///
        /// **Compared with Unity's `Matrix4x4` equality, which is
        /// approximate.** `Vector4`'s `==` is a squared-magnitude test
        /// against an epsilon, so a transform that differs by less than that
        /// does NOT force a whole upload. That is the right answer rather than
        /// a tolerated one: a difference too small for that test is a
        /// difference too small to move a pixel, and an exact comparison would
        /// spend a whole upload on the last bit of a float.
        private Matrix4x4 _stagedToWorld;

        private bool _haveStagedHead;

        private uint[] _staging = Array.Empty<uint>();

        /// The runs the ordered pass draws, cut by [`CutRuns`] on every
        /// [`Draw`] and read by `OrderedDrawPass` when a camera records.
        ///
        /// **Kept between draws**, so a frame the host skips redraws the last
        /// runs, as the culling callback re-emits the last commands. Reused,
        /// so a steady document allocates nothing here.
        private readonly List<OrderedRun> _runs = new List<OrderedRun>();

        /// The runs `DrawRouting.CutRuns` cut, each naming its material by key,
        /// program and clip state, which [`CutRuns`] turns into [`_runs`]. Reused, for the
        /// same reason.
        private readonly List<KeyedRun> _keyedRuns = new List<KeyedRun>();

        /// The block every ordered draw of this painter carries: the
        /// `_DsInstances` buffer, set when the buffer is created, and the
        /// first instance, set by the pass before each draw.
        ///
        /// **On the block rather than on the materials**, so the instance rows
        /// are not part of the heap binding and a reallocation of this buffer
        /// does not move [`HeapBindCount`].
        private readonly MaterialPropertyBlock _orderedBlock = new MaterialPropertyBlock();

        /// The document-to-world the last [`Draw`] cut its runs under, which
        /// the pass draws them with. The batch heads carry the same matrix as
        /// `unity_ObjectToWorld` on the BRG path, so both paths place a quad at
        /// the same pixels.
        private Matrix4x4 _orderedSheet = Matrix4x4.identity;

        /// The interleaved instance rows the procedural variant reads, and the
        /// array they are staged in, [`OrderedRowWords`] words a row.
        private GraphicsBuffer _orderedBuffer;
        private uint[] _orderedStaging = Array.Empty<uint>();

        /// What the ordered buffer holds, for the ranged decision — the same
        /// two readings [`_uploadedGeneration`] and [`_haveUploaded`] are for
        /// the BRG buffer, and for the same reason.
        private ulong _uploadedOrderedGeneration;
        private bool _haveUploadedOrdered;

        /// How many words and how many calls the last [`UploadOrdered`] sent.
        private int _orderedWords;
        private int _orderedUploads;
        private float[] _paintStaging = Array.Empty<float>();
        private float[] _clipStaging = Array.Empty<float>();
        private float[] _strokeStaging = Array.Empty<float>();
        private float[] _extentStaging = Array.Empty<float>();
        private float[] _glyphStaging = Array.Empty<float>();

        /// How many live floats each heap table's last upload carried, or -1
        /// where the buffer behind it was (re)created and holds nothing this
        /// painter wrote.
        ///
        /// **One field per table rather than five slots of an `int[]`**, and
        /// named after the staging arrays above them. Five `int`s addressed by
        /// position are transposed by any edit that reorders or adds an
        /// `Upload` call, and every slot has the same type, so nothing would
        /// report it — the paint table's count would silently answer for the
        /// clip table's.
        private int _uploadedPaintFloats = -1;

        /// See [`_uploadedPaintFloats`].
        private int _uploadedClipFloats = -1;

        /// See [`_uploadedPaintFloats`].
        private int _uploadedStrokeFloats = -1;

        /// See [`_uploadedPaintFloats`].
        private int _uploadedExtentFloats = -1;

        /// See [`_uploadedPaintFloats`].
        private int _uploadedGlyphFloats = -1;

        /// The baked gradient strip, one row per gradient row of the paint
        /// heap.
        ///
        /// Held rather than rebuilt: `dashpaint` bakes it on the commit whose
        /// gradient rows changed, and this painter copies those rows on the
        /// frame that reports a new generation.
        private Texture2D _stripTexture;

        /// The bake [`_stripTexture`] holds, and whether it holds one at all.
        ///
        /// **A separate bool rather than a sentinel generation.** The
        /// generation is counted within one arena's commit chain, so a replaced
        /// document starts again and its 1 can follow the old document's 1 —
        /// there is no value of it that means "nothing uploaded".
        private ulong _stripGeneration;

        private bool _stripUploaded;

        /// [`_stripTexture`]'s height, which the shading divides a gradient row
        /// index by.
        ///
        /// **At least one.** A document with no gradient still binds a
        /// placeholder row, because a shader that declares a texture must have
        /// one bound, and a zero here would divide by nothing.
        ///
        /// **A field rather than a read of `_stripTexture.height`, and the
        /// reason is the same one the property ids above have.** `Texture.height`
        /// is an extern property — a native call — and [`Scalars`] is evaluated
        /// twice on a frame that binds: once in [`UploadHeap`] to compare
        /// against what was last bound, and once in [`BindHeap`] to bind it.
        /// The two must also agree, and a value read from the texture between
        /// them would agree only while nothing had replaced it.
        private int _stripRows = 1;

        /// The kind-set bits the class materials' keywords were last set from,
        /// and whether they were ever set.
        ///
        /// **The bool is not redundant with a sentinel.** Zero is a real set —
        /// a document that neither clips nor strokes — so a painter that had
        /// never applied one and one whose document reports zero would be
        /// indistinguishable. A text material takes no keyword from these bits,
        /// so a new atlas set clears neither field.
        ///
        /// [`CutRuns`] reads the clip bit too, for the runs of a frame that is
        /// cut by material key alone.
        private uint _kindSet;

        private bool _kindSetApplied;

        /// Whether the heap binding no longer describes what the materials
        /// should read.
        ///
        /// **True at construction**, so the first [`Draw`] binds: nothing is
        /// bound before it, and a flag that started clear would leave every
        /// material reading an unbound `StructuredBuffer` until the first
        /// reallocation happened to raise it.
        private bool _heapBindingPending = true;

        /// The scalars the last [`BindHeap`] bound.
        ///
        /// **Compared rather than assumed constant.** The anti-aliasing width
        /// moves with the drawable extent and the gradient base whenever the
        /// paint table interns a new solid, and neither reallocates anything —
        /// so a binding refreshed only on reallocation shades a resized
        /// document at the previous size's edge width.
        private Vector4 _boundScalars;

        private float _cutoff = 0.5f;
        private Bounds _globalBounds = new Bounds(Vector3.zero, Vector3.one * 10000.0f);
        private PackDiagnostics _lastDiagnostics;
        private bool _disposed;

        /// The pipeline instance R-E5 was last decided against, so the warning
        /// is reported once per instance rather than once per frame.
        ///
        /// **An instance rather than a `bool`, because the global is per
        /// instance.** URP assigns it in each pipeline instance's constructor,
        /// so a host that assigns a different render pipeline asset gets a
        /// fresh instance and a freshly assigned global. A quality-level switch
        /// does so only when the level names a different asset; naming the same
        /// one reconstructs nothing, and this then correctly says nothing. A
        /// latched `bool` would report the old, correct verdict once and stay
        /// silent when a new asset turned the batcher off — the painter would
        /// then draw nothing, for a reason it had already decided not to
        /// mention.
        ///
        /// Only identity is ever read from this, never a member, so a disposed
        /// pipeline here is harmless to correctness. It is still a strong
        /// reference to an instance this painter does not own, so `Dispose`
        /// clears it: a painter kept alive after its last `Draw` would
        /// otherwise be the last thing rooting a pipeline the host has
        /// replaced.
        private RenderPipeline _batcherReportedFor;

        /// The rung this painter is on, read from Unity at construction.
        public BrgRung Rung { get; }

        /// The window size the device reports, in bytes, or 0 under
        /// `RawBuffer`, which has no window.
        ///
        /// R-E15 requires this to be read from the running device and never
        /// compared against a literal. On the one adapter measured — Apple M3,
        /// Metal — the target was `RawBuffer`, so that adapter does not
        /// exercise this at all.
        public int ConstantBufferWindowBytes { get; }

        /// The window alignment the device reports, in bytes, or 0 under
        /// `RawBuffer`.
        public int ConstantBufferAlignmentBytes { get; }

        /// How many instances the last [`Draw`] emitted.
        public int InstanceCount { get; private set; }

        /// How many of the last pack's instances take the BatchRendererGroup
        /// path, counted in [`Draw`] right after [`InstanceCount`] is set.
        ///
        /// **Counted over the pack, not over `_batchCount`**, which is what
        /// the culling callback's short-frame report exists to distrust: a
        /// `Draw` that threw before `UploadInstances` grew the batches leaves
        /// them shorter than this frame's pack.
        private int _brgPathInstances;

        /// What the last [`Draw`] sent to the instance buffer.
        ///
        /// **`Uploads` and `Words` are counted as the writes happen.** Every
        /// write goes through [`UploadRows`], which counts both, so a version
        /// that took the ranged branch and then sent the whole array reports
        /// the whole array's word count — a reading a gate can fail on rather
        /// than a claim the painter makes about itself. `Rows` is that count
        /// divided by the words a row occupies on the ranged path, and the live
        /// instance count on the whole one, which `InstanceUpload.Rows` states
        /// and a gate has to read before comparing the two kinds.
        public InstanceUpload LastUpload { get; private set; }

        /// Whether the heap binding is stale and the next [`Draw`] will redo
        /// it.
        ///
        /// **Read by the render gate**, which is where the consequence is
        /// observed: a settled scene that keeps rebinding is not settled, and
        /// a flag left raised is the same cost as no flag at all. True before
        /// the first draw, because nothing is bound then.
        public bool HeapBindingPending
        {
            get { return _heapBindingPending; }
        }

        /// How many times [`BindHeap`] has run on this painter.
        ///
        /// **A count rather than a bool, because the property is a rate.**
        /// Story #1445's gate drives sixty frames over a static document and
        /// asks that this moves once for the first draw and once more for a
        /// changed drawable extent — a bool could not tell "bound on the two
        /// frames that needed it" from "bound on all sixty".
        public int HeapBindCount { get; private set; }

        /// Which `DS_HAS_*` keywords are enabled on one of this painter's
        /// general class materials, in [`KindSetKeywords.KeywordsFor`]'s bit
        /// order.
        ///
        /// **The one whose set is the document's kind set.** A lit painter has
        /// one class material and this is it. An overlay painter has two general
        /// ones, with and without the clip loop, and this is the one that the
        /// document's clip bit names. The nodes of a frame that is cut by material
        /// key alone draw with it. The other class materials do not carry the
        /// document's set, and [`KindSetKeywordAgreement`] reads all of them.
        ///
        /// **Read back from the material, not reported from the field the
        /// painter set.** What decides which variant a fragment runs is the
        /// material's own keyword state, and every step between the bits and
        /// that state can be wrong on its own: a mapping that named the wrong
        /// keyword, an `ApplyKindSet` that never ran, a `LocalKeyword` the
        /// shader does not declare. A property answering from `_kindSet` would
        /// agree with the painter about all three.
        ///
        /// **Read by the render gate**, which is where the consequence is
        /// observed: a document that clips, shaded through the variant with the
        /// clip loop removed, draws ink outside the region that clips it, and
        /// `Material.EnableKeyword` on a keyword no shader declares selects
        /// nothing and reports nothing.
        ///
        /// Empty before the first [`Draw`], and empty for a document that
        /// neither clips nor strokes — which is the fast path rather than a
        /// failure.
        public string[] EnabledKindSetKeywords()
        {
            if (_classMaterials.Length == 0)
            {
                return Array.Empty<string>();
            }

            var general = PathFor(_materialClass) == DrawPath.Ordered
                ? _classMaterials[DrawRouting.ClassMaterialAt(
                    OrderedProgram.General, KindSetKeywords.ClipStateOf(_kindSet))]
                : _classMaterials[0];
            var all = KindSetKeywords.KeywordsFor(KindSetKeywords.Known);
            var enabled = new string[all.Length];
            var count = 0;
            for (var i = 0; i < all.Length; i++)
            {
                if (Declares(general, all[i], out var keyword)
                    && general.IsKeywordEnabled(keyword))
                {
                    enabled[count++] = all[i];
                }
            }

            Array.Resize(ref enabled, count);
            return enabled;
        }

        /// How many materials this painter has, and how many of them do not
        /// carry the keywords of their own program and clip state for the kind
        /// set `bits`.
        ///
        /// **[`EnabledKindSetKeywords`] reads one general class material, and
        /// that leaves the others unread by anything.** On the ordered path
        /// [`SetClipState`] sets the clip keywords when a material is made. A
        /// material with a clip loop it should not have draws the same picture,
        /// up to the rounding that `docs/design/unity-csharp-host.md` states
        /// under "Two draw paths". One without the clip code it should have draws outside the region that
        /// clips it, but only in a document with an instance that a box cuts.
        ///
        /// **The keyword that selects a program is compared too** (story
        /// #1504). A material of one kind without it draws with the general
        /// program. A solid or a gradient then costs more and looks the same, so
        /// no picture shows it. A stroke then draws as its node's
        /// fill, because that material never has `DS_HAS_STROKES`.
        ///
        /// `bits` is the caller's reading of `DashsceneRuntime.KindSet`, not
        /// this painter's own field, so a painter that applied no set fails.
        ///
        /// `Compared` counts every material, so a reader can see whether any
        /// text material was in scope at all.
        public (int Compared, int Disagreeing) KindSetKeywordAgreement(uint bits)
        {
            var compared = 0;
            var disagreeing = 0;
            for (var i = 0; i < _classMaterials.Length; i++)
            {
                compared++;
                if (!CarriesKeywordsOf(
                    _classMaterials[i],
                    bits,
                    PathFor(_materialClass),
                    DrawRouting.ProgramAt(i),
                    DrawRouting.ClassClipAt(i)))
                {
                    disagreeing++;
                }
            }
            for (var i = 0; i < _textMaterials.Length; i++)
            {
                compared++;
                if (!CarriesKeywordsOf(
                    _textMaterials[i],
                    bits,
                    TextPath,
                    OrderedProgram.General,
                    DrawRouting.TextClipAt(i)))
                {
                    disagreeing++;
                }
            }
            return (compared, disagreeing);
        }

        /// How many of the last [`Draw`]'s ordered runs name each program, how
        /// many name each state with clip code, and how many draw with a
        /// material that does not carry the keywords of the run's own program
        /// and clip state for the kind set `bits`. The last two are the vertices of
        /// one instance, added up over the runs of the stroke program, and over the
        /// other runs.
        ///
        /// [`KindSetKeywordAgreement`] reads the materials, and this reads
        /// which of them each run draws with. A solid or a gradient run given
        /// the general material looks the same, and so does a run given a clip
        /// loop it does not need, up to that rounding.
        ///
        /// **For a test.** Nothing in this package calls it, and it allocates.
        public (
            int Disagreeing,
            int General,
            int Solid,
            int Square,
            int Linear,
            int Radial,
            int Angular,
            int Diamond,
            int Stroke,
            int OneBox,
            int Loop,
            int StrokeVertices,
            int OtherVertices) OrderedRunAgreement(uint bits)
        {
            var disagreeing = 0;
            var strokeVertices = 0;
            var otherVertices = 0;
            var clips = new int[(int)OrderedClip.Loop + 1];
            var runs = new int[(int)OrderedProgram.Stroke + 1];
            for (var r = 0; r < _runs.Count; r++)
            {
                var run = _keyedRuns[r];
                runs[(int)run.Program]++;
                clips[(int)run.Clip]++;
                if (run.Program == OrderedProgram.Stroke)
                {
                    strokeVertices += _runs[r].Vertices;
                }
                else
                {
                    otherVertices += _runs[r].Vertices;
                }
                if (!CarriesKeywordsOf(
                    _runs[r].Material, bits, DrawPath.Ordered, run.Program, run.Clip))
                {
                    disagreeing++;
                }
            }
            return (
                disagreeing,
                runs[(int)OrderedProgram.General],
                runs[(int)OrderedProgram.Solid],
                runs[(int)OrderedProgram.Square],
                runs[(int)OrderedProgram.Linear],
                runs[(int)OrderedProgram.Radial],
                runs[(int)OrderedProgram.Angular],
                runs[(int)OrderedProgram.Diamond],
                runs[(int)OrderedProgram.Stroke],
                clips[(int)OrderedClip.OneBox],
                clips[(int)OrderedClip.Loop],
                strokeVertices,
                otherVertices);
        }

#if DASHSCENE_RENDER_GATE
        /// A cut that a document of the render gate does not ask for.
        ///
        /// **In no build but that gate's player**, which defines
        /// `DASHSCENE_RENDER_GATE`. The general program draws a node of a known
        /// kind only in a frame that `DrawRouting.CutRuns` cuts by material key
        /// alone. That needs more than `DrawRouting.MostOrderedRuns` runs or an
        /// [`EdgeWidth`] below `DrawRouting.LeastEdgeWidth`. None of the
        /// gate's documents has as many runs, and the gate draws one frame with
        /// such a width. None has a gradient or a glyph that needs the clip loop
        /// at a usual width either.
        public enum GateCut
        {
            /// The painter's own cut.
            None,

            /// The cut by material key alone: every run names the general
            /// program and has the clip state of the document. The glyph program
            /// still draws the glyphs.
            General,

            /// The same, with the clip state of a document that names no clip
            /// box, so nothing is clipped.
            GeneralWithoutClips,

            /// The painter's own cut, with the clip loop for each run that has
            /// the code for one clip box.
            LoopForOneBox,

            /// The painter's own cut, with the general program for each stroke run,
            /// which draws a stroke with a quad over its whole box and not with a ring
            /// round its empty middle. That program has
            /// no code for one clip box, so a stroke run with it takes the loop.
            FullQuadStrokes,
        }

        /// The cut that the next [`Draw`] makes.
        public GateCut CutForGate { get; set; }
#endif

        /// Whether `material` has on exactly the keywords that `program`, `clip`
        /// and the kind set `bits` name on `path`, of the ones its shader
        /// declares.
        ///
        /// A keyword the shader does not declare cannot disagree: `Text.shader`
        /// declares no `DS_HAS_STROKES`, only `UnlitOverlay.shader` the ones
        /// that select a program, and a lit shader no `DS_ONE_CLIP_BOX`.
        /// [`EnableProgram`] throws in the constructor when that shader lacks
        /// one, and [`SetClipState`] throws for the two clip keywords.
        private static bool CarriesKeywordsOf(
            Material material, uint bits, DrawPath path, OrderedProgram program, OrderedClip clip)
        {
            var expected = KindSetKeywords.KeywordsFor(bits, path, program, clip);
            foreach (var name in KindSetKeywords.KeywordsFor(KindSetKeywords.Known))
            {
                if (Declares(material, name, out var keyword)
                    && material.IsKeywordEnabled(keyword) != (Array.IndexOf(expected, name) >= 0))
                {
                    return false;
                }
            }

            if (Declares(material, KindSetKeywords.OneClipBox, out var oneBox)
                && material.IsKeywordEnabled(oneBox)
                    != (Array.IndexOf(expected, KindSetKeywords.OneClipBox) >= 0))
            {
                return false;
            }

            foreach (OrderedProgram other in Enum.GetValues(typeof(OrderedProgram)))
            {
                var name = KindSetKeywords.ProgramKeyword(other);
                if (name != null
                    && Declares(material, name, out var keyword)
                    && material.IsKeywordEnabled(keyword) != (other == program))
                {
                    return false;
                }
            }
            return true;
        }

        /// What the last [`Draw`] was handed and did not draw.
        public PackDiagnostics Diagnostics => _lastDiagnostics;

        /// The runs `OrderedDrawPass` draws for this painter, in draw order.
        internal List<OrderedRun> OrderedRuns => _runs;

        /// The block `OrderedDrawPass` draws this painter's runs with.
        internal MaterialPropertyBlock OrderedBlock => _orderedBlock;

        /// The matrix `OrderedDrawPass` places this painter's sheet with.
        internal Matrix4x4 OrderedSheet => _orderedSheet;

        /// The path a painter of class `c` draws its node instances on.
        ///
        /// **Decided in `Runtime/DrawRouting.cs`**, where `unity/ffi-check`
        /// executes every arm: the overlay class takes the ordered path, the
        /// two lit classes BatchRendererGroup, and an unknown class throws.
        public static DrawPath PathFor(MaterialClass c)
        {
            return DrawRouting.PathFor(c);
        }

        /// Document space to world space.
        ///
        /// The document's own units, with y increasing downwards. The identity
        /// puts one document unit on one world unit with the document's origin
        /// at the world origin and its y axis pointing down, which is what a
        /// camera looking along +z sees upright.
        public Matrix4x4 DocumentToWorld { get; set; } = Matrix4x4.identity;

        /// The width, in document units, over which an anti-aliased edge ramps.
        ///
        /// One device pixel, expressed in the document's own units — so a
        /// document drawn at twice the scale halves this. Passed to the shader
        /// rather than taken from `fwidth`, because the layer-2 conformance
        /// harness that checks the same arithmetic has no derivatives at all.
        ///
        /// **Zero or less is a hard edge**, and a width below zero also draws each
        /// quad smaller by it. An overlay painter draws its nodes with the general
        /// program in a frame whose width is below 1e-4
        /// (`DrawRouting.LeastEdgeWidth`), which costs more GPU time. The next
        /// [`Draw`] with a usual width has the program of each kind again.
        public float EdgeWidth { get; set; } = 1.0f;

        /// The coverage below which [`MaterialClass.LitCutout`] discards a
        /// fragment.
        ///
        /// Ignored by the other two classes, and set on the material rather
        /// than per instance: nothing on boundary B varies it per node, and a
        /// per-instance property costs sixteen bytes on every instance whether
        /// or not it differs between them.
        public float Cutoff
        {
            get => _cutoff;
            set
            {
                _cutoff = value;
                // Applied here as well as at construction, so a host that sets
                // this after the painter exists does not have to know that the
                // material was already made.
                //
                // The general one: a cutout painter has no other.
                if (_classMaterials.Length > 0)
                {
                    _classMaterials[0].SetFloat(CutoffId, value);
                }
            }
        }

        /// The world-space bounds the group is culled against.
        ///
        /// Generous on purpose: a document is a flat sheet and this painter
        /// does not compute its extent per commit. A host that knows better
        /// sets it — and the setter applies it, which a plain auto-property
        /// would not: `SetGlobalBounds` is a call, so a value assigned after
        /// construction would otherwise be recorded and never reach Unity.
        public Bounds GlobalBounds
        {
            get => _globalBounds;
            set
            {
                _globalBounds = value;
                _brg?.SetGlobalBounds(value);
            }
        }

        /// Create a painter and take its rung.
        ///
        /// # Exceptions
        ///
        /// [`DashscenePainterException`] when the process holds no graphics
        /// device, when no render pipeline is active, when a shader is missing,
        /// or when `BufferTarget` returns a value Unity documents as one it
        /// never returns.
        public BrgPainter(MaterialClass materialClass = MaterialClass.UnlitOverlay)
        {
            _materialClass = materialClass;

            // R-E14: the read below is only a verdict in a process that has
            // obtained a graphics device. `unity-painter-uses-brg.md` D4 rules
            // that a read taken without one is not a verdict, and story #1125
            // measured that hazard producing a plausible answer rather than an
            // obvious absence — a `-nographics` run would report
            // `UnsupportedByUnderlyingGraphicsApi` and abandon BRG on a read
            // taken with no device.
            if (SystemInfo.graphicsDeviceType == GraphicsDeviceType.Null)
            {
                throw new DashscenePainterException(
                    "this process has no graphics device (SystemInfo.graphicsDeviceType is "
                    + "Null), so BatchRendererGroup.BufferTarget cannot be read as a verdict. "
                    + "Run with a device — a windowed player or an editor with a graphics "
                    + "API — rather than under -nographics.");
            }

            // R-E4: a BatchRendererGroup requires a ScriptableRenderPipeline,
            // and Unity's own refusal is a log line rather than an exception —
            // so a painter that did not check would construct a group that
            // draws nothing and report success.
            if (GraphicsSettings.currentRenderPipeline == null)
            {
                throw new DashscenePainterException(
                    "no ScriptableRenderPipeline is active "
                    + "(GraphicsSettings.currentRenderPipeline is null), and BatchRendererGroup "
                    + "requires one. Assign a render pipeline asset in Graphics settings.");
            }

            var target = BatchRendererGroup.BufferTarget;
            switch (target)
            {
                case BatchBufferTarget.RawBuffer:
                    Rung = BrgRung.RawBuffer;
                    break;
                case BatchBufferTarget.ConstantBuffer:
                    Rung = BrgRung.ConstantBuffer;
                    ConstantBufferWindowBytes = BatchRendererGroup.GetConstantBufferMaxWindowSize();
                    ConstantBufferAlignmentBytes =
                        BatchRendererGroup.GetConstantBufferOffsetAlignment();
                    break;
                case BatchBufferTarget.UnsupportedByUnderlyingGraphicsApi:
                    // R-E19: this selects rung 3, not "draw nothing quietly".
                    // The painter draws nothing on rung 3 (issue #1490): the
                    // ordered pass would not need the group, but the painter
                    // does not take it here. So the painter stops here and
                    // says which rung it is on — the `Debug.LogWarning`
                    // below is what says it, and `Draw`'s own remarks rely on
                    // it having been said. Descending below rung 1 is D3's
                    // trigger to raise the R-T4 conflict.
                    Rung = BrgRung.InstancedWithoutBrg;
                    // **The log is what makes this arm a report rather than a
                    // silent selection.** `Rung` is a public property, which is
                    // availability rather than a report: a host that never
                    // reads it sees a blank screen and a clean console.
                    // **R-E6's default produces a blank frame too and is NOT
                    // silent** — Unity itself logs `Trying to render a
                    // BatchRendererGroup batch with wrong cbuffer setup.
                    // Missing DOTS_INSTANCING_ON variant?` on every frame,
                    // measured 2026-08-23 on macOS/Metal, Unity 6000.3.22f1.
                    // So the two blank frames look identical on screen and
                    // differ entirely in the console, and without this line
                    // rung 3 is the one a host cannot tell apart from a bug in
                    // its own document (issue #1326).
                    Debug.LogWarning(
                        $"[dashscene] BatchRendererGroup.BufferTarget reports {target} on this "
                        + $"graphics API, so this painter is on rung {Rung} and draws nothing "
                        + "(docs/decisions/unity-painter-uses-brg.md D3, R-E19). The painter "
                        + "draws nothing on that rung, on either draw path (issue #1490): Draw "
                        + "returns without drawing and without throwing, so every frame is "
                        + "blank. Read BrgPainter.Rung to branch on this.");
                    // **It binds nothing either.** A rung-3 painter builds no
                    // group and no material, and `Draw` returns above
                    // `BindHeap`, so no buffer this object holds reaches a
                    // shader.
                    return;
                default:
                    // `Unknown` and anything else. Unity documents `Unknown` as
                    // "the default uninitialized value for this enum … Unity
                    // will never return this", so D4's table assigns it no
                    // rung. An undocumented value is not a rung selection, and
                    // no BatchRendererGroup is constructed.
                    throw new DashscenePainterException(
                        $"BatchRendererGroup.BufferTarget returned {target}, which "
                        + "docs/decisions/unity-painter-uses-brg.md D4 assigns no rung — "
                        + "Unity documents Unknown as a value it never returns. No "
                        + "BatchRendererGroup was constructed.");
            }

            // **R-E5 is NOT read here**, and that is issue #1317.
            // `GraphicsSettings.useScriptableRenderPipelineBatching` is a
            // verdict only once a pipeline INSTANCE exists, and this
            // constructor runs before one does in a host that builds a painter
            // in `Awake` of the FIRST frame — which the package's own
            // `Samples~/FrameLoop` does. A painter built later, once rendering
            // has begun, would read a decided global here, and a constructor
            // CAN tell the two apart with the same
            // `RenderPipelineManager.currentPipeline` test the read now uses —
            // issue #1317 names that shape as one of the two acceptable ones.
            // The read is moved rather than guarded here because a constructor
            // reads once and the global is reassigned by every later pipeline
            // instance, which is what `ReportBatcherOnce` re-decides against;
            // see its remarks.

            // **`Resources.Load`, not `Shader.Find`, and that is issue
            // #1313.** Unity strips a shader that no scene and no material
            // references out of a PLAYER build, and strips nothing in an
            // editor — so `Shader.Find` resolved in every gate this repository
            // had and returned null in the one configuration a customer ships.
            // Measured: a windowed macOS player, 6000.3.22f1, 2026-08-23,
            // threw the diagnostic below on a package that passed every other
            // check.
            //
            // A `Resources` folder is included in a build whether or not
            // anything references it, which is what makes the shader reachable
            // without asking each host to add it to Always Included Shaders.
            // The name doubles as the path: `PaintShaders.For` returns
            // `Dashscene/UnlitOverlay`, the shader's own declared name, and the
            // file sits at `Runtime/Resources/Dashscene/UnlitOverlay.shader`.
            // `unity/package-gate` holds the two together in both directions,
            // so a shader renamed and not moved fails a test rather than a
            // player.
            var shaderName = PaintShaders.For(materialClass);
            var shader = Resources.Load<Shader>(shaderName);
            if (shader == null)
            {
                throw new DashscenePainterException(
                    $"the shader '{shaderName}' was not found. It ships in this package at "
                    + $"Runtime/Resources/{shaderName}.shader and is loaded with "
                    + "Resources.Load, so it is included in a player build without the host "
                    + "configuring anything. Two things make it absent: a Git-URL install "
                    + "that lost the shader's .meta file, or one that lost the .meta of a "
                    + "folder on that path — both are R-E2, and Unity ignores an asset with "
                    + "no .meta inside an immutable package rather than generating one.");
            }

            // **Everything from here is disposable, and a throw would strand
            // it.** The class materials and `_mesh` carry `HideAndDontSave`, so they
            // survive scene loads and domain reloads for the life of the
            // process, and a constructed `BatchRendererGroup` stays registered
            // with a callback into an object no caller ever received. Nothing
            // can call `Dispose` on an object whose constructor threw.
            try
            {
                // **The class materials are on one path, never both.** An
                // overlay material carries the procedural keyword and is drawn
                // by `OrderedDrawPass`; a lit one is registered with the group
                // and drawn by the culling callback.
                //
                // An overlay painter has one per program and clip state it draws
                // with, each with the keywords that select them. Those keywords do not
                // change afterwards.
                _classMaterials = new Material[DrawRouting.ClassMaterials(materialClass)];
                for (var i = 0; i < _classMaterials.Length; i++)
                {
                    _classMaterials[i] = new Material(shader) { hideFlags = HideFlags.HideAndDontSave };
                    if (PathFor(materialClass) == DrawPath.Ordered)
                    {
                        EnableProcedural(_classMaterials[i]);
                        EnableProgram(_classMaterials[i], DrawRouting.ProgramAt(i));
                        SetClipState(_classMaterials[i], DrawRouting.ClassClipAt(i));
                    }
                }
                if (materialClass == MaterialClass.LitCutout)
                {
                    _classMaterials[0].SetFloat(CutoffId, _cutoff);
                }
                _mesh = UnitQuad();
                _brg = new BatchRendererGroup(OnPerformCulling, IntPtr.Zero);
                _brg.SetGlobalBounds(_globalBounds);
                _meshId = _brg.RegisterMesh(_mesh);
                if (PathFor(materialClass) == DrawPath.Brg)
                {
                    _materialId = _brg.RegisterMaterial(_classMaterials[0]);
                }
            }
            catch
            {
                ReleaseUnityObjects();
                throw;
            }

            // **Registered once everything above was built, and never on rung
            // 3**, whose arm returns before the group exists: a rung-3 painter
            // draws nothing on either path. Every painter registers, because
            // every painter can carry glyph runs ([`TextPath`]); one with no
            // run is skipped by the pass.
            OrderedDrawPass.Register(this);
        }

        /// Install the document's MSDF sheets, so its glyph runs can be drawn.
        ///
        /// **Once per load, not once per frame.** The set is installed by a
        /// load and replaced only by another, so a host reads it with
        /// `DashsceneRuntime.ReadAtlases` when a frame reports
        /// `DocumentReplaced` and calls this. Nothing here is per commit, which
        /// is why the sheets cross the C ABI on their own call rather than in
        /// the frame.
        ///
        /// Each sheet becomes one linear, unmipped texture and three
        /// materials over `Dashscene/Text`, one per clip state, drawn by the
        /// ordered pass. Passing `null` or
        /// an empty set releases what was installed and returns the painter to
        /// drawing no text.
        ///
        /// **A painter with no atlas set still draws every other node**, and
        /// reports `PackDiagnostic.GlyphRun` for a frame that carries runs. It
        /// does not throw: a document whose text cannot be shaded is a picture
        /// missing its text, which P4 asks be named rather than raised.
        ///
        /// # Exceptions
        ///
        /// [`DashscenePainterException`] when the text shader is missing, or
        /// for any reason `AtlasTexture.Decode` refuses a sheet — it does not
        /// decode, its decoded extent disagrees with the one its metrics
        /// declared, it carries a mip chain, or it came back in an sRGB
        /// format. That list lives on `Decode` and is not restated here, so a
        /// reason added there does not have to be added twice. **The painter is left with no atlas set in every one of
        /// those cases** rather than with a half-built one, so a host that
        /// catches and carries on draws its document without text rather than
        /// with some of it.
        ///
        /// [`ObjectDisposedException`] once the painter is disposed.
        public void SetAtlases(TextAtlasSet atlases)
        {
            ThrowIfDisposed();

            // **Raised before the first early return, so every path raises
            // it.** This member mints the text materials, and a material this
            // painter has never bound reads an unbound `_DsPaints`,
            // `_DsClipBoxes` and `_DsStrokes` — which is the gap issue #1297's
            // per-material binding opened and which an unconditional
            // `BindHeap` used to cover.
            _heapBindingPending = true;

            // **Nothing this painter packed earlier is drawn again**, and that
            // closes a real window rather than tidying: `OnPerformCulling` runs
            // when Unity renders, not when `Draw` returns, so a set installed
            // between the two would meet the PREVIOUS document's instances —
            // whose atlas indices are meaningful only against the set they were
            // packed with. The next `Draw` refills both.
            InstanceCount = 0;
            _commandCount = 0;

            // Released first, and unconditionally: a second call replaces the
            // set, and the textures the previous one minted are reachable from
            // nothing afterwards.
            ReleaseAtlases();

            if (atlases == null || atlases.Count == 0)
            {
                _atlases = TextAtlasSet.Empty;
                return;
            }

            if (_brg == null)
            {
                // A rung-3 painter constructs no group and draws nothing on
                // either path. The rung was reported at construction and
                // `Draw` returns before packing anything, so this is not a
                // second failure to raise.
                _atlases = TextAtlasSet.Empty;
                return;
            }

            // `Resources.Load`, not `Shader.Find`, for the reason the
            // constructor gives at length: issue #1313 measured a player build
            // stripping a shader nothing references, where an editor strips
            // nothing. The name doubles as the path.
            var shaderName = PaintShaders.Text;
            var shader = Resources.Load<Shader>(shaderName);
            if (shader == null)
            {
                throw new DashscenePainterException(
                    $"the shader '{shaderName}' was not found. It ships in this package at "
                    + $"Runtime/Resources/{shaderName}.shader and is loaded with "
                    + "Resources.Load, so it is included in a player build without the host "
                    + "configuring anything. Two things make it absent: a Git-URL install "
                    + "that lost the shader's .meta file, or one that lost the .meta of a "
                    + "folder on that path — both are R-E2.");
            }

            // **Built into locals and assigned at the end.** A throw partway
            // through would otherwise leave the painter holding a set whose
            // later atlases have no material.
            //
            // **Every text material takes the procedural variant and the clip
            // keyword of its own state**, which does not change afterwards. None
            // is registered with the group: text is on the ordered path in
            // every painter ([`TextPath`]).
            var textures = new Texture2D[atlases.Count];
            var materials = new Material[DrawRouting.TextMaterials(atlases.Count)];
            try
            {
                for (var i = 0; i < textures.Length; i++)
                {
                    textures[i] = AtlasTexture.Decode(atlases[i], i);
                }
                for (var i = 0; i < materials.Length; i++)
                {
                    materials[i] = new Material(shader) { hideFlags = HideFlags.HideAndDontSave };
                    materials[i].SetTexture(AtlasId, textures[DrawRouting.AtlasAt(i)]);
                    EnableProcedural(materials[i]);
                    SetClipState(materials[i], DrawRouting.TextClipAt(i));
                }
            }
            catch
            {
                foreach (var material in materials)
                {
                    if (material != null)
                    {
                        UnityEngine.Object.DestroyImmediate(material);
                    }
                }
                foreach (var texture in textures)
                {
                    if (texture != null)
                    {
                        UnityEngine.Object.DestroyImmediate(texture);
                    }
                }
                throw;
            }

            _atlasTextures = textures;
            _textMaterials = materials;
            _atlases = atlases;
            // Set AFTER the assignments, so a throw above leaves the painter
            // with no set and no claim that one was installed for this frame.
            _atlasesInstalledSinceDraw = true;
        }

        /// Destroy and forget every text material and sheet.
        ///
        /// Called by [`SetAtlases`], by [`Dispose`], and by [`Draw`] when a
        /// frame reports a document this set was not installed for. Three
        /// callers freeing the same objects is the reason it is a method: one
        /// that freed a subset would leak exactly what nobody can reach.
        private void ReleaseAtlases()
        {
            // **The runs first, before the materials they name are
            // destroyed.** A run holds a text material by reference, so the
            // pass would otherwise draw a destroyed material on the next
            // camera. The next `Draw` cuts them again; a `Draw` that throws
            // before it does leaves the pass with nothing to draw rather than
            // with a run naming freed objects.
            _runs.Clear();

            foreach (var material in _textMaterials)
            {
                if (material != null)
                {
                    UnityEngine.Object.DestroyImmediate(material);
                }
            }
            foreach (var texture in _atlasTextures)
            {
                if (texture != null)
                {
                    UnityEngine.Object.DestroyImmediate(texture);
                }
            }
            _textMaterials = Array.Empty<Material>();
            _atlasTextures = Array.Empty<Texture2D>();
            _atlases = TextAtlasSet.Empty;

            // The set of materials the binding covers has changed, and
            // `Dispose` is one of the three callers: a painter torn down while
            // the flag was clear would leave it clear for the next `Draw` that
            // cannot happen, which costs nothing, and raising it here keeps the
            // rule "every change of the material set raises the flag" true of
            // all three.
            _heapBindingPending = true;
        }

        /// Report R-E5 once per pipeline instance, and only from a read that
        /// can decide it.
        ///
        /// **The read is a verdict only once a pipeline INSTANCE exists**,
        /// which is issue #1317. URP assigns
        /// `GraphicsSettings.useScriptableRenderPipelineBatching` from the
        /// asset's `useSRPBatcher` inside `UniversalRenderPipeline`'s own
        /// constructor — one line of `UniversalRenderPipeline.cs`, verified
        /// against URP 17.3.0, the version this package depends on — and Unity
        /// runs that constructor when it first creates a pipeline instance, at
        /// the first render. So the global is `false` in `Awake` of the first
        /// frame however the project is configured. Measured on `6000.3.22f1`,
        /// macOS/Metal, 2026-08-23, in a player whose asset had
        /// `useSRPBatcher` true: `False` at `Awake`, `True` four frames later.
        /// Reading it in this painter's constructor therefore warned on every
        /// correctly configured host, which is a diagnostic a developer learns
        /// to ignore.
        ///
        /// **`RenderPipelineManager.currentPipeline` is the guard, not a frame
        /// counter.** It is non-null exactly once Unity has constructed a
        /// pipeline instance, so the assignment above has already happened.
        /// The same test is used for "a pipeline is live" in
        /// `com.unity.render-pipelines.core` — in editor code, `DebugWindow`
        /// and `DisplayWindow` — and at run time in HDRP's
        /// `HDRenderPipeline`; SRP core's runtime half does not use it, so
        /// this is a precedent rather than a rule the packages enforce. While
        /// it is null the read cannot decide anything, so this
        /// says nothing and tries again next frame rather than saying the
        /// wrong thing. That is also why the instance is recorded inside the
        /// guard and not above it: a painter whose first `Draw` runs before the
        /// first render must still get its verdict on a later frame.
        ///
        /// **Two hosts this does not decide correctly, and neither is a host
        /// that merely never draws.** They fail in opposite directions, which
        /// is why they are not one bullet: the first is told nothing, the
        /// second is told something false.
        ///
        /// - A process that draws every frame and renders through no pipeline
        ///   gets none, because no instance is ever constructed and the guard
        ///   is closed forever. That is not hypothetical: `unity/render-gate`
        ///   records a batch-mode player doing exactly this, which is why it
        ///   drives rendering with `SubmitRenderRequest` rather than leaving it
        ///   to Unity. The old constructor read reported such a host, but
        ///   reported every host the same way whatever it was configured to, so
        ///   what is lost is a warning that was never evidence. R-E5 is
        ///   undecidable there, and saying nothing is the honest answer — but
        ///   nothing says "undecided" either, and that is the gap. Issue #1340
        ///   carries it.
        /// - A host on a pipeline that does not assign the global at all gets
        ///   the wrong verdict, not none: `currentPipeline` says an instance
        ///   exists, not that URP's constructor ran. The global would stay
        ///   `false` and this would warn about a project that meets R-E5,
        ///   which is issue #1317 on a different pipeline. This package
        ///   declares a dependency on
        ///   `com.unity.render-pipelines.universal` and R-E5 names URP's own
        ///   `m_UseSRPBatcher`, so that host is out of scope by construction;
        ///   the guard is deliberately not narrowed to a URP type, which would
        ///   make this file reference URP for a diagnostic.
        ///
        /// R-E5 is the host project's requirement rather than this painter's,
        /// so this reports instead of throwing: Unity's own refusal — "Please
        /// turn SRP Batcher ON to use the BatchRendererGroup API" — has never
        /// been observed in this repository, and a host meeting it late should
        /// see why.
        private void ReportBatcherOnce()
        {
            var pipeline = RenderPipelineManager.currentPipeline;
            if (pipeline == null || ReferenceEquals(pipeline, _batcherReportedFor))
            {
                return;
            }
            _batcherReportedFor = pipeline;

            if (!GraphicsSettings.useScriptableRenderPipelineBatching)
            {
                Debug.LogWarning(
                    "[dashscene] the SRP Batcher is off. BatchRendererGroup needs it "
                    + "(docs/specification/07-embedding-and-distribution.md R-E5): set "
                    + "m_UseSRPBatcher on the active render pipeline asset.");
            }
        }

        /// Pack and upload one committed frame.
        ///
        /// The lease's arrays are read here and nowhere else, so the caller may
        /// dispose it as soon as this returns.
        ///
        /// **It does not call `MarkDrawn`, and the caller must.** This painter
        /// packs and uploads; whether the frame reached a screen is decided by
        /// the culling callback and by Unity, later. A host that disposes the
        /// lease without marking it leaves every commit unshown, so a settled
        /// document reports `advanced` forever and the host re-acquires and
        /// re-packs frames that will never change.
        ///
        /// A painter on [`BrgRung.InstancedWithoutBrg`] returns without drawing
        /// and without throwing: the rung was already reported at construction
        /// — the `Debug.LogWarning` on that arm of the constructor's switch is
        /// the report — and throwing once per frame would bury it.
        public void Draw(FrameLease lease)
        {
            if (lease == null)
            {
                throw new ArgumentNullException(nameof(lease));
            }
            ThrowIfDisposed();

            if (_brg == null)
            {
                return;
            }

            // **After the rung-3 return, not before it.** A rung-3 painter
            // builds no group and draws nothing whatever the batcher is set
            // to, so warning about R-E5 there would add a second cause to a
            // blank frame that already has one.
            ReportBatcherOnce();

            // **A set installed for the PREVIOUS document is dropped.** An
            // atlas index is meaningful only against the set the load that
            // staged the runs installed; resolving a new document's runs
            // against the previous document's sheets would leave every index
            // that happens to be in range resolving, with `resolved = 1` and a
            // texture from the wrong document — the glyph ids still resolve,
            // the rectangles are still in range, and the text draws the wrong
            // letters rather than failing. That is the hazard
            // `the-glyph-atlas-crosses-the-c-abi-as-a-call.md` D2 closes for
            // the face order, reached here through a different door.
            //
            // **The test is `_atlasesInstalledSinceDraw`, not
            // `DocumentReplaced` alone**, and the difference is the whole of
            // this block. `DocumentReplaced` is raised by every load —
            // including the first — and is cleared by the acquire that reports
            // it, so it is true on exactly the frame a host following this
            // package's own instructions has just called `SetAtlases` for:
            // acquire, see the flag, read the atlases, install them, draw.
            // Dropping on the flag alone destroys the set two lines after it
            // was minted, no later frame raises the flag again, and the
            // document's text never draws — reported as "no atlas set was
            // installed", which is the opposite of what happened.
            //
            // So what is asked is "was this set installed for the document
            // this frame belongs to". A `SetAtlases` between the previous
            // `Draw` and this one answers yes, whichever side of the acquire
            // it happened on; no call at all, on a frame that reports a
            // replacement, answers no. A host that installs AFTER drawing
            // loses one frame of text and is told why.
            if (lease.DocumentReplaced && !_atlasesInstalledSinceDraw && _atlases.Count > 0)
            {
                ReleaseAtlases();
            }
            _atlasesInstalledSinceDraw = false;

            _packer.Pack(lease.Frame, _materialClass, _atlases);
            InstanceCount = _packer.InstanceCount;
            _brgPathInstances = DrawRouting.BrgPathInstances(
                _packer.Paint, 0, InstanceCount, _materialClass);

            if (_packer.Diagnostics != _lastDiagnostics)
            {
                _lastDiagnostics = _packer.Diagnostics;
                if (!_lastDiagnostics.IsClean)
                {
                    // P4: every out-of-profile construct is a named diagnostic,
                    // never a silent drop. Logged on change rather than per
                    // frame — a document that carries a shadow carries it on
                    // every commit.
                    foreach (var line in _lastDiagnostics.Describe())
                    {
                        Debug.LogWarning($"[dashscene] {line}");
                    }
                }
            }

            // **Before `UploadHeap`, which is what compares the scalars.** The
            // strip's row count is the fourth component of `_DsGlobals`, so a
            // strip read afterwards would leave that comparison answering for
            // the previous frame's height and the shading dividing a row index
            // by it.
            UploadStrip(lease);

            // **On every drawn frame, after the acquire.** The kind set is a
            // census of the tables the commit this lease holds produced, and
            // those tables grow — a commit that interns the document's first
            // stroke sets bit 1, and a painter still shading through a variant
            // with no stroke arm draws that node's fill over its box. The
            // toggling inside is what is conditional, not the read.
            ApplyKindSet(lease.Runtime.KindSet());

            UploadHeap();

            // **Each path uploads its own buffer.** A lit painter's nodes are
            // drawn from the batch windows `UploadInstances` fills; an overlay
            // painter registers no batch, and the ordered path reads the
            // interleaved rows `UploadOrdered` sends. A lit painter carrying
            // glyph runs sends both.
            if (PathFor(_materialClass) == DrawPath.Brg)
            {
                UploadInstances();
            }

            _orderedSheet = DocumentToWorld;
            CutRuns();
            if (PathFor(_materialClass) == DrawPath.Ordered || _runs.Count > 0)
            {
                UploadOrdered();
            }

            // **After the upload, never before it.** `UploadHeap` is what
            // raises the flag: it reports each table's reallocation and
            // compares the scalars it would bind, so a guard read first
            // answers for the previous frame. `BindHeapTo` makes six
            // `Material.Set…` calls per material, and on a settled scene every
            // one of them rebinds what is already bound — which is the cost
            // story #1445 removes.
            if (HeapBindingPending) { BindHeap(); }

            // After `UploadInstances`, which is what settles `_batchCount` and
            // `_instancesPerBatch` — the two `InstancesInBatch` is counted
            // over. One draw command per visible BRG-path instance (issue
            // #1401), so the command count is the number of instances that
            // take that path; on an overlay painter `_batchCount` is zero and
            // so is the count.
            _commandCount = 0;
            for (var b = 0; b < _batchCount; b++)
            {
                _commandCount += BrgInstancesInBatch(b);
            }

            // The two counts agree again, so a later short frame is a new
            // event rather than the same one.
            _reportedShortFrame = false;
        }

        private unsafe JobHandle OnPerformCulling(
            BatchRendererGroup rendererGroup,
            BatchCullingContext cullingContext,
            BatchCullingOutput cullingOutput,
            IntPtr userContext)
        {
            var drawCommands = (BatchCullingOutputDrawCommands*)cullingOutput.drawCommands.GetUnsafePtr();

            // **Zeroed before the guard, not after it.** Unity hands this struct
            // over uninitialised, and this callback fires on every camera of
            // every frame — including the ones before the first `Draw` and any
            // frame whose document packs no instances. A first version returned
            // from the guard below without writing anything, leaving Unity to
            // read whatever was in that memory as a draw-command count and
            // pointer, while the comment two lines down asserted that could not
            // happen.
            *drawCommands = default;

            if (InstanceCount == 0 || _batchCount == 0)
            {
                return default;
            }

            // How many draw commands: one per visible BRG-path instance
            // (issue #1401, D5), counted in `Draw`.
            //
            // **Counted in `Draw` rather than here.** One command per
            // instance (issue #1401, D5) makes this count the number of
            // instances on this path, which `Draw` already settles across its
            // batches; this
            // callback runs once per camera per frame, so recomputing it
            // here would repeat that same walk for a value already known.
            // The emission loop below is the walk that has to happen.
            var commandCount = _commandCount;

            // Unity frees all of these. `Allocator.TempJob` is what the API
            // documents for a callback that returns a handle, and this one
            // returns `default` — the work is done here, on the thread issue
            // #1267 measured as Unity's main one.
            // **Allocated here, and every LENGTH stated after the emission
            // loop.** The four counts Unity reads describe what was written
            // rather than what was reserved, so a frame that stops early cannot
            // describe commands or floats it never produced. Setting them here
            // as well would be a dead store, and a reader would have to work
            // out which of the two assignments reaches Unity.
            drawCommands->drawCommands = Malloc<BatchDrawCommand>(commandCount);
            drawCommands->drawRanges = Malloc<BatchDrawRange>(1);
            drawCommands->visibleInstances = Malloc<int>(InstanceCount);
            // **The paint order, stated rather than assumed — issue #1389.**
            // `BatchRendererGroup` groups draw commands by material before it
            // draws them, which is ordinary renderer behaviour and is not
            // logged. This painter emits its instances in painter's-algorithm
            // order. **Since story #1448 only the two lit classes reach this
            // callback**, which declare `ZWrite On` and `ZTest LEqual`; the two
            // shaders that declare `ZWrite Off` and `ZTest Always` —
            // `UnlitOverlay` and `Text` — are drawn by `OrderedDrawPass`, one
            // draw per run of one material in document order with no key, because on
            // that path sequence is the only thing that decides what covers
            // what. The keys below were measured on `UnlitOverlay`, before it
            // moved, and are still set on every command this callback emits.
            // Emission order
            // alone did not survive the grouping: the document's backdrop is
            // the first row the packer writes and sits on the class material,
            // so it joined that material's group and was drawn over the glyphs.
            //
            // The keys below are what Unity's own producer uses for the same
            // problem: SRP core 17.3.0 flags every transparent material's
            // command with `HasSortingPosition`
            // (`Runtime/GPUDriven/InstanceCullingBatcherBurst.cs`) and writes
            // one `float3` per flagged command at float offset
            // `3 * commandIndex` (`Runtime/GPUDriven/InstanceCuller.cs`). A
            // flagged command below carries exactly one visible instance,
            // per issue #1401, with the measurements in the technote.
            //
            // **Setting the flag is what made glyphs reach the screen on the
            // typography scene (issue #1389), and under one instance per
            // command the keys' RANK is the draw order**: farthest first, so
            // command 0 draws first and the emission order is the picture —
            // measured on 2026-09-05 (issue #1402), on one graphics API, while
            // the overlay class still drew through this path. **No gate pins
            // the keys' order since story #1448**: `just unity-render`'s order
            // phase draws its fixture with the overlay class, which now takes
            // the ordered pass and carries no key, and no gate draws a lit
            // document whose order decides the composite. Negating the step
            // below drew the backdrop last in a hand-run arm, and the flag-off
            // arm composites in order on that fixture, which the order record
            // lists as owed.
            // `docs/decisions/brg-draw-command-order-is-not-guaranteed.md`
            // holds the claim and its limits and
            // `docs/technotes/batch-renderer-group.md` §5b the four arms. The
            // evidence lives there rather than here, so that revising it edits
            // one place.
            drawCommands->instanceSortingPositions = Malloc<float>(3 * commandCount);

            // **One base point for every command, and only the index varies.**
            // Using each run's own anchor would turn this back into depth
            // sorting of coplanar geometry — camera-angle dependent, with
            // near-ties. These are an order encoding, not geometry.
            var sortBase = DocumentToWorld.MultiplyPoint3x4(Vector3.zero);
            // **The view's position from `localToWorldMatrix`, not from
            // `lodParameters`.** This callback runs for every culling view, and
            // `LODParameters` is meaningful only for a camera one — a light,
            // picking or selection-outline pass can hand over a default, whose
            // `cameraPosition` is the world origin. The view matrix's fourth
            // column carries the position on every view type, and for a camera
            // view it is the same point.
            var viewPosition = (Vector3)cullingContext.localToWorldMatrix.GetColumn(3);
            var toView = viewPosition - sortBase;
            var distance = toView.magnitude;

            // A viewer at the sheet leaves no direction to encode along. The
            // document's own -z is where the unit quad faces, so it is the axis
            // a viewer must be on for the sheet to be visible at all.
            //
            // **Neither branch uses `Vector3.normalized`, and that is the
            // point.** Unity's `Normalize` returns the ZERO vector rather than
            // throwing when the magnitude is at or below its own `kEpsilon` of
            // 1e-5 — so a guard admitting anything shorter than that does not
            // guard: a host flattening the sheet with a z-scale of 5e-6, which
            // is exactly the strictly-2D case this fallback was written for,
            // passes a `sqrMagnitude > 1e-12f` test and still normalizes to
            // zero. Every key then lands on one point and the material
            // grouping this exists to escape returns, with no diagnostic.
            // Dividing by a magnitude this code has already tested against a
            // threshold of its own choosing has no hidden epsilon in it.
            //
            // **`back` is a deterministic default, and the rank does not turn
            // on it.** The keys run backwards from the sheet, so a viewer at
            // the base point is `(commandCount - 1 - c) * step` from key `c` —
            // falling in `c`, command 0 farthest — whichever unit direction is
            // chosen, and `back` and `forward` give identical distances there.
            var sortDir = Vector3.back;
            if (distance > 1e-4f)
            {
                sortDir = toView / distance;
            }
            else
            {
                var facing = DocumentToWorld.MultiplyVector(new Vector3(0.0f, 0.0f, -1.0f));
                var facingLength = facing.magnitude;
                if (facingLength > 1e-4f)
                {
                    sortDir = facing / facingLength;
                }
            }

            // **The step is bounded below, and the fold that would have needed
            // an upper bound is ruled out by construction instead.**
            //
            // Float32 carries about 1.2e-7 of RELATIVE precision, and what is
            // stored is a world coordinate around `sortBase` — so a document
            // placed ten thousand units from the world origin has an ULP of
            // about 1.2e-3 there, and a step sized only from a one-unit viewing
            // distance would round every key onto the same float. The magnitude
            // term and the floor are what keep the keys distinct.
            //
            // **There is no upper bound, because the keys never approach the
            // camera.** They are laid out BEHIND the sheet, running back toward
            // it: command `c` sits at `(commandCount - 1 - c)` steps on the far
            // side, so its distance from the camera is
            // `distance + (commandCount - 1 - c) * step` — strictly falling in
            // `c`, at any span, with command 0 farthest. An earlier version
            // walked them toward the camera instead, where distance is
            // `|distance - c * step|` and the rank folds back once the span
            // passes the viewing distance. Capping the span to keep that from
            // happening put the cap in conflict with the floor above — the cap
            // is smaller exactly when a near camera looks at a document far
            // from the world origin — and taking the smaller of the two rounded
            // every key onto one float, which is issue #1389 returning with no
            // diagnostic. Laying the keys out behind the sheet removes the
            // conflict rather than choosing a side of it: the rank is the same
            // one, and no span can reach the camera.
            var sortStep = Math.Max(Math.Max(distance, sortBase.magnitude), 1.0f) * 1e-5f;

            drawCommands->drawRanges[0] = new BatchDrawRange
            {
                drawCommandsBegin = 0,
                // `drawCommandsCount` is stated after the emission loop, with
                // the other four lengths, from what was actually written. Set
                // here it would be a dead store the reconciliation always
                // overwrites — and the initialiser zeroes it in any case.
                filterSettings = new BatchFilterSettings
                {
                    renderingLayerMask = 0xffffffff,
                    layer = DocumentLayer,
                    motionMode = MotionVectorGenerationMode.Camera,
                    shadowCastingMode = ShadowCastingMode.Off,
                    receiveShadows = false,
                    staticShadowCaster = false,
                    // **False, though every command in this range now carries
                    // `HasSortingPosition`** — which is the property Unity
                    // documents this field as asserting, so the range
                    // under-declares itself on purpose. Setting it true was
                    // measured and changes no pixel
                    // (`docs/technotes/batch-renderer-group.md` §5c), and false
                    // is what Unity's own producer passes. It is left false so
                    // that nothing here claims an ordering guarantee the
                    // measurements do not support.
                    allDepthSorted = false,
                },
            };

            var visible = 0;
            var command = 0;
            for (var b = 0; b < _batchCount; b++)
            {
                var first = b * _instancesPerBatch;
                var limit = first + InstancesInBatch(b);
                // **Bounded by the allocated command count as well as by the
                // batch.** `commandCount` is `Draw`'s cached answer and the
                // loop's own bound comes from `InstanceCount`; the two agree on
                // every frame that completes `Draw`, but a frame that throws
                // between the two — `UploadHeap`, `UploadInstances` or
                // `BindHeap` — leaves a NEW instance count beside the PREVIOUS
                // command count, and this callback still runs. Without this
                // bound that frame writes past both `drawCommands` and
                // `instanceSortingPositions`, which is heap corruption in
                // unsafe code rather than a wrong picture. What is emitted is
                // reconciled after the loop.
                for (var at = first; at < limit && command < commandCount;)
                {
                    // **An instance on the ordered path is not this
                    // callback's** (story #1448): a glyph in a lit painter is
                    // drawn in a run by `OrderedDrawPass`, and a command here
                    // would draw it a second time. `BrgInstancesInBatch`
                    // counts by the same predicate, so `commandCount` is the
                    // number of instances this loop does not skip.
                    if (PathOf(at) != DrawPath.Brg)
                    {
                        at++;
                        continue;
                    }

                    // **One visible instance per command — issue #1401.**
                    // Unity's sorted-transparent path was measured dropping
                    // a contiguous subset of draw commands for single
                    // frames when a HasSortingPosition command carried more
                    // than one instance; one instance per command is the
                    // shape docs/technotes/batch-renderer-group.md §3
                    // attributes to Unity's own GPU Resident Drawer, and the
                    // only one measured safe. Tables: §5d.
                    var end = at + 1;
                    var run = end - at;

                    // Every instance's index is relative to its BATCH, not to
                    // the buffer, because instance 0 of every batch is the
                    // first row of that batch's own property arrays.
                    //
                    // **On the ConstantBuffer rung that is because the metadata
                    // offsets are window-relative; on RawBuffer it is because
                    // `AddBatches` folds the batch's byte offset INTO those
                    // offsets** (issue #1389), which is the same destination
                    // reached two ways. An earlier version of this comment gave
                    // only the first reason, which stopped being true on the
                    // rung every measured adapter selects.
                    for (var i = 0; i < run; i++)
                    {
                        drawCommands->visibleInstances[visible + i] = at - first + i;
                    }

                    drawCommands->drawCommands[command] = new BatchDrawCommand
                    {
                        visibleOffset = (uint)visible,
                        visibleCount = (uint)run,
                        batchID = _batches[b],
                        // The class material: every instance that reaches this
                        // line is a node of a lit painter.
                        materialID = _materialId,
                        meshID = _meshId,
                        submeshIndex = 0,
                        splitVisibilityMask = 0xff,
                        // Command 0 is farthest and each later command a step
                        // nearer, all of them behind the sheet. The renderer
                        // draws the farthest first — measured, see above the
                        // allocation — so the sign of the step below is the
                        // order, and negating it drew the backdrop last, over
                        // everything.
                        flags = BatchDrawCommandFlags.HasSortingPosition,
                        sortingPosition = 3 * command,
                    };

                    var sortAt = sortBase - sortDir * ((commandCount - 1 - command) * sortStep);
                    drawCommands->instanceSortingPositions[3 * command + 0] = sortAt.x;
                    drawCommands->instanceSortingPositions[3 * command + 1] = sortAt.y;
                    drawCommands->instanceSortingPositions[3 * command + 2] = sortAt.z;

                    visible += run;
                    command++;
                    at = end;
                }
            }

            // **Reported as emitted, not as counted.** These are the lengths
            // Unity reads, and on a frame where the cached count and the
            // instance count disagree the loop above stops early — so the
            // arrays are described by what was written rather than by what was
            // allocated. On every ordinary frame the two are equal and this
            // changes nothing.
            //
            // `drawRangeCount` is among them: a range describing zero commands
            // is the shape the rest of this reconciliation exists to avoid
            // handing over.
            drawCommands->drawCommandCount = command;
            drawCommands->visibleInstanceCount = visible;
            drawCommands->instanceSortingPositionFloatCount = 3 * command;
            drawCommands->drawRanges[0].drawCommandsCount = (uint)command;
            drawCommands->drawRangeCount = command > 0 ? 1 : 0;

            // **A short frame is a named diagnostic, never a silent drop** —
            // P4's rule, and this is the one path that can produce one. It
            // means `Draw` threw between settling `InstanceCount` and settling
            // `_commandCount`, so the picture is this frame's instances cut to
            // the previous frame's command count. Latched, because this
            // callback runs per camera per frame and the condition persists
            // until a `Draw` completes.
            // **The test is the instances left behind, not the command
            // shortfall.** `command < commandCount` is wrong in both
            // directions: it is false when the cached count is ZERO and this
            // frame's instances are all dropped — the total loss, reported by
            // nothing — and true whenever a smaller document follows a larger
            // one, where the loop ran to its own end and cut nothing.
            //
            // **Against the instances on this path, counted from this frame's
            // pack** (story #1448). A glyph is skipped by the loop above, so
            // on a lit painter with text `visible` never reaches
            // `InstanceCount`, and comparing the two would warn on every such
            // frame. Read from [`_brgPathInstances`], which `Draw` counts
            // beside `InstanceCount`, so this callback does not walk every
            // instance once per camera.
            var brgInstances = _brgPathInstances;
            if (visible < brgInstances && !_reportedShortFrame)
            {
                _reportedShortFrame = true;
                Debug.LogWarning(
                    $"[dashscene] the painter emitted {visible} of {brgInstances} instance(s) in "
                    + $"{command} draw command(s), against {commandCount} counted, so this frame "
                    + "is cut short. Draw did not complete between settling the instance count "
                    + "and settling the command count; the picture is incomplete until a Draw "
                    + "completes.");
            }

            return default;
        }

        /// The path instance `at` takes: `DrawRouting.PathOf` over this
        /// frame's pack and this painter's class.
        private DrawPath PathOf(int at)
        {
            return DrawRouting.PathOf(_packer.Paint, at, _materialClass);
        }

        /// How many of batch `b`'s instances take the BatchRendererGroup path.
        ///
        /// **The emission loop's own predicate**, [`PathOf`], so the cached
        /// command count is exactly what that loop emits.
        private int BrgInstancesInBatch(int b)
        {
            var first = b * _instancesPerBatch;
            return DrawRouting.BrgPathInstances(
                _packer.Paint, first, first + InstancesInBatch(b), _materialClass);
        }

        /// Cut this frame's instances into the runs the ordered pass draws, and
        /// name each run's material and its number of vertices.
        ///
        /// **The cut is `DrawRouting.CutRuns`'s**, executed by
        /// `unity/ffi-check`: runs in instance order, contiguous, ended where
        /// the material key, the program or the clip state changes, never
        /// sorted. That method says which frames are cut with the square solids
        /// drawn as the others, or by the key alone.
        /// What is left here is the engine half — the material each key, program
        /// and clip state names — in the order the runs were cut.
        ///
        /// **After [`ApplyKindSet`]**, whose `_kindSet` gives the clip state of
        /// the cut by key alone, and with the [`EdgeWidth`] of this draw.
        private void CutRuns()
        {
            var general = false;
            var documentClip = KindSetKeywords.ClipStateOf(_kindSet);
#if DASHSCENE_RENDER_GATE
            if (CutForGate == GateCut.General || CutForGate == GateCut.GeneralWithoutClips)
            {
                general = true;
            }
            if (CutForGate == GateCut.GeneralWithoutClips)
            {
                documentClip = OrderedClip.None;
            }
#endif
            DrawRouting.CutRuns(
                _packer.Paint,
                _packer.InstanceAtlas,
                new CutInputs(
                    _packer.Quad,
                    _packer.Corners,
                    _packer.Shade,
                    _packer.Pivot,
                    _packer.Extents,
                    _packer.ClipBoxes,
                    _packer.Paints,
                    _packer.GradientBase,
                    EdgeWidth),
                documentClip,
                InstanceCount,
                _atlasTextures.Length,
                _materialClass,
                _keyedRuns,
                general);
#if DASHSCENE_RENDER_GATE
            for (var r = 0; CutForGate == GateCut.LoopForOneBox && r < _keyedRuns.Count; r++)
            {
                var run = _keyedRuns[r];
                if (run.Clip == OrderedClip.OneBox)
                {
                    _keyedRuns[r] = new KeyedRun(
                        run.Key, run.Program, OrderedClip.Loop, run.Offset, run.Count);
                }
            }
            for (var r = 0; CutForGate == GateCut.FullQuadStrokes && r < _keyedRuns.Count; r++)
            {
                var run = _keyedRuns[r];
                if (run.Program == OrderedProgram.Stroke)
                {
                    _keyedRuns[r] = new KeyedRun(
                        run.Key,
                        OrderedProgram.General,
                        run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip,
                        run.Offset,
                        run.Count);
                }
            }
#endif

            _runs.Clear();
            for (var r = 0; r < _keyedRuns.Count; r++)
            {
                var run = _keyedRuns[r];
                var material = run.Key == DrawRouting.ClassMaterial
                    ? _classMaterials[DrawRouting.ClassMaterialAt(run.Program, run.Clip)]
                    : _textMaterials[DrawRouting.TextMaterialAt(run.Key, run.Clip)];
                _runs.Add(new OrderedRun(
                    material, run.Offset, run.Count, DrawRouting.VerticesOf(run.Program)));
            }
        }

        /// Upload the interleaved rows the ordered path reads: the whole of
        /// this frame's instances on a full pack, only the dirty ranges on a
        /// partial one.
        ///
        /// **Its own member, not [`UploadInstances`]**, because the two buffers
        /// have different layouts. `StreamLayout` places a row inside a batch
        /// window that opens with a head; this buffer has no batch and no head,
        /// one row of [`OrderedRowWords`] words per instance, so a dirty range
        /// of rows is the words `[Offset * 20, (Offset + Count) * 20)` and
        /// nothing else.
        ///
        /// **The ranged decision is [`InstanceUpload.CanSendRanges`]'s**, with
        /// this buffer's own readings. `sameHead` is true because there is no
        /// head: the sheet matrix is the pass's draw matrix and is read on
        /// every frame.
        ///
        /// **On an overlay painter this is the upload [`LastUpload`]
        /// reports**, so the render gate reads the transfer that painter
        /// actually makes. A lit painter reports its batch upload there.
        private void UploadOrdered()
        {
            _orderedWords = 0;
            _orderedUploads = 0;

            InstanceUpload upload;
            if (InstanceCount == 0)
            {
                upload = new InstanceUpload(UploadKind.None, 0, 0, 0);
            }
            else
            {
                // **Read before `EnsureOrderedCapacity`, which is what can
                // replace it.** A new buffer holds nothing, so it takes the
                // whole path.
                var held = _orderedBuffer;
                EnsureOrderedCapacity(InstanceCount);

                var ranged = InstanceUpload.CanSendRanges(
                    _packer.LastPackWasPartial,
                    _haveUploadedOrdered,
                    _uploadedOrderedGeneration,
                    _packer.PackedGeneration,
                    ReferenceEquals(held, _orderedBuffer),
                    true);

                if (!ranged)
                {
                    Interleave(0, InstanceCount);
                    SendOrdered(0, InstanceCount);
                    upload = new InstanceUpload(
                        UploadKind.Whole, _orderedUploads, _orderedWords, InstanceCount);
                }
                else
                {
                    // Indexed, for `UploadInstances`'s reason: `foreach` over
                    // an `IReadOnlyList<T>` boxes the enumerator every frame.
                    var ranges = _packer.DirtyRanges;
                    for (var r = 0; r < ranges.Count; r++)
                    {
                        var range = ranges[r];
                        Interleave(range.Offset, range.Count);
                        SendOrdered(range.Offset, range.Count);
                    }
                    upload = new InstanceUpload(
                        UploadKind.Ranges, _orderedUploads, _orderedWords,
                        InstanceUpload.RowsIn(_orderedWords));
                }

                _uploadedOrderedGeneration = _packer.PackedGeneration;
                _haveUploadedOrdered = true;
            }

            if (PathFor(_materialClass) == DrawPath.Ordered)
            {
                LastUpload = upload;
            }
        }

        /// Make room for `wanted` rows in the ordered buffer, reallocating only
        /// if it is short.
        ///
        /// The arithmetic is [`DrawRouting.OrderedCapacity`]'s.
        /// **The block names the new buffer at once**, so no draw reads a
        /// disposed one; the buffer is on the block rather than on the
        /// materials, so this moves no heap binding.
        private void EnsureOrderedCapacity(int wanted)
        {
            var capacity = DrawRouting.OrderedCapacity(_orderedBuffer?.count ?? 0, wanted);
            if (capacity == 0)
            {
                return;
            }

            _orderedBuffer?.Dispose();
            _orderedBuffer = new GraphicsBuffer(
                GraphicsBuffer.Target.Structured, capacity, OrderedRowWords * 4);
            _orderedStaging = new uint[capacity * OrderedRowWords];
            _orderedBlock.SetBuffer(InstancesId, _orderedBuffer);
        }

        /// Write rows `[first, first + count)` of the packer's five streams into
        /// the ordered staging array, one interleaved row per instance, in
        /// [`DrawRouting.InterleaveRows`]'s order.
        private void Interleave(int first, int count)
        {
            DrawRouting.InterleaveRows(
                _packer.Quad,
                _packer.Corners,
                _packer.Shade,
                _packer.Pivot,
                _packer.Paint,
                _orderedStaging,
                first,
                count);
        }

        /// Send rows `[first, first + count)` of the ordered staging array.
        ///
        /// **The one member that writes the ordered buffer**, so the upload
        /// [`UploadOrdered`] reports is derived from what was sent, as
        /// [`UploadRows`] is for the batch buffer. `SetData`'s offsets and
        /// count are in elements of the managed array — words — whatever the
        /// buffer's stride.
        private void SendOrdered(int first, int count)
        {
            _orderedBuffer.SetData(_orderedStaging, first * OrderedRowWords, first * OrderedRowWords, count * OrderedRowWords);
            _orderedWords += count * OrderedRowWords;
            _orderedUploads++;
        }

        /// Select the procedural variant on `material`, through a LOCAL
        /// keyword.
        ///
        /// **Refused when the shader does not declare it.** `SetKeyword` on an
        /// invalid `LocalKeyword` does nothing, and the material would then be
        /// drawn without a mesh through the mesh variant — every vertex at the
        /// origin, a blank picture with nothing reporting why.
        ///
        /// **Through [`Declares`]**, the one place a `LocalKeyword` is
        /// constructed.
        private static void EnableProcedural(Material material)
        {
            if (!Declares(material, ProceduralKeyword, out var keyword))
            {
                throw new DashscenePainterException(
                    $"the shader '{material.shader.name}' does not declare {ProceduralKeyword}, "
                    + "which the ordered draw path selects. The two blended shaders in this "
                    + "package declare it with multi_compile_local.");
            }
            material.SetKeyword(keyword, true);
        }

        /// Select `program` on an overlay class material, through the local
        /// keyword `KindSetKeywords.ProgramKeyword` names. The general program
        /// has none.
        ///
        /// **Refused when the shader does not declare it.** The material would
        /// then draw with the general program, with nothing reporting why: a
        /// solid or a gradient at a higher cost, and a stroke as its node's
        /// fill, because [`ApplyKindSet`] gives it no `DS_HAS_STROKES`.
        private static void EnableProgram(Material material, OrderedProgram program)
        {
            var name = KindSetKeywords.ProgramKeyword(program);
            if (name == null)
            {
                return;
            }

            if (!Declares(material, name, out var keyword))
            {
                throw new DashscenePainterException(
                    $"the shader '{material.shader.name}' does not declare {name}, which "
                    + $"selects its program for one kind of paint ({program}).");
            }
            material.SetKeyword(keyword, true);
        }

        /// Give a material of the ordered path the clip code of `clip`, through
        /// the local keywords of `KindSetKeywords.ClipKeyword`, and turn the
        /// keywords of the other states off.
        ///
        /// **Refused when the shader does not declare one of them.** A run that
        /// a clip box cuts would then draw outside it, with nothing reporting
        /// why.
        private static void SetClipState(Material material, OrderedClip clip)
        {
            foreach (OrderedClip state in Enum.GetValues(typeof(OrderedClip)))
            {
                var name = KindSetKeywords.ClipKeyword(state);
                if (name == null)
                {
                    continue;
                }
                if (!Declares(material, name, out var keyword))
                {
                    throw new DashscenePainterException(
                        $"the shader '{material.shader.name}' does not declare {name}, which "
                        + $"selects its clip code for {state}.");
                }
                material.SetKeyword(keyword, state == clip);
            }
        }

        /// How many instances batch `b` holds, of the ones being drawn.
        ///
        /// **Clamped at zero.** Capacity doubles, so the last batches are
        /// routinely empty — a negative here would be read as a count by the
        /// loop that writes visible instances.
        private int InstancesInBatch(int b)
        {
            var start = b * _instancesPerBatch;
            return Math.Max(Math.Min(_instancesPerBatch, InstanceCount - start), 0);
        }

        private static unsafe T* Malloc<T>(int count) where T : unmanaged
        {
            return (T*)UnsafeUtility.Malloc(
                UnsafeUtility.SizeOf<T>() * (long)Math.Max(count, 1),
                UnsafeUtility.AlignOf<T>(),
                Allocator.TempJob);
        }

        /// Grow the buffer if this frame needs more room, then upload.
        ///
        /// **Nothing is allocated on a frame that fits, and only the dirty rows
        /// are sent — which together are R-T4.** The rule asks for a CPU frame
        /// cost of "dirty-range instance-buffer upload from the rect table +
        /// submission. Nothing else". Before story #1446 the whole staging array
        /// was uploaded on every commit, dirty set or not: on the document
        /// `just unity-render` draws, and on the `RawBuffer` rung, 5232 bytes
        /// for the 1392 that carry the frame's sixteen instances. A commit that
        /// keeps every rect's instance count now sends only the rows its dirty
        /// rects name, and the packer is what decides which those are —
        /// `FramePacker.LastPackWasPartial` and `DirtyRanges`.
        ///
        /// **The full pack keeps sending the whole array**, and that is not an
        /// oversight: a full pack has moved rows the dirty set does not name —
        /// a node that gained a stroke pushes every instance behind it along —
        /// so there is no range that describes it.
        ///
        /// Capacity grows by doubling and never shrinks, and the batches are
        /// added once per growth rather than once per frame — a first version
        /// sized the buffer to the exact instance count, which reallocated the
        /// `GraphicsBuffer` and re-added every batch on any frame where a
        /// single node appeared or left.
        ///
        /// **Five conditions gate the ranged path, and only the first is the
        /// packer's** — [`InstanceUpload.CanSendRanges`] states them and
        /// `unity/ffi-check` drives every one of them false in turn. Failing
        /// any costs a whole upload and nothing else: a successful partial pack
        /// leaves the packer's arrays holding the WHOLE of this commit, clean
        /// rects included, so `FillStaging()` over them is correct either way.
        private void UploadInstances()
        {
            _uploadedWords = 0;
            _uploads = 0;

            if (InstanceCount == 0)
            {
                // The batches stay. A frame with nothing in it draws nothing
                // because `OnPerformCulling` emits no command, not because the
                // batches were torn down and will be rebuilt next frame.
                LastUpload = new InstanceUpload(UploadKind.None, 0, 0, 0);
                return;
            }

            // **Read before `EnsureCapacity`, which is what can replace it.**
            var held = _instanceBuffer;
            EnsureCapacity(InstanceCount);

            // **The decision is `InstanceUpload.CanSendRanges`'s, not this
            // member's.** Nothing compiles or runs this file, so a predicate
            // written here could only be scanned — and a scan that finds three
            // clause spellings cannot tell an `&&` from an `||`.
            // `unity/ffi-check` drives that member's truth table instead.
            var ranged = InstanceUpload.CanSendRanges(
                _packer.LastPackWasPartial,
                _haveUploaded,
                _uploadedGeneration,
                _packer.PackedGeneration,
                ReferenceEquals(held, _instanceBuffer),
                _haveStagedHead && _stagedToWorld == DocumentToWorld);

            if (!ranged)
            {
                FillStaging();
                UploadRows(0, _staging.Length);
                LastUpload = new InstanceUpload(
                    UploadKind.Whole, _uploads, _uploadedWords, InstanceCount);
                _uploadedGeneration = _packer.PackedGeneration;
                _haveUploaded = true;
                return;
            }

            var strideWords = _batchStrideBytes / 4;

            // **Indexed, not `foreach`.** `DirtyRanges` is declared
            // `IReadOnlyList<T>`, and iterating a `List<T>` through an
            // interface boxes its struct enumerator onto the heap — measured at
            // 40 bytes, every frame, on precisely the path R-T4's allocation
            // half is about. The two lists below are concrete `List<T>` fields,
            // whose `foreach` binds the struct enumerator directly.
            var ranges = _packer.DirtyRanges;
            for (var r = 0; r < ranges.Count; r++)
            {
                var range = ranges[r];
                StreamLayout.Cut(_instancesPerBatch, range.Offset, range.Count, _pieces);
                foreach (var piece in _pieces)
                {
                    // **One list, written into and then sent.** The words this
                    // frame writes and the words it uploads are the same
                    // ranges by construction rather than by two formulas that
                    // have to agree — a version where they disagreed would put
                    // correct rows into the staging array and send a different
                    // slice of it, which no golden catches, because every
                    // golden is drawn from a full pack.
                    //
                    // The head this batch opens with — the two transforms — is
                    // not rewritten here, and `CanSendRanges`' `sameHead` is
                    // what makes that safe: the head is the host's transform
                    // rather than the commit's, so a frame that moved it takes
                    // the whole path instead.
                    StreamLayout.Ranges(
                        _instancesPerBatch, strideWords, piece.Batch, piece.Row, piece.Rows,
                        _wordRanges);
                    WriteStreams(
                        _wordRanges, piece.Batch * _instancesPerBatch + piece.Row, piece.Rows);
                    foreach (var (first, count) in _wordRanges)
                    {
                        UploadRows(first, count);
                    }
                }
            }

            LastUpload = new InstanceUpload(
                UploadKind.Ranges, _uploads, _uploadedWords,
                InstanceUpload.RowsIn(_uploadedWords));
            _uploadedGeneration = _packer.PackedGeneration;
            _haveUploaded = true;
        }

        /// Send `count` words of the staging array, starting at `first`.
        ///
        /// **The one member that writes the instance buffer**, so that
        /// [`LastUpload`] is derived from what was sent rather than from what
        /// the caller meant to send. `unity/package-gate`'s `dirty_range_upload`
        /// holds it to being the only one.
        private void UploadRows(int first, int count)
        {
            _instanceBuffer.SetData(_staging, first, first, count);
            _uploadedWords += count;
            _uploads++;
        }

        /// How many instances one batch window holds.
        ///
        /// Under `ConstantBuffer` this is what the device's own window size
        /// leaves after the shared head — R-E15, read from the running device
        /// rather than compared against a literal. Under `RawBuffer` there is
        /// no window, so it is a capacity this painter chooses and doubles.
        private int InstancesPerBatch(int wanted)
        {
            if (Rung != BrgRung.ConstantBuffer)
            {
                var size = Math.Max(_instancesPerBatch, 64);
                while (size < wanted)
                {
                    size *= 2;
                }
                return size;
            }

            // **Sized from the ALIGNED window, not the raw one.** The stride
            // handed to `AddBatch` must be a multiple of the device's
            // alignment AND no larger than its window, so the budget a batch
            // may spend is the largest aligned value inside the window. A
            // first version sized from the raw window and clamped the stride
            // afterwards, which threw on exactly the shape it was written for:
            // a 16000-byte window with a 256-byte alignment fits 198 instances
            // by the raw figure and only 195 by the aligned one.
            var alignment = Math.Max(ConstantBufferAlignmentBytes, 1);
            var budget = ConstantBufferWindowBytes / alignment * alignment;
            var usable = budget - HeadBytes;
            var fit = usable / BytesPerInstance;
            if (fit < 1)
            {
                throw new DashscenePainterException(
                    $"the device reports a {ConstantBufferWindowBytes}-byte constant-buffer "
                    + $"window and a {alignment}-byte alignment, leaving {budget} usable "
                    + $"bytes, which do not hold one {BytesPerInstance}-byte instance after "
                    + $"{HeadBytes} bytes of shared data.");
            }

            // Also bounded by `MaxInstancesPerDrawCommand`. Not required by
            // R-E20 — a batch now holds one draw command per instance
            // regardless — but it keeps a batch's capacity bounded.
            return Math.Min(fit, MaxInstancesPerDrawCommand);
        }

        /// Make room for `wanted` instances, reallocating only if it is short.
        private void EnsureCapacity(int wanted)
        {
            var perBatch = InstancesPerBatch(wanted);
            if (_instanceBuffer != null
                && _instancesPerBatch == perBatch
                && _batchCount * perBatch >= wanted)
            {
                return;
            }

            // **Captured before `RemoveBatches` zeroes it.** The doubling below
            // amortises growth by starting from the count already allocated; a
            // first version read `_batchCount` after the call that sets it to
            // zero, so it always started from one and the comment described an
            // amortisation the code could not perform.
            var had = _batchCount;
            RemoveBatches();
            _instancesPerBatch = perBatch;
            _batchStrideBytes = BatchStrideBytes(perBatch);

            var needed = (wanted + perBatch - 1) / perBatch;
            var batches = Math.Max(had, 1);
            while (batches < needed)
            {
                batches *= 2;
            }

            // `_batchCount` is assigned only once the batches exist. Setting it
            // first and then throwing from `new GraphicsBuffer` would leave the
            // culling callback indexing an empty `_batches` array.
            AllocateInstanceBuffer(batches);
            AddBatches(batches);
            _batchCount = batches;
        }

        private int BatchStrideBytes(int perBatch)
        {
            var bytes = HeadBytes + perBatch * BytesPerInstance;
            if (Rung != BrgRung.ConstantBuffer)
            {
                return bytes;
            }

            // R-E15's second half: every window offset is aligned to the byte
            // count the device reports.
            //
            // **Rounding up can pass the window Unity forbids exceeding.**
            // `UnityEngine.CoreModule.xml` says of `AddBatch`'s `windowSize`:
            // "If this is a constant buffer, this value must be less or equal
            // to BatchRendererGroup.GetConstantBufferMaxWindowSize." A window
            // that is not a multiple of its own alignment rounds past itself —
            // 16000 with a 256-byte alignment gives 16128 — so the aligned
            // stride is clamped DOWN to the largest aligned value the window
            // holds. On the one adapter measured (16384 / 256) the two agree,
            // which is why nothing would have caught this at run time.
            var alignment = Math.Max(ConstantBufferAlignmentBytes, 1);
            var aligned = (bytes + alignment - 1) / alignment * alignment;

            // `InstancesPerBatch` sized this batch out of the aligned budget, so
            // the round-up above cannot pass the window. Asserted rather than
            // clamped: a clamp here would silently paper over the two going out
            // of step, which is the defect this pair already had once.
            // **A stride that is not a multiple of four cannot be expressed.**
            // `AllocateInstanceBuffer` and `FillStaging` both divide it by 4 to
            // reach a word index while `AddBatch` takes the untruncated byte
            // offset, so batch 1 onward would read its properties up to three
            // bytes from where the writer put them. A device reporting an
            // alignment that is not a multiple of 4 is the only way in.
            if (aligned % 4 != 0)
            {
                throw new DashscenePainterException(
                    $"the device's {alignment}-byte constant-buffer alignment gives a "
                    + $"{aligned}-byte batch stride, which is not a multiple of 4. The "
                    + "instance buffer is addressed in 4-byte words, so this stride cannot "
                    + "be expressed.");
            }

            var budget = ConstantBufferWindowBytes / alignment * alignment;
            if (aligned > budget)
            {
                throw new DashscenePainterException(
                    $"a batch stride of {aligned} bytes exceeds the {budget}-byte aligned "
                    + $"window the device allows ({ConstantBufferWindowBytes} bytes, "
                    + $"{alignment}-byte alignment). InstancesPerBatch and BatchStrideBytes "
                    + "have gone out of step.");
            }
            return aligned;
        }

        private void AllocateInstanceBuffer(int batches)
        {
            _instanceBuffer?.Dispose();
            var words = batches * _batchStrideBytes / 4;
            _instanceBuffer = new GraphicsBuffer(
                Rung == BrgRung.ConstantBuffer
                    ? GraphicsBuffer.Target.Constant
                    : GraphicsBuffer.Target.Raw,
                words,
                4);
            // Zeroed here and never again. The first sixteen bytes of every
            // window MUST be zero — that is the address a metadata value of 0
            // resolves to — and a `new uint[]` is already zero. Rows past
            // `InstanceCount` keep whatever a previous frame left, which no
            // draw command references.
            _staging = new uint[words];
        }

        /// Lay the instance data out as the metadata offsets say it is.
        ///
        /// Structure of arrays within each batch: property P's value for
        /// instance i sits at `offset(P) + i * 16`, which is what
        /// `ComputeDOTSInstanceDataAddress` computes on the shader side.
        private void FillStaging()
        {
            var toWorld = DocumentToWorld;
            _stagedToWorld = toWorld;
            _haveStagedHead = true;
            // Inverted once, not once per batch. `Matrix4x4.inverse` is a real
            // computation and every batch writes the same value — a document is
            // one sheet.
            var toObject = toWorld.inverse;

            for (var b = 0; b < _batchCount; b++)
            {
                var baseWord = b * _batchStrideBytes / 4;

                // Bytes 0..16 stay zero — the address a metadata value of 0
                // resolves to. Then the two transforms, shared by every
                // instance in this window rather than repeated per instance:
                // a document is one sheet, so its object-to-world is one value
                // and ninety-six bytes an instance would be paid for nothing.
                WritePackedMatrix(baseWord + 4, toWorld);
                WritePackedMatrix(baseWord + 4 + 12, toObject);

                // **The same member the ranged path uses**, over the whole of
                // this batch rather than a window of it. One statement of where
                // a stream sits, so the two paths cannot drift apart — and it
                // is the statement `unity/ffi-check` executes, which the byte
                // arithmetic that used to be written here was not.
                var inBatch = InstancesInBatch(b);
                StreamLayout.Ranges(
                    _instancesPerBatch, _batchStrideBytes / 4, b, 0, inBatch, _wordRanges);
                WriteStreams(_wordRanges, b * _instancesPerBatch, inBatch);
            }
        }

        /// Write `rows` rows, from instance `first` of the packer's arrays, into
        /// the five word ranges `at` names.
        ///
        /// **The one place a stream's identity is stated**: `at[0]` is `Quad`,
        /// `at[1]` `Corners`, and so on in the order `StreamLayout.Streams`
        /// counts and `PaintProperties.All` declares. Both upload paths write through
        /// here, so a stream that moved would move for both.
        private void WriteStreams(List<(int First, int Count)> at, int first, int rows)
        {
            WriteFloats(at[0].First, _packer.Quad, first, rows);
            WriteFloats(at[1].First, _packer.Corners, first, rows);
            WriteFloats(at[2].First, _packer.Shade, first, rows);
            WriteFloats(at[3].First, _packer.Pivot, first, rows);
            WriteUints(at[4].First, _packer.Paint, first, rows);
        }

        private void WriteFloats(int word, float[] source, int firstInstance, int count)
        {
            for (var i = 0; i < count * 4; i++)
            {
                _staging[word + i] = Bits(source[firstInstance * 4 + i]);
            }
        }

        private void WriteUints(int word, uint[] source, int firstInstance, int count)
        {
            for (var i = 0; i < count * 4; i++)
            {
                _staging[word + i] = source[firstInstance * 4 + i];
            }
        }

        /// A `float4x4` as the `float3x4` BatchRendererGroup expects.
        ///
        /// Twelve floats, column-major, with the bottom row dropped: BRG's
        /// `unity_ObjectToWorld` is declared `float3x4` and a full matrix
        /// written here would put the next property's first word inside it.
        private void WritePackedMatrix(int word, Matrix4x4 m)
        {
            // Written straight into the staging buffer. A first version built a
            // `float[12]` here first — a heap allocation twice per batch per
            // frame, in the class whose own documentation says nothing is
            // allocated on a frame that fits.
            _staging[word] = Bits(m.m00);
            _staging[word + 1] = Bits(m.m10);
            _staging[word + 2] = Bits(m.m20);
            _staging[word + 3] = Bits(m.m01);
            _staging[word + 4] = Bits(m.m11);
            _staging[word + 5] = Bits(m.m21);
            _staging[word + 6] = Bits(m.m02);
            _staging[word + 7] = Bits(m.m12);
            _staging[word + 8] = Bits(m.m22);
            _staging[word + 9] = Bits(m.m03);
            _staging[word + 10] = Bits(m.m13);
            _staging[word + 11] = Bits(m.m23);
        }

        /// One float's bits, as the raw word the instance buffer carries.
        private static uint Bits(float value)
        {
            return unchecked((uint)BitConverter.SingleToInt32Bits(value));
        }

        private void AddBatches(int batches)
        {
            _batches = new BatchID[batches];
            var metadata = new NativeArray<MetadataValue>(7, Allocator.Temp);
            try
            {
                for (var b = 0; b < batches; b++)
                {
                    // **Which rung carries the batch's byte offset — issue
                    // #1389.** On `ConstantBuffer` the window carries it and
                    // the metadata stays window-relative. On `RawBuffer` there
                    // is no window: Unity requires BOTH window parameters to be
                    // zero and rejects the batch otherwise — with a log line
                    // rather than an exception — so the offset is folded into
                    // the metadata instead. Passing it as a window offset on
                    // this rung refused every batch after the first and left
                    // `_batches[b]` at its default.
                    //
                    // **Unreachable through the shipped path today**, because
                    // `InstancesPerBatch` doubles until one batch covers the
                    // whole document on this rung, so `b` is always zero and
                    // the offset is always zero. It was exercised by capping
                    // that capacity to 64 so eight batches were allocated —
                    // macOS/Metal, 2026-08-31: before this change Unity refused
                    // seven of the eight and the frame came back empty; after
                    // it, none were refused and the frame matched the
                    // single-batch one. That cap is not a shipped path, so no
                    // test claims this.
                    //
                    // The shared transforms carry NO per-instance bit, so every
                    // instance reads the same one — that is the whole reason a
                    // UI document costs eighty bytes an instance rather than a
                    // hundred and seventy-six.
                    var window = Rung == BrgRung.ConstantBuffer ? 0 : b * _batchStrideBytes;
                    metadata[0] = Shared("unity_ObjectToWorld", window + 16);
                    metadata[1] = Shared("unity_WorldToObject", window + 16 + 48);
                    var props = window + HeadBytes;
                    var stride = _instancesPerBatch * 16;
                    metadata[2] = PerInstance(PaintProperties.Quad, props);
                    metadata[3] = PerInstance(PaintProperties.Corners, props + stride);
                    metadata[4] = PerInstance(PaintProperties.Shade, props + 2 * stride);
                    metadata[5] = PerInstance(PaintProperties.Pivot, props + 3 * stride);
                    metadata[6] = PerInstance(PaintProperties.Paint, props + 4 * stride);

                    _batches[b] = _brg.AddBatch(
                        metadata,
                        _instanceBuffer.bufferHandle,
                        Rung == BrgRung.ConstantBuffer ? (uint)(b * _batchStrideBytes) : 0u,
                        Rung == BrgRung.ConstantBuffer ? (uint)_batchStrideBytes : 0u);
                }
            }
            finally
            {
                metadata.Dispose();
            }
        }

        private static MetadataValue PerInstance(string name, int byteOffset)
        {
            return new MetadataValue
            {
                NameID = Shader.PropertyToID(name),
                // The high bit is what makes an address per-instance: without
                // it every instance reads the value at this one offset.
                Value = 0x80000000 | (uint)byteOffset,
            };
        }

        private static MetadataValue Shared(string name, int byteOffset)
        {
            return new MetadataValue
            {
                NameID = Shader.PropertyToID(name),
                Value = (uint)byteOffset,
            };
        }

        /// Upload the five heap tables, and decide whether the binding they
        /// are read through still holds.
        ///
        /// **Every call site takes the reallocation, not one of them.** Any of
        /// the five tables can be the one that grows, and a growth disposes the
        /// `GraphicsBuffer` the materials name — so a `|=` on four of them
        /// leaves every material naming freed native memory the first time the
        /// fifth outgrows its own.
        private void UploadHeap()
        {
            _heapBindingPending |= Upload(
                ref _paintBuffer, ref _paintStaging, ref _uploadedPaintFloats,
                _packer.Paints, _packer.PaintFloats);
            _heapBindingPending |= Upload(
                ref _clipBuffer, ref _clipStaging, ref _uploadedClipFloats,
                _packer.ClipBoxes, _packer.ClipFloats);
            _heapBindingPending |= Upload(
                ref _strokeBuffer, ref _strokeStaging, ref _uploadedStrokeFloats,
                _packer.Strokes, _packer.StrokeFloats);
            // The occlusion pieces' quads (story #1450). Rebuilt by every pack
            // and sent only when it changed, like the three tables above; a
            // frame with no cut piece still gets the one-row buffer `Upload`
            // keeps, so the binding never names nothing.
            _heapBindingPending |= Upload(
                ref _extentBuffer, ref _extentStaging, ref _uploadedExtentFloats,
                _packer.Extents, _packer.ExtentFloats);
            _heapBindingPending |= Upload(
                ref _glyphBuffer, ref _glyphStaging, ref _uploadedGlyphFloats,
                _packer.Glyphs, _packer.GlyphFloats);

            // **The other half of what the binding carries.** `BindHeap` binds
            // four buffers and one `Vector4`, and the `Vector4` moves with no
            // reallocation at all: `EdgeWidth` on every change of drawable
            // extent, `SolidBase` and `GradientBase` whenever the paint table's
            // layout changes. Compared here rather than in `BindHeap` because
            // this is the member `Draw` reads the flag after.
            //
            // **`Vector4.operator ==` is Unity's tolerant one**: it takes the
            // Euclidean distance between the two rows over all four components
            // at once and calls them equal below 1e-5. That is the right
            // comparison here rather than a trap, and the reason rests on what
            // the row carries: the two bases and the strip's row count are
            // counts, so any change in one of them moves the distance by at
            // least 1, and the only continuous component is the anti-aliasing
            // width, which cannot move a pixel while it moves that distance
            // less than 1e-5. A second continuous component would need this
            // read again.
            var scalars = Scalars();
            if (scalars != _boundScalars) { _heapBindingPending = true; }
        }

        /// Copy the committed gradient strip into the texture the shading
        /// samples, on the frames that need it.
        ///
        /// **The strip is not baked twice.** `dashpaint::gradient_strip` bakes
        /// one 256-texel ramp per gradient row at the commit whose gradient
        /// rows changed, and this copies those bytes; the C# does not evaluate
        /// a ramp anywhere, which is what makes the two painters' gradients the
        /// same function rather than two implementations of one.
        ///
        /// **Three frames need work and no others.** A frame whose generation
        /// moved copies the rows. A frame whose ROW COUNT moved also mints a
        /// new texture — `Texture2D` has no resize — and raises
        /// [`_heapBindingPending`], which is that flag's fifth reason. Every
        /// other frame does nothing, which is the R-T4 property the generation
        /// exists for: a scene animating a box position re-uploads nothing.
        ///
        /// **A document replacement re-uploads whatever the generation says.**
        /// The generation is counted within one arena's commit chain, so a
        /// replaced document starts again and its 1 can follow the previous
        /// document's 1 while naming different colours.
        ///
        /// **`LoadRawTextureData` from the library's own pointer**, with no
        /// managed copy in between: the rows are valid while this lease is
        /// outstanding, because every call that would commit is refused until
        /// it is released.
        private void UploadStrip(FrameLease lease)
        {
            var strip = lease.Runtime.GradientStrip();
            var rows = (int)strip.Rows.CountAsLong;

            // R-E17's rule, applied to a slice that does not travel in
            // `DsFrame` and so is not covered by `FrameLease.ValidateStrides`.
            // Checked even when the count is zero: the header documents the
            // stride as this build's row size whether or not any row exists, so
            // an empty strip is the cheapest place to see a library that bakes
            // a different width.
            if (strip.Rows.StrideAsLong != StripRowBytes)
            {
                throw new DashsceneStrideMismatchException(
                    PaintMaterialProperties.GradientStrip,
                    StripRowBytes,
                    strip.Rows.StrideAsLong);
            }

            // A document with no gradient still binds a texture: the shading
            // declares the sampler for every class, and a declared sampler with
            // nothing bound reads whatever Unity leaves there.
            var height = rows > 0 ? rows : 1;
            if (_stripTexture == null || _stripTexture.height != height)
            {
                if (_stripTexture != null)
                {
                    UnityEngine.Object.DestroyImmediate(_stripTexture);
                }

                // **Linear, not sRGB.** A stop's components are sRGB-encoded
                // and this project blends in that space, so the sampler must
                // hand back the stored code points unconverted — which is
                // exactly what the stop loop this replaced read out of the
                // heap. Bilinear and clamped is the mechanism itself: between
                // two texel centres a filtered read is the linear interpolation
                // the ramp is already made of.
                _stripTexture = new Texture2D(
                    StripWidth, height, TextureFormat.RGBA32, mipChain: false, linear: true)
                {
                    name = "Dashscene Gradient Strip",
                    hideFlags = HideFlags.HideAndDontSave,
                    filterMode = FilterMode.Bilinear,
                    wrapMode = TextureWrapMode.Clamp,
                };
                _stripRows = height;
                _stripUploaded = false;
                _heapBindingPending = true;

                if (rows == 0)
                {
                    // **The placeholder is zeroed, and only the placeholder.**
                    // A `Texture2D`'s contents before its first `Apply` are
                    // whatever the allocator held, and the copy below is the
                    // only thing that would define them — which a document with
                    // no gradient never reaches. No fragment samples this
                    // texture, because a gradient instance names a gradient row
                    // and this document has none; the fill is what makes that a
                    // property of the texture rather than one a reader has to
                    // reconstruct from the packer. A real strip pays nothing:
                    // its copy is the next statement.
                    _stripTexture.LoadRawTextureData(new byte[StripRowBytes]);
                    _stripTexture.Apply(updateMipmaps: false, makeNoLongerReadable: false);
                }
            }

            // **The decision is [`GradientStripUpload.AlreadyUploaded`]'s and
            // not this member's**, for `HeapUpload.AlreadyUploaded`'s reason:
            // it is arithmetic over four values, it lives outside
            // `Runtime/Engine/` so `unity/ffi-check` executes it, and getting
            // it wrong in the "already there" direction freezes the document's
            // gradients for the life of the painter.
            //
            // **Before the empty-strip return, not after it.** A document with
            // no gradient is still a commit whose strip this texture describes,
            // and a frame that returned without recording it would leave the
            // PREVIOUS document's bake named here. The generation restarts per
            // document, so a later commit of the new document can report the
            // same number the old one's cached bake carries: document A ships a
            // gradient at generation 1, document B replaces it with none — the
            // row count is unchanged, so no texture is minted, and the
            // replacement flag is consumed by that frame — and B's own first
            // gradient then arrives at a generation this painter believes it
            // has already uploaded. B's gradients would draw A's colours until
            // something else resized the texture.
            if (GradientStripUpload.AlreadyUploaded(
                    _stripUploaded, lease.DocumentReplaced, strip.Generation, _stripGeneration))
            {
                return;
            }

            // Past the skip, this frame owns the texture's contents.
            _stripGeneration = strip.Generation;
            _stripUploaded = true;

            if (rows == 0)
            {
                return;
            }

            _stripTexture.LoadRawTextureData(strip.Rows.Ptr, rows * StripRowBytes);
            _stripTexture.Apply(updateMipmaps: false, makeNoLongerReadable: false);
        }

        /// Toggle the `DS_HAS_*` keywords that the document's kind set decides.
        ///
        /// **`KindSetKeywords.DocumentBits` says which.** Both on a lit
        /// painter's class material, and `DS_HAS_STROKES` alone on an overlay
        /// painter's general ones. The clip keywords on the ordered path, and
        /// the keyword that selects a program, are not set here:
        /// [`SetClipState`] and [`EnableProgram`] set them once, when the
        /// material is made. So the text materials, which declare no
        /// `DS_HAS_STROKES`, are not walked.
        ///
        /// **Only when the bits changed.** The bits are what moves; the keyword
        /// state belongs to the material and stays where it was put. Unity
        /// rebuilds a material's variant selection on every keyword write, so a
        /// painter that wrote the same set every frame would pay that on every
        /// frame of a steady scene — the same cost story #1445 removed from the
        /// heap binding.
        ///
        /// **Masked, not compared whole.** Bits above the two named are
        /// reserved and read as zero today, and `dashscene.h` asks a caller to
        /// mask the ones it knows so a later bit does not turn an equality test
        /// false.
        ///
        /// **The mapping is [`KindSetKeywords.KeywordsFor`] and not a second
        /// one here.** `unity/ffi-check` compiles `Runtime/**` and excludes
        /// `Runtime/Engine/**`, so a mapping written in this file could be read
        /// as text by `unity/package-gate` and executed by nothing without a
        /// Unity editor.
        private void ApplyKindSet(uint bits)
        {
            bits &= KindSetKeywords.Known;
            if (_kindSetApplied && bits == _kindSet)
            {
                return;
            }

            for (var i = 0; i < _classMaterials.Length; i++)
            {
                var own = KindSetKeywords.DocumentBits(
                    PathFor(_materialClass), DrawRouting.ProgramAt(i));
                SetKeywords(
                    _classMaterials[i],
                    KindSetKeywords.KeywordsFor(own),
                    KindSetKeywords.KeywordsFor(bits & own));
            }

            _kindSet = bits;
            _kindSetApplied = true;
        }

        /// Set every keyword in `all` on one material, on where `enabled` names
        /// it and off where it does not.
        ///
        /// **Through `LocalKeyword`, and a keyword the material's shader does
        /// not declare is skipped.** `Material.EnableKeyword(string)` against
        /// such a name falls back to the global keyword space, which is
        /// process-wide and which issue #1297 is about.
        private static void SetKeywords(Material material, string[] all, string[] enabled)
        {
            for (var i = 0; i < all.Length; i++)
            {
                if (Declares(material, all[i], out var keyword))
                {
                    material.SetKeyword(keyword, Array.IndexOf(enabled, all[i]) >= 0);
                }
            }
        }

        /// Whether `material`'s shader declares `name`, and the keyword handle
        /// if it does.
        ///
        /// **One place that constructs a `LocalKeyword`, because its callers
        /// must agree.** [`SetKeywords`] writes the state and
        /// [`EnabledKindSetKeywords`] reads it back for the render gate, and a
        /// reader that resolved a keyword differently from the writer would
        /// report a set the material does not carry — which is the one thing
        /// that read-back exists not to do. [`CarriesKeywordsOf`],
        /// [`EnableProcedural`], [`EnableProgram`] and [`SetClipState`] are the
        /// other callers.
        ///
        /// A keyword no shader declares is skipped rather than enabled:
        /// `Material.EnableKeyword(string)` against such a name falls back to
        /// the GLOBAL keyword space, which is process-wide and which issue
        /// #1297 is about. `Text.shader` is the case — it declares no
        /// `DS_HAS_STROKES`, because its arm returns before the stroke branch.
        private static bool Declares(Material material, string name, out LocalKeyword keyword)
        {
            keyword = new LocalKeyword(material.shader, name);
            return keyword.isValid;
        }

        /// The `_DsGlobals` row, in the order the shading reads it.
        ///
        /// One expression, because [`UploadHeap`] compares it against what
        /// [`BindHeap`] last bound and two spellings of the same row would make
        /// that comparison a comparison of two constructions.
        private Vector4 Scalars()
        {
            return new Vector4(
                EdgeWidth, _packer.SolidBase, _packer.GradientBase, _stripRows);
        }

        /// Upload one heap table as `float4` rows.
        ///
        /// Rounded up to a whole `float4`, and **never zero-length**: a
        /// `StructuredBuffer` the shader declares must be bound even when the
        /// document has no gradient, or every draw that reads it is skipped
        /// with a binding error rather than drawing the fills that do exist.
        ///
        /// The buffer grows by doubling and the staging array with it, so a
        /// steady document allocates nothing here — the same R-T4 rule the
        /// instance buffer follows. `GraphicsBuffer.count` is the allocated row
        /// count rather than the used one, so the comparison below is against
        /// capacity.
        ///
        /// **Returns whether it (re)created the buffer**, which the caller
        /// needs and this member cannot record: it is `static` over a
        /// `ref GraphicsBuffer` — the five tables are five fields — so it can
        /// set no instance field of its own.
        ///
        /// **An unchanged table is not sent again**, and the decision is
        /// [`HeapUpload.AlreadyUploaded`]'s rather than this member's: it is
        /// arithmetic over two arrays, it lives outside `Runtime/Engine/` so
        /// `unity/ffi-check` executes it, and getting it wrong in the "already
        /// there" direction freezes a table's contents for the life of the
        /// painter. Most commits move one table and leave four, and on a
        /// settled scene they move none. What the skip assumes is that a
        /// `GraphicsBuffer` keeps its contents between frames while nothing
        /// here disposes it; a graphics device that dropped them under a
        /// painter this member had stopped writing to would draw the last
        /// uploaded picture, which is issue #1467.
        private static bool Upload(
            ref GraphicsBuffer buffer,
            ref float[] staging,
            ref int uploaded,
            float[] source,
            int floats)
        {
            var rows = Math.Max((floats + 3) / 4, 1);
            var reallocated = false;
            if (buffer == null || buffer.count < rows)
            {
                reallocated = true;

                // A fresh buffer holds nothing this painter wrote, so the
                // comparison below cannot be taken against the staging array
                // that was just replaced.
                uploaded = -1;
                // **Read before disposing.** A first version called
                // `buffer?.Dispose()` and then read `buffer?.count` to seed the
                // doubling — a property read on a released native object, which
                // is reached on the second growth of any heap table.
                var capacity = Math.Max(buffer?.count ?? 0, 1);
                buffer?.Dispose();
                while (capacity < rows)
                {
                    capacity *= 2;
                }
                buffer = new GraphicsBuffer(GraphicsBuffer.Target.Structured, capacity, 16);
                staging = new float[capacity * 4];
            }

            if (HeapUpload.AlreadyUploaded(staging, source, uploaded, floats))
            {
                return reallocated;
            }

            var live = Math.Min(floats, source.Length);

            // Only the live floats are copied. What sits past them is whatever
            // a previous frame left, and this frame's instances do not use it —
            // the same reasoning the instance staging buffer uses for the rows
            // past `InstanceCount`. One load can reach it: a whole box reads row
            // 0 of `_DsExtents`, live or not, and discards the value.
            Array.Copy(source, staging, live);
            // **Only the live rows.** A first version pushed the whole doubled
            // capacity every frame — thousands of stale `float4`s for a
            // document that had once been large. The instance buffer had the
            // same cost and a different fix: story #1446 sends the rows a
            // commit's dirty rects name rather than a prefix of the array,
            // because an instance row moves when a rect ahead of it changes
            // shape and a heap row does not — a changed paint earns a new
            // interned row instead.
            buffer.SetData(staging, 0, 0, rows * 4);
            uploaded = floats;
            return reallocated;
        }

        /// Bind the paint heap on every material this painter draws with.
        ///
        /// **Per material and not process-wide, and that is issue #1297's
        /// fix.** `Shader.SetGlobalBuffer` and `Shader.SetGlobalVector` bind
        /// into one namespace the whole process shares, so two painters shaded
        /// from one heap and the last one to draw supplied the gradients,
        /// strokes and clip boxes every painter's fragments read. A painter
        /// binds its own materials here, and a second painter in the same
        /// process reaches none of them.
        ///
        /// **Every material, and on every frame the binding went stale.** A
        /// heap buffer is reallocated when its table outgrows it, so a binding
        /// taken once at construction would name a freed buffer after the first
        /// growth — and [`SetAtlases`] mints text materials long after the
        /// constructor has run, so there is no earlier moment at which the set
        /// of materials is complete. What decides "went stale" is
        /// [`HeapBindingPending`], raised by the five reasons the binding has:
        /// a reallocation, a new atlas set, a released one, a change of the
        /// scalars, and — since story #1449 — a gradient strip whose ROW COUNT
        /// moved, which mints a new `Texture2D` because a texture cannot be
        /// resized and leaves every material naming the previous one.
        private void BindHeap()
        {
            var scalars = Scalars();
            _boundScalars = scalars;
            _heapBindingPending = false;
            HeapBindCount++;
            for (var i = 0; i < _classMaterials.Length; i++)
            {
                BindHeapTo(_classMaterials[i], scalars);
            }
            for (var i = 0; i < _textMaterials.Length; i++)
            {
                BindHeapTo(_textMaterials[i], scalars);
                // **The glyph rows go on the text materials alone**, because
                // the shading declares `_DsGlyphs` under `DASHSCENE_CLASS_TEXT`
                // and no other class can reach a glyph run. **The sheet itself
                // is not here** — `SetAtlases` binds it, one texture per
                // material, because a document may name more than one.
                _textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);
            }
        }

        /// Bind the four tables every class reads, the gradient strip, and the
        /// scalars, on one material.
        ///
        /// **The strip goes here and not beside the glyph rows**, though only a
        /// gradient fragment samples it: the shading declares the sampler for
        /// every class, and a material whose shader declares one and whose
        /// painter bound nothing reads an unbound sampler.
        private void BindHeapTo(Material material, Vector4 scalars)
        {
            material.SetBuffer(PaintsId, _paintBuffer);
            material.SetBuffer(ClipBoxesId, _clipBuffer);
            material.SetBuffer(StrokesId, _strokeBuffer);
            material.SetBuffer(ExtentsId, _extentBuffer);
            material.SetTexture(GradientStripId, _stripTexture);
            material.SetVector(ScalarsId, scalars);
        }

        private void RemoveBatches()
        {
            if (_brg == null)
            {
                return;
            }

            for (var b = 0; b < _batches.Length; b++)
            {
                if (_batches[b] != default)
                {
                    _brg.RemoveBatch(_batches[b]);
                }
            }
            _batches = Array.Empty<BatchID>();
            _batchCount = 0;
        }

        /// The unit quad every instance on the BatchRendererGroup path draws.
        ///
        /// `[0, 1] x [0, 1]` in the xy plane, so the vertex stage reads a
        /// corner as a fraction of the node's box and needs no per-instance
        /// mesh. Two triangles, wound so the quad faces -z; both material
        /// classes set `Cull Off`, so the winding is documentation rather than
        /// a correctness property.
        private static Mesh UnitQuad()
        {
            var mesh = new Mesh
            {
                name = "Dashscene Unit Quad",
                hideFlags = HideFlags.HideAndDontSave,
                vertices = new[]
                {
                    new Vector3(0.0f, 0.0f, 0.0f),
                    new Vector3(1.0f, 0.0f, 0.0f),
                    new Vector3(1.0f, 1.0f, 0.0f),
                    new Vector3(0.0f, 1.0f, 0.0f),
                },
                triangles = new[] { 0, 1, 2, 0, 2, 3 },
            };
            // The quad is placed by the vertex stage from the instance's own
            // box, so its own bounds say nothing useful. The group's global
            // bounds are what culling uses.
            mesh.bounds = new Bounds(Vector3.zero, Vector3.one);
            return mesh;
        }

        private void ThrowIfDisposed()
        {
            if (_disposed)
            {
                throw new ObjectDisposedException(nameof(BrgPainter));
            }
        }

        /// Releases the group, its buffers and the materials and mesh it minted.
        ///
        /// **Order matters**: the batches name the instance buffer, so they go
        /// first. A `BatchRendererGroup` disposed with batches outstanding
        /// leaves Unity holding a handle to a buffer this object has freed.
        public void Dispose()
        {
            if (_disposed)
            {
                return;
            }
            _disposed = true;

            // **First, so no camera records a run of this painter's once its
            // materials start to go.**
            OrderedDrawPass.Unregister(this);

            // The R-E5 latch is identity only, but it is a strong reference to
            // a pipeline this painter does not own; releasing it here keeps a
            // disposed painter from being that instance's last root.
            _batcherReportedFor = null;

            RemoveBatches();
            // **The runs and the text materials first.** No text material is
            // registered with the group (text takes the ordered path), so this
            // order is not about the group: `ReleaseAtlases` drops the runs
            // that name the text materials and destroys them, and
            // `ReleaseUnityObjects` then disposes the group and destroys the
            // class materials — both before the buffers below are freed.
            ReleaseAtlases();
            ReleaseUnityObjects();

            // **Nothing is unbound here, and that is what binding per material
            // buys.** While these were bound process-wide, a disposed painter
            // left `_DsPaints`, `_DsClipBoxes` and `_DsStrokes` naming released
            // native buffers, which anything drawing a `Dashscene/*` material
            // afterwards would sample — issue #1297's hazard with no live owner
            // at all. The only materials that name these buffers are this
            // painter's own, and `ReleaseAtlases` and `ReleaseUnityObjects`
            // above have destroyed every one of them before the buffers go.
            _instanceBuffer?.Dispose();
            _instanceBuffer = null;
            _orderedBuffer?.Dispose();
            _orderedBuffer = null;
            _paintBuffer?.Dispose();
            _paintBuffer = null;
            _clipBuffer?.Dispose();
            _clipBuffer = null;
            _strokeBuffer?.Dispose();
            _strokeBuffer = null;
            _extentBuffer?.Dispose();
            _extentBuffer = null;
            _glyphBuffer?.Dispose();
            _glyphBuffer = null;
        }

        /// Release the group, the class materials and the mesh, in that order.
        ///
        /// Shared by `Dispose` and by the constructor's failure path, which is
        /// the whole reason it is a method: the two must free the same set, and
        /// a constructor that freed a subset would leak exactly the objects
        /// nobody can reach.
        private void ReleaseUnityObjects()
        {
            _brg?.Dispose();
            _brg = null;

            // The constructor can throw before it has made them all, so an
            // entry can still be null.
            foreach (var material in _classMaterials)
            {
                if (material != null)
                {
                    UnityEngine.Object.DestroyImmediate(material);
                }
            }
            _classMaterials = Array.Empty<Material>();
            if (_mesh != null)
            {
                UnityEngine.Object.DestroyImmediate(_mesh);
                _mesh = null;
            }
            // **After the materials that name it**, on the ordering
            // `the_heap_buffers_are_freed_after_the_materials_that_name_them`
            // holds for the heap buffers: the only materials naming this
            // texture are this painter's own, and `DestroyImmediate` is what
            // makes "destroyed" synchronous.
            if (_stripTexture != null)
            {
                UnityEngine.Object.DestroyImmediate(_stripTexture);
                _stripTexture = null;
                _stripUploaded = false;
            }
        }
    }
}
