# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.29 | 2.17 | 3.90 | 6.26 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.15 | 2.17 | 2.22 | 2.44 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.18 | 2.27 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.18 | 2.27 | 2.34 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.18 | 2.18 | 2.25 | 2.45 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.17 | 2.26 | 2.42 | 0 |
| A | scene typography | canvas | 2340x1080 | 211 | 1.93 | 1.65 | 1.78 | 62.06 | 29 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.65 | 1.66 | 1.73 | 1.82 | 54 |
| A | scene typography | canvas | 2340x1080 | 227 | 1.51 | 1.48 | 1.69 | 1.81 | 13 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.67 | 1.66 | 1.79 | 1.85 | 54 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.66 | 1.66 | 1.75 | 1.82 | 53 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.66 | 1.66 | 1.71 | 1.77 | 54 |
| A | scene layout | canvas | 2340x1080 | 222 | 2.24 | 2.16 | 2.28 | 19.63 | 18 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.19 | 2.18 | 2.29 | 2.40 | 36 |
| A | scene layout | canvas | 2340x1080 | 196 | 2.19 | 2.19 | 2.28 | 2.33 | 44 |
| A | scene layout | canvas | 2340x1080 | 199 | 2.18 | 2.18 | 2.26 | 2.33 | 41 |
| A | scene layout | canvas | 2340x1080 | 200 | 2.19 | 2.19 | 2.27 | 2.39 | 40 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.19 | 2.18 | 2.30 | 2.40 | 36 |
| A | diag S1 | canvas | 2340x1080 | 221 | 1.05 | 1.01 | 1.11 | 6.93 | 19 |
| A | diag S1 | canvas | 2340x1080 | 228 | 1.05 | 1.04 | 1.16 | 1.25 | 12 |
| A | diag S1 | canvas | 2340x1080 | 219 | 1.04 | 1.04 | 1.09 | 1.16 | 21 |
| A | diag S1 | canvas | 2340x1080 | 224 | 1.04 | 1.04 | 1.08 | 1.18 | 16 |
| A | diag S1 | canvas | 2340x1080 | 223 | 1.03 | 1.03 | 1.08 | 1.15 | 17 |
| A | diag S1 | canvas | 2340x1080 | 219 | 1.03 | 1.04 | 1.08 | 1.20 | 21 |
| A | diag RR1 | canvas | 2340x1080 | 227 | 1.05 | 1.01 | 1.07 | 9.32 | 13 |
| A | diag RR1 | canvas | 2340x1080 | 221 | 1.03 | 1.03 | 1.08 | 1.16 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 228 | 1.03 | 1.04 | 1.08 | 1.13 | 12 |
| A | diag RR1 | canvas | 2340x1080 | 229 | 1.04 | 1.04 | 1.08 | 1.17 | 11 |
| A | diag RR1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.08 | 1.16 | 12 |
| A | diag RR1 | canvas | 2340x1080 | 216 | 1.04 | 1.04 | 1.08 | 1.18 | 24 |
| A | diag G1 | canvas | 2340x1080 | 233 | 1.14 | 1.09 | 1.16 | 17.63 | 7 |
| A | diag G1 | canvas | 2340x1080 | 221 | 1.11 | 1.11 | 1.15 | 1.36 | 19 |
| A | diag G1 | canvas | 2340x1080 | 225 | 1.11 | 1.11 | 1.16 | 1.31 | 15 |
| A | diag G1 | canvas | 2340x1080 | 228 | 1.11 | 1.11 | 1.17 | 1.53 | 12 |
| A | diag G1 | canvas | 2340x1080 | 230 | 1.11 | 1.11 | 1.16 | 1.34 | 10 |
| A | diag G1 | canvas | 2340x1080 | 218 | 1.10 | 1.11 | 1.16 | 1.35 | 22 |
| A | diag A6 | canvas | 2340x1080 | 216 | 2.58 | 2.56 | 2.60 | 10.04 | 24 |
| A | diag A6 | canvas | 2340x1080 | 219 | 2.57 | 2.58 | 2.60 | 2.64 | 21 |
| A | diag A6 | canvas | 2340x1080 | 216 | 2.58 | 2.58 | 2.61 | 3.56 | 24 |
| A | diag A6 | canvas | 2340x1080 | 221 | 2.57 | 2.58 | 2.61 | 2.66 | 19 |
| A | diag A6 | canvas | 2340x1080 | 215 | 2.57 | 2.58 | 2.61 | 2.65 | 25 |
| A | diag A6 | canvas | 2340x1080 | 217 | 2.57 | 2.57 | 2.61 | 2.65 | 23 |
| A | diag K400 | canvas | 2340x1080 | 210 | 2.16 | 1.45 | 1.48 | 151.29 | 30 |
| A | diag K400 | canvas | 2340x1080 | 206 | 1.44 | 1.45 | 1.47 | 1.52 | 34 |
| A | diag K400 | canvas | 2340x1080 | 213 | 1.44 | 1.45 | 1.47 | 1.63 | 27 |
| A | diag K400 | canvas | 2340x1080 | 209 | 1.44 | 1.45 | 1.48 | 1.56 | 31 |
| A | diag K400 | canvas | 2340x1080 | 230 | 1.29 | 1.26 | 1.46 | 1.48 | 10 |
| A | diag K400 | canvas | 2340x1080 | 203 | 1.44 | 1.45 | 1.47 | 1.51 | 37 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T080849Z (the device's own clock)
    host      20261225T120801Z (this machine's clock)
    commit    e4281870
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
