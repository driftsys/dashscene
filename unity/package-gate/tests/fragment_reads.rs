//! What the fragment stage gets from the instance row and from the paint,
//! stroke and glyph tables on the ordered draw path (story #1504).
//!
//! Every value of a `_DsInstances` row is constant over its instance, and so
//! are the two table rows its kind reads. The vertex stage reads them and passes
//! the values on as `nointerpolation` interpolants, and the fragment stage reads
//! none of those buffers. The shading computes from the same names on both draw
//! paths; only where their values come from differs.
//!
//! On the BatchRendererGroup path the fragment stage reads the tables itself,
//! and each arm of the shading reads the rows of its own kind only.
//!
//! **Text, so it says nothing about what the compiler keeps.** `just
//! unity-editor` reads the compiled GLES text, and fails where the fragment
//! stage declares any storage buffer but the clip boxes.

use package_gate::cs_scan::{
    blank_comments_and_strings, blank_comments_only, member_body, same_chars, squeeze,
};
use package_gate::{
    hlsl_code, hlsl_function, hlsl_function_signatures, hlsl_programs, hlsl_sources,
    properties_block, shader_sources,
};

const HLSL: &str = "unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl";
const VERTEX: &str = "DsVaryings DsVertex(DsAttributes input)";
const SHADE: &str = "float4 DsShade(DsVaryings input)";
const ROWS: &str = "DsRows DsFixedRows(uint kind, uint row)";
const SHADE_ROWS: &str = "DsRows DsShadeRows(DsVaryings input, uint kind, uint row)";

/// The functions of `HLSL` the fragment stage runs on the ordered path.
/// `every_function_is_checked_or_is_vertex_only` holds this list complete.
const FRAGMENT_FUNCTIONS: [&str; 5] = [
    SHADE,
    SHADE_ROWS,
    "float4 DsGradientColour(uint row, float4 handles, float4 frame, float4 bounds, float2 p)",
    "float3 DsMsdfSample(float4 rect, float4 quad, float2 half_texel, float2 p)",
    "float DsClipCoverage(uint offset, uint count, float2 p)",
];

/// The functions of `HLSL` the fragment stage does not run on the ordered path.
const VERTEX_FUNCTIONS: [&str; 4] = [
    "void DsLoad(uint instanceId)",
    "float2 DsProceduralCorner(uint vertexId)",
    ROWS,
    VERTEX,
];

/// The two shaders that draw on the ordered path, and their fragment stage.
const SHADERS: [&str; 2] = [
    "unity/com.driftsys.dashscene/Runtime/Resources/Dashscene/Text.shader",
    "unity/com.driftsys.dashscene/Runtime/Resources/Dashscene/UnlitOverlay.shader",
];
const STAGE: &str = "float4 DsFragmentStage(DsVaryings input)";

/// Every storage buffer the package's shading declares, with its type.
/// `every_storage_buffer_is_named_here` holds this list complete.
const BUFFERS: [(&str, &str); 6] = [
    ("StructuredBuffer<float4>", "_DsPaints"),
    ("StructuredBuffer<float4>", "_DsClipBoxes"),
    ("StructuredBuffer<float4>", "_DsStrokes"),
    ("StructuredBuffer<float4>", "_DsExtents"),
    ("StructuredBuffer<float4>", "_DsGlyphs"),
    ("StructuredBuffer<DsInstance>", "_DsInstances"),
];

/// The storage buffers Vulkan guarantees per stage, the minimum of
/// `maxPerStageDescriptorStorageBuffers`.
const MOST_VERTEX_BUFFERS: usize = 4;

/// The file, the signature and the squeezed body of everything the fragment
/// stage runs.
fn fragment_bodies() -> Vec<(&'static str, &'static str, String)> {
    let shared = FRAGMENT_FUNCTIONS.map(|signature| (HLSL, signature));
    let stages = SHADERS.map(|path| (path, STAGE));
    shared
        .into_iter()
        .chain(stages)
        .map(|(path, signature)| (path, signature, hlsl_function(path, signature)))
        .collect()
}

