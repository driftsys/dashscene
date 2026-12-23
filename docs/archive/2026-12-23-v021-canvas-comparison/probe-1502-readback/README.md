# PR #1502 device readback, 2026-12-23

HEAD 9c1dacc, Pixel 5 11181FDD4002MY, Unity 6000.3.23f1.
APK: apks/unity-gpu-frame-time-9c1dacc.apk
sha256 6df63833476d2730911f81c21db758c130dc5bae74bb3523667a2c993c6c9e0b

An emulator (emulator-5554) was also attached: always export ANDROID_SERIAL.
The device clock is wrong (2024-01-01), so log epochs are not the real date.

Commands, in order (./bootstrap was not run):

    cd <worktrees>/v021-gpu-frame-time
    just unity-demo-android 6000.3.23f1 build      # build.log; editor.log, fonts.log
    adb start-server; adb devices                  # the build stops the adb server
    export ANDROID_SERIAL=11181FDD4002MY
    adb install -r docs/archive/2026-12-23-v021-canvas-comparison/probe-1502-readback/apks/unity-gpu-frame-time-9c1dacc.apk
    cd docs/archive/2026-12-23-v021-canvas-comparison/probe-1502-readback; APK=apks/unity-gpu-frame-time-9c1dacc.apk
    ./readback.sh rest-painter $APK "-renderer painter -pulse 0" 26 3
    ./readback.sh rest-canvas  $APK "-renderer canvas -pulse 0" 22 3
    ./readback.sh rest-none    $APK "-renderer none -pulse 0" 22 3
    ./readback.sh off-painter  $APK "-renderer painter -pulse 0 -no-gpu-time" 20 3
    ./readback.sh transition-painter $APK "-renderer painter -pulse 0.5" 22 3
    ./run-script-canvas.sh     # exit 1, no unity-gpu.md: see below
    ./run-script-painter.sh    # exit 0, script-painter-rest/unity-gpu.md
    for r in 1 2; do for d in rotate wmsize; do
      DISPLAY_SETUP=$d ./readback.sh ctl-$d-$r $APK "-renderer painter -pulse 0" 15 2
    done; done

readback.sh wakes the phone, locks rotation, checks the installed hash and sends
the player arguments as one quoted extra. Its DISPLAY_SETUP option was added
after the first five launches, which used what is now the default (rotate).
unread-summary.txt leaves out the first window after a launch or entry change.

Two things found:

1. unity-frame-cost.sh exits 1 with no message on a -renderer canvas run: its
   rung= line greps for 'rung' under pipefail, and only the painter logs one.
2. gpuFrameTime depends on how 2340x1080 is reached. Painter at rest, ctl-*:
   user_rotation 1 gives 11.07 / 7.50 ms (surfaces / typography); the script's
   wm size 2340x1080 gives 13.78 / 13.20 ms. The player logs the same extent.

## Second part, 2026-12-23: both findings changed in the PR

Commits 0317855 (rung), 25a4cf8 (DS_DISPLAY), a417206 (wait for the launcher).
No Unity source changed, so the same APK was read.

    ./run-script-rotate.sh     # painter, canvas, none; two sweeps each
                               # -> script-rotate-<renderer>/, script-rotate.console.txt

script-rotate-*-NOWAIT-refused/ are the runs at 25a4cf8, before the wait: sweep B
came up in portrait and the script refused it. red-*.txt and mutants-*.txt are
the test evidence, gates/ the gate logs at a417206.
