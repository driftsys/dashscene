//! The procedural variant the two blended classes draw through, and the editor
//! gate that compiles it.
//!
//! Story #1448 draws `UnlitOverlay` and `Text` with `DrawProcedural` in
//! document order rather than through the BatchRendererGroup. Those draws
//! select the `DASHSCENE_PROCEDURAL` variant of the same two shaders, so no
//! shader file is added. Three facts have to hold together:
//!
//! - **Both blended shaders declare the keyword**, in every program. A material
//!   that enables a keyword its shader does not declare selects nothing and
//!   says nothing, so a missing pragma draws the BRG variant with no mesh bound.
//! - **The lit shaders do not.** R-E6 keeps every variant, so a declaration on
//!   a class that never draws procedurally doubles its variant set for nothing.
//! - **`just unity-editor` compiles the variant.** Unity compiles variants
//!   lazily and `unity/package-gate` compiles nothing, so without an explicit
//!   `CompileVariant` for the keyword no gate in this repository builds the
//!   code path the ordered draws use. That is the trap
//!   `DashsceneEditorCompat.cs` records for `DOTS_INSTANCING_ON`.
//!
//! Story #1504 adds the text Unity compiles that variant to for GLES, which the
//! same gate reads.
//!
//! Story #1450 adds two facts the variant shares with the mesh path: `DsVertex`
//! decodes an occlusion piece and selects each quad edge the same way whichever
//! path supplied the corner, and `DsProceduralCorner` returns exactly the
//! corners `BrgPainter.UnitQuad` holds, in its index order. The program for
//! strokes is the exception to the first: it selects among the eight corners of
//! a ring, which `fragment_reads.rs` pins.

use std::collections::BTreeSet;

const KEYWORD: &str = "DASHSCENE_PROCEDURAL";
const GATE: &str = "unity/editor-compat/DashsceneEditorCompat.cs";

/// The classes whose shaders compile the procedural variant.
const PROCEDURAL_CLASSES: [&str; 2] = ["TEXT", "UNLIT_OVERLAY"];

fn read(path: &str) -> String {
    let full = package_gate::root().join(path);
    std::fs::read_to_string(&full).unwrap_or_else(|e| panic!("{}: {e}", full.display()))
}

/// Every program of a blended shader declares the local keyword, and no
/// program of a lit shader names it in any pragma.
///
/// The variants a blended shader compiles are the product of its
/// `multi_compile` lines, and R-E6 keeps them all, so the whole list is exact.
#[test]
fn the_blended_shaders_declare_the_procedural_variant_and_the_lit_shaders_do_not() {
    let pragma = format!("#pragma multi_compile_local _ {KEYWORD}");
    let sources = package_gate::shader_sources();
    assert!(
        !sources.is_empty(),
        "the package ships no .shader, so this check would hold over an empty set."
    );

    let mut declaring = BTreeSet::new();
    for (path, source) in &sources {
        let class = package_gate::declared_class(source)
            .unwrap_or_else(|| panic!("{path} defines no DASHSCENE_CLASS_* macro"));
        let procedural = PROCEDURAL_CLASSES.contains(&class.as_str());

        let programs = package_gate::hlsl_programs(source);
        assert!(
            !programs.is_empty(),
            "{path} holds no HLSLPROGRAM block, so this check would hold that \
             file over an empty set."
        );
        for (at, body) in programs {
            let pragma_lines: Vec<&str> = body
                .lines()
                .map(str::trim)
                .filter(|line| line.starts_with("#pragma") && line.contains(KEYWORD))
                .collect();
            if procedural {
                assert_eq!(
                    pragma_lines,
                    vec![pragma.as_str()],
                    "{path}: the HLSLPROGRAM at byte {at} must declare `{pragma}` \
                     exactly once. DASHSCENE_CLASS_{class} draws through \
                     DrawProcedural, and without the variant the material's \
                     keyword selects nothing."
                );
                let variants: Vec<&str> = body
                    .lines()
                    .map(str::trim)
                    .filter(|line| {
                        ["#pragma multi_compile", "#pragma shader_feature"]
                            .iter()
                            .any(|start| line.starts_with(start))
                    })
                    .collect();
                let mut expected = vec![
                    "#pragma multi_compile _ DOTS_INSTANCING_ON",
                    "#pragma multi_compile_local _ DS_ONE_CLIP_BOX DS_HAS_CLIPS",
                ];
                if class == "UNLIT_OVERLAY" {
                    expected.push("#pragma multi_compile_local _ DS_HAS_STROKES");
                }
                expected.push(&pragma);
                if class == "UNLIT_OVERLAY" {
                    expected.push(
                        "#pragma multi_compile_local _ DS_ONLY_SOLID DS_ONLY_SQUARE \
                         DS_ONLY_LINEAR DS_ONLY_RADIAL DS_ONLY_ANGULAR DS_ONLY_DIAMOND \
                         DS_ONLY_STROKE",
                    );
                }
                assert_eq!(
                    variants, expected,
                    "{path}: the HLSLPROGRAM at byte {at} does not declare exactly these \
                     keyword groups."
                );
                declaring.insert(class.clone());
            } else {
                assert!(
                    pragma_lines.is_empty(),
                    "{path}: the HLSLPROGRAM at byte {at} names `{KEYWORD}` in \
                     {pragma_lines:?}. DASHSCENE_CLASS_{class} stays on the \
                     BatchRendererGroup, and R-E6 keeps every variant, so the \
                     declaration doubles its variant set for nothing."
                );
            }
        }
    }

    let expected: BTreeSet<String> = PROCEDURAL_CLASSES.iter().map(|c| c.to_string()).collect();
    assert_eq!(
        declaring, expected,
        "the shaders declaring `{pragma}` are not exactly the two blended \
         classes. A class missing here is one with no shader file on disk."
    );
}

