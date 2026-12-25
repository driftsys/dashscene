# Probe 2 for #1504: per-corner arithmetic and one program per kind (2026-12-24)

**With DE as the brief defines it, one scene of three reaches the Canvas.** `layout` does
(1.515 against 2.166 ms). `typography` misses by 0.712 ms and `surfaces` by 2.119 ms.

**What DE leaves is mostly clip code.** `DS_HAS_CLIPS` is a keyword of the document, so one
clipped instance puts the clip loop in every program. Choosing it per run (arm XC) brings
`typography` to 0.044 ms below the Canvas. `surfaces` needs two more steps (arm XG): one
program per gradient type and square or rounded solid, and strokes drawn without their empty
middle. It is then 0.082 ms below the Canvas.

**The two `TEXTURE2D_FLOAT` declarations cost nothing.** Plain `TEXTURE2D` is slower.

## Build and method

- `fb1be677` plus scratch edits. Unity 6000.3.23f1, Pixel 5, Adreno 620, Vulkan, 2340x1080,
  rotated display at physical size, `-pulse 0`.
- Player 2 gives every number below unless stated: sha256
  `1259e9b4c050693a4d03c81fdb076490ed22918cd5eedf2f26a46cea505c6f61`,
  `patches/player2-on-fb1be677.patch`. All arms and both controls are in it.
- Player 1, sha256 `ad1f3876aa7eeecbdd2ac8e9fd437874bcc24192e68d975bbdd6403466ec13e5`,
  `patches/player1-on-fb1be677.patch`. It gave the first A0 reading. Its full round stopped
  part way when the log stream from the phone ended (`raw/player1-r1-incomplete`). It already
  showed the clip effect, so player 2 was built with more arms.
- The arms alternate inside a launch, by key. The controls are selected the same way, not by
  a launch with `-renderer canvas` or `-renderer none`. Player 2 has one launch per entry.
- A reading is the mean of four 240-frame windows after one is dropped. It is refused unless
  each line names the arm, renderer, entry, extent and the keywords read back from the drawn
  materials. The installed hash was checked before each launch.
- Two rounds, the second in reverse order of entries and arms. Largest spread: 0.048 ms
  (`typography`, XF). Floor 0.691 ms, 14 readings, 0.688 to 0.700. Battery 19.7 to 21.5 C.

## Arms

| arm | what differs from A |
| --- | --- |
| A | nothing |
| A0 | plain `TEXTURE2D` for the strip and the atlas |
| D | per-corner arithmetic in the vertex stage, lengths in units of the edge width |
| E | one program per kind: solid, gradient, stroke, glyph |
| DE | D and E |
| DC | D, and the clip code chosen per run: none, one box from interpolants, or the loop |
| EC, XC | E, and DE, with the clip code chosen per run (EC always uses the loop) |
| XF | XC, and separate programs for square and rounded solids, linear and other gradients |
| XG | XF, one program per gradient type, and strokes as four quads round their empty middle |
| K, KX, KG | a constant colour, with the draws of A, XF and XG |

DC, EC, XC, XF, XG, KX and KG are additions, made because DE left a gap. In the arms that
choose clips per run, an instance that lies fully inside its clip boxes counts as unclipped.

## 1. A0 against A

GPU frame time mean, ms, round 1 / round 2.

| entry | player | A | A0 | A0 minus A |
| --- | --- | ---: | ---: | ---: |
| `surfaces` | 1 | 6.915 / 6.920 | 6.950 / 6.960 | +0.038 |
| G1 | 1 | 2.640 / 2.630 | 2.680 / 2.667 | +0.039 |
| S1 | 1 | 1.442 / 1.460 | 1.492 / 1.485 | +0.038 |
| `surfaces` | 2 | 6.897 / 6.933 | 6.967 / 6.973 | +0.055 |
| G1 | 2 | 2.638 / 2.640 | 2.670 / 2.678 | +0.035 |
| S1 | 2 | 1.442 / 1.450 | 1.492 / 1.510 | +0.055 |

In player 2, A0 is also slower on `typography` (+0.036), `layout` (+0.178), RR1 (+0.062)
and A6 (+0.329). **Refuted:** that the declarations cost up to 0.75 ms on `surfaces`.

**Also refuted: that A0 draws wrong edges on `layout`.** `edges.py` gives 0 of 10 edges above
0.015, the same as A. The defect of #1509 needed the shader of before step 1. This does not
show that plain declarations are safe: A0 still has 16-bit values in the GLES text, and it
changes 534,542 pixels of `layout` by up to 2 levels.

## 2. Every arm

GPU frame time mean, ms.

