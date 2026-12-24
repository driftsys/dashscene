# Step 1 of #1504 on the Pixel 5 (Task 6, 2026-12-24)

**`float` costs more than `before` by more than the band on all three scenes at rest (interim):
`surfaces` +0.058 ms (band 0.008), `typography` +0.253 (0.028), `layout` +0.292 (0.006).**
It costs less on RR1, G1 and A6, and the same on S1.

**The complete change, `after-float`, is lower than `before` on every document and scene**,
by 1.66 ms on S1 and 1.95 ms on G1 against bands of 0.014 and 0.024. It stays above the
Canvas on every one. **Issue #1509's cause is confirmed on the phone.** One picture rule is
exceeded as the screenshots state it: 108 pixels of `surfaces` differ by 2 levels in green
between `before` and `float`, where the rule says 1. See "Pictures".

## Build and method

- Commit `85c93064`, plus the probe's documents and its `justfile` part, plus
  `patches/arms.patch`. Unity 6000.3.23f1, Pixel 5, Adreno 620, Vulkan.
- One APK, `apks/unity-step1-1504.apk`, sha256
  `86c99cb2caa28d6c9dc39375f82751e184fb7ba82084cb81084a53fd851c5080`. Its hash was read on
  the device before and after every launch and matched each time.
- The arms are keywords in one player: `before`, `float`, `after-float`, chosen with `-arm`.
  Strict variant matching was on. The arm, the renderer, the entry, the extent and the
  keywords read back from the drawn materials are logged after every GPU window.
- Compiled GLES text, 18 variants (`logs/task-6-arms-text.log`): each arm is byte-identical
  to the text dumped from its unpatched tree (`gles/base`, `gles/task2`, `gles/task4b`).
  `_DsInstances` is in the fragment stage of `before` and `float`, not of `after-float`.
  Only `before` has a `mediump` value.
- Cost: `unity-frame-cost.sh`, rotated display at physical size, one launch per reading,
  25 s an entry. Rounds 1 and 2 at rest visit all five renderers, the second in reverse
  order. Rounds p1 and p2 (`-pulse 0.5`) visit three, likewise.
- A reading is the mean of five 240-frame windows after the first is dropped. **112 of 112
  readings accepted, none refused.** No cell differed by more than 0.056 ms between rounds,
  so no third round was taken.
- Panel rate: all 112 compositor windows pass D1's three conditions (`session/cadence.txt`).
- Battery 24.1 to 27.2 C over the cost rounds, thermal status 0 throughout.

## Cost at rest

`gpu mean`, ms: round 1 / round 2, **mean**, spread. Scene rows are **interim**.

