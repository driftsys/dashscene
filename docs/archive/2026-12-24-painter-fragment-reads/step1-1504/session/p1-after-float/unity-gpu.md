# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 6.90 | 6.79 | 8.31 | 14.58 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.84 | 6.83 | 6.92 | 7.01 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.83 | 6.92 | 7.02 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.84 | 6.83 | 6.92 | 7.03 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.84 | 6.84 | 6.93 | 6.99 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.84 | 6.84 | 6.92 | 7.03 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.06 | 3.02 | 3.06 | 6.71 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.05 | 3.16 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.05 | 3.10 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.06 | 3.12 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.06 | 3.15 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.05 | 3.15 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 3.69 | 3.71 | 3.75 | 3.78 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.71 | 3.76 | 3.87 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.70 | 3.75 | 3.86 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.70 | 3.74 | 3.85 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.71 | 3.76 | 3.87 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.71 | 3.75 | 3.84 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.47 | 1.43 | 1.48 | 3.81 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.47 | 1.55 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.47 | 1.55 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.60 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.65 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.62 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.94 | 1.94 | 1.99 | 2.08 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.00 | 2.07 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 1.99 | 2.05 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.00 | 2.08 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 1.99 | 2.21 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.00 | 2.12 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.61 | 2.62 | 2.67 | 2.73 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.64 | 2.67 | 2.74 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.64 | 2.67 | 2.77 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.63 | 2.67 | 2.76 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.64 | 2.64 | 2.68 | 2.94 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.61 | 2.63 | 2.66 | 2.74 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.49 | 5.57 | 5.63 | 5.71 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.60 | 5.60 | 5.64 | 5.73 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.60 | 5.64 | 5.78 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.60 | 5.64 | 5.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.60 | 5.60 | 5.63 | 5.80 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.60 | 5.63 | 5.75 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T094044Z (the device's own clock)
    host      20261224T133930Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm after-float -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
