#!/usr/bin/env bash
# Usage: unity-load-memory.sh OUTPUT [ROUND SCENE RENDERER]
# Round 0 is the first launch of each combination. Omit the triple for all rounds.
# A refused launch ends the session: its capture is kept, and the same command
# takes that launch again and goes on.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/lib.sh"
DS_TOOL=unity-load-memory
out="${1:?output directory required}"
shift
app="${DS_APP:-com.driftsys.dashscene.showcase}"
adb="$(ds_adb)"
ds_has_device "$adb" || { ds_warn_no_device; exit 1; }
[ "${DS_DISPLAY:-rotate}" = rotate ] || { ds_warn "DS_DISPLAY must be rotate"; exit 1; }
device="$("$adb" shell getprop ro.product.model | tr -d '\r')"
[ "$device" = "Pixel 5" ] || { ds_warn "session requires Pixel 5, got $device"; exit 1; }
wifi="$("$adb" shell settings get global wifi_on | tr -d '\r')"
[ "$wifi" = 0 ] || { ds_warn "session requires Wi-Fi off"; exit 1; }
package="$("$adb" shell dumpsys package "$app" | tr -d '\r')"
if grep -Eq '(^|[[:space:]])DEBUGGABLE([[:space:]]|$)' <<<"$package"; then
    ds_warn "session requires a release player"
    exit 1
