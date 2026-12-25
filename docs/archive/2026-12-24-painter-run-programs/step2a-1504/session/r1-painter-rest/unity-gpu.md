# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.74 | 2.70 | 2.78 | 6.99 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.70 | 2.71 | 2.74 | 2.81 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.71 | 2.75 | 2.80 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.71 | 2.74 | 2.78 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.71 | 2.74 | 2.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.75 | 2.85 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.78 | 2.79 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.73 | 1.74 | 1.79 | 1.88 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.74 | 1.79 | 1.86 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.74 | 1.79 | 1.88 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.69 | 1.73 | 1.78 | 1.87 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.68 | 1.72 | 1.77 | 1.87 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 1.63 | 1.63 | 1.68 | 1.85 | 1 |
| A | scene layout | painter | 2340x1080 | 234 | 1.64 | 1.65 | 1.69 | 1.78 | 6 |
| A | scene layout | painter | 2340x1080 | 235 | 1.65 | 1.65 | 1.68 | 1.75 | 5 |
| A | scene layout | painter | 2340x1080 | 229 | 1.65 | 1.65 | 1.69 | 1.75 | 11 |
| A | scene layout | painter | 2340x1080 | 227 | 1.65 | 1.65 | 1.69 | 1.75 | 13 |
| A | scene layout | painter | 2340x1080 | 227 | 1.64 | 1.65 | 1.68 | 1.77 | 13 |
| A | diag S1 | painter | 2340x1080 | 237 | 1.04 | 1.03 | 1.10 | 1.65 | 3 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.05 | 1.05 | 1.10 | 1.23 | 11 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.05 | 1.05 | 1.09 | 1.16 | 9 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.05 | 1.05 | 1.10 | 1.22 | 11 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.05 | 1.06 | 1.10 | 1.21 | 9 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.05 | 1.05 | 1.10 | 1.21 | 16 |
| A | diag RR1 | painter | 2340x1080 | 235 | 1.03 | 1.03 | 1.09 | 1.21 | 5 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.04 | 1.05 | 1.09 | 1.18 | 10 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.05 | 1.05 | 1.11 | 1.21 | 17 |
| A | diag RR1 | painter | 2340x1080 | 221 | 1.04 | 1.05 | 1.10 | 1.19 | 19 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.05 | 1.05 | 1.10 | 1.16 | 20 |
| A | diag RR1 | painter | 2340x1080 | 235 | 1.05 | 1.05 | 1.10 | 1.23 | 5 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.22 | 1.21 | 1.27 | 1.34 | 12 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.24 | 1.24 | 1.29 | 1.35 | 12 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.24 | 1.24 | 1.29 | 1.39 | 8 |
| A | diag G1 | painter | 2340x1080 | 230 | 1.24 | 1.25 | 1.29 | 1.39 | 10 |
| A | diag G1 | painter | 2340x1080 | 234 | 1.24 | 1.24 | 1.28 | 1.36 | 6 |
| A | diag G1 | painter | 2340x1080 | 231 | 1.24 | 1.24 | 1.29 | 1.36 | 9 |
| A | diag A6 | painter | 2340x1080 | 219 | 2.97 | 2.99 | 3.03 | 3.13 | 21 |
| A | diag A6 | painter | 2340x1080 | 201 | 3.00 | 3.01 | 3.04 | 3.13 | 39 |
| A | diag A6 | painter | 2340x1080 | 199 | 3.00 | 3.00 | 3.05 | 3.10 | 41 |
| A | diag A6 | painter | 2340x1080 | 202 | 3.00 | 3.01 | 3.04 | 3.08 | 38 |
| A | diag A6 | painter | 2340x1080 | 206 | 3.01 | 3.01 | 3.04 | 3.11 | 34 |
| A | diag A6 | painter | 2340x1080 | 199 | 3.00 | 3.01 | 3.04 | 3.08 | 41 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.77 | 0.83 | 2.92 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.79 | 0.83 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.83 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.91 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T075759Z (the device's own clock)
    host      20261225T115710Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
