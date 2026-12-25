# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.80 | 2.69 | 4.11 | 7.01 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.85 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.73 | 2.97 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.89 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.69 | 2.74 | 2.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.73 | 2.77 | 0 |
| A | scene typography | painter | 2340x1080 | 225 | 1.76 | 1.75 | 1.81 | 2.59 | 15 |
| A | scene typography | painter | 2340x1080 | 209 | 1.76 | 1.76 | 1.81 | 1.93 | 31 |
| A | scene typography | painter | 2340x1080 | 208 | 1.76 | 1.76 | 1.82 | 1.89 | 32 |
| A | scene typography | painter | 2340x1080 | 218 | 1.76 | 1.76 | 1.81 | 1.91 | 22 |
| A | scene typography | painter | 2340x1080 | 212 | 1.76 | 1.76 | 1.81 | 1.93 | 28 |
| A | scene typography | painter | 2340x1080 | 216 | 1.76 | 1.76 | 1.80 | 1.91 | 24 |
| A | scene layout | painter | 2340x1080 | 232 | 1.63 | 1.63 | 1.69 | 1.78 | 8 |
| A | scene layout | painter | 2340x1080 | 223 | 1.64 | 1.64 | 1.70 | 1.77 | 17 |
| A | scene layout | painter | 2340x1080 | 218 | 1.64 | 1.64 | 1.69 | 1.76 | 22 |
| A | scene layout | painter | 2340x1080 | 219 | 1.64 | 1.64 | 1.69 | 1.74 | 21 |
| A | scene layout | painter | 2340x1080 | 224 | 1.64 | 1.64 | 1.70 | 1.79 | 16 |
| A | scene layout | painter | 2340x1080 | 222 | 1.64 | 1.64 | 1.70 | 1.78 | 18 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.03 | 1.03 | 1.09 | 1.52 | 11 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.05 | 1.05 | 1.10 | 1.19 | 16 |
| A | diag S1 | painter | 2340x1080 | 210 | 1.03 | 1.04 | 1.08 | 1.14 | 30 |
| A | diag S1 | painter | 2340x1080 | 235 | 0.95 | 0.91 | 1.05 | 1.25 | 5 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.05 | 1.05 | 1.11 | 1.22 | 15 |
| A | diag S1 | painter | 2340x1080 | 223 | 1.04 | 1.04 | 1.11 | 1.24 | 17 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.03 | 1.03 | 1.09 | 1.21 | 15 |
| A | diag RR1 | painter | 2340x1080 | 210 | 1.04 | 1.04 | 1.10 | 1.16 | 30 |
| A | diag RR1 | painter | 2340x1080 | 215 | 1.05 | 1.05 | 1.10 | 1.20 | 25 |
| A | diag RR1 | painter | 2340x1080 | 218 | 1.05 | 1.05 | 1.11 | 1.20 | 22 |
| A | diag RR1 | painter | 2340x1080 | 215 | 1.05 | 1.04 | 1.10 | 1.21 | 25 |
| A | diag RR1 | painter | 2340x1080 | 217 | 1.05 | 1.04 | 1.10 | 1.24 | 23 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.21 | 1.22 | 1.27 | 1.37 | 11 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.23 | 1.23 | 1.29 | 1.37 | 17 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.24 | 1.23 | 1.30 | 1.38 | 18 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.24 | 1.23 | 1.30 | 1.40 | 21 |
| A | diag G1 | painter | 2340x1080 | 211 | 1.23 | 1.23 | 1.30 | 1.39 | 29 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.24 | 1.24 | 1.30 | 1.42 | 14 |
| A | diag A6 | painter | 2340x1080 | 215 | 2.96 | 2.99 | 3.04 | 3.14 | 25 |
| A | diag A6 | painter | 2340x1080 | 200 | 3.00 | 2.99 | 3.05 | 4.22 | 40 |
| A | diag A6 | painter | 2340x1080 | 196 | 2.99 | 2.99 | 3.04 | 3.11 | 44 |
| A | diag A6 | painter | 2340x1080 | 200 | 2.99 | 2.99 | 3.04 | 3.10 | 40 |
| A | diag A6 | painter | 2340x1080 | 200 | 2.99 | 2.99 | 3.04 | 3.13 | 40 |
| A | diag A6 | painter | 2340x1080 | 200 | 2.99 | 2.99 | 3.04 | 3.10 | 40 |
| A | diag K400 | painter | 2340x1080 | 218 | 4.04 | 4.07 | 4.13 | 4.42 | 22 |
| A | diag K400 | painter | 2340x1080 | 208 | 4.05 | 4.07 | 4.10 | 4.16 | 32 |
| A | diag K400 | painter | 2340x1080 | 215 | 4.05 | 4.06 | 4.10 | 4.14 | 25 |
| A | diag K400 | painter | 2340x1080 | 217 | 4.03 | 4.07 | 4.10 | 4.28 | 23 |
| A | diag K400 | painter | 2340x1080 | 218 | 4.04 | 4.07 | 4.10 | 4.16 | 22 |
| A | diag K400 | painter | 2340x1080 | 218 | 4.05 | 4.07 | 4.10 | 4.15 | 22 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T094116Z (the device's own clock)
    host      20261225T134027Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 1000000 -draw-every-frame

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
