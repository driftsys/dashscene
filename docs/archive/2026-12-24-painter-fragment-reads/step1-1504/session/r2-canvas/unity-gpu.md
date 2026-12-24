# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.31 | 2.19 | 3.86 | 6.35 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.24 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.23 | 2.58 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.23 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.23 | 2.45 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.46 | 0 |
| A | scene typography | canvas | 2340x1080 | 233 | 1.87 | 1.62 | 1.68 | 61.62 | 7 |
| A | scene typography | canvas | 2340x1080 | 226 | 1.63 | 1.63 | 1.69 | 1.77 | 14 |
| A | scene typography | canvas | 2340x1080 | 225 | 1.63 | 1.63 | 1.68 | 1.80 | 15 |
| A | scene typography | canvas | 2340x1080 | 230 | 1.63 | 1.63 | 1.69 | 1.78 | 10 |
| A | scene typography | canvas | 2340x1080 | 218 | 1.63 | 1.63 | 1.68 | 1.77 | 22 |
| A | scene typography | canvas | 2340x1080 | 230 | 1.63 | 1.63 | 1.68 | 1.75 | 10 |
| A | scene layout | canvas | 2340x1080 | 233 | 2.23 | 2.15 | 2.21 | 21.05 | 7 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.17 | 2.18 | 2.21 | 2.27 | 8 |
| A | scene layout | canvas | 2340x1080 | 233 | 2.17 | 2.17 | 2.21 | 2.31 | 7 |
| A | scene layout | canvas | 2340x1080 | 227 | 2.17 | 2.17 | 2.21 | 2.39 | 13 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.18 | 2.18 | 2.22 | 2.34 | 8 |
| A | scene layout | canvas | 2340x1080 | 235 | 2.17 | 2.17 | 2.22 | 2.29 | 5 |
| A | diag S1 | canvas | 2340x1080 | 234 | 1.07 | 1.02 | 1.08 | 9.44 | 6 |
| A | diag S1 | canvas | 2340x1080 | 224 | 1.04 | 1.04 | 1.10 | 1.16 | 16 |
| A | diag S1 | canvas | 2340x1080 | 223 | 1.04 | 1.04 | 1.08 | 1.19 | 17 |
| A | diag S1 | canvas | 2340x1080 | 227 | 1.04 | 1.04 | 1.08 | 1.18 | 13 |
| A | diag S1 | canvas | 2340x1080 | 219 | 1.04 | 1.04 | 1.09 | 1.20 | 21 |
| A | diag S1 | canvas | 2340x1080 | 231 | 1.04 | 1.04 | 1.09 | 1.15 | 9 |
| A | diag RR1 | canvas | 2340x1080 | 227 | 1.05 | 1.02 | 1.08 | 9.38 | 13 |
| A | diag RR1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.08 | 1.19 | 12 |
| A | diag RR1 | canvas | 2340x1080 | 233 | 1.04 | 1.04 | 1.08 | 1.16 | 7 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.08 | 1.25 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 220 | 1.04 | 1.04 | 1.09 | 1.16 | 20 |
| A | diag RR1 | canvas | 2340x1080 | 235 | 1.04 | 1.05 | 1.08 | 1.17 | 5 |
| A | diag G1 | canvas | 2340x1080 | 232 | 1.13 | 1.06 | 1.17 | 17.97 | 8 |
| A | diag G1 | canvas | 2340x1080 | 236 | 0.98 | 0.94 | 1.15 | 1.22 | 4 |
| A | diag G1 | canvas | 2340x1080 | 224 | 1.11 | 1.11 | 1.16 | 1.28 | 16 |
| A | diag G1 | canvas | 2340x1080 | 227 | 1.11 | 1.11 | 1.16 | 1.33 | 13 |
| A | diag G1 | canvas | 2340x1080 | 230 | 1.10 | 1.11 | 1.17 | 1.31 | 10 |
| A | diag G1 | canvas | 2340x1080 | 235 | 1.11 | 1.11 | 1.17 | 1.27 | 5 |
| A | diag A6 | canvas | 2340x1080 | 231 | 2.57 | 2.56 | 2.61 | 8.97 | 9 |
| A | diag A6 | canvas | 2340x1080 | 229 | 2.58 | 2.58 | 2.61 | 2.71 | 11 |
| A | diag A6 | canvas | 2340x1080 | 214 | 2.58 | 2.58 | 2.62 | 2.68 | 26 |
| A | diag A6 | canvas | 2340x1080 | 223 | 2.58 | 2.58 | 2.61 | 2.73 | 17 |
| A | diag A6 | canvas | 2340x1080 | 230 | 2.58 | 2.58 | 2.62 | 2.70 | 10 |
| A | diag A6 | canvas | 2340x1080 | 213 | 2.57 | 2.58 | 2.62 | 2.69 | 27 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T092504Z (the device's own clock)
    host      20261224T132349Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
