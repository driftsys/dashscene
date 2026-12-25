# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.29 | 2.17 | 3.55 | 5.88 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.21 | 2.34 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.25 | 2.40 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.26 | 2.52 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.23 | 2.33 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.17 | 2.23 | 2.33 | 0 |
| A | scene typography | canvas | 2340x1080 | 208 | 1.88 | 1.64 | 1.72 | 60.99 | 32 |
| A | scene typography | canvas | 2340x1080 | 209 | 1.67 | 1.67 | 1.74 | 1.85 | 31 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.66 | 1.67 | 1.76 | 1.83 | 50 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.67 | 1.67 | 1.78 | 1.84 | 49 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.66 | 1.66 | 1.75 | 1.79 | 53 |
| A | scene typography | canvas | 2340x1080 | 193 | 1.66 | 1.66 | 1.75 | 1.83 | 47 |
| A | scene layout | canvas | 2340x1080 | 208 | 2.23 | 2.15 | 2.22 | 18.06 | 32 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.19 | 2.18 | 2.28 | 2.36 | 35 |
| A | scene layout | canvas | 2340x1080 | 199 | 2.19 | 2.18 | 2.28 | 2.41 | 41 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.18 | 2.18 | 2.25 | 2.32 | 42 |
| A | scene layout | canvas | 2340x1080 | 204 | 2.18 | 2.18 | 2.23 | 2.30 | 36 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.18 | 2.18 | 2.23 | 2.27 | 42 |
| A | diag S1 | canvas | 2340x1080 | 233 | 1.06 | 1.02 | 1.08 | 7.98 | 7 |
| A | diag S1 | canvas | 2340x1080 | 218 | 1.03 | 1.03 | 1.07 | 1.18 | 22 |
| A | diag S1 | canvas | 2340x1080 | 224 | 1.03 | 1.04 | 1.08 | 1.16 | 16 |
| A | diag S1 | canvas | 2340x1080 | 228 | 1.03 | 1.03 | 1.08 | 1.19 | 12 |
| A | diag S1 | canvas | 2340x1080 | 220 | 1.03 | 1.04 | 1.07 | 1.15 | 20 |
| A | diag S1 | canvas | 2340x1080 | 221 | 1.03 | 1.04 | 1.07 | 1.16 | 19 |
| A | diag RR1 | canvas | 2340x1080 | 230 | 1.04 | 1.02 | 1.08 | 7.46 | 10 |
| A | diag RR1 | canvas | 2340x1080 | 220 | 1.03 | 1.04 | 1.07 | 1.16 | 20 |
| A | diag RR1 | canvas | 2340x1080 | 226 | 1.04 | 1.04 | 1.09 | 1.19 | 14 |
| A | diag RR1 | canvas | 2340x1080 | 219 | 1.03 | 1.04 | 1.07 | 1.15 | 21 |
| A | diag RR1 | canvas | 2340x1080 | 222 | 1.03 | 1.04 | 1.08 | 1.15 | 18 |
| A | diag RR1 | canvas | 2340x1080 | 226 | 1.04 | 1.04 | 1.09 | 1.18 | 14 |
| A | diag G1 | canvas | 2340x1080 | 227 | 1.14 | 1.09 | 1.18 | 15.53 | 13 |
| A | diag G1 | canvas | 2340x1080 | 224 | 1.11 | 1.11 | 1.22 | 1.41 | 16 |
| A | diag G1 | canvas | 2340x1080 | 230 | 1.12 | 1.11 | 1.24 | 1.34 | 10 |
| A | diag G1 | canvas | 2340x1080 | 223 | 1.12 | 1.11 | 1.22 | 1.39 | 17 |
| A | diag G1 | canvas | 2340x1080 | 228 | 1.12 | 1.11 | 1.22 | 1.32 | 12 |
| A | diag G1 | canvas | 2340x1080 | 220 | 1.11 | 1.11 | 1.23 | 1.31 | 20 |
| A | diag A6 | canvas | 2340x1080 | 228 | 2.59 | 2.56 | 2.66 | 10.81 | 12 |
| A | diag A6 | canvas | 2340x1080 | 212 | 2.59 | 2.58 | 2.69 | 2.78 | 28 |
| A | diag A6 | canvas | 2340x1080 | 210 | 2.58 | 2.58 | 2.67 | 2.73 | 30 |
| A | diag A6 | canvas | 2340x1080 | 214 | 2.58 | 2.58 | 2.68 | 2.74 | 26 |
| A | diag A6 | canvas | 2340x1080 | 212 | 2.58 | 2.58 | 2.67 | 2.83 | 28 |
| A | diag A6 | canvas | 2340x1080 | 211 | 2.58 | 2.58 | 2.66 | 2.72 | 29 |
| A | diag K400 | canvas | 2340x1080 | 207 | 2.18 | 1.45 | 1.48 | 152.93 | 33 |
| A | diag K400 | canvas | 2340x1080 | 215 | 1.36 | 1.43 | 1.47 | 1.53 | 25 |
| A | diag K400 | canvas | 2340x1080 | 217 | 1.36 | 1.41 | 1.47 | 1.48 | 23 |
| A | diag K400 | canvas | 2340x1080 | 208 | 1.44 | 1.44 | 1.47 | 1.51 | 32 |
| A | diag K400 | canvas | 2340x1080 | 210 | 1.43 | 1.45 | 1.48 | 1.55 | 30 |
| A | diag K400 | canvas | 2340x1080 | 212 | 1.43 | 1.44 | 1.47 | 1.58 | 28 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T081940Z (the device's own clock)
    host      20261225T121851Z (this machine's clock)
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
