# Probe 3 for #1504: inputs of step 2b (night of 2026-12-25 to 26)

**Q1: the test for an edge width of zero or less, `DsScaledDistance`, is the cause of the solid gap.** Without it (arm
RAMP) A6 falls by 0.427 ms, `typography` by 0.141 and `layout` by 0.154. A6 and `layout` are then at probe 2's XC.
On `typography` 0.05 to 0.06 ms remain; most of that is the text program, which holds the code of every paint kind.

**Q2: with that change, the three planned changes bring `surfaces` 0.107 ms below the Canvas (spread 0.002).** Without it
they do not: arm W is 0.110 ms above. `layout` is 0.66 ms below. `typography` is 0.051 ms below on the mean of six
launches, below in each one, but the difference is as large as the range of the readings (0.050). Read it as equal or
slightly below, not as a clear win.

**The 0.15 ms belongs to the build and not to the phone**: probe 2's player, read again beside this one, gives its old values.

## Build and method

- `67fbd84f` plus `patches/player1-on-67fbd84f.patch`. One APK, all arms and both controls: `apks/player1.apk`, sha256
  `3662cc5a6c095702292830553f3c1db337c2f0e8090d14f58289fdf5bd1421bc`. Unity 6000.3.23f1, release player, strict variant
  matching. `player0.apk` is the first build, with unmodified shaders; it only gave GLES text.
- Pixel 5, Adreno 620, Vulkan, 2340x1080, rotated display at physical size, `-pulse 0`. Battery 24.8 to 25.2 C in rounds
  1 and 2, thermal status 0 in every launch.
- A reading is the mean of five 240-frame windows after the first is dropped. Two rounds, the second in reverse order of
  entries and arms, one launch per entry. Installed hash checked after each install, before and after each launch.
- **P is the shipped painter.** Its runs and materials are not touched, and the GLES text of its programs is identical,
  in both stages, to a build of the unmodified tree (`stages.txt`). Its pictures equal those of the step 2a session.
- Rounds 3 to 6 are an addition: `typography` only, six arms, order alternating, to settle the margin against the Canvas.

| arm | what differs from P | formulas written by hand |
| --- | --- | --- |
| RAMP | `DsScaledDistance` returns the distance: no test of the edge width, no uniform buffer in the fragment stage | no |
| RADSEL | the corner radius is selected in probe 2's form | yes |
| LAYOUT | one more `float2` output before `paint`, as XC had: 6 locations, not 5 | no |
| TEXTK | the text program holds glyph code only | no |
| ALL | RAMP, RADSEL and LAYOUT | yes |
| PORT | the shading of probe 2's XC, copied, with P's runs | yes |
| K | a constant colour, with P's draws | - |
| SQ | P plus a program for solids whose four radii are zero | no |
| SG | SQ plus one program per gradient type | no |
| W | SG plus strokes as four quads round their middle | no (the hole is new vertex code) |
| WQ | W plus RAMP and TEXTK | no |
| WQA | W plus ALL and TEXTK | yes |

## 1. Q1: why a solid pixel costs more

Differences between the shipped solid program and XC's, from the HLSL and the GLES text (`stages.txt`, `gles/`,
`logs/gles-player0/`):

| difference | shipped | XC | arm |
| --- | --- | --- | --- |
| edge ramp | tests `_DsGlobals.x > 0` for each pixel: a uniform buffer read, two compares, two selects | `0.5 - d` | RAMP |
| fragment statements | 21 | 17 | RAMP gives 17 |
| radius select | by `x`, then by `y` | the same two selects, other registers | RADSEL |
| vertex outputs | 5 locations | 6, with an unread `float2` | LAYOUT |
| locations read by the fragment stage | 4 | 4 | none needed |
| vertex stage | tests the edge width once; `paint.y` is 0 | no test; vertex id modulo 6 | PORT |
| text, no clip box | code of all kinds: 83 statements, 2 samples, 3 branches | glyphs only: 12 statements, 1 sample | TEXTK |
| keywords | one for the kind, one for the clip | the same choice, other names | none needed |
| output and blend | straight alpha, `SrcAlpha OneMinusSrcAlpha` | the same | none needed |

