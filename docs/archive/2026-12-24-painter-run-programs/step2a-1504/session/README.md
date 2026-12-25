# Phone session of step 2a, story #1504 (2026-12-25)

The results are in `RESULTS.md`. This file says what is here and how to repeat the session.

## The player

- Base: `e4281870`, the head of `story/v021-fragment-cost-2`.
- `applied.patch`: the patch of the step 1 confirmation, unchanged. It adds the documents S1, RR1,
  G1 and A6, their list in `justfile`, and strict shader variant matching in `DemoBuild`.
- `session.patch`, applied after it. It adds the document `diag-K400.dsb`, three launch
  arguments, and the `[session]` log lines. No shader is changed.
- `apk.sha256` is the hash of `apks/unity-step2a-1504.apk`.
- **The generator of `diag-K400.dsb` is `crates/dashc/examples/k400.rs`, inside `session.patch`.**
  Run it with `cargo run -p dashc --example k400 -- <output directory>`.

| argument | effect |
| --- | --- |
| `-most-runs <n>` | replaces `DrawRouting.MostOrderedRuns`; 0 gives the cut of before step 2a |
| `-clip-state none-as-loop` | each instance in the "none" state takes the clip loop |
| `-clip-state onebox-as-loop` | each instance in the "one box" state takes the clip loop |
| `-draw-every-frame` | the painter draws on each frame, also at rest |

`-clip-state` changes the cut by kind and clip state only. It has no effect on a frame that is over
the bound. A value that is not understood stops the player.

## To repeat it

1. Make a detached worktree at `e4281870` and run `./bootstrap` in it.
2. `git apply applied.patch`, then `git apply session.patch`.
3. `just unity-demo-android 6000.3.23f1 build`. Copy the APK to `apks/unity-step2a-1504.apk`.
   Start no Unity editor after this.
4. `adb install -r` the APK, then `adb shell pm clear com.driftsys.dashscene.showcase`, so that no
   pipeline cache of an earlier player is used.
5. Correct the paths in `scripts/run.sh`. Then run, in this order: `scripts/start.sh` (first
   launches, refused arguments, pictures), `scripts/rounds.sh six`, `clip` and `draws`.
6. `scripts/report.py six`, `clip` and `draws` print the tables, and `scripts/pictures.py` compares
   two directories of pictures.

## The files

- `session.log`: each launch, with the installed hash, the battery temperature and the governor.
- `first-*/`: the first launch of each renderer after the installation, with the whole device log.
- `refuse-*/`: launches with an argument that the player must refuse.
- `shots/<arm>/`: the pictures and the whole device log. `pictures.txt` has the comparisons.
- `r1-<arm>/`, `r2-<arm>/`: the two rounds of each arm, as `unity-frame-cost.sh` writes them.
- `six.txt`, `clip.txt`, `draws.txt`: the output of `report.py`.
- `check-first.txt`, `check-windows.txt`, `check-discarded.txt`, `check-rates.txt`, `check-cores.txt`: the output of
  `scripts/checks.py` with `first`, `windows`, `discarded`, `rates` and `cores`. `check-seams.txt`: the output of `scripts/seams.py`.
- `player1/`: an earlier player that gives no number here. `RESULTS.md` says why it was replaced.
- `logs/build.log`: the build. `phone-*-state.txt`: the phone before and after.

`interrupted/` holds refused or discarded launches (`RESULTS.md`, section 9). To stop a round, stop `rest.sh`, `rounds.sh`,
`session.py` and also the `unity-frame-cost.sh` they started: left running, it presses keys and stops the next player.
