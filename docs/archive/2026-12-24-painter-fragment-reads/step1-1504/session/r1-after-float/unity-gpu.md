# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 7.00 | 6.92 | 8.30 | 16.04 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.94 | 6.94 | 7.04 | 7.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.94 | 6.94 | 7.04 | 7.10 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.94 | 6.94 | 7.04 | 7.13 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.93 | 6.94 | 7.01 | 7.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.94 | 6.94 | 7.02 | 7.07 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.07 | 3.01 | 3.11 | 6.96 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.02 | 3.02 | 3.12 | 3.17 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.10 | 3.17 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.02 | 3.01 | 3.12 | 3.16 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.11 | 3.14 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.00 | 3.06 | 3.15 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 3.72 | 3.73 | 3.76 | 3.84 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.83 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.73 | 3.77 | 3.82 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.85 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.83 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.81 | 0 |
| A | diag S1 | painter | 2340x1080 | 234 | 1.47 | 1.44 | 1.49 | 3.74 | 6 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.45 | 1.45 | 1.51 | 1.57 | 9 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.46 | 1.46 | 1.50 | 1.60 | 11 |
| A | diag S1 | painter | 2340x1080 | 237 | 1.36 | 1.35 | 1.48 | 1.54 | 3 |
| A | diag S1 | painter | 2340x1080 | 230 | 1.46 | 1.46 | 1.49 | 1.54 | 10 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.46 | 1.46 | 1.49 | 1.57 | 11 |
| A | diag RR1 | painter | 2340x1080 | 236 | 1.96 | 1.96 | 2.05 | 2.13 | 4 |
| A | diag RR1 | painter | 2340x1080 | 235 | 1.99 | 1.98 | 2.10 | 2.13 | 5 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.99 | 1.99 | 2.10 | 2.16 | 11 |
| A | diag RR1 | painter | 2340x1080 | 233 | 1.99 | 1.98 | 2.10 | 2.14 | 7 |
| A | diag RR1 | painter | 2340x1080 | 236 | 1.98 | 1.98 | 2.07 | 2.15 | 4 |
| A | diag RR1 | painter | 2340x1080 | 228 | 1.99 | 1.98 | 2.10 | 2.15 | 12 |
| A | diag G1 | painter | 2340x1080 | 235 | 2.63 | 2.64 | 2.71 | 2.81 | 5 |
| A | diag G1 | painter | 2340x1080 | 230 | 2.66 | 2.66 | 2.76 | 2.81 | 10 |
| A | diag G1 | painter | 2340x1080 | 228 | 2.66 | 2.65 | 2.75 | 2.82 | 12 |
| A | diag G1 | painter | 2340x1080 | 234 | 2.66 | 2.66 | 2.77 | 2.81 | 6 |
| A | diag G1 | painter | 2340x1080 | 225 | 2.65 | 2.65 | 2.74 | 2.81 | 15 |
| A | diag G1 | painter | 2340x1080 | 223 | 2.65 | 2.64 | 2.73 | 2.79 | 17 |
| A | diag A6 | painter | 2340x1080 | 228 | 5.53 | 5.57 | 5.62 | 5.66 | 12 |
| A | diag A6 | painter | 2340x1080 | 202 | 5.61 | 5.60 | 5.70 | 5.74 | 38 |
| A | diag A6 | painter | 2340x1080 | 231 | 5.60 | 5.60 | 5.71 | 5.83 | 9 |
| A | diag A6 | painter | 2340x1080 | 220 | 5.60 | 5.60 | 5.68 | 5.78 | 20 |
| A | diag A6 | painter | 2340x1080 | 205 | 5.60 | 5.60 | 5.70 | 5.75 | 35 |
| A | diag A6 | painter | 2340x1080 | 218 | 5.60 | 5.60 | 5.70 | 5.76 | 22 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T091225Z (the device's own clock)
    host      20261224T131113Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm after-float -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
