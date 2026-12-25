# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 4.00 | 3.93 | 5.34 | 9.20 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.99 | 4.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.98 | 4.07 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.95 | 3.98 | 4.01 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.94 | 3.98 | 4.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.94 | 3.94 | 3.98 | 4.07 | 0 |
| A | scene typography | painter | 2340x1080 | 210 | 2.32 | 2.30 | 2.35 | 3.82 | 30 |
| A | scene typography | painter | 2340x1080 | 202 | 2.30 | 2.31 | 2.35 | 2.40 | 38 |
| A | scene typography | painter | 2340x1080 | 207 | 2.31 | 2.32 | 2.36 | 2.48 | 33 |
| A | scene typography | painter | 2340x1080 | 214 | 2.31 | 2.31 | 2.35 | 2.48 | 26 |
| A | scene typography | painter | 2340x1080 | 208 | 2.31 | 2.31 | 2.37 | 2.45 | 32 |
| A | scene typography | painter | 2340x1080 | 210 | 2.31 | 2.31 | 2.35 | 2.43 | 30 |
| A | scene layout | painter | 2340x1080 | 239 | 2.33 | 2.34 | 2.37 | 2.49 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.38 | 2.44 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.38 | 2.49 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.35 | 2.38 | 2.46 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.37 | 2.50 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 2.34 | 2.34 | 2.37 | 2.46 | 0 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.14 | 1.13 | 1.19 | 2.33 | 14 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.15 | 1.15 | 1.20 | 1.31 | 16 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.15 | 1.15 | 1.19 | 1.26 | 11 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.15 | 1.15 | 1.19 | 1.30 | 11 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.15 | 1.15 | 1.20 | 1.27 | 16 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.15 | 1.15 | 1.20 | 1.28 | 13 |
| A | diag RR1 | painter | 2340x1080 | 234 | 1.13 | 1.13 | 1.19 | 1.23 | 6 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.15 | 1.15 | 1.19 | 1.29 | 20 |
| A | diag RR1 | painter | 2340x1080 | 240 | 1.06 | 1.04 | 1.17 | 1.27 | 0 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.15 | 1.15 | 1.19 | 1.28 | 17 |
| A | diag RR1 | painter | 2340x1080 | 219 | 1.15 | 1.15 | 1.19 | 1.28 | 21 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.15 | 1.15 | 1.19 | 1.27 | 20 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.38 | 1.38 | 1.44 | 1.54 | 8 |
| A | diag G1 | painter | 2340x1080 | 217 | 1.39 | 1.40 | 1.44 | 1.53 | 23 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.40 | 1.40 | 1.44 | 1.49 | 16 |
| A | diag G1 | painter | 2340x1080 | 217 | 1.40 | 1.40 | 1.45 | 1.54 | 23 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.40 | 1.40 | 1.45 | 1.51 | 11 |
| A | diag G1 | painter | 2340x1080 | 210 | 1.39 | 1.40 | 1.43 | 1.53 | 30 |
| A | diag A6 | painter | 2340x1080 | 213 | 3.55 | 3.59 | 3.63 | 3.73 | 27 |
| A | diag A6 | painter | 2340x1080 | 205 | 3.60 | 3.61 | 3.64 | 3.73 | 35 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.60 | 3.61 | 3.65 | 3.70 | 42 |
| A | diag A6 | painter | 2340x1080 | 197 | 3.61 | 3.61 | 3.65 | 3.76 | 43 |
| A | diag A6 | painter | 2340x1080 | 195 | 3.60 | 3.61 | 3.65 | 3.70 | 45 |
| A | diag A6 | painter | 2340x1080 | 204 | 3.60 | 3.61 | 3.66 | 3.69 | 36 |
| A | diag K400 | painter | 2340x1080 | 232 | 0.83 | 0.80 | 0.87 | 3.61 | 8 |
| A | diag K400 | painter | 2340x1080 | 223 | 0.81 | 0.82 | 0.87 | 0.96 | 17 |
| A | diag K400 | painter | 2340x1080 | 214 | 0.81 | 0.82 | 0.86 | 1.06 | 26 |
| A | diag K400 | painter | 2340x1080 | 218 | 0.81 | 0.81 | 0.85 | 1.02 | 22 |
| A | diag K400 | painter | 2340x1080 | 212 | 0.81 | 0.81 | 0.85 | 0.91 | 28 |
| A | diag K400 | painter | 2340x1080 | 216 | 0.81 | 0.82 | 0.86 | 0.89 | 24 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T093014Z (the device's own clock)
    host      20261225T132924Z (this machine's clock)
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
