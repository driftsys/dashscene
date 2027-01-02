use std::fmt::{self, Write};

use i_overlay::core::fill_rule::FillRule;
use usvg::tiny_skia_path::{LineJoin, Path, PathBuilder, PathSegment, Point, Stroke, StrokeDash};

use super::{Coordinate, merge_contours};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum StrokeError {
    InvalidWidth,
    TooSmall,
    /// SVG draws nothing here, or the stroker gave up, for example above a
    /// million dashes. `tiny-skia-path` does not say which, so an importer must
    /// refuse the icon and not skip the path: `svg.no-outline` in the profile.
    NoOutline,
    UnsupportedMiterClip,
}

impl fmt::Display for StrokeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::InvalidWidth => "stroke width must be finite and positive",
            Self::TooSmall => "stroke is too small to convert",
            Self::NoOutline => "stroke produces no filled outline",
            Self::UnsupportedMiterClip => "stroke join miter-clip is unsupported",
        })
    }
}

impl std::error::Error for StrokeError {}

/// Converts a stroke in local path coordinates to closed contours that do not
/// overlap, as path data that `VectorPath` accepts with `WindingRule::NonZero`.
///
/// The merge is what makes the outline bakeable. The distance field measures
/// every edge, so an edge inside the filled area would draw a seam.
///
/// The stroke is centred on the path, the only alignment that SVG has.
pub fn stroke_to_fill(path: &Path, stroke: &Stroke) -> Result<String, StrokeError> {
    if !stroke.width.is_finite() || stroke.width <= 0. {
        return Err(StrokeError::InvalidWidth);
    }
    if stroke.line_join == LineJoin::MiterClip {
        return Err(StrokeError::UnsupportedMiterClip);
    }

    // A larger scale makes the stroker's curves more precise. It measures
    // curves against a multiple of 1 / scale, so the precision follows the drawing's size.
    let bounds = path.bounds();
    let extent = bounds.width().max(bounds.height()).max(stroke.width);
    let scale = 500. / extent;
    if !scale.is_finite() {
        return Err(StrokeError::TooSmall);
    }
    let dashed;
    let path = if let Some(dash) = &stroke.dash {
        dashed = dash_path(path, dash, scale).ok_or(StrokeError::NoOutline)?;
        &dashed
    } else {
        path
    };
    let outline = path.stroke(stroke, scale).ok_or(StrokeError::NoOutline)?;
    let bounds = outline
        .compute_tight_bounds()
        .ok_or(StrokeError::NoOutline)?;
    let tolerance = f64::from(bounds.width().max(bounds.height())) / 1000.;
    let contours = flatten(&outline, tolerance);
    let merged = merge_contours(contours, FillRule::NonZero);
    if merged.is_empty() {
        return Err(StrokeError::NoOutline);
    }
    let mut result = String::new();
    for contour in &merged {
        for (index, &[x, y]) in contour.iter().enumerate() {
            let command = if index == 0 { 'M' } else { 'L' };
            write!(result, "{command} {x} {y} ").unwrap();
        }
        result.push_str("Z ");
    }
    Ok(result)
}

/// `Path::dash` drops a subpath of no length, which SVG draws as a dot when the
/// pattern starts in a dash. Returns nothing when another subpath cannot be
/// dashed, so that no ink is lost without an error.
fn dash_path(path: &Path, dash: &StrokeDash, scale: f32) -> Option<Path> {
    let dashed = path.dash(dash, scale);
    let mut dots = Vec::new();
    let mut start = Point::zero();
    let mut moved = true;
    let mut drawn = false;
    let mut has_line = false;
    for segment in path.segments().chain([PathSegment::MoveTo(start)]) {
        let points: &[Point] = match &segment {
            PathSegment::MoveTo(p) => {
                if drawn && !moved {
                    dots.push(start);
                }
                (start, moved, drawn) = (*p, false, false);
                continue;
            }
            PathSegment::LineTo(p) => &[*p],
            PathSegment::QuadTo(a, p) => &[*a, *p],
            PathSegment::CubicTo(a, b, p) => &[*a, *b, *p],
            PathSegment::Close => &[],
        };
        drawn = true;
        moved |= points.iter().any(|p| *p != start);
        has_line |= moved;
    }
    // `StrokeDash` does not show its offset, so a short line answers whether
    // the pattern starts in a dash.
    let starts_in_dash = || {
        let mut line = PathBuilder::new();
        line.move_to(0., 0.);
        line.line_to(1. / scale, 0.);
        let first = line.finish()?.dash(dash, scale)?.points()[0];
        Some(first == Point::zero())
    };
    if dots.is_empty() || (has_line && dashed.is_none()) || starts_in_dash() != Some(true) {
        return dashed;
    }
    let mut all = PathBuilder::new();
    if let Some(dashed) = &dashed {
        all.push_path(dashed);
    }
    for dot in dots {
        all.move_to(dot.x, dot.y);
        all.line_to(dot.x, dot.y);
    }
    all.finish()
}

