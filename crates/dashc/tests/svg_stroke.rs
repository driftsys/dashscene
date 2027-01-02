//! Stroke-to-fill (story #848): the converted stroke is baked by the real
//! baker, and what the field or the Skia painter shows is compared with a
//! reference. For round caps and joins the reference is the distance to the
//! centreline. For the other shapes it is the raw outline of the same stroker,
//! so those check the flattening and the merge, and not the stroker.

use dashbuf::{
    AssetEntry, AssetEntryArgs, AssetKind, AtlasRect, Color, Document, DocumentArgs, Fill,
    FixedSizeLayout, ImageFormat, Node, NodeArgs, Paint, PaintArgs, PlaneBounds, SolidFill,
    SolidFillArgs, VectorAtlas, VectorAtlasArgs, VectorShape, VectorShapeArgs, root_as_document,
};
use dashpaint::{GlyphRunTable, Painter};
use dashscene_core::{Arena, load_document};
use dashscene_skia::SkiaPainter;
use flatbuffers::FlatBufferBuilder;

use dashc_wasm::figma::vector_field::{VectorAtlasBaker, VectorPath, WindingRule};
use dashc_wasm::svg::stroke::{StrokeError, stroke_to_fill};
use usvg::tiny_skia_path::{
    LineCap, LineJoin, Path, PathBuilder, PathSegment, Point, Stroke, StrokeDash,
};

fn xy(p: Point) -> (f64, f64) {
    (p.x.into(), p.y.into())
}
type P = (f64, f64);
fn mix(a: P, b: P, t: f64) -> P {
    (a.0 + (b.0 - a.0) * t, a.1 + (b.1 - a.1) * t)
}
fn flatten(path: &Path) -> Vec<(P, P)> {
    let mut edges = Vec::new();
    let mut prev = (0., 0.);
    let mut start = prev;
    for seg in path.segments() {
        match seg {
            PathSegment::MoveTo(p) => {
                prev = xy(p);
                start = prev;
            }
            PathSegment::LineTo(p) => {
                edges.push((prev, xy(p)));
                prev = xy(p);
            }
            PathSegment::Close => {
                edges.push((prev, start));
                prev = start;
            }
            PathSegment::QuadTo(a, p) => {
                let from = prev;
                for i in 1..=64 {
                    let t = i as f64 / 64.;
                    let end = mix(mix(from, xy(a), t), mix(xy(a), xy(p), t), t);
                    edges.push((prev, end));
                    prev = end;
                }
            }
            PathSegment::CubicTo(a, b, p) => {
                let from = prev;
                for i in 1..=64 {
                    let t = i as f64 / 64.;
                    let end = mix(
                        mix(mix(from, xy(a), t), mix(xy(a), xy(b), t), t),
                        mix(mix(xy(a), xy(b), t), mix(xy(b), xy(p), t), t),
                        t,
                    );
                    edges.push((prev, end));
                    prev = end;
                }
            }
        }
    }
    edges
}
fn distance(p: P, a: P, b: P) -> f64 {
    let dx = b.0 - a.0;
    let dy = b.1 - a.1;
    let len = dx * dx + dy * dy;
    let t = if len == 0. {
        0.
    } else {
        (((p.0 - a.0) * dx + (p.1 - a.1) * dy) / len).clamp(0., 1.)
    };
    (p.0 - a.0 - t * dx).powi(2) + (p.1 - a.1 - t * dy).powi(2)
}
fn inside(p: P, edges: &[(P, P)]) -> bool {
    let mut winding = 0;
    for &(a, b) in edges {
        if ((a.1 <= p.1 && b.1 > p.1) || (b.1 <= p.1 && a.1 > p.1))
            && a.0 + (p.1 - a.1) * (b.0 - a.0) / (b.1 - a.1) > p.0
        {
            winding += if b.1 > a.1 { 1 } else { -1 };
        }
    }
    winding != 0
}
// Split the raw outline at intersections and keep edges separating ink
// from background. Internal edges must not widen the permitted error band.
fn visible_edges(edges: &[(P, P)]) -> Vec<(P, P)> {
    let sub = |a: P, b: P| (a.0 - b.0, a.1 - b.1);
    let cross = |a: P, b: P| a.0 * b.1 - a.1 * b.0;
    let dot = |a: P, b: P| a.0 * b.0 + a.1 * b.1;
    let mut boundary = Vec::new();
    for &(a, b) in edges {
        let ab = sub(b, a);
        let len = ab.0.hypot(ab.1);
        if len == 0. {
            continue;
        }
        let mut cuts = vec![0., 1.];
        for &(c, d) in edges {
            let cd = sub(d, c);
            let det = cross(ab, cd);
            if det.abs() > 1e-12 {
                let t = cross(sub(c, a), cd) / det;
                let u = cross(sub(c, a), ab) / det;
                if t > 0. && t < 1. && (0. ..=1.).contains(&u) {
                    cuts.push(t);
                }
            } else if cross(sub(c, a), ab).abs() < 1e-12 {
                for p in [c, d] {
                    let t = dot(sub(p, a), ab) / (len * len);
                    if t > 0. && t < 1. {
                        cuts.push(t);
                    }
                }
            }
        }
        cuts.sort_by(f64::total_cmp);
        for pair in cuts.windows(2) {
            if pair[1] - pair[0] < 1e-10 {
                continue;
            }
            let m = mix(a, b, (pair[0] + pair[1]) / 2.);
            let n = (-ab.1 / len * 1e-7, ab.0 / len * 1e-7);
            if inside((m.0 + n.0, m.1 + n.1), edges) != inside((m.0 - n.0, m.1 - n.1), edges) {
                boundary.push((mix(a, b, pair[0]), mix(a, b, pair[1])));
            }
        }
    }
    boundary
}

