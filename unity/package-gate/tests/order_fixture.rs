//! The render gate's order, clip and stroke fixtures, re-derived from their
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
//! #1504): one node of each kind that a single clip box cuts, one node that two
//! boxes clip, a solid with rounded corners in each of the three clip states, and
//! a radial, an angular and a diamond gradient that a single clip box cuts.
//!
//! `stroke.json` and `stroke.dsb` are the pair for the gate's stroke phase (story
//! #1504), which compares two ways to draw the same strokes: rotated, clipped, cut
//! by the occlusion pass, and of every alignment and kind of corner.
//!
//! `unity/ffi-check/gradients.json` and `gradients.dsb` are the pair for that gate's
//! check of the cut of a packed document: gradients whose types are not in the order
//! of the `GradientKind` enum.
//!
//! The last test here holds the points at which the gate reads the four gradients
//! of `goldens/dsb/v03-paint.dsb` and those of `clip.dsb`.
//!
//! Regenerate with `UPDATE_GOLDENS=1`, review the diff, commit — the contract
//! `crates/dashc/tests/text_lowering.rs` states for the text goldens.

use std::collections::BTreeMap;

const SOURCE: &str = "unity/render-gate/order.json";
const COMPILED: &str = "unity/render-gate/order.dsb";
const CLIP_SOURCE: &str = "unity/render-gate/clip.json";
const CLIP_COMPILED: &str = "unity/render-gate/clip.dsb";
const STROKE_SOURCE: &str = "unity/render-gate/stroke.json";
const STROKE_COMPILED: &str = "unity/render-gate/stroke.dsb";
const GRADIENTS_SOURCE: &str = "unity/ffi-check/gradients.json";
const GRADIENTS_COMPILED: &str = "unity/ffi-check/gradients.dsb";

/// `hint` is what a missing file means: the compiled `.dsb` can be created,
/// the source cannot.
fn read(relative: &str, hint: &str) -> Vec<u8> {
    let path = package_gate::root().join(relative);
    std::fs::read(&path).unwrap_or_else(|e| panic!("cannot read {}: {e}\n{hint}", path.display()))
}

const SOURCE_HINT: &str = "it is a source; nothing in the repository regenerates it";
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

#[test]
fn the_stroke_fixture_is_what_its_source_compiles_to() {
    compiles_to(STROKE_SOURCE, STROKE_COMPILED);
}

#[test]
fn the_gradient_fixture_is_what_its_source_compiles_to() {
    compiles_to(GRADIENTS_SOURCE, GRADIENTS_COMPILED);
}

