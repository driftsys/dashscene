# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.79 | 2.69 | 4.11 | 6.99 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.86 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.74 | 2.79 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.69 | 2.73 | 2.83 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.69 | 2.70 | 2.75 | 2.80 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.70 | 2.70 | 2.75 | 2.86 | 0 |
| A | scene typography | painter | 2340x1080 | 225 | 1.75 | 1.75 | 1.81 | 2.62 | 15 |
| A | scene typography | painter | 2340x1080 | 210 | 1.76 | 1.76 | 1.80 | 1.88 | 30 |
| A | scene typography | painter | 2340x1080 | 204 | 1.75 | 1.76 | 1.80 | 1.91 | 36 |
| A | scene typography | painter | 2340x1080 | 200 | 1.75 | 1.76 | 1.79 | 1.90 | 40 |
| A | scene typography | painter | 2340x1080 | 208 | 1.76 | 1.76 | 1.81 | 1.89 | 32 |
| A | scene typography | painter | 2340x1080 | 205 | 1.76 | 1.76 | 1.81 | 1.92 | 35 |
| A | scene layout | painter | 2340x1080 | 225 | 1.63 | 1.63 | 1.68 | 1.77 | 15 |
| A | scene layout | painter | 2340x1080 | 210 | 1.64 | 1.64 | 1.69 | 1.80 | 30 |
| A | scene layout | painter | 2340x1080 | 209 | 1.64 | 1.64 | 1.69 | 1.76 | 31 |
| A | scene layout | painter | 2340x1080 | 225 | 1.64 | 1.64 | 1.69 | 1.82 | 15 |
| A | scene layout | painter | 2340x1080 | 212 | 1.64 | 1.64 | 1.70 | 1.80 | 28 |
| A | scene layout | painter | 2340x1080 | 213 | 1.63 | 1.64 | 1.68 | 1.74 | 27 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.03 | 1.02 | 1.09 | 1.59 | 18 |
| A | diag S1 | painter | 2340x1080 | 209 | 1.04 | 1.04 | 1.10 | 1.18 | 31 |
| A | diag S1 | painter | 2340x1080 | 211 | 1.04 | 1.04 | 1.10 | 1.24 | 29 |
| A | diag S1 | painter | 2340x1080 | 203 | 1.04 | 1.04 | 1.09 | 1.18 | 37 |
| A | diag S1 | painter | 2340x1080 | 218 | 1.05 | 1.04 | 1.11 | 1.20 | 22 |
| A | diag S1 | painter | 2340x1080 | 223 | 1.05 | 1.04 | 1.11 | 1.19 | 17 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.03 | 1.03 | 1.07 | 1.21 | 14 |
| A | diag RR1 | painter | 2340x1080 | 211 | 1.04 | 1.04 | 1.10 | 1.17 | 29 |
| A | diag RR1 | painter | 2340x1080 | 209 | 1.05 | 1.04 | 1.10 | 1.18 | 31 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.04 | 1.04 | 1.09 | 1.18 | 20 |
| A | diag RR1 | painter | 2340x1080 | 216 | 1.05 | 1.04 | 1.11 | 1.17 | 24 |
| A | diag RR1 | painter | 2340x1080 | 211 | 1.04 | 1.04 | 1.10 | 1.21 | 29 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.13 | 1.10 | 1.27 | 1.31 | 11 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.23 | 1.23 | 1.29 | 1.39 | 21 |
| A | diag G1 | painter | 2340x1080 | 207 | 1.23 | 1.23 | 1.29 | 1.32 | 33 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.23 | 1.23 | 1.29 | 1.39 | 20 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.23 | 1.23 | 1.30 | 1.38 | 20 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.24 | 1.23 | 1.29 | 1.39 | 20 |
| A | diag A6 | painter | 2340x1080 | 213 | 2.96 | 2.99 | 3.03 | 3.11 | 27 |
| A | diag A6 | painter | 2340x1080 | 204 | 2.99 | 2.99 | 3.03 | 3.13 | 36 |
| A | diag A6 | painter | 2340x1080 | 194 | 2.99 | 2.99 | 3.04 | 3.09 | 46 |
| A | diag A6 | painter | 2340x1080 | 195 | 2.99 | 2.99 | 3.04 | 3.13 | 45 |
| A | diag A6 | painter | 2340x1080 | 190 | 2.99 | 2.99 | 3.04 | 3.53 | 50 |
| A | diag A6 | painter | 2340x1080 | 206 | 2.99 | 2.99 | 3.05 | 3.13 | 34 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.78 | 0.75 | 0.80 | 2.97 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.82 | 1.04 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.75 | 0.81 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.80 | 0.88 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.76 | 0.76 | 0.81 | 0.95 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T094838Z (the device's own clock)
    host      20261225T134749Z (this machine's clock)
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
