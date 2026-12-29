// R-E10's second check, and the only gate in this repository that compiles the
// engine-referencing half of the package.
//
// **Not part of the package.** This file is copied into a throwaway Unity
// project by `just unity-editor` and lives outside
// `unity/com.driftsys.dashscene/`, so it is not shipped and
// `unity/package-compat`'s glob never sees it.
//
// **Why an editor at all.** `unity/package-compat` compiles `Runtime/` against
// `netstandard.dll` 2.1.0 with no Unity reference assemblies, so it cannot
// compile a type that references `UnityEngine` — issue #1286. This is the other
// half: a real editor, with real reference assemblies, compiling the package
// under the API compatibility level R-E10 is actually about. It needs an editor
// install, which
// `docs/decisions/the-native-library-ships-inside-the-unity-package.md` D4
// records that no CI runner here can host — so this runs on a developer's
// machine and CI runs the other half.
//
// Each question below is numbered where it starts. **Where a question examines
// a SET, it carries an assertion that fails when that set turned out to be
// empty** — a shader list, a variant count, the shipped plugins. The two that
// read a single value instead, the compiled assembly and the API compatibility
// level, cannot be vacuous in that way and carry no such assertion.
//
// **Question 5 is in neither class**, and its anti-vacuity device is a positive
// control: it asks what this runtime does with a `[DllImport]` naming a symbol
// no library exports, and a library that failed to load would raise for that
// reason instead. The exported call beside it is what makes the answer a
// statement about the symbol. It SKIPS, loudly and in the summary line, where
// D3 ships no library this editor could load.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEditor.Build;
using UnityEngine;

/// <summary>Compiles the package in an editor and reports what failed.</summary>
public static class DashsceneEditorCompat
{
    private const string RuntimeAssembly = "Driftsys.Dashscene.Runtime.dll";
    private const string PackageName = "com.driftsys.dashscene";

    /// The keyword the two blended classes' ordered draws select (story
    /// #1448). Question 3 compiles it for every shader that declares it.
    private const string ProceduralKeyword = "DASHSCENE_PROCEDURAL";

    /// The shader files that must declare `ProceduralKeyword`, by file name:
    /// the two blended classes, which draw on the ordered path.
    ///
    /// **Compared, not only counted.** The declaration is detected from each
    /// shader's own `#pragma` lines, and a detection that matched nothing would
    /// otherwise compile no procedural variant and report success.
    private static readonly string[] ProceduralShaders = { "Text.shader", "UnlitOverlay.shader" };

    /// The keyword sets that must each yield compiled bytes for every shader
    /// declaring `ProceduralKeyword`, spelled as the compile loop joins them:
    /// the keyword alone, and with `DOTS_INSTANCING_ON`, which Unity also
    /// builds for a player because both pragmas are declared.
    ///
    /// **Stated apart from the list the loop compiles**, so a set deleted
    /// from that list is a set this one still requires, and the gate fails.
    private static readonly string[] RequiredProceduralSets =
    {
        "DASHSCENE_PROCEDURAL",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL",
    };

    /// The same for the overlay's programs for one kind of paint (story #1504),
    /// which `UnlitOverlay.shader` alone declares, without clip code and with the
    /// code for one clip box, and for its general program under the one-box
    /// keyword. No material draws with that last one, but a host that warms up
    /// every variant builds it.
    ///
    /// `CheckGlesText` compiles them for GLES3x only. A program that compiles
    /// there can still fail for Metal. `CompileVariant` returns no data for a
    /// Vulkan fragment stage, so an error in that stage alone shows in neither.
    private static readonly string[] RequiredOnlySets =
    {
        "DASHSCENE_PROCEDURAL + DS_ONLY_SOLID",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_SOLID",
        "DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE",
        "DASHSCENE_PROCEDURAL + DS_ONLY_LINEAR",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_LINEAR",
        "DASHSCENE_PROCEDURAL + DS_ONLY_RADIAL",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_RADIAL",
        "DASHSCENE_PROCEDURAL + DS_ONLY_ANGULAR",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_ANGULAR",
        "DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND",
        "DASHSCENE_PROCEDURAL + DS_ONLY_STROKE",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_STROKE",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SOLID",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SOLID",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SQUARE",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SQUARE",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_LINEAR",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_LINEAR",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_RADIAL",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_RADIAL",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_ANGULAR",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_ANGULAR",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_DIAMOND",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_DIAMOND",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_STROKE",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_STROKE",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX",
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_HAS_STROKES",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_HAS_STROKES",
    };

    /// The same for the glyph's program for one clip box.
    private static readonly string[] RequiredGlyphSets =
    {
        "DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX",
        "DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX",
    };

    /// What the per-document kind keywords start with, `DS_HAS_CLIPS` and
    /// `DS_HAS_STROKES`. The GLES text of a program that draws every kind is read
    /// under every combination of the ones a shader declares.
    private const string KindKeywordPrefix = "DS_HAS_";

    /// What the keywords of the overlay programs that draw one kind of paint
    /// start with (story #1504). They exclude each other, so they are never
    /// combined.
    private const string OnlyKeywordPrefix = "DS_ONLY_";

    /// The keyword of the ordered programs for exactly one clip box, which the
    /// vertex stage reads (story #1504). It excludes `DS_HAS_CLIPS`, so it does
    /// not start with `KindKeywordPrefix`. In the overlay's general program it
    /// selects the clip loop, `LoopsForOneBox`.
    private const string OneClipKeyword = "DS_ONE_CLIP_BOX";

    /// How many keyword sets the GLES text of each blended shader is read
    /// under on the ordered path: the general program under two to the power of
    /// the `DS_HAS_*` keywords, and under the one-box keyword with and without
    /// `DS_HAS_STROKES`; and each `DS_ONLY_*` program, and the one of a glyph, in
    /// the three clip states. `BrgPainter` draws with all of them but the general
    /// program under the one-box keyword.
    ///
    /// **Stated, not only derived.** The keywords come from each shader's own
    /// `#pragma` lines, and a detection that matched none would read one set
    /// and report success.
    private static readonly (string Shader, int Sets)[] GlesTextSets =
    {
        ("Text.shader", 3),
        ("UnlitOverlay.shader", 27),
    };

    /// The same for the BatchRendererGroup path, which every shader has. A
    /// `DS_ONLY_*` keyword has no effect there, so none is in these sets.
    private static readonly (string Shader, int Sets)[] DotsTextSets =
    {
        ("LitCutout.shader", 4),
        ("LitOpaque.shader", 4),
        ("Text.shader", 2),
        ("UnlitOverlay.shader", 4),
    };

    /// The keyword of the BatchRendererGroup path.
    private const string DotsKeyword = "DOTS_INSTANCING_ON";

    /// The most paint, stroke and glyph rows one path of a stage loads, by the
    /// program `ProgramOf` names: the one of a solid, and the two of a gradient,
    /// a stroke or a glyph. It holds for a pixel on the BatchRendererGroup path
    /// and for a vertex on the ordered path.
    private static readonly (string Program, int Rows)[] RowsPerPath =
    {
        ("DS_ONLY_SOLID", 1),
        ("DS_ONLY_SQUARE", 1),
        ("DS_ONLY_LINEAR", 2),
        ("DS_ONLY_RADIAL", 2),
        ("DS_ONLY_ANGULAR", 2),
        ("DS_ONLY_DIAMOND", 2),
        ("DS_ONLY_STROKE", 2),
        ("glyph", 2),
        ("general", 2),
    };

    /// Exactly the textures the fragment stage of each program for one kind
    /// samples.
    private static readonly (string Program, string[] Textures)[] ProgramTextures =
    {
        ("DS_ONLY_SOLID", new string[0]),
        ("DS_ONLY_SQUARE", new string[0]),
        ("DS_ONLY_LINEAR", new[] { "_DsGradientStrip" }),
        ("DS_ONLY_RADIAL", new[] { "_DsGradientStrip" }),
        ("DS_ONLY_ANGULAR", new[] { "_DsGradientStrip" }),
        ("DS_ONLY_DIAMOND", new[] { "_DsGradientStrip" }),
        ("DS_ONLY_STROKE", new string[0]),
        ("glyph", new[] { "_DsAtlas" }),
    };

