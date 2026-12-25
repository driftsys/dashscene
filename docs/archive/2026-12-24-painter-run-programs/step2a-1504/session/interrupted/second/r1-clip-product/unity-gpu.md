# Unity GPU time — Pixel 5, e4281870, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 201 | 2.85 | 2.72 | 4.13 | 8.31 | 39 |
| A | scene surfaces | painter | 2340x1080 | 192 | 2.72 | 2.73 | 2.77 | 2.85 | 48 |
| A | scene surfaces | painter | 2340x1080 | 193 | 2.72 | 2.73 | 2.76 | 2.87 | 47 |
| A | scene surfaces | painter | 2340x1080 | 194 | 2.73 | 2.73 | 2.80 | 2.97 | 46 |
| A | scene surfaces | painter | 2340x1080 | 190 | 97088126616.21 | 2.73 | 2.80 | 18446744056563.70 | 50 |
| A | scene surfaces | painter | 2340x1080 | 198 | 2.72 | 2.73 | 2.80 | 2.89 | 42 |
| A | scene typography | painter | 2340x1080 | 227 | 1.76 | 1.75 | 1.82 | 2.56 | 13 |
| A | scene typography | painter | 2340x1080 | 221 | 1.77 | 1.77 | 1.87 | 1.93 | 19 |
| A | scene typography | painter | 2340x1080 | 225 | 1.78 | 1.78 | 1.86 | 1.93 | 15 |
| A | scene typography | painter | 2340x1080 | 213 | 1.77 | 1.78 | 1.86 | 1.99 | 27 |
| A | scene typography | painter | 2340x1080 | 226 | 1.78 | 1.77 | 1.88 | 1.92 | 14 |
| A | scene typography | painter | 2340x1080 | 220 | 1.77 | 1.77 | 1.83 | 1.94 | 20 |
| A | scene layout | painter | 2340x1080 | 227 | 1.65 | 1.64 | 1.74 | 3.68 | 13 |
| A | scene layout | painter | 2340x1080 | 218 | 1.67 | 1.66 | 1.77 | 1.81 | 22 |
| A | scene layout | painter | 2340x1080 | 228 | 1.66 | 1.66 | 1.73 | 1.82 | 12 |
| A | scene layout | painter | 2340x1080 | 227 | 1.66 | 1.66 | 1.75 | 1.81 | 13 |
| A | scene layout | painter | 2340x1080 | 229 | 1.66 | 1.66 | 1.73 | 1.79 | 11 |
| A | scene layout | painter | 2340x1080 | 227 | 1.67 | 1.66 | 1.76 | 1.92 | 13 |
| A | diag S1 | painter | 2340x1080 | 232 | 1.05 | 1.04 | 1.16 | 1.65 | 8 |
| A | diag S1 | painter | 2340x1080 | 224 | 1.07 | 1.06 | 1.16 | 1.34 | 16 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.07 | 1.06 | 1.14 | 1.23 | 18 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.06 | 1.06 | 1.16 | 1.22 | 18 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.07 | 1.06 | 1.17 | 1.23 | 18 |
| A | diag S1 | painter | 2340x1080 | 222 | 1.06 | 1.06 | 1.16 | 1.22 | 18 |
| A | diag RR1 | painter | 2340x1080 | 233 | 1.04 | 1.04 | 1.11 | 1.23 | 7 |
| A | diag RR1 | painter | 2340x1080 | 226 | 1.07 | 1.06 | 1.17 | 1.29 | 14 |
| A | diag RR1 | painter | 2340x1080 | 225 | 1.06 | 1.06 | 1.16 | 1.21 | 15 |
| A | diag RR1 | painter | 2340x1080 | 221 | 1.06 | 1.06 | 1.14 | 1.23 | 19 |
| A | diag RR1 | painter | 2340x1080 | 220 | 1.06 | 1.05 | 1.18 | 1.25 | 20 |
| A | diag RR1 | painter | 2340x1080 | 228 | 1.07 | 1.06 | 1.16 | 1.20 | 12 |
| A | diag G1 | painter | 2340x1080 | 233 | 1.23 | 1.23 | 1.33 | 1.44 | 7 |
| A | diag G1 | painter | 2340x1080 | 238 | 1.15 | 1.13 | 1.27 | 1.42 | 2 |
| A | diag G1 | painter | 2340x1080 | 231 | 1.25 | 1.25 | 1.34 | 1.40 | 9 |
| A | diag G1 | painter | 2340x1080 | 221 | 1.26 | 1.25 | 1.34 | 1.41 | 19 |
| A | diag G1 | painter | 2340x1080 | 221 | 1.26 | 1.25 | 1.37 | 1.51 | 19 |
| A | diag G1 | painter | 2340x1080 | 225 | 1.26 | 1.25 | 1.34 | 1.48 | 15 |
| A | diag A6 | painter | 2340x1080 | 217 | 2.98 | 3.00 | 3.09 | 3.16 | 23 |
| A | diag A6 | painter | 2340x1080 | 208 | 3.02 | 3.02 | 3.10 | 3.18 | 32 |
| A | diag A6 | painter | 2340x1080 | 200 | 3.02 | 3.01 | 3.11 | 3.16 | 40 |
| A | diag A6 | painter | 2340x1080 | 197 | 3.01 | 3.02 | 3.09 | 3.16 | 43 |
| A | diag A6 | painter | 2340x1080 | 212 | 3.02 | 3.02 | 3.10 | 3.15 | 28 |
| A | diag A6 | painter | 2340x1080 | 206 | 3.02 | 3.02 | 3.09 | 3.14 | 34 |
| A | diag K400 | painter | 2340x1080 | 239 | 0.80 | 0.78 | 0.87 | 3.03 | 1 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.88 | 0.93 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.95 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.80 | 0.79 | 0.88 | 1.04 | 0 |
| A | diag K400 | painter | 2340x1080 | 240 | 0.79 | 0.79 | 0.88 | 0.98 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240103T085513Z (the device's own clock)
    host      20261225T125424Z (this machine's clock)
    commit    e4281870
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
