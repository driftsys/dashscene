//! What the fragment stage gets from the instance row and from the paint,
//! stroke and glyph tables on the ordered draw path (story #1504).
//!
//! Every value of a `_DsInstances` row is constant over its instance, and so
//! are the two table rows its kind reads. The vertex stage reads them and
//! computes every shading value that is constant over the quad or linear in the
//! position. The first cross as `nointerpolation` interpolants, and the second
//! are interpolated. The fragment stage reads none of those buffers, and calls
//! the per-pixel parts of `Sdf.hlsl` only.
//!
//! On the BatchRendererGroup path the fragment stage reads the tables itself and
//! calls the whole functions of `Sdf.hlsl`, and each arm of the shading reads
//! the rows of its own kind only.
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
const RING_CORNER: &str = "float3 DsRingCorner(uint vertexId)";
const ROWS: &str = "DsRows DsFixedRows(uint kind, uint row)";
const ORDERED_SHADE: &str = "float4 DsShadeOrdered(DsVaryings input)";
const GRADIENT_T: &str = "float DsGradientT(uint shape, float2 at, float2 tolerance)";
const ANGULAR_TOLERANCE: &str = "float2 DsAngularTolerance(DsHandles handles)";
const SCALED_DISTANCE: &str = "float DsScaledDistance(float d)";
const KIND: &str = "uint DsKind(uint tag)";
const CLIP: &str = "float DsClipCoverage(uint offset, uint count, float2 p)";
const CLIP_BOX: &str = "DsClipBox DsClipBoxAt(uint row)";
const ATLAS_MAP: &str =
    "DsAtlasMap DsMsdfMap(float4 rect, float4 quad, float2 half_texel, float2 p)";
const ATLAS_TEXEL: &str = "float3 DsMsdfTexel(float2 uv, float4 limits)";
const STRIP_ROW: &str = "float DsStripRow(uint row)";
const STRIP_COLOUR: &str = "float4 DsStripColour(float t, float v)";
const HANDLES: &str = "DsHandles DsGradientHandles(float4 handles, float4 frame, float4 bounds)";

/// The functions of `HLSL` the fragment stage runs on the ordered path, beside
/// `SHADE`, whose ordered branch is one call. The vertex stage runs `KIND` too,
/// and in a program for one clip box it runs `CLIP_BOX` in place of the fragment
/// stage.
/// `every_function_is_named_with_the_stage_that_runs_it` holds the three lists
/// complete.
const FRAGMENT_FUNCTIONS: [&str; 8] = [
    ORDERED_SHADE,
    KIND,
    GRADIENT_T,
    SCALED_DISTANCE,
    STRIP_COLOUR,
    ATLAS_TEXEL,
    CLIP,
    CLIP_BOX,
];

/// The functions of `HLSL` the vertex stage runs on the ordered path.
const VERTEX_FUNCTIONS: [&str; 9] = [
    "void DsLoad(uint instanceId)",
    "float2 DsProceduralCorner(uint vertexId)",
    RING_CORNER,
    ROWS,
    HANDLES,
    ANGULAR_TOLERANCE,
    STRIP_ROW,
    ATLAS_MAP,
    VERTEX,
];

