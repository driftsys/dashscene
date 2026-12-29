# Wave 19: the measurement of story #1522 (a throwaway probe)

Repository `driftsys/dashscene`. Story #1522: a Unity host renders no frame while the dashscene document is
settled, by setting `OnDemandRendering.renderFrameInterval` from the signal the tick returns. The story says:
measure first, and stop if the result is not worth a host example. This brief is that measurement. Nothing here is
committed. Read the issue first: `gh issue view 1522 -R driftsys/dashscene --comments` and its body with
`--json body`.

You are the implementer. A separate session drives and reviews: it will recompute your numbers from the raw logs,
so keep every raw log and write down every rule before the data it judges.

## Where

- Scratch worktree, already created, detached at `origin/main` (`0525198a`):
  `<worktrees>/p1522-probe`. Run `./bootstrap` in it first.
  Never touch the primary checkout `<worktrees>/dashscene-staging` or another
  worktree. Use absolute paths and `git -C`.
- Output folder: `<worktrees>/dashscene-v021-lanes/probe-1522/` (RULES.md,
  RESULTS.md, tables.txt, session.log, logs/, scripts/, patches/, apk.sha256, phone-as-found.txt,
  phone-as-left.txt, pictures/).
- Earlier sessions to read and reuse BY COPY (edit nothing under them), all under
  `<worktrees>/dashscene-v021-lanes/`: `wave16-retake2-1504.md` (phone rules),
  `retake3-1504/RULES.md`, `retake3-1504/scripts/` (`phone-state.sh`, `session.py`, `read.py`, `frame-table.py`,
  `tables.py`), `retake2-1504/scripts/build.sh` (how the Android player was built). In the repository: the
  **project-gates** skill (`.claude/skills/project-gates/`), `docs/design/android-toolchain.md`,
  `unity/com.driftsys.dashscene/Runtime/SettleLoop.cs`,
  `unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneShowcase.cs`, `DashsceneCanvasBaseline.cs`,
  `DashsceneFramePacing.cs`, and `unity/package-gate/tests/frame_pacing.rs`.

## The probe patch (uncommitted, kept as `patches/probe-1522.patch`)

The smallest edit of the showcase host that makes the policy selectable at launch:

1. One new launch argument, `-interval N` (integer, 1 or more). Absent or 1: the player sets nothing and behaves
   as `main` does. Use the argument path the showcase already uses for `-renderer` and `-pulse`, and print a
   readback line with the value, in the style of the existing readback lines.
2. With N above 1, every `Update`, after the tick: `OnDemandRendering.renderFrameInterval = needsFrame ? 1 : N`,
   where `needsFrame` is the host's existing decision to draw (`SettleLoop.ShouldDraw`'s result, so the forced
   frames after a load and after a changed extent are included). Apply it for `-renderer painter` and for
   `-renderer none`; the Canvas is not part of this measurement.
3. Log lines for the delay measurement (below). Keep them out of the measured window's hot path when not armed.
4. The package gate (`unity/package-gate`) will refuse this edit by name. That is expected for a probe: do not
   change the gate, and do not run it as evidence. Do not edit anything else.

Read Unity 6000.3's documentation of `OnDemandRendering` (`renderFrameInterval`, `willCurrentFrameRender`,
`effectiveRenderFrameRate`) before writing the patch, and quote in RESULTS.md the sentences you rely on.

## What to measure

Pixel 5, one APK, scene `surfaces`, settled (`-pulse 0`), Vulkan (the player's default; say which graphics API
the log names). Arms, interleaved within each round, SIX rounds, order alternated from round to round:

- `painter` with `-interval 1`, `painter` with `-interval 60`;
- `none` (the floor) with `-interval 1` and with `-interval 60`.

Per launch, a fixed window of WALL time (decide its length and the settle time before it in RULES.md; the last
sessions used 25 s windows), because the number of frames is what changes:

1. **Process CPU** over the window, in ms of CPU per second of wall time, and per thread if `DashsceneThreadCost`
   or `/proc/<pid>/task/*/stat` gives it without a new instrument.
