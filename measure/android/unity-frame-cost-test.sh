#!/usr/bin/env bash
# Drives `unity-frame-cost.sh` end to end against a stub `adb`, to check its
# refusal of a `unity-cpu.md` with no numeric `cpu ms per presented frame`, the
# player arguments it launches with and records, its check of the player's
# readback of them, a run held at rest, and its report of a player that wrote
# no census. Needs no device, no SDK and no NDK.
#
# `unity-frame-table-test.sh` checks the parser's output, but the refusal is in
# the sweep script, which only a device reaches. The stub replays the committed
# fixture capture as the sweep's logcat, and answers every compositor dump with
# one fixture dump, so the script runs sweeps of three entries, one sweep unless
# a case sets SWEEPS, with no waiting (`sleep` is stubbed too).
#
#   control  the fixture dump, 163 presented frames: entry 1 has a numeric
#            `cpu ms per presented frame`, and the script must exit 0. It sends
#            the up-arrow key once, after the launch, and the provenance says so
#   zero     the same dump with `totalFrames = 0`: entry 1 keeps a numeric
#            `cpu %` but every `cpu ms per presented frame` is `—`, and the
#            script must exit 1 with the refusal. A numeric `cpu %` beside a
#            dash is what tells the cpu ms column apart from the cpu % column
#            The control run also launches once with no `-e`, and its
#            provenance says `(no arguments)`
#   args     `DS_UNITY_ARGS='-renderer canvas -pulse 0.5'` and the player's
#            matching readback: one launch carrying them as one quoted extra,
#            exit 0, and the arguments in every table's provenance
#   typed    `-pulse 0.50` read back as `every 0.5 s`: exit 0, because the
#            period is compared as a number
#   rest     `-pulse 0`, `pulse: off`, and no frame-cost or thread-cost line
#            at all: exit 0 with a numeric `unity-cpu.md`, a `unity-gpu.md`
#            whose rows name the renderer, and neither of the other two
#            tables, an earlier run's copies included
#   restoff  the same with `-no-gpu-time` and no gpu-time line: exit 0 with
#            `unity-cpu.md` alone, `extents none` in its provenance
#   offfirst `-no-gpu-time` before `-renderer canvas -pulse 0.5`, and no
#            gpu-time line: exit 0 without a `unity-gpu.md`
#   floor    `-renderer none` without `-pulse 0`: exit 1 naming `-pulse 0`
#   floorrest `-renderer none -pulse 0`: exit 0 with a `unity-gpu.md`
#   noapi    no graphics line: exit 1 with the graphics API refusal
#   rotate   `DS_DISPLAY=rotate`, two sweeps: exit 0, the rotation asked for
#            before each launch, no `wm size` override and no up-arrow key, and
#            the provenance says so. The control run pins the default's order
#   unturned the same with every line in portrait: exit 1
#   unverified `DS_DISPLAY=rotate`, at rest with `-no-gpu-time`, so no line
#            reports an extent: exit 1 naming the way out, and no table
#   badsetup an unknown `DS_DISPLAY`: exit 1 naming the two values, no launch
#   named    `DS_DISPLAY=wm-size`: the default's order
#   twosweeps two sweeps, each with one line logged before its marker: exit 0,
#            both counted as left out and none as de-duplicated
#   bounds   every edge of the "logged before `entry 1 start`" rule: exit 0 with
#            exactly two lines left out
#   cutextent a gpu-time line cut before its extent: exit 0
#   nogpu    `-renderer canvas` and no gpu-time line: exit 1
#   restnogpu the same at rest: exit 1, with this run's `unity-cpu.md` left and
#            an earlier run's tables gone
#   deadgpu  every gpu-time window without a reading: exit 1
#   bare     `-renderer` with no name: exit 0 with a `unity-gpu.md`
#   badbyte  a cut UTF-8 sequence in the census read, in another process's line,
#            in the graphics line after its API name, and in a frame-cost and a
#            gpu-time line after their extent, with `sed`, `cut` and `awk`
#            refusing them, and `grep` leaving the line out, outside `LC_ALL=C`:
#            exit 0
#   badextent the same capture with no gpu-time line and only the cut graphics
#            line: exit 0 with its extent
#   baddrift the same with the cut frame-cost line at another extent: exit 1
#   badfailed the same tools, and a cut sequence in the player's error: exit 1
#            quoting the error
#   restmid  held at rest, two extents after the `entry 1 start` marker: exit 1
#   restgpu  held at rest, two sweeps at two extents: exit 1
#   unread, wrongrenderer, wrongpulse, nearpulse, restasperiod, periodasoff,
#   pulsealone
#            the readback absent, naming another renderer, another period
#            (2.5 s or 0.6 s for 0.5), a period for `-pulse 0`, `off` for
#            `-pulse 0.5`, or `-pulse` passed without `-renderer`, which
#            nothing reads back: each exits 1 and names the readback
#   nolines  `-pulse 0.5` and no frame-cost line: exit 1, since only a run
#            held at rest is exempt
#   resttwo, restsweeps
#            held at rest with frame-cost lines at two extents, in one sweep
#            or across two: exit 1, since rest exempts no extent at all, not
#            two of them
#   quote    a single quote in `DS_UNITY_ARGS`: exit 1 and no launch at all
#   failed   no census line and a `[dashscene]` error in the log: exit 1
#            quoting the error after ONE census read, not asking whether the
#            player is installed
#   missing  no census line and only a `W` `[dashscene]` line: exit 1 asking
#            whether the player is installed, quoting nothing
#
#     ./measure/android/unity-frame-cost-test.sh

