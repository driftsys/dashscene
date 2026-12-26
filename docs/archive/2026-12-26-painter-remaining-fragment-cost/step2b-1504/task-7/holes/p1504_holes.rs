//! Scratch, not committed. Copy to crates/dashscene-gpu/tests/, run with
//! `cargo test -p dashscene-gpu --test p1504_holes -- --nocapture`, delete.
//! The scenes are built, pulsed at 0 and ticked as `shaded_area.rs` does.
use dashpaint::{Painter, Piece};
use dashscene_core::Arena;
use dashscene_gpu::{GpuPainter, Instance, InstanceKind};
const W: f32 = 2340.0;
const H: f32 = 1080.0;
const AA: f32 = 1.0;

fn clamp_radii(h: [f32; 2], r: [f32; 4]) -> [f32; 4] {
    let mut f = 1.0f32;
    for (sum, len) in [
        (r[0] + r[1], 2.0 * h[0]), (r[2] + r[3], 2.0 * h[0]),
        (r[1] + r[2], 2.0 * h[1]), (r[3] + r[0], 2.0 * h[1]),
    ] {
        if sum > 0.0 { f = f.min(len / sum); }
    }
    r.map(|v| v * f)
}
fn inset(lo: f32, r: [f32; 4]) -> f32 { (-lo).max(0.0) + r.iter().copied().fold(0.0, f32::max) + AA }
/// The quad's area on the screen, and the area of the hole inside it.
fn areas(i: &Instance, ext: &[[f32; 4]], inset: f32) -> (f64, f64) {
    let [x, y, w, h] = i.bounds;
    let reach = i.outset + AA;
    let mut lo = [x - reach, y - reach];
    let mut hi = [x + w + reach, y + h + reach];
    if let Some(row) = i.extent_row() {
        let e = ext[row];
        let g = i.grow_mask();
        lo = [if g & Instance::GROW_LEFT != 0 { e[0] - reach } else { e[0] },
              if g & Instance::GROW_TOP != 0 { e[1] - reach } else { e[1] }];
        hi = [if g & Instance::GROW_RIGHT != 0 { e[2] + reach } else { e[2] },
              if g & Instance::GROW_BOTTOM != 0 { e[3] + reach } else { e[3] }];
    }
    let mid = [x + w * 0.5, y + h * 0.5];
    let screen = [W, H];
    let on = |a: f32, b: f32, k: usize| f64::from((b.min(screen[k]) - a.max(0.0)).max(0.0));
    let (mut quad, mut hole) = (1.0, 1.0);
    for k in 0..2 {
        let (o, e) = ([x, y][k], [w, h][k]);
        quad *= on(lo[k], hi[k], k);
        let a = (o + inset).min(mid[k]).clamp(lo[k], hi[k]);
        let b = (o + e - inset).max(mid[k]).clamp(lo[k], hi[k]);
        hole *= on(a, b, k);
    }
    (quad, hole)
}
#[test]
fn holes() {
    for scene in ["surfaces", "typography", "layout"] {
        let s = showcase::SCENES.iter().find(|s| s.name == scene).unwrap();
        let mut arena = Arena::new();
        let mut live = (s.build)(&mut arena, W as u32, H as u32);
        (s.pulse)(&mut live, 0);
        let _ = live.tick(0.0, &mut arena);
        let c = arena.committed();
        let pack = |pieces: &[Piece]| {
            let mut p = GpuPainter::new();
            p.paint(c.rects(), c.paints(), c.images(), c.clips(), c.groups(), c.glyphs(), pieces, None);
            p
        };
        let p = pack(c.pieces());
        let buf = p.instances();
        println!("## {scene}");
        println!("| node box (x, y) | half-size | radii as given | clamped | width | align | instances | inset | probe's inset | hole | quad px | removed px | removed | probe removed px |");
        println!("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|");
        let mut seen: Vec<[f32; 4]> = Vec::new();
        let (mut tq, mut th, mut tp) = (0.0, 0.0, 0.0);
        let strokes: Vec<&Instance> = buf.instances().iter().filter(|i| i.kind == InstanceKind::Stroke.as_u32()).collect();
        for i in &strokes {
            if seen.contains(&i.bounds) { continue; }
            seen.push(i.bounds);
            let st = &c.paints().all_strokes()[i.row as usize];
            let lo = match format!("{:?}", st.align).as_str() {
                "Inside" => -st.width, "Center" => -st.width / 2.0, "Outside" => 0.0, _ => panic!(),
            };
            let half = [i.bounds[2] / 2.0, i.bounds[3] / 2.0];
            let r = clamp_radii(half, i.corners);
            let (ours, probe) = (inset(lo, r), inset(lo, i.corners));
            let (mut q, mut h, mut ph, mut n) = (0.0, 0.0, 0.0, 0);
            for j in strokes.iter().filter(|j| j.bounds == i.bounds) {
                assert_eq!(j.row, i.row);
                let (a, b) = areas(j, buf.extents(), ours);
                q += a; h += b; n += 1;
                ph += areas(j, buf.extents(), probe).1;
            }
            tq += q; th += h; tp += ph;
            println!("| {:.1}, {:.1} | {:.1} x {:.1} | {:?} | {:?} | {} | {:?} | {n} | {ours} | {probe} | {} | {q:.0} | {h:.0} | {:.1} % | {ph:.0} |",
                i.bounds[0], i.bounds[1], half[0], half[1], i.corners, r, st.width, st.align,
                if ours < half[0].min(half[1]) { "yes" } else { "no" }, 100.0 * h / q);
        }
        println!("total: {} stroke(s), {} instance(s), quads {tq:.0} px, removed {th:.0} px ({:.1} %), by the probe's rule {tp:.0} px\n",
            seen.len(), strokes.len(), if tq > 0.0 { 100.0 * th / tq } else { 0.0 });
    }
}
