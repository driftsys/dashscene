# Sourced by round.sh and cadence.sh.
export ANDROID_SERIAL=11181FDD4002MY ADB=<android-sdk>/platform-tools/adb
export PATH="$(dirname "$ADB"):$PATH"
O=docs/archive/2026-12-23-v021-canvas-comparison/table-1451
T=<worktrees>/v021-gpu-frame-time
P=com.driftsys.dashscene.showcase
APK=$O/apks/unity-e64fdd0.apk
hash_check() {
  local dev loc head
  dev=$($ADB shell sha256sum "$($ADB shell pm path $P | sed 's/^package://' | tr -d '\r')" | cut -d' ' -f1)
  loc=$(shasum -a 256 "$APK" | cut -d' ' -f1); head=$(git -C $T rev-parse --short HEAD)
  [ -n "$dev" ] && [ "$dev" = "$loc" ] || { echo "HASH MISMATCH device '$dev' local '$loc'"; return 1; }
  [ "$head" = e64fdd0 ] && [ -z "$(git -C $T status --porcelain)" ] || { echo "TREE MOVED: $head"; return 1; }
  echo "hash-ok $dev head $head $(date '+%F %T')"
}
wake() { $ADB shell input keyevent KEYCODE_WAKEUP; $ADB shell wm dismiss-keyguard; }
state_line() {
  echo "state $(date '+%T') thermal=$($ADB shell dumpsys thermalservice | tr -d '\r' | grep -m1 'Thermal Status' | grep -oE '[0-9]+$') $($ADB shell dumpsys battery | tr -d '\r' | grep -E '^ *(temperature|level|USB powered)' | tr -s ' ' | tr '\n' ' ')"
}
