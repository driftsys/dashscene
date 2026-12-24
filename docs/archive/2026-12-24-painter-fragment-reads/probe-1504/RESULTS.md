# Probe #1504 — are the per-fragment buffer reads the cost? (2026-12-24)

**Answer.** Mostly yes for solid fills, about half for rounded and gradient
fills. The probe did not refute the hypothesis for solids. It did refute the
stronger form, that removing the reads is enough: with no table read left in the
fragment stage except clip boxes, the painter still misses D1's GPU clause on all
three scenes, by 1.22 to 3.96 ms.

## Build and method

- Commit `7bdb1bfd` (`origin/main`) plus the scratch edits in `patches/`. Pixel 5,
  Adreno 620, Vulkan, Unity 6000.3.23f1.
- Player 1, `apks/unity-probe-1504.apk`, sha256
  `7cd25c9994dbd5bd5ff1bc86efb64769b235526ce757b2efb2bbd476f60195e0`,
  `patches/p1504-probe-on-7bdb1bfd.patch`. Rounds 1 and 2.
- Player 2, `apks/unity-probe-1504-b.apk`, sha256
  `4e9408e61f17b8c17b1ba6ead02466d92bc7dd80eb80e7aaee0a9826baa43460`,
  `patches/p1504-probe-b-on-7bdb1bfd.patch`. Adds E, D and H. Rounds 3 and 4, and
  rounds 5 and 6 for one cell.
- One player holds every variant, as `multi_compile_local` keywords. `-probe`
  picks the first and a key steps through them, rebuilding the painter. **The
  arms alternate inside one launch, not across launches** as D1's procedure asks.
- The `gpu time` line was extended with the arm, the renderer and the keyword read
  back from every material drawn. `drive.py` stops unless each line names the
  wanted arm, renderer, keyword, document and 2340x1080. The installed APK's hash
  is compared before each launch. Strict variant matching is on, so a stripped
  variant would draw the error shader.
- Rotated display at physical size, `-pulse 0`. One reading is the mean of four
  consecutive 240-frame windows after one is dropped. Rounds 2, 4 and 6 run
  backwards.
- Shaded area, from the screenshots: 1.2335 Mpx per layer for the painter
  (1,233,531 px, K) and 1.2312 for the Canvas. Floor: 0.690 ms in rounds 1-2,
  0.692 in rounds 3-4.

## Variants

| | fragment stage |
| --- | --- |
| A | `main` |
| B | instance row passed flat (all five members); still reads `_DsPaints` |
| C | B, plus both fixed table rows passed flat |
| K | returns a constant first |
| R | A's instance-row and solid-colour reads, no coverage |
| F | the same values from interpolants, no coverage |
| E | C with only the plain square-solid path compiled |
| D | C with centring, radius clamp and gradient basis done per vertex |
| H | D with the first clip box passed flat as well |

Every kind has exactly two fixed rows (solid: colour; gradient: handles and
frame; stroke: colour and parameters; glyph run: colour and parameters), so in C
the only buffer still read per fragment is `_DsClipBoxes`, inside the clip loop.
The gradient strip and the glyph atlas are still sampled. B and C apply to
`Text.shader` through the shared file. In E, `Text.shader` is reduced the same way,
so E is valid on S1 and A6 only. D and H change the overlay class only; their text
is C's.

R, F, E, D and H are additions. R and F make reads and arithmetic a two-by-two.
E, D and H were added after C left a gap, to split that gap.

Checked in the compiled GLES text (`shader/`, `shader-b/`, no clip or stroke
keyword): `_DsInstances` is read in A and R only, `_DsPaints` in A, B and R only.
The Vulkan binary could not be dumped.

## Pictures

Largest per-channel difference from A, of 255:

| | S1, RR1, G1, A6 | surfaces | typography | layout |
| --- | ---: | ---: | ---: | ---: |
| B | 0 | 0 | 0 | 83 (30,857 px) |
| C | 0 | 1 (11,775 px) | 0 | 83 (the same px as B) |
| D, H | 1 (3 px, RR1) | 1 | 1 (1 px) | 83; at most 2 from C |