/// `just unity-editor` compiles the procedural keyword set, for the shaders that
/// declare it, and fails when a declaring shader yields no evidence.
///
/// **What the editor run itself proves**, measured in this story's review fix:
/// with `.TrimStart()` removed from the declaration scan it fails naming an
/// empty declaring set, and with the `DOTS_INSTANCING_ON` + procedural set
/// removed from the compile list it fails naming that set for both shaders.
/// This scan pins that each of the three refusals is still there to run: its
/// condition and the `failures.Add(` it guards, which is what makes the editor
/// run exit non-zero. It does not run the editor, so it cannot say that the
/// condition is true when it should be.
#[test]
fn the_editor_gate_compiles_the_procedural_variant() {
    let raw = read(GATE);
    // The keyword is a string literal, which the scan below blanks, so its
    // spelling is read with comments removed and string bodies kept.
    let literals = package_gate::cs_scan::blank_comments_only(&raw);
    assert!(
        literals.contains(&format!("const string ProceduralKeyword = \"{KEYWORD}\";")),
        "{GATE} does not spell `{KEYWORD}` as the `ProceduralKeyword` constant \
         outside its comments."
    );
    let squeezed_literals = package_gate::cs_scan::squeeze(&literals);
    for (needle, why) in [
        (
            "ProceduralShaders = { \"Text.shader\", \"UnlitOverlay.shader\" };",
            "the shaders that must declare the keyword are not the two blended \
             classes, by file name",
        ),
        (
            "RequiredProceduralSets = { \"DASHSCENE_PROCEDURAL\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL\", };",
            "the keyword sets each declaring shader must yield bytes for are \
             not the keyword alone and with DOTS_INSTANCING_ON",
        ),
        (
            "RequiredOnlySets = { \"DASHSCENE_PROCEDURAL + DS_ONLY_SOLID\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_SOLID\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_SQUARE\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_LINEAR\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_LINEAR\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_RADIAL\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_RADIAL\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_ANGULAR\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_ANGULAR\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_DIAMOND\", \
             \"DASHSCENE_PROCEDURAL + DS_ONLY_STROKE\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONLY_STROKE\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SOLID\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SOLID\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SQUARE\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_SQUARE\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_LINEAR\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_LINEAR\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_RADIAL\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_RADIAL\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_ANGULAR\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_ANGULAR\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_DIAMOND\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_DIAMOND\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_STROKE\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_ONLY_STROKE\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX\", \
             \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_HAS_STROKES\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX + DS_HAS_STROKES\", };",
            "the keyword sets UnlitOverlay.shader must also yield bytes for are \
             not each `DS_ONLY_*` program, without clip code and with the code for one \
             box, and the general program under the one-box keyword, alone and with \
             DOTS_INSTANCING_ON",
        ),
        (
            "RequiredGlyphSets = { \"DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX\", \
             \"DOTS_INSTANCING_ON + DASHSCENE_PROCEDURAL + DS_ONE_CLIP_BOX\", };",
            "the keyword sets Text.shader must also yield bytes for are not the \
             program for one clip box, alone and with DOTS_INSTANCING_ON",
        ),
        (
            "var requiredSets = RequiredProceduralSets.Concat( \
             Path.GetFileName(path) == \"UnlitOverlay.shader\" ? RequiredOnlySets : RequiredGlyphSets);",
            "the programs for one kind are not required of UnlitOverlay.shader, or \
             the one-box program of Text.shader",
        ),
    ] {
        assert!(
            squeezed_literals.contains(needle),
            "{GATE} does not contain `{needle}` outside its comments: {why}."
        );
    }

    // Scanned, so that prose naming these tokens does not satisfy them.
    let gate =
        package_gate::cs_scan::squeeze(&package_gate::cs_scan::blank_comments_and_strings(&raw));
    for (needle, why) in [
        (
            "new[] { ProceduralKeyword }",
            "no variant is compiled with the procedural keyword set",
        ),
        (
            ".Contains(ProceduralKeyword)",
            "the gate does not decide from the shader source which shaders \
             declare the keyword",
        ),
        (
            "if (proceduralVariants == 0) { failures.Add(",
            "a shader that declares the keyword and yields no compiled \
             procedural variant does not fail the gate",
        ),
        (
            "var onlys = DeclaredKeywords(path, OnlyKeywordPrefix); foreach (var only in onlys) { \
             keywordSets.Add(new[] { ProceduralKeyword, only }); \
             keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, only }); \
             keywordSets.Add(new[] { ProceduralKeyword, OneClipKeyword, only }); \
             keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, OneClipKeyword, only }); } \
             foreach (var set in OneClipSets(path)) { keywordSets.Add(set); \
             keywordSets.Add(set.Prepend(DotsKeyword).ToArray()); }",
            "the program of each kind, the one-box program of each kind and of a \
             glyph, and the general program under the one-box keyword are not \
             compiled for every graphics API, alone and with DOTS_INSTANCING_ON",
        ),
        (
            "foreach (var set in requiredSets) { if (!proceduralBySet.TryGetValue(set, out var compiled) || compiled == 0) { failures.Add(",
            "a declaring shader that yields no variant for one of its required \
             keyword sets does not fail the gate",
        ),
        (
            "declaringShaders.Sort(StringComparer.Ordinal); if (!declaringShaders.SequenceEqual(ProceduralShaders)) { failures.Add(",
            "a declaration scan that found no shader, or the wrong ones, does \
             not fail the gate",
        ),
    ] {
        assert!(
            gate.contains(needle),
            "{GATE} does not contain `{needle}` outside its comments and \
             strings: {why}."
        );
    }
}

