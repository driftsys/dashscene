#!/usr/bin/env bash
# Sweep the Unity showcase player's frame cost on a device, several times, and
# keep every line it reported.
#
# Issue #1347. **Several sweeps, lettered, with their raw capture kept.** The
# Adreno 620 section of `docs/design/android-toolchain.md` is the precedent —
# three independent sweeps agreeing to within 0.016 ms — and PR #1299 is on hold
# for the opposite: a single hand-transcribed sweep with no raw artifact. This
# script takes the sweeps; nothing is transcribed by hand.
#
# **It does not reshape the player's lines into the table.** `frame-table.py` is
# the one parser for every instrument line that reaches a published table, and
# this script hands it the captures — so the anchored patterns, the (kind, pid, epoch)
# de-duplication, the CPU join and the unreadable report are one implementation
# rather than a `sed` beside them. The eight-group `sed` that used to build the
# table here is the shape this repository records as failing open: a pattern that
# stops matching writes the line through unchanged and the document still looks
# like a table.
#
# **It still reads one field with its own `sed`**, and says so rather than
# claiming otherwise: the extent (see `reported_extents`), to refuse a run
# whose sweeps drifted across two geometries. That guard has to fire before a
# table is written at all, so it cannot be a column of one.
#
# **Four tables, from one set of captures**: `unity-frames.md` for the
# frame-cost line, `unity-threads.md` for the thread-time line, which reports
# what the first excludes by construction (story #1443, D3 of
# `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`),
# and `unity-cpu.md` for process CPU per presented frame — the sampler's CPU
# divided by the **compositor's** frame count for the player's layer over the
# same window (issue #1457). D1 of that record has named another divisor since
# 2026-12-27, which this script does not compute yet (issue #1519). That window
# covers the entry's dwell, and is longer than it by about three `adb shell`
# round trips (see the `-clear` below): `dumpsys SurfaceFlinger --timestats` is
# cleared and dumped once per entry rather than once per sweep, because a
# sweep-wide window would give one figure per sweep and not per row. Held at
# rest (`-pulse 0`), the player closes no frame-cost or thread-cost line, so
# neither of the first two tables is written. The fourth, `unity-gpu.md`, is the
# GPU-time line (story #1451), which only a player launched under `-renderer`
# publishes, at rest and not, unless `-no-gpu-time` is given. The floor,
# `-renderer none`, draws no frame, so a run of it is taken with `-pulse 0`.
#
# **It tabulates and does not average.** Each row outside `unity-cpu.md` is one
# reported sample, exactly as the player emitted it, over 240 drawn frames — or,
# in `unity-gpu.md`, over 240 frames drawn or not. The summary reports the range
# across sweeps rather than a mean of means. A mean over samples taken at
# different extents or across a scene change would describe neither.
#
# **The extent is in every line the player writes**, so it is in every row here:
# issue #1236's rule, and the reason the sweep sets the display up rather than
# taking whatever the device was left in. `DS_DISPLAY` chooses how: `wm-size`,
# the default, overrides the display size and, for a player launched without
# `-renderer`, asks for the orientation; `rotate` turns the display at its
# physical size, which is how the GPU comparison of D1 is taken.
#
# Needs an attached device with the player installed —
# `just unity-demo-android <version> install` puts it there.
#
#     ADB=$(just _android-adb) ./measure/android/unity-frame-cost.sh [app-id] [out-dir]

set -euo pipefail

DS_TOOL="unity-frame-cost"
# shellcheck source=measure/android/lib.sh
. "$(dirname "$0")/lib.sh"

adb=$(ds_adb)
app="${1:-com.driftsys.dashscene.showcase}"
out="${2:-target/android-measure/unity-frame-cost}"

# How many independent sweeps, and how long each entry is left drawing.
#
# **Fourteen seconds was ONE sample of 240 frames on the device this was measured
# on**, not the three a 60 Hz reading would predict: the Pixel 5 run reported one
# frame-cost line per dwell for every scene, and two for one document entry, so
# the loop is paced well under the display rate. Every published row is therefore
# a first sample and carries pipeline warm-up; raising this until a second lands
# per entry is what would separate the two, and
# `docs/design/android-toolchain.md` says so rather than quoting a warm-up caveat
# it cannot act on.
#
# **Twenty, because the thread-time line needs 300 drawn frames and not 240**:
# 60 warm-up frames discarded at every entry change plus a 240-frame window
# (`ThreadCostAccumulator`). At the rate measured above — 240 drawn frames in
# about 14 s — 300 needs about 17.5 s, so a 14 s dwell would publish a
# frame-cost table beside an empty thread-time one. The guard below refuses a
# run that closes no thread window rather than publishing the pair with one
# half missing; a run held at rest publishes neither half (see `at_rest`).
sweeps="${DS_SWEEPS:-3}"
dwell="${DS_DWELL:-20}"

# The display size this run ASKS for. It is not the extent either host ends up
# at — the lean painter's archived run reports 1080x1984 and the Unity sweeps
# 1080x2340, and `docs/design/android-toolchain.md` states that difference
# rather than papering over it. `wm size` overrides the logical display rather
# than asking the window manager to rotate, which is the lever
# `frame-capture.sh` records as the one that survives a force-stop; what the
# player actually drew at is read back per sweep below and refused if it
# drifted.
size="${DS_WM_SIZE:-2340x1080}"

