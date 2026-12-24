# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.28 | 2.17 | 3.90 | 6.23 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.22 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.40 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.22 | 2.43 | 0 |
| A | scene typography | canvas | 2340x1080 | 212 | 1.91 | 1.65 | 1.71 | 59.30 | 28 |
| A | scene typography | canvas | 2340x1080 | 180 | 1.67 | 1.67 | 1.73 | 1.79 | 60 |
| A | scene typography | canvas | 2340x1080 | 199 | 1.66 | 1.67 | 1.73 | 1.84 | 41 |
| A | scene typography | canvas | 2340x1080 | 201 | 1.67 | 1.67 | 1.71 | 1.80 | 39 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.66 | 1.67 | 1.72 | 1.77 | 47 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.67 | 1.67 | 1.72 | 1.83 | 52 |
| A | scene layout | canvas | 2340x1080 | 214 | 2.22 | 2.16 | 2.22 | 14.86 | 26 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.19 | 2.19 | 2.23 | 2.31 | 35 |
| A | scene layout | canvas | 2340x1080 | 207 | 2.19 | 2.19 | 2.25 | 2.31 | 33 |
| A | scene layout | canvas | 2340x1080 | 207 | 2.18 | 2.18 | 2.23 | 2.40 | 33 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.18 | 2.18 | 2.24 | 2.32 | 42 |
| A | scene layout | canvas | 2340x1080 | 202 | 2.18 | 2.18 | 2.22 | 2.30 | 38 |
| A | diag S1 | canvas | 2340x1080 | 224 | 1.06 | 1.02 | 1.08 | 6.75 | 16 |
| A | diag S1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.09 | 1.18 | 12 |
| A | diag S1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.09 | 1.20 | 15 |
| A | diag S1 | canvas | 2340x1080 | 223 | 1.04 | 1.04 | 1.11 | 1.16 | 17 |
| A | diag S1 | canvas | 2340x1080 | 234 | 0.94 | 0.91 | 1.06 | 1.11 | 6 |
| A | diag S1 | canvas | 2340x1080 | 219 | 1.03 | 1.04 | 1.08 | 1.17 | 21 |
| A | diag RR1 | canvas | 2340x1080 | 230 | 1.05 | 1.02 | 1.07 | 8.63 | 10 |
| A | diag RR1 | canvas | 2340x1080 | 221 | 1.04 | 1.04 | 1.09 | 1.22 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 227 | 1.04 | 1.04 | 1.09 | 1.20 | 13 |
| A | diag RR1 | canvas | 2340x1080 | 230 | 1.04 | 1.04 | 1.09 | 1.20 | 10 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.08 | 1.16 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.05 | 1.05 | 1.09 | 1.20 | 18 |
| A | diag G1 | canvas | 2340x1080 | 239 | 1.21 | 1.12 | 1.17 | 24.84 | 1 |
| A | diag G1 | canvas | 2340x1080 | 240 | 1.13 | 1.14 | 1.17 | 1.46 | 0 |
| A | diag G1 | canvas | 2340x1080 | 240 | 1.13 | 1.14 | 1.17 | 1.30 | 0 |
| A | diag G1 | canvas | 2340x1080 | 240 | 1.13 | 1.14 | 1.18 | 1.30 | 0 |
| A | diag G1 | canvas | 2340x1080 | 240 | 1.13 | 1.13 | 1.17 | 1.31 | 0 |
| A | diag G1 | canvas | 2340x1080 | 240 | 1.13 | 1.14 | 1.17 | 1.29 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.60 | 2.59 | 2.62 | 9.75 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.59 | 2.60 | 2.62 | 2.72 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.59 | 2.60 | 2.62 | 2.73 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.59 | 2.60 | 2.62 | 2.72 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.59 | 2.60 | 2.62 | 2.68 | 0 |
| A | diag A6 | canvas | 2340x1080 | 240 | 2.59 | 2.60 | 2.62 | 2.73 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T094701Z (the device's own clock)
    host      20261224T134547Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
