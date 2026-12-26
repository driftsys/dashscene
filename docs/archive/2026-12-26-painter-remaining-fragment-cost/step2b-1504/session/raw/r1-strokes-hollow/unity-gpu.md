# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | diag thin | painter | 2340x1080 | 235 | 0.99 | 0.88 | 2.31 | 3.75 | 5 |
| A | diag thin | painter | 2340x1080 | 240 | 0.89 | 0.89 | 0.94 | 1.02 | 0 |
| A | diag thin | painter | 2340x1080 | 240 | 0.89 | 0.89 | 0.94 | 1.05 | 0 |
| A | diag thin | painter | 2340x1080 | 240 | 0.89 | 0.89 | 0.94 | 1.02 | 0 |
| A | diag thin | painter | 2340x1080 | 240 | 0.89 | 0.89 | 0.94 | 1.01 | 0 |
| A | diag thin | painter | 2340x1080 | 240 | 0.89 | 0.89 | 0.94 | 1.04 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.94 | 1.96 | 2.00 | 2.04 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.95 | 1.95 | 2.00 | 2.07 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.96 | 1.95 | 2.00 | 2.16 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.01 | 2.04 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.96 | 1.95 | 2.01 | 2.11 | 0 |
| A | diag thick | painter | 2340x1080 | 240 | 1.96 | 1.95 | 2.01 | 2.04 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T182354Z (the device's own clock)
    host      20261226T182456Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -entries thin,thick

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
