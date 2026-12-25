# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.82 | 2.71 | 4.12 | 6.98 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.75 | 2.88 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.76 | 2.86 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.72 | 2.72 | 2.75 | 2.82 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.75 | 2.82 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.71 | 2.72 | 2.75 | 2.84 | 0 |
| A | scene typography | painter | 2340x1080 | 219 | 1.76 | 1.75 | 1.80 | 2.64 | 21 |
| A | scene typography | painter | 2340x1080 | 216 | 1.76 | 1.77 | 1.81 | 1.87 | 24 |
| A | scene typography | painter | 2340x1080 | 220 | 1.76 | 1.77 | 1.81 | 1.90 | 20 |
| A | scene typography | painter | 2340x1080 | 206 | 1.76 | 1.76 | 1.80 | 1.86 | 34 |
| A | scene typography | painter | 2340x1080 | 216 | 1.76 | 1.77 | 1.82 | 1.98 | 24 |
| A | scene typography | painter | 2340x1080 | 218 | 1.74 | 1.76 | 1.80 | 1.91 | 22 |
| A | scene layout | painter | 2340x1080 | 232 | 1.59 | 1.63 | 1.68 | 1.76 | 8 |
| A | scene layout | painter | 2340x1080 | 215 | 1.64 | 1.65 | 1.69 | 1.75 | 25 |
| A | scene layout | painter | 2340x1080 | 225 | 1.65 | 1.65 | 1.69 | 1.76 | 15 |
| A | scene layout | painter | 2340x1080 | 221 | 1.65 | 1.65 | 1.69 | 1.78 | 19 |
| A | scene layout | painter | 2340x1080 | 226 | 1.65 | 1.65 | 1.69 | 1.78 | 14 |
| A | scene layout | painter | 2340x1080 | 221 | 1.65 | 1.65 | 1.69 | 1.78 | 19 |
| A | diag S1 | painter | 2340x1080 | 221 | 1.03 | 1.03 | 1.10 | 1.56 | 19 |
| A | diag S1 | painter | 2340x1080 | 221 | 1.05 | 1.05 | 1.10 | 1.19 | 19 |
| A | diag S1 | painter | 2340x1080 | 217 | 1.05 | 1.05 | 1.10 | 1.16 | 23 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.05 | 1.05 | 1.11 | 1.20 | 18 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.05 | 1.05 | 1.10 | 1.15 | 18 |
| A | diag S1 | painter | 2340x1080 | 223 | 1.05 | 1.05 | 1.09 | 1.15 | 17 |
| A | diag RR1 | painter | 2340x1080 | 230 | 1.03 | 1.04 | 1.09 | 1.22 | 10 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.05 | 1.05 | 1.10 | 1.20 | 17 |
| A | diag RR1 | painter | 2340x1080 | 228 | 1.05 | 1.05 | 1.10 | 1.19 | 12 |
| A | diag RR1 | painter | 2340x1080 | 223 | 1.05 | 1.06 | 1.11 | 1.16 | 17 |
| A | diag RR1 | painter | 2340x1080 | 219 | 1.05 | 1.05 | 1.10 | 1.21 | 21 |
| A | diag RR1 | painter | 2340x1080 | 218 | 1.05 | 1.06 | 1.11 | 1.23 | 22 |
| A | diag G1 | painter | 2340x1080 | 230 | 1.22 | 1.23 | 1.28 | 1.35 | 10 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.24 | 1.25 | 1.30 | 1.43 | 15 |
| A | diag G1 | painter | 2340x1080 | 219 | 1.24 | 1.25 | 1.29 | 1.55 | 21 |
| A | diag G1 | painter | 2340x1080 | 224 | 1.24 | 1.24 | 1.29 | 1.43 | 16 |
| A | diag G1 | painter | 2340x1080 | 227 | 1.24 | 1.24 | 1.29 | 1.41 | 13 |
| A | diag G1 | painter | 2340x1080 | 222 | 1.25 | 1.25 | 1.29 | 1.39 | 18 |
| A | diag A6 | painter | 2340x1080 | 210 | 2.97 | 2.99 | 3.04 | 3.15 | 30 |
| A | diag A6 | painter | 2340x1080 | 188 | 3.01 | 3.01 | 3.04 | 3.09 | 52 |
| A | diag A6 | painter | 2340x1080 | 190 | 3.01 | 3.01 | 3.04 | 3.15 | 50 |
| A | diag A6 | painter | 2340x1080 | 198 | 3.01 | 3.01 | 3.05 | 3.15 | 42 |
| A | diag A6 | painter | 2340x1080 | 191 | 3.01 | 3.01 | 3.06 | 3.14 | 49 |
| A | diag A6 | painter | 2340x1080 | 197 | 3.01 | 3.01 | 3.05 | 3.16 | 43 |
| A | diag K400 | painter | 2340x1080 | 220 | 4.08 | 4.10 | 4.16 | 4.65 | 20 |
| A | diag K400 | painter | 2340x1080 | 217 | 4.09 | 4.11 | 4.14 | 4.20 | 23 |
| A | diag K400 | painter | 2340x1080 | 213 | 4.09 | 4.10 | 4.15 | 4.23 | 27 |
| A | diag K400 | painter | 2340x1080 | 221 | 4.10 | 4.11 | 4.14 | 4.22 | 19 |
| A | diag K400 | painter | 2340x1080 | 217 | 4.09 | 4.11 | 4.14 | 4.16 | 23 |
| A | diag K400 | painter | 2340x1080 | 218 | 4.09 | 4.10 | 4.14 | 4.23 | 22 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T093354Z (the device's own clock)
    host      20261225T133306Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -most-runs 1000000

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
