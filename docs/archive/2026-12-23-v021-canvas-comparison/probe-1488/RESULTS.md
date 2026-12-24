# Probe #1488 — the v0.21 device session, 2026-10-11

Pixel 5 `11181FDD4002MY` (redfin), Android 14, Vulkan 1.1.0 on the Adreno 620
(`512.490.0`), 1080x2340 physical, the player's drawable 2340x1080 by its own
line. Unity 6000.3.23f1, `just unity-demo-android 6000.3.23f1 build`, profile
`demo-release`. Every APK under `apks/` with its build log; each was installed
with `adb install -r` and the device's `base.apk` hash-compared with the local
file immediately after.

## 1. The magenta-core arm (#1466 / #1412) — `magenta/`

APK `apks/unity-magenta.apk` (sha256 `f4607e23…6a7d`), built from PR #1466's
head `001ab9a` with one uncommitted edit: `OverlayCore.shader`'s fragment
returns `float4(1, 0, 1, 1)` instead of the shaded colour. The core pass
still discards below `DS_CORE_FLOOR`, writes depth and draws front to back;
the blended pass draws after it under `ZTest Less`. Device hash matched the
local file. `drew` lines: `surfaces` 75, `typography` 386, `layout` 56
instances — the as-built cores counts of 2026-09-05.

**Reading: every core interior is magenta on all three scenes**
(`surfaces.png`, `typography.png`, `layout.png`). Only the antialiasing bands
of the blended pass draw over the cores, and the text and strokes that lie
in front of them. If `ZTest Less` did not reject the blended pass's interior,
that pass would have covered the magenta with the true colour.

**What it says.** On Vulkan on the Adreno 620, the depth test does reject the
fringe's interior behind an opaque core. RESULTS of probe-1412 had two
branches. This reading takes the first one: the cores' added cost on
2026-09-05 (`surfaces` 31.2 → 56.9 ms with `clip`, 48.7 ms without) is the
core pass itself, not the fringe shading the interior again. The rejection
works and costs more than it saves. Either the rejection happens after
fragment shading on this pass shape (a late Z test that still rejects), or
the core pass's own full-area shading is the term.

## 2. #1448 and #1450 before and after — `before-after/`

