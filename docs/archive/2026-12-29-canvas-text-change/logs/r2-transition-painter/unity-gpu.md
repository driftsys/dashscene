# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.01 | 1.97 | 2.14 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.05 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.06 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.00 | 1.99 | 2.13 | 2.16 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.50 | 1.48 | 1.56 | 2.14 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.48 | 1.53 | 2.21 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.49 | 1.48 | 1.56 | 1.67 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.55 | 1.67 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.55 | 1.65 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 1.48 | 1.47 | 1.53 | 1.64 | 0 |
| A | scene layout | painter | 2340x1080 | 209 | 1.45 | 1.46 | 1.50 | 1.61 | 31 |
| A | scene layout | painter | 2340x1080 | 185 | 1.44 | 1.44 | 1.51 | 1.58 | 55 |
| A | scene layout | painter | 2340x1080 | 193 | 1.44 | 1.44 | 1.51 | 1.59 | 47 |
| A | scene layout | painter | 2340x1080 | 194 | 1.45 | 1.44 | 1.56 | 1.65 | 46 |
| A | scene layout | painter | 2340x1080 | 189 | 1.45 | 1.44 | 1.51 | 1.60 | 51 |
| A | scene layout | painter | 2340x1080 | 185 | 1.44 | 1.44 | 1.51 | 1.57 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 207 | 1.45 | 1.46 | 1.51 | 1.61 | 33 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.45 | 1.44 | 1.51 | 1.63 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 190 | 1.45 | 1.45 | 1.52 | 1.62 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 182 | 1.46 | 1.45 | 1.52 | 1.57 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.46 | 1.45 | 1.52 | 1.57 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 180 | 1.46 | 1.45 | 1.52 | 1.56 | 60 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 205 | 0.68 | 0.67 | 0.72 | 1.42 | 35 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.87 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.74 | 0.88 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 193 | 0.67 | 0.66 | 0.74 | 0.87 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 195 | 0.67 | 0.67 | 0.73 | 0.96 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.80 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 213 | 0.66 | 0.66 | 0.71 | 0.79 | 27 |
| A | layout: the variant shelf | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.75 | 0.78 | 50 |
| A | layout: the variant shelf | painter | 2340x1080 | 183 | 0.67 | 0.66 | 0.75 | 0.84 | 57 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.73 | 0.78 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.74 | 0.91 | 50 |
| A | layout: the variant shelf | painter | 2340x1080 | 185 | 0.67 | 0.66 | 0.74 | 0.76 | 55 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T192607Z (the device's own clock)
    host      20261229T192853Z (this machine's clock)
    commit    b434a096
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
