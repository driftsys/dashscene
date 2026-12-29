// The faithful Canvas: a uGUI hierarchy built at load from the runtime's own
// resolved rect table, and driven per frame from the lease's dirty set.
//
// Story #1444, to the nine fairness rules of
// `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
// D2. What each rule costs is where it is implemented:
//
//  1. **Geometry is identical by construction.** `Build` walks `frame.Rects` —
//     the same `DsFrame` the painter packs — and places one `RectTransform` per
//     rect. No `LayoutGroup` runs anywhere in this file, so uGUI's own box model
//     never re-solves anything; a layout that differed would make the reading a
//     comparison of two scenes rather than of two renderers.
//  2. **One 9-sliced sprite per distinct shape**, from `CanvasSprites`, tinted
//     through `Image.color`. A rect whose fill and stroke are both static solid
//     colours is one `Image`; otherwise the fill and the stroke are two, and
//     the stroke's leaves its empty middle out (`MakeRing`).
//  3. **Gradients are baked** at the node's pixel size, EVERY kind — where the
//     rule's letter bakes a linear one as a 256-texel strip stretched across the
//     `Image`. `CanvasSprites.BakeGradient` carries the argument: a stretched
//     strip cannot hold the node's rounded corners or its anti-aliased edge, so
//     a node with either would draw a hard square boundary, which is a different
//     picture and rule 1 forbids that. Baked at load, which is the PNG a team
//     ships moved to run time, and re-baked only when a row's stops differ from
//     the ones the element cached, or once, when a clip box that the bake holds
//     or the size of its node changes.
//  5. **`Apply` loops over the dirty set alone**; beyond it, it touches only
//     elements that share a mask with a dirty one. A Canvas that rewrote
//     every element each frame would be the painter's advantage, and rule 5 says
//     that advantage is not taken. `unity/package-gate`'s `canvas_baseline.rs`
//     holds this method to exactly one loop over `frame.Dirty`.
//  6. **The constructs the painter refuses are omitted here too**, and the count
//     reported beside the picture is the painter's OWN: `Build` runs a
//     `FramePacker` over the same frame and keeps its `PackDiagnostics`, rather
//     than counting refusals a second way that could disagree with the painter's
//     while both looked right.
//  7. **Nothing is culled.** Every rect the shown root holds becomes an element;
//     its `Image`s are off where its clip leaves nothing of them.
//  8. **`Isolate`** moves a rect the pulses dirty onto its own child `Canvas`,
//     once, from the first pulse that touches it.
//  9. **`Clip`** applies the rect's clip region, by the cheapest means that
//     keeps the picture.
//
// Rule 4, text, is `CanvasText` — and it places one object per text NODE where
// the rule says one per glyph RUN, because the producer reaches the text through
// the run's anchor rect and so answers the whole node's string. `PlaceText`
// carries that argument. `RefreshText` reads the string again when a later commit
// changes the node's glyphs or their places, and sets it if it differs.
//
// The one `Image` of rule 2 is a sprite per shape and pair of colours, with a
// white tint, because one tint cannot give two colours.
//
// All of these departures are recorded in the decision record itself, under D2,
// so a reader of the rules meets them there rather than only here.
//
// **This file contains no `unsafe`.** A sample is copied into a consumer's
// `Assets/` and compiles into `Assembly-CSharp`, which does not allow unsafe
// code; `Runtime/FrameRows.cs` is the seam, and it is inside the package whose
// assembly definition does.

using System;
using System.Collections.Generic;
using System.Linq;
using Driftsys.Dashscene.BoundaryB;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

// `UnityEngine` declares a `Gradient` and a `Color` of its own, so both names are
// ambiguous in a file that opens boundary B. The gradient is aliased because
// every use of it here is boundary B's; `Color` is not, because both are used
// and `Tinted` is the one place that converts between them.
using Gradient = Driftsys.Dashscene.BoundaryB.Gradient;

namespace Driftsys.Dashscene.Samples
{
    /// Where a document's coordinates land on the Canvas.
    ///
    /// The document's y runs down and `BrgPainter.DocumentToWorld` is the
    /// showcase's `Scale(1, -1, 1)`, so a document point `(x, y)` is the world
    /// point `(x, -y)`. The camera is orthographic, so one world unit is
    /// `pixelHeight / (2 * orthographicSize)` canvas units — the same scalar
    /// `DashsceneShowcase.UpdateEdgeWidth` inverts to get the painter's
    /// `EdgeWidth`. Taking it from the camera rather than assuming a document is
    /// built at the drawable's extent is what lets the same code place a scene
    /// (built at the drawable's extent, so the scalar is one) and a
    /// committed document (framed by `DemoBuild`'s own orthographic size).
    public readonly struct DocumentToCanvas
    {
        /// Canvas units per document unit.
        public readonly float Scale;

        /// The camera's world position, which the Canvas centres on.
        public readonly Vector2 CameraWorld;

        /// **`canvasHeight` of zero is refused, not scaled by.** Unity sizes a
        /// `ScreenSpaceCamera` canvas's own `RectTransform` during the canvas
        /// update rather than on `AddComponent`, so a caller reading `rect.height`
        /// in the same breath can read 0 — and a zero scale draws every element
        /// at zero size while `ElementCount`, `IsolatedCount`, the dirty-count
        /// pin and the `drew` line all read exactly right. That is the fail-open
        /// shape this repository keeps meeting, so it throws instead.
        ///
        /// # Exceptions
        ///
        /// [`ArgumentOutOfRangeException`] when `canvasHeight` is not above zero.
        public DocumentToCanvas(Camera camera, float canvasHeight)
        {
            if (!(canvasHeight > 0.0f))
            {
                throw new ArgumentOutOfRangeException(
                    nameof(canvasHeight),
                    canvasHeight,
                    "the canvas has no height yet, so every element would be placed and "
                    + "sized at zero while every count this scene reports read correct.");
            }

            Scale = camera.orthographicSize > 0.0f
                ? canvasHeight / (2.0f * camera.orthographicSize)
                : 1.0f;
            var position = camera.transform.position;
            CameraWorld = new Vector2(position.x, position.y);
        }

        /// The canvas position, relative to the Canvas's centre, of a document
        /// point.
        public Vector2 Of(float x, float y)
        {
            return (new Vector2(x, -y) - CameraWorld) * Scale;
        }
    }

    /// One document's rects as a uGUI hierarchy.
    public sealed class CanvasScene : IDisposable
    {
        /// Indexed by rect index, so the dirty set indexes it directly.
        private readonly List<Element> _elements = new List<Element>();

        private readonly Transform _root;
        private readonly CanvasSprites _sprites;
        private readonly DocumentToCanvas _map;

        /// Rule 4's half: the font assets and the run text.
        private CanvasText _text;

        /// The runs and their anchor rects, copied out of the frame so the text
        /// can be fetched once the lease has ended.
        private GlyphRun[] _runs = System.Array.Empty<GlyphRun>();
        private RectEntry[] _runAnchors = System.Array.Empty<RectEntry>();

        /// Reserved at load for at most one change per dirty rect.
        private readonly List<Element> _textChanges = new List<Element>();
        private int _stringChanges;

        /// `_elements.Count`, for the readers outside `Apply`.
        ///
        /// `canvas_baseline.rs` refuses `_elements.Count`, `ElementCount` and
        /// this field alike inside `Apply`'s body, so the cache buys that method
        /// nothing. The count bounds load-time placement and judged text checks.
        private int _count;

