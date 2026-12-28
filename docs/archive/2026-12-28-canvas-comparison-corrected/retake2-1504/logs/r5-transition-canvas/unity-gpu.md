# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.90 | 3.70 | 5.45 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.89 | 1.99 | 2.14 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.97 | 2.13 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 2.00 | 2.28 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.90 | 1.90 | 1.97 | 2.15 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.90 | 2.04 | 2.23 | 0 |
| A | scene typography | canvas | 2340x1080 | 205 | 1.88 | 1.59 | 1.67 | 59.34 | 35 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.60 | 1.59 | 1.67 | 1.70 | 55 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.61 | 1.60 | 1.69 | 1.74 | 53 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.61 | 1.61 | 1.67 | 1.71 | 54 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.60 | 1.60 | 1.68 | 1.72 | 52 |
| A | scene typography | canvas | 2340x1080 | 191 | 1.60 | 1.59 | 1.67 | 1.76 | 49 |
| A | scene layout | canvas | 2340x1080 | 210 | 2.22 | 2.13 | 2.20 | 23.23 | 30 |
| A | scene layout | canvas | 2340x1080 | 181 | 2.13 | 2.14 | 2.19 | 2.21 | 59 |
| A | scene layout | canvas | 2340x1080 | 190 | 2.14 | 2.13 | 2.20 | 2.23 | 50 |
| A | scene layout | canvas | 2340x1080 | 193 | 2.14 | 2.13 | 2.20 | 2.25 | 47 |
| A | scene layout | canvas | 2340x1080 | 192 | 2.14 | 2.14 | 2.21 | 2.30 | 48 |
| A | scene layout | canvas | 2340x1080 | 187 | 2.14 | 2.13 | 2.22 | 2.24 | 53 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 214 | 1.32 | 1.11 | 1.17 | 45.41 | 26 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 190 | 1.11 | 1.11 | 1.18 | 1.22 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 199 | 1.11 | 1.11 | 1.17 | 1.21 | 41 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 193 | 1.12 | 1.11 | 1.18 | 1.23 | 47 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 194 | 1.11 | 1.10 | 1.18 | 1.26 | 46 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 194 | 1.11 | 1.11 | 1.17 | 1.28 | 46 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 212 | 0.71 | 0.66 | 0.74 | 9.17 | 28 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 183 | 0.66 | 0.66 | 0.73 | 0.77 | 57 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 197 | 0.66 | 0.67 | 0.73 | 0.76 | 43 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 192 | 0.66 | 0.66 | 0.72 | 0.77 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.66 | 0.66 | 0.73 | 0.76 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 188 | 0.66 | 0.66 | 0.73 | 0.87 | 52 |
| A | layout: the variant shelf | canvas | 2340x1080 | 213 | 0.70 | 0.66 | 0.72 | 9.98 | 27 |
| A | layout: the variant shelf | canvas | 2340x1080 | 193 | 0.66 | 0.65 | 0.74 | 0.78 | 47 |
| A | layout: the variant shelf | canvas | 2340x1080 | 199 | 0.66 | 0.65 | 0.73 | 0.82 | 41 |
| A | layout: the variant shelf | canvas | 2340x1080 | 194 | 0.66 | 0.66 | 0.74 | 0.78 | 46 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.66 | 0.65 | 0.73 | 0.77 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 192 | 0.66 | 0.66 | 0.72 | 0.76 | 48 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T004831Z (the device's own clock)
    host      20261228T005113Z (this machine's clock)
    commit    cfff3303
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0.5

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