fn poly(points: &[(f32, f32)]) -> Path {
    let mut b = PathBuilder::new();
    b.move_to(points[0].0, points[0].1);
    for &(x, y) in &points[1..] {
        b.line_to(x, y);
    }
    b.finish().unwrap()
}
fn twice(a: &[(f32, f32)], b: &[(f32, f32)]) -> Path {
    let mut p = PathBuilder::new();
    for l in [a, b] {
        p.move_to(l[0].0, l[0].1);
        p.line_to(l[1].0, l[1].1);
    }
    p.finish().unwrap()
}
#[test]
fn stroke_field_matches_reference() {
    let mut plus = PathBuilder::new();
    plus.move_to(4., 12.);
    plus.line_to(20., 12.);
    plus.move_to(12., 4.);
    plus.line_to(12., 20.);
    let mut cubic = PathBuilder::new();
    cubic.move_to(4., 20.);
    cubic.cubic_to(22., 20., 2., 3., 20., 4.);
    let zig = [(3., 16.), (9., 10.), (15., 16.), (21., 10.)];
    let shapes = [
        (
            "check",
            poly(&[(4., 12.), (9., 17.), (20., 6.)]),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "plus",
            plus.finish().unwrap(),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "cross",
            poly(&[(4., 4.), (20., 20.), (4., 20.), (20., 4.)]),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "circle",
            PathBuilder::from_circle(12., 12., 8.).unwrap(),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "cubic",
            cubic.finish().unwrap(),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "coincident",
            twice(&[(4., 12.), (20., 12.)], &[(4., 12.), (20., 12.)]),
            LineCap::Round,
            LineJoin::Round,
        ),
        (
            "collinear",
            twice(&[(4., 12.), (16., 12.)], &[(8., 12.), (20., 12.)]),
            LineCap::Butt,
            LineJoin::Round,
        ),
        ("miter", poly(&zig), LineCap::Butt, LineJoin::Miter),
        ("bevel", poly(&zig), LineCap::Square, LineJoin::Bevel),
    ];
    std::thread::scope(|scope| {
        for (name, path, cap, join) in shapes {
            scope.spawn(move || assert_field(name, &path, cap, join));
        }
    });
}

// A round stroke is the union of radius-one neighbourhoods of its
// centreline segments. Only pixels close to each segment can be affected.
fn round_reference(edges: &[(P, P)], scale: i32) -> Vec<i8> {
    let size = 24 * scale;
    let mut expected = vec![-1; (size * size) as usize];
    let scale = f64::from(scale);
    let outer = 1. + 1. / scale;
    let inner = 1. - 1. / scale;
    for &(a, b) in edges {
        let start = |a: f64, b: f64| ((a.min(b) - outer) * scale).floor().max(0.) as i32;
        let end = |a: f64, b: f64| ((a.max(b) + outer) * scale).ceil().min(f64::from(size)) as i32;
        for y in start(a.1, b.1)..end(a.1, b.1) {
            for x in start(a.0, b.0)..end(a.0, b.0) {
                let p = ((f64::from(x) + 0.5) / scale, (f64::from(y) + 0.5) / scale);
                let d = distance(p, a, b);
                let expected = &mut expected[(y * size + x) as usize];
                if d < inner * inner {
                    *expected = 1;
                } else if d <= outer * outer && *expected != 1 {
                    *expected = 0;
                }
            }
        }
    }
    expected
}