/// The code of every `.hlsl` and `.shader` the package ships, comments cut and
/// each `Properties` block removed: that block names per-instance members and
/// textures, and no stage compiles it.
fn shading_code() -> Vec<(String, String)> {
    let shaders = shader_sources();
    assert!(
        SHADERS
            .iter()
            .all(|shader| shaders.iter().any(|(path, _)| path == shader)),
        "the two shaders of the ordered path are not among the package's: {:?}",
        shaders.iter().map(|(path, _)| path).collect::<Vec<_>>()
    );
    hlsl_sources()
        .into_iter()
        .chain(shaders)
        .map(|(path, raw)| {
            let code = hlsl_code(&path, &raw);
            let code = match properties_block(&code) {
                Some(block) => code.replacen(&block, "", 1),
                None => code,
            };
            (path, code)
        })
        .collect()
}

/// The first `#ifdef DASHSCENE_PROCEDURAL` branch of a squeezed body, up to its
/// `#else`.
fn procedural_branch(body: &str) -> &str {
    body.split_once("#ifdef DASHSCENE_PROCEDURAL ")
        .and_then(|(_, rest)| rest.split_once(" #else "))
        .unwrap_or_else(|| panic!("no `#ifdef DASHSCENE_PROCEDURAL` with an `#else` in: {body}"))
        .0
}

/// A function added to the shading is named in one of the two lists, so a new
/// helper of `DsShade` cannot be left out of the scans below.
#[test]
fn every_function_is_checked_or_is_vertex_only() {
    let mut named = [&FRAGMENT_FUNCTIONS[..], &VERTEX_FUNCTIONS[..]].concat();
    let mut defined = hlsl_function_signatures(HLSL);
    named.sort_unstable();
    defined.sort_unstable();
    assert_eq!(
        defined, named,
        "{HLSL}'s functions are not exactly the ones named here. Put a new one in \
         `FRAGMENT_FUNCTIONS` unless the fragment stage never calls it."
    );
}

#[test]
fn the_fragment_stage_loads_no_instance_row() {
    for (path, signature, body) in fragment_bodies() {
        for read in ["DsLoad(", "_DsInstances", "_DsExtents"] {
            assert!(
                !body.contains(read),
                "{path}'s `{signature}` contains `{read}`: the fragment stage \
                 loads a row that only the vertex stage needs, for every pixel."
            );
        }
    }
}

/// The package's shading declares no storage buffer but `BUFFERS`, whatever the
/// name and the file.
///
/// The scans below look for the buffers by name, so a buffer they do not name is
/// one they cannot refuse. Every HLSL buffer type has `Buffer` in its name, and
/// so does a macro that stands for one.
#[test]
fn every_storage_buffer_is_named_here() {
    let mut declared: Vec<String> = shading_code()
        .iter()
        .flat_map(|(_, code)| code.lines())
        .filter(|line| line.contains("Buffer"))
        .map(squeeze)
        .collect();
    let mut named = BUFFERS.map(|(kind, name)| format!("{kind} {name};"));
    declared.sort_unstable();
    named.sort_unstable();
    assert_eq!(
        declared, named,
        "the package's shading names a buffer type other than in the declarations \
         of `BUFFERS`. Add a new buffer there, and to `BufferSample` of the editor \
         gate, after deciding which stage reads it."
    );
}