Three APKs, built before any soak: `unity-pre1448.apk` at `db70ad2` (the
first parent of #1491's merge `d6d6d15`; sha256 238a04fa6029…),
`unity-pre1450.apk` at `d6d6d15` (the first parent of #1495's merge
`de5215e`; 7a304d86eebc…), and `unity-main.apk` at `cecd608`
(main after both; `cecd608` changes only the prim version scripts;
4845344f8867…). `interleave.sh` ran three rounds, rotating
the arm order each round (pre1448-pre1450-main, pre1450-main-pre1448,
main-pre1448-pre1450). Per arm: force-stop, `adb install -r`, device
`base.apk` hash equal to the local APK (checked every arm, `install.txt`),
`monkey` launch, 10 s, then each scene in turn (PAGE_DOWN between them),
named by the player's `drew` line, read by `gpu-capture.sh` with
`DS_GPU_WINDOW=10`. Procedure state: the showcase as launched, the
scripted 2.5 s pulse running, so each dump holds rest and transition frames
alike, as the 2026-09-05 readings did. 15:21-15:30, drawable 2340x1080 by
the player's own line.

**Every one of the 27 readings is at the panel rate**: `averageFPS` 62.500
(one 62.493), `frameReady` mean 16.63-16.84 ms, no dump under 125
intervals. Per-round `frameReady` means (`slack.txt`, from `slack.py`):

| scene | pre1448 (db70ad2) | pre1450 (d6d6d15) | main (cecd608) |
| --- | --- | --- | --- |
| surfaces | 16.64 16.67 16.65 | 16.68 16.65 16.68 | 16.66 16.68 16.66 |
| typography | 16.76 16.69 16.63 | 16.80 16.63 16.81 | 16.68 16.84 16.65 |
| layout | 16.69 16.68 16.66 | 16.64 16.65 16.64 | 16.82 16.82 16.82 |

**What it says.** Before either story landed, `surfaces` already presented at
the panel rate at 2340x1080. On 2026-09-05 it presented at 32.4 fps with a
31.2 ms `frameReady` cadence (probe-1412, `19de616`). Between those two
readings, #1449's fast paths, #1446's dirty-range upload and #1445's settle
path landed. At the panel rate the pacer bounds the cadence, so this
instrument cannot measure what #1448 or #1450 saved. It would show a
regression past 16.7 ms, and none occurred. Layout under main reads
0.15 ms longer in all three rounds (16.82 against 16.64-16.69). That is
inside one vsync's jitter and below what the cadence can resolve at the
panel rate.

**The ready-to-present slack is not a GPU-time reading.** Column 2 minus
column 3 is tight within an arm (±0.5 ms across rounds) and differs by
4-6 ms between arms, in no consistent direction (`surfaces` 23.6 / 19.9 /
23.6; `typography` 19.6 / 24.0 / 24.6). It tracks the frame pacer's phase
against vsync, not the GPU's work, so no cost is derived from it.

## 3. `maxComputeBufferInputsVertex` on the Pixel 5

**524288**, logged by `[showcase] maxComputeBufferInputsVertex: 524288` from
the per-kind probe build (`perkind-run1/showcase.log`), Vulkan on the
Adreno 620. Issue #1492 asks what the vertex stage's `StructuredBuffer`
reads (`_DsExtents` and `_DsInstances`) need. They are far inside this
limit on this device. The GLES 3.x rung is a different device question and
is not read here.

## 4. #1413 — the per-kind sweep through the Unity painter — `perkind16-{A,B}/`

Five probe documents, one per kind, authored by `perkind/perkind.rs`
(`perkind/README.md` holds the derivation), added as showcase document entries
6-10 in a scratch build (`perkind/scratch.patch`, never committed). APK
`apks/unity-perkind16.apk`, sha256 `fac8396b9cc4…`, from `f20339b` plus that
patch. Each document draws 32 overlapping tiles of 707.1 px (523.8 units at
1.35 px per unit), **16.0 Mpx of shaded quad area**; every fill has alpha
0.9, so the occlusion pass cuts nothing (33 rects, 33 pieces on load). The
glyph document draws one "@" per tile, whose MSDF quads total **15.03 Mpx**.
A first build at 2 Mpx (`perkind-run1/`) presented every kind at the panel
rate, so it ranked nothing; 16 Mpx puts every kind past one 60 Hz frame.

Two launches (A, B), each a fresh install with the hash checked, each entry
read by `gpu-capture.sh` with `DS_GPU_WINDOW=10`:

| kind | frameReady mean, A / B | averageFPS, A / B | Mpx | ms per Mpx | x solid |
| --- | --- | --- | ---: | ---: | ---: |
| solid | 28.7 / 28.7 | 35.43 / 35.43 | 16.0 | 1.79 | 1.00 |
| linear | 43.9 / 43.9 | 22.85 / 22.89 | 16.0 | 2.74 | 1.53 |
| radial | 44.2 / 44.2 | 22.69 / 22.70 | 16.0 | 2.76 | 1.54 |
| stroke | 38.2 / 38.2 | 26.40 / 26.31 | 16.0 | 2.39 | 1.33 |
| glyph | 32.5 / 32.5 | 31.14 / 31.14 | 15.03 | 2.16 | 1.21 |

The two runs agree to 0.1 ms on every row. `ms per Mpx` is the whole frame
over the shaded area, so it includes the clear and the readout text, the same
on every row; the differences between rows are the kind's own term.

**No kind is above twice the solid rate**, so the sweep requires no further
fast path on this painter. The record's lean sweep (`probe-1449/`, 1280x720
offscreen) reads 1.88 / 2.44 / 2.45 / 2.53 / 2.81 ns per px for the same five
kinds; the Unity painter's order differs (its stroke and glyph rows are below
the gradients), and the two sweeps are different harnesses, so no ratio is
taken across them. #1406's per-command term was separated by story #1447
(below 1 ms on both threads); this sweep does not re-take it.

`surfaces`' presented rate, before and after: 32.4 fps (`19de616`,
2026-09-05) and 62.5 fps (`cecd608`, section 2). Inside one 60 Hz frame at
2340x1080.

## 5. The lean painter's row — `lean/`

`apks/lean-main.apk`, `just android-apk release` at `cecd608`, hash checked.
`frame-capture.sh` (`lean/frame-capture/frames.md`), drawn at 2340x1080, three
samples of 240 drawn frames per scene:

| scene | submit mean ms | wall s per 240 frames | cpu % of one core |
| --- | --- | --- | --- |
| surfaces | 35.69 / 36.31 / 35.86 | 18.9 / 17.4 / 17.4 | 9 / 11 / 11 |
| typography | 3.68 / 3.06 / 3.35 | 10.3 / 7.5 / 7.5 | 13 / 16 / 18 |
| layout | 3.83 / 3.30 / 3.23 | 16.1 / 14.5 / 14.5 | 10 / 11 / 12 |

