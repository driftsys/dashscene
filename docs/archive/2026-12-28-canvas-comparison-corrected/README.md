# The Canvas comparison against the corrected Canvas

Taken on 2026-12-28 for story #1504 on a Google Pixel 5 (`redfin`), Adreno 620,
Vulkan, from one player of `cfff3303`, the commit of pull request #1521.

The rule, the verdicts and the owner's rulings are in
`docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`,
"Against the corrected Canvas (2026-12-28)". The readings are in
`docs/design/android-toolchain.md`, "The six rows against the corrected Canvas
(2026-12-28)".

**Neither `RESULTS.md` holds the owner's last rulings.** That of
`retake2-1504/` has no total, and calls "D1 as on `main`" the rules of
2026-12-27.

    recompute.py           derives the times of the painter and the Canvas, the
                           bands, the verdicts and the frame rates from the logs
                           of both sessions, written with the records; it shares
                           no code with the scripts below
    recompute.txt          its output
    retake2-1504/          six rounds of the six rows
    retake3-1504/          twelve rounds of `surfaces` at rest

In each session's directory:

    RESULTS.md             the analysis
    RULES.md               the rules, written before the first launch, with
                           their dated additions
    tables.txt             the tables
    session.log            each launch: start, end, battery, thermal status
    phone-as-*.txt         the state of the phone before and after
    scripts/               the drivers, and the scripts that derive the tables
    logs/r<n>-<state>-<renderer>/   the timed launches; `none` is the floor
    logs/u*/               the untimed launches; no mean uses them

In `retake2-1504/` alone:

    review/                the independent review: its parser, a second script
                           and their output
    review.txt, extra.txt  the session's own checks beside the tables
    tables-without-round-4.txt      the verdicts without round 4
    pictures.txt           the picture comparisons
    apk.sha256             the hash of the player
    logs/build.log         its build, with the commit
    logs/c<n>-<state>/     the launches for the 10 s windows and the cadence
    logs/refused/          the cadence launch with no record of the layer
    logs/shots-*/          the pictures, and the logs of their launches

The directory holds 1068 files, 18 MB.

## Deriving the tables again

Each was run here when this was written, and matches the stored file byte for
byte. In this directory:

    python3 -I -B recompute.py                       recompute.txt

In `retake2-1504/`:

    python3 -B scripts/report.py 1,2,3,4,5,6         tables.txt, first part
    python3 -B scripts/verdict.py 1,2,3,4,5,6        tables.txt, the rest
    python3 -B scripts/verdict.py 1,2,3,5,6          tables-without-round-4.txt,
                                                     after its first two lines
    python3 -B scripts/review.py                     review.txt
    python3 -B scripts/extra.py                      extra.txt
    python3 -B review/parse.py                       review/parse.txt
    python3 -B review/extra.py                       review/extra.txt

In `retake3-1504/`:

    python3 -B scripts/tables.py                     tables.txt

`retake3-1504/scripts/review-parse.py` does not run alone, because it looks for
the logs of 2026-12-27 in `../retake-1504`, which is not here; `tables.py` reads
a part of its text.

`recompute.py` and some of the others also read
`docs/archive/2026-12-27-canvas-comparison-retake/`, and `review/extra.py` reads
the pictures of `docs/archive/2026-12-26-painter-remaining-fragment-cost/`.

## What was changed

- **Three corrections in `retake2-1504/RESULTS.md`, from the independent
  review**: section 5 names the fourth launch in the 30 Hz state,
  `c6-transition-1`; the statement that the change is the Canvas's has its limit
  for the transition; and the statement on the CPU drift in section 4 names
  `surfaces` in a transition too.
- **The logs are reduced.** Each `sweep-A.log` and `logcat.log` keeps every line
  of the player's process, the lines that the scripts read, and the lines that
  show an error of a player, a touch of the phone, the start of an application,
  the compositor's statistics or the game service.
- **Local paths were replaced**, as `docs/archive/README.md` states, and the
  phone's serial number reads `<device-serial>`. The drivers therefore do not
  run as they stand.
- **The scripts find the other archives by relative paths**, and `read.py` uses
  the system's temporary directory.

## What was left out

It is not in this repository. It is in `driftsys/dashscene-v021-lanes/`, under
`retake2-1504/` and `retake3-1504/`.

- The player, the editor log of its build, the log of `./bootstrap` and the
  console output of the rounds of the first session.
- The output of `gfxinfo`, the list of layers and the Perfetto files that
  `gpu-capture.sh` writes.
- The copy of `measure/android/` that the second session ran, which is that
  directory at `cfff3303`.
- The 108 dumps of the entries 4 to 6 in the timed launches of `retake3-1504/`,
  whose values no table uses.
- The lines removed from the logs.
