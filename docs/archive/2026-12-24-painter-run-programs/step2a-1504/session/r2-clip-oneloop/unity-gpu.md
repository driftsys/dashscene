# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.94 | 2.86 | 4.28 | 7.26 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.85 | 2.87 | 2.90 | 2.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 2.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 2.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.91 | 3.01 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 3.01 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.79 | 2.79 | 0 |
| A | scene typography | painter | 2340x1080 | 220 | 1.76 | 1.76 | 1.81 | 1.90 | 20 |
| A | scene typography | painter | 2340x1080 | 222 | 1.76 | 1.77 | 1.81 | 1.89 | 18 |
| A | scene typography | painter | 2340x1080 | 224 | 1.76 | 1.76 | 1.80 | 1.89 | 16 |
| A | scene typography | painter | 2340x1080 | 219 | 1.76 | 1.76 | 1.81 | 1.92 | 21 |
| A | scene typography | painter | 2340x1080 | 219 | 1.76 | 1.77 | 1.82 | 1.97 | 21 |
| A | scene layout | painter | 2340x1080 | 229 | 1.63 | 1.63 | 1.69 | 1.79 | 11 |
| A | scene layout | painter | 2340x1080 | 227 | 1.65 | 1.65 | 1.69 | 1.83 | 13 |
| A | scene layout | painter | 2340x1080 | 229 | 1.65 | 1.65 | 1.69 | 1.75 | 11 |
| A | scene layout | painter | 2340x1080 | 231 | 1.64 | 1.65 | 1.69 | 1.79 | 9 |
| A | scene layout | painter | 2340x1080 | 223 | 1.64 | 1.65 | 1.70 | 1.79 | 17 |
| A | scene layout | painter | 2340x1080 | 230 | 1.65 | 1.65 | 1.70 | 1.83 | 10 |
| A | diag S1 | painter | 2340x1080 | 233 | 1.04 | 1.04 | 1.09 | 1.64 | 7 |
| A | diag S1 | painter | 2340x1080 | 219 | 1.05 | 1.05 | 1.10 | 1.19 | 21 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.05 | 1.05 | 1.10 | 1.20 | 13 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.05 | 1.05 | 1.09 | 1.23 | 16 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.05 | 1.05 | 1.10 | 1.35 | 9 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.15 | 14 |
| A | diag RR1 | painter | 2340x1080 | 234 | 1.03 | 1.03 | 1.08 | 1.18 | 6 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.05 | 1.05 | 1.10 | 1.21 | 15 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.19 | 14 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.11 | 1.28 | 14 |
| A | diag RR1 | painter | 2340x1080 | 221 | 1.05 | 1.05 | 1.10 | 1.21 | 19 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.04 | 1.03 | 1.12 | 1.36 | 16 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.22 | 1.22 | 1.28 | 1.39 | 8 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.19 | 1.22 | 1.28 | 1.48 | 8 |
| A | diag G1 | painter | 2340x1080 | 234 | 1.20 | 1.22 | 1.28 | 1.37 | 6 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.24 | 1.25 | 1.29 | 1.34 | 18 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.24 | 1.24 | 1.30 | 1.37 | 17 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.24 | 1.24 | 1.28 | 1.35 | 15 |
| A | diag A6 | painter | 2340x1080 | 210 | 2.97 | 2.99 | 3.03 | 3.12 | 30 |
| A | diag A6 | painter | 2340x1080 | 195 | 3.00 | 3.01 | 3.05 | 3.13 | 45 |
| A | diag A6 | painter | 2340x1080 | 205 | 3.01 | 3.01 | 3.04 | 3.14 | 35 |
| A | diag A6 | painter | 2340x1080 | 201 | 3.01 | 3.01 | 3.05 | 3.12 | 39 |
| A | diag A6 | painter | 2340x1080 | 207 | 3.01 | 3.01 | 3.04 | 3.15 | 33 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.01 | 3.01 | 3.06 | 3.17 | 42 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.77 | 0.83 | 2.98 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.92 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.97 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T091911Z (the device's own clock)
    host      20261225T131822Z (this machine's clock)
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
