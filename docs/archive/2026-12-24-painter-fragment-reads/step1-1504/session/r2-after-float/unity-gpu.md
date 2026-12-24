# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 6.99 | 6.92 | 8.31 | 14.58 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.92 | 6.93 | 6.96 | 7.05 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.93 | 6.94 | 6.97 | 7.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.94 | 6.94 | 6.97 | 9.06 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.93 | 6.94 | 6.97 | 7.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 6.92 | 6.92 | 6.98 | 7.09 | 0 |
| A | scene typography | painter | 2340x1080 | 239 | 3.04 | 3.00 | 3.04 | 6.97 | 1 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.00 | 3.04 | 3.10 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.05 | 3.12 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.01 | 3.01 | 3.05 | 3.19 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.04 | 3.09 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 3.00 | 3.01 | 3.04 | 3.14 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.71 | 3.73 | 3.77 | 3.82 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.84 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.74 | 3.75 | 3.77 | 3.82 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.74 | 3.74 | 3.78 | 3.90 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.73 | 3.77 | 3.85 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 3.73 | 3.74 | 3.77 | 3.87 | 0 |
| A | diag S1 | painter | 2340x1080 | 233 | 1.46 | 1.43 | 1.48 | 3.66 | 7 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.45 | 1.45 | 1.50 | 1.53 | 13 |
| A | diag S1 | painter | 2340x1080 | 236 | 1.45 | 1.46 | 1.50 | 1.56 | 4 |
| A | diag S1 | painter | 2340x1080 | 230 | 1.45 | 1.45 | 1.49 | 1.59 | 10 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.45 | 1.46 | 1.50 | 1.56 | 8 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.46 | 1.46 | 1.50 | 1.61 | 13 |
| A | diag RR1 | painter | 2340x1080 | 238 | 1.87 | 1.87 | 1.94 | 2.01 | 2 |
| A | diag RR1 | painter | 2340x1080 | 236 | 1.96 | 1.97 | 2.01 | 2.09 | 4 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.97 | 1.97 | 2.00 | 2.08 | 14 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.97 | 1.97 | 2.01 | 2.12 | 17 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.97 | 1.97 | 2.01 | 2.08 | 10 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.97 | 1.97 | 2.01 | 2.09 | 15 |
| A | diag G1 | painter | 2340x1080 | 230 | 2.62 | 2.62 | 2.68 | 2.73 | 10 |
| A | diag G1 | painter | 2340x1080 | 211 | 2.64 | 2.65 | 2.68 | 2.74 | 29 |
| A | diag G1 | painter | 2340x1080 | 221 | 2.64 | 2.65 | 2.68 | 2.79 | 19 |
| A | diag G1 | painter | 2340x1080 | 223 | 2.64 | 2.65 | 2.68 | 2.78 | 17 |
| A | diag G1 | painter | 2340x1080 | 218 | 2.64 | 2.64 | 2.69 | 2.77 | 22 |
| A | diag G1 | painter | 2340x1080 | 221 | 2.64 | 2.64 | 2.69 | 2.72 | 19 |
| A | diag A6 | painter | 2340x1080 | 225 | 5.53 | 5.57 | 5.63 | 5.84 | 15 |
| A | diag A6 | painter | 2340x1080 | 204 | 5.59 | 5.60 | 5.63 | 5.66 | 36 |
| A | diag A6 | painter | 2340x1080 | 219 | 5.60 | 5.60 | 5.64 | 5.72 | 21 |
| A | diag A6 | painter | 2340x1080 | 211 | 5.59 | 5.60 | 5.63 | 5.70 | 29 |
| A | diag A6 | painter | 2340x1080 | 209 | 5.59 | 5.59 | 5.63 | 5.67 | 31 |
| A | diag A6 | painter | 2340x1080 | 208 | 5.60 | 5.60 | 5.64 | 5.77 | 32 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T092812Z (the device's own clock)
    host      20261224T132657Z (this machine's clock)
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
