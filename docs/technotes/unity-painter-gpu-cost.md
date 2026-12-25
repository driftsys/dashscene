# Technote — where the Unity painter's GPU time goes

    status   informative. Measured 2026-12-23 on one device, with two probes of
             2026-12-24 on the same one. The shader changed after them, in story
             #1504, so the rates here are not the current ones. Nothing depends on
             this note: the criterion, the verdicts and the rulings are in
             docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md,
             and the comparison table is in docs/design/android-toolchain.md,
             "The Unity painter beside a faithful Canvas (2026-12-23)"
    device   Pixel 5, Android 14, Adreno 620, Vulkan, 2340x1080 rotated,
             Unity 6000.3.23f1
    build    a scratch player at c66c3a2 (the head of PR #1499 before it was
             squashed), with the edits under `patches/` in the archive. Not
             committed
    raw      docs/archive/2026-12-23-v021-canvas-comparison/probe-1488/ —
             RESULTS.md section 7, `diag/` and `patches/`

On 2026-12-23 the Unity painter's GPU time was 3.1 to 5.1 times that of a
faithful Canvas on the three showcase scenes. This note says which part of a
frame that time is spent in, how that was found, and what was not found.

**In short: it is the work of the fragment shader.** A painted pixel cost the
painter about 1.96 ms per megapixel for a solid fill, against 0.26 for the
Canvas. The same painter with a fragment stage that returns a constant also cost
about 0.25. Neither a fixed cost nor a cost per instance explains the
difference.

## The question, as a model

A frame was modelled as

    GPU time = floor + F + I * instances + R * shaded megapixels

`floor` is the empty scene. `F` is a fixed cost paid as soon as the painter
draws anything. `I` is a cost per instance. `R` is a cost per shaded megapixel,
which depends on the kind of paint. Each term predicts a different result on a
suitable document, so each can be refuted.

## The arms

Eight documents were added to the demo player beside the three showcase scenes:

| arm    | content                                                                                   | what it isolates           |
| ------ | ----------------------------------------------------------------------------------------- | -------------------------- |
| `E0`   | an unpainted root                                                                         | the floor, with a document |
| `E1`   | one rect of 3x3 px                                                                        | `F`                        |
| `N400` | 400 such rects                                                                            | `I`                        |
| `S1`   | one large square solid rect, alpha 1                                                      | `R`, opaque                |
| `A1`   | the same at alpha 0.9                                                                     | `R`, blended               |
| `A6`   | six layers of `A1`                                                                        | whether `R` is linear      |
| `RR1`  | `A1` with a corner radius of 4, which leaves the shader's early return for a square solid | `R`, rounded               |
| `G1`   | one large gradient rect                                                                   | `R`, gradient              |

Each was drawn by the painter, by the Canvas and by the empty floor, all in one
installed player. Five of the arms (`S1`, `A1`, `A6`, `RR1` and `G1`) and the
three scenes were also drawn by a second player, the **constant-fragment
painter**: the fragment stages of `UnlitOverlay.shader` and `Text.shader` return
opaque magenta as their first statement, and nothing else changes. That player
still pays for blending, the target format, the depth attachment and every
fragment's launch.

The instrument was `gpuFrameTime`, averaged over 13 or 14 windows of one second
per reading, at rest. There were two rounds. The renderers alternated on each
document, the second round visited the documents in reverse, and the order of
the two players was exchanged. A reading was refused unless the player's own log
named the expected drawable, renderer and document. The largest difference
between the rounds was 0.080 ms.

