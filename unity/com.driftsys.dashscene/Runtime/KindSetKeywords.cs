// The shader keywords one paint kind set enables, kept where a gate can execute
// the mapping, and the keywords of the overlay programs that draw one kind each,
// with the program each selects.
//
// `HeapUpload.cs`'s argument, applied again. `BrgPainter` sets the `DS_HAS_*`
// keywords from `ds_runtime_kind_set`, and the clip keywords from the clip state
// of a run, and a mapping that named the wrong keyword compiles the clip code out
// of a run that a clip box cuts — a wrong picture with no diagnostic, because
// `Material.EnableKeyword` on a keyword the shader does not declare selects
// nothing and reports nothing. Left inside `Runtime/Engine/` the mapping would
// be compiled by no CI job and executed by nothing: `unity/ffi-check` compiles
// `Runtime/**` and excludes `Runtime/Engine/**`, whose every file references
// `UnityEngine`, and `unity/render-gate` needs a Unity editor.
//
// Here, `unity/ffi-check` runs it on every pull request, and
// `unity/package-gate`'s `kind_set_keywords.rs` holds these spellings against
// the arms `Runtime/Shaders/DashsceneInstance.hlsl` guards with them.

using System;
using System.Collections.Generic;

namespace Driftsys.Dashscene
{
    /// The `DS_HAS_*` keywords a document's paint kind set enables, the
    /// `DS_ONLY_*` keywords of the programs for one kind, and the keyword of the
    /// code for one clip box.
    ///
    /// The set itself is `ds_runtime_kind_set`'s word: bit 0 set when the
    /// document clips, bit 1 when it strokes. It is a census of the tables the
    /// last commit produced, so a painter reads it on every drawn frame rather
    /// than once per load.
    public static class KindSetKeywords
    {
        /// Bit 0 — the document names at least one clip box.
        ///
        /// Undefined, the shading's `DsClipCoverage` returns the unclipped
        /// answer as a literal and its loop, its box loads and its distances
        /// are compiled out.
        ///
        /// **The document's bit sets it on a lit painter's class material
        /// alone.** On the ordered path it follows the material's
        /// [`OrderedClip`], and `DrawRouting.ClipStateOf` decides for each
        /// instance which it needs (story #1504).
        public const string Clips = "DS_HAS_CLIPS";

        /// The keyword for instances with exactly one clip box (story #1504).
        ///
        /// In a program for one kind of paint and in the glyph program, the
        /// vertex stage reads the box and passes it to the fragment stage. The
        /// general program compiles the clip loop for it, and its vertex stage
        /// reads no clip box. No material has that program with this keyword.
        ///
        /// **It excludes [`Clips`]**: `UnlitOverlay.shader` and `Text.shader`
        /// declare the two as one group. It has an effect on the ordered path
        /// alone, and the lit shaders do not declare it. No bit of the kind set
        /// names it.
        public const string OneClipBox = "DS_ONE_CLIP_BOX";

        /// Bit 1 — the document's paint table interned at least one stroke.
        ///
        /// Undefined, the stroke arm and the table read behind it are compiled
        /// out, except in the [`OnlyStroke`] program, which keeps both.
        /// **Declared by the three node shaders and not by the text
        /// one**: the text arm shades a glyph run and returns before that
        /// branch, so the keyword would remove no code there and R-E6's
        /// `KeepAll` would still compile both halves of it.
        public const string Strokes = "DS_HAS_STROKES";

        /// The `UnlitOverlay.shader` program that draws solid fills and nothing
        /// else (story #1504).
        ///
        /// **This and the six below exclude each other**: the shader declares
        /// them as one group, and with none it compiles the program that draws
        /// every kind. They have an effect on the ordered path alone. No bit of
        /// the kind set names one, so `KeywordsFor` returns none.
        /// [`ProgramKeyword`] maps a run's program to one, and `BrgPainter`
        /// enables it on the material of that program when it makes it.
        public const string OnlySolid = "DS_ONLY_SOLID";

        /// The program that draws solid fills whose four corner radii are 0, and
        /// nothing else.
        public const string OnlySquare = "DS_ONLY_SQUARE";

        /// The program that draws linear gradient fills and nothing else.
        public const string OnlyLinear = "DS_ONLY_LINEAR";

        /// The program that draws radial gradient fills and nothing else.
        public const string OnlyRadial = "DS_ONLY_RADIAL";

        /// The program that draws angular gradient fills and nothing else.
        public const string OnlyAngular = "DS_ONLY_ANGULAR";

        /// The program that draws diamond gradient fills and nothing else.
        public const string OnlyDiamond = "DS_ONLY_DIAMOND";

        /// The program that draws strokes and nothing else. It has the stroke
        /// arm whether or not `DS_HAS_STROKES` is set.
        public const string OnlyStroke = "DS_ONLY_STROKE";

        /// [`Clips`]' bit in the kind set.
        private const uint ClipsBit = 0x1u;

        /// [`Strokes`]' bit in the kind set.
        private const uint StrokesBit = 0x2u;

        /// The bits this build knows.
        ///
        /// **A mask rather than an equality**, which `dashscene.h` asks for by
        /// name: bits above these two are reserved and read as zero today, so
        /// a painter comparing the whole word against a literal would stop
        /// recognising its own set the first time the library sets a third.
        public const uint Known = 0x3u;

