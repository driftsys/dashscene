#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export FIXTURE="$tmp/fixture"
mkdir "$FIXTURE"
cat > "$FIXTURE/meminfo.txt" <<'EOF'
 Native Heap     120  100
 Gfx dev         50   0
 GL mtrack       30   0
 App Summary
 Graphics: 40
 TOTAL PSS: 1000 TOTAL RSS: 2000
EOF
cat > "$FIXTURE/latency.txt" <<'EOF'
16666667
985480000 993630000 985480000
1002120000 1010330000 1002120000
1018450000 1026990000 1018450000
1035130000 1043690000 1035130000
EOF
echo 123 > "$FIXTURE/pid.txt"
cat > "$FIXTURE/player.log" <<'EOF'
[showcase] renderer: none
[showcase] pulse: off
[showcase] drawable: 2340x1080 px, document framing 5
[showcase] load extent: 2340x1080
[showcase] load request scene surfaces: renderer none, t 1000000000
[showcase] load scene surfaces: runtime 0, renderer 0, bake 0 (0), draw 0, present 10
[showcase] created scene surfaces: textures 0 (0), buffers 0 (0), font atlases 0 (0)
EOF
for round in 0 1 2 3 4 5; do
    for scene in surfaces typography layout; do
        for renderer in none painter canvas; do
            folder="$tmp/round-$round-$scene-$renderer"
            mkdir "$folder"
            cp "$FIXTURE/meminfo.txt" "$FIXTURE/latency.txt" "$FIXTURE/pid.txt" "$folder/"
            sed "s/surfaces/$scene/g; s/none/$renderer/g" "$FIXTURE/player.log" > "$folder/player.log"
            if [ "$renderer" = canvas ]; then
                sed -i.bak 's/buffers 0 (0)/buffers uncounted/' "$folder/player.log"
            elif [ "$renderer" = painter ]; then
                echo "[showcase] drew scene $scene: 88 instance(s), rung RawBuffer, refused none" >> "$folder/player.log"
            fi
        done
    done
done
sed -i.bak 's/runtime 0/runtime 10/' "$tmp/round-1-surfaces-painter/player.log"
sed -i.bak 's/runtime 0/runtime 5/' "$tmp/round-2-surfaces-painter/player.log"
python3 "$here/unity-load-memory-table.py" "$tmp" > "$tmp/table"
grep -q 'Rounds 1–5' "$tmp/table"
grep -q 'First' "$tmp/table"
# Every column with its own value, so that two exchanged columns fail.
one="$tmp/columns"
mkdir "$one"
cp -R "$tmp"/round-* "$one/"
for folder in "$one"/round-*-layout-painter; do
    sed -i.bak -e 's/runtime .*/runtime 1, renderer 2, bake 4 (5), draw 3, present 300/' \
        -e 's/textures .*/textures 11 (12), buffers 13 (14), font atlases 15 (16)/' "$folder/player.log"
    sed -i.bak -e 's/Heap     120/Heap     137/' -e 's/mtrack       30/mtrack       48/' -e 's/dev         50/dev         71/' \
        -e 's/Graphics: 40/Graphics: 59/' -e 's/PSS: 1000/PSS: 1020/' "$folder/meminfo.txt"
    printf '%s\n' 16666667 '1 990000000 1' '1 1310000000 1' > "$folder/latency.txt"
done
sed -i.bak 's/runtime 1,/runtime 7,/' "$one/round-0-layout-painter/player.log"
for folder in "$one"/round-*-layout-canvas; do
    sed -i.bak 's/PSS: 1000/PSS: 990/' "$folder/meminfo.txt"