`gpu-capture.sh` on the lean host (`lean/{surfaces,typography,layout}/`):
`surfaces` 13.96 fps, `frameReady` median 46.3 ms; `typography` 34.8 fps and
`layout` 36.9 fps, median 16.8 and 16.7 ms with means of 35.7 and 52.6 ms. The
host draws only when a frame changes, so idle gaps enter its cadence; its own
`Timing` lines above are the measure for it.

**The lean host draws what the Unity painter refuses.** On `surfaces` that is
shadows, the backdrop blur, image fills and baked vector nodes (the Unity
`drew` line names 9 refused rects). So the two hosts' `surfaces` rows are
different work, and the 36 ms is not comparable to the Unity painter's
16.7 ms.

## 6. `FrameTimingManager` `gpuFrameTime` as the GPU instrument (#1451, D3) — `gputime/`, 2026-10-12

Verification step of the owner's 2026-10-11 ruling. Scratch APK
`apks/unity-gputime.apk` (sha256 `94e774b066e3…3a3bd6`), built from PR #1499's
head `c66c3a2` (worktree `p1488-gputime`) with two uncommitted edits:
`PlayerSettings.enableFrameTimingStats = true` in `unity/demo/DemoBuild.cs`,
and `Samples~/Showcase/GpuTimeProbe.cs`, which calls `CaptureFrameTimings()`
every frame and logs mean/min/max `gpuFrameTime` once per second. Device hash
matched. The phone had rebooted (clock at 2023-12-31, auto-rotate back on).
It was re-locked to portrait (`accelerometer_rotation 0`, `user_rotation 0`)
before this run. Player line: `drawable: 1080x2340 px`. **§2 and §4 were read at
2340x1080, so they were taken in landscape and are not on the same footing.**
One launch, `-renderer painter -pulse 0` (at rest), C key cycles the
renderer, PAGE_DOWN the scene. Each renderer and scene is read back from the
player's own `renderer:` and `drew` lines (`run2.log`; `run.log` is a first
pass with the labels lost, same numbers to 0.01 ms).

**The instrument works.** Non-zero on every frame (at most 1 zero in 61),
±0.1 ms within an arm, and it moves with load. Mean `gpuFrameTime`, ms:

| scene | painter | Canvas | floor (none) |
| --- | --- | --- | --- |
| surfaces | 12.52 (58 instances) | 2.94 (33 elements) | 1.20 |
| typography | 11.75 (393 instances) | 2.38 (16 elements) | 1.21 |
| layout | 11.31 (93 instances) | 3.68 (30 elements) | 1.20 |

`cpuFrameTime` reads 16.67 ms in every arm (the paced frame, not work).

**What it says.** Below the panel rate the instrument ranks the renderers, and
on every scene at rest the painter's GPU frame is 3-5x the Canvas's. Above
the floor: painter 10.1-11.3 ms, Canvas 1.2-2.5 ms. With this instrument, D1's
GPU clause (painter <= Canvas) fails on all three rest rows.
Not yet read: the transition state, and painter-only constructs the Canvas
does not draw (the element counts differ).

