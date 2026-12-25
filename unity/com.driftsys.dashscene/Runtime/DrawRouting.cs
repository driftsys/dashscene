// Which draw path each instance takes, and the runs the ordered path draws
// (story #1448).
//
// **Unity-free on purpose, like `InstanceSpans` beside it.** `unity/ffi-check`
// compiles `Runtime/` without any Unity reference assembly, so every line here
// is executed by a gate. These decisions say what is drawn and in which order,
// which is the picture; `BrgPainter` composes them and keeps only the engine
// calls — the material a run names, the buffers and the draw commands.
// The ordered buffer's capacity arithmetic (`OrderedCapacity`) and the row
// interleave (`OrderedRowWords`, `InterleaveRows`) live here for the same
// reason.

using System;
using System.Collections.Generic;

namespace Driftsys.Dashscene
{
    /// Which of the two draw paths an instance takes (story #1448).
    ///
    /// [`BrgPainter.PathFor`] answers it for a material class and
    /// [`BrgPainter.TextPath`] for a glyph.
    public enum DrawPath
    {
        /// BatchRendererGroup: one draw command per instance, ordered by the
        /// sorting keys `OnPerformCulling` writes. The two lit classes, which
        /// write and test depth.
        Brg,

        /// `OrderedDrawPass`: one `DrawProcedural` per contiguous run of
        /// instances that share a material, in instance order, with no key. In
        /// the overlay class each kind of paint has its own materials, and
        /// each kind and each atlas has one material per [`OrderedClip`], up to
        /// `DrawRouting.MostOrderedRuns` runs.
        /// The overlay class and text, which write no depth and test none, so
        /// the order of the draws is the picture.
        Ordered,
    }

    /// The program of `UnlitOverlay.shader` a run draws with (story #1504).
    ///
    /// **The value is part of an index**: `BrgPainter` keeps the class materials
    /// in this order, and [`DrawRouting.ClassMaterialAt`] gives the index.
    /// `KindSetKeywords.ProgramKeyword` names the keyword that selects each.
    internal enum OrderedProgram
    {
        /// The program that draws every kind of paint. It is the only one of a
        /// lit painter, and the one a glyph run names, because `Text.shader`
        /// has no program per kind.
        General = 0,

        /// The program that draws solid fills alone.
        Solid = 1,

        /// The program that draws gradient fills alone.
        Gradient = 2,

        /// The program that draws strokes alone.
        Stroke = 3,
    }

    /// The clip code a material of the ordered path has (story #1504).
    ///
    /// `KindSetKeywords.ClipKeyword` names the keyword that selects each. The
    /// value is part of a material's index, as [`OrderedProgram`]'s is.
    internal enum OrderedClip
    {
        /// No clip code. Right only for an instance that no clip box cuts,
        /// which [`DrawRouting.ClipStateOf`] decides.
        None = 0,

        /// The code for one clip box. The vertex stage reads the box, and the
        /// fragment stage reads no table. Right only for an instance with
        /// exactly one box. **The general program has no material in this
        /// state**: [`DrawRouting.RunClipOf`] says why.
        OneBox = 1,

        /// The loop over the clip boxes in the fragment stage, which is right
        /// for every instance.
        Loop = 2,
    }

    /// What [`DrawRouting.ClipStateOf`] reads beside the `Paint` stream: the
    /// packer's arrays of the same names, and the painter's current edge width.
    ///
    /// **Built for each cut and never kept.** The edge width can change without
    /// a commit that dirties an instance, so a clip state kept with a packed row
    /// could be out of date.
    internal readonly struct ClipInputs
    {
        internal ClipInputs(
            float[] quad,
            float[] shade,
            float[] pivot,
            float[] extents,
            float[] clipBoxes,
            float edgeWidth)
        {
            Quad = quad;
            Shade = shade;
            Pivot = pivot;
            Extents = extents;
            ClipBoxes = clipBoxes;
            EdgeWidth = edgeWidth;
        }

        internal float[] Quad { get; }

        internal float[] Shade { get; }

        /// The point each instance turns about, `(x, y)` of a row. The vertex
        /// stage places every corner relative to it, at any rotation.
        internal float[] Pivot { get; }

        internal float[] Extents { get; }

        internal float[] ClipBoxes { get; }

        internal float EdgeWidth { get; }
    }

