# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.70 | 2.64 | 2.76 | 6.98 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.75 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.66 | 2.66 | 2.70 | 2.74 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.66 | 2.66 | 2.70 | 2.79 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.79 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.65 | 2.66 | 2.70 | 2.76 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.75 | 1.74 | 1.77 | 2.68 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.73 | 1.74 | 1.78 | 1.83 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.74 | 1.78 | 1.85 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.73 | 1.74 | 1.77 | 1.84 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.74 | 1.74 | 1.78 | 1.90 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.73 | 1.74 | 1.78 | 2.25 | 0 |
| A | scene layout | painter | 2340x1080 | 226 | 1.63 | 1.63 | 1.68 | 1.72 | 14 |
| A | scene layout | painter | 2340x1080 | 224 | 1.64 | 1.64 | 1.69 | 1.76 | 16 |
| A | scene layout | painter | 2340x1080 | 226 | 1.64 | 1.64 | 1.69 | 1.80 | 14 |
| A | scene layout | painter | 2340x1080 | 229 | 1.64 | 1.64 | 1.69 | 1.74 | 11 |
| A | scene layout | painter | 2340x1080 | 232 | 1.64 | 1.64 | 1.69 | 1.75 | 8 |
| A | scene layout | painter | 2340x1080 | 230 | 1.64 | 1.64 | 1.69 | 1.75 | 10 |
| A | diag S1 | painter | 2340x1080 | 237 | 1.04 | 1.04 | 1.10 | 1.49 | 3 |
| A | diag S1 | painter | 2340x1080 | 228 | 1.05 | 1.05 | 1.09 | 1.18 | 12 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.04 | 1.05 | 1.10 | 1.18 | 13 |
| A | diag S1 | painter | 2340x1080 | 235 | 1.05 | 1.05 | 1.09 | 1.18 | 5 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.05 | 1.06 | 1.09 | 1.18 | 8 |
| A | diag S1 | painter | 2340x1080 | 236 | 1.05 | 1.05 | 1.10 | 1.19 | 4 |
| A | diag RR1 | painter | 2340x1080 | 237 | 1.01 | 1.01 | 1.08 | 1.18 | 3 |
| A | diag RR1 | painter | 2340x1080 | 233 | 1.05 | 1.05 | 1.10 | 1.18 | 7 |
| A | diag RR1 | painter | 2340x1080 | 235 | 1.05 | 1.05 | 1.10 | 1.19 | 5 |
| A | diag RR1 | painter | 2340x1080 | 236 | 1.05 | 1.06 | 1.09 | 1.18 | 4 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.18 | 14 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.05 | 1.05 | 1.09 | 1.16 | 10 |
| A | diag G1 | painter | 2340x1080 | 234 | 1.21 | 1.22 | 1.28 | 1.37 | 6 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.24 | 1.24 | 1.29 | 1.35 | 16 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.24 | 1.24 | 1.28 | 1.35 | 11 |
| A | diag G1 | painter | 2340x1080 | 229 | 1.24 | 1.24 | 1.29 | 1.37 | 11 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.24 | 1.29 | 1.36 | 13 |
| A | diag G1 | painter | 2340x1080 | 238 | 1.14 | 1.12 | 1.25 | 1.28 | 2 |
| A | diag A6 | painter | 2340x1080 | 228 | 2.97 | 2.99 | 3.03 | 3.09 | 12 |
| A | diag A6 | painter | 2340x1080 | 206 | 3.00 | 3.01 | 3.04 | 3.09 | 34 |
| A | diag A6 | painter | 2340x1080 | 207 | 3.00 | 3.00 | 3.03 | 3.08 | 33 |
| A | diag A6 | painter | 2340x1080 | 209 | 3.00 | 3.01 | 3.03 | 3.10 | 31 |
| A | diag A6 | painter | 2340x1080 | 209 | 3.00 | 3.00 | 3.03 | 3.11 | 31 |
| A | diag A6 | painter | 2340x1080 | 209 | 3.00 | 3.01 | 3.04 | 3.15 | 31 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.78 | 0.84 | 2.92 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.80 | 0.83 | 0.89 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.83 | 0.91 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.83 | 0.91 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.82 | 0.90 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.79 | 0.83 | 0.89 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T080136Z (the device's own clock)
    host      20261225T120047Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