set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
fixtures="${here}/fixtures"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
failures=0
fail() {
    echo "unity-frame-cost-test: FAIL: $*" >&2
    failures=$((failures + 1))
}

mkdir -p "${work}/bin"
# The capture `logcat -v epoch -d` returns: the fixture, plus the graphics line
# the script requires once per run, which the fixture does not carry, as the
# Pixel 5 logged it on 2026-12-23. The graphics line names no rung.
{
    cat "${fixtures}/unity-frame-cost.log"
    printf '         1705482048.000 23903 23922 I Unity   : [showcase] graphics: Vulkan, Adreno (TM) 620, Vulkan 1.1.0 [512.490.0 (0x801ea000)]\n'
} > "${work}/norung.log"
# The painter's `drew` line is the only one that names a rung, so a Canvas or a
# floor capture is built from norung.log and a painter's from capture.log.
painter_drew() {
    printf '         1705482048.300 23903 23922 I Unity   : [showcase] drew scene typography: 393 instance(s), rung RawBuffer\n'
}
{ cat "${work}/norung.log"; painter_drew; } > "${work}/capture.log"
# A player launched under `-renderer` also publishes gpu-time lines: one before
# the `entry 1 start` marker at another extent, two readable and one cut, from the parser's fixture, without its renderer lines.
# This one is the Canvas's, or the floor's: neither logs a rung.
{
    cat "${work}/norung.log"
    grep -F '[showcase] gpu time — ' "${fixtures}/unity-gpu-time.log"
} > "${work}/baseline.log"

cat > "${work}/bin/adb" <<'STUB'
#!/usr/bin/env bash
case "$*" in
    devices) printf 'List of devices attached\nstub-1\tdevice\n' ;;
    "shell getprop ro.product.model") echo "Stub" ;;
    "shell date -u +%Y%m%dT%H%M%SZ") echo "20260101T000000Z" ;;
    "shell cmd package resolve-activity --brief "*) echo "com.driftsys.dashscene.showcase/.Main" ;;
    "shell am start "*) echo "$*" >> "${STUB_STARTS}"; echo start >> "${STUB_KEYS}"
        # The launcher's late reset, if the script left it no time, lands here.
        if [ -e "${STUB_DISPLAY}.reset" ]; then
            rm "${STUB_DISPLAY}.reset"; echo 0 > "${STUB_DISPLAY}.rotation"
        fi
        touch "${STUB_DISPLAY}.running"
        echo "start at rotation $(cat "${STUB_DISPLAY}.rotation" 2>/dev/null || echo 0)" >> "${STUB_DISPLAY}" ;;
    "shell am force-stop "*) echo stop >> "${STUB_DISPLAY}"
        if [ -e "${STUB_DISPLAY}.running" ]; then
            rm "${STUB_DISPLAY}.running"; touch "${STUB_DISPLAY}.reset"
        fi ;;
    "shell wm size "* | "shell settings put system "*) shift; echo "$*" >> "${STUB_DISPLAY}"
        if [ "$4" = user_rotation ]; then echo "$5" > "${STUB_DISPLAY}.rotation"; fi ;;
    "shell input keyevent "*) echo "$4" >> "${STUB_KEYS}" ;;
    # Sweep B's capture, where a case gives one: the second launch is sweep B.
    "logcat -v epoch -d") if [ -n "${STUB_CAPTURE_B}" ] && [ "$(wc -l < "${STUB_STARTS}")" -ge 2 ]; then
        cat "${STUB_CAPTURE_B}"; else cat "${STUB_CAPTURE}"; fi ;;
    "shell pidof "*) echo "23903" ;;
    "shell getconf CLK_TCK") echo "100" ;;
    "logcat -d") echo read >> "${STUB_READS}"
        if [ -n "${STUB_NO_CENSUS}" ]; then cat "${STUB_CAPTURE}"
        else printf 'I other   : cut \342\200\nI Unity   : [showcase] entries: 3\n'; fi ;;
    "shell dumpsys SurfaceFlinger --timestats -dump --maxlayers 8") cat "${STUB_DUMP}" ;;
    *) ;;
esac
exit 0
STUB
# Stopping the running player returns to the launcher, which resets
# `user_rotation` to 0 a moment LATER: on a Pixel 5 the value set right after the
# stop was overwritten within half a second. Any wait is long enough here.
cat > "${work}/bin/sleep" <<'STUB'
#!/usr/bin/env bash
if [ -e "${STUB_DISPLAY}.reset" ]; then
    rm "${STUB_DISPLAY}.reset"; echo 0 > "${STUB_DISPLAY}.rotation"
fi
exit 0
STUB
chmod +x "${work}/bin/adb" "${work}/bin/sleep"

# `sed`, `cut` and `awk` that refuse an invalid UTF-8 sequence unless `LC_ALL` is C, as
# the macOS ones do in a UTF-8 locale. GNU's accept it, so without these the
# `badbyte` cases would check nothing on Linux. The input is the last argument
# where that is a file, and standard input otherwise; an `awk` over standard
# input is not checked, because some of the script's read none.
mkdir -p "${work}/strict"
for tool in sed cut awk; do
    cat > "${work}/strict/${tool}" <<STRICT
