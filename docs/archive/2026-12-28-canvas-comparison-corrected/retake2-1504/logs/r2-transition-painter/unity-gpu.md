# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.02 | 1.97 | 2.12 | 5.83 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.03 | 2.09 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.06 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.99 | 1.98 | 2.05 | 2.44 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.05 | 2.12 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 1.98 | 1.98 | 2.04 | 2.12 | 0 |
| A | scene typography | painter | 2340x1080 | 204 | 1.53 | 1.53 | 1.60 | 1.98 | 36 |
| A | scene typography | painter | 2340x1080 | 193 | 1.52 | 1.51 | 1.59 | 1.67 | 47 |
| A | scene typography | painter | 2340x1080 | 189 | 1.51 | 1.50 | 1.59 | 1.65 | 51 |
| A | scene typography | painter | 2340x1080 | 180 | 1.52 | 1.51 | 1.59 | 1.66 | 60 |
| A | scene typography | painter | 2340x1080 | 183 | 1.51 | 1.51 | 1.59 | 1.61 | 57 |
| A | scene typography | painter | 2340x1080 | 182 | 1.51 | 1.50 | 1.58 | 1.67 | 58 |
| A | scene layout | painter | 2340x1080 | 206 | 1.45 | 1.46 | 1.50 | 1.60 | 34 |
| A | scene layout | painter | 2340x1080 | 185 | 1.44 | 1.43 | 1.51 | 1.61 | 55 |
| A | scene layout | painter | 2340x1080 | 190 | 1.44 | 1.44 | 1.50 | 1.61 | 50 |
| A | scene layout | painter | 2340x1080 | 180 | 1.44 | 1.44 | 1.51 | 1.57 | 60 |
| A | scene layout | painter | 2340x1080 | 181 | 1.44 | 1.43 | 1.50 | 1.61 | 59 |
| A | scene layout | painter | 2340x1080 | 188 | 1.44 | 1.44 | 1.51 | 1.57 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 212 | 1.11 | 1.12 | 1.17 | 1.38 | 28 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 186 | 1.11 | 1.11 | 1.17 | 1.24 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 192 | 1.11 | 1.10 | 1.17 | 1.25 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.11 | 1.11 | 1.17 | 1.26 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 180 | 1.12 | 1.11 | 1.18 | 1.22 | 60 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | painter | 2340x1080 | 187 | 1.12 | 1.11 | 1.17 | 1.33 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 203 | 0.67 | 0.67 | 0.73 | 1.04 | 37 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.78 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 184 | 0.67 | 0.67 | 0.74 | 0.78 | 56 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 181 | 0.66 | 0.66 | 0.74 | 0.77 | 59 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 185 | 0.67 | 0.67 | 0.74 | 0.78 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | painter | 2340x1080 | 186 | 0.67 | 0.67 | 0.74 | 0.81 | 54 |
| A | layout: the variant shelf | painter | 2340x1080 | 205 | 0.66 | 0.66 | 0.73 | 0.79 | 35 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.66 | 0.66 | 0.73 | 0.75 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 190 | 0.66 | 0.66 | 0.72 | 0.76 | 50 |
| A | layout: the variant shelf | painter | 2340x1080 | 184 | 0.67 | 0.67 | 0.73 | 0.80 | 56 |
| A | layout: the variant shelf | painter | 2340x1080 | 183 | 0.67 | 0.66 | 0.74 | 0.77 | 57 |
| A | layout: the variant shelf | painter | 2340x1080 | 190 | 0.67 | 0.66 | 0.73 | 0.80 | 50 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T234611Z (the device's own clock)
    host      20261227T234853Z (this machine's clock)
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
