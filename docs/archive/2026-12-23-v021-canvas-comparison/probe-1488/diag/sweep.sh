#!/bin/bash
# Wave 11 (#1488): one round of gpuFrameTime readings.
# Usage: sweep.sh <round> <order: main-first|const-first> <direction: fwd|back>
# Each arm: 7 s after the switch, then 12 one-second probe windows. Renderer and
# entry come from the player's own lines; a mismatch stops the round.
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY
export PATH=$PATH:<android-sdk>/platform-tools
R=$1; ORDER=$2; DIR=$3; P=com.driftsys.dashscene.showcase
L=docs/archive/2026-12-23-v021-canvas-comparison/probe-1488; O=$L/diag/r$R; mkdir -p $O
ENTRIES=(surfaces typography layout E0 E1 S1 A1 A6 N400 G1 RR1)
say() { echo "$*" | tee -a $O/run.log; }
dump() { adb logcat -d -v raw -s Unity:I | tr -d '\r'; }
last() { dump | grep -F "$1" | tail -1; }
launch() { # name apk
  adb shell am force-stop $P; adb install -r $2 >/dev/null
  adb pull "$(adb shell pm path $P | sed 's/^package://' | tr -d '\r')" $O/dev.apk >/dev/null
  [ "$(shasum -a 256 <$2)" = "$(shasum -a 256 <$O/dev.apk)" ] || { say "HASH MISMATCH $1"; exit 1; }
  rm -f $O/dev.apk; say "== $1 hash-ok $(shasum -a 256 <$2 | cut -c1-12) $(date +%H:%M:%S)"
  # The launcher resets user_rotation to 0 about 0.5 s after a force-stop, so
  # wait on the idle launcher before setting it. Physical size, never wm size.
  adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard
  adb shell wm size reset; sleep 3
  adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 1
  adb logcat -G 16M; adb logcat -c
  ACT=$(adb shell cmd package resolve-activity --brief $P | tr -d '\r' | tail -1)
  adb shell am start -n "$ACT" -e unity "'-renderer painter -pulse 0'" >/dev/null; sleep 12
  say "   $(last '[showcase] pulse:') | $(last '[showcase] entries:') | $(last '[showcase] drawable:')"
  say "   temp $(adb shell dumpsys battery | grep temperature | tr -d ' \r')"
  say "   wm $(adb shell wm size | tr -d '\r' | tr '\n' ' ') rot $(adb shell settings get system user_rotation | tr -d '\r')"
  case "$(last '[showcase] drawable:')" in *"2340x1080"*) ;; *) say "DRAWABLE WRONG"; exit 1;; esac
  case "$(last '[showcase] pulse:')" in *"pulse: off"*) ;; *) say "PULSE READBACK WRONG"; exit 1;; esac
}
read_arm() { # apk-name renderer entry
  local want=$2 e=$3 got drew
  sleep 7
  dump > $O/buf.txt; local before; before=$(grep -c 'gpuFrameTime' $O/buf.txt); sleep 13; dump > $O/buf.txt
  got=$(grep -F '[showcase] renderer:' $O/buf.txt | tail -1 | sed 's/.*renderer: //')
  drew=$(grep -F '[showcase] drew' $O/buf.txt | tail -1 | sed 's/.*drew //')
  case "$(grep -F '[showcase] drawable:' $O/buf.txt | tail -1)" in *"2340x1080"*) ;; *) say "DRAWABLE CHANGED at $e"; exit 1;; esac
  [ "$got" = "$want" ] || { say "RENDERER READBACK got=$got want=$want"; exit 1; }
  case "$drew" in "scene $e:"*|"diag $e:"*) ;; *) say "ENTRY READBACK got=$drew want=$e"; exit 1;; esac
  grep 'gpuFrameTime' $O/buf.txt | tail -n +$((before+1)) > $O/$1-$want-$e.txt
  python3 - $O/$1-$want-$e.txt "$1" "$want" "$e" "$drew" "$R" <<'PY' | tee -a $O/run.log
import re,sys
f,a,w,e,d,r=sys.argv[1:]; L=open(f).read().splitlines()
m=[float(x) for x in re.findall(r'mean ([\d.]+) min',"\n".join(L))]; z=sum(map(int,re.findall(r'zero (\d+)',"\n".join(L)))); n=sum(map(int,re.findall(r'frames (\d+)',"\n".join(L))))
print(f"r{r}|{a}|{w}|{e}|{sum(m)/len(m) if m else float('nan'):.3f}|{min(m,default=0):.2f}|{max(m,default=0):.2f}|{len(m)} win|zero {z}/{n}|{d[:90]}")
PY
}
go() { # index currently shown -> target, by the shorter way round
  local n=${#ENTRIES[@]} k=93 d=1
  [ $(( ($1 - CUR + n) % n )) -gt $((n/2)) ] && { k=92; d=-1; }
  while [ $CUR -ne $1 ]; do adb shell input keyevent $k; CUR=$(( (CUR+d+n) % n )); sleep 2; done; }
seq_of() { if [ $DIR = fwd ]; then echo $*; else echo $* | tr ' ' '\n' | tail -r | tr '\n' ' '; fi; }
run_main() { launch main $L/apks/unity-diag.apk; CUR=0
  for i in $(seq_of 0 1 2 3 4 5 6 7 8 9 10); do go $i
    for r in painter canvas none; do read_arm main $r ${ENTRIES[$i]}
      if [ $R = 1 ] && [ $i = 0 -o $i = 5 ]; then adb shell input keyevent 48; sleep 1; say "   $r $(last '[diag] target:')"; fi
      adb shell input keyevent 31; done; done
  dump | grep -E '\[(showcase|diag|gpu-probe)\]' > $O/main.log; }
run_const() { launch const $L/apks/unity-diag-const.apk; CUR=0
  for i in $(seq_of 0 1 2 5 6 7 9 10); do go $i; read_arm const painter ${ENTRIES[$i]}
    [ $R = 1 ] && [ $i = 5 ] && { adb exec-out screencap -p > $O/const-S1.png; }; done
  dump | grep -E '\[(showcase|diag|gpu-probe)\]' > $O/const.log; }
if [ $ORDER = main-first ]; then run_main; run_const; else run_const; run_main; fi
adb shell am force-stop $P; rm -f $O/buf.txt; say "== done $(date +%H:%M:%S)"
