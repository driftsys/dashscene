//! The render gate's order fixture and clip fixture, re-derived from their
//! sources.
//!
//! `unity/render-gate/order.json` is the document `just unity-render` draws to
//! ask whether the Unity painter composites in the painter's order — issue
//! #1402, and the fixture `docs/decisions/brg-draw-command-order-is-not-guaranteed.md`
//! asks for: a full-bleed backdrop, a glyph run over an opaque fill, a
//! half-alpha node over both, and a second run in a second atlas packed after
//! it, so the painter's order gives a composite no other permutation gives.
//! `order.dsb` beside it is what the gate loads, and a committed binary nobody
//! can re-derive is a golden with no explanation. This test is the derivation:
//! the same `compile_figma` that pins `goldens/dsb/`, over the same profile.
//!
//! `clip.json` and `clip.dsb` are the same pair for the gate's clip phase (story
//! #1504): one node of each kind that a single clip box cuts, and one node that
//! two boxes clip.
//!
//! Regenerate with `UPDATE_GOLDENS=1`, review the diff, commit — the contract
//! `crates/dashc/tests/text_lowering.rs` states for the text goldens.

use std::collections::BTreeMap;

const SOURCE: &str = "unity/render-gate/order.json";
const COMPILED: &str = "unity/render-gate/order.dsb";
const CLIP_SOURCE: &str = "unity/render-gate/clip.json";
const CLIP_COMPILED: &str = "unity/render-gate/clip.dsb";

/// `hint` is what a missing file means: the compiled `.dsb` can be created,
/// the hand-written source cannot.
fn read(relative: &str, hint: &str) -> Vec<u8> {
    let path = package_gate::root().join(relative);
    std::fs::read(&path).unwrap_or_else(|e| panic!("cannot read {}: {e}\n{hint}", path.display()))
}

const SOURCE_HINT: &str = "it is hand-written; nothing regenerates it";
const COMPILED_HINT: &str =
    "run `UPDATE_GOLDENS=1 cargo test -p package-gate --test order_fixture` to create it";

/// The committed `.dsb` is what the source compiles to, with no diagnostic.
#[test]
fn the_order_fixture_is_what_its_source_compiles_to() {
    compiles_to(SOURCE, COMPILED);
}

#[test]
fn the_clip_fixture_is_what_its_source_compiles_to() {
    compiles_to(CLIP_SOURCE, CLIP_COMPILED);
}

fn compiles_to(source: &str, compiled: &str) {
    let json = String::from_utf8(read(source, SOURCE_HINT)).expect("the source is UTF-8");
    let (bytes, report) =
        dashc_wasm::compile_figma(&json, dashscene_validator::Profile::Core, &BTreeMap::new())
            .unwrap_or_else(|e| panic!("{source} does not compile: {e:?}"));
    assert!(
        report.diagnostics().is_empty(),
        "{source} compiles with diagnostics, and the render gate cannot tell a \
         refused node from a drawn one:\n{report}"
    );

    let path = package_gate::root().join(compiled);
    if std::env::var_os("UPDATE_GOLDENS").is_some() {
        std::fs::write(&path, &bytes).expect("the compiled fixture is writable");
        return;
    }
    let committed = read(compiled, COMPILED_HINT);
    assert!(
        bytes == committed,
        "{compiled} is not what {source} compiles to. If the change is meant, \
         regenerate with UPDATE_GOLDENS=1, review the diff, and commit."
    );
}