| arm | S1 | RR1 | G1 | A6 | `surfaces` | `typography` | `layout` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 1.446 | 1.972 | 2.639 | 5.600 | 6.915 | 3.006 | 3.732 |
| A0 | 1.501 | 2.034 | 2.674 | 5.929 | 6.970 | 3.042 | 3.910 |
| D | 1.150 | 1.143 | 1.530 | 3.695 | 4.179 | 2.361 | 2.127 |
| E | 1.325 | 1.714 | 1.825 | 4.810 | 4.963 | 2.431 | 3.120 |
| DE | 1.000 | 1.000 | 1.490 | 2.580 | 4.311 | 2.324 | 1.515 |
| DC | | | | | 3.695 | 2.023 | 2.130 |
| EC | | | | | 4.877 | 2.610 | 3.115 |
| XC | 1.011 | 1.010 | 1.508 | 2.582 | 3.123 | 1.567 | 1.504 |
| XF | 0.999 | 1.010 | 1.095 | 2.540 | 2.386 | 1.584 | 1.497 |
| XG | 0.988 | 1.012 | 1.097 | 2.540 | 2.111 | 1.590 | 1.507 |
| K | 0.986 | 0.999 | 1.000 | 2.540 | 1.750 | 1.470 | 1.480 |
| KX | 0.990 | 0.990 | 0.999 | 2.540 | 1.793 | 1.488 | 1.490 |
| KG | 0.990 | 0.979 | 0.991 | 2.540 | 1.671 | 1.485 | 1.471 |
| Canvas | 1.043 | 1.022 | 1.098 | 2.576 | 2.192 | 1.611 | 2.166 |
| none | 0.695 | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 |

DC and EC were not timed on the four documents: those hold no clip, so the programs are
those of D and E. Both rounds: `table-rounds-1-2.txt`.

Ms per shaded megapixel above the floor. Area 1.2312 Mpx, from A's screenshots. The first
probe used 1.2335 for the painter; the difference is 0.2 %.

| arm | S1 | RR1 | G1 |
| --- | ---: | ---: | ---: |
| A | 0.61 | 1.04 | 1.58 |
| A0 | 0.66 | 1.09 | 1.61 |
| D | 0.37 | 0.37 | 0.68 |
| E | 0.52 | 0.83 | 0.92 |
| DE | 0.25 | 0.25 | 0.65 |
| XF | 0.25 | 0.26 | 0.33 |
| K | 0.24 | 0.25 | 0.25 |
| Canvas | 0.29 | 0.27 | 0.33 |

DE is at the constant-colour rate on solids. On G1 it is not: its program holds all four
gradient types. With the linear type alone (XF) the rate equals the Canvas's.

### Draws

| scene | today | E, DE, XC | XF | XG |
| --- | ---: | ---: | ---: | ---: |
| `surfaces` | 4 | 18 | 18 | 19 |
| `typography` | 11 | 11 (XC 12) | 12 | 12 |
| `layout` | 1 | 3 | 4 | 4 |

GPU cost of the extra draws, KX minus K: 0.043, 0.018 and 0.010 ms.

## 3. Each scene against the Canvas

| scene | DE minus Canvas | ratio | best arm | minus Canvas | ratio |
| --- | ---: | ---: | --- | ---: | ---: |
| `surfaces` | +2.119 | 1.97 | XG | -0.082 | 0.96 |
| `typography` | +0.712 | 1.44 | XC | -0.044 | 0.97 |
| `layout` | -0.651 | 0.70 | XF | -0.670 | 0.69 |

On `layout`, DE, XC, XF and XG are equal within the spread. The `typography` margin is
small: XC is below the Canvas in both rounds, while XF and XG are 0.02 to 0.03 below on the
mean with a spread of 0.04 to 0.05. Read it as equal to the Canvas, not as a clear win.

What the gap after DE is made of, by the arm that removes it:

| step | `surfaces` | `typography` |
| --- | ---: | ---: |
| clip code chosen per run (DE to XC) | -1.188 | -0.757 |
| square solids, linear gradients (XC to XF) | -0.737 | +0.017 |
| gradient types, hollow strokes (XF to XG) | -0.275 | +0.006 |

- **Clip code.** One of 375 glyphs on `typography`, and 4 of 88 instances on `surfaces`, are
  cut by a clip. Every other instance paid for the loop.
- **Gradients.** 2.55 of the 4.10 M unit2 of quad area on `surfaces` is gradient, 2.15 of it
  linear. This area is counted per quad, so overlaps count more than once.
- **Strokes.** Five strokes on `surfaces` have 0.70 M unit2 of quad, most of it empty. The
  constant-colour arm falls by 0.12 ms without it (KX to KG). XG changed the gradient types
  at the same time, so the 0.275 ms is not split between the two.
- **Text.** Glyph quads are 0.17 M unit2 on `typography` and 0.02 on `surfaces`. No arm
  isolates their cost.
- **Vertex cost and draw count** are small: K includes A's vertex work, and KX minus K is at
  most 0.043 ms.
- **What is left** on `surfaces` after XG is 0.44 ms above KG, its constant-colour version.

## 4. A real implementation

**D**

- Shader: the vertex stage computes the centred position, the clamped radii, the gradient
  coordinates, the stroke limits and the glyph's atlas coordinates. C#: no packing change.
