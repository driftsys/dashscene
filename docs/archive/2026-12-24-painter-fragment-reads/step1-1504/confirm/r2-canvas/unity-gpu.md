# Unity GPU time — Pixel 5, f8e604bf, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.32 | 2.19 | 3.58 | 6.15 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.31 | 2.47 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.31 | 2.44 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.31 | 2.51 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.20 | 2.19 | 2.29 | 2.47 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.19 | 2.19 | 2.30 | 2.48 | 0 |
| A | scene typography | canvas | 2340x1080 | 231 | 1.85 | 1.61 | 1.73 | 55.67 | 9 |
| A | scene typography | canvas | 2340x1080 | 226 | 1.64 | 1.64 | 1.74 | 1.78 | 14 |
| A | scene typography | canvas | 2340x1080 | 220 | 1.64 | 1.64 | 1.71 | 1.78 | 20 |
| A | scene typography | canvas | 2340x1080 | 204 | 1.63 | 1.63 | 1.72 | 1.79 | 36 |
| A | scene typography | canvas | 2340x1080 | 222 | 1.64 | 1.63 | 1.74 | 1.85 | 18 |
| A | scene typography | canvas | 2340x1080 | 222 | 1.62 | 1.63 | 1.68 | 1.74 | 18 |
| A | scene layout | canvas | 2340x1080 | 228 | 2.20 | 2.16 | 2.20 | 13.30 | 12 |
| A | scene layout | canvas | 2340x1080 | 220 | 2.17 | 2.17 | 2.21 | 2.28 | 20 |
| A | scene layout | canvas | 2340x1080 | 225 | 2.17 | 2.18 | 2.21 | 2.29 | 15 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.17 | 2.17 | 2.21 | 2.31 | 8 |
| A | scene layout | canvas | 2340x1080 | 225 | 2.17 | 2.17 | 2.21 | 2.26 | 15 |
| A | scene layout | canvas | 2340x1080 | 227 | 2.17 | 2.17 | 2.21 | 2.26 | 13 |
| A | diag S1 | canvas | 2340x1080 | 239 | 1.00 | 0.92 | 1.04 | 11.45 | 1 |
| A | diag S1 | canvas | 2340x1080 | 232 | 1.01 | 1.03 | 1.08 | 1.19 | 8 |
| A | diag S1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.09 | 1.18 | 15 |
| A | diag S1 | canvas | 2340x1080 | 221 | 1.03 | 1.04 | 1.08 | 1.15 | 19 |
| A | diag S1 | canvas | 2340x1080 | 223 | 1.04 | 1.04 | 1.08 | 1.17 | 17 |
| A | diag S1 | canvas | 2340x1080 | 227 | 1.04 | 1.04 | 1.08 | 1.18 | 13 |
| A | diag RR1 | canvas | 2340x1080 | 232 | 1.06 | 1.02 | 1.08 | 10.26 | 8 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.04 | 1.05 | 1.09 | 1.16 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.08 | 1.19 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.04 | 1.05 | 1.08 | 1.14 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 221 | 1.04 | 1.04 | 1.08 | 1.16 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 227 | 1.04 | 1.04 | 1.08 | 1.16 | 13 |
| A | diag G1 | canvas | 2340x1080 | 229 | 1.13 | 1.09 | 1.15 | 15.47 | 11 |
| A | diag G1 | canvas | 2340x1080 | 217 | 1.11 | 1.11 | 1.16 | 1.32 | 23 |
| A | diag G1 | canvas | 2340x1080 | 228 | 1.11 | 1.11 | 1.16 | 1.30 | 12 |
| A | diag G1 | canvas | 2340x1080 | 228 | 1.11 | 1.11 | 1.16 | 1.33 | 12 |
| A | diag G1 | canvas | 2340x1080 | 226 | 1.10 | 1.11 | 1.16 | 1.30 | 14 |
| A | diag G1 | canvas | 2340x1080 | 229 | 1.11 | 1.11 | 1.16 | 1.29 | 11 |
| A | diag A6 | canvas | 2340x1080 | 224 | 2.57 | 2.56 | 2.61 | 8.33 | 16 |
| A | diag A6 | canvas | 2340x1080 | 221 | 2.57 | 2.58 | 2.61 | 2.74 | 19 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.58 | 2.58 | 2.61 | 2.66 | 21 |
| A | diag A6 | canvas | 2340x1080 | 218 | 2.58 | 2.59 | 2.62 | 2.64 | 22 |
| A | diag A6 | canvas | 2340x1080 | 224 | 2.58 | 2.58 | 2.61 | 2.68 | 16 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.58 | 2.58 | 2.61 | 2.66 | 21 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T141340Z (the device's own clock)
    host      20261224T181226Z (this machine's clock)
    commit    f8e604bf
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
