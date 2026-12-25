# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.81 | 2.71 | 4.13 | 6.99 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.77 | 2.82 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.76 | 2.89 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.78 | 2.87 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.79 | 2.86 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.76 | 2.87 | 0 |
| A | scene typography | painter | 2340x1080 | 231 | 1.76 | 1.75 | 1.80 | 2.84 | 9 |
| A | scene typography | painter | 2340x1080 | 221 | 1.77 | 1.77 | 1.81 | 1.87 | 19 |
| A | scene typography | painter | 2340x1080 | 219 | 1.76 | 1.76 | 1.81 | 1.90 | 21 |
| A | scene typography | painter | 2340x1080 | 219 | 1.77 | 1.77 | 1.85 | 2.04 | 21 |
| A | scene typography | painter | 2340x1080 | 222 | 1.77 | 1.77 | 1.84 | 2.03 | 18 |
| A | scene typography | painter | 2340x1080 | 217 | 1.77 | 1.78 | 1.87 | 1.94 | 23 |
| A | scene layout | painter | 2340x1080 | 230 | 1.64 | 1.64 | 1.73 | 1.80 | 10 |
| A | scene layout | painter | 2340x1080 | 226 | 1.67 | 1.66 | 1.78 | 1.87 | 14 |
| A | scene layout | painter | 2340x1080 | 229 | 1.66 | 1.65 | 1.76 | 1.85 | 11 |
| A | scene layout | painter | 2340x1080 | 224 | 1.66 | 1.65 | 1.75 | 1.84 | 16 |
| A | scene layout | painter | 2340x1080 | 223 | 1.66 | 1.65 | 1.74 | 2.27 | 17 |
| A | scene layout | painter | 2340x1080 | 217 | 1.65 | 1.65 | 1.70 | 1.79 | 23 |
| A | diag S1 | painter | 2340x1080 | 228 | 1.04 | 1.03 | 1.09 | 1.68 | 12 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.05 | 1.05 | 1.10 | 1.18 | 18 |
| A | diag S1 | painter | 2340x1080 | 218 | 1.05 | 1.05 | 1.10 | 1.20 | 22 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.22 | 14 |
| A | diag S1 | painter | 2340x1080 | 217 | 1.05 | 1.05 | 1.09 | 1.35 | 23 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.19 | 14 |
| A | diag RR1 | painter | 2340x1080 | 231 | 1.03 | 1.03 | 1.08 | 1.13 | 9 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.16 | 14 |
| A | diag RR1 | painter | 2340x1080 | 215 | 1.05 | 1.05 | 1.09 | 1.16 | 25 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.05 | 1.06 | 1.10 | 1.19 | 11 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.05 | 1.05 | 1.10 | 1.19 | 15 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.05 | 1.05 | 1.09 | 1.17 | 13 |
| A | diag G1 | painter | 2340x1080 | 234 | 1.22 | 1.21 | 1.29 | 1.39 | 6 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.24 | 1.25 | 1.29 | 1.54 | 21 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.25 | 1.25 | 1.29 | 1.38 | 13 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.25 | 1.25 | 1.30 | 1.37 | 13 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.24 | 1.24 | 1.30 | 1.35 | 11 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.26 | 1.25 | 1.37 | 1.46 | 13 |
| A | diag A6 | painter | 2340x1080 | 215 | 2.96 | 2.99 | 3.05 | 3.12 | 25 |
| A | diag A6 | painter | 2340x1080 | 218 | 2.94 | 2.92 | 3.04 | 3.12 | 22 |
| A | diag A6 | painter | 2340x1080 | 196 | 3.02 | 3.02 | 3.09 | 3.16 | 44 |
| A | diag A6 | painter | 2340x1080 | 199 | 3.02 | 3.02 | 3.07 | 3.16 | 41 |
| A | diag A6 | painter | 2340x1080 | 197 | 3.02 | 3.02 | 3.08 | 3.17 | 43 |
| A | diag A6 | painter | 2340x1080 | 203 | 3.02 | 3.02 | 3.09 | 3.15 | 37 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.77 | 0.88 | 2.89 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.78 | 0.89 | 1.02 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.89 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.87 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.78 | 0.87 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.93 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T090809Z (the device's own clock)
    host      20261225T130720Z (this machine's clock)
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
