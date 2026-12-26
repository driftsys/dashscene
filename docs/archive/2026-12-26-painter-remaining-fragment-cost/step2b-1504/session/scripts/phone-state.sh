#!/bin/bash
# usage: phone-state.sh <file>; reads the phone's state, changes nothing
A="<android-sdk>/platform-tools/adb -s <device-serial> shell"
{ echo "host $(date)"
for c in "wm size" "wm density" "settings get system user_rotation" "settings get system accelerometer_rotation" "settings get system screen_brightness" "settings get system peak_refresh_rate" "settings get global low_power" "settings get global stay_on_while_plugged_in" "dumpsys window | grep -o 'mDreamingLockscreen=[a-z]*'" "dumpsys window | grep mCurrentFocus" "dumpsys power | grep mWakefulness=" "dumpsys battery | grep -E 'level|temperature|status'" "dumpsys thermalservice | grep -m1 'Thermal Status'" "pidof com.driftsys.dashscene.showcase || echo no process" 'sha256sum $(pm path com.driftsys.dashscene.showcase | sed s/^package://)' "uptime" "getprop ro.build.fingerprint" "cat /sys/devices/system/cpu/cpufreq/policy*/scaling_governor" "logcat -g"; do echo "\$ $c"; $A "$c" </dev/null | tr -d '\r'; done; } > "$1" 2>&1
