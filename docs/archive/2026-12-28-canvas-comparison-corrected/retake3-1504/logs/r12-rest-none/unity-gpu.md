# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 193 | 0.87 | 0.69 | 2.20 | 3.53 | 47 |
| A | scene surfaces | none | 2340x1080 | 203 | 0.69 | 0.69 | 0.70 | 0.75 | 37 |
| A | scene surfaces | none | 2340x1080 | 199 | 0.69 | 0.69 | 0.70 | 0.72 | 41 |
| A | scene surfaces | none | 2340x1080 | 186 | 0.69 | 0.69 | 0.70 | 0.73 | 54 |
| A | scene surfaces | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.70 | 0.83 | 52 |
| A | scene surfaces | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.73 | 48 |
| A | scene typography | none | 2340x1080 | 204 | 0.68 | 0.67 | 0.70 | 0.79 | 36 |
| A | scene typography | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.72 | 47 |
| A | scene typography | none | 2340x1080 | 202 | 0.69 | 0.69 | 0.71 | 0.76 | 38 |
| A | scene typography | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.70 | 0.74 | 42 |
| A | scene typography | none | 2340x1080 | 186 | 0.69 | 0.69 | 0.70 | 0.75 | 54 |
| A | scene typography | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.73 | 48 |
| A | scene layout | none | 2340x1080 | 209 | 0.68 | 0.67 | 0.70 | 0.76 | 31 |
| A | scene layout | none | 2340x1080 | 182 | 0.69 | 0.69 | 0.70 | 0.71 | 58 |
| A | scene layout | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.71 | 0.73 | 47 |
| A | scene layout | none | 2340x1080 | 199 | 0.69 | 0.69 | 0.71 | 0.73 | 41 |
| A | scene layout | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.72 | 47 |
| A | scene layout | none | 2340x1080 | 187 | 0.69 | 0.69 | 0.70 | 0.79 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 204 | 0.68 | 0.67 | 0.70 | 0.73 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 208 | 0.69 | 0.69 | 0.71 | 0.74 | 32 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 184 | 0.69 | 0.69 | 0.70 | 0.74 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 185 | 0.69 | 0.69 | 0.70 | 0.73 | 55 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 187 | 0.69 | 0.69 | 0.71 | 0.84 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.71 | 0.82 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 213 | 0.68 | 0.67 | 0.70 | 0.73 | 27 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.71 | 0.84 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 183 | 0.69 | 0.69 | 0.71 | 0.81 | 57 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 183 | 0.69 | 0.69 | 0.70 | 0.72 | 57 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 193 | 0.69 | 0.69 | 0.70 | 0.73 | 47 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 179 | 0.69 | 0.69 | 0.70 | 0.71 | 61 |
| A | layout: the variant shelf | none | 2340x1080 | 204 | 0.68 | 0.67 | 0.70 | 0.73 | 36 |
| A | layout: the variant shelf | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.70 | 0.75 | 51 |
| A | layout: the variant shelf | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.74 | 43 |
| A | layout: the variant shelf | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.84 | 48 |
| A | layout: the variant shelf | none | 2340x1080 | 180 | 0.69 | 0.69 | 0.70 | 0.76 | 60 |
| A | layout: the variant shelf | none | 2340x1080 | 181 | 0.69 | 0.69 | 0.70 | 0.73 | 59 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T080934Z (the device's own clock)
    host      20261228T081216Z (this machine's clock)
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
