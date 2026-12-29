# Technote — rendering on demand in the Unity showcase

    status   informative, measured 2026-12-29 for story #1522
    device   Pixel 5, Vulkan, surfaces
    build    0525198a with temporary showcase changes

Can the Unity host stop rendering while the document is settled, and how much
CPU and GPU time would that save? When a change becomes due, how long does it
take for the camera to start rendering again?

The [archive](../archive/2026-12-29-settled-frame-measurement/README.md)
contains two throwaway patches, neither merged. In
`probe-1522/patches/probe-1522.patch`, the showcase set
`OnDemandRendering.renderFrameInterval` to 1 when `SettleLoop.ShouldDraw` called
for a frame after the tick and to the chosen interval otherwise.
`probe-1522b/patches/probe-1522b.patch` used deadlines on an unscaled clock and
logged each `Update` during delay launches. At interval 60, every advance from
the first probe's scaled timer fell at the same point of the render cycle.

## Cost while settled

The tables below follow
[the second review](../archive/2026-12-29-settled-frame-measurement/probe-1522b/review/REVIEW.md),
sections 1 to 4. APK A had optimized frame pacing on and B had it off. CPU and
GPU are milliseconds per wall second. CPU comes from process time in
`/proc/PID/stat`. GPU comes from the player's sum of completed `gpuFrameTime`
samples, without an independent GPU counter. Renders count game camera starts.
The cost launches omitted per-Update logging.

| APK and interval |     CPU |     GPU | Renders/s | Nominal CPU if mixed |
| ---------------- | ------: | ------: | --------: | -------------------: |
| A 1              | 435.491 | 121.897 |    59.989 |                      |
| A 2              | 256.388 |  44.718 |    29.998 |                      |
| A 4              | 130.565 |  27.231 |    12.002 |               158.85 |
| A 6              | 110.054 |  17.916 |     7.924 |               132.52 |
| A 12             |  77.111 |   8.812 |     3.942 |                90.91 |
| A 60             |  55.725 |   2.029 |     1.000 |                      |
| B 1              | 368.738 | 121.848 |    57.718 |                      |
| B 60             |  66.370 |   3.439 |   0.99984 |                      |

At 4, 6 and 12 each A mean mixes two nominal rounds with one in which the whole
loop slowed progressively. The nominal rounds gave 15.00, 10.00 and 5.00
renders/s respectively. At 60 the minimum totals span of 23.5 s excluded both
slow attempts. Including those would give 47.58 CPU ms/s and 0.774 renders/s. B
rendered 57.718 frames/s at interval 1. Its single cost window per interval ran
at 26.4 °C, 15 to 30 minutes after A's windows. Relative to each APK's own
interval 1, interval 60 saved 379.77 CPU ms/s on A and 302.37 on B.

**The player floor.** In
[the first review](../archive/2026-12-29-settled-frame-measurement/probe-1522/review/REVIEW.md),
sections 1 and 4, the `none` player drew no document and still rendered a
camera. From interval 1 to 60 its CPU fell from 387.221 to 47.656 ms/s and GPU
from 36.170 to 0.6546 ms/s. One retained round ran at half rate. Even without
the painter the CPU reduction was 339.565 of the 388.188 ms/s seen with it. With
the painter, `UnityMain` fell from 169.57 to 18.26 and `UnityGfxDeviceW` from
145.99 to 4.73 CPU ms/s.

## From deadline to camera

All times are in ms. Each launch measured 20 stimuli. The first `Update` at or
after the logged deadline issued the stimulus before the tick. A settled gap
runs from an `Update` with `needsFrame` false to the next `Update`. The camera
column measures each deadline through to
`RenderPipelineManager.beginCameraRendering`. The second probe did not measure
when a changed frame became visible on the panel. At interval 60 the first probe
found that sustained presentation began 1.04 to 2.65 s after distinct advances,
clustered near 1.05 s and 2.0 s (first review, section 3, item 5, and
`probe-1522/review/delay.out`). Even when the camera started after 39 ms,
sustained presentation took over a second.

