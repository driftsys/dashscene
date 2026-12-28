# Unity frame cost — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 19097 | 240 | 0.29 | 0.27 | 0.26 | 0.31 | 5.13 | 1770.9 | 3.2 (open) | 48 |
| A | scene surfaces | 2340x1080 | 2 | 19097 | 240 | 0.29 | 0.25 | 0.26 | 0.29 | 0.37 | 1825.5 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 3 | 19097 | 240 | 0.29 | 0.24 | 0.25 | 0.30 | 0.35 | 1879.1 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 4 | 19097 | 240 | 0.31 | 0.24 | 0.25 | 0.30 | 0.37 | 1824.4 | 4.0 | 49 |
| A | scene surfaces | 2340x1080 | 5 | 19097 | 240 | 0.29 | 0.23 | 0.25 | 0.27 | 0.28 | 1911.7 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 6 | 19097 | 240 | 0.31 | 0.25 | 0.25 | 0.31 | 0.38 | 1811.8 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 1 | 19097 | 240 | 0.33 | 0.27 | 0.26 | 0.38 | 0.65 | 1670.5 | 6.5 | 46 |
| A | scene typography | 2340x1080 | 2 | 19097 | 240 | 0.35 | 0.28 | 0.28 | 0.38 | 0.48 | 1569.6 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 3 | 19097 | 240 | 0.35 | 0.28 | 0.28 | 0.37 | 0.56 | 1578.1 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 4 | 19097 | 240 | 0.36 | 0.30 | 0.29 | 0.38 | 1.11 | 1514.8 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 5 | 19097 | 240 | 0.35 | 0.28 | 0.28 | 0.36 | 0.48 | 1596.0 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 6 | 19097 | 240 | 0.36 | 0.28 | 0.28 | 0.38 | 0.46 | 1548.7 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 1 | 19097 | 240 | 0.22 | 0.23 | 0.23 | 0.31 | 2.07 | 2194.1 | 5.7 | 43 |
| A | scene layout | 2340x1080 | 2 | 19097 | 240 | 0.23 | 0.24 | 0.24 | 0.33 | 0.40 | 2102.2 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 3 | 19097 | 240 | 0.23 | 0.24 | 0.23 | 0.31 | 0.33 | 2146.3 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 4 | 19097 | 240 | 0.23 | 0.23 | 0.23 | 0.31 | 0.34 | 2178.9 | 4.0 | 46 |
| A | scene layout | 2340x1080 | 5 | 19097 | 240 | 0.24 | 0.25 | 0.24 | 0.35 | 0.38 | 2050.4 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 6 | 19097 | 240 | 0.23 | 0.24 | 0.24 | 0.31 | 0.34 | 2110.9 | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T010808Z (the device's own clock)
    host      20261228T011049Z (this machine's clock)
    commit    cfff3303
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
