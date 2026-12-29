#!/bin/bash
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
W=<worktrees>/p1522-probe
cd "$W"
case "$1" in a) pacing=on;; b) pacing=off;; *) exit 2;; esac
test "$(git -C "$W" rev-parse HEAD)" = 0525198aeb789995dfe4865dbb52783e69a7c104
git -C "$W" diff 0525198a | cmp - "$D/patches/probe-1522b.patch"
export DASHSCENE_PROBE_PACING=$pacing
log="$D/logs/build-$1"
test ! -e "$D/apks/$1.apk"
just unity-demo-android 6000.3.23f1 build > "$log.log" 2>&1 || { tail -30 "$log.log"; exit 1; }
cp target/unity-demo-android/editor.log "$log-editor.log"
grep -F "[demo-build] android:" "$log-editor.log" | grep -F "optimized frame pacing $pacing," | grep -F "graphics Vulkan"
cp target/unity-demo-android/Build/DashsceneShowcase.apk "$D/apks/$1.apk"
cd "$D/apks"
shasum -a 256 "$1.apk" | tee "$1.sha256"
