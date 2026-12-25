# Task 1: base pictures and base compiled text

Taken 2026-12-24 on the Mac, editor 6000.3.23f1, branch
`story/v021-fragment-cost-2` at 523f7406. `<out>` is this file's parent
directory's parent; `<worktree>` is `dashscene-worktrees/v021-fragment-cost-2`.
`just` recipes were run from the worktree's root.

## Commands and exit codes

| Step | Command | Exit | Line that shows the result |
| --- | --- | --- | --- |
| 0 | `git diff --stat fb1be677 -- . ':!docs/wip'` | 0 | prints nothing, before and after the runs |
| 1 | `just unity-editor` | 0 | `unity-editor: OK` (`logs/unity-editor-1.log`) |
| 2 | `cp <step1>/DumpGles.cs <out>/scripts/`, then into `target/unity-editor-compat/Assets/Editor/` | 0 | |
| 2 | `DS_DUMP=<out>/base/gles <unity> -batchmode -quit -projectPath <worktree>/target/unity-editor-compat -executeMethod DumpGles.Run -logFile <out>/base/dump.log` | 0 | 20 files, 0 empty, 20 `[dump]` lines with `True`; 6 `DASHSCENE_PROCEDURAL`, 14 `DOTS_INSTANCING_ON` |
| 3 | `just unity-render` | 0 | `unity-render: OK — frames in <worktree>/target/unity-render-gate/frames` |
| 3 | copy of the frames to `base/render/` | 0 | 9 pictures, 1024x768 |
| 4 | `just unity-demo 6000.3.23f1 compare` | 0 | `unity-demo: PASS — every entry within the 0.28 band` |
| 4 | `cp target/unity-demo/compare/painter/*.png base/compare/` | 0 | 7 pictures, 640x480 |
| 6 | `just unity-editor` again, for a new project | 0 | `unity-editor: OK` (`logs/unity-editor-2.log`) |
| 6 | `bash scripts/take.sh <worktree> <out>/base-2` (steps 2 to 4) | 0 | the same lines as above (`logs/take-2.log`) |
| 6 | `uv run scripts/compare.py base/render base-2/render 0 0` | 0 | `9 pictures compared, 0 failed` |
| 6 | `uv run scripts/compare.py base/compare base-2/compare 0 0` | 0 | `7 pictures compared, 0 failed` |
| 6 | `cmp` of each `base/gles` file with `base-2/gles`; `diff -r` of the two | 0 | 20 of 20 equal |
| 7 | `bash scripts/controls.sh base/compare base/compare/02.png <empty directory>` | 0 | `every control gave the exit code wanted` (`logs/controls.log`) |
| 8 | `uv run --with numpy,pillow python <step1>/mac-edges.py base/compare/02.png` | 0 | output in `base/mac-edges.txt` |
| 8 | `uv run scripts/mac-edges-check.py base/compare/02.png --record base/mac-edges.json` | 0 | `17 edge pixels, 0 over 0.015 from the exact value, 0 failed` |

Steps 2 to 4 were run by `scripts/take.sh`. In the first take it stopped after
the recipe of step 4, and the copy to `base/compare/` was made by hand; the copy
was then added to the script. Each take is refused when its directory already
holds one.

Python here has no numpy or pillow, so the scripts are run with `uv run`, which
reads the packages from the header of each script.

The pictures of `base/compare/`: 00 surfaces, 01 typography, 02 layout, 03 paint,
04 variant set, 05 variant shelf, 06 text document.

## Control of step 7

One pixel changed by 3 levels: exit 1 with limits 0 0 and with 200 2; exit 0 with
200 3; exit 1 with 0 3. A missing picture and a picture of another shape: exit 1.
`cmp` of a text with one added byte: exit 1.

## Edges of step 8

No edge is over 0.015 from the exact coverage, so every edge keeps the 0.015 rule
and `--base` changes nothing with these values. The largest difference is 0.0058.

`mac-edges.py` takes 41 samples about the middle of each edge. The `two` rect is 26.7 pixels
high, so on its left and right edges some of those samples lie on the rounded
corners or beyond the rect, and it prints values from 0.0 there. They are not
samples of the straight edge. `mac-edges-check.py` leaves out the corner radius
and one pixel at each end, as `edges.py` does: 17 samples on those two edges and
41 on every other.

```text
wide top     pixel  179 exact 0.320 picture 0.319..0.319 over 41 samples, contrast 188, rule exact, off by 0.0009
wide bottom  pixel  274 exact 0.347 picture 0.346..0.346 over 41 samples, contrast 188, rule exact, off by 0.0009
wide left    pixel  126 exact 0.333 picture 0.335..0.335 over 41 samples, contrast 188, rule exact, off by 0.0018
wide right   pixel  613 exact 0.333 picture 0.335..0.335 over 41 samples, contrast 188, rule exact, off by 0.0018
one  top     pixel  281 exact 0.987 picture 0.992..0.992 over 41 samples, contrast 132, rule exact, off by 0.0058
one  bottom  pixel  375 exact 0.680 picture 0.682..0.682 over 41 samples, contrast 132, rule exact, off by 0.0018
one  left    pixel  126 exact 0.333 picture 0.333..0.333 over 41 samples, contrast 132, rule exact, off by 0.0000
one  right   pixel  286 exact 0.667 picture 0.667..0.667 over 41 samples, contrast 132, rule exact, off by 0.0000
two  top     pixel  281 exact 0.987 picture 0.992..0.992 over 41 samples, contrast 132, rule exact, off by 0.0058
two  bottom  pixel  307 exact 0.680 picture 0.682..0.682 over 41 samples, contrast 132, rule exact, off by 0.0018
two  left    pixel  293 exact 0.667 picture 0.667..0.667 over 17 samples, contrast 132, rule exact, off by 0.0000
two  right   pixel  373 exact 0.333 picture 0.333..0.333 over 17 samples, contrast 132, rule exact, off by 0.0000
tall top     pixel  179 exact 0.320 picture 0.323..0.323 over 41 samples, contrast 158, rule exact, off by 0.0028
tall bottom  pixel  375 exact 0.680 picture 0.684..0.684 over 41 samples, contrast 158, rule exact, off by 0.0035
tall left    pixel   26 exact 0.333 picture 0.335..0.335 over 41 samples, contrast 158, rule exact, off by 0.0021
tall right   pixel  119 exact 1.000 picture 1.000..1.000 over 41 samples, contrast 158, rule exact, off by 0.0000
tall right   pixel  120 exact 0.000 picture 0.000..0.000 over 41 samples, contrast 158, rule exact, off by 0.0000
17 edge pixels, 0 over 0.015 from the exact value, 0 failed
```
