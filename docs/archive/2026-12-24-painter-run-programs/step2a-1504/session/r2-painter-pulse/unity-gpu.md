# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.70 | 2.64 | 2.71 | 6.98 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.78 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.66 | 2.66 | 2.70 | 2.75 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.75 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.78 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.66 | 2.66 | 2.70 | 2.78 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.79 | 2.56 | 0 |
| A | scene typography | painter | 2340x1080 | 217 | 1.77 | 1.78 | 1.82 | 1.91 | 23 |
| A | scene typography | painter | 2340x1080 | 195 | 1.76 | 1.77 | 1.82 | 1.91 | 45 |
| A | scene typography | painter | 2340x1080 | 207 | 1.77 | 1.78 | 1.82 | 1.92 | 33 |
| A | scene typography | painter | 2340x1080 | 205 | 1.77 | 1.78 | 1.83 | 1.90 | 35 |
| A | scene typography | painter | 2340x1080 | 209 | 1.78 | 1.78 | 1.83 | 1.99 | 31 |
| A | scene layout | painter | 2340x1080 | 222 | 1.62 | 1.62 | 1.68 | 1.74 | 18 |
| A | scene layout | painter | 2340x1080 | 216 | 1.64 | 1.64 | 1.69 | 1.78 | 24 |
| A | scene layout | painter | 2340x1080 | 208 | 1.64 | 1.64 | 1.69 | 1.75 | 32 |
| A | scene layout | painter | 2340x1080 | 216 | 1.64 | 1.64 | 1.70 | 1.76 | 24 |
| A | scene layout | painter | 2340x1080 | 209 | 1.61 | 1.63 | 1.69 | 2.51 | 31 |
| A | scene layout | painter | 2340x1080 | 235 | 1.55 | 1.50 | 1.66 | 1.74 | 5 |
| A | diag S1 | painter | 2340x1080 | 230 | 1.04 | 1.04 | 1.09 | 1.50 | 10 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.05 | 1.05 | 1.09 | 1.14 | 11 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.20 | 14 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.05 | 1.05 | 1.10 | 1.16 | 15 |
| A | diag S1 | painter | 2340x1080 | 217 | 1.05 | 1.05 | 1.10 | 1.19 | 23 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.05 | 1.06 | 1.10 | 1.20 | 15 |
| A | diag RR1 | painter | 2340x1080 | 234 | 1.03 | 1.04 | 1.09 | 1.18 | 6 |
| A | diag RR1 | painter | 2340x1080 | 221 | 1.05 | 1.05 | 1.09 | 1.22 | 19 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.05 | 1.05 | 1.10 | 1.20 | 11 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.05 | 1.06 | 1.09 | 1.20 | 16 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.09 | 1.21 | 14 |
| A | diag RR1 | painter | 2340x1080 | 231 | 1.05 | 1.05 | 1.10 | 1.17 | 9 |
| A | diag G1 | painter | 2340x1080 | 232 | 1.22 | 1.22 | 1.28 | 1.38 | 8 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.24 | 1.24 | 1.28 | 1.35 | 17 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.24 | 1.29 | 1.36 | 13 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.25 | 1.29 | 1.37 | 13 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.24 | 1.24 | 1.28 | 1.39 | 15 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.24 | 1.25 | 1.29 | 1.46 | 14 |
| A | diag A6 | painter | 2340x1080 | 218 | 2.97 | 2.99 | 3.04 | 3.10 | 22 |
| A | diag A6 | painter | 2340x1080 | 208 | 3.00 | 3.01 | 3.03 | 3.10 | 32 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.00 | 3.01 | 3.04 | 3.10 | 42 |
| A | diag A6 | painter | 2340x1080 | 200 | 3.00 | 3.01 | 3.04 | 3.10 | 40 |
| A | diag A6 | painter | 2340x1080 | 199 | 3.00 | 3.01 | 3.04 | 3.10 | 41 |
| A | diag A6 | painter | 2340x1080 | 204 | 3.00 | 3.01 | 3.05 | 3.09 | 36 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.77 | 0.83 | 2.93 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.87 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.86 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.91 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T082653Z (the device's own clock)
    host      20261225T122604Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
