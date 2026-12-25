// The committed tables, turned into instances and a paint heap.
//
// **This is the half of the painter that decides what the picture is**, and it
// is engine-independent on purpose: no `UnityEngine` type appears here, so
// `unity/package-compat` compiles it against `netstandard.dll` 2.1.0 and a
// check with no editor can execute it against a real document. The
// `BatchRendererGroup` half in `Runtime/Engine/` uploads what this produces and
// decides nothing about it.
//
// **The order instances are emitted in is the lean painter's**, and matching it
// is the point rather than a convenience: `crates/dashscene-gpu/src/pack.rs`
// emits, per rect, the backdrop, then drop shadows, then the fill, the stacked
// fills and the stroke, then inner shadows. This painter emits the middle group
// and reports the rest by name — so the instances it does emit are in the same
// relative order the other painter puts them in.
//
// **Arrays are reused across frames, and the dirty set is followed.** R-T4 asks
// for a CPU frame cost of "dirty-range instance-buffer upload from the rect
// table + submission, nothing else". The arrays here grow by doubling and never
// shrink, so a steady frame allocates nothing, and since story #1446 a commit
// that keeps every rect's instance count rewrites only the rows its dirty rects
// name — `Spans` records where each rect's rows sit, `LastPackWasPartial` says
// which path a pack took, and `DirtyRanges` is what a painter uploads. Issue
// #708 is the same gap in the lean painter, which packs whole and uploads
// ranges; this packer does both partially, and its predicate is that painter's.
//
// **What the full repack cost, on the document `just unity-render` draws.**
// `goldens/dsb/v03-paint.dsb` carries fourteen rect entries — pinned by
// `crates/dashc/tests/figma_lowering.rs` — and packed to sixteen instances
// until story #1450 cut its rects into occlusion pieces; it packs to 42 since,
// the count `just unity-render`'s "instances:" line prints. Before #1446 every
// commit walked all fourteen and, on the `RawBuffer` rung — the only one any
// device has reported — the painter then sent 5232 bytes of instance buffer,
// on a commit whose dirty set was empty as much as on any other. Of those, the
// 1392 bytes (112 + 16 x 80) carried the sixteen instances then, and the 3472
// bytes (112 + 42 x 80) carry the 42 now. What is still uploaded
// whole on every commit is the HEAP, and deliberately: a changed paint earns a new
// interned row rather than rewriting one, so there is no stable slot to
// rewrite. `docs/design/unity-csharp-host.md`'s gaps list carries the
// derivation, the two tests behind the fourteen, and what the other rung
// costs.
//
// **What a partial pack does not do is walk every rect.** It visits the dirty
// ones, in the dirty set's own order, and abandons to the full pack the moment
// one of them stops fitting where it sat — which is the only way a row behind
// it could move without the set saying so.
//
// **A rect is drawn once per occlusion piece** (story #1450). The commit cuts
// every rect into the sub-rectangles no later opaque core covers, and this
// packer emits the rect's fill, stacked fills and stroke once per piece, every
// instance on the rect's whole box, with `_DsShade.w` naming the piece's quad
// in a shared extent table and the edges the vertex stage may grow. A rect
// with no piece emits nothing. The lean painter's `pack.rs` does the same, and
// the word is its `Instance::extent` written as a float. Glyph runs are never
// cut. The spans stay keyed by rect, so a span holds all of a rect's pieces;
// the partial path still abandons on an instance count, never on a piece
// count, because the spans are keyed by rect and a rect's pieces share its
// span, and it refuses when any rect's extent rows moved.

using System;
using System.Collections.Generic;
using Driftsys.Dashscene.BoundaryB;

namespace Driftsys.Dashscene
{
    /// How many rows each table a `RectEntry` or its `PaintEntry` can name
    /// actually holds.
    ///
    /// **Most of these bound a raw-pointer read, and three bound a row index
    /// the SHADER follows instead.** `ClipBoxes` bounds a range this packer
    /// never dereferences and the fragment stage walks without a bound of its
    /// own; `Solids` and `Gradients` bound a `fill.Index` that reaches the
    /// shader as `_DsPaint.y`. Following either past its table is a wrong
    /// picture rather than a crash, which is why they are checked here where
    /// the count is known. The committed
    /// tables are borrowed native memory, so following a row index past its
    /// table is an out-of-bounds read of the host process rather than an
    /// exception — which is why they travel together rather than being fetched
    /// where each is used, and why a first version that carried two of them and
    /// followed five ranges was a defect rather than an omission.
    internal readonly struct TableBounds
    {
        internal TableBounds(
            int entries,
            int regions,
            int clipBoxes,
            int strokes,
            int blurs,
            int extraFills,
            int solids,
            int gradients)
        {
            Entries = entries;
            Regions = regions;
            ClipBoxes = clipBoxes;
            Strokes = strokes;
            Blurs = blurs;
            ExtraFills = extraFills;
            Solids = solids;
            Gradients = gradients;
        }

        internal int Entries { get; }

        internal int Regions { get; }

        internal int ClipBoxes { get; }

        internal int Strokes { get; }

        internal int Blurs { get; }

        internal int ExtraFills { get; }

        internal int Solids { get; }

        internal int Gradients { get; }
    }

    /// One committed frame's tables, read once and walked by either path.
    ///
    /// **Read once because reading it twice is how the two paths drift.** The
    /// full walk and the dirty walk follow the same pointers under the same
    /// bounds, and a version that derived them separately would let a bound
    /// change in one walk and not the other — which is a wrong picture on
    /// exactly the frames the partial path exists for.
    ///
    /// The pointers borrow the runtime's own memory and are valid only while the
    /// lease that produced them is outstanding, which is the whole life of one
    /// [`FramePacker.Pack`] call.
    internal unsafe struct Tables
    {
        internal int RectCount;
        internal RectEntry* Rects;
        internal PaintEntry* Entries;
        internal ClipRegion* Regions;
        internal PaintKind* ExtraFills;
        internal Stroke* Strokes;
        internal Blur* Blurs;
        internal GlyphRun* Runs;
        internal int RunCount;
        internal GlyphQuad* Quads;
        internal int QuadCount;

        /// Every table a row can name, with its row count. `EmitRun` reads the
        /// clip-region and clip-box counts from here rather than from a field
        /// of its own, so there is one statement of each.
        internal TableBounds Bounds;
    }

    /// Packs one committed frame into the arrays a painter uploads.
    ///
    /// Not thread-safe, and deliberately not: one painter owns one packer and
    /// calls it on the runtime's own thread, where the frame lease is acquired.
    public sealed class FramePacker
    {
        private const int Float4 = 4;

        private float[] _quad = new float[Float4 * 64];
        private float[] _corners = new float[Float4 * 64];
        private float[] _shade = new float[Float4 * 64];
        private float[] _pivot = new float[Float4 * 64];
        private uint[] _paint = new uint[Float4 * 64];

        private float[] _paints = new float[Float4 * 64];

        /// Whether each solid / gradient row is fully opaque.
        ///
        /// Filled by the heap walk, which already visits every row, so the
        /// opaque material class can refuse a translucent fill without a second
        /// pass over the tables. **Only that class reads them**; the overlay
        /// class expresses any alpha and the cutout class thresholds it.
        private bool[] _solidOpaque = new bool[64];
        private bool[] _gradientOpaque = new bool[64];
        private float[] _clipBoxes = new float[Float4 * 64];
        private float[] _strokes = new float[Float4 * 64];

        /// The glyph-run heap: two `float4`s per run of the committed table.
        private float[] _glyphs = new float[Float4 * 64];

        /// The value [`_runAtlas`] carries for a run naming an atlas slot the
        /// installed set does not hold.
        ///
        /// Distinct from -1, which means no set was installed at all: the first
        /// is a frame this package cannot read and is reported per node, the
        /// second is a host step that has not happened and is reported once.
        private const int OutOfRangeAtlas = -2;

        /// Which atlas each glyph-run row samples, [`OutOfRangeAtlas`], or -1
        /// for a run this pack could not resolve.
        ///
        /// **Parallel to the run table, not to the instances.** The instance
        /// array below is what a painter reads to pick each single-instance
        /// command's material; this is what says which sheet a run's row was
        /// written for, and the two are filled in different passes.
        private int[] _runAtlas = new int[64];

        /// The atlas each INSTANCE samples, or -1 for an instance that is not
        /// a glyph.
        ///
        /// **A painter cannot draw a text instance with the material it draws
        /// fills with**: a sheet is a per-material texture, so a document
        /// naming two sheets needs text materials for each. This is what a
        /// painter reads to pick the sheet's materials —
        /// `DrawRouting.OrderedKeyOf` maps it to a material key and
        /// `DrawRouting.CutRuns` cuts a run of the ordered draws where that key,
        /// the program for the instance's kind or its clip state changes — and it
        /// is why an instance carries the atlas rather than a material index:
        /// nothing here knows what a material is. It does not say whether an
        /// instance is a glyph, because -1 is also what a glyph whose run
        /// resolved no atlas would carry; the Paint kind tag says that.
        private int[] _instanceAtlas = new int[64];

        /// The occlusion pieces' quads, `(left, top, right, bottom)` in
        /// document space, one `float4` per piece that is not its rect's whole
        /// box (story #1450). `_DsExtents` in the shading.
        ///
        /// **Rebuilt whole on every pack, on both paths**, like the heap: it is
        /// one table every rect shares, so a rect's rows sit at a position that
        /// every rect before it decides. [`PackPieces`] fills it.
        private float[] _extents = new float[Float4 * 64];