# How the display reaches landscape. `rotate` sends no `wm size` override, so
# `DS_WM_SIZE` is not read, and asks for `user_rotation 1` before every launch.
# It refuses a sweep whose reported extent is not landscape, and one that reports
# no extent, such as a run at rest with `-no-gpu-time`. `wm-size` refuses
# neither: both setups refuse a sweep that reports two extents.
#
# **The two are not one series, at one reported extent.** On a Pixel 5 on
# 2026-12-23 the painter's `gpu mean` at rest read 11.07-11.08 ms on `surfaces`
# and 7.49-7.50 ms on `typography` rotated, against 13.77-13.78 ms and
# 12.78-13.20 ms under the override, in two interleaved rounds of one APK that
# logged 2340x1080 in both. The cause is not established. The default stays the
# override, so that a table taken before this choice existed can be taken again.
display="${DS_DISPLAY:-wm-size}"
case "${display}" in
    wm-size | rotate) ;;
    *)
        ds_warn "DS_DISPLAY must be wm-size or rotate, not '${display}'"
        exit 1
        ;;
esac

# The player's own arguments, e.g. `-renderer canvas -pulse 0`: which renderer
# draws and whether the scripted pulse runs (D1 of
# `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
# reads each scene at rest and during a transition, on the painter, the Canvas
# and the floor). Empty launches the player with none, as before.
#
# **Sent as ONE extra wrapped in its own single quotes.** `adb shell` joins its
# argv with spaces and the device's shell splits the line again, so an
# unquoted `-e unity -renderer canvas` hands `am` a bare `canvas` as a package
# filter, and the player sees `-renderer` alone and draws the painter.
#
# **The player's own readback is what says a value arrived**, so a sweep is
# refused unless it carries it: `[showcase] renderer: <X>` for `-renderer X`
# and `[showcase] pulse: off` or `every <s> s` for `-pulse <s>`, both written
# at launch by `DashsceneCanvasBaseline.Awake`. That component reads `-pulse`
# only under `-renderer`, so `-pulse` alone has no readback and is refused.
unity_args="${DS_UNITY_ARGS:-}"
case "${unity_args}" in
    *"'"*)
        ds_warn "DS_UNITY_ARGS may not contain a single quote: ${unity_args}"
        exit 1
        ;;
esac
# `DashsceneCanvasBaseline.Requested` asks for the flag alone, so a `-renderer`
# with no name still runs that component, which publishes the GPU-time line.
gpu_time_due=0
want_renderer=""
want_pulse=""
gpu_time_off=0
read -r -a words <<<"${unity_args}"
for at in "${!words[@]}"; do
    case "${words[at]}" in
        -renderer) want_renderer="${words[at + 1]:-}"; gpu_time_due=1 ;;
        -pulse) want_pulse="${words[at + 1]:-}" ;;
        -no-gpu-time) gpu_time_off=1 ;;
    esac
done
if [ "${gpu_time_off}" -eq 1 ]; then gpu_time_due=0; fi

# **Held at rest: `-pulse 0`.** The player then draws a scene once and skips
# every settled frame after it, so the frame-cost line (240 drawn frames) and
# the thread-cost line (300) never close, and neither table can be written.
# `unity-cpu.md` still can: process CPU per presented frame reads the
# sampler and the compositor's own count, neither of which needs a drawn
# frame. The GPU-time line counts every frame, drawn or not, so `unity-gpu.md`
# is written too, unless `-no-gpu-time` is given. The at-rest main-thread term
# is not reported by this script.
at_rest=0
if [ -n "${want_pulse}" ] \
    && awk -v v="${want_pulse}" 'BEGIN { exit !(v ~ /^[0-9.eE+-]+$/ && v + 0 == 0) }'; then
    at_rest=1
fi

# check_readback <log> <letter>: exit 1 unless the player's readback in <log>
# names what DS_UNITY_ARGS asked for. A period is compared as a number, since
# the player prints it round-trip formatted rather than as it was typed.
check_readback() {
    local got
    if [ -n "${want_renderer}" ]; then
        got="$(LC_ALL=C sed -n 's/.*\[showcase\] renderer: \([a-z]*\).*/\1/p' "$1" | sort -u | tr '\n' ' ')"
        if [ "${got}" != "${want_renderer} " ]; then
            ds_warn "sweep $2: asked for -renderer ${want_renderer}, and the player's"
            ds_warn "readback says '${got}'; see $1"
            exit 1
        fi
    fi
    if [ -n "${want_pulse}" ]; then
        got="$(LC_ALL=C sed -n 's/.*\[showcase\] pulse: \(.*[^[:space:]]\)[[:space:]]*$/\1/p' "$1" | sort -u)"
        if ! LC_ALL=C awk -v want="${want_pulse}" -v got="${got}" 'BEGIN {
            if (want !~ /^[0-9.eE+-]+$/) exit 1
            if (got == "off") exit !(want + 0 == 0)
            if (got !~ /^every [0-9.eE+-]+ s$/) exit 1
            split(got, part, " "); d = part[2] - want; if (d < 0) d = -d
            exit !(d <= 1e-6 * want)
        }'; then
            ds_warn "sweep $2: asked for -pulse ${want_pulse}, and the player's"
            ds_warn "readback says '${got}'; see $1"
            exit 1
        fi
    fi
}