    /// The tables of other kinds, which a program for one kind may read in
    /// neither stage. Sorted, as `StorageBuffers` sorts. A solid and a gradient
    /// read the same table, `_DsPaints`.
    private static readonly (string Program, string[] Buffers)[] ForeignBuffers =
    {
        ("DS_ONLY_SOLID", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_SQUARE", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_LINEAR", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_RADIAL", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_ANGULAR", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_DIAMOND", new[] { "_DsGlyphs", "_DsStrokes" }),
        ("DS_ONLY_STROKE", new[] { "_DsGlyphs", "_DsPaints" }),
        ("glyph", new[] { "_DsPaints", "_DsStrokes" }),
    };

    /// The most storage buffers the ordered path's vertex stage may declare: the
    /// minimum Vulkan guarantees for `maxPerStageDescriptorStorageBuffers`.
    private const int MostVertexBuffers = 4;

    /// The most interpolant locations a program of the ordered path may use, and
    /// the most one for a single clip box may.
    private const int MostLocations = 6;
    private const int MostOneClipLocations = 9;

    /// GLES text in the form Unity writes it, in which `MostRowLoads` counts
    /// four rows: one before the first `if`, one in it, and two in one statement
    /// of the block inside it. The first statement names two components of one
    /// row. The last block follows the first `if`, so its row is not added,
    /// although a path through both blocks loads five. The stroke and glyph rows
    /// have a swizzled index, as Unity writes them.
    private static readonly string[] RowSample =
    {
        "#ifdef FRAGMENT",
        "void main()",
        "{",
        "    u_xlat0.xy = vec2(uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 0]), "
            + "uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 1]));",
        "    if(u_xlatb1.x){",
        "        u_xlat1.x = uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 0]);",
        "        if(u_xlatb1.y){",
        "            u_xlat2.xy = vec2(uintBitsToFloat(_DsGlyphs_buf[u_xlati2.x].value[(0 >> 2) + 0]), "
            + "uintBitsToFloat(_DsGlyphs_buf[u_xlati2.y].value[(0 >> 2) + 0]));",
        "        }",
        "    } else {",
        "        u_xlat1.x = uintBitsToFloat(_DsPaints_buf[u_xlati3].value[(0 >> 2) + 0]);",
        "    }",
        "    if(u_xlatb1.z){",
        "        u_xlat3.x = uintBitsToFloat(_DsPaints_buf[u_xlati4].value[(0 >> 2) + 0]);",
        "    }",
        "    return;",
        "}",
    };

    /// What `MostRowLoads` counts in `RowSample`. Not a count of `RowsPerPath`,
    /// which are the correct ones of the programs.
    private const int RowSampleLoads = 4;

    /// GLES declarations in the form Unity writes them: one storage buffer of
    /// each name the shading declares, out of order, one of them twice, then two
    /// whose names do not start with `_Ds`, one of them not `readonly`, and a
    /// uniform. `unity/package-gate` holds the names to the shading's.
    private static readonly string[] BufferSample =
    {
        "layout(std430, binding = 1) readonly buffer _DsStrokes {",
        "layout(std430, binding = 2) readonly buffer _DsPaints {",
        "layout(std430, binding = 3) readonly buffer _DsInstances {",
        "layout(std430, binding = 4) readonly buffer _DsGlyphs {",
        "layout(std430, binding = 5) readonly buffer _DsExtents {",
        "layout(std430, binding = 6) readonly buffer _DsClipBoxes {",
        "layout(std430, binding = 6) readonly buffer _DsClipBoxes {",
        "layout(std430, binding = 7) readonly buffer unity_Other {",
        "layout(std430, binding = 8) buffer ds_Tint {",
        "uniform int _DsFirstInstance;",
    };

    /// Lines of a vertex stage's GLES text that `InterpolantLocations` is run on:
    /// the forms Unity writes, and lines that are no interpolant.
    private static readonly string[] LocationSample =
    {
        "in highp vec4 in_POSITION0;",
        "layout(location = 0) out highp vec4 vs_TEXCOORD0;",
        "layout(location = 1) flat out highp vec4 vs_TEXCOORD1;",
        "layout(location = 2) flat out highp uvec4 vs_TEXCOORD2;",
        "out highp vec2 vs_TEXCOORD3;",
        "void hlslcc_mtx(out highp vec4 value);",
        "        vs_TEXCOORD0.x = u_xlat2.x;",
    };

    /// How many `InterpolantLocations` finds there.
    private const int LocationSampleCount = 4;

    /// Exactly what `StorageBuffers` finds in `BufferSample`.
    private static readonly string[] BufferSampleNames =
    {
        "_DsClipBoxes",
        "_DsExtents",
        "_DsGlyphs",
        "_DsInstances",
        "_DsPaints",
        "_DsStrokes",
        "ds_Tint",
        "unity_Other",
    };

    /// GLES text in the form Unity writes it, with samples of four textures: one
    /// sampled twice, one by a call with no level, one inside another expression
    /// and one by a fetch. `_DsUnsampled` is declared and its size is read, and
    /// neither is a sample.
    private static readonly string[] TextureSample =
    {
        "#ifdef FRAGMENT",
        "UNITY_LOCATION(0) uniform highp sampler2D _DsGradientStrip;",
        "UNITY_LOCATION(1) uniform highp sampler2D _DsAtlas;",
        "UNITY_LOCATION(2) uniform highp sampler2D _DsUnsampled;",
        "UNITY_LOCATION(3) uniform highp sampler2D _DsPlain;",
        "UNITY_LOCATION(4) uniform highp sampler2D _DsFetched;",
        "void main()",
        "{",
        "    u_xlat0 = textureLod(_DsGradientStrip, u_xlat0.xy, 0.0);",
        "    u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0).wxyz;",
        "    u_xlat2.xyz = u_xlat1.xyz * textureLod(_DsAtlas, u_xlat2.xy, 0.0).xyz;",
        "    u_xlat3 = texture(_DsPlain, u_xlat3.xy);",
        "    u_xlat4 = texelFetch(_DsFetched, ivec2(0, 0), 0);",
        "    u_xlati5.xy = textureSize(_DsUnsampled, 0);",
        "    return;",
        "}",
    };

    /// Exactly what `SampledTextures` finds in `TextureSample`.
    private static readonly string[] TextureSampleNames =
    {
        "_DsAtlas",
        "_DsFetched",
        "_DsGradientStrip",
        "_DsPlain",
    };

    /// GLES text of both stages in the form Unity writes it, and whether
    /// `FragmentReadsScalars` finds the scalars there. In the first text the
    /// vertex stage alone reads them, and the fragment stage has the name that
    /// Unity gives to a member no statement reads. In the second the fragment
    /// stage alone reads them.
    private static readonly (string[] Text, bool Reads)[] ScalarsSamples =
    {
        (new[]
        {
            "#ifdef VERTEX",
            "    vec4                _DsGlobals;",
            "void main()",
            "{",
            "    u_xlat0.x = _DsGlobals.x;",
            "}",
            "#endif",
            "#ifdef FRAGMENT",
            "    vec4 Xhlslcc_UnusedX_DsGlobals;",
            "void main()",
            "{",
            "    u_xlat0 = clamp(u_xlat0, 0.0, 1.0);",
            "}",
            "#endif",
        }, false),
        (new[]
        {
            "#ifdef VERTEX",
            "    vec4 Xhlslcc_UnusedX_DsGlobals;",
            "void main()",
            "{",
            "    gl_Position = u_xlat0;",
            "}",
            "#endif",
            "#ifdef FRAGMENT",
            "    vec4                _DsGlobals;",
            "void main()",
            "{",
            "    u_xlatb4 = 0.0<_DsGlobals.x;",
            "}",
            "#endif",
        }, true),
    };

    /// GLES text in the form Unity writes it, with a fault of each kind
    /// `PrecisionFaults` reports: both `highp` defaults are absent, the one
    /// `precision` line there is `mediump`, and `u_xlat16_1` takes a coordinate
    /// and then a sample, as in issue #1509.
    private static readonly string[] FaultySample =
    {
        "#ifdef FRAGMENT",
        "#version 310 es",
        "precision mediump float;",
        "UNITY_LOCATION(0) uniform mediump sampler2D _DsSample;",
        "UNITY_LOCATION(1) uniform sampler2D _DsUnqualified;",
        "UNITY_LOCATION(2) uniform samplerCube _DsUnqualifiedCube;",
        "UNITY_LOCATION(3) uniform isampler2D _DsUnqualifiedInt;",
        "UNITY_LOCATION(4) uniform usampler2D _DsUnqualifiedUint;",
        "layout(location = 0) in mediump  vec2 vs_TEXCOORD0;",
        "layout(location = 1) flat in mediump uvec4 vs_TEXCOORD5;",
        "layout(location = 0) out lowp vec4 SV_Target0;",
        "highp vec2 u_xlat0;",
        "mediump vec4 u_xlat16_1;",
        "mediump int u_xlati16_2;",
        "mediump uint u_xlatu16_3;",
        "mediump ivec2 u_xlati16_4;",
        "void main()",
        "{",
        "    u_xlat0.xy = vs_TEXCOORD0.yx * vec2(0.5, 0.5);",
        "    u_xlat16_1.xy = (-u_xlat0.xy) + vs_TEXCOORD0.yx;",
        "    u_xlat16_1 = textureLod(_DsSample, u_xlat0.xy, 0.0);",
        "    SV_Target0 = u_xlat16_1;",
        "    return;",
        "}",
    };

    /// Exactly what `PrecisionFaults` reports for `FaultySample`, in order. The
    /// `highp` temporary is in none of it.
    private static readonly string[] FaultySampleReport =
    {
        "no `precision highp float;`",
        "no `precision highp int;`",
        "`precision mediump float;`",
        "`UNITY_LOCATION(0) uniform mediump sampler2D _DsSample;`",
        "`UNITY_LOCATION(1) uniform sampler2D _DsUnqualified;`",
        "`UNITY_LOCATION(2) uniform samplerCube _DsUnqualifiedCube;`",
        "`UNITY_LOCATION(3) uniform isampler2D _DsUnqualifiedInt;`",
        "`UNITY_LOCATION(4) uniform usampler2D _DsUnqualifiedUint;`",
        "`layout(location = 0) in mediump  vec2 vs_TEXCOORD0;`",
        "`layout(location = 1) flat in mediump uvec4 vs_TEXCOORD5;`",
        "`layout(location = 0) out lowp vec4 SV_Target0;` takes "
            + "[SV_Target0 = u_xlat16_1]",
        "`mediump vec4 u_xlat16_1;` takes "
            + "[u_xlat16_1.xy = (-u_xlat0.xy) + vs_TEXCOORD0.yx; "
            + "u_xlat16_1 = textureLod(_DsSample, u_xlat0.xy, 0.0)]",
        "`mediump int u_xlati16_2;`",
        "`mediump uint u_xlatu16_3;`",
        "`mediump ivec2 u_xlati16_4;`",
    };

    /// The same stage with every value at full precision, which reports nothing.
    private static readonly string[] CleanSample =
    {
        "#ifdef FRAGMENT",
        "#version 310 es",
        "precision highp float;",
        "precision highp int;",
        "UNITY_LOCATION(0) uniform highp sampler2D _DsSample;",
        "layout(location = 0) in highp  vec2 vs_TEXCOORD0;",
        "layout(location = 0) out highp vec4 SV_Target0;",
        "vec4 u_xlat0;",
        "void main()",
        "{",
        "    u_xlat0.xy = vs_TEXCOORD0.yx * vec2(0.5, 0.5);",
        "    u_xlat0 = textureLod(_DsSample, u_xlat0.xy, 0.0);",
        "    SV_Target0 = u_xlat0;",
        "    return;",
        "}",
    };

    /// The two programmable stages a BatchRendererGroup pass carries.
    private static readonly UnityEditor.Rendering.ShaderType[] Stages =
    {
        UnityEditor.Rendering.ShaderType.Vertex,
        UnityEditor.Rendering.ShaderType.Fragment,
    };

    /// <summary>The entry point `-executeMethod` names.</summary>
    public static void Run()
    {
        var failures = new List<string>();

        // 1. The package's runtime assembly compiled at all.
        //
        // **This is the whole of what `package-compat` cannot ask.** Unity has
        // already compiled every assembly by the time an `-executeMethod` runs;
        // if the package failed, the editor refuses to run this method and the
        // process exits non-zero before reaching here. So this assertion is the
        // belt to that brace, and it is what catches the case where the
        // assembly definition stopped covering the sources.
        var assembly = Path.Combine("Library", "ScriptAssemblies", RuntimeAssembly);
        if (!File.Exists(assembly))
        {
            failures.Add(
                $"{RuntimeAssembly} is not in Library/ScriptAssemblies. The package's "
                + "assembly definition compiled nothing, or it compiled under a different "
                + "name.");
        }

        // 1b. The SAMPLE compiled, which nothing else in this repository asks.
        //
        // `Samples~` is hidden from Unity's importer by its `~`, and
        // `package-compat` and `ffi-check` glob `Runtime/**/*.cs` — so the
        // sample was compiled by nothing until issue #1298 put the painter's
        // wiring into it. The recipe copies it into `Assets/Samples/`, where it
        // lands in `Assembly-CSharp`; if it did not compile, the editor refuses
        // to run this method at all, so reaching here with the assembly present
        // is the assertion.
        var sampleAssembly = Path.Combine("Library", "ScriptAssemblies", "Assembly-CSharp.dll");
        var sampleSources = Directory.Exists(Path.Combine("Assets", "Samples"))
            ? Directory.GetFiles(
                Path.Combine("Assets", "Samples"), "*.cs", SearchOption.AllDirectories)
            : Array.Empty<string>();
        if (sampleSources.Length == 0)
        {
            failures.Add(
                "no sample source under Assets/Samples. The recipe copies "
                + "Samples~/*/ there so that something compiles them; without it "
                + "the package's sample MonoBehaviours are compiled by nothing.");
        }
        else if (!File.Exists(sampleAssembly))
        {
            failures.Add(
                $"{sampleSources.Length} sample source(s) are under Assets/Samples and "
                + "Assembly-CSharp.dll is not in Library/ScriptAssemblies, so they compiled "
                + "into nothing.");
        }

        // 2. R-E10's actual subject: the API compatibility level.
        //
        // A project that compiled the package under .NET Framework would say
        // nothing about the requirement, and Unity's default has changed
        // between versions — so this is read rather than assumed.
        var level = PlayerSettings.GetApiCompatibilityLevel(NamedBuildTarget.Standalone);
        if (level != ApiCompatibilityLevel.NET_Standard)
        {
            failures.Add(
                $"the project's API compatibility level is {level}, not NET_Standard. "
                + "R-E10 is about ApiCompatibilityLevel.NET_Standard, so a run under any "
                + "other level answers a different question.");
        }

        // 3. Every shader the package ships compiles, INCLUDING the variant
        //    R-E12 requires.
        //
        // R-E11 and R-E12 are checked without an editor by
        // `unity/package-gate`, which reads the pragmas. Nothing there compiles
        // a shader, so a `#pragma` that is present and an include path that is
        // wrong both pass it. This is where that is caught.
        //
        // **The import alone is not enough**, and that is the whole reason
        // `CompileVariant` is called below. Unity compiles a shader's variants
        // lazily, so `GetShaderMessages` after an import reports on whatever
        // the editor happened to need — which does not include
        // `DOTS_INSTANCING_ON`, the one variant a BatchRendererGroup actually
        // draws with. A gate that stopped at the import would report that the
        // painter's shaders compile, having never compiled the code path the
        // painter uses.
        //
        // **The whole of `Runtime/`, recursively, and not one directory.**
        // `unity/package-gate` collects for the same reason and over a wider
        // scope — the whole package, so it also sees a shader placed outside
        // `Runtime/`, which this gate would not import anyway:
        // the shaders moved once already — issue #1313 put them under
        // `Runtime/Resources/` so a player build keeps them — and a gate
        // pointed at a directory answers "every shader I found there compiles",
        // which is not the question. A shader this enumeration misses is one
        // nothing in the repository ever compiles, with both emptiness guards
        // below still satisfied by its siblings.
        var shaderDir = Path.Combine("Packages", PackageName, "Runtime");
        var shaderPaths = Directory.Exists(shaderDir)
            ? Directory.GetFiles(shaderDir, "*.shader", SearchOption.AllDirectories)
            : Array.Empty<string>();

        // The non-empty rule R-E11 states, applied to this check too: a gate
        // that compiled no shader would report that every shader compiles.
        if (shaderPaths.Length == 0)
        {
            failures.Add(
                $"no .shader anywhere under {shaderDir}. This check would then report that "
                + "every shader compiles, having compiled none.");
        }

        // The target fleet's two graphics APIs, plus the one this editor runs
        // on. `docs/specification/03-target-hardware-rules.md` names GLES 3.2
        // and Vulkan on Android; Metal is what compiled the import above, and
        // is here so a failure that is specific to the developer's own machine
        // is not mistaken for a target one.
        var platforms = new[]
        {
            (UnityEditor.Rendering.ShaderCompilerPlatform.Vulkan, BuildTarget.Android),
            (UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android),
            (UnityEditor.Rendering.ShaderCompilerPlatform.Metal, BuildTarget.StandaloneOSX),
        };

        // **A control, because "success with no bytes" needs one.** The check
        // below refuses a variant that reports success and produces nothing, on
        // the reasoning that the API reports success for a variant it declined
        // to build. That reasoning is a hypothesis until a shader KNOWN to
        // compile is measured through the same call: if URP's own unlit shader
        // also produces no bytes for a platform, the emptiness says something
        // about the platform rather than about the shader, and the check must
        // not be stated over it.
        //
        // Measured per (platform, stage) rather than assumed, and the result
        // decides which pairs the assertion below runs on.
        var controlProducesBytes = new Dictionary<string, bool>();
        var control = Shader.Find("Universal Render Pipeline/Unlit");
        if (control == null)
        {
            failures.Add(
                "the control shader 'Universal Render Pipeline/Unlit' was not found, so the "
                + "empty-shader-data check below has nothing to calibrate against.");
        }
        else
        {
            var controlData = ShaderUtil.GetShaderData(control);
            foreach (var (platform, target) in platforms)
            {
                foreach (var stage in Stages)
                {
                    var key = $"{platform}/{stage}";
                    if (controlProducesBytes.ContainsKey(key))
                    {
                        continue;
                    }

                    var info = controlData
                        .GetSubshader(0)
                        .GetPass(0)
                        .CompileVariant(stage, Array.Empty<string>(), platform, target);
                    var bytes = info.Success && info.ShaderData != null && info.ShaderData.Length > 0;
                    controlProducesBytes[key] = bytes;
                    if (!bytes)
                    {
                        Debug.Log(
                            $"[unity-editor] control: URP/Unlit {stage} produces no shader data "
                            + $"for {platform}, so the emptiness check is skipped for that pair.");
                    }
                }
            }
        }

        var variantsCompiled = 0;
        var proceduralShaders = 0;
        var declaringShaders = new List<string>();
        foreach (var path in shaderPaths)
        {
            // The importer path, which is what `AssetDatabase` resolves —
            // `Directory.GetFiles` already returns it in that form here,
            // because the project's working directory is its own root.
            var shader = AssetDatabase.LoadAssetAtPath<Shader>(path.Replace('\\', '/'));
            if (shader == null)
            {
                failures.Add($"{path} did not import as a Shader.");
                continue;
            }

            foreach (var message in ShaderUtil.GetShaderMessages(shader))
            {
                if (message.severity != UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                {
                    continue;
                }
                failures.Add(
                    $"{path}({message.line}): {message.message} {message.messageDetails}");
            }

            // **The procedural variant too, for the shaders that declare
            // it** — story #1448. The ordered pass draws the two blended
            // classes with `DrawProcedural` and the `DASHSCENE_PROCEDURAL`
            // keyword, which is the same lazy-compile trap as
            // `DOTS_INSTANCING_ON` above: an import builds neither, so without
            // this no gate compiles the code path those draws use. The
            // combination with `DOTS_INSTANCING_ON` is compiled as well,
            // because the two pragmas make Unity build it for a player and
            // the shading has to decide which keyword wins there. Each program
            // for one kind of paint that the shader declares is compiled in the
            // same two ways, without clip code and with the code for one clip
            // box. The program under the one-box keyword alone is compiled for
            // both shaders, and beside each other `DS_HAS_*` keyword that the
            // shader declares.
            //
            // Whether a shader declares the keyword is read from its own
            // `#pragma` lines and compared with `ProceduralShaders`, so a shader
            // that gains the pragma is compiled here and fails the gate until
            // this file names it.
            var declaresProcedural = Array.Exists(
                File.ReadAllLines(path),
                line => line.TrimStart().StartsWith("#pragma", StringComparison.Ordinal)
                    && line.Contains(ProceduralKeyword));
            var keywordSets = new List<string[]> { new[] { "DOTS_INSTANCING_ON" } };
            if (declaresProcedural)
            {
                declaringShaders.Add(Path.GetFileName(path));
                keywordSets.Add(new[] { ProceduralKeyword });
                keywordSets.Add(new[] { "DOTS_INSTANCING_ON", ProceduralKeyword });
                var onlys = DeclaredKeywords(path, OnlyKeywordPrefix);
                foreach (var only in onlys)
                {
                    keywordSets.Add(new[] { ProceduralKeyword, only });
                    keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, only });
                    keywordSets.Add(new[] { ProceduralKeyword, OneClipKeyword, only });
                    keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, OneClipKeyword, only });
                }
                foreach (var set in OneClipSets(path))
                {
                    keywordSets.Add(set);
                    keywordSets.Add(set.Prepend(DotsKeyword).ToArray());
                }
            }
            var proceduralVariants = 0;

