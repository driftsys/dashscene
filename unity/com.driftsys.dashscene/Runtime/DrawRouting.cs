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
using Driftsys.Dashscene.BoundaryB;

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
        /// the overlay class each [`OrderedProgram`] has its own materials: solids
        /// with square corners have theirs, and so has each type of gradient. Each
        /// program for one kind of paint and each atlas has one
        /// material per [`OrderedClip`]. `DrawRouting.CutRuns` says which frames are
        /// drawn with the general program instead.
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
        /// has no program per kind. It alone has a case for an edge width of
        /// zero or less.
        General = 0,

        /// The program that draws solid fills alone, whatever their corner radii.
        Solid = 1,

        /// The program that draws solid fills whose four corner radii are 0, which
        /// [`DrawRouting.ProgramFor`] decides. Its fragment stage reads no radius.
        Square = 2,

        /// The program that draws linear gradient fills alone.
        ///
        /// **No program draws the four gradient types but the general one.** The
        /// fragment stage of the program of one type does not read the type.
        Linear = 3,

        /// The program that draws radial gradient fills alone.
        Radial = 4,

        /// The program that draws angular gradient fills alone.
        Angular = 5,

        /// The program that draws diamond gradient fills alone.
        Diamond = 6,

        /// The program that draws strokes alone.
        Stroke = 7,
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

    /// What [`DrawRouting.CutRuns`] reads beside the `Paint` stream: the packer's
    /// arrays of the same names, and the painter's current edge width.
    ///
    /// **Built for each cut and never kept.** The edge width can change without
    /// a commit that dirties an instance, so a clip state kept with a packed row
    /// could be out of date.
    internal readonly struct CutInputs
    {
        internal CutInputs(
            float[] quad,
            float[] corners,
            float[] shade,
            float[] pivot,
            float[] extents,
            float[] clipBoxes,
            float[] paints,
            int gradientBase,
            float edgeWidth)
        {
            Quad = quad;
            Corners = corners;
            Shade = shade;
            Pivot = pivot;
            Extents = extents;
            ClipBoxes = clipBoxes;
            Paints = paints;
            GradientBase = gradientBase;
            EdgeWidth = edgeWidth;
        }

        internal float[] Quad { get; }

        /// Four words per instance. A node's are its corner radii, and a glyph's
        /// are a rectangle in atlas texels.
        internal float[] Corners { get; }

        internal float[] Shade { get; }

        /// The point each instance turns about, `(x, y)` of a row. The vertex
        /// stage places every corner relative to it, at any rotation.
        internal float[] Pivot { get; }

        internal float[] Extents { get; }

        internal float[] ClipBoxes { get; }

        /// The solid colours, then the gradient rows of `PaintHeap.GradientWords`
        /// words each. A word is four floats.
        internal float[] Paints { get; }

        /// The word of [`Paints`] at which the first gradient row starts.
        internal int GradientBase { get; }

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
            uint[] paint, int[] atlas, in CutInputs inputs, int at, int atlases, MaterialClass c)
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

            return (ClassMaterial, ProgramFor(paint, inputs, at));
        }

        /// The program that draws instance `at` with a class material. Its kind is
        /// the first word of its Paint row.
        ///
        /// **A solid takes the square one where its four corner radii are 0**, and
        /// otherwise the solid one, which draws both. The comparison is equality,
        /// so a radius below 0 and a NaN are not 0. The radii are read on every
        /// cut, because a transition can move one away from 0.
        ///
        /// **A glyph takes the solid one.** It comes here only when no text
        /// material exists for its atlas. The general program shades that tag
        /// with the arm of a solid, because none of its other arms takes it, so
        /// the picture is the same and the glyph can join a run of solids. Its
        /// corner words are atlas texels and not radii, so they are not tested.
        ///
        /// **An unknown tag takes the general one**, which reads the tag. A
        /// program for one kind does not.
        ///
        /// **A gradient takes the program of its type**, by [`GradientProgramFor`].
        internal static OrderedProgram ProgramFor(uint[] paint, in CutInputs inputs, int at)
        {
            switch ((PaintKindTag)paint[at * 4])
            {
                case PaintKindTag.FillSolid:
                    var corners = inputs.Corners;
                    var row = at * 4;
                    return corners[row] == 0.0f
                        && corners[row + 1] == 0.0f
                        && corners[row + 2] == 0.0f
                        && corners[row + 3] == 0.0f
                            ? OrderedProgram.Square
                            : OrderedProgram.Solid;
                case PaintKindTag.Text:
                    return OrderedProgram.Solid;
                case PaintKindTag.FillGradient:
                    return GradientProgramFor(inputs, (int)paint[(at * 4) + 1]);
                case PaintKindTag.Stroke:
                    return OrderedProgram.Stroke;
                default:
                    return OrderedProgram.General;
            }
        }

        /// How many vertices of one instance `program` draws: a run of it is one
        /// draw with that many.
        ///
        /// **The stroke program draws a ring of four trapezoids round the stroke's
        /// empty middle**, `DsRingCorner` in `DashsceneInstance.hlsl`. Every other
        /// program draws a quad, and so does the general program for a stroke. With 6
        /// the stroke program would draw one side of its strokes. With 24 a quad would
        /// have the same picture and cost more vertex work: `DsProceduralCorner` gives
        /// every vertex from the sixth on one and the same corner, so the other six
        /// triangles are empty.
        internal static int VerticesOf(OrderedProgram program)
        {
            return program == OrderedProgram.Stroke ? 24 : 6;
        }

        /// The program that draws gradient row `row`, by the type in the third float
        /// of the row's second word.
        ///
        /// **A value that is no type takes the general program.** The comparison is
        /// equality, so a NaN and a value between two types take it too. That program
        /// converts the value to a whole number, so it draws 1.5 as radial, and it
        /// draws as linear a value whose whole number is no type. No row of a document
        /// has such a value, because the packer writes the type from an enum. The type
        /// is read on every cut, because it can change without a change of the
        /// instance.
        ///
        /// The packer refuses an instance whose row is past its table.
        private static OrderedProgram GradientProgramFor(in CutInputs inputs, int row)
        {
            var type = inputs.Paints[
                ((inputs.GradientBase + (row * PaintHeap.GradientWords) + 1) * 4) + 2];
            return type == (float)GradientKind.Linear ? OrderedProgram.Linear
                : type == (float)GradientKind.Radial ? OrderedProgram.Radial
                : type == (float)GradientKind.Angular ? OrderedProgram.Angular
                : type == (float)GradientKind.Diamond ? OrderedProgram.Diamond
                : OrderedProgram.General;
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
        /// against the coordinates, gives a clipped instance clip code.**
        /// [`CutRuns`] does not ask below [`LeastEdgeWidth`], where the runs take
        /// the document's clip state. The margin of this test against rounding in
        /// the shader's distance is half an edge width, and that rounding grows
        /// with the coordinates.
        /// [`LeastEdgePerCoordinate`] says how the two are compared.
        ///
        /// **Each comparison is one that must hold for "none".** A NaN makes
        /// every comparison false, so a NaN in any value read here gives clip
        /// code. For one box that is the one-box state, and it is correct: that
        /// program and the loop agree for one box up to rounding, as
        /// `docs/design/unity-csharp-host.md` states under "Two draw paths".
        internal static OrderedClip ClipStateOf(uint[] paint, in CutInputs inputs, int at)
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

        /// How many materials the ordered path has for each program but the general
        /// one, or for one atlas: one per [`OrderedClip`].
        private const int ClipStates = (int)OrderedClip.Loop + 1;

        /// How many it has for the general program: without clip code, and with
        /// the loop. [`RunClipOf`] says why there is no third.
        private const int GeneralClipStates = 2;

        /// How many class materials a painter of class `c` has.
        ///
        /// Where the class draws its nodes on the ordered path, the general
        /// program has [`GeneralClipStates`] and each other program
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
        /// first, then those of each other program.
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

        /// The number of runs up to which a frame always keeps the cut by shader
        /// program and clip state. With more it keeps that cut only when the cut by
        /// material key has as many, as [`CutRuns`] says.
        ///
        /// **It bounds the runs that the programs and the clip states add.** Each
        /// run is one draw, and a document whose programs or clip states alternate
        /// would otherwise cost one draw per instance. The runs that the order of
        /// the nodes and the glyphs needs have no bound, because no cut has fewer.
        ///
        /// **The value was kept from the reading of 2026-12-25 on a Pixel 5**,
        /// which `docs/design/unity-csharp-host.md` states under "Two draw
        /// paths". The three showcase scenes stay below it.
        internal const int MostOrderedRuns = 64;

        /// The least edge width at which a frame is cut by shader program and clip
        /// state. Below it [`CutRuns`] cuts the frame by material key alone.
        ///
        /// **Only the general program has a case for an edge width of zero or
        /// less**, `DsScaledDistance` in `DashsceneInstance.hlsl`. The program of
        /// one kind and the program for one clip box do not test the width.
        ///
        /// **The limit is above 0 for two reasons.** `BrgPainter.UploadHeap` binds
        /// the scalars again only when `scalars != _boundScalars`, and Unity's
        /// comparison calls two rows equal when their distance is below 1e-5.
        /// After a frame at 0, a width of 5e-6 is not bound and the shader still
        /// reads 0. A step from 0 to this limit is always bound. The limit also
        /// keeps the lengths that `DsVertex` divides by the edge width far from
        /// overflow in the programs that do not test it.
        internal const float LeastEdgeWidth = 1e-4f;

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

        /// The three cuts that [`CutRuns`] chooses from, the finest first.
        ///
        /// **Each run of a cut is made of whole runs of the one before it**, so
        /// [`InCut`] changes the runs of one into those of the next.
        private enum RunCut
        {
            /// By material key, program and clip state.
            ByProgram,

            /// The same, with [`OrderedProgram.Square`] drawn as
            /// [`OrderedProgram.Solid`], which draws every solid. The gradient types
            /// stay apart, because only the general program draws them all.
            MergedSolids,

            /// By material key alone, with [`OrderedProgram.General`] and the clip
            /// state of the document.
            ByKey,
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
        /// atlas**: a rounded solid and an unresolved glyph of an overlay painter
        /// both resolve to the solid program's material, which is one draw, not
        /// two.
        ///
        /// **The frame takes the finest [`RunCut`] with at most B runs**, where B
        /// is the larger of `most` and the number of runs of [`RunCut.ByKey`]. That
        /// cut always has at most B, so one of the three applies. A frame keeps its
        /// programs above `most` when giving them up would save no draw.
        ///
        /// **Above `most`, one run more than the cut by key gives every node to the
        /// general program**, the slowest one, unless merging the solids removes it.
        /// A second kind or clip state inside one run of that cut is enough. So are
        /// more than `most` gradients whose types alternate.
        ///
        /// In [`RunCut.ByKey`] every run names [`OrderedProgram.General`] and
        /// `documentClip`, the clip state that is right for every instance of the
        /// document. The general program draws every kind with the same arithmetic,
        /// and the loop leaves an instance that nothing cuts unchanged. There are two
        /// exceptions, by rounding. The general program draws a stroke with a quad and
        /// not with a ring, so its distance is interpolated between other vertices.
        /// And an instance with one box that cuts it can differ: the one-box state
        /// interpolates its position in the box after a division by the edge width,
        /// and the loop divides for each pixel, so a pixel on the clip edge can
        /// differ by rounding.
        ///
        /// **An edge width below [`LeastEdgeWidth`] gives that cut**, whatever
        /// the number of runs, and so does `general`. The comparison is one that a
        /// NaN fails, so a NaN gives it too.
        ///
        /// **One walk, and each instance is resolved once.** The walk starts in the
        /// finest cut and counts the runs of the cut by key beside it. The excess of
        /// a finer cut over that count never falls along the frame, so a cut that
        /// has more than `most` runs and more than that count is wrong for the
        /// whole frame. Its runs are then changed in place into those of the next
        /// cut, and the walk goes on. No list is made, so a steady document
        /// allocates nothing.
        ///
        /// `atlases` is the number of atlases this painter holds materials for.
        /// `most` is [`MostOrderedRuns`] in every build but `unity/ffi-check`.
        ///
        /// **Never sorted.** The order of the runs is the order of the draws,
        /// and the order of the draws is the picture.
        internal static void CutRuns(
            uint[] paint,
            int[] atlas,
            in CutInputs inputs,
            OrderedClip documentClip,
            int count,
            int atlases,
            MaterialClass c,
            List<KeyedRun> into,
            bool general = false,
            int most = MostOrderedRuns)
        {
            into.Clear();
            var cut = general || !(inputs.EdgeWidth >= LeastEdgeWidth) ? RunCut.ByKey : RunCut.ByProgram;
            var runsByKey = 0;
            var before = NotOrdered;
            for (var at = 0; at < count; at++)
            {
                var (key, program) = OrderedKeyOf(paint, atlas, inputs, at, atlases, c);
                if (key != before && key != NotOrdered)
                {
                    runsByKey++;
                }
                before = key;
                if (key == NotOrdered)
                {
                    continue;
                }

                // The cut by key takes the document's clip state, so it makes no
                // clip test.
                var clip = cut == RunCut.ByKey
                    ? documentClip
                    : RunClipOf(key, program, ClipStateOf(paint, inputs, at));
                var run = InCut(cut, new KeyedRun(key, program, clip, at, 1), documentClip);
                if (into.Count > 0 && Joins(into[into.Count - 1], run))
                {
                    into[into.Count - 1] = Joined(into[into.Count - 1], run);
                    continue;
                }

                into.Add(run);
                while (cut != RunCut.ByKey && into.Count > most && into.Count > runsByKey)
                {
                    cut++;
                    ChangeTo(cut, into, documentClip);
                }
            }
        }

        /// `run`, a run of an earlier cut or of `cut` itself, as `cut` draws it.
        private static KeyedRun InCut(RunCut cut, in KeyedRun run, OrderedClip documentClip)
        {
            if (cut == RunCut.ByKey)
            {
                return new KeyedRun(run.Key, OrderedProgram.General, documentClip, run.Offset, run.Count);
            }
            return cut == RunCut.MergedSolids && run.Program == OrderedProgram.Square
                ? new KeyedRun(run.Key, OrderedProgram.Solid, run.Clip, run.Offset, run.Count)
                : run;
        }

        /// Change the runs of an earlier cut into those of `cut`, in the list that
        /// holds them.
        private static void ChangeTo(RunCut cut, List<KeyedRun> runs, OrderedClip documentClip)
        {
            var kept = 0;
            for (var r = 0; r < runs.Count; r++)
            {
                var run = InCut(cut, runs[r], documentClip);
                if (kept > 0 && Joins(runs[kept - 1], run))
                {
                    runs[kept - 1] = Joined(runs[kept - 1], run);
                }
                else
                {
                    runs[kept++] = run;
                }
            }
            runs.RemoveRange(kept, runs.Count - kept);
        }

        /// Whether `next` draws with the material of `run` and starts where it ends.
        /// An instance between them has the key [`NotOrdered`].
        private static bool Joins(in KeyedRun run, in KeyedRun next)
        {
            return run.Key == next.Key
                && run.Program == next.Program
                && run.Clip == next.Clip
                && run.Offset + run.Count == next.Offset;
        }

        private static KeyedRun Joined(in KeyedRun run, in KeyedRun next)
        {
            return new KeyedRun(run.Key, run.Program, run.Clip, run.Offset, run.Count + next.Count);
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