/// The document that `unity/ffi-check` packs has every gradient type, one of them
/// twice, and none in the row that has its own number.
///
/// With the types in the order of `GradientKind`, a packer that writes a gradient's
/// row number in the place of its type would write the same heap.
#[test]
fn the_gradient_fixture_has_its_types_out_of_order() {
    let json: serde_json::Value =
        serde_json::from_slice(&read(GRADIENTS_SOURCE, SOURCE_HINT)).expect("the source parses");
    let mut gradients = Vec::new();
    gradients_of(&json["document"], &mut gradients);
    let types: Vec<_> = gradients
        .iter()
        .map(|node| node["fills"][0]["type"].as_str().unwrap())
        .collect();
    assert_eq!(
        types,
        [
            "GRADIENT_DIAMOND",
            "GRADIENT_LINEAR",
            "GRADIENT_DIAMOND",
            "GRADIENT_ANGULAR",
            "GRADIENT_RADIAL",
        ]
    );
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
/// Each node but `rounded` is a child of a frame that clips, and reaches past that
/// frame, so the clip cuts it. The root does not clip, so a node in one such frame
/// has one clip box, and `nested` and `rounded-two` have two. **Each of those two
/// cuts a part of the node that the other keeps**: the inner box reaches past the
/// outer one, and the node reaches past both. So a loop that leaves out either box
/// draws a part that must not show.
///
/// **The three rounded nodes reach below the root's box**, which ends at 680, and
/// the clip boxes of two of them end lower than they do. So a point outside the arc
/// of their bottom left corner has nothing behind it, and shows the clear colour.
/// Every other node has square corners.
///
/// **The first clip box of the document is
/// the solid's**, and no other node touches it, so a shader that reads box 0 for
/// every instance draws the other nodes nowhere.
#[test]
fn the_clip_fixture_keeps_its_boxes_and_colours() {
    let json: serde_json::Value =
        serde_json::from_slice(&read(CLIP_SOURCE, SOURCE_HINT)).expect("clip.json parses");
    let mut nodes = Vec::new();
    list(&json["document"]["children"][0]["children"][0], &mut nodes);
    let expected: [Listed<&str>; 24] = [
        ("clip", false, [0, 0, 960, 680], 0, Some([0, 0, 1])),
        ("solid-clip", true, [60, 60, 200, 160], 0, None),
        ("solid", false, [100, 100, 240, 160], 0, Some([1, 0, 0])),
        ("gradient-clip", true, [60, 300, 200, 160], 0, None),
        ("gradient", false, [100, 340, 240, 160], 0, None),
        ("stroke-clip", true, [360, 60, 200, 160], 0, None),
        ("stroke", false, [400, 100, 240, 160], 0, Some([1, 1, 1])),
        ("glyph-clip", true, [360, 300, 260, 135], 0, None),
        ("glyphs", false, [380, 360, 160, 146], 0, Some([0, 0, 0])),
        ("outer-clip", true, [660, 60, 240, 240], 0, None),
        ("inner-clip", true, [700, 100, 160, 260], 0, None),
        ("nested", false, [720, 120, 170, 280], 0, Some([0, 1, 1])),
        ("rounded", false, [60, 600, 200, 120], 40, Some([1, 1, 0])),
        ("rounded-clip", true, [360, 580, 160, 150], 0, None),
        (
            "rounded-one",
            false,
            [380, 600, 200, 120],
            40,
            Some([1, 0, 1]),
        ),
        ("rounded-outer-clip", true, [640, 580, 220, 150], 0, None),
        ("rounded-inner-clip", true, [660, 620, 260, 110], 0, None),
        (
            "rounded-two",
            false,
            [680, 600, 200, 120],
            40,
            Some([0, 1, 0]),
        ),
        ("radial-clip", true, [60, 520, 120, 50], 0, None),
        ("radial", false, [80, 530, 160, 40], 0, None),
        ("angular-clip", true, [360, 520, 120, 50], 0, None),
        ("angular", false, [380, 530, 160, 40], 0, None),
        ("diamond-clip", true, [660, 520, 120, 50], 0, None),
        ("diamond", false, [680, 530, 160, 40], 0, None),
    ];
    let expected: Vec<_> = expected
        .into_iter()
        .map(|(name, clips, bounds, radius, colour)| {
            (name.to_string(), clips, bounds, radius, colour)
        })
        .collect();
    assert_eq!(nodes, expected);

    // The names of the four gradients say which type each one is.
    let mut gradients = Vec::new();
    gradients_of(&json["document"], &mut gradients);
    let typed: Vec<_> = gradients
        .iter()
        .map(|node| (node["name"].as_str(), node["fills"][0]["type"].as_str()))
        .collect();
    assert_eq!(
        typed,
        [
            (Some("gradient"), Some("GRADIENT_LINEAR")),
            (Some("radial"), Some("GRADIENT_RADIAL")),
            (Some("angular"), Some("GRADIENT_ANGULAR")),
            (Some("diamond"), Some("GRADIENT_DIAMOND")),
        ]
    );
}

/// Adds each node of `node`'s tree whose first fill is a gradient to `into`, in
/// paint order.
fn gradients_of<'a>(node: &'a serde_json::Value, into: &mut Vec<&'a serde_json::Value>) {
    if node["fills"][0].get("gradientStops").is_some() {
        into.push(node);
    }
    for child in node["children"].as_array().into_iter().flatten() {
        gradients_of(child, into);
    }
}

/// A node's name, whether it clips, its box, the radius of its four corners and
/// its paint colour.
type Listed<Name> = (Name, bool, [i64; 4], i64, Option<[i64; 3]>);