done
# One round with a display time among four without: the row has none.
sed -i.bak 's/present 10/present 300/' "$one/round-2-typography-canvas/player.log"
cp "$one/round-2-layout-painter/latency.txt" "$one/round-2-typography-canvas/"
python3 "$here/unity-load-memory-table.py" "$one" > "$tmp/columns.md"
python3 - "$tmp/columns.md" "$here" <<'PY'
import importlib.util, re, sys
spec = importlib.util.spec_from_file_location("t", sys.argv[2] + "/unity-load-memory-table.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
# The mean against the range, on both sides: 12 and 10, then 12.8 and 14.
assert t.separable([10, 10, 10, 10, 20]) and not t.separable([10, 10, 10, 10, 24])
assert t.separable([-10, -10, -10, -10, -20]) and not t.separable([-10, -10, -10, -10, -24])
heads = [[c.strip() for c in r.split("|")[4:-1]] for r in open(sys.argv[1]) if r.startswith("| Scene")]
assert heads == [["runtime", "renderer", "bake", "bake count", "draw", "rest", "present", "shown"],
                 ["textures B", "textures count", "buffers B", "buffers count", "font atlases B",
                  "font atlases count", "TOTAL PSS KiB", "Graphics KiB", "Gfx dev KiB",
                  "GL mtrack KiB", "Native Heap KiB"]], heads
rows = [r for r in open(sys.argv[1]) if r.startswith("| layout | painter | Rounds")]
got = [[float(c.split()[0]) for c in r.split("|")[4:-1]] for r in rows]
want = [[1, 2, 4, 5, 3, 284, 290, 310], [11, 12, 13, 14, 15, 16, 20, 19, 21, 18, 17]]
assert got == want, got
canvas = [r for r in open(sys.argv[1]) if r.startswith("| layout | canvas | Rounds")][1]
assert canvas.count("not counted") == 2, canvas
assert "| -10.000 [-10.000, -10.000] {" in canvas, canvas
text = open(sys.argv[1]).read()
assert not [r for r in text.splitlines() if r.startswith("| layout") and "not separable" in r], "a difference larger than its spread is marked"
assert text.count("not read") == 10, text
legends = [r for r in text.splitlines() if r.startswith("Cells show")]
assert ["`shown`" in r for r in legends] == [True, False], legends
assert "| layout | painter | First | 7.000 " in text, text
PY
grep -Fq '3.000 [0.000, 10.000] {10.000, 5.000, 0.000, 0.000, 0.000} (not separable)' "$tmp/table"
sed -i.bak '/GL mtrack/d' "$tmp/round-1-surfaces-none/meminfo.txt"
if python3 "$here/unity-load-memory-table.py" "$tmp" > "$tmp/bad" 2> "$tmp/error"; then
    echo "missing GL mtrack accepted" >&2; exit 1
fi
grep -q 'GL mtrack' "$tmp/error"
cp "$FIXTURE/meminfo.txt" "$tmp/round-1-surfaces-none/meminfo.txt"
# A table is made only of launches that pass every readback.
rm "$tmp/round-2-layout-none/pid.txt"
if python3 "$here/unity-load-memory-table.py" "$tmp" > "$tmp/bad" 2> "$tmp/error"; then
    echo "a table took a launch without a process id" >&2; exit 1
fi
grep -q 'pid.txt' "$tmp/error"
sed '/drew scene/d' "$tmp/round-1-surfaces-painter/player.log" > "$tmp/no-rung"
cp -R "$tmp/round-1-surfaces-painter" "$tmp/unsaid"
mv "$tmp/no-rung" "$tmp/unsaid/player.log"
if python3 "$here/unity-load-memory-table.py" "$tmp/unsaid" --validate surfaces painter 2> "$tmp/error"; then
    echo "a painter that does not name its rung was accepted" >&2; exit 1
fi
grep -q 'missing, unreadable' "$tmp/error"
sed -i.bak 's/rung RawBuffer/rung InstancedWithoutBrg/' "$tmp/round-1-surfaces-painter/player.log"
if python3 "$here/unity-load-memory-table.py" "$tmp/round-1-surfaces-painter" --validate surfaces painter 2> "$tmp/error"; then
    echo "a painter that draws nothing was accepted" >&2; exit 1
fi
grep -q 'draws nothing' "$tmp/error"
cat > "$tmp/adb" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$FIXTURE/calls"
case "$*" in
    devices) printf 'List of devices attached\nserial\tdevice\n';;
    'shell getprop ro.product.model') echo "${MODEL:-Pixel 5}";;
    'shell settings get global wifi_on') echo "${WIFI:-0}";;
    'shell dumpsys package '*) echo "    pkgFlags=[ HAS_CODE ${FLAG:-} ]";;
    'shell cmd package resolve-activity --brief '*) echo 'app/activity';;
    'shell settings get system user_rotation') echo 2;;
    'shell settings get system accelerometer_rotation') echo 1;;
    'shell pm path '*) echo 'package:/data/app/base.apk';;
    'shell sha256sum '*) if [ "${HASH:-7}" = none ]; then echo "sha256sum: denied"; else printf '%064d  base.apk\n' "${HASH:-7}"; fi;;
    'shell wm size') echo 'Override size: 100x200';;
    'shell pidof '*)
        if [ -e "$FIXTURE/pid-changed" ]; then echo 456; else echo 123; fi;;
    'shell am start '*)
        # The whole session: answer with the launch that was asked for.
        if [ -n "${SESSION:-}" ]; then
            renderer="$(sed -E 's/.*-renderer ([a-z]+).*/\1/' <<<"$*")"
            entry="$(sed -E 's/.*-load-entry ([0-9]).*/\1/' <<<"$*")"
            scenes=(surfaces typography layout)
            sed "s/surfaces/${scenes[$entry]}/g; s/none/$renderer/g" "$SESSION" > "$FIXTURE/player.log"
            if [ "$renderer" = canvas ]; then
                sed -i.bak 's/buffers 0 (0)/buffers uncounted/' "$FIXTURE/player.log"
            elif [ "$renderer" = painter ]; then
                echo '[showcase] drew scene x: 1 instance(s), rung RawBuffer, refused none' >> "$FIXTURE/player.log"
            fi
            echo "$entry $renderer" >> "$FIXTURE/order"
        fi
        echo 'Status: ok';;
    'logcat --pid=123 -v epoch -d') cat "$FIXTURE/player.log";;
    'shell dumpsys SurfaceFlinger --list') printf '%s\n' 'SurfaceView[com.driftsys.dashscene.showcase/a]#1' 'SurfaceView[com.driftsys.dashscene.showcase/a](BLAST)#2';;
    'shell dumpsys SurfaceFlinger --latency '*) cat "$FIXTURE/latency.txt";;
    'shell dumpsys meminfo 123')
        cat "$FIXTURE/meminfo.txt"
        if [ "${CHANGE_PID:-0}" = 1 ]; then touch "$FIXTURE/pid-changed"; fi;;
    *) :;;