            // Compiled variants per procedural keyword set, keyed by the set's
            // keywords joined, so a set that is never compiled reads as zero.
            var proceduralBySet = new Dictionary<string, int>();

            var data = ShaderUtil.GetShaderData(shader);
            for (var s = 0; s < data.SubshaderCount; s++)
            {
                var subshader = data.GetSubshader(s);
                for (var p = 0; p < subshader.PassCount; p++)
                {
                    var pass = subshader.GetPass(p);
                    foreach (var keywords in keywordSets)
                    {
                        foreach (var (platform, target) in platforms)
                        {
                            foreach (var stage in Stages)
                            {
                                var info = pass.CompileVariant(
                                    stage,
                                    keywords,
                                    platform,
                                    target);

                                // Every message the compiler produced, whatever
                                // the verdict. A variant that reports success and
                                // produces nothing usually says why in a warning,
                                // and a gate that read `Messages` only on failure
                                // would drop exactly that.
                                var detail = info.Messages == null || info.Messages.Length == 0
                                    ? "(no message)"
                                    : string.Join(
                                        "; ",
                                        Array.ConvertAll(
                                            info.Messages,
                                            m => $"[{m.severity}] {m.message} {m.messageDetails}"));

                                if (!info.Success)
                                {
                                    failures.Add(
                                        $"{path} pass {p} {stage} did not compile for {platform} "
                                        + $"with {string.Join(" + ", keywords)}: {detail}");
                                    continue;
                                }

                                // **A success with no bytes is not a compile.** The
                                // API reports `Success` for a variant it declined
                                // to build as well as for one it built, and a gate
                                // that read the flag alone would pass over an
                                // unsupported platform having produced nothing.
                                var calibrated = controlProducesBytes.TryGetValue(
                                    $"{platform}/{stage}", out var controlBytes) && controlBytes;
                                if (info.ShaderData == null || info.ShaderData.Length == 0)
                                {
                                    if (calibrated)
                                    {
                                        failures.Add(
                                            $"{path} pass {p} {stage} reported success for {platform} "
                                            + $"and produced no shader data, where URP's own unlit "
                                            + $"shader does produce it: {detail}");
                                    }
                                    continue;
                                }

                                if (Array.IndexOf(keywords, ProceduralKeyword) >= 0)
                                {
                                    proceduralVariants++;
                                    var set = string.Join(" + ", keywords);
                                    proceduralBySet[set] =
                                        (proceduralBySet.TryGetValue(set, out var seen) ? seen : 0) + 1;
                                }
                                else
                                {
                                    variantsCompiled++;
                                }
                            }
                        }
                    }
                }
            }

