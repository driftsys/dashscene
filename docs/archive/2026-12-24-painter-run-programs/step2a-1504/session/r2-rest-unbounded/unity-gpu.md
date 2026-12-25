# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 206 | 2.84 | 2.72 | 4.14 | 7.00 | 34 |
| A | scene surfaces | painter | 2340x1080 | 201 | 2.70 | 2.72 | 2.75 | 2.83 | 39 |
| A | scene surfaces | painter | 2340x1080 | 190 | 2.72 | 2.72 | 2.76 | 2.87 | 50 |
| A | scene surfaces | painter | 2340x1080 | 194 | 2.71 | 2.72 | 2.76 | 2.82 | 46 |
| A | scene surfaces | painter | 2340x1080 | 190 | 2.71 | 2.72 | 2.77 | 2.86 | 50 |
| A | scene surfaces | painter | 2340x1080 | 190 | 2.71 | 2.72 | 2.76 | 2.81 | 50 |
| A | scene typography | painter | 2340x1080 | 225 | 1.77 | 1.75 | 1.81 | 3.75 | 15 |
| A | scene typography | painter | 2340x1080 | 213 | 1.76 | 1.77 | 1.82 | 2.04 | 27 |
| A | scene typography | painter | 2340x1080 | 212 | 1.76 | 1.76 | 1.81 | 1.91 | 28 |
| A | scene typography | painter | 2340x1080 | 219 | 1.76 | 1.76 | 1.81 | 1.87 | 21 |
| A | scene typography | painter | 2340x1080 | 212 | 1.76 | 1.76 | 1.81 | 1.92 | 28 |
| A | scene typography | painter | 2340x1080 | 207 | 1.76 | 1.76 | 1.81 | 1.88 | 33 |
| A | scene layout | painter | 2340x1080 | 221 | 1.63 | 1.63 | 1.68 | 1.80 | 19 |
| A | scene layout | painter | 2340x1080 | 222 | 1.64 | 1.65 | 1.68 | 1.81 | 18 |
| A | scene layout | painter | 2340x1080 | 223 | 1.65 | 1.65 | 1.70 | 1.81 | 17 |
| A | scene layout | painter | 2340x1080 | 224 | 1.65 | 1.65 | 1.69 | 1.78 | 16 |
| A | scene layout | painter | 2340x1080 | 225 | 1.65 | 1.65 | 1.68 | 1.82 | 15 |
| A | scene layout | painter | 2340x1080 | 224 | 1.65 | 1.65 | 1.69 | 1.77 | 16 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.04 | 1.03 | 1.09 | 1.63 | 15 |
| A | diag S1 | painter | 2340x1080 | 207 | 1.05 | 1.05 | 1.11 | 1.26 | 33 |
| A | diag S1 | painter | 2340x1080 | 221 | 1.05 | 1.05 | 1.09 | 1.19 | 19 |
| A | diag S1 | painter | 2340x1080 | 216 | 1.05 | 1.05 | 1.10 | 1.18 | 24 |
| A | diag S1 | painter | 2340x1080 | 213 | 1.05 | 1.05 | 1.09 | 1.32 | 27 |
| A | diag S1 | painter | 2340x1080 | 216 | 1.05 | 1.05 | 1.10 | 1.21 | 24 |
| A | diag RR1 | painter | 2340x1080 | 235 | 0.98 | 1.00 | 1.07 | 1.13 | 5 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.00 | 1.02 | 1.09 | 1.19 | 13 |
| A | diag RR1 | painter | 2340x1080 | 217 | 1.05 | 1.05 | 1.10 | 1.17 | 23 |
| A | diag RR1 | painter | 2340x1080 | 218 | 1.05 | 1.05 | 1.10 | 1.20 | 22 |
| A | diag RR1 | painter | 2340x1080 | 222 | 1.05 | 1.05 | 1.09 | 1.16 | 18 |
| A | diag RR1 | painter | 2340x1080 | 210 | 1.05 | 1.05 | 1.10 | 1.18 | 30 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.22 | 1.22 | 1.28 | 1.36 | 14 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.25 | 1.25 | 1.30 | 1.39 | 18 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.25 | 1.29 | 1.38 | 13 |
| A | diag G1 | painter | 2340x1080 | 215 | 1.24 | 1.24 | 1.29 | 1.40 | 25 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.24 | 1.24 | 1.29 | 1.41 | 20 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.24 | 1.24 | 1.29 | 1.43 | 12 |
| A | diag A6 | painter | 2340x1080 | 214 | 2.97 | 2.99 | 3.04 | 3.12 | 26 |
| A | diag A6 | painter | 2340x1080 | 191 | 3.01 | 3.01 | 3.04 | 3.15 | 49 |
| A | diag A6 | painter | 2340x1080 | 190 | 3.01 | 3.01 | 3.04 | 3.10 | 50 |
| A | diag A6 | painter | 2340x1080 | 197 | 3.01 | 3.01 | 3.05 | 3.17 | 43 |
| A | diag A6 | painter | 2340x1080 | 191 | 3.01 | 3.01 | 3.04 | 3.12 | 49 |
| A | diag A6 | painter | 2340x1080 | 190 | 3.01 | 3.01 | 3.05 | 3.18 | 50 |
| A | diag K400 | painter | 2340x1080 | 219 | 4.07 | 4.09 | 4.15 | 4.42 | 21 |
| A | diag K400 | painter | 2340x1080 | 223 | 4.08 | 4.10 | 4.13 | 4.22 | 17 |
| A | diag K400 | painter | 2340x1080 | 206 | 4.08 | 4.09 | 4.13 | 4.23 | 34 |
| A | diag K400 | painter | 2340x1080 | 208 | 4.09 | 4.10 | 4.14 | 4.18 | 32 |
| A | diag K400 | painter | 2340x1080 | 209 | 4.07 | 4.09 | 4.13 | 4.16 | 31 |
| A | diag K400 | painter | 2340x1080 | 210 | 4.07 | 4.10 | 4.14 | 4.23 | 30 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T095941Z (the device's own clock)
    host      20261225T135851Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 1000000

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