#!/usr/bin/env bash
if [ "\${LC_ALL:-}" != C ]; then
    input="\${!#}"
    if [ ! -f "\${input}" ]; then
        input=/dev/null
        if [ "${tool}" != awk ]; then
            input="\$(mktemp "${work}/strict-input.XXXXXX")"
            cat > "\${input}"
            exec < "\${input}"
        fi
    fi
    if ! python3 -c 'import sys; open(sys.argv[1], "rb").read().decode("utf-8")' "\${input}" 2>/dev/null; then
        echo "${tool}: illegal byte sequence" >&2
        exit 1
    fi
fi
exec "$(command -v "${tool}")" "\$@"
STRICT
    chmod +x "${work}/strict/${tool}"
done
# `grep` as GNU's behaves outside the C locale without `-a`: a matching line that
# holds an invalid sequence is left out of the output, with a message, and the
# exit status does not change. The macOS one prints the line, so without this the
# same cases would check nothing about `grep` there.
cat > "${work}/strict/grep" <<STRICT
#!/usr/bin/env bash
as_text=0
for word in "\$@"; do
    if [ "\${word}" = -a ]; then as_text=1; fi
done
if [ "\${LC_ALL:-}" = C ] || [ "\${as_text}" -eq 1 ]; then
    exec "$(command -v grep)" "\$@"
fi
matched="\$(mktemp "${work}/strict-matched.XXXXXX")"
LC_ALL=C "$(command -v grep)" "\$@" > "\${matched}"
status=\$?
python3 -c '
import sys
binary = False
for line in open(sys.argv[1], "rb"):
    try:
        line.decode("utf-8")
        sys.stdout.buffer.write(line)
    except UnicodeDecodeError:
        binary = True
if binary:
    print(f"grep: {sys.argv[2]}: binary file matches", file=sys.stderr)
' "\${matched}" "\${!#}"
exit "\${status}"
STRICT
chmod +x "${work}/strict/grep"

cp "${fixtures}/unity-frame-cost-entry-1-sf-timestats.txt" "${work}/control-dump.txt"
sed 's/^totalFrames = 163$/totalFrames = 0/' "${work}/control-dump.txt" > "${work}/zero-dump.txt"

# run <case> [player arguments] -> exit status; output in ${work}/<case>.out
# and .err, every `am start` the script sent in ${work}/<case>.starts, the
# launches and key codes in order in ${work}/<case>.keys, the launches, stops and
# display settings in order in ${work}/<case>.display, and one line per census
# read in ${work}/<case>.reads. The logcat capture is
# ${work}/<case>-capture.log (and sweep B's <case>-capture-b.log) and the
# compositor dump ${work}/<case>-dump.txt where they exist, and the shared ones
# where not. SWEEPS sets DS_SWEEPS (1 by default), CENSUS_WAIT
# DS_CENSUS_WAIT and SETUP DS_DISPLAY.
# `DS_UNITY_ARGS` is always set from the second argument, so a value in the
# caller's own environment never reaches a case.
run() {
    local capture="${work}/capture.log" dump="${work}/control-dump.txt" capture_b=""
    [ -e "${work}/$1-capture.log" ] && capture="${work}/$1-capture.log"
    [ -e "${work}/$1-capture-b.log" ] && capture_b="${work}/$1-capture-b.log"
    [ -e "${work}/$1-dump.txt" ] && dump="${work}/$1-dump.txt"
    (
        cd "${work}" &&
            PATH="${work}/bin:${PATH}" ADB="${work}/bin/adb" \
            STUB_CAPTURE="${capture}" STUB_CAPTURE_B="${capture_b}" STUB_DUMP="${dump}" \
            STUB_STARTS="${work}/$1.starts" STUB_READS="${work}/$1.reads" \
            STUB_KEYS="${work}/$1.keys" STUB_DISPLAY="${work}/$1.display" \
            DS_DISPLAY="${SETUP:-}" \
            STUB_NO_CENSUS="${STUB_NO_CENSUS:-}" DS_CENSUS_WAIT="${CENSUS_WAIT:-60}" \
            DS_SWEEPS="${SWEEPS:-1}" DS_DWELL=0 DS_WM_SIZE="" DS_UNITY_ARGS="${2:-}" \
            "${here}/unity-frame-cost.sh" com.driftsys.dashscene.showcase "${work}/out-$1" \
            > "${work}/$1.out" 2> "${work}/$1.err"
    )
}

mkdir -p "${work}/out-control"
touch "${work}/out-control/unity-gpu.md"
run control
status=$?
# `-renderer` is absent, so the player publishes no gpu-time line and an
# earlier run's table is removed.
if [ -e "${work}/out-control/unity-gpu.md" ]; then
    fail "the control run left a unity-gpu.md over a capture with no gpu-time line."
fi
if [ "${status}" -ne 0 ]; then
    fail "the control run exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/control.err" >&2
elif ! grep -q '^| A | 1 | .* | [0-9][0-9.]* | [0-9]* |$' "${work}/out-control/unity-cpu.md"; then
    fail "the control run's unity-cpu.md has no entry 1 row with a numeric"
    fail "  cpu ms per presented frame, so the zero case below proves nothing."
fi

run zero
status=$?
if [ "${status}" -ne 1 ]; then
    fail "the zero-presented run exited ${status}, not 1: a unity-cpu.md whose"
    fail "  every cpu ms per presented frame is — was accepted."