        /// How many times `Apply` has run. Read by `Isolate`, which the first
        /// commit's dirty set must not reach.
        private int _applies;

        /// How many rows the last `Apply` wrote.
        ///
        /// **Counted inside the loop, not assigned from the span's length before
        /// it.** Assigning `dirty.Length` up front made the pin that compares
        /// this against `frame.Dirty.CountAsLong` a tautology: the two sides were
        /// the same number however the loop behaved, so emptying the loop body
        /// left the pin green — which is the regression the pin is named for, a
        /// Canvas that draws the right picture for every frame after the first
        /// and costs nothing to do it.
        ///
        /// The `compare` action asserts this equals `frame.Dirty.CountAsLong` on
        /// a pulse frame. At rest the loop skips the frame entirely, so this is
        /// the previous commit's count and the SKIP is the rest signal — an idle
        /// tick commits nothing, so the last commit's dirty rows stay on the
        /// frame and an empty set would say nothing.
        public int AppliedLastFrame { get; private set; }

        /// How many elements the scene holds. One per rect, rule 7.
        public int ElementCount => _count;

        /// How many rects were isolated onto their own child `Canvas`, rule 8.
        public int IsolatedCount { get; private set; }

        /// How many glyph runs the Canvas could not draw. Rule 4's own refusals,
        /// reported beside the painter's.
        public int TextRefused => _text == null ? 0 : _text.Refused;

        /// What the PAINTER refused on this same frame.
        ///
        /// Read from a `FramePacker` over the same tables rather than counted
        /// again here, so the `drew` line's refusal set is the painter's own and
        /// cannot drift from it — which is what issue #1444's second "Done when"
        /// asks for.
        public PackDiagnostics Diagnostics { get; private set; }

        private CanvasScene(Transform root, CanvasSprites sprites, DocumentToCanvas map)
        {
            _root = root;
            _sprites = sprites;
            _map = map;
        }

        /// Builds the hierarchy for one committed frame. Runs at load.
        public static CanvasScene Build(
            DsFrame frame,
            Transform root,
            CanvasSprites sprites,
            DocumentToCanvas map,
            TextAtlasSet atlases)
        {
            var scene = new CanvasScene(root, sprites, map);

            var probe = new FramePacker();
            probe.Pack(frame, MaterialClass.UnlitOverlay, atlases);
            scene.Diagnostics = probe.Diagnostics;

            var rects = FrameRows.Of<RectEntry>(frame.Rects);
            var entries = FrameRows.Of<PaintEntry>(frame.PaintEntries);
            for (var i = 0; i < rects.Length; i++)
            {
                // **A rect naming a row past the table is skipped, not thrown
                // on.** `FramePacker.PackRect` refuses exactly this and keeps
                // packing the rest, reporting one corrupt row — so a Canvas that
                // threw here would abort the whole entry where the painter draws
                // the frame minus one rect, and rule 6's "omitted on both sides"
                // would be an abort on one of them.
                if (rects[i].Paint >= (uint)entries.Length)
                {
                    scene._elements.Add(new Element { Index = i });
                    continue;
                }

                scene._elements.Add(scene.Make(i, rects[i], entries[(int)rects[i].Paint], frame));
            }
            scene._count = scene._elements.Count;
            scene._textChanges.Capacity = scene._count;
            scene.CopyGlyphRuns(frame);
            return scene;
        }

        /// The glyph runs, copied out of the borrowed tables.
        ///
        /// **Copied rather than read where they are used, and the reason is the
        /// lease.** `ds_demo_run_text` reaches the arena through
        /// `dashscene-ffi`'s demonstration seam, and every call on that seam is
        /// refused while a frame lease is outstanding — the views the lease
        /// handed out would stop being valid under it. So the rows this needs are
        /// taken inside the lease and the text is fetched after it ends, which is
        /// what `PlaceText` is separate for.
        private void CopyGlyphRuns(in DsFrame frame)
        {
            var runs = FrameRows.Of<GlyphRun>(frame.GlyphRuns);
            var rects = FrameRows.Of<RectEntry>(frame.Rects);
            _runs = runs.ToArray();
            _runAnchors = new RectEntry[_runs.Length];
            var quads = FrameRows.Of<GlyphQuad>(frame.GlyphQuads);
            for (var r = 0; r < _runs.Length; r++)
            {
                var anchor = (int)_runs[r].Rect;
                _runAnchors[r] = anchor < rects.Length ? rects[anchor] : default;
            }
            for (var i = 0; i < _count; i++)
            {
                _elements[i].GlyphHash = GlyphSignature(i, runs, quads, out _);
            }
        }

        /// Rule 4: one TextMeshPro object per text node, at the node's own box,
        /// typeset by TextMeshPro. **Called after the lease has ended**, because
        /// the producer's seam is refused while one is outstanding.
        ///
        /// **Per NODE, where the rule says per RUN, and the difference is what
        /// the producer can answer.** `ds_demo_run_text` reaches the text
        /// through the run's anchor rect and the arena, so what it returns is the
        /// whole node's string — a node the shaper split into two runs, one per
        /// face, would otherwise get that whole string twice, once per run,
        /// drawn over itself. Placing one object per node and letting
        /// TextMeshPro's own cascade handle the split is both the correct picture
        /// and what a Unity team ships; the run is still what names the face and
        /// the size.
        ///
        /// **The node's box, not the run's baseline.** The solver already placed
        /// the text node, so handing TextMeshPro that box and its own alignment
        /// is rule 4's "TextMeshPro's own typesetting" — where reconstructing a
        /// baseline from the first quad would be this host typesetting instead,
        /// and would make the reading a comparison of two placements rather than
        /// of two typesetters.
        public void PlaceText(CanvasText text)
        {
            _text = text;
            for (var r = 0; r < _runs.Length; r++)
            {
                var run = _runs[r];
                var anchor = (int)run.Rect;
                if (anchor >= _count || _elements[anchor].Text != null)
                {
                    continue;
                }

                var source = _text.TextOf(r);
                if (source == null)
                {
                    continue;
                }

                var font = _text.FontFor((int)run.Atlas);
                if (font == null)
                {
                    continue;
                }

                _elements[anchor].Text =
                    MakeText(_elements[anchor], run, _runAnchors[r], source, font);
                if (_elements[anchor].Clips.Length > 0)
                {
                    _elements[anchor].Text.ForceMeshUpdate();
                    ClipInk(_elements[anchor], _runAnchors[r], default);
                }
            }

            _runs = System.Array.Empty<GlyphRun>();
            _runAnchors = System.Array.Empty<RectEntry>();
        }

        private TMP_Text MakeText(
            Element element,
            in GlyphRun run,
            in RectEntry rect,
            string text,
            TMP_FontAsset font)
        {
            var host = new GameObject("text", typeof(RectTransform), typeof(TextMeshProUGUI));
            var transform = (RectTransform)host.transform;
            transform.SetParent(element.Rect != null ? element.Rect : _root, false);

            if (element.Rect != null)
            {
                transform.anchorMin = Vector2.zero;
                transform.anchorMax = Vector2.one;
                transform.offsetMin = Vector2.zero;
                transform.offsetMax = Vector2.zero;
            }
            else
            {
                // A rect this baseline built no element for — a refused
                // construct — still anchors a run, so the object is placed from
                // the rect table directly rather than dropped.
                transform.anchorMin = Centre;
                transform.anchorMax = Centre;
                transform.pivot = Centre;
                transform.sizeDelta = new Vector2(rect.W, rect.H) * _map.Scale;
                transform.anchoredPosition =
                    _map.Of(rect.X + (rect.W * 0.5f), rect.Y + (rect.H * 0.5f));
            }

            var label = host.GetComponent<TextMeshProUGUI>();
            label.font = font;
            label.text = text;
            label.fontSize = run.Size * _map.Scale;
            label.color = Tinted(run.Color, run.Opacity);
            label.alignment = TextAlignmentOptions.TopLeft;
            label.raycastTarget = false;
            label.enableWordWrapping = true;
            label.overflowMode = TextOverflowModes.Overflow;
            return label;
        }

