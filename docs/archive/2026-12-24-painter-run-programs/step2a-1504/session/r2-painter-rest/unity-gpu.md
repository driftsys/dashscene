# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.75 | 2.70 | 2.79 | 6.97 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.71 | 2.75 | 2.81 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.70 | 2.71 | 2.74 | 2.80 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.68 | 2.73 | 2.80 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.67 | 2.70 | 2.74 | 2.80 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.71 | 2.75 | 2.81 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.79 | 2.82 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.74 | 1.79 | 1.90 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.75 | 1.78 | 1.84 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.75 | 1.78 | 1.86 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.75 | 1.79 | 1.87 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.75 | 1.78 | 1.84 | 0 |
| A | scene layout | painter | 2340x1080 | 235 | 1.63 | 1.64 | 1.69 | 1.78 | 5 |
| A | scene layout | painter | 2340x1080 | 235 | 1.65 | 1.66 | 1.69 | 1.78 | 5 |
| A | scene layout | painter | 2340x1080 | 219 | 1.65 | 1.65 | 1.69 | 1.76 | 21 |
| A | scene layout | painter | 2340x1080 | 226 | 1.65 | 1.65 | 1.69 | 1.80 | 14 |
| A | scene layout | painter | 2340x1080 | 219 | 1.65 | 1.65 | 1.69 | 1.76 | 21 |
| A | scene layout | painter | 2340x1080 | 228 | 1.65 | 1.65 | 1.70 | 1.75 | 12 |
| A | diag S1 | painter | 2340x1080 | 235 | 1.04 | 1.04 | 1.09 | 1.72 | 5 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.05 | 1.06 | 1.10 | 1.18 | 13 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.05 | 1.06 | 1.09 | 1.20 | 13 |
| A | diag S1 | painter | 2340x1080 | 235 | 1.03 | 1.02 | 1.08 | 1.15 | 5 |
| A | diag S1 | painter | 2340x1080 | 238 | 1.04 | 1.05 | 1.10 | 1.23 | 2 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.05 | 1.05 | 1.10 | 1.18 | 9 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.03 | 1.03 | 1.10 | 1.18 | 13 |
| A | diag RR1 | painter | 2340x1080 | 219 | 1.06 | 1.06 | 1.10 | 1.15 | 21 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.05 | 1.06 | 1.10 | 1.17 | 10 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.05 | 1.05 | 1.09 | 1.19 | 20 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.05 | 1.05 | 1.10 | 1.16 | 10 |
| A | diag RR1 | painter | 2340x1080 | 232 | 1.06 | 1.06 | 1.10 | 1.19 | 8 |
| A | diag G1 | painter | 2340x1080 | 233 | 1.22 | 1.23 | 1.28 | 1.39 | 7 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.25 | 1.29 | 1.37 | 13 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.24 | 1.28 | 1.39 | 13 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.24 | 1.24 | 1.29 | 1.35 | 17 |
| A | diag G1 | painter | 2340x1080 | 230 | 1.24 | 1.24 | 1.29 | 1.37 | 10 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.24 | 1.24 | 1.29 | 1.37 | 21 |
| A | diag A6 | painter | 2340x1080 | 223 | 2.97 | 2.99 | 3.04 | 3.11 | 17 |
| A | diag A6 | painter | 2340x1080 | 201 | 3.00 | 3.01 | 3.04 | 3.11 | 39 |
| A | diag A6 | painter | 2340x1080 | 216 | 3.00 | 3.01 | 3.03 | 3.07 | 24 |
| A | diag A6 | painter | 2340x1080 | 212 | 3.01 | 3.01 | 3.04 | 3.14 | 28 |
| A | diag A6 | painter | 2340x1080 | 212 | 3.00 | 3.01 | 3.04 | 3.09 | 28 |
| A | diag A6 | painter | 2340x1080 | 229 | 2.94 | 2.91 | 3.02 | 3.10 | 11 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.77 | 0.83 | 2.97 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.87 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.89 | 1.03 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.90 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.90 | 0.95 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T083030Z (the device's own clock)
    host      20261225T122941Z (this machine's clock)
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
