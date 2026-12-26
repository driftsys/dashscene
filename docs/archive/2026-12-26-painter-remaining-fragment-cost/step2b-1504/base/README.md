# Base of step 2b, story #1504

Taken on 2026-12-26 from `<tree>` = `driftsys/dashscene-worktrees/v021-fragment-cost-3`, head
`1229fe7d6de18f60dc6d092fb8df4efa9081d7ae`, Unity 6000.3.23f1. `<out>` is
`driftsys/dashscene-v021-lanes/step2b-1504`, `<2a>` is `step2a-1504` beside it. Logs are in
`<out>/logs/`.

| Step | Command | Exit | Result | Log |
| --- | --- | --- | --- | --- |
| 1 | `git -C <tree> diff --stat 67fbd84f -- . ':!docs/wip'` | 0 | prints nothing | none |
| 2 | `just unity-editor` | 0 | `unity-editor: OK` | `unity-editor-1.log` |
| 4 | `bash <out>/scripts/take.sh <tree> <out>/base` | 0 | 30 files, 0 empty, 30 `True`, 16 procedural, 14 DOTS; `unity-render: OK`; `unity-demo: PASS — every entry within the 0.28 band` | `take-base.console` |
| 5 | `just unity-editor` | 0 | `unity-editor: OK` | `unity-editor-2.log` |
| 5 | `bash <out>/scripts/take.sh <tree> <out>/base-2` | 0 | the same result lines as the first take | `take-base-2.console` |
| 5 | `uv run -q compare.py base/compare base-2/compare 0 0` | 0 | `7 pictures compared, 0 failed` | `base-against-base-2.log` |
| 5 | `uv run -q compare.py base/render base-2/render 0 0` | 0 | `13 pictures compared, 0 failed` | same |
| 5 | `cmp` of each `base/gles/*` with `base-2/gles/` | 0 | 30 of 30 equal | same |
| 6 | `controls.sh base/compare base/compare/02.png <empty directory>` | 0 | `every control gave the exit code wanted` | `controls.log` |
| 6 | `compare.py … --names 00.png`, one pixel of `00.png` changed | 1 | `1 pictures compared, 1 failed` | `controls-names.log` |
| 6 | `compare.py … --names 01.png,02.png`, same changed directory | 0 | `2 pictures compared, 0 failed` | same |
| 6 | `compare.py … --names 00.png`, `00.png` absent | 2 | `'00.png' is not in …` | same |
| 6 | `mac-edges-check.py base/compare/02.png --record base/mac-edges.json` | 0 | `17 edge pixels, 0 over 0.015 from the exact value, 0 failed` | `mac-edges.log` |
| 7 | `compare.py base/compare <2a>/task7/compare 0 0` | 0 | `7 pictures compared, 0 failed` | `against-2a-task7.log` |
| 7 | `cmp` of `base/gles/` with `<2a>/task7/gles/` | 0 | 30 of 30 equal | same |
| 8 | `just unity-demo-android 6000.3.23f1 build`, project directory absent | 0 | `build Succeeded, 0 error(s)` | `base-build.log`, `base-build-editor.log` |

## The base build

- APK: 38949232 bytes, sha256
  `216a2c751485b813f80b1d1e0a8123f83183428a738b516b6d9ea4a7c5c55700`. A copy is
  `base/DashsceneShowcase.apk`.
- Wall time of the recipe: 614 s, 02:50:14 to 03:00:28.
- Its parts, from the timestamps in `base-build.log`:
  - 190 s to the end of the cargo work. `target/aarch64-linux-android` did not exist, so the
    Android library was compiled from nothing (`Finished … in 2m 50s`).
  - 112 s for the editor run that makes the font assets.
  - 310 s for the editor run that builds the APK.
- `UnlitOverlay` compiled 96 variants in 3.08 s (23.54 s CPU), with 0 cache hits.
  `Text` compiled 12 variants in 0.52 s (3.31 s CPU).

**Before a later wall time is compared with 614 s:** a later build in this worktree finds the
Android library already compiled, so compare the 310 s part and not the total. The machine was
also shared: its 1-minute load average was 32 to 59 during the build (`base-build.load`).
