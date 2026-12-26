"""The phone session of story #1504 step 2b, from step 2a's session.py.
usage: session.py install | first|second <name> <args> | shots <name> <args> | refuse <name> <args> | cost <name> <args>
<args> are the player's, in one string, and always name -renderer, -pulse and -entries.
install  installs the built APK and checks its hash
first    clears the application's data, then launches; the first 240 frames of each entry, with the compositor's count
second   the same, without the clearing
shots    a picture of each entry at rest
refuse   a launch whose arguments the player must refuse
cost     one sweep of measure/android/unity-frame-cost.sh, 25 s an entry. Exit 3: refused, and moved to refused/
The installed hash is compared with the built one straight after the install, and before and after each launch."""
import hashlib, os, re, subprocess as sp, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import parse
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TREE = '<worktrees>/p1504-step2b-session'
ADB, SERIAL = '<android-sdk>/platform-tools/adb', '<device-serial>'
APP = 'com.driftsys.dashscene.showcase'; APK = OUT + '/apks/unity-step2b-1504.apk'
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
def temp(): return int(sh('dumpsys battery | grep temperature').split()[-1]) / 10
def thermal(): return int(sh("dumpsys thermalservice | grep -m1 'Thermal Status'").split()[-1])
def state():
    return (f'battery {temp()} C, thermal {thermal()}, cores {sh("cat /sys/devices/system/cpu/online")}, governor '
            + ' '.join(sorted(set(sh('cat /sys/devices/system/cpu/cpufreq/policy*/scaling_governor').split()))))
def usable():
    if sp.run([ADB, '-s', SERIAL, 'get-state'], capture_output=True, text=True).stdout.strip() != 'device': stop('NO DEVICE')
    if 'mDreamingLockscreen=true' in sh('dumpsys window') or 'mWakefulness=Awake' not in sh('dumpsys power'): stop('THE PHONE IS LOCKED OR ASLEEP')
def ready():
    usable(); sh(f'am force-stop {APP}'); time.sleep(1)
    sh('input keyevent KEYCODE_HOME'); time.sleep(1)
    sh('wm size reset'); time.sleep(2)
    # Android writes `user_rotation` itself shortly after auto-rotate is turned off.
    sh('settings put system accelerometer_rotation 0'); time.sleep(2)
    sh('settings put system user_rotation 1'); time.sleep(1)
    got = sh('settings get system accelerometer_rotation; settings get system user_rotation').split()
    if got != ['0', '1']: stop(f'rotation settings read {got}')
    adb('logcat', '-G', '16M'); adb('logcat', '-c')

mode = sys.argv[1]; FIRST = ('first', 'second')
if mode == 'install':
    usable(); sh(f'am force-stop {APP}')
    r = sp.run([ADB, '-s', SERIAL, 'install', '-r', APK], capture_output=True, text=True)
    hash_ok('after the install'); say(f'install {r.stdout.split()[-1]}; installed hash {WANT}; {state()}'); sys.exit(0)
name, args = sys.argv[2:4]; want = parse.wants(args)
out = f'{OUT}/{"shots/" if mode == "shots" else "raw/" if mode == "cost" else ""}{name}'
if os.path.exists(out): sys.exit(f'{out} exists')
os.makedirs(out); open(out + '/args.txt', 'w').write(args + '\n'); ready()
if mode == 'first': say(f'pm clear: {sh("pm clear " + APP)}')
hash_ok('before'); say(f'{mode} {name} start: {args}; hash ok; {state()}')
if mode == 'cost':
    env = dict(os.environ, ADB=ADB, ANDROID_SERIAL=SERIAL, DS_DISPLAY='rotate', DS_SWEEPS='1', DS_DWELL='25', DS_UNITY_ARGS=args)
    r = sp.run(['measure/android/unity-frame-cost.sh', APP, out], cwd=TREE, env=env, stdout=open(out + '/run.log', 'w'), stderr=sp.STDOUT)
    hash_ok('after'); why = []; res = {}
    if r.returncode: why = [f'exit {r.returncode}']
    else:
        res, why = parse.read(out, args)
        why += [f'{e}: {x}' for e, v in res.items() for x in v['why']]
        t = parse.touched(open(out + '/sweep-A.log', errors='replace').read())
        if t: why.append(t)
    say(f'cost {name} end: hash ok; {state()}; ' + '; '.join(f'{e} gpu {v["gpu"]:.3f} cpu {v["cpu"]:.2f} draws {v["draws"]}' for e, v in res.items() if v['gpu'] and v['cpu']))
    if why:
        n = 1
        while os.path.exists(f'{OUT}/refused/{name}-{n}'): n += 1
        os.makedirs(OUT + '/refused', exist_ok=True); os.rename(out, f'{OUT}/refused/{name}-{n}')
        say(f'REFUSED {name}, kept as refused/{name}-{n}: ' + ' | '.join(why)[:600]); usable(); sys.exit(3)
    sys.exit(0)

act = sh(f'cmd package resolve-activity --brief {APP}').split('\n')[-1]
def log(): return adb('logcat', '-v', 'epoch', '-d', '-s', 'Unity').decode(errors='replace').replace('\r', '')
def finish(why):
    open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d')); hash_ok('after')
    why = why or parse.touched(open(out + '/logcat.log', errors='replace').read())
    e = re.search(r' E Unity +: \[dashscene\].*', log())
    if e and mode != 'refuse': why = why or 'the player reported ' + e[0][:200]
    say(f'{mode} {name} end: hash ok; {state()}' + (f'; REFUSED {why}' if why else '')); sh(f'am force-stop {APP}'); sys.exit(3 if why else 0)
def wait(mark, seconds):
    until = time.time() + seconds
    while mark not in log():
        if time.time() > until: finish(f'no line "{mark}"')
        time.sleep(1)
if mode in FIRST: sh('dumpsys SurfaceFlinger --timestats -enable; dumpsys SurfaceFlinger --timestats -clear')
sh(f"am start -n {act} -e unity '{args}'")
if mode == 'refuse':
    time.sleep(8); t = log(); line = re.search(r' E Unity +: (\[dashscene\].*)', t)
    say(f'refuse {name}: {line[1] if line else "NO ERROR LINE"}; {t.count("[showcase] drew ")} drew line(s)'); finish(None if line else 'accepted')
labels = {'surfaces': 'scene', 'typography': 'scene', 'layout': 'scene'}
for i, e in enumerate(want['entries']):
    label = f'{labels.get(e, "diag")} {e}'
    if i: sh('dumpsys SurfaceFlinger --timestats -clear; input keyevent 93' if mode in FIRST else 'input keyevent 93')
    wait(f'[session] first window — {label}: ', 60)
    if mode in FIRST:
        open(f'{out}/{e}-sf-timestats.txt', 'wb').write(adb('shell', 'dumpsys SurfaceFlinger --timestats -dump --maxlayers 8')); continue
    time.sleep(5); t = log(); s = t.split(f'[session] first window — {label}: ')[-1].split('\n')[0]
    bad = parse.state_ok(parse.STATE.search(s), want); last = parse.visits(t)[-1][0]
    if bad or last != label: finish(f'{label}: {bad}, the last entry is {last}')
    open(f'{out}/{e}.png', 'wb').write(adb('exec-out', 'screencap', '-p')); say(f'shot {name} {label}: {s.split("; ", 1)[-1][:400]}')
if mode in FIRST: sh('dumpsys SurfaceFlinger --timestats -disable')
finish(None)
