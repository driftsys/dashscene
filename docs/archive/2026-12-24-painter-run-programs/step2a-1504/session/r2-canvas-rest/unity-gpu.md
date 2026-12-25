# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.30 | 2.19 | 3.92 | 6.28 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.18 | 2.22 | 2.47 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.18 | 2.22 | 2.44 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.22 | 2.35 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.22 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.36 | 0 |
| A | scene typography | canvas | 2340x1080 | 225 | 1.85 | 1.62 | 1.68 | 53.56 | 15 |
| A | scene typography | canvas | 2340x1080 | 213 | 1.62 | 1.63 | 1.67 | 1.78 | 27 |
| A | scene typography | canvas | 2340x1080 | 211 | 1.62 | 1.63 | 1.67 | 1.74 | 29 |
| A | scene typography | canvas | 2340x1080 | 208 | 1.62 | 1.63 | 1.67 | 1.75 | 32 |
| A | scene typography | canvas | 2340x1080 | 210 | 1.62 | 1.63 | 1.68 | 1.74 | 30 |
| A | scene typography | canvas | 2340x1080 | 220 | 1.63 | 1.63 | 1.67 | 1.75 | 20 |
| A | scene layout | canvas | 2340x1080 | 228 | 2.23 | 2.16 | 2.21 | 20.67 | 12 |
| A | scene layout | canvas | 2340x1080 | 226 | 2.17 | 2.17 | 2.21 | 2.26 | 14 |
| A | scene layout | canvas | 2340x1080 | 230 | 2.17 | 2.17 | 2.21 | 2.30 | 10 |
| A | scene layout | canvas | 2340x1080 | 228 | 2.17 | 2.18 | 2.21 | 2.27 | 12 |
| A | scene layout | canvas | 2340x1080 | 224 | 2.17 | 2.17 | 2.20 | 2.28 | 16 |
| A | scene layout | canvas | 2340x1080 | 216 | 2.17 | 2.17 | 2.21 | 2.28 | 24 |
| A | diag S1 | canvas | 2340x1080 | 229 | 1.06 | 1.03 | 1.07 | 8.58 | 11 |
| A | diag S1 | canvas | 2340x1080 | 223 | 1.04 | 1.04 | 1.08 | 1.16 | 17 |
| A | diag S1 | canvas | 2340x1080 | 221 | 1.03 | 1.04 | 1.08 | 1.17 | 19 |
| A | diag S1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.09 | 1.17 | 12 |
| A | diag S1 | canvas | 2340x1080 | 212 | 1.03 | 1.04 | 1.08 | 1.14 | 28 |
| A | diag S1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.08 | 1.18 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.05 | 1.03 | 1.08 | 8.75 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 224 | 1.04 | 1.04 | 1.09 | 1.17 | 16 |
| A | diag RR1 | canvas | 2340x1080 | 221 | 1.04 | 1.04 | 1.08 | 1.13 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 219 | 1.04 | 1.04 | 1.07 | 1.14 | 21 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.09 | 1.17 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 218 | 1.04 | 1.04 | 1.08 | 1.14 | 22 |
| A | diag G1 | canvas | 2340x1080 | 235 | 1.02 | 0.94 | 1.13 | 15.45 | 5 |
| A | diag G1 | canvas | 2340x1080 | 225 | 1.10 | 1.11 | 1.15 | 1.32 | 15 |
| A | diag G1 | canvas | 2340x1080 | 220 | 1.11 | 1.11 | 1.16 | 1.31 | 20 |
| A | diag G1 | canvas | 2340x1080 | 225 | 1.10 | 1.11 | 1.16 | 1.31 | 15 |
| A | diag G1 | canvas | 2340x1080 | 219 | 1.10 | 1.11 | 1.15 | 1.27 | 21 |
| A | diag G1 | canvas | 2340x1080 | 221 | 1.10 | 1.11 | 1.15 | 1.33 | 19 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.57 | 2.56 | 2.61 | 9.27 | 21 |
| A | diag A6 | canvas | 2340x1080 | 212 | 2.58 | 2.58 | 2.61 | 2.67 | 28 |
| A | diag A6 | canvas | 2340x1080 | 204 | 2.57 | 2.58 | 2.61 | 2.65 | 36 |
| A | diag A6 | canvas | 2340x1080 | 205 | 2.58 | 2.58 | 2.62 | 2.68 | 35 |
| A | diag A6 | canvas | 2340x1080 | 213 | 2.57 | 2.58 | 2.61 | 2.65 | 27 |
| A | diag A6 | canvas | 2340x1080 | 218 | 2.57 | 2.58 | 2.62 | 2.66 | 22 |
| A | diag K400 | canvas | 2340x1080 | 201 | 2.25 | 1.45 | 1.48 | 160.58 | 39 |
| A | diag K400 | canvas | 2340x1080 | 207 | 1.44 | 1.45 | 1.48 | 1.54 | 33 |
| A | diag K400 | canvas | 2340x1080 | 203 | 1.44 | 1.45 | 1.49 | 2.21 | 37 |
| A | diag K400 | canvas | 2340x1080 | 206 | 1.44 | 1.45 | 1.47 | 1.56 | 34 |
| A | diag K400 | canvas | 2340x1080 | 212 | 1.44 | 1.45 | 1.48 | 1.59 | 28 |
| A | diag K400 | canvas | 2340x1080 | 215 | 1.44 | 1.45 | 1.48 | 1.53 | 25 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T082317Z (the device's own clock)
    host      20261225T122227Z (this machine's clock)
    commit    e4281870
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
