# How a colour reaches the output, for the program `surfaces` draws with

Overlay, `DASHSCENE_PROCEDURAL` + `DS_HAS_CLIPS` + `DS_HAS_STROKES`, compiled GLES
text. Texts: shipped `gles/base/`, before Task 4 `gles/task3/`, after it
`gles/task4/`, the probe's B and C `gles/probe-b-c/`. Refs #1504.

`gles/task3/` already has the two `TEXTURE2D_FLOAT` declarations (Task 2).

## The paths

| value | shipped | before Task 4 (`task3`) | after Task 4 (`task4`) |
| --- | --- | --- | --- |
| solid colour | `_DsPaints` row into `u_xlat16_5`, **`mediump`** | the same row into `u_xlat2`, `highp` | `vs_TEXCOORD6.xyz`, flat `highp`, straight to `SV_Target0` |
| solid alpha | `u_xlat16_5.x`, **`mediump`** | `u_xlat2.x`, `highp` | `vs_TEXCOORD6.w`, `highp` |
| stroke colour, alpha | `_DsStrokes` word 0 into `u_xlat16_5`, **`mediump`** | the same into `u_xlat2`, `highp` | `vs_TEXCOORD6`, `highp` (alpha copied through `u_xlat2.x`) |
| stroke width, align | `_DsStrokes` word 1, `highp` | the same | `vs_TEXCOORD7.xy`, `highp` |
| gradient handles, frame | `_DsPaints`, `highp` | the same | `vs_TEXCOORD6`, `vs_TEXCOORD7.xyz`, `highp` |
| gradient colour, alpha | strip sample into `u_xlat16_5`, **`mediump`** | strip sample into `u_xlat2`, `highp` | the same as before |
| `SV_Target0` | `highp` | `highp` | `highp` |

In the shipped text the solid, the stroke and the strip sample share one
temporary, and it is `mediump` because the strip was a `mediump` sampler.

## What differs in the fragment arithmetic between `task3` and `task4`

The whole fragment diff was read. Beside the loads that are gone and temporaries
that are renamed or allocated differently:

1. Stroke arm, inner edge (`d - inner`). Before: `u_xlat0.x + (-inner)`. After:
   `(-inner) + u_xlat0.x`, in one `vec2` statement with the outer edge, which
   already had that order. The two operands of one addition are exchanged. The
   grouping is the same.
2. Stroke arm, `lessThan(align, ...)`: two unused lanes hold 0.0 and not
   0.5, 1.5.
3. Colours and alphas are read from an interpolant and not from a temporary.

No other operand order and no grouping changed. IEEE addition is commutative, so 1
cannot change a value.

**Checked by evaluation.** `text-equality/` turns the vertex and fragment text of
two directories into C++ (`clang++ -ffp-contract=off`), draws random instances of
every kind through both, and compares `SV_Target0` and `gl_Position` bit for bit.
All 20 texts of `task3` and `task4`: 0 differences in 300,000 instances each, and
in 1,000,000 for this program (`logs/task-4-text-equality.log`). Two controls
differ as they must: the two rows exchanged, and `opacity * alpha` grouped first
in the solid arm (349 instances, by the last bit). Limits: the texture sample is a
fixed function, precision qualifiers are ignored, and a driver may contract or
reorder in ways this does not model.

## The probe's +1 in blue

Pictures `probe-1504/shots-settled/surfaces-b.png` and `-c.png`, 11,775 px differ.

- **11,731 px are one node, `group-back`** (child of `tile-group` in
  `corpus/showcase/src/surfaces.rs`). They span x 1766..1913, y 535..681. The node
  starts at (1766.5, 534.7) and is 146.7 px wide by the scene's own layout
  arithmetic, and nothing else in the scene has that box.
- Its fill is `palette::CRIMSON`, (0.86, 0.24, 0.30). Blue is 0.30 x 255 = 76.5, a
  tie between two levels. As a 32-bit float it is 76.500003 and stores 77.
  Truncated to a 16-bit float it is 76.4502 and stores 76.
- The screenshots carry a Display P3 profile. sRGB (219, 61, 76) and (219, 61, 77)
  convert to (202.04, 74.08, 80.52) and (202.04, 74.08, 81.37); the pictures hold
  (202, 74, 80) in B and (202, 74, 81) in C.
  So the node is drawn opaque there, although `tile-group` states an opacity of
  0.55. Not looked into.
- In B's text, as in the shipped one, the solid colour is held in a `mediump`
  temporary (`u_xlat16_2`). In C's it goes from the interpolant to `SV_Target0`.

**So the source is the precision the colour was held at, not an operand order.** C
draws the value the scene states. Red and green of the same node do not move: they
are not near a tie. Inferred, not observed: that the Vulkan binary holds the same
temporary at 16 bits, and that the driver truncates. Rounding to nearest at 16 bits
would give 76.51, so 77. Issue #1509's fit has the same truncation.

- **The other 44 px** lie at x 665..951, y 107..131, on the glyphs of
  `header-subtitle`, whose fill alpha is 0.85. The text shader's shipped and B
  texts hold the fill in a `mediump` temporary (0.85 truncates to 0.849609, 0.1
  level); C's reads it from the interpolant. This is consistent with a last-level
  change on some pixels. It was not computed pixel by pixel.

## What this predicts for the phone session

- `float` against `after-float`: equal on `surfaces`. Both hold the colour at
  `highp`, so the difference moves to `before` against `float`.
- `before` against `float`: `group-back` gains one level of blue.
- Of the scene palette's channel values, only 0.30 (`CRIMSON` blue) and 0.52
  (`VIOLET` red) store another level when truncated. `surfaces` uses
  `VIOLET` in gradients only; `layout` has solid fills of it, so their red can gain
  one level there.