        /// The `_DsShade.w` word of each row of `frame.Pieces`: `index * 16 +
        /// grow mask`, or 0 for a piece that is its rect's whole box.
        private float[] _pieceWords = new float[64];

        /// Where each rect's pieces start in `frame.Pieces`, with one entry
        /// past the last rect, so rect `r`'s pieces are `[_pieceStarts[r],
        /// _pieceStarts[r + 1])`.
        private int[] _pieceStarts = new int[64];

        /// The extent row each rect's first cut piece takes, this pack and the
        /// one the arrays held before it.
        ///
        /// **The second is what makes a partial pack safe over pieces.** An
        /// extent index is a position in a table every rect shares, so a dirty
        /// rect that gains or loses a cut piece moves every later rect's
        /// extent rows — and those later rects are not in the dirty set, so
        /// their instance rows would keep naming the rows they named before.
        /// `dashscene-gpu`'s `upload_instances` compares its `extent_starts`
        /// for the same reason and writes whole when they moved.
        private int[] _extentStarts = new int[64];
        private int[] _packedExtentStarts = new int[64];

        /// Whether this pack draws every rect as one whole piece: the frame
        /// carries no piece table, or one this packer refused. And the same
        /// for the pack the arrays held before it.
        private bool _piecesWhole = true;
        private bool _packedPiecesWhole = true;

        private PackDiagnostic _flags;
        private int _affectedRects;
        private int _firstAffectedRect = -1;

        /// The last rect [`Affect`] was called for, so a rect that skips two
        /// things is counted once. Rects are visited in order, so comparing
        /// against the previous one is enough.
        private int _lastAffectedRect = -1;

        /// Where the next instance is written.
        ///
        /// **`InstanceCount` was this cursor until story #1446**, which is the
        /// whole of the difference between the two paths: a full pack starts it
        /// at zero and walks upward, so it ends at the instance count; a partial
        /// pack sets it to each dirty rect's own span offset and rewrites those
        /// rows where they already are, leaving the count alone.
        private int _writeAt;

        /// The generation the arrays currently hold, once one has been packed.
        ///
        /// **A dirty set is stated against the commit before it**, so it says
        /// nothing about a commit these arrays never received.
        /// `dashscene-gpu`'s `upload_instances` makes the same check with the
        /// same arithmetic, and for the same reason: a frame that skipped one,
        /// or that came from a fresh arena whose generations start again, has
        /// to be packed whole.
        private ulong _packedGeneration;

        private bool _havePacked;

        private readonly List<(int Offset, int Count)> _dirtyRanges =
            new List<(int Offset, int Count)>();

        /// How many instances the last [`Pack`] produced.
        public int InstanceCount { get; private set; }

        /// Which instance rows each rect packed to on the last full pack.
        ///
        /// Read by a painter that uploads ranges rather than the whole array;
        /// filled by every full pack and left untouched by a partial one, which
        /// is what makes the two comparable.
        public InstanceSpans Spans { get; } = new InstanceSpans();

        /// Whether the last [`Pack`] rewrote only the dirty rects' rows.
        ///
        /// False on the first pack of a document, on a commit that skipped a
        /// generation, on one that replaced the document, on one whose dirty set
        /// is empty, on one where any rect's occlusion extent rows start at a
        /// different row than before (story #1450), and on any commit where a
        /// dirty rect no longer packs to the number of instances its span
        /// holds.
        public bool LastPackWasPartial { get; private set; }

        /// The instance ranges the last partial pack rewrote, adjacent rects
        /// merged.
        ///
        /// Empty and meaningless unless [`LastPackWasPartial`]. The list is the
        /// packer's own and is refilled in place, so a reader must not hold it
        /// across a [`Pack`].
        public IReadOnlyList<(int Offset, int Count)> DirtyRanges => _dirtyRanges;

        /// The generation of the commit the arrays hold, or 0 before any pack.
        ///
        /// **A consumer needs this to answer a question this class cannot.**
        /// [`LastPackWasPartial`] says the ARRAYS were updated in place; whether
        /// a device holds the commit those rows are a delta against is the
        /// consumer's own bookkeeping, because only the consumer knows whether
        /// its last upload happened. `dashscene-gpu` keeps the same value under
        /// the same name, on the upload side, for the same reason.
        public ulong PackedGeneration => _packedGeneration;

        /// `(x, y, w, h)` per instance, four floats each.
        public float[] Quad => _quad;

        /// `(top_left, top_right, bottom_right, bottom_left)` per instance.
        public float[] Corners => _corners;

        /// `(opacity, outset, rotation, extent)` per instance.
        ///
        /// `extent` is 0 when the quad is the instance's whole box, and
        /// otherwise `index * 16 + grow mask` (story #1450): row `index - 1` of
        /// [`Extents`] is the occlusion piece the quad is cut to, and the mask's
        /// [`PaintHeap.GrowLeft`] to [`PaintHeap.GrowBottom`] bits name the
        /// edges the vertex stage grows by the margin. A whole number below
        /// 2^24, so a `float` carries it exactly.
        public float[] Shade => _shade;

        /// `(pivot.x, pivot.y, 0, 0)` per instance, in document space.
        public float[] Pivot => _pivot;

        /// `(kind, row, clip offset, clip count)` per instance.
        public uint[] Paint => _paint;

        /// The paint heap: solid colours then gradient rows, as floats.
        public float[] Paints => _paints;

        /// How many floats of [`Paints`] the last pack filled.
        public int PaintFloats { get; private set; }

        /// The `float4` index the solid colours start at. Always zero; named so
        /// the shader's `_DsGlobals.y` has one source rather than a literal.
        public int SolidBase => 0;

        /// The `float4` index the gradient rows start at.
        public int GradientBase { get; private set; }

        /// The flat clip-box array, two `float4`s per box.
        public float[] ClipBoxes => _clipBoxes;

        /// How many floats of [`ClipBoxes`] the last pack filled.
        public int ClipFloats { get; private set; }

        /// The stroke table, two `float4`s per stroke.
        public float[] Strokes => _strokes;

        /// How many floats of [`Strokes`] the last pack filled.
        public int StrokeFloats { get; private set; }

        /// The glyph-run heap, [`PaintHeap.GlyphWords`] `float4`s per run.
        public float[] Glyphs => _glyphs;

        /// How many floats of [`Glyphs`] the last pack filled.
        public int GlyphFloats { get; private set; }

        /// The occlusion pieces' quads, one `(left, top, right, bottom)`
        /// `float4` per piece that is not its rect's whole box, in the order
        /// the pieces arrive. What `_DsExtents` holds.
        public float[] Extents => _extents;

        /// How many floats of [`Extents`] the last pack filled. Zero on a frame
        /// whose every piece is a whole box, which the painter still uploads
        /// and binds as a one-row buffer, as it does every other table.
        public int ExtentFloats { get; private set; }

        /// The atlas each instance samples, or -1 for one that is not a glyph.
        ///
        /// Only the first [`InstanceCount`] entries are this pack's; what sits
        /// past them is whatever a previous pack left, on the same rule the
        /// instance arrays follow.
        public int[] InstanceAtlas => _instanceAtlas;

        /// What the last pack was handed and did not draw.
        ///
        /// **A partial pack carries the last full pack's report forward**, and
        /// that is sound rather than an approximation: a partial pack happens
        /// only when every dirty rect packs to the same number of instances it
        /// did before, so no rect that was refused can have started drawing or
        /// the other way about — a refusal draws nothing, which changes a count.
        /// A diagnostic that is not a refusal, such as a drop shadow appearing
        /// on a node that keeps its fill, IS reachable without moving a count,
        /// and [`TryPackDirty`] abandons to the full pack when it raises one the
        /// carried report does not already carry. What the carry does lose is
        /// the other direction: a diagnostic that stops applying is reported
        /// until the next full pack, which over-reports rather than dropping,
        /// and `AffectedRects` and `FirstRect` are the full pack's counts.
        public PackDiagnostics Diagnostics { get; private set; }

        /// Pack one committed frame.
        ///
        /// The frame's arrays are borrowed from the runtime and are valid only
        /// while its lease is outstanding, which is why this copies rather than
        /// retaining: what it produces outlives the lease, and the lease is
        /// what the caller releases once its workers are done.
        ///
        /// # Exceptions
        ///
        /// [`ArgumentOutOfRangeException`] when a table is longer than
        /// `int.MaxValue` rows. Not a condition any document reaches — it is
        /// asserted rather than handled because the alternative is a silent
        /// truncation from a `long` to an `int`.
        public unsafe void Pack(DsFrame frame, MaterialClass materialClass)
        {
            Pack(frame, materialClass, null);
        }