/// `just unity-editor` counts the table rows one pixel loads on the
/// BatchRendererGroup path, in the compiled GLES text of every shader the
/// package ships (story #1504).
///
/// The rows are read in the fragment stage there. Where the source reads them
/// before it knows the kind, the compiled code loads a gradient's two rows and a
/// solid's one for every pixel, so the most rows on one path is three. The
/// correct count is two there, and one for the ordered path's two programs for solids, so
/// the counter is also run on a fixed text in which it counts four. Its stroke and glyph rows have a swizzled index,
/// the form the compiled text has, so a pattern that misses that form fails
/// there. The same step refuses a 16-bit value in the two blended shaders. **This pins that the steps run and reach `failures`**; the
/// counts themselves need the editor.
#[test]
fn the_editor_gate_counts_the_rows_a_pixel_loads() {
    let raw = read(GATE);
    let literals =
        package_gate::cs_scan::squeeze(&package_gate::cs_scan::blank_comments_only(&raw));
    for needle in [
        "DotsTextSets = { (\"LitCutout.shader\", 4), (\"LitOpaque.shader\", 4), \
         (\"Text.shader\", 2), (\"UnlitOverlay.shader\", 4), };",
        "RowsPerPath = { (\"DS_ONLY_SOLID\", 1), (\"DS_ONLY_SQUARE\", 1), \
         (\"DS_ONLY_LINEAR\", 2), (\"DS_ONLY_RADIAL\", 2), (\"DS_ONLY_ANGULAR\", 2), \
         (\"DS_ONLY_DIAMOND\", 2), (\"DS_ONLY_STROKE\", 2), (\"glyph\", 2), (\"general\", 2), };",
        "const int RowSampleLoads = 4;",
    ] {
        assert!(
            literals.contains(needle),
            "{GATE} does not contain `{needle}` outside its comments."
        );
    }
    let sample = literals
        .split("string[] RowSample = {")
        .nth(1)
        .and_then(|rest| rest.split("};").next())
        .unwrap_or_else(|| panic!("{GATE} has no `RowSample` array."));
    for needle in [
        "uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 0]);",
        "vec2(uintBitsToFloat(_DsGlyphs_buf[u_xlati2.x].value[(0 >> 2) + 0]), \" \
         + \"uintBitsToFloat(_DsGlyphs_buf[u_xlati2.y].value[(0 >> 2) + 0]));",
    ] {
        assert!(
            sample.contains(needle),
            "{GATE}'s `RowSample` does not contain `{needle}`."
        );
    }
    // An empty array, or an empty text, would leave `CheckScalarsSamples` with
    // nothing to compare in one of the two stages.
    let scalars = literals
        .split("ScalarsSamples = {")
        .nth(1)
        .and_then(|rest| rest.split("}, true), };").next())
        .and_then(|rest| rest.split_once("}, false),"))
        .unwrap_or_else(|| {
            panic!("{GATE}'s `ScalarsSamples` is not one text for `false`, then one for `true`.")
        });
    for (text, stage, needle) in [
        (scalars.0, "vertex", "u_xlat0.x = _DsGlobals.x;"),
        (scalars.1, "fragment", "u_xlatb4 = 0.0<_DsGlobals.x;"),
    ] {
        assert!(
            text.contains(needle),
            "{GATE}'s `ScalarsSamples` has no text in which the {stage} stage alone \
             reads the scalars: `{needle}` is absent."
        );
    }

    let member = |signature: &str| gate_member(&raw, signature).0;
    let run = member("public static void Run()");
    assert!(
        run.contains("} CheckDotsGlesText(path, data, failures); if (declaresProcedural) {"),
        "{GATE}'s Run does not count the row loads of every shader, outside the \
         condition on the procedural keyword."
    );
    assert!(
        run.contains(
            "CheckPrecisionSamples(failures); CheckRowLoadSample(failures); \
             CheckBufferSample(failures); CheckTextureSample(failures); \
             CheckLocationSample(failures); CheckScalarsSamples(failures); \
             declaringShaders.Sort(StringComparer.Ordinal);"
        ),
        "{GATE}'s Run does not run the two counters and the three parsers on their \
         fixed samples on every run, after the shader loop."
    );
    assert!(
        gate_member(&raw, "private static void CheckRowLoadSample(")
            .1
            .contains(
                "var loads = MostRowLoads(string.Join(\"\\n\", RowSample)); \
                 if (loads != RowSampleLoads) { failures.Add("
            ),
        "{GATE}'s CheckRowLoadSample does not fail the gate for a count that is \
         not the sample's."
    );
    let (check, literal_check) = gate_member(&raw, "private static void CheckDotsGlesText(");
    for needle in [
        "foreach (var set in KindSets(path, DotsKeyword)) { \
         var info = pass.CompileVariant( UnityEditor.Rendering.ShaderType.Vertex, set, \
         UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android);",
        "if (fragment == null) { failures.Add(",
        "var loads = MostRowLoads(fragment); var expectedRows = ExpectedRows(path, set); \
         if (loads != expectedRows) { failures.Add(",
        "var faults = PrecisionFaults(fragment); \
         if (ProceduralShaders.Contains(Path.GetFileName(path))) { \
         foreach (var fault in faults) { failures.Add(",
        "var expected = DotsTextSets \
         .Where(row => row.Shader == Path.GetFileName(path)) \
         .Sum(row => row.Sets); if (read != expected) { failures.Add(",
    ] {
        assert!(
            check.contains(needle),
            "{GATE}'s CheckDotsGlesText does not contain `{needle}` outside its \
             comments."
        );
    }
    assert!(
        literal_check.contains("var fragment = GlesSection(text, \"#ifdef FRAGMENT\", null);"),
        "{GATE}'s CheckDotsGlesText does not read the fragment stage's text."
    );
    assert!(
        literal_check.contains(
            "continue; } var vertex = GlesSection(text, \"#ifdef VERTEX\", \"#ifdef FRAGMENT\"); \
             if (vertex == null || !ExtentIndexClamped(vertex)) { failures.Add( \
             $\"{name}: the extent load does not use an index clamped to row zero.\"); } \
             var loads = MostRowLoads(fragment);"
        ),
        "{GATE}'s CheckDotsGlesText does not check the extent index of every shader's vertex stage."
    );
    assert_runs_to_its_end("CheckDotsGlesText", &check);
    assert!(
        gate_member(&raw, "private static int ExpectedRows(")
            .1
            .contains("return RowsPerPath .Where(row => row.Program == ProgramOf(path, set)) .Sum(row => row.Rows);"),
        "{GATE}'s ExpectedRows is not the row of `RowsPerPath` for the program."
    );
    assert!(
        gate_member(&raw, "private static string ProgramOf(")
            .1
            .contains(
                "return set.FirstOrDefault( \
             word => word.StartsWith(OnlyKeywordPrefix, StringComparison.Ordinal)) \
             ?? (Path.GetFileName(path) == \"Text.shader\" ? \"glyph\" : \"general\");"
            ),
        "{GATE}'s ProgramOf does not name the program by its `DS_ONLY_*` keyword."
    );
    assert!(
        member("private static List<string[]> KindSets(").contains(
            "var sets = new List<string[]> { new[] { keyword } }; \
             foreach (var kind in DeclaredKeywords(path, KindKeywordPrefix)) { \
             sets.AddRange(sets.ConvertAll(set => set.Append(kind).ToArray())); } \
             return sets;"
        ),
        "{GATE}'s KindSets is not one keyword with every combination of the kind \
         keywords the shader declares."
    );
}

