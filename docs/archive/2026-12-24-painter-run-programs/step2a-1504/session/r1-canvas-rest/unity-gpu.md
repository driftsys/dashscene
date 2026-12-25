# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.30 | 2.18 | 3.97 | 6.30 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.23 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.22 | 2.41 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.23 | 2.46 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.19 | 2.23 | 2.46 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.23 | 2.35 | 0 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.83 | 1.62 | 1.66 | 51.83 | 13 |
| A | scene typography | canvas | 2340x1080 | 217 | 1.63 | 1.63 | 1.68 | 1.77 | 23 |
| A | scene typography | canvas | 2340x1080 | 220 | 1.62 | 1.63 | 1.68 | 1.78 | 20 |
| A | scene typography | canvas | 2340x1080 | 208 | 1.62 | 1.62 | 1.67 | 1.75 | 32 |
| A | scene typography | canvas | 2340x1080 | 216 | 1.62 | 1.63 | 1.68 | 1.77 | 24 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.62 | 1.63 | 1.67 | 1.77 | 13 |
| A | scene layout | canvas | 2340x1080 | 232 | 2.23 | 2.16 | 2.20 | 20.15 | 8 |
| A | scene layout | canvas | 2340x1080 | 227 | 2.17 | 2.17 | 2.20 | 2.28 | 13 |
| A | scene layout | canvas | 2340x1080 | 229 | 2.17 | 2.18 | 2.21 | 2.27 | 11 |
| A | scene layout | canvas | 2340x1080 | 227 | 2.17 | 2.17 | 2.20 | 2.28 | 13 |
| A | scene layout | canvas | 2340x1080 | 231 | 2.17 | 2.18 | 2.22 | 2.26 | 9 |
| A | scene layout | canvas | 2340x1080 | 228 | 2.17 | 2.18 | 2.21 | 2.27 | 12 |
| A | diag S1 | canvas | 2340x1080 | 236 | 1.06 | 1.03 | 1.08 | 7.94 | 4 |
| A | diag S1 | canvas | 2340x1080 | 232 | 1.04 | 1.04 | 1.08 | 1.20 | 8 |
| A | diag S1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.08 | 1.15 | 15 |
| A | diag S1 | canvas | 2340x1080 | 228 | 0.98 | 1.01 | 1.07 | 1.19 | 12 |
| A | diag S1 | canvas | 2340x1080 | 232 | 0.99 | 1.02 | 1.07 | 1.20 | 8 |
| A | diag S1 | canvas | 2340x1080 | 233 | 1.04 | 1.04 | 1.08 | 1.17 | 7 |
| A | diag RR1 | canvas | 2340x1080 | 230 | 1.05 | 1.02 | 1.08 | 7.71 | 10 |
| A | diag RR1 | canvas | 2340x1080 | 234 | 1.04 | 1.05 | 1.09 | 1.19 | 6 |
| A | diag RR1 | canvas | 2340x1080 | 218 | 1.04 | 1.04 | 1.08 | 1.18 | 22 |
| A | diag RR1 | canvas | 2340x1080 | 221 | 1.04 | 1.04 | 1.09 | 1.16 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.04 | 1.04 | 1.09 | 1.14 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 219 | 1.04 | 1.04 | 1.09 | 1.17 | 21 |
| A | diag G1 | canvas | 2340x1080 | 232 | 1.14 | 1.09 | 1.15 | 15.75 | 8 |
| A | diag G1 | canvas | 2340x1080 | 228 | 1.11 | 1.11 | 1.16 | 1.29 | 12 |
| A | diag G1 | canvas | 2340x1080 | 221 | 1.10 | 1.11 | 1.16 | 1.29 | 19 |
| A | diag G1 | canvas | 2340x1080 | 222 | 1.11 | 1.11 | 1.15 | 1.31 | 18 |
| A | diag G1 | canvas | 2340x1080 | 226 | 1.11 | 1.12 | 1.17 | 1.28 | 14 |
| A | diag G1 | canvas | 2340x1080 | 227 | 1.10 | 1.11 | 1.16 | 1.36 | 13 |
| A | diag A6 | canvas | 2340x1080 | 232 | 2.57 | 2.56 | 2.61 | 7.35 | 8 |
| A | diag A6 | canvas | 2340x1080 | 223 | 2.58 | 2.58 | 2.61 | 2.66 | 17 |
| A | diag A6 | canvas | 2340x1080 | 211 | 2.57 | 2.58 | 2.61 | 2.69 | 29 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.57 | 2.58 | 2.61 | 2.69 | 21 |
| A | diag A6 | canvas | 2340x1080 | 217 | 2.58 | 2.58 | 2.62 | 2.68 | 23 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.58 | 2.58 | 2.62 | 2.66 | 21 |
| A | diag K400 | canvas | 2340x1080 | 200 | 2.21 | 1.44 | 1.48 | 154.93 | 40 |
| A | diag K400 | canvas | 2340x1080 | 215 | 1.44 | 1.45 | 1.48 | 1.54 | 25 |
| A | diag K400 | canvas | 2340x1080 | 207 | 1.44 | 1.46 | 1.48 | 1.54 | 33 |
| A | diag K400 | canvas | 2340x1080 | 210 | 1.44 | 1.45 | 1.48 | 1.55 | 30 |
| A | diag K400 | canvas | 2340x1080 | 209 | 1.44 | 1.45 | 1.47 | 1.55 | 31 |
| A | diag K400 | canvas | 2340x1080 | 219 | 1.44 | 1.45 | 1.47 | 1.51 | 21 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T080513Z (the device's own clock)
    host      20261225T120424Z (this machine's clock)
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