/// Adds `node` and everything below it to `into`, in paint order. A gradient has no
/// one colour, so it is listed with none. Every solid colour and every stop is opaque:
/// the render gate's probes compare the colour of one node and not a blend.
fn list(node: &serde_json::Value, into: &mut Vec<Listed<String>>) {
    let whole = |value: &serde_json::Value| {
        let number = value.as_f64().unwrap();
        assert_eq!(number.fract(), 0.0);
        number as i64
    };
    let bounds = ["x", "y", "width", "height"].map(|k| whole(&node["absoluteBoundingBox"][k]));
    assert!(node.get("rectangleCornerRadii").is_none());
    let radius = node.get("cornerRadius").map_or(0, whole);
    let paint = node["fills"].get(0).or(node["strokes"].get(0));
    for stop in paint
        .and_then(|paint| paint["gradientStops"].as_array())
        .into_iter()
        .flatten()
    {
        assert_eq!(stop["color"]["a"], 1.0, "a gradient stop is not opaque");
    }
    let colour = paint
        .filter(|paint| paint.get("gradientStops").is_none())
        .map(|paint| {
            assert_eq!(paint["color"]["a"], 1.0);
            ["r", "g", "b"].map(|k| whole(&paint["color"][k]))
        });
    into.push((
        node["name"].as_str().unwrap().to_string(),
        node["clipsContent"].as_bool().unwrap_or(false),
        bounds,
        radius,
        colour,
    ));
    for child in node["children"].as_array().into_iter().flatten() {
        list(child, into);
    }
}

/// One stroke of the stroke fixture, or one of the opaque solids over a stroke.
struct Drawn {
    name: String,
    /// The alignment, the width and the paint's opacity. `None` for a solid.
    stroke: Option<(String, f64, f64)>,
    radii: [f64; 4],
    centre: [f64; 2],
    half: [f64; 2],
    /// In radians.
    rotation: f64,
    /// The left, top, right and bottom of each clip box around it.
    clips: Vec<[f64; 4]>,
}

impl Drawn {
    /// The four corners of everything the painter can draw for it: the box, what the
    /// stroke has outside the box, and one pixel of the gate's camera, all rotated.
    fn footprint(&self) -> [[f64; 2]; 4] {
        /// The render gate's `PixelWidth`: a view of 800 units on 768 pixels.
        const PIXEL: f64 = 800.0 / 768.0;
        let outside = match &self.stroke {
            Some((align, width, _)) if align == "OUTSIDE" => *width,
            Some((align, width, _)) if align == "CENTER" => width / 2.0,
            _ => 0.0,
        };
        let [w, h] = self.half.map(|half| half + outside + PIXEL);
        let (sin, cos) = self.rotation.sin_cos();
        [[-w, -h], [w, -h], [w, h], [-w, h]].map(|[x, y]| {
            [
                self.centre[0] + x * cos - y * sin,
                self.centre[1] + x * sin + y * cos,
            ]
        })
    }

    /// Whether the two footprints have a point in common: no side of either one
    /// separates them.
    fn overlaps(&self, other: &Drawn) -> bool {
        let (a, b) = (self.footprint(), other.footprint());
        let separated = [self.rotation, other.rotation].into_iter().any(|angle| {
            let (sin, cos) = angle.sin_cos();
            [[cos, sin], [-sin, cos]].into_iter().any(|axis| {
                let span = |points: &[[f64; 2]; 4]| {
                    let along = points.map(|p| p[0] * axis[0] + p[1] * axis[1]);
                    (
                        along.into_iter().fold(f64::INFINITY, f64::min),
                        along.into_iter().fold(f64::NEG_INFINITY, f64::max),
                    )
                };
                let ((a0, a1), (b0, b1)) = (span(&a), span(&b));
                a1 < b0 || b1 < a0
            })
        });
        !separated
    }

    fn edges(&self) -> [f64; 4] {
        let ([x, y], [w, h]) = (self.centre, self.half);
        [x - w, y - h, x + w, y + h]
    }
}

