# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 199 | 0.87 | 0.69 | 2.19 | 3.53 | 41 |
| A | scene surfaces | none | 2340x1080 | 182 | 0.69 | 0.69 | 0.71 | 0.72 | 58 |
| A | scene surfaces | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.81 | 45 |
| A | scene surfaces | none | 2340x1080 | 191 | 0.69 | 0.69 | 0.71 | 0.85 | 49 |
| A | scene surfaces | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.74 | 45 |
| A | scene surfaces | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.75 | 47 |
| A | scene typography | none | 2340x1080 | 203 | 0.68 | 0.67 | 0.70 | 0.84 | 37 |
| A | scene typography | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.71 | 0.75 | 55 |
| A | scene typography | none | 2340x1080 | 187 | 0.69 | 0.69 | 0.70 | 0.74 | 53 |
| A | scene typography | none | 2340x1080 | 180 | 0.69 | 0.69 | 0.70 | 0.84 | 60 |
| A | scene typography | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.71 | 0.75 | 51 |
| A | scene typography | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.71 | 0.75 | 47 |
| A | scene layout | none | 2340x1080 | 206 | 0.68 | 0.67 | 0.70 | 0.77 | 34 |
| A | scene layout | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.76 | 55 |
| A | scene layout | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.74 | 55 |
| A | scene layout | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.71 | 0.79 | 51 |
| A | scene layout | none | 2340x1080 | 187 | 0.69 | 0.69 | 0.70 | 0.72 | 53 |
| A | scene layout | none | 2340x1080 | 182 | 0.69 | 0.69 | 0.71 | 0.74 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 199 | 0.68 | 0.67 | 0.70 | 0.73 | 41 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.73 | 45 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.73 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 190 | 0.69 | 0.69 | 0.71 | 0.75 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 182 | 0.69 | 0.69 | 0.71 | 0.78 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.78 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 210 | 0.68 | 0.69 | 0.70 | 0.72 | 30 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 190 | 0.69 | 0.69 | 0.71 | 0.74 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.75 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 200 | 0.69 | 0.69 | 0.71 | 0.75 | 40 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 203 | 0.69 | 0.69 | 0.70 | 0.73 | 37 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.71 | 0.73 | 46 |
| A | layout: the variant shelf | none | 2340x1080 | 202 | 0.68 | 0.67 | 0.70 | 0.72 | 38 |
| A | layout: the variant shelf | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.70 | 0.78 | 51 |
| A | layout: the variant shelf | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.71 | 0.84 | 51 |
| A | layout: the variant shelf | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.71 | 0.73 | 55 |
| A | layout: the variant shelf | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.72 | 47 |
| A | layout: the variant shelf | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.84 | 47 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T070135Z (the device's own clock)
    host      20261228T070418Z (this machine's clock)
    commit    unknown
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
