# Unity GPU time — Pixel 5, 85c93064, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.44 | 11.09 | 14.04 | 27.31 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.14 | 11.09 | 11.11 | 12.95 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.16 | 11.09 | 11.11 | 12.93 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.18 | 11.09 | 11.12 | 12.93 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.16 | 11.09 | 11.11 | 12.94 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.18 | 11.09 | 11.35 | 12.95 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.61 | 7.71 | 7.76 | 12.88 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.76 | 7.80 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.77 | 7.84 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.77 | 7.84 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.72 | 7.76 | 7.81 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.72 | 7.73 | 7.76 | 7.80 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.18 | 7.18 | 7.24 | 7.65 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.23 | 7.31 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.23 | 7.27 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.21 | 7.20 | 7.24 | 9.42 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.19 | 7.20 | 7.23 | 7.30 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 7.20 | 7.20 | 7.24 | 7.27 | 0 |
| A | diag S1 | painter | 2340x1080 | 216 | 3.14 | 3.09 | 3.12 | 7.09 | 24 |
| A | diag S1 | painter | 2340x1080 | 218 | 3.10 | 3.10 | 3.13 | 3.21 | 22 |
| A | diag S1 | painter | 2340x1080 | 195 | 3.10 | 3.11 | 3.14 | 3.18 | 45 |
| A | diag S1 | painter | 2340x1080 | 215 | 3.10 | 3.10 | 3.14 | 3.18 | 25 |
| A | diag S1 | painter | 2340x1080 | 211 | 3.10 | 3.10 | 3.13 | 3.21 | 29 |
| A | diag S1 | painter | 2340x1080 | 206 | 3.09 | 3.10 | 3.13 | 3.22 | 34 |
| A | diag RR1 | painter | 2340x1080 | 226 | 3.10 | 3.09 | 3.14 | 3.20 | 14 |
| A | diag RR1 | painter | 2340x1080 | 209 | 3.11 | 3.11 | 3.14 | 3.26 | 31 |
| A | diag RR1 | painter | 2340x1080 | 203 | 3.10 | 3.11 | 3.14 | 3.22 | 37 |
| A | diag RR1 | painter | 2340x1080 | 222 | 3.09 | 3.11 | 3.15 | 3.20 | 18 |
| A | diag RR1 | painter | 2340x1080 | 229 | 3.03 | 3.01 | 3.12 | 3.20 | 11 |
| A | diag RR1 | painter | 2340x1080 | 204 | 3.10 | 3.11 | 3.14 | 3.22 | 36 |
| A | diag G1 | painter | 2340x1080 | 217 | 4.35 | 4.37 | 4.43 | 4.46 | 23 |
| A | diag G1 | painter | 2340x1080 | 220 | 4.39 | 4.39 | 4.43 | 4.50 | 20 |
| A | diag G1 | painter | 2340x1080 | 211 | 4.39 | 4.39 | 4.43 | 4.49 | 29 |
| A | diag G1 | painter | 2340x1080 | 202 | 4.39 | 4.40 | 4.44 | 4.48 | 38 |
| A | diag G1 | painter | 2340x1080 | 213 | 4.38 | 4.39 | 4.43 | 4.62 | 27 |
| A | diag G1 | painter | 2340x1080 | 216 | 4.39 | 4.39 | 4.43 | 4.48 | 24 |
| A | diag A6 | painter | 2340x1080 | 239 | 13.10 | 12.33 | 14.14 | 17.75 | 1 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.54 | 14.06 | 14.11 | 14.16 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.46 | 14.06 | 14.11 | 14.17 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.54 | 14.06 | 14.10 | 14.17 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.46 | 14.06 | 14.13 | 14.17 | 0 |
| A | diag A6 | painter | 2340x1080 | 240 | 13.55 | 14.06 | 14.13 | 14.25 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240102T090916Z (the device's own clock)
    host      20261224T130803Z (this machine's clock)
    commit    85c93064
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -arm float -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
