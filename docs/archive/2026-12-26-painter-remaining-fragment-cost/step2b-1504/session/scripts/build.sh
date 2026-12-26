#!/bin/bash
# Builds the one player of the session, then copies the APK, its hash and the logs.
W=<worktrees>/p1504-step2b-session
O=docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504/session
cd "$W" || exit 1
{ date; git rev-parse HEAD; just unity-demo-android 6000.3.23f1 build; s=$?; date; echo "exit $s"; } > "$O/logs/build.log" 2>&1
tail -3 "$O/logs/build.log"; grep -q '^exit 0$' "$O/logs/build.log" || exit 1
cp target/unity-demo-android/editor.log "$O/logs/build-editor.log"
cp target/unity-demo-android/Build/DashsceneShowcase.apk "$O/apks/unity-step2b-1504.apk"
(cd "$O/apks" && shasum -a 256 *.apk | tee ../apk.sha256)
