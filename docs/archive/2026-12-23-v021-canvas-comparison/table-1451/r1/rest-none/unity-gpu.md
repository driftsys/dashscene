# Unity GPU time — Pixel 5, e64fdd0, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 236 | 0.83 | 0.69 | 2.15 | 3.54 | 4 |
| A | scene surfaces | none | 2340x1080 | 239 | 0.69 | 0.68 | 0.72 | 0.89 | 1 |
| A | scene surfaces | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.83 | 2 |
| A | scene surfaces | none | 2340x1080 | 239 | 0.69 | 0.68 | 0.71 | 0.73 | 1 |
| A | scene surfaces | none | 2340x1080 | 239 | 0.68 | 0.68 | 0.71 | 0.72 | 1 |
| A | scene surfaces | none | 2340x1080 | 238 | 0.69 | 0.68 | 0.72 | 0.77 | 2 |
| A | scene typography | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.71 | 0.81 | 1 |
| A | scene typography | none | 2340x1080 | 236 | 0.69 | 0.70 | 0.72 | 0.75 | 4 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.75 | 2 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.88 | 2 |
| A | scene typography | none | 2340x1080 | 238 | 0.69 | 0.68 | 0.71 | 0.85 | 2 |
| A | scene typography | none | 2340x1080 | 236 | 0.69 | 0.68 | 0.72 | 0.75 | 4 |
| A | scene layout | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.71 | 0.77 | 1 |
| A | scene layout | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.71 | 0.74 | 2 |
| A | scene layout | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.75 | 2 |
| A | scene layout | none | 2340x1080 | 238 | 0.68 | 0.68 | 0.71 | 0.72 | 2 |
| A | scene layout | none | 2340x1080 | 240 | 0.69 | 0.69 | 0.72 | 0.83 | 0 |
| A | scene layout | none | 2340x1080 | 237 | 0.69 | 0.68 | 0.71 | 0.74 | 3 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 238 | 0.68 | 0.67 | 0.71 | 0.73 | 2 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 239 | 0.69 | 0.69 | 0.71 | 0.85 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 234 | 0.69 | 0.68 | 0.71 | 0.89 | 6 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 236 | 0.69 | 0.69 | 0.72 | 0.80 | 4 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 239 | 0.68 | 0.68 | 0.72 | 0.74 | 1 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 237 | 0.69 | 0.69 | 0.71 | 0.73 | 3 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 239 | 0.68 | 0.67 | 0.71 | 0.72 | 1 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 238 | 0.68 | 0.67 | 0.71 | 0.83 | 2 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 237 | 0.69 | 0.68 | 0.72 | 0.75 | 3 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 239 | 0.69 | 0.69 | 0.71 | 0.91 | 1 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.71 | 0.78 | 2 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 239 | 0.69 | 0.69 | 0.71 | 0.83 | 1 |
| A | layout: the variant shelf | none | 2340x1080 | 238 | 0.68 | 0.67 | 0.71 | 0.79 | 2 |
| A | layout: the variant shelf | none | 2340x1080 | 235 | 0.69 | 0.69 | 0.72 | 0.73 | 5 |
| A | layout: the variant shelf | none | 2340x1080 | 238 | 0.68 | 0.68 | 0.71 | 0.77 | 2 |
| A | layout: the variant shelf | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.79 | 2 |
| A | layout: the variant shelf | none | 2340x1080 | 238 | 0.69 | 0.69 | 0.72 | 0.84 | 2 |
| A | layout: the variant shelf | none | 2340x1080 | 237 | 0.69 | 0.68 | 0.72 | 0.77 | 3 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20240101T161457Z (the device's own clock)
    host      20261223T201318Z (this machine's clock)
    commit    e64fdd0
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer none -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