/// The functions of `HLSL` that run on the BatchRendererGroup path alone, in the
/// fragment stage.
const BRG_FUNCTIONS: [&str; 3] = [
    SHADE,
    "float4 DsGradientColour(uint row, float4 handles, float4 frame, float4 bounds, float2 p)",
    "float3 DsMsdfSample(float4 rect, float4 quad, float2 half_texel, float2 p)",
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
/// stage runs on the ordered path.
fn fragment_bodies() -> Vec<(&'static str, &'static str, String)> {
    let shared = FRAGMENT_FUNCTIONS.map(|signature| (HLSL, signature));
    let stages = SHADERS.map(|path| (path, STAGE));
    shared
        .into_iter()
        .chain(stages)
        .map(|(path, signature)| (path, signature, hlsl_function(path, signature)))
        .chain([(HLSL, SHADE, {
            let shade = hlsl_function(HLSL, SHADE);
            ordered_branches(&shade).0.to_owned()
        })])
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

/// The two branches of the one `#if DS_ORDERED` of a squeezed body: the ordered
/// path's and the BatchRendererGroup path's.
///
/// A conditional inside a branch is part of that branch, so the `#else` and the
/// `#endif` taken are the ones at the outer level.
fn ordered_branches(body: &str) -> (&str, &str) {
    const OPEN: &str = "#if DS_ORDERED ";
    assert_eq!(
        body.matches(OPEN).count(),
        1,
        "not one `#if DS_ORDERED` in: {body}"
    );
    let rest = body.split_once(OPEN).unwrap().1;
    let (split, end) = conditional_end(rest);
    let split = split.unwrap_or_else(|| panic!("no `#else` in: {body}"));
    (
        rest[..split].trim(),
        rest[split + "#else".len()..end].trim(),
    )
}

/// Where the `#else` and the `#endif` of the conditional that `rest` is inside of
/// begin. Those of a conditional within it are passed over.
fn conditional_end(rest: &str) -> (Option<usize>, usize) {
    let mut depth = 0;
    let mut otherwise = None;
    for (at, _) in rest.match_indices('#') {
        let directive = &rest[at..];
        if directive.starts_with("#if") {
            depth += 1;
        } else if depth > 0 {
            depth -= usize::from(directive.starts_with("#endif"));
        } else if directive.starts_with("#else") {
            otherwise = Some(at);
        } else if directive.starts_with("#endif") {
            return (otherwise, at);
        }
    }
    panic!("a conditional never closes in: {rest}")
}

/// The parts of `DsVertex` that a draw path or a program has alone, squeezed.
struct VertexParts {
    /// What the ordered path computes before it chooses the corner.
    first: String,
    /// What the stroke program computes in place of the quad's corner.
    ring: String,
    /// What the ordered path computes after the rotation.
    ordered: String,
    /// What the BatchRendererGroup path writes in place of `ordered`.
    brg: String,
}

/// `DsVertex`'s two `#if DS_ORDERED` and the `#if DS_DRAWS_A_RING` between them.
fn vertex_parts() -> VertexParts {
    let vertex = hlsl_function(HLSL, VERTEX);
    let parts: Vec<&str> = vertex.split("#if DS_ORDERED ").collect();
    assert_eq!(
        parts.len(),
        3,
        "{HLSL}'s DsVertex does not have two `#if DS_ORDERED`: {vertex}"
    );
    let (otherwise, end) = conditional_end(parts[1]);
    assert_eq!(otherwise, None, "the first `#if DS_ORDERED` has an `#else`");
    let placed = &parts[1][end..];
    let ring = placed
        .strip_prefix("#endif #if DS_DRAWS_A_RING ")
        .unwrap_or_else(|| panic!("{HLSL}'s DsVertex does not choose the ring next: {placed}"));
    let last = format!("#if DS_ORDERED {}", parts[2]);
    let (ordered, brg) = ordered_branches(&last);
    VertexParts {
        first: parts[1][..end].trim().to_owned(),
        ring: ring[..conditional_end(ring).0.expect("an `#else`")]
            .trim()
            .to_owned(),
        ordered: ordered.to_owned(),
        brg: brg.to_owned(),
    }
}

#[test]
fn a_branch_ends_at_its_own_directive() {
    let body = "a #if DS_ORDERED b #if X c #else d #endif e #else f #ifdef Y g #endif #endif h";
    assert_eq!(
        ordered_branches(body),
        ("b #if X c #else d #endif e", "f #ifdef Y g #endif")
    );
}

/// `DS_ORDERED` is 1 exactly where `DASHSCENE_PROCEDURAL` is set.
///
/// The scans of this file read the branches of `#if DS_ORDERED`, so with another
/// definition they would read text that the ordered path does not compile.
#[test]
fn the_ordered_macro_follows_the_procedural_keyword() {
    let raw = std::fs::read_to_string(package_gate::root().join(HLSL)).unwrap();
    let code = squeeze(&hlsl_code(HLSL, &raw));
    assert!(
        code.contains(
            "#ifdef DASHSCENE_PROCEDURAL #define DS_ORDERED 1 #else #define DS_ORDERED 0 #endif"
        ),
        "{HLSL} does not define `DS_ORDERED` from `DASHSCENE_PROCEDURAL` alone."
    );
    assert_eq!(code.matches("#define DS_ORDERED").count(), 2);
}

/// A function added to the shading is named in one of the three lists, so a new
/// helper of `DsShadeOrdered` cannot be left out of the scans below.
#[test]
fn every_function_is_named_with_the_stage_that_runs_it() {
    let mut named = [
        &FRAGMENT_FUNCTIONS[..],
        &VERTEX_FUNCTIONS[..],
        &BRG_FUNCTIONS[..],
    ]
    .concat();
    let mut defined = hlsl_function_signatures(HLSL);
    named.sort_unstable();
    defined.sort_unstable();
    assert_eq!(
        defined, named,
        "{HLSL}'s functions are not exactly the ones named here. Put a new one in \
         `FRAGMENT_FUNCTIONS` unless the fragment stage of the ordered path never \
         calls it."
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
/// stage of the ordered path reads four with every keyword of its shader set but
/// the one for one clip box.
///
/// Four is what Vulkan guarantees per stage. The vertex functions name five; the
/// stroke rows are compiled for a shader that declares `DS_HAS_STROKES` or
/// `DS_ONLY_STROKE`, and the glyph rows for the text class, and no shader has
/// both. A program for one kind reads fewer, which `just unity-editor` shows.
/// With one clip box the kind is a constant, so the program reads one kind's
/// table and the clip boxes are the fourth buffer. That gate counts those too.
#[test]
fn the_vertex_stage_reads_no_more_buffers_than_vulkan_guarantees() {
    let reader = |buffer: &str| match buffer {
        "_DsInstances" => "void DsLoad(uint instanceId)",
        "_DsExtents" => VERTEX,
        "_DsClipBoxes" => CLIP_BOX,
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
            "_DsStrokes" => code.contains("DS_HAS_STROKES") || code.contains("DS_ONLY_STROKE"),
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

/// The most interpolant locations a program of the ordered path uses: without
/// clip code, with one clip box, and with the loop.
const MOST_LOCATIONS: [usize; 3] = [5, 8, 6];

/// What is linear in the position is interpolated, what is constant over the
/// quad is flat, and `DsVertex` computes each from its own source.
///
/// **Exact, on both sides.** Most members are 16 bytes wide, so a value written
/// from another one can compile. A constant that is interpolated is exact only
/// up to rounding, and a linear value that is flat draws one value over the
/// whole quad.
#[test]
fn the_varyings_carry_what_the_vertex_stage_computes() {
    let varyings = hlsl_function(HLSL, "struct DsVaryings");
    let (members, _) = ordered_branches(&varyings);
    let (shared, clipped) = members.split_once("#if DS_CLIP_LOOP ").unwrap();
    let (looped, one_box) = clipped.split_once("#elif DS_CLIP_BOX ").unwrap();
    let locations = |text: &str| text.matches("TEXCOORD").count();
    assert_eq!(
        [
            locations(shared),
            locations(shared) + locations(one_box),
            locations(shared) + locations(looped),
        ],
        MOST_LOCATIONS,
        "{HLSL}'s ordered `DsVaryings` has another number of locations in one of \
         the three clip states."
    );
    assert_eq!(
        members,
        "float4 position : TEXCOORD0; \
         nointerpolation float4 box : TEXCOORD1; \
         nointerpolation float4 radii : TEXCOORD2; \
         nointerpolation float4 colour : TEXCOORD3; \
         nointerpolation uint4 paint : TEXCOORD4; \
         #if DS_CLIP_LOOP float2 placed : TEXCOORD5; \
         #elif DS_CLIP_BOX float2 clipPosition : TEXCOORD5; \
         nointerpolation float2 clipHalfSize : TEXCOORD6; \
         nointerpolation float4 clipRadii : TEXCOORD7; #endif",
        "{HLSL}'s ordered `DsVaryings` does not declare exactly the interpolated \
         and the flat values the fragment stage needs."
    );
    let vertex = hlsl_function(HLSL, VERTEX);
    let VertexParts {
        first,
        ordered,
        brg,
        ..
    } = vertex_parts();
    assert_eq!(
        first,
        "uint4 paint = _DsPaint; \
         uint kind = DsKind(paint.x); \
         float4 corners = _DsCorners; \
         DsRows rows = DsFixedRows(kind, paint.y); \
         float2 halfSize = quad.zw * 0.5; \
         float4 clamped = clamp_radii(halfSize, corners); \
         float2 band = float2(0.0, 0.0); \
         #if DS_DRAWS_STROKES if (kind == DS_KIND_STROKE) { \
         band = stroke_band(rows.row1.x, rows.row1.y); } #endif",
        "{HLSL}'s DsVertex does not take the instance's rows, its clamped radii and \
         its stroke's band before it chooses the corner."
    );
    assert_eq!(
        ordered,
        "float width = _DsGlobals.x > 0.0 ? _DsGlobals.x : 1.0; \
         float4 position = float4(0.0, 0.0, 0.0, 0.0); \
         float4 box = float4(0.0, 0.0, 0.0, 0.0); \
         float4 radii; \
         float4 colour = float4(rows.row0.rgb, rows.row0.a * shade.x); \
         uint shape = 0u; \
         #ifdef DASHSCENE_CLASS_TEXT if (kind == DS_KIND_TEXT) { \
         float4 msdf = rows.row1; \
         float2 scale = msdf.xy; \
         float4 rect = float4(corners.xy * scale, corners.zw * scale); \
         DsAtlasMap map = DsMsdfMap(rect, quad, 0.5 * scale, local); \
         position.xy = map.uv; radii = map.limits; box.z = msdf.z; \
         if (msdf.w == 0.0) { colour.a = 0.0; } } else #endif { \
         position.xy = (local - (quad.xy + halfSize)) / width; \
         box.xy = halfSize / width; \
         radii = clamped / width; \
         #if DS_DRAWS_STROKES if (kind == DS_KIND_STROKE) { \
         box.zw = band / width; } #endif \
         if (kind == DS_KIND_FILL_GRADIENT) { \
         DsHandles handles = DsGradientHandles(rows.row0, rows.row1, quad); \
         position.zw = gradient_local( local, handles.origin, handles.primary, handles.secondary); \
         shape = (uint)rows.row1.z; box.z = DsStripRow(paint.y); \
         colour = float4(DsAngularTolerance(handles), 0.0, shade.x); } } \
         output.position = position; output.box = box; output.radii = radii; \
         output.colour = colour; output.paint = uint4(paint.x, shape, paint.zw); \
         #if DS_CLIP_LOOP output.placed = placed; \
         #elif DS_CLIP_BOX DsClipBox clipBox = DsClipBoxAt(paint.z); \
         output.clipPosition = (placed - clipBox.centre) / width; \
         output.clipHalfSize = clipBox.halfSize / width; \
         output.clipRadii = clamp_radii(clipBox.halfSize, clipBox.corners) / width; #endif",
        "{HLSL}'s DsVertex does not compute each value that crosses from its own \
         source."
    );
    assert_eq!(brg, "output.local = local; output.placed = placed;");
    for name in [
        "position",
        "box",
        "radii",
        "colour",
        "paint",
        "placed",
        "clipPosition",
        "clipHalfSize",
        "clipRadii",
    ] {
        let written = format!("output.{name} =");
        assert_eq!(
            ordered.matches(&written).count(),
            1,
            "{HLSL}'s DsVertex does not write `output.{name}` once on the ordered path."
        );
        assert_eq!(
            vertex.matches(&written).count(),
            1 + brg.matches(&written).count(),
            "{HLSL}'s DsVertex writes `output.{name}` outside its `#if DS_ORDERED`."
        );
    }
}

/// Vertex `vertex_id` of `DsRingCorner`: which corner of a rectangle it is, and
/// whether the rectangle is the hole. The test below pins the text it mirrors.
fn ring_corner(vertex_id: u32) -> ((bool, bool), bool) {
    // `DsProceduralCorner`, which `procedural_variant.rs` pins and mirrors too.
    let unit = |v: u32| {
        let q = if v < 3 {
            v
        } else if v == 3 {
            0
        } else {
            v - 2
        };
        (q == 1 || q == 2, q >= 2)
    };
    let (along, inward) = unit(vertex_id % 6);
    let q = (vertex_id / 6 + u32::from(along)) % 4;
    ((q == 1 || q == 2, q >= 2), inward)
}

/// The stroke program draws a ring of four trapezoids round the hole that
/// `stroke_hole_inset` reports, and the 24 corners cover the ring once.
///
/// **The hole's three inputs are held by this text alone.** With a depth that is
/// too large the hole does not open: the picture is the same, and only the GPU time
/// shows it. The radii before `clamp_radii` give another depth only for a box that
/// has no hole with either, so no picture shows that.
///
/// **Each hole edge stops at the centre of the box**, so a box too small for a hole
/// has an empty one and not one that is turned inside out. It is then clamped to the
/// outer rectangle, which for an occlusion piece is a part of the box.
///
/// **Two triangles meet in an edge with the same two corners in both**, and each
/// corner has one position. So the GPU gives a pixel on that edge to one of them.
/// That a GPU computes equal positions for equal expressions is a premise here.
/// `just unity-render` draws the ring on Metal, at 64 angles.
#[test]
fn the_stroke_program_draws_a_ring_round_its_hole() {
    let raw = std::fs::read_to_string(package_gate::root().join(HLSL)).unwrap();
    let code = squeeze(&hlsl_code(HLSL, &raw));
    let chosen = "#if DS_ORDERED && DS_ONLY_STROKE \
                  #define DS_DRAWS_A_RING 1 #else #define DS_DRAWS_A_RING 0 #endif";
    assert!(
        code.contains(chosen),
        "{HLSL} does not contain `{chosen}`: a program that is drawn with six vertices \
         has the ring, or the stroke program does not."
    );
    assert_eq!(code.matches("#define DS_DRAWS_A_RING").count(), 2);
    assert_eq!(
        vertex_parts().ring,
        "float depth = stroke_hole_inset(band.x, clamped, _DsGlobals.x); \
         float2 centre = quad.xy + halfSize; \
         float2 holeLo = clamp(min(quad.xy + depth.xx, centre), lo, hi); \
         float2 holeHi = clamp(max(quad.xy + quad.zw - depth.xx, centre), lo, hi); \
         float3 corner = DsRingCorner(input.vertexID); \
         float2 low = corner.z > 0.5 ? holeLo : lo; \
         float2 high = corner.z > 0.5 ? holeHi : hi; \
         float2 local = float2(corner.x > 0.5 ? high.x : low.x, corner.y > 0.5 ? high.y : low.y);",
        "{HLSL}'s DsVertex does not place the ring between the outer rectangle and the \
         hole of `stroke_hole_inset`."
    );
    assert_eq!(
        calls(&hlsl_function(HLSL, VERTEX), "stroke_hole_inset"),
        1,
        "{HLSL}'s DsVertex takes the hole's depth outside the stroke program."
    );
    assert_eq!(
        hlsl_function(HLSL, RING_CORNER),
        format!(
            "{RING_CORNER} {{ float2 at = DsProceduralCorner(vertexId % 6u); \
             uint q = (vertexId / 6u + (at.x > 0.5 ? 1u : 0u)) % 4u; \
             return float3((q == 1u || q == 2u) ? 1.0 : 0.0, q >= 2u ? 1.0 : 0.0, at.y);"
        ),
        "{HLSL}'s DsRingCorner changed; the mirror of this test must change with it."
    );

    // An outer rectangle and a hole that is not in its middle.
    let place = |((right, lower), hole): ((bool, bool), bool)| -> (f64, f64) {
        let (x, y) = if hole {
            ((2.0, 7.0), (1.0, 4.0))
        } else {
            ((0.0, 10.0), (0.0, 6.0))
        };
        (if right { x.1 } else { x.0 }, if lower { y.1 } else { y.0 })
    };
    let corners: Vec<_> = (0..24).map(ring_corner).collect();
    let side = |a: (f64, f64), b: (f64, f64), p: (f64, f64)| {
        (b.0 - a.0) * (p.1 - a.1) - (b.1 - a.1) * (p.0 - a.0)
    };

    // How many of the eight triangles have each edge, by its two corners. The unit
    // quad's triangles, (0, 0), (1, 0), (1, 1) and (0, 0), (1, 1), (0, 1), have a
    // positive `side` too.
    let mut edges = std::collections::BTreeMap::new();
    for triangle in corners.chunks(3) {
        let at = [0, 1, 2].map(|i| place(triangle[i]));
        assert!(
            side(at[0], at[1], at[2]) > 0.0,
            "the triangle {triangle:?} is wound unlike the unit quad's, or has no area"
        );
        for i in 0..3 {
            let (a, b) = (triangle[i], triangle[(i + 1) % 3]);
            *edges.entry((a.min(b), a.max(b))).or_insert(0) += 1;
        }
    }
    for corner in [(false, false), (true, false), (true, true), (false, true)] {
        assert_eq!(
            edges.get(&((corner, false), (corner, true))),
            Some(&2),
            "two trapezoids do not share the edge from the corner {corner:?} of the \
             outer rectangle to the same corner of the hole"
        );
    }
    // The four shared edges and the four diagonals are in two triangles each. The
    // outer rectangle's four sides and the hole's four are in one.
    let mut uses: Vec<i32> = edges.values().copied().collect();
    uses.sort_unstable();
    assert_eq!(uses, [1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2]);

    // The steps put no point on an edge.
    for x in (0..100).map(|i| f64::from(i) * 0.1 + 0.0137) {
        for y in (0..60).map(|i| f64::from(i) * 0.1 + 0.0291) {
            let covering = corners
                .chunks(3)
                .filter(|triangle| {
                    let at = [0, 1, 2].map(|i| place(triangle[i]));
                    (0..3).all(|i| side(at[i], at[(i + 1) % 3], (x, y)) > 0.0)
                })
                .count();
            let in_the_hole = x > 2.0 && x < 7.0 && y > 1.0 && y < 4.0;
            assert_eq!(
                covering,
                usize::from(!in_the_hole),
                "the point ({x}, {y}) is in {covering} triangle(s) of the ring"
            );
        }
    }
}

/// How many times `body` calls `function`. A longer name that ends with it, as
/// `stroke_coverage` ends with `coverage`, is another function.
fn calls(body: &str, function: &str) -> usize {
    body.match_indices(&format!("{function}("))
        .filter(|(at, _)| !body[..*at].ends_with(|c: char| c.is_ascii_alphanumeric() || c == '_'))
        .count()
}

/// The fragment stage of the ordered path calls the per-pixel parts of
/// `Sdf.hlsl`, and the vertex stage the per-corner parts (story #1504).
///
/// `DsClipCoverage` is the one exception. Its loop has no constant length, so it
/// computes each box from the table and calls the whole functions, as both paths
/// did before. With one clip box the vertex stage calls the per-corner part of
/// the same distance, and the fragment stage the two per-pixel parts.
#[test]
fn the_ordered_fragment_stage_only_evaluates() {
    let per_corner = ["clamp_radii", "stroke_band", "gradient_local"];
    let whole = [
        "rounded_box_sdf",
        "stroke_coverage",
        "gradient_linear_t",
        "gradient_radial_t",
        "gradient_angular_t",
        "gradient_diamond_t",
    ];
    let shade = hlsl_function(HLSL, SHADE);
    let (ordered, brg) = ordered_branches(&shade);
    assert_eq!(
        ordered, "return DsShadeOrdered(input);",
        "{HLSL}'s DsShade does more on the ordered path than call `DsShadeOrdered`."
    );
    assert_eq!(calls(brg, "DsShadeOrdered"), 0);

    let bodies = fragment_bodies();
    for (path, signature, body) in &bodies {
        for name in per_corner.into_iter().chain(whole) {
            let expected = usize::from(*signature == CLIP && name == "rounded_box_sdf");
            assert_eq!(
                calls(body, name),
                expected,
                "{path}'s `{signature}` calls `{name}` other than {expected} time(s): \
                 a value that is constant or linear over the quad is computed for \
                 every pixel."
            );
        }
        for other in VERTEX_FUNCTIONS.into_iter().chain(BRG_FUNCTIONS) {
            let name = other
                .split('(')
                .next()
                .unwrap()
                .split(' ')
                .next_back()
                .unwrap();
            if other == SHADE {
                continue;
            }
            assert_eq!(
                calls(&body[body.find('{').unwrap_or(0)..], name),
                0,
                "{path}'s `{signature}` calls `{name}`, which the fragment stage of \
                 the ordered path does not run."
            );
        }
    }
    // `rounded_box_sdf_clamped`: the shape's own call, the one with zero radii that
    // replaces it in the square program, and the one clip box's. Each gradient
    // part: the call in the program of its type, and the one in the general program.
    for (part, expected) in [
        ("rounded_box_sdf_clamped", 3),
        ("coverage_ramp", 2),
        ("stroke_band_coverage", 1),
        ("msdf_coverage", 1),
        ("gradient_linear_from_local", 2),
        ("gradient_radial_from_local", 2),
        ("gradient_angular_snapped_from_local", 2),
        ("gradient_diamond_from_local", 2),
    ] {
        let count: usize = bodies.iter().map(|(_, _, body)| calls(body, part)).sum();
        assert_eq!(
            count, expected,
            "the ordered fragment stage calls `{part}` {count} time(s)."
        );
    }
    // `clamp_radii`: the shape's and the one clip box's. The stroke program's ring
    // and its shading take one result, so there is no other call.
    let vertex = hlsl_function(HLSL, VERTEX);
    for (part, expected) in per_corner.into_iter().zip([2, 1, 1]) {
        assert_eq!(
            calls(&vertex, part),
            expected,
            "{HLSL}'s DsVertex does not call `{part}` {expected} time(s) on the ordered path."
        );
    }

    // Each arm reads the parts of an interpolant its own kind wrote.
    assert_eq!(
        hlsl_function(HLSL, ORDERED_SHADE),
        format!(
            "{ORDERED_SHADE} {{ uint kind = DsKind(input.paint.x); float4 colour = input.colour; \
             float shape; \
             #ifdef DASHSCENE_CLASS_TEXT if (kind == DS_KIND_TEXT) {{ \
             shape = msdf_coverage(DsMsdfTexel(input.position.xy, input.radii), input.box.z); \
             }} else #endif {{ \
             #if DS_ONLY_SQUARE \
             float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, \
             float4(0.0, 0.0, 0.0, 0.0)); \
             #else \
             float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, input.radii); \
             #endif \
             #if DS_DRAWS_STROKES if (kind == DS_KIND_STROKE) {{ \
             shape = stroke_band_coverage( \
             DsScaledDistance(d - input.box.w), DsScaledDistance(d - input.box.z)); \
             }} else #endif {{ shape = coverage_ramp(DsScaledDistance(d)); }} \
             if (kind == DS_KIND_FILL_GRADIENT) {{ \
             float t = DsGradientT(input.paint.y, input.position.zw, colour.xy); \
             float4 stop = DsStripColour(t, input.box.z); \
             colour = float4(stop.rgb, stop.a * colour.a); }} }} \
             #if DS_CLIP_LOOP \
             shape *= DsClipCoverage(input.paint.z, input.paint.w, input.placed); \
             #elif DS_CLIP_BOX float past = rounded_box_sdf_clamped( \
             input.clipPosition, input.clipHalfSize, input.clipRadii); \
             shape *= coverage_ramp(DsScaledDistance(past)); #endif \
             return float4(colour.rgb, colour.a * shape);"
        ),
        "{HLSL}'s DsShadeOrdered does not shade each kind from its own values."
    );
    // The angular part jumps by a whole ramp where `y` changes sign, so it is
    // the one that takes the tolerance.
    assert_eq!(
        hlsl_function(HLSL, GRADIENT_T),
        format!(
            "{GRADIENT_T} {{ \
             #if DS_ONLY_LINEAR return gradient_linear_from_local(at); \
             #elif DS_ONLY_RADIAL return gradient_radial_from_local(at); \
             #elif DS_ONLY_ANGULAR return gradient_angular_snapped_from_local(at, tolerance); \
             #elif DS_ONLY_DIAMOND return gradient_diamond_from_local(at); \
             #else float t; \
             [branch] if (shape == DS_GRADIENT_ANGULAR) {{ \
             t = gradient_angular_snapped_from_local(at, tolerance); }} \
             else if (shape == DS_GRADIENT_RADIAL) {{ t = gradient_radial_from_local(at); }} \
             else if (shape == DS_GRADIENT_DIAMOND) {{ t = gradient_diamond_from_local(at); }} \
             else {{ t = gradient_linear_from_local(at); }} return t; #endif"
        ),
        "{HLSL}'s DsGradientT does not evaluate each parameterization's own part, or \
         the program of one gradient type evaluates another type's."
    );
}

/// The per-pixel parts of `Sdf.hlsl` do no per-corner work themselves.
///
/// The test above holds what the package's own shading calls. A part that calls
/// `clamp_radii` draws the same picture, because a second clamp changes nothing,
/// and computes it for every pixel. So this follows the calls inside the
/// generated file.
///
/// **A division stands for the clamp written out in place**, in the one part
/// whose per-corner half is a clamp. `rounded_box_sdf_clamped` has none.
#[test]
fn the_per_pixel_parts_do_no_per_corner_work() {
    const PER_PIXEL: [&str; 9] = [
        "rounded_box_sdf_clamped",
        "coverage_ramp",
        "coverage",
        "stroke_band_coverage",
        "msdf_coverage",
        "gradient_linear_from_local",
        "gradient_radial_from_local",
        "gradient_angular_snapped_from_local",
        "gradient_diamond_from_local",
    ];
    let functions: Vec<(String, String)> = hlsl_function_signatures(package_gate::HLSL_PATH)
        .into_iter()
        .map(|signature| {
            let name = signature.split('(').next().unwrap();
            let name = name.split(' ').next_back().unwrap().to_owned();
            let text = hlsl_function(package_gate::HLSL_PATH, &signature);
            let body = text[text.find('{').unwrap()..].to_owned();
            (name, body)
        })
        .collect();
    let body_of = |name: &str| {
        &functions
            .iter()
            .find(|(defined, _)| defined == name)
            .unwrap_or_else(|| panic!("{} has no `{name}`", package_gate::HLSL_PATH))
            .1
    };
    for part in PER_PIXEL {
        let mut reached = vec![part.to_owned()];
        let mut at = 0;
        while at < reached.len() {
            let body = body_of(&reached[at]);
            for (name, _) in &functions {
                if calls(body, name) > 0 && !reached.contains(name) {
                    reached.push(name.clone());
                }
            }
            at += 1;
        }
        for name in ["clamp_radii", "stroke_band", "gradient_local"] {
            assert!(
                !reached.iter().any(|called| called == name),
                "{}'s `{part}` reaches `{name}` through {reached:?}: a value that is \
                 constant or linear over the quad is computed for every pixel.",
                package_gate::HLSL_PATH
            );
        }
    }
    assert!(
        !body_of("rounded_box_sdf_clamped").contains('/'),
        "{}'s `rounded_box_sdf_clamped` divides, which only the radius clamp needs.",
        package_gate::HLSL_PATH
    );
}

/// A `DS_ONLY_*` keyword makes the kind a constant, on the ordered path alone, and
/// `DS_ONLY_STROKE` compiles the stroke arms without `DS_HAS_STROKES`. The text
/// class makes it a constant there without a keyword. The keyword of a gradient
/// type also chooses the part that `DsGradientT` evaluates, which
/// `the_ordered_fragment_stage_only_evaluates` pins.
///
/// Both stages take the kind from `DsKind`, which the bodies pinned above show, so
/// the compiler removes the arms of the other kinds from both. The names of the
/// keywords are held to the pragma by `kind_set_keywords.rs`. **They occur in no
/// other place but `DS_ONE_GRADIENT`, `DS_DRAWS_STROKES`, `DS_DRAWS_A_RING`,
/// `DS_GENERAL`, `DsGradientT` and `DsShadeOrdered`.** The first four test `DS_ORDERED` too, and
/// the BatchRendererGroup path does not call `DsGradientT` and does not compile
/// `DsShadeOrdered`, so no keyword changes that path.
#[test]
fn a_kind_keyword_makes_the_kind_a_constant_on_the_ordered_path_alone() {
    assert_eq!(
        hlsl_function(HLSL, KIND),
        format!(
            "{KIND} {{ \
             #if DS_ORDERED && (DS_ONLY_SOLID || DS_ONLY_SQUARE) \
             return DS_KIND_FILL_SOLID; \
             #elif DS_ONE_GRADIENT return DS_KIND_FILL_GRADIENT; \
             #elif DS_ORDERED && DS_ONLY_STROKE return DS_KIND_STROKE; \
             #elif DS_ORDERED && defined(DASHSCENE_CLASS_TEXT) return DS_KIND_TEXT; \
             #else return tag; #endif"
        ),
        "{HLSL}'s DsKind does not give each keyword's own kind, the glyph kind in \
         the text class, and the instance's kind in every other program."
    );
    let raw = std::fs::read_to_string(package_gate::root().join(HLSL)).unwrap();
    let code = squeeze(&hlsl_code(HLSL, &raw));
    let strokes = "#if DS_HAS_STROKES || (DS_ORDERED && DS_ONLY_STROKE) \
                   #define DS_DRAWS_STROKES 1 #else #define DS_DRAWS_STROKES 0 #endif";
    assert!(
        code.contains(strokes),
        "{HLSL} does not contain `{strokes}`: the stroke program has no stroke arm, \
         or a kind keyword changes the BatchRendererGroup path."
    );
    assert_eq!(code.matches("#define DS_DRAWS_STROKES").count(), 2);
    let gradient = "#if DS_ORDERED \
                    && (DS_ONLY_LINEAR || DS_ONLY_RADIAL || DS_ONLY_ANGULAR || DS_ONLY_DIAMOND) \
                    #define DS_ONE_GRADIENT 1 #else #define DS_ONE_GRADIENT 0 #endif";
    assert!(
        code.contains(gradient),
        "{HLSL} does not contain `{gradient}`: the program of a gradient type does not \
         have the gradient arm alone, or its keyword changes the BatchRendererGroup path."
    );
    assert_eq!(code.matches("#define DS_ONE_GRADIENT").count(), 2);
    assert_eq!(
        code.matches("DS_ONLY_").count(),
        17,
        "{HLSL} names a `DS_ONLY_*` keyword outside `DsKind`, `DS_ONE_GRADIENT`, \
         `DS_DRAWS_STROKES`, `DS_DRAWS_A_RING`, `DS_GENERAL`, `DsGradientT` and \
         `DsShadeOrdered`."
    );
}

/// The clip code is chosen by the clip keywords on the ordered path, and a clip
/// box is read by one function for the loop and for the one-box program.
///
/// Two macros choose it, `DS_CLIP_BOX` and `DS_CLIP_LOOP`, and the ordered
/// branches that the tests above pin test those. `DS_ONE_CLIP_BOX` occurs in the
/// two definitions. **It occurs nowhere else**, and each use is behind
/// `DS_ORDERED`, so it does not change the BatchRendererGroup path.
///
/// **The general program of the overlay, `DS_GENERAL`, takes the loop under that
/// keyword too.** With `DS_HAS_STROKES` its vertex stage reads four storage buffers
/// already. No material draws with the combination, but a player ships it.
#[test]
fn one_function_reads_a_clip_box_for_the_loop_and_for_the_one_box_program() {
    assert_eq!(
        hlsl_function(HLSL, CLIP_BOX),
        format!(
            "{CLIP_BOX} {{ DsClipBox clipBox; \
             float4 bounds = _DsClipBoxes[row * DS_CLIP_WORDS]; \
             clipBox.corners = _DsClipBoxes[row * DS_CLIP_WORDS + 1u]; \
             clipBox.halfSize = bounds.zw * 0.5; \
             clipBox.centre = bounds.xy + clipBox.halfSize; return clipBox;"
        ),
        "{HLSL}'s DsClipBoxAt does not read the two rows of one clip box."
    );
    assert_eq!(
        hlsl_function(HLSL, CLIP),
        format!(
            "{CLIP} {{ #if DS_CLIP_LOOP float cover = 1.0; \
             for (uint i = 0u; i < count; i = i + 1u) {{ \
             DsClipBox clipBox = DsClipBoxAt(offset + i); \
             float d = rounded_box_sdf(p - clipBox.centre, clipBox.halfSize, clipBox.corners); \
             cover = min(cover, coverage(d, _DsGlobals.x)); }} return cover; \
             #else return 1.0; #endif"
        ),
        "{HLSL}'s DsClipCoverage is not the smallest coverage of the instance's boxes."
    );
    let raw = std::fs::read_to_string(package_gate::root().join(HLSL)).unwrap();
    let code = squeeze(&hlsl_code(HLSL, &raw));
    for (chosen, what) in [
        (
            "#if DS_ORDERED && DS_ONE_CLIP_BOX && !DS_GENERAL \
             #define DS_CLIP_BOX 1 #else #define DS_CLIP_BOX 0 #endif",
            "a program that draws every kind can read a clip box in the vertex stage, \
             as a fifth storage buffer",
        ),
        (
            "#if DS_HAS_CLIPS || (DS_ORDERED && DS_ONE_CLIP_BOX && !DS_CLIP_BOX) \
             #define DS_CLIP_LOOP 1 #else #define DS_CLIP_LOOP 0 #endif",
            "a program with clip boxes to test has no clip code",
        ),
    ] {
        assert!(
            code.contains(chosen),
            "{HLSL} does not contain `{chosen}`: {what}."
        );
    }
    assert_eq!(code.matches("DS_ONE_CLIP_BOX").count(), 2);
    assert_eq!(code.matches("DS_HAS_CLIPS").count(), 1);
    assert_eq!(code.matches("#define DS_CLIP_BOX").count(), 2);
    assert_eq!(code.matches("#define DS_CLIP_LOOP").count(), 2);
}

/// The angular ramp's snap is 1/64 of the edge width, in the units of the handle
/// frame, and zero for an edge width of zero or less.
///
/// `gradient_local` gives the units, so the frame's arithmetic is not repeated.
/// **No picture gate shows a wrong fraction**: a far smaller one draws the same
/// picture on a GPU that interpolates more exactly than the target's.
#[test]
fn the_angular_tolerance_is_a_fraction_of_a_pixel_in_the_handle_frame() {
    assert_eq!(
        hlsl_function(HLSL, ANGULAR_TOLERANCE),
        format!(
            "{ANGULAR_TOLERANCE} {{ \
             float edge = max(_DsGlobals.x, 0.0); \
             float2 across = gradient_local( \
             handles.origin + float2(edge, 0.0), \
             handles.origin, handles.primary, handles.secondary); \
             float2 down = gradient_local( \
             handles.origin + float2(0.0, edge), \
             handles.origin, handles.primary, handles.secondary); \
             return sqrt(across * across + down * down) / 64.0;"
        ),
        "{HLSL}'s DsAngularTolerance is not 1/64 of the edge width along each axis \
         of the handle frame."
    );
}

/// Both paths place a gradient's handles and sample its strip through the same
/// two functions, so a wrong one draws every gradient wrong on both.
#[test]
fn both_paths_read_a_gradient_with_the_same_two_functions() {
    assert_eq!(
        hlsl_function(HLSL, HANDLES),
        format!(
            "{HANDLES} {{ DsHandles axes; \
             axes.origin = bounds.xy + handles.xy * bounds.zw; \
             axes.primary = bounds.xy + handles.zw * bounds.zw; \
             axes.secondary = bounds.xy + frame.xy * bounds.zw; return axes;"
        )
    );
    assert_eq!(
        hlsl_function(HLSL, STRIP_COLOUR),
        format!(
            "{STRIP_COLOUR} {{ return SAMPLE_TEXTURE2D_LOD( \
             _DsGradientStrip, sampler_DsGradientStrip, float2(t, v), 0);"
        )
    );
}

/// On the ordered path an edge width of zero or less gives a hard edge, and the
/// general program alone tests for it.
///
/// `BrgPainter.EdgeWidth` is a public float. A division by it gives an infinity
/// or a NaN at zero, and turns the shape inside out below zero. The vertex stage
/// then divides by one, and the fragment stage of the general program takes the
/// coverage of a zero width from `coverage`. `DrawRouting.CutRuns` gives a frame
/// of such a width to that program, which `unity/ffi-check` executes, so the test
/// is not in the programs that every other frame draws with. `just unity-render`
/// draws one frame at a width of zero. It is not in CI, and this text is.
#[test]
fn an_edge_width_of_zero_or_less_is_a_hard_edge_on_the_ordered_path() {
    assert_eq!(
        hlsl_function(HLSL, SCALED_DISTANCE),
        format!(
            "{SCALED_DISTANCE} {{ \
             #if DS_GENERAL return _DsGlobals.x > 0.0 ? d : 0.5 - coverage(d, 0.0); \
             #else return d; #endif"
        ),
        "{HLSL}'s DsScaledDistance does not give the ramps of the general program the \
         distance whose coverage is that of a zero edge width, or another program \
         tests the width for every pixel."
    );
    let raw = std::fs::read_to_string(package_gate::root().join(HLSL)).unwrap();
    let code = squeeze(&hlsl_code(HLSL, &raw));
    let general = "#if DS_ORDERED && defined(DASHSCENE_CLASS_UNLIT_OVERLAY) \
                   && !(DS_ONLY_SOLID || DS_ONLY_SQUARE || DS_ONE_GRADIENT || DS_ONLY_STROKE) \
                   #define DS_GENERAL 1 #else #define DS_GENERAL 0 #endif";
    assert!(
        code.contains(general),
        "{HLSL} does not contain `{general}`: the program that `DrawRouting.CutRuns` \
         gives a frame of zero edge width to is not the one that tests for it."
    );
    assert_eq!(code.matches("#define DS_GENERAL").count(), 2);
    let ordered = vertex_parts().ordered;
    assert!(ordered.starts_with("float width = _DsGlobals.x > 0.0 ? _DsGlobals.x : 1.0; "));
    assert_eq!(
        (
            ordered.matches("_DsGlobals.x").count(),
            ordered.matches("/ width").count()
        ),
        (2, 7),
        "{HLSL}'s DsVertex divides by an edge width that can be zero."
    );
    // Every argument of the two ramps passes through the guard.
    let shade = hlsl_function(HLSL, ORDERED_SHADE);
    assert_eq!(calls(&shade, "DsScaledDistance"), 4);
    for guarded in [
        "coverage_ramp(DsScaledDistance(d))",
        "coverage_ramp(DsScaledDistance(past))",
        "stroke_band_coverage( DsScaledDistance(d - input.box.w), \
         DsScaledDistance(d - input.box.z))",
    ] {
        assert!(
            shade.contains(guarded),
            "{HLSL}'s DsShadeOrdered does not contain `{guarded}`."
        );
    }
}

/// `DsMsdfSample` is the composition of the two parts the ordered path calls in
/// two stages, so the glyph's mapping is written once.
#[test]
fn both_paths_map_a_glyph_with_the_same_two_functions() {
    let sample = BRG_FUNCTIONS[2];
    assert_eq!(
        hlsl_function(HLSL, sample),
        format!(
            "{sample} {{ DsAtlasMap map = DsMsdfMap(rect, quad, half_texel, p); \
             return DsMsdfTexel(map.uv, map.limits);"
        )
    );
    assert_eq!(
        hlsl_function(HLSL, ATLAS_MAP),
        format!(
            "{ATLAS_MAP} {{ DsAtlasMap map; float2 t = (p - quad.xy) / quad.zw; \
             map.uv = float2(rect.x + t.x * rect.z, rect.y + rect.w - t.y * rect.w); \
             float2 lo = rect.xy + half_texel; \
             float2 hi = rect.xy + rect.zw - half_texel; \
             map.limits = float4(min(lo, hi), max(lo, hi)); return map;"
        )
    );
    assert_eq!(
        hlsl_function(HLSL, ATLAS_TEXEL),
        format!(
            "{ATLAS_TEXEL} {{ uv = clamp(uv, limits.xy, limits.zw); \
             return SAMPLE_TEXTURE2D_LOD(_DsAtlas, sampler_DsAtlas, uv, 0).rgb;"
        )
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
/// A second assignment, to an interpolant or to one of the locals taken from
/// them, draws from another value. On the ordered path the fragment stage has
/// only its input; on the BatchRendererGroup path `DsShade` has the per-instance
/// names and the locals it copies them to.
#[test]
fn the_fragment_stage_changes_no_value_that_crosses() {
    for (path, signature, body) in fragment_bodies() {
        assert_eq!(
            writes(&body, "input"),
            0,
            "{path}'s `{signature}` assigns to an interpolant."
        );
    }
    let instanced = ["_DsQuad", "_DsCorners", "_DsShade", "_DsPaint", "input"];
    let locals = ["quad", "paint", "aa", "kind", "row", "corners", "msdf"];
    for signature in BRG_FUNCTIONS {
        let body = hlsl_function(HLSL, signature);
        for name in instanced {
            assert_eq!(
                writes(&body, name),
                0,
                "{HLSL}'s `{signature}` assigns to `{name}`."
            );
        }
    }
    let shade = hlsl_function(HLSL, SHADE);
    for name in locals {
        assert_eq!(
            writes(&shade, name),
            1,
            "{HLSL}'s DsShade assigns to `{name}` other than where it declares it."
        );
    }
}

/// One function reads the paint, stroke and glyph tables. The vertex stage calls
/// it on the ordered path and `DsShade` on the BatchRendererGroup path, and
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
        let expected = [ROWS, VERTEX, SHADE].contains(&signature.as_str());
        assert_eq!(
            body.contains("DsFixedRows("),
            expected,
            "{HLSL}'s `{signature}` must name `DsFixedRows`: {expected}."
        );
    }
    let vertex = hlsl_function(HLSL, VERTEX);
    assert_eq!(calls(&vertex, "DsFixedRows"), 1);
    assert_eq!(
        calls(&vertex_parts().first, "DsFixedRows"),
        1,
        "{HLSL}'s DsVertex does not call `DsFixedRows` on the ordered path alone, \
         before it chooses the corner."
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
        "if (kind == DS_KIND_TEXT) { DsRows rows = DsFixedRows(DS_KIND_TEXT, row);",
        "float4 plainColour = DsFixedRows(DS_KIND_FILL_SOLID, row).row0; return ",
        "if (kind == DS_KIND_STROKE) { DsRows rows = DsFixedRows(DS_KIND_STROKE, row);",
        "if (kind == DS_KIND_FILL_GRADIENT) { \
         DsRows rows = DsFixedRows(DS_KIND_FILL_GRADIENT, row);",
        "else { colour = DsFixedRows(DS_KIND_FILL_SOLID, row).row0; }",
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
        shade.matches("DsFixedRows(").count(),
        arms.len(),
        "{HLSL}'s DsShade asks for table rows outside the arms named here."
    );
}

/// The BatchRendererGroup branch keeps the terms listed here: how it multiplies
/// the coverage, the opacity and the alpha, and how it takes a shape and a gradient
/// from their own values.
///
/// The lit classes draw with this branch, and no gate holds its colours to a
/// tolerance. Each needle is one term, so that the message names what is missing.
///
/// **It holds the terms it lists and no others**, so a wrong term that is not in
/// the list passes. The glyph arm is one known omission: an `if (true)` in place of its test of
/// `msdf.w` passes this test. No painter draws glyphs with this branch: every
/// glyph run draws on the ordered path.
#[test]
fn the_batch_renderer_group_branch_keeps_the_listed_terms() {
    let shade = hlsl_function(HLSL, SHADE);
    let brg = ordered_branches(&shade).1;
    let gradient = hlsl_function(HLSL, BRG_FUNCTIONS[1]);
    for (body, needle, what) in [
        (
            brg,
            "shape * DsClipCoverage(paint.z, paint.w, input.placed)",
            "the clip's coverage does not multiply the shape's",
        ),
        (
            brg,
            "input.placed) * _DsShade.x;",
            "the node's opacity does not multiply the coverage",
        ),
        (
            brg,
            "float plainCover = coverage(plainD, aa) * _DsShade.x;",
            "the node's opacity does not multiply a plain fill's coverage",
        ),
        (
            brg,
            "kind == DS_KIND_FILL_SOLID && paint.w == 0u &&",
            "a clipped fill takes the plain fill's return, which has no clip",
        ),
        (
            brg,
            "&& all(_DsCorners == 0.0))",
            "a rounded fill takes the plain fill's return, which has square corners",
        ),
        (
            brg,
            "input.local - (quad.xy + plainHalf), plainHalf,",
            "a plain fill is not placed about the centre of its box",
        ),
        (
            brg,
            "return float4(plainColour.rgb, plainColour.a * plainCover);",
            "a plain fill's own alpha does not multiply its coverage",
        ),
        (
            brg,
            "return float4(colour.rgb, colour.a * cover);",
            "the paint's own alpha does not multiply the coverage",
        ),
        (
            brg,
            "{ shape = coverage(d, aa); if (kind == DS_KIND_FILL_GRADIENT)",
            "a fill does not take its coverage from the distance to its box",
        ),
        (
            brg,
            "float2 plainHalf = quad.zw * 0.5;",
            "a plain fill does not have half the size of its box",
        ),
        (
            brg,
            "float2 halfSize = quad.zw * 0.5;",
            "the shape does not have half the size of its box",
        ),
        (
            brg,
            "float d = rounded_box_sdf(input.local - centre, halfSize, _DsCorners);",
            "the shape does not have the corners of its node",
        ),
        (
            brg,
            "float2 centre = quad.xy + halfSize;",
            "the shape is not placed about the centre of its box",
        ),
        (
            &gradient,
            "else { t = gradient_linear_t(p, axes.origin, axes.primary, axes.secondary); }",
            "a linear gradient is drawn with another parameterization",
        ),
        (
            &gradient,
            "if (kind == DS_GRADIENT_RADIAL) { t = gradient_radial_t(",
            "a radial gradient is drawn with another parameterization",
        ),
        (
            &gradient,
            "gradient_radial_t(p, axes.origin, axes.primary, axes.secondary);",
            "a radial gradient does not take its two axes in order",
        ),
        (
            &gradient,
            "if (kind == DS_GRADIENT_ANGULAR) { t = gradient_angular_t(",
            "an angular gradient is drawn with another parameterization",
        ),
        (
            &gradient,
            "gradient_angular_t(p, axes.origin, axes.primary, axes.secondary);",
            "an angular gradient does not take its two axes in order",
        ),
        (
            &gradient,
            "if (kind == DS_GRADIENT_DIAMOND) { t = gradient_diamond_t(",
            "a diamond gradient is drawn with another parameterization",
        ),
        (
            &gradient,
            "gradient_diamond_t(p, axes.origin, axes.primary, axes.secondary);",
            "a diamond gradient does not take its two axes in order",
        ),
        (
            &gradient,
            "return DsStripColour(t, DsStripRow(row));",
            "a gradient does not read its own row of the strip",
        ),
        (
            &gradient,
            "uint kind = (uint)frame.z;",
            "the gradient's parameterization is not read from its own word",
        ),
    ] {
        assert_eq!(
            body.matches(needle).count(),
            1,
            "{HLSL}'s BatchRendererGroup branch does not contain `{needle}` once: {what}."
        );
    }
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
             #if DS_DRAWS_STROKES if (kind == DS_KIND_STROKE) {{ \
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
        "DsFixedRows(DS_KIND_TEXT, row); colour = rows.row0; float4 msdf = rows.row1;",
        "DsFixedRows(DS_KIND_STROKE, row); \
         colour = rows.row0; float4 params = rows.row1;",
        "DsFixedRows(DS_KIND_FILL_GRADIENT, row); \
         colour = DsGradientColour(row, rows.row0, rows.row1, quad, input.local);",
    ] {
        assert!(
            shade.contains(needle),
            "{HLSL}'s DsShade does not contain `{needle}`: an arm does not take \
             its kind's rows in order."
        );
    }
}

/// The fragment stage of the ordered path names no part of the instance row.
///
/// The per-instance names expand to `ds_Instance` there, which only the vertex
/// stage fills, so a read of one compiles and gives a value nothing set. The row
/// itself is refused because it reaches every part without those names.
#[test]
fn the_fragment_stage_reads_only_what_crosses() {
    for (path, signature, body) in fragment_bodies() {
        for name in [
            "_DsQuad",
            "_DsCorners",
            "_DsShade",
            "_DsPivot",
            "_DsPaint",
            "ds_Instance",
        ] {
            assert!(
                !body.contains(name),
                "{path}'s `{signature}` reads `{name}`, which only the vertex stage \
                 fills on the ordered path."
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
/// wrapper that changes an interpolant between them, `radii` for `box` or an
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
