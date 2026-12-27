# The faithful Canvas shades what a careful team's Canvas would shade

    status   implemented and gardened into docs/design/unity-csharp-host.md, "The
             Canvas baseline: what it shades, and how it clips"
    date     2026-12-27
    source   the owner's ruling of 2026-12-27, "fix the Canvas"
    Refs     #1464, #1461, #1441

## What changes

The Canvas baseline draws the same picture as before, or one closer to the
painter's, and shades fewer pixels.

- **A. Stroke middles.** A stroke's `Image` sets `fillCenter = false`, and
  `CanvasSprites.Border` includes the stroke's inward reach, so the centre texel
  of every stroke sprite is transparent.
- **B. One `Image` for a solid fill and a solid stroke.** The sprite holds both
  colours, with the rect's opacity in them, and its tint is white. The first
  commit that changes either colour makes the rect two `Image`s, because the
  colours are then not static (D2 rule 2).
- **C. Clip regions.** Per clipped node, the first of these that is right:
  1. no clip box cuts its ink by more than the anti-aliasing band: nothing. The
     painter does the same in `DrawRouting.ClipStateOf`.
  2. a gradient with no stroke and no rotation, cut by one box: the baked
     texture is cut to the box and holds the box's rounded corners.
  3. a box whose straight edges alone cut the ink: `RectMask2D`.
  4. a box whose rounded corner cuts the ink: `Mask`.

| scene      | clipped node    | at 2340x1080                                  |
| ---------- | --------------- | --------------------------------------------- |
| surfaces   | `clip-overflow` | baked, a circle one tile wide                 |
| surfaces   | `mask-content`  | baked, a circle 0.76 of a tile wide           |
| typography | `clip-text`     | nothing: the line ends inside the box         |

A team exports the two circles as round images, because a `Mask` costs two more
draws of the circle and ends the batch. It puts no mask on a line that fits.

## Alternatives considered

- `Mask` for the two gradients: right, and dearer than the bake on every frame.
- `RectMask2D` for the two gradients: draws squares, which is the present
  defect in a smaller size.
- Re-baking the two-colour sprite when a colour changes: a readback per frame of
  an animated colour, where a team has two tinted `Image`s.
- Pinning the area in a Rust test over the scenes: it would compute what the
  Canvas should shade, not read what it does.

## Plan

1. `CanvasScene.Census` counts the images, the filled stroke middles, the masks
   and the shaded area from the meshes, and a judged run logs it. `-judge-size`
   sets the extent. Verified by the unchanged pictures, byte for byte.
2. Pin the census of the three scenes at 2340x1080, and the comparison band of
   each entry, in `just unity-demo <version> compare`; add
   `unity/render-gate/clip.dsb` to the entries of that action. Verified by a run
   that fails on the present Canvas.
3. A, then B, then C, each until its pins pass; package-gate scans for A and B.
4. One mutation for each new check.
