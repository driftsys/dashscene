# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.24 | 10.90 | 12.87 | 27.81 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.96 | 10.90 | 11.06 | 12.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.93 | 10.89 | 11.02 | 12.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.95 | 10.90 | 11.05 | 12.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.94 | 10.90 | 11.01 | 12.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.92 | 10.88 | 11.02 | 12.85 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.41 | 7.53 | 7.59 | 12.71 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.58 | 7.64 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.49 | 7.50 | 7.58 | 7.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.44 | 7.40 | 7.57 | 7.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.54 | 7.58 | 7.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.53 | 7.58 | 7.64 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 6.85 | 6.84 | 6.90 | 7.40 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.86 | 6.92 | 6.97 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.87 | 6.93 | 7.04 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.86 | 6.93 | 6.98 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.84 | 6.91 | 6.97 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.87 | 6.91 | 6.99 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.16 | 3.11 | 3.15 | 6.95 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.11 | 3.11 | 3.14 | 3.23 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.11 | 3.11 | 3.15 | 3.23 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.11 | 3.11 | 3.14 | 3.20 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.15 | 3.25 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.14 | 3.18 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.22 | 3.22 | 3.27 | 3.32 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.27 | 3.36 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.27 | 3.34 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.28 | 3.37 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.28 | 3.34 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.27 | 3.34 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.57 | 4.60 | 4.65 | 4.74 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.62 | 4.65 | 4.73 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.62 | 4.65 | 4.72 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.62 | 4.65 | 4.78 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.62 | 4.65 | 4.75 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.62 | 4.62 | 4.65 | 4.75 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.26 | 14.14 | 14.22 | 17.84 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.76 | 14.15 | 14.22 | 14.26 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.70 | 14.15 | 14.22 | 14.26 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.75 | 14.15 | 14.19 | 14.28 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.80 | 14.15 | 14.23 | 14.27 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.77 | 14.15 | 14.18 | 14.31 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T095318Z (the device's own clock)
    host      20261224T135204Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm before -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
