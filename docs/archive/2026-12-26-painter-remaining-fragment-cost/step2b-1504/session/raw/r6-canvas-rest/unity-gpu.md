# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene layout | canvas | 2340x1080 | 235 | 2.30 | 2.11 | 3.97 | 6.25 | 5 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.11 | 2.11 | 2.17 | 2.23 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.12 | 2.12 | 2.16 | 2.23 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.17 | 2.23 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.12 | 2.11 | 2.16 | 2.23 | 0 |
| A | scene layout | canvas | 2340x1080 | 240 | 2.12 | 2.12 | 2.16 | 2.23 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 76861433531.49 | 1.55 | 1.61 | 18446744047184.10 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.56 | 1.55 | 1.64 | 1.73 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.55 | 1.55 | 1.61 | 1.64 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.54 | 1.54 | 1.60 | 1.62 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.60 | 1.65 | 0 |
| A | scene typography | canvas | 2340x1080 | 240 | 1.55 | 1.54 | 1.60 | 1.62 | 0 |
| A | scene surfaces | canvas | 2340x1080 | 204 | 2.49 | 2.17 | 2.23 | 73.97 | 36 |
| A | scene surfaces | canvas | 2340x1080 | 184 | 2.15 | 2.13 | 2.26 | 2.38 | 56 |
| A | scene surfaces | canvas | 2340x1080 | 183 | 2.15 | 2.14 | 2.25 | 2.33 | 57 |
| A | scene surfaces | canvas | 2340x1080 | 185 | 2.14 | 2.13 | 2.25 | 2.30 | 55 |
| A | scene surfaces | canvas | 2340x1080 | 183 | 2.15 | 2.13 | 2.25 | 2.34 | 57 |
| A | scene surfaces | canvas | 2340x1080 | 186 | 2.15 | 2.14 | 2.24 | 2.29 | 54 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T190004Z (the device's own clock)
    host      20261226T190130Z (this machine's clock)
    commit    15daf8ad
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
