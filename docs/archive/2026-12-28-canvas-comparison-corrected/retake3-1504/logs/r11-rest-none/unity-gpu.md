# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 208 | 0.86 | 0.69 | 2.19 | 3.55 | 32 |
| A | scene surfaces | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.71 | 0.74 | 42 |
| A | scene surfaces | none | 2340x1080 | 199 | 0.69 | 0.69 | 0.70 | 0.75 | 41 |
| A | scene surfaces | none | 2340x1080 | 193 | 0.69 | 0.70 | 0.71 | 0.73 | 47 |
| A | scene surfaces | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.70 | 0.73 | 42 |
| A | scene surfaces | none | 2340x1080 | 204 | 0.69 | 0.69 | 0.71 | 0.72 | 36 |
| A | scene typography | none | 2340x1080 | 213 | 0.68 | 0.67 | 0.70 | 0.73 | 27 |
| A | scene typography | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.75 | 48 |
| A | scene typography | none | 2340x1080 | 206 | 0.69 | 0.69 | 0.71 | 0.73 | 34 |
| A | scene typography | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.70 | 0.71 | 46 |
| A | scene typography | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.70 | 0.73 | 45 |
| A | scene typography | none | 2340x1080 | 203 | 0.69 | 0.69 | 0.71 | 0.74 | 37 |
| A | scene layout | none | 2340x1080 | 212 | 0.68 | 0.68 | 0.70 | 0.77 | 28 |
| A | scene layout | none | 2340x1080 | 192 | 0.69 | 0.70 | 0.70 | 0.80 | 48 |
| A | scene layout | none | 2340x1080 | 196 | 0.69 | 0.69 | 0.70 | 0.73 | 44 |
| A | scene layout | none | 2340x1080 | 205 | 0.69 | 0.69 | 0.71 | 0.73 | 35 |
| A | scene layout | none | 2340x1080 | 201 | 0.69 | 0.69 | 0.70 | 0.76 | 39 |
| A | scene layout | none | 2340x1080 | 190 | 0.69 | 0.69 | 0.70 | 0.72 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 209 | 0.68 | 0.68 | 0.70 | 0.74 | 31 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 195 | 0.69 | 0.70 | 0.70 | 0.73 | 45 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 201 | 0.69 | 0.69 | 0.71 | 0.73 | 39 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.73 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 201 | 0.69 | 0.69 | 0.70 | 0.76 | 39 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 200 | 0.69 | 0.69 | 0.70 | 0.71 | 40 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 209 | 0.68 | 0.67 | 0.70 | 0.73 | 31 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.72 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 202 | 0.69 | 0.69 | 0.70 | 0.73 | 38 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.72 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.75 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.71 | 0.73 | 55 |
| A | layout: the variant shelf | none | 2340x1080 | 212 | 0.68 | 0.67 | 0.70 | 0.73 | 28 |
| A | layout: the variant shelf | none | 2340x1080 | 199 | 0.69 | 0.69 | 0.71 | 0.72 | 41 |
| A | layout: the variant shelf | none | 2340x1080 | 208 | 0.69 | 0.69 | 0.71 | 0.72 | 32 |
| A | layout: the variant shelf | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.70 | 0.73 | 52 |
| A | layout: the variant shelf | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.71 | 55 |
| A | layout: the variant shelf | none | 2340x1080 | 202 | 0.69 | 0.70 | 0.70 | 0.72 | 38 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T080106Z (the device's own clock)
    host      20261228T080348Z (this machine's clock)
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
