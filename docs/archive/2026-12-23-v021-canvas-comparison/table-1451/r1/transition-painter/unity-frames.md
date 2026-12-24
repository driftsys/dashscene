# Unity frame cost — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 3996 | 240 | 0.25 | 0.23 | 0.20 | 0.22 | 8.77 | 2100.4 | 3.1 (open) | 39 |
| A | scene surfaces | 2340x1080 | 2 | 3996 | 240 | 0.25 | 0.19 | 0.20 | 0.22 | 0.25 | 2241.2 | 4.0 | 40 |
| A | scene surfaces | 2340x1080 | 3 | 3996 | 240 | 0.26 | 0.20 | 0.20 | 0.28 | 0.34 | 2146.6 | 4.0 | 43 |
| A | scene surfaces | 2340x1080 | 4 | 3996 | 240 | 0.26 | 0.19 | 0.20 | 0.26 | 0.29 | 2236.5 | 4.0 | 41 |
| A | scene surfaces | 2340x1080 | 5 | 3996 | 240 | 0.25 | 0.17 | 0.18 | 0.19 | 0.23 | 2344.0 | 4.0 | 39 |
| A | scene surfaces | 2340x1080 | 6 | 3996 | 240 | 0.25 | 0.17 | 0.18 | 0.19 | 0.31 | 2347.5 | 4.0 | 39 |
| A | scene typography | 2340x1080 | 1 | 3996 | 240 | 0.33 | 0.21 | 0.21 | 0.24 | 5.97 | 1839.2 | 6.7 | 43 |
| A | scene typography | 2340x1080 | 2 | 3996 | 240 | 0.36 | 0.20 | 0.21 | 0.24 | 0.40 | 1787.0 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 3 | 3996 | 240 | 0.37 | 0.21 | 0.21 | 0.29 | 0.44 | 1731.9 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 4 | 3996 | 240 | 0.37 | 0.21 | 0.21 | 0.23 | 0.44 | 1712.7 | 4.0 | 47 |
| A | scene typography | 2340x1080 | 5 | 3996 | 240 | 0.36 | 0.20 | 0.21 | 0.22 | 0.39 | 1767.5 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 6 | 3996 | 240 | 0.36 | 0.20 | 0.21 | 0.22 | 0.43 | 1781.9 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 1 | 3996 | 240 | 0.23 | 0.19 | 0.19 | 0.24 | 1.10 | 2374.9 | 5.8 | 42 |
| A | scene layout | 2340x1080 | 2 | 3996 | 240 | 0.23 | 0.18 | 0.19 | 0.20 | 0.23 | 2434.2 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 3 | 3996 | 240 | 0.23 | 0.18 | 0.19 | 0.20 | 0.41 | 2417.5 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 4 | 3996 | 240 | 0.24 | 0.19 | 0.19 | 0.27 | 0.52 | 2309.2 | 4.0 | 44 |
| A | scene layout | 2340x1080 | 5 | 3996 | 240 | 0.23 | 0.18 | 0.19 | 0.20 | 0.24 | 2456.2 | 4.0 | 45 |
| A | scene layout | 2340x1080 | 6 | 3996 | 240 | 0.23 | 0.18 | 0.19 | 0.20 | 0.25 | 2445.0 | 4.0 | 44 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T161739Z (the device's own clock)
    host      20261223T201600Z (this machine's clock)
    commit    e64fdd0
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