/// `just unity-editor` reads the GLES text of every procedural variant a
/// blended shader can draw with, and fails when either stage's text is absent
/// (story #1504).
///
/// Which buffers a stage declares and which temporaries it uses are decided by
/// the shader compiler, so no scan of the HLSL shows them. The gate asks for the
/// vertex stage alone, because Unity returns both GLES stages from it. **This
/// pins that the step runs and that its refusals are there to run.** It does not
/// run the editor, so it says nothing about the text itself.
#[test]
fn the_editor_gate_reads_the_compiled_gles_text() {
    let raw = read(GATE);
    let literals =
        package_gate::cs_scan::squeeze(&package_gate::cs_scan::blank_comments_only(&raw));
    for (needle, why) in [
        (
            "const string KindKeywordPrefix = \"DS_HAS_\";",
            "the kind keywords are not found by their prefix",
        ),
        (
            "const int MostVertexBuffers = 4;",
            "the vertex stage's storage buffers are not held to the four Vulkan \
             guarantees",
        ),
        (
            "GlesTextSets = { (\"Text.shader\", 3), (\"UnlitOverlay.shader\", 27), };",
            "the number of keyword sets each blended shader must be read under \
             is not every program the ordered path can draw with, and the general \
             one under the one-box keyword",
        ),
        (
            "const string OneClipKeyword = \"DS_ONE_CLIP_BOX\";",
            "the one-box programs are not found by their keyword",
        ),
        (
            "var oneBox = set.Contains(OneClipKeyword) && !loopsForOneBox; \
             if (vertexBuffers.Contains(\"_DsClipBoxes\") != oneBox)",
            "a vertex stage may read the clip boxes outside a one-box program, or \
             need not read them in one",
        ),
        (
            "const int MostLocations = 6; private const int MostOneClipLocations = 9;",
            "the interpolant locations are not held to six, and to nine with one \
             clip box",
        ),
        (
            "var needsScalars = program == \"general\" ||",
            "the scalars are not required of the general program",
        ),
        (
            "const string OnlyKeywordPrefix = \"DS_ONLY_\";",
            "the programs per kind are not found by their keywords' prefix",
        ),
        (
            "ProgramTextures = { (\"DS_ONLY_SOLID\", new string[0]), \
             (\"DS_ONLY_SQUARE\", new string[0]), \
             (\"DS_ONLY_LINEAR\", new[] { \"_DsGradientStrip\" }), \
             (\"DS_ONLY_RADIAL\", new[] { \"_DsGradientStrip\" }), \
             (\"DS_ONLY_ANGULAR\", new[] { \"_DsGradientStrip\" }), \
             (\"DS_ONLY_DIAMOND\", new[] { \"_DsGradientStrip\" }), \
             (\"DS_ONLY_STROKE\", new string[0]), \
             (\"glyph\", new[] { \"_DsAtlas\" }), };",
            "a solid or a stroke program may sample a texture, a gradient program \
             need not sample the strip alone, or a glyph program the atlas alone",
        ),
        (
            "ForeignBuffers = { (\"DS_ONLY_SOLID\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_SQUARE\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_LINEAR\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_RADIAL\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_ANGULAR\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_DIAMOND\", new[] { \"_DsGlyphs\", \"_DsStrokes\" }), \
             (\"DS_ONLY_STROKE\", new[] { \"_DsGlyphs\", \"_DsPaints\" }), \
             (\"glyph\", new[] { \"_DsPaints\", \"_DsStrokes\" }), };",
            "a program for one kind may read the table of another",
        ),
        (
            "vertexBuffers.Contains(\"_DsInstances\")",
            "the vertex stage's instance buffer is not looked for",
        ),
        (
            "set.Contains(\"DS_HAS_CLIPS\") || loopsForOneBox ? new[] { \"_DsClipBoxes\" } \
             : Array.Empty<string>();",
            "the storage buffers the fragment stage may read are not the clip \
             boxes with the clip loop and none without",
        ),
    ] {
        assert!(
            literals.contains(needle),
            "{GATE} does not contain `{needle}` outside its comments: {why}."
        );
    }

    let member = |signature: &str| gate_member(&raw, signature).0;
    let literal_check = gate_member(&raw, "private static void CheckGlesText(").1;
    for (needle, why) in [
        (
            "var vertex = GlesSection(text, \"#ifdef VERTEX\", \"#ifdef FRAGMENT\");",
            "the vertex stage's text is not separated from the fragment stage's",
        ),
        (
            "var fragment = GlesSection(text, \"#ifdef FRAGMENT\", null);",
            "the fragment stage's text is not read",
        ),
    ] {
        assert!(
            literal_check.contains(needle),
            "{GATE}'s CheckGlesText does not contain `{needle}` outside its \
             comments: {why}."
        );
    }
    let section = gate_member(&raw, "private static string GlesSection(").1;
    assert!(
        section.contains("return section.Contains(\"void main()\") ? section : null;"),
        "{GATE}'s GlesSection does not refuse a section with no `void main()`, so \
         an empty stage is read as one that declares nothing."
    );

    let run = member("public static void Run()");
    assert!(
        run.contains("if (declaresProcedural) { CheckGlesText(path, data, failures); }"),
        "{GATE}'s Run does not read the compiled GLES text of each shader that \
         declares the procedural keyword."
    );
    let check = member("private static void CheckGlesText(");
    for (needle, why) in [
        (
            "foreach (var set in OrderedSets(path))",
            "the sets are not the programs the ordered path can draw with",
        ),
        (
            "pass.CompileVariant( UnityEditor.Rendering.ShaderType.Vertex, set, \
             UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android)",
            "no set is compiled for GLES3x",
        ),
        (
            "if (vertex == null || fragment == null) { failures.Add(",
            "a set whose vertex or fragment text is absent does not fail the gate",
        ),
        (
            "if (!vertexBuffers.Contains(\"            \")) { failures.Add(",
            "a vertex stage that does not declare the instance buffer does not \
             fail the gate",
        ),
        (
            "if (vertexBuffers.Count > MostVertexBuffers) { failures.Add(",
            "a vertex stage that declares more storage buffers than Vulkan \
             guarantees does not fail the gate",
        ),
        (
            "var locations = InterpolantLocations(vertex); \
             var mostLocations = oneBox ? MostOneClipLocations : MostLocations; \
             if (locations > mostLocations) { failures.Add(",
            "a program with too many interpolant locations does not fail the gate",
        ),
        (
            "var vertexRows = MostRowLoads(vertex); \
             var expectedRows = ExpectedRows(path, set); \
             if (vertexRows != expectedRows) { failures.Add(",
            "a vertex stage that loads the rows of a kind the instance does not \
             have does not fail the gate",
        ),
        (
            "var foreign = ReadsOfAnotherKind( \
             program, vertexBuffers.Concat(fragmentBuffers)); \
             if (foreign.Count > 0) { failures.Add(",
            "a program for one kind that reads the table of another does not fail \
             the gate",
        ),
        (
            "var textures = SampledTextures(fragment); \
             foreach (var row in ProgramTextures.Where(row => row.Program == program)) { \
             if (!textures.SequenceEqual(row.Textures)) { failures.Add(",
            "a program for one kind that samples other textures than its own does \
             not fail the gate",
        ),
        (
            "var needsScalars = program == \"       \" || allowedBuffers.Length > 0; \
             if (FragmentReadsScalars(text) != needsScalars) { failures.Add(",
            "a program for one kind or for glyphs that tests the edge width for \
             every pixel, or a general program that does not, does not fail the gate \
             where the program has no clip loop",
        ),
        (
            "fragmentBuffers)}",
            "the buffers the fragment stage declares are not logged",
        ),
        (
            "var fragmentBuffers = StorageBuffers(fragment);",
            "the storage buffers the fragment stage declares are not read",
        ),
        (
            "if (!fragmentBuffers.SequenceEqual(allowedBuffers)) { failures.Add(",
            "a fragment stage that declares any other storage buffer does not \
             fail the gate",
        ),
        (
            "MediumpAssignments(fragment))}",
            "the values the fragment stage holds at 16 bits are not logged",
        ),
        (
            "var expected = GlesTextSets \
             .Where(row => row.Shader == Path.GetFileName(path)) \
             .Sum(row => row.Sets);",
            "the number of sets that must be read is not the stated one",
        ),
        (
            "if (read != expected) { failures.Add(",
            "a shader read under fewer keyword sets than it declares does not \
             fail the gate",
        ),
    ] {
        // The scan blanks string bodies to spaces and `squeeze` collapses them.
        let needle = package_gate::cs_scan::squeeze(needle);
        assert!(
            check.contains(&needle),
            "{GATE}'s CheckGlesText does not contain `{needle}` outside its \
             comments and strings: {why}."
        );
    }
    assert_runs_to_its_end("CheckGlesText", &check);

    let sets = gate_member(&raw, "private static List<string[]> OrderedSets(").1;
    assert!(
        sets.contains(
            "var sets = KindSets(path, ProceduralKeyword); \
             var onlys = DeclaredKeywords(path, OnlyKeywordPrefix); foreach (var only in onlys) { \
             sets.Add(new[] { ProceduralKeyword, only }); \
             sets.Add(new[] { ProceduralKeyword, \"DS_HAS_CLIPS\", only }); \
             sets.Add(new[] { ProceduralKeyword, OneClipKeyword, only }); } \
             sets.AddRange(OneClipSets(path)); return sets;"
        ),
        "{GATE}'s OrderedSets is not the general program with every combination of \
         the DS_HAS_* keywords and under the one-box keyword, and each kind's program \
         and the glyph's in the three clip states."
    );
    for (signature, needle) in [
        (
            "private static List<string[]> OneClipSets(",
            "var sets = new List<string[]> { new[] { ProceduralKeyword, OneClipKeyword } }; \
             foreach (var kind in DeclaredKeywords(path, KindKeywordPrefix) \
             .Where(k => k != \"DS_HAS_CLIPS\")) { \
             sets.Add(new[] { ProceduralKeyword, OneClipKeyword, kind }); } return sets;",
        ),
        (
            "private static bool LoopsForOneBox(",
            "return set.Contains(OneClipKeyword) && ProgramOf(path, set) == \"general\";",
        ),
    ] {
        assert!(
            gate_member(&raw, signature).1.contains(needle),
            "{GATE}'s `{signature}` does not contain `{needle}`."
        );
    }
    for (signature, needle) in [
        (
            "private static void CheckTextureSample(",
            "var textures = SampledTextures(string.Join(\"\\n\", TextureSample)); \
             if (!textures.SequenceEqual(TextureSampleNames)) { failures.Add(",
        ),
        (
            "private static void CheckLocationSample(",
            "var locations = InterpolantLocations(string.Join(\"\\n\", LocationSample)); \
             if (locations != LocationSampleCount) { failures.Add(",
        ),
        (
            "private static bool FragmentReadsScalars(",
            "var fragment = GlesSection(text, \"#ifdef FRAGMENT\", null); \
             return fragment != null && Regex.IsMatch(fragment, \"\\\\b_DsGlobals\\\\b\");",
        ),
        (
            "private static void CheckScalarsSamples(",
            "foreach (var (sample, expected) in ScalarsSamples) { \
             var reads = FragmentReadsScalars(string.Join(\"\\n\", sample)); \
             if (reads != expected) { failures.Add(",
        ),
        (
            "private static void CheckBufferSample(",
            "foreach (var (program, expected) in ForeignBuffers) { \
             var foreign = ReadsOfAnotherKind(program, buffers); \
             if (!foreign.SequenceEqual(expected)) { failures.Add(",
        ),
    ] {
        assert!(
            gate_member(&raw, signature).1.contains(needle),
            "{GATE}'s `{signature}` does not contain `{needle}`: a parser that finds \
             nothing does not fail the gate."
        );
    }

    let sample = gate_member(&raw, "private static void CheckBufferSample(").1;
    assert!(
        sample.contains(
            "var buffers = StorageBuffers(string.Join(\"\\n\", BufferSample)); \
             if (!buffers.SequenceEqual(BufferSampleNames)) { failures.Add("
        ),
        "{GATE}'s CheckBufferSample does not fail the gate for a list that is not \
         the sample's."
    );
}

