# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.01 | 1.97 | 2.09 | 5.80 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.03 | 2.16 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.99 | 2.06 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.07 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.03 | 2.11 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.08 | 0 |
| A | scene typography | painter | 2340x1080 | 204 | 1.53 | 1.54 | 1.59 | 2.15 | 36 |
| A | scene typography | painter | 2340x1080 | 189 | 1.52 | 1.51 | 1.59 | 1.74 | 51 |
| A | scene typography | painter | 2340x1080 | 191 | 1.51 | 1.51 | 1.59 | 1.61 | 49 |
| A | scene typography | painter | 2340x1080 | 189 | 1.51 | 1.51 | 1.59 | 1.65 | 51 |
| A | scene typography | painter | 2340x1080 | 175 | 1.51 | 1.50 | 1.59 | 1.63 | 65 |
| A | scene typography | painter | 2340x1080 | 185 | 1.52 | 1.51 | 1.59 | 1.66 | 55 |
| A | scene layout | painter | 2340x1080 | 201 | 1.45 | 1.46 | 1.50 | 1.59 | 39 |
| A | scene layout | painter | 2340x1080 | 190 | 1.44 | 1.44 | 1.52 | 1.57 | 50 |
| A | scene layout | painter | 2340x1080 | 183 | 1.44 | 1.43 | 1.51 | 1.60 | 57 |
| A | scene layout | painter | 2340x1080 | 185 | 1.43 | 1.43 | 1.50 | 1.56 | 55 |
| A | scene layout | painter | 2340x1080 | 189 | 1.44 | 1.44 | 1.50 | 1.56 | 51 |
| A | scene layout | painter | 2340x1080 | 183 | 1.44 | 1.43 | 1.50 | 1.53 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 204 | 1.12 | 1.12 | 1.18 | 1.37 | 36 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 189 | 1.11 | 1.10 | 1.17 | 1.21 | 51 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 186 | 1.11 | 1.11 | 1.17 | 1.22 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 191 | 1.12 | 1.11 | 1.19 | 1.20 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 183 | 1.11 | 1.11 | 1.17 | 1.20 | 57 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 185 | 1.11 | 1.10 | 1.17 | 1.20 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 204 | 0.67 | 0.67 | 0.74 | 1.04 | 36 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 182 | 0.66 | 0.66 | 0.74 | 0.79 | 58 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 191 | 0.66 | 0.66 | 0.74 | 0.75 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 191 | 0.66 | 0.66 | 0.74 | 0.79 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.66 | 0.66 | 0.72 | 0.75 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.74 | 0.78 | 55 |
| A | layout: the variant shelf | painter | 2340x1080 | 204 | 0.66 | 0.67 | 0.71 | 0.77 | 36 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.73 | 0.81 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 187 | 0.66 | 0.65 | 0.72 | 0.76 | 53 |
| A | layout: the variant shelf | painter | 2340x1080 | 186 | 0.67 | 0.66 | 0.74 | 0.76 | 54 |
| A | layout: the variant shelf | painter | 2340x1080 | 188 | 0.67 | 0.66 | 0.73 | 0.75 | 52 |
| A | layout: the variant shelf | painter | 2340x1080 | 183 | 0.66 | 0.66 | 0.73 | 0.76 | 57 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T004542Z (the device's own clock)
    host      20261228T004824Z (this machine's clock)
    commit    cfff3303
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