        /// Per frame: the dirty rows only.
        ///
        /// A careful Unity developer diffing their own state would touch exactly
        /// these. Rule 5.
        public void Apply(DsFrame frame)
        {
            var rects = FrameRows.Of<RectEntry>(frame.Rects);
            var entries = FrameRows.Of<PaintEntry>(frame.PaintEntries);
            var dirty = FrameRows.Of<uint>(frame.Dirty);
            AppliedLastFrame = 0;
            _applies++;
            for (var d = 0; d < dirty.Length; d++)
            {
                var i = (int)dirty[d];
                Isolate(_elements[i]);
                Place(_elements[i], rects[i]);
                Tint(_elements[i], rects[i], PaintOf(rects[i], entries), frame);
                NoteTextChange(_elements[i], rects[i], frame);
                AppliedLastFrame++;
            }
        }

        /// Hash every run of the node in table order: its glyph count, its glyph
        /// ids, and where each glyph is from the node's first one, in whole units.
        ///
        /// The places tell "AB" from "A\nB", whose ids are equal. They are
        /// relative, so a text that moves keeps its hash.
        private static ulong GlyphSignature(
            int anchor, ReadOnlySpan<GlyphRun> runs, ReadOnlySpan<GlyphQuad> quads,
            out int firstRun)
        {
            const ulong Prime = 1099511628211UL;
            firstRun = -1;
            var hash = 14695981039346656037UL;
            var origin = default(GlyphQuad);
            var placed = false;
            unchecked
            {
                for (var r = 0; r < runs.Length; r++)
                {
                    if (runs[r].Rect != (uint)anchor)
                    {
                        continue;
                    }
                    if (firstRun < 0)
                    {
                        firstRun = r;
                    }
                    var range = runs[r].Glyphs;
                    hash = (hash ^ range.Count) * Prime;
                    for (var g = 0u; g < range.Count; g++)
                    {
                        var quad = quads[(int)(range.Offset + g)];
                        if (!placed)
                        {
                            origin = quad;
                            placed = true;
                        }
                        hash = (hash ^ quad.GlyphId) * Prime;
                        hash = (hash ^ (uint)Mathf.RoundToInt(quad.X - origin.X)) * Prime;
                        hash = (hash ^ (uint)Mathf.RoundToInt(quad.Y - origin.Y)) * Prime;
                    }
                }
            }
            return hash;
        }

        private void NoteTextChange(Element element, in RectEntry rect, in DsFrame frame)
        {
            var runs = FrameRows.Of<GlyphRun>(frame.GlyphRuns);
            var hash = GlyphSignature(
                element.Index, runs, FrameRows.Of<GlyphQuad>(frame.GlyphQuads), out var run);
            if (hash == element.GlyphHash)
            {
                return;
            }

            element.GlyphHash = hash;
            element.TextRun = run;
            element.TextRow = run < 0 ? default : runs[run];
            element.TextRect = rect;
            _textChanges.Add(element);
        }

        /// Sets the strings of the nodes whose glyphs changed, after the frame
        /// lease has ended.
        ///
        /// A node that had no text at load gets its object here, and a node with no
        /// run left shows the empty string. The clips are worked out in one later
        /// lease, because siblings that share a mask are compared by their rects.
        public void RefreshText(DashsceneRuntime runtime)
        {
            var clipped = false;
            foreach (var element in _textChanges)
            {
                var source = element.TextRun < 0
                    ? string.Empty
                    : _text.TextOf(element.TextRun) ?? string.Empty;
                if (source == (element.Text == null ? string.Empty : element.Text.text))
                {
                    continue;
                }

                if (source.Length > 0)
                {
                    var font = _text.FontFor((int)element.TextRow.Atlas);
                    if (font == null)
                    {
                        continue;
                    }
                    if (element.Text == null)
                    {
                        element.Text = MakeText(
                            element, element.TextRow, element.TextRect, source, font);
                    }
                    element.Text.font = font;
                }

                element.Text.text = source;
                _stringChanges++;
                element.TextUnclipped = element.Clips.Length > 0;
                clipped |= element.TextUnclipped;
            }

            if (clipped)
            {
                using (var lease = runtime.AcquireFrame())
                {
                    var rects = FrameRows.Of<RectEntry>(lease.Frame.Rects);
                    foreach (var element in _textChanges)
                    {
                        if (!element.TextUnclipped)
                        {
                            continue;
                        }
                        element.TextUnclipped = false;
                        element.Text.ForceMeshUpdate();
                        ClipInk(element, rects[element.Index], rects);
                    }
                }
            }
            _textChanges.Clear();
        }

        /// Compares each node's string on the Canvas with the producer's for the
        /// current run table, and returns how many it compared.
        ///
        /// A node with neither an object nor a string from the producer is not
        /// compared: it has no text now, or it is a document's, whose text the
        /// producer cannot answer.
        public int JudgeText(DashsceneRuntime runtime, Action<string> fail)
        {
            // Zero means no run; store each current run index plus one.
            var indices = new int[_count];
            using (var lease = runtime.AcquireFrame())
            {
                var runs = FrameRows.Of<GlyphRun>(lease.Frame.GlyphRuns);
                for (var r = 0; r < runs.Length; r++)
                {
                    var anchor = (int)runs[r].Rect;
                    if (anchor < indices.Length && indices[anchor] == 0)
                    {
                        indices[anchor] = r + 1;
                    }
                }
            }

            // The read-only lease leaves the shown generation unchanged.
            var compared = 0;
            foreach (var element in _elements)
            {
                var run = indices[element.Index] - 1;
                var expected = run < 0 ? string.Empty : _text.ReadText(run) ?? string.Empty;
                if (element.Text == null && expected.Length == 0)
                {
                    continue;
                }

                compared++;
                var shown = element.Text == null ? string.Empty : element.Text.text;
                if (run >= 0 && expected.Length == 0)
                {
                    fail($"text at rect {element.Index}: the producer answers no string "
                         + $"for glyph run {run}.");
                }
                else if (shown != expected)
                {
                    fail($"text at rect {element.Index}: Canvas '{shown}', "
                         + $"producer '{expected}'.");
                }
            }
            return compared;
        }

        /// The rect's paint entry, or the entry that draws nothing.
        ///
        /// The bound `FramePacker.PackRect` applies before it follows a rect's
        /// paint index, kept out of `Apply`'s own body so the loop there stays
        /// the one the gate reads.
        private static PaintEntry PaintOf(in RectEntry rect, ReadOnlySpan<PaintEntry> entries)
        {
            return rect.Paint < (uint)entries.Length ? entries[(int)rect.Paint] : default;
        }