fn coordinate(point: Point) -> Coordinate {
    [point.x.into(), point.y.into()]
}

fn subtract(a: Coordinate, b: Coordinate) -> Coordinate {
    [a[0] - b[0], a[1] - b[1]]
}

fn length(p: Coordinate) -> f64 {
    p[0].hypot(p[1])
}

fn cross(a: Coordinate, b: Coordinate) -> f64 {
    a[0] * b[1] - a[1] * b[0]
}

fn dot(a: Coordinate, b: Coordinate) -> f64 {
    a[0] * b[0] + a[1] * b[1]
}

fn flatten(path: &Path, tolerance: f64) -> Vec<Vec<Coordinate>> {
    let mut contours = Vec::new();
    let mut contour = Vec::new();
    let mut previous = [0.; 2];
    for segment in path.segments() {
        match segment {
            PathSegment::MoveTo(p) => {
                if !contour.is_empty() {
                    contours.push(std::mem::take(&mut contour));
                }
                contour.push(coordinate(p));
            }
            PathSegment::LineTo(p) => contour.push(coordinate(p)),
            PathSegment::QuadTo(a, p) => {
                flatten_curve(
                    [previous, coordinate(a), coordinate(p)],
                    tolerance,
                    0,
                    &mut contour,
                );
            }
            PathSegment::CubicTo(a, b, p) => {
                flatten_curve(
                    [previous, coordinate(a), coordinate(b), coordinate(p)],
                    tolerance,
                    0,
                    &mut contour,
                );
            }
            PathSegment::Close => {
                if !contour.is_empty() {
                    contours.push(std::mem::take(&mut contour));
                }
            }
        }
        if let Some(&last) = contour.last() {
            previous = last;
        }
    }
    if !contour.is_empty() {
        contours.push(contour);
    }
    contours
}

/// The control polygon bounds the curve and its tangent directions. Limit
/// each chord's tangent deviation to 0.6 degrees, so adjacent chords turn
/// by at most 1.2 degrees on a smooth curve.
fn flatten_curve<const N: usize>(
    points: [Coordinate; N],
    tolerance: f64,
    depth: usize,
    output: &mut Vec<Coordinate>,
) {
    let chord = subtract(points[N - 1], points[0]);
    let chord_length = length(chord);
    let flat = chord_length > 0.
        && points.iter().all(|&point| {
            cross(chord, subtract(point, points[0])).abs() <= tolerance * chord_length
        })
        && points.windows(2).all(|pair| {
            let edge = subtract(pair[1], pair[0]);
            let projection = dot(edge, chord);
            projection >= 0. && cross(edge, chord).abs() <= projection * 0.0104723583
        });
    // At a cusp the tangent has no unique direction. Bound subdivision at
    // machine-scale distances to avoid repeatedly splitting a stationary point.
    if flat || depth == 24 || points.iter().all(|&p| p == points[0]) {
        output.push(points[N - 1]);
        return;
    }
    let mut work = points;
    let mut left = points;
    let mut right = points;
    for level in 1..N {
        for index in 0..N - level {
            work[index] = [
                (work[index][0] + work[index + 1][0]) * 0.5,
                (work[index][1] + work[index + 1][1]) * 0.5,
            ];
        }
        left[level] = work[0];
        right[N - level - 1] = work[N - level - 1];
    }
    flatten_curve(left, tolerance, depth + 1, output);
    flatten_curve(right, tolerance, depth + 1, output);
}

#[cfg(test)]
mod tests {
    use super::*;

    fn chords(points: [Coordinate; 4], tolerance: f64) -> Vec<Coordinate> {
        let mut output = vec![points[0]];
        flatten_curve(points, tolerance, 0, &mut output);
        output
    }

    #[test]
    fn a_shallow_curve_is_split_by_the_chord_error() {
        // Every tangent is within 0.6 degrees of the chord, and the middle is
        // 0.06 away from it.
        let curve = [[0., 0.], [8., 0.08], [16., 0.08], [24., 0.]];
        assert_eq!(chords(curve, 1.).len(), 2);
        assert!(chords(curve, 0.024).len() > 2);
    }

    #[test]
    fn a_round_curve_turns_by_at_most_1_2_degrees() {
        let k = 0.5522847498;
        let points = chords([[1., 0.], [1., k], [k, 1.], [0., 1.]], 1.);
        let largest = points.windows(3).fold(0f64, |largest, p| {
            let (a, b) = (subtract(p[1], p[0]), subtract(p[2], p[1]));
            largest.max(cross(a, b).atan2(dot(a, b)).to_degrees())
        });
        assert!(largest <= 1.2, "{largest}");
    }
}
