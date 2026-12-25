# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 3.99 | 3.81 | 5.34 | 9.21 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.99 | 4.07 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.95 | 3.95 | 4.00 | 4.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.95 | 3.95 | 3.99 | 4.08 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.99 | 4.06 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.99 | 4.08 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.32 | 2.30 | 2.33 | 3.91 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.29 | 2.30 | 2.35 | 2.41 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.31 | 2.33 | 2.45 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.31 | 2.34 | 2.46 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.21 | 2.17 | 2.32 | 2.35 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.30 | 2.34 | 2.48 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 2.33 | 2.33 | 2.37 | 2.46 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 2.33 | 2.34 | 2.37 | 2.44 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.38 | 2.51 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.33 | 2.34 | 2.37 | 2.47 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.38 | 2.48 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.33 | 2.34 | 2.37 | 2.45 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.14 | 1.12 | 1.17 | 2.36 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.24 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.16 | 1.25 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.12 | 1.13 | 1.16 | 1.25 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.16 | 1.23 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.18 | 1.27 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.12 | 1.12 | 1.16 | 1.21 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.27 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.26 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.22 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.31 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.12 | 1.13 | 1.16 | 1.26 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.42 | 1.54 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.42 | 1.58 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.42 | 1.52 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.39 | 1.43 | 1.49 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.43 | 1.50 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.42 | 1.49 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.55 | 3.58 | 3.63 | 3.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.60 | 3.64 | 3.69 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.59 | 3.60 | 3.64 | 3.69 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.60 | 3.64 | 3.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.59 | 3.60 | 3.64 | 3.71 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.60 | 3.63 | 3.70 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.81 | 0.77 | 0.83 | 3.56 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.91 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 1.00 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.96 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.91 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T100321Z (the device's own clock)
    host      20261225T140232Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