elif ! grep -qF "none has a numeric cpu ms per presented frame" "${work}/zero.err"; then
    fail "the zero-presented run exited 1, but not with the refusal. Its stderr:"
    sed 's/^/    /' "${work}/zero.err" >&2
fi
if ! grep -q '^| A | 1 | .* | [0-9][0-9]* | — | [0-9]* |$' "${work}/out-zero/unity-cpu.md" 2>/dev/null; then
    fail "the zero-presented run's entry 1 row does not have a numeric cpu % beside"
    fail "  a — cpu ms, so a guard reading the cpu % column would also pass."
fi

# **The player's own arguments reach the launch as ONE extra.** `adb shell`
# joins its argv with spaces and the device's shell splits the line again, so
# a value with a space in it is delivered only if it carries its own quotes —
# `-e unity -renderer canvas` would hand `am` a bare `canvas` as a package
# filter, and the player would see `-renderer` alone and draw the painter.
launch="shell am start -n com.driftsys.dashscene.showcase/.Main"
if [ ! -e "${work}/control.starts" ] || [ "$(wc -l < "${work}/control.starts")" -ne 1 ] \
    || ! grep -qxF -- "${launch}" "${work}/control.starts"; then
    fail "the control run did not launch exactly once with no player arguments:"
    sed 's/^/    /' "${work}/control.starts" >&2 2>/dev/null
fi
for table in unity-frames unity-threads unity-cpu; do
    if ! grep -qxF -- "    player    (no arguments)" "${work}/out-control/${table}.md"; then
        fail "the control run's ${table}.md does not say it had no player arguments."
    fi
    if ! grep -A1 -xF -- "    display   asked for wm size 2340x1080, and sent one up-arrow key after launch," \
        "${work}/out-control/${table}.md" \
        | grep -qxF -- "              which turns the showcase and does nothing under -renderer"; then
        fail "the control run's ${table}.md does not say what the sweep asked the display for."
    fi
done
# One up arrow after the launch, then one page-down per entry.
keys="$(tr '\n' ' ' < "${work}/control.keys")"
if [ "${keys}" != "start 19 93 93 93 " ]; then
    fail "the control run sent \"${keys}\", not one up arrow (19) after the launch"
    fail "  and one page-down (93) per entry."
fi

# refused <case> <player arguments> <text>: the case must exit 1 with <text>
# in its stderr.
refused() {
    run "$1" "$2"
    local status=$?
    if [ "${status}" -ne 1 ]; then
        fail "the $1 run exited ${status}, not 1."
    elif ! LC_ALL=C grep -qF -- "$3" "${work}/$1.err"; then
        fail "the $1 run exited 1, but not saying \"$3\". Its stderr:"
        sed 's/^/    /' "${work}/$1.err" >&2
    fi
}

# The player's readback, as `DashsceneCanvasBaseline.Awake` writes it at launch.
readback() {
    printf '         1705482048.100 23903 23922 I Unity   : [showcase] pulse: %s\n' "$1"
    printf '         1705482048.200 23903 23922 I Unity   : [showcase] renderer: %s\n' "$2"
}
{ cat "${work}/baseline.log"; readback "every 0.5 s" canvas; } > "${work}/args-capture.log"
run args '-renderer canvas -pulse 0.5'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "the run with DS_UNITY_ARGS exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/args.err" >&2
else
    if ! grep -qxF -- "${launch} -e unity '-renderer canvas -pulse 0.5'" "${work}/args.starts"; then
        fail "DS_UNITY_ARGS did not reach the launch as one quoted extra. It sent:"
        sed 's/^/    /' "${work}/args.starts" >&2
    fi
    for table in unity-frames unity-threads unity-gpu unity-cpu; do
        if ! grep -qxF -- "    player    -renderer canvas -pulse 0.5" "${work}/out-args/${table}.md"; then
            fail "${table}.md does not record the player arguments in its provenance."
        fi
    done
fi

{ cat "${work}/baseline.log"; readback "every 0.5 s" canvas; } > "${work}/typed-capture.log"
run typed '-pulse 0.50 -renderer canvas'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "-pulse 0.50 read back as every 0.5 s exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/typed.err" >&2
fi

# **At rest, no frame-cost or thread-cost line closes**, because the player
# skips drawing a settled scene. The gpu-time line counts every frame and does
# close, so `unity-cpu.md` and `unity-gpu.md` are the tables left. An earlier
# run's other two are planted first, to be removed.
no_samples() {
    grep -vF -e '[showcase] frame cost' -e '[showcase] thread cost' "${work}/baseline.log"
}
{ no_samples; readback off canvas; } > "${work}/rest-capture.log"
mkdir -p "${work}/out-rest"
touch "${work}/out-rest/unity-frames.md" "${work}/out-rest/unity-threads.md"
run rest '-renderer canvas -pulse 0'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "the at-rest run exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/rest.err" >&2
elif ! grep -q '^| A | 1 | .* | [0-9][0-9.]* | [0-9]* |$' "${work}/out-rest/unity-cpu.md"; then
    fail "the at-rest run's unity-cpu.md has no entry 1 row with a numeric"
    fail "  cpu ms per presented frame."
