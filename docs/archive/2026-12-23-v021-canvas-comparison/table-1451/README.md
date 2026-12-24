# Device lane for the #1451 table, 2026-12-23

Results: `TABLE.md`. Generated tables alone: `results.md`. In order:

    export ANDROID_SERIAL=11181FDD4002MY ADB=<android-sdk>/platform-tools/adb
    cd <worktrees>/v021-gpu-frame-time   # e64fdd0
    just unity-demo-android 6000.3.23f1 build     # build.log, editor.log
    just android-apk release                      # lean-build.log
    # both APKs copied to apks/; phone state recorded in phone-before.txt
    adb install -r apks/unity-e64fdd0.apk
    ./cadence.sh 1; ./round.sh 1
    ./rest-of-rounds.sh     # ref-check.py, then cadence.sh and round.sh for 2 and 3
    ./lean.sh 1; ./lean.sh 2
    python3 -B analyse.py 1 2 3 > results.md
    python3 -B cores.py > cores.txt
    # rotation settings back to 0 and players stopped: phone-after.txt

Each launch inside round.sh is
`DS_DISPLAY=rotate DS_SWEEPS=1 DS_DWELL=25 DS_UNITY_ARGS="-renderer <r> -pulse <0|0.5>" ./measure/android/unity-frame-cost.sh com.driftsys.dashscene.showcase r<N>/<state>-<r>`.
Each reading inside cadence.sh is
`DS_GPU_WINDOW=10 ./measure/android/gpu-capture.sh c<N>/<state>/<scene>-<r> com.driftsys.dashscene.showcase`.
The dump directories hold each run's console output, raw logs and tables.
