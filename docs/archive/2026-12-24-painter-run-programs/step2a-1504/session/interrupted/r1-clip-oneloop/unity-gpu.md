# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.99 | 2.87 | 4.28 | 7.25 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.93 | 3.04 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.92 | 3.00 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.87 | 2.87 | 2.93 | 3.03 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.92 | 3.05 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.92 | 3.01 | 0 |
| A | scene typography | painter | 2340x1080 | 239 | 1.75 | 1.74 | 1.83 | 2.76 | 1 |
| A | scene typography | painter | 2340x1080 | 240 | 1.76 | 1.75 | 1.87 | 1.95 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.75 | 1.86 | 1.96 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.75 | 1.84 | 2.02 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.75 | 1.84 | 1.96 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.85 | 1.95 | 0 |
| A | scene layout | painter | 2340x1080 | 230 | 1.64 | 1.63 | 1.74 | 1.83 | 10 |
| A | scene layout | painter | 2340x1080 | 223 | 1.65 | 1.65 | 1.75 | 1.79 | 17 |
| A | scene layout | painter | 2340x1080 | 219 | 1.65 | 1.65 | 1.73 | 1.94 | 21 |
| A | scene layout | painter | 2340x1080 | 228 | 1.65 | 1.65 | 1.73 | 1.80 | 12 |
| A | scene layout | painter | 2340x1080 | 227 | 1.66 | 1.65 | 1.76 | 1.79 | 13 |
| A | scene layout | painter | 2340x1080 | 221 | 1.66 | 1.65 | 1.75 | 1.81 | 19 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.04 | 1.03 | 1.17 | 1.71 | 9 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.06 | 1.05 | 1.16 | 1.20 | 13 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.06 | 1.06 | 1.17 | 1.31 | 9 |
| A | diag S1 | painter | 2340x1080 | 228 | 1.06 | 1.06 | 1.16 | 1.21 | 12 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.06 | 1.05 | 1.15 | 1.22 | 15 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.06 | 1.06 | 1.17 | 1.23 | 16 |
| A | diag RR1 | painter | 2340x1080 | 236 | 1.04 | 1.04 | 1.17 | 1.21 | 4 |
| A | diag RR1 | painter | 2340x1080 | 216 | 1.06 | 1.05 | 1.14 | 1.24 | 24 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.06 | 1.05 | 1.16 | 1.22 | 13 |
| A | diag RR1 | painter | 2340x1080 | 222 | 1.07 | 1.06 | 1.16 | 1.25 | 18 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.06 | 1.05 | 1.16 | 1.22 | 14 |
| A | diag RR1 | painter | 2340x1080 | 218 | 1.06 | 1.06 | 1.16 | 1.24 | 22 |
| A | diag G1 | painter | 2340x1080 | 233 | 1.21 | 1.22 | 1.29 | 1.36 | 7 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.25 | 1.25 | 1.35 | 1.46 | 8 |
| A | diag G1 | painter | 2340x1080 | 234 | 1.15 | 1.12 | 1.27 | 1.34 | 6 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.24 | 1.24 | 1.33 | 1.39 | 18 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.25 | 1.25 | 1.36 | 1.42 | 12 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.25 | 1.24 | 1.35 | 1.43 | 15 |
| A | diag A6 | painter | 2340x1080 | 224 | 2.97 | 2.99 | 3.04 | 3.15 | 16 |
| A | diag A6 | painter | 2340x1080 | 196 | 3.01 | 3.01 | 3.10 | 3.25 | 44 |
| A | diag A6 | painter | 2340x1080 | 214 | 3.01 | 3.01 | 3.13 | 3.16 | 26 |
| A | diag A6 | painter | 2340x1080 | 195 | 3.02 | 3.01 | 3.10 | 3.15 | 45 |
| A | diag A6 | painter | 2340x1080 | 192 | 3.01 | 3.01 | 3.11 | 3.19 | 48 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.01 | 3.01 | 3.09 | 3.14 | 42 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.77 | 0.84 | 2.92 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.78 | 0.89 | 1.06 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.85 | 0.92 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.89 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.92 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T083908Z (the device's own clock)
    host      20261225T123819Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -clip-state onebox-as-loop

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
