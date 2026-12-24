# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.29 | 2.17 | 3.96 | 6.34 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.17 | 2.22 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.22 | 2.38 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.17 | 2.22 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.16 | 2.17 | 2.22 | 2.40 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.17 | 2.17 | 2.22 | 2.40 | 0 |
| A | scene typography | canvas | 2340x1080 | 222 | 1.64 | 1.65 | 1.72 | 2.08 | 18 |
| A | scene typography | canvas | 2340x1080 | 201 | 1.66 | 1.67 | 1.72 | 1.85 | 39 |
| A | scene typography | canvas | 2340x1080 | 196 | 1.67 | 1.68 | 1.73 | 1.82 | 44 |
| A | scene typography | canvas | 2340x1080 | 194 | 1.66 | 1.68 | 1.71 | 1.80 | 46 |
| A | scene typography | canvas | 2340x1080 | 192 | 1.66 | 1.67 | 1.74 | 1.85 | 48 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.67 | 1.67 | 1.73 | 1.80 | 52 |
| A | scene layout | canvas | 2340x1080 | 209 | 2.27 | 2.16 | 2.22 | 26.22 | 31 |
| A | scene layout | canvas | 2340x1080 | 196 | 2.18 | 2.19 | 2.23 | 2.30 | 44 |
| A | scene layout | canvas | 2340x1080 | 198 | 2.18 | 2.18 | 2.23 | 2.29 | 42 |
| A | scene layout | canvas | 2340x1080 | 199 | 2.18 | 2.18 | 2.23 | 2.30 | 41 |
| A | scene layout | canvas | 2340x1080 | 213 | 2.18 | 2.18 | 2.23 | 2.32 | 27 |
| A | scene layout | canvas | 2340x1080 | 197 | 2.18 | 2.18 | 2.23 | 2.36 | 43 |
| A | diag S1 | canvas | 2340x1080 | 234 | 1.06 | 1.03 | 1.08 | 6.70 | 6 |
| A | diag S1 | canvas | 2340x1080 | 228 | 1.04 | 1.04 | 1.09 | 1.13 | 12 |
| A | diag S1 | canvas | 2340x1080 | 229 | 1.04 | 1.04 | 1.09 | 1.25 | 11 |
| A | diag S1 | canvas | 2340x1080 | 233 | 1.03 | 1.04 | 1.08 | 1.15 | 7 |
| A | diag S1 | canvas | 2340x1080 | 230 | 1.04 | 1.04 | 1.10 | 1.17 | 10 |
| A | diag S1 | canvas | 2340x1080 | 232 | 1.04 | 1.04 | 1.08 | 1.18 | 8 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.05 | 1.02 | 1.08 | 7.56 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 224 | 1.04 | 1.04 | 1.09 | 1.17 | 16 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.09 | 1.27 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 225 | 1.04 | 1.04 | 1.09 | 1.17 | 15 |
| A | diag RR1 | canvas | 2340x1080 | 234 | 1.04 | 1.04 | 1.08 | 1.18 | 6 |
| A | diag RR1 | canvas | 2340x1080 | 236 | 0.93 | 0.91 | 1.06 | 1.16 | 4 |
| A | diag G1 | canvas | 2340x1080 | 234 | 1.14 | 1.10 | 1.16 | 15.84 | 6 |
| A | diag G1 | canvas | 2340x1080 | 232 | 1.11 | 1.12 | 1.17 | 1.28 | 8 |
| A | diag G1 | canvas | 2340x1080 | 233 | 1.11 | 1.11 | 1.17 | 1.30 | 7 |
| A | diag G1 | canvas | 2340x1080 | 233 | 1.11 | 1.12 | 1.16 | 1.27 | 7 |
| A | diag G1 | canvas | 2340x1080 | 220 | 1.11 | 1.11 | 1.18 | 1.42 | 20 |
| A | diag G1 | canvas | 2340x1080 | 231 | 1.11 | 1.12 | 1.16 | 1.29 | 9 |
| A | diag A6 | canvas | 2340x1080 | 227 | 2.59 | 2.56 | 2.61 | 12.48 | 13 |
| A | diag A6 | canvas | 2340x1080 | 226 | 2.58 | 2.58 | 2.62 | 2.69 | 14 |
| A | diag A6 | canvas | 2340x1080 | 216 | 2.58 | 2.58 | 2.61 | 2.73 | 24 |
| A | diag A6 | canvas | 2340x1080 | 215 | 2.58 | 2.58 | 2.62 | 2.76 | 25 |
| A | diag A6 | canvas | 2340x1080 | 218 | 2.58 | 2.58 | 2.62 | 2.73 | 22 |
| A | diag A6 | canvas | 2340x1080 | 215 | 2.58 | 2.58 | 2.62 | 2.71 | 25 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T094353Z (the device's own clock)
    host      20261224T134239Z (this machine's clock)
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