**On `layout`, A is the less accurate picture where it was checked.** A equals
the earlier session's screenshot byte for byte. The differences are on
anti-aliased edges. The red rect ends at x = 2268.0 exactly, so column 2268 should
have no coverage: B and the Canvas have none, A has about 0.49 on some rows. Its
top edge should cover 0.304: B gives 0.296, A 0.349. Two edges of one rect were
checked against the geometry, not all of them. B and C are therefore kept as
readings. The cause was not found; `layout` is the only document drawn with
`DS_HAS_STROKES` and without `DS_HAS_CLIPS`.

## Arms

Milliseconds above the floor, and **ms per shaded megapixel**. A, B, C, K, R, F
and Canvas are the means of rounds 1-2; E, D and H of rounds 3-4.

| arm | A | B | C | D | E | R | F | K | Canvas |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| S1, ms | 2.42 | 0.73 | 0.74 | 0.48 | 0.35 | 2.09 | 0.31 | 0.31 | 0.34 |
| S1, rate | **1.96** | **0.59** | **0.60** | **0.39** | **0.29** | **1.70** | **0.26** | **0.25** | **0.28** |
| RR1, ms | 2.54 | 1.20 | 1.27 | 0.50 | | | | 0.31 | 0.35 |
| RR1, rate | **2.06** | **0.97** | **1.03** | **0.40** | | | | **0.25** | **0.28** |
| G1, ms | 3.93 | 2.14 | 1.75 | 0.87 | | | | 0.31 | 0.43 |
| G1, rate | **3.19** | **1.73** | **1.42** | **0.71** | | | | **0.25** | **0.35** |
| A6, ms | 12.91 | 4.70 | 4.69 | 3.12 | 2.22 | 10.15 | 1.85 | 1.86 | 1.89 |
| A6, rate | **1.74** | **0.64** | **0.63** | **0.42** | **0.30** | **1.37** | **0.25** | **0.25** | **0.26** |

H equals D within 0.02 ms on every arm; no arm has a clip.

Share of A's rate removed:

| | B | C | D |
| --- | ---: | ---: | ---: |
| solid | 70 % | 69 % | 80 % |
| rounded | 53 % | 50 % | 81 % |
| gradient | 46 % | 55 % | 78 % |

## Scenes, at rest

Absolute `gpu mean`, ms. C is shown from rounds 1-2; D and H from rounds 3-4.

| scene | floor | A | B | C | D | H | K | Canvas |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| surfaces | 0.69 | 11.07 | 9.58 | 6.18 | 4.86 | 5.04 | 1.76 | 2.21 |
| typography | 0.69 | 7.49 | 3.85 | 2.86 | 2.55 | 2.68 | 1.50 | 1.63 |
| layout | 0.69 | 6.91 | 4.43 | 3.63 | 2.56 | 2.56 | 1.49 | 2.18 |

**D1's GPU clause (painter at or below the Canvas) is not met by any variant that
draws the picture:**

| scene | C predicted | C measured | C misses by | D misses by |
| --- | ---: | ---: | ---: | ---: |
| surfaces | 5.94 | 6.18 | 3.96 ms (2.8 times) | 2.64 ms (2.2 times) |
| typography | 2.65 | 2.86 | 1.22 ms (1.7 times) | 0.92 ms (1.6 times) |
| layout | 3.43 | 3.63 | 1.44 ms (1.7 times) | 0.37 ms (1.2 times) |

The prediction is C's arm rates on the archived area by kind (`area-by-kind.txt`
of probe 1488), plus the floor. Strokes take the rounded rate and glyphs the solid
one; neither rate was measured. It is 0.20 to 0.24 ms low on each scene.
**The same method fails for D**: it gives 3.14, 1.84 and 1.88 ms against 4.86,
2.55 and 2.56 measured.

## Repeatability

- Rounds 1-2: largest difference 0.030 ms, over every cell.
- Rounds 3-4: at most 0.050 ms, except **A6 under A: 12.41 against 13.51**. Rounds
  5 and 6 read 13.56 and 13.50, and rounds 1-2 13.59 and 13.61. Round 3 is one
  low reading in six, steady over its own five windows and not explained. No
  conclusion uses it.