    /// One contiguous run of instances that draw with one material on the
    /// ordered path.
    ///
    /// `Key` is [`DrawRouting.ClassMaterial`] for one of the painter's class
    /// materials, and `Program` and `Clip` then say which. For a glyph run `Key`
    /// is an atlas index, `Clip` says which of that atlas's text materials, and
    /// `Program` is [`OrderedProgram.General`]. `Offset` is the run's first
    /// instance and `Count` the number of instances.
    internal readonly struct KeyedRun
    {
        internal KeyedRun(int key, OrderedProgram program, OrderedClip clip, int offset, int count)
        {
            Key = key;
            Program = program;
            Clip = clip;
            Offset = offset;
            Count = count;
        }

        internal int Key { get; }

        internal OrderedProgram Program { get; }

        internal OrderedClip Clip { get; }

        internal int Offset { get; }

        internal int Count { get; }
    }

    /// The routing and run-cutting decisions of the two draw paths, over the
    /// packer's arrays.
    ///
    /// `paint` is `FramePacker.Paint`, four words per instance with the kind
    /// tag first, and `atlas` is `FramePacker.InstanceAtlas`, one index per
    /// instance.
    internal static class DrawRouting
    {
        /// The path a glyph takes in every painter, whatever its class.
        ///
        /// **Text is not a `MaterialClass` and is always blended**: the text
        /// shader writes no depth and tests none, so only the order of its
        /// draws decides what covers what. In a lit painter that order puts a
        /// run after every lit node, which is where the transparent queue put
        /// it before story #1448 as well.
        internal const DrawPath TextPath = DrawPath.Ordered;

        /// The key of the painter's class materials. A run's program and clip
        /// state say which of them it draws with.
        ///
        /// **-1, the atlas index a node carries.** Every key at or above zero
        /// names an atlas, and the clip state one of its text materials.
        internal const int ClassMaterial = -1;

        /// The key of an instance that the ordered path does not draw.
        internal const int NotOrdered = -2;

        /// The path a painter of class `c` draws its node instances on.
        ///
        /// **One arm per class, and an unknown class throws** rather than being
        /// routed by a default nobody chose. The overlay class writes no depth
        /// and tests none, so draw order is its picture and it takes the
        /// ordered path; the two lit classes write and test depth and stay on
        /// BatchRendererGroup.
        internal static DrawPath PathFor(MaterialClass c)
        {
            switch (c)
            {
                case MaterialClass.LitOpaque:
                    return DrawPath.Brg;
                case MaterialClass.LitCutout:
                    return DrawPath.Brg;
                case MaterialClass.UnlitOverlay:
                    return DrawPath.Ordered;
                default:
                    throw new ArgumentOutOfRangeException(
                        nameof(c), c, "a material class with no draw path");
            }
        }

        /// Whether instance `at` is a glyph.
        ///
        /// **By its Paint kind tag, not by its atlas.** `InstanceAtlas` is -1
        /// for a node and could be -1 for a glyph too, so it cannot say which
        /// of the two an instance is; the kind tag is what the shading branches
        /// on, so it is the one reading that decides how the instance is drawn.
        internal static bool IsGlyph(uint[] paint, int at)
        {
            return paint[at * 4] == (uint)PaintKindTag.Text;
        }

        /// The path instance `at` takes in a painter of class `c`: a glyph's
        /// is [`TextPath`], every other instance's is its painter's class's.
        internal static DrawPath PathOf(uint[] paint, int at, MaterialClass c)
        {
            return IsGlyph(paint, at) ? TextPath : PathFor(c);
        }