/// Adds each node below `node` that draws to `into`, in paint order.
fn drawn(node: &serde_json::Value, clips: &[[f64; 4]], into: &mut Vec<Drawn>) {
    let mut inside = clips.to_vec();
    for child in node["children"].as_array().into_iter().flatten() {
        let bounds = ["x", "y", "width", "height"]
            .map(|k| child["absoluteBoundingBox"][k].as_f64().unwrap());
        let paint = child["fills"].get(0).or(child["strokes"].get(0));
        if let Some(paint) = paint {
            let stroked = child["strokes"].get(0).is_some();
            let colour = ["r", "g", "b", "a"].map(|k| paint["color"][k].as_f64().unwrap());
            let own = if stroked { 1.0 } else { 0.0 };
            assert_eq!(
                colour,
                [own, own, own, 1.0],
                "a stroke is white and a solid is black, so that a fault is far above one level"
            );
            let rotation = child["rotation"].as_f64().unwrap_or(0.0);
            let size = match child.get("size") {
                Some(size) => ["x", "y"].map(|k| size[k].as_f64().unwrap()),
                None => [bounds[2], bounds[3]],
            };
            into.push(Drawn {
                name: child["name"].as_str().unwrap().to_string(),
                stroke: stroked.then(|| {
                    (
                        child["strokeAlign"].as_str().unwrap().to_string(),
                        child["strokeWeight"].as_f64().unwrap(),
                        paint["opacity"].as_f64().unwrap_or(1.0),
                    )
                }),
                radii: match child["rectangleCornerRadii"].as_array() {
                    Some(radii) => std::array::from_fn(|at| radii[at].as_f64().unwrap()),
                    None => [child["cornerRadius"].as_f64().unwrap_or(0.0); 4],
                },
                // The middle of the bounds of a rotated box is the middle of the box.
                centre: [bounds[0] + bounds[2] / 2.0, bounds[1] + bounds[3] / 2.0],
                half: size.map(|extent| extent / 2.0),
                rotation,
                clips: clips.to_vec(),
            });
        }
        let clipping = child["clipsContent"].as_bool().unwrap();
        if clipping {
            let [x, y, w, h] = bounds;
            inside.push([x, y, x + w, y + h]);
        }
        drawn(child, &inside, into);
        if clipping {
            inside.pop();
        }
    }
}