            // The non-empty rule for the procedural variant, per shader: a
            // shader that declares the keyword and yielded no compiled
            // procedural variant has been checked by nothing here.
            if (declaresProcedural)
            {
                if (proceduralVariants == 0)
                {
                    failures.Add(
                        $"{path} declares {ProceduralKeyword} and no variant compiled with it, "
                        + "so the ordered draws' code path is checked by nothing here.");
                }
                else
                {
                    Debug.Log(
                        $"[unity-editor] {path}: {proceduralVariants} shader variant(s) "
                        + $"compiled with {ProceduralKeyword}.");
                }

                // **Each set, not their total.** A set dropped from the list
                // above is compiled by nothing and would leave the total
                // non-zero while the combination Unity builds for a player
                // went unchecked.
                var requiredSets = RequiredProceduralSets.Concat(
                    Path.GetFileName(path) == "UnlitOverlay.shader"
                        ? RequiredOnlySets
                        : RequiredGlyphSets);
                foreach (var set in requiredSets)
                {
                    if (!proceduralBySet.TryGetValue(set, out var compiled) || compiled == 0)
                    {
                        failures.Add(
                            $"{path} declares {ProceduralKeyword} and no variant compiled with "
                            + $"{set}, so that keyword set is checked by nothing here.");
                    }
                }
                proceduralShaders++;
            }