/// The source carries the six nodes, in the paint order the gate's probes
/// are written against, with the colours those probes discriminate on.
///
/// **Held here as well as in the gate**, because the gate reads the packed
/// instances back and a document that drifted would move its probes with it —
/// a fixture whose veil became opaque would leave every probe satisfied by a
/// different order, and a veil whose left edge moved off x = 420.25 would put the
/// gate's classifier and probe points on the wrong pixels. The gate's C# is
/// compiled by no CI job; this is, so the boxes and the glyph strings the
/// C# hard-codes against are pinned here too.
#[test]
fn the_order_fixture_keeps_its_six_nodes_and_their_colours() {
    let json: serde_json::Value =
        serde_json::from_slice(&read(SOURCE, SOURCE_HINT)).expect("order.json parses");
    let root = &json["document"]["children"][0]["children"][0];
    assert_eq!(root["name"], "order");
    let box_ = &root["absoluteBoundingBox"];
    assert_eq!(
        (
            box_["x"].as_f64(),
            box_["y"].as_f64(),
            box_["width"].as_f64(),
            box_["height"].as_f64()
        ),
        (Some(0.0), Some(0.0), Some(960.0), Some(680.0)),
        "the backdrop must be the 960x680 extent at the origin the render gate's camera frames and its classifier matches"
    );

    let children = root["children"].as_array().expect("the root has children");
    let names: Vec<&str> = children
        .iter()
        .map(|c| c["name"].as_str().unwrap())
        .collect();
    assert_eq!(
        names,
        ["fill", "regular", "veil", "bold", "plug"],
        "the paint order is the probe order: an opaque fill, black glyphs over \
         it, a half-alpha veil over both, white bold glyphs over the veil, and \
         an opaque plug over the veil that cuts it into occlusion pieces"
    );

    fn colour(node: &serde_json::Value) -> (f64, f64, f64, f64) {
        let c = &node["fills"][0]["color"];
        (
            c["r"].as_f64().unwrap(),
            c["g"].as_f64().unwrap(),
            c["b"].as_f64().unwrap(),
            c["a"].as_f64().unwrap(),
        )
    }
    // Every opaque channel is 0 or 1, so the gate's predicates hold under any
    // monotone colour transfer that fixes both ends — the gate does not model
    // the pipeline's colour handling and must not have to.
    assert_eq!(colour(root), (0.0, 0.0, 1.0, 1.0), "backdrop: pure blue");
    assert_eq!(
        colour(&children[0]),
        (1.0, 1.0, 0.0, 1.0),
        "fill: pure yellow"
    );
    assert_eq!(
        colour(&children[1]),
        (0.0, 0.0, 0.0, 1.0),
        "regular glyphs: black"
    );
    assert_eq!(
        colour(&children[2]),
        (1.0, 0.0, 0.0, 0.5),
        "veil: red at half alpha"
    );
    assert_eq!(
        colour(&children[3]),
        (1.0, 1.0, 1.0, 1.0),
        "bold glyphs: white"
    );
    assert_eq!(
        colour(&children[4]),
        (0.0, 1.0, 0.0, 1.0),
        "plug: pure green, opaque, so the occlusion pass cuts the veil beneath it"
    );
    fn bbox(node: &serde_json::Value) -> (f64, f64, f64, f64) {
        let b = &node["absoluteBoundingBox"];
        (
            b["x"].as_f64().unwrap(),
            b["y"].as_f64().unwrap(),
            b["width"].as_f64().unwrap(),
            b["height"].as_f64().unwrap(),
        )
    }
    // The gate classifies the fill by this box, splits the two runs at
    // x = 690, judges the veil's left edge at x = 420.25, and reads its four fixed
    // probes at (80, 600), (180, 400), (800, 400) and (560, 400) — every one of
    // them written against these boxes.
    assert_eq!(
        bbox(&children[0]),
        (160.0, 160.0, 480.0, 260.0),
        "fill: the box the gate classifies by"
    );
    assert_eq!(
        bbox(&children[1]),
        (200.0, 200.0, 400.0, 146.0),
        "regular run: left of x = 690, straddling the veil's edge"
    );
    assert_eq!(
        bbox(&children[2]),
        (420.25, 60.0, 479.75, 440.0),
        "veil: its left edge at x = 420.25 is what the gate splits the regular glyphs on, and \
         it and the right edge at x = 900 each put a pixel centre of the render gate's \
         camera inside the edge's anti-aliasing ramp, which the edge-ramp check needs"
    );
    assert_eq!(
        bbox(&children[3]),
        (700.0, 150.0, 80.0, 146.0),
        "bold run: right of x = 690, over the veil"
    );
    // Story #1450's seam probe: the plug lies inside the veil, clear of every
    // probe above, so the veil is cut into pieces whose horizontal seam at the
    // plug's top (y = 420 plus the band) runs left across plain backdrop, where
    // the gate reads it at x = 720.
    assert_eq!(
        bbox(&children[4]),
        (820.0, 420.0, 60.0, 60.0),
        "plug: inside the veil, right of x = 800 and below the bold run"
    );
    assert_eq!(
        children[1]["characters"], "IIIIIIIIIIII",
        "twelve regular glyphs, so one straddles the veil's edge and the rest probe"
    );
    assert_eq!(children[3]["characters"], "II", "two bold glyphs");
    assert_eq!(children[1]["style"]["fontWeight"], 400);
    assert_eq!(
        children[3]["style"]["fontWeight"], 700,
        "the second run is in a second atlas"
    );
}