- A and C agree between the two players within 0.05 ms, apart from that cell.
- Unread frames: at most 122 of 960 in a reading (typography, B), excluded from
  the means by the instrument.

## Refuted

- **That the arithmetic is most of a solid pixel's cost.** R, with A's reads and
  no coverage, costs 1.70 of A's 1.96 ms/Mpx. F, the same without the reads, costs
  K's 0.25.
- **That interpolants are expensive.** F equals K.
- **That removing the reads brings the painter to the Canvas.** C is at 0.60, 1.03
  and 1.42 ms/Mpx against 0.28, 0.28 and 0.35.
- **That passing the clip box flat helps.** H is slower than D by 0.18 ms on
  `surfaces` and 0.13 on `typography`.

## Stands

- **On a solid pixel the instance-row read is the cost.** B removes 70 % of the
  rate, 80 % of what is above K. The `_DsPaints` read adds nothing measurable
  there: B and C are equal.
- **What C leaves on a solid is mostly code that does not run.** E has C's
  arithmetic for that pixel and draws the same picture, at 0.29 against 0.60. E is
  within 0.01 ms/Mpx of the Canvas.
- **On rounded and gradient pixels the arithmetic matters.** Moving it to the
  vertex stage (D) takes 1.03 to 0.40 and 1.42 to 0.71.

## Inference, not measured

- Why unexecuted code costs: a larger register footprint, so fewer fragments in
  flight, is the usual explanation. Nothing here shows it.
- D's unexplained excess on the scenes is probably the same effect. The scenes
  compile the clip and stroke code; the arms do not.
- The next thing to test is D's arithmetic with **one compiled fragment program
  per kind** (solid, rounded, linear gradient, stroke). E suggests a solid would
  then reach the Canvas. No arm shows it for rounded or gradient, and the draw
  splitting it needs has a cost this probe did not measure.
- D's gradient rate is an upper bound: its compiled code evaluates the angular
  `atan2` for every gradient pixel.

## Surprises

- The `_DsPaints` read is free on S1 (B equals C) but on `surfaces` removing it
  saves 3.40 ms, far more than G1's 0.31 ms/Mpx predicts. A read's cost depends on
  the program around it, so the rates of B do not add up across documents.
- On RR1, C is slower than B, by 0.06 to 0.07 ms in both rounds.
- A's edge error on `layout`, above. It is in the shipped shader.
- **Why the full-area documents cover 49 % of the drawable: found.**
  `DashsceneShowcase.Awake` shows scene 0, which sets the camera to 540 units.
  `DashsceneCanvasBaseline.Awake` runs afterwards and saves that as the document
  camera size. The player logs `document camera size 540 at (1170, -540)`. So under
  `-renderer` every document draws at 1 px per unit from the top left. Not fixed
  here, to keep the areas comparable.

## Limits

- One device, one driver, one graphics API, at rest. The transition state of D1
  was not read.
- The GPU clock was not read. If it falls under light load, the cheap variants and
  the Canvas are overstated.
- In A the colour read depends on the instance read's result; in B it does not.
  "The instance read" therefore includes that dependency.
- D and H compute the box distance and the ramp by hand, which R-T5 forbids in a
  shipped shader. A real change needs the WGSL source changed.
- Player 1's build logged two shader errors, for F without
  `DASHSCENE_PROCEDURAL`, a combination nothing draws. Player 2 has none.

## State left behind

- Phone: player 2 installed, stopped; physical size, `user_rotation` 0,
  auto-rotate off.
- Worktree `dashscene-worktrees/p1504-probe`: detached at `7bdb1bfd`, player 2's
  edits uncommitted, identical to the second patch.
- Raw: `raw/r1` to `raw/r6`; screenshots: `shots/`, `shots-settled/`, `shots-b/`;
  tables: `table-rounds-*.txt`. Scripts: `apply.py`, `apply2.py`, `drive.py`,
  `b.sh`, `settled.py`, `cmp.py`, `analyse.py`.