/// Each storage buffer is read by the one function named here, and the vertex
/// stage of the ordered path reads four with every keyword of its shader set.
///
/// Four is what Vulkan guarantees per stage. The vertex functions name five; the
/// stroke rows are compiled for a shader that declares `DS_HAS_STROKES` and the
/// glyph rows for the text class, and no shader has both.
#[test]
fn the_vertex_stage_reads_no_more_buffers_than_vulkan_guarantees() {
    let reader = |buffer: &str| match buffer {
        "_DsInstances" => "void DsLoad(uint instanceId)",
        "_DsExtents" => VERTEX,
        "_DsClipBoxes" => "float DsClipCoverage(uint offset, uint count, float2 p)",
        _ => ROWS,
    };
    for signature in hlsl_function_signatures(HLSL) {
        let body = hlsl_function(HLSL, &signature);
        for (_, buffer) in BUFFERS {
            assert_eq!(
                body.contains(buffer),
                signature == reader(buffer),
                "{HLSL}: `{}` must read `{buffer}` and no other function may. This \
                 is about `{signature}`.",
                reader(buffer)
            );
        }
    }
    for (path, code) in shading_code() {
        if !SHADERS.contains(&path.as_str()) {
            continue;
        }
        let compiled = |buffer: &str| match buffer {
            "_DsStrokes" => code.contains("DS_HAS_STROKES"),
            "_DsGlyphs" => code.contains("#define DASHSCENE_CLASS_TEXT"),
            _ => true,
        };
        let read = BUFFERS
            .iter()
            .filter(|(_, name)| VERTEX_FUNCTIONS.contains(&reader(name)) && compiled(name))
            .count();
        assert_eq!(
            read, MOST_VERTEX_BUFFERS,
            "{path}'s vertex stage reads {read} storage buffers on the ordered path."
        );
    }
}

/// The fixed sample of the editor gate's buffer parser has every buffer of
/// `BUFFERS`, and its expected list names each.
///
/// `just unity-editor` compares the parser with the list. A name absent from
/// both is one the parser can miss with that comparison green.
#[test]
fn the_editor_gates_sample_has_every_storage_buffer() {
    const GATE: &str = "unity/editor-compat/DashsceneEditorCompat.cs";
    let raw = std::fs::read_to_string(package_gate::root().join(GATE)).unwrap();
    // The range comes from the text with its strings blanked, where a brace in a
    // string cannot move it.
    let scanned = blank_comments_and_strings(&raw);
    let code = blank_comments_only(&raw);
    let member = |name: &str| {
        let signature = format!("private static readonly string[] {name}");
        let (start, end) = member_body(&scanned, &signature);
        same_chars(&scanned, start..end + 1, &code)
    };
    let sample = member("BufferSample =");
    let names = member("BufferSampleNames =");
    // The last is no buffer of the package, and has no `_Ds` in its name.
    for name in BUFFERS.map(|(_, name)| name).into_iter().chain(["ds_Tint"]) {
        assert!(
            sample.contains(&format!("buffer {name} {{")),
            "{GATE}'s BufferSample declares no `{name}`."
        );
        assert!(
            names.contains(&format!("\"{name}\"")),
            "{GATE}'s BufferSampleNames does not name `{name}`."
        );
    }
}

