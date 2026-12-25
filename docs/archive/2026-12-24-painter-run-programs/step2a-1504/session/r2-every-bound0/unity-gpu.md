# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 3.99 | 3.92 | 5.33 | 9.22 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.83 | 3.78 | 3.95 | 3.97 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.90 | 3.92 | 3.97 | 4.05 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.92 | 3.93 | 3.96 | 4.06 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.93 | 3.93 | 3.97 | 4.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.93 | 3.93 | 3.97 | 4.07 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.30 | 2.29 | 2.34 | 3.84 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.28 | 2.32 | 2.44 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.28 | 2.33 | 2.53 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.28 | 2.32 | 2.40 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.28 | 2.31 | 2.52 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 2.28 | 2.28 | 2.31 | 2.38 | 0 |
| A | scene layout | painter | 2340x1080 | 225 | 2.33 | 2.33 | 2.38 | 2.48 | 15 |
| A | scene layout | painter | 2340x1080 | 216 | 2.34 | 2.34 | 2.38 | 2.43 | 24 |
| A | scene layout | painter | 2340x1080 | 209 | 2.34 | 2.34 | 2.38 | 2.45 | 31 |
| A | scene layout | painter | 2340x1080 | 214 | 2.34 | 2.34 | 2.39 | 2.49 | 26 |
| A | scene layout | painter | 2340x1080 | 213 | 2.34 | 2.34 | 2.39 | 2.49 | 27 |
| A | scene layout | painter | 2340x1080 | 211 | 2.34 | 2.34 | 2.39 | 2.67 | 29 |
| A | diag S1 | painter | 2340x1080 | 239 | 1.12 | 1.11 | 1.16 | 2.35 | 1 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.17 | 1.24 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.25 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.29 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.17 | 1.27 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.17 | 1.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.15 | 1.20 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.28 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.15 | 1.24 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.15 | 1.25 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.12 | 1.11 | 1.17 | 1.27 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.35 | 1.36 | 1.40 | 1.47 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.41 | 1.51 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.41 | 1.46 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.41 | 1.49 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.37 | 1.36 | 1.40 | 1.52 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.37 | 1.36 | 1.42 | 1.55 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.53 | 3.57 | 3.61 | 3.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.57 | 3.61 | 3.72 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.58 | 3.63 | 3.70 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.49 | 3.47 | 3.58 | 3.65 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.58 | 3.62 | 3.71 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.58 | 3.62 | 3.73 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.75 | 0.81 | 3.46 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.92 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.75 | 0.75 | 0.80 | 0.87 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 0.89 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T095600Z (the device's own clock)
    host      20261225T135511Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 0 -draw-every-frame

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
