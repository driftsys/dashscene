# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 4.01 | 3.93 | 5.33 | 9.25 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.92 | 3.92 | 3.96 | 4.08 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.93 | 3.93 | 3.97 | 4.02 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.93 | 3.93 | 3.96 | 4.03 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.92 | 3.93 | 3.96 | 4.07 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.92 | 3.93 | 3.96 | 4.08 | 0 |
| A | scene typography | painter | 2340x1080 | 239 | 2.30 | 2.29 | 2.32 | 3.87 | 1 |
| A | scene typography | painter | 2340x1080 | 193 | 2.30 | 2.31 | 2.35 | 2.43 | 47 |
| A | scene typography | painter | 2340x1080 | 204 | 2.30 | 2.31 | 2.35 | 2.39 | 36 |
| A | scene typography | painter | 2340x1080 | 194 | 2.30 | 2.31 | 2.35 | 2.44 | 46 |
| A | scene typography | painter | 2340x1080 | 197 | 2.31 | 2.31 | 2.37 | 2.44 | 43 |
| A | scene typography | painter | 2340x1080 | 206 | 2.30 | 2.31 | 2.35 | 2.52 | 34 |
| A | scene layout | painter | 2340x1080 | 217 | 2.33 | 2.33 | 2.38 | 2.44 | 23 |
| A | scene layout | painter | 2340x1080 | 217 | 2.34 | 2.34 | 2.38 | 2.43 | 23 |
| A | scene layout | painter | 2340x1080 | 203 | 2.34 | 2.34 | 2.38 | 2.51 | 37 |
| A | scene layout | painter | 2340x1080 | 213 | 2.34 | 2.34 | 2.39 | 2.46 | 27 |
| A | scene layout | painter | 2340x1080 | 219 | 2.34 | 2.34 | 2.39 | 2.45 | 21 |
| A | scene layout | painter | 2340x1080 | 217 | 2.34 | 2.34 | 2.38 | 2.45 | 23 |
| A | diag S1 | painter | 2340x1080 | 239 | 1.12 | 1.11 | 1.16 | 2.59 | 1 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.22 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.17 | 1.51 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.14 | 1.23 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.28 | 0 |
| A | diag S1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.10 | 1.11 | 1.14 | 1.22 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.22 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.23 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.16 | 1.27 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.15 | 1.24 | 0 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.11 | 1.11 | 1.17 | 1.26 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.35 | 1.36 | 1.40 | 1.56 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.41 | 1.47 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.41 | 1.46 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.37 | 1.36 | 1.41 | 1.51 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.36 | 1.36 | 1.42 | 1.51 | 0 |
| A | diag G1 | painter | 2340x1080 | 240 | 1.31 | 1.30 | 1.39 | 1.47 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.53 | 3.57 | 3.62 | 3.70 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.57 | 3.63 | 3.70 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.57 | 3.62 | 3.66 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.57 | 3.57 | 3.62 | 3.69 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.58 | 3.57 | 3.62 | 3.83 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 3.57 | 3.57 | 3.62 | 3.75 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.76 | 0.82 | 3.65 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 0.89 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.77 | 0.76 | 0.82 | 0.91 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T093735Z (the device's own clock)
    host      20261225T133646Z (this machine's clock)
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
