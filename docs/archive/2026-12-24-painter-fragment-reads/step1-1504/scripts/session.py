"""Task 6 of #1504, the phone session.
usage: session.py shots <name> <arm|canvas>     one launch, one settled picture per entry
       session.py cost <run> <arm|canvas|none> <pulse>
The installed APK's hash is compared with $APK just before and just after each launch."""
import hashlib, os, re, subprocess as sp, sys, time
STEP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TREE = '<worktrees>/p1504-step1'
ADB = '<android-sdk>/platform-tools/adb'; SERIAL = '11181FDD4002MY'
APP = 'com.driftsys.dashscene.showcase'; APK = STEP + '/apks/unity-step1-1504.apk'
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout', 'diag S1', 'diag RR1', 'diag G1', 'diag A6']

def adb(*a): return sp.run([ADB, '-s', SERIAL, *a], capture_output=True).stdout
def sh(c): return adb('shell', c).decode(errors='replace').replace('\r', '').strip()
def say(m):
    m = time.strftime('%H:%M:%S ') + m
    print(m, flush=True); open(STEP + '/session/session.log', 'a').write(m + '\n')
def stop(m): say('STOP ' + m); sh(f'am force-stop {APP}'); sys.exit(1)
WANT = hashlib.sha256(open(APK, 'rb').read()).hexdigest()
def hash_ok(when):
    got = sh(f'sha256sum $(pm path {APP} | sed s/^package://)').split()
    if not got or got[0] != WANT: stop(f'{when}: installed APK {got[:1]}, want {WANT}')
def state():
    temp = sh('dumpsys battery | grep temperature').split()[-1]
    therm = sh("dumpsys thermalservice | grep -m1 'Thermal Status'")
    gpu = re.findall(r'mValue=([\d.]+), mType=1,', sh('dumpsys thermalservice'))
    return f'battery {int(temp) / 10} C, {therm}, gpu sensors {",".join(sorted(set(gpu))) or "none"}'
def awake(): sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard')
def args_for(arm, pulse):
    return f'-renderer {arm} -pulse {pulse}' if arm in ('canvas', 'none') else f'-renderer painter -arm {arm} -pulse {pulse}'

os.makedirs(STEP + '/session', exist_ok=True)
mode, name, arm = sys.argv[1:4]
if mode == 'cost':
    pulse = sys.argv[4]; out = f'{STEP}/session/{name}'; os.makedirs(out, exist_ok=True)
    awake(); hash_ok('before'); say(f'cost {name} start: {args_for(arm, pulse)}; hash ok; {state()}')
    env = dict(os.environ, ADB=ADB, ANDROID_SERIAL=SERIAL, DS_DISPLAY='rotate', DS_SWEEPS='1', DS_DWELL='25',
               DS_UNITY_ARGS=args_for(arm, pulse))
    r = sp.run(['measure/android/unity-frame-cost.sh', APP, out], cwd=TREE, env=env,
               stdout=open(out + '/run.log', 'w'), stderr=sp.STDOUT)
    hash_ok('after'); say(f'cost {name} end: exit {r.returncode}; hash ok; {state()}')
    sys.exit(r.returncode)

renderer = 'canvas' if arm == 'canvas' else 'painter'; said = '-' if arm == 'canvas' else arm
out = f'{STEP}/session/shots/{name}'; os.makedirs(out, exist_ok=True)
sh(f'am force-stop {APP}'); awake(); sh('wm size reset'); time.sleep(2)
sh('settings put system accelerometer_rotation 0; settings put system user_rotation 1')
adb('logcat', '-G', '16M'); adb('logcat', '-c')
act = sh(f'cmd package resolve-activity --brief {APP}').split('\n')[-1]
hash_ok('before')
sh(f"am start -n {act} -e unity '{args_for(arm, 0)}'")
def log(): return adb('logcat', '-v', 'epoch', '-d', '-s', 'Unity').decode(errors='replace').replace('\r', '')
for i, entry in enumerate(ENTRIES):
    if i: sh('input keyevent 93')
    mark = f'[showcase] arm {said}, renderer {renderer}, {entry} at 2340x1080, '
    until = time.time() + 40
    while mark not in log():
        if time.time() > until: stop(f'no line "{mark}"')
        time.sleep(1)
    time.sleep(8)
    t = log(); last = t.split('[showcase] arm ')[-1].split('\n')[0]
    if ('[showcase] arm ' + last).find(mark) != 0: stop(f'wanted {mark}, the last line is {last}')
    # An error, not the warnings that name a shadow or an image the painter refuses.
    bad = re.search(r' E Unity +: \[dashscene\].*', t)
    if bad: stop('the player reported ' + bad[0][:200])
    open(f'{out}/{entry.split()[1]}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))
    say(f'shot {name} {entry}: {last}')
t = log()
if '[showcase] pulse: off' not in t: stop('pulse')
open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d'))
hash_ok('after'); say(f'shots {name} done; hash ok; {state()}')
sh(f'am force-stop {APP}')
