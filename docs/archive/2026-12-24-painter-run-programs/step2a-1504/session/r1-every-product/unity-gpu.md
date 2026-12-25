# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 203 | 2.81 | 2.70 | 4.12 | 7.01 | 37 |
| A | scene surfaces | painter | 2340x1080 | 197 | 2.70 | 2.71 | 2.75 | 2.82 | 43 |
| A | scene surfaces | painter | 2340x1080 | 200 | 2.71 | 2.71 | 2.75 | 3.46 | 40 |
| A | scene surfaces | painter | 2340x1080 | 200 | 2.70 | 2.71 | 2.74 | 2.86 | 40 |
| A | scene surfaces | painter | 2340x1080 | 191 | 2.70 | 2.71 | 2.74 | 2.82 | 49 |
| A | scene surfaces | painter | 2340x1080 | 193 | 2.71 | 2.71 | 2.77 | 2.97 | 47 |
| A | scene typography | painter | 2340x1080 | 238 | 1.66 | 1.60 | 1.76 | 3.93 | 2 |
| A | scene typography | painter | 2340x1080 | 214 | 1.73 | 1.76 | 1.80 | 1.88 | 26 |
| A | scene typography | painter | 2340x1080 | 202 | 1.76 | 1.76 | 1.80 | 1.87 | 38 |
| A | scene typography | painter | 2340x1080 | 216 | 1.76 | 1.76 | 1.80 | 1.89 | 24 |
| A | scene typography | painter | 2340x1080 | 216 | 1.75 | 1.76 | 1.80 | 1.88 | 24 |
| A | scene typography | painter | 2340x1080 | 210 | 1.76 | 1.76 | 1.82 | 2.62 | 30 |
| A | scene layout | painter | 2340x1080 | 230 | 1.62 | 1.63 | 1.67 | 1.72 | 10 |
| A | scene layout | painter | 2340x1080 | 213 | 1.64 | 1.64 | 1.70 | 1.75 | 27 |
| A | scene layout | painter | 2340x1080 | 222 | 1.64 | 1.64 | 1.69 | 1.78 | 18 |
| A | scene layout | painter | 2340x1080 | 226 | 1.64 | 1.64 | 1.70 | 1.80 | 14 |
| A | scene layout | painter | 2340x1080 | 214 | 1.64 | 1.64 | 1.70 | 1.74 | 26 |
| A | scene layout | painter | 2340x1080 | 223 | 1.64 | 1.64 | 1.69 | 1.76 | 17 |
| A | diag S1 | painter | 2340x1080 | 214 | 1.03 | 1.03 | 1.11 | 1.52 | 26 |
| A | diag S1 | painter | 2340x1080 | 213 | 1.04 | 1.04 | 1.10 | 1.20 | 27 |
| A | diag S1 | painter | 2340x1080 | 219 | 1.05 | 1.04 | 1.11 | 1.18 | 21 |
| A | diag S1 | painter | 2340x1080 | 208 | 1.04 | 1.04 | 1.10 | 1.21 | 32 |
| A | diag S1 | painter | 2340x1080 | 210 | 1.04 | 1.04 | 1.10 | 1.20 | 30 |
| A | diag S1 | painter | 2340x1080 | 205 | 1.04 | 1.04 | 1.11 | 1.20 | 35 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.03 | 1.03 | 1.08 | 1.15 | 13 |
| A | diag RR1 | painter | 2340x1080 | 213 | 1.04 | 1.04 | 1.10 | 1.25 | 27 |
| A | diag RR1 | painter | 2340x1080 | 211 | 1.04 | 1.04 | 1.10 | 1.17 | 29 |
| A | diag RR1 | painter | 2340x1080 | 219 | 1.04 | 1.04 | 1.10 | 1.34 | 21 |
| A | diag RR1 | painter | 2340x1080 | 214 | 1.05 | 1.04 | 1.10 | 1.23 | 26 |
| A | diag RR1 | painter | 2340x1080 | 210 | 1.04 | 1.04 | 1.09 | 1.18 | 30 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.22 | 1.22 | 1.27 | 2.22 | 13 |
| A | diag G1 | painter | 2340x1080 | 221 | 1.24 | 1.23 | 1.30 | 1.40 | 19 |
| A | diag G1 | painter | 2340x1080 | 217 | 1.23 | 1.23 | 1.28 | 1.37 | 23 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.24 | 1.23 | 1.29 | 1.43 | 18 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.23 | 1.23 | 1.28 | 1.37 | 16 |
| A | diag G1 | painter | 2340x1080 | 223 | 1.23 | 1.23 | 1.30 | 1.46 | 17 |
| A | diag A6 | painter | 2340x1080 | 212 | 2.96 | 2.98 | 3.03 | 3.10 | 28 |
| A | diag A6 | painter | 2340x1080 | 195 | 2.99 | 2.99 | 3.03 | 3.14 | 45 |
| A | diag A6 | painter | 2340x1080 | 197 | 2.99 | 2.99 | 3.03 | 3.11 | 43 |
| A | diag A6 | painter | 2340x1080 | 198 | 2.99 | 2.99 | 3.03 | 3.12 | 42 |
| A | diag A6 | painter | 2340x1080 | 199 | 2.99 | 2.99 | 3.04 | 3.08 | 41 |
| A | diag A6 | painter | 2340x1080 | 190 | 2.99 | 2.99 | 3.05 | 3.31 | 50 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.76 | 0.82 | 2.99 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 1.09 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.70 | 0.66 | 0.80 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.73 | 0.75 | 0.80 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.89 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T094457Z (the device's own clock)
    host      20261225T134408Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -draw-every-frame

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