/// The clip fixture keeps the boxes and the colours that the gate's probes are
/// written against.
///
/// Each node is a child of a frame that clips, and reaches past that frame, so
/// the clip cuts it. The root does not clip, so a node in one such frame has one
/// clip box, and the nested node has two. **Each of those two cuts a part of the
/// nested node that the other keeps**: the inner box reaches below the outer one,
/// and the node reaches past both. So a loop that leaves out either box draws a
/// part that must not show. **The first clip box of the document is
/// the solid's**, and no other node touches it, so a shader that reads box 0 for
/// every instance draws the other nodes nowhere.
#[test]
fn the_clip_fixture_keeps_its_boxes_and_colours() {
    let json: serde_json::Value =
        serde_json::from_slice(&read(CLIP_SOURCE, SOURCE_HINT)).expect("clip.json parses");
    let mut nodes = Vec::new();
    list(&json["document"]["children"][0]["children"][0], &mut nodes);
    let expected: [Listed<&str>; 12] = [
        ("clip", false, [0, 0, 960, 680], Some([0, 0, 1])),
        ("solid-clip", true, [60, 60, 200, 160], None),
        ("solid", false, [100, 100, 240, 160], Some([1, 0, 0])),
        ("gradient-clip", true, [60, 300, 200, 160], None),
        ("gradient", false, [100, 340, 240, 160], Some([0, 1, 0])),
        ("stroke-clip", true, [360, 60, 200, 160], None),
        ("stroke", false, [400, 100, 240, 160], Some([1, 1, 1])),
        ("glyph-clip", true, [360, 300, 260, 135], None),
        ("glyphs", false, [380, 360, 160, 146], Some([0, 0, 0])),
        ("outer-clip", true, [660, 60, 240, 240], None),
        ("inner-clip", true, [700, 100, 160, 260], None),
        ("nested", false, [720, 120, 170, 280], Some([0, 1, 1])),
    ];
    let expected: Vec<_> = expected
        .into_iter()
        .map(|(name, clips, bounds, colour)| (name.to_string(), clips, bounds, colour))
        .collect();
    assert_eq!(nodes, expected);
}

/// A node's name, whether it clips, its box and its paint colour.
type Listed<Name> = (Name, bool, [i64; 4], Option<[i64; 3]>);

/// Adds `node` and everything below it to `into`, in paint order. A gradient has
/// a colour only where all its stops have the same one.
fn list(node: &serde_json::Value, into: &mut Vec<Listed<String>>) {
    let whole = |value: &serde_json::Value| {
        let number = value.as_f64().unwrap();
        assert_eq!(number.fract(), 0.0);
        number as i64
    };
    let bounds = ["x", "y", "width", "height"].map(|k| whole(&node["absoluteBoundingBox"][k]));
    let paint = node["fills"].get(0).or(node["strokes"].get(0));
    let colour = paint.map(|paint| {
        let colours: Vec<_> = match paint["gradientStops"].as_array() {
            Some(stops) => stops.iter().map(|stop| &stop["color"]).collect(),
            None => vec![&paint["color"]],
        };
        assert!(colours.iter().all(|c| *c == colours[0] && c["a"] == 1.0));
        ["r", "g", "b"].map(|k| whole(&colours[0][k]))
    });
    into.push((
        node["name"].as_str().unwrap().to_string(),
        node["clipsContent"].as_bool().unwrap_or(false),
        bounds,
        colour,
    ));
    for child in node["children"].as_array().into_iter().flatten() {
        list(child, into);
    }
}
