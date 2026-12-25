# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 4.02 | 3.94 | 5.35 | 9.20 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.95 | 3.95 | 4.01 | 4.08 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 4.01 | 4.08 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 4.01 | 4.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.84 | 3.81 | 3.97 | 4.13 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 4.00 | 4.07 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.33 | 2.30 | 2.37 | 4.15 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.31 | 2.38 | 2.49 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.31 | 2.31 | 2.38 | 2.45 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.31 | 2.37 | 2.44 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.31 | 2.39 | 2.49 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.30 | 2.38 | 2.46 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 2.34 | 2.33 | 2.43 | 2.52 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.42 | 2.55 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.35 | 2.34 | 2.44 | 2.49 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.43 | 2.49 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.35 | 2.34 | 2.44 | 2.48 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.35 | 2.34 | 2.44 | 2.49 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.14 | 1.11 | 1.22 | 2.20 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.14 | 1.13 | 1.22 | 1.30 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.14 | 1.13 | 1.22 | 1.29 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.21 | 1.29 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.22 | 1.29 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.22 | 1.32 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.12 | 1.11 | 1.20 | 1.26 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.23 | 1.30 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.21 | 1.28 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.14 | 1.14 | 1.24 | 1.29 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.13 | 1.13 | 1.22 | 1.33 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.14 | 1.13 | 1.23 | 1.27 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.37 | 1.36 | 1.46 | 1.54 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.39 | 1.38 | 1.46 | 1.54 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.45 | 1.51 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.38 | 1.38 | 1.47 | 1.62 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.39 | 1.38 | 1.48 | 1.59 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.39 | 1.38 | 1.50 | 1.55 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.55 | 3.59 | 3.66 | 3.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.61 | 3.60 | 3.70 | 3.77 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.60 | 3.70 | 3.77 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.60 | 3.68 | 3.76 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.60 | 3.61 | 3.69 | 3.81 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.60 | 3.68 | 3.73 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.77 | 0.88 | 3.49 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.87 | 0.97 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.87 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.89 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.89 | 0.96 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T084629Z (the device's own clock)
    host      20261225T124540Z (this machine's clock)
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
