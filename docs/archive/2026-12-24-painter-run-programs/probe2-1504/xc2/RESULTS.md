# Arm XC2: a clip key with two states (2026-12-24)

XC2 is XC, except that an instance not fully inside its clip boxes always draws with the
loop program. **XC2 does not cost the same as XC on `surfaces`: it is 0.220 ms slower.** On
`typography` and `layout` no difference was measured.

## Build and method

- Player 3: sha256 `355b30c1aec91c041873028124f20bdd2b22ef90771e8e74c49787db4f3f8932`,
  `player3-on-fb1be677.patch` (player 2's edits are included). The shader files are those of
  player 2; only the key, the readback and the logging changed.
- Method of `../RESULTS.md`, unchanged. Two rounds, the second in reverse order. No third
  round was needed: the largest spread is 0.042 ms (`surfaces`, EC). No reading was refused.
- The driver now also refuses a reading whose materials do not carry the expected clip
  programs. XC must show the one-box program and not the loop; XC2 the reverse.

## GPU frame time, mean of two rounds, ms

| arm | `typography` | `surfaces` | `layout` |
| --- | ---: | ---: | ---: |
| A | 3.010 | 6.906 | 3.731 |
| E | 2.416 | 4.955 | 3.119 |
| EC | 2.606 | 4.849 | 3.110 |
| DE | 2.321 | 4.301 | 1.495 |
| XC | 1.587 | 3.135 | 1.520 |
| **XC2** | **1.583** | **3.355** | **1.519** |
| Canvas | 1.617 | 2.194 | 2.154 |
| none | 0.691 | 0.690 | 0.690 |

| XC2 minus XC | round 1 | round 2 | mean | larger spread of the two arms |
| --- | ---: | ---: | ---: | ---: |
| `typography` | +0.025 | -0.035 | -0.005 | 0.035 |
| `surfaces` | +0.230 | +0.210 | +0.220 | 0.010 |
| `layout` | -0.002 | 0.000 | -0.001 | 0.002 |

- `layout` is a control: it has no clip, so both arms draw with the same programs.
- Some 240-frame windows are about 0.15 ms lower than their neighbours, in several arms and
  in player 2 also. The cause is not known. One such window is in XC2 on `typography`, round 2.
  The medians of the window p50 values there are 1.580 (XC) and 1.600 (XC2), so a difference
  of about 0.02 ms is not excluded. On `surfaces` they are 3.135 and 3.350.

## Clip states and draws

| scene | draws, XC and XC2 | XC: none / one box / loop | XC2: none / loop |
| --- | ---: | --- | --- |
| `typography` | 12 | 392 / 1 / 0 | 392 / 1 |
| `surfaces` | 18 | 84 / 4 / 0 | 84 / 4 |
| `layout` | 3 | 91 / 0 / 0 | 91 / 0 |

Counted from the materials drawn (`clip-states.txt`). No instance of these scenes has more
than one clip box.

The 4 instances on `surfaces` are non-linear gradients with 0.2047 M px of quad area. The
0.220 ms is about 1.07 ms per megapixel of clipped area. The clipped glyph on `typography`
has 0.0005 M px, so that scene cannot show this cost. The rate was measured on one kind.

## Pictures, XC2 against XC in the same player

`typography` and `layout`: identical. `surfaces`: **4 pixels differ, by at most 1 level**
(`pictures-where.txt`). At those 4 pixels XC2 equals A. XC2's `surfaces` picture equals
player 2's DE picture. `edges.py` on `layout`: 0 of 10 edges above 0.015, largest 0.012.

## EC against E on `typography`

EC is slower again: +0.190 ms, in both rounds. On `surfaces` it is faster, by 0.106 ms.

Read in the GLES text: without the loop, `E-solid` is compiled to a different structure. With
the loop, the square-corner calculation is in the `else` of a branch, and a pixel runs one
side. Without it, that calculation is moved before the branch and every pixel runs it, then
both results are selected at the end. `typography` has 2.25 M px of square solids.

**Inference, not tested:** this restructuring is the cause. The Vulkan binary was not read,
and no arm isolates the solids from the glyphs. With per-corner arithmetic the solid program
has no such branch, and there the program without the loop is faster (DE against XC).

## Storage buffers and interpolant locations (GLES text, `stages.txt`)

Vertex stage outputs, `SV_POSITION` not counted. Glyph is the `Text` shader.

| program | vertex buffers | locations written | locations read by the fragment stage | fragment buffers |
| --- | ---: | ---: | --- | ---: |
| XC2, no clip | 3 | 6 | solid 4, gradient 4, stroke 5, glyph 4 | 0 |
| XC2, loop | 3 | 7 | solid 6, gradient 6, stroke 7, glyph 6 | 1 |
| XC, one box | 4 | 9 | solid 7, gradient 7, stroke 8, glyph 7 | 0 |

The vertex buffers are `_DsInstances`, `_DsExtents` and one table: `_DsPaints` (solid,
gradient), `_DsStrokes` (stroke) or `_DsGlyphs` (glyph). The one-box programs add
`_DsClipBoxes`. In the loop programs the fragment stage reads `_DsClipBoxes`.

## Not verified

- Clipped solids, strokes or large clipped areas; instances with several clip boxes.
- Transitions, CPU time, GLES on a device, the BatchRendererGroup path, the Vulkan binary.
- The GPU clock. One device, one driver.

## State left behind

Phone: player 3 installed and stopped, `user_rotation` 0, auto-rotate off, physical size
(`phone-final-state.txt`). Worktree `p1504-step2`: player 3's edits uncommitted.