Difference from P, ms, mean of two rounds. The larger spread of the two arms is in brackets.

| arm | S1 | RR1 | A6 | `typography` | `layout` |
| --- | ---: | ---: | ---: | ---: | ---: |
| **RAMP** | -0.057 (0.034) | -0.053 (0.006) | **-0.427 (0.010)** | **-0.141 (0.024)** | **-0.154 (0.032)** |
| RADSEL | -0.005 (0.020) | -0.005 (0.020) | -0.003 (0.004) | -0.019 (0.002) | -0.003 (0.032) |
| LAYOUT | +0.015 (0.020) | -0.006 (0.022) | +0.003 (0.010) | -0.019 (0.002) | +0.006 (0.032) |
| TEXTK | +0.005 (0.022) | -0.016 (0.006) | +0.002 (0.008) | **-0.039 (0.002)** | +0.012 (0.032) |
| ALL | -0.055 (0.020) | -0.059 (0.024) | -0.432 (0.020) | -0.144 (0.022) | -0.154 (0.032) |
| PORT | -0.057 (0.020) | -0.059 (0.012) | -0.433 (0.022) | -0.215 (0.020) | -0.145 (0.032) |
| K | -0.040 (0.020) | -0.072 (0.006) | -0.472 (0.004) | -0.289 (0.020) | -0.173 (0.034) |

- RADSEL and LAYOUT give no result, except -0.019 on `typography`, which is above a spread of 0.002. The fragment text of
  LAYOUT is identical to P's. TEXTK cannot act on the entries without text, and shows none there above 0.016.
- RAMP brings A6 to the Canvas (+0.006) and to 0.045 ms above the constant colour.
- **The square program removes the same cost another way.** SQ keeps the test but has no corner select, and reads 2.535 on
  A6; adding RAMP to it gives no result (W 2.531, WQ 2.523). So the test is expensive in the rounded program, and close to
  free in the square one. Which part of it costs, the buffer read or the selects, was not separated.
- On `typography` RAMP leaves +0.005 ms against the Canvas over six launches (-0.022 to +0.040): no result either way.

## 2. Every arm on every entry

GPU frame time, ms, round 1 / round 2 (`table-rounds-1-2.txt`, `scripts/analyse.py`). Floor 0.687, 14 readings, 0.682 to
0.690. Largest spread 0.050 (`typography`, WQ).