/// Each value crosses flat, is written from its own `_Ds*` name and is restored
/// to the same one.
///
/// **Exact, on all three sides.** Five of the six are 16 bytes wide, so a
/// value written from another name or restored from another interpolant can
/// compile, and an interpolated one is exact only up to rounding.
#[test]
fn the_varyings_carry_the_instance_row_flat() {
    let varyings = hlsl_function(HLSL, "struct DsVaryings");
    assert_eq!(
        procedural_branch(&varyings),
        "nointerpolation float4 quad : TEXCOORD2; \
         nointerpolation float4 corners : TEXCOORD3; \
         nointerpolation float opacity : TEXCOORD4; \
         nointerpolation uint4 paint : TEXCOORD5; \
         nointerpolation float4 row0 : TEXCOORD6; \
         nointerpolation float4 row1 : TEXCOORD7;",
        "{HLSL}'s procedural `DsVaryings` does not declare exactly the six \
         values the fragment stage needs from the instance row and its kind's \
         table, each `nointerpolation`."
    );

    let vertex = hlsl_function(HLSL, VERTEX);
    assert_eq!(
        procedural_branch(&vertex),
        "DsLoad(input.instanceID); DsVaryings output = (DsVaryings)0; \
         output.quad = _DsQuad; output.corners = _DsCorners; \
         output.opacity = _DsShade.x; output.paint = _DsPaint; \
         DsRows rows = DsFixedRows(_DsPaint.x, _DsPaint.y); \
         output.row0 = rows.row0; output.row1 = rows.row1;",
        "{HLSL}'s DsVertex does not write each flat value from its own name."
    );
    for name in ["quad", "corners", "opacity", "paint", "row0", "row1"] {
        assert_eq!(
            vertex.matches(&format!("output.{name}")).count(),
            1,
            "{HLSL}'s DsVertex names `output.{name}` other than where it writes \
             it in the procedural branch."
        );
    }

    let restore = format!(
        "{SHADE} {{ #ifdef DASHSCENE_PROCEDURAL \
         _DsQuad = input.quad; _DsCorners = input.corners; \
         _DsShade.x = input.opacity; _DsPaint = input.paint; \
         #else UNITY_SETUP_INSTANCE_ID(input); #endif "
    );
    let shade = hlsl_function(HLSL, SHADE);
    assert!(
        shade.starts_with(&restore),
        "{HLSL}'s DsShade does not restore each value from its own interpolant \
         before it reads anything: {}",
        &shade[..shade.len().min(restore.len())]
    );
}

/// How many times `body`, a squeezed body, assigns to `name` or to a part of it.
///
/// Every assignment operator counts, and `++` and `--` on either side. A value
/// written through an `out` argument is not seen, and neither is an assignment
/// through an index that holds an operator, as in `a[i + 1] = x`.
fn writes(body: &str, name: &str) -> usize {
    let part_of_a_name = |c: char| c.is_ascii_alphanumeric() || c == '_';
    body.match_indices(name)
        .filter(|(at, _)| {
            let (before, after) = (&body[..*at], &body[at + name.len()..]);
            if before.ends_with(|c| part_of_a_name(c) || c == '.')
                || after.starts_with(part_of_a_name)
            {
                return false;
            }
            let after = after
                .trim_start_matches(|c| part_of_a_name(c) || matches!(c, '.' | '[' | ']'))
                .trim_start();
            let operator = ["<<", ">>", "+", "-", "*", "/", "%", "&", "|", "^"]
                .into_iter()
                .find_map(|operator| after.strip_prefix(operator))
                .unwrap_or(after);
            (operator.starts_with('=') && !operator.starts_with("=="))
                || after.starts_with("++")
                || after.starts_with("--")
                || before.trim_end().ends_with("++")
                || before.trim_end().ends_with("--")
        })
        .count()
}

#[test]
fn an_assignment_is_told_from_a_read() {
    for written in [
        "a = 1;",
        "a.x = 1;",
        "a[0].x *= 2;",
        "a <<= 1u;",
        "a++;",
        "--a;",
        "x; a -= b;",
    ] {
        assert_eq!(writes(written, "a"), 1, "{written}");
    }
    for read in [
        "b = a;", "a == b", "a <= b", "a != b", "a * b", "b.a = 1;", "aa = 1;", "a - b",
    ] {
        assert_eq!(writes(read, "a"), 0, "{read}");
    }
}