        /// Rule 8: a rect the pulses move gets its own child `Canvas`, once.
        ///
        /// **`overrideSorting` stays OFF**, which is what keeps the picture's
        /// order. A nested `Canvas` is its own batch either way — that is the
        /// isolation rule 8 asks for — but overriding the sort lifts it out of
        /// the parent's order into one of its own, and the root canvas sits at
        /// zero: giving each isolated element its own rect index as a sorting
        /// order therefore drew every isolated rect ABOVE every rect still
        /// batched in the root, which is the inversion this comment used to
        /// claim it prevented. Left off, the child sorts with its parent and
        /// hierarchy order — which `Build` writes in the document's own order —
        /// decides, as it does for every element that is not isolated.
        ///
        /// **Not on the first `Apply`, and that is the rule rather than an
        /// optimisation.** Rule 8 isolates a rect "from the first PULSE that
        /// dirties it". The first commit a host sees reports every rect dirty —
        /// it is the commit that produced them — so isolating on it would put
        /// every element of the scene on its own child `Canvas`, which is many
        /// batches where a careful team would have one. Measured on the first
        /// judged run: `typography` isolated 16 of its 16 elements. That is not
        /// the advantage rule 8 describes, it is the opposite of it, and rule 8
        /// exists to give the Canvas its advantages rather than to load it with
        /// costs.
        private void Isolate(Element element)
        {
            if (_applies <= 1 || element.Isolated || element.Rect == null)
            {
                return;
            }

            element.Isolated = true;
            IsolatedCount++;
            element.Rect.gameObject.AddComponent<Canvas>().overrideSorting = false;
        }

        private Element Make(int index, in RectEntry rect, in PaintEntry entry, in DsFrame frame)
        {
            var element = new Element { Index = index };

            // Rule 6, and the painter's own order of refusal: a baked vector
            // field's silhouette is not its box, so drawing the box would be a
            // plausible wrong picture — `FramePacker.PackRect` returns there and
            // so does this. A shadow or a blur is reported and the node's own
            // ink still draws, which is also what the packer does.
            if (entry.Shape.Count > 0 || entry.Stroke.Count > 1)
            {
                return element;
            }

            var host = new GameObject($"rect {index}", typeof(RectTransform));
            element.Rect = (RectTransform)host.transform;
            element.Rect.SetParent(_root, false);
            element.Rect.anchorMin = Centre;
            element.Rect.anchorMax = Centre;

            // **Everything a sprite is baked from is converted to canvas units
            // here, once.** `CanvasSprites` works in texels and one texel is one
            // canvas unit, while a rect's radii and its stroke width are
            // document units — equal only when the document is built at the
            // drawable's own extent, which a scene is and a committed document
            // is not.
            var stroke = entry.Stroke.Count > 0
                ? FrameRows.Of<Stroke>(frame.Strokes)[(int)entry.Stroke.Offset]
                : default;
            element.StrokeWidth = entry.Stroke.Count > 0 ? stroke.Width * _map.Scale : 0.0f;
            element.StrokeAlign = entry.Stroke.Count > 0 ? stroke.Align : StrokeAlign.Inside;
            element.Corners = Scaled(Clamped(entry.Corners, rect.W, rect.H), _map.Scale);

            element.Fill = MakeFill(element, entry, frame);
            element.OneImage = entry.Fill.Tag == PaintTag.Solid && entry.Stroke.Count > 0;
            if (entry.Stroke.Count > 0 && !element.OneImage)
            {
                MakeRing(element);
            }

            Place(element, rect);
            Tint(element, rect, entry, frame);
            return element;
        }

        /// The fill `Image`, or null for a node with no fill this baseline draws.
        private Image MakeFill(Element element, in PaintEntry entry, in DsFrame frame)
        {
            switch (entry.Fill.Tag)
            {
                case PaintTag.None:
                    return null;
                case PaintTag.Image:
                    // Rule 6: the painter refuses an image fill, so this omits it.
                    return null;
                case PaintTag.Gradient:
                    element.GradientRow = (int)entry.Fill.Index;
                    var gradient = MakeImage(element, "gradient");
                    gradient.type = Image.Type.Simple;
                    return gradient;
                default:
                    element.GradientRow = -1;
                    var fill = MakeImage(element, "fill");
                    fill.sprite = _sprites.Fill(
                        element.Corners, element.StrokeWidth, element.StrokeAlign);
                    fill.type = Image.Type.Sliced;
                    return fill;
            }
        }

        /// The stroke's own `Image`, over the fill.
        ///
        /// **`fillCenter` is off**: uGUI's default draws the sprite's stretched
        /// centre, which holds no ink here, and a transparent pixel costs what
        /// any other does.
        private void MakeRing(Element element)
        {
            element.Ring = MakeImage(element, StrokeName);
            element.Ring.sprite =
                _sprites.Ring(element.Corners, element.StrokeWidth, element.StrokeAlign);
            element.Ring.type = Image.Type.Sliced;
            element.Ring.fillCenter = false;
        }

        /// One `Image` under the element, grown past the node box by the sprite's
        /// own padding — the stroke's outset plus the anti-aliasing band.
        ///
        /// Stretched to its parent rather than sized, so `Place` writes the node
        /// box once and both images follow it.
        private Image MakeImage(Element element, string name)
        {
            var host = new GameObject(name, typeof(RectTransform), typeof(Image));
            var transform = (RectTransform)host.transform;
            transform.SetParent(element.Rect, false);
            transform.anchorMin = Vector2.zero;
            transform.anchorMax = Vector2.one;
            transform.pivot = Centre;

            var pad = CanvasSprites.Pad(element.StrokeWidth, element.StrokeAlign);
            transform.offsetMin = new Vector2(-pad, -pad);
            transform.offsetMax = new Vector2(pad, pad);

            var image = host.GetComponent<Image>();
            image.raycastTarget = false;
            return image;
        }

        /// The node's box, its rotation and the point it turns about.
        private void Place(Element element, in RectEntry rect)
        {
            if (element.Rect == null)
            {
                return;
            }

            // `rotation_anchor` is in the rect's own space with `(0, 0)` at the
            // TOP-LEFT, and a uGUI pivot is normalised with `(0, 0)` at the
            // BOTTOM-left — so the y term is inverted rather than merely scaled.
            var pivot = new Vector2(
                rect.W > 0.0f ? rect.RotationAnchor.X / rect.W : 0.5f,
                rect.H > 0.0f ? 1.0f - (rect.RotationAnchor.Y / rect.H) : 0.5f);
            element.Rect.pivot = pivot;
            element.Rect.sizeDelta = new Vector2(rect.W, rect.H) * _map.Scale;
            element.Rect.anchoredPosition =
                _map.Of(rect.X + rect.RotationAnchor.X, rect.Y + rect.RotationAnchor.Y)
                - (element.Under != null ? element.Under.Origin : Vector2.zero);

            // Negated: the document turns clockwise about a y-down axis, and a
            // uGUI z rotation turns counter-clockwise about a y-up one.
            element.Rect.localRotation =
                Quaternion.Euler(0.0f, 0.0f, -rect.Rotation * Mathf.Rad2Deg);
        }