| arm | S1 | RR1 | G1 | A6 | `surfaces` | `typography` | `layout` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| P | 1.054 / 1.034 | 1.052 / 1.058 | 1.250 / 1.220 | 3.000 / 3.004 | 2.708 / 2.724 | 1.768 / 1.770 | 1.628 / 1.660 |
| RAMP | 0.970 / 1.004 | 1.004 / 1.000 |  | 2.570 / 2.580 |  | 1.616 / 1.640 | 1.490 / 1.490 |
| RADSEL | 1.038 / 1.040 | 1.040 / 1.060 |  | 2.998 / 3.000 |  | 1.750 / 1.750 | 1.652 / 1.630 |
| LAYOUT | 1.058 / 1.060 | 1.038 / 1.060 |  | 3.000 / 3.010 |  | 1.750 / 1.750 | 1.640 / 1.660 |
| TEXTK | 1.060 / 1.038 | 1.040 / 1.038 |  | 3.000 / 3.008 |  | 1.730 / 1.730 | 1.654 / 1.658 |
| ALL | 0.988 / 0.990 | 0.984 / 1.008 |  | 2.580 / 2.560 |  | 1.636 / 1.614 | 1.490 / 1.490 |
| PORT | 0.990 / 0.984 | 0.990 / 1.002 |  | 2.558 / 2.580 |  | 1.544 / 1.564 | 1.490 / 1.508 |
| K | 1.008 / 1.000 | 0.986 / 0.980 | 1.000 / 0.972 | 2.530 / 2.530 | 1.778 / 1.758 | 1.470 / 1.490 | 1.454 / 1.488 |
| SQ | 0.988 / 0.980 | 1.032 / 1.036 | 1.224 / 1.224 | 2.540 / 2.530 | 2.720 / 2.720 | 1.660 / 1.662 | 1.620 / 1.644 |
| SG | 1.004 / 0.988 | 1.034 / 1.036 | 1.150 / 1.128 | 2.530 / 2.534 | 2.500 / 2.510 | 1.660 / 1.668 | 1.640 / 1.640 |
| W | 1.010 / 0.990 | 1.034 / 1.034 | 1.150 / 1.126 | 2.530 / 2.532 | 2.290 / 2.304 | 1.660 / 1.660 | 1.620 / 1.618 |
| WQ | 0.986 / 0.990 | 0.988 / 0.990 | 1.068 / 1.094 | 2.530 / 2.516 | 2.080 / 2.080 | 1.586 / 1.536 | 1.500 / 1.500 |
| WQA | 0.984 / 0.990 | 0.978 / 0.990 | 1.094 / 1.092 | 2.514 / 2.530 | 2.080 / 2.082 | 1.588 / 1.560 | 1.500 / 1.480 |
| Canvas | 1.040 / 1.004 | 1.020 / 1.038 | 1.112 / 1.100 | 2.570 / 2.568 | 2.188 / 2.186 | 1.598 / 1.600 | 2.154 / 2.170 |
| none (floor) | 0.690 / 0.686 | 0.682 / 0.688 | 0.688 / 0.688 | 0.686 / 0.686 | 0.684 / 0.690 | 0.690 / 0.688 | 0.688 / 0.684 |

G1 and `surfaces` were not read on the Q1 arms, as the brief asks.

### Each scene's best arm against the Canvas

Mean of rounds 1 and 2; for `typography`, also of rounds 1 to 6 (`margin-typography.txt`).

| scene | P minus Canvas | W minus Canvas | best full arm | minus Canvas | spread, arm / Canvas |
| --- | ---: | ---: | --- | ---: | --- |
| `surfaces` | +0.529 | +0.110 | WQ | **-0.107** | 0.000 / 0.002 |
| `typography`, 2 rounds | +0.170 | +0.061 | WQ | -0.038, no result | 0.050 / 0.002 |
| `typography`, 6 launches | +0.156 | not read | WQ | **-0.051** | range 0.050 / 0.038 |
| `layout` | -0.518 | -0.543 | WQ | **-0.662** | 0.000 / 0.016 |

On `layout` RAMP alone reads -0.672: the planned changes add nothing there. WQA and WQ do not differ above the spread.

`typography`, six launches, ms. In rounds 1 to 6:

| arm | 1 | 2 | 3 | 4 | 5 | 6 | mean |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| P | 1.768 | 1.770 | 1.776 | 1.770 | 1.770 | 1.770 | 1.771 |
| WQ | 1.586 | 1.536 | 1.562 | 1.568 | 1.560 | 1.570 | 1.564 |
| PORT | 1.544 | 1.564 | 1.570 | 1.590 | 1.566 | 1.570 | 1.567 |
| Canvas | 1.598 | 1.600 | 1.610 | 1.636 | 1.608 | 1.636 | 1.615 |
| WQ minus Canvas | -0.012 | -0.064 | -0.048 | -0.068 | -0.048 | -0.066 | -0.051 |

The highest WQ reading is 0.012 below the lowest Canvas reading. Some windows of WQ, RAMP and PORT read about 0.1 ms lower than
their neighbours, as probe 2 also saw, and those lower the means; the medians of all windows are 1.570 (WQ) and 1.610
(Canvas), a difference of 0.040.

### What each step gives

