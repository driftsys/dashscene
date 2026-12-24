# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.45 | 11.09 | 14.05 | 24.87 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.22 | 11.09 | 12.89 | 12.94 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.19 | 11.09 | 12.83 | 12.94 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.14 | 11.09 | 11.11 | 12.93 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.11 | 11.09 | 11.11 | 12.94 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.16 | 11.09 | 11.11 | 12.93 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.61 | 7.71 | 7.77 | 12.86 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.76 | 7.94 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.73 | 7.72 | 7.76 | 9.95 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.71 | 7.72 | 7.76 | 7.83 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.73 | 7.72 | 7.76 | 9.78 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.76 | 7.91 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.18 | 7.24 | 9.82 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.23 | 7.31 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.20 | 7.19 | 7.24 | 9.33 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.20 | 7.21 | 7.23 | 7.33 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.24 | 7.36 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.24 | 7.32 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.10 | 3.03 | 3.12 | 9.30 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.08 | 3.09 | 3.12 | 3.21 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.13 | 3.21 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.13 | 3.44 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.13 | 3.20 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.13 | 3.16 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.09 | 3.09 | 3.14 | 3.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.10 | 3.10 | 3.14 | 3.22 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.13 | 3.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.13 | 3.20 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.09 | 3.10 | 3.14 | 3.22 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 3.10 | 3.11 | 3.14 | 3.20 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.34 | 4.37 | 4.42 | 4.52 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.39 | 4.39 | 4.43 | 4.51 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.39 | 4.39 | 4.43 | 4.59 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.38 | 4.39 | 4.43 | 4.55 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.38 | 4.38 | 4.44 | 4.54 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 4.38 | 4.38 | 4.43 | 4.51 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.09 | 12.33 | 14.13 | 17.70 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.55 | 14.06 | 14.13 | 14.25 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.55 | 14.06 | 14.13 | 14.18 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.54 | 14.06 | 14.13 | 14.19 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.64 | 14.06 | 14.13 | 14.18 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.55 | 14.06 | 14.13 | 14.17 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T093119Z (the device's own clock)
    host      20261224T133006Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm float -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