        /// The node's colour, and a gradient re-baked only when its stops moved.
        private void Tint(Element element, in RectEntry rect, in PaintEntry entry, in DsFrame frame)
        {
            Clip(element, rect, frame);

            // **The entry decides, not the element.** A rect the scene hides keeps
            // its row and interns to the default paint entry — no fill, no
            // stroke — so branching on what `Make` built would leave the Image
            // on screen and tint it from row 0, which is another node's colour.
            // `layout`'s pulse hides a chip on every phase, so this is a wrong
            // picture on one of the three compared scenes rather than a
            // hypothetical.
            var hasFill = element.Fill != null && entry.Fill.Tag != PaintTag.None;
            if (element.Fill != null)
            {
                element.Fill.enabled = hasFill && !element.Hidden;
            }

            var strokes = FrameRows.Of<Stroke>(frame.Strokes);
            var hasStroke = entry.Stroke.Count > 0 && entry.Stroke.Offset < strokes.Length;
            if (element.OneImage && (hasFill || hasStroke))
            {
                var solids = FrameRows.Of<BoundaryB.Color>(frame.Solids);
                if (hasFill && hasStroke && entry.Fill.Index < solids.Length
                    && TintOneImage(
                        element,
                        Tinted(solids[(int)entry.Fill.Index], rect.Opacity),
                        Tinted(strokes[(int)entry.Stroke.Offset].Color, rect.Opacity)))
                {
                    return;
                }
                SplitImage(element);
            }

            if (hasFill && !element.Hidden)
            {
                if (element.GradientRow >= 0)
                {
                    element.Fill.color = new UnityEngine.Color(1.0f, 1.0f, 1.0f, rect.Opacity);
                    RebakeGradientIfChanged(element, rect, frame);
                }
                else
                {
                    var solids = FrameRows.Of<BoundaryB.Color>(frame.Solids);
                    if (entry.Fill.Index < solids.Length)
                    {
                        element.Fill.color = Tinted(solids[(int)entry.Fill.Index], rect.Opacity);
                    }
                }
            }

            // The stroke's own half of the same rule, with the bound `Make`
            // applies and this did not: a row past the table is a corrupt frame,
            // which the painter reports and keeps drawing through.
            var hasRing = element.Ring != null && hasStroke;
            if (element.Ring != null)
            {
                element.Ring.enabled = hasRing && !element.Hidden;
            }

            if (hasRing)
            {
                element.Ring.color =
                    Tinted(strokes[(int)entry.Stroke.Offset].Color, rect.Opacity);
            }
        }

        /// Rule 2's one `Image` for a solid fill and a solid stroke, and whether
        /// the element can stay one.
        ///
        /// The rect's opacity is in the two colours and not in the tint, because
        /// the painter blends the fill and the stroke one after the other, each
        /// at that opacity.
        private bool TintOneImage(
            Element element, UnityEngine.Color fill, UnityEngine.Color stroke)
        {
            if (element.BakedFill == null)
            {
                element.BakedFill = fill;
                element.BakedStroke = stroke;
                element.Fill.color = UnityEngine.Color.white;
                element.Fill.sprite = _sprites.FillAndStroke(
                    element.Corners, element.StrokeWidth, element.StrokeAlign, fill, stroke);
            }
            return element.BakedFill == fill && element.BakedStroke == stroke;
        }

        /// Makes the element two `Image`s, for a rect whose colours are not static.
        ///
        /// Once, at the first commit that changes one: a sprite baked again for
        /// each colour of an animation would cost a readback per frame, where a
        /// team tints two sprites.
        private void SplitImage(Element element)
        {
            element.OneImage = false;
            element.Fill.sprite =
                _sprites.Fill(element.Corners, element.StrokeWidth, element.StrokeAlign);
            MakeRing(element);

            // Over the fill and under the node's text.
            element.Ring.transform.SetSiblingIndex(1);
        }

        /// Applies the rect's clip region to what the element draws.
        ///
        /// **The first of these that is right, which is the cheapest one.** Ink
        /// wholly outside the clip is not drawn. A box that cuts no ink takes
        /// nothing: `DrawRouting.ClipStateOf` answers the same question for the
        /// painter by a stricter test, on the drawn quad. A gradient that one box
        /// cuts is baked at its clipped shape, until the box moves over it or the node
        /// changes size. Boxes whose straight edges alone cut
        /// the ink are one `RectMask2D`, and one whose rounded corner does is a
        /// `Mask`, which draws the box twice more.
        private void Clip(Element element, in RectEntry rect, in DsFrame frame)
        {
            var regions = FrameRows.Of<ClipRegion>(frame.ClipRegions);
            var region = rect.Clip < (uint)regions.Length ? regions[(int)rect.Clip] : default;
            if (element.Rect == null || (region.Count == 0 && element.Clips.Length == 0))
            {
                return;
            }

            var boxes = FrameRows.Of<ClipBox>(frame.ClipBoxes);
            var first = (int)Math.Min(region.Offset, (uint)boxes.Length);
            var clips = boxes
                .Slice(first, (int)Math.Min(region.Count, (uint)(boxes.Length - first)))
                .ToArray();
            for (var b = 0; b < clips.Length; b++)
            {
                clips[b].Corners = Clamped(clips[b].Corners, clips[b].W, clips[b].H);
            }

            element.Clips = clips;
            ClipInk(element, rect, FrameRows.Of<RectEntry>(frame.Rects));
        }

        /// The radii of a box, scaled down together when two of them exceed an
        /// edge. `clamp_radii` in the shader library, which the painter clamps
        /// with. A node's are clamped to the size it has at load.
        private static CornerRadii Clamped(in CornerRadii c, float w, float h)
        {
            var f = Mathf.Min(
                1.0f,
                w / Mathf.Max(c.TopLeft + c.TopRight, c.BottomLeft + c.BottomRight, 1e-6f),
                h / Mathf.Max(c.TopLeft + c.BottomLeft, c.TopRight + c.BottomRight, 1e-6f));
            return Scaled(c, f);
        }

        /// [`Clip`]'s half that needs no frame, for the text that is placed after
        /// the lease has ended. `rects` is empty when that is at load.
        private void ClipInk(Element element, in RectEntry rect, ReadOnlySpan<RectEntry> rects)
        {
            var outset = CanvasSprites.Outset(element.StrokeWidth, element.StrokeAlign) / _map.Scale;
            var paint = Turned(
                new Rect(
                    rect.X - outset,
                    rect.Y - outset,
                    rect.W + (outset * 2.0f),
                    rect.H + (outset * 2.0f)),
                rect);
            var paints = element.Fill != null || element.Ring != null;
            element.Hidden = paints && Outside(paint, element.Clips);
            paints &= !element.Hidden;

            // A clip that moves under a gradient, or a node that does, is a mask
            // from its first change on: a team does not export an image per frame.
            element.BakedClip = null;
            if (paints && element.GradientRow >= 0 && element.Ring == null && rect.Rotation == 0.0f)
            {
                var cutting = Cutting(new List<Rect> { paint }, element.Clips);
                if (cutting.Count == 1
                    && (element.BakedStops == null
                        || StillBaked(element, rect, ClipInTheNode(cutting[0].Box, rect))))
                {
                    element.BakedClip = cutting[0].Box;
                }
            }

            var inks = new List<Rect>();
            if (paints && element.BakedClip == null)
            {
                inks.Add(paint);
            }
            if (element.Text != null && !string.IsNullOrEmpty(element.Text.text))
            {
                AddGlyphs(element.Text, rect, inks);
            }

            Mask(element, Joined(Cutting(inks, element.Clips)), rects);
            Place(element, rect);
        }