elif [ -e "${work}/out-rest/unity-frames.md" ] || [ -e "${work}/out-rest/unity-threads.md" ]; then
    fail "the at-rest run left a frame-cost or thread-cost table in its directory."
elif ! grep -qxF -- "    extents   1080x2340 (as reported)" "${work}/out-rest/unity-cpu.md"; then
    fail "the at-rest run's unity-cpu.md does not carry the gpu-time lines' extent."
fi
if ! grep -qF '| A | scene surfaces | canvas | 1080x2340 | 240 | 7.53 |' "${work}/out-rest/unity-gpu.md" 2>/dev/null \
    || ! grep -qxF -- "    player    -renderer canvas -pulse 0" "${work}/out-rest/unity-gpu.md"; then
    fail "the at-rest run wrote no unity-gpu.md with its gpu-time row and provenance."
fi
if grep -qF '2340x1080' <<<"$(grep '^| A | ' "${work}/out-rest/unity-gpu.md")" \
    || ! grep -qxF -- "    left out  1 gpu-time line(s), logged before their process's entry 1 start" \
        "${work}/out-rest/unity-gpu.md"; then
    fail "the at-rest run's unity-gpu.md does not leave out, and count, the line"
    fail "  logged before the entry 1 start marker."
elif grep -qF "unity-gpu: 1 line(s) entered two captures" "${work}/rest.out" "${work}/rest.err"; then
    fail "the at-rest run reports the line it left out as a de-duplicated one."
fi

# **No gpu-time line is a failure only where one is due**: under `-renderer`,
# and without the flag that turns the instrument off.
grep -vF '[showcase] gpu time' "${work}/rest-capture.log" > "${work}/restoff-capture.log"
mkdir -p "${work}/out-restoff"
touch "${work}/out-restoff/unity-gpu.md"
run restoff '-renderer canvas -pulse 0 -no-gpu-time'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "the at-rest run with -no-gpu-time exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/restoff.err" >&2
elif [ -e "${work}/out-restoff/unity-gpu.md" ]; then
    fail "the at-rest run with -no-gpu-time left a unity-gpu.md."
elif ! grep -qxF -- "    extents   none (as reported)" "${work}/out-restoff/unity-cpu.md"; then
    fail "the at-rest run with -no-gpu-time does not say no extent was reported."
fi
{ cat "${work}/norung.log"; readback "every 0.5 s" canvas; } > "${work}/offfirst-capture.log"
run offfirst '-no-gpu-time -renderer canvas -pulse 0.5'
status=$?
if [ "${status}" -ne 0 ] || [ -e "${work}/out-offfirst/unity-gpu.md" ] \
    || [ ! -e "${work}/out-offfirst/unity-frames.md" ]; then
    fail "-no-gpu-time before -renderer, in a transition, exited ${status}, or left"
    fail "  a unity-gpu.md or no unity-frames.md. Its stderr:"
    sed 's/^/    /' "${work}/offfirst.err" >&2
fi

# The floor draws no frame, so only a run held at rest can be taken of it.
{ no_samples; readback "every 2.5 s" none; } > "${work}/floor-capture.log"
refused floor '-renderer none' "the floor is taken at rest, with -pulse 0"
{ no_samples; readback off none; } > "${work}/floorrest-capture.log"
run floorrest '-renderer none -pulse 0'
status=$?
if [ "${status}" -ne 0 ] \
    || ! grep -qF '| A | scene surfaces | none | ' "${work}/out-floorrest/unity-gpu.md"; then
    fail "the floor held at rest exited ${status} or has no gpu-time row. Its stderr:"
    sed 's/^/    /' "${work}/floorrest.err" >&2
fi

# **Only the painter names a rung**, so a Canvas or a floor run has none to read.
# Its tables say so, and the painter's quote theirs.
no_rung="none reported, since only a painter draw line names one"
while read -r table rung; do
    if ! grep -qxF -- "    rung      ${rung}" "${work}/out-${table}.md"; then
        fail "out-${table}.md does not give its rung as \"${rung}\"."
    fi
done <<RUNGS
control/unity-frames RawBuffer
args/unity-gpu ${no_rung}
rest/unity-gpu ${no_rung}
rest/unity-cpu ${no_rung}
floorrest/unity-gpu ${no_rung}
RUNGS

# A capture without a graphics line is refused with the reason, not in silence.
grep -vF '[showcase] graphics:' "${work}/capture.log" > "${work}/noapi-capture.log"
refused noapi '' "did not agree on a graphics API"

# **How the display reaches landscape.** The default overrides `wm size` once and
# never asks for a rotation. `rotate` clears any override and asks for the
# rotation before EVERY launch, once the reset that follows the stop before it
# has passed. Both put the phone back.
display_order() {
    local got
    got="$(tr '\n' '|' < "${work}/$1.display")"
    if [ "${got}" != "$2" ]; then
        fail "the $1 run set the display up in the wrong order. Expected, then sent:"
        printf '    %s\n' "$2" "${got}" >&2
    fi
}
put_back="stop|wm size reset|settings put system user_rotation 0|settings put system accelerometer_rotation 1|"
display_order control \
    "wm size 2340x1080|settings put system accelerometer_rotation 0|stop|start at rotation 0|stop|${put_back}"