fn assert_field(name: &str, path: &Path, cap: LineCap, join: LineJoin) {
    let stroke = Stroke {
        width: 2.,
        line_cap: cap,
        line_join: join,
        ..Stroke::default()
    };
    let round = cap == LineCap::Round && join == LineJoin::Round;
    let outline = path.stroke(&stroke, 16.).unwrap();
    let edges = flatten(if round { path } else { &outline });
    let boundary = if round {
        edges.clone()
    } else {
        visible_edges(&edges)
    };
    let data = stroke_to_fill(path, &stroke).unwrap();
    let mut baker = VectorAtlasBaker::new();
    baker
        .add(&VectorPath {
            path: &data,
            winding: WindingRule::NonZero,
        })
        .unwrap();
    let atlas = baker.finish().unwrap();
    let img = image::load_from_memory(&atlas.image_png).unwrap().to_rgb8();
    let shape = &atlas.shapes[0];
    let rect = shape.atlas_rect;
    let bounds = shape.plane_bounds;

    for scale in [1, 4, 8] {
        let mut count = 0;
        let reference = round.then(|| round_reference(&edges, scale));

        for y in 0..24 * scale {
            for x in 0..24 * scale {
                let p = (
                    (x as f64 + 0.5) / scale as f64,
                    (y as f64 + 0.5) / scale as f64,
                );
                let expected = if let Some(reference) = &reference {
                    reference[(y * 24 * scale + x) as usize]
                } else {
                    let d = boundary
                        .iter()
                        .map(|&(a, b)| distance(p, a, b))
                        .fold(f64::INFINITY, f64::min)
                        .sqrt();
                    if d * f64::from(scale) <= 1. {
                        0
                    } else if inside(p, &edges) {
                        1
                    } else {
                        -1
                    }
                };
                if expected == 0 {
                    continue;
                }
                let u =
                    (p.0 - bounds.left) / (bounds.right - bounds.left) * rect.width as f64 - 0.5;
                let v =
                    (p.1 - bounds.top) / (bounds.bottom - bounds.top) * rect.height as f64 - 0.5;
                let sample = if u < -0.5
                    || v < -0.5
                    || u > rect.width as f64 - 0.5
                    || v > rect.height as f64 - 0.5
                {
                    0.
                } else {
                    let mut channels = [0.; 3];
                    for (c, out) in channels.iter_mut().enumerate() {
                        let get = |xx: f64, yy: f64| {
                            img.get_pixel(
                                rect.x + xx.clamp(0., rect.width as f64 - 1.) as u32,
                                rect.y + yy.clamp(0., rect.height as f64 - 1.) as u32,
                            )[c] as f64
                                / 255.
                        };
                        let (i, j) = (u.floor(), v.floor());
                        let (s, t) = (u - i, v - j);
                        *out = (get(i, j) * (1. - s) + get(i + 1., j) * s) * (1. - t)
                            + (get(i, j + 1.) * (1. - s) + get(i + 1., j + 1.) * s) * t;
                    }
                    channels.sort_by(f64::total_cmp);
                    channels[1]
                };
                if (sample >= 0.5) != (expected > 0) {
                    count += 1;
                }
            }
        }
        assert_eq!(count, 0, "{name} at {scale}x");
    }
}

#[test]
fn rejects_invalid_width() {
    let path = poly(&[(0., 0.), (10., 0.)]);
    for width in [0., -1., f32::NAN, f32::INFINITY] {
        assert_eq!(
            stroke_to_fill(
                &path,
                &Stroke {
                    width,
                    ..Stroke::default()
                }
            ),
            Err(StrokeError::InvalidWidth)
        );
    }
}