/// The stroke fixture has every case that the comparison of the gate's stroke phase
/// needs, white on black.
///
/// **Each angle has an opaque stroke and one at half opacity.** A pixel that a
/// drawing misses shows on both. In the middle of a band a pixel that it draws twice
/// shows on the second one alone, because an opaque colour drawn twice is the same
/// colour.
///
/// **No two cases overlap** but a solid and the stroke that it covers, so the
/// colour behind each stroke is the black of the root.
#[test]
fn the_stroke_fixture_holds_its_cases() {
    const EIGHTH: f64 = std::f64::consts::FRAC_PI_4;
    let json: serde_json::Value =
        serde_json::from_slice(&read(STROKE_SOURCE, SOURCE_HINT)).expect("stroke.json parses");
    let root = &json["document"]["children"][0]["children"][0];
    let mut nodes = Vec::new();
    drawn(root, &[], &mut nodes);

    // The rotated strokes. An angle is counted once with its quarter turns, because
    // the four sides of a rectangle repeat after one.
    let turned: Vec<&Drawn> = nodes.iter().filter(|n| n.rotation != 0.0).collect();
    let quarter = |node: &Drawn| (node.rotation.rem_euclid(2.0 * EIGHTH) * 1e4).round() as i64;
    let at_opacity = |opacity: f64| -> std::collections::BTreeMap<i64, &Drawn> {
        turned
            .iter()
            .filter(|n| matches!(&n.stroke, Some((_, _, own)) if *own == opacity))
            .map(|n| (quarter(n), *n))
            .collect()
    };
    let (opaque, half) = (at_opacity(1.0), at_opacity(0.5));
    assert!(
        opaque.len() >= 64,
        "the fixture has opaque strokes at {} different rotations, not at 64 or more",
        opaque.len()
    );
    assert!(
        opaque.keys().eq(half.keys()),
        "a rotation has no opaque stroke or none at half opacity"
    );
    assert_eq!(turned.len(), opaque.len() + half.len());

    let mut shapes = std::collections::BTreeSet::new();
    for (angle, node) in &opaque {
        let name = &node.name;
        let off = node.rotation.rem_euclid(EIGHTH);
        assert!(
            off.min(EIGHTH - off) > 0.01,
            "{name} is at a multiple of 45 degrees"
        );
        let twin = half[angle];
        let (align, width, _) = node.stroke.as_ref().unwrap();
        let (other_align, other_width, _) = twin.stroke.as_ref().unwrap();
        assert!(
            (align, width) == (other_align, other_width)
                && (node.radii, node.half, node.rotation) == (twin.radii, twin.half, twin.rotation),
            "{name} and {} are not the same shape",
            twin.name
        );
        // A stroke this thin on a box this large has an empty middle, whatever its
        // alignment.
        let largest = node.radii.into_iter().fold(0.0, f64::max);
        assert!(
            *width >= 2.0 && width + largest + 2.0 < node.half[0].min(node.half[1]),
            "{name} has no empty middle, or a band too thin to read"
        );
        let corners = if largest == 0.0 {
            "square"
        } else if node.radii == [largest; 4] {
            "round"
        } else {
            "mixed"
        };
        shapes.insert((align.clone(), corners));
    }
    assert_eq!(
        shapes.len(),
        9,
        "the rotated strokes do not have each of the three alignments with square, round \
         and mixed corners: {shapes:?}"
    );

    // The strokes that are not rotated, each found by its name.
    let named = |name: &str| {
        let found: Vec<_> = nodes.iter().filter(|n| n.name == name).collect();
        assert_eq!(found.len(), 1, "the fixture has no single node `{name}`");
        found[0]
    };
    let least = |node: &Drawn| node.half[0].min(node.half[1]);
    let stroke = |name: &str| {
        let node = named(name);
        assert_eq!(node.rotation, 0.0);
        let (align, width, opacity) = node.stroke.clone().expect("a stroke");
        (node, align, width, opacity)
    };

    let (thick, align, width, opacity) = stroke("thick");
    assert!(
        (align.as_str(), opacity) == ("INSIDE", 1.0) && width > least(thick),
        "`thick` is not an inside stroke thicker than half its box"
    );
    let (pill, _, width, opacity) = stroke("pill");
    assert!(
        opacity == 1.0
            && width < least(pill)
            && pill
                .radii
                .iter()
                .all(|r| r / 2.0 > pill.half[0].max(pill.half[1])),
        "`pill` does not have radii above its size"
    );
    // The importer lowers both of the next two with no diagnostic, as
    // `the_stroke_fixture_is_what_its_source_compiles_to` requires.
    let (empty, _, width, _) = stroke("zero-width");
    assert!(width == 0.0 && least(empty) > 10.0);
    let (point, align, width, opacity) = stroke("zero-size");
    assert!(
        point.half == [0.0; 2] && align == "OUTSIDE" && width >= 4.0 && opacity == 1.0,
        "`zero-size` is not a stroke that draws outside a box of no size"
    );

    for (name, boxes) in [("in-one-box", 1), ("in-two-boxes", 2)] {
        let (node, _, _, opacity) = stroke(name);
        assert!(node.clips.len() == boxes && opacity == 1.0);
        let [left, top, right, bottom] = node.edges();
        for (at, clip) in node.clips.iter().enumerate() {
            // A side of the stroke that this box cuts away and every other box keeps.
            let cuts = |kept: [f64; 4]| {
                [
                    left < kept[0] && right > kept[0],
                    right > kept[2] && left < kept[2],
                    top < kept[1] && bottom > kept[1],
                    bottom > kept[3] && top < kept[3],
                ]
            };
            let own = cuts(*clip);
            let others: Vec<_> = node
                .clips
                .iter()
                .enumerate()
                .filter(|(other, _)| *other != at)
                .map(|(_, clip)| cuts(*clip))
                .collect();
            assert!(
                (0..4).any(|side| own[side] && others.iter().all(|cut| !cut[side])),
                "box {at} of `{name}` cuts no side that the other box keeps"
            );
        }
    }
    let clipped = nodes.iter().filter(|n| !n.clips.is_empty()).count();
    assert_eq!(clipped, 2, "a clip box reaches another case");

    // The strokes that the occlusion pass cuts, and the solids that cut them.
    let mut covered = Vec::new();
    for (name, cover, expected) in [("cut", "cover", 1.0), ("cut-half", "cover-half", 0.5)] {
        let (node, align, _, opacity) = stroke(name);
        assert!(align == "INSIDE" && opacity == expected);
        let solid = named(cover);
        let (a, b) = (node.edges(), solid.edges());
        assert!(
            solid.stroke.is_none()
                && a[0] < b[0]
                && b[0] < b[2]
                && b[2] < a[2]
                && b[1] < a[1]
                && a[1] < b[3]
                && b[3] < a[3],
            "`{cover}` does not cover a part of the top side of `{name}` alone"
        );
        let place = |name: &str| nodes.iter().position(|n| n.name == name).unwrap();
        assert!(
            place(cover) > place(name),
            "`{cover}` is not above `{name}`"
        );
        covered.push((place(name), place(cover)));
    }

    // Nothing else is in the document, every case is on the black root, and no two
    // of them meet.
    assert_eq!(nodes.len(), turned.len() + 10);
    assert_eq!(root["fills"][0]["color"]["a"], 1.0);
    for k in ["r", "g", "b"] {
        assert_eq!(root["fills"][0]["color"][k], 0.0, "the root is not black");
    }
    let sheet = ["x", "y", "width", "height"].map(|k| root["absoluteBoundingBox"][k].as_f64());
    assert_eq!(sheet, [0.0, 0.0, 960.0, 680.0].map(Some));
    for (at, node) in nodes.iter().enumerate() {
        assert!(
            node.footprint()
                .iter()
                .all(|p| p[0] > 0.0 && p[0] < 960.0 && p[1] > 0.0 && p[1] < 680.0),
            "{} reaches past the root",
            node.name
        );
        for (later, other) in nodes.iter().enumerate().skip(at + 1) {
            assert_eq!(
                node.overlaps(other),
                covered.contains(&(at, later)),
                "{} and {}",
                node.name,
                other.name
            );
        }
    }
}