**Landscape re-take (owner's choice for the table), `run3-landscape.log`.**
Same APK and procedure, `user_rotation 1`, player line `drawable: 2340x1080 px`.
Mean `gpuFrameTime`, ms (portrait from above in brackets):

| scene | painter | Canvas | floor (none) | painter / Canvas |
| --- | --- | --- | --- | --- |
| surfaces | 11.07 (12.52), 88 instances (58) | 2.19 (2.94) | 0.69 (1.20) | 5.1x (4.3x) |
| typography | 7.50 (11.75), 393 instances | 1.64 (2.38) | 0.69 (1.21) | 4.6x (4.9x) |
| layout | 6.90 (11.31), 91 instances (93) | 2.18 (3.68) | 0.70 (1.20) | 3.2x (3.1x) |

The orientation changes the absolute numbers. The pixel count is the same, but
the document is framed to the drawable, so `surfaces` draws 88 instances instead
of 58, and every arm, the empty floor included, is cheaper in landscape. The
floor's 0.5 ms difference is not explained. The ranking does not change: the
painter is 3-5x the Canvas on every scene in both orientations.

## 7. Where the painter's GPU time goes — `diag/`, 2026-12-23

Question: which of `floor + F + I * instances + R * shaded_Mpx` explains the
painter's excess in section 6. Scratch worktree `p1488-diag` at `c66c3a2`.

- `apks/unity-diag.apk`, sha256 `0e7f6438…4aa8f`
  (`patches/p1488-diag-on-c66c3a2.patch`).
- `apks/unity-diag-const.apk`, sha256 `8fa8e79a…1e302`: the same plus
  `p1488-diag-const-on-c66c3a2.patch`. The `UnlitOverlay` and `Text` fragment
  stages, the two the ordered pass draws, return constant opaque magenta as
  their first statement. Blend state and vertex stage are unchanged.

Method: `diag/sweep.sh`. Physical size, `user_rotation 1`, every arm refused
unless the player's own lines say `drawable: 2340x1080`, `pulse: off`, the
wanted renderer and the wanted entry. Two rounds. Within a round the three
renderers alternate on each document; the const player is a separate launch,
after the main player in round 1 and before it in round 2, and round 2 visits
the entries in reverse. One reading is the mean of 13 or 14 one-second windows.
Installed hash compared before each of the four launches. Largest difference
between rounds 0.080 ms, so no third round. Zero readings: 157 of 65,193
frames; the worst arm 36 of 793 (4.5 %), excluded from the means.

### 7.1 Correction: the "whole-drawable" arms cover 49 % of the drawable

The documents were authored for 1.35 px per unit with a centred camera, the
mapping of section 4. Under `-renderer` the device draws a document at **1 px
per unit from the top left**. `diag/shots-main/` holds a screenshot of every arm
for both renderers: the full rect is 1520x810 px on S1, A1, A6, G1 and RR1. The
cause was not found; `FrameCamera` reads as if it would give 1.35.

The readings stand and the area is corrected: **1.2335 Mpx per layer** for the
painter (1521x811 with the antialiasing margin), 1.2312 for the Canvas.
Computing with the intended 2.5272 Mpx halves every R and leaves half of each
scene unexplained. N400 and E1 rects are 3x3 px, not 4x4.

### 7.2 Readings

`gpuFrameTime` in ms **above the floor**, round 1 / round 2. The floor is 0.694,
the mean of the 22 `-renderer none` readings (0.688 to 0.700). Absolute values
with the min and max of the windows: `diag/analyse.py`.

| arm | drew (painter) | rects / pieces | painter | painter-const | Canvas |
| --- | ---: | --- | --- | --- | --- |
| E0 | 0 | 1 / 1 | 0.00 / 0.00 | | 0.00 / 0.00 |
| E1 | 1 | 2 / 5 | 0.00 / 0.02 | | 0.01 / 0.03 |
| S1 | 1 | 2 / 1 | 2.42 / 2.42 | 0.31 / 0.32 | 0.33 / 0.31 |
| A1 | 1 | 2 / 2 | 2.39 / 2.42 | 0.31 / 0.29 | 0.34 / 0.34 |
| A6 | 6 | 7 / 7 | 12.82 / 12.90 | 1.85 / 1.86 | 1.88 / 1.89 |
| N400 | 400 | 401 / 401 | 0.06 / 0.09 | | 0.16 / 0.16 |
| G1 | 1 | 2 / 2 | 3.90 / 3.92 | 0.28 / 0.31 | 0.41 / 0.43 |
| RR1 | 1 | 2 / 2 | 2.54 / 2.54 | 0.31 / 0.30 | 0.35 / 0.31 |
| surfaces | 88 | | 10.38 / 10.38 | 1.06 / 1.09 | 1.50 / 1.49 |
| typography | 393 | | 6.75 / 6.81 | 0.80 / 0.81 | 0.94 / 0.92 |
| layout | 91 | | 6.20 / 6.20 | 0.80 / 0.81 | 1.49 / 1.49 |

RR1 is an added arm: A1 with a corner radius of 4, which leaves the shader's
early return for a square solid. T1 is `typography` itself, so no glyph rate is
derived. Occlusion cut only the unpainted root, so each arm drew what it names.

### 7.3 F, I and R (`diag/model.py`)

| term | from | painter | painter-const | Canvas |
| --- | --- | ---: | ---: | ---: |
| F, ms | E1 - floor | 0.01 | not run | 0.02 |
| I, us per instance | (N400 - E1) / 399 | 0.17 | not run | 0.34 |
| R opaque, ms/Mpx | (S1 - floor) / area | 1.96 | 0.26 | 0.26 |
| R blended | (A1 - floor) / area | 1.95 | 0.24 | 0.28 |
| R rounded | (RR1 - floor) / area | 2.06 | 0.25 | 0.27 |
| R gradient | (G1 - floor) / area | 3.17 | 0.24 | 0.34 |
| R, six layers | (A6 - floor) / 6 areas | 1.74 | 0.25 | 0.26 |

I includes the area of the small quads, so it is an upper bound. The painter's
second to sixth layers cost 1.70 ms/Mpx against 1.95 for the first. That 13 %
is not explained; the const and Canvas rows are linear.

### 7.4 Prediction for the scenes

Area: `crates/dashscene-gpu/tests/diag_area.rs` (the shaded-area instrument
split by kind), minus the kinds the Unity painter refuses (9 instances on
`surfaces`, which gives the player's 88). Rates: S1 for square solids, RR1 for
rounded solids, G1 for gradients. **Two rates are assumed, not measured**:
strokes take RR1's and glyphs take S1's.

| scene | Mpx | painter predicted | measured | explained | const predicted | measured |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| surfaces | 4.137 | 11.37 | 10.38 | 110 % | 1.05 | 1.07 |
| typography | 2.932 | 5.86 | 6.78 | 86 % | 0.80 | 0.80 |
| layout | 2.998 | 6.10 | 6.20 | 98 % | 0.77 | 0.80 |

The const prediction (A6's const rate) lands within 4 % on all three. That is a
separate check that the areas are right. The painter's misses are therefore in
its rates: +1.0 ms on `surfaces`, where the overlapping-layer discount above
would act, and -0.9 ms on `typography`, the scene with glyphs and clips, neither
of which has an arm. The assignment of the two misses is an inference.

### 7.5 Verdict

- **F: refuted as the cause.** One instance costs 0.01 ms above the floor. A
  fixed cost would have shown on E1.
- **I: refuted as the cause.** 400 instances cost 0.07 ms; the largest instance
  term in a scene is 0.07 ms of 6.78.
- **R: stands.** It would have been refuted by a small S1, by A6 not scaling
  with its layers, or by scenes far from area times rate. None occurred.
- **Within R, the fixed per-pixel path is refuted as the main cost.** Blend,
  target format, MSAA and depth are paid by a constant fragment too, and it costs
  0.25 ms/Mpx, the same as the Canvas. The fragment shader's own work is 87 % of
  a solid pixel, 92 % of a gradient pixel, and 90 / 88 / 87 % of the measured
  excess on `surfaces` / `typography` / `layout`.

*Inference:* the change the numbers point at is less work per fragment in
`DsShade`, on the path every kind takes. The rounded-corner path adds only
0.10 ms/Mpx to a square solid's 1.96, so distance-field arithmetic is a small
part. What the square solid still does is load the 80-byte `_DsInstances` row
per fragment, read `_DsPaints`, and compute one coverage. Loading the row once
in the vertex stage and passing the values as flat interpolants is the single
change to try first. **These arms do not separate the buffer reads from the
arithmetic**; a player with only that change on S1 and G1 would. The gradient
arm's further 1.11 ms/Mpx is the second target.

### 7.6 Observations

- URP as the player uses it (`[diag] urp asset`, `[diag] target`): render scale
  1, MSAA 1, HDR off, no depth or opaque texture, gamma colour space. Colour
  target R8G8B8A8_UNorm 2340x1080, depth D24_UNorm_S8_UInt.
- **No intermediate target.** The painter, the Canvas and the floor all draw
  with `backbuffer True`. The Canvas is `ScreenSpaceCamera`, in the same camera.
- The Canvas builds from an arbitrary document, so it ran on every arm.
- In the const player no fragment buffer read is reachable, so the compiler can
  remove them all (not checked in the compiled shader). The vertex stage still
  needs its `_DsInstances` and `_DsExtents` reads to place the quad.
- **The GPU clock was not read.** sysfs is denied to the shell, and `atrace` and
  `perfetto` returned no frequency event. If the clock falls under light load,
  the const and Canvas rates are overstated and the shader's share understated.
- The device-free estimate of 99 / 78 / 87 % used another instrument. These
  readings agree with its conclusion, not with its numbers.
- The first build failed on a non-public URP property in the scratch probe; the
  field was removed. `sweep-as-found.sh` is the script before the rotation wait
  and the `drawable:` refusal were added.
- The worktree still holds the constant-fragment edit. Reverse the const patch
  before reusing it.
