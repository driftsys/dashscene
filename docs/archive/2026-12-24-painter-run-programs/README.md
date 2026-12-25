# The painter's run programs — the probe, the Mac gates and the phone session

Taken for step 2a of story #1504, on 2026-12-24 and 2026-12-25. **The timings
under `raw/` and `session/`, and the pictures under `shots/`, are measurements
of a Google Pixel 5** (`redfin`, `11181FDD4002MY`), Adreno 620, Vulkan. The
compiled shader text, `base/`, `task3b/` and `task7/` come from a Unity editor
and a player on a Mac.

The specification and the plan are beside this directory:
`2026-12-24-painter-run-programs.md` and
`2026-12-24-painter-run-programs-plan.md`. The change is described in
`docs/design/unity-csharp-host.md`, "Two draw paths"; the reading is in
`docs/design/android-toolchain.md`, "The run programs, an interim reading
(2026-12-25)"; what the probe settled is in
`docs/technotes/unity-painter-gpu-cost.md`.

    probe2-1504/           the probe that came before the specification
      RESULTS.md           its analysis, with the arms A to XG
      patches/             the uncommitted edits of its two players
      raw/                 the player's log and the driver's log of each round
      shots/               screenshots, named <entry>-<arm>.png, and the edge
                           check of each arm
      shots-player1/       the logs and edge checks of the first player
      gles/                compiled GLES text of the arms, second player
      logs/                the driver's console output
      scripts/             the driver, and the scripts that derive the tables
      xc2/                 a third player: is a clip state for one box needed?
    step2a-1504/           the change, checked on a Mac and read on the phone
      base/                pictures and compiled text before the change;
                           README.md has the commands
      scripts/             the scripts that take and compare pictures and text;
                           clip-relative-edge*.cpp and clip-small-edge.py are the
                           float32 ports of the clip test
      task3b/              the pictures after the per-corner arithmetic; those of
                           every later task are equal to them
      task7/               the last Mac session, at `e4281870`
        mutations.md       each check of the step, and the mutation that fails it
        mut/ mutate.py     the mutations that this session ran
        results.txt logs/  each gate, its exit code and its output
        gles/              compiled GLES text of the change as merged
        render/clip.png    the one render-gate picture that task3b/ has not
      evidence/            added after the review of the pull request: the
                           evidence for three figures that the durable records
                           state, and mutations.md for the checks it added
      logs/ task*/         the failing runs, mutations and gate output of Tasks 2
                           to 6, which mutations.md cites
      session/             the phone session
        RESULTS.md         its analysis, corrected after two reviews
        README.md          the player, the arguments and how to repeat it
        r1-* r2-*          the two rounds of each arm, one directory per launch
        shots/             the picture launches
        first-* refuse-*   the first launches, and two refused arguments
        interrupted/       refused and discarded launches, RESULTS.md section 9
        player1/           hash, log and patch of an earlier player that gives no
                           number
        *.txt              the derived tables and checks

**The device's clock is wrong.** Log epochs of 2026-12-25 read as January 2024.
Intervals inside one file are correct; the dates are the host's.

## The rulings of the session's controller

- The clip state has three values in the program of one kind and two in the
  general program (`probe2-1504/xc2/`).
- An edge width that is not greater than zero, or small against the
  coordinates, keeps clip code. The factor is 2^-16, and the pivot counts.
- The rounding difference between the one-box program and the loop is accepted.
- In four render-gate frames 280 pixels differ from `base/` by one level. That
  is accepted as rounding; the limit of 200 pixels is for the showcase scenes.
- `MostOrderedRuns` stays 64, and the choice made at the bound is left to
  step 2b.

## Deriving the tables again

Run from the root of the repository, with `P` for `probe2-1504` and `S` for
`step2a-1504/session` in this directory. All of these were run on this directory
when it was written, and match the stored file byte for byte:

    python3 -B P/scripts/analyse.py              P/table-rounds-1-2.txt
    python3 -B P/xc2/scripts/analyse.py          P/xc2/table.txt
    python3 -B S/scripts/report.py six           S/six.txt
    python3 -B S/scripts/report.py clip          S/clip.txt
    python3 -B S/scripts/report.py draws         S/draws.txt
    python3 -B S/scripts/checks.py <check>       S/check-<check>.txt
    uv run --with numpy --with pillow S/scripts/seams.py
                                                 S/check-seams.txt

`<check>` is `first`, `windows`, `discarded`, `rates` or `cores`. Run in `S`,
`bash scripts/logsearch.sh first-canvas/logcat.log first-painter/logcat.log
shots/*/logcat.log` prints `shader-log-search.txt`. `scripts/pictures.py` was
not run here, because it needs picture sets that are left out.

## What was changed

- **The logs are reduced.** Each `sweep-A.log`, `player.log`, `player-*.log` and
  `logcat.log` keeps the lines that contain `[showcase]`, `[dashscene]`,
  `[session]`, `dashscene-cpu`, `dashscene-window` or `Local keyword`, and the
  two kinds of line by which a script detects that a person used the phone. A
  `logcat.log` also keeps every line of the player's process. The rest was the
  log of the phone's other software.
- **Local paths were replaced**, as `docs/archive/README.md` states. A path into
  the shelf where the work ran now names this directory, or that of step 1, from
  the root of the repository. The drivers therefore do not run as they stand.
  `<lanes>` in a results file is that shelf.
- `checks.py`, `seams.py` and `where.py` read files of step 1. Their relative
  paths now name `2026-12-24-painter-fragment-reads/`.

## What was left out

A path in these files that names one of the following does not resolve here.

- Every APK. The sha256 of each is in the `apk*.sha256` file of its session.
- Every Unity build and editor log, and the output of `just build` and
  `just test`. The last `just build` on `e4281870` read `2636 tests run: 2636
  passed, 19 skipped`.
- Picture sets that are byte-identical to a kept one:
  - `probe2-1504/shots-player1/` is equal to the same arms of `shots/`. In
    `shots/`, arms `e` and `ec` are equal to `a`, `de` to `d`, and `dc` and `xf`
    to `xc`.
  - `session/shots/none-as-loop`, `product-2` and `unbounded` are equal to
    `product`. Their logs are kept.
  - `base-2/` is equal to `base/`. The showcase pictures of every task from 3 on
    are equal to `task3b/compare/`, and their render-gate pictures to
    `task3b/render/` with one of two versions of `clip.png`, of which the last is
    kept.
- Pictures that nothing cites: the constant-colour arms `k`, `kx` and `kg` of the
  probe, those of the mutation runs and of the takes with an edge width of zero,
  and those of `player1/`.
- Compiled text of the first probe player, of `xc2/` where it is equal to
  `gles/`, and of Tasks 2 to 6. The last text of Task 6 is equal to `task7/gles/`,
  and the 26 texts of Tasks 4 to 6a are among its 30.
- The output of each single mutation in `task7/mut/`, of which `fast.log`,
  `fast2.log` and `unity.log` hold the failures.
- The task reports and the ledger that `mutations.md` names (`task-N-report.md`,
  `progress.md`). They were working files outside version control.
- The float32 port behind the size of the rounding difference between the one-box
  program and the loop. It was a reviewer's and was not kept.
