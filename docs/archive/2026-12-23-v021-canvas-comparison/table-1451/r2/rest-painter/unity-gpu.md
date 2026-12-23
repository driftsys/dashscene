# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 11.37 | 11.05 | 14.01 | 26.70 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.07 | 11.05 | 11.06 | 12.90 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.08 | 11.05 | 11.06 | 12.89 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.08 | 11.05 | 11.06 | 12.88 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.07 | 11.05 | 11.06 | 12.89 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 11.07 | 11.05 | 11.06 | 12.90 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.38 | 7.47 | 7.53 | 12.82 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.49 | 7.49 | 7.53 | 7.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.48 | 7.52 | 7.58 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.49 | 7.53 | 7.56 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.49 | 7.53 | 7.57 | 0 |
| A | scene typography | painter | 2340x1080 | 240 | 7.48 | 7.49 | 7.53 | 7.60 | 0 |
| A | scene layout | painter | 2340x1080 | 239 | 6.89 | 6.88 | 6.94 | 7.48 | 1 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.93 | 6.99 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.89 | 6.94 | 6.99 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.94 | 6.98 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.90 | 6.94 | 7.06 | 0 |
| A | scene layout | painter | 2340x1080 | 240 | 6.90 | 6.89 | 6.94 | 7.03 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.54 | 3.48 | 3.53 | 6.89 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.50 | 3.53 | 3.63 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.49 | 3.53 | 3.60 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.49 | 3.50 | 3.52 | 3.55 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.44 | 3.45 | 3.52 | 3.56 | 0 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 240 | 3.46 | 3.48 | 3.52 | 3.59 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.77 | 0.73 | 0.78 | 3.55 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.73 | 0.74 | 0.78 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.73 | 0.74 | 0.77 | 0.87 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.78 | 0.85 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.74 | 0.79 | 0.89 | 0 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 240 | 0.74 | 0.75 | 0.78 | 0.88 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 239 | 0.71 | 0.72 | 0.77 | 0.90 | 1 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.72 | 0.72 | 0.76 | 0.86 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.73 | 0.73 | 0.76 | 0.84 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.72 | 0.73 | 0.76 | 0.87 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.73 | 0.73 | 0.77 | 0.89 | 0 |
| A | layout: the variant shelf | painter | 2340x1080 | 240 | 0.72 | 0.72 | 0.75 | 0.80 | 0 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T164522Z (the device's own clock)
    host      20261223T204344Z (this machine's clock)
    commit    e64fdd0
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
