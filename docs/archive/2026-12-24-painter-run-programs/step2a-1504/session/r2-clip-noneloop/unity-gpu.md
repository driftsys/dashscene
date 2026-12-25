# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 3.24 | 3.20 | 3.32 | 7.85 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.19 | 3.20 | 3.23 | 3.36 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.24 | 3.35 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.20 | 3.20 | 3.24 | 3.36 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.19 | 3.20 | 3.24 | 3.32 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 3.19 | 3.20 | 3.23 | 3.34 | 0 |
| A | scene typography | painter | 2340x1080 | 223 | 2.09 | 2.08 | 2.13 | 3.19 | 17 |
| A | scene typography | painter | 2340x1080 | 212 | 2.08 | 2.09 | 2.13 | 2.23 | 28 |
| A | scene typography | painter | 2340x1080 | 215 | 2.08 | 2.09 | 2.13 | 2.22 | 25 |
| A | scene typography | painter | 2340x1080 | 206 | 2.08 | 2.08 | 2.13 | 2.19 | 34 |
| A | scene typography | painter | 2340x1080 | 220 | 2.09 | 2.09 | 2.14 | 2.23 | 20 |
| A | scene typography | painter | 2340x1080 | 215 | 2.09 | 2.09 | 2.13 | 2.22 | 25 |
| A | scene layout | painter | 2340x1080 | 231 | 1.88 | 1.88 | 1.93 | 1.99 | 9 |
| A | scene layout | painter | 2340x1080 | 222 | 1.90 | 1.90 | 1.94 | 2.00 | 18 |
| A | scene layout | painter | 2340x1080 | 226 | 1.90 | 1.90 | 1.94 | 2.02 | 14 |
| A | scene layout | painter | 2340x1080 | 221 | 1.90 | 1.90 | 1.95 | 2.06 | 19 |
| A | scene layout | painter | 2340x1080 | 227 | 1.90 | 1.90 | 1.94 | 2.01 | 13 |
| A | scene layout | painter | 2340x1080 | 235 | 1.81 | 1.78 | 1.92 | 1.96 | 5 |
| A | diag S1 | painter | 2340x1080 | 233 | 1.14 | 1.14 | 1.19 | 1.98 | 7 |
| A | diag S1 | painter | 2340x1080 | 212 | 1.15 | 1.16 | 1.20 | 1.34 | 28 |
| A | diag S1 | painter | 2340x1080 | 219 | 1.15 | 1.15 | 1.21 | 1.28 | 21 |
| A | diag S1 | painter | 2340x1080 | 230 | 1.15 | 1.16 | 1.20 | 1.33 | 10 |
| A | diag S1 | painter | 2340x1080 | 229 | 1.15 | 1.16 | 1.21 | 1.40 | 11 |
| A | diag S1 | painter | 2340x1080 | 225 | 1.15 | 1.16 | 1.20 | 1.26 | 15 |
| A | diag RR1 | painter | 2340x1080 | 231 | 1.13 | 1.14 | 1.19 | 1.28 | 9 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.16 | 1.16 | 1.20 | 1.30 | 15 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.16 | 1.16 | 1.20 | 1.25 | 11 |
| A | diag RR1 | painter | 2340x1080 | 221 | 1.15 | 1.15 | 1.20 | 1.28 | 19 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.15 | 1.16 | 1.21 | 1.27 | 10 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.16 | 1.16 | 1.20 | 1.35 | 16 |
| A | diag G1 | painter | 2340x1080 | 230 | 1.41 | 1.41 | 1.47 | 1.55 | 10 |
| A | diag G1 | painter | 2340x1080 | 231 | 1.43 | 1.43 | 1.49 | 1.64 | 9 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.43 | 1.43 | 1.48 | 1.56 | 11 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.43 | 1.43 | 1.47 | 1.55 | 16 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.43 | 1.43 | 1.48 | 1.63 | 16 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.43 | 1.43 | 1.47 | 1.57 | 14 |
| A | diag A6 | painter | 2340x1080 | 215 | 3.56 | 3.59 | 3.64 | 3.72 | 25 |
| A | diag A6 | painter | 2340x1080 | 204 | 3.60 | 3.61 | 3.64 | 3.69 | 36 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.60 | 3.61 | 3.64 | 3.85 | 42 |
| A | diag A6 | painter | 2340x1080 | 195 | 3.60 | 3.61 | 3.64 | 3.70 | 45 |
| A | diag A6 | painter | 2340x1080 | 206 | 3.61 | 3.61 | 3.65 | 3.70 | 34 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.60 | 3.61 | 3.64 | 3.73 | 42 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.77 | 0.82 | 3.51 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.89 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.92 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.84 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.88 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T092252Z (the device's own clock)
    host      20261225T132203Z (this machine's clock)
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
