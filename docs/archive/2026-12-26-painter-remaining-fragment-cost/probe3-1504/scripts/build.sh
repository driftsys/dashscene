#!/bin/bash
# usage: build.sh <n>. Builds the player, then copies the APK, the logs and the GLES text.
W=<worktrees>/p1504-step2b; L=docs/archive/2026-12-26-painter-remaining-fragment-cost/probe3-1504
cd $W || exit 1
date; PROBE_DUMP=$W/probe-dump.txt just unity-demo-android 6000.3.23f1 build > $L/logs/build-$1.log 2>&1; s=$?; date; echo "exit $s"
tail -5 $L/logs/build-$1.log
[ $s = 0 ] || exit $s
cp $W/target/unity-demo-android/Build/DashsceneShowcase.apk $L/apks/player$1.apk; (cd $L/apks; shasum -a 256 *.apk | tee ../apk.sha256)
D=$(find $W/target/unity-demo-android -name ProbeDump -type d | head -1); rm -rf $L/gles; cp -R "$D" $L/gles; ls $L/gles