        /// Pack one committed frame, resolving its glyph runs against
        /// `atlases`.
        ///
        /// `atlases` is what
        /// [`DashsceneRuntime.ReadAtlases`](DashsceneRuntime.ReadAtlases)
        /// answered for the loaded document — read once per load, because the
        /// set is installed by a load and is not part of a commit. A `null` or
        /// empty set draws no text and reports
        /// [`PackDiagnostic.GlyphRun`], which is P4: a document carrying runs
        /// nothing can shade says so rather than coming out blank.
        ///
        /// # Exceptions
        ///
        /// [`ArgumentOutOfRangeException`] when a table is longer than
        /// `int.MaxValue` rows.
        public unsafe void Pack(DsFrame frame, MaterialClass materialClass, TextAtlasSet atlases)
        {
            _flags = PackDiagnostic.None;
            _affectedRects = 0;
            _firstAffectedRect = -1;
            _lastAffectedRect = -1;

            // **The heap-side tables are rebuilt whole on both paths**, as the
            // lean painter does — `render.rs`'s `upload` writes the paint heap
            // in full every frame. A changed paint earns a new interned row
            // rather than rewriting one, and the solids sit before the gradients
            // in the one heap array, so a new solid moves `GradientBase` and
            // every gradient row behind it. There is no stable heap slot to
            // rewrite. The heap is rows of sixteen bytes; the instance buffer is
            // what R-T4 bounds, and it alone takes the ranged path.
            PackHeap(frame);
            PackClipBoxes(frame);
            PackStrokes(frame);
            PackGlyphRuns(frame, atlases);

            if (Rows(frame.Groups) > 0)
            {
                // Not per rect: a group is a property of the document, and the
                // rect it would be reported against is the range's first, which
                // is not the node a reader would look for.
                _flags |= PackDiagnostic.RenderTargetGroup;
            }

            var rectCount = Rows(frame.Rects);
            var tables = Read(frame, rectCount);

            // Whole on both paths, like the heap above, and before the walk,
            // which reads the words it writes.
            PackPieces(frame, tables, materialClass);

            // Five things have to hold, and none of them is assumed. This
            // commit follows the one the arrays hold (`_packedGeneration + 1`);
            // it did not replace the document, which renumbers every rect index
            // the spans are stated over; it has the same rect count, so a span
            // table filled for the previous commit still partitions this one;
            // it names at least one dirty rect, because a commit that names
            // none has nothing for this path to write; and no rect's extent
            // rows moved, because a clean rect's instances name its rows by
            // position (story #1450).
            var partial = _havePacked
                          && !frame.DocumentReplacedFlag
                          && frame.Generation == _packedGeneration + 1
                          && Spans.RectCount == rectCount
                          && Rows(frame.Dirty) > 0
                          && ExtentRowsKept(rectCount);

            // Everything the passes above raised, which belongs to this commit
            // on either path and must survive a partial pack that abandons.
            var beforeWalk = _flags;

            LastPackWasPartial = partial && TryPackDirty(frame, tables, materialClass, atlases);
            if (!LastPackWasPartial)
            {
                // An abandoned partial pack has already walked some dirty rects
                // and reported over them, so the walk's own accumulators start
                // again — otherwise a rect it implicated would be counted twice.
                _flags = beforeWalk;
                _affectedRects = 0;
                _firstAffectedRect = -1;
                _lastAffectedRect = -1;
                PackAllInstances(tables, materialClass, atlases);
                Diagnostics = new PackDiagnostics(_flags, _affectedRects, _firstAffectedRect);
            }

            _packedGeneration = frame.Generation;
            _havePacked = true;

            // What the next commit's extent rows are compared against. Equal
            // to this pack's on either path: a partial pack is taken only when
            // they did not move.
            EnsureInts(ref _packedExtentStarts, rectCount);
            Array.Copy(_extentStarts, _packedExtentStarts, rectCount);
            _packedPiecesWhole = _piecesWhole;
        }

        /// Whether every rect's extent rows start where they started in the
        /// pack the arrays hold.
        ///
        /// **Every rect, not only the dirty ones**, because the rows a
        /// dirty rect gains or loses move the rows of every rect behind it,
        /// and the instances of a clean rect behind it are not rewritten by a
        /// partial pack. Equal starts for every rect, with the clean rects'
        /// pieces unchanged — the commit dirties every rect whose pieces
        /// changed — mean every clean rect's words still name its own rows.
        /// `dashscene-gpu`'s `upload_instances` compares `extent_starts` the
        /// same way.
        private bool ExtentRowsKept(int rectCount)
        {
            if (_piecesWhole != _packedPiecesWhole)
            {
                return false;
            }

            for (var r = 0; r < rectCount; r++)
            {
                if (_extentStarts[r] != _packedExtentStarts[r])
                {
                    return false;
                }
            }

            return true;
        }

        /// Read the commit's occlusion pieces into the words each instance
        /// carries and the extent table the shading reads (story #1450).
        ///
        /// A piece is one visible sub-rectangle of a rect, after every later
        /// opaque core's interior is subtracted (`dashscene_core::occlusion`).
        /// For each one this decides its grow bits — an exact `==` between each
        /// piece edge and the rect's box edge, the comparison
        /// `crates/dashscene-gpu/src/pack.rs`'s `piece_extent` makes — and, for
        /// a piece that is not the whole box, appends its edges to [`Extents`]
        /// and writes `row * 16 + bits` as its word. A whole box is the word 0.
        ///
        /// **Exact, and that is sound only because no edge is computed.** The
        /// pass copies each piece edge from the box or from a core's interior
        /// and never recomputes one, and the box's far edges here are `X + W`
        /// and `Y + H` rounded to `float`, the same expressions the pass
        /// evaluated. So an edge on the box compares equal bit for bit, and a
        /// cut edge does not.
        ///
        /// **Every rect is drawn whole** when the frame carries no piece table
        /// — the frame a library before story #1450 hands over, because an
        /// empty piece table means every rect is one whole piece — and when
        /// this packer refuses the table: a piece naming a rect behind the
        /// previous piece's or past the rect table, which the walk cannot
        /// place and reports as
        /// [`PackDiagnostic.CorruptRow`], or more pieces than a word can name
        /// exactly. And on [`MaterialClass.LitOpaque`] whenever
        /// [`AnyCoverageRefused`] finds a rect with a corner radius, a clip, a
        /// stroke or an opacity below 1: see there.
        /// Whole rects are the right picture in every case: what a piece leaves
        /// out is under a later opaque core, so drawing it costs fill rate and
        /// changes no pixel.
        private unsafe void PackPieces(DsFrame frame, in Tables tables, MaterialClass materialClass)
        {
            var rectCount = tables.RectCount;
            EnsureInts(ref _pieceStarts, rectCount + 1);
            EnsureInts(ref _extentStarts, rectCount);
            ExtentFloats = 0;

            var count = Rows(frame.Pieces);
            // `MaxExtentRows` is 2^20 - 1. No document in this repository
            // reaches it: the pass cuts a rect into at most
            // `dashscene_core::occlusion::MAX_PIECES_PER_RECT` (32) pieces, so
            // a frame needs more than 32767 rects to pass it. No check drives
            // it for that reason.
            _piecesWhole = count == 0
                           || count > PaintHeap.MaxExtentRows
                           || (materialClass == MaterialClass.LitOpaque && AnyCoverageRefused(tables));
            var pieces = _piecesWhole ? default : FrameRows.Of<Piece>(frame.Pieces);

            // The order and range, judged whole before anything is written, so
            // a refused table leaves no half-written words behind.
            var anchor = 0u;
            for (var p = 0; p < pieces.Length && !_piecesWhole; p++)
            {
                if (pieces[p].Rect < anchor || pieces[p].Rect >= (uint)rectCount)
                {
                    // No rect is named: what is wrong is the table's order, a
                    // property of the frame, as for a run table out of order.
                    _flags |= PackDiagnostic.CorruptRow;
                    _piecesWhole = true;
                }
                anchor = pieces[p].Rect;
            }

            if (_piecesWhole)
            {
                Array.Clear(_extentStarts, 0, rectCount);
                return;
            }

            EnsureFloats(ref _pieceWords, count);
            EnsureFloats(ref _extents, count * Float4);

            var next = 0;
            var rows = 0;
            for (var r = 0; r < rectCount; r++)
            {
                _pieceStarts[r] = next;
                _extentStarts[r] = rows;

                var box = tables.Rects[r];
                // **Cast, so the sum is rounded to `float`.** C# allows a
                // floating-point expression to be evaluated at a higher
                // precision than its type, and only an explicit conversion
                // guarantees the rounding the pass's `f32` sum had.
                var right = (float)(box.X + box.W);
                var bottom = (float)(box.Y + box.H);

                for (; next < count && pieces[next].Rect == (uint)r; next++)
                {
                    var piece = pieces[next];
                    var grow = 0;
                    if (piece.Left == box.X)
                    {
                        grow |= PaintHeap.GrowLeft;
                    }
                    if (piece.Top == box.Y)
                    {
                        grow |= PaintHeap.GrowTop;
                    }
                    if (piece.Right == right)
                    {
                        grow |= PaintHeap.GrowRight;
                    }
                    if (piece.Bottom == bottom)
                    {
                        grow |= PaintHeap.GrowBottom;
                    }

                    if (grow == PaintHeap.GrowAll)
                    {
                        _pieceWords[next] = 0.0f;
                        continue;
                    }

                    var at = rows * Float4;
                    _extents[at] = piece.Left;
                    _extents[at + 1] = piece.Top;
                    _extents[at + 2] = piece.Right;
                    _extents[at + 3] = piece.Bottom;
                    rows++;
                    // One-based, so 0 keeps meaning "the whole box". Below
                    // 2^24 by `MaxExtentRows`, so the float is exact.
                    _pieceWords[next] = (rows * PaintHeap.ExtentIndexScale) + grow;
                }
            }

            _pieceStarts[rectCount] = next;
            ExtentFloats = rows * Float4;
        }

