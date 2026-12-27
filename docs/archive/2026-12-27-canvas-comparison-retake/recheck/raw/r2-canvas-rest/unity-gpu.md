# Unity GPU time — Pixel 5, unknown, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene layout | canvas | 2340x1080 | 235 | 2.28 | 2.11 | 3.91 | 6.18 | 5 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.20 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.20 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.16 | 2.24 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.19 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.16 | 2.24 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 76861433530.53 | 1.54 | 1.61 | 18446744046955.50 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.60 | 1.76 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.61 | 1.66 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.54 | 1.54 | 1.59 | 1.61 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.54 | 1.54 | 1.60 | 1.66 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.54 | 1.54 | 1.60 | 1.62 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 204 | 2.45 | 2.15 | 2.23 | 66.27 | 36 |
| A | scene surfaces | canvas | 2340x1080 | 187 | 2.14 | 2.13 | 2.23 | 2.53 | 53 |
| A | scene surfaces | canvas | 2340x1080 | 185 | 2.14 | 2.13 | 2.24 | 2.28 | 55 |
| A | scene surfaces | canvas | 2340x1080 | 189 | 2.14 | 2.13 | 2.24 | 2.33 | 51 |
| A | scene surfaces | canvas | 2340x1080 | 184 | 2.14 | 2.12 | 2.22 | 2.31 | 56 |
| A | scene surfaces | canvas | 2340x1080 | 184 | 2.14 | 2.13 | 2.24 | 2.34 | 56 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T220959Z (the device's own clock)
    host      20261226T221126Z (this machine's clock)
    commit    unknown
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      none reported, since only a painter draw line names one
    sweeps    1, 25 s per entry
    player    -renderer canvas -pulse 0 -entries layout,typography,surfaces

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