#[test]
fn dash_and_cap_geometry() {
    let path = poly(&[(0., 0.), (20., 0.)]);
    for cap in [LineCap::Butt, LineCap::Round, LineCap::Square] {
        let stroke = Stroke {
            width: 2.,
            line_cap: cap,
            dash: StrokeDash::new(vec![4., 4.], 0.),
            ..Stroke::default()
        };
        let data = stroke_to_fill(&path, &stroke).unwrap();
        assert_eq!(data.matches('M').count(), 3);
        let edges = polygon_edges(&data);
        assert!(inside((2., 0.), &edges));
        assert!(!inside((6., 0.), &edges));
        assert_eq!(inside((-0.5, 0.), &edges), cap != LineCap::Butt);
        assert_eq!(inside((-0.9, 0.9), &edges), cap == LineCap::Square);
        assert_eq!(data, stroke_to_fill(&path, &stroke).unwrap());
    }
}

fn polygon_edges(data: &str) -> Vec<(P, P)> {
    let mut edges = Vec::new();
    for contour in data.split('Z').filter(|c| !c.trim().is_empty()) {
        let coords: Vec<f64> = contour
            .split_whitespace()
            .filter_map(|s| s.parse().ok())
            .collect();
        let points: Vec<_> = coords.chunks_exact(2).map(|p| (p[0], p[1])).collect();
        for index in 0..points.len() {
            edges.push((points[index], points[(index + 1) % points.len()]));
        }
    }
    edges
}

const SURFACE: i32 = 140;
/// The vector node's box origin; the field renders at `origin + plane_bounds`.
const ORIGIN: f32 = 20.0;
const BOX: f32 = 96.0;

/// One packed field baked by the real generator, plus the placement the schema
/// needs.
struct Baked {
    png: Vec<u8>,
    width: u32,
    height: u32,
    px_per_em: f32,
    distance_range: f32,
    atlas_rect: [u32; 4],
    plane_bounds: [f32; 4],
}

fn bake(path: &str, winding: WindingRule) -> Baked {
    let mut baker = VectorAtlasBaker::new();
    let shape = baker
        .add(&VectorPath { path, winding })
        .expect("the path bakes");
    let out = baker.finish().expect("the atlas packs");
    let placement = &out.shapes[shape as usize];
    let r = placement.atlas_rect;
    let p = placement.plane_bounds;
    Baked {
        png: out.image_png,
        width: out.width,
        height: out.height,
        px_per_em: out.px_per_em as f32,
        distance_range: out.distance_range as f32,
        atlas_rect: [r.x, r.y, r.width, r.height],
        plane_bounds: [p.left as f32, p.top as f32, p.right as f32, p.bottom as f32],
    }
}

/// Builds a one-node `.dsb`: a vector node whose paint entry's `fill` is masked
/// by the baked field.
fn vector_dsb(baked: &Baked) -> Vec<u8> {
    let mut b = FlatBufferBuilder::new();

    // The test supplies the atlas payload directly to the document loader.
    let hash = b.create_vector(&[7u8; 32]);
    let image = AssetEntry::create(
        &mut b,
        &AssetEntryArgs {
            hash: Some(hash),
            format: ImageFormat::Png,
            width: baked.width,
            height: baked.height,
            // The atlas is a baked MSDF field, not a picture.
            kind: AssetKind::DistanceField,
        },
    );
    let atlas = VectorAtlas::create(
        &mut b,
        &VectorAtlasArgs {
            image: 0,
            px_per_em: baked.px_per_em,
            distance_range: baked.distance_range,
        },
    );
    let [rx, ry, rw, rh] = baked.atlas_rect;
    let [pl, pt, pr, pb] = baked.plane_bounds;
    let shape = VectorShape::create(
        &mut b,
        &VectorShapeArgs {
            atlas: 0,
            atlas_rect: Some(&AtlasRect::new(rx, ry, rw, rh)),
            plane_bounds: Some(&PlaneBounds::new(pl, pt, pr, pb)),
        },
    );

    let solid = SolidFill::create(
        &mut b,
        &SolidFillArgs {
            color: Some(&Color::new(1., 0., 0., 1.)),
        },
    );
    let paint = Paint::create(
        &mut b,
        &PaintArgs {
            fill_type: Fill::SolidFill,
            fill: Some(solid.as_union_value()),
            shape_field: 0,
            ..Default::default()
        },
    );
    let node = Node::create(
        &mut b,
        &NodeArgs {
            layout: Some(&FixedSizeLayout::new(ORIGIN, ORIGIN, BOX, BOX)),
            paint_entry: 0,
            ..Default::default()
        },
    );

    let nodes = b.create_vector(&[node]);
    let assets = b.create_vector(&[image]);
    let paints = b.create_vector(&[paint]);
    let vector_atlases = b.create_vector(&[atlas]);
    let vector_shapes = b.create_vector(&[shape]);
    let document = Document::create(
        &mut b,
        &DocumentArgs {
            nodes: Some(nodes),
            assets: Some(assets),
            paints: Some(paints),
            vector_atlases: Some(vector_atlases),
            vector_shapes: Some(vector_shapes),
            ..Default::default()
        },
    );
    b.finish(document, None);
    b.finished_data().to_vec()
}