        /// How many of the instances `[first, limit)` take the
        /// BatchRendererGroup path in a painter of class `c`.
        ///
        /// **The culling callback's own predicate**, [`PathOf`], so a count
        /// taken here is exactly what that callback's emission loop emits.
        internal static int BrgPathInstances(uint[] paint, int first, int limit, MaterialClass c)
        {
            var count = 0;
            for (var at = first; at < limit; at++)
            {
                if (PathOf(paint, at, c) == DrawPath.Brg)
                {
                    count++;
                }
            }
            return count;
        }

        /// The key and the program of the material instance `at` draws with on
        /// the ordered path. The key is [`NotOrdered`] if it is not drawn there.
        /// [`ClipStateOf`] gives the third part, the clip state.
        ///
        /// A glyph whose atlas is one of the `atlases` this painter holds
        /// draws with a material of that atlas; every other ordered instance
        /// with a class material of its kind's program, [`ProgramFor`]. **Bounded
        /// rather than trusted**: the packer
        /// only writes an atlas it resolved against the set the painter was
        /// given, so an index past the material array means the two went out
        /// of step — and following it would read a material out of a managed
        /// array's end. What a glyph drawn with a class material shows is
        /// not predictable: the node shading reads its atlas texels as corner
        /// radii. The bound makes it a wrong picture rather than an
        /// out-of-range read.
        ///
        /// **One more [`NotOrdered`]**: a glyph of a lit painter whose atlas
        /// fell out of step would map to the lit class material, which has no
        /// procedural variant and would be drawn without a mesh through the
        /// mesh variant. It is drawn on neither path — unreachable while the
        /// packer resolves atlases against the set the painter holds, and a
        /// missing glyph rather than a garbled quad if that ever stops holding.
        internal static (int Key, OrderedProgram Program) OrderedKeyOf(
            uint[] paint, int[] atlas, int at, int atlases, MaterialClass c)
        {
            if (PathOf(paint, at, c) != DrawPath.Ordered)
            {
                return (NotOrdered, OrderedProgram.General);
            }

            // Only a glyph reads its atlas; a node takes a class material.
            if (IsGlyph(paint, at))
            {
                var index = atlas[at];
                if (index >= 0 && index < atlases)
                {
                    return (index, OrderedProgram.General);
                }
                if (PathFor(c) != DrawPath.Ordered)
                {
                    return (NotOrdered, OrderedProgram.General);
                }
            }

            return (ClassMaterial, ProgramFor(paint[at * 4]));
        }

        /// The program that draws an instance of kind `tag`, the first word of
        /// its Paint row, with a class material.
        ///
        /// **A glyph takes the solid one.** It comes here only when no text
        /// material exists for its atlas. The general program shades that tag
        /// with the arm of a solid, because none of its other arms takes it, so
        /// the picture is the same and the glyph joins a run of solids.
        ///
        /// **An unknown tag takes the general one**, which reads the tag. A
        /// program for one kind does not.
        internal static OrderedProgram ProgramFor(uint tag)
        {
            switch ((PaintKindTag)tag)
            {
                case PaintKindTag.FillSolid:
                case PaintKindTag.Text:
                    return OrderedProgram.Solid;
                case PaintKindTag.FillGradient:
                    return OrderedProgram.Gradient;
                case PaintKindTag.Stroke:
                    return OrderedProgram.Stroke;
                default:
                    return OrderedProgram.General;
            }
        }

        /// The edge width that [`ClipStateOf`] needs to leave the clip code out,
        /// as a part of the largest coordinate: 2^-16.
        ///
        /// The largest coordinate is the largest absolute value among the grown
        /// quad's four edges, the clip box's four edges and the two coordinates
        /// of the instance's pivot. **The pivot counts** because the vertex stage
        /// places each corner at `pivot + (corner - pivot)`, also with a rotation
        /// of 0, so the rounding error of the placed point grows with the pivot.
        ///
        /// **Relative and not a fixed width**, because a document may use any
        /// unit. The test's margin is half an edge width, and the rounding error
        /// of the shader's distance grows with the coordinates. An edge width of
        /// 1 is enough for coordinates below 65536.
        ///
        /// **The value is a margin chosen from the measurement of 2026-12-25 and
        /// not a derived bound.** That measurement found wrong answers at an edge
        /// width of 1e-5 with coordinates up to about 1300, where this limit is
        /// 0.02.
        private const float LeastEdgePerCoordinate = 1.0f / 65536.0f;

