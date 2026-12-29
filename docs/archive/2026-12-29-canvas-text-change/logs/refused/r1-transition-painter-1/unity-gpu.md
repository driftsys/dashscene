# Unity GPU time — Pixel 5, b434a096, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.07 | 2.05 | 2.17 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.09 | 2.07 | 2.17 | 2.31 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.09 | 2.08 | 2.17 | 2.34 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.09 | 2.09 | 2.17 | 2.28 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.09 | 2.08 | 2.17 | 2.23 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.10 | 2.09 | 2.17 | 2.31 | 0 |
| A | scene typography | painter | 2340x1080 | 203 | 1.58 | 1.58 | 1.67 | 2.26 | 37 |
| A | scene typography | painter | 2340x1080 | 189 | 1.59 | 1.59 | 1.67 | 1.84 | 51 |
| A | scene typography | painter | 2340x1080 | 181 | 1.59 | 1.59 | 1.66 | 1.82 | 59 |
| A | scene typography | painter | 2340x1080 | 191 | 1.59 | 1.58 | 1.65 | 1.71 | 49 |
| A | scene typography | painter | 2340x1080 | 188 | 1.58 | 1.58 | 1.67 | 1.87 | 52 |
| A | scene typography | painter | 2340x1080 | 186 | 1.59 | 1.59 | 1.65 | 1.72 | 54 |
| A | scene layout | painter | 2340x1080 | 207 | 1.49 | 1.48 | 1.58 | 1.73 | 33 |
| A | scene layout | painter | 2340x1080 | 181 | 1.51 | 1.50 | 1.59 | 1.65 | 59 |
| A | scene layout | painter | 2340x1080 | 187 | 1.52 | 1.51 | 1.59 | 1.72 | 53 |
| A | scene layout | painter | 2340x1080 | 189 | 1.50 | 1.50 | 1.59 | 1.65 | 51 |
| A | scene layout | painter | 2340x1080 | 181 | 1.51 | 1.50 | 1.60 | 1.72 | 59 |
| A | scene layout | painter | 2340x1080 | 178 | 1.51 | 1.51 | 1.59 | 1.63 | 62 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 239 | 1.52 | 1.49 | 1.57 | 6.51 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.52 | 1.52 | 1.58 | 1.65 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.52 | 1.51 | 1.60 | 1.65 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.52 | 1.52 | 1.58 | 1.64 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.52 | 1.53 | 1.57 | 1.76 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 1.52 | 1.51 | 1.59 | 1.72 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.71 | 0.70 | 0.77 | 1.62 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.72 | 0.71 | 0.77 | 0.86 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.72 | 0.72 | 0.76 | 0.82 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.72 | 0.71 | 0.77 | 0.89 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.72 | 0.72 | 0.77 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.80 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.69 | 0.69 | 0.75 | 0.81 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.71 | 0.72 | 0.76 | 0.84 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.72 | 0.72 | 0.77 | 0.83 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.81 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.71 | 0.71 | 0.76 | 0.91 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.71 | 0.71 | 0.79 | 0.83 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261229T191432Z (the device's own clock)
    host      20261229T191716Z (this machine's clock)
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