        /// Whether any rect meets [`NeedsCoverage`] — a corner radius, a clip,
        /// a stroke, or an opacity below 1 — which [`PackRect`] refuses on
        /// [`MaterialClass.LitOpaque`].
        ///
        /// **A refused core would leave a hole.** The occlusion pass judges
        /// cores without knowing the material class, so a rounded, clipped or
        /// stroked opaque rect still cuts the rects beneath it into pieces.
        /// This class draws nothing for that rect, so packed as pieces the
        /// frame would show the clear colour inside the refused core's
        /// interior, where the frame before story #1450 showed the rects
        /// beneath it. A frame with any such rect therefore packs every rect
        /// whole, which is that earlier picture.
        ///
        /// **Exactly that predicate, over every rect.** This packer cannot
        /// tell which rects the pass counted as cores, so it tests every rect,
        /// including one at an opacity below 1, which is never a core and so
        /// trips the fallback without needing it. What the rect reports is
        /// [`PackRect`]'s: `CoverageNotExpressible` for a rect it reaches the
        /// coverage refusal with, and `VectorField` or `CorruptRow` for a rect
        /// it refuses earlier for a shape or a corrupt range. A row whose paint
        /// or clip index is out of range is skipped here and reported as
        /// `CorruptRow` there.
        ///
        /// **The other refusals do not trip it, and need not.** `EmitFill`
        /// refuses a translucent fill on this class, but a rect whose base fill
        /// is translucent is never a core, and a refused extra fill leaves the
        /// opaque base fill drawn, so neither leaves a hole. A rect with a
        /// shape or a blur is never a core either.
        private static unsafe bool AnyCoverageRefused(in Tables tables)
        {
            for (var r = 0; r < tables.RectCount; r++)
            {
                var rect = tables.Rects[r];
                if (rect.Paint >= (uint)tables.Bounds.Entries
                    || rect.Clip >= (uint)tables.Bounds.Regions)
                {
                    continue;
                }

                var entry = tables.Entries[rect.Paint];
                var clipCount = tables.Regions[rect.Clip].Count;
                if (NeedsCoverage(entry, clipCount, entry.Stroke.Count > 0, rect.Opacity))
                {
                    return true;
                }
            }

            return false;
        }

        /// The pieces of `rect` a walk emits: their first row in
        /// [`_pieceWords`] and how many there are. A first row of -1 with a
        /// count of 1 is the whole box, carried as the word 0.
        private void PiecesOf(int rect, out int first, out int count)
        {
            if (_piecesWhole)
            {
                first = -1;
                count = 1;
                return;
            }

            first = _pieceStarts[rect];
            count = _pieceStarts[rect + 1] - first;
        }

        /// The tables one commit's rect walk follows, read once for both paths.
        ///
        /// **Every table a row can name is counted, not just the two that used
        /// to be.** `PackRect` follows five ranges through raw pointers; a first
        /// version bounds-checked two of them and explained in a comment why it
        /// must — which made the other three out-of-bounds reads of the host
        /// process rather than diagnostics.
        private unsafe Tables Read(DsFrame frame, int rectCount)
        {
            return new Tables
            {
                RectCount = rectCount,
                Rects = (RectEntry*)frame.Rects.Ptr,
                Entries = (PaintEntry*)frame.PaintEntries.Ptr,
                Regions = (ClipRegion*)frame.ClipRegions.Ptr,
                ExtraFills = (PaintKind*)frame.ExtraFills.Ptr,
                Strokes = (Stroke*)frame.Strokes.Ptr,
                Blurs = (Blur*)frame.Blurs.Ptr,
                Runs = (GlyphRun*)frame.GlyphRuns.Ptr,
                RunCount = Rows(frame.GlyphRuns),
                Quads = (GlyphQuad*)frame.GlyphQuads.Ptr,
                QuadCount = Rows(frame.GlyphQuads),
                Bounds = new TableBounds(
                    Rows(frame.PaintEntries),
                    Rows(frame.ClipRegions),
                    Rows(frame.ClipBoxes),
                    Rows(frame.Strokes),
                    Rows(frame.Blurs),
                    Rows(frame.ExtraFills),
                    Rows(frame.Solids),
                    Rows(frame.Gradients)),
            };
        }

        /// Rewrite every dirty rect's rows where they already sit, or refuse.
        ///
        /// Returns whether the arrays now hold this commit. A `false` leaves
        /// them holding a mixture of the two commits, which is why the only
        /// caller runs the full pack immediately afterwards: that walk rewrites
        /// every row from zero, so nothing a refused attempt wrote survives it.
        ///
        /// **Refused rather than repaired, in five cases.** A dirty index that
        /// names no span, or a set that is not ascending — the run cursor below
        /// depends on the order, and `CommittedScene::dirty` is sorted, so this
        /// costs a real commit nothing. A run table this walk cannot judge, for
        /// the reason below. A rect that no longer packs to the number of
        /// instances its span holds, which is the case the whole predicate
        /// exists for: a node that gained a stroke, lost its fill, or became a
        /// refusal moves every row behind it. And a diagnostic this walk raised
        /// that the carried report does not already carry, because
        /// [`Diagnostics`] is the last full pack's and P4 asks that no
        /// out-of-profile construct be dropped in silence.
        private unsafe bool TryPackDirty(
            DsFrame frame,
            in Tables tables,
            MaterialClass materialClass,
            TextAtlasSet atlases)
        {
            var dirty = FrameRows.Of<uint>(frame.Dirty);
            var previous = -1L;
            for (var d = 0; d < dirty.Length; d++)
            {
                if (dirty[d] >= (uint)Spans.RectCount || dirty[d] <= previous)
                {
                    return false;
                }

                previous = dirty[d];
            }

            // The run table is judged whole, before any row is written. See
            // [`RunsAreWalkable`] for why a dirty walk cannot judge it as it
            // goes.
            if (!RunsAreWalkable(FrameRows.Of<GlyphRun>(frame.GlyphRuns), tables.RectCount))
            {
                return false;
            }

            // **A forward cursor over the run table, as the full walk uses.**
            // Commit orders the runs by anchor, and the dirty set is ascending
            // by the check above, so one cursor reaches every dirty rect's runs
            // in one pass. Runs anchored to a CLEAN rect are stepped over
            // without being emitted: their rows are already in the arrays and
            // their diagnostics are already in the carried report.
            var nextRun = 0;
            for (var d = 0; d < dirty.Length; d++)
            {
                var rect = (int)dirty[d];
                var span = Spans.Of(rect);
                _writeAt = span.Offset;

                PiecesOf(rect, out var firstPiece, out var pieceCount);
                PackRect(
                    rect,
                    tables.Rects[rect],
                    tables.Entries,
                    tables.Regions,
                    tables.ExtraFills,
                    tables.Strokes,
                    tables.Blurs,
                    tables.Bounds,
                    materialClass,
                    firstPiece,
                    pieceCount);

                while (nextRun < tables.RunCount && tables.Runs[nextRun].Rect < (uint)rect)
                {
                    nextRun++;
                }

                while (nextRun < tables.RunCount && tables.Runs[nextRun].Rect == (uint)rect)
                {
                    EmitRun(
                        rect,
                        tables.Rects[rect],
                        (uint)nextRun,
                        tables.Runs[nextRun],
                        tables.Quads,
                        tables.QuadCount,
                        tables.Regions,
                        tables.Bounds.Regions,
                        tables.Bounds.ClipBoxes,
                        atlases);
                    nextRun++;
                }

                // **Compared before the cursor moves on**, so that the rect
                // whose shape changed is the one that abandons rather than the
                // one after it. A rect that emitted more rows than its span
                // holds has already written over the next rect's rows; that
                // costs nothing, because the full pack below rewrites every row
                // from zero.
                if (_writeAt - span.Offset != span.Count)
                {
                    return false;
                }
            }

            if ((_flags & ~Diagnostics.Flags) != PackDiagnostic.None)
            {
                return false;
            }

            Spans.Coalesce(dirty, _dirtyRanges);
            return true;
        }

        /// Whether a dirty walk may follow this run table with a forward
        /// cursor.
        ///
        /// **This is P4 rather than tidiness.** The full walk reports
        /// [`PackDiagnostic.CorruptRow`] for exactly two shapes: a run whose
        /// anchor is behind the walk's cursor — which is the table not being
        /// ordered by anchor — and runs left over past the rect table. **A
        /// dirty walk can see neither.** It visits a subset of rects, so a run
        /// behind its cursor is indistinguishable from a clean rect's own run,
        /// and it stops at the last dirty rect, so it never reaches the tail.
        /// A table failing either shape is refused here and the full pack that
        /// follows names the diagnostic — one implementation of the rule rather
        /// than a second one that has to agree with it.
        ///
        /// **Public because it is the half of the partial path no fixture can
        /// reach.** Every committed document this repository holds carries a
        /// well-formed run table, so a mutation of the refusal reddens nothing;
        /// `unity/ffi-check` drives this member over tables a producer cannot
        /// commit.
        public static bool RunsAreWalkable(ReadOnlySpan<GlyphRun> runs, int rectCount)
        {
            var anchor = 0u;
            for (var r = 0; r < runs.Length; r++)
            {
                var at = runs[r].Rect;
                if (at < anchor || at >= (uint)rectCount)
                {
                    return false;
                }

                anchor = at;
            }

            return true;
        }

