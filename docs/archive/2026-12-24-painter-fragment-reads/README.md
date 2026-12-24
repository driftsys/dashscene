# The painter's vertex-stage reads — the probe and the phone session

Taken on a Google Pixel 5 (`redfin`, `11181FDD4002MY`), Android 14, Adreno 620,
Vulkan, on 2026-12-24, for step 1 of story #1504. **The timings and screenshots
under `raw/`, `shots*/` and `session/` are device measurements.** The compiled
shader text and `base/` come from a Unity editor on a Mac.

The specification and the plan are beside this directory:
`2026-12-24-painter-fragment-reads.md` and
`2026-12-24-painter-fragment-reads-plan.md`. The change is described in
`docs/design/unity-csharp-host.md`, "Two draw paths"; the reading is in
`docs/design/android-toolchain.md`, "The vertex-stage reads, an interim reading
(2026-12-24)"; what the probe settled is in
`docs/technotes/unity-painter-gpu-cost.md`.

    probe-1504/            the probe that came before the specification: are the
                           per-fragment buffer reads the cost?
      RESULTS.md           its analysis, with the variants A to R
      patches/             the uncommitted edits of its two players
      apply*.py            the scripts that made those edits
      raw/r1 to raw/r6     the player's log and the driver's log of each round
      raw-rounds*.out      the driver's console output
      table-rounds-*.txt   the tables, from analyse.py
      shader/ shader-b/    compiled text of the variants, one set per player
      shots/ shots-b/ shots-settled/
                           screenshots, named <entry>-<variant>.png
      drive.py b.sh settled.py cmp.py analyse.py
                           the driver, and the scripts that derive the tables
    step1-1504/            the change, built and read on the phone
      RESULTS.md           the analysis of the phone session, corrected after
                           two reviews, with the controller's ruling
      issue-1509.md        the cause of the wrong edges, before the phone session
      surfaces-text.md     how a colour reaches the output, and the probe's
                           one-level difference in blue
      session/r1-* r2-*    the two rounds at rest, one directory per launch
      session/p1-* p2-*    the two rounds with `-pulse 0.5`
      session/shots/       screenshots and log of each picture launch; the `-2`
                           directories are the control launches
      session/*.txt *.md   the derived tables, and the glyph limit that was
                           written before any comparison
      confirm/             the second phone session, on `f8e604bf`: pictures
                           and cost of the code with both reviews' corrections
      session/review6-rerun/
                           the output of the review's scripts
      review6/             those scripts: an independent recomputation
      scripts/             the driver and the scripts of the analysis
      edges.py             ten edges of `layout` against the scene's geometry
      mac-edges.py precision-search.py crosscheck/
                           the 16-bit model of the wrong edges
      gles/                compiled GLES text, one directory per tree: `base`
                           before the change, `float-strip` one declaration,
                           `task2` both declarations, `task3` the instance row
                           passed flat, `task4` the table rows as well, `task4b`
                           the change as the phone read it, at `85c93064`,
                           `fix1` with the corrections of the first review,
                           which came after the phone session, `probe-b-c` the
                           probe's variants, `arms` the measured player
      DumpGles.cs          the editor script that wrote that text
      text-equality/       the harness that evaluates two texts bit for bit
      patches/arms.patch   the uncommitted edits of the measured player
      base/compare/02.png  `layout` on Metal, which issue-1509.md measures
      logs/                task-2-red.log, the editor gate failing on the shader
                           before the declarations; task-4-text-equality.log;
                           task-6-arms-text.log; task-6-edges-control.log

**The device's clock is wrong.** Log epochs of 2026-12-24 read 2024-01-02.
Intervals inside one file are correct; the dates are the host's.

## Deriving the tables again

Run from the root of the repository, with `S` for `step1-1504` in this
directory. All of these were run on this directory when it was written, and
match the stored file byte for byte except where stated:

    python3 -B S/scripts/analyse.py rest r1 r2    session/table-rest.txt
    python3 -B S/scripts/analyse.py pulse p1 p2   session/table-pulse.txt
    python3 -B S/scripts/cadence.py               session/cadence.txt
    python3 -B S/scripts/check-arms.py            logs/task-6-arms-text.log
    python3 -B S/review6/<name>.py                session/review6-rerun/<name>.txt
    python3 -B probe-1504/analyse.py 1 2          table-rounds-1-2.txt
    python3 -B probe-1504/analyse.py 3 4          table-rounds-3-4.txt

`review6/f1.py` prints two lines fewer than its stored output, because two
screenshots it looks for are left out. The picture scripts need numpy and
Pillow. `scripts/attribute.py` and `scripts/where.py` were not run here: they
read the `levels-before-float-*.npy` files, which `scripts/levels.py` writes.

The compiled fragment stage of `gles/fix1/` is that of `gles/task4b/`. In bash,
this prints `20 equal`:

    fragment() { sed -n '/^#ifdef FRAGMENT/,$p' "$1"; }
    for f in S/gles/fix1/*.glsl; do
      cmp <(fragment "$f") <(fragment "S/gles/task4b/${f##*/}") && echo equal
    done | sort | uniq -c

## What was changed

- **The logs are reduced to the lines the tables use.** Each `sweep-A.log`,
  `logcat.log` and `player.log` keeps the lines that contain `[showcase]`,
  `[dashscene]`, `dashscene-cpu`, `dashscene-window` or `Local keyword`. The
  rest was the log of the phone's other software. So the statement in
  `RESULTS.md` that the full logs hold no line with "robust" cannot be checked
  here.
- **Local paths were replaced.** A path into the shelf where the session ran
  now names this directory from the root of the repository. A path into a
  worktree reads `<worktrees>/`, the Android SDK reads `<android-sdk>/`, and a
  session's temporary directory reads `<scratch>/`. The drivers, `crosscheck/q.py`
  and `text-equality/run.sh` therefore do not run as they stand.

## What was left out

A path in these files that names one of the following does not resolve here.

- Every APK. The sha256 of each is in the `RESULTS.md` of its session.
- Every build, editor and gate log except the four under `logs/`.
- `session/levels-before-float-*.npy`, 43 MB, which `levels.py` writes again.
- The Python environment and the intermediate text of `review6/`.
- From `shots-b/`, every variant but `a`, `d` and `h`. The others repeat arms of
  `shots/`, or are `e`, which draws only `S1` and `A6` correctly.
- The Mac pictures of each task, except the one named above.
