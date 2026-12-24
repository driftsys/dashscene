# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 236 | 0.84 | 0.68 | 2.16 | 3.57 | 4 |
| A | scene surfaces | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.73 | 0.83 | 4 |
| A | scene surfaces | none | 2340x1080 | 238 | 0.69 | 0.68 | 0.72 | 0.74 | 2 |
| A | scene surfaces | none | 2340x1080 | 236 | 0.69 | 0.68 | 0.72 | 0.80 | 4 |
| A | scene surfaces | none | 2340x1080 | 237 | 0.69 | 0.69 | 0.72 | 0.77 | 3 |
| A | scene surfaces | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.74 | 2 |
| A | scene typography | none | 2340x1080 | 235 | 0.68 | 0.67 | 0.71 | 0.80 | 5 |
| A | scene typography | none | 2340x1080 | 232 | 0.69 | 0.68 | 0.72 | 0.75 | 8 |
| A | scene typography | none | 2340x1080 | 237 | 0.69 | 0.69 | 0.72 | 0.87 | 3 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.84 | 2 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.73 | 0.84 | 2 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.71 | 0.84 | 2 |
| A | scene layout | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.71 | 0.74 | 1 |
| A | scene layout | none | 2340x1080 | 234 | 0.69 | 0.69 | 0.72 | 0.79 | 6 |
| A | scene layout | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.72 | 0.85 | 4 |
| A | scene layout | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.72 | 0.77 | 4 |
| A | scene layout | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.72 | 0.74 | 4 |
| A | scene layout | none | 2340x1080 | 234 | 0.69 | 0.69 | 0.72 | 0.76 | 6 |
| A | diag S1 | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.72 | 0.87 | 1 |
| A | diag S1 | none | 2340x1080 | 235 | 0.69 | 0.69 | 0.72 | 0.90 | 5 |
| A | diag S1 | none | 2340x1080 | 234 | 0.69 | 0.68 | 0.72 | 0.79 | 6 |
| A | diag S1 | none | 2340x1080 | 237 | 0.69 | 0.68 | 0.71 | 0.75 | 3 |
| A | diag S1 | none | 2340x1080 | 235 | 0.69 | 0.69 | 0.72 | 0.76 | 5 |
| A | diag S1 | none | 2340x1080 | 235 | 0.69 | 0.69 | 0.71 | 0.88 | 5 |
| A | diag RR1 | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.72 | 0.76 | 1 |
| A | diag RR1 | none | 2340x1080 | 233 | 0.69 | 0.69 | 0.71 | 0.83 | 7 |
| A | diag RR1 | none | 2340x1080 | 234 | 0.69 | 0.68 | 0.72 | 0.83 | 6 |
| A | diag RR1 | none | 2340x1080 | 234 | 0.69 | 0.69 | 0.71 | 0.80 | 6 |
| A | diag RR1 | none | 2340x1080 | 232 | 0.69 | 0.69 | 0.72 | 0.81 | 8 |
| A | diag RR1 | none | 2340x1080 | 237 | 0.69 | 0.69 | 0.72 | 0.83 | 3 |
| A | diag G1 | none | 2340x1080 | 237 | 0.68 | 0.67 | 0.71 | 0.79 | 3 |
| A | diag G1 | none | 2340x1080 | 230 | 0.69 | 0.69 | 0.72 | 0.76 | 10 |
| A | diag G1 | none | 2340x1080 | 235 | 0.69 | 0.69 | 0.72 | 0.78 | 5 |
| A | diag G1 | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.81 | 2 |
| A | diag G1 | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.75 | 2 |
| A | diag G1 | none | 2340x1080 | 234 | 0.69 | 0.69 | 0.72 | 0.80 | 6 |
| A | diag A6 | none | 2340x1080 | 237 | 0.68 | 0.67 | 0.72 | 0.80 | 3 |
| A | diag A6 | none | 2340x1080 | 237 | 0.69 | 0.68 | 0.72 | 0.78 | 3 |
| A | diag A6 | none | 2340x1080 | 240 | 0.69 | 0.69 | 0.72 | 0.89 | 0 |
| A | diag A6 | none | 2340x1080 | 237 | 0.69 | 0.69 | 0.71 | 0.80 | 3 |
| A | diag A6 | none | 2340x1080 | 232 | 0.69 | 0.69 | 0.72 | 0.82 | 8 |
| A | diag A6 | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.72 | 0.90 | 4 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T092155Z (the device's own clock)
    host      20261224T132041Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer none -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
