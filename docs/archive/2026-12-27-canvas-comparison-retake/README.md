# The six rows of the Canvas comparison, taken again after step 2b

Taken for story #1504 on a Google Pixel 5 (`redfin`), Adreno 620, Vulkan. The
six rows are of 2026-12-27; the re-check under `recheck/` is of 2026-12-26.

The verdicts and the owner's rulings are in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`,
"The retake of 2026-12-27". The readings are in
`docs/design/android-toolchain.md`, "The six rows after step 2b (2026-12-27)".

**`RESULTS.md` was written before the owner's rulings of 2026-12-27.** It reads
the rows by the rules D1 had until then, so its verdicts are not the current
ones. `amended.txt` has the verdicts by D1 as amended.

    RESULTS.md             the analysis, corrected after an independent review
    RULES.md               the rules, written before the first launch, with the
                           dated change that removed the patch
    tables.txt             every table of RESULTS.md except the refused launches
                           (section 2) and the five windows of section 3, which
                           review.txt lists
    review.txt, extra.txt  checks beside the tables
    amended.txt            the verdicts by amended D1, the shares above 17 ms
                           and the missed frames of the player that draws nothing
    session.log            each launch: start, end, battery, thermal status
    phone-as-*.txt         the state of the phone before and after
    pictures.txt           the picture comparisons
    apk.sha256             the hash of the player
    logs/build.log         its build, with the commit
    logs/r<n>-<state>-<renderer>/   the timed launches; `none` is the floor
    logs/c<n>-<state>/     the launches for the 10 s windows and the cadence
    logs/u*/               the untimed launches; no mean uses them
    logs/shots-*/          the logs of the launches that took pictures
    logs/refused/          three launches refused by RULES.md section 4
    patched/               the patch that reports the draws, the hash of its
                           player, and the log that holds the draws
    scripts/               the drivers, and the scripts that derive the tables
    recheck/               five launches with Wi-Fi off, one of them refused
      panel-rate.txt       their shares above 17 ms and missed frames

## Deriving the tables again

Run in this directory. Each was run here when this was written, and matches the
stored file byte for byte:

    python3 -B scripts/report.py 1,2,3,4,5,6               tables.txt
    python3 -B scripts/review.py                           review.txt
    python3 -B scripts/extra.py                            extra.txt
    python3 -B scripts/amended.py                          amended.txt
    cd recheck && python3 -B scripts/panel-rate.py raw refused   panel-rate.txt

`scripts/read.py` takes the reader of the logs from
`measure/android/frame-table.py` of this repository, which was at `938c2275`.
If a later version of that file changes a result, use the one of that commit.

## What was changed

- **The logs are reduced.** Each `sweep-A.log` and `logcat.log` keeps every line
  of the player's process, the lines that the scripts read, the two kinds of
  line that show that a person used the phone, and the lines that `RESULTS.md`
  names for the compositor, the graphics allocator and the game service.
- **Local paths were replaced**, as `docs/archive/README.md` states, and the
  phone's serial number reads `<device-serial>`. The drivers therefore do not
  run as they stand.
- **`scripts/read.py` finds the repository from its own place**, and not from a
  path on the machine that ran the session.
- **One bound in `RESULTS.md` was corrected after the review of the pull
  request**: composed plus missed is within 5 frames of the player's own count,
  and not within 4. The largest difference is 4.47.
- `scripts/amended.py` and `amended.txt` were written with the records, after
  the session.

## What was left out

It is in `driftsys/dashscene-v021-lanes/`, outside this repository, under
`retake-1504/` and, for the re-check, `step2b-1504/recheck/`.

- The two players, the patched one, and the editor logs of their builds. The
  re-check's player is the one of
  `docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504/`.
- The pictures. Those of the unpatched player have the same bytes as
  `session/shots/product/` and `session/shots/canvas/` of that directory.
- The output of `gfxinfo`, the list of layers and the Perfetto files that
  `gpu-capture.sh` writes, the console output of the rounds, and the rest of
  `patched/`.
- The copy of `measure/android/` that the re-check ran, which is equal to that
  directory at `938c2275`.