/// Draws the baked field through the Skia painter.
fn render(bytes: &[u8], payloads: &[&[u8]]) -> Vec<u8> {
    let doc = root_as_document(bytes).expect("valid dashbuf document");
    let mut arena = Arena::new();
    load_document(&doc, payloads, &mut arena);
    let scene = arena.committed();
    let mut painter = SkiaPainter::new(SURFACE, SURFACE);
    painter.paint(
        scene.rects(),
        scene.paints(),
        scene.images(),
        scene.clips(),
        scene.groups(),
        &GlyphRunTable::new(),
        scene.pieces(),
        None,
    );
    painter.rgba_bytes()
}

/// The RGBA of the pixel at (x, y).
fn px(rgba: &[u8], x: i32, y: i32) -> [u8; 4] {
    let i = ((y * SURFACE + x) * 4) as usize;
    [rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3]]
}

#[test]
fn real_icons_render_strokes() {
    // heart, lucide-static 1.30.0, ISC.
    let heart = r#"<path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/>"#;
    // bluetooth, feather-icons 4.29.2, MIT. Its line crosses itself.
    let bluetooth =
        r#"<polyline points="6.5 6.5 17.5 17.5 12 23 12 1 17.5 6.5 6.5 17.5"></polyline>"#;
    for icon in [heart, bluetooth] {
        let svg = format!(
            r#"<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="black" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{icon}</svg>"#
        );
        let tree = usvg::Tree::from_str(&svg, &usvg::Options::default()).unwrap();
        assert_eq!(tree.root().children().len(), 1);
        for node in tree.root().children() {
            let usvg::Node::Path(path) = node else {
                panic!("expected path")
            };
            let stroke = path.stroke().unwrap().to_tiny_skia();
            let mut stroke = stroke;
            stroke.width *= 4.;
            let scaled = path
                .data()
                .clone()
                .transform(usvg::tiny_skia_path::Transform::from_scale(4., 4.))
                .unwrap();
            let data = stroke_to_fill(&scaled, &stroke).unwrap();
            let field = bake(&data, WindingRule::NonZero);
            let pixels = render(&vector_dsb(&field), &[&field.png]);
            // The field is drawn at 4 pixels per unit of the icon.
            let expected = round_reference(&flatten(path.data()), 4);
            for y in 0..96 {
                for x in 0..96 {
                    let expected = expected[(y * 96 + x) as usize];
                    if expected != 0 {
                        assert_eq!(
                            px(&pixels, x + ORIGIN as i32, y + ORIGIN as i32)[3] >= 128,
                            expected > 0,
                            "{icon} at ({x}, {y})"
                        );
                    }
                }
            }
        }
    }
}

#[test]
fn refuses_empty_outline() {
    let path = poly(&[(0., 0.), (0., 0.)]);
    assert_eq!(
        stroke_to_fill(&path, &Stroke::default()),
        Err(StrokeError::NoOutline)
    );
}

/// SVG draws a dot for a line of no length with round caps.
#[test]
fn a_line_of_no_length_with_round_caps_is_a_dot() {
    let stroke = Stroke {
        width: 2.,
        line_cap: LineCap::Round,
        ..Stroke::default()
    };
    let edges = polygon_edges(&stroke_to_fill(&poly(&[(5., 5.), (5., 5.)]), &stroke).unwrap());
    assert!(inside((5., 5.9), &edges));
    assert!(!inside((5., 6.1), &edges));
    assert!(!inside((5.9, 5.9), &edges));
}

#[test]
fn refuses_a_stroke_too_small_to_convert() {
    let stroke = Stroke {
        width: 1e-40,
        line_cap: LineCap::Round,
        ..Stroke::default()
    };
    assert_eq!(
        stroke_to_fill(&poly(&[(0., 0.), (0., 0.)]), &stroke),
        Err(StrokeError::TooSmall)
    );
}

