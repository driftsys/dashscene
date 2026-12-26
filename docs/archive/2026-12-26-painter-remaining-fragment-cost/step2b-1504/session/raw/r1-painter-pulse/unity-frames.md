# Unity frame cost — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 3364 | 240 | 0.28 | 0.28 | 0.26 | 0.30 | 6.02 | 1783.1 | 3.3 (open) | 48 |
| A | scene surfaces | 2340x1080 | 2 | 3364 | 240 | 0.31 | 0.26 | 0.27 | 0.31 | 0.39 | 1767.5 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 3 | 3364 | 240 | 0.30 | 0.25 | 0.26 | 0.32 | 0.40 | 1837.0 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 4 | 3364 | 240 | 0.29 | 0.24 | 0.26 | 0.27 | 0.28 | 1867.3 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 5 | 3364 | 240 | 0.29 | 0.24 | 0.25 | 0.27 | 0.36 | 1877.0 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 6 | 3364 | 240 | 0.30 | 0.25 | 0.26 | 0.31 | 0.53 | 1799.6 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 1 | 3364 | 240 | 0.34 | 0.27 | 0.27 | 0.36 | 0.48 | 1657.4 | 6.5 | 46 |
| A | scene typography | 2340x1080 | 2 | 3364 | 240 | 0.35 | 0.28 | 0.28 | 0.37 | 0.46 | 1568.1 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 3 | 3364 | 240 | 0.37 | 0.30 | 0.30 | 0.38 | 0.51 | 1492.3 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 4 | 3364 | 240 | 0.36 | 0.29 | 0.29 | 0.37 | 0.95 | 1543.0 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 5 | 3364 | 240 | 0.36 | 0.29 | 0.29 | 0.33 | 0.47 | 1538.2 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 6 | 3364 | 240 | 0.36 | 0.29 | 0.30 | 0.38 | 0.46 | 1524.0 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 1 | 3364 | 240 | 0.22 | 0.23 | 0.24 | 0.26 | 0.37 | 2268.6 | 5.7 | 43 |
| A | scene layout | 2340x1080 | 2 | 3364 | 240 | 0.24 | 0.25 | 0.24 | 0.33 | 0.35 | 2074.1 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 3 | 3364 | 240 | 0.23 | 0.25 | 0.24 | 0.33 | 0.86 | 2081.0 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 4 | 3364 | 240 | 0.23 | 0.24 | 0.24 | 0.28 | 0.33 | 2173.0 | 4.0 | 46 |
| A | scene layout | 2340x1080 | 5 | 3364 | 240 | 0.23 | 0.24 | 0.24 | 0.31 | 0.34 | 2134.7 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 6 | 3364 | 240 | 0.23 | 0.24 | 0.24 | 0.31 | 0.38 | 2114.5 | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T182042Z (the device's own clock)
    host      20261226T182207Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0.5 -entries surfaces,typography,layout

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