        /// Walk every rect and write every instance, from row zero.
        ///
        /// **What each rect packed to is recorded as it goes**, which is the
        /// only bookkeeping a full pack does that it did not do before story
        /// #1446: a span per rect, so the commit after this one can be told
        /// whether its dirty rects still fit where they sat.
        private unsafe void PackAllInstances(
            in Tables tables,
            MaterialClass materialClass,
            TextAtlasSet atlases)
        {
            InstanceCount = 0;
            _writeAt = 0;
            _dirtyRanges.Clear();
            Spans.Begin(tables.RectCount);

            // **A forward cursor, because commit orders the run table by
            // anchor.** `dashscene-gpu`'s packer walks the two tables the same
            // way and for the same reason: a run draws at its anchor rect's
            // index, immediately after that rect's own ink, which is what puts
            // it inside that rect's clip. A cursor that walked past a run would
            // draw a picture missing its text with nothing reported, so what
            // the cursor did not consume is checked below.
            var nextRun = 0;

            for (var i = 0; i < tables.RectCount; i++)
            {
                var start = _writeAt;

                PiecesOf(i, out var firstPiece, out var pieceCount);
                PackRect(
                    i,
                    tables.Rects[i],
                    tables.Entries,
                    tables.Regions,
                    tables.ExtraFills,
                    tables.Strokes,
                    tables.Blurs,
                    tables.Bounds,
                    materialClass,
                    firstPiece,
                    pieceCount);

                // Behind the walk rather than at it: a run anchored to a rect
                // already passed can never be reached by a forward cursor, so
                // it and every run after it would be dropped in silence.
                //
                // **No rect is named, and neither candidate is right.** The
                // rect the walk is at had nothing to do with the run, and the
                // run's own anchor is behind `Affect`'s ascending-order
                // contract. What is wrong here is the run TABLE's order, which
                // is a property of the frame rather than of any node — the
                // same shape `RenderTargetGroup` and `GradientStopsTruncated`
                // report, and what `Describe`'s "no individual rect was
                // implicated" line exists for.
                while (nextRun < tables.RunCount && tables.Runs[nextRun].Rect < (uint)i)
                {
                    _flags |= PackDiagnostic.CorruptRow;
                    nextRun++;
                }

                while (nextRun < tables.RunCount && tables.Runs[nextRun].Rect == (uint)i)
                {
                    EmitRun(
                        i,
                        tables.Rects[i],
                        (uint)nextRun,
                        tables.Runs[nextRun],
                        tables.Quads,
                        tables.QuadCount,
                        tables.Regions,
                        tables.Bounds.Regions,
                        tables.Bounds.ClipBoxes,
                        atlases);
                    nextRun++;
                }

                // **The rect's own ink AND the runs anchored to it**, which is
                // what makes a span contiguous: a run draws immediately after
                // its anchor rect, so the two never interleave with a third
                // rect's rows.
                Spans.Set(i, start, _writeAt - start);
            }

            // A run anchored past the rect table draws nothing, and it is the
            // one failure the cursor cannot report from inside the walk. The
            // lean painter asserts the same thing by name; this painter reports
            // it, because a committed frame it cannot read is a diagnostic here
            // rather than a broken contract between two crates.
            if (nextRun < tables.RunCount)
            {
                // **No rect is implicated, so none is named.** The runs left
                // over are anchored PAST the rect table — that is what makes
                // them unreachable — so there is no node to attribute this to,
                // and `Affect(rectCount - 1, …)` would point a reader at the
                // last node in the document, which had nothing to do with it.
                // `Describe`'s "no individual rect was implicated" line is
                // written for exactly this shape.
                _flags |= PackDiagnostic.CorruptRow;
            }

            InstanceCount = _writeAt;
        }

        /// Every instance one rect draws: its fill, stacked fills and stroke,
        /// once per occlusion piece.
        ///
        /// `firstPiece` and `pieceCount` are [`PiecesOf`]'s. **A rect with no
        /// piece emits nothing and reports nothing**, as the lean painter's
        /// `pack` skips it: a later opaque core covers its whole box, so no
        /// pixel it would shade is visible and nothing is dropped. The pass
        /// never cuts a rect with a shadow, a blur, a shape or a stroke that
        /// reaches past its box (`dashscene_core::occlusion::occludable`), so
        /// none of this packer's per-node diagnostics but the fill's own can
        /// belong to a covered rect.
        private unsafe void PackRect(
            int index,
            in RectEntry rect,
            PaintEntry* entries,
            ClipRegion* regions,
            PaintKind* extraFills,
            Stroke* strokes,
            Blur* blurs,
            in TableBounds bounds,
            MaterialClass materialClass,
            int firstPiece,
            int pieceCount)
        {
            if (pieceCount == 0)
            {
                return;
            }

            // A rect naming a row outside its table is a corrupt frame rather
            // than an empty one. Refused by drawing nothing and reporting,
            // never by indexing: the table is a raw pointer, so an out-of-range
            // read is undefined behaviour and not an exception.
            if (rect.Paint >= (uint)bounds.Entries)
            {
                Affect(index, PackDiagnostic.CorruptRow);
                return;
            }

            var entry = entries[rect.Paint];

            // **An out-of-range clip index is a corrupt row, not "unclipped".**
            // `ClipIndex::UNCLIPPED` is 0 and `dashpaint` documents it as a
            // real entry rather than a sentinel, so a value past the table
            // carries no "no clip" meaning to fall back on — and falling back
            // is the more dangerous of the two answers, because ink the
            // document said must be cut then covers the whole node with
            // `Diagnostics.IsClean` reporting the frame as fully drawn.
            if (rect.Clip >= (uint)bounds.Regions)
            {
                Affect(index, PackDiagnostic.CorruptRow);
                return;
            }

            var region = regions[rect.Clip];
            var clipOffset = region.Offset;
            var clipCount = region.Count;

            // The region's own range into the flat box array, which the shader
            // walks without a bound of its own.
            if (clipCount > 0
                && (clipOffset > (uint)bounds.ClipBoxes
                    || clipCount > (uint)bounds.ClipBoxes - clipOffset))
            {
                Affect(index, PackDiagnostic.CorruptRow);
                return;
            }

            // Reported before anything is emitted, so a node that is skipped
            // entirely still says why.
            var skipped = PackDiagnostic.None;
            if (entry.Shadows.Count > 0)
            {
                skipped |= PackDiagnostic.Shadow;
            }

            if (entry.Blurs.Count > 0
                && (entry.Blurs.Offset > (uint)bounds.Blurs
                    || entry.Blurs.Count > (uint)bounds.Blurs - entry.Blurs.Offset))
            {
                // `skipped |`, like every other early return here. A first
                // version dropped it, so a node with a shadow AND a corrupt
                // blur range reported the corruption and lost the shadow —
                // against this block's own rule that a node skipped entirely
                // still says why.
                Affect(index, skipped | PackDiagnostic.CorruptRow);
                return;
            }

            for (var b = 0u; b < entry.Blurs.Count; b++)
            {
                var blur = blurs[entry.Blurs.Offset + b];
                skipped |= blur.Kind == BlurKind.Backdrop
                    ? PackDiagnostic.BackdropBlur
                    : PackDiagnostic.LayerBlur;
            }

            if (entry.Shape.Count > 0)
            {
                // A baked vector carries its outline in the coverage field,
                // so the parametric rounded box shaded here is not its shape.
                // Drawing the box would be a plausible wrong picture.
                Affect(index, skipped | PackDiagnostic.VectorField);
                return;
            }

            // `dashpaint::PaintTable::stroke` asserts the range has arity one
            // and panics above it — "the vocabulary is single-stroke". Taking
            // the first and dropping the rest would be the silent answer to a
            // table that check did not run over.
            if (entry.Stroke.Count > 1)
            {
                Affect(index, skipped | PackDiagnostic.CorruptRow);
                return;
            }

            var strokeRow = entry.Stroke.Count > 0 ? entry.Stroke.Offset : uint.MaxValue;
            var hasStroke = strokeRow != uint.MaxValue;
            if (hasStroke && strokeRow >= (uint)bounds.Strokes)
            {
                Affect(index, skipped | PackDiagnostic.CorruptRow);
                return;
            }

            // The row index also crosses to the shader as `_DsPaint.y` and
            // indexes `_DsStrokes` there, so refusing it here is what keeps a
            // corrupt row out of the shader as well.
            var outset = hasStroke ? StrokeOutset(strokes[strokeRow]) : 0.0f;

            // A refused opaque core draws nothing here. It leaves no hole in
            // the rects beneath it, because [`PackPieces`] packs every rect
            // whole on this class whenever any rect is refused for this
            // reason ([`AnyCoverageRefused`]).
            if (materialClass == MaterialClass.LitOpaque
                && NeedsCoverage(entry, clipCount, hasStroke, rect.Opacity))
            {
                Affect(index, skipped | PackDiagnostic.CoverageNotExpressible);
                return;
            }

            if (skipped != PackDiagnostic.None)
            {
                Affect(index, skipped);
            }

            var extrasInRange = entry.ExtraFills.Count == 0
                                || (entry.ExtraFills.Offset <= (uint)bounds.ExtraFills
                                    && entry.ExtraFills.Count
                                       <= (uint)bounds.ExtraFills - entry.ExtraFills.Offset);
            if (!extrasInRange)
            {
                Affect(index, PackDiagnostic.CorruptRow);
            }

            // The node's ink, in the lean painter's order — the fill, then the
            // stacked fills, then the stroke — once per piece, each piece's
            // instances together. The pieces of one rect do not overlap, so
            // the order between them changes no pixel. Every instance keeps
            // the rect's whole box on `_DsQuad`, so the SDF, the gradient and
            // the antialiased edge are the box's own; only the
            // extent word says which part of the box the quad covers.
            for (var p = 0; p < pieceCount; p++)
            {
                var extent = firstPiece < 0 ? 0.0f : _pieceWords[firstPiece + p];

                if (entry.Fill.Tag != PaintTag.None)
                {
                    EmitFill(index, rect, entry, entry.Fill, clipOffset, clipCount, bounds,
                             materialClass, extent);
                }

                for (var f = 0u; extrasInRange && f < entry.ExtraFills.Count; f++)
                {
                    EmitFill(index, rect, entry, extraFills[entry.ExtraFills.Offset + f],
                             clipOffset, clipCount, bounds, materialClass, extent);
                }

                if (hasStroke)
                {
                    Emit(rect, entry, PaintKindTag.Stroke, strokeRow, clipOffset, clipCount,
                         outset, extent);
                }
            }
        }

