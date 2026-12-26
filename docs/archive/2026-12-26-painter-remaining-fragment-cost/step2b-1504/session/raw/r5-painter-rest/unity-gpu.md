# Unity GPU time — Pixel 5, 15daf8ad, 1 sweep(s) of 25s per entry

Device result, from the Unity showcase player — `measure/android/unity-frame-cost.sh`, one row per reported sample and nothing averaged across sweeps. Name the device beside this table when it is recorded.

`gpuFrameTime` of Unity's `FrameTimingManager`: the GPU's own time for a frame, which the pacer does not cap. It covers the whole Unity frame, so every row includes what the player draws under `-renderer none`: the camera and the clear. `unity/com.driftsys.dashscene/Runtime/Engine/DashsceneGpuTime.cs` states how it is read.

Every row below was drawn at 2340x1080.

One row per window of 240 frames, drawn or not, so a scene at rest has rows. `frames` counts the frames with a reading above zero and `unread` the rest; `mean`, `p50`, `p95` and `max` are in milliseconds over `frames` alone, and each is `—` where no frame had a reading. A change of entry, extent or renderer discards the open window. No warm-up is discarded, and a timing arrives some frames after the frame it describes, so the first row after such a change can include readings of what was shown before it.

A line logged before its process's `dashscene-window: entry 1 start` marker is not a row and is not under Unreadable: its window closed before the sweep began to measure entry 1.

`renderer` is the name in the last `[showcase] renderer:` line the same process logged before the row, and `—` where the capture holds none or that line does not name a renderer.

| sweep | entry | renderer | extent | frames | mean | p50 | p95 | max | unread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | scene surfaces | painter | 2340x1080 | 235 | 2.06 | 2.03 | 2.10 | 5.84 | 5 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.10 | 2.18 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.04 | 2.10 | 2.17 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.04 | 2.10 | 2.15 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.03 | 2.11 | 2.14 | 0 |
| A | scene surfaces | painter | 2340x1080 | 240 | 2.04 | 2.04 | 2.10 | 2.14 | 0 |
| A | scene typography | painter | 2340x1080 | 211 | 1.53 | 1.53 | 1.57 | 2.10 | 29 |
| A | scene typography | painter | 2340x1080 | 182 | 1.52 | 1.51 | 1.59 | 1.62 | 58 |
| A | scene typography | painter | 2340x1080 | 193 | 1.52 | 1.51 | 1.59 | 1.66 | 47 |
| A | scene typography | painter | 2340x1080 | 192 | 1.52 | 1.51 | 1.59 | 1.66 | 48 |
| A | scene typography | painter | 2340x1080 | 195 | 1.52 | 1.51 | 1.59 | 1.62 | 45 |
| A | scene typography | painter | 2340x1080 | 185 | 1.52 | 1.51 | 1.58 | 1.66 | 55 |
| A | scene layout | painter | 2340x1080 | 207 | 1.47 | 1.47 | 1.52 | 1.60 | 33 |
| A | scene layout | painter | 2340x1080 | 190 | 1.47 | 1.46 | 1.52 | 1.58 | 50 |
| A | scene layout | painter | 2340x1080 | 181 | 1.46 | 1.45 | 1.52 | 1.59 | 59 |
| A | scene layout | painter | 2340x1080 | 191 | 1.46 | 1.46 | 1.52 | 1.56 | 49 |
| A | scene layout | painter | 2340x1080 | 204 | 1.46 | 1.46 | 1.52 | 1.56 | 36 |
| A | scene layout | painter | 2340x1080 | 186 | 1.47 | 1.46 | 1.51 | 1.56 | 54 |

## Unreadable

None. Every `unity-gpu` line in these captures parsed whole.

## The run

    device    Pixel 5
    app       com.driftsys.dashscene.showcase
    taken     20261226T185520Z (the device's own clock)
    host      20261226T185646Z (this machine's clock)
    commit    15daf8ad
    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the
              panel's physical size: no wm size override, and no up-arrow key
    extents   2340x1080 (as reported)
    left out  0 gpu-time line(s), logged before their process's entry 1 start
              marker: their windows closed before the sweep began to measure entry 1
    graphics  Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]
    rung      RawBuffer
    sweeps    1, 25 s per entry
    player    -renderer painter -pulse 0 -entries surfaces,typography,layout

The raw captures are `sweep-<letter>.log` and the per-entry compositor
dumps `<letter>-entry-<n>-sf-timestats.txt` beside this file.
`frame-table.py` builds every table above from them, and the footnotes
under each table say how its derived columns are computed.