/// Nothing the fragment stage runs changes a value after it crosses.
///
/// `the_varyings_carry_the_instance_row_flat` pins where `DsShade` restores each
/// value. A second assignment, to an interpolant, to a restored name or to one of
/// the locals taken from them, draws from another value with that text in place.
#[test]
fn the_fragment_stage_changes_no_value_that_crosses() {
    let restored = ["_DsQuad", "_DsCorners", "_DsShade", "_DsPaint"];
    let locals = ["quad", "paint", "aa", "kind", "row", "corners", "msdf"];
    for (path, signature, body) in fragment_bodies() {
        let in_shade = signature == SHADE;
        for name in restored.into_iter().chain(["input"]).chain(locals) {
            if !in_shade && locals.contains(&name) {
                continue;
            }
            // One restore or one declaration, both in `DsShade`.
            let expected = usize::from(in_shade && name != "input");
            assert_eq!(
                writes(&body, name),
                expected,
                "{path}'s `{signature}` assigns to `{name}` other than {expected} time(s)."
            );
        }
    }
}

/// One function reads the paint, stroke and glyph tables. The vertex stage calls
/// it on the ordered path and `DsShadeRows` on the BatchRendererGroup path, and
/// nothing else does.
#[test]
fn one_function_reads_the_fixed_rows() {
    let tables = ["_DsPaints", "_DsStrokes", "_DsGlyphs"];
    for signature in hlsl_function_signatures(HLSL) {
        let body = hlsl_function(HLSL, &signature);
        for table in tables {
            assert_eq!(
                body.contains(table),
                signature == ROWS,
                "{HLSL}: `{ROWS}` must read `{table}` and no other function may. \
                 This is about `{signature}`."
            );
        }
        let calls = body.matches("DsFixedRows(").count();
        let expected = [ROWS, VERTEX, SHADE_ROWS].contains(&signature.as_str());
        assert_eq!(
            calls,
            usize::from(expected),
            "{HLSL}'s `{signature}` names `DsFixedRows` {calls} time(s)."
        );
    }
    assert!(
        procedural_branch(&hlsl_function(HLSL, VERTEX)).contains("DsFixedRows("),
        "{HLSL}'s DsVertex does not call `DsFixedRows` in its procedural branch."
    );
    assert_eq!(
        hlsl_function(HLSL, SHADE_ROWS),
        format!(
            "{SHADE_ROWS} {{ #ifdef DASHSCENE_PROCEDURAL \
             DsRows rows; rows.row0 = input.row0; rows.row1 = input.row1; \
             return rows; \
             #else return DsFixedRows(kind, row); #endif"
        ),
        "{HLSL}'s DsShadeRows does not take each fixed row from its own \
         interpolant on the ordered path, or does not read the tables on the \
         BatchRendererGroup path alone."
    );
}

/// `DsShade` asks for a kind's rows inside the arm that draws that kind, and
/// names the kind as a constant.
///
/// On the BatchRendererGroup path the call reads the tables once per pixel. With
/// a call before the kind is known, or one with the kind as a variable, the
/// compiled code can load a gradient's two rows and a solid's one, and select.
/// **This pins the source only.** `just unity-editor` counts the loads in the
/// compiled text.
#[test]
fn each_arm_asks_for_its_own_kinds_rows() {
    let shade = hlsl_function(HLSL, SHADE);
    let arms = [
        "if (kind == DS_KIND_TEXT) { DsRows rows = DsShadeRows(input, DS_KIND_TEXT, row);",
        "float4 plainColour = DsShadeRows(input, DS_KIND_FILL_SOLID, row).row0; return ",
        "if (kind == DS_KIND_STROKE) { DsRows rows = DsShadeRows(input, DS_KIND_STROKE, row);",
        "if (kind == DS_KIND_FILL_GRADIENT) { \
         DsRows rows = DsShadeRows(input, DS_KIND_FILL_GRADIENT, row);",
        "else { colour = DsShadeRows(input, DS_KIND_FILL_SOLID, row).row0; }",
    ];
    for arm in arms {
        assert_eq!(
            shade.matches(arm).count(),
            1,
            "{HLSL}'s DsShade does not contain `{arm}` once: the rows of a kind \
             are not read in that kind's arm."
        );
    }
    assert_eq!(
        shade.matches("DsShadeRows(").count(),
        arms.len(),
        "{HLSL}'s DsShade asks for table rows outside the arms named here."
    );
}

