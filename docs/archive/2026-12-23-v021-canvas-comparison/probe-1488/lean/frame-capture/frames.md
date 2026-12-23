# Frame costs — Pixel 5 (redfin), Android 14 / API 34, device, release build

Device result. Name the device beside this table when it is recorded, and read `docs/design/android-toolchain.md` for what the adapter probe adds to it.

`paint` is this project's own instance packing, pure CPU. `submit` is the upload, the encode, the submit and the swapchain — named `submit` rather than `present` because `demo`'s desktop host prints `present` for paint plus present, and one word must not name two quantities. They are reported apart because they are different optimisation targets. `glyphs` is the glyph-quad count of the frame that **closed** the sample — a snapshot rather than a per-sample constant, since a scene whose text changes moves it: consecutive samples of `typography` reported 444 and 446. Read it as the order of magnitude the sample was drawing, never as a denominator exact for every frame in it.

Every row below was drawn at 2340x1080.

One row per reported sample of 240 **drawn** frames (`demo-android/src/timing.rs`). Rows are not averaged: the first sample of a scene carries pipeline warm-up, which reaches `max` and not `p50`.

`fps if unpaced` is **not the frame rate** — the loop is paced by vsync, and this is the rate the measured work alone would allow, which is what says how much headroom there is. `wall` is how long the 240 drawn frames took, and it exceeds 240 vsyncs whenever the scene idles between pulse phases: the loop skips a frame that would draw nothing.

| scene | extent | # | pid | frames | tick ms | paint mean | paint p50 | submit mean | p50 | p95 | max | glyphs | fps if unpaced | wall s | cpu % of one core |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | 2340x1080 | 1 | 15956 | 240 | 0.31 | 0.04 | 0.04 | 35.69 | 34.58 | 43.62 | 92.49 | 32 | 27.8 | 18.9 (open) | 9 |
| surfaces | 2340x1080 | 2 | 15956 | 240 | 0.30 | 0.04 | 0.04 | 36.31 | 35.36 | 43.68 | 89.65 | 32 | 27.3 | 17.4 | 11 |
| surfaces | 2340x1080 | 3 | 15956 | 240 | 0.30 | 0.04 | 0.04 | 35.86 | 34.62 | 43.54 | 95.66 | 32 | 27.6 | 17.4 | 11 |
| typography | 2340x1080 | 1 | 16354 | 240 | 0.43 | 0.10 | 0.10 | 3.68 | 2.37 | 6.94 | 131.35 | 443 | 238.0 | 10.3 (open) | 13 |
| typography | 2340x1080 | 2 | 16354 | 240 | 0.42 | 0.10 | 0.10 | 3.06 | 2.44 | 6.04 | 18.59 | 445 | 279.0 | 7.5 | 16 |
| typography | 2340x1080 | 3 | 16354 | 240 | 0.43 | 0.10 | 0.10 | 3.35 | 2.87 | 5.32 | 22.18 | 445 | 257.9 | 7.5 | 18 |
| layout | 2340x1080 | 1 | 16590 | 240 | 0.28 | 0.02 | 0.02 | 3.83 | 2.64 | 7.15 | 121.88 | 0 | 242.1 | 16.1 (open) | 10 |
| layout | 2340x1080 | 2 | 16590 | 240 | 0.28 | 0.02 | 0.02 | 3.30 | 2.78 | 7.30 | 22.47 | 0 | 277.7 | 14.5 | 11 |
| layout | 2340x1080 | 3 | 16590 | 240 | 0.28 | 0.02 | 0.02 | 3.23 | 2.88 | 5.44 | 23.21 | 0 | 283.2 | 14.5 | 12 |

CPU is `utime + stime` from `/proc/<pid>/stat` over the interval each sample covers, at 100 jiffies per second, as a percentage of one core — so a value above 100 is a process using more than one. `—` means the sampler was not running across that interval, which is not the same as an idle process. A `(open)` interval begins when the sampler started rather than at a sample boundary.

## Unreadable

None. Every `lean` line in these captures parsed whole.