sed 's/ at 1080x2340 over / at 2340x1080 over /' "${work}/rest-capture.log" > "${work}/rotate-capture.log"
sed 's/23903/23904/g' "${work}/rotate-capture.log" > "${work}/rotate-capture-b.log"
SETUP=rotate SWEEPS=2 run rotate '-renderer canvas -pulse 0'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "the run with DS_DISPLAY=rotate exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/rotate.err" >&2
fi
turned="stop|settings put system accelerometer_rotation 0|settings put system user_rotation 1|start at rotation 1|stop|"
display_order rotate "wm size reset|${turned}${turned}${put_back}"
if grep -qx 19 "${work}/rotate.keys"; then
    fail "the rotate run sent the up arrow, which asks a showcase to turn itself."
fi
for table in unity-gpu unity-cpu; do
    if ! grep -A1 -xF -- "    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the" \
        "${work}/out-rotate/${table}.md" \
        | grep -qxF -- "              panel's physical size: no wm size override, and no up-arrow key" \
        || grep -qF "asked for wm size" "${work}/out-rotate/${table}.md"; then
        fail "the rotate run's ${table}.md does not say how it reached landscape."
    fi
done
# Portrait throughout is one extent, so only a check of its shape refuses it.
cp "${work}/rest-capture.log" "${work}/unturned-capture.log"
SETUP=rotate refused unturned '-renderer canvas -pulse 0' "did not draw in landscape"
# The restoff run above is this input under the default setup, and exits 0. Here
# no line the script reads an extent from is there, so no table may be published.
cp "${work}/restoff-capture.log" "${work}/unverified-capture.log"
SETUP=rotate refused unverified '-renderer canvas -pulse 0 -no-gpu-time' \
    "reported no extent, so its orientation could not be verified"
if ! grep -qF -- "Drop -no-gpu-time, or use the default DS_DISPLAY=wm-size" "${work}/unverified.err"; then
    fail "the unverified run's refusal does not name the way out."
fi
if ls "${work}/out-unverified/"*.md >/dev/null 2>&1; then
    fail "the unverified run published a table."
fi
SETUP=landscape refused badsetup '' "DS_DISPLAY must be wm-size or rotate, not 'landscape'"
if [ -e "${work}/badsetup.starts" ]; then
    fail "an unknown DS_DISPLAY launched the player."
fi
# The default by its name is the default.
SETUP=wm-size run named
status=$?
if [ "${status}" -ne 0 ] || ! cmp -s "${work}/control.display" "${work}/named.display"; then
    fail "DS_DISPLAY=wm-size exited ${status}, or differs from the default."
fi

# left_out <case> <count>: the case's run succeeded, its unity-gpu.md counts
# <count> lines left out, and it took none of them for a de-duplicated one.
left_out() {
    if ! LC_ALL=C grep -qF -- "    left out  $2 gpu-time line(s)" "${work}/out-$1/unity-gpu.md" 2>/dev/null \
        || LC_ALL=C grep -qF "unity-gpu: " "${work}/$1.out" "${work}/$1.err"; then
        fail "the $1 run does not leave out exactly $2 gpu-time line(s):"
        LC_ALL=C grep -F "left out" "${work}/out-$1/unity-gpu.md" >&2 2>/dev/null
        sed 's/^/    /' "${work}/$1.err" >&2
    fi
}

# Sweep B is a second launch, so it has a pid of its own.
cp "${work}/rest-capture.log" "${work}/twosweeps-capture.log"
sed 's/23903/23904/g' "${work}/rest-capture.log" > "${work}/twosweeps-capture-b.log"
SWEEPS=2 run twosweeps '-renderer canvas -pulse 0'
status=$?
if [ "${status}" -ne 0 ] \
    || ! grep -qF '| B | scene surfaces | canvas | ' "${work}/out-twosweeps/unity-gpu.md"; then
    fail "a run of two sweeps exited ${status} or has no gpu-time row for sweep B."
fi
left_out twosweeps 2

# **The rule's edges.** The marker that counts is the first one of the line's own
# pid, and a line in the marker's own millisecond is kept. So of these, only the
# fixture's early line and the cut one are left out: not the line of pid 902,
# which has no marker, nor the one at the marker's epoch, nor the swept lines
# that a second marker follows. Another entry's marker, logged before both, does
# not count.
gpu_at() {
    printf '         %s %s 23922 I Unity   : [showcase] gpu time — edge at 1080x2340 over 240 frames — gpu mean 2.00 p50 2.00 p95 2.00 max 2.00 ms, unread 0\n' "$@"
}
marker_at() {
    printf '         %s 24201 24201 I dashscene-window: entry 1 start pid=%s\n' "$@"
}
{
    gpu_at 1705482050.000 902
    marker_at 1705482052.000 900
    printf '         1705482052.200 24201 24201 I dashscene-window: entry 10 start pid=23903\n'
    printf '         1705482052.500 23903 23922 I Unity   : [showcase] gpu time — early and cut\n'
    cat "${work}/baseline.log"
    readback "every 0.5 s" canvas
    gpu_at 1705482056.700 23903
    marker_at 1705482080.000 23903
    marker_at 1705482081.000 901
} > "${work}/bounds-capture.log"
run bounds '-renderer canvas -pulse 0.5'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "the run over the marker rule's edges exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/bounds.err" >&2
fi
left_out bounds 2