/// Each kind reads two rows of its own table with that table's own stride and
/// base, and each arm of the shading takes the two in the same order.
///
/// **The whole function, exactly.** Every read is a `float4` from a
/// `StructuredBuffer<float4>`, so another table, another base, or the two rows
/// exchanged compiles and draws a wrong colour. A solid has one row, and reads
/// that row again for the second, which nothing reads.
///
/// **One pair of `_DsPaints` loads, with the row chosen before it.** With a pair
/// in each arm the compiled vertex stage does the loads of both arms and then
/// selects, so a solid's row number indexes the gradient rows and can pass the
/// end of the table. This pins the source; `just unity-editor` counts the loads
/// in the compiled vertex text.
#[test]
fn each_kind_reads_its_own_rows() {
    assert_eq!(
        hlsl_function(HLSL, ROWS),
        format!(
            "{ROWS} {{ DsRows rows; \
             #ifdef DASHSCENE_CLASS_TEXT if (kind == DS_KIND_TEXT) {{ \
             rows.row0 = _DsGlyphs[row * DS_GLYPH_WORDS]; \
             rows.row1 = _DsGlyphs[row * DS_GLYPH_WORDS + 1u]; }} else #endif \
             #if DS_HAS_STROKES if (kind == DS_KIND_STROKE) {{ \
             rows.row0 = _DsStrokes[row * DS_STROKE_WORDS]; \
             rows.row1 = _DsStrokes[row * DS_STROKE_WORDS + 1u]; }} else #endif \
             {{ uint first = (uint)_DsGlobals.y + row; uint next = 0u; \
             if (kind == DS_KIND_FILL_GRADIENT) {{ \
             first = (uint)_DsGlobals.z + row * DS_GRADIENT_WORDS; \
             next = 1u; }} \
             rows.row0 = _DsPaints[first]; rows.row1 = _DsPaints[first + next]; }} return rows;"
        ),
        "{HLSL}: a kind does not read its own two rows."
    );

    let shade = hlsl_function(HLSL, SHADE);
    for needle in [
        "DsShadeRows(input, DS_KIND_TEXT, row); colour = rows.row0; float4 msdf = rows.row1;",
        "DsShadeRows(input, DS_KIND_STROKE, row); \
         colour = rows.row0; float4 params = rows.row1;",
        "DsShadeRows(input, DS_KIND_FILL_GRADIENT, row); \
         colour = DsGradientColour(row, rows.row0, rows.row1, quad, input.local);",
    ] {
        assert!(
            shade.contains(needle),
            "{HLSL}'s DsShade does not contain `{needle}`: an arm does not take \
             its kind's rows in order."
        );
    }
}

/// The fragment stage reads no part of the instance row that does not cross.
///
/// `_DsPivot` and the last three components of `_DsShade` are not passed. A
/// read of one compiles on the ordered path and gives a value nothing set. The
/// row itself, `ds_Instance`, is refused because it reaches both without those
/// names.
#[test]
fn the_fragment_stage_reads_only_what_crosses() {
    for (path, signature, body) in fragment_bodies() {
        assert!(
            !body.contains("_DsPivot"),
            "{path}'s `{signature}` reads `_DsPivot`, which no interpolant carries."
        );
        assert!(
            !body.contains("ds_Instance"),
            "{path}'s `{signature}` names `ds_Instance`. Read a value by its `_Ds*` \
             name, which this scan checks."
        );
        for (at, name) in body.match_indices("_DsShade") {
            let member: String = body[at + name.len()..]
                .chars()
                .take_while(|c| c.is_alphanumeric() || matches!(c, '.' | '_'))
                .collect();
            assert_eq!(
                member, ".x",
                "{path}'s `{signature}` reads `_DsShade{member}`; only `_DsShade.x` \
                 crosses to the fragment stage."
            );
        }
    }
}