| step | `surfaces` | `typography` | `layout` | G1 | A6 |
| --- | ---: | ---: | ---: | ---: | ---: |
| square solids (P to SQ) | +0.004, none there | -0.108 | -0.012, no result | -0.011, no result | -0.467 |
| gradient types (SQ to SG) | -0.215 | - | - | -0.085 | - |
| hollow strokes (SG to W) | -0.208 | - | -0.021, no result | - | - |
| RAMP and TEXTK (W to WQ) | -0.217 | -0.099 | -0.119 | -0.057 | -0.008, no result |

A dash: the step changes no program there, and the reading shows no change above the spread. `surfaces` has no square solid.
The steps depend on their order: on `typography` SQ and RAMP remove partly the same cost.

## 3. Session control: probe 2's player 2 today

In launches next to this player's, same phone state, ms:

| entry | XC, 2026-12-24 | XC today | Canvas, 2026-12-24 | Canvas today | this APK's Canvas | this APK's P |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A6 | 2.582 | 2.578 / 2.580 | 2.576 | 2.576 / 2.568 | 2.570 / 2.568 | 3.000 / 3.004 |
| `typography` | 1.567 | 1.568 / 1.568 | 1.611 | 1.612 / 1.626 | 1.598 / 1.600 | 1.768 / 1.770 |
| `layout` | 1.504 | 1.508 / 1.510 | 2.166 | 2.158 / 2.166 | 2.154 / 2.170 | 1.628 / 1.660 |

## 4. Pictures and draws

Pixels that differ from P, and the largest channel difference (`pictures.txt`):

| arm | S1, RR1, G1, A6, `typography` | `surfaces` | `layout` |
| --- | --- | --- | --- |
| RAMP, RADSEL, LAYOUT, TEXTK, ALL, PORT | 0 | not taken | 0 |
| SQ, SG | 0 | 0 | 0 |
| W, WQ, WQA | 0 | 25 px, 1 level | 207 px, 1 level |

