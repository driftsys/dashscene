//! Issue #1413 / #1488 scratch generator: five documents, one per paint kind,
//! each drawing 32 overlapping tiles of the same size.
//!
//!     cargo run -p dashc --example perkind -- <output dir>
//!
//! Mapping, for the Unity showcase player at a 2340x1080 drawable with the
//! document framing 400 (orthographicSize 400 = 800 document units over 1080
//! px): 1 document unit = 1.35 px. TILE = 2000 / 10.8 units = 250 px exactly,
//! so 32 tiles = 2,000,000 px of quad area, the figure probe-1449 holds.

use dashc_wasm::{Box2D, Document, Node, Paint, PaintEntry, TextAlign, TextAlignV, TextStyle, compile};
use dashpaint::{
    Color, FillSpec, Gradient, GradientKind, GradientStop, StopRange, Stroke, StrokeAlign, Vec2,
};

/// 707.1068 px / 1.35 px per unit = 523.78 units; 32 tiles = 16.0 Mpx.
const TILE: f32 = 707.10678 / 1.35;
const TILES: usize = 32;
const ALPHA: f32 = 0.9;
/// '@' is the Inter glyph whose MSDF quad is largest (plane 0.969 x 1.031 em).
const GLYPH_SIZE: f32 = 508.0;

fn color(r: f32, g: f32, b: f32) -> Color {
    Color { r, g, b, a: ALPHA }
}

fn gradient(kind: GradientKind) -> FillSpec {
    FillSpec::Gradient {
        gradient: Gradient {
            kind,
            handle_origin: Vec2 { x: 0.0, y: 0.0 },
            handle_primary: Vec2 { x: 1.0, y: 0.0 },
            handle_secondary: Vec2 { x: 0.0, y: 1.0 },
            stops: StopRange::NONE,
        },
        stops: (0..4)
            .map(|i| GradientStop {
                offset: i as f32 / 3.0,
                color: color(i as f32 / 3.0, 1.0 - i as f32 / 3.0, 0.5),
            })
            .collect(),
    }
}

/// Tile `i`'s top-left in the 1280x800 root: an 8x4 grid at a 60 x 80 unit
/// step, centred. Heavy overlap by design (about 7 layers deep).
fn origin(i: usize) -> (f32, f32) {
    let (col, row) = ((i % 8) as f32, (i / 8) as f32);
    (168.0 + col * 60.0, 18.0 + row * 80.0)
}

fn document(kind: &str) -> Document {
    let mut doc = Document::new();
    let root = doc.push(Node {
        name: Some(format!("perkind-{kind}")),
        box2d: Box2D { x: 0.0, y: 0.0, width: 1280.0, height: 800.0 },
        ..Node::default()
    });
    for i in 0..TILES {
        let (x, y) = origin(i);
        let box2d = Box2D { x, y, width: TILE, height: TILE };
        let node = match kind {
            "solid" => paint_node(box2d, PaintEntry {
                fill: Some(FillSpec::Solid { color: color(0.8, 0.3, 0.4) }),
                ..PaintEntry::default()
            }),
            "linear" => paint_node(box2d, PaintEntry {
                fill: Some(gradient(GradientKind::Linear)),
                ..PaintEntry::default()
            }),
            "radial" => paint_node(box2d, PaintEntry {
                fill: Some(gradient(GradientKind::Radial)),
                ..PaintEntry::default()
            }),
            // Stroke only, Inside so the quad stays the tile. 30 units = 40.5 px.
            "stroke" => paint_node(box2d, PaintEntry {
                fill: None,
                stroke: Some(Stroke {
                    width: 84.85,
                    align: StrokeAlign::Inside,
                    color: color(0.2, 0.7, 0.9),
                }),
                ..PaintEntry::default()
            }),
            "glyph" => Node {
                name: Some(format!("glyph-{i}")),
                parent: Some(root),
                box2d,
                text: Some("@".to_owned()),
                text_style: Some(TextStyle {
                    family: "Inter".to_owned(),
                    size: GLYPH_SIZE,
                    weight: 400,
                    color: color(0.9, 0.9, 0.9),
                    line_height_px: Some(GLYPH_SIZE),
                    letter_spacing: 0.0,
                    text_align: TextAlign::Center,
                    text_align_v: TextAlignV::Center,
                    ligatures_off: false,
                }),
                ..Node::default()
            },
            other => panic!("no kind {other}"),
        };
        doc.push(Node { parent: Some(root), ..node });
    }
    doc
}

fn paint_node(box2d: Box2D, entry: PaintEntry) -> Node {
    Node {
        box2d,
        paint: Some(Paint { entry, ..Paint::default() }),
        ..Node::default()
    }
}

fn main() {
    let dir = std::env::args().nth(1).expect("usage: perkind <output dir>");
    for kind in ["solid", "linear", "radial", "stroke", "glyph"] {
        let bytes = compile(&document(kind)).unwrap_or_else(|r| panic!("{kind}: {r:?}"));
        let path = format!("{dir}/perkind-{kind}.dsb");
        std::fs::write(&path, &bytes).unwrap();
        println!("{path}: {} bytes", bytes.len());
        // Load it as the runtime does and count what the occlusion pass left.
        let (document, payloads) = dashbuf::open_verified(&bytes).expect("a valid .dsb file");
        let mut arena = dashscene_core::Arena::new();
        dashscene_core::load_document(&document, &payloads, &mut arena);
        let scene = arena.committed();
        let boxes = scene.rects().iter().filter(|r| r.w == TILE && r.h == TILE).count();
        println!(
            "  loaded: {} rects ({} tile-sized), {} pieces, {} glyph runs",
            scene.rects().len(),
            boxes,
            scene.pieces().len(),
            scene.glyphs().runs().len()
        );
    }
}