/// Nothing outside `HLSL` names the instance row, a part of it that does not
/// cross, or a storage buffer, and no macro does under another name.
///
/// The scans above read the functions of `HLSL` and the two `DsFragmentStage`s.
/// A helper in a `.shader`, or a `#define` of `_DsPivot.x`, gives the fragment
/// stage the same value under a name they do not look for. The seven macros
/// allowed here are the per-instance names themselves, on each draw path. `##`
/// is refused in a macro because it can build any of the names.
///
/// **Text again**: a value copied into a `static` variable of `HLSL` is not
/// followed.
#[test]
fn no_other_file_and_no_macro_reaches_the_instance_row_or_a_table() {
    let names = [
        "_DsPivot",
        "_DsShade",
        "ds_Instance",
        "DsLoad",
        "DsFixedRows",
        "_DsInstances",
        "_DsPaints",
        "_DsStrokes",
        "_DsGlyphs",
        "_DsExtents",
        "_DsClipBoxes",
    ];
    let mut macros = Vec::new();
    for (path, code) in shading_code() {
        if path != HLSL {
            for name in names {
                assert!(
                    !code.contains(name),
                    "{path} names `{name}` outside its `Properties` block. Only {HLSL} \
                     may, where the scans of this file read each use."
                );
            }
        }
        for line in code.replace("\\\n", " ").lines() {
            let Some(define) = line
                .trim()
                .strip_prefix('#')
                .and_then(|rest| rest.trim_start().strip_prefix("define"))
            else {
                continue;
            };
            if define.contains("##") || names.iter().any(|name| define.contains(name)) {
                macros.push(squeeze(define));
            }
        }
    }
    assert_eq!(
        macros,
        [
            "_DsShade UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsShade)",
            "_DsPivot UNITY_ACCESS_DOTS_INSTANCED_PROP(float4, _DsPivot)",
            "_DsQuad ds_Instance.Quad",
            "_DsCorners ds_Instance.Corners",
            "_DsShade ds_Instance.Shade",
            "_DsPivot ds_Instance.Pivot",
            "_DsPaint ds_Instance.Paint",
        ],
        "a macro other than the per-instance names reaches the instance row, a \
         table or a loader of them, so a read of it escapes the scans of this file."
    );
}

/// The package's macros define names of its own only, and it removes none.
///
/// The scans of this file look for names. A `#define` of one that the package
/// does not own, such as `TEXTURE2D_FLOAT` or a stage function, changes what a
/// correct line means and leaves the line as it was.
#[test]
fn no_macro_replaces_a_name_that_is_not_the_packages() {
    for (path, code) in shading_code() {
        for line in code.replace("\\\n", " ").lines() {
            let Some(directive) = line.trim().strip_prefix('#').map(str::trim_start) else {
                continue;
            };
            assert!(
                !directive.starts_with("undef"),
                "{path} has `{line}`, so a name means one thing above it and another below."
            );
            let Some(name) = directive.strip_prefix("define").map(str::trim_start) else {
                continue;
            };
            assert!(
                ["DS_", "DASHSCENE_", "_Ds"]
                    .iter()
                    .any(|own| name.starts_with(own)),
                "{path} has `{line}`, which defines a name that does not start as the \
                 package's macros do."
            );
        }
    }
}

