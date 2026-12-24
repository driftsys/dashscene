use dashscene_typeset::atlas::AtlasMetrics;
fn main() {
    let m = AtlasMetrics::from_bytes(&std::fs::read("corpus/fonts/../atlas/inter-ascii/atlas.metrics").unwrap()).unwrap();
    let font = std::fs::read("corpus/fonts/inter/Inter-Regular.otf").unwrap();
    let face = ttf_parser::Face::parse(&font, 0).unwrap();
    println!("px_per_em {} range {} upem {} asc {} desc {}", m.atlas.px_per_em, m.atlas.distance_range_px, m.font.units_per_em, m.font.ascender, m.font.descender);
    for c in "MWB@8%&QOGm".chars() {
        let g = face.glyph_index(c).unwrap().0;
        let e = m.glyphs.iter().find(|e| e.glyph_id == g).unwrap();
        let p = e.plane_em.unwrap();
        println!("{c} gid {g} adv {} plane {:?} w {:.3} h {:.3} area_em2 {:.4}", e.advance_units as f32 / m.font.units_per_em as f32, p, p[2]-p[0], p[3]-p[1], (p[2]-p[0])*(p[3]-p[1]));
    }
}