esac
EOF
chmod +x "$tmp/adb"
mkdir "$tmp/bin"
printf '#!/bin/sh\necho "sleep $1" >> "$FIXTURE/calls"\n' > "$tmp/bin/sleep"
chmod +x "$tmp/bin/sleep"
export ADB="$tmp/adb" PATH="$tmp/bin:$PATH"
bash "$here/unity-load-memory.sh" "$tmp/run" 0 surfaces none
grep -Fq " -e unity '-renderer none -load-entry 0 -pulse 0'" "$FIXTURE/calls"
grep -q 'shell wm size 100x200' "$FIXTURE/calls"
grep -q 'shell settings put system user_rotation 2' "$FIXTURE/calls"
grep -q 'shell settings put system accelerometer_rotation 1' "$FIXTURE/calls"
# The steps of one launch, in their order.
python3 - "$FIXTURE/calls" <<'PY'
import sys
calls = open(sys.argv[1]).read().splitlines()
at = 0
for step in ("shell am force-stop ", "shell settings put system user_rotation 1", "shell am start ",
             "shell dumpsys SurfaceFlinger --latency 'SurfaceView[com.driftsys.dashscene.showcase/a](BLAST)#2'",
             "sleep 10", "shell dumpsys meminfo 123", "shell pidof "):
    at = next((i + 1 for i in range(at, len(calls)) if calls[i].startswith(step)), None)
    assert at, f"missing or out of order: {step}"