/// `body`, the squeezed body of the gate's check `name`, has no `return`, and
/// one `continue`, for the keyword set whose text is absent and which has
/// already failed. Either one elsewhere leaves every needle in place and checks
/// nothing after it.
fn assert_runs_to_its_end(name: &str, body: &str) {
    assert!(
        !body.contains("return"),
        "{GATE}'s {name} returns before its end."
    );
    assert_eq!(
        body.matches("continue;").count(),
        1,
        "{GATE}'s {name} skips a keyword set other than one with no text."
    );
}

/// The gate fails for every value the compiled fragment stage can hold at 16
/// bits, and for a parser that no longer finds one (issue #1509).
///
/// The shader's correct report is empty, so the parser is run on two fixed
/// samples of GLES text as well, on every run of the gate. **This pins that both
/// steps run and reach `failures`**, and that the faulty sample and its report
/// have a sampler of each kind with no precision. What the parser finds in the
/// samples is checked by `just unity-editor`, which this does not run.
#[test]
fn the_editor_gate_refuses_a_16_bit_value() {
    let raw = read(GATE);
    for name in ["FaultySample =", "FaultySampleReport ="] {
        let text = gate_member(&raw, &format!("private static readonly string[] {name}")).1;
        for sampler in ["sampler2D", "samplerCube", "isampler2D", "usampler2D"] {
            assert!(
                text.contains(&format!(" uniform {sampler} _DsUnqualified")),
                "{GATE}'s `{name}` has no `{sampler}` without a precision."
            );
        }
    }
    for (signature, needle, why) in [
        (
            "private static void CheckGlesText(",
            "foreach (var fault in PrecisionFaults(fragment)) { failures.Add(",
            "a value the fragment stage can hold at 16 bits does not fail the gate",
        ),
        (
            "public static void Run()",
            "if (declaresProcedural) { CheckGlesText(path, data, failures); } } \
             CheckPrecisionSamples(failures);",
            "the precision check is not run on its fixed samples on every run, \
             directly after the shader loop",
        ),
        (
            "private static void CheckPrecisionSamples(",
            "foreach (var (sample, expected) in new[] { \
             (FaultySample, FaultySampleReport), \
             (CleanSample, Array.Empty<string>()), }) \
             { var report = PrecisionFaults(string.Join(\"\\n\", sample)); \
             if (!report.SequenceEqual(expected)) { failures.Add(",
            "a report on a sample that is not exactly the expected one does not \
             fail the gate",
        ),
    ] {
        let needle = package_gate::cs_scan::squeeze(needle);
        assert!(
            gate_member(&raw, signature).1.contains(&needle),
            "{GATE}'s `{signature}` does not contain `{needle}` outside its \
             comments: {why}."
        );
    }
}

