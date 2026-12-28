# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.11 | 2.10 | 2.18 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.12 | 2.18 | 2.23 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.12 | 2.16 | 2.32 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.21 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.12 | 2.16 | 2.25 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.11 | 2.12 | 2.16 | 2.22 | 0 |
| A | scene typography | painter | 2340x1080 | 212 | 1.57 | 1.57 | 1.62 | 2.19 | 28 |
| A | scene typography | painter | 2340x1080 | 211 | 1.57 | 1.58 | 1.63 | 1.71 | 29 |
| A | scene typography | painter | 2340x1080 | 208 | 1.57 | 1.57 | 1.63 | 1.70 | 32 |
| A | scene typography | painter | 2340x1080 | 209 | 1.57 | 1.58 | 1.62 | 1.65 | 31 |
| A | scene typography | painter | 2340x1080 | 210 | 1.57 | 1.57 | 1.65 | 1.78 | 30 |
| A | scene typography | painter | 2340x1080 | 204 | 1.58 | 1.58 | 1.63 | 1.72 | 36 |
| A | scene layout | painter | 2340x1080 | 216 | 1.49 | 1.49 | 1.56 | 1.63 | 24 |
| A | scene layout | painter | 2340x1080 | 207 | 1.51 | 1.51 | 1.57 | 1.64 | 33 |
| A | scene layout | painter | 2340x1080 | 218 | 1.52 | 1.51 | 1.57 | 1.68 | 22 |
| A | scene layout | painter | 2340x1080 | 205 | 1.51 | 1.51 | 1.57 | 1.63 | 35 |
| A | scene layout | painter | 2340x1080 | 218 | 1.51 | 1.51 | 1.57 | 1.65 | 22 |
| A | scene layout | painter | 2340x1080 | 209 | 1.52 | 1.52 | 1.57 | 1.66 | 31 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 206 | 1.15 | 1.14 | 1.24 | 1.53 | 34 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 200 | 1.16 | 1.17 | 1.23 | 1.32 | 40 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 199 | 1.16 | 1.16 | 1.22 | 1.29 | 41 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 198 | 1.17 | 1.17 | 1.23 | 1.29 | 42 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 204 | 1.17 | 1.17 | 1.22 | 1.29 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 212 | 1.17 | 1.17 | 1.23 | 1.28 | 28 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 216 | 0.70 | 0.70 | 0.77 | 1.03 | 24 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 210 | 0.72 | 0.73 | 0.79 | 0.92 | 30 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 212 | 0.72 | 0.73 | 0.77 | 0.94 | 28 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 200 | 0.71 | 0.72 | 0.78 | 0.88 | 40 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 212 | 0.72 | 0.73 | 0.76 | 0.82 | 28 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 213 | 0.72 | 0.71 | 0.78 | 0.94 | 27 |
| A | layout: the variant shelf | painter | 2340x1080 | 208 | 0.69 | 0.68 | 0.75 | 0.83 | 32 |
| A | layout: the variant shelf | painter | 2340x1080 | 212 | 0.72 | 0.72 | 0.77 | 0.85 | 28 |
| A | layout: the variant shelf | painter | 2340x1080 | 204 | 0.71 | 0.72 | 0.77 | 0.86 | 36 |
| A | layout: the variant shelf | painter | 2340x1080 | 201 | 0.71 | 0.72 | 0.76 | 0.87 | 39 |
| A | layout: the variant shelf | painter | 2340x1080 | 206 | 0.71 | 0.72 | 0.76 | 0.89 | 34 |
| A | layout: the variant shelf | painter | 2340x1080 | 199 | 0.71 | 0.72 | 0.77 | 0.81 | 41 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T003421Z (the device's own clock)
    host      20261228T003703Z (this machine's clock)
    commit    cfff3303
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
