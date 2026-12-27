# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | none | 2340x1080 | 209 | 0.85 | 0.67 | 2.20 | 3.58 | 31 |
| A | scene surfaces | none | 2340x1080 | 190 | 0.69 | 0.69 | 0.71 | 0.77 | 50 |
| A | scene surfaces | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.75 | 45 |
| A | scene surfaces | none | 2340x1080 | 203 | 0.69 | 0.69 | 0.71 | 0.76 | 37 |
| A | scene surfaces | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.71 | 0.74 | 52 |
| A | scene surfaces | none | 2340x1080 | 189 | 0.69 | 0.69 | 0.71 | 0.74 | 51 |
| A | scene typography | none | 2340x1080 | 209 | 0.68 | 0.67 | 0.70 | 0.72 | 31 |
| A | scene typography | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.75 | 45 |
| A | scene typography | none | 2340x1080 | 196 | 0.69 | 0.69 | 0.70 | 0.72 | 44 |
| A | scene typography | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.73 | 48 |
| A | scene typography | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.70 | 0.72 | 46 |
| A | scene typography | none | 2340x1080 | 187 | 0.69 | 0.69 | 0.71 | 0.72 | 53 |
| A | scene layout | none | 2340x1080 | 210 | 0.68 | 0.67 | 0.71 | 0.75 | 30 |
| A | scene layout | none | 2340x1080 | 210 | 0.69 | 0.69 | 0.72 | 0.77 | 30 |
| A | scene layout | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.72 | 0.75 | 43 |
| A | scene layout | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.71 | 0.73 | 42 |
| A | scene layout | none | 2340x1080 | 198 | 0.69 | 0.69 | 0.71 | 0.73 | 42 |
| A | scene layout | none | 2340x1080 | 194 | 0.69 | 0.69 | 0.70 | 0.72 | 46 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 210 | 0.68 | 0.67 | 0.70 | 0.74 | 30 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.71 | 0.76 | 45 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 200 | 0.69 | 0.69 | 0.71 | 0.77 | 40 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 204 | 0.69 | 0.69 | 0.72 | 0.88 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 190 | 0.69 | 0.69 | 0.71 | 0.79 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.71 | 0.72 | 52 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 207 | 0.68 | 0.67 | 0.70 | 0.75 | 33 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.73 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 197 | 0.69 | 0.69 | 0.71 | 0.74 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 195 | 0.69 | 0.69 | 0.72 | 0.75 | 45 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 184 | 0.69 | 0.69 | 0.71 | 0.74 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | none | 2340x1080 | 191 | 0.69 | 0.69 | 0.71 | 0.74 | 49 |
| A | layout: the variant shelf | none | 2340x1080 | 211 | 0.68 | 0.67 | 0.70 | 0.74 | 29 |
| A | layout: the variant shelf | none | 2340x1080 | 206 | 0.69 | 0.69 | 0.71 | 0.75 | 34 |
| A | layout: the variant shelf | none | 2340x1080 | 196 | 0.69 | 0.69 | 0.71 | 0.76 | 44 |
| A | layout: the variant shelf | none | 2340x1080 | 196 | 0.69 | 0.69 | 0.71 | 0.75 | 44 |
| A | layout: the variant shelf | none | 2340x1080 | 188 | 0.69 | 0.69 | 0.71 | 0.72 | 52 |
| A | layout: the variant shelf | none | 2340x1080 | 192 | 0.69 | 0.69 | 0.71 | 0.74 | 48 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T064953Z (the device's own clock)
    host      20261227T065237Z (this machine's clock)
    commit    938c2275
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