# gpu_time_lines swept|early <log>: the log's gpu-time lines that belong to the
# sweep, or those that do not: the ones logged before the first `entry 1 start`
# marker of their own pid, whose window closed before the sweep began to measure
# entry 1. `frame-table.py` applies the same rule to the rows.
#
# `LC_ALL=C` here, and on each `sed`, `cut`, `awk` and `grep` that reads captured
# text or a table built from it: the ring can cut a UTF-8 sequence in half. In a
# UTF-8 locale the first three exit non-zero on it on macOS, and GNU `grep`
# leaves the line out of its output and reports a binary file.
gpu_time_lines() {
    LC_ALL=C awk -v want="$1" '
        { sub(/\r$/, "") }
        / dashscene-window: entry 1 start pid=/ {
            pid = $NF; sub(/^pid=/, "", pid)
            if (!(pid in start)) start[pid] = $1
        }
        index($0, "[showcase] gpu time — ") { n++; line[n] = $0; at[n] = $1; by[n] = $2 }
        END {
            for (i = 1; i <= n; i++) {
                early = 0
                if (by[i] in start) early = (at[i] + 0 < start[by[i]] + 0)
                if (early == (want == "early")) print line[i]
            }
        }' "$2"
}

# reported_extents <log>...: every extent the frame-cost lines and the sweep's
# gpu-time lines report, one per line.
reported_extents() {
    local file
    for file in "$@"; do
        (LC_ALL=C grep -F "[showcase] frame cost" "${file}" || true) \
            | LC_ALL=C sed -E 's/^.* at ([0-9]+x[0-9]+) over .*$/\1/'
        gpu_time_lines swept "${file}" \
            | LC_ALL=C sed -nE 's/^.* at ([0-9]+x[0-9]+) over .*$/\1/p'
    done | sort -u
}

if ! ds_has_device "${adb}"; then
    ds_warn_no_device
    exit 1
fi