        /// The boxes that cut any of `inks`, and how, without those that the other
        /// boxes make needless.
        private List<(ClipBox Box, Cut Cut)> Cutting(List<Rect> inks, ClipBox[] boxes)
        {
            var kept = boxes.Select(box => (Box: box, Cut: Cut.None)).ToList();
            for (var b = 0; b < kept.Count;)
            {
                var cut = Cut.None;
                foreach (var ink in inks)
                {
                    var part = ink;
                    for (var other = 0; other < kept.Count; other++)
                    {
                        part = other == b ? part : Common(part, Bounds(kept[other].Box));
                    }
                    if (part.width > 0.0f && part.height > 0.0f)
                    {
                        cut = (Cut)Math.Max((int)cut, (int)CutOf(part, kept[b].Box));
                    }
                }

                if (cut == Cut.None)
                {
                    kept.RemoveAt(b);
                    continue;
                }
                kept[b] = (kept[b].Box, cut);
                b++;
            }
            return kept;
        }

        /// The boxes that cut with straight edges as the one box they have in
        /// common, and then the others.
        private static List<(ClipBox Box, Cut Cut)> Joined(List<(ClipBox Box, Cut Cut)> cutting)
        {
            var straight = cutting.Where(mask => mask.Cut == Cut.Edge).ToList();
            if (straight.Count == 0)
            {
                return cutting;
            }

            var common = straight.Select(mask => Bounds(mask.Box)).Aggregate(Common);
            var masks = cutting.Where(mask => mask.Cut == Cut.Corner).ToList();
            masks.Insert(0, (new ClipBox
            {
                X = common.x,
                Y = common.y,
                W = Mathf.Max(common.width, 0.0f),
                H = Mathf.Max(common.height, 0.0f),
            }, Cut.Edge));
            return masks;
        }

        private static Rect Bounds(ClipBox box) => new Rect(box.X, box.Y, box.W, box.H);

        /// What two rectangles have in common. Its width or its height is negative
        /// when that is nothing.
        private static Rect Common(Rect a, Rect b)
        {
            return Rect.MinMaxRect(
                Mathf.Max(a.xMin, b.xMin),
                Mathf.Max(a.yMin, b.yMin),
                Mathf.Min(a.xMax, b.xMax),
                Mathf.Min(a.yMax, b.yMax));
        }

        /// Whether the boxes leave nothing of `ink`, with the half of the
        /// anti-aliasing band that each of the two edges draws past itself.
        private bool Outside(Rect ink, ClipBox[] boxes)
        {
            var band = CanvasSprites.Aa / _map.Scale;
            foreach (var box in boxes)
            {
                ink = Common(ink, Bounds(box));
            }
            return ink.width <= -band || ink.height <= -band;
        }

        /// The box round `ink` when it turns with the node.
        private static Rect Turned(Rect ink, in RectEntry rect)
        {
            if (rect.Rotation == 0.0f)
            {
                return ink;
            }

            var cos = Mathf.Cos(rect.Rotation);
            var sin = Mathf.Sin(rect.Rotation);
            var about = new Vector2(rect.X + rect.RotationAnchor.X, rect.Y + rect.RotationAnchor.Y);
            var from = ink.center - about;
            var centre = about + new Vector2(
                (from.x * cos) - (from.y * sin), (from.x * sin) + (from.y * cos));
            var size = new Vector2(
                (ink.width * Mathf.Abs(cos)) + (ink.height * Mathf.Abs(sin)),
                (ink.width * Mathf.Abs(sin)) + (ink.height * Mathf.Abs(cos)));
            return new Rect(centre - (size * 0.5f), size);
        }

        /// How a clip box cuts some ink, in the order of what it costs to apply.
        private enum Cut
        {
            None = 0,
            Edge = 1,
            Corner = 2,
        }

        /// How `box` cuts the ink rectangle `ink`, both in document units.
        ///
        /// **Less than the anti-aliasing band is no cut**, so a child as large as
        /// the square-cornered box that clips it takes no mask.
        private Cut CutOf(in Rect ink, in ClipBox box)
        {
            var band = CanvasSprites.Aa / _map.Scale;
            var left = Mathf.Max(ink.xMin - box.X, 0.0f);
            var top = Mathf.Max(ink.yMin - box.Y, 0.0f);
            var right = Mathf.Max(box.X + box.W - ink.xMax, 0.0f);
            var bottom = Mathf.Max(box.Y + box.H - ink.yMax, 0.0f);

            var outside = left >= box.W || right >= box.W || top >= box.H || bottom >= box.H;
            if (!outside
                && (PastCorner(left, top, box.Corners.TopLeft, band)
                    || PastCorner(right, top, box.Corners.TopRight, band)
                    || PastCorner(right, bottom, box.Corners.BottomRight, band)
                    || PastCorner(left, bottom, box.Corners.BottomLeft, band)))
            {
                return Cut.Corner;
            }

            return outside
                || ink.xMin < box.X - band || ink.xMax > box.X + box.W + band
                || ink.yMin < box.Y - band || ink.yMax > box.Y + box.H + band
                ? Cut.Edge
                : Cut.None;
        }

        /// Whether the point `x` and `y` inside a box's corner is outside its
        /// rounding by more than `band`.
        private static bool PastCorner(float x, float y, float radius, float band)
        {
            return x < radius && y < radius
                && new Vector2(radius - x, radius - y).magnitude > radius + band;
        }

        /// The box of each glyph of a line of text, in document units.
        ///
        /// Per glyph and not the text's bounds, because a line that starts under a
        /// rounded corner has its first letter below it.
        private void AddGlyphs(TMP_Text text, in RectEntry rect, List<Rect> inks)
        {
            var bounds = text.rectTransform.rect;
            for (var c = 0; c < text.textInfo.characterCount; c++)
            {
                var glyph = text.textInfo.characterInfo[c];
                if (!glyph.isVisible)
                {
                    continue;
                }

                // The glyph's own box. `bottomLeft` and `topRight` are the drawn
                // quad's, which the distance field's padding makes larger.
                var metrics = glyph.textElement.glyph.metrics;
                var left = glyph.origin + (metrics.horizontalBearingX * glyph.scale);
                var top = glyph.baseLine + (metrics.horizontalBearingY * glyph.scale);
                inks.Add(Turned(
                    new Rect(
                        rect.X + ((left - bounds.xMin) / _map.Scale),
                        rect.Y + ((bounds.yMax - top) / _map.Scale),
                        metrics.width * glyph.scale / _map.Scale,
                        metrics.height * glyph.scale / _map.Scale),
                    rect));
            }
        }

        /// Puts the element under `masks`, in the place it has in the drawing
        /// order.
        ///
        /// Elements that follow one another under the same masks and clip region
        /// share one set of objects, as children of one container do in a hierarchy
        /// a team builds. The set is moved and not made again while every element
        /// under it takes the same new region and each box cuts the same way.
        /// Siblings that parted do not share again.
        private void Mask(
            Element element,
            List<(ClipBox Box, Cut Cut)> masks,
            ReadOnlySpan<RectEntry> rects)
        {
            var under = element.Under;
            if (masks.SequenceEqual(under != null ? under.Masks : NoMasks))
            {
                return;
            }

            if (under != null && under.Masks.Select(mask => mask.Cut).SequenceEqual(
                    masks.Select(mask => mask.Cut)))
            {
                // Each other user has to take the same region later in this same
                // commit. One that has it already may need other masks.
                var together = true;
                foreach (var user in under.Users)
                {
                    together &= user == element
                        || (user.Index < rects.Length
                            && rects[user.Index].Clip == rects[element.Index].Clip
                            && !user.Clips.SequenceEqual(element.Clips));
                }
                if (together)
                {
                    Shape(under, masks);
                    return;
                }
            }

            Leave(element);
            if (masks.Count == 0)
            {
                return;
            }

            var before = element.Index > 0 ? _elements[element.Index - 1] : null;
            if (before?.Under != null
                && before.Under.Users[before.Under.Users.Count - 1] == before
                && before.Under.Masks.SequenceEqual(masks)
                && before.Clips.SequenceEqual(element.Clips))
            {
                Enter(element, before.Under);
            }
            else
            {
                Enter(element, NewMasks(masks, element.Rect.GetSiblingIndex()));
            }
        }