        /// Whether this node needs coverage or alpha the opaque class cannot
        /// express.
        ///
        /// A corner radius, a clip, a stroke — **or a per-node opacity below
        /// one**. The opaque class does not blend and its fragment stage
        /// returns `1.0` for alpha, so a node authored at 40 % would draw fully
        /// opaque; that is the same silent drop as a square corner, applied to
        /// a different term of the same product, and a first version of this
        /// function considered only the geometric half. The fill's own alpha is
        /// checked separately, where the row index is known.
        private static bool NeedsCoverage(
            in PaintEntry entry,
            uint clipCount,
            bool hasStroke,
            float opacity)
        {
            return hasStroke
                   || opacity < 1.0f
                   || clipCount > 0
                   || entry.Corners.TopLeft > 0.0f
                   || entry.Corners.TopRight > 0.0f
                   || entry.Corners.BottomRight > 0.0f
                   || entry.Corners.BottomLeft > 0.0f;
        }

        private void EmitFill(
            int index,
            in RectEntry rect,
            in PaintEntry entry,
            PaintKind fill,
            uint clipOffset,
            uint clipCount,
            in TableBounds bounds,
            MaterialClass materialClass,
            float extent)
        {
            switch (fill.Tag)
            {
                case PaintTag.Solid:
                    // The row index reaches the shader as `_DsPaint.y` and
                    // indexes the paint heap there, so an out-of-range value
                    // would shade from another table's bytes rather than fail.
                    if (fill.Index >= (uint)bounds.Solids)
                    {
                        Affect(index, PackDiagnostic.CorruptRow);
                        break;
                    }
                    if (materialClass == MaterialClass.LitOpaque && !_solidOpaque[fill.Index])
                    {
                        Affect(index, PackDiagnostic.CoverageNotExpressible);
                        break;
                    }
                    Emit(rect, entry, PaintKindTag.FillSolid, fill.Index,
                         clipOffset, clipCount, 0.0f, extent);
                    break;
                case PaintTag.Gradient:
                    if (fill.Index >= (uint)bounds.Gradients)
                    {
                        Affect(index, PackDiagnostic.CorruptRow);
                        break;
                    }
                    if (materialClass == MaterialClass.LitOpaque && !_gradientOpaque[fill.Index])
                    {
                        Affect(index, PackDiagnostic.CoverageNotExpressible);
                        break;
                    }
                    Emit(rect, entry, PaintKindTag.FillGradient, fill.Index,
                         clipOffset, clipCount, 0.0f, extent);
                    break;
                case PaintTag.Image:
                    Affect(index, PackDiagnostic.ImageFill);
                    break;
                case PaintTag.None:
                    // A stacked layer naming no fill is a corrupt list rather
                    // than an empty one — `dashpaint::PaintTable::check_fills`
                    // refuses it by name upstream, so reaching it here means
                    // the table was not the one that check ran over.
                    Affect(index, PackDiagnostic.CorruptRow);
                    break;
                default:
                    Affect(index, PackDiagnostic.CorruptRow);
                    break;
            }
        }

        private void Emit(
            in RectEntry rect,
            in PaintEntry entry,
            PaintKindTag kind,
            uint row,
            uint clipOffset,
            uint clipCount,
            float outset,
            float extent)
        {
            var at = _writeAt;
            Grow(at + 1);

            var f = at * Float4;
            _quad[f] = rect.X;
            _quad[f + 1] = rect.Y;
            _quad[f + 2] = rect.W;
            _quad[f + 3] = rect.H;

            _corners[f] = entry.Corners.TopLeft;
            _corners[f + 1] = entry.Corners.TopRight;
            _corners[f + 2] = entry.Corners.BottomRight;
            _corners[f + 3] = entry.Corners.BottomLeft;

            _shade[f] = rect.Opacity;
            _shade[f + 1] = outset;
            _shade[f + 2] = rect.Rotation;
            // The occlusion piece this quad is cut to: 0 for the whole box,
            // else `row * 16 + grow bits` ([`PackPieces`]).
            _shade[f + 3] = extent;

            // Document space, not node-relative: `RectEntry.RotationAnchor` is
            // `(0, 0)` at the node's top-left, and the vertex stage turns a
            // point that is already in document space. The lean painter's
            // packer resolves it the same way and for the same reason.
            _pivot[f] = rect.X + rect.RotationAnchor.X;
            _pivot[f + 1] = rect.Y + rect.RotationAnchor.Y;
            _pivot[f + 2] = 0.0f;
            _pivot[f + 3] = 0.0f;

            _paint[f] = (uint)kind;
            _paint[f + 1] = row;
            _paint[f + 2] = clipOffset;
            _paint[f + 3] = clipCount;

            // Not a glyph, so it draws with a class material. Written rather
            // than left: the array grows by doubling and never shrinks, so a
            // slot a previous pack wrote a real atlas into would otherwise send
            // this instance to a text material.
            _instanceAtlas[at] = -1;

            _writeAt = at + 1;
        }

        /// The distance a stroke's band reaches past the node's fill box.
        ///
        /// `dashscene-gpu`'s `stroke_outset`, and the same three cases: an
        /// inside stroke sits within the box, a centred one straddles it by
        /// half its width, an outside one by its whole width.
        private static float StrokeOutset(in Stroke stroke)
        {
            switch (stroke.Align)
            {
                case StrokeAlign.Inside:
                    return 0.0f;
                case StrokeAlign.Center:
                    return stroke.Width / 2.0f;
                case StrokeAlign.Outside:
                    return stroke.Width;
                default:
                    // An alignment outside the declared three came across the
                    // ABI as a byte. Zero is the value that draws inside the
                    // node's own box, so an unknown alignment cannot make ink
                    // appear outside a node that never asked for any.
                    return 0.0f;
            }
        }

        private unsafe void PackHeap(DsFrame frame)
        {
            var solids = (Color*)frame.Solids.Ptr;
            var solidCount = Rows(frame.Solids);
            var gradients = (Gradient*)frame.Gradients.Ptr;
            var gradientCount = Rows(frame.Gradients);
            var stops = (GradientStop*)frame.GradientStops.Ptr;
            var stopCount = Rows(frame.GradientStops);

            var words = solidCount * PaintHeap.SolidWords
                        + gradientCount * PaintHeap.GradientWords;
            EnsureFloats(ref _paints, words * Float4);
            GradientBase = solidCount * PaintHeap.SolidWords;

            EnsureFlags(ref _solidOpaque, solidCount);
            EnsureFlags(ref _gradientOpaque, gradientCount);

            var at = 0;
            for (var i = 0; i < solidCount; i++)
            {
                _solidOpaque[i] = solids[i].A >= 1.0f;
                _paints[at++] = solids[i].R;
                _paints[at++] = solids[i].G;
                _paints[at++] = solids[i].B;
                _paints[at++] = solids[i].A;
            }

            for (var i = 0; i < gradientCount; i++)
            {
                var g = gradients[i];
                var count = (int)Math.Min(g.Stops.Count, (uint)PaintHeap.MaxGradientStops);
                if (g.Stops.Count > (uint)PaintHeap.MaxGradientStops)
                {
                    _flags |= PackDiagnostic.GradientStopsTruncated;
                }

                // Word 0: the primary handles, normalised to the node's box —
                // which is what makes one gradient row shareable between nodes
                // of different sizes, and why the shader multiplies by the
                // bounds rather than this packer.
                _paints[at++] = g.HandleOrigin.X;
                _paints[at++] = g.HandleOrigin.Y;
                _paints[at++] = g.HandlePrimary.X;
                _paints[at++] = g.HandlePrimary.Y;

                // Word 1: the secondary handle, the kind and the stop count.
                _paints[at++] = g.HandleSecondary.X;
                _paints[at++] = g.HandleSecondary.Y;
                _paints[at++] = (float)g.Kind;
                _paints[at++] = count;

                // Words 2 and 3: eight offset slots, read unconditionally by
                // the shader because they are two whole words. Slots past the
                // count hold zero, which `gradient_ramp` never reads.
                var offsetsAt = at;
                for (var s = 0; s < 8; s++)
                {
                    _paints[at++] = 0.0f;
                }

                // Words 4..12: eight colour slots.
                var coloursAt = at;
                for (var s = 0; s < 8 * Float4; s++)
                {
                    _paints[at++] = 0.0f;
                }

                // A gradient is opaque only if every stop it carries is. A
                // ramp that fades to transparent is exactly what the opaque
                // class cannot draw.
                _gradientOpaque[i] = true;

                for (var s = 0; s < count; s++)
                {
                    var index = g.Stops.Offset + (uint)s;
                    if (index >= (uint)stopCount)
                    {
                        // A stop range reaching past its table is a corrupt
                        // frame. Stopping leaves the remaining slots zero,
                        // which draws the ramp the stops that DID arrive
                        // describe rather than reading another gradient's.
                        //
                        // **Reported, and the row loses its opaque claim.** A
                        // first version broke silently and left
                        // `_gradientOpaque[i]` true, so the opaque class drew
                        // the row — whose unread colour slots are zero — as a
                        // solid black node, with `Diagnostics.IsClean`
                        // reporting the frame fully drawn. That is the silent
                        // drop P4 forbids, wearing the worst possible colour.
                        _flags |= PackDiagnostic.CorruptRow;
                        _gradientOpaque[i] = false;
                        break;
                    }

                    var stop = stops[index];
                    if (stop.Color.A < 1.0f)
                    {
                        _gradientOpaque[i] = false;
                    }
                    _paints[offsetsAt + s] = stop.Offset;
                    _paints[coloursAt + s * Float4] = stop.Color.R;
                    _paints[coloursAt + s * Float4 + 1] = stop.Color.G;
                    _paints[coloursAt + s * Float4 + 2] = stop.Color.B;
                    _paints[coloursAt + s * Float4 + 3] = stop.Color.A;
                }
            }

            PaintFloats = at;
        }

