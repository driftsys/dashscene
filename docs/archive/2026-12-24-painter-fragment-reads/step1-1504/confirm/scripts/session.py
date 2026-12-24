"""Confirmation of PR #1511 at f8e604bf on the phone. Same steps as ../../scripts/session.py.
usage: session.py shots <name> | cost <run> <painter|canvas|none>
Differences from it: the shader has no arm keywords, so there is no `-arm`. The entry and
the extent are read from the player's own `gpu time` line, the renderer from its
`renderer:` line. Environment: ADB, ANDROID_SERIAL, DS_TREE (the worktree).
The installed APK's hash is compared with the built one before and after each launch."""
import hashlib, os, re, subprocess as sp, sys, time
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TREE, ADB, SERIAL = os.environ['DS_TREE'], os.environ['ADB'], os.environ['ANDROID_SERIAL']
APP = 'com.driftsys.dashscene.showcase'; APK = os.path.dirname(OUT) + '/apks/unity-confirm-1504.apk'
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout', 'diag S1', 'diag RR1', 'diag G1', 'diag A6']

def adb(*a): return sp.run([ADB, '-s', SERIAL, *a], capture_output=True).stdout
def sh(c): return adb('shell', c).decode(errors='replace').replace('\r', '').strip()
def say(m):
    m = time.strftime('%H:%M:%S ') + m
    print(m, flush=True); open(OUT + '/session.log', 'a').write(m + '\n')
def stop(m): say('STOP ' + m); sh(f'am force-stop {APP}'); sys.exit(1)
WANT = hashlib.sha256(open(APK, 'rb').read()).hexdigest()
def hash_ok(when):
    got = sh(f'sha256sum $(pm path {APP} | sed s/^package://)').split()
    if not got or got[0] != WANT: stop(f'{when}: installed APK {got[:1]}, want {WANT}')
def state():
    temp = sh('dumpsys battery | grep temperature').split()[-1]
    therm = sh("dumpsys thermalservice | grep -m1 'Thermal Status'")
    return f'battery {int(temp) / 10} C, {therm}'
def awake():
    sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard'); time.sleep(1)
    if 'mDreamingLockscreen=true' in sh('dumpsys window'): stop('the keyguard is shown')

mode, name = sys.argv[1:3]
if mode == 'cost':
    arm = sys.argv[3]; out = f'{OUT}/{name}'; os.makedirs(out)
    args = f'-renderer {arm} -pulse 0'
    awake(); hash_ok('before'); say(f'cost {name} start: {args}; hash ok; {state()}')
    env = dict(os.environ, DS_DISPLAY='rotate', DS_SWEEPS='1', DS_DWELL='25', DS_UNITY_ARGS=args)
    r = sp.run(['measure/android/unity-frame-cost.sh', APP, out], cwd=TREE, env=env,
               stdout=open(out + '/run.log', 'w'), stderr=sp.STDOUT)
    hash_ok('after'); say(f'cost {name} end: exit {r.returncode}; hash ok; {state()}')
    sys.exit(r.returncode)

out = f'{OUT}/shots/{name}'; os.makedirs(out)
sh(f'am force-stop {APP}'); awake(); sh('wm size reset'); time.sleep(2)
sh('settings put system accelerometer_rotation 0; settings put system user_rotation 1')
adb('logcat', '-G', '16M'); adb('logcat', '-c')
act = sh(f'cmd package resolve-activity --brief {APP}').split('\n')[-1]
hash_ok('before')
sh(f"am start -n {act} -e unity '-renderer painter -pulse 0'")
def log(): return adb('logcat', '-v', 'epoch', '-d', '-s', 'Unity').decode(errors='replace').replace('\r', '')
for i, entry in enumerate(ENTRIES):
    if i: sh('input keyevent 93')
    mark = f'[showcase] drew {entry}: '; until = time.time() + 40
    while mark not in log():
        if time.time() > until: stop(f'no line "{mark}"')
        time.sleep(1)
    time.sleep(8)
    t = log(); drew = t.split('[showcase] drew ')[-1].split('\n')[0]
    gpu = t.split('[showcase] gpu time — ')[-1].split('\n')[0]
    if not drew.startswith(entry + ': ') or 'instance(s)' not in drew: stop(f'the last drawn entry is {drew}')
    if not gpu.startswith(entry + ' at 2340x1080 '): stop(f'the last gpu line is {gpu}')
    if set(re.findall(r'\[showcase\] renderer: (\S+)', t)) != {'painter'}: stop('renderer readback')
    # An error, not the warnings that name a shadow or an image the painter refuses.
    bad = re.search(r' E Unity +: \[dashscene\].*', t)
    if bad: stop('the player reported ' + bad[0][:200])
    open(f'{out}/{entry.split()[1]}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))
    say(f'shot {name} {entry}: {drew[:60]}; {gpu[:60]}')
t = log()
if '[showcase] pulse: off' not in t: stop('pulse')
open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d'))
hash_ok('after'); say(f'shots {name} done; hash ok; {state()}')
sh(f'am force-stop {APP}')