        private static void Enter(Element element, MaskObjects under)
        {
            element.Under = under;
            under.Users.Add(element);
            element.Rect.SetParent(under.Objects[under.Objects.Count - 1], false);
        }

        /// Takes the element out of its mask objects. When it is not the first
        /// under them, the elements drawn after it get their own.
        private void Leave(Element element)
        {
            var under = element.Under;
            if (under == null)
            {
                return;
            }

            var outermost = under.Objects[0];
            var at = under.Users.IndexOf(element);
            var after = under.Users.GetRange(at + 1, under.Users.Count - at - 1);
            element.Under = null;
            element.Rect.SetParent(_root, false);
            element.Rect.SetSiblingIndex(outermost.GetSiblingIndex() + (at > 0 ? 1 : 0));
            under.Users.RemoveAt(at);
            if (at > 0 && after.Count > 0)
            {
                under.Users.RemoveRange(at, after.Count);
                var own = NewMasks(under.Masks, element.Rect.GetSiblingIndex() + 1);
                foreach (var user in after)
                {
                    Enter(user, own);
                }
            }
            if (under.Users.Count == 0)
            {
                UnityEngine.Object.Destroy(outermost.gameObject);
            }
        }

        /// One object per mask, outermost first, at `order` under the root.
        private MaskObjects NewMasks(List<(ClipBox Box, Cut Cut)> masks, int order)
        {
            var under = new MaskObjects();
            var parent = _root;
            foreach (var (_, cut) in masks)
            {
                var host = new GameObject("clip", typeof(RectTransform));
                var transform = (RectTransform)host.transform;
                transform.SetParent(parent, false);
                transform.anchorMin = Centre;
                transform.anchorMax = Centre;
                if (cut == Cut.Corner)
                {
                    var shape = host.AddComponent<Image>();
                    shape.type = Image.Type.Sliced;
                    shape.raycastTarget = false;
                    host.AddComponent<Mask>().showMaskGraphic = false;
                }
                else
                {
                    host.AddComponent<RectMask2D>();
                }
                under.Objects.Add(transform);
                parent = transform;
            }
            under.Objects[0].SetSiblingIndex(order);
            Shape(under, masks);
            return under;
        }

        /// Gives mask objects the boxes they apply.
        private void Shape(MaskObjects under, List<(ClipBox Box, Cut Cut)> masks)
        {
            under.Masks = masks;
            under.Origin = Vector2.zero;
            for (var m = 0; m < masks.Count; m++)
            {
                var box = masks[m].Box;
                var transform = under.Objects[m];
                var centre = _map.Of(box.X + (box.W * 0.5f), box.Y + (box.H * 0.5f));
                transform.sizeDelta = new Vector2(box.W, box.H) * _map.Scale;
                transform.anchoredPosition = centre - under.Origin;
                under.Origin = centre;
                if (masks[m].Cut == Cut.Corner)
                {
                    transform.sizeDelta += Vector2.one * (CanvasSprites.Aa * 2.0f);
                    transform.GetComponent<Image>().sprite = _sprites.Fill(
                        Scaled(box.Corners, _map.Scale), 0.0f, StrokeAlign.Inside);
                }
            }
        }

        private static CornerRadii Scaled(in CornerRadii corners, float by)
        {
            return new CornerRadii
            {
                TopLeft = corners.TopLeft * by,
                TopRight = corners.TopRight * by,
                BottomRight = corners.BottomRight * by,
                BottomLeft = corners.BottomLeft * by,
            };
        }

        /// Boundary B's colour as `Image.color`, with the rect's own opacity
        /// folded in.
        ///
        /// **`Color` here is `UnityEngine.Color` and the argument is boundary
        /// B's**, and the two are different types with the same name — which is
        /// why this conversion is a named method rather than four field reads at
        /// each call site.
        private static UnityEngine.Color Tinted(BoundaryB.Color colour, float opacity)
        {
            return new UnityEngine.Color(colour.R, colour.G, colour.B, colour.A * opacity);
        }

        /// Rule 3's "re-bake only when the stops differ from the cached ones", or
        /// when the bake no longer holds the clip that `ClipInk` chose for it.
        ///
        /// An animated gradient re-bakes, as a real Canvas would have to; no
        /// showcase scene animates one, so on these scenes this is a comparison
        /// that answers "no" and returns.
        private void RebakeGradientIfChanged(Element element, in RectEntry rect, in DsFrame frame)
        {
            var gradient = FrameRows.Of<Gradient>(frame.Gradients)[element.GradientRow];
            var stops = FrameRows.Of<GradientStop>(frame.GradientStops);
            var count = Mathf.Min((int)gradient.Stops.Count, MaxStops);
            var clip = element.BakedClip is ClipBox cutting
                ? ClipInTheNode(cutting, rect)
                : (ClipBox?)null;
            var node = new Vector2(rect.W, rect.H) * _map.Scale;
            if (Unchanged(element, gradient, stops, count) && StillBaked(element, rect, clip))
            {
                return;
            }

            var pad = CanvasSprites.Pad(element.StrokeWidth, element.StrokeAlign);
            _sprites.ReleaseGradient(element.Fill.sprite);
            element.Fill.sprite = _sprites.BakeGradient(
                gradient,
                stops,
                element.Corners,
                node.x,
                node.y,
                pad,
                clip,
                out var window);

            // The `Image` is the part of the padded box that the texture holds.
            var size = node + (Vector2.one * (pad * 2.0f));
            var image = element.Fill.rectTransform;
            image.offsetMin = new Vector2(window.xMin - pad, size.y - window.yMax - pad);
            image.offsetMax = new Vector2(window.xMax - size.x + pad, pad - window.yMin);

            element.BakedWindowClip = clip;
            element.BakedNode = node;
            element.BakedKind = gradient.Kind;
            element.BakedStops = new GradientStop[count];
            for (var s = 0; s < count; s++)
            {
                element.BakedStops[s] = stops[(int)gradient.Stops.Offset + s];
            }
        }

        /// `box` relative to the node's top-left corner, in canvas units.
        private ClipBox ClipInTheNode(in ClipBox box, in RectEntry rect)
        {
            return new ClipBox
            {
                X = (box.X - rect.X) * _map.Scale,
                Y = (box.Y - rect.Y) * _map.Scale,
                W = box.W * _map.Scale,
                H = box.H * _map.Scale,
                Corners = Scaled(box.Corners, _map.Scale),
            };
        }

        /// Whether the current bake holds `clip`, or no clip when it is null, and
        /// for a clipped one also the node's size.
        ///
        /// Within a hundredth of a canvas unit: a node that moves with its clip
        /// box has the same difference of positions only up to rounding.
        private bool StillBaked(Element element, in RectEntry rect, ClipBox? clip)
        {
            if (!(clip is ClipBox now) || !(element.BakedWindowClip is ClipBox was))
            {
                return clip == null && element.BakedWindowClip == null;
            }

            var node = new Vector2(rect.W, rect.H) * _map.Scale;
            return Near(now.X, was.X) && Near(now.Y, was.Y) && Near(now.W, was.W)
                && Near(now.H, was.H)
                && Near(node.x, element.BakedNode.x) && Near(node.y, element.BakedNode.y)
                && Near(now.Corners.TopLeft, was.Corners.TopLeft)
                && Near(now.Corners.TopRight, was.Corners.TopRight)
                && Near(now.Corners.BottomRight, was.Corners.BottomRight)
                && Near(now.Corners.BottomLeft, was.Corners.BottomLeft);
        }