        /// The glyph-run heap: two `float4`s per run of the committed table.
        ///
        /// **Per run rather than per glyph**, which is the lean painter's
        /// split: a run's fill and its screen-pixel MSDF range are one value
        /// for every glyph it places, and the per-glyph half — which texels
        /// this quad samples — rides on the instance's own `_DsCorners`.
        ///
        /// A run whose atlas index this set does not hold gets a **zeroed**
        /// row, whose `resolved` word is `0`, and no instances: the row is
        /// zeroed as well as skipped because `msdf_coverage` with a zero
        /// `px_range` answers `0.5` whatever the sample was, which would paint
        /// the run's colour over the whole quad rather than nothing.
        private unsafe void PackGlyphRuns(DsFrame frame, TextAtlasSet atlases)
        {
            var runs = (GlyphRun*)frame.GlyphRuns.Ptr;
            var count = Rows(frame.GlyphRuns);
            EnsureFloats(ref _glyphs, count * PaintHeap.GlyphWords * Float4);
            EnsureInts(ref _runAtlas, count);

            if (count > 0 && (atlases == null || atlases.Count == 0))
            {
                // P4: a document carrying text that nothing here can shade says
                // so rather than coming out blank. **Not per rect** — the host
                // did not install an atlas set, which is a property of the
                // load and not of any one node.
                _flags |= PackDiagnostic.GlyphRun;
            }

            var at = 0;
            for (var i = 0; i < count; i++)
            {
                var run = runs[i];
                _runAtlas[i] = -1;

                TextAtlas atlas = null;
                var resolved = atlases != null && atlases.TryGet(run.Atlas, out atlas);
                if (resolved)
                {
                    _runAtlas[i] = (int)run.Atlas;
                }
                else if (atlases != null && atlases.Count > 0)
                {
                    // A set was installed and this run names a slot outside it,
                    // which is a frame this package cannot read rather than a
                    // document without text.
                    //
                    // **Marked here and REPORTED in the rect walk**, by
                    // `EmitRun`, which runs inside it. `Affect` dedupes against
                    // the rect it was last called for and records the first it
                    // ever saw, so both hold only while its callers walk rects
                    // in ascending order — and this pass runs before the walk
                    // begins. Reporting from here made `FirstRect` the first
                    // rect the GLYPH pass touched rather than the first in the
                    // document, and counted a rect twice when both passes
                    // implicated it with another rect between them.
                    _runAtlas[i] = OutOfRangeAtlas;
                }

                // Word 0: the run's fill. The MSDF coverage modulates it, and
                // the run's own free-path alpha reaches the shader on the
                // instance's `_DsShade.x` rather than being folded in here —
                // the same term, in the same product, as in the lean painter.
                _glyphs[at++] = run.Color.R;
                _glyphs[at++] = run.Color.G;
                _glyphs[at++] = run.Color.B;
                _glyphs[at++] = run.Color.A;

                // Word 1: the texel-to-UV scale, the screen-pixel range, and
                // whether this row was resolved.
                if (resolved)
                {
                    _glyphs[at++] = 1.0f / atlas.Width;
                    _glyphs[at++] = 1.0f / atlas.Height;
                    _glyphs[at++] = atlas.PixelRange(run.Size);
                    _glyphs[at++] = 1.0f;
                }
                else
                {
                    _glyphs[at++] = 0.0f;
                    _glyphs[at++] = 0.0f;
                    _glyphs[at++] = 0.0f;
                    _glyphs[at++] = 0.0f;
                }
            }

            GlyphFloats = at;
        }

        /// One run's glyphs, as one instance each, in the run's own draw order.
        ///
        /// **The geometry is the reference painter's, resolved here rather than
        /// re-derived.** `PlaneEm` is y-up in ems from the baseline and
        /// document space is y-down, so the top of the quad is `y - top * size`
        /// and the bottom is `y - bottom * size`. Getting that flip wrong moves
        /// every glyph by its own height, which reads as a baseline offset
        /// rather than as a transposition.
        ///
        /// **`AtlasPx` is NOT flipped, and that is the difference from
        /// `dashscene-skia`.** Both `AtlasPx` and a Unity texture coordinate
        /// have a bottom-left origin, so the rectangle crosses unchanged;
        /// Skia's images are top-left, which is why that painter subtracts from
        /// the sheet's height, and copying its line here would flip twice and
        /// draw every glyph upside down in a way that looks like a transform
        /// bug.
        ///
        /// A glyph the sheet has no quad for produces no instance — an empty
        /// outline such as a space, or a codepoint outside the charset. That is
        /// `dashpaint::Atlas::glyph`'s own contract rather than a filter
        /// invented here, and it is not a diagnostic: coverage is settled at
        /// build time by the atlas closure.
        private unsafe void EmitRun(
            int rectIndex,
            in RectEntry rect,
            uint runRow,
            in GlyphRun run,
            GlyphQuad* quads,
            int quadCount,
            ClipRegion* regions,
            int regionCount,
            int boxCount,
            TextAtlasSet atlases)
        {
            // **The frame is judged before the atlas set is.** A quad range
            // past its table, or a clip index past its own, is a committed
            // frame this package cannot read — and it is that whether or not a
            // host has installed sheets. Returning on the atlas first would
            // mean a painter with no atlas set reports only "no atlas set was
            // installed", and installing one is what first surfaces the
            // corruption.
            //
            // The run's clip is its anchor rect's, which is what puts a run
            // inside the region the document cut its node to. Re-derived here
            // rather than taken from `PackRect`, which may have returned early
            // on a corrupt row: a run is anchored to the rect and not to that
            // rect's ink, so it draws even where the node's own fill did not.
            if (rect.Clip >= (uint)regionCount)
            {
                Affect(rectIndex, PackDiagnostic.CorruptRow);
                return;
            }
            var region = regions[rect.Clip];
            var clipOffset = region.Offset;
            var clipCount = region.Count;
            if (clipCount > 0
                && (clipOffset > (uint)boxCount || clipCount > (uint)boxCount - clipOffset))
            {
                Affect(rectIndex, PackDiagnostic.CorruptRow);
                return;
            }

            // The run's own range into the flat quad array. Followed through a
            // raw pointer, so a range past its table is an out-of-bounds read
            // of the host process rather than an exception.
            if (run.Glyphs.Count > 0
                && (run.Glyphs.Offset > (uint)quadCount
                    || run.Glyphs.Count > (uint)quadCount - run.Glyphs.Offset))
            {
                Affect(rectIndex, PackDiagnostic.CorruptRow);
                return;
            }

            if (_runAtlas[runRow] == OutOfRangeAtlas)
            {
                // **Reported here rather than where the row was written**, so
                // that it lands inside the rect walk in ascending order like
                // every other producer: `PackGlyphRuns` runs before the walk,
                // and `Affect`'s "first rect" and its consecutive-rect dedupe
                // both rest on the caller walking rects in order.
                Affect(rectIndex, PackDiagnostic.CorruptRow);
                return;
            }
            if (_runAtlas[runRow] < 0)
            {
                // No atlas set was installed at all, which `PackGlyphRuns`
                // reported once for the document rather than once per node.
                // Nothing to draw here, and the frame above has already been
                // judged.
                return;
            }
            var atlas = atlases[_runAtlas[runRow]];

            var size = run.Size;
            var pivotX = rect.X + rect.RotationAnchor.X;
            var pivotY = rect.Y + rect.RotationAnchor.Y;

            for (var g = 0u; g < run.Glyphs.Count; g++)
            {
                var quad = quads[run.Glyphs.Offset + g];
                if (!atlas.TryGlyph(quad.GlyphId, out var glyph))
                {
                    continue;
                }

                var left = glyph.PlaneEm.E0;
                var bottom = glyph.PlaneEm.E1;
                var right = glyph.PlaneEm.E2;
                var top = glyph.PlaneEm.E3;
                var width = (right - left) * size;
                var height = (top - bottom) * size;

                var al = glyph.AtlasPx.E0;
                var ab = glyph.AtlasPx.E1;
                var ar = glyph.AtlasPx.E2;
                var at = glyph.AtlasPx.E3;

                // **A quad with no area draws nothing rather than something.**
                // `paint.wgsl` refuses the same quantity with the same
                // spelling, and `dashscene-skia` refuses the atlas rectangle's:
                // `DsVertex` divides by the document quad's extent to find the
                // glyph's place in the sheet, and a zero there takes an edge
                // of the sub-rect and paints whatever it resolves to over a
                // region that is meant to be empty — measured on the lean
                // painter as four pixels of the run's colour around a glyph's
                // pen. Spelled as a negated positive so a NaN is refused rather
                // than admitted: `NaN <= 0.0` is false.
                if (!(width > 0.0f && height > 0.0f && ar - al > 0.0f && at - ab > 0.0f))
                {
                    continue;
                }

                var slot = _writeAt;
                Grow(slot + 1);
                var f = slot * Float4;

                _quad[f] = quad.X + (left * size);
                _quad[f + 1] = quad.Y - (top * size);
                _quad[f + 2] = width;
                _quad[f + 3] = height;

                // The glyph's rectangle in ATLAS TEXELS, which is what
                // `_DsCorners` carries on a text instance. A glyph has no
                // rounded box, so the member the other kinds spend on radii is
                // free — the lean painter spends `Instance::corners` the same
                // way, for the same reason.
                //
                // **The same member and not the same value.** That painter
                // writes `[al, height - at, ar - al, at - ab]`, a TOP-left
                // rectangle, because wgpu's texture coordinates are top-left —
                // so it flips, exactly as `dashscene-skia` does. Unity's are
                // bottom-left and so is `atlas_px`, so this one does not. Both
                // reference painters flip here; copying either is what draws
                // every glyph upside down.
                _corners[f] = al;
                _corners[f + 1] = ab;
                _corners[f + 2] = ar - al;
                _corners[f + 3] = at - ab;

                // The run's free-path alpha, and the anchor rect's rotation
                // about the anchor rect's pivot — not the glyph's own. The
                // reference painter draws an anchored run inside the rect's
                // rotation so a rotated text node's line turns as one; turning
                // each glyph about itself would leave the line straight and the
                // letters tilted. `outset` is zero: a glyph's ink is the field
                // inside its own quad.
                _shade[f] = run.Opacity;
                _shade[f + 1] = 0.0f;
                _shade[f + 2] = rect.Rotation;
                _shade[f + 3] = 0.0f;

                _pivot[f] = pivotX;
                _pivot[f + 1] = pivotY;
                _pivot[f + 2] = 0.0f;
                _pivot[f + 3] = 0.0f;

                _paint[f] = (uint)PaintKindTag.Text;
                _paint[f + 1] = runRow;
                _paint[f + 2] = clipOffset;
                _paint[f + 3] = clipCount;

                _instanceAtlas[slot] = _runAtlas[runRow];
                _writeAt = slot + 1;
            }
        }