| APK and interval | Due to Update, median / max | Settled gap, median / p90 / p99 / max | Due to camera, median / p90 / max |  Bound |
| ---------------- | --------------------------- | ------------------------------------- | --------------------------------- | -----: |
| A 1              | 6.7 / 15.8                  | 16.67 / 17.84 / 20.11 / 34.30         | 20.1 / 27.6 / 30.1                |   50.3 |
| A 2              | 18.7 / 33.5                 | 16.99 / 33.58 / 39.38 / 84.53         | 43.2 / 53.6 / 72.4                |  124.6 |
| A 4              | 33.4 / 121.9                | 0.95 / 65.56 / 136.87 / 250.34        | 89.9 / 194.8 / 255.2              |  385.6 |
| A 6              | 67.4 / 160.9                | 0.83 / 95.74 / 193.47 / 282.01        | 121.3 / 250.6 / 356.4             |  477.5 |
| A 12             | 108.9 / 269.5               | 0.71 / 2.08 / 392.57 / 561.95         | 275.8 / 564.9 / 667.0             |  959.4 |
| A 60             | 416.7 / 2354.7              | 0.45 / 0.81 / 973.96 / 2983.04        | 1278.4 / 2744.9 / 4350.3          | 4981.6 |
| A 60 rejected    | 543.4 / 2271.7              | 0.50 / 0.80 / 1018.21 / 4884.04       | 1740.1 / 3913.6 / 4266.2          | 6882.3 |
| B 1              | 6.0 / 16.4                  | 16.74 / 19.12 / 26.14 / 43.01         | 18.8 / 27.4 / 30.6                |   60.6 |
| B 60             | 262.1 / 871.4               | 0.57 / 0.87 / 976.80 / 1004.31        | 265.7 / 688.7 / 874.5             | 1009.9 |

The bound adds the longest observed settled gap to the longest wait from the
firing `Update` to camera start. Those maxima occurred separately. Deadlines
fell 3.37 to 4.37 s after settling, missing A's first gap at interval 60 (median
2.87 s) and long periods at rest. For A at 60, the measured median wait for
`Update` was 416.7 ms. For input arriving at a uniformly random settled instant,
the median computed from all settled gaps was 802.3 ms.

Above 1, the loop groups a render period's Updates together, then waits. At 4, 6
and 12 the bursts took 2.7, 4.2 and 8.5 ms respectively (medians). At 60 on A,
gaps above 33.4 ms occupied 97.7 % of settled time despite a median gap of 0.45
ms. On B, 60 Updates took 29.3 ms followed by 973 ms without an Update
(medians). These launches logged every `Update` with a stack trace. Logging
likely accounted for most of the burst duration (second review, section 8). The
long wait after the firing Update disappeared on B, where camera start followed
in 2.1 to 5.6 ms. The wait to read the stimulus remained.

## Raising the target

The second probe tried `Application.targetFrameRate` at 3600 while settled at
interval 60 and 60 while drawing. Section 6 of the second review analysed the
logs. All three launches failed the log continuity rule, but the longest hole
was 26.3 ms and the nearest was 171 frames from a stimulus. All 60 responses
were present. Median time from deadline to camera was 1.4 ms, maximum 3.4 ms. In
8 cases a frame lasting 2.92 to 3.00 s followed the first render. Settled rates
were 3365, 3332 and 3330 Updates/s and 56.2, 55.7 and 55.7 renders/s. This
removed the reduction in rendering. No CPU cost window ran for this candidate.

## Limits and selection

One phone, one scene and one session per probe. Section 1 of the first review
found no selection by cost. Of four portrait attempts, one had too short a
totals span and one stopped before measurement. The script had accepted the
other two before their removal for orientation, a setup condition outside the
retake list. The first `RULES.md` changed after five cost windows to clarify
clocks. Earlier wording cannot be verified. Section 3 explains why all three
interval-60 delay attempts of the first probe fell short of 20 pairs. The scaled
pulse took 9 to 18 real seconds (`probe-1522/review/delay.out`).

In the second review, section 1, a 4846 ms gap left the reporting script without
a gap starting inside its 3 s window. It rejected a complete A 60 launch
contrary to the rule against selection by delay. The retake had a lower median.
B's cost windows were additional to the planned order.

## Established

- Even at interval 60 the camera kept rendering periodically.
- On A, when `Application.targetFrameRate` stayed at 60, the player's surface
  carried a `setFrameRate` vote of 60 Hz divided by the interval (1.00 Hz at
  60). Android lowered the display render rate to 30 Hz at intervals 2 and 4 or
  20 Hz at 6, 12 and 60. For 120 of 120 stimuli across those intervals, the rate
  returned to 60 Hz only after the first camera render.
- Turning off optimized pacing removed both Swappy initialization and the
  explicit rate vote. Both builds still had long settled gaps.

## Inferred

- Most of the CPU saving came from work the player also does without a painter.
- The wait after demand returned on A appears to follow the prior render period.

## Open

- Story #1528 carries the remaining questions, including the time to a visible
  change, input during the first gap and the cause and duration of slow rounds.
- The logs cannot separate a pacing library wait from compositor throttling in
  response to the vote. B's intermediate intervals and repeatability, and the
  difference in interval 1 CPU between probes, remain unmeasured or unexplained.
