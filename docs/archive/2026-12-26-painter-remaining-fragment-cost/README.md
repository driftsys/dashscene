# The painter's remaining fragment cost — the probe, the Mac gates and the phone session

Taken for step 2b of story #1504, on 2026-12-25 and 2026-12-26. **The timings
under `raw/`, and the pictures under `shots/`, are measurements of a Google
Pixel 5** (`redfin`), Adreno 620, Vulkan. `base/`, `logs/`, `task-*/` and the
compiled shader text come from a Unity editor and a player on a Mac.

The change is described in `docs/design/unity-csharp-host.md`, "Two draw paths";
the reading is in `docs/design/android-toolchain.md`, "The remaining fragment
cost, an interim reading (2026-12-26)"; what the probe settled is in
`docs/technotes/unity-painter-gpu-cost.md`.

    equal-pictures.txt     each picture that was left out, and the kept one with
                           the same bytes
    probe3-1504/           the probe that came before the specification
      RESULTS.md           its analysis, with the arms P to WQA
      patches/             the uncommitted edits of its player
      raw/                 the player's log and the driver's log of each round
      shots*/              screenshots, named <entry>-<arm>.png, and their logs
      gles/                compiled GLES text of the arms
      logs/                the driver's output, and the GLES text of the
                           unmodified tree
      scripts/             the driver, and the scripts that derive the tables
    step2b-1504/           the change, checked on a Mac and read on the phone
      base/                pictures and compiled text before the change
      scripts/             the scripts that take and compare pictures and text,
                           and those that run the mutations
      task-3/              the demo pictures after the text program changed; its
                           README.md names the three pixels
      task-7/holes/        which showcase strokes get a hole, and its size
      logs/                the failing runs and mutations of Tasks 2 to 9
      task-10/             the last Mac session, at `15daf8ad`
        mutations.md       each check of the step, and the mutation that fails it
        mutations/         the mutations that this session ran
        results.txt        each gate, its exit code and its summary
        compare.txt        every picture comparison
        gate-cut/          the player's logs with a forced cut
        logs/              the Android build
        gles/              compiled GLES text of the change, ordered path
      session/             the phone session
        RESULTS.md         its analysis, corrected after a review
        issue-1513.md      the first windows of each entry
        raw/r<n>-<arm>/    one directory per launch that counts
        first-*/ refuse-*/ the first launches, and two refused arguments
        refused/ interrupted/  launches not used, RESULTS.md section 2
        shots/             the picture launches
        *.txt              the derived tables and checks
    review-pass1/          the first review of the pull request, on a Mac
      mutations.txt        the checks of unity-ffi, unity-render and the
                           conformance test that it added or made stricter, and
                           the mutation that fails each
      conformance-figures.txt  the error of each shader function in both
                           languages, after the probes with a negative radius
    review-pass2/          the second review, on a Mac
      mutations.txt        its own mutations, and those of the package-gate
                           checks that the first review's commit changed
      conformance-figures.txt  the same table, with the probes of a negative
                           radius beside positive ones and of `clamp_radii`

In these files `<out>` is `step2b-1504/`, `<probe3>` is `probe3-1504/` and
`<lanes>` is the shelf outside the repository where the work ran.

## The rulings of the controller

- Three pixels on glyph edges, 1 level apart on Metal, are accepted for the text
  program. On the phone no pixel of `typography` differs from step 2a.
- Demo picture 00 differs from `base/` in 245 pixels at 1 level on Metal: 243 on
  the edges of strokes, and two of those three. Demo picture 02 differs from it
  in 80, all from the same change: `task-10/compare.txt` has both numbers with
  the ring against the full quad. That is accepted. The limit of 200 pixels is
  for full-quad strokes against the base.
- A pill or a circle gets no hole. No showcase stroke needs a better one.
- The phone session gives no D1 verdict on the GPU. The retake of the six rows
  has to pass D1's panel-rate test in every round, or take the `frameReady`
  cadence.
- The size of this archive, about 20 MB, is accepted: the two earlier archives
  of the story are about as large.

## Deriving the tables again

Run in `step2b-1504/session`. Each was run on this directory when it was
written, and matches the stored file byte for byte:

    python3 -B scripts/report.py                           tables.txt
    python3 -B scripts/first.py                            first.txt
    python3 -B scripts/unread.py                           unread.txt
    python3 -B scripts/framecount.py raw/r* refused/*      framecount.txt
    python3 -B scripts/shortage.py raw/r* refused/*        shortage.txt
    python3 -B scripts/cpu-counts.py                       cpu-counts.txt
    python3 -B scripts/panel-rate.py raw                   panel-rate.txt

`scripts/logsearch.sh`, given the logs in the order of `shader-log-search.txt`,
prints that file. `scripts/panel-rate.py` on the session directory of step 2a
prints `panel-rate-2a.txt` except its last section, because the archived logs of
step 2a do not hold the line that it counts. In `probe3-1504`,
`scripts/analyse.py`, `margin.py` and `stages.py` print
`table-rounds-1-2.txt`, `margin-typography.txt` and `stages.txt`.
`scripts/compare-shots.sh` was not run here, because it needs picture sets that
are left out.

## What was changed

- **The logs are reduced.** Each `sweep-A.log` and `logcat.log` of the session
  keeps every line of the player's process, the lines that the scripts read, the
  two kinds of line by which a script detects that a person used the phone, and
  the lines that `RESULTS.md` section 11 names for the compositor and for the
  game service. The rest was the log of the phone's other software, its Wi-Fi
  lines among them. The two editor logs of an Android build keep the lines about
  the package's shaders.
- **Local paths were replaced**, as `docs/archive/README.md` states, and the
  phone's serial number reads `<device-serial>`. A path into the shelf now names
  this directory, or that of an earlier step, from the root of the repository.
  The drivers therefore do not run as they stand.
- **One label in `session/tables.txt` was corrected on 2026-12-26**: `typography`
  on the GPU in a transition is "below, inside the band" and not "no result". No
  number changed.

## What was left out

A path in these files that names one of the following does not resolve here.

- Every APK. The sha256 of each is in an `apk.sha256` file, in
  `task-10/DashsceneShowcase.apk.sha256` or in `base/README.md`.
- Every other Unity build and editor log, and the output of the gates that
  passed. `task-10/results.txt` has the summary line of each.
- Pictures with the same bytes as a kept one, and 14 that nothing cites: the
  constant-colour arm of the probe and the clip frames of Tasks 2 to 4.
- The second take of the base, and the compiled text of Tasks 2 to 9. The last
  text of Task 9 is equal to `task-10/gles/`. The 14 `DOTS_INSTANCING_ON` texts
  are equal to those of `base/gles/` and are kept there alone.
- The task reports and the ledger that `mutations.md` names (`task-N-report.md`,
  `progress.md`). They were working files outside version control.