/// The squeezed body of the editor gate's member whose signature is
/// `signature`: with comments and strings blanked, then with comments alone
/// blanked. The range comes from the first text, where a brace in a string
/// cannot move it, and is carried to the second in chars: both scanners keep
/// every char at its position, and neither keeps the bytes.
fn gate_member(raw: &str, signature: &str) -> (String, String) {
    let scanned = package_gate::cs_scan::blank_comments_and_strings(raw);
    let (start, end) = package_gate::cs_scan::member_body(&scanned, signature);
    let literals = package_gate::cs_scan::same_chars(
        &scanned,
        start..end + 1,
        &package_gate::cs_scan::blank_comments_only(raw),
    );
    (
        package_gate::cs_scan::squeeze(&scanned[start..=end]),
        package_gate::cs_scan::squeeze(&literals),
    )
}

/// A multi-byte character in a literal above the member does not move the text
/// `gate_member` returns.
///
/// Only a literal separates the two texts: one scan blanks it to one byte per
/// character and the other keeps it. A comment shrinks by the same amount in
/// both.
#[test]
fn a_multi_byte_literal_above_a_member_does_not_shift_its_text() {
    let raw = "// —\nconst string A = \"— é\";\nvoid M()\n{\n    Log(\"é {\");\n}\nvoid N() { }\n";
    let (scanned, literals) = gate_member(raw, "void M()");
    assert_eq!(scanned, "{ Log(\" \"); }");
    assert_eq!(literals, "{ Log(\"é {\"); }");
}