/// Each point at which the render gate reads a gradient of `v03-paint.dsb` or of
/// `clip.dsb` is on the ramp where the gate says, and shows another colour under each
/// other type.
///
/// So the gate can hold the program of each type to its own parameterization with no
/// gradient formula in C#. The origin of a gradient is no such point: the four types
/// agree there.
///
/// **This test has no formula either.** `conformance/layer2-probes.json` has the
/// position that each type gives for a list of points in the frame of a gradient's
/// handles, and the same list for the four types. Each point here is one of that
/// list, placed in its node. The angular program calls the part that takes a
/// coordinate within 1/64 of a pixel of an axis of that frame as zero, and no point
/// is that near to one.
#[test]
fn each_gradient_point_of_the_render_gate_tells_the_four_types_apart() {
    const GATE: &str = "unity/render-gate/DashsceneRenderGate.cs";
    const TYPES: [&str; 4] = ["linear", "radial", "angular", "diamond"];
    /// The gate's `ColourEpsilon`.
    const TOLERANCE: f32 = 4.0 / 255.0;

    let gate = String::from_utf8(read(GATE, SOURCE_HINT)).expect("the gate is UTF-8");
    let gate = package_gate::cs_scan::squeeze(&package_gate::cs_scan::blank_comments_only(&gate));
    assert!(gate.contains("const float ColourEpsilon = 4.0f / 255.0f;"));
    let points_of = |array: &str| -> Vec<(String, [f64; 2], f64)> {
        let points: Vec<_> = gate
            .split(&format!("GradientPoint[] {array} = {{ "))
            .nth(1)
            .and_then(|rest| rest.split(" };").next())
            .unwrap_or_else(|| panic!("{GATE} has no `{array}` array"))
            .split("new GradientPoint(GradientKind.")
            .skip(1)
            .map(|point| {
                let words: Vec<&str> = point
                    .split(')')
                    .next()
                    .unwrap()
                    .split(',')
                    .map(|word| word.trim().trim_end_matches('f'))
                    .collect();
                let [kind, x, y, position] = words[..] else {
                    panic!("{GATE}: a gradient point has the arguments {words:?}");
                };
                let number = |word: &str| word.parse::<f64>().expect("a number");
                (
                    kind.to_lowercase(),
                    [number(x), number(y)],
                    number(position),
                )
            })
            .collect();
        let named: Vec<&str> = points
            .iter()
            .map(|(kind, _, _): &(String, _, _)| kind.as_str())
            .collect();
        assert_eq!(
            named, TYPES,
            "{GATE}: `{array}` does not have one point for each type"
        );
        points
    };

    let table: serde_json::Value =
        serde_json::from_slice(&read("conformance/layer2-probes.json", SOURCE_HINT))
            .expect("the probe table parses");
    let recorded = |kind: &str| {
        let name = format!("gradient_{kind}_from_local");
        table["functions"]
            .as_array()
            .unwrap()
            .iter()
            .find(|function| function["name"] == name)
            .unwrap_or_else(|| panic!("the probe table has no {name}"))
    };
    let numbers = |value: &serde_json::Value| -> [f64; 2] {
        let pair = value.as_array().expect("a pair of numbers");
        [pair[0].as_f64().unwrap(), pair[1].as_f64().unwrap()]
    };
    // The recorded position of `kind` at the point `local` of the handle frame.
    let position = |kind: &str, local: [f64; 2]| {
        recorded(kind)["probes"]
            .as_array()
            .unwrap()
            .iter()
            .find(|probe| numbers(&probe["args"][0]) == local)
            .unwrap_or_else(|| panic!("the probe table has no {kind} position at {local:?}"))
            ["expected"]
            .as_f64()
            .unwrap()
    };

    for (array, source) in [
        ("GradientPoints", "corpus/figma-fixtures/v03-paint.json"),
        ("KeptGradientPoints", CLIP_SOURCE),
        ("CutGradientPoints", CLIP_SOURCE),
    ] {
        let document: serde_json::Value =
            serde_json::from_slice(&read(source, SOURCE_HINT)).expect("the document parses");
        let mut gradients = Vec::new();
        gradients_of(&document["document"], &mut gradients);

        for (kind, point, claimed) in &points_of(array) {
            let figma = format!("GRADIENT_{}", kind.to_uppercase());
            let nodes: Vec<_> = gradients
                .iter()
                .filter(|node| node["fills"][0]["type"] == figma)
                .collect();
            let [node] = nodes[..] else {
                panic!("{source} has {} {kind} gradients, not 1", nodes.len());
            };
            let fill = &node["fills"][0];
            let bounds = &node["absoluteBoundingBox"];
            let handle =
                |at: usize, axis: &str| fill["gradientHandlePositions"][at][axis].as_f64().unwrap();
            // Where a point of the handle frame is in the document: the origin, and the
            // steps along the two handles, in parts of the node's box.
            let placed = |local: [f64; 2]| {
                [("x", "width"), ("y", "height")].map(|(axis, extent)| {
                    let origin = handle(0, axis);
                    let part = origin
                        + local[0] * (handle(1, axis) - origin)
                        + local[1] * (handle(2, axis) - origin);
                    bounds[axis].as_f64().unwrap() + part * bounds[extent].as_f64().unwrap()
                })
            };
            let local = recorded(kind)["probes"]
                .as_array()
                .unwrap()
                .iter()
                .map(|probe| numbers(&probe["args"][0]))
                .find(|local| {
                    let at = placed(*local);
                    (at[0] - point[0]).abs() < 1e-3 && (at[1] - point[1]).abs() < 1e-3
                })
                .unwrap_or_else(|| {
                    panic!(
                        "{GATE}: the {kind} point {point:?} is at no point of the probe table \
                     in the gradient of {source}"
                    )
                });

            let own = position(kind, local);
            assert!(
                (own - claimed).abs() <= recorded(kind)["tolerance"].as_f64().unwrap(),
                "{GATE}: the {kind} point {point:?} is at {own} on the ramp, not at {claimed}"
            );

            let channel =
                |colour: &serde_json::Value, name: &str| colour[name].as_f64().unwrap() as f32;
            let stops: Vec<dashpaint::GradientStop> = fill["gradientStops"]
                .as_array()
                .unwrap()
                .iter()
                .map(|stop| dashpaint::GradientStop {
                    offset: stop["position"].as_f64().unwrap() as f32,
                    color: dashpaint::Color {
                        r: channel(&stop["color"], "r"),
                        g: channel(&stop["color"], "g"),
                        b: channel(&stop["color"], "b"),
                        a: channel(&stop["color"], "a"),
                    },
                })
                .collect();
            let shown =
                |kind: &str| dashpaint::gradient_strip::ramp(&stops, position(kind, local) as f32);
            let drawn = shown(kind);
            for other in TYPES.into_iter().filter(|other| other != kind) {
                let wrong = shown(other);
                let distance = (drawn.r - wrong.r)
                    .abs()
                    .max((drawn.g - wrong.g).abs())
                    .max((drawn.b - wrong.b).abs());
                assert!(
                    distance > TOLERANCE,
                    "{GATE}: at the {kind} point {point:?} the {other} parameterization gives a \
                 colour that differs by {distance}, within the tolerance of {TOLERANCE}"
                );
            }
        }
    }
}
