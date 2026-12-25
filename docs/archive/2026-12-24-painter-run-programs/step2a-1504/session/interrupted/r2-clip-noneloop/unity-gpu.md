# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 3.23 | 3.19 | 3.27 | 7.43 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.28 | 3.35 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.27 | 3.35 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.30 | 3.42 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.31 | 3.34 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.25 | 3.34 | 0 |
| A | scene typography | painter | 2340x1080 | 226 | 2.09 | 2.07 | 2.19 | 3.27 | 14 |
| A | scene typography | painter | 2340x1080 | 219 | 2.09 | 2.09 | 2.17 | 2.27 | 21 |
| A | scene typography | painter | 2340x1080 | 211 | 2.08 | 2.08 | 2.13 | 2.23 | 29 |
| A | scene typography | painter | 2340x1080 | 218 | 2.08 | 2.08 | 2.12 | 2.22 | 22 |
| A | scene typography | painter | 2340x1080 | 206 | 2.09 | 2.09 | 2.16 | 2.32 | 34 |
| A | scene typography | painter | 2340x1080 | 218 | 2.10 | 2.10 | 2.20 | 2.26 | 22 |
| A | scene layout | painter | 2340x1080 | 227 | 1.89 | 1.89 | 2.02 | 2.12 | 13 |
| A | scene layout | painter | 2340x1080 | 222 | 1.91 | 1.91 | 2.03 | 2.17 | 18 |
| A | scene layout | painter | 2340x1080 | 221 | 1.91 | 1.90 | 2.00 | 2.06 | 19 |
| A | scene layout | painter | 2340x1080 | 219 | 1.91 | 1.90 | 1.99 | 2.06 | 21 |
| A | scene layout | painter | 2340x1080 | 231 | 1.90 | 1.90 | 2.00 | 2.15 | 9 |
| A | scene layout | painter | 2340x1080 | 223 | 1.90 | 1.90 | 2.00 | 2.05 | 17 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.08 | 1.03 | 1.21 | 1.82 | 8 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.16 | 1.16 | 1.24 | 1.30 | 13 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.15 | 1.15 | 1.20 | 1.30 | 11 |
| A | diag S1 | painter | 2340x1080 | 231 | 1.15 | 1.16 | 1.19 | 1.29 | 9 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.15 | 1.15 | 1.19 | 1.26 | 16 |
| A | diag S1 | painter | 2340x1080 | 215 | 1.15 | 1.15 | 1.19 | 1.24 | 25 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.13 | 1.13 | 1.19 | 1.33 | 11 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.15 | 1.15 | 1.19 | 1.26 | 13 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.15 | 1.15 | 1.20 | 1.26 | 16 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.15 | 1.16 | 1.20 | 1.29 | 13 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.14 | 1.15 | 1.20 | 1.33 | 17 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.15 | 1.15 | 1.20 | 1.25 | 20 |
| A | diag G1 | painter | 2340x1080 | 233 | 1.41 | 1.41 | 1.47 | 1.55 | 7 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.43 | 1.43 | 1.48 | 1.55 | 13 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.43 | 1.43 | 1.47 | 1.51 | 17 |
| A | diag G1 | painter | 2340x1080 | 221 | 1.43 | 1.43 | 1.47 | 1.54 | 19 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.43 | 1.43 | 1.47 | 1.58 | 20 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.43 | 1.43 | 1.46 | 1.52 | 21 |
| A | diag A6 | painter | 2340x1080 | 228 | 3.55 | 3.58 | 3.62 | 3.69 | 12 |
| A | diag A6 | painter | 2340x1080 | 207 | 3.60 | 3.60 | 3.64 | 3.72 | 33 |
| A | diag A6 | painter | 2340x1080 | 215 | 3.59 | 3.60 | 3.63 | 3.73 | 25 |
| A | diag A6 | painter | 2340x1080 | 210 | 3.60 | 3.60 | 3.63 | 3.67 | 30 |
| A | diag A6 | painter | 2340x1080 | 212 | 3.60 | 3.60 | 3.64 | 3.69 | 28 |
| A | diag A6 | painter | 2340x1080 | 205 | 3.60 | 3.60 | 3.64 | 3.74 | 35 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.77 | 0.83 | 3.50 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.78 | 0.84 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.82 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.93 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T084248Z (the device's own clock)
    host      20261225T124159Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -clip-state none-as-loop

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
