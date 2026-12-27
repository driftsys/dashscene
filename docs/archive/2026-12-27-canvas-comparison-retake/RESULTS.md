# The six-row retake on the Pixel 5 (story #1504, 2026-12-27): an interim reading for the owner's ruling

**This is an interim reading. It does not rule on the criterion of epic #1441.** "D1" is D1 of
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md` at `938c2275`.

- **GPU: by D1's text all six rows read "at or below the Canvas"**, if the panel-rate test is taken as passed. The
  differences of the means are 0.056 to 0.688 ms, and those of the single rounds 0.048 to 0.694 ms, all with the painter below.
- **CPU: with the brief's count, composed plus missed frames, the three rows in a transition read "below by more than the band"
  and the three at rest "no result". With the count of D1's tool, all six rows read "no result".**
- **D1's panel-rate test passes on all six rows by the histogram of the player's layer, in the 10 s window that D1 names. On four
  rows that pass is not established**: in five windows the layer's histogram had lost records, and the display's histogram of the
  same dump is above 1 % (section 3). Only `typography` at rest and `layout` in a transition pass by both; `surfaces` at rest is
  marginal (1.01 %). In the 25 s of the timed launches five rows fail by the layer's histogram and all six by the display's.
- **The primary CPU count is composed plus missed frames in all 30 launches**, because each log has the `timeRecords` line. The
  verdicts are the same with the composed frames and with the player's own count. With the layer's count, the one of D1's tool,
  the three transition rows become "no result".

## 1. The six rows

Milliseconds, means of six rounds. Band: the larger of the two spreads between rounds. Panel: D1's test over the 10 s window, and
the same limits over the 25 s of the timed launches.

| scene | state | GPU painter | GPU Canvas | difference | band | GPU reads | panel 10 s | panel 25 s | CPU painter | CPU Canvas | difference | band | CPU reads |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 2.032 | 2.115 | -0.083 | 0.022 | at or below | passes | FAILS | 7.217 | 7.190 | +0.027 | 0.194 | no result |
| surfaces | transition | 1.984 | 2.084 | -0.100 | 0.012 | at or below | passes | FAILS | 7.870 | 8.548 | -0.678 | 0.181 | below |
| typography | rest | 1.505 | 1.561 | -0.056 | 0.012 | at or below | passes | FAILS | 6.900 | 6.928 | -0.028 | 0.288 | no result |
| typography | transition | 1.498 | 1.601 | -0.103 | 0.044 | at or below | passes | FAILS | 7.573 | 7.935 | -0.362 | 0.163 | below |
| layout | rest | 1.459 | 2.124 | -0.665 | 0.010 | at or below | passes | FAILS | 6.640 | 6.782 | -0.142 | 0.285 | no result |
| layout | transition | 1.448 | 2.136 | -0.688 | 0.010 | at or below | passes | passes | 7.140 | 7.663 | -0.523 | 0.173 | below |


**GPU, each round**, `none` is the empty floor:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | mean | spread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 2.030 | 2.030 | 2.030 | 2.032 | 2.030 | 2.040 | 2.032 | 0.010 |
| surfaces | rest | canvas | 2.104 | 2.118 | 2.108 | 2.114 | 2.126 | 2.120 | 2.115 | 0.022 |
| surfaces | rest | none | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 | 0.010 |
| surfaces | transition | painter | 1.982 | 1.980 | 1.986 | 1.984 | 1.986 | 1.986 | 1.984 | 0.006 |
| surfaces | transition | canvas | 2.080 | 2.082 | 2.082 | 2.086 | 2.084 | 2.092 | 2.084 | 0.012 |
| typography | rest | painter | 1.512 | 1.500 | 1.502 | 1.500 | 1.512 | 1.506 | 1.505 | 0.012 |
| typography | rest | canvas | 1.560 | 1.560 | 1.560 | 1.564 | 1.566 | 1.558 | 1.561 | 0.008 |
| typography | rest | none | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 | 0.010 |
| typography | transition | painter | 1.478 | 1.478 | 1.522 | 1.516 | 1.518 | 1.478 | 1.498 | 0.044 |
| typography | transition | canvas | 1.596 | 1.604 | 1.598 | 1.606 | 1.604 | 1.600 | 1.601 | 0.010 |
| layout | rest | painter | 1.460 | 1.462 | 1.456 | 1.464 | 1.454 | 1.460 | 1.459 | 0.010 |
| layout | rest | canvas | 2.120 | 2.126 | 2.124 | 2.122 | 2.128 | 2.126 | 2.124 | 0.008 |
| layout | rest | none | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | 0.680 | 0.688 | 0.010 |
| layout | transition | painter | 1.448 | 1.450 | 1.446 | 1.448 | 1.446 | 1.450 | 1.448 | 0.004 |
| layout | transition | canvas | 2.130 | 2.138 | 2.130 | 2.140 | 2.140 | 2.138 | 2.136 | 0.010 |


**GPU, painter minus Canvas, each round**:

| scene | state | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | -0.074 | -0.088 | -0.078 | -0.082 | -0.096 | -0.080 |
| surfaces | transition | -0.098 | -0.102 | -0.096 | -0.102 | -0.098 | -0.106 |
| typography | rest | -0.048 | -0.060 | -0.058 | -0.064 | -0.054 | -0.052 |
| typography | transition | -0.118 | -0.126 | -0.076 | -0.090 | -0.086 | -0.122 |
| layout | rest | -0.660 | -0.664 | -0.668 | -0.658 | -0.674 | -0.666 |
| layout | transition | -0.682 | -0.688 | -0.684 | -0.692 | -0.694 | -0.688 |


**CPU, primary count, each round**:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | mean | spread |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 7.250 | 7.178 | 7.160 | 7.232 | 7.241 | 7.242 | 7.217 | 0.090 |
| surfaces | rest | canvas | 7.270 | 7.250 | 7.238 | 7.076 | 7.106 | 7.199 | 7.190 | 0.194 |
| surfaces | rest | none | 6.240 | 6.266 | 6.241 | 6.188 | 6.258 | 6.359 | 6.259 | 0.172 |
| surfaces | transition | painter | 7.849 | 7.757 | 7.880 | 7.868 | 7.938 | 7.925 | 7.870 | 0.181 |
| surfaces | transition | canvas | 8.587 | 8.544 | 8.639 | 8.489 | 8.501 | 8.527 | 8.548 | 0.151 |
| typography | rest | painter | 6.969 | 6.885 | 6.815 | 6.988 | 6.948 | 6.795 | 6.900 | 0.193 |
| typography | rest | canvas | 6.910 | 6.914 | 7.090 | 6.942 | 6.803 | 6.910 | 6.928 | 0.288 |
| typography | rest | none | 6.203 | 6.136 | 6.058 | 6.155 | 6.085 | 6.153 | 6.132 | 0.145 |
| typography | transition | painter | 7.655 | 7.572 | 7.527 | 7.642 | 7.545 | 7.496 | 7.573 | 0.160 |
| typography | transition | canvas | 7.955 | 7.832 | 7.994 | 7.923 | 7.944 | 7.959 | 7.935 | 0.163 |
| layout | rest | painter | 6.715 | 6.612 | 6.743 | 6.601 | 6.714 | 6.458 | 6.640 | 0.285 |
| layout | rest | canvas | 6.762 | 6.734 | 6.867 | 6.786 | 6.768 | 6.778 | 6.782 | 0.133 |
| layout | rest | none | 6.226 | 6.169 | 6.180 | 6.157 | 6.134 | 6.263 | 6.188 | 0.128 |
| layout | transition | painter | 7.221 | 7.048 | 7.171 | 7.131 | 7.214 | 7.055 | 7.140 | 0.173 |
| layout | transition | canvas | 7.731 | 7.589 | 7.705 | 7.634 | 7.676 | 7.643 | 7.663 | 0.142 |


**CPU, painter minus Canvas, each round**. At rest the sign changes between rounds on `surfaces` and `typography`; on `layout` the painter is below in six of six, inside the band:

| scene | state | r1 | r2 | r3 | r4 | r5 | r6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | -0.020 | -0.073 | -0.077 | +0.156 | +0.135 | +0.043 |
| surfaces | transition | -0.738 | -0.787 | -0.760 | -0.620 | -0.562 | -0.602 |
| typography | rest | +0.060 | -0.028 | -0.275 | +0.046 | +0.146 | -0.114 |
| typography | transition | -0.299 | -0.260 | -0.467 | -0.281 | -0.399 | -0.464 |
| layout | rest | -0.047 | -0.122 | -0.124 | -0.185 | -0.054 | -0.320 |
| layout | transition | -0.510 | -0.541 | -0.535 | -0.503 | -0.462 | -0.588 |


## 2. How it was taken

- **Player**: `main` at `938c2275`, no patch, `just unity-demo-android 6000.3.23f1 build`, release, not a development player,
  Vulkan, 2340x1080, rotated at physical size. APK sha256
  `744d1fda651200924babfa1fa519ce608bbec010ffd322cce86ba95182e59c8b`, checked after the install and before and after each launch.
- **Tools**: `measure/android/unity-frame-cost.sh` and `gpu-capture.sh`, unchanged. Six rounds of five cost launches and two
  cadence launches. `scripts/session.py` drives them, `scripts/read.py` reads them, `scripts/report.py` writes `tables.txt` and
  `scripts/extra.py` writes `extra.txt`. Rules: `RULES.md`, last changed at 07:14:31; the first launch after it was at 07:28:31.
- **GPU**: five consecutive windows of 240 frames per entry, after the first is dropped. No window was refused.
- **Where D1 and the brief differ, D1 was followed**:
  - The 10 s window of `gpu-capture.sh` decides the panel-rate test, because the budget record defines it there. The brief asks for
    the share in the timed launches; both are reported.
  - The `frameReady` cadence comes from separate launches, two a round (one a state), as D1's tool takes it. So the test and
    the GPU means of a round come from different launches of that round.
  - D1 asks for interleaved launches and not for a reversed order. The launches are reversed in even rounds, as the brief asks. The
    entries are in the player's fixed order, `surfaces`, `typography`, `layout`.
- The floor was taken once a round at rest; the tool takes it only there.
- Battery 21.4 to 23.7 C, thermal status 0 at every check, no pause, Wi-Fi off at every check. Values per launch: `session.log`.
  Clocks were not read.

**An earlier player was stopped.** The first build had one more log line, to report the draws (`patched/`, sha256
`5c6581756a2a5f94563f32bdb5dd687c72bcdf81d3b31e58503ecce4cdb7b15c`). That line made Unity log 72 keyword errors, so the
session stopped before any timing. By the controller's ruling it went on without a patch.

**Draws, from that patched build of the same painter source**: `surfaces` 19 (solid 5, stroke 5, linear 2, radial 2, angular 2,
diamond 1, general 2), `typography` 12 (general 7, solid 4, square 1), `layout` 4 (solid 2, square 1, stroke 1). The unpatched
player does not report draws.

**Pictures** (`pictures.txt`): 0 pixels differ on the three scenes, painter and Canvas, from the last session's; the painter's also
equal the patched build's. **Logs** (`extra.txt`): 51 device logs of the unpatched player, no shader, variant, keyword or pipeline
error of the player, and no Unity error line. Each log has error lines of the phone's graphics allocator: `AdrenoUtils` ("Unknown
Format 0"), `qdgralloc` ("No map for format") and `Gralloc4` (`isSupported` failed for the formats 59 and 56). The logs of the last
session's rounds have them too, and in round 1 at rest the number of each is the same for painter, Canvas and floor, in both sessions. The same search finds the 72 errors in the patched log. No validation layer was on.
**Refusals of the scenes** (D2 rule 6): 9 rects of `surfaces` on both sides, as before.

**Refused launches**, kept in `logs/refused/`, all by rule 4 (frames or seconds of an entry), each taken again at once:

| launch | reason | GPU | CPU, primary |
| --- | --- | --- | --- |
| `u-rest-painter-1` (untimed) | `typography`: 26.5 s, 1600 frames | 2.030 / 1.510 / 1.456 | 7.29 / 7.08 / 6.91 |
| `r2-rest-painter-1` | surfaces: 1551 + 14 frames; layout: 1584 + 10 frames | 2.028 / 1.500 / 1.460 | 7.07 / 6.61 / 6.71 |
| `r2-rest-painter-2` | typography: 1544 + 20 frames | 2.032 / 1.500 / 1.460 | 7.12 / 6.77 / 6.68 |

The refused launches of round 2 read a lower CPU on `typography` (6.61 and 6.77) than the accepted one (6.89). With either in its
place the row still reads "no result".

## 3. The panel rate

**10 s window, D1's test**: share of the intervals of the player's layer above 17 ms, %; in brackets the display's own histogram
from the same dump. `averageFPS` and dropped frames are inside the limits everywhere. The one failure is the floor, which no row
compares.

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | fps, least | dropped | test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 0.19 (0.17) | 0.00 (0.00) | 0.19 (0.17) | 0.21 (0.33) | 0.00 (0.00) | 0.00 (0.00) | 62.4 | 0 | passes |
| surfaces | rest | canvas | 0.00 (0.00) | 0.00 (0.00) | 0.74 (1.01) | 0.21 (0.16) | 0.00 (0.00) | 0.00 (0.00) | 62.0 | 0 | passes |
| surfaces | rest | none | 0.00 (0.00) | 0.00 (0.00) | 0.42 (0.67) | 0.00 (0.00) | 0.00 (0.15) | 0.19 (0.17) | 62.2 | 0 | passes |
| surfaces | transition | painter | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.49 (1.17) | 62.2 | 0 | passes |
| surfaces | transition | canvas | 0.00 (0.00) | 0.00 (0.00) | 0.49 (1.33) | 0.00 (0.00) | 0.19 (0.17) | 0.41 (0.65) | 62.2 | 0 | passes |
| surfaces | transition | none | 0.21 (0.17) | 0.21 (0.17) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.67) | 0.21 (0.17) | 62.4 | 0 | passes |
| typography | rest | painter | 0.42 (0.33) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 62.2 | 0 | passes |
| typography | rest | canvas | 0.19 (0.33) | 0.00 (0.00) | 0.19 (0.33) | 0.19 (0.17) | 0.19 (0.17) | 0.00 (0.00) | 62.4 | 0 | passes |
| typography | rest | none | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.17) | 1.19 (1.01) | 0.00 (0.00) | 61.7 | 0 | FAILS |
| typography | transition | painter | 0.00 (0.00) | 0.18 (0.17) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.74 (1.34) | 62.0 | 0 | passes |
| typography | transition | canvas | 0.21 (0.33) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.18 (0.16) | 0.37 (0.33) | 62.4 | 0 | passes |
| typography | transition | none | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.17) | 0.18 (0.16) | 0.00 (0.00) | 62.4 | 0 | passes |
| layout | rest | painter | 0.19 (0.33) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.17) | 0.19 (0.15) | 0.43 (0.33) | 62.2 | 0 | passes |
| layout | rest | canvas | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.33) | 0.29 (10.56) | 0.00 (0.00) | 0.00 (0.00) | 62.3 | 0 | passes |
| layout | rest | none | 0.21 (0.17) | 0.00 (0.00) | 0.17 (0.17) | 0.21 (0.33) | 0.21 (2.56) | 0.17 (0.46) | 62.4 | 0 | passes |
| layout | transition | painter | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.17) | 62.4 | 0 | passes |
| layout | transition | canvas | 0.00 (0.00) | 0.19 (0.17) | 0.17 (0.17) | 0.00 (0.00) | 0.00 (0.00) | 0.19 (0.17) | 62.4 | 0 | passes |
| layout | transition | none | 0.21 (0.33) | 0.21 (0.16) | 0.00 (0.00) | 0.18 (0.16) | 0.42 (0.50) | 0.19 (0.17) | 62.2 | 0 | passes |


**The layer's histogram is incomplete.** The compositor loses about 65 records with each `timeRecords` line, so a 10 s window holds
337 to 647 intervals of about 600. The display's histogram counts nearly every composed frame. D1 names the
player's surface, so the layer's histogram decides here.

**The records were lost only in windows with missed frames** (`scripts/review.py`, `review.txt`). Of the 72 painter and Canvas
windows, 33 lost records, about 65 or a multiple of it, and all 33 had missed frames. Six more windows had missed frames and lost
none. In the 33 windows without a missed frame the layer's count is 2 or 3 below the composed frames, which is its usual
difference. So the histogram is short where long intervals are to be expected. In five windows, on four rows, the display's
histogram is above 1 %, and **the pass is not established there**:

| row | window | layer, above 17 ms | display, above 17 ms |
| --- | --- | --- | --- |
| `surfaces` rest | Canvas r3 | 3 of 405 | 6 of 597 (1.01 %, marginal) |
| `surfaces` transition | Canvas r3 | 2 of 411 | 8 of 600 (1.33 %) |
| `surfaces` transition | painter r6 | 2 of 409 | 7 of 597 (1.17 %) |
| `typography` transition | painter r6 | 3 of 405 | 8 of 595 (1.34 %) |
| `layout` rest | Canvas r4 | 1 of 345 | 58 of 549 (10.56 %) |

Only `typography` at rest and `layout` in a transition pass by both histograms.

**25 s of the timed launches**, the same limits (these are the launches the GPU and CPU means come from):

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | fps, least | dropped | test |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 0.23 (0.53) | 0.85 (0.92) | 0.30 (0.26) | 0.67 (0.80) | 0.32 (1.34) | 2.50 (5.74) | 60.9 | 0 | FAILS |
| surfaces | rest | canvas | 0.07 (0.07) | 0.22 (0.20) | 0.32 (0.26) | 0.54 (1.41) | 1.63 (3.57) | 1.27 (2.43) | 61.4 | 0 | FAILS |
| surfaces | rest | none | 0.33 (0.33) | 0.21 (0.20) | 0.23 (0.33) | 1.18 (1.92) | 0.97 (1.54) | 28.57 (88.70) | 47.9 | 0 | FAILS |
| surfaces | transition | painter | 0.32 (0.53) | 0.21 (0.32) | 0.23 (0.26) | 0.51 (0.40) | 0.53 (0.60) | 1.53 (2.79) | 61.5 | 0 | FAILS |
| surfaces | transition | canvas | 0.39 (0.46) | 0.22 (0.78) | 0.14 (0.13) | 0.30 (0.40) | 0.32 (0.60) | 1.28 (2.37) | 61.7 | 0 | FAILS |
| typography | rest | painter | 0.24 (0.46) | 0.94 (0.91) | 0.28 (0.33) | 0.51 (0.60) | 0.63 (0.60) | 1.81 (2.37) | 61.1 | 0 | FAILS |
| typography | rest | canvas | 0.30 (0.33) | 0.21 (0.20) | 0.39 (0.46) | 0.62 (1.33) | 1.40 (1.75) | 1.08 (1.61) | 61.5 | 0 | FAILS |
| typography | rest | none | 0.23 (0.20) | 0.31 (0.65) | 0.22 (0.26) | 0.52 (0.73) | 0.51 (0.39) | 6.45 (78.66) | 58.5 | 0 | FAILS |
| typography | transition | painter | 0.56 (0.59) | 0.57 (0.46) | 0.50 (1.52) | 0.30 (0.33) | 0.67 (1.86) | 1.09 (0.94) | 61.6 | 0 | FAILS |
| typography | transition | canvas | 0.14 (0.13) | 0.49 (1.17) | 0.22 (0.20) | 0.30 (0.40) | 0.85 (0.86) | 0.42 (0.73) | 61.9 | 0 | passes |
| layout | rest | painter | 0.00 (0.00) | 0.43 (1.04) | 0.07 (0.06) | 0.42 (1.28) | 0.24 (0.26) | 1.06 (2.37) | 61.8 | 0 | FAILS |
| layout | rest | canvas | 0.32 (0.26) | 0.58 (0.97) | 0.15 (0.26) | 0.90 (1.61) | 1.27 (2.23) | 0.87 (2.78) | 61.7 | 0 | FAILS |
| layout | rest | none | 0.23 (1.07) | 0.21 (0.26) | 0.24 (0.20) | 0.52 (0.73) | 0.61 (0.94) | 6.45 (80.62) | 58.5 | 0 | FAILS |
| layout | transition | painter | 0.22 (0.26) | 0.42 (0.52) | 0.22 (0.20) | 0.32 (0.27) | 0.65 (0.65) | 0.81 (1.20) | 62.0 | 0 | passes |
| layout | transition | canvas | 0.07 (0.07) | 0.50 (0.39) | 0.00 (0.00) | 0.32 (0.26) | 0.66 (0.80) | 0.66 (1.00) | 62.1 | 0 | passes |


- By the layer's histogram five rows fail in the 25 s and `layout` in a transition passes; every failure of the painter or the Canvas
  is then in rounds 5 and 6. **By the display's histogram all six rows are above 1 %**, `layout` in a transition in one launch
  (painter r6, 1.20), and rounds 2 to 4 have failures too.
- **In the timed launches the compositor misses more frames in the later rounds**: 34, 60, 35, 52, 78 and 223 by round for the
  painter and 17, 56, 19, 77, 141 and 161 for the Canvas, all entries together. The 10 s windows show no steady growth (painter 8,
  1, 4, 6, 2, 21; Canvas 6, 4, 20, 63, 4, 6). By entry in the timed launches: 0 to 22 an entry in rounds 1 to 3, 9 to 81 in round 6, and 673 to
  715 in round 6's floor. Wi-Fi was off throughout, so Wi-Fi on is not needed for it. The game
  service's session line is in all 30 logs, the first rounds included. The cause is not known.
- Over only the rounds in which both renderers pass in the 25 s by the layer's histogram, all twelve readings of section 1 are the same (`extra.txt`).

**The cadence**, taken in every round. It decides only if a row fails the panel-rate test:

| scene | state | painter | Canvas | difference | band | reads | painter rounds | Canvas rounds | least rows |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | 16.754 | 16.799 | -0.045 | 0.276 | at or below | 16.93 16.66 16.67 16.67 16.80 16.80 | 16.66 16.67 16.80 16.93 16.80 16.94 | 127 |
| surfaces | transition | 16.821 | 16.776 | +0.045 | 0.273 | above, no result | 16.93 16.80 16.79 16.80 16.80 16.80 | 16.80 16.94 16.66 16.80 16.80 16.66 | 127 |
| typography | rest | 16.751 | 16.886 | -0.134 | 0.527 | at or below | 16.93 16.67 16.66 16.79 16.79 16.66 | 16.93 16.93 17.19 16.80 16.80 16.67 | 126 |
| typography | transition | 16.777 | 16.703 | +0.074 | 0.305 | above, no result | 16.80 16.67 16.66 16.80 16.94 16.80 | 16.50 16.80 16.79 16.66 16.80 16.66 | 126 |
| layout | rest | 16.737 | 16.827 | -0.090 | 0.305 | at or below | 16.66 16.80 16.97 16.66 16.66 16.67 | 16.80 16.93 16.67 16.97 16.80 16.80 | 127 |
| layout | transition | 16.798 | 16.803 | -0.005 | 0.263 | at or below | 16.80 16.93 16.80 16.67 16.80 16.80 | 16.67 16.79 16.92 16.80 16.84 16.80 | 126 |


## 4. CPU under every count

`sum` is composed plus missed frames. It is the primary count here in every launch.

| scene | state | count | painter | Canvas | difference | band | reads |
| --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | primary | 7.217 | 7.190 | +0.027 | 0.194 | no result |
| surfaces | rest | layer | 11.216 | 10.397 | +0.819 | 12.818 | no result |
| surfaces | rest | composed | 7.330 | 7.283 | +0.047 | 0.478 | no result |
| surfaces | rest | sum | 7.217 | 7.190 | +0.027 | 0.194 | no result |
| surfaces | rest | player | 7.216 | 7.188 | +0.029 | 0.194 | no result |
| surfaces | transition | primary | 7.870 | 8.548 | -0.678 | 0.181 | below |
| surfaces | transition | layer | 10.742 | 10.970 | -0.227 | 8.197 | no result |
| surfaces | transition | composed | 7.932 | 8.614 | -0.682 | 0.380 | below |
| surfaces | transition | sum | 7.870 | 8.548 | -0.678 | 0.181 | below |
| surfaces | transition | player | 7.869 | 8.547 | -0.678 | 0.181 | below |
| typography | rest | primary | 6.900 | 6.928 | -0.028 | 0.288 | no result |
| typography | rest | layer | 9.946 | 9.664 | +0.282 | 6.976 | no result |
| typography | rest | composed | 6.956 | 6.989 | -0.033 | 0.201 | no result |
| typography | rest | sum | 6.900 | 6.928 | -0.028 | 0.288 | no result |
| typography | rest | player | 6.884 | 6.920 | -0.036 | 0.287 | no result |
| typography | transition | primary | 7.573 | 7.935 | -0.362 | 0.163 | below |
| typography | transition | layer | 10.385 | 9.636 | +0.750 | 3.574 | no result |
| typography | transition | composed | 7.639 | 7.974 | -0.335 | 0.135 | below |
| typography | transition | sum | 7.573 | 7.935 | -0.362 | 0.163 | below |
| typography | transition | player | 7.555 | 7.922 | -0.367 | 0.165 | below |
| layout | rest | primary | 6.640 | 6.782 | -0.142 | 0.285 | no result |
| layout | rest | layer | 8.450 | 10.333 | -1.884 | 5.120 | no result |
| layout | rest | composed | 6.696 | 6.876 | -0.180 | 0.186 | no result |
| layout | rest | sum | 6.640 | 6.782 | -0.142 | 0.285 | no result |
| layout | rest | player | 6.641 | 6.783 | -0.143 | 0.286 | no result |
| layout | transition | primary | 7.140 | 7.663 | -0.523 | 0.173 | below |
| layout | transition | layer | 9.131 | 9.483 | -0.352 | 3.339 | no result |
| layout | transition | composed | 7.177 | 7.694 | -0.518 | 0.168 | below |
| layout | transition | sum | 7.140 | 7.663 | -0.523 | 0.173 | below |
| layout | transition | player | 7.140 | 7.663 | -0.523 | 0.169 | below |


With the composed frames `layout` at rest is -0.180 against a band of 0.186: no result, by 0.006 ms.

The layer's count holds 520 to 1525 of about 1515 frames, so its bands of 3.3 to 12.8 ms show the loss and not the renderers.
Frames of each launch: `tables.txt`, last table.

## 5. Unread GPU frames

Of the 1200 counted frames of an entry, each round:

| scene | state | renderer | r1 | r2 | r3 | r4 | r5 | r6 | counted a round |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | painter | 0 | 0 | 0 | 0 | 0 | 0 | 1200 |
| surfaces | rest | canvas | 0 | 0 | 0 | 0 | 0 | 0 | 1200 |
| surfaces | rest | none | 235 | 0 | 248 | 0 | 265 | 0 | 1200 |
| surfaces | transition | painter | 0 | 0 | 0 | 0 | 0 | 0 | 1200 |
| surfaces | transition | canvas | 0 | 0 | 0 | 0 | 0 | 0 | 1200 |
| typography | rest | painter | 252 | 0 | 0 | 0 | 269 | 0 | 1200 |
| typography | rest | canvas | 230 | 280 | 199 | 259 | 261 | 262 | 1200 |
| typography | rest | none | 236 | 0 | 253 | 0 | 278 | 0 | 1200 |
| typography | transition | painter | 0 | 0 | 248 | 265 | 259 | 0 | 1200 |
| typography | transition | canvas | 232 | 241 | 236 | 253 | 267 | 262 | 1200 |
| layout | rest | painter | 218 | 262 | 238 | 270 | 247 | 226 | 1200 |
| layout | rest | canvas | 236 | 283 | 285 | 261 | 270 | 281 | 1200 |
| layout | rest | none | 203 | 0 | 227 | 0 | 276 | 0 | 1200 |
| layout | transition | painter | 273 | 263 | 259 | 258 | 270 | 247 | 1200 |
| layout | transition | canvas | 265 | 272 | 244 | 298 | 284 | 287 | 1200 |


Restricted to rounds without them:

| scene | state | painter rounds | Canvas rounds | painter | Canvas | difference | rounds where both have none | paired difference |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| surfaces | rest | [1, 2, 3, 4, 5, 6] | [1, 2, 3, 4, 5, 6] | 2.032 | 2.115 | -0.083 | [1, 2, 3, 4, 5, 6] | -0.083 |
| surfaces | transition | [1, 2, 3, 4, 5, 6] | [1, 2, 3, 4, 5, 6] | 1.984 | 2.084 | -0.100 | [1, 2, 3, 4, 5, 6] | -0.100 |
| typography | rest | [2, 3, 4, 6] | none | none | none | none | none | none |
| typography | transition | [1, 2, 6] | none | none | none | none | none | none |
| layout | rest | none | none | none | none | none | none | none |
| layout | transition | none | none | none | none | none | none | none |


**The restricted comparison exists for `surfaces` only**, and there nothing changes. On `typography` every Canvas round has unread
frames, and on `layout` every round of both. `typography` in a transition has painter rounds of two kinds: 1.478 without unread
frames and 1.516 to 1.522 with them, against 1.596 to 1.606 for the Canvas. The painter is below in both. The cause is not known.

## 6. The phone

Found: Wi-Fi 0, zen 0, auto-rotate 0, rotation 0, 1080x2340, step 2a's APK (`c9c187ba...`). Left the same, that APK installed again
and its hash checked (`phone-as-found.txt`, `phone-as-left.txt`). The device log was cleared. The scratch worktree
`dashscene-worktrees/p1504-retake` is clean and left in place.

## 7. What the owner has to rule on

1. **CPU at rest has no result on the three scenes**: `surfaces` +0.027 ms (band 0.194), `typography` -0.028 (0.288), `layout` -0.142
   (0.285). D1 requires "lower" and gives neither a pass nor a failure here.
2. **The CPU count.** With the brief's count the transition rows read "below" (-0.678, -0.362, -0.523; bands 0.181, 0.163, 0.173);
   with the count of D1's tool all six rows read "no result". Composed plus missed also counts refreshes at which nothing was
   composed, so it is not a count of presented frames, which D1 asks for. The composed frames alone give the same verdicts as the
   brief's count.
3. **Whether the panel-rate pass stands.** What bears on it:
   - By D1's window and the player's layer, every row passes. The layer lost records only in windows with missed frames, so the
     histogram is least complete where the test matters. By the display's histogram four rows are above 1 % in the 10 s.
   - In the 25 s of the timed launches five rows fail by the layer's histogram, and all six are above 1 % by the display's.
   - D1 says that its panel-rate rule was never put to the owner: "The other rules here, among them the interleaving, the window
     selection and the panel-rate test, were not put to the owner." (D1, "How the `gpuFrameTime` comparison is taken, ruled
     2026-12-23", first paragraph.)
   - If the test is held to fail, the `frameReady` cadence compares the row. `surfaces` in a transition (+0.045, band 0.273) and
     `typography` in a transition (+0.074, band 0.305) then read "no result". `surfaces` at rest (-0.045), `typography` at rest
     (-0.134), `layout` at rest (-0.090) and `layout` in a transition (-0.005) read "at or below".

## Measured

- Every number above, on one phone, with one APK, in one session of six rounds.
- The painter's GPU mean is below the Canvas's in each of the 36 pairs of rounds.
- The compositor lost layer records in every timed launch, and missed more frames in the later rounds of those launches.

## Inferred

- That composed plus missed is a usable count: it is within 5 frames of the player's own count in every entry. This is weak support,
  because D1 rejects the player's count as the source: drawn and presented frames can differ.
- That the draws of the unpatched player are those of the patched one: the painter's source and the pictures are equal.
- That a lost batch of records also takes intervals out of the layer's histogram: from its smaller number of intervals.

## Not verified

- Why the compositor misses frames, why that grows in the timed launches, and why some entries have unread GPU frames.
- The clocks of the GPU and the CPU, and whether they were equal for the two renderers.
- Which share the 10 s windows would have with a complete layer histogram.
- Vulkan validation, and any other phone.
