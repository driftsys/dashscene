# Unity frame cost — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 26292 | 240 | 0.29 | 0.27 | 0.26 | 0.32 | 5.69 | 1771.6 | 3.3 (open) | 47 |
| A | scene surfaces | 2340x1080 | 2 | 26292 | 240 | 0.30 | 0.25 | 0.26 | 0.29 | 0.36 | 1816.2 | 4.0 | 49 |
| A | scene surfaces | 2340x1080 | 3 | 26292 | 240 | 0.30 | 0.24 | 0.25 | 0.27 | 0.33 | 1857.5 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 4 | 26292 | 240 | 0.30 | 0.24 | 0.24 | 0.29 | 0.36 | 1847.1 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 5 | 26292 | 240 | 0.29 | 0.23 | 0.24 | 0.26 | 0.27 | 1933.2 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 6 | 26292 | 240 | 0.30 | 0.24 | 0.24 | 0.31 | 0.38 | 1841.1 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 1 | 26292 | 240 | 0.33 | 0.24 | 0.26 | 0.31 | 0.50 | 1738.3 | 6.4 | 46 |
| A | scene typography | 2340x1080 | 2 | 26292 | 240 | 0.37 | 0.26 | 0.26 | 0.32 | 0.49 | 1600.5 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 3 | 26292 | 240 | 0.36 | 0.25 | 0.26 | 0.28 | 0.45 | 1641.8 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 4 | 26292 | 240 | 0.36 | 0.26 | 0.26 | 0.33 | 0.54 | 1605.0 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 5 | 26292 | 240 | 0.36 | 0.25 | 0.26 | 0.28 | 0.44 | 1637.5 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 6 | 26292 | 240 | 0.35 | 0.25 | 0.26 | 0.29 | 0.52 | 1645.5 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 1 | 26292 | 240 | 0.22 | 0.24 | 0.23 | 0.31 | 0.79 | 2204.3 | 5.7 | 43 |
| A | scene layout | 2340x1080 | 2 | 26292 | 240 | 0.23 | 0.26 | 0.24 | 0.34 | 0.39 | 2066.7 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 3 | 26292 | 240 | 0.22 | 0.24 | 0.23 | 0.32 | 0.71 | 2141.5 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 4 | 26292 | 240 | 0.23 | 0.26 | 0.25 | 0.34 | 0.85 | 2049.7 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 5 | 26292 | 240 | 0.23 | 0.25 | 0.23 | 0.32 | 0.41 | 2111.2 | 4.0 | 43 |
| A | scene layout | 2340x1080 | 6 | 26292 | 240 | 0.23 | 0.25 | 0.24 | 0.33 | 0.38 | 2061.6 | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T000553Z (the device's own clock)
    host      20261228T000834Z (this machine's clock)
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