#[test]
fn refuses_miter_clip() {
    let path = poly(&[(0., 0.), (10., 0.), (1., 1.)]);
    assert_eq!(
        stroke_to_fill(
            &path,
            &Stroke {
                line_join: LineJoin::MiterClip,
                ..Stroke::default()
            }
        ),
        Err(StrokeError::UnsupportedMiterClip)
    );
}

#[test]
fn merged_circle_remains_smooth() {
    let circle = PathBuilder::from_circle(12., 12., 8.).unwrap();
    let data = stroke_to_fill(
        &circle,
        &Stroke {
            width: 2.,
            ..Stroke::default()
        },
    )
    .unwrap();
    for contour in data.split('Z').filter(|c| !c.trim().is_empty()) {
        let coords: Vec<f64> = contour
            .split_whitespace()
            .filter_map(|s| s.parse().ok())
            .collect();
        let points: Vec<_> = coords.chunks_exact(2).map(|p| (p[0], p[1])).collect();
        for index in 0..points.len() {
            let a = points[index];
            let b = points[(index + 1) % points.len()];
            let c = points[(index + 2) % points.len()];
            let ab = (b.0 - a.0, b.1 - a.1);
            let bc = (c.0 - b.0, c.1 - b.1);
            let sin = (ab.0 * bc.1 - ab.1 * bc.0).abs() / (ab.0.hypot(ab.1) * bc.0.hypot(bc.1));
            assert!(
                sin < dashc_wasm::figma::vector_field::EDGE_COLORING_SIN_ALPHA,
                "{sin}"
            );
        }
    }
}

/// The signed areas of the contours. They have one sign for ink and the other
/// for a hole.
fn areas(data: &str) -> Vec<f64> {
    data.split('Z')
        .filter(|c| !c.trim().is_empty())
        .map(|contour| {
            let edges = polygon_edges(contour);
            edges
                .iter()
                .map(|(a, b)| a.0 * b.1 - a.1 * b.0)
                .sum::<f64>()
                / 2.
        })
        .collect()
}

/// Radius 8 around (12, 12), times `k`. `PathBuilder::from_circle` is less
/// precise than what these tests check.
fn circle(k: f32) -> Path {
    let (c, r, h) = (12. * k, 8. * k, 8. * 0.552_284_8 * k);
    let mut b = PathBuilder::new();
    b.move_to(c + r, c);
    b.cubic_to(c + r, c + h, c + h, c + r, c, c + r);
    b.cubic_to(c - h, c + r, c - r, c + h, c - r, c);
    b.cubic_to(c - r, c - h, c - h, c - r, c, c - r);
    b.cubic_to(c + h, c - r, c + r, c - h, c + r, c);
    b.close();
    b.finish().unwrap()
}

fn butt() -> Stroke {
    Stroke {
        width: 2.,
        line_join: LineJoin::Miter,
        ..Stroke::default()
    }
}

/// Lines that touch without an overlap must leave no edge inside the ink: the
/// field would draw a seam there. The stroker rounds their shared corners
/// differently.
#[test]
fn lines_that_touch_become_one_contour() {
    let mut seed = 7u32;
    let mut next = |range: u32| {
        seed = seed.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
        (seed >> 16) % range
    };
    let mut cases = vec![[(18.4, 10.8), (16.6, 12.6), (14.8, 14.4)]];
    while cases.len() < 500 {
        let d = (next(60) as f32 / 10. - 3., next(60) as f32 / 10. - 3.);
        if d.0.hypot(d.1) < 0.5 {
            continue;
        }
        let m = (8. + next(80) as f32 / 10., 8. + next(80) as f32 / 10.);
        cases.push([(m.0 - d.0, m.1 - d.1), m, (m.0 + d.0, m.1 + d.1)]);
    }
    // Also at a large scale and with negative coordinates.
    for (k, shift) in [(1f32, 0f32), (1000., 0.), (1., -30.)] {
        let stroke = Stroke {
            width: 2. * k,
            ..butt()
        };
        let convert = |a: [(f32, f32); 2], b: [(f32, f32); 2]| {
            let [a, b] = [a, b].map(|l| l.map(|p| ((p.0 + shift) * k, (p.1 + shift) * k)));
            let found = areas(&stroke_to_fill(&twice(&a, &b), &stroke).unwrap());
            assert_eq!(found.len(), 1, "{a:?} {b:?}: {found:?}");
            found[0].abs() / f64::from(k).powi(2)
        };
        for &[a, m, b] in &cases {
            let length = f64::from((b.0 - a.0).hypot(b.1 - a.1));
            let area = convert([a, m], [m, b]);
            assert!((area - 2. * length).abs() < 1e-3, "{area}");
            // The end of one line on the side of the other.
            let n = ((a.1 - b.1) / length as f32, (b.0 - a.0) / length as f32);
            let side = [1., 4.].map(|t| (m.0 + t * n.0, m.1 + t * n.1));
            if length > 2.5 {
                let area = convert([a, b], side);
                assert!((area - 2. * length - 6.).abs() < 1e-3, "{area}");
            }
        }
    }
}