const HLSL: &str = "unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl";

/// `DsVertex` decodes an occlusion piece and places its quad by selection,
/// on both draw paths (story #1450).
///
/// **The decode is `row * 16 + grow bits`, with row 0 meaning the whole box**,
/// so the extent table is indexed by `row - 1`: dropping the `- 1` reads the
/// next piece's edges and still compiles. The signed index is clamped to zero
/// before loading, and the whole box uses its own edges. **The corner is selected,
/// not interpolated**: two pieces of one rect meet where one's `hi` is the other's
/// `lo`, and `lo + corner * (hi - lo)` reproduces `hi` only up to rounding. The
/// corner source is the mesh on the BatchRendererGroup path and
/// `DsProceduralCorner` on the `DASHSCENE_PROCEDURAL` path, and the selection
/// after it is shared by every program but the one for strokes. That one selects
/// among the eight corners of a ring, by `DsRingCorner`, and
/// `the_stroke_program_draws_a_ring_round_its_hole` in `fragment_reads.rs` pins
/// it. `just unity-render`'s seam and edge probes draw the
/// result on Metal; this text pins it for every API that gate does not run.
#[test]
fn ds_vertex_decodes_a_piece_and_selects_its_corners_on_both_paths() {
    let body = package_gate::hlsl_function(HLSL, "DsVaryings DsVertex(DsAttributes input)");
    for needle in [
        "uint piece = (uint)shade.w;",
        "int extentRow = max((int)(piece / DS_EXTENT_INDEX_SCALE) - 1, 0); \
         float4 edges = _DsExtents[extentRow]; if (piece != 0u) {",
        "uint grow = piece % DS_EXTENT_INDEX_SCALE;",
        "(grow & DS_GROW_LEFT) != 0u ? edges.x - margin : edges.x,",
        "(grow & DS_GROW_TOP) != 0u ? edges.y - margin : edges.y);",
        "(grow & DS_GROW_RIGHT) != 0u ? edges.z + margin : edges.z,",
        "(grow & DS_GROW_BOTTOM) != 0u ? edges.w + margin : edges.w);",
        "#ifdef DASHSCENE_PROCEDURAL float2 corner = DsProceduralCorner(input.vertexID); \
         #else float2 corner = input.positionOS.xy; #endif \
         float2 local = float2(corner.x > 0.5 ? hi.x : lo.x, corner.y > 0.5 ? hi.y : lo.y);",
    ] {
        assert!(
            body.contains(needle),
            "{HLSL}'s DsVertex no longer contains `{needle}` in code."
        );
    }
}