- R-T5: possible, but not as written here. The probe repeats the box distance, the edge ramp,
  the stroke and the gradient formulas by hand in HLSL, which the rule forbids. A real change
  must split those functions in `sdf.wgsl` (the part per corner, the part per pixel) and
  regenerate `Sdf.hlsl`. `clamp_radii` and `gradient_local` are already separate there.
- Interpolants: 6 locations without clips, 9 with one clip box. Step 1 uses 8.
- Pictures are not identical: up to 60 pixels a scene, at most 2 levels.
- The radius is still selected per pixel, because the quadrant is not constant over a quad.

**E, and the clip key**

- Shader: a keyword per kind. This probe declares 9 for the overlay class and 1 for text.
  The variant count grows with each keyword set.
- C#: `DrawRouting.CutRuns` must also cut on the kind and the clip state, and the painter
  needs one material per program and per atlas, each bound to the heap tables.
- The clip key is the most valuable part and needs no change to the shading formulas. The
  test "fully inside its clip boxes" is new CPU logic and needs its own tests. The probe's
  version is conservative and does not apply to rotated instances.
- R-T5: the choice of program is composition, so E can be built within the rule.
- Draw count depends on the document. Kinds that alternate give one draw per instance. These
  three scenes do not show that case. **No CPU cost was measured**, neither for the extra
  draws nor for computing the keys on each drawn frame.
- A run's key can change during a transition. A real change must recut and rebind then.

**Hollow strokes (XG)**: 24 vertices per stroke, and a different vertex count per draw. The
seams of a rotated stroke were not checked.

**BatchRendererGroup path**: not touched and not measured. It would need interpolants of its
own for D and a material per batch command for E.

**OpenGL ES**: not run. The vertex stage already reads storage buffers, which GLES 3.1 and 3.2
do not guarantee (#1492). A clip box passed from the vertex stage adds `_DsClipBoxes` to them.

**Approximated in the probe**: materials are copies of the shipped ones; the keys are computed
for every instance on every drawn frame; the arms that build on D use hand-written formulas.

## 5. Do the scenes reach the Canvas with DE?

| scene | with DE | with the added steps |
| --- | --- | --- |
| `surfaces` | **no**, +2.119 ms | yes with XG, -0.082 ms; no with XF, +0.194 ms |
| `typography` | **no**, +0.712 ms | equal or slightly below, from XC on |
| `layout` | **yes**, -0.651 ms | yes |

D alone already brings `layout` to the Canvas (-0.039 ms).

## Pictures

A equals the pictures of the step 1 confirmation on all seven entries. Pixels that differ from
A, and the largest channel difference:

| arm | S1, A6 | RR1 | G1 | `surfaces` | `typography` | `layout` |
| --- | --- | --- | --- | --- | --- | --- |
| A0 | 0 | 1,231,195, 1 | 72,900, 1 | 15,332, 2 | 3,264, 2 | 534,542, 2 |
| E, EC | 0 | 0 | 0 | 0 | 0 | 0 |
| D, DE | 0 | 0 | 0 | 19, 1 | 60, 2 | 3, 1 |
| DC, XC, XF | 0 | 0 | 0 | 23, 1 | 60, 2 | 3, 1 |
| XG | 0 | 0 | 0 | 46, 1 | 60, 2 | 210, 1 |

For D and XC the positions were checked on player 1, which gave the same counts: all but one
pixel lie on a high-contrast edge or a glyph (`scripts/where.py`), as expected when a
position is interpolated after the division and not before it. XG's extra pixels are
attributed to its different stroke quads by inference. `edges.py`: 0 of 10 edges above 0.015
for every painter arm, largest 0.012. The Canvas has 8 above, as in the earlier session.

## Not explained

- On `surfaces`, DE is slower than D by 0.132 ms. The extra draws account for about 0.04.
- On `typography`, EC is slower than E by 0.179 ms, although it compiles less code.
- So the effects of the arms do not add up, and a real change must be measured as a whole.

## Inference, not measured

- That unused clip and gradient code costs time through a larger register footprint. No
  register count was read.

## Not verified

- Transitions (`-pulse 0.5`), CPU time, the GLES path, the BatchRendererGroup path.
- The compiled Vulkan binary. What each program contains was read in the GLES text (`gles/`).
- The GPU clock. If it falls under light load, the cheapest arms and the Canvas are
  overstated. Arms with similar times are compared fairly.
- Other documents: many clips, alternating kinds, rotated strokes. One device, one driver.

## State left behind

- Phone: player 2 installed and stopped, `user_rotation` 0, auto-rotate off, physical size
  (`phone-final-state.txt`).
- Worktree `dashscene-worktrees/p1504-step2`: detached at `fb1be677`, player 2's edits
  uncommitted. Nothing was committed or pushed.
- Raw `raw/`, screenshots `shots/` and `shots-player1/`, scripts `scripts/`, logs `logs/`.
