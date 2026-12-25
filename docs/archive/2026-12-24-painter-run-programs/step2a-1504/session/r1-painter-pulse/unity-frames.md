# Unity frame cost — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 30531 | 240 | 0.29 | 0.25 | 0.22 | 0.29 | 5.19 | 1872.2 | 3.2 (open) | 47 |
| A | scene surfaces | 2340x1080 | 2 | 30531 | 240 | 0.29 | 0.23 | 0.23 | 0.28 | 0.35 | 1923.7 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 3 | 30531 | 240 | 0.29 | 0.21 | 0.21 | 0.24 | 1.49 | 1965.8 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 4 | 30531 | 240 | 0.29 | 0.21 | 0.20 | 0.28 | 0.33 | 2019.5 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 5 | 30531 | 240 | 0.29 | 0.20 | 0.20 | 0.25 | 0.32 | 2040.6 | 4.0 | 47 |
| A | scene surfaces | 2340x1080 | 6 | 30531 | 240 | 0.29 | 0.21 | 0.20 | 0.25 | 0.32 | 2011.7 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 1 | 30531 | 240 | 0.35 | 0.23 | 0.24 | 0.30 | 0.44 | 1752.3 | 6.5 | 46 |
| A | scene typography | 2340x1080 | 2 | 30531 | 240 | 0.36 | 0.23 | 0.24 | 0.28 | 0.42 | 1682.3 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 3 | 30531 | 240 | 0.37 | 0.24 | 0.24 | 0.26 | 0.47 | 1643.0 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 4 | 30531 | 240 | 0.37 | 0.24 | 0.24 | 0.31 | 0.42 | 1652.3 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 5 | 30531 | 240 | 0.37 | 0.24 | 0.24 | 0.26 | 0.42 | 1654.4 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 6 | 30531 | 240 | 0.37 | 0.24 | 0.24 | 0.32 | 0.42 | 1647.1 | 4.0 | 46 |
| A | scene layout | 2340x1080 | 1 | 30531 | 240 | 0.23 | 0.20 | 0.22 | 0.24 | 0.30 | 2315.5 | 5.7 | 42 |
| A | scene layout | 2340x1080 | 2 | 30531 | 240 | 0.24 | 0.22 | 0.22 | 0.28 | 0.34 | 2189.3 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 3 | 30531 | 240 | 0.23 | 0.21 | 0.22 | 0.24 | 0.33 | 2251.3 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 4 | 30531 | 240 | 0.23 | 0.21 | 0.22 | 0.25 | 0.33 | 2248.3 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 5 | 30531 | 240 | 0.23 | 0.21 | 0.22 | 0.24 | 0.31 | 2263.3 | 4.0 | 43 |
| A | scene layout | 2340x1080 | 6 | 30531 | 240 | 0.23 | 0.22 | 0.22 | 0.27 | 0.37 | 2220.7 | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T080136Z (the device's own clock)
    host      20261225T120046Z (this machine's clock)
    commit    e4281870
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