        /// The keywords `bits` names, in bit order.
        ///
        /// Empty for a document that neither clips nor strokes, and that is the
        /// fast path rather than a fallback: the general shading is the variant
        /// with every keyword undefined, so an empty set is the one that
        /// removes the most code.
        ///
        /// **In bit order, and that is a property rather than an accident.**
        /// `unity/ffi-check` compares the sequence, so a mapping that returned
        /// the same two names the other way round fails there rather than
        /// leaving two callers to disagree about which is which.
        ///
        /// **`KeywordsFor(Known)` is the whole set**, which is what the
        /// painter's readbacks walk. `BrgPainter.ApplyKindSet` walks the part of
        /// it that [`DocumentBits`] names, to decide what to turn off. No
        /// `DS_ONLY_*` keyword is in it, so a material keeps its program. A second
        /// list of every keyword would be a second place for one to be
        /// forgotten.
        ///
        /// Allocates one array per call, and the caller calls it only on a
        /// frame whose bits moved — a document interning its first stroke, or
        /// a replacement. R-T4 bounds what a steady frame spends, and a steady
        /// frame does not reach here.
        public static string[] KeywordsFor(uint bits)
        {
            var masked = bits & Known;
            var count = 0;
            foreach (var pair in ByBit)
            {
                if ((masked & pair.Key) != 0u)
                {
                    count++;
                }
            }

            if (count == 0)
            {
                return Array.Empty<string>();
            }

            var keywords = new string[count];
            var at = 0;
            foreach (var pair in ByBit)
            {
                if ((masked & pair.Key) != 0u)
                {
                    keywords[at++] = pair.Value;
                }
            }

            return keywords;
        }

        /// The bits whose keywords the document's kind set decides on a class
        /// material of `program` on `path`. `BrgPainter.ApplyKindSet` writes
        /// these keywords and no others.
        ///
        /// **Both on the BatchRendererGroup path.** On the ordered path
        /// [`Clips`] belongs to the material's clip state, and [`Strokes`] is on
        /// the general program alone: a program for one kind has the arm of that
        /// kind whether or not the keyword is set, and `just unity-editor`
        /// compiles none of them with it.
        internal static uint DocumentBits(DrawPath path, OrderedProgram program)
        {
            if (path == DrawPath.Brg)
            {
                return Known;
            }
            return program == OrderedProgram.General ? StrokesBit : 0u;
        }

        /// Every keyword that a material has on when the document's kind set is
        /// `bits`, but the one that selects its program: those of
        /// [`DocumentBits`], and on the ordered path the one of `clip`.
        internal static string[] KeywordsFor(
            uint bits, DrawPath path, OrderedProgram program, OrderedClip clip)
        {
            var own = bits & DocumentBits(path, program);
            if (path == DrawPath.Ordered && clip == OrderedClip.Loop)
            {
                own |= ClipsBit;
            }
            var keywords = KeywordsFor(own);
            if (path == DrawPath.Ordered && clip == OrderedClip.OneBox)
            {
                Array.Resize(ref keywords, keywords.Length + 1);
                keywords[keywords.Length - 1] = OneClipBox;
            }
            return keywords;
        }

        /// The clip state that is right for every instance of a document whose
        /// kind set is `bits`.
        internal static OrderedClip ClipStateOf(uint bits)
        {
            return (bits & ClipsBit) != 0u ? OrderedClip.Loop : OrderedClip.None;
        }

        /// The `DS_ONLY_*` keyword that selects `program`, or null for the
        /// general one, which is the program with none of them.
        internal static string ProgramKeyword(OrderedProgram program)
        {
            switch (program)
            {
                case OrderedProgram.General:
                    return null;
                case OrderedProgram.Solid:
                    return OnlySolid;
                case OrderedProgram.Square:
                    return OnlySquare;
                case OrderedProgram.Linear:
                    return OnlyLinear;
                case OrderedProgram.Radial:
                    return OnlyRadial;
                case OrderedProgram.Angular:
                    return OnlyAngular;
                case OrderedProgram.Diamond:
                    return OnlyDiamond;
                case OrderedProgram.Stroke:
                    return OnlyStroke;
                default:
                    throw new ArgumentOutOfRangeException(
                        nameof(program), program, "a program with no keyword");
            }
        }

        /// The keyword that selects the clip code of `clip` on the ordered path,
        /// or null for no clip code, which is the program with neither.
        internal static string ClipKeyword(OrderedClip clip)
        {
            switch (clip)
            {
                case OrderedClip.None:
                    return null;
                case OrderedClip.OneBox:
                    return OneClipBox;
                case OrderedClip.Loop:
                    return Clips;
                default:
                    throw new ArgumentOutOfRangeException(
                        nameof(clip), clip, "a clip state with no keyword");
            }
        }

        /// One row per bit, in bit order.
        ///
        /// **A table rather than a chain of `if`s**, which is
        /// `PackDiagnostics.Describe`'s arrangement over its own flag set and
        /// the reason it reads that way: a third bit is one row here, and the
        /// order the rows are declared in IS the order `KeywordsFor` returns.
        /// Two hand-written chains — one to count, one to fill — would be two
        /// places for a later bit to be added to one of them.
        ///
        /// [`Known`] is the union of these keys and is asserted against them by
        /// [`KeywordsFor`]'s own callers through `unity/ffi-check`, which drives
        /// `KeywordsFor(Known)` as the whole set.
        private static readonly KeyValuePair<uint, string>[] ByBit =
        {
            new KeyValuePair<uint, string>(ClipsBit, Clips),
            new KeyValuePair<uint, string>(StrokesBit, Strokes),
        };
    }
}