PY
# What must hold before a session starts.
for wrong in 'MODEL=Pixel 6|requires Pixel 5' 'WIFI=1|requires Wi-Fi off' \
             'FLAG=DEBUGGABLE|requires a release player' 'HASH=none|could not be hashed'; do
    if env "${wrong%%|*}" bash "$here/unity-load-memory.sh" "$tmp/wrong" 0 surfaces none 2> "$tmp/error"; then
        echo "a session started with $wrong" >&2; exit 1
    fi
    grep -q "${wrong#*|}" "$tmp/error"
done
if HASH=8 bash "$here/unity-load-memory.sh" "$tmp/run" 1 surfaces none 2> "$tmp/error"; then
    echo "a session went on with another player" >&2; exit 1
fi
grep -q 'player or commit changed' "$tmp/error"
cp "$FIXTURE/player.log" "$tmp/good.log"
cp "$FIXTURE/latency.txt" "$tmp/good-latency"
while IFS='|' read -r mutation why; do
    sed "$mutation" "$tmp/good.log" > "$FIXTURE/player.log"
    if bash "$here/unity-load-memory.sh" "$tmp/refusal" 0 surfaces none 2> "$tmp/error"; then
        echo "invalid capture accepted: $mutation" >&2; exit 1
    fi
    grep -q "$why" "$tmp/error" || { echo "refused for another reason: $mutation" >&2; cat "$tmp/error" >&2; exit 1; }
    # The refused capture is kept.
    ls -d "$tmp"/refusal/round-0-surfaces-none-refused-* > /dev/null
    rm -rf "$tmp/refusal"
done <<'EOF'
s/present 10/present unread/|missing, unreadable
s/2340x1080/1080x2340/|extent readback
s/renderer: none/renderer: canvas/|renderer readback
s/request scene surfaces: renderer none/request scene surfaces: renderer canvas/|load request
s/request scene surfaces/request scene layout/|load request
s/load scene surfaces/load scene layout/|load scene
s/created scene surfaces/created scene layout/|created scene
/created scene/d|created line
s/present 10/present 100/|within 4 periods
s/pulse: off/pulse: every 1 s/|pulse readback
s/runtime 0/runtime 1/|nonzero
s/renderer 0/renderer 1/|nonzero
s/bake 0/bake 1/|nonzero
s/draw 0/draw 1/|nonzero
s/textures 0/textures 1/|nonzero
s/buffers 0 (0)/buffers 1 (1)/|nonzero
s/atlases 0/atlases 1/|nonzero
s/buffers 0 (0)/buffers uncounted/|uncounted for the Canvas
EOF
# After a refusal the same command takes that launch again.
if bash "$here/unity-load-memory.sh" "$tmp/again" 0 surfaces none; then exit 1; fi
cp "$tmp/good.log" "$FIXTURE/player.log"
bash "$here/unity-load-memory.sh" "$tmp/again" 0 surfaces none
[ "$(find "$tmp/again" -maxdepth 1 -name 'round-0-surfaces-none*' | wc -l | tr -d ' ')" = 2 ]
# A 300 ms load. Frames queued before the request are still shown after it.
sed 's/present 10/present 300/' "$tmp/good.log" > "$FIXTURE/player.log"
printf '%s\n' 16666667 '1 990000000 980000000' '1 1006000000 996000000' \
    '1 1023000000 1002000000' '1 1310000000 1301000000' > "$FIXTURE/latency.txt"
bash "$here/unity-load-memory.sh" "$tmp/slow" 0 surfaces none
# The same load with a frame shown in the middle of it, and with a late one.
cp "$FIXTURE/latency.txt" "$tmp/slow-latency"
echo '1 1200000000 1190000000' >> "$FIXTURE/latency.txt"
if bash "$here/unity-load-memory.sh" "$tmp/middle" 0 surfaces none; then
    echo "a frame shown during the load was accepted" >&2; exit 1
