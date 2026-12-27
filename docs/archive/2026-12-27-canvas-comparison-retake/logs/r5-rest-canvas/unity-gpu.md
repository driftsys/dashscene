# Unity GPU time — Pixel 5, 938c2275, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.25 | 2.11 | 3.54 | 5.81 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.14 | 2.12 | 2.31 | 2.40 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.13 | 2.11 | 2.31 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.22 | 2.49 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.20 | 2.29 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.20 | 2.32 | 0 |
| A | scene typography | canvas | 2340x1080 | 212 | 1.83 | 1.58 | 1.63 | 55.60 | 28 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.57 | 1.57 | 1.63 | 1.66 | 53 |
| A | scene typography | canvas | 2340x1080 | 194 | 1.56 | 1.55 | 1.64 | 1.67 | 46 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.57 | 1.56 | 1.63 | 1.77 | 51 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.57 | 1.56 | 1.62 | 1.66 | 52 |
| A | scene typography | canvas | 2340x1080 | 181 | 1.56 | 1.56 | 1.63 | 1.67 | 59 |
| A | scene layout | canvas | 2340x1080 | 203 | 2.20 | 2.13 | 2.19 | 18.62 | 37 |
| A | scene layout | canvas | 2340x1080 | 180 | 2.13 | 2.12 | 2.18 | 2.23 | 60 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.12 | 2.12 | 2.18 | 2.23 | 51 |
| A | scene layout | canvas | 2340x1080 | 193 | 2.13 | 2.12 | 2.18 | 2.24 | 47 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.13 | 2.12 | 2.18 | 2.23 | 56 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.13 | 2.12 | 2.19 | 2.25 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 208 | 1.13 | 1.02 | 1.08 | 22.02 | 32 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.01 | 1.01 | 1.07 | 1.11 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 184 | 1.02 | 1.01 | 1.08 | 1.15 | 56 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.02 | 1.01 | 1.09 | 1.11 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 191 | 1.02 | 1.01 | 1.08 | 1.12 | 49 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 198 | 1.02 | 1.01 | 1.09 | 1.13 | 42 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 207 | 0.71 | 0.66 | 0.74 | 10.45 | 33 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.74 | 0.78 | 49 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 190 | 0.67 | 0.67 | 0.73 | 0.81 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 190 | 0.67 | 0.67 | 0.75 | 0.77 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 186 | 0.66 | 0.67 | 0.74 | 0.84 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 187 | 0.66 | 0.66 | 0.73 | 0.79 | 53 |
| A | layout: the variant shelf | canvas | 2340x1080 | 204 | 0.71 | 0.66 | 0.75 | 10.78 | 36 |
| A | layout: the variant shelf | canvas | 2340x1080 | 185 | 0.67 | 0.67 | 0.74 | 0.78 | 55 |
| A | layout: the variant shelf | canvas | 2340x1080 | 188 | 0.66 | 0.66 | 0.74 | 0.78 | 52 |
| A | layout: the variant shelf | canvas | 2340x1080 | 183 | 0.67 | 0.67 | 0.74 | 0.79 | 57 |
| A | layout: the variant shelf | canvas | 2340x1080 | 190 | 0.67 | 0.67 | 0.73 | 0.76 | 50 |
| A | layout: the variant shelf | canvas | 2340x1080 | 199 | 0.66 | 0.66 | 0.73 | 0.81 | 41 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261227T081818Z (the device's own clock)
    host      20261227T082101Z (this machine's clock)
    commit    938c2275
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
