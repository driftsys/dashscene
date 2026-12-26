# Unity frame cost — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 4471 | 240 | 0.28 | 0.13 | 0.13 | 0.17 | 0.54 | 2439.5 | 3.4 (open) | 47 |
| A | scene surfaces | 2340x1080 | 2 | 4471 | 240 | 0.29 | 0.14 | 0.14 | 0.17 | 0.21 | 2370.8 | 4.0 | 50 |
| A | scene surfaces | 2340x1080 | 3 | 4471 | 240 | 0.31 | 0.14 | 0.14 | 0.17 | 0.25 | 2240.2 | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 4 | 4471 | 240 | 0.30 | 0.14 | 0.14 | 0.17 | 0.25 | 2255.8 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 5 | 4471 | 240 | 0.30 | 0.14 | 0.14 | 0.15 | 0.19 | 2295.7 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 6 | 4471 | 240 | 0.29 | 0.13 | 0.14 | 0.16 | 0.16 | 2338.9 | 4.0 | 51 |
| A | scene typography | 2340x1080 | 1 | 4471 | 240 | 0.33 | 0.13 | 0.13 | 0.20 | 0.46 | 2178.4 | 6.3 | 48 |
| A | scene typography | 2340x1080 | 2 | 4471 | 240 | 0.35 | 0.14 | 0.13 | 0.20 | 0.25 | 2038.7 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 3 | 4471 | 240 | 0.35 | 0.14 | 0.13 | 0.19 | 0.28 | 2061.3 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 4 | 4471 | 240 | 0.34 | 0.13 | 0.13 | 0.15 | 0.23 | 2110.5 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 5 | 4471 | 240 | 0.34 | 0.13 | 0.13 | 0.15 | 0.21 | 2130.8 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 6 | 4471 | 240 | 0.35 | 0.14 | 0.13 | 0.19 | 0.66 | 2051.0 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 1 | 4471 | 240 | 0.21 | 0.06 | 0.05 | 0.12 | 0.31 | 3717.7 | 5.7 | 43 |
| A | scene layout | 2340x1080 | 2 | 4471 | 240 | 0.22 | 0.06 | 0.05 | 0.12 | 0.23 | 3599.4 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 3 | 4471 | 240 | 0.22 | 0.06 | 0.05 | 0.12 | 0.29 | 3514.4 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 4 | 4471 | 240 | 0.22 | 0.07 | 0.05 | 0.12 | 0.34 | 3448.6 | 4.0 | 46 |
| A | scene layout | 2340x1080 | 5 | 4471 | 240 | 0.22 | 0.06 | 0.05 | 0.12 | 0.28 | 3590.8 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 6 | 4471 | 240 | 0.22 | 0.07 | 0.05 | 0.12 | 0.84 | 3503.8 | 4.0 | 47 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T182217Z (the device's own clock)
    host      20261226T182343Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5 -entries surfaces,typography,layout

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