        /// Whether the clip boxes of instance `at` can change a pixel of it, and
        /// if so, the clip code that its number of boxes needs.
        ///
        /// **[`OrderedClip.None`] only when the clip coverage is 1 over the
        /// whole quad.** The quad, or the occlusion piece it is cut to, is grown
        /// by the outset and by the edge width, as the vertex stage grows it. It
        /// must then lie inside each clip box inset by the edge width, and be
        /// clear of the squares of the box's rounded corners on one of the two
        /// axes. Each square has the largest of the four radii as its side.
        /// Outside those squares the distance to the box is that of a square
        /// box, so it is at most minus the edge width, and the coverage is 1.
        ///
        /// **Where the test does not hold, the state is [`OrderedClip.OneBox`]
        /// for an instance with exactly one box and [`OrderedClip.Loop`] for one
        /// with more.** The test can fail for an instance that lies inside its
        /// boxes, and its clip code is then not always without effect. With an
        /// edge width of 0, rounding in the shader can put a point on the edge of
        /// a box outside it, where the coverage is 0. `unity/ffi-check` has such
        /// an instance. The test always fails for a rotated instance and for one
        /// with an outset below zero. A piece grows
        /// here on every edge, where the vertex stage grows only the edges that
        /// lie on the box.
        ///
        /// **An edge width that is not greater than zero, or that is small
        /// against the coordinates, gives a clipped instance clip code.** The
        /// margin of this test against rounding in the shader's distance is half
        /// an edge width, and that rounding grows with the coordinates.
        /// [`LeastEdgePerCoordinate`] says how the two are compared.
        ///
        /// **Each comparison is one that must hold for "none".** A NaN makes
        /// every comparison false, so a NaN in any value read here gives clip
        /// code. For one box that is the one-box state, and it is correct: that
        /// program and the loop agree for one box up to rounding, as
        /// `docs/design/unity-csharp-host.md` states under "Two draw paths".
        internal static OrderedClip ClipStateOf(uint[] paint, in ClipInputs inputs, int at)
        {
            var row = at * 4;
            var count = paint[row + 3];
            if (count == 0u)
            {
                return OrderedClip.None;
            }
            var cut = count == 1u ? OrderedClip.OneBox : OrderedClip.Loop;

            var outset = inputs.Shade[row + 1];
            var rotation = inputs.Shade[row + 2];
            var edge = inputs.EdgeWidth;
            if (!(rotation == 0.0f && outset >= 0.0f && edge > 0.0f))
            {
                return cut;
            }

            float left, top, right, bottom;
            var word = inputs.Shade[row + 3];
            if (word == 0.0f)
            {
                var quad = inputs.Quad;
                left = quad[row];
                top = quad[row + 1];
                right = left + quad[row + 2];
                bottom = top + quad[row + 3];
            }
            else if (word >= PaintHeap.ExtentIndexScale)
            {
                // Row `index - 1`, as `FramePacker.Shade` states.
                var piece = (((int)word / PaintHeap.ExtentIndexScale) - 1) * 4;
                left = inputs.Extents[piece];
                top = inputs.Extents[piece + 1];
                right = inputs.Extents[piece + 2];
                bottom = inputs.Extents[piece + 3];
            }
            else
            {
                return cut;
            }

            var grow = outset + edge;
            left -= grow;
            top -= grow;
            right += grow;
            bottom += grow;

            // A quad with a size below zero is drawn too, from its right edge to
            // its left one, and the comparisons below do not hold for it.
            if (!(left <= right && top <= bottom))
            {
                return cut;
            }

            // `Math.Max` returns NaN when either argument is NaN.
            var placed = Math.Max(
                Math.Max(
                    Math.Max(Math.Abs(left), Math.Abs(top)),
                    Math.Max(Math.Abs(right), Math.Abs(bottom))),
                Math.Max(Math.Abs(inputs.Pivot[row]), Math.Abs(inputs.Pivot[row + 1])));

            var boxes = inputs.ClipBoxes;
            var first = (int)paint[row + 2];
            for (var i = 0; i < (int)count; i++)
            {
                var box = (first + i) * PaintHeap.ClipWords * 4;
                var boxLeft = boxes[box];
                var boxTop = boxes[box + 1];
                var boxRight = boxLeft + boxes[box + 2];
                var boxBottom = boxTop + boxes[box + 3];

                var largest = Math.Max(
                    placed,
                    Math.Max(
                        Math.Max(Math.Abs(boxLeft), Math.Abs(boxTop)),
                        Math.Max(Math.Abs(boxRight), Math.Abs(boxBottom))));
                if (!(edge > largest * LeastEdgePerCoordinate))
                {
                    return cut;
                }

                var radius = Math.Max(
                    Math.Max(boxes[box + 4], boxes[box + 5]),
                    Math.Max(boxes[box + 6], boxes[box + 7]));

                var inside = left >= boxLeft + edge
                    && top >= boxTop + edge
                    && right <= boxRight - edge
                    && bottom <= boxBottom - edge;
                var clearOfCorners =
                    (left >= boxLeft + radius && right <= boxRight - radius)
                    || (top >= boxTop + radius && bottom <= boxBottom - radius);
                if (!(inside && clearOfCorners))
                {
                    return cut;
                }
            }
            return OrderedClip.None;
        }

