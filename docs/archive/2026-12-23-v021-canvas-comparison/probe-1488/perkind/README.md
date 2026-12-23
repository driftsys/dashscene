# perkind at 16.0 Mpx (current)

Regenerated after the 2 Mpx run sat at the panel rate. The 2 Mpx set is kept in
`perkind-2mpx/` (its README is the original text). Same layout rules, but:

- Tile = sqrt(16e6/32) = 707.107 px = 523.783 units (1.35 px/unit); 32 tiles =
  **16.000 Mpx** nominal (about 16.1 Mpx with the 1 px per side quad margin).
- Grid: 8x4, step 60 x 80 units, top-left (168, 18), cluster 944x764 units
  inside the 1280x800 root; overlap about 9 x 6 deep. Alpha 0.9 everywhere.
- Stroke: Inside, width 84.85 units (30/185.185 of the side) = 114.5 px.
- Glyph: "@" Inter 400, size 508 (plane 492 x 523.7 units). Quad area per glyph
  0.999 * 508^2 = 257,800 units^2 = 469,830 px^2; 32 glyphs = **15.03 Mpx**
  (94 % of 16.0). Divide the glyph row's time by 15.03, not 16.0.
- Verified: `dashc check` valid on all five; `dashscene_core::load_document`
  gives 33 rects and 33 pieces each (no tile cut, no core).
- The APK was NOT built: the Unity build was refused by the permission
  classifier in this session. Entry indexes are unchanged (6 to 10).

The sections below describe the 2 Mpx set; only the numbers above differ.

# probe-1488 perkind: five per-kind documents for the Unity showcase player

Scratch probe for issue #1413, mirroring `probe-1449/per_kind.rs`. Never pushed.
Worktree: `<worktrees>/p1488-perkind`
(detached at f20339b).

Files: `perkind-{solid,linear,radial,stroke,glyph}.dsb`; generator `perkind.rs`
(runs as `cargo run -p dashc --example perkind -- goldens/dsb`, from
`crates/dashc/examples/`); glyph-quad measurement `pk_quads.rs` (from
`crates/dashscene-typeset/examples/`); `scratch.patch` (`git diff --binary`
of the justfile, the log line, and the five .dsb files added with `git add -N`).

## Unit to pixel mapping

Player drawable 2340x1080, document framing (camera orthographicSize) 400, so
800 document units span the 1080 px height: 1 unit = 1.35 px. The camera
(DemoBuild) sits at x = 400 * 1280/800 = 640, y = 400, so the 1280x800 root
frame is centred; the visible width is 2 * 400 * 2340/1080 = 1733 units.

## What each document draws

Every document: one root frame 1280x800 (no paint), 32 child nodes, each a
square of TILE = 2000/10.8 = 185.185 units = 250.0 px. Tile i has top-left
(338 + 60*(i%8), 188 + 80*(i/8)) units (8x4 grid, heavily overlapping, about
7 layers deep, cluster 605x425 units, centred). Drawn in index order. Every
colour has alpha 0.9; node opacity is 1; no shadow, blur, image, vector or group.

| file | tile |
| --- | --- |
| perkind-solid | solid fill (0.8, 0.3, 0.4, 0.9) |
| perkind-linear | linear gradient, 4 stops, colour (i/3, 1-i/3, 0.5), all alpha 0.9, handles (0,0) (1,0) (0,1) |
| perkind-radial | the same 4 stops, radial |
| perkind-stroke | no fill; stroke only, width 30 units (40.5 px), Inside, colour (0.2, 0.7, 0.9, 0.9) |
| perkind-glyph | a text node per tile, "@" in Inter 400, size 178, line height 178, centred both axes, colour (0.9, 0.9, 0.9, 0.9); the tile has no fill, so only the glyph quad is shaded |

## Shaded quad area

Solid, linear, radial, stroke: 32 * (185.185 * 1.35 px)^2 = 32 * 250^2 =
**2,000,000 px = 2.000 Mpx**, the figure probe-1449 holds. The vertex stage
grows a quad by `margin = outset + EdgeWidth` per side (DashsceneInstance.hlsl);
EdgeWidth is 1 device px (0.741 units) and an Inside stroke has no outset, so
the quad actually rasterised is about 252x252 px: **2.032 Mpx** (+1.6 %), the
same for all four kinds.

Glyph: not the tile. The quad is the glyph's MSDF plane bounds times the em
size. Inter '@' (largest plane in the ASCII set, `pk_quads`): plane 0.969 x
1.031 em = 0.999 em^2. At size 178 units: 172.5 x 183.5 units = 31,654 units^2
= 57,690 px^2 per glyph (92 % of a tile). 32 glyphs = **1.846 Mpx** (+ the same
1 px margin: about 1.88 Mpx). That is 8 % less than the other four. The ns/px
for the glyph row should be computed against 1.846 Mpx, not 2.0. Glyph
placement inside the tile (vertical centring of the line box) was not
verified by rendering; it moves the quad by under about 0.1 em and does not
change its area.

## Occlusion pass

`crates/dashscene-core/src/occlusion.rs`: an opaque core is a rect with
opacity 1, unrotated, whose base fill is a solid at alpha exactly 1 or a
gradient with stops and every stop at alpha exactly 1 (`solid_alpha`,
`stops_alpha`, `fill_alpha`; no fill and image fills are Translucent). Alpha 0.9
on every fill makes no tile a core, the stroke and glyph tiles have no fill, so
nothing is cut. Checked by loading each .dsb through `dashbuf::open_verified` and
`dashscene_core::load_document`: 33 rects (root + 32) and 33 pieces for every
document, so no rect was cut or dropped.

## Validation

`dashc check` reports each file valid; `compile` runs the load gate before
emission; `cargo test -p package-gate` passes with the scratch edits. Not
run: Unity build, device, the player's own load.

## Player entry indexes

`unity-demo-android` lists 3 documents before these, and the player has 3
scenes first. 0-based player index: solid 6, linear 7, radial 8, stroke 9,
glyph 10 (1-based 7 to 11).

## Risks

- The glyph entry is `text: true`, which the android recipe's own comment says
  is left out on Android (issue #1332). The resolver commit c4d68ad
  (`StreamingAssetText.ReadBytes` reads APK ranges) may have made it work, but
  that is unverified; the cascade files are staged by the recipe already.
- Tile sizes assume Screen is exactly 2340x1080 and the camera keeps
  orthographicSize 400 (the player logs both).