| entry | before | float | after-float | canvas | none |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` (interim) | 11.102 / 11.110, **11.106**, 0.008 | 11.164 / 11.164, **11.164**, 0.000 | 6.938 / 6.928, **6.933**, 0.010 | 2.184 / 2.184, **2.184**, 0.000 | 0.700 / 0.690, **0.695**, 0.010 |
| `typography` (interim) | 7.482 / 7.454, **7.468**, 0.028 | 7.720 / 7.722, **7.721**, 0.002 | 3.012 / 3.002, **3.007**, 0.010 | 1.630 / 1.630, **1.630**, 0.000 | 0.698 / 0.690, **0.694**, 0.008 |
| `layout` (interim) | 6.900 / 6.906, **6.903**, 0.006 | 7.196 / 7.194, **7.195**, 0.002 | 3.730 / 3.734, **3.732**, 0.004 | 2.154 / 2.172, **2.163**, 0.018 | 0.686 / 0.690, **0.688**, 0.004 |
| S1 | 3.102 / 3.102, **3.102**, 0.000 | 3.098 / 3.088, **3.093**, 0.010 | 1.438 / 1.452, **1.445**, 0.014 | 1.040 / 1.040, **1.040**, 0.000 | 0.690 / 0.690, **0.690**, 0.000 |
| RR1 | 3.230 / 3.230, **3.230**, 0.000 | 3.086 / 3.096, **3.091**, 0.010 | 1.988 / 1.968, **1.978**, 0.020 | 1.040 / 1.040, **1.040**, 0.000 | 0.690 / 0.690, **0.690**, 0.000 |
| G1 | 4.586 / 4.610, **4.598**, 0.024 | 4.388 / 4.384, **4.386**, 0.004 | 2.656 / 2.640, **2.648**, 0.016 | 1.110 / 1.082, **1.096**, 0.028 | 0.688 / 0.690, **0.689**, 0.002 |
| A6 | 13.762 / 13.746, **13.754**, 0.016 | 13.510 / 13.566, **13.538**, 0.056 | 5.602 / 5.594, **5.598**, 0.008 | 2.572 / 2.578, **2.575**, 0.006 | 0.688 / 0.690, **0.689**, 0.002 |

Floor: 0.690 ms, 14 readings, 0.686 to 0.700.

`diag` documents only, ms per shaded megapixel above the floor. The area is 1.2312 Mpx a
layer for the painter and the Canvas, counted in the screenshots; A6 has six layers.

| document | before | float | after-float | Canvas |
| --- | ---: | ---: | ---: | ---: |
| S1, solid | 1.96 | 1.95 | 0.61 | 0.28 |
| RR1, rounded | 2.06 | 1.95 | 1.05 | 0.28 |
| G1, gradient | 3.17 | 3.00 | 1.59 | 0.33 |
| A6, solid | 1.77 | 1.74 | 0.66 | 0.26 |

## Cost in a transition (`-pulse 0.5`)

Only the scenes pulse; the four documents are at rest in these rounds too.

| entry | before | after-float | canvas |
| --- | ---: | ---: | ---: |
| `surfaces` (interim) | 10.946 / 10.940, **10.943**, 0.006 | 6.838 / 6.830, **6.834**, 0.008 | 2.166 / 2.160, **2.163**, 0.006 |
| `typography` (interim) | 7.526 / 7.502, **7.514**, 0.024 | 3.006 / 3.006, **3.006**, 0.000 | 1.664 / 1.666, **1.665**, 0.002 |
| `layout` (interim) | 6.860 / 6.860, **6.860**, 0.000 | 3.700 / 3.682, **3.691**, 0.018 | 2.180 / 2.184, **2.182**, 0.004 |
| S1 | 3.110 / 3.106, **3.108**, 0.004 | 1.440 / 1.440, **1.440**, 0.000 | 1.038 / 1.018, **1.028**, 0.020 |
| RR1 | 3.232 / 3.230, **3.231**, 0.002 | 1.960 / 1.960, **1.960**, 0.000 | 1.018 / 1.042, **1.030**, 0.024 |
| G1 | 4.620 / 4.612, **4.616**, 0.008 | 2.628 / 2.630, **2.629**, 0.002 | 1.110 / 1.130, **1.120**, 0.020 |
| A6 | 13.732 / 13.756, **13.744**, 0.024 | 5.594 / 5.590, **5.592**, 0.004 | 2.580 / 2.590, **2.585**, 0.010 |

## Acceptance

| rule | result |
| --- | --- |
| S1: `after-float` below `before` by more than the band | **met**: -1.657 ms, band 0.014 |
| G1: the same | **met**: -1.950 ms, band 0.024 |
| `float` not above `before` by more than the band | **not met on the three scenes** (interim): +0.058, +0.253, +0.292 ms |
| S1 beside the probe's variant C, above the floor | 0.755 against 0.74 ms. +0.015, with a band of 0.014 and the probe's value rounded to 0.01: no clear difference |
| G1 beside variant C | 1.958 against 1.75 ms: **+0.21, above the band** |
| Scenes near 6.18, 2.86, 3.63 ms (interim) | 6.93, 3.01, 3.73: **higher by 0.75, 0.15 and 0.10** |
| Scenes above the Canvas, as expected (interim) | yes: +4.75, +1.38, +1.57 ms at rest; +4.67, +1.34, +1.51 in a transition |

**Beside variant C, every entry.** ms above the floor for the documents, absolute for the
scenes (interim):

| entry | variant C | `after-float` | excess |
| --- | ---: | ---: | ---: |
| `surfaces` (interim) | 6.18 | 6.93 | **+0.75** |
| A6 | 4.69 | 4.91 | **+0.22** |
| G1 | 1.75 | 1.96 | **+0.21** |
| `typography` (interim) | 2.86 | 3.01 | **+0.15** |
| `layout` (interim) | 3.63 | 3.73 | **+0.10** |
| RR1 | 1.27 | 1.29 | +0.02, no clear difference |
| S1 | 0.74 | 0.76 | +0.02, no clear difference |

**`before` drifted on A6.** It reads 13.754 ms against the probe's 13.60 in its rounds 1 and
2, +0.15 with bands of 0.016 and 0.018. So part of A6's excess may be drift. On S1, RR1, G1
and the three scenes `before` is within 0.04 ms of the probe's shipped arm, so drift of that
kind does not explain their excess.

### `float` against `before`, per round

At rest (`review6/cost.py`, output in `session/review6-rerun/cost.txt`):

| entry | round 1 | round 2 | mean | band |
| --- | ---: | ---: | ---: | ---: |
| `surfaces` (interim) | +0.062 | +0.054 | +0.058 | 0.008 |
| `typography` (interim) | +0.238 | +0.268 | +0.253 | 0.028 |
| `layout` (interim) | +0.296 | +0.288 | +0.292 | 0.006 |
| S1 | -0.004 | -0.014 | -0.009 | 0.010 |
| RR1 | -0.144 | -0.134 | -0.139 | 0.010 |
| G1 | -0.198 | -0.226 | -0.212 | 0.024 |
| A6 | -0.252 | -0.180 | -0.216 | 0.056 |

The sign is the same in both rounds on every entry. **A fixed cost of the two declarations is
refuted**: RR1, G1 and A6 get cheaper. The likely cause is under "Inference".

## Pictures

Screenshots after 8 s at rest. Controls: a second launch of `before` and of `after-float`
gives the same pixels on all seven entries, and `before` equals the probe's shipped
pictures on all seven.

| entry | `float` to `after-float` | `before` to `float`, px | largest | rule |
| --- | --- | ---: | ---: | --- |
| `surfaces` | equal | 27,081 | 2 (108 px, green) | **1: exceeded in the screenshot** |
| `typography` | equal | 3,264 | 2 (1 px, blue, on a glyph) | 2 in a glyph, 1 elsewhere: met |
| `layout` | equal | 562,069 | 83, at edges; 1 elsewhere | 1 except at edges: met |
| S1, A6 | equal | 0 | 0 | met |
| RR1 | equal | 1,231,195 | 1 | met |
| G1 | equal | 72,900 | 1 | met |

`after-float` against `before` has the same numbers, since `float` and `after-float` are
equal in every pixel.

**The 108 pixels: the rule as written, 1 level in the screenshot, is exceeded.** They are one
run of colours in `tile-diamond`, x 1196 to 1303, y 339 to 446, neither an edge nor a glyph.
The screenshot goes from (115, 103, 204) to (116, 105, 204). The limit was not changed.

How many levels of the *drawn* frame that is, the screenshot does not decide:

- The PNG carries an `iCCP` profile, "Display P3 Gamut with sRGB Transfer", so its values are
  converted from the drawn sRGB ones.
- `scripts/levels.py` prints 1 level here. It accepts a conversion error of 0.55 of a level
  and reports the smallest difference that fits. For these pixels the minimum is 1 level at
  every tolerance from 0.503 up (`session/review6-rerun/conv.txt` covers 0.503 to 0.65). With
  ideal rounding (0.5) the smallest that fits is 2. An earlier version of this file did not
  state the tolerance.
- Calibration (`review6/f1.py`, `conv.py`): over 146 known colours of the baked strip in this
  tile, the conversion is deterministic, with an error of up to 0.62 of a level. Within that,
  the pair allows **1 to 3** drawn levels.
- One level is the most likely reading. That is inference.

Which arm is closer to the colour the document states at that place, computed from the
gradient and converted to P3 (`review6/f1.py`):

| source | red | green | blue |
| --- | ---: | ---: | ---: |
| analytic | 116.10 | 104.15 | 203.83 |
| `float`, `after-float` | 116 | 105 | 204 |
| `before` | 115 | 103 | 204 |
| Canvas, on 92 of the 108 px | 116 | 104 | 204 |

`float` is closer than `before` in red and in green. On the other 16 px the Canvas has another
colour, and they were not compared.

The other differing pixels of `surfaces`, `typography`, RR1 and G1 are consistent with one
drawn level at a tolerance of 0.55 in `levels.py`; larger differences are not excluded.

**RR1 is within the rule and not explained.** 1,231,192 of its 1,231,195 differing pixels gain
one level in red and one in blue. At the sampled pixel (400, 400) `float` equals the Canvas,
(174, 80, 98), and `before` is (173, 80, 97). The colour is held at 16 bits in `before`, but a
simple blend of the truncated colour over the background does not reproduce the step.

**`surfaces`, by node** (`session/attribution.txt`): `group-back` 11,731 px, all +1 in blue,
the same pixel count and box as in the probe; `tile-angular`, `tile-diamond`, `tile-linear`,
`tile-radial`, `clip-overflow`, `mask-content` and the header's gradient, 15,075 px together;
the header's glyphs 274 px, the area of the probe's 44 included; `frost` 1 px. None is left
unassigned. `group-back` is the crimson whose blue is a tie at 76.5, as `surfaces-text.md`
predicted. The gradients follow from the strip sample now being held at 32 bits. They did
not appear in the probe because variant C still held that sample at 16. Outside the 108
pixels no channel moves by more than one level in the screenshot. The causes were not computed
pixel by pixel.

**`layout`**: 37,230 px lie within one pixel of a node's outline. The other 524,839 are
inside the violet nodes (+1 red, 128,773) and the crimson ones (+1 blue, 396,066), the two
colours `surfaces-text.md` named.

**`typography` limit**, written before any comparison (`session/typography-limit.md`):
P is 9, so floor(255 / 2048 x 11) + 1 = 2 levels. Largest seen: 1, 1, 2.

## Edges of `layout`, and issue #1509

`edges.py` compares every pixel of each edge's straight part with the geometry. Control on
the probe's pictures: exit 1 with eight edges above 0.015 on `layout-a.png`, exit 0 on
`layout-b.png`.

| edge | before | float | after-float |
| --- | ---: | ---: | ---: |
| wide top | **0.045** | 0.008 | 0.008 |
| wide bottom | 0.006 | 0.012 | 0.012 |
| wide right | **0.491** | 0.000 | 0.000 |
| one top | **0.032** | 0.001 | 0.001 |
| one bottom | **0.034** | 0.003 | 0.003 |
| two top | **0.017** | 0.001 | 0.001 |
| two bottom | 0.014 | 0.001 | 0.001 |
| tall top | **0.042** | 0.003 | 0.003 |
| tall bottom | **0.078** | 0.007 | 0.007 |
| tall left | **0.065** | 0.000 | 0.000 |
| above 0.015, exit code | 8, exit 1 | 0, exit 0 | 0, exit 0 |

**The cause is confirmed.** `float` differs from `before` in the two texture declarations
alone, and it removes the defect. The Canvas also exits 1, with eight edges above: it draws
these edges on whole pixels. That is a different matter and was not a rule here.

## `robustBufferAccess`

The full device logs of the six picture launches, all tags, and of the sixteen cost launches
hold no line with "robust". The spec's "unverified" stays.

## Refuted

- That the two declarations cost nothing. They add 0.06 to 0.29 ms to the shipped shader on
  the scenes.
- That the cost of the declarations is fixed: RR1, G1 and A6 get cheaper.
- That the complete change costs what variant C did on `surfaces`, `typography`, `layout` and
  G1. A6 is also above it, with the drift stated under "Acceptance".

## Stands

- Moving the row reads to the vertex stage lowers every document and scene, at rest and in a
  transition, by 1.25 to 8.16 ms.
- It changes no pixel: `float` and `after-float` are equal everywhere.
- The painter is still above the Canvas on all seven entries.

## Inference, not measured

- **Why `float` is dearer on the scenes and cheaper on RR1, G1 and A6.** Most likely the
  larger programs, with clips and strokes, need more full-precision registers once nothing is
  held at 16 bits. No register count was read. The cheapest step that decides it is an
  offline compile of both arms for the Adreno 620, comparing the register counts; failing
  that, an arm with only the strip declared `TEXTURE2D_FLOAT`.
- **Why `after-float` is above variant C. The leading candidate is precision.** With
  interpolant numbers and precision normalised, the compiled GLES fragment text of the two is
  the same in all six variants, apart from unused declarations and one difference: the
  opacity is a `float` interpolant and not the `.x` of a `vec4` (`review6/cdiff.py`, output
  in `session/review6-rerun/cdiff.txt`). So precision is the only shader difference found that
  could plausibly account for the excess: C keeps the strip, the atlas and the shared colour
  temporary at 16 bits. It stays inference: the two were never read in one APK, the
  comparison is of GLES text and of the fragment stage, and `float` minus `before` does not
  predict the size (+0.06 against +0.75 ms on `surfaces`, -0.21 against +0.21 on G1).
  **The deciding experiment**: one APK with `after-float` and the same shader with plain
  `TEXTURE2D`, two interleaved rounds on `surfaces`, G1 and S1.
- **This session cannot say whether `after-float` carries a cost of the two declarations.** It
  has no arm with the complete change and without them.
- That the Vulkan binary holds the same `mediump` temporary as the GLES text. The picture
  result supports it; the binary was not read.

## Ruling (controller, 2026-12-24)

Step 1 ships with the two `TEXTURE2D_FLOAT` declarations.

- `float` is closer to the analytic colour than `before` on the 108 pixels of `surfaces` that
  were compared.
- With the declarations the edge fix does not depend on how the compiler allocates
  temporaries, and the editor gate's check, no 16-bit value in the fragment stage, depends on
  them.
- Cost if this is wrong: up to about 0.75 ms on `surfaces`, which is inference.
- The deciding experiment above is the first reading of step 2's probe. Nothing in step 1
  waits for it.

## Limits

- One device, driver and graphics API. The GPU clock was not read.
- The probe's variant C ran in another APK, with its arms alternating inside one launch.
- The four documents cover 49 % of the drawable, from the known camera-size defect.
- The compositor's frame count is low in some windows, 1,246 of about 1,505 in the worst
  (Canvas, G1, p2). The intervals it recorded there are regular and the player's GPU windows
  are complete, so the GPU readings are kept. CPU per presented frame from such a window
  would be too high; no CPU verdict is given here.
- `gpuFrameTime` went unread for up to 20 % of the frames of a cell (Canvas, `typography`,
  transition). The means exclude those frames.
- Only the ten edges the spec lists were compared with the geometry.

## State left behind

- Phone: this APK installed and stopped, physical size, `user_rotation` 0, auto-rotate off,
  the settings it was found with. Read back at 15:01:10: `session/phone-final-state.txt`.
- Worktree `dashscene-worktrees/p1504-step1`: detached at `85c93064`, with the probe's
  documents, the `justfile` edit and `arms.patch` uncommitted.
- Raw data `session/`; scripts `edges.py` and `scripts/` (the picture scripts need numpy and
  Pillow).
