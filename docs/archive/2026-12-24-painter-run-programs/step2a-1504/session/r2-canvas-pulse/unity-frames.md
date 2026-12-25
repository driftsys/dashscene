# Unity frame cost — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | 2340x1080 | 1 | 8383 | 240 | 0.29 | 0.14 | 0.14 | 0.18 | 0.54 | 2325.9 | 3.4 (open) | 51 |
| A | scene surfaces | 2340x1080 | 2 | 8383 | 240 | 0.30 | 0.15 | 0.15 | 0.19 | 0.25 | 2268.4 | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 3 | 8383 | 240 | 0.29 | 0.14 | 0.14 | 0.16 | 0.25 | 2305.2 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 4 | 8383 | 240 | 0.30 | 0.14 | 0.15 | 0.16 | 0.25 | 2257.1 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 5 | 8383 | 240 | 0.30 | 0.14 | 0.15 | 0.16 | 0.26 | 2280.5 | 4.0 | 52 |
| A | scene surfaces | 2340x1080 | 6 | 8383 | 240 | 0.30 | 0.14 | 0.15 | 0.16 | 0.25 | 2274.7 | 4.0 | 52 |
| A | scene typography | 2340x1080 | 1 | 8383 | 240 | 0.33 | 0.13 | 0.13 | 0.16 | 0.40 | 2161.8 | 6.3 | 48 |
| A | scene typography | 2340x1080 | 2 | 8383 | 240 | 0.36 | 0.14 | 0.14 | 0.17 | 0.23 | 2000.9 | 4.0 | 49 |
| A | scene typography | 2340x1080 | 3 | 8383 | 240 | 0.36 | 0.14 | 0.13 | 0.17 | 0.24 | 2023.6 | 4.0 | 50 |
| A | scene typography | 2340x1080 | 4 | 8383 | 240 | 0.35 | 0.14 | 0.14 | 0.15 | 0.22 | 2051.4 | 4.0 | 51 |
| A | scene typography | 2340x1080 | 5 | 8383 | 240 | 0.36 | 0.14 | 0.14 | 0.16 | 0.23 | 2026.7 | 4.0 | 51 |
| A | scene typography | 2340x1080 | 6 | 8383 | 240 | 0.36 | 0.14 | 0.14 | 0.16 | 0.27 | 2019.7 | 4.0 | 50 |
| A | scene layout | 2340x1080 | 1 | 8383 | 240 | 0.22 | 0.06 | 0.06 | 0.08 | 0.49 | 3544.9 | 5.7 | 46 |
| A | scene layout | 2340x1080 | 2 | 8383 | 240 | 0.23 | 0.06 | 0.06 | 0.08 | 0.26 | 3449.8 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 3 | 8383 | 240 | 0.23 | 0.06 | 0.06 | 0.10 | 0.28 | 3415.5 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 4 | 8383 | 240 | 0.23 | 0.06 | 0.06 | 0.09 | 0.34 | 3429.0 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 5 | 8383 | 240 | 0.22 | 0.06 | 0.06 | 0.08 | 0.25 | 3480.9 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 6 | 8383 | 240 | 0.22 | 0.06 | 0.06 | 0.10 | 0.26 | 3467.8 | 4.0 | 49 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T081940Z (the device's own clock)
    host      20261225T121850Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