        /// How many materials the ordered path has for the program of one kind
        /// or for one atlas: one per [`OrderedClip`].
        private const int ClipStates = (int)OrderedClip.Loop + 1;

        /// How many it has for the general program: without clip code, and with
        /// the loop. [`RunClipOf`] says why there is no third.
        private const int GeneralClipStates = 2;

        /// How many class materials a painter of class `c` has.
        ///
        /// Where the class draws its nodes on the ordered path, the general
        /// program has [`GeneralClipStates`] and the program of each kind
        /// [`ClipStates`]. A lit class has one, at index 0, whose
        /// keywords all follow the document: a program for one kind and a clip
        /// state for a run have an effect on the ordered path only.
        internal static int ClassMaterials(MaterialClass c)
        {
            return PathFor(c) == DrawPath.Ordered
                ? GeneralClipStates + ((int)OrderedProgram.Stroke * ClipStates)
                : 1;
        }

        /// The index of an overlay painter's class material: the general ones
        /// first, then those of each kind.
        ///
        /// The general program has no material for one box, and the index is then
        /// that of the loop, which is right for every instance.
        internal static int ClassMaterialAt(OrderedProgram program, OrderedClip clip)
        {
            if (program == OrderedProgram.General)
            {
                return clip == OrderedClip.None ? 0 : 1;
            }
            return GeneralClipStates + (((int)program - 1) * ClipStates) + (int)clip;
        }

        /// The program of the class material at `index`.
        internal static OrderedProgram ProgramAt(int index)
        {
            return index < GeneralClipStates
                ? OrderedProgram.General
                : (OrderedProgram)(((index - GeneralClipStates) / ClipStates) + 1);
        }

        /// How many text materials a painter has for `atlases` atlases.
        internal static int TextMaterials(int atlases)
        {
            return atlases * ClipStates;
        }

        /// The index of the text material of one atlas.
        internal static int TextMaterialAt(int atlas, OrderedClip clip)
        {
            return (atlas * ClipStates) + (int)clip;
        }

        /// The atlas of the text material at `index`.
        internal static int AtlasAt(int index)
        {
            return index / ClipStates;
        }

