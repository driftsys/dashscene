# Unity frame cost — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. The engine floor is in every figure here: both instruments are inside a Unity frame, so the renderer's share is the difference from the empty entry's row and not the row itself. Name the device beside this table when it is recorded.

`tick` is `ds_runtime_tick`, the one term directly comparable with the lean host's. `draw` is the frame lease, `BrgPainter.Draw`, the mark and the release — every part of the frame this project executes — and EXCLUDES the GPU's execution of the batches, URP's own passes, culling and the swapchain present, because Unity runs those after `Update` returns. `unity-threads.md` beside this file reports what that excludes. `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneFrameCost.cs` states the definition term by term.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames. Rows are not averaged: the first sample of an entry carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — Unity paces the loop, and this is the rate the two measured terms alone would allow. `wall` is how long the sample's frames took.

| sweep | entry | extent | # | pid | frames | tick ms | draw mean | p50 | p95 | max | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene layout | 2340x1080 | 1 | 14248 | 240 | 0.22 | 0.07 | 0.05 | 0.09 | 2.65 | 3448.8 | 3.6 (open) | 47 |
| A | scene layout | 2340x1080 | 2 | 14248 | 240 | 0.23 | 0.06 | 0.05 | 0.07 | 0.23 | 3516.1 | 4.0 | 47 |
| A | scene layout | 2340x1080 | 3 | 14248 | 240 | 0.25 | 0.06 | 0.05 | 0.12 | 0.23 | 3279.9 | 4.0 | 49 |
| A | scene layout | 2340x1080 | 4 | 14248 | 240 | 0.23 | 0.06 | 0.05 | 0.07 | 0.24 | 3524.2 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 5 | 14248 | 240 | 0.23 | 0.06 | 0.05 | 0.11 | 0.23 | 3460.2 | 4.0 | 48 |
| A | scene layout | 2340x1080 | 6 | 14248 | 240 | 0.23 | 0.06 | 0.05 | 0.11 | 0.32 | 3455.7 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 1 | 14248 | 240 | 0.38 | 0.13 | 0.12 | 0.18 | 0.56 | 1970.7 | 6.1 | 51 |
| A | scene typography | 2340x1080 | 2 | 14248 | 240 | 0.35 | 0.12 | 0.12 | 0.15 | 0.20 | 2114.6 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 3 | 14248 | 240 | 0.35 | 0.12 | 0.11 | 0.16 | 0.20 | 2165.5 | 4.0 | 46 |
| A | scene typography | 2340x1080 | 4 | 14248 | 240 | 0.35 | 0.12 | 0.12 | 0.13 | 0.15 | 2121.5 | 4.0 | 48 |
| A | scene typography | 2340x1080 | 5 | 14248 | 240 | 0.37 | 0.12 | 0.12 | 0.15 | 0.22 | 2020.4 | 4.0 | 50 |
| A | scene typography | 2340x1080 | 6 | 14248 | 240 | 0.37 | 0.12 | 0.12 | 0.14 | 0.21 | 2058.5 | 4.0 | 48 |
| A | scene surfaces | 2340x1080 | 1 | 14248 | 240 | 0.26 | 0.15 | 0.15 | 0.21 | 0.29 | 2397.5 | 5.2 | 48 |
| A | scene surfaces | 2340x1080 | 2 | 14248 | 240 | 0.29 | 0.17 | 0.16 | 0.25 | 0.33 | 2178.7 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 3 | 14248 | 240 | 0.29 | 0.17 | 0.16 | 0.24 | 0.77 | 2173.8 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 4 | 14248 | 240 | 0.29 | 0.16 | 0.16 | 0.21 | 0.27 | 2232.2 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 5 | 14248 | 240 | 0.30 | 0.17 | 0.16 | 0.24 | 0.32 | 2135.5 | 4.0 | 51 |
| A | scene surfaces | 2340x1080 | 6 | 14248 | 240 | 0.28 | 0.17 | 0.16 | 0.24 | 0.66 | 2226.0 | 4.0 | 52 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `unity-frames` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T184022Z (the device's own clock)
    host      20261226T184148Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5 -entries layout,typography,surfaces

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