/// Each shader of the ordered path has one program, whose entry points are the
/// two stage functions the test below pins, each defined once.
///
/// With a pragma that names another function, the pinned ones are never run.
#[test]
fn the_entry_points_are_the_pinned_stage_functions() {
    for (path, code) in shading_code() {
        if !SHADERS.contains(&path.as_str()) {
            continue;
        }
        assert_eq!(
            hlsl_programs(&code).len(),
            1,
            "{path} does not hold exactly one HLSLPROGRAM block."
        );
        let stages: Vec<String> = code
            .lines()
            .filter_map(|line| {
                let words: Vec<&str> = line
                    .trim()
                    .strip_prefix('#')?
                    .trim_start()
                    .strip_prefix("pragma")?
                    .split_whitespace()
                    .collect();
                [
                    "vertex", "fragment", "geometry", "hull", "domain", "surface",
                ]
                .contains(words.first()?)
                .then(|| words.join(" "))
            })
            .collect();
        assert_eq!(
            stages,
            ["vertex DsVertexStage", "fragment DsFragmentStage"],
            "{path}'s entry points are not the two stage functions."
        );
        for name in ["DsVertexStage(", "DsFragmentStage("] {
            assert_eq!(
                code.matches(name).count(),
                1,
                "{path} names `{name}` other than in one definition."
            );
        }
        assert!(
            !code.contains("include_with_pragmas"),
            "{path} takes pragmas from another file, which this test does not read."
        );
    }
}

/// The two stages of each shader of the ordered path add nothing to `DsVertex`
/// and `DsShade`.
///
/// **Exact.** The scans above pin what those two functions write and read, so a
/// wrapper that changes an interpolant between them, `row0` for `row1` or an
/// opacity of 1, would draw a wrong picture with every one of them green.
#[test]
fn the_stage_wrappers_pass_the_interpolants_through() {
    let vertex = "DsVaryings DsVertexStage(DsAttributes input)";
    let shades = [
        "return DsShade(input);",
        "float4 shaded = DsShade(input); return shaded;",
    ];
    for (path, shade) in SHADERS.into_iter().zip(shades) {
        assert_eq!(
            hlsl_function(path, vertex),
            format!("{vertex} {{ return DsVertex(input);"),
            "{path}'s vertex stage does more than return what `DsVertex` wrote."
        );
        assert_eq!(
            hlsl_function(path, STAGE),
            format!("{STAGE} : SV_Target {{ {shade}"),
            "{path}'s fragment stage does more than return `DsShade` of its input."
        );
    }
}

/// `_DsGradientStrip` and `_DsAtlas` each have one declaration, as
/// `TEXTURE2D_FLOAT`, so every draw path and every shader that has the texture
/// uses it (issue #1509). All four shaders have the strip, and `Text.shader`
/// alone has the atlas.
///
/// Every use of each name in code is the declaration or a sample. So a second
/// declaration under another keyword, a `TEXTURE2D`, a `Texture2D<half4>` and a
/// macro are all refused, and a comment that quotes the correct line counts for
/// nothing.
#[test]
fn each_sampled_texture_is_declared_once_at_full_precision() {
    for name in ["_DsGradientStrip", "_DsAtlas"] {
        let mut declarations = 0;
        for (path, code) in shading_code() {
            let code = squeeze(&code);
            for (at, _) in code.match_indices(name) {
                let (before, after) = (&code[..at], &code[at + name.len()..]);
                let part_of_a_name = |c: char| c.is_ascii_alphanumeric() || c == '_';
                if before.ends_with(part_of_a_name) || after.starts_with(part_of_a_name) {
                    continue;
                }
                if before.ends_with("SAMPLE_TEXTURE2D_LOD(")
                    || before.ends_with("SAMPLE_TEXTURE2D_LOD( ")
                {
                    continue;
                }
                let declared = before
                    .strip_suffix("TEXTURE2D_FLOAT(")
                    .is_some_and(|rest| !rest.ends_with(part_of_a_name))
                    && after.starts_with(");");
                assert!(
                    declared,
                    "{path} names `{name}` other than in `TEXTURE2D_FLOAT({name});` or a \
                     sample of it. Another declaration can hold the sample, and a \
                     document coordinate beside it, at 16 bits."
                );
                declarations += 1;
            }
        }
        assert_eq!(
            declarations, 1,
            "`TEXTURE2D_FLOAT({name});` is declared {declarations} time(s) in code, not once."
        );
    }
}
