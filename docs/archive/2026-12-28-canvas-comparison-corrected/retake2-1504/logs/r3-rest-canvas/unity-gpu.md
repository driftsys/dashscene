# Unity GPU time — Pixel 5, cfff3303, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | canvas | 2340x1080 | 235 | 2.05 | 1.91 | 3.73 | 5.56 | 5 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.00 | 2.12 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.91 | 1.91 | 2.00 | 2.17 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 2.01 | 2.19 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.91 | 1.99 | 2.37 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 240 | 1.92 | 1.92 | 2.00 | 2.09 | 0 |
| A | scene typography | canvas | 2340x1080 | 213 | 1.80 | 1.57 | 1.62 | 51.19 | 27 |
| A | scene typography | canvas | 2340x1080 | 185 | 1.56 | 1.56 | 1.63 | 1.69 | 55 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.57 | 1.56 | 1.64 | 1.68 | 56 |
| A | scene typography | canvas | 2340x1080 | 186 | 1.57 | 1.56 | 1.63 | 1.65 | 54 |
| A | scene typography | canvas | 2340x1080 | 189 | 1.56 | 1.56 | 1.63 | 1.66 | 51 |
| A | scene typography | canvas | 2340x1080 | 184 | 1.57 | 1.56 | 1.63 | 1.80 | 56 |
| A | scene layout | canvas | 2340x1080 | 205 | 2.22 | 2.12 | 2.17 | 23.85 | 35 |
| A | scene layout | canvas | 2340x1080 | 181 | 2.12 | 2.12 | 2.17 | 2.21 | 59 |
| A | scene layout | canvas | 2340x1080 | 192 | 2.11 | 2.11 | 2.17 | 2.21 | 48 |
| A | scene layout | canvas | 2340x1080 | 184 | 2.12 | 2.11 | 2.17 | 2.21 | 56 |
| A | scene layout | canvas | 2340x1080 | 182 | 2.12 | 2.11 | 2.17 | 2.21 | 58 |
| A | scene layout | canvas | 2340x1080 | 175 | 2.12 | 2.11 | 2.17 | 2.21 | 65 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 197 | 1.36 | 1.11 | 1.18 | 48.38 | 43 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 188 | 1.11 | 1.11 | 1.17 | 1.21 | 52 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 190 | 1.11 | 1.11 | 1.18 | 1.21 | 50 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.11 | 1.10 | 1.18 | 1.25 | 54 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 192 | 1.11 | 1.11 | 1.17 | 1.22 | 48 |
| A | paint: fills, strokes, corners, and one image fill the painter refuses | canvas | 2340x1080 | 186 | 1.11 | 1.11 | 1.17 | 1.23 | 54 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 209 | 0.70 | 0.67 | 0.73 | 6.99 | 31 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 175 | 0.67 | 0.67 | 0.74 | 0.83 | 65 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 187 | 0.67 | 0.67 | 0.74 | 0.80 | 53 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 189 | 0.67 | 0.67 | 0.75 | 0.80 | 51 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 185 | 0.67 | 0.67 | 0.75 | 0.93 | 55 |
| A | layout: a variant set, at rest — nothing here can switch it | canvas | 2340x1080 | 184 | 0.67 | 0.67 | 0.76 | 0.79 | 56 |
| A | layout: the variant shelf | canvas | 2340x1080 | 211 | 0.70 | 0.67 | 0.74 | 8.25 | 29 |
| A | layout: the variant shelf | canvas | 2340x1080 | 193 | 0.67 | 0.66 | 0.74 | 0.79 | 47 |
| A | layout: the variant shelf | canvas | 2340x1080 | 191 | 0.67 | 0.67 | 0.73 | 0.77 | 49 |
| A | layout: the variant shelf | canvas | 2340x1080 | 183 | 0.67 | 0.67 | 0.74 | 0.78 | 57 |
| A | layout: the variant shelf | canvas | 2340x1080 | 189 | 0.67 | 0.66 | 0.74 | 0.80 | 51 |
| A | layout: the variant shelf | canvas | 2340x1080 | 190 | 0.67 | 0.67 | 0.74 | 0.78 | 50 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261228T000015Z (the device's own clock)
    host      20261228T000257Z (this machine's clock)
    commit    cfff3303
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
