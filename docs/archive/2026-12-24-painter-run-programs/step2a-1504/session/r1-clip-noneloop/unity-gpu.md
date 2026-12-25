# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 3.24 | 3.19 | 3.34 | 7.87 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.21 | 3.30 | 3.43 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.27 | 3.35 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.25 | 3.34 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.19 | 3.20 | 3.25 | 3.35 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.24 | 3.30 | 0 |
| A | scene typography | painter | 2340x1080 | 231 | 2.10 | 2.08 | 2.14 | 4.09 | 9 |
| A | scene typography | painter | 2340x1080 | 221 | 2.08 | 2.09 | 2.13 | 2.20 | 19 |
| A | scene typography | painter | 2340x1080 | 215 | 2.08 | 2.08 | 2.13 | 2.22 | 25 |
| A | scene typography | painter | 2340x1080 | 220 | 2.09 | 2.09 | 2.14 | 2.24 | 20 |
| A | scene typography | painter | 2340x1080 | 219 | 2.09 | 2.09 | 2.13 | 2.19 | 21 |
| A | scene typography | painter | 2340x1080 | 217 | 2.08 | 2.09 | 2.14 | 2.22 | 23 |
| A | scene layout | painter | 2340x1080 | 229 | 1.88 | 1.88 | 1.94 | 1.99 | 11 |
| A | scene layout | painter | 2340x1080 | 220 | 1.90 | 1.90 | 1.93 | 2.01 | 20 |
| A | scene layout | painter | 2340x1080 | 227 | 1.89 | 1.90 | 1.94 | 2.03 | 13 |
| A | scene layout | painter | 2340x1080 | 215 | 1.90 | 1.90 | 1.95 | 2.07 | 25 |
| A | scene layout | painter | 2340x1080 | 220 | 1.89 | 1.90 | 1.93 | 2.02 | 20 |
| A | scene layout | painter | 2340x1080 | 230 | 1.90 | 1.90 | 1.95 | 2.07 | 10 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.14 | 1.13 | 1.19 | 1.81 | 8 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.15 | 1.16 | 1.19 | 1.27 | 16 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.15 | 1.16 | 1.21 | 1.29 | 13 |
| A | diag S1 | painter | 2340x1080 | 228 | 1.16 | 1.16 | 1.20 | 1.31 | 12 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.11 | 1.13 | 1.24 | 1.35 | 8 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.12 | 1.14 | 1.25 | 1.37 | 9 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.14 | 1.14 | 1.20 | 1.32 | 11 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.16 | 1.16 | 1.26 | 1.36 | 16 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.17 | 1.16 | 1.28 | 1.39 | 15 |
| A | diag RR1 | painter | 2340x1080 | 217 | 1.16 | 1.16 | 1.25 | 1.32 | 23 |
| A | diag RR1 | painter | 2340x1080 | 222 | 1.16 | 1.16 | 1.26 | 1.32 | 18 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.16 | 1.15 | 1.25 | 1.30 | 14 |
| A | diag G1 | painter | 2340x1080 | 233 | 1.42 | 1.41 | 1.52 | 1.63 | 7 |
| A | diag G1 | painter | 2340x1080 | 231 | 1.44 | 1.44 | 1.55 | 1.59 | 9 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.44 | 1.44 | 1.56 | 1.65 | 14 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.44 | 1.44 | 1.53 | 1.58 | 8 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.44 | 1.43 | 1.53 | 1.61 | 12 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.44 | 1.43 | 1.52 | 1.60 | 12 |
| A | diag A6 | painter | 2340x1080 | 218 | 3.56 | 3.59 | 3.66 | 3.71 | 22 |
| A | diag A6 | painter | 2340x1080 | 223 | 3.61 | 3.60 | 3.71 | 3.75 | 17 |
| A | diag A6 | painter | 2340x1080 | 209 | 3.61 | 3.60 | 3.70 | 3.78 | 31 |
| A | diag A6 | painter | 2340x1080 | 216 | 3.61 | 3.60 | 3.71 | 3.75 | 24 |
| A | diag A6 | painter | 2340x1080 | 213 | 3.61 | 3.60 | 3.71 | 3.76 | 27 |
| A | diag A6 | painter | 2340x1080 | 221 | 3.60 | 3.60 | 3.71 | 3.77 | 19 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.81 | 0.77 | 0.85 | 3.50 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.91 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.80 | 0.89 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.89 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.80 | 0.88 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.90 | 0.94 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T091149Z (the device's own clock)
    host      20261225T131100Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -clip-state none-as-loop

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
