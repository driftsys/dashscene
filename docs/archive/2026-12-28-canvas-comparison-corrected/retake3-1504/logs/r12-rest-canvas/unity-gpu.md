# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.04 | 1.91 | 3.43 | 5.74 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.06 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.09 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.91 | 1.99 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.91 | 1.99 | 2.16 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.17 | 0 |
| A | scene typography | canvas | 2340x1080 | 211 | 1.84 | 1.57 | 1.63 | 59.79 | 29 |
| A | scene typography | canvas | 2340x1080 | 188 | 1.56 | 1.56 | 1.62 | 1.67 | 52 |
| A | scene typography | canvas | 2340x1080 | 190 | 1.56 | 1.55 | 1.63 | 1.66 | 50 |
| A | scene typography | canvas | 2340x1080 | 182 | 1.56 | 1.56 | 1.62 | 1.66 | 58 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.56 | 1.56 | 1.63 | 1.67 | 51 |
| A | scene typography | canvas | 2340x1080 | 187 | 1.57 | 1.56 | 1.64 | 1.67 | 53 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.19 | 2.12 | 2.17 | 18.85 | 35 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.12 | 2.11 | 2.19 | 2.22 | 55 |
| A | scene layout | canvas | 2340x1080 | 181 | 2.12 | 2.11 | 2.17 | 2.23 | 59 |
| A | scene layout | canvas | 2340x1080 | 189 | 2.11 | 2.11 | 2.17 | 2.21 | 51 |
| A | scene layout | canvas | 2340x1080 | 185 | 2.11 | 2.11 | 2.16 | 2.21 | 55 |
| A | scene layout | canvas | 2340x1080 | 177 | 2.11 | 2.11 | 2.17 | 2.22 | 63 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 207 | 1.35 | 1.11 | 1.18 | 47.37 | 33 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 195 | 1.11 | 1.11 | 1.18 | 1.23 | 45 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 196 | 1.11 | 1.10 | 1.17 | 1.20 | 44 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 197 | 1.11 | 1.10 | 1.18 | 1.23 | 43 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 182 | 1.11 | 1.09 | 1.18 | 1.26 | 58 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.10 | 1.10 | 1.18 | 1.24 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 208 | 0.71 | 0.66 | 0.73 | 9.75 | 32 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 192 | 0.66 | 0.66 | 0.73 | 0.76 | 48 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 181 | 0.66 | 0.67 | 0.73 | 0.76 | 59 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 190 | 0.66 | 0.65 | 0.71 | 0.89 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 190 | 0.66 | 0.66 | 0.74 | 0.80 | 50 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 183 | 0.66 | 0.66 | 0.73 | 0.79 | 57 |
| A | layout: the variant shelf | canvas | 2340x1080 | 202 | 0.68 | 0.66 | 0.72 | 5.13 | 38 |
| A | layout: the variant shelf | canvas | 2340x1080 | 197 | 0.66 | 0.66 | 0.74 | 0.79 | 43 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.66 | 0.65 | 0.73 | 0.77 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 186 | 0.66 | 0.66 | 0.74 | 0.77 | 54 |
| A | layout: the variant shelf | canvas | 2340x1080 | 193 | 0.66 | 0.65 | 0.71 | 0.78 | 47 |
| A | layout: the variant shelf | canvas | 2340x1080 | 195 | 0.66 | 0.66 | 0.73 | 0.82 | 45 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T080356Z (the device's own clock)
    host      20261228T080638Z (this machine's clock)
    commit    unknown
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