- `edges.py` on `layout`: 0 of 10 edges above 0.015 for every painter arm; 8 for the Canvas (`edges.txt`).
- P in a second launch: identical on the three scenes. K was not compared, because it draws one colour.
- **Stroke seams**: `surfaces` has five strokes, one of them (the header's) at 35 % opacity, where a gap or an overlap would
  show. No pixel differs by more than 1 level, so there is neither. On `layout` 199 of the 207 pixels are one edge row
  (`pictures-where.txt`). **No scene has a rotated stroke (read back: 0), so that case is not checked.** The four quads meet
  at T-junctions, which can leave holes once rotated.

| entry | P, Q1 arms, K | SQ | SG | W, WQ, WQA | XC of probe 2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | 18 | 18 | 19 | 19 | 18 |
| `typography` | 12 | 12 | 12 | 12 | 12 |
| `layout` | 3 | 4 | 4 | 4 | 3 |
| S1, RR1, G1, A6 | 1 | 1 | 1 | 1 | 1 |

## 5. What is known, and how

**Measured**

- Every number in the tables; the identity of P with the shipped programs (GLES text) and pictures.
- RAMP alone removes the gap on A6 and `layout`; RADSEL and LAYOUT do not.
- The gap is present in this build and absent in probe 2's player on the same phone, in neighbouring launches.
- The four changes together put `surfaces` and `layout` below the Canvas by more than the spread.

**Inferred**

- Why the test costs so much in the rounded program only. A limit of the GPU's scheduling or registers would fit; no
  Adreno compiler output was read.
- That what RAMP leaves on `typography` against PORT (0.053 ms over six launches) is mostly the text program. TEXTK gives 0.039
  alone; RAMP with TEXTK and without the square program was not built.
- How the last step on `surfaces` (-0.217) divides between RAMP and TEXTK: they were only read there together.
- That handling the zero width in the vertex stage would cost what RAMP costs. The fragment stage would be the same text.

**Not verified**

- The picture for an edge width of zero or less. RAMP and WQ do not handle it: they are not shippable as they are.
- CPU time, transitions (`-pulse 0.5`), the first frame of a new program, GLES on a device, the lit classes.
- Rotated strokes, translucent pieces of a cut stroke, clipped strokes, documents with many alternating programs.
- The compiled Vulkan code and the GPU clock. One device, one driver.

## 6. What a real implementation needs

No change adds an interpolant: every new program has 5 locations, or 8 with a clip box, as today. The BatchRendererGroup
path is not affected by any of them.

| change | shader | C# | R-T5 | keywords |
| --- | --- | --- | --- | --- |
| **zero edge width out of the fragment stage** | remove the test in `DsScaledDistance`; the vertex stage already tests the width and must give the hard edge itself, for example by dividing by a very small width. At a distance of exactly 0 that gives half coverage, not full | none, or refuse a width of zero or less | no new formula | none |
| **text program for glyphs only** | `DsKind` returns `DS_KIND_TEXT` for the text class on the whole ordered path, not only with `DS_ONE_CLIP_BOX` | none: that path draws glyph runs alone with a text material | no formula | none |
| square solids | pass zero radii to `rounded_box_sdf_clamped` | a value of `OrderedProgram`, and a test of the four radii in the cut | kept: the generated function is called | +1 name |
| gradient types | the type as a constant in `DsGradientT` | the cut reads the type from the packed gradient row | kept: the `*_from_local` functions exist | +4 names in place of 1 |
| hollow strokes | the ring in `DsVertex`; `stroke_band` gives the depth | 24 vertices for these runs: a vertex count per run in `OrderedDrawPass` | the distance formulas are not changed; the hole is new geometry, not in `sdf.wgsl` | none if every stroke uses it: the stroke program can hold it |

- **The program names are one keyword line, with 4 choices today.** With all three changes it has 8 if the new names replace
  `DS_ONLY_GRADIENT` and `DS_ONLY_STROKE` holds the ring: the overlay shader then has 192 combinations, not 96. The probe
  had 10 choices, and 7 more for its own arms.
- The painter's class materials go from 11 to 23 (2 general, and 7 programs with 3 clip states each).
- The radii of a node can change in a transition, so a run can change program then. The new conditions raise the number of
  runs, and so can make a document cross `MostOrderedRuns` earlier.
- The order by gain for its size: the first two rows need no keyword, no draw and no C#, and give all of the gain on
  `layout`. On `surfaces` each of the three steps gave about 0.21 ms and the margin is 0.107, so leaving one out would
  probably miss the Canvas. That is an inference: no arm left one out, except W, which has neither of the first two rows.

## 7. Refused readings and state left behind

- **The first start of round 1 is not used** (`raw/refused/`). In three launches the Canvas on `surfaces` gave one corrupt
  window (mean 7.7e10 ms), and the driver then refused the whole launch. It now refuses the window, records it, and reads
  one more. The rounds were started again from the beginning. In the rounds that count, no window and no launch was refused.
- Someone had opened the showcase player from the recent apps at about 23:08, before this probe started; it was in front
  when I first read the phone, and I stopped it. The driver refuses a launch in which another app starts; none did.
- An Android emulator of another session was attached from about 23:45. It was not used, and every command names the phone.
- Phone: the APK that was installed before (step 2a, `c9c187ba...`) is installed again and stopped, `user_rotation` 0,
  auto-rotate off, physical size, launcher in front (`phone-initial-state.txt`, `phone-final-state.txt`). The reinstall kept
  the app's data. The log buffer is at 16 MB.
- Worktree `dashscene-worktrees/p1504-step2b`: detached at `67fbd84f`, the probe's edits uncommitted. Nothing was
  committed, pushed or posted.
- Files: `raw/r1` to `raw/r6`, `shots/`, `shots-second-launch/`, `gles/`, `stages.txt`, `scripts/` (`apply.py` makes the
  edits, `rounds.py` runs a round), `logs/`.