        private static bool Near(float a, float b) => Mathf.Abs(a - b) < 0.01f;

        /// Whether the element's baked gradient is still the one this row asks
        /// for.
        ///
        /// **The kind and every stop, not the stop count.** Two ramps of the
        /// same length are the same length however far apart their colours are,
        /// and a signal that moved one stop's colour is exactly what an animated
        /// gradient is.
        private static bool Unchanged(
            Element element,
            in Gradient gradient,
            ReadOnlySpan<GradientStop> stops,
            int count)
        {
            if (element.BakedStops == null
                || element.BakedStops.Length != count
                || element.BakedKind != gradient.Kind)
            {
                return false;
            }

            for (var s = 0; s < count; s++)
            {
                var was = element.BakedStops[s];
                var now = stops[(int)gradient.Stops.Offset + s];
                if (was.Offset != now.Offset
                    || was.Color.R != now.Color.R
                    || was.Color.G != now.Color.G
                    || was.Color.B != now.Color.B
                    || was.Color.A != now.Color.A)
                {
                    return false;
                }
            }

            return true;
        }

        /// What the Canvas shades, as one line of the judged run's log.
        ///
        /// **The area is summed over the triangles each `CanvasRenderer` holds**
        /// and not over the `RectTransform`s, so an empty middle that uGUI leaves
        /// out is left out here, and one that it draws is counted. A picture
        /// cannot show the difference, because the texels are transparent. The
        /// rects' anti-aliasing margins are counted, also outside the screen, and
        /// a pixel that two graphics cover is counted twice. What a `RectMask2D`
        /// hides of a graphic it does not cull is counted, because its pixels are
        /// shaded to nothing. A graphic with a `Mask` is counted twice as well:
        /// uGUI draws it once to write the stencil and once to clear it.
        ///
        /// `compared` is how many strings [`JudgeText`] read just before.
        public string Census(int compared)
        {
            var images = 0;
            var strokes = 0;
            var filled = 0;
            var area = 0.0;
            foreach (var graphic in _root.GetComponentsInChildren<Graphic>())
            {
                if (!graphic.IsActive() || graphic.canvasRenderer.cull)
                {
                    continue;
                }

                if (graphic is Image image)
                {
                    images++;
                    if (image.name == StrokeName)
                    {
                        strokes++;
                        filled += image.fillCenter ? 1 : 0;
                    }
                }

                area += MeshArea(graphic.canvasRenderer.GetMesh())
                    * (graphic.GetComponent<Mask>() != null ? 2.0 : 1.0);
            }

            return $"{images} image(s), {strokes} stroke(s) with {filled} filled middle(s), "
                + $"{_root.GetComponentsInChildren<Mask>().Length} mask(s), "
                + $"{_root.GetComponentsInChildren<RectMask2D>().Length} rect mask(s), "
                + $"{_sprites.GradientBakes} gradient bake(s), {Math.Round(area)} px shaded, "
                + $"{_stringChanges} string change(s), {compared} string(s) compared";
        }

        private static double MeshArea(Mesh mesh)
        {
            var area = 0.0;
            if (mesh == null)
            {
                return area;
            }

            var points = mesh.vertices;
            var corners = mesh.triangles;
            for (var t = 0; t < corners.Length; t += 3)
            {
                var a = points[corners[t]];
                area += Vector3.Cross(points[corners[t + 1]] - a, points[corners[t + 2]] - a)
                    .magnitude * 0.5;
            }
            return area;
        }

        /// The name of a stroke's `Image`, which [`Census`] counts by.
        private const string StrokeName = "stroke";

        /// Destroys the hierarchy, and **no sprite and no texture**.
        ///
        /// Every sprite an element points at belongs to `CanvasSprites`: a shape
        /// sprite is shared by every rect of that shape, so destroying the ones
        /// an element holds would destroy each shared sprite once per rect and
        /// again when that object is disposed. The one unshared sprite, a
        /// gradient bake, is released through `CanvasSprites.ReleaseGradient`
        /// when it is re-baked and destroyed by that object otherwise.
        public void Dispose()
        {
            foreach (var element in _elements)
            {
                if (element.Rect != null)
                {
                    UnityEngine.Object.Destroy(
                        (element.Under != null ? element.Under.Objects[0] : element.Rect).gameObject);
                }
            }
            _elements.Clear();
            _count = 0;
        }

        private static readonly Vector2 Centre = new Vector2(0.5f, 0.5f);

        /// The bound the shader library clamps to.
        ///
        /// **The package's own constant, not a literal.**
        /// `sdf_hlsl_is_generated.rs` already holds `PaintHeap.MaxGradientStops`
        /// against `MAX_GRADIENT_STOPS` in the generated `Sdf.hlsl` — the
        /// library `SpriteBake.shader` includes — so reading it here puts this
        /// file inside that gate instead of beside it.
        private const int MaxStops = PaintHeap.MaxGradientStops;

        private static readonly List<(ClipBox Box, Cut Cut)> NoMasks =
            new List<(ClipBox Box, Cut Cut)>();

        /// Mask objects, one inside the other, and the elements under them in
        /// drawing order.
        private sealed class MaskObjects
        {
            internal List<(ClipBox Box, Cut Cut)> Masks;
            internal readonly List<RectTransform> Objects = new List<RectTransform>();
            internal readonly List<Element> Users = new List<Element>();

            /// The canvas position of the innermost object's centre, which the
            /// elements are placed from.
            internal Vector2 Origin;
        }

        /// One rect's uGUI objects and the bake state they cache.
        private sealed class Element
        {
            internal int Index;
            internal RectTransform Rect;
            internal Image Fill;
            internal Image Ring;
            internal TMP_Text Text;
            internal ulong GlyphHash;
            internal int TextRun;
            internal GlyphRun TextRow;
            internal bool TextUnclipped;
            internal RectEntry TextRect;
            internal bool Isolated;
            internal float StrokeWidth;
            internal StrokeAlign StrokeAlign;
            internal CornerRadii Corners;

            /// The boxes of the rect's clip region, in document units.
            internal ClipBox[] Clips = Array.Empty<ClipBox>();

            /// The mask objects the element is under, or null.
            internal MaskObjects Under;

            /// Whether the clip leaves nothing of the fill and the stroke.
            internal bool Hidden;

            /// The box the gradient is baked with, in document units, and the one
            /// the current bake holds, relative to the node.
            internal ClipBox? BakedClip;
            internal ClipBox? BakedWindowClip;

            /// The node's size at the current bake, in canvas units. A bake that a
            /// clip box cuts cannot follow the node's size by being stretched.
            internal Vector2 BakedNode;

            /// Whether `Fill` holds the stroke as well, and the two colours in it.
            internal bool OneImage;
            internal UnityEngine.Color? BakedFill;
            internal UnityEngine.Color BakedStroke;

            /// The gradient row this element's fill is baked from, or -1.
            internal int GradientRow = -1;

            /// The stops the current bake was made from, so an animated gradient
            /// re-bakes and a static one does not.
            internal GradientStop[] BakedStops;

            internal GradientKind BakedKind;
        }
    }
}
