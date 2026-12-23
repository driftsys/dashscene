# The Unity painter beside a faithful Canvas — the raw readings

Taken on a Google Pixel 5 (`redfin`, `11181FDD4002MY`), Android 14, Adreno 620,
Vulkan. **These are device measurements**, not emulator results. Two sessions
are here: 2026-10-11 and 2026-10-12 (issue #1488), and 2026-12-23 (the
comparison table of story #1451 and the diagnosis of the painter's GPU time).

The reading is in `docs/design/android-toolchain.md`, the verdicts are in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`, and
the diagnosis is explained in
`docs/technotes/unity-painter-gpu-cost.md`. This directory holds what those three
were read from, so that a table can be derived again.

    table-1451/            the comparison table, commit e64fdd0, 2026-12-23.
                           TABLE.md is the reading and its provenance;
                           results.md is the generated part of it alone
      r1/ r2/ r3/          three rounds of measure/android/unity-frame-cost.sh,
                           one launch per state and renderer: the published
                           tables, the compositor dump of each entry, and the
                           player's log (sweep-A.log, reduced as stated below)
      c1/ c2/ c3/          three takes of measure/android/gpu-capture.sh over a
                           10 s window, per state, scene and renderer, with two
                           /proc snapshots each (threads.txt)
      lean1/ lean2/        two passes over the lean painter's demo-android
      *.sh *.py            the drivers and the scripts that derive the tables
    probe-1488/            RESULTS.md, in seven sections, and what each cites
      magenta/             section 1, the opaque-core arm of PR #1466
      before-after/        section 2, stories #1448 and #1450
      perkind-run1/        section 3, the log that maxComputeBufferInputsVertex
                           was read from; both perkind16 logs print it too
      perkind/ perkind16-A/ perkind16-B/
                           section 4, the per-kind sweep of issue #1413
      lean/                section 5, the lean painter on 2026-10-11
      gputime/             section 6, the check of gpuFrameTime
      diag/                section 7, the diagnosis of 2026-12-23
      patches/             the uncommitted edits of each scratch build
    probe-1502-readback/   the readback of PR #1502 at 9c1dacc: the ctl-*.log
                           captures are the same APK rotated and under the
                           `wm size` override

**The device's clock is wrong.** Log epochs of 2026-12-23 read 2024-01-01.
Intervals inside one file are correct; the dates are the host's.

## Deriving the tables again

From `table-1451/`, `python3 -B analyse.py 1 2 3` prints `results.md` and
`python3 -B cores.py` prints `cores.txt`. From `probe-1488/`,
`python3 -B slack.py before-after` prints `before-after/slack.txt`,
`python3 -B diag/analyse.py` prints the readings of section 7, and
`python3 -B diag/model.py` prints its terms and predictions. All five were run
on this directory when it was written, and the first three match the files byte
for byte. The rows of every `unity-*.md` under `r1/` to `r3/` and of every
`frames.md` were also derived again from the reduced logs here with
`measure/android/frame-table.py`, and they match.

## What was changed

- **The logs are reduced to the lines the tables use.** Each `sweep-A.log` was a
  whole logcat of about 1 MB. It keeps the lines tagged `[showcase]` or
  `[dashscene]`, the `dashscene-cpu` and `dashscene-window` lines, and the
  `Local keyword` error that `TABLE.md` section 5 reports. Each `frames-*.log`
  keeps the `dashscene` and `dashscene-cpu` lines. The rest was the log of the
  phone's other software.
- **Paths into a home directory were replaced.** A path into the shelf where the
  session ran, `dashscene-v021-lanes/`, now names this directory. A path into a
  worktree reads `<worktrees>/`, and the Android SDK reads `<android-sdk>/`. The
  driver scripts are therefore a record of the procedure and do not run as they
  stand.

- **`TABLE.md` carries one correction**, dated, at the end of its section 3. The
  reading above it is unchanged.

## What was left out

A path in these files that names one of the following does not resolve here.

- Every APK (`apks/`, `magenta/device-base.apk`). The sha256 of the two builds
  of the comparison is in `TABLE.md`, and that of the readback's build is in
  `probe-1502-readback/README.md`. `RESULTS.md` gives a shortened sha256 for each
  build of `probe-1488/` except two; the three of `before-after/` are in full in
  the `install.txt` files there. The two it does not give, computed on 2026-12-23
  from the files kept outside this repository: `lean-main.apk`, section 5, is
  `e1a89eb48c6bec599c43d32a2ba93cb38dc6db808854138625b1efa4085f2a37`, and
  `unity-perkind.apk`, the 2 Mpx build of `perkind-run1/`, is
  `eb9f2e3aeea40bd9f70dd153f411217c4d88751220dd0f49c7fbbfc6d3a6bf60`.
- Every build, editor and font log, `probe-1488/diag/build.out`, and the phone's
  settings before and after the table (`phone-before.txt`, `phone-after.txt`).
- The `gfxinfo.txt`, `sf-layers.txt` and `perfetto-*` files that
  `gpu-capture.sh` writes beside its two dumps. No reading is taken from them.
- From `diag/`: the `atrace` captures of `clock-main/` (59 MB), which held no GPU
  frequency event, and the screenshots of the three showcase scenes. The
  screenshots of the arms are kept, because section 7.1 measures them.
- From `perkind-run1/`, the 2 Mpx sweep: everything but its log. It presented
  every kind at the panel rate, so it ranks nothing.
- From the readback of PR #1502: the runs of the sweep script, its test
  evidence and its gate logs.
- The readback of PR #1499 (`pulse-check/`), and the drafts of issue comments.
- The shelf directories `probe-1412/` and `probe-1449/`, which `RESULTS.md`
  names. They belong to earlier sessions and are outside this repository.
