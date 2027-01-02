//! Geometry conversion for SVG artwork. The importer itself is story #774.
//!
//! What becomes one shape and what is refused is in
//! `docs/specification/08-svg-vocabulary-profile.md`.
//!
//! `usvg` replaces the join `arcs` with `miter` without an error, so an importer
//! has to refuse `arcs` before it parses with `usvg`.

pub mod stroke;

use i_overlay::core::fill_rule::FillRule;
use i_overlay::float::simplify::SimplifyShape;

type Coordinate = [f64; 2];

/// The area that `rule` fills, as contours that neither cross nor overlap.
///
/// Two contours that touch have to share their points exactly, or the merge
/// leaves a slit between them, which the field shows as a seam. The stroker works
/// in `f32` and rounds such points differently, so they are joined first.
pub(crate) fn merge_contours(
    mut contours: Vec<Vec<Coordinate>>,
    rule: FillRule,
) -> Vec<Vec<Coordinate>> {
    let largest = contours
        .iter()
        .flatten()
        .flatten()
        .fold(0f64, |m, v| m.max(v.abs()));
    // 32 times the rounding error of an `f32` of this size.
    join_points(&mut contours, largest * 32. * f64::from(f32::EPSILON) / 2.);

    let side = [0, 1].map(|axis| {
        let values = contours.iter().flatten().map(|p| p[axis]);
        values.clone().fold(f64::MIN, f64::max) - values.fold(f64::MAX, f64::min)
    });
    // A hole below a hundredth of a texel, for a field of 48 texels. It cannot
    // be seen, but its edges would disturb the field around it.
    let smallest_hole = (side[0].max(side[1]) / 480.).powi(2);
    contours
        .simplify_shape_as::<i64>(rule)
        .into_iter()
        .flat_map(|shape| {
            let keep = move |(index, hole): &(usize, Vec<Coordinate>)| {
                *index == 0 || area(hole) >= smallest_hole
            };
            shape.into_iter().enumerate().filter(keep)
        })
        .map(|(_, contour)| contour)
        .collect()
}

fn area(contour: &[Coordinate]) -> f64 {
    let next = contour.iter().cycle().skip(1);
    let twice: f64 = contour
        .iter()
        .zip(next)
        .map(|(a, b)| a[0] * b[1] - a[1] * b[0])
        .sum();
    (twice / 2.).abs()
}

/// Gives points closer than `reach` one position, and adds a point to an edge
/// where a point of another edge lies on it.
fn join_points(contours: &mut [Vec<Coordinate>], reach: f64) {
    let near = |a: Coordinate, b: Coordinate| (a[0] - b[0]).hypot(a[1] - b[1]) <= reach;
    let mut order: Vec<(usize, usize)> = contours
        .iter()
        .enumerate()
        .flat_map(|(c, contour)| (0..contour.len()).map(move |p| (c, p)))
        .collect();
    order.sort_by(|a, b| {
        let [a, b] = [a, b].map(|i| contours[i.0][i.1]);
        a[0].total_cmp(&b[0]).then(a[1].total_cmp(&b[1]))
    });
    // The joined points, in the order of x.
    let mut points: Vec<Coordinate> = Vec::new();
    for (c, p) in order {
        let point = &mut contours[c][p];
        let close = points.iter().rev().take_while(|q| point[0] - q[0] <= reach);
        match close.copied().find(|&q| near(q, *point)) {
            Some(joined) => *point = joined,
            None => points.push(*point),
        }
    }
    for contour in contours {
        contour.dedup();
        let mut split = Vec::with_capacity(contour.len());
        for (i, &a) in contour.iter().enumerate() {
            let b = contour[(i + 1) % contour.len()];
            split.push(a);
            let d = [b[0] - a[0], b[1] - a[1]];
            let length = d[0].hypot(d[1]);
            let first = points.partition_point(|q| q[0] < a[0].min(b[0]) - reach);
            let mut on_edge: Vec<(f64, Coordinate)> = points[first..]
                .iter()
                .take_while(|q| q[0] <= a[0].max(b[0]) + reach)
                .filter(|&&q| q != a && q != b)
                .filter_map(|&q| {
                    let r = [q[0] - a[0], q[1] - a[1]];
                    let along = (r[0] * d[0] + r[1] * d[1]) / length;
                    let away = (d[0] * r[1] - d[1] * r[0]).abs() / length;
                    (along > 0. && along < length && away <= reach).then_some((along, q))
                })
                .collect();
            on_edge.sort_by(|a, b| a.0.total_cmp(&b.0));
            split.extend(on_edge.into_iter().map(|(_, q)| q));
        }
        *contour = split;
    }
}