            CheckDotsGlesText(path, data, failures);
            if (declaresProcedural)
            {
                CheckGlesText(path, data, failures);
            }
        }

        CheckPrecisionSamples(failures);
        CheckRowLoadSample(failures);
        CheckBufferSample(failures);
        CheckTextureSample(failures);
        CheckLocationSample(failures);
        CheckScalarsSamples(failures);

        // **The declaring shaders are the expected two, by name.** The
        // per-shader rules above hold over the shaders the pragma scan found,
        // so a scan that found none would compile no procedural variant and
        // fail nothing.
        declaringShaders.Sort(StringComparer.Ordinal);
        if (!declaringShaders.SequenceEqual(ProceduralShaders))
        {
            failures.Add(
                $"the shaders declaring {ProceduralKeyword} are "
                + $"[{string.Join(", ", declaringShaders)}], not "
                + $"[{string.Join(", ", ProceduralShaders)}], so the procedural variant of "
                + "a blended class is compiled by nothing here, or a shader that never draws "
                + "procedurally doubles its variants.");
        }

        // The same non-empty rule one level down: a shader whose passes were
        // all skipped would leave this at zero while every assertion above
        // passed.
        if (shaderPaths.Length > 0 && variantsCompiled == 0)
        {
            failures.Add(
                "no shader variant compiled at all, so R-E12's variant is checked by "
                + "nothing here.");
        }

        // 4. Every native library the package ships is configured for the
        //    platform D3 assigns it.
        //
        // **This reads the importer back, not the `.meta` text.**
        // `unity/package-gate`'s `plugin_meta` test is the textual half and
        // runs on every pull request without an editor. This is the half that
        // asks the engine what it actually parsed, and the two are not
        // redundant: Unity resolves a platform value through an enum converter
        // and, on failure, substitutes the default with a warning rather than
        // an error, so a `.meta` carrying `arm64` where D3 states `ARM64` is
        // plausible as text and wrong here. R-E21 is about that difference.
        //
        // **It verifies and never repairs.** Applying the values here before
        // reading them back would make the assertion pass by construction —
        // the gate would be checking its own write. `WritePluginMeta` is the
        // authoring entry point, and a developer runs it once when a platform
        // is added, then commits what Unity wrote.
        var pluginsChecked = CheckNativePlugins(failures);

        // 5. What this runtime does with a `[DllImport]` whose symbol the
        //    loaded library does not export — issue #1322.
        var symbolRuntime = CheckMissingSymbolRaises(failures);

        foreach (var failure in failures)
        {
            Debug.LogError($"[unity-editor] {failure}");
        }

        // `level` prints as `NET_Standard_2_0`, which is the obsolete alias
        // for the same enum value as `NET_Standard` — the comparison above is
        // against the current name and passes. Do not "fix" the assertion to
        // match the printed text.
        Debug.Log(
            failures.Count == 0
                ? $"[unity-editor] OK: the package compiled under {level}, "
                  + $"{shaderPaths.Length} shader(s) imported clean, {variantsCompiled} "
                  + "shader variant(s) compiled with DOTS_INSTANCING_ON, "
                  + $"{proceduralShaders} shader(s) compiled with {ProceduralKeyword}, "
                  + $"{pluginsChecked} native plugin(s) carry D3's platform data, and "
                  + $"{symbolRuntime}."
                : $"[unity-editor] FAILED with {failures.Count} problem(s).");

        EditorApplication.Exit(failures.Count == 0 ? 0 : 1);
    }

    /// <summary>
    /// Reads the GLES text of every procedural variant `path` can draw with,
    /// logs what each stage reads, and refuses a fragment stage that can hold a
    /// value at 16 bits, and a program for one kind that holds another's reads.
    /// </summary>
    ///
    /// Which buffers a stage declares, and at which precision a value is held,
    /// are the compiler's decisions, so the HLSL does not show them. One line
    /// per keyword set names the storage buffers of each stage and every
    /// value the fragment stage assigns to a `mediump` variable, which a driver
    /// may hold at 16 bits. The compiler reuses one temporary for unrelated
    /// values, so the sample of a `mediump` texture can make a document
    /// coordinate `mediump` too (issue #1509).
    ///
    /// **Every 16-bit value fails the gate, not only a coordinate.** The text
    /// copies values through temporaries, so an operand's name does not say what
    /// it holds. An absent stage, an absent `_DsInstances` in the vertex stage
    /// and a keyword set that was not read fail it too.
    ///
    /// **The fragment stage may read one storage buffer, `_DsClipBoxes`, and
    /// only with the clip loop.** The vertex stage reads the instance row and
    /// the paint, stroke and glyph rows, and passes on what it computes from
    /// them (story #1504). In a one-box program it reads the clip box too, and
    /// in every other it may not. The overlay's general program has the loop
    /// under `DS_ONE_CLIP_BOX`, because its vertex stage has no buffer left.
    ///
    /// **The interpolant locations are bounded.** The clip box needs more of
    /// them, so a one-box program has its own limit.
    ///
    /// **A program for one kind reads that kind's table and texture only.** It
    /// has a `DS_ONLY_*` keyword or is a program of `Text.shader`, and the
    /// compiler removes the arms of the other kinds from both stages. An arm that
    /// stays shows as a sampled texture, as another kind's table or as a row too
    /// many.
    ///
    /// **The fragment stage reads the edge width in the general program and in
    /// the clip loop, and nowhere else** (story #1504). The general program alone
    /// draws a frame whose edge width is zero or less, so the test for one is in
    /// no program for one kind of paint and in no glyph program. The width is the
    /// first component of `_DsGlobals`, whose others the vertex stage reads.
    ///
    /// **The vertex stage loads the rows of the instance's own kind.** Where
    /// the compiler does the loads of two kinds and selects, one of them has an
    /// index taken from a row number of another table, which can be past the end
    /// of its own. That shows as a third row on one path. `MostRowLoads` states
    /// what the count does not see, and the count says nothing about an index: a
    /// single load at a wrong one passes. The extent index is checked separately.
    ///
    /// **GLES only.** `CompileVariant` returns no data for a Vulkan fragment
    /// stage, so this says nothing about the binary a Vulkan device runs.
    private static void CheckGlesText(string path, ShaderData data, List<string> failures)
    {
        var read = 0;
        for (var s = 0; s < data.SubshaderCount; s++)
        {
            var subshader = data.GetSubshader(s);
            for (var p = 0; p < subshader.PassCount; p++)
            {
                var pass = subshader.GetPass(p);
                foreach (var set in OrderedSets(path))
                {
                    // Unity compiles both GLES stages into the vertex program,
                    // each under its own `#ifdef`.
                    var info = pass.CompileVariant(
                        UnityEditor.Rendering.ShaderType.Vertex,
                        set,
                        UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x,
                        BuildTarget.Android);
                    var name = $"{path} pass {p} GLES3x with {string.Join(" + ", set)}";
                    var text = Encoding.UTF8.GetString(info.ShaderData ?? Array.Empty<byte>());
                    var vertex = GlesSection(text, "#ifdef VERTEX", "#ifdef FRAGMENT");
                    var fragment = GlesSection(text, "#ifdef FRAGMENT", null);
                    if (vertex == null || fragment == null)
                    {
                        failures.Add(
                            $"{name}: the compiled text has "
                            + $"{(vertex == null ? "no" : "a")} vertex stage and "
                            + $"{(fragment == null ? "no" : "a")} fragment stage, so what the "
                            + "stages read is checked by nothing here.");
                        continue;
                    }

                    var vertexBuffers = StorageBuffers(vertex);
                    if (!vertexBuffers.Contains("_DsInstances"))
                    {
                        failures.Add(
                            $"{name}: the vertex stage declares [{string.Join(", ", vertexBuffers)}] "
                            + "and not _DsInstances, so this is not the text of an ordered draw.");
                    }
                    if (vertexBuffers.Count > MostVertexBuffers)
                    {
                        failures.Add(
                            $"{name}: the vertex stage declares {vertexBuffers.Count} storage buffers, "
                            + $"[{string.Join(", ", vertexBuffers)}]. Vulkan guarantees "
                            + $"{MostVertexBuffers} per stage.");
                    }

                    var loopsForOneBox = LoopsForOneBox(path, set);
                    var oneBox = set.Contains(OneClipKeyword) && !loopsForOneBox;
                    if (vertexBuffers.Contains("_DsClipBoxes") != oneBox)
                    {
                        failures.Add(
                            $"{name}: the vertex stage declares [{string.Join(", ", vertexBuffers)}]. "
                            + $"It reads _DsClipBoxes with {OneClipKeyword} in a program for one "
                            + "kind of paint or for glyphs, and in no other.");
                    }

                    var locations = InterpolantLocations(vertex);
                    var mostLocations = oneBox ? MostOneClipLocations : MostLocations;
                    if (locations > mostLocations)
                    {
                        failures.Add(
                            $"{name}: the vertex stage passes values in {locations} interpolant "
                            + $"locations, more than {mostLocations}.");
                    }

                    if (!ExtentIndexClamped(vertex))
                    {
                        failures.Add(
                            $"{name}: the extent load does not use an index clamped to row zero.");
                    }

                    var vertexRows = MostRowLoads(vertex);
                    var expectedRows = ExpectedRows(path, set);
                    if (vertexRows != expectedRows)
                    {
                        failures.Add(
                            $"{name}: one path of the vertex stage loads {vertexRows} table row(s), "
                            + $"not {expectedRows}. A row of a kind the instance does not have can be "
                            + "past the end of its table.");
                    }

                    var fragmentBuffers = StorageBuffers(fragment);
                    var allowedBuffers = set.Contains("DS_HAS_CLIPS") || loopsForOneBox
                        ? new[] { "_DsClipBoxes" }
                        : Array.Empty<string>();
                    if (!fragmentBuffers.SequenceEqual(allowedBuffers))
                    {
                        failures.Add(
                            $"{name}: the fragment stage declares the storage buffers "
                            + $"[{string.Join(", ", fragmentBuffers)}] and not "
                            + $"[{string.Join(", ", allowedBuffers)}]. Still read once per pixel: "
                            + $"[{string.Join(", ", fragmentBuffers.Except(allowedBuffers))}]. The "
                            + "vertex stage reads the instance row and its kind's table rows, "
                            + "and passes on what it computes from them.");
                    }

                    var program = ProgramOf(path, set);
                    var foreign = ReadsOfAnotherKind(
                        program, vertexBuffers.Concat(fragmentBuffers));
                    if (foreign.Count > 0)
                    {
                        failures.Add(
                            $"{name}: the program reads [{string.Join(", ", foreign)}], which only "
                            + "another kind of paint needs.");
                    }

                    var textures = SampledTextures(fragment);
                    foreach (var row in ProgramTextures.Where(row => row.Program == program))
                    {
                        if (!textures.SequenceEqual(row.Textures))
                        {
                            failures.Add(
                                $"{name}: the fragment stage samples "
                                + $"[{string.Join(", ", textures)}] and not "
                                + $"[{string.Join(", ", row.Textures)}], so the program holds the "
                                + "code of another kind of paint, or not its own.");
                        }
                    }

                    var needsScalars = program == "general" || allowedBuffers.Length > 0;
                    if (FragmentReadsScalars(text) != needsScalars)
                    {
                        failures.Add(
                            $"{name}: the fragment stage "
                            + (needsScalars
                                ? "does not name _DsGlobals. The general program and the clip "
                                    + "loop answer an edge width of zero or less there."
                                : "names _DsGlobals. This program needs no test of the edge "
                                    + "width: the cut gives the nodes of a frame of zero or less to "
                                    + "the general program, and a glyph has no edge distance."));
                    }

                    foreach (var fault in PrecisionFaults(fragment))
                    {
                        failures.Add(
                            $"{name}: the fragment stage can hold a value at 16 bits: {fault}.");
                    }

                    read++;
                    Debug.Log(
                        $"[unity-editor] {name}: vertex reads "
                        + $"[{string.Join(", ", vertexBuffers)}] and at most {vertexRows} table "
                        + $"row(s), and passes {locations} location(s), fragment reads "
                        + $"[{string.Join(", ", fragmentBuffers)}] and samples "
                        + $"[{string.Join(", ", textures)}], fragment mediump "
                        + $"[{string.Join("; ", MediumpAssignments(fragment))}]");
                }
            }
        }

        var expected = GlesTextSets
            .Where(row => row.Shader == Path.GetFileName(path))
            .Sum(row => row.Sets);
        if (read != expected)
        {
            failures.Add(
                $"{path}: the GLES text was read under {read} keyword set(s), not {expected}.");
        }
    }

    /// <summary>
    /// Reads the BatchRendererGroup path in the GLES text of every keyword set:
    /// counts the paint, stroke and glyph rows one pixel loads, refuses a value
    /// held at 16 bits in the fragment stage of the two blended shaders, and
    /// requires a clamped index for the extent load of the vertex stage.
    /// </summary>
    ///
    /// **The lit shaders' precision is not checked.** URP's own lighting code
    /// declares `mediump` values in them, so a correct lit shader has faults and
    /// the refusal cannot hold there. That the gradient strip, which all four
    /// shaders have, and the atlas, which `Text.shader` alone has, are declared at
    /// full precision is held by `unity/package-gate`'s
    /// `each_sampled_texture_is_declared_once_at_full_precision`.
    ///
    /// The fragment stage reads the rows itself there. Where the source reads
    /// them before the kind is known, the compiled code can load a gradient's two
    /// rows and a solid's one, and select, which shows as a third row on one path
    /// (story #1504).
    private static void CheckDotsGlesText(string path, ShaderData data, List<string> failures)
    {
        var read = 0;
        for (var s = 0; s < data.SubshaderCount; s++)
        {
            var subshader = data.GetSubshader(s);
            for (var p = 0; p < subshader.PassCount; p++)
            {
                var pass = subshader.GetPass(p);
                foreach (var set in KindSets(path, DotsKeyword))
                {
                    var info = pass.CompileVariant(
                        UnityEditor.Rendering.ShaderType.Vertex,
                        set,
                        UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x,
                        BuildTarget.Android);
                    var name = $"{path} pass {p} GLES3x with {string.Join(" + ", set)}";
                    var text = Encoding.UTF8.GetString(info.ShaderData ?? Array.Empty<byte>());
                    var fragment = GlesSection(text, "#ifdef FRAGMENT", null);
                    if (fragment == null)
                    {
                        failures.Add(
                            $"{name}: the compiled text has no fragment stage, so what a pixel "
                            + "reads is checked by nothing here.");
                        continue;
                    }

                    var vertex = GlesSection(text, "#ifdef VERTEX", "#ifdef FRAGMENT");
                    if (vertex == null || !ExtentIndexClamped(vertex))
                    {
                        failures.Add(
                            $"{name}: the extent load does not use an index clamped to row zero.");
                    }

                    var loads = MostRowLoads(fragment);
                    var expectedRows = ExpectedRows(path, set);
                    if (loads != expectedRows)
                    {
                        failures.Add(
                            $"{name}: one path of the fragment stage loads {loads} table row(s), "
                            + $"not {expectedRows}. A pixel loads the rows of its own kind only.");
                    }

                    var faults = PrecisionFaults(fragment);
                    if (ProceduralShaders.Contains(Path.GetFileName(path)))
                    {
                        foreach (var fault in faults)
                        {
                            failures.Add(
                                $"{name}: the fragment stage can hold a value at 16 bits: {fault}.");
                        }
                    }

                    read++;
                    Debug.Log(
                        $"[unity-editor] {name}: at most {loads} table row(s) per pixel, "
                        + $"{faults.Count} value(s) that can be held at 16 bits");
                }
            }
        }

        var expected = DotsTextSets
            .Where(row => row.Shader == Path.GetFileName(path))
            .Sum(row => row.Sets);
        if (read != expected)
        {
            failures.Add(
                $"{path}: the fragment text of the BatchRendererGroup path was read under {read} "
                + $"keyword set(s), not {expected}.");
        }
    }

    /// The most rows a block of a stage's GLES text loads, together with the
    /// rows the blocks around it loaded before it.
    ///
    /// One statement loads one row, however many of its components it names.
    ///
    /// **Two things this does not see.** Two blocks that follow each other are
    /// not added, because the compiler writes the arms of an early return that
    /// way: a pixel that loads two rows in one block and a third after it counts
    /// as two. And this is the maximum over all paths, so in a program that draws
    /// every kind, one that needs one row and loads two is not reported.
    private static int MostRowLoads(string section)
    {
        var loads = new Stack<int>();
        loads.Push(0);
        var most = 0;
        foreach (var line in section.Split('\n'))
        {
            var rows = Regex.Matches(line, "\\b_Ds(?:Paints|Strokes|Glyphs)_buf\\[[^\\]]+\\]")
                .Cast<Match>()
                .Select(match => match.Value)
                .Distinct()
                .Count();
            loads.Push(loads.Pop() + rows);
            most = Math.Max(most, loads.Sum());
            foreach (var c in line)
            {
                if (c == '{')
                {
                    loads.Push(0);
                }
                else if (c == '}')
                {
                    loads.Pop();
                }
            }
        }
        return most;
    }

    /// Each extent load must use the result of a signed max with zero.
    /// Require the clamp assignment immediately before the load in GLES text.
    private static bool ExtentIndexClamped(string section)
    {
        var previous = "";
        var found = false;
        foreach (var line in section.Split('\n'))
        {
            foreach (Match read in Regex.Matches(line, "\\b_DsExtents_buf\\[([^\\]]+)\\]"))
            {
                var index = Regex.Escape(read.Groups[1].Value);
                if (!Regex.IsMatch(previous, "^\\s*" + index + "\\s*=\\s*max\\([^;]+,\\s*0\\);\\s*$"))
                {
                    return false;
                }
                found = true;
            }
            previous = line;
        }
        return found;
    }

    /// Runs the row counter and extent index check on fixed samples.
    ///
    /// No program has a correct count above two, so the shaders alone cannot
    /// show that the counter counts past it.
    private static void CheckRowLoadSample(List<string> failures)
    {
        const string clamp = "    u_xlati10 = max(u_xlati10, 0);";
        const string load = "\n    u_xlat5.x = uintBitsToFloat(_DsExtents_buf[u_xlati10].value[0]);";
        const string other = "    u_xlati10 = u_xlati11;";
        if (!ExtentIndexClamped(clamp + load))
        {
            failures.Add("the extent index check refuses a clamped load.");
        }

        foreach (var refused in new[]
        {
            "    u_xlati10 = int(u_xlatu10) + int(0xFFFFFFFFu);" + load,
            "    u_xlati10 = max(u_xlati10, -1);" + load,
            "    u_xlati11 = max(u_xlati10, 0);" + load,
            "    u_xlati10 = max(u_xlati10, 0u);" + load,
            "    u_xlati10 = min(u_xlati10, 0);" + load,
            clamp + other + load,
            clamp + "\n" + other + load,
            clamp + load + "\n" + other + load,
            other + load + "\n" + clamp + load,
            clamp,
        })
        {
            if (ExtentIndexClamped(refused))
            {
                failures.Add($"the extent index check accepts: {refused.Replace("\n", " ")}");
            }
        }

        var loads = MostRowLoads(string.Join("\n", RowSample));
        if (loads != RowSampleLoads)
        {
            failures.Add(
                "the row count does not read its fixed sample of GLES text: it counts "
                + $"{loads} row(s) on one path, not {RowSampleLoads}.");
        }
    }

    /// Runs `StorageBuffers` on the fixed sample, and `ReadsOfAnotherKind` on the
    /// buffers found there for each program.
    ///
    /// A pattern that no longer finds one of the names reports a fragment stage
    /// that still reads that buffer as one that does not. `UnlitOverlay.shader`
    /// does not declare `_DsGlyphs`, so its own text cannot show that a program
    /// that reads that table is refused. The sample has every table.
    private static void CheckBufferSample(List<string> failures)
    {
        var buffers = StorageBuffers(string.Join("\n", BufferSample));
        if (!buffers.SequenceEqual(BufferSampleNames))
        {
            failures.Add(
                "the buffer check does not read its fixed sample of GLES text: it finds "
                + $"[{string.Join(", ", buffers)}], not [{string.Join(", ", BufferSampleNames)}].");
        }
        foreach (var (program, expected) in ForeignBuffers)
        {
            var foreign = ReadsOfAnotherKind(program, buffers);
            if (!foreign.SequenceEqual(expected))
            {
                failures.Add(
                    $"the check of the tables a {program} program reads finds "
                    + $"[{string.Join(", ", foreign)}] in its fixed sample, not "
                    + $"[{string.Join(", ", expected)}].");
            }
        }
    }

    /// Runs `SampledTextures` on the fixed sample.
    ///
    /// The correct list of a solid and of a stroke program is empty, which a
    /// parser that finds nothing returns as well.
    private static void CheckTextureSample(List<string> failures)
    {
        var textures = SampledTextures(string.Join("\n", TextureSample));
        if (!textures.SequenceEqual(TextureSampleNames))
        {
            failures.Add(
                "the texture check does not read its fixed sample of GLES text: it finds "
                + $"[{string.Join(", ", textures)}], not [{string.Join(", ", TextureSampleNames)}].");
        }
    }

    /// The interpolant locations a vertex stage's GLES text writes: its `out`
    /// variables, each of which takes one.
    private static int InterpolantLocations(string section)
    {
        return Regex.Matches(section, "\\bout\\s[^;{}()]*\\b(vs_\\w+)\\s*;")
            .Cast<Match>()
            .Select(match => match.Groups[1].Value)
            .Distinct()
            .Count();
    }

    /// Runs `InterpolantLocations` on the fixed sample.
    ///
    /// Every program has fewer locations than its limit or as many, which a
    /// parser that finds none returns as well.
    private static void CheckLocationSample(List<string> failures)
    {
        var locations = InterpolantLocations(string.Join("\n", LocationSample));
        if (locations != LocationSampleCount)
        {
            failures.Add(
                "the location count does not read its fixed sample of GLES text: it counts "
                + $"{locations} location(s), not {LocationSampleCount}.");
        }
    }

    /// Whether the fragment stage of Unity's GLES text names `_DsGlobals`. Unity
    /// writes a member that no statement of a stage reads with a prefix, and that
    /// name does not match.
    private static bool FragmentReadsScalars(string text)
    {
        var fragment = GlesSection(text, "#ifdef FRAGMENT", null);
        return fragment != null && Regex.IsMatch(fragment, "\\b_DsGlobals\\b");
    }

    /// Runs `FragmentReadsScalars` on the fixed samples.
    ///
    /// The vertex stage of every program reads the scalars, so a check that read
    /// that stage would find them in each.
    private static void CheckScalarsSamples(List<string> failures)
    {
        foreach (var (sample, expected) in ScalarsSamples)
        {
            var reads = FragmentReadsScalars(string.Join("\n", sample));
            if (reads != expected)
            {
                failures.Add(
                    "the check of the scalars does not read its fixed samples of GLES text: it "
                    + $"answers {reads} for a fragment stage where the answer is {expected}.");
            }
        }
    }

    /// The keywords starting with `prefix` that the `#pragma` lines of `path`
    /// declare.
    private static List<string> DeclaredKeywords(string path, string prefix)
    {
        return File.ReadAllLines(path)
            .Where(line => line.TrimStart().StartsWith("#pragma", StringComparison.Ordinal))
            .SelectMany(line => line.Split(' '))
            .Where(word => word.StartsWith(prefix, StringComparison.Ordinal))
            .Distinct()
            .ToList();
    }

    /// `keyword` with every combination of the kind keywords `path` declares.
    private static List<string[]> KindSets(string path, string keyword)
    {
        var sets = new List<string[]> { new[] { keyword } };
        foreach (var kind in DeclaredKeywords(path, KindKeywordPrefix))
        {
            sets.AddRange(sets.ConvertAll(set => set.Append(kind).ToArray()));
        }
        return sets;
    }

    /// The one-box keyword with no `DS_ONLY_*` keyword: alone, and beside each
    /// `DS_HAS_*` keyword of `path` that it does not exclude. For the text shader
    /// that is the glyph's program, and for the overlay the general one.
    private static List<string[]> OneClipSets(string path)
    {
        var sets = new List<string[]> { new[] { ProceduralKeyword, OneClipKeyword } };
        foreach (var kind in DeclaredKeywords(path, KindKeywordPrefix)
            .Where(k => k != "DS_HAS_CLIPS"))
        {
            sets.Add(new[] { ProceduralKeyword, OneClipKeyword, kind });
        }
        return sets;
    }

    /// Whether `set` selects the overlay's general program with the one-box
    /// keyword. That program then has the clip loop: with `DS_HAS_STROKES` its
    /// vertex stage reads four storage buffers without the clip boxes.
    private static bool LoopsForOneBox(string path, string[] set)
    {
        return set.Contains(OneClipKeyword) && ProgramOf(path, set) == "general";
    }

    /// Every keyword set of `path` with a program of its own on the ordered path.
    ///
    /// The general program honours each `DS_HAS_*` keyword. The program of one
    /// kind honours the clip state alone, because `DS_HAS_STROKES` changes
    /// nothing in it. The text shader has no such program and has the one-box
    /// state too. `BrgPainter` gives the overlay's general program no material
    /// with the one-box keyword, and those two sets are read because a player
    /// ships them.
    private static List<string[]> OrderedSets(string path)
    {
        var sets = KindSets(path, ProceduralKeyword);
        var onlys = DeclaredKeywords(path, OnlyKeywordPrefix);
        foreach (var only in onlys)
        {
            sets.Add(new[] { ProceduralKeyword, only });
            sets.Add(new[] { ProceduralKeyword, "DS_HAS_CLIPS", only });
            sets.Add(new[] { ProceduralKeyword, OneClipKeyword, only });
        }
        sets.AddRange(OneClipSets(path));
        return sets;
    }

    /// The name `RowsPerPath` has for the program `path` compiles to under `set`:
    /// its `DS_ONLY_*` keyword, or without one `glyph` for the text shader and
    /// `general` for the others.
    private static string ProgramOf(string path, string[] set)
    {
        return set.FirstOrDefault(
                word => word.StartsWith(OnlyKeywordPrefix, StringComparison.Ordinal))
            ?? (Path.GetFileName(path) == "Text.shader" ? "glyph" : "general");
    }

    /// The rows one path must load in that program, or 0, which no program
    /// loads, where `RowsPerPath` does not name it.
    private static int ExpectedRows(string path, string[] set)
    {
        return RowsPerPath
            .Where(row => row.Program == ProgramOf(path, set))
            .Sum(row => row.Rows);
    }

    /// The buffers among `buffers` that `ForeignBuffers` refuses to `program`.
    private static List<string> ReadsOfAnotherKind(string program, IEnumerable<string> buffers)
    {
        return ForeignBuffers
            .Where(row => row.Program == program)
            .SelectMany(row => row.Buffers.Intersect(buffers))
            .ToList();
    }

    /// One stage's part of Unity's GLES text: from `from` to `to`, or to the end
    /// where `to` is null. Null where the marker or the stage's `main` is absent.
    private static string GlesSection(string text, string from, string to)
    {
        var start = text.IndexOf(from, StringComparison.Ordinal);
        if (start < 0)
        {
            return null;
        }
        var end = to == null ? -1 : text.IndexOf(to, start, StringComparison.Ordinal);
        var section = end < 0 ? text.Substring(start) : text.Substring(start, end - start);
        return section.Contains("void main()") ? section : null;
    }

    /// Every storage buffer one stage's GLES text declares, whatever its name,
    /// sorted.
    private static List<string> StorageBuffers(string section)
    {
        return Regex.Matches(section, "\\bbuffer\\s+(\\w+)")
            .Cast<Match>()
            .Select(match => match.Groups[1].Value)
            .Distinct()
            .OrderBy(buffer => buffer, StringComparer.Ordinal)
            .ToList();
    }

    /// Every texture one stage's GLES text samples or fetches from, sorted. One
    /// that is only declared, or whose size is read, is not in it.
    private static List<string> SampledTextures(string section)
    {
        return Regex.Matches(section, "\\b(?:texture(?!Size)|texelFetch)\\w*\\s*\\(\\s*(\\w+)")
            .Cast<Match>()
            .Select(match => match.Groups[1].Value)
            .Distinct()
            .OrderBy(texture => texture, StringComparer.Ordinal)
            .ToList();
    }

    /// Runs `PrecisionFaults` on the two fixed samples.
    ///
    /// The shader's correct report is empty, which a parser that finds nothing
    /// returns as well, so the shader alone cannot show that the parser works.
    private static void CheckPrecisionSamples(List<string> failures)
    {
        foreach (var (sample, expected) in new[]
        {
            (FaultySample, FaultySampleReport),
            (CleanSample, Array.Empty<string>()),
        })
        {
            var report = PrecisionFaults(string.Join("\n", sample));
            if (!report.SequenceEqual(expected))
            {
                failures.Add(
                    "the precision check does not read its fixed sample of GLES text: it "
                    + $"reports [{string.Join(" | ", report)}], not "
                    + $"[{string.Join(" | ", expected)}].");
            }
        }
    }

    /// Everything in a fragment stage's GLES text that lets a value be held at
    /// fewer than 32 bits, in words.
    ///
    /// The default precisions are checked because a variable without a
    /// qualifier takes them. Every line with the word `mediump` or `lowp` is
    /// reported, whatever it declares, so an input, a sampler, an output and a
    /// temporary are all covered, with the values assigned to each. A sampler
    /// uniform that is not written `highp` is reported too: the default float
    /// precision does not apply to it, and GLSL ES gives `sampler2D` and
    /// `samplerCube` a default of `lowp`.
    private static List<string> PrecisionFaults(string fragment)
    {
        var faults = new[] { "precision highp float;", "precision highp int;" }
            .Where(line => !fragment.Contains(line))
            .Select(line => $"no `{line}`")
            .ToList();
        var assignments = MediumpAssignments(fragment);
        foreach (var line in fragment.Split('\n').Where(
            line => Regex.IsMatch(line, "\\b(?:mediump|lowp)\\b")
                || (Regex.IsMatch(line, "\\buniform\\b.*\\b[iu]?sampler")
                    && !Regex.IsMatch(line, "\\bhighp\\b"))))
        {
            var variable = Regex.Match(line, MediumpDeclaration).Groups[1].Value;
            var taken = assignments
                .Where(assignment => Regex.Match(assignment, "^\\w+").Value == variable)
                .ToList();
            faults.Add(
                $"`{line.Trim()}`"
                + (taken.Count == 0 ? "" : $" takes [{string.Join("; ", taken)}]"));
        }
        return faults;
    }

    /// A GLES declaration below full precision. Group 1 is the variable.
    private const string MediumpDeclaration = "\\b(?:mediump|lowp)\\s+\\w+\\s+(\\w+)";

    /// Every assignment one stage's GLES text makes to a variable it declares
    /// `mediump` or `lowp`, as written there: `u_xlat16_3.xy = <expression>`.
    private static List<string> MediumpAssignments(string section)
    {
        return Regex.Matches(section, MediumpDeclaration)
            .Cast<Match>()
            .Select(match => match.Groups[1].Value)
            .Distinct()
            .SelectMany(name => Regex.Matches(
                section,
                "^\\s*(" + name + "(?:\\[[^\\]]*\\])?(?:\\.\\w+)?\\s*=[^;]+);",
                RegexOptions.Multiline).Cast<Match>())
            .Select(match => match.Groups[1].Value)
            .ToList();
    }

    /// <summary>
    /// One row of D3's per-platform matrix, for a library this package ships.
    /// </summary>
    ///
    /// `EditorSettings` is empty where D3's row states no editor data — the
    /// Android row is that case, and R-E21 compares over the keys a row
    /// carries rather than over a fixed pair.
    private struct NativePlugin
    {
        public string AssetPath;
        public bool CompatibleWithEditor;
        public (string Key, string Value)[] EditorSettings;
        public BuildTarget Target;
        public (string Key, string Value)[] TargetSettings;
    }

    /// D3's rows for the libraries this branch ships.
    ///
    /// **The Windows, Linux and iOS rows of D3 ship nothing today**, by a
    /// scope decision recorded with story #1334: they have no consumer, and
    /// D4 accepts a committed binary per platform in a public repository's
    /// permanent history. A row added here without a binary beside it fails
    /// the set comparison below rather than passing quietly.
    private static NativePlugin[] ShippedPlugins()
    {
        var root = $"Packages/{PackageName}/Runtime/Plugins";
        return new[]
        {
            new NativePlugin
            {
                AssetPath = $"{root}/macOS/libdashscene_ffi.dylib",
                CompatibleWithEditor = true,
                EditorSettings = new[] { ("OS", "OSX"), ("CPU", "ARM64") },
                Target = BuildTarget.StandaloneOSX,
                TargetSettings = new[] { ("CPU", "ARM64") },
            },
            new NativePlugin
            {
                AssetPath = $"{root}/Android/libdashscene_ffi.so",
                CompatibleWithEditor = false,
                EditorSettings = new (string, string)[0],
                Target = BuildTarget.Android,
                TargetSettings = new[] { ("CPU", "ARM64") },
            },
        };
    }

    /// The entry point no library exports, and the one every library does.
    ///
    /// Named rather than composed so that the failure text and the import
    /// agree. `editor_gate_claims` holds this value to being absent
    /// from `crates/dashscene-ffi/include/dashscene.h`, because a constant that
    /// drifted onto a real entry point would leave the check below measuring
    /// nothing while still passing — and nothing on a pull request compiles
    /// this file to notice.
    private const string MissingEntryPoint = "ds_no_library_exports_this_symbol";

    /// Two imports of the SAME library: one that resolves and one that cannot.
    ///
    /// Declared here rather than reused from the package because `Native` is
    /// internal to the package assembly. That is not a shortcut around a check:
    /// what is unmeasured is the RUNTIME's behaviour, not the C# that catches
    /// it, and `unity/ffi-check` already requires a guarded forwarder for every
    /// import the package declares.
    private static class Probe
    {
        [DllImport("dashscene_ffi", CallingConvention = CallingConvention.Cdecl)]
        internal static extern uint ds_abi_version();

        [DllImport(
            "dashscene_ffi",
            EntryPoint = MissingEntryPoint,
            CallingConvention = CallingConvention.Cdecl)]
        internal static extern uint ds_missing();
    }

    /// D3's OS key for the editor this is running in, or null off the three.
    private static string EditorHostOs()
    {
        switch (Application.platform)
        {
            case RuntimePlatform.OSXEditor:
                return "OSX";
            case RuntimePlatform.WindowsEditor:
                return "Windows";
            case RuntimePlatform.LinuxEditor:
                return "Linux";
            default:
                return null;
        }
    }

    /// D3's CPU key for the process this is running in, or null off the two.
    ///
    /// The PROCESS architecture rather than the machine's: an editor running
    /// under Rosetta on an arm64 Mac is an x86_64 process, and the arm64 dylib
    /// the package ships cannot be loaded into it.
    private static string EditorHostCpu()
    {
        switch (RuntimeInformation.ProcessArchitecture)
        {
            case Architecture.Arm64:
                return "ARM64";
            case Architecture.X64:
                return "x86_64";
            default:
                return null;
        }
    }

    /// The shipped library this editor could load, or null when none is.
    ///
    /// **Derived from `ShippedPlugins()` rather than from a platform test**, so
    /// that the day D3's Linux or Windows row gains a binary, the check below
    /// starts running there without an edit here.
    private static string EditorCompatibleLibraryForThisHost()
    {
        var os = EditorHostOs();
        var cpu = EditorHostCpu();
        if (os == null || cpu == null)
        {
            return null;
        }
        foreach (var plugin in ShippedPlugins())
        {
            if (!plugin.CompatibleWithEditor)
            {
                continue;
            }
            var matchesOs = false;
            var matchesCpu = false;
            foreach (var setting in plugin.EditorSettings)
            {
                matchesOs |= setting.Key == "OS" && setting.Value == os;
                matchesCpu |= setting.Key == "CPU" && setting.Value == cpu;
            }
            if (matchesOs && matchesCpu)
            {
                return plugin.AssetPath;
            }
        }
        return null;
    }

    /// The single runtime behaviour `Native.cs`'s whole translation rests on,
    /// asked of a runtime Unity ships. Returns what the summary line reports.
    ///
    /// Issue #1308's fix is a `catch (EntryPointNotFoundException)` on every
    /// forwarder in `Runtime/Native.cs`, turning it into the
    /// `DashsceneSymbolMissingException` R-E16 makes every host handle. Issue
    /// #1322 filed the gap: `unity/ffi-check` watches that happen on CoreCLR,
    /// and nothing here had watched it on a runtime Unity ships, because
    /// nothing could load a native library into one. Story #1334 changed that —
    /// the package carries its own libraries — and an editor is a Mono runtime
    /// with that library loadable, so this costs two calls.
    ///
    /// **The positive control is not optional.** A library that did not load at
    /// all raises `DllNotFoundException`, and a check that only caught
    /// `EntryPointNotFoundException` would report the same pass whether the
    /// library was there or not. Mutated by pointing the second import at
    /// `ds_abi_version`: the gate reported that the call RETURNED and exited 1.
    ///
    /// **It SKIPS where the package ships no library this editor can load**,
    /// which is every host but the one D3's editor-compatible row names. Both
    /// imports would raise `DllNotFoundException` there, and failing on that
    /// would take R-E10's only `Runtime/Engine/` check down with it on a host
    /// this recipe deliberately supports through `DASHSCENE_UNITY`. The run
    /// still exits 0 — the rest of the gate passed — so what the skip buys is
    /// that the summary line NAMES it rather than reading as though the
    /// question had been asked.
    ///
    /// **A runtime the records do not name is a failure, and that asymmetry is
    /// deliberate.** A host with no loadable library is an environment, not a
    /// defect; a runtime three documents say this reading was taken on, that
    /// this is not, is those documents becoming false. Unity ships no CoreCLR
    /// editor today, so the cost of the loud form is a red gate on a day that
    /// needs a person anyway, and the message says which three files to
    /// re-take the reading for.
    ///
    /// **It does not exercise the package's own forwarders**, because `Native`
    /// is internal to the package assembly. What was unmeasured was the
    /// runtime, not the `catch`.
    private static string CheckMissingSymbolRaises(List<string> failures)
    {
        var loadable = EditorCompatibleLibraryForThisHost();
        if (loadable == null)
        {
            return "the missing-symbol check was SKIPPED on "
                + $"{Application.platform}/{RuntimeInformation.ProcessArchitecture}, where "
                + "the package ships no library an editor can load (issue #1322)";
        }

        // **Required, not merely reported.** `docs/design/unity-csharp-host.md`,
        // `unity/README.md` and the project-gates skill all record this
        // measurement as taken on Mono. Unity's move to CoreCLR would make
        // those three false silently while this check still passed, so the
        // runtime it did not expect is a failure that names the records.
        if (Type.GetType("Mono.Runtime") == null)
        {
            failures.Add(
                "this editor's scripting runtime is not Mono, and three documents record "
                + "issue #1322's measurement as taken on Mono: docs/design/unity-csharp-host.md, "
                + "unity/README.md and .claude/skills/project-gates/SKILL.md. Re-take the "
                + "reading and say which runtime it was taken on, rather than deleting this.");
            return "the missing-symbol check met a runtime the records do not name";
        }

        uint version;
        try
        {
            version = Probe.ds_abi_version();
        }
        catch (Exception e)
        {
            failures.Add(
                $"the positive control failed: ds_abi_version through a "
                + $"[DllImport(\"dashscene_ffi\")] raised {e.GetType().Name}: {e.Message}. "
                + $"{loadable} is the row D3 says this editor can load, so a missing entry "
                + "point would raise for that reason and say nothing about symbols.");
            return "the missing-symbol check could not load the library";
        }

        try
        {
            Probe.ds_missing();
            failures.Add(
                $"calling '{MissingEntryPoint}' RETURNED on Mono. No library exports it, so "
                + "this runtime binds an absent entry point to something rather than "
                + "refusing — and every forwarder in Native.cs, which catches "
                + "EntryPointNotFoundException, translates nothing. Issue #1322.");
        }
        catch (EntryPointNotFoundException)
        {
            Debug.Log(
                $"[unity-editor] Mono: a [DllImport] naming '{MissingEntryPoint}' "
                + $"raises EntryPointNotFoundException, with ds_abi_version()={version} "
                + $"from {loadable} (issue #1322, R-E16)");
        }
        catch (Exception e)
        {
            failures.Add(
                $"calling '{MissingEntryPoint}' raised {e.GetType().Name} on Mono, not "
                + "EntryPointNotFoundException. Native.cs catches that type and only that "
                + "type, so issue #1308's translation is dead code here and a host sees the "
                + $"raw exception: {e.Message}. Issue #1322.");
        }
        return "a missing entry point raises EntryPointNotFoundException on Mono";
    }

    /// The extensions Unity treats as a native plugin on the platforms in
    /// scope. `.a` is iOS, which ships nothing yet and is listed so that
    /// adding one is caught by the set comparison rather than ignored.
    private static readonly string[] NativeLibraryExtensions =
    {
        ".dylib", ".so", ".dll", ".a",
    };

    /// <summary>
    /// Reads back the platform data Unity parsed for each shipped library and
    /// compares it against D3, per R-E21.
    /// </summary>
    private static int CheckNativePlugins(List<string> failures)
    {
        var expected = ShippedPlugins();

        // **What is actually in the package, not what this file expects to be
        // there.** A library committed at a path nobody updated this list for
        // would otherwise be invisible here — and being invisible is the
        // failure mode D2 describes, where a plugin with no correct `.meta`
        // is Editor-only and silently absent from every player build.
        var prefix = $"Packages/{PackageName}/Runtime/Plugins/";
        var found = new List<string>();
        foreach (var path in AssetDatabase.GetAllAssetPaths())
        {
            if (!path.StartsWith(prefix, StringComparison.Ordinal))
            {
                continue;
            }

            foreach (var extension in NativeLibraryExtensions)
            {
                if (path.EndsWith(extension, StringComparison.Ordinal))
                {
                    found.Add(path);
                    break;
                }
            }
        }

        // **The set, not the count.** A count would pass a commit that deleted
        // one library and added a second copy of another, leaving the deleted
        // one shipped by nothing. The same reasoning is written out in
        // `unity/ffi-check`'s entry-point check.
        found.Sort(StringComparer.Ordinal);
        var wanted = new List<string>();
        foreach (var plugin in expected)
        {
            wanted.Add(plugin.AssetPath);
        }

        wanted.Sort(StringComparer.Ordinal);
        if (string.Join(", ", found) != string.Join(", ", wanted))
        {
            failures.Add(
                "the native libraries under Runtime/Plugins/ are not the set D3's rows "
                + $"declare. found: [{string.Join(", ", found)}]; declared: "
                + $"[{string.Join(", ", wanted)}]. A library the package ships and this "
                + "list does not name is checked by nothing.");
            return 0;
        }

        foreach (var plugin in expected)
        {
            var importer = AssetImporter.GetAtPath(plugin.AssetPath) as PluginImporter;
            if (importer == null)
            {
                failures.Add(
                    $"{plugin.AssetPath} has no PluginImporter. Unity did not import it as a "
                    + "native plugin at all, so no platform data can be set on it.");
                continue;
            }

            // **`Any` must be off for the rest to mean anything.** A plugin
            // compatible with any platform is included everywhere whatever the
            // per-platform CPU values say, so a wrong CPU would not show as a
            // missing library and this check would not be measuring R-E21.
            if (importer.GetCompatibleWithAnyPlatform())
            {
                failures.Add(
                    $"{plugin.AssetPath} is marked compatible with any platform, so its "
                    + "per-platform CPU settings decide nothing.");
            }

            if (importer.GetCompatibleWithEditor() != plugin.CompatibleWithEditor)
            {
                failures.Add(
                    $"{plugin.AssetPath}: editor compatibility is "
                    + $"{importer.GetCompatibleWithEditor()}, D3's row states "
                    + $"{plugin.CompatibleWithEditor}.");
            }

            foreach (var (key, value) in plugin.EditorSettings)
            {
                var actual = importer.GetEditorData(key);
                if (!string.Equals(actual, value, StringComparison.Ordinal))
                {
                    failures.Add(
                        $"{plugin.AssetPath}: editor data {key} reads '{actual}', D3 states "
                        + $"'{value}'. Casing is the substance of R-E21 — Unity substitutes "
                        + "the default with a warning rather than failing.");
                }
            }

            if (!importer.GetCompatibleWithPlatform(plugin.Target))
            {
                failures.Add(
                    $"{plugin.AssetPath} is not compatible with {plugin.Target}, so it is "
                    + "absent from that platform's player build.");
            }

            foreach (var (key, value) in plugin.TargetSettings)
            {
                var actual = importer.GetPlatformData(plugin.Target, key);
                if (!string.Equals(actual, value, StringComparison.Ordinal))
                {
                    failures.Add(
                        $"{plugin.AssetPath}: {plugin.Target} data {key} reads '{actual}', "
                        + $"D3 states '{value}'.");
                }
            }
        }

        return expected.Length;
    }

    /// <summary>
    /// Writes D3's platform data onto each shipped library and saves it, so
    /// Unity produces the `.meta` a developer then commits.
    /// </summary>
    ///
    /// **A separate entry point from <see cref="Run"/> on purpose.** A check
    /// that writes the values it is about to read cannot fail. This is run by
    /// hand — `just unity-editor WritePluginMeta` — once, when a platform is
    /// added, and the `.meta` it produces is the artifact. R-E2 requires those
    /// files to be generated by an editor rather than written by hand, because
    /// the guid is what an asset reference resolves through and nothing can
    /// mint one later in an immutable package.
    public static void WritePluginMeta()
    {
        var failures = new List<string>();
        foreach (var plugin in ShippedPlugins())
        {
            var importer = AssetImporter.GetAtPath(plugin.AssetPath) as PluginImporter;
            if (importer == null)
            {
                failures.Add(
                    $"{plugin.AssetPath} has no PluginImporter — is the binary committed at "
                    + "that path?");
                continue;
            }

            importer.SetCompatibleWithAnyPlatform(false);
            importer.SetCompatibleWithEditor(plugin.CompatibleWithEditor);

            // **Cleared, not just set.** Setting only the row's own platform
            // leaves anything enabled by hand — an inspector tick, an older
            // authoring pass — enabled, and the arm64 dylib then travels inside
            // every player build for that platform. **`plugin_meta` in
            // `unity/package-gate` is what reports such an entry** — its
            // exclusivity rule fails when a platform the row does not name is
            // enabled. `CheckNativePlugins` below does not: it asks about the
            // row's own platform and about `Any`, and never enumerates the
            // rest. This loop is what removes what that gate reports.
            //
            // Some `BuildTarget` members are obsolete and refuse the call, so
            // each one is attempted on its own rather than assuming the
            // enumeration is uniform.
            foreach (BuildTarget other in Enum.GetValues(typeof(BuildTarget)))
            {
                if (other == plugin.Target)
                {
                    continue;
                }

                try
                {
                    if (importer.GetCompatibleWithPlatform(other))
                    {
                        importer.SetCompatibleWithPlatform(other, false);
                        Debug.Log(
                            $"[unity-editor] cleared {other} from {plugin.AssetPath}");
                    }
                }
                catch (Exception)
                {
                    // An obsolete or unsupported target. It cannot be enabled
                    // either, so there is nothing to clear.
                }
            }
            foreach (var (key, value) in plugin.EditorSettings)
            {
                importer.SetEditorData(key, value);
            }

            importer.SetCompatibleWithPlatform(plugin.Target, true);
            foreach (var (key, value) in plugin.TargetSettings)
            {
                importer.SetPlatformData(plugin.Target, key, value);
            }

            importer.SaveAndReimport();
            Debug.Log($"[unity-editor] wrote platform data for {plugin.AssetPath}");
        }

        foreach (var failure in failures)
        {
            Debug.LogError($"[unity-editor] {failure}");
        }

        AssetDatabase.SaveAssets();
        EditorApplication.Exit(failures.Count == 0 ? 0 : 1);
    }
}