mkdir -p "${out}"
# **A previous run's sweeps are removed, not left to be globbed.** Every read
# below — the rows, the extents, the graphics line, the rung, and the
# `rows == captured` guard — globs `sweep-*.log`, so a `DS_SWEEPS=5` run
# followed by a `DS_SWEEPS=3` one would publish sweeps D and E from another
# device, commit and extent under this run's header. The guard could not see it
# either: both of its counts come from the same stale files. The per-entry
# compositor dumps are the same hazard one level down: a run with fewer
# entries than the last one would otherwise leave a later entry's dump on
# disk for `unity-cpu.md`'s own glob to pick up.
#
# The tables go too, so a run that fails, or that writes fewer of them, leaves
# none of an earlier run's beside its own captures.
rm -f "${out}"/sweep-*.log "${out}"/*-entry-*-sf-timestats.txt
rm -f "${out}"/unity-{frames,threads,cpu,gpu}.md
device="$("${adb}" shell getprop ro.product.model | tr -d '\r')"
stamp="$("${adb}" shell date -u +%Y%m%dT%H%M%SZ | tr -d '\r')"
commit="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"

activity="$("${adb}" shell cmd package resolve-activity --brief "${app}" \
    | tr -d '\r' | tail -1)"
if [ -z "${activity}" ] || [ "${activity}" = "No activity found" ]; then
    ds_warn "no launchable activity for ${app}. Install it first:"
    ds_warn "  just unity-demo-android 6000.3.23f1 install"
    exit 1
fi

restore() {
    "${adb}" shell am force-stop "${app}" >/dev/null 2>&1 || true
    "${adb}" shell wm size reset >/dev/null 2>&1 || true
    "${adb}" shell settings put system user_rotation 0 >/dev/null 2>&1 || true
    "${adb}" shell settings put system accelerometer_rotation 1 >/dev/null 2>&1 || true
    # A sweep enables compositor timestats collection per entry; an early
    # exit (a failed guard, `set -e`) between that `-enable` and the loop's
    # own `-disable` would otherwise leave collection on for the rest of the
    # device's session. Idempotent to call when already disabled.
    "${adb}" shell dumpsys SurfaceFlinger --timestats -disable >/dev/null 2>&1 || true
}
trap restore EXIT

ds_note "device ${device}, commit ${commit}, ${sweeps} sweep(s) of ${dwell}s per entry, player arguments '${unity_args}'"
if [ "${display}" = rotate ]; then
    "${adb}" shell wm size reset >/dev/null 2>&1 || true
else
    "${adb}" shell wm size "${size}" >/dev/null 2>&1 || true
    "${adb}" shell settings put system accelerometer_rotation 0 >/dev/null 2>&1 || true
fi

for index in $(seq 1 "${sweeps}"); do
    letter="$(printf '%b' "\\$(printf '%03o' $((64 + index)))")"
    log="${out}/sweep-${letter}.log"
    ds_note "sweep ${letter}"

    "${adb}" shell am force-stop "${app}" >/dev/null 2>&1 || true
    # Before every launch, because leaving the player for the portrait-locked
    # launcher resets `user_rotation` to 0. **The reset comes after the stop has
    # returned**: on a Pixel 5 it overwrote a value set at once within half a
    # second, and a value set on the idle launcher held, so this waits first. The
    # landscape check below refuses a sweep that the wait was too short for.
    if [ "${display}" = rotate ]; then
        sleep 2
        "${adb}" shell settings put system accelerometer_rotation 0 >/dev/null 2>&1 || true
        "${adb}" shell settings put system user_rotation 1 >/dev/null 2>&1 || true
    fi
    ds_logcat_clear "${adb}"
    if [ -n "${unity_args}" ]; then
        "${adb}" shell am start -n "${activity}" -e unity "'${unity_args}'" \
            >/dev/null 2>&1 || true
    else
        "${adb}" shell am start -n "${activity}" >/dev/null 2>&1 || true
    fi
    # **What turns the player differs by setup.** `rotate` set `user_rotation 1`
    # above, before the launch, and on a Pixel 5 on 2026-12-23 the player then drew
    # at 2340x1080 in both sweeps of three runs. `wm-size` never sets
    # `user_rotation` to 1: it overrode the display size before the first sweep,
    # and sends the player one key here, after the launch.
    sleep 4
    # **Under `wm-size` the key asks the player to rotate itself, every sweep,
    # unless it was launched under `-renderer`.** Two earlier levers did not
    # work and one of them looked as though it had: `settings put system
    # user_rotation` left sweep A at 2340x1080 and sweeps B and C at 1080x2340,
    # with nothing but the extent column saying so — issue #1236's defect,
    # reproduced by the apparatus built to catch it — and `wm user-rotation
    # lock` moved nothing at all, because a Unity build allowing all four
    # orientations follows the sensor. `DashsceneShowcase` binds the up arrow to
    # `Screen.orientation`, and the first press requests `LandscapeLeft`. In
    # the three sweeps of
    # `docs/archive/2026-08-29-v021-unity-device-measurements/unity-frame-cost/`
    # the player started at 2340x1080, logged that request, and then drew at
    # 1080x2340.
    #
    # Under `-renderer` the key does nothing: `DashsceneCanvasBaseline` destroys
    # the `DashsceneShowcase`, which is the only component that handles it, so
    # a `wm-size` sweep does not turn that player.
    #
    # Not sent under `rotate`, which turned the display already, for a player
    # launched under `-renderer` too.
    if [ "${display}" != rotate ]; then
        "${adb}" shell input keyevent 19 >/dev/null 2>&1 || true
    fi

    # **A `[dashscene]` error ends the wait.** The player reports a refused
    # argument, or any other failure in `Awake`, that way and then writes no
    # census at all, so waiting the whole minute would only delay the report.
    # `DS_CENSUS_WAIT` shortens the minute for `unity-frame-cost-test.sh`.
    census_wait="${DS_CENSUS_WAIT:-60}"
    error_line=' E [^ ]+ *: \[dashscene\]'
    total=0
    started=${SECONDS}
    while [ "$((SECONDS - started))" -lt "${census_wait}" ]; do
        current="$("${adb}" logcat -d 2>/dev/null || true)"
        total="$(LC_ALL=C sed -n 's/.*\[showcase\] entries: \([0-9]*\).*/\1/p' <<<"${current}" | tail -1)"
        [ -n "${total}" ] && break
        LC_ALL=C grep -qE "${error_line}" <<<"${current}" && break
        sleep 2
    done
    if [ -z "${total}" ]; then
        "${adb}" logcat -v epoch -d > "${log}" 2>/dev/null || true
        if LC_ALL=C grep -qE "${error_line}" "${log}"; then
            ds_warn "sweep ${letter}: the player wrote no census line, and reported:"
            LC_ALL=C grep -E "${error_line}" "${log}" | LC_ALL=C sed 's/^.*\[dashscene\]/  [dashscene]/' >&2
        else
            ds_warn "sweep ${letter}: the player wrote no census line; is it installed?"
        fi
        exit 1
    fi

    # **93 is PAGE_DOWN, and it walks the entries.** This sent 22
    # (DPAD_RIGHT) until 2026-08-29, when the two hosts' vocabularies were
    # reconciled: `demo/src/input.rs` binds the left and right keys to the two
    # ends of the scene's own signal range and the Unity sample bound them to
    # the previous and next entry, so one key meant two things. The desktop
    # binding won, and navigation moved to the page keys — see
    # `docs/decisions/the-showcase-hosts-share-one-surface.md`. Sending 22 here
    # now drives the signal to the top of its range and never leaves the first
    # entry, which would report one scene measured three times.
    # **The CPU sampler, started here and not at the launch**, because its
    # duration is derived from the entry count the census above reports. It
    # writes one `/proc/<pid>/stat` line per interval through the device's own
    # `log`, so its readings land in the same ring, with the same clock and the
    # same ordering, as the frame lines `frame-table.py` joins them to —
    # `lib.sh` carries the argument for that shape.
    #
    # **`frame-capture.sh` starts it for the lean host and nothing started it
    # for this one** until story #1443, which is why every Unity table published
    # before then has an empty CPU column. D1 and D3 of
    # `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
    # name this script as the one that wires it.
    pid="$(ds_pid "${adb}" "${app}")"
    if [ -z "${pid}" ]; then
        ds_warn "sweep ${letter}: the player wrote a census line and has no pid;"
        ds_warn "the process went between the two reads."
        exit 1
    fi
    # **Six seconds of slack per entry, not just a flat six.** Issue #1457
    # added several `adb shell` round trips to every entry's loop body — the
    # window markers, the compositor dump and clear — where the loop used to
    # spend only `dwell` seconds plus one `keyevent`. Measured on the Pixel 5:
    # entry C5 alone ran 23.1 s against a nominal 20.1 s dwell (recorded under
    # "CPU per presented frame" in `docs/design/android-toolchain.md`), and
    # that 3 s overrun left entry C6 with no sampler reading inside its window
    # at all, once the flat `+6` this script used before that story ran out.
    # A per-entry allowance survives one slow entry instead of only a slow
    # tail.
    ds_cpu_sampler_start "${adb}" "${pid}" \
        "$(( (total * (dwell + 6)) + 6 ))" "${DS_CPU_INTERVAL:-0.5}"

    # **One compositor window per entry, not one per sweep** (issue #1457): D1
    # of
    # `docs/decisions/the-unity-painter-is-measured-against-a-faithful-canvas.md`
    # wants the compositor's counts over the SAME window the sampler read
    # across, and a window over the whole sweep would give one figure per
    # sweep rather than per row. `-enable` is sent once, before the first
    # entry's window opens; `-clear` bounds every window, per entry, the way
    # `gpu-capture.sh` already relies on it to (`-enable` alone resets nothing
    # already enabled). A `dashscene-window` line brackets each window the same
    # way the CPU sampler's own readings are bracketed — through the device's
    # `log`, so it carries the epoch `-v epoch` stamps rather than a device
    # `date`, which is whole seconds — and states this sweep's own pid, so a
    # window is never mistaken for an earlier sweep's the way inferring it
    # from file order could be (`frame-table.py`'s `WINDOW` comment).
    "${adb}" shell dumpsys SurfaceFlinger --timestats -enable >/dev/null 2>&1 || true
    "${adb}" shell dumpsys SurfaceFlinger --timestats -clear >/dev/null 2>&1 || true
    "${adb}" shell log -t dashscene-window "entry 1 start pid=${pid}" >/dev/null 2>&1 || true

    for entry in $(seq 1 "${total}"); do
        sleep "${dwell}"
        "${adb}" shell log -t dashscene-window "entry ${entry} end pid=${pid}" \
            >/dev/null 2>&1 || true
        "${adb}" shell dumpsys SurfaceFlinger --timestats -dump --maxlayers 8 \
            > "${out}/${letter}-entry-${entry}-sf-timestats.txt" 2>/dev/null || true
        # **Cleared, then switched immediately** — the next entry's window
        # starts empty and the scene change follows as few `adb shell` round
        # trips later as this apparatus can manage. Sending `keyevent 93`
        # before the next start marker, rather than after it, keeps the gap
        # between the `-clear` and the scene change to one round trip: frames
        # presented in that gap still show the OLD entry and are counted into
        # the NEW entry's window. The compositor window (`-clear` to `-dump`)
        # is still longer than the marker window by about three round trips:
        # `keyevent 93` and the start marker's `log` after the `-clear`, and
        # the `-dump` after the end marker's `log`. Not measured here.
        "${adb}" shell dumpsys SurfaceFlinger --timestats -clear >/dev/null 2>&1 || true
        "${adb}" shell input keyevent 93 >/dev/null 2>&1 || true
        if [ "${entry}" -lt "${total}" ]; then
            "${adb}" shell log -t dashscene-window "entry $((entry + 1)) start pid=${pid}" \
                >/dev/null 2>&1 || true
        fi
    done
    "${adb}" shell dumpsys SurfaceFlinger --timestats -disable >/dev/null 2>&1 || true
    sleep 3
    ds_cpu_sampler_stop
    # **`-v epoch`, which is the only format `frame-table.py` reads.** Epoch is
    # required rather than preferred: the CPU attribution joins two line kinds
    # by time, and `-v time` gives no year, so two captures either side of
    # midnight cannot be ordered. The captures taken before story #1443 are in
    # the default `threadtime` format and are not re-readable by that parser;
    # they are what `record-check.py` reads directly.
    "${adb}" logcat -v epoch -d > "${log}" 2>/dev/null || true
    "${adb}" shell am force-stop "${app}" >/dev/null 2>&1 || true
    check_readback "${log}" "${letter}"

    lines="$(LC_ALL=C grep -cF "[showcase] frame cost" "${log}" || true)"
    ds_note "sweep ${letter}: ${lines} sample(s) over ${total} entries"
    if [ "${lines}" -eq 0 ] && [ "${at_rest}" -eq 0 ]; then
        ds_warn "sweep ${letter} reported no frame cost at all; see ${log}"
        ds_warn "-renderer none draws no frame, so the floor is taken at rest, with -pulse 0."
        exit 1
    fi
    # **Every sample of a sweep at one extent, refused rather than noted.** The
    # rotation lever is fragile by construction and has already drifted once —
    # `docs/archive/2026-08-29-v021-unity-device-measurements/unity-frame-cost-default-api/`
    # in this repository is a run where sweep A landed at 2340x1080 and sweeps B
    # and C at 1080x2340, with nothing but the extent column saying so. Printing
    # the extents and continuing is what that run did; this refuses. A sweep
    # that is not held at rest has a sample by now, so it has an extent.
    extents="$(reported_extents "${log}" | tr '\n' ' ')"
    ds_note "sweep ${letter}: extent(s) ${extents}"
    if [ "$(wc -w <<<"${extents}")" -gt 1 ]; then
        ds_warn "sweep ${letter} drifted across extents: ${extents}"
        ds_warn "rows taken at two geometries are not one series (issue #1236)."
        exit 1
    fi
    # **`rotate` publishes only what it can show was drawn in landscape.** A
    # run at rest with `-no-gpu-time` logs none of the lines the extent is read
    # from, and a sweep that never turned reports one extent throughout, so the
    # check above accepts both.
    if [ "${display}" = rotate ] && [ -z "${extents}" ]; then
        ds_warn "sweep ${letter} reported no extent, so its orientation could not be verified."
        ds_warn "Drop -no-gpu-time, or use the default DS_DISPLAY=wm-size."
        exit 1
    fi
    if [ "${display}" = rotate ] \
        && [ "${extents%%x*}" -le "$(tr -d ' ' <<<"${extents##*x}")" ]; then
        ds_warn "sweep ${letter} did not draw in landscape under DS_DISPLAY=rotate: ${extents}"
        exit 1
    fi
done

# **The whole run at one extent and one API**, for the reason each sweep is:
# the sweeps are set beside each other in the record, and two geometries or two
# graphics APIs across them is two runs reported as one. Asked before the tables
# are written, because a table over two geometries is one this script must not
# publish at all.
all_extents="$(reported_extents "${out}"/sweep-*.log | tr '\n' ' ')"
if [ "$(wc -w <<<"${all_extents}")" -gt 1 ]; then
    ds_warn "the sweeps did not agree on an extent: ${all_extents}"
    exit 1
fi
# `|| true` on a `grep` that can match nothing: under `set -e` and `pipefail` the
# script would otherwise exit here with no message, before the refusal below.
all_apis="$( (LC_ALL=C grep -hF "[showcase] graphics:" "${out}"/sweep-*.log || true) \
    | LC_ALL=C sed 's/^.*graphics: //' | LC_ALL=C cut -d, -f1 | sort -u | tr '\n' ' ')"
if [ "$(wc -w <<<"${all_apis}")" -ne 1 ]; then
    ds_warn "the sweeps did not agree on a graphics API: ${all_apis}"
    ds_warn "the painter's rung comes from the API, so these are not one series."
    exit 1
fi

graphics="$(LC_ALL=C grep -hF "[showcase] graphics:" "${out}"/sweep-*.log \
    | head -1 | LC_ALL=C sed 's/^.*graphics: //')"
# Only the painter's `drew` line names a rung, so a Canvas or a floor run has none.
rung="$( (LC_ALL=C grep -hoE 'rung [A-Za-z]+' "${out}"/sweep-*.log || true) \
    | head -1 | LC_ALL=C sed 's/rung //')"
describe="${device}, ${commit}, ${sweeps} sweep(s) of ${dwell}s per entry"

# **What the run was, appended to each table rather than restated in prose.**
# `frame-table.py` writes the table and knows nothing about the device, the
# commit or the graphics API; this is the half only the script that drove the
# sweeps can state. Takes the table's kind and how many gpu-time lines it left
# out.
provenance() {
    echo
    echo "## The run"
    echo
    echo "    device    ${device}"
    echo "    app       ${app}"
    echo "    taken     ${stamp} (the device's own clock)"
    echo "    host      $(date -u +%Y%m%dT%H%M%SZ) (this machine's clock)"
    echo "    commit    ${commit}"
    # **What the player reported, not what it was asked for.** The header said
    # "rotated to landscape" over a table whose every row read 1080x2340 —
    # a claim the run had not verified, which is the class issue #1236 is
    # about one column over.
    if [ "${display}" = rotate ]; then
        echo "    display   asked for user_rotation 1 before each launch, with auto-rotate off, at the"
        echo "              panel's physical size: no wm size override, and no up-arrow key"
    else
        echo "    display   asked for wm size ${size}, and sent one up-arrow key after launch,"
        echo "              which turns the showcase and does nothing under -renderer"
    fi
    echo "    extents   ${all_extents:-none }(as reported)"
    if [ "$1" = "unity-gpu" ]; then
        echo "    left out  $2 gpu-time line(s), logged before their process's entry 1 start"
        echo "              marker: their windows closed before the sweep began to measure entry 1"
    fi
    echo "    graphics  ${graphics}"
    echo "    rung      ${rung:-none reported, since only a painter draw line names one}"
    echo "    sweeps    ${sweeps}, ${dwell} s per entry"
    echo "    player    ${unity_args:-(no arguments)}"
    echo
    echo "The raw captures are \`sweep-<letter>.log\` and the per-entry compositor"
    echo "dumps \`<letter>-entry-<n>-sf-timestats.txt\` beside this file."
    echo "\`frame-table.py\` builds every table above from them, and the footnotes"
    echo "under each table say how its derived columns are computed."
}

clk_tck="$("${adb}" shell getconf CLK_TCK | tr -d '\r')"
here="$(dirname "$0")"

# write_table <kind>: one table of the player's own lines.
#
# **One parser for every table**, handed every sweep at once so its
# de-duplication by (kind, pid, epoch) covers a record that entered two captures.
write_table() {
    local kind="$1" table rows unreadable marker captured early missing file
    table="${out}/${kind}.md"
    early=0
    if [ "${kind}" = "unity-gpu" ]; then
        early="$(for file in "${out}"/sweep-*.log; do
            gpu_time_lines early "${file}"
        done | wc -l | tr -d ' ')"
    fi
    if ! python3 "${here}/frame-table.py" \
        --source unity-showcase \
        --table "${kind}" \
        --describe "${describe}" \
        --clk-tck "${clk_tck}" \
        "${out}"/sweep-*.log > "${table}"; then
        rm -f "${table}"
        ds_warn "frame-table.py reported no ${kind} sample over the captures."
        if [ "${kind}" = "unity-threads" ]; then
            ds_warn "the thread-time line needs 300 drawn frames per entry — 60"
            ds_warn "warm-up and a 240-frame window — where the frame-cost line"
            ds_warn "needs 240. Raise DS_DWELL (currently ${dwell} s) and re-run."
        fi
        exit 1
    fi
    provenance "${kind}" "${early}" >> "${table}"

    # **The table is checked for rows, not assumed to have them.** Every sample
    # the player wrote reaches this file through one parser, and a parser whose
    # anchored pattern no longer matches the player's line reports no sample at
    # all — which the exit above catches — while a pattern that matched fewer
    # would not. Counting both ends is what closes that.
    #
    # The sweep column is the capture's letter, so a data row begins `| A | `.
    rows="$(LC_ALL=C grep -c '^| [A-Z] | ' "${table}" || true)"
    unreadable="$(LC_ALL=C grep -c '^- `' "${table}" || true)"
    # **The em dash is part of the marker, and leaving it off broke the
    # accounting below.** The player writes a launch-time WARNING line —
    # `[showcase] thread cost counters this player cannot record: …` — once per
    # sweep. A marker of `[showcase] thread cost` counts it; `frame-table.py`'s
    # cannot, because that one requires `I` severity and the ` — ` the reported
    # line carries. On this repository's own three-sweep run that put three
    # phantom lines into `missing`, which consumed the whole tolerance below:
    # the operator was told three records had been de-duplicated when none had,
    # and one genuine re-read would have aborted a correct capture.
    marker="[showcase] frame cost — "
    if [ "${kind}" = "unity-threads" ]; then
        marker="[showcase] thread cost — "
    elif [ "${kind}" = "unity-gpu" ]; then
        marker="[showcase] gpu time — "
    fi
    captured="$(cat "${out}"/sweep-*.log | LC_ALL=C grep -cF "${marker}" || true)"
    if [ "${rows}" -eq 0 ]; then
        ds_warn "${kind}.md holds no row, over ${captured} captured sample(s)."
        exit 1
    fi
    # A window with no reading is a row of dashes, and a table of those measured
    # nothing. `frames` is the fifth column.
    if [ "${kind}" = "unity-gpu" ] && ! LC_ALL=C awk -F'|' \
        '/^\| [A-Z] \| / && $6 + 0 > 0 { found = 1 } END { exit !found }' "${table}"; then
        ds_warn "unity-gpu.md holds ${rows} row(s) and none has a frame with a gpuFrameTime reading above zero."
        ds_warn "This player or device reported no GPU time: ${table}"
        exit 1
    fi
    # **Every captured line is a row, a reported unreadable one, one left out
    # by `gpu_time_lines`, or a de-duplicated re-read — and nothing else.** A
    # logcat record can enter two captures, and `frame-table.py` drops the re-read by (kind, pid, epoch), so
    # `rows + unreadable < captured` is ordinary. What is NOT ordinary is a line
    # this script counts and that parser does not see at all: the two count
    # differently on purpose — this one greps an unanchored substring, that one
    # requires the whole logcat prefix and the em dash — so a changed tag or a
    # line the ring cut before its marker is captured here, reaches neither
    # `rows` nor `unreadable`, and would otherwise publish a table silently
    # missing it.
    #
    # **De-duplication is bounded rather than assumed.** Each sweep is one
    # launch and so one pid, and `-T 1`-style overlap re-prints at most the
    # newest record of the previous capture — so at most one per sweep. More
    # than that is the parser and this script disagreeing about what a line is,
    # which is the fail-open shape the `sed` above was removed for.
    missing="$(( captured - early - rows - unreadable ))"
    if [ "${missing}" -lt 0 ] || [ "${missing}" -gt "${sweeps}" ]; then
        ds_warn "${kind}: ${captured} line(s) captured, ${early} left out, ${rows} row(s) and"
        ds_warn "${unreadable} unreadable, leaving ${missing} unaccounted for."
        ds_warn "At most one re-read per sweep (${sweeps}) is de-duplication;"
        ds_warn "beyond that this script and frame-table.py disagree about what"
        ds_warn "a line is, and the table is silently missing rows."
        exit 1
    fi
    if [ "${missing}" -gt 0 ]; then
        ds_note "${kind}: ${missing} line(s) entered two captures and were"
        ds_note "de-duplicated by (kind, pid, epoch)."
    fi
    ds_note "wrote ${table} — ${rows} row(s) from ${captured} captured line(s)"
}

# The first two are not written for a run held at rest, for the reason `at_rest`
# gives.
if [ "${at_rest}" -eq 1 ]; then
    ds_note "held at rest (-pulse 0): no frame-cost or thread-cost table"
else
    write_table unity-frames
    write_table unity-threads
fi

# **A table with its own rows, not a column in unity-frames.md**: a
# frame-cost row cannot be aligned to a compositor window on its own, since the
# window is per entry per sweep and a sample row is per (pid, scene) — issue
# #1457.
timestats_files=("${out}"/*-entry-*-sf-timestats.txt)
if [ -e "${timestats_files[0]}" ]; then
    table="${out}/unity-cpu.md"
    if ! python3 "${here}/frame-table.py" \
        --source unity-showcase \
        --table unity-cpu \
        --describe "${describe}" \
        --clk-tck "${clk_tck}" \
        --package "${app}" \
        "${out}"/sweep-*.log \
        --timestats "${timestats_files[@]}" > "${table}"; then
        ds_warn "frame-table.py reported no unity-cpu row over the timestats dumps."
        exit 1
    fi
    provenance unity-cpu 0 >> "${table}"
    rows="$(LC_ALL=C grep -c '^| [A-Z] | ' "${table}" || true)"
    unreadable="$(LC_ALL=C grep -c '^- `' "${table}" || true)"
    # **Zero rows is a failure regardless of the unreadable count**, the same
    # unconditional rule the loop above applies — every dump naming no layer for
    # the package (the wrong `--package`, or a player that never rendered a
    # frame) is exactly as much "nothing measured" as an empty table with
    # nothing to say why.
    if [ "${rows}" -eq 0 ]; then
        ds_warn "unity-cpu.md holds no row, over ${#timestats_files[@]} dump(s)"
        ds_warn "and ${unreadable} unreadable."
        exit 1
    fi
    # **Every dump is a row or a reported unreadable one — no third outcome.**
    # Unlike the logcat lines above, there is no
    # de-duplication here: each dump file names exactly one (sweep, entry), so
    # `rows + unreadable` must equal the dump count exactly rather than only
    # within a tolerance. A dump this script generated but `frame-table.py`
    # silently skipped — its name failing the parser's own pattern — would
    # otherwise vanish from the table with nothing here to notice.
    missing=$(( ${#timestats_files[@]} - rows - unreadable ))
    if [ "${missing}" -ne 0 ]; then
        ds_warn "unity-cpu: ${#timestats_files[@]} dump(s), ${rows} row(s) and"
        ds_warn "${unreadable} unreadable, leaving ${missing} unaccounted for."
        exit 1
    fi
    # **A table of dashes is not a measurement.** Rows exist whenever the
    # dumps parse, so a run can have rows and no numeric `cpu ms per presented
    # frame` (the eighth column). `cpu_ms_cell` prints `—` whenever one of
    # its inputs is missing: `cpu %`, `window s`, or a positive presented
    # count. `unity-frame-cost-test.sh` drives this
    # check through a stub adb.
    numeric="$(LC_ALL=C grep '^| [A-Z] | ' "${table}" \
        | LC_ALL=C awk -F'|' '$9 ~ /[0-9]/' | wc -l | tr -d ' ')"
    if [ "${numeric}" -eq 0 ]; then
        ds_warn "unity-cpu.md holds ${rows} row(s) and none has a numeric cpu ms per presented frame."
        ds_warn "Each row shows which of cpu %, window s or presented frames is missing: ${table}"
        exit 1
    fi
    ds_note "wrote ${table} — ${rows} row(s) from ${#timestats_files[@]} dump(s)"
fi
# **Last, so its failure leaves `unity-cpu.md` written.** The player reports the
# line under `-renderer`, unless `-no-gpu-time` turns it off, so a run without it
# fails only where it is due.
if [ "${gpu_time_due}" -eq 1 ]; then
    write_table unity-gpu
else
    ds_note "no GPU-time line without -renderer, or with -no-gpu-time: no unity-gpu.md"
fi
if [ -n "${all_extents}" ]; then
    ds_note "one extent (${all_extents}) and one API (${all_apis}) across every sweep"
else
    ds_note "held at rest: no extent reported, and one API (${all_apis}) across every sweep"
fi
