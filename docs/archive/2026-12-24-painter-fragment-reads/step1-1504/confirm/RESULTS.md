# Confirmation of `f8e604bf` on the Pixel 5 (story #1504, PR #1511, 2026-12-24)

**Pictures: no difference.** All seven entries are equal, pixel for pixel, to the earlier
session's `after-float` pictures.

**Cost: the painter differs from `after-float` by more than the control cells do, and the
difference is a lower cost.** On the scenes the largest painter difference is -0.019 ms
(`typography`, -0.6 %). The largest control difference on the scenes is 0.011 ms. The rule
set before the session calls this a difference, so it is reported as one. No scene is dearer
by more than 0.002 ms. The cause was not identified.

## What was built

- `f8e604bf`, detached, plus `applied.patch`: four `diag` documents, the `justfile` list that
  stages them, and strict shader variant matching in `unity/demo/DemoBuild.cs`, as in the
  earlier session. Nothing under `unity/com.driftsys.dashscene/` is changed, so the shader is
  the commit's own. It has no arm keywords.
- Unity 6000.3.23f1, one APK, sha256 in `apk.sha256`. The installed hash was read after the
  installation and before and after every launch, and matched each time.
- Pixel 5, Adreno 620, Vulkan, 2340x1080, rotated display, physical size.
  Every launch was accepted only with the player's own lines for the renderer, the pulse, the
  entry and the extent.

## Pictures

Screenshots after at least 8 s at rest, `-renderer painter -pulse 0`, compared by
`scripts/pictures.py` (`pictures.txt`).

| entry | pixels that differ | largest channel difference |
| --- | ---: | ---: |
| `surfaces` | 0 | 0 |
| `typography` | 0 | 0 |
| `layout` | 0 | 0 |
| S1 | 0 | 0 |
| RR1 | 0 | 0 |
| G1 | 0 | 0 |
| A6 | 0 | 0 |

Controls of the script: two launches of the session's `after-float` are equal; its `before`
arm differs on `surfaces`, `typography`, `layout`, RR1 and G1, with the counts the session
published. The player's instance counts are also the session's: 88, 393, 91, 1, 1, 1, 6.

`edges.py` on `layout`: exit 0, 0 of 10 edges above 0.015. The worst is `wide bottom`, 0.012.
The numbers are those of `after-float` (`edges.txt`).

## Cost at rest

GPU frame time mean, ms. Order: painter, canvas, none, none, canvas, painter. 25 s an entry;
a reading is the mean of five 240-frame windows after the first is dropped. 42 of 42 readings
accepted (`cost.txt`). The analysis script gives the session's published values when it is run on the
session's logs.

| scene | cell | round 1 | round 2 | mean | spread | session | difference |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `surfaces` | painter | 6.924 | 6.922 | 6.923 | 0.002 | 6.933 | -0.010 |
| | canvas | 2.154 | 2.192 | 2.173 | 0.038 | 2.184 | -0.011 |
| | none | 0.690 | 0.690 | 0.690 | 0.000 | 0.695 | -0.005 |
| `typography` | painter | 2.978 | 2.998 | 2.988 | 0.020 | 3.007 | **-0.019** |
| | canvas | 1.628 | 1.634 | 1.631 | 0.006 | 1.630 | +0.001 |
| | none | 0.690 | 0.690 | 0.690 | 0.000 | 0.694 | -0.004 |
| `layout` | painter | 3.732 | 3.736 | 3.734 | 0.004 | 3.732 | +0.002 |
| | canvas | 2.170 | 2.170 | 2.170 | 0.000 | 2.163 | +0.007 |
| | none | 0.690 | 0.690 | 0.690 | 0.000 | 0.688 | +0.002 |

The script visits every entry, so the four documents were also read. Painter against
`after-float`: S1 -0.005, RR1 -0.018, G1 -0.016, A6 -0.004 ms. The largest control
difference on them is 0.012 (Canvas, G1).

### Reading

- Measured: the painter is lower by more than the control on `typography`, RR1 and G1, and in
  each of those both rounds are below both of the session's rounds. On `surfaces` and
  `layout` the painter moves no more than the Canvas does.
- A difference between two sessions is not a build effect by itself. The Canvas and the floor
  moved by up to 0.012 ms, so they do not account for 0.019.
- Measured in the earlier session: its `after-float`, the same APK on the same day, read RR1
  1.978 and G1 2.648 in one pair of rounds and 1.960 and 2.629 in a later pair, both at rest.
  Unchanged code therefore moved by 0.018 and 0.019 ms there. `typography` has no such pair
  at rest.
- Not separated here: the changed vertex code, the absence of the arm keywords, another APK,
  and a cooler phone (battery 19.0 to 19.4 C, against 24.1 to 27.2 C). Two rounds that
  alternate both shaders in one APK would separate the first from the rest. No further
  measurement was made.

## Logs

Full device logs of the picture launch and of the six cost launches:

- No line contains "robust", "VUID" or "VK_LAYER".
- Each log has 16 `AdrenoUtils` lines, "Memory Layout input parameter validation failed!".
  They come from the driver's memory allocator, and appear with the Canvas and the empty floor
  too, and the same number in the session's `after-float` picture log.
- The painter launches report "Local keyword DS_HAS_STROKES doesn't exist in the shader", with
  the same count as in the session.
- No Vulkan validation layer was enabled. The absence of a validation line is therefore not
  evidence that the shader makes no invalid access.

## Not verified

- Cost in a transition (`-pulse 0.5`), and the OpenGL ES path.
- The compiled Vulkan binary, and whether `robustBufferAccess` is on.
- The keywords of the drawn materials: this player does not log them.
- One device and one driver. The GPU clock was not read.

## State left behind

- The phone had not restarted (up 4 days) and showed the keyguard, which was dismissed. Final
  state in `phone-final-state.txt`: physical size, `user_rotation` 0, auto-rotate off, player
  stopped. The new APK is installed.
- Worktree `dashscene-worktrees/p1504-confirm`, detached, with `applied.patch` uncommitted.
- The `sweep-A.log` files are compressed, and an absolute path was shortened in `run.log`.