# A line cut before its extent reports none, and must not read as a second one.
{
    cat "${work}/rest-capture.log"
    printf '         1705482072.000 23903 23922 I Unity   : [showcase] gpu time — scene surf\n'
} > "${work}/cutextent-capture.log"
run cutextent '-renderer canvas -pulse 0'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "a gpu-time line cut before its extent exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/cutextent.err" >&2
fi

{ cat "${work}/norung.log"; readback "every 0.5 s" canvas; } > "${work}/nogpu-capture.log"
refused nogpu '-renderer canvas -pulse 0.5' "no unity-gpu sample"

# Under `-renderer`, at rest, a run that ends without a GPU table still leaves
# this run's CPU table and no earlier copy of either.
plant() {
    mkdir -p "${work}/out-$1"
    for table in unity-frames unity-threads unity-cpu unity-gpu; do
        echo stale > "${work}/out-$1/${table}.md"
    done
}
cp "${work}/restoff-capture.log" "${work}/restnogpu-capture.log"
plant restnogpu
refused restnogpu '-renderer canvas -pulse 0' "no unity-gpu sample"
if ! grep -q '^| A | 1 | .* | [0-9][0-9.]* | [0-9]* |$' "${work}/out-restnogpu/unity-cpu.md"; then
    fail "the restnogpu run did not leave its own unity-cpu.md."
elif [ -e "${work}/out-restnogpu/unity-gpu.md" ]; then
    fail "the restnogpu run left a unity-gpu.md."
fi

# Every window unread: the rows exist and none holds a reading.
grep -vF 'gpu time — scene surfaces' "${work}/rest-capture.log" > "${work}/deadgpu-capture.log"
refused deadgpu '-renderer canvas -pulse 0' "none has a frame with a gpuFrameTime reading above zero"

# `-renderer` with no name after it is the painter, and still publishes the line.
{ cat "${work}/baseline.log"; painter_drew; } > "${work}/bare-capture.log"
run bare '-renderer'
status=$?
if [ "${status}" -ne 0 ] || ! grep -q '^| A | scene surfaces | ' "${work}/out-bare/unity-gpu.md"; then
    fail "a bare -renderer exited ${status} or wrote no unity-gpu.md. Its stderr:"
    sed 's/^/    /' "${work}/bare.err" >&2
fi

# The ring can cut a UTF-8 sequence in half, in any line. Here one is cut in
# another process's line, in the graphics line the provenance quotes, and in a
# frame-cost and a gpu-time line, which must each be reported as unreadable. The
# census the stub returns holds one too.
{
    printf '         1705482047.000 23903 23922 I Unity   : [showcase] graphics: Vulkan, Adreno (TM) 620, cut \342\200\n'
    cat "${work}/baseline.log"
    readback "every 0.5 s" canvas
    printf '         1705482071.000 900 900 I other   : cut \342\200\n'
    for kind in frame\ cost gpu\ time; do
        printf '         1705482072.000 23903 23922 I Unity   : [showcase] %s — scene cutbyte at 1080x2340 over 240 frames \342\200\n' "${kind}"
    done
} > "${work}/badbyte-capture.log"
PATH="${work}/strict:${PATH}" LC_ALL=en_US.UTF-8 run badbyte '-renderer canvas -pulse 0.5'
status=$?
if [ "${status}" -ne 0 ]; then
    fail "a capture holding cut UTF-8 sequences exited ${status}, not 0. Its stderr:"
    sed 's/^/    /' "${work}/badbyte.err" >&2
fi
for table in unity-frames unity-gpu; do
    if ! LC_ALL=C grep -q '^- `.*scene cutbyte at ' "${work}/out-badbyte/${table}.md" \
        || ! LC_ALL=C grep -qxF -- "    extents   1080x2340 (as reported)" "${work}/out-badbyte/${table}.md" \
        || ! LC_ALL=C grep -q '^    graphics  Vulkan, Adreno (TM) 620, cut ' "${work}/out-badbyte/${table}.md"; then
        fail "the badbyte run's ${table}.md lacks the cut line under Unreadable, the"
        fail "  one extent, or the graphics line."
    fi
done
left_out badbyte 1

# Without a gpu-time line, the frame-cost lines are the only ones with an extent,
# so an extent read that the cut line stops leaves none. The cut graphics line is
# the only one left too, so the API is read from it or from nothing.
LC_ALL=C grep -vF '[showcase] gpu time' "${work}/badbyte-capture.log" \
    | LC_ALL=C grep -v 'graphics: Vulkan, Adreno (TM) 620, Vulkan 1.1.0 ' > "${work}/badextent-capture.log"
painter_drew >> "${work}/badextent-capture.log"
PATH="${work}/strict:${PATH}" LC_ALL=en_US.UTF-8 run badextent
status=$?
if [ "${status}" -ne 0 ] \
    || ! LC_ALL=C grep -qxF -- "    extents   1080x2340 (as reported)" "${work}/out-badextent/unity-frames.md"; then
    fail "a cut frame-cost line exited ${status}, or left the run without its extent:"
    sed 's/^/    /' "${work}/badextent.err" >&2
fi

# The extent of a cut line is still read, so one at another extent is a drift.
LC_ALL=C sed '/scene cutbyte/s/1080x2340/2340x1080/' "${work}/badextent-capture.log" \
    > "${work}/baddrift-capture.log"
PATH="${work}/strict:${PATH}" LC_ALL=en_US.UTF-8 refused baddrift '' "drifted across extents"

