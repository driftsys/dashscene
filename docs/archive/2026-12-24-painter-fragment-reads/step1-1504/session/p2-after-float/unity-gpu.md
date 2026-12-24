# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 6.90 | 6.78 | 8.30 | 15.26 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.83 | 6.92 | 7.01 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.83 | 6.91 | 6.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.84 | 6.91 | 6.99 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.83 | 6.92 | 7.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.83 | 6.83 | 6.91 | 7.06 | 0 |
| A | scene typography | painter | 2340x1080 | 239 | 3.05 | 3.01 | 3.06 | 6.69 | 1 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.05 | 3.14 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.06 | 3.17 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.06 | 3.18 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.06 | 3.13 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.06 | 3.19 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.69 | 3.70 | 3.74 | 3.85 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.71 | 3.76 | 3.86 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.70 | 3.75 | 3.84 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.64 | 3.61 | 3.73 | 3.78 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.67 | 3.69 | 3.73 | 3.84 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.70 | 3.71 | 3.74 | 3.77 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.47 | 1.43 | 1.49 | 3.61 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.57 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.63 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.60 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.48 | 1.63 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.44 | 1.44 | 1.49 | 1.58 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.94 | 1.94 | 1.99 | 2.07 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.95 | 2.00 | 2.12 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.00 | 2.08 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.96 | 2.00 | 2.13 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.95 | 2.00 | 2.11 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.96 | 1.97 | 1.99 | 2.10 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.61 | 2.62 | 2.66 | 2.80 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.63 | 2.66 | 2.71 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.62 | 2.67 | 2.79 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.63 | 2.67 | 2.79 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.63 | 2.67 | 2.76 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 2.63 | 2.62 | 2.66 | 2.77 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.52 | 5.57 | 5.62 | 5.75 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.59 | 5.63 | 5.73 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.59 | 5.63 | 5.68 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.59 | 5.64 | 5.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.59 | 5.63 | 5.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 5.59 | 5.59 | 5.64 | 5.69 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T095009Z (the device's own clock)
    host      20261224T134855Z (this machine's clock)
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
