# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.17 | 10.88 | 12.93 | 26.78 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.92 | 10.89 | 11.01 | 12.82 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.90 | 10.88 | 11.02 | 12.84 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.92 | 10.88 | 11.02 | 12.86 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.95 | 10.89 | 11.02 | 12.85 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 10.92 | 10.88 | 11.02 | 12.78 | 0 |
| A | scene typography | painter | 2340x1080 | 239 | 7.38 | 7.51 | 7.58 | 10.83 | 1 |
| A | scene typography | painter | 2340x1080 | 240 | 7.53 | 7.52 | 7.59 | 9.68 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.58 | 7.68 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.58 | 7.65 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.58 | 7.64 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.52 | 7.53 | 7.58 | 7.61 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 6.85 | 6.83 | 6.90 | 7.62 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 6.86 | 6.86 | 6.92 | 6.97 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.85 | 6.86 | 6.90 | 6.99 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.85 | 6.85 | 6.90 | 6.95 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.85 | 6.87 | 6.91 | 6.97 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.85 | 6.84 | 6.90 | 6.94 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.54 | 3.48 | 3.53 | 6.79 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.48 | 3.48 | 3.52 | 3.55 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.49 | 3.53 | 3.65 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.48 | 3.53 | 3.63 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.49 | 3.52 | 3.56 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.48 | 3.49 | 3.53 | 3.62 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.76 | 0.73 | 0.77 | 3.62 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.77 | 0.87 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.79 | 0.88 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.78 | 0.88 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.77 | 0.87 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.77 | 0.82 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 239 | 0.71 | 0.72 | 0.78 | 0.90 | 1 |
| A | layout: the variant shelf | painter | 2340x1080 | 237 | 0.73 | 0.73 | 0.77 | 0.86 | 3 |
| A | layout: the variant shelf | painter | 2340x1080 | 235 | 0.73 | 0.74 | 0.78 | 0.87 | 5 |
| A | layout: the variant shelf | painter | 2340x1080 | 237 | 0.73 | 0.74 | 0.78 | 0.86 | 3 |
| A | layout: the variant shelf | painter | 2340x1080 | 238 | 0.73 | 0.74 | 0.78 | 0.86 | 2 |
| A | layout: the variant shelf | painter | 2340x1080 | 239 | 0.74 | 0.74 | 0.78 | 0.85 | 1 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T161739Z (the device's own clock)
    host      20261223T201600Z (this machine's clock)
    commit    e64fdd0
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