{
    cat "${work}/capture.log"
    printf '         1705482048.100 23903 23922 E Unity   : [dashscene] a refusal cut \342\200\n'
} > "${work}/badfailed-capture.log"
PATH="${work}/strict:${PATH}" LC_ALL=en_US.UTF-8 STUB_NO_CENSUS=1 CENSUS_WAIT=1 \
    refused badfailed '-renderer canvas' "  [dashscene] a refusal cut"

# After the marker, every gpu-time line is held to one extent, not the last one.
sed '/gpu mean 7.53/s/ at 1080x2340 over / at 2340x1080 over /' "${work}/rest-capture.log" \
    > "${work}/restmid-capture.log"
refused restmid '-renderer canvas -pulse 0' "drifted across extents"
cp "${work}/rest-capture.log" "${work}/restgpu-capture.log"
sed 's/ at 1080x2340 over / at 2340x1080 over /' "${work}/rest-capture.log" \
    > "${work}/restgpu-capture-b.log"
SWEEPS=2 refused restgpu '-renderer canvas -pulse 0' "did not agree on an extent"

# **Rest exempts a run from having samples, and from nothing else.**
{ no_samples; readback "every 0.5 s" canvas; } > "${work}/nolines-capture.log"
refused nolines '-renderer canvas -pulse 0.5' "reported no frame cost at all"
{
    cat "${work}/norung.log"
    sed 's/ at 1080x2340 over / at 2340x1080 over /' "${work}/norung.log" | grep -F '[showcase] frame cost'
    readback off canvas
} > "${work}/resttwo-capture.log"
refused resttwo '-renderer canvas -pulse 0' "drifted across extents"
{ cat "${work}/norung.log"; readback off canvas; } > "${work}/restsweeps-capture.log"
sed 's/ at 1080x2340 over / at 2340x1080 over /' "${work}/restsweeps-capture.log" \
    > "${work}/restsweeps-capture-b.log"
SWEEPS=2 refused restsweeps '-renderer canvas -pulse 0' "did not agree on an extent"

# **The readback is checked, not assumed.** Absent, it is a player that never
# read the arguments; naming another value, it is one that read them wrongly.
cp "${work}/capture.log" "${work}/unread-capture.log"
{ cat "${work}/capture.log"; readback "every 0.5 s" painter; } > "${work}/wrongrenderer-capture.log"
{ cat "${work}/norung.log"; readback "every 2.5 s" canvas; } > "${work}/wrongpulse-capture.log"
{ cat "${work}/norung.log"; readback "every 0.6 s" canvas; } > "${work}/nearpulse-capture.log"
{ cat "${work}/norung.log"; readback off canvas; } > "${work}/periodasoff-capture.log"
for case in unread wrongrenderer wrongpulse nearpulse periodasoff; do
    refused "${case}" '-renderer canvas -pulse 0.5' "readback"
done
{ no_samples; readback "every 0.5 s" canvas; } > "${work}/restasperiod-capture.log"
refused restasperiod '-renderer canvas -pulse 0' "readback"
cp "${work}/capture.log" "${work}/pulsealone-capture.log"
refused pulsealone '-pulse 0.5' "readback"

run quote "-renderer 'canvas"
status=$?
if [ "${status}" -ne 1 ] || [ -e "${work}/quote.starts" ]; then
    fail "a single quote in DS_UNITY_ARGS exited ${status} and launched the player."
fi

{
    cat "${work}/capture.log"
    printf '         1705482048.100 23903 23922 E Unity   : [dashscene] -pulse takes a period in seconds\n'
} > "${work}/failed-capture.log"
# A short census wait, so a script that ignored the error line would spin
# through several reads rather than stopping at the first.
STUB_NO_CENSUS=1 CENSUS_WAIT=3 run failed '-renderer canvas -pulse x'
status=$?
if [ "${status}" -ne 1 ] || ! grep -qF -- "[dashscene] -pulse takes a period" "${work}/failed.err" \
    || grep -qF "is it installed" "${work}/failed.err"; then
    fail "a player that refused its arguments exited ${status} without quoting"
    fail "  its error line. Its stderr:"
    sed 's/^/    /' "${work}/failed.err" >&2
elif [ "$(wc -l < "${work}/failed.reads")" -ne 1 ]; then
    fail "the census wait read the log $(wc -l < "${work}/failed.reads") time(s) after an"
    fail "  error line, not once."
fi

# **Only an error ends the wait.** A `W` line carrying the same prefix is the
# player warning and carrying on, so it neither stops the wait nor is quoted.
{
    cat "${work}/capture.log"
    printf '         1705482048.100 23903 23922 W Unity   : [dashscene] a warning\n'
} > "${work}/missing-capture.log"
plant missing
STUB_NO_CENSUS=1 CENSUS_WAIT=1 refused missing '' "is it installed?"
if ls "${work}/out-missing/"*.md >/dev/null 2>&1; then
    fail "the missing run left an earlier run's tables."
fi
if grep -qF -- "a warning" "${work}/missing.err"; then
    fail "the missing run quoted a warning line as the player's error."
fi

if [ "${failures}" -ne 0 ]; then
    echo "unity-frame-cost-test: ${failures} check(s) failed" >&2
    exit 1
fi
echo "unity-frame-cost-test: the script accepts a table with a cpu ms figure and refuses one without, checks the player's readback of its arguments, and holds a run at rest to unity-cpu.md and unity-gpu.md"
