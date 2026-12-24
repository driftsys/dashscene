# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.36 | 11.05 | 13.99 | 24.12 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.10 | 11.05 | 11.06 | 12.88 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.15 | 11.05 | 12.82 | 12.91 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.09 | 11.05 | 11.06 | 12.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.06 | 11.05 | 11.06 | 12.91 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.11 | 11.05 | 11.06 | 12.89 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.37 | 7.47 | 7.52 | 12.81 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.48 | 7.52 | 7.56 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.48 | 7.53 | 7.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.49 | 7.48 | 7.53 | 9.72 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.48 | 7.53 | 7.59 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.48 | 7.52 | 7.58 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 6.89 | 6.89 | 6.94 | 7.47 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.91 | 6.94 | 7.00 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.91 | 6.94 | 7.01 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.94 | 7.01 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.94 | 7.01 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.94 | 7.03 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.16 | 3.09 | 3.14 | 6.78 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.14 | 3.21 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.14 | 3.19 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.14 | 3.21 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.13 | 3.19 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.11 | 3.11 | 3.14 | 3.20 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.22 | 3.22 | 3.26 | 3.29 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.27 | 3.36 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.26 | 3.29 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.23 | 3.26 | 3.32 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.26 | 3.34 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.23 | 3.24 | 3.27 | 3.31 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.57 | 4.60 | 4.64 | 4.70 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.62 | 4.66 | 4.71 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.60 | 4.61 | 4.65 | 4.73 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.61 | 4.61 | 4.64 | 4.74 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.60 | 4.61 | 4.66 | 4.74 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.51 | 4.48 | 4.63 | 4.71 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.23 | 14.14 | 14.20 | 17.83 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.79 | 14.15 | 14.20 | 14.24 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.80 | 14.15 | 14.22 | 14.25 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.71 | 14.15 | 14.22 | 14.30 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.75 | 14.15 | 14.22 | 14.26 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.76 | 14.15 | 14.20 | 14.24 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T090607Z (the device's own clock)
    host      20261224T130454Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm before -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
