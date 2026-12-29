#!/bin/bash
# Builds the one player, then copies the APK, its hash and the logs.
W=<worktrees>/p1522-probe
O=<worktrees>/dashscene-v021-lanes/probe-1522
cd "$W" || exit 1
{ date; git -C "$W" rev-parse HEAD; git -C "$W" status --porcelain; just unity-demo-android 6000.3.23f1 build; s=$?; date; echo "exit $s"; } > "$O/logs/build.log" 2>&1
tail -3 "$O/logs/build.log"; grep -q '^exit 0$' "$O/logs/build.log" || exit 1
cp target/unity-demo-android/editor.log "$O/logs/build-editor.log"
cp target/unity-demo-android/Build/DashsceneShowcase.apk "$O/apks/unity-probe-1522.apk"
(cd "$O/apks" && shasum -a 256 *.apk | tee ../apk.sha256)
git -C "$W" status --porcelain