fi
activity="$("$adb" shell cmd package resolve-activity --brief "$app" | tr -d '\r' | tail -1)"
[[ "$activity" == */* ]] || { ds_warn "no launchable activity"; exit 1; }
rotation="$("$adb" shell settings get system user_rotation | tr -d '\r')"
auto="$("$adb" shell settings get system accelerometer_rotation | tr -d '\r')"
size="$("$adb" shell wm size | tr -d '\r' | sed -n 's/^Override size: //p')"
restore_setting() {
    if [ "$2" = null ]; then
        "$adb" shell settings delete system "$1"
    else
        "$adb" shell settings put system "$1" "$2"
    fi
}
restore() {
    "$adb" shell am force-stop "$app" || true
    if [ -n "$size" ]; then "$adb" shell wm size "$size" || true
    else "$adb" shell wm size reset || true; fi
    restore_setting user_rotation "$rotation" || true
    restore_setting accelerometer_rotation "$auto" || true
}
trap restore EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir -p "$out"
commit="$(git rev-parse HEAD)"
# The checkout is not the player: only the installed package's own hash names it.
apk="$("$adb" shell pm path "$app" | tr -d '\r' | sed -n 's/^package://p' | head -1)"
player="$("$adb" shell sha256sum "$apk" | cut -d' ' -f1)"
[[ "$player" =~ ^[0-9a-f]{64}$ ]] || { ds_warn "the installed player could not be hashed"; exit 1; }
identity="$(printf '%s\n' "checkout $commit" "player $player" "$device"; grep -E 'versionCode=|versionName=|lastUpdateTime=' <<<"$package" || true)"
if [ -e "$out/identity.txt" ] && [ "$(cat "$out/identity.txt")" != "$identity" ]; then
    ds_warn "session player or commit changed"
    exit 1
fi
if [ ! -e "$out/session.txt" ]; then
    {
        printf '%s\n' "checkout $commit" "player $player"
        printf '%s\n' "$device" "$package"
        echo 'Release player; Wi-Fi off; rotate 2340x1080; pulse 0.'
        echo 'First launch of each scene and renderer is round 0; five measured rounds follow.'
        echo 'Renderer order rotates each round; meminfo is taken ten seconds after load.'
        echo 'Refuse missing lines, wrong renderer, scene or extent, or a changed pid.'
        echo 'Refuse a load that SurfaceFlinger contradicts (shown() in unity-load-memory-table.py).'
    } > "$out/session.txt"
    printf '%s\n' "$identity" > "$out/identity.txt"
fi
"$adb" shell wm size reset
"$adb" shell settings put system accelerometer_rotation 0

launch() {
    local round="$1" scene="$2" renderer="$3" entry dir pid layer attempt current
    case "$scene" in surfaces) entry=0;; typography) entry=1;; layout) entry=2;; *) return 1;; esac
    case "$renderer" in none|painter|canvas) ;; *) return 1;; esac
    [[ "$round" =~ ^[0-5]$ ]] || return 1
    dir="$out/round-$round-$scene-$renderer"
    [ ! -e "$dir" ] || { ds_warn "capture already exists: $dir"; return 1; }
    mkdir "$dir"
    "$adb" shell am force-stop "$app" || return 1
    "$adb" shell settings put system user_rotation 1 || return 1
    ds_am_start "$adb" -n "$activity" -e unity "'-renderer $renderer -load-entry $entry -pulse 0'" > "$dir/start.txt" || return 1
    pid=""
    for attempt in $(seq 1 300); do
        current="$(ds_pid "$adb" "$app")"
        if [ -n "$pid" ] && [ "$current" != "$pid" ]; then
            ds_warn "player pid changed from $pid to ${current:-missing}"
            return 1
        fi
        if [ -n "$current" ]; then
            pid="$current"
            "$adb" logcat --pid="$pid" -v epoch -d > "$dir/player.log" || return 1
            if grep -Fq '[showcase] created ' "$dir/player.log"; then break; fi
            if grep -Fq '[showcase] load scene ' "$dir/player.log"; then
                sleep 0.1
                "$adb" logcat --pid="$pid" -v epoch -d > "$dir/player.log" || return 1
                break
            fi
        fi
        sleep 0.2
    done
    [ -n "$pid" ] || return 1
    "$adb" shell dumpsys SurfaceFlinger --list > "$dir/layers.txt" || return 1
    layer="$(tr -d '\r' < "$dir/layers.txt" | grep -F "$app" | grep -F '(BLAST)' | head -1 || true)"
    if [ -z "$layer" ]; then
        layer="$(tr -d '\r' < "$dir/layers.txt" | grep -F "$app" | grep -F 'SurfaceView' | head -1 || true)"
    fi
    [ -n "$layer" ] || return 1
    printf '%s\n' "$layer" > "$dir/layer.txt"
    "$adb" shell dumpsys SurfaceFlinger --latency "'$layer'" > "$dir/latency.txt" || return 1
    sleep 10
    "$adb" shell dumpsys meminfo "$pid" > "$dir/meminfo.txt" || return 1
    current="$(ds_pid "$adb" "$app")"
    if [ "$current" != "$pid" ]; then
        ds_warn "player pid changed from $pid to ${current:-missing}"
        return 1
    fi
    printf '%s\n' "$pid" > "$dir/pid.txt"
    python3 "$here/unity-load-memory-table.py" "$dir" --validate "$scene" "$renderer"
}

take() {
    local dir="$out/round-$1-$2-$3"
    if [ -e "$dir" ]; then
        ds_warn "capture already exists: $dir"
        exit 1
    fi
    if ! launch "$@"; then
        ds_warn "refused $dir; retain the raw capture and retake"
        if [ -d "$dir" ]; then mv "$dir" "$dir-refused-$(date +%s)"; fi
        exit 1
    fi
}
if [ "$#" -eq 3 ]; then
    take "$@"
elif [ "$#" -eq 0 ]; then
    renderers=(none painter canvas)
    for round in 0 1 2 3 4 5; do
        for scene in surfaces typography layout; do
            for offset in 0 1 2; do
                renderer="${renderers[$(((round + offset) % 3))]}"
                dir="$out/round-$round-$scene-$renderer"
                if [ -d "$dir" ]; then
                    python3 "$here/unity-load-memory-table.py" "$dir" --validate "$scene" "$renderer"
                else
                    take "$round" "$scene" "$renderer"
                fi
            done
        done
    done
    python3 "$here/unity-load-memory-table.py" "$out" > "$out/tables.md.tmp"
    mv "$out/tables.md.tmp" "$out/tables.md"
else
    ds_warn "supply OUTPUT or OUTPUT ROUND SCENE RENDERER"
    exit 1
fi