/// `BrgPainter.UnitQuad` and `DsProceduralCorner` hand `DsVertex` the same
/// corners, each exactly 0 or 1 on each axis.
///
/// **`DsVertex` selects an edge with `corner > 0.5`**, so a corner has to be
/// exactly 0 or 1: a quad centred on the origin (-0.5 .. 0.5) would select
/// `lo` for every corner and collapse every quad to a point. The procedural
/// variant rebuilds the mesh from the vertex id, so its six corners must be
/// the mesh's vertices taken in the mesh's index order, or the two paths
/// wind and place their quads differently.
#[test]
fn the_unit_quad_and_the_procedural_corner_agree_on_exact_corners() {
    const PAINTER: &str = "unity/com.driftsys.dashscene/Runtime/Engine/BrgPainter.cs";
    let painter = package_gate::cs_scan::blank_comments_and_strings(&read(PAINTER));
    let (s, e) = package_gate::cs_scan::member_body(&painter, "private static Mesh UnitQuad()");
    let body = package_gate::cs_scan::squeeze(&painter[s..=e]);

    let vertices: Vec<(f32, f32)> = body
        .split("new Vector3(")
        .skip(1)
        .map(|rest| {
            let args: Vec<f32> = rest[..rest.find(')').unwrap()]
                .split(',')
                .map(|a| {
                    a.trim()
                        .trim_end_matches('f')
                        .parse::<f32>()
                        .unwrap_or_else(|_| {
                            panic!("{PAINTER}'s UnitQuad vertex `{a}` is not a literal")
                        })
                })
                .collect();
            (args[0], args[1])
        })
        .collect();
    assert_eq!(
        vertices,
        [(0.0, 0.0), (1.0, 0.0), (1.0, 1.0), (0.0, 1.0)],
        "{PAINTER}'s UnitQuad is no longer the four exact corners of [0, 1] x [0, 1] \
         in this order."
    );
    let triangles: Vec<usize> = {
        let at = body
            .find("triangles = new[] {")
            .unwrap_or_else(|| panic!("{PAINTER}'s UnitQuad sets no triangle list"));
        let rest = &body[at + "triangles = new[] {".len()..];
        rest[..rest.find('}').unwrap()]
            .split(',')
            .map(|i| i.trim().parse().unwrap())
            .collect()
    };
    assert_eq!(triangles, [0, 1, 2, 0, 2, 3]);

    // The HLSL function, pinned as text and mirrored here: the mirror is only
    // as good as the pin, so a change to either fails one of the two asserts.
    let corner = package_gate::hlsl_function(HLSL, "float2 DsProceduralCorner(uint vertexId)");
    assert_eq!(
        corner,
        "float2 DsProceduralCorner(uint vertexId) { \
         uint q = vertexId < 3u ? vertexId : (vertexId == 3u ? 0u : vertexId - 2u); \
         return float2((q == 1u || q == 2u) ? 1.0 : 0.0, q >= 2u ? 1.0 : 0.0);",
        "{HLSL}'s DsProceduralCorner changed; this mirror must change with it."
    );
    for vertex_id in 0u32..6 {
        let q = if vertex_id < 3 {
            vertex_id
        } else if vertex_id == 3 {
            0
        } else {
            vertex_id - 2
        };
        let procedural = (
            if q == 1 || q == 2 { 1.0 } else { 0.0 },
            if q >= 2 { 1.0 } else { 0.0 },
        );
        assert_eq!(
            procedural, vertices[triangles[vertex_id as usize]],
            "vertex {vertex_id}: DsProceduralCorner and the mesh disagree"
        );
    }
}

#[test]
fn the_editor_gate_checks_the_extent_index() {
    let raw = read(GATE);
    let check = gate_member(&raw, "private static void CheckGlesText(").0;
    assert!(
        check.contains("if (!ExtentIndexClamped(vertex)) { failures.Add("),
        "editor gate does not check the extent index"
    );
    let samples = gate_member(&raw, "private static void CheckRowLoadSample(").1;
    assert!(
        !samples.contains("return"),
        "the fixed samples must all run"
    );
    for needle in [
        "const string clamp = \" u_xlati10 = max(u_xlati10, 0);\";",
        "if (!ExtentIndexClamped(clamp + load)) { failures.Add(",
        "\" u_xlati10 = int(u_xlatu10) + int(0xFFFFFFFFu);\" + load,",
        "\" u_xlati10 = max(u_xlati10, -1);\" + load,",
        "\" u_xlati11 = max(u_xlati10, 0);\" + load,",
        "const string other = \" u_xlati10 = u_xlati11;\";",
        "\" u_xlati10 = max(u_xlati10, 0u);\" + load,",
        "\" u_xlati10 = min(u_xlati10, 0);\" + load,",
        "clamp + other + load, clamp + \"\\n\" + other + load, \
         clamp + load + \"\\n\" + other + load, \
         other + load + \"\\n\" + clamp + load, clamp, }) \
         { if (ExtentIndexClamped(refused)) { failures.Add(",
    ] {
        assert!(
            samples.contains(needle),
            "editor gate does not run the extent index check on `{needle}`"
        );
    }
}

#[test]
fn extent_upload_reserves_row_zero() {
    const PAINTER: &str = "unity/com.driftsys.dashscene/Runtime/Engine/BrgPainter.cs";
    let raw = read(PAINTER);
    let upload = gate_member(&raw, "private static bool Upload(").0;
    let heap = gate_member(&raw, "private void UploadHeap()").0;
    assert!(
        !heap.contains("return"),
        "UploadHeap must reach every table"
    );
    assert!(
        heap.contains("_packer.StrokeFloats); _heapBindingPending |= Upload( ref _extentBuffer, ref _extentStaging, ref _uploadedExtentFloats, _packer.Extents, _packer.ExtentFloats);")
            && upload.starts_with(
                "{ var rows = Math.Max((floats + 3) / 4, 1); var reallocated = false; \
                 if (buffer == null || buffer.count < rows) {"
            ),
        "every frame must reserve at least one extent row, with no condition before it"
    );
    assert!(
        upload.contains("var capacity = Math.Max(buffer?.count ?? 0, 1);")
            && upload.contains("GraphicsBuffer.Target.Structured, capacity, 16)"),
        "the buffer must be created with a capacity of at least one row"
    );
}