        /// The clip state of the class material at `index`.
        ///
        /// It says nothing about a lit painter's class material.
        internal static OrderedClip ClassClipAt(int index)
        {
            if (index < GeneralClipStates)
            {
                return index == 0 ? OrderedClip.None : OrderedClip.Loop;
            }
            return (OrderedClip)((index - GeneralClipStates) % ClipStates);
        }

        /// The clip state of the text material at `index`.
        internal static OrderedClip TextClipAt(int index)
        {
            return (OrderedClip)(index % ClipStates);
        }

        /// The most runs a frame is cut into by kind of paint and clip state. A
        /// frame that needs more is cut by material key alone, as [`CutRuns`]
        /// says.
        ///
        /// **It bounds the total number of runs of the first cut, whatever
        /// caused them.** Each run is one draw, and a document whose kinds or
        /// clip states alternate would otherwise cost one draw per instance. A
        /// frame whose nodes and glyphs alternate can exceed it too, where the
        /// kinds and the clip states add no run. The cut by material key then
        /// has the same number of runs, saves no draw, and its nodes take the
        /// general program. That second cut has no bound.
        ///
        /// **The value was kept from the reading of 2026-12-25 on a Pixel 5**,
        /// which `docs/design/unity-csharp-host.md` states under "Two draw
        /// paths". The three showcase scenes stay below it.
        internal const int MostOrderedRuns = 64;

        /// Words one instance occupies in the `_DsInstances` buffer: the five
        /// streams interleaved, Quad, Corners, Shade, Pivot and Paint, four
        /// words each — the 80-byte `DsInstance` the shading reads.
        internal const int OrderedRowWords = 20;

        /// The capacity the ordered buffer must be reallocated to so that it
        /// holds `wanted` rows, or `0` if it already does.
        ///
        /// `current` is the buffer's capacity in rows, `0` if there is none. A
        /// missing buffer is always allocated. Capacity doubles from at least
        /// 64 and never shrinks, as the batch buffer's does.
        internal static int OrderedCapacity(int current, int wanted)
        {
            if (current > 0 && current >= wanted)
            {
                return 0;
            }

            var capacity = Math.Max(current, 64);
            while (capacity < wanted)
            {
                capacity *= 2;
            }
            return capacity;
        }

        /// Write rows `[first, first + count)` of the packer's five streams
        /// into `staging`, one interleaved row of [`OrderedRowWords`] words per
        /// instance.
        ///
        /// **In `DsInstance`'s field order**: Quad, Corners, Shade, Pivot,
        /// Paint. A float is written as its bits, not converted.
        internal static void InterleaveRows(
            float[] quad,
            float[] corners,
            float[] shade,
            float[] pivot,
            uint[] paint,
            uint[] staging,
            int first,
            int count)
        {
            for (var i = first; i < first + count; i++)
            {
                var row = i * OrderedRowWords;
                var at = i * 4;
                for (var k = 0; k < 4; k++)
                {
                    staging[row + k] = Bits(quad[at + k]);
                    staging[row + 4 + k] = Bits(corners[at + k]);
                    staging[row + 8 + k] = Bits(shade[at + k]);
                    staging[row + 12 + k] = Bits(pivot[at + k]);
                    staging[row + 16 + k] = paint[at + k];
                }
            }
        }

        private static uint Bits(float value)
        {
            return unchecked((uint)BitConverter.SingleToInt32Bits(value));
        }