2. **GPU work** over the window, per second of wall time. `/sys/class/kgsl/kgsl-3d0/gpubusy` is NOT readable on
   this phone (permission denied, checked today). Find what is readable without root and say so: at least the
   sum of `gpuFrameTime` over the frames the player rendered in the window; also any system counter you can
   read (for example `dumpsys gfxinfo`, a kgsl node that is readable, or the compositor's dump). If only the
   player's own sum exists, say that the result rests on one instrument.
3. **Frames**: how many frames the player rendered in the window (expected about 60 per second at interval 1 and
   about 1 per second at interval 60), and the compositor's composed and missed frames and its presented rate
   over the same window, with the same dumps the last sessions used. State what Android's pacing does with a
   player that submits one frame in 60 (`Application.targetFrameRate = 60` and optimized frame pacing stay as
   the player sets them today).
4. **The picture**: one screenshot while settled at interval 60, at least 10 s after the last rendered frame.
   It must show the scene, equal to the interval 1 screenshot within the tolerance you state in RULES.md.
5. **The delay to the first frame after an advance**, in a separate set of launches (not in the cost windows):
   a document that is settled for at least 2 s and then advances. Read how `-pulse` is defined and use it if it
   gives that; otherwise say what the smallest stimulus is and use it. For interval 1 and interval 60, at least
   20 advances each: the time from the `Update` whose tick reports the advance to (a) the first frame Unity
   renders (`willCurrentFrameRender`, frame count and `Time.realtimeSinceStartupAsDouble` logged), and (b) the
   first presented frame as the compositor reports it, if a dump gives present times for the layer. Report the
   distribution (min, median, max) and the difference between the two intervals in refresh periods.

Also record temperature and thermal status at the start and end of every launch, and write into RESULTS.md a
plain statement, with its evidence, of each thing you could not measure.

Not in this probe: the GLES player (report only what switch the tree offers to build one; do not build it), the
frame after a rebuilt graphics device, the Canvas, any change of the package.

## Rules before data

Write RULES.md before the first timed launch: window and settle lengths, the arms and their order, what makes a
launch invalid and retaken (for example a compositor rate near 30 Hz at interval 1, as `retake3-1504/RULES.md`
defines it; a readback line that does not match the request; a thermal status above 0), how many retakes at most,
the picture tolerance, and how each number in the tables is computed from which log line.

## Phone

Pixel 5, serial `<device-serial>`, ALWAYS `adb -s <device-serial>`. It is shared with other sessions: install,
hash-verify the installed APK, launch, back to back. As found today: Wi-Fi off, battery 100 %, 23.8 C, package
`com.driftsys.dashscene.showcase` installed. Do NOT change Wi-Fi, do-not-disturb or any owner setting; set only
what `phone-state.sh` set (display, rotation, stay-awake) and restore it at the end, recording as-found and
as-left. If the keyguard shows and cannot be dismissed without a credential, STOP and report. Before installing,
pull the installed showcase APK (`pm path`, `adb pull`) into `probe-1522/apks/as-found.apk` with its sha256, and
reinstall it at the end. Build every APK BEFORE the first measurement: a Unity build stops the adb server;
afterwards `adb start-server`, never `kill-server`. `adb shell` loses an embedded space across separate
arguments: verify every launch by the app's own readback line.

## Your sandbox

You run with write access to the worktree and the output folder, and with network access. If the Unity build or
`adb` cannot run inside this sandbox, do not work around it: write the exact command that failed and its error
to `probe-1522/BLOCKED.md`, finish everything that does not need it (the patch, the scripts, RULES.md), and
stop. The driving session will run the blocked command and start you again.

## Stop and report, do not improvise, when

- the player logs an error, an exception or a shader or keyword message;
- a launch refuses, or its readback does not match the request;
- the battery temperature passes 38 C, or the device disappears;
- the build fails for a reason other than the sandbox.

## Not allowed

No commit, no push, no pull request, no issue, no comment on an issue, no merge. No `adb kill-server`. Stop only
processes you started. Do not remove the worktree.

## Final message, at most 450 words

The APK hash and commit; the table per arm (CPU ms per second, GPU ms per second, rendered frames per second,
composed and missed frames, presented rate), mean over the rounds and the spread between rounds; the difference
interval 60 minus interval 1 for the painter and for the floor; the delay distribution for both intervals; the
picture check; what could not be measured; every retaken launch; the phone as left; the paths of RESULTS.md,
tables.txt and the patch. Do not round a difference to hide its sign. Say plainly, as your own reading and
marked as such, whether the saving is large enough to justify a host example.
