# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.80 | 2.69 | 4.12 | 7.00 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.79 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.73 | 2.82 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.73 | 2.85 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.86 | 0 |
| A | scene typography | painter | 2340x1080 | 224 | 1.76 | 1.76 | 1.82 | 2.72 | 16 |
| A | scene typography | painter | 2340x1080 | 218 | 1.76 | 1.76 | 1.81 | 1.89 | 22 |
| A | scene typography | painter | 2340x1080 | 212 | 1.76 | 1.76 | 1.81 | 2.68 | 28 |
| A | scene typography | painter | 2340x1080 | 208 | 1.75 | 1.76 | 1.80 | 1.90 | 32 |
| A | scene typography | painter | 2340x1080 | 200 | 1.76 | 1.76 | 1.80 | 1.89 | 40 |
| A | scene typography | painter | 2340x1080 | 206 | 1.76 | 1.76 | 1.81 | 1.93 | 34 |
| A | scene layout | painter | 2340x1080 | 229 | 1.63 | 1.63 | 1.69 | 1.79 | 11 |
| A | scene layout | painter | 2340x1080 | 215 | 1.63 | 1.63 | 1.68 | 1.78 | 25 |
| A | scene layout | painter | 2340x1080 | 213 | 1.64 | 1.64 | 1.69 | 1.83 | 27 |
| A | scene layout | painter | 2340x1080 | 222 | 1.58 | 1.62 | 1.67 | 1.76 | 18 |
| A | scene layout | painter | 2340x1080 | 224 | 1.58 | 1.62 | 1.68 | 1.80 | 16 |
| A | scene layout | painter | 2340x1080 | 223 | 1.64 | 1.64 | 1.69 | 1.78 | 17 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.03 | 1.03 | 1.10 | 1.68 | 14 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.04 | 1.04 | 1.10 | 1.17 | 16 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.04 | 1.04 | 1.10 | 1.20 | 18 |
| A | diag S1 | painter | 2340x1080 | 205 | 1.04 | 1.04 | 1.09 | 1.17 | 35 |
| A | diag S1 | painter | 2340x1080 | 215 | 1.04 | 1.04 | 1.11 | 1.23 | 25 |
| A | diag S1 | painter | 2340x1080 | 208 | 1.04 | 1.04 | 1.12 | 1.24 | 32 |
| A | diag RR1 | painter | 2340x1080 | 228 | 1.03 | 1.03 | 1.09 | 1.16 | 12 |
| A | diag RR1 | painter | 2340x1080 | 207 | 1.04 | 1.04 | 1.10 | 1.18 | 33 |
| A | diag RR1 | painter | 2340x1080 | 214 | 1.03 | 1.04 | 1.10 | 1.18 | 26 |
| A | diag RR1 | painter | 2340x1080 | 212 | 1.04 | 1.04 | 1.08 | 1.19 | 28 |
| A | diag RR1 | painter | 2340x1080 | 211 | 1.04 | 1.04 | 1.09 | 1.18 | 29 |
| A | diag RR1 | painter | 2340x1080 | 216 | 1.04 | 1.04 | 1.10 | 1.19 | 24 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.22 | 1.22 | 1.28 | 1.37 | 16 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.23 | 1.23 | 1.30 | 1.40 | 21 |
| A | diag G1 | painter | 2340x1080 | 213 | 1.23 | 1.23 | 1.30 | 1.36 | 27 |
| A | diag G1 | painter | 2340x1080 | 226 | 1.23 | 1.23 | 1.28 | 1.38 | 14 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.23 | 1.23 | 1.30 | 1.38 | 18 |
| A | diag G1 | painter | 2340x1080 | 212 | 1.23 | 1.23 | 1.28 | 1.37 | 28 |
| A | diag A6 | painter | 2340x1080 | 212 | 2.96 | 2.99 | 3.03 | 3.11 | 28 |
| A | diag A6 | painter | 2340x1080 | 192 | 2.99 | 2.99 | 3.04 | 3.12 | 48 |
| A | diag A6 | painter | 2340x1080 | 197 | 2.99 | 2.99 | 3.05 | 3.13 | 43 |
| A | diag A6 | painter | 2340x1080 | 194 | 2.99 | 2.99 | 3.04 | 3.14 | 46 |
| A | diag A6 | painter | 2340x1080 | 188 | 2.99 | 2.99 | 3.04 | 3.31 | 52 |
| A | diag A6 | painter | 2340x1080 | 191 | 2.99 | 2.99 | 3.04 | 3.11 | 49 |
| A | diag K400 | painter | 2340x1080 | 217 | 4.03 | 4.07 | 4.11 | 4.17 | 23 |
| A | diag K400 | painter | 2340x1080 | 207 | 4.03 | 4.05 | 4.10 | 4.14 | 33 |
| A | diag K400 | painter | 2340x1080 | 213 | 4.04 | 4.06 | 4.10 | 4.26 | 27 |
| A | diag K400 | painter | 2340x1080 | 205 | 4.03 | 4.07 | 4.09 | 4.25 | 35 |
| A | diag K400 | painter | 2340x1080 | 218 | 4.03 | 4.06 | 4.10 | 4.19 | 22 |
| A | diag K400 | painter | 2340x1080 | 209 | 4.04 | 4.06 | 4.10 | 4.24 | 31 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T095219Z (the device's own clock)
    host      20261225T135130Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 1000000 -draw-every-frame

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