fi
sed 's/1310000000/1500000000/' "$tmp/slow-latency" > "$FIXTURE/latency.txt"
if bash "$here/unity-load-memory.sh" "$tmp/late" 0 surfaces none; then
    echo "a late display was accepted" >&2; exit 1
fi
# A dump whose oldest frame is after the request cannot show what came before.
sed '/ 990000000 /d' "$tmp/slow-latency" > "$FIXTURE/latency.txt"
if bash "$here/unity-load-memory.sh" "$tmp/uncovered" 0 surfaces none; then
    echo "a dump that does not cover the request was accepted" >&2; exit 1
fi
# The bound of four periods, on both sides of it, for a load of 300 ms.
python3 - "$here" "$tmp" <<'PY'
import importlib.util, pathlib, sys
spec = importlib.util.spec_from_file_location("t", sys.argv[1] + "/unity-load-memory-table.py")
t = importlib.util.module_from_spec(spec); spec.loader.exec_module(t)
folder = pathlib.Path(sys.argv[2])
def shown(present, *times):
    (folder / "latency.txt").write_text("16666667\n" + "".join(
        f"1 {1000000000 + int(ms * 1e6)} 1\n" if ms is not None else "1 0 0\n" for ms in times))
    try:
        return t.shown(folder, 1000000000, present)
    except ValueError as error:
        return str(error)
assert shown(300, -10, 60, 360) == 360
assert "while the player was loading" in shown(300, -10, 75, 360)
assert "within 4 periods" in shown(300, -10, 60, 375)
assert "do not cover" in shown(300, None, 60, 360)
# Nothing tells a queued frame from the loaded one in a load this short.
assert shown(28, -6, 10, 27, 44) is None
assert "within 4 periods" in shown(28, -6, 10, 27, 100)
# Four periods are 66.7 ms.
assert shown(65, -10, 60, 80) is None and shown(68, -10, 60, 80) == 80
PY
cp "$tmp/good.log" "$FIXTURE/player.log"
cp "$tmp/good-latency" "$FIXTURE/latency.txt"
if CHANGE_PID=1 bash "$here/unity-load-memory.sh" "$tmp/pid-refusal" 0 surfaces none; then
    echo "changed pid accepted" >&2; exit 1
fi
rm -f "$FIXTURE/pid-changed"
# The whole session, then the same command again: it takes no launch twice.
export SESSION="$tmp/good.log"
bash "$here/unity-load-memory.sh" "$tmp/session"
[ "$(wc -l < "$FIXTURE/order" | tr -d ' ')" = 54 ]
[ "$(sort "$FIXTURE/order" | uniq -c | awk '{print $1}' | sort -u)" = 6 ]
# The scenes come in one order, and each renderer runs first in two rounds of six.
[ "$(awk 'NR % 3 == 1 {print $1}' "$FIXTURE/order" | tr -d '\n')" = 012012012012012012 ]
[ "$(awk 'NR % 9 == 1 {print $2}' "$FIXTURE/order" | tr '\n' ' ')" = 'none painter canvas none painter canvas ' ]
grep -q 'Rounds 1–5' "$tmp/session/tables.md"
bash "$here/unity-load-memory.sh" "$tmp/session"
[ "$(wc -l < "$FIXTURE/order" | tr -d ' ')" = 54 ]
# A capture whose process id was never confirmed stops a resumed session, before
# it takes the launch that is missing after it.
rm -r "$tmp/session/round-5-layout-none"
rm "$tmp/session/round-3-layout-canvas/pid.txt"
if bash "$here/unity-load-memory.sh" "$tmp/session" 2> "$tmp/error"; then
    echo "a capture without a process id was accepted" >&2; exit 1
fi
grep -q 'pid.txt' "$tmp/error"
[ "$(wc -l < "$FIXTURE/order" | tr -d ' ')" = 54 ]
echo "Unity load memory harness tests passed"