#[test]
fn lines_with_a_small_gap_stay_apart() {
    let path = twice(&[(4., 12.), (12., 12.)], &[(12.001, 12.), (20., 12.)]);
    assert_eq!(areas(&stroke_to_fill(&path, &butt()).unwrap()).len(), 2);
}

/// A hole below a hundredth of a texel would only disturb the field around it.
/// A texel is 1/48 of the longer side.
#[test]
fn a_hole_too_small_for_the_field_is_filled() {
    // A frame around a hole of this width and height.
    let contours = |k: f32, width: f32, height: f32| {
        let stroke = Stroke {
            width: 2. * k,
            ..butt()
        };
        let (x, y) = ((2. + width) * k, (2. + height) * k);
        let mut b = PathBuilder::new();
        b.move_to(0., 0.);
        b.line_to(x, 0.);
        b.line_to(x, y);
        b.line_to(0., y);
        b.close();
        areas(&stroke_to_fill(&b.finish().unwrap(), &stroke).unwrap()).len()
    };
    for k in [0.01, 1., 1000.] {
        // The longer side is 4, so the limit is a square of 0.0083.
        assert_eq!(contours(k, 0.0075, 0.0075), 1, "{k}");
        assert_eq!(contours(k, 0.0095, 0.0095), 2, "{k}");
        // The longer side is 200, so the limit is an area of 0.174.
        assert_eq!(contours(k, 196., 0.0008), 1, "{k}");
        assert_eq!(contours(k, 196., 0.001), 2, "{k}");
    }
}

#[test]
fn ink_is_kept_whatever_its_size() {
    let path = twice(&[(0., 0.), (2000., 0.)], &[(0., 10.), (2., 10.)]);
    assert_eq!(areas(&stroke_to_fill(&path, &butt()).unwrap()).len(), 2);
}

#[test]
fn a_line_has_the_width_of_the_stroke() {
    let data = stroke_to_fill(&poly(&[(3., 5.), (23., 5.)]), &butt()).unwrap();
    let mut corners: Vec<P> = polygon_edges(&data).iter().map(|e| e.0).collect();
    corners.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let expected = [(3., 4.), (3., 6.), (23., 4.), (23., 6.)];
    assert_eq!(corners.len(), 4, "{corners:?}");
    for (a, b) in corners.iter().zip(expected) {
        assert!((a.0 - b.0).hypot(a.1 - b.1) < 1e-4, "{corners:?}");
    }
}

/// A miter reaches `1 / sin(angle / 2)` stroke half-widths from the corner.
#[test]
fn the_miter_limit_decides_between_miter_and_bevel() {
    for (angle, limits) in [(90f32, [1.3, 1.5]), (20., [5.6, 5.9])] {
        let half = (angle / 2.).to_radians();
        let (x, y) = (10. * half.sin(), 10. * half.cos());
        let path = poly(&[(-x, y), (0., 0.), (x, y)]);
        let reach = |miter_limit| {
            let stroke = Stroke {
                miter_limit,
                ..butt()
            };
            let edges = polygon_edges(&stroke_to_fill(&path, &stroke).unwrap());
            edges.iter().map(|e| -e.0.1).fold(0., f64::max)
        };
        let [bevel, miter] = limits.map(reach);
        assert!((miter - 1. / f64::from(half.sin())).abs() < 1e-3, "{miter}");
        assert!((bevel - f64::from(half.sin())).abs() < 1e-3, "{bevel}");
    }
}

