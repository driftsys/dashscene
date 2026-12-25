# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.94 | 2.86 | 4.28 | 7.29 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 3.00 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.91 | 2.96 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 3.02 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.86 | 2.90 | 2.99 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.86 | 2.87 | 2.90 | 3.01 | 0 |
| A | scene typography | painter | 2340x1080 | 232 | 1.76 | 1.75 | 1.81 | 2.72 | 8 |
| A | scene typography | painter | 2340x1080 | 217 | 1.76 | 1.76 | 1.81 | 1.91 | 23 |
| A | scene typography | painter | 2340x1080 | 236 | 1.65 | 1.62 | 1.78 | 1.89 | 4 |
| A | scene typography | painter | 2340x1080 | 225 | 1.76 | 1.76 | 1.81 | 1.91 | 15 |
| A | scene typography | painter | 2340x1080 | 221 | 1.76 | 1.77 | 1.82 | 1.92 | 19 |
| A | scene typography | painter | 2340x1080 | 230 | 1.76 | 1.76 | 1.82 | 1.87 | 10 |
| A | scene layout | painter | 2340x1080 | 234 | 1.63 | 1.63 | 1.68 | 1.78 | 6 |
| A | scene layout | painter | 2340x1080 | 224 | 1.65 | 1.65 | 1.70 | 1.80 | 16 |
| A | scene layout | painter | 2340x1080 | 223 | 1.64 | 1.65 | 1.69 | 1.74 | 17 |
| A | scene layout | painter | 2340x1080 | 217 | 1.65 | 1.65 | 1.71 | 1.74 | 23 |
| A | scene layout | painter | 2340x1080 | 220 | 1.65 | 1.65 | 1.69 | 1.82 | 20 |
| A | scene layout | painter | 2340x1080 | 225 | 1.65 | 1.65 | 1.69 | 1.79 | 15 |
| A | diag S1 | painter | 2340x1080 | 236 | 1.04 | 1.03 | 1.09 | 1.61 | 4 |
| A | diag S1 | painter | 2340x1080 | 227 | 1.05 | 1.05 | 1.10 | 1.19 | 13 |
| A | diag S1 | painter | 2340x1080 | 226 | 1.05 | 1.05 | 1.10 | 1.24 | 14 |
| A | diag S1 | painter | 2340x1080 | 228 | 1.05 | 1.05 | 1.10 | 1.19 | 12 |
| A | diag S1 | painter | 2340x1080 | 223 | 1.05 | 1.05 | 1.11 | 1.25 | 17 |
| A | diag S1 | painter | 2340x1080 | 223 | 1.05 | 1.05 | 1.11 | 1.19 | 17 |
| A | diag RR1 | painter | 2340x1080 | 233 | 1.03 | 1.03 | 1.09 | 1.20 | 7 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.05 | 1.05 | 1.09 | 1.24 | 15 |
| A | diag RR1 | painter | 2340x1080 | 227 | 1.05 | 1.05 | 1.09 | 1.17 | 13 |
| A | diag RR1 | painter | 2340x1080 | 228 | 1.05 | 1.05 | 1.10 | 1.15 | 12 |
| A | diag RR1 | painter | 2340x1080 | 224 | 1.05 | 1.05 | 1.10 | 1.23 | 16 |
| A | diag RR1 | painter | 2340x1080 | 229 | 1.05 | 1.06 | 1.11 | 1.18 | 11 |
| A | diag G1 | painter | 2340x1080 | 237 | 1.22 | 1.23 | 1.29 | 1.39 | 3 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.24 | 1.24 | 1.29 | 1.36 | 20 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.24 | 1.25 | 1.29 | 1.37 | 15 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.24 | 1.25 | 1.30 | 1.36 | 12 |
| A | diag G1 | painter | 2340x1080 | 228 | 1.24 | 1.25 | 1.29 | 1.35 | 12 |
| A | diag G1 | painter | 2340x1080 | 220 | 1.24 | 1.25 | 1.30 | 1.41 | 20 |
| A | diag A6 | painter | 2340x1080 | 216 | 2.97 | 2.99 | 3.04 | 3.07 | 24 |
| A | diag A6 | painter | 2340x1080 | 200 | 3.00 | 3.01 | 3.04 | 3.10 | 40 |
| A | diag A6 | painter | 2340x1080 | 212 | 3.01 | 3.01 | 3.04 | 3.13 | 28 |
| A | diag A6 | painter | 2340x1080 | 207 | 3.01 | 3.01 | 3.05 | 3.09 | 33 |
| A | diag A6 | painter | 2340x1080 | 204 | 3.01 | 3.01 | 3.05 | 3.09 | 36 |
| A | diag A6 | painter | 2340x1080 | 209 | 3.00 | 3.00 | 3.06 | 3.16 | 31 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.79 | 0.77 | 0.83 | 3.00 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.92 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.84 | 0.94 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.69 | 0.67 | 0.80 | 0.85 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.78 | 0.78 | 0.83 | 0.92 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T091530Z (the device's own clock)
    host      20261225T131441Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -clip-state onebox-as-loop

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