        /// Cut the first `count` instances into the runs the ordered path
        /// draws, in instance order, replacing what `into` held.
        ///
        /// **A run is contiguous in instance index**, and it is cut where the
        /// material key, the program or the clip state changes from one instance
        /// to the next, on the mapping of [`OrderedKeyOf`] and [`RunClipOf`].
        /// An instance not drawn on this path has the key [`NotOrdered`], so a
        /// run never spans a lit node and a lit painter's glyph runs are cut
        /// around every node between them. **The resolved material, not the
        /// atlas**: a solid node and an unresolved glyph of an overlay painter
        /// both resolve to the solid program's material, which is one draw, not
        /// two.
        ///
        /// **More than [`MostOrderedRuns`] runs, and the frame is cut again by
        /// the material key alone.** Every run then names
        /// [`OrderedProgram.General`] and `documentClip`, the clip state that is
        /// right for every instance of the document. The general program draws
        /// every kind with the same arithmetic, and the loop leaves an instance
        /// that nothing cuts unchanged. An instance with one box that cuts it is
        /// the exception: the one-box state interpolates its position in the box
        /// after a division by the edge width, and the loop divides for each
        /// pixel, so a pixel on the clip edge can differ by rounding.
        ///
        /// `atlases` is the number of atlases this painter holds materials for.
        /// `most` is [`MostOrderedRuns`] in every shipped build.
        ///
        /// **Never sorted.** The order of the runs is the order of the draws,
        /// and the order of the draws is the picture.
        internal static void CutRuns(
            uint[] paint,
            int[] atlas,
            in ClipInputs inputs,
            OrderedClip documentClip,
            int count,
            int atlases,
            MaterialClass c,
            List<KeyedRun> into,
            int most = MostOrderedRuns)
        {
            if (!TryCut(paint, atlas, inputs, null, count, atlases, c, most, into))
            {
                TryCut(paint, atlas, inputs, documentClip, count, atlases, c, int.MaxValue, into);
            }
        }

        /// Cut by the material key, the program and the clip state, or by the
        /// material key alone when `general` has a value. Every run then names the
        /// general program and that clip state.
        ///
        /// Returns false as soon as there are more than `most` runs, which
        /// leaves `into` with part of the frame.
        private static bool TryCut(
            uint[] paint,
            int[] atlas,
            in ClipInputs inputs,
            OrderedClip? general,
            int count,
            int atlases,
            MaterialClass c,
            int most,
            List<KeyedRun> into)
        {
            into.Clear();
            var start = 0;
            var run = count > 0 ? RunKeyOf(paint, atlas, inputs, general, 0, atlases, c) : default;
            while (start < count)
            {
                // The key of the next run is the one that ended this run, so the
                // clip test runs once for each instance.
                var next = run;
                var end = start + 1;
                while (end < count)
                {
                    next = RunKeyOf(paint, atlas, inputs, general, end, atlases, c);
                    if (next != run)
                    {
                        break;
                    }
                    end++;
                }

                if (run.Key != NotOrdered)
                {
                    into.Add(new KeyedRun(run.Key, run.Program, run.Clip, start, end - start));
                    if (into.Count > most)
                    {
                        return false;
                    }
                }
                start = end;
                run = next;
            }
            return true;
        }

        /// What instance `at` shares with the others of its run, in one of
        /// [`TryCut`]'s two cuts.
        private static (int Key, OrderedProgram Program, OrderedClip Clip) RunKeyOf(
            uint[] paint,
            int[] atlas,
            in ClipInputs inputs,
            OrderedClip? general,
            int at,
            int atlases,
            MaterialClass c)
        {
            var (key, program) = OrderedKeyOf(paint, atlas, at, atlases, c);
            if (key == NotOrdered)
            {
                return (key, OrderedProgram.General, OrderedClip.None);
            }
            return general.HasValue
                ? (key, OrderedProgram.General, general.Value)
                : (key, program, RunClipOf(key, program, ClipStateOf(paint, inputs, at)));
        }

        /// The clip state a run draws with, for an instance whose own is `clip`.
        ///
        /// **The general program takes the loop for one box.** With
        /// `DS_HAS_STROKES` its vertex stage reads four storage buffers, which
        /// is all that Vulkan guarantees, and the clip boxes would be a fifth.
        ///
        /// A glyph run names the general program too, and its key is an atlas.
        /// `Text.shader` has a program for each of the three states.
        private static OrderedClip RunClipOf(int key, OrderedProgram program, OrderedClip clip)
        {
            return key == ClassMaterial
                && program == OrderedProgram.General
                && clip == OrderedClip.OneBox
                    ? OrderedClip.Loop
                    : clip;
        }
    }
}