        private unsafe void PackClipBoxes(DsFrame frame)
        {
            var boxes = (ClipBox*)frame.ClipBoxes.Ptr;
            var count = Rows(frame.ClipBoxes);
            EnsureFloats(ref _clipBoxes, count * PaintHeap.ClipWords * Float4);

            var at = 0;
            for (var i = 0; i < count; i++)
            {
                var box = boxes[i];
                _clipBoxes[at++] = box.X;
                _clipBoxes[at++] = box.Y;
                _clipBoxes[at++] = box.W;
                _clipBoxes[at++] = box.H;
                _clipBoxes[at++] = box.Corners.TopLeft;
                _clipBoxes[at++] = box.Corners.TopRight;
                _clipBoxes[at++] = box.Corners.BottomRight;
                _clipBoxes[at++] = box.Corners.BottomLeft;
            }

            ClipFloats = at;
        }

        private unsafe void PackStrokes(DsFrame frame)
        {
            var strokes = (Stroke*)frame.Strokes.Ptr;
            var count = Rows(frame.Strokes);
            EnsureFloats(ref _strokes, count * PaintHeap.StrokeWords * Float4);

            var at = 0;
            for (var i = 0; i < count; i++)
            {
                var stroke = strokes[i];
                // **Colour first**, matching `paint.wgsl`'s
                // `struct Stroke { color: vec4f, width: f32, align: u32, _pad }`.
                // A first version wrote the two words the other way round —
                // internally consistent with its own shader, and not the row
                // the lean painter reads, which is what this file's "word for
                // word" claim has to mean if issue #828's suite is to be stated
                // over both.
                _strokes[at++] = stroke.Color.R;
                _strokes[at++] = stroke.Color.G;
                _strokes[at++] = stroke.Color.B;
                _strokes[at++] = stroke.Color.A;
                _strokes[at++] = stroke.Width;
                // **The alignment crosses as a float here and as a `u32` in the
                // WGSL row.** That is the one word of the heap that is not
                // byte-identical, and it is forced: this heap is a
                // `StructuredBuffer<float4>`, and `stroke_coverage` takes
                // `align` as a `float` in both languages — `paint.wgsl`
                // converts on read, and this converts on write.
                _strokes[at++] = (float)stroke.Align;
                _strokes[at++] = 0.0f;
                _strokes[at++] = 0.0f;
            }

            StrokeFloats = at;
        }

        /// Record that `rect` contributed a skip.
        ///
        /// **Counts each rect once**, however many of its fills or effects were
        /// skipped: `AffectedRects` says how many nodes drew less than they
        /// asked for, and a node with two image fills is one node. A first
        /// version incremented per call and reported two.
        private void Affect(int rect, PackDiagnostic flags)
        {
            _flags |= flags;
            if (rect != _lastAffectedRect)
            {
                _affectedRects++;
                _lastAffectedRect = rect;
            }
            if (_firstAffectedRect < 0)
            {
                _firstAffectedRect = rect;
            }
        }

        /// Make room for one more instance, **keeping the ones already
        /// written**.
        ///
        /// This is called from inside the emission loop, so a growth that
        /// discarded the buffer would silently zero every instance packed
        /// before it — a document that crossed the capacity would draw its tail
        /// and nothing else. The heap arrays below grow the other way, because
        /// they are sized before anything is written into them.
        private void Grow(int instances)
        {
            var floats = instances * Float4;
            KeepFloats(ref _quad, floats);
            KeepFloats(ref _corners, floats);
            KeepFloats(ref _shade, floats);
            KeepFloats(ref _pivot, floats);
            KeepUints(ref _paint, floats);
            KeepInts(ref _instanceAtlas, instances);
        }

        /// Grows by doubling, never shrinks, and copies what was there.
        private static void KeepFloats(ref float[] array, int floats)
        {
            if (array.Length >= floats)
            {
                return;
            }
            Array.Resize(ref array, Capacity(array.Length, floats));
        }

        private static void KeepUints(ref uint[] array, int words)
        {
            if (array.Length >= words)
            {
                return;
            }
            Array.Resize(ref array, Capacity(array.Length, words));
        }

        /// Grows by doubling, never shrinks, and copies what was there.
        ///
        /// One entry per INSTANCE rather than per float4, because it carries an
        /// index rather than a shader word.
        private static void KeepInts(ref int[] array, int wanted)
        {
            if (array.Length >= wanted)
            {
                return;
            }
            Array.Resize(ref array, Capacity(array.Length, wanted));
        }

        /// Grows by doubling, never shrinks, and **preserves nothing**.
        ///
        /// Only for the heap arrays, which are sized once and then written from
        /// index zero — so a copy would be work the frame path pays for
        /// nothing. Never for the instance arrays: [`Grow`] above says why.
        private static void EnsureFloats(ref float[] array, int floats)
        {
            if (array.Length >= floats)
            {
                return;
            }
            array = new float[Capacity(array.Length, floats)];
        }

        /// Grows a flag array, preserving nothing — it is rewritten per pack.
        private static void EnsureFlags(ref bool[] array, int wanted)
        {
            if (array.Length >= wanted)
            {
                return;
            }
            array = new bool[Capacity(array.Length, wanted)];
        }

        /// Grows an index array, preserving nothing — it is rewritten per pack.
        ///
        /// Only for the per-run array, which is sized once and then written
        /// from index zero. Never for the per-instance one: [`Grow`] says why.
        private static void EnsureInts(ref int[] array, int wanted)
        {
            if (array.Length >= wanted)
            {
                return;
            }
            array = new int[Capacity(array.Length, wanted)];
        }

        /// The next power-of-two multiple of `have` that reaches `want`.
        ///
        /// Saturating rather than doubling past `int.MaxValue`, where the
        /// multiply would wrap to a negative and `new float[size]` would throw
        /// something unrelated to the cause. Not reachable from any document
        /// this repository can build — `Rows` already refuses a table longer
        /// than `int.MaxValue` — which is why it is a clamp and not a
        /// diagnostic.
        private static int Capacity(int have, int want)
        {
            var size = have == 0 ? 1 : have;
            while (size < want)
            {
                if (size > int.MaxValue / 2)
                {
                    return want;
                }
                size *= 2;
            }
            return size;
        }

        /// A slice's row count as an `int`.
        ///
        /// Refused rather than truncated. `DsSlice.Count` is pointer-width and
        /// every consumer here indexes with an `int`, so a silent narrowing
        /// would read the wrong rows rather than fail.
        private static int Rows(DsSlice slice)
        {
            var count = slice.CountAsLong;
            if (count > int.MaxValue)
            {
                throw new ArgumentOutOfRangeException(
                    nameof(slice),
                    count,
                    "a committed table longer than int.MaxValue rows cannot be packed here.");
            }
            return (int)count;
        }
    }
}