**The large rects cover 49 % of the drawable, not all of it.** They were
authored to cover it, and under `-renderer` the player drew them at 1 px per
document unit from the top left. The cause was found on 2026-12-24: the Canvas
baseline saves the document camera's size after the first showcase scene has set
it (issue #1510). The area below is the one measured on the screenshots, 1.2335
megapixels per layer for the painter and 1.2312 for the Canvas.

## The terms

| term                        | painter | constant fragment | Canvas |
| --------------------------- | ------: | ----------------: | -----: |
| `F`, ms                     |    0.01 |           not run |   0.02 |
| `I`, µs per instance        |    0.17 |           not run |   0.34 |
| `R` opaque, ms/Mpx          |    1.96 |              0.26 |   0.26 |
| `R` blended, ms/Mpx         |    1.95 |              0.24 |   0.28 |
| `R` rounded, ms/Mpx         |    2.06 |              0.25 |   0.27 |
| `R` gradient, ms/Mpx        |    3.17 |              0.24 |   0.34 |
| `R` over six layers, ms/Mpx |    1.74 |              0.25 |   0.26 |

`I` includes the area of the small rects, so it is an upper bound.

## The prediction against the measurement

The terms come from the arms alone. Applied to the shaded area of each showcase
scene, counted without a device from the committed tables, they predict the
scene's time above the floor:

| scene        |   Mpx | painter, predicted | measured | ratio | constant fragment, predicted | measured |
| ------------ | ----: | -----------------: | -------: | ----: | ---------------------------: | -------: |
| `surfaces`   | 4.137 |              11.37 |    10.38 | 110 % |                         1.05 |     1.07 |
| `typography` | 2.932 |               5.86 |     6.78 |  86 % |                         0.80 |     0.80 |
| `layout`     | 2.998 |               6.10 |     6.20 |  98 % |                         0.77 |     0.80 |

The constant-fragment prediction is within 4 % on all three scenes. That checks
the areas separately, so the painter's two misses are in its rates.

## What is refuted

- **A fixed cost.** One small instance costs 0.01 ms above the floor.
- **A cost per instance.** 400 instances cost 0.07 ms, and the largest instance
  term in a scene is 0.07 ms of 6.78.
- **The fixed cost of a pixel as the main cost** — blending, target format, MSAA
  and depth. The constant-fragment painter pays all of it, at the Canvas's rate.
- **An intermediate target.** The painter, the Canvas and the floor all draw
  straight to the back buffer, by the player's own log.

What stands is the fragment shader's own work: 87 % of a solid pixel, 92 % of a
gradient pixel, and 90 %, 88 % and 87 % of the measured excess over the floor on
`surfaces`, `typography` and `layout`.

## What the first probe of 2026-12-24 settled

The session above ended with a suspect: `DsShade` in
`unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl` loaded the
80-byte `_DsInstances` row and a `_DsPaints` row for every fragment, and no arm
separated those reads from the arithmetic. A probe on the same phone did, with
two players. Its arms were keywords, alternated inside one launch and not across
launches. The second player added three arms, D, E and H, read in two later
rounds; the table's rows "per-corner arithmetic per vertex" and "only the solid
path compiled" are D and E. Raw:
`docs/archive/2026-12-24-painter-fragment-reads/probe-1504/`. Milliseconds per
shaded megapixel above the floor:

| fragment stage                                   | solid | rounded | gradient |
| ------------------------------------------------ | ----: | ------: | -------: |
| the shader of that date                          |  1.96 |    2.06 |     3.19 |
| the reads of the solid path, no coverage         |  1.70 |       — |        — |
| the same values from interpolants, no coverage   |  0.26 |       — |        — |
| the instance row and both table rows passed flat |  0.60 |    1.03 |     1.42 |
| that, with the per-corner arithmetic per vertex  |  0.39 |    0.40 |     0.71 |
| rows passed flat, only the solid path compiled   |  0.29 |       — |        — |
| the Canvas                                       |  0.28 |    0.28 |     0.35 |

- **On a solid pixel the read of the instance row was the cost.** Passing it
  flat removes 70 % of the rate, and the `_DsPaints` read adds nothing
  measurable there. In the arm that keeps the instance read, the colour read
  depends on its result, so "the read" includes that dependency.
- **Interpolants cost nothing measurable.**
- **On rounded and gradient pixels the arithmetic matters as well.**
- **Refuted: that removing the reads is enough.** Every row above that draws the
  full picture stays over the Canvas's rate. The one row under that rate, "the
  same values from interpolants, no coverage" at 0.26 on a solid, computes no
  coverage.

The first step of story #1504 passed the rows flat, and its readings are in
`docs/design/android-toolchain.md`, "The vertex-stage reads, an interim reading
(2026-12-24)". The two painter arms after that row are shipped too, by a later
step: per-corner arithmetic, by parts of the WGSL source as R-T5 requires, and
one program per kind of paint (`docs/design/unity-csharp-host.md`, "Two draw
paths"). A run that no clip box cuts also draws without clip code, and one whose
instances name one clip box each reads the box in the vertex stage. The reading
of the shipped form is in `docs/design/android-toolchain.md`, "The run programs,
an interim reading (2026-12-25)".

## What the second probe of 2026-12-24 settled

It was taken on the shader of that first step, with its arms alternated inside
one launch and one launch per entry. Raw, with every arm:
`docs/archive/2026-12-24-painter-run-programs/probe2-1504/`. GPU frame time at
rest, in milliseconds, mean of two rounds:

| arm                                                 | `surfaces` | `typography` | `layout` |
| --------------------------------------------------- | ---------: | -----------: | -------: |
| the shader after the first step                     |      6.915 |        3.006 |    3.732 |
| per-corner arithmetic in the vertex stage           |      4.179 |        2.361 |    2.127 |
| one program per kind of paint                       |      4.963 |        2.431 |    3.120 |
| both                                                |      4.311 |        2.324 |    1.515 |
| both, and the clip code chosen per run              |      3.123 |        1.567 |    1.504 |
| that, and the added programs and strokes of step 2b |      2.111 |        1.590 |    1.507 |
| the Canvas                                          |      2.192 |        1.611 |    2.166 |

- **Clip code was most of what the first two changes leave** on `surfaces` and
  `typography`. One clipped instance put the clip loop in every program of the
  document, and 4 of 88 instances of `surfaces` and one of 375 glyphs of
  `typography` are cut by a clip.
- **A clip state for one box is worth its program on `surfaces`.** Drawing those
  4 instances with the loop cost 0.220 ms more there, and nothing measurable on
  `typography` (`xc2/` in the same directory).
- **Refuted: that the two full-precision texture declarations cost time on that
  shader.** Plain `TEXTURE2D` was slower on every entry, by 0.035 to 0.329 ms.
- **The effects do not add up.** Both changes together are slower than the
  per-corner arithmetic alone on `surfaces`, by 0.132 ms, and choosing the clip
  code per run made the kind programs without the per-corner arithmetic slower
  on `typography`, by 0.179 ms. Neither is explained by a measurement, so a
  change has to be measured as a whole.

The last painter arm is not shipped. It has a program per gradient type and for
square solids, and draws a stroke without its empty middle. Step 2b of story
#1504 is to build it.

## What is inference

- **Why code that does not run costs time.** Compiling the solid path alone
  takes a solid from 0.60 to 0.29 ms/Mpx with the same picture. A larger
  register footprint is the usual explanation; no register count was read.
- **Why the two full-precision texture declarations, added to the shader of
  before story #1504, cost time on the three scenes** (0.06 to 0.29 ms, interim)
  **and save it on `RR1`, `G1` and `A6`.** The same explanation is the likely
  one, with the same gap.
- **Why the change, as measured at `85c93064`, reads above the probe's arm that
  passes the same rows**, by up to about 0.75 ms on `surfaces` (interim).
  Precision is the only shader difference found that could plausibly account for
  it: the arm kept its texture samples and a shared colour temporary at 16 bits.
  The second probe read the declarations in one player and does not support
  this: without them the shader was slower. So the excess has no explanation.
- **Where the two misses come from.** The painter's second to sixth layers cost
  1.70 ms/Mpx against 1.95 for the first, which would act on `surfaces`, where
  layers overlap. `typography` is the scene with glyphs and clips, and neither
  has an arm.

## Limits

- **Two rates are assumed.** Strokes take the rounded rate and glyphs the opaque
  one. Neither was measured in this session.
- **The first-layer difference of 13 % is not explained.** It appears on the
  painter only.
- **The GPU clock was not read.** The shell is refused the driver's files, and
  neither `atrace` nor `perfetto` returned a frequency event. If the clock falls
  under a light load, the constant-fragment and Canvas rates are overstated and
  the shader's share is understated.
- **The compiled shader of the constant-fragment player was not inspected.** Its
  fragment stage can reach no buffer read, so the compiler can remove them all.
- **The compiled shader of the Vulkan player was never read**, in any session.
  What the probes say about which stage reads which buffer comes from the GLES
  text.
- One device, one driver, one graphics API, at rest.
- The per-kind sweep of 2026-10-11 in `docs/design/android-toolchain.md` divides
  a whole frame by its area, from the `frameReady` cadence. It is another
  instrument with another area, so its rates and these are not one series.
