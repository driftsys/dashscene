#!/bin/bash
# Builds the one player, then copies the APK, its hash and the logs.
W=<worktrees>/p1504-retake
O=docs/archive/2026-12-27-canvas-comparison-retake
cd "$W" || exit 1
{ date; git rev-parse HEAD; git status --porcelain; just unity-demo-android 6000.3.23f1 build; s=$?; date; echo "exit $s"; } > "$O/logs/build.log" 2>&1
tail -3 "$O/logs/build.log"; grep -q '^exit 0$' "$O/logs/build.log" || exit 1
cp target/unity-demo-android/editor.log "$O/logs/build-editor.log"
cp target/unity-demo-android/Build/DashsceneShowcase.apk "$O/apks/unity-retake-1504.apk"
(cd "$O/apks" && shasum -a 256 *.apk | tee ../apk.sha256)
git status --porcelain