#[test]
fn dashes_follow_the_offset_the_curve_and_the_closed_path() {
    let dashed = |path: &Path, cap, array: &[f32], offset| {
        let stroke = Stroke {
            line_cap: cap,
            dash: StrokeDash::new(array.to_vec(), offset),
            ..butt()
        };
        stroke_to_fill(path, &stroke).unwrap()
    };
    let line = poly(&[(0., 0.), (20., 0.)]);
    let edges = polygon_edges(&dashed(&line, LineCap::Butt, &[4., 4.], 3.));
    for (x, ink) in [
        (0.5, true),
        (1.5, false),
        (4.5, false),
        (5.5, true),
        (8.5, true),
        (9.5, false),
    ] {
        assert_eq!(inside((x, 0.), &edges), ink, "{x}");
    }
    // Dashes of no length with round caps are dots.
    let dots = dashed(&line, LineCap::Round, &[0., 4.], 0.);
    assert!(areas(&dots).len() >= 5, "{}", areas(&dots).len());
    for area in areas(&dots) {
        assert!((area.abs() - std::f64::consts::PI).abs() < 0.02, "{area}");
    }
    // A circle with 12 dashes, half ink.
    let circle = circle(1.);
    let dash = std::f32::consts::PI * 16. / 24.;
    let found = areas(&dashed(&circle, LineCap::Butt, &[dash, dash], 0.));
    let ink: f64 = found.iter().map(|a| a.abs()).sum();
    assert!((ink - 16. * std::f64::consts::PI).abs() < 0.1, "{ink}");
}

/// SVG 2 draws the dot of a subpath of no length when the pattern starts in a
/// dash.
#[test]
fn a_dashed_dot_follows_the_pattern() {
    let convert = |path: &Path, line_cap, dash: f32, offset| {
        let stroke = Stroke {
            line_cap,
            dash: StrokeDash::new(vec![dash, dash], offset),
            ..butt()
        };
        stroke_to_fill(path, &stroke)
    };
    let mut b = PathBuilder::new();
    b.move_to(5., 5.);
    b.line_to(5., 5.);
    b.move_to(10., 8.);
    b.close();
    let dots = b.finish().unwrap();
    for (cap, area) in [
        (LineCap::Round, std::f64::consts::PI),
        (LineCap::Square, 4.),
    ] {
        let data = convert(&dots, cap, 4., 0.).unwrap();
        let found = areas(&data);
        assert_eq!(found.len(), 2);
        assert!(
            found.iter().all(|a| (a.abs() - area).abs() < 0.02),
            "{found:?}"
        );
        let edges = polygon_edges(&data);
        assert!(inside((5., 5.), &edges) && inside((10., 8.), &edges));
        assert_eq!(convert(&dots, cap, 4., 5.), Err(StrokeError::NoOutline));
    }
    let none = convert(&dots, LineCap::Butt, 4., 0.);
    assert_eq!(none, Err(StrokeError::NoOutline));

    let with_line = twice(&[(5., 5.), (5., 5.)], &[(0., 9.), (24., 9.)]);
    let found = areas(&convert(&with_line, LineCap::Round, 4., 0.).unwrap());
    assert_eq!(found.len(), 4, "a dot and three dashes");
    // Above a million dashes the line cannot be drawn, so neither is the dot.
    let refused = convert(&with_line, LineCap::Round, 1e-5, 0.);
    assert_eq!(refused, Err(StrokeError::NoOutline));
}

/// The precision is relative to the size of the drawing.
#[test]
fn the_precision_does_not_depend_on_the_units() {
    for k in [0.01f32, 1., 1000.] {
        let stroke = Stroke {
            width: 2. * k,
            ..butt()
        };
        let circle = circle(k);
        for (p, _) in polygon_edges(&stroke_to_fill(&circle, &stroke).unwrap()) {
            let r = (p.0 / f64::from(k) - 12.).hypot(p.1 / f64::from(k) - 12.);
            assert!((r - 8.).abs() > 0.98 && (r - 8.).abs() < 1.02, "{r} at {k}");
        }
        // So flat that without the chord limit the error is about 0.06.
        let mut b = PathBuilder::new();
        b.move_to(0., 0.);
        b.cubic_to(8. * k, 0.083 * k, 16. * k, 0.083 * k, 24. * k, 0.);
        let data = stroke_to_fill(&b.finish().unwrap(), &stroke).unwrap();
        let top = polygon_edges(&data)
            .iter()
            .map(|e| e.0.1)
            .fold(0., f64::max);
        let expected = 1. + 0.75 * 0.083;
        assert!(
            (top / f64::from(k) - expected).abs() < 0.024,
            "{top} at {k}"
        );
    }
}
