# Story #1451: the Unity painter beside a faithful Canvas, Pixel 5, 2026-12-23

## 1. Provenance

    commit    e64fdd0 (PR #1502), tree clean before and after every round
    APK       apks/unity-e64fdd0.apk, built from that commit by
              `just unity-demo-android 6000.3.23f1 build`
    sha256    601d6fd67190a6d17c70c713d7fe8517015f454cc8d4b0a100decf37e8a470db
              equal to the installed base.apk before and after each round and take
    device    Pixel 5, 11181FDD4002MY, Android 14, Adreno 620, Vulkan, rung RawBuffer
    display   physical size, user_rotation 1, auto-rotate off (DS_DISPLAY=rotate);
              every reading reports 2340x1080; 60 Hz mode
    date      2026-12-23, 20:59 to 22:13 CET (the device clock says 2024-01-01)
    Unity     6000.3.23f1
    thermal   status 0 and battery 24.0 to 25.8 C at every launch
    commands  README.md

Three rounds. Each `r<N>/` round has six launches, one sweep each, with the
renderer and state order changed by round (`round.sh`). Each `c<N>/` take has two
launches, one per state, each holding all three renderers (`cadence.sh`).

**"During a transition" is `-pulse 0.5`, and the decision record names no
value.** The record asks for a spring in flight; the player's source says any
period shorter than the settle, about 1.5 s, holds that. 0.5 is the value in the
script's own test and in the earlier probes. Check: in every transition launch
the player drew 240 frames per 4.0 s in each counted window, so no window
settled.

**The floor is always at rest.** `-renderer none` draws no frame, so the script
takes it only with `-pulse 0`. The rows marked `transition | none` are a second
at-rest floor reading, launched beside the transition runs.

## 2. The readings

A GPU per-round mean leaves out the first window of the entry and averages the
five after it. Unread frames were kept in the table as a share.

### GPU time (`gpuFrameTime`), ms

| scene | state | renderer | r1 | r2 | r3 | mean | windows counted | unread % | dumps |
|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 11.100 | 11.074 | 11.104 | 11.093 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| surfaces | rest | canvas | 2.176 | 2.190 | 2.182 | 2.183 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-canvas/` |
| surfaces | rest | none | 0.688 | 0.690 | 0.688 | 0.689 | 5/5/5 | 0.6 / 0.3 / 0.3 | `r{1,2,3}/rest-none/` |
| surfaces | transition | painter | 10.922 | 10.916 | 10.912 | 10.917 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| surfaces | transition | canvas | 2.168 | 2.164 | 2.158 | 2.163 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-canvas/` |
| surfaces | transition | none | 0.688 | 0.692 | 0.690 | 0.690 | 5/5/5 | 0.8 / 0.4 / 0.9 | `r{1,2,3}/transition-none/` |
| typography | rest | painter | 7.480 | 7.482 | 7.454 | 7.472 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| typography | rest | canvas | 1.630 | 1.630 | 1.610 | 1.623 | 5/5/5 | 3.3 / 5.5 / 3.5 | `r{1,2,3}/rest-canvas/` |
| typography | rest | none | 0.690 | 0.690 | 0.690 | 0.690 | 5/5/5 | 1.2 / 0.8 / 0.7 | `r{1,2,3}/rest-none/` |
| typography | transition | painter | 7.522 | 7.520 | 7.494 | 7.512 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| typography | transition | canvas | 1.660 | 1.662 | 1.632 | 1.651 | 5/5/5 | 8.9 / 13.3 / 15.9 | `r{1,2,3}/transition-canvas/` |
| typography | transition | none | 0.690 | 0.692 | 0.690 | 0.691 | 5/5/5 | 0.5 / 0.2 / 0.4 | `r{1,2,3}/transition-none/` |
| layout | rest | painter | 6.900 | 6.900 | 6.900 | 6.900 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/rest-painter/` |
| layout | rest | canvas | 2.174 | 2.176 | 2.182 | 2.177 | 5/5/5 | 2.1 / 2.9 / 2.1 | `r{1,2,3}/rest-canvas/` |
| layout | rest | none | 0.688 | 0.690 | 0.690 | 0.689 | 5/5/5 | 0.8 / 0.6 / 0.5 | `r{1,2,3}/rest-none/` |
| layout | transition | painter | 6.852 | 6.854 | 6.850 | 6.852 | 5/5/5 | 0.0 / 0.0 / 0.0 | `r{1,2,3}/transition-painter/` |
| layout | transition | canvas | 2.186 | 2.184 | 2.188 | 2.186 | 5/5/5 | 5.5 / 5.2 / 11.3 | `r{1,2,3}/transition-canvas/` |
| layout | transition | none | 0.690 | 0.690 | 0.692 | 0.691 | 5/5/5 | 0.8 / 0.4 / 0.8 | `r{1,2,3}/transition-none/` |

### Compositor, 10 s window: panel-rate test and `frameReady` cadence

| scene | state | renderer | averageFPS | dropped | >17 ms / intervals (histogram) | >17.0 ms / intervals (`--latency`) | latency rows | frameReady mean ms | met | dumps |
|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 607 | 0 of 125 / 1 of 126 / 0 of 125 | 126 / 127 / 126 | 16.80 / 16.64 / 16.68 | yes / yes / yes | `c{1,2,3}/rest/surfaces-painter/` |
| surfaces | rest | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.67 / 16.66 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/surfaces-canvas/` |
| surfaces | rest | none | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 126 / 0 of 125 | 127 / 127 / 126 | 16.66 / 16.66 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/surfaces-none/` |
| surfaces | transition | painter | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.80 / 16.64 / 16.68 | yes / yes / yes | `c{1,2,3}/transition/surfaces-painter/` |
| surfaces | transition | canvas | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 601 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 126 | 126 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/surfaces-canvas/` |
| surfaces | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/surfaces-none/` |
| typography | rest | painter | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 603 / 0 of 603 | 0 of 126 / 0 of 126 / 0 of 126 | 127 / 127 / 127 | 16.65 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-painter/` |
| typography | rest | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-canvas/` |
| typography | rest | none | 62.50 / 62.50 / 62.49 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/typography-none/` |
| typography | transition | painter | 62.50 / 62.49 / 62.49 | 0 / 0 / 0 | 0 of 602 / 0 of 601 / 0 of 601 | 0 of 125 / 1 of 125 / 0 of 126 | 126 / 126 / 127 | 16.65 / 16.64 / 16.80 | yes / yes / yes | `c{1,2,3}/transition/typography-painter/` |
| typography | transition | canvas | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 125 | 127 / 126 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/typography-canvas/` |
| typography | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 1 of 126 | 127 / 126 / 127 | 16.67 / 16.67 / 16.64 | yes / yes / yes | `c{1,2,3}/transition/typography-none/` |
| layout | rest | painter | 62.50 / 62.49 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 126 / 0 of 125 | 127 / 127 / 126 | 16.67 / 16.83 / 16.82 | yes / yes / yes | `c{1,2,3}/rest/layout-painter/` |
| layout | rest | canvas | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 602 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.66 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/layout-canvas/` |
| layout | rest | none | 62.49 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 601 / 0 of 601 | 0 of 125 / 0 of 126 / 0 of 125 | 126 / 127 / 126 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/rest/layout-none/` |
| layout | transition | painter | 62.49 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 602 / 0 of 602 / 0 of 601 | 0 of 125 / 0 of 125 / 0 of 125 | 126 / 126 / 126 | 16.82 / 16.81 / 16.81 | yes / yes / yes | `c{1,2,3}/transition/layout-painter/` |
| layout | transition | canvas | 62.50 / 62.50 / 62.49 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 125 / 0 of 126 | 127 / 126 / 127 | 16.67 / 16.67 / 16.67 | yes / yes / yes | `c{1,2,3}/transition/layout-canvas/` |
| layout | transition | none | 62.50 / 62.50 / 62.50 | 0 / 0 / 0 | 0 of 601 / 0 of 602 / 0 of 601 | 0 of 126 / 0 of 126 / 1 of 125 | 127 / 127 / 126 | 16.67 / 16.67 / 16.81 | yes / yes / yes | `c{1,2,3}/transition/layout-none/` |

### Process CPU per presented frame, ms

| scene | state | renderer | r1 | r2 | r3 | mean | spread | cpu % of one core | presented / dropped | drawn (player) |
|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | painter | 6.28 | 6.16 | 6.18 | 6.21 | 0.12 | 38 / 37 / 37 | 1505/0, 1505/0, 1507/0 | 0 / 0 / 0 |
| surfaces | rest | canvas | 7.08 | 7.19 | 7.21 | 7.16 | 0.13 | 43 / 43 / 43 | 1505/0, 1506/0, 1512/0 | 0 / 0 / 0 |
| surfaces | rest | none | 6.51 | 6.46 | 6.44 | 6.47 | 0.07 | 39 / 39 / 39 | 1507/0, 1508/0, 1506/0 | 0 / 0 / 0 |
| surfaces | transition | painter | 6.71 | 6.80 | 6.78 | 6.76 | 0.09 | 40 / 41 / 41 | 1506/0, 1507/0, 1506/0 | 1440 / 1440 / 1440 |
| surfaces | transition | canvas | 8.52 | 8.46 | 8.53 | 8.50 | 0.07 | 51 / 51 / 51 | 1507/0, 1507/0, 1508/0 | 1440 / 1440 / 1440 |
| surfaces | transition | none | 6.46 | 6.50 | 6.44 | 6.47 | 0.06 | 39 / 39 / 39 | 1508/0, 1506/0, 1504/0 | 0 / 0 / 0 |
| typography | rest | painter | 6.99 | 7.08 | 6.98 | 7.02 | 0.10 | 42 / 43 / 42 | 1507/0, 1510/0, 1509/0 | 0 / 0 / 0 |
| typography | rest | canvas | 7.12 | 7.01 | 7.07 | 7.07 | 0.11 | 43 / 42 / 43 | 1508/0, 1508/0, 1510/0 | 0 / 0 / 0 |
| typography | rest | none | 6.30 | 6.67 | 6.34 | 6.44 | 0.37 | 38 / 38 / 38 | 1510/0, 1443/0, 1509/0 | 0 / 0 / 0 |
| typography | transition | painter | 7.72 | 7.75 | 7.66 | 7.71 | 0.09 | 46 / 47 / 46 | 1507/0, 1507/0, 1513/0 | 1440 / 1440 / 1440 |
| typography | transition | canvas | 8.32 | 8.22 | 7.98 | 8.17 | 0.34 | 50 / 50 / 48 | 1508/0, 1509/0, 1506/0 | 1440 / 1440 / 1440 |
| typography | transition | none | 6.33 | 6.41 | 6.37 | 6.37 | 0.08 | 38 / 39 / 38 | 1511/0, 1510/0, 1509/0 | 0 / 0 / 0 |
| layout | rest | painter | 6.82 | 6.84 | 6.82 | 6.83 | 0.02 | 41 / 41 / 41 | 1507/0, 1508/0, 1507/0 | 0 / 0 / 0 |
| layout | rest | canvas | 6.68 | 6.75 | 6.79 | 6.74 | 0.11 | 40 / 41 / 41 | 1510/0, 1508/0, 1510/0 | 0 / 0 / 0 |
| layout | rest | none | 6.36 | 6.39 | 6.32 | 6.36 | 0.07 | 38 / 38 / 38 | 1511/0, 1511/0, 1511/0 | 0 / 0 / 0 |
| layout | transition | painter | 7.32 | 7.37 | 7.29 | 7.33 | 0.08 | 44 / 44 / 44 | 1508/0, 1508/0, 1509/0 | 1440 / 1440 / 1440 |
| layout | transition | canvas | 7.92 | 7.88 | 7.78 | 7.86 | 0.14 | 48 / 48 / 47 | 1510/0, 1511/0, 1509/0 | 1440 / 1440 / 1440 |
| layout | transition | none | 6.38 | 6.37 | 6.34 | 6.36 | 0.04 | 38 / 38 / 38 | 1510/0, 1508/0, 1510/0 | 0 / 0 / 0 |

### Main-thread time in transition (wall, `unity-threads.md`), ms, first window left out

| scene | renderer | mean per round | p50 | p95 | max |
|---|---|---|---|---|---|
| surfaces | painter | 16.65 / 16.65 / 16.66 | 16.65 / 16.66 / 16.64 | 17.37 / 17.35 / 17.38 | 18.14 / 18.32 / 18.77 |
| surfaces | canvas | 16.65 / 16.65 / 16.65 | 16.66 / 16.70 / 16.69 | 17.34 / 17.61 / 17.68 | 18.46 / 18.73 / 18.29 |
| typography | painter | 16.65 / 16.65 / 16.65 | 16.66 / 16.66 / 16.66 | 17.25 / 17.19 / 17.19 | 18.92 / 19.34 / 18.36 |
| typography | canvas | 16.65 / 16.65 / 16.65 | 16.64 / 16.65 / 16.64 | 17.21 / 17.16 / 17.26 | 18.13 / 18.09 / 18.03 |
| layout | painter | 16.65 / 16.65 / 16.65 | 16.66 / 16.65 / 16.66 | 17.20 / 17.13 / 17.16 | 18.30 / 18.44 / 18.48 |
| layout | canvas | 16.65 / 16.65 / 16.65 | 16.65 / 16.66 / 16.66 | 17.20 / 17.23 / 17.22 | 17.70 / 18.13 / 18.04 |

## 3. Verdicts

The band is the larger of the two renderers' spreads, maximum minus minimum of
the per-round means. It applies to the GPU side only: the record gives no band
for the CPU side, so the CPU column compares the means.


| scene | state | GPU instrument | painter | Canvas | difference | band | GPU | CPU painter | CPU Canvas | difference | CPU per frame |
|---|---|---|---|---|---|---|---|---|---|---|---|
| surfaces | rest | gpuFrameTime | 11.093 | 2.183 | +8.910 | 0.030 | FAIL | 6.21 | 7.16 | -0.95 | lower |
| surfaces | transition | gpuFrameTime | 10.917 | 2.163 | +8.753 | 0.010 | FAIL | 6.76 | 8.50 | -1.74 | lower |
| typography | rest | gpuFrameTime | 7.472 | 1.623 | +5.849 | 0.028 | FAIL | 7.02 | 7.07 | -0.05 | lower |
| typography | transition | gpuFrameTime | 7.512 | 1.651 | +5.861 | 0.030 | FAIL | 7.71 | 8.17 | -0.46 | lower |
| layout | rest | gpuFrameTime | 6.900 | 2.177 | +4.723 | 0.008 | FAIL | 6.83 | 6.74 | +0.09 | NOT lower |
| layout | transition | gpuFrameTime | 6.852 | 2.186 | +4.666 | 0.004 | FAIL | 7.33 | 7.86 | -0.53 | lower |

**GPU: 0 pass, 6 fail, 0 not a result.** Both renderers met the panel-rate test
in all three takes of every row (averageFPS 62.49 to 62.50, 0 dropped, 0
intervals above 17 ms in the compositor's histogram), so `gpuFrameTime` is the
comparison everywhere. The smallest excess, 4.666 ms, is more than 1000 times
its band. By ratio the painter takes 3.1 to 5.1 times the Canvas's GPU time.

**CPU: 0 pass, 1 fail, 5 not a result.** D1 asks for two things at once:

1. Process CPU per presented frame lower: **5 pass, 1 fail** (layout at rest).
   - Layout at rest, by round: painter 6.82 / 6.84 / 6.82, Canvas 6.68 / 6.75 /
     6.79. Every painter round is above every Canvas round.
   - Typography at rest passes on the mean by 0.05 ms, which is smaller than the
     round-to-round spread (0.10 and 0.11), and round 2 is reversed (7.08
     against 7.01). A band rule like the GPU one would call this row not a result.
   - In the other four rows every painter round is below every Canvas round.
2. Main-thread cost above the floor lower: **6 not a result.**
   - At rest no thread-time line exists for any renderer: the instrument counts
     drawn frames only. So the at-rest test against the floor's p95 cannot be read.
   - In a transition the floor has no line, so nothing can be subtracted. The two
     raw means are equal, 16.65 to 16.66 ms: the counter is wall time and holds
     the wait for the 60 Hz pacer.

If the main-thread clause is set aside, the CPU count is 5 pass, 1 fail.

**Budget record D1** (`surfaces` at the panel rate): met by the Unity painter in
all three takes, at rest and in a transition.

### Core placement

Threads were not pinned; adb cannot pin another application's thread. In all 54
cadence captures (`cores.txt`, two snapshots each) `UnityMain` and the render
thread were on core 6 or 7, the big cores. These snapshots come from the cadence
launches, not from the launches the CPU figures come from. No per-core frequency
was joined to the CPU figures.

**Correction, added 2026-12-23 when this file was reviewed; the text above is as
taken.** "0 intervals above 17 ms", and the 0 in every cell of the column
`>17 ms / intervals (histogram)` of section 2, count only the histogram's buckets
above `17ms`, because `analyse.py` tests `a > 17` on buckets of whole
milliseconds. What the 54 captures show is no interval of 18 ms or more, and 14
intervals in the `17ms` bucket, over 12 captures, at most 2 in one capture of 601
to 607 intervals. The panel-rate test allows one interval in a hundred above
17 ms, so every row still meets it.

## 4. The lean painter's row

Taken after the Unity rounds from `demo-android`, release build of the same
commit (`just android-apk release`, `apks/lean-e64fdd0.apk`, sha256
`9730a3be18296169d758515f54472f6f45f915ecf32bb77e659a86358a8583b7`, equal to the
installed file), at 2340x1080, by `measure/android/frame-capture.sh`: three
samples of 240 drawn frames per scene, two passes. The definition is `Timing`'s:
`submit` is the upload, the encode, the submit and the swapchain, including the
wait for it. The host pulses its scene every 2.5 s and skips frames that change
nothing.

| scene | tick ms | paint ms | submit mean ms, pass 1 | submit mean ms, pass 2 | cpu % of one core | averageFPS (10 s) | frameReady mean / median ms | dumps |
|---|---|---|---|---|---|---|---|---|
| surfaces | 0.29-0.30 | 0.04 | 35.97 / 36.23 / 36.03 | 35.97 / 36.13 / 36.03 | 9-11 | 13.97 / 13.92 | 74.3 / 46.3, 74.4 / 46.4 | `lean{1,2}/surfaces/` |
| typography | 0.41-0.44 | 0.10 | 3.85 / 3.39 / 3.45 | 3.76 / 3.20 / 3.37 | 14-18 | 35.13 / 35.13 | 35.6 / 16.6, 35.6 / 16.7 | `lean{1,2}/typography/` |
| layout | 0.26-0.28 | 0.02 | 3.57 / 2.89 / 3.25 | 3.75 / 3.10 / 3.18 | 9-12 | 36.66 / 36.88 | 52.6 / 16.7, 52.4 / 16.6 | `lean{1,2}/layout/` |

The first sample of each pass includes pipeline warm-up (maxima of 89 to 138 ms).

**This row is not comparable column by column with the Unity rows.** `submit` is
neither `gpuFrameTime` nor process CPU per presented frame. The lean host also
draws the shadows, blur, image fills and vector nodes the Unity painter refuses
on `surfaces` (9 rects), and its cadence includes idle gaps.

## 5. What did not behave as the brief or the records assumed

- The transition value is not named by the record or the script (section 1).
- The main-thread half of the CPU criterion has no usable reading (section 3).
- At rest on `surfaces` the painter's process CPU (6.21 ms) is below the floor's
  (6.47 ms) in every round, so this floor is not a lower bound. Cause not found.
- Every painter launch logs `Local keyword DS_HAS_STROKES doesn't exist in the
  shader` at engine error level, three times per showcase-scene load. From the
  source, `BrgPainter.Declares` constructs a `LocalKeyword` to ask whether the
  shader has it, and `Text.shader` leaves it out on purpose. It is logged when an
  entry loads, not in the counted windows. Earlier logs today have it too.
- One floor window (r2, typography, at rest) presented 1443 frames where the
  others presented about 1508, with 0 dropped. Not explained; it raises that
  cell to 6.67.
- Unread `gpuFrameTime` frames occur mostly on the Canvas: up to 15.9 % on
  typography in a transition. Painter rows have none.
- The dwell was 25 s, not the script's default of 20, to have five counted
  windows. Nothing was refused and nothing was retried.
- The allocation term of D3 was not read: this player has no GC counter.
- The cadence console lines print the share of `frameReady` intervals above
  17 ms, which is not the panel-rate test; that test uses presented intervals.
- The phone keeps the e64fdd0 builds of both applications, in place of the
  scratch player and the earlier lean build it had.
