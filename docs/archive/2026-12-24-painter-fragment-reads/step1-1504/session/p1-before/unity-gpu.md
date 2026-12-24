# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.20 | 10.89 | 14.01 | 27.61 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.95 | 10.89 | 11.02 | 12.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.96 | 10.89 | 11.06 | 12.91 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.97 | 10.89 | 11.08 | 12.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.91 | 10.88 | 11.02 | 12.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.94 | 10.88 | 11.03 | 12.86 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.42 | 7.52 | 7.60 | 12.62 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.59 | 7.63 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.53 | 7.59 | 7.74 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.53 | 7.59 | 7.70 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.53 | 7.59 | 7.67 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.60 | 7.67 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 6.85 | 6.84 | 6.91 | 7.54 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.88 | 6.92 | 7.04 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.87 | 6.93 | 7.04 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.86 | 6.92 | 6.99 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.87 | 6.93 | 7.05 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.86 | 6.92 | 7.00 | 0 |
| A | diag S1 | painter | 2340x1080 | 225 | 3.15 | 3.10 | 3.14 | 6.78 | 15 |
| A | diag S1 | painter | 2340x1080 | 205 | 3.11 | 3.11 | 3.14 | 3.17 | 35 |
| A | diag S1 | painter | 2340x1080 | 212 | 3.11 | 3.11 | 3.15 | 3.19 | 28 |
| A | diag S1 | painter | 2340x1080 | 212 | 3.11 | 3.12 | 3.15 | 3.25 | 28 |
| A | diag S1 | painter | 2340x1080 | 215 | 3.11 | 3.11 | 3.14 | 3.27 | 25 |
| A | diag S1 | painter | 2340x1080 | 213 | 3.11 | 3.12 | 3.15 | 3.25 | 27 |
| A | diag RR1 | painter | 2340x1080 | 224 | 3.22 | 3.22 | 3.27 | 3.38 | 16 |
| A | diag RR1 | painter | 2340x1080 | 207 | 3.23 | 3.24 | 3.28 | 3.36 | 33 |
| A | diag RR1 | painter | 2340x1080 | 202 | 3.23 | 3.24 | 3.28 | 3.36 | 38 |
| A | diag RR1 | painter | 2340x1080 | 216 | 3.23 | 3.23 | 3.27 | 3.41 | 24 |
| A | diag RR1 | painter | 2340x1080 | 212 | 3.23 | 3.24 | 3.27 | 3.36 | 28 |
| A | diag RR1 | painter | 2340x1080 | 216 | 3.24 | 3.24 | 3.28 | 3.41 | 24 |
| A | diag G1 | painter | 2340x1080 | 217 | 4.58 | 4.59 | 4.65 | 4.69 | 23 |
| A | diag G1 | painter | 2340x1080 | 219 | 4.62 | 4.62 | 4.66 | 4.75 | 21 |
| A | diag G1 | painter | 2340x1080 | 204 | 4.62 | 4.62 | 4.67 | 4.69 | 36 |
| A | diag G1 | painter | 2340x1080 | 213 | 4.62 | 4.62 | 4.66 | 4.72 | 27 |
| A | diag G1 | painter | 2340x1080 | 195 | 4.62 | 4.62 | 4.66 | 4.75 | 45 |
| A | diag G1 | painter | 2340x1080 | 212 | 4.62 | 4.62 | 4.65 | 4.77 | 28 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.28 | 14.14 | 14.23 | 17.92 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.70 | 14.15 | 14.22 | 14.25 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.73 | 14.15 | 14.20 | 14.25 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.75 | 14.15 | 14.19 | 14.26 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.71 | 14.15 | 14.22 | 14.27 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.77 | 14.15 | 14.22 | 14.32 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T093736Z (the device's own clock)
    host      20261224T133622Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm before -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
