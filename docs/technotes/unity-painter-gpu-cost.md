# Technote — where the Unity painter's GPU time goes

    status   informative. Measured 2026-12-23 on one device. Nothing depends on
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

The Unity painter's GPU time is 3.1 to 5.1 times that of a faithful Canvas on
the three showcase scenes. This note says which part of a frame that time is
spent in, how that was found, and what was not found.

**In short: it is the work of the fragment shader.** A painted pixel costs the
painter about 1.96 ms per megapixel for a solid fill, against 0.26 for the
Canvas. The same painter with a fragment stage that returns a constant also
costs about 0.25. Neither a fixed cost nor a cost per instance explains the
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
document unit from the top left. The cause was not found. The area below is the
one measured on the screenshots, 1.2335 megapixels per layer for the painter and
1.2312 for the Canvas.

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

## What is inference

- **Reading the instance row in each fragment is the first suspect.** On the
  path of a square solid fill, `DsShade` in
  `unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl` loads
  the 80-byte `_DsInstances` row, reads one `_DsPaints` row and computes one
  coverage. The rounded-corner path adds only 0.10 ms/Mpx to that, so the
  distance-field arithmetic looks like a small part. **No arm separates the
  buffer reads from the arithmetic.** A player that loads the row once in the
  vertex stage and passes it on as flat interpolants would, on `S1` and `G1`.
- **Gradients are the second.** They cost a further 1.11 ms/Mpx over a rounded
  solid, and they are 2.558 of the 4.137 megapixels that `surfaces` shades.
- **Where the two misses come from.** The painter's second to sixth layers cost
  1.70 ms/Mpx against 1.95 for the first, which would act on `surfaces`, where
  layers overlap. `typography` is the scene with glyphs and clips, and neither
  has an arm.

Issue #1504 is the story that tests these.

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
- One device, one driver, one graphics API, at rest.
- The per-kind sweep of 2026-10-11 in `docs/design/android-toolchain.md` divides
  a whole frame by its area, from the `frameReady` cadence. It is another
  instrument with another area, so its rates and these are not one series.
