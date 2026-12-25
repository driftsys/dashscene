"""The phone session of story #1504 step 2a. From ../../../step1-1504/confirm/scripts/session.py.
usage: session.py shots <name> <player arguments> | cost <name> <player arguments>
       | first <name> <player arguments> | refuse <name> <player arguments>
Player arguments are one string, for example '-renderer painter -pulse 0 -most-runs 0'.
shots   a picture of every entry at rest, with the whole device log
cost    one round of measure/android/unity-frame-cost.sh over every entry, 25 s each
first   every entry for 10 s, with the whole device log, for the first launch of an arm
refuse  a launch whose arguments the player must refuse
Environment: ADB, ANDROID_SERIAL, DS_TREE (the worktree).
Every argument is read back from the player's own lines, never from the command sent. The
installed APK's hash is compared with the built one before and after each launch."""
import hashlib, os, re, subprocess as sp, sys, time
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TREE, ADB, SERIAL = os.environ['DS_TREE'], os.environ['ADB'], os.environ['ANDROID_SERIAL']
APP = 'com.driftsys.dashscene.showcase'; APK = OUT + '/apks/unity-step2a-1504.apk'
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout',
           'diag S1', 'diag RR1', 'diag G1', 'diag A6', 'diag K400']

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
    cores = sh('cat /sys/devices/system/cpu/online')
    gov = sh('cat /sys/devices/system/cpu/cpufreq/policy*/scaling_governor 2>&1 | sort -u').replace('\n', ' ')
    return f'battery {int(temp) / 10} C, {therm}, cores {cores}, governor {gov[:60]}'
def ready():
    if SERIAL not in sp.run([ADB, 'devices'], capture_output=True, text=True).stdout: stop('no device')
    sh(f'am force-stop {APP}'); sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard'); time.sleep(1)
    # The launcher in front, so that an app a person left open does not draw before a launch.
    sh('input keyevent KEYCODE_HOME'); time.sleep(1)
    if 'mDreamingLockscreen=true' in sh('dumpsys window'): stop('the keyguard is shown')
    sh('wm size reset'); time.sleep(2)
    # Android writes `user_rotation` itself shortly after auto-rotate is turned off.
    sh('settings put system accelerometer_rotation 0'); time.sleep(2)
    sh('settings put system user_rotation 1'); time.sleep(1)
    got = sh('settings get system accelerometer_rotation; settings get system user_rotation').split()
    if got != ['0', '1']: stop(f'rotation settings read {got}')
    adb('logcat', '-G', '16M'); adb('logcat', '-c')
def wants(args):
    w = args.split()
    def after(f, d): return w[w.index(f) + 1] if f in w else d
    most, pulse = after('-most-runs', '64'), after('-pulse', None)
    return (after('-renderer', None), 'off' if float(pulse) == 0 else f'every {pulse} s',
            f"most runs {most} (product 64), clip state {after('-clip-state', 'product')}, "
            f"draw every frame {'yes' if '-draw-every-frame' in w else 'no'}")
def touched(t):
    """A person's gesture, or another app brought to the front, during the reading."""
    for l in t.split('\n'):
        if 'swipe-up (server) is stealing touch' in l or ('ActivityTaskManager: START ' in l and APP not in l):
            return 'the phone was touched: ' + l.strip()[:160]
def check(t, args):
    """Why the log does not show what was asked, or None."""
    renderer, pulse, session = wants(args)
    if set(re.findall(r'\[showcase\] renderer: (\S+)', t)) != {renderer}: return 'renderer readback'
    if set(re.findall(r'\[showcase\] pulse: (.+)', t)) != {pulse}: return 'pulse readback'
    got = {(e, r, a) for e, r, a in re.findall(r'\[session\] entry (.+?): renderer (\S+), (.+)', t)}
    if got != {(e, renderer, session) for e in ENTRIES}: return f'arguments readback {got}'
    bad = re.search(r' E Unity +: \[dashscene\].*', t)
    return 'the player reported ' + bad[0][:200] if bad else None

mode, name, args = sys.argv[1:4]
out = f'{OUT}/shots/{name}' if mode == 'shots' else f'{OUT}/{name}'
if os.path.exists(out): sys.exit(f'{out} exists')
os.makedirs(out); ready(); hash_ok('before'); say(f'{mode} {name} start: {args}; hash ok; {state()}')
if mode == 'cost':
    env = dict(os.environ, DS_DISPLAY='rotate', DS_SWEEPS='1', DS_DWELL='25', DS_UNITY_ARGS=args)
    r = sp.run(['measure/android/unity-frame-cost.sh', APP, out], cwd=TREE, env=env,
               stdout=open(out + '/run.log', 'w'), stderr=sp.STDOUT)
    hash_ok('after')
    log = out + '/sweep-A.log'
    t = open(log, errors='replace').read().replace('\r', '') if os.path.exists(log) else ''
    why = (check(t, args) or touched(t)) if t else 'no log'
    say(f'cost {name} end: exit {r.returncode}; hash ok; {state()}' + (f'; REFUSED {why}' if why else ''))
    sys.exit(r.returncode or int(bool(why)))

act = sh(f'cmd package resolve-activity --brief {APP}').split('\n')[-1]
def log(): return adb('logcat', '-v', 'epoch', '-d', '-s', 'Unity').decode(errors='replace').replace('\r', '')
sh(f"am start -n {act} -e unity '{args}'")
if mode == 'refuse':
    time.sleep(8); t = log(); pid = sh(f'pidof {APP}')
    line = re.search(r' E Unity +: (\[dashscene\].*)', t)
    say(f'refuse {name}: {line[1] if line else "NO ERROR LINE"}; process {"still running" if pid else "gone"}; '
        f'{t.count("[showcase] drew ")} drew line(s)')
    open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d')); sh(f'am force-stop {APP}'); sys.exit(0)
for i, entry in enumerate(ENTRIES):
    if i: sh('input keyevent 93')
    mark = f'[showcase] drew {entry}: '; until = time.time() + 40
    while mark not in log():
        if time.time() > until: stop(f'no line "{mark}"')
        time.sleep(1)
    time.sleep(8 if mode == 'shots' else 10)
    if mode == 'shots':
        t = log(); drew = t.split('[showcase] drew ')[-1].split('\n')[0]
        gpu = t.split('[showcase] gpu time — ')[-1].split('\n')[0]
        runs = t.split('[session] runs ')[-1].split('\n')[0]
        if not drew.startswith(entry + ': '): stop(f'the last drawn entry is {drew}')
        if not gpu.startswith(entry + ' at 2340x1080 '): stop(f'the last gpu line is {gpu}')
        open(f'{out}/{entry.split()[1]}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))
        say(f'shot {name} {entry}: {drew[:45]}; {runs}')
open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d'))
why = check(log(), args); hash_ok('after'); say(f'{mode} {name} done; hash ok; {state()}' + (f'; REFUSED {why}' if why else ''))
sh(f'am force-stop {APP}'); sys.exit(int(bool(why)))
