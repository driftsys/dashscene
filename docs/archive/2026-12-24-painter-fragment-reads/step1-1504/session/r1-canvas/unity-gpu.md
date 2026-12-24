# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.30 | 2.19 | 3.86 | 6.15 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.24 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.22 | 2.36 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.23 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.42 | 0 |
| A | scene typography | canvas | 2340x1080 | 230 | 1.83 | 1.62 | 1.68 | 50.28 | 10 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.63 | 1.63 | 1.69 | 1.77 | 13 |
| A | scene typography | canvas | 2340x1080 | 226 | 1.63 | 1.64 | 1.68 | 1.74 | 14 |
| A | scene typography | canvas | 2340x1080 | 230 | 1.63 | 1.64 | 1.67 | 1.78 | 10 |
| A | scene typography | canvas | 2340x1080 | 210 | 1.63 | 1.63 | 1.67 | 1.79 | 30 |
| A | scene typography | canvas | 2340x1080 | 233 | 1.63 | 1.63 | 1.68 | 1.78 | 7 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.22 | 2.16 | 2.21 | 18.74 | 8 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.16 | 2.17 | 2.21 | 2.28 | 8 |
| A | scene layout | canvas | 2340x1080 | 239 | 2.09 | 2.06 | 2.20 | 2.28 | 1 |
| A | scene layout | canvas | 2340x1080 | 234 | 2.18 | 2.18 | 2.22 | 2.27 | 6 |
| A | scene layout | canvas | 2340x1080 | 231 | 2.17 | 2.18 | 2.22 | 2.29 | 9 |
| A | scene layout | canvas | 2340x1080 | 235 | 2.17 | 2.17 | 2.22 | 2.28 | 5 |
| A | diag S1 | canvas | 2340x1080 | 232 | 1.07 | 1.02 | 1.08 | 8.68 | 8 |
| A | diag S1 | canvas | 2340x1080 | 231 | 1.04 | 1.04 | 1.09 | 1.24 | 9 |
| A | diag S1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.08 | 1.15 | 18 |
| A | diag S1 | canvas | 2340x1080 | 231 | 1.04 | 1.04 | 1.08 | 1.16 | 9 |
| A | diag S1 | canvas | 2340x1080 | 233 | 1.04 | 1.04 | 1.09 | 1.20 | 7 |
| A | diag S1 | canvas | 2340x1080 | 237 | 1.04 | 1.04 | 1.09 | 1.14 | 3 |
| A | diag RR1 | canvas | 2340x1080 | 231 | 1.05 | 1.02 | 1.08 | 8.95 | 9 |
| A | diag RR1 | canvas | 2340x1080 | 232 | 1.04 | 1.04 | 1.09 | 1.14 | 8 |
| A | diag RR1 | canvas | 2340x1080 | 226 | 1.04 | 1.04 | 1.09 | 1.16 | 14 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.09 | 1.19 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.07 | 1.18 | 12 |
| A | diag RR1 | canvas | 2340x1080 | 223 | 1.04 | 1.04 | 1.09 | 1.16 | 17 |
| A | diag G1 | canvas | 2340x1080 | 226 | 1.14 | 1.09 | 1.15 | 16.49 | 14 |
| A | diag G1 | canvas | 2340x1080 | 222 | 1.11 | 1.12 | 1.17 | 1.27 | 18 |
| A | diag G1 | canvas | 2340x1080 | 232 | 1.11 | 1.12 | 1.16 | 1.30 | 8 |
| A | diag G1 | canvas | 2340x1080 | 227 | 1.11 | 1.11 | 1.16 | 1.35 | 13 |
| A | diag G1 | canvas | 2340x1080 | 237 | 1.11 | 1.11 | 1.16 | 1.33 | 3 |
| A | diag G1 | canvas | 2340x1080 | 225 | 1.11 | 1.11 | 1.18 | 1.33 | 15 |
| A | diag A6 | canvas | 2340x1080 | 230 | 2.57 | 2.56 | 2.61 | 7.97 | 10 |
| A | diag A6 | canvas | 2340x1080 | 225 | 2.58 | 2.58 | 2.63 | 2.69 | 15 |
| A | diag A6 | canvas | 2340x1080 | 211 | 2.57 | 2.58 | 2.61 | 2.65 | 29 |
| A | diag A6 | canvas | 2340x1080 | 227 | 2.57 | 2.58 | 2.61 | 2.69 | 13 |
| A | diag A6 | canvas | 2340x1080 | 233 | 2.57 | 2.57 | 2.61 | 2.70 | 7 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.57 | 2.58 | 2.60 | 2.65 | 21 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T091535Z (the device's own clock)
    host      20261224T131424Z (this machine's clock)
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
