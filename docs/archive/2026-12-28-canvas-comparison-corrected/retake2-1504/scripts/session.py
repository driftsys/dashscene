"""One step of the phone session. usage:
  session.py install <apk>                      install, then check the installed hash
  session.py cost <name> <renderer> <state>     one launch of measure/android/unity-frame-cost.sh, unchanged, 25 s an entry
  session.py cadence <name> <first renderer> <state>   one player, three scenes, three renderers; gpu-capture.sh, 10 s each
  session.py shots <name> <renderer>            a picture of each scene at rest
Exit 3: refused by RULES.md, moved to logs/refused/. Exit 1: stop the session. State is rest or transition."""
import hashlib, os, re, subprocess as sp, sys, time
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D)
import read
OUT = os.path.dirname(D); LOGS = OUT + '/logs'; W = read.W; APP = read.APP; SC = read.SC
ADB, SERIAL = '<android-sdk>/platform-tools/adb', '<device-serial>'
def adb(*a): return sp.run([ADB, '-s', SERIAL, *a], capture_output=True).stdout
def sh(c): return adb('shell', c).decode(errors='replace').replace('\r', '').strip()
def say(m):
    m = time.strftime('%F %H:%M:%S ') + m; print(m, flush=True); open(OUT + '/session.log', 'a').write(m + '\n')
def stop(m): say('STOP ' + m); sh(f'am force-stop {APP}'); sys.exit(1)
def digest(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def hash_ok(when, want):
    got = sh(f'sha256sum $(pm path {APP} | sed s/^package://)').split()
    if not got or got[0] != want: stop(f'{when}: installed APK {got[:1]}, want {want}')
def thermal(): return int(sh("dumpsys thermalservice | grep -m1 'Thermal Status'").split()[-1])
def state_line(): return f'battery {int(sh("dumpsys battery | grep temperature").split()[-1]) / 10} C, thermal {thermal()}'
def usable():
    if sp.run([ADB, '-s', SERIAL, 'get-state'], capture_output=True, text=True).stdout.strip() != 'device': stop('NO DEVICE')
    if 'mDreamingLockscreen=true' in sh('dumpsys window') or 'mWakefulness=Awake' not in sh('dumpsys power'): stop('THE PHONE IS LOCKED OR ASLEEP')
    if sh('settings get global wifi_on') != '0': stop('WI-FI IS ON')
    if thermal() != 0: stop('THERMAL STATUS ABOVE 0')
def ready():
    usable(); sh(f'am force-stop {APP}'); time.sleep(2)
    sh('settings put system accelerometer_rotation 0'); time.sleep(2)     # Android writes user_rotation shortly after this
    sh('settings put system user_rotation 1'); time.sleep(1)
    if sh('settings get system accelerometer_rotation; settings get system user_rotation').split() != ['0', '1']: stop('rotation settings')
    adb('logcat', '-c')
def refuse(name, out, why):
    n = 1
    while os.path.exists(f'{LOGS}/refused/{name}-{n}'): n += 1
    if any('readback' in x or 'exited' in x or 'entries drawn' in x or 'graphics is not' in x or 'reported an error' in x for x in why): stop(f'{name}: ' + ' | '.join(why)[:900])
    os.makedirs(LOGS + '/refused', exist_ok=True); os.rename(out, f'{LOGS}/refused/{name}-{n}')
    say(f'REFUSED {name}, kept as logs/refused/{name}-{n}: ' + ' | '.join(why)[:900]); usable(); sys.exit(3)
mode = sys.argv[1]
if mode == 'install':
    usable(); sh(f'am force-stop {APP}'); r = sp.run([ADB, '-s', SERIAL, 'install', '-r', sys.argv[2]], capture_output=True, text=True)
    hash_ok('after the install', digest(sys.argv[2])); say(f'install {sys.argv[2].split("/")[-1]}: {r.stdout.split()[-1]}, installed hash {digest(sys.argv[2])}; {state_line()}'); sys.exit(0)
WANT = digest(OUT + '/apks/unity-retake2-1504.apk')
name, renderer = sys.argv[2:4]; state = sys.argv[4] if len(sys.argv) > 4 else 'rest'; pulse = {'rest': '0', 'transition': '0.5'}[state]
out = f'{LOGS}/{name}'
if os.path.exists(out): sys.exit(out + ' exists')
os.makedirs(out); env = dict(os.environ, ADB=ADB, ANDROID_SERIAL=SERIAL, PATH=os.path.dirname(ADB) + ':' + os.environ['PATH'])
ready(); before = state_line(); hash_ok('before', WANT); say(f'{mode} {name} start: {renderer} {state}; hash ok; {before}')
if mode == 'cost':
    env.update(DS_DISPLAY='rotate', DS_SWEEPS='1', DS_DWELL='25', DS_UNITY_ARGS=f'-renderer {renderer} -pulse {pulse}')
    r = sp.run(['./measure/android/unity-frame-cost.sh', APP, out], cwd=W, env=env, stdout=open(out + '/console.txt', 'w'), stderr=sp.STDOUT)
    hash_ok('after', WANT); after = state_line(); why, res = [], {}
    if r.returncode: why = [f'the tool exited {r.returncode}']
    else: res, why = read.cost(out, renderer, state)
    if not after.endswith('thermal 0'): why.append('thermal status above 0 at the end')
    say(f'cost {name} end: hash ok; {after}; ' + '; '.join(f'{e} gpu {v["gpu"]:.3f} cpu {v["cpu"]["primary"]:.2f} unread {v["unread"]}/{v["frames"]} >17ms {v["panel"]["share"]:.2f} %' for e, v in res.items() if 'cpu' in v))
    if os.path.exists(out + '/sweep-A.log'):
        bad = read.shader_errors(read.text(out + '/sweep-A.log')) + read.player_errors(read.text(out + '/sweep-A.log'))
        if bad: stop(f'{name}: ERROR, EXCEPTION, SHADER OR KEYWORD LINE: ' + bad[0][:300])
    if why: refuse(name, out, why)
    sys.exit(0)
def log(): return adb('logcat', '-v', 'epoch', '-d', '-s', 'Unity').decode(errors='replace').replace('\r', '')
def last(mark): return next((l.split(mark, 1)[1].strip() for l in reversed(log().split('\n')) if mark in l), '')
act = sh(f'cmd package resolve-activity --brief {APP}').split('\n')[-1]
sh(f"am start -n {act} -e unity '-renderer {renderer} -pulse {pulse}'"); time.sleep(12)
def shown(sc, r):
    t = log(); d = re.findall(r'\[showcase\] drew scene (\w+): (.*)', t); k = re.findall(r'\[showcase\] renderer: (\S+)', t); p = re.findall(r'\[showcase\] pulse: (.+?) *$', t, re.M)
    how = {'painter': 'instance(s)', 'canvas': 'through the canvas', 'none': 'the empty floor'}[r]
    if not d or d[-1][0] != sc or how not in d[-1][1] or k[-1:] != [r] or p[-1:] != ['off' if state == 'rest' else 'every 0.5 s']: return f'readback {sc} {r}: {d[-1:]} {k[-1:]} {p[-1:]}'[:300]
why = []
ORDER = ['painter', 'canvas', 'none']; at = ORDER.index(renderer); ORDER = ORDER[at:] + ORDER[:at]     # the C key walks them in this order
for sc in SC:
    for r in (ORDER if mode == 'cadence' else [renderer]):
        bad = shown(sc, r)
        if bad: why.append(bad); break
        if mode == 'shots': open(f'{out}/{sc}.png', 'wb').write(adb('exec-out', 'screencap', '-p')); say(f'shot {name} {sc}'); continue
        d = f'{out}/{sc}-{r}'; os.makedirs(d)
        c = sp.run(['./measure/android/gpu-capture.sh', d, APP], cwd=W, env=dict(env, DS_GPU_WINDOW='10'), stdout=open(d + '/console.txt', 'w'), stderr=sp.STDOUT)
        if c.returncode: why.append(f'{sc} {r}: gpu-capture.sh exited {c.returncode}'); break
        v = read.cadence(d); bad = shown(sc, r)
        if bad: why.append('after the dump, ' + bad)
        if v['rows'] < 100: why.append(f'{sc} {r}: {v["rows"]} frame rows')
        if not 10 <= v['dump']['window'] <= 12: why.append(f'{sc} {r}: window of {v["dump"]["window"]} s')
        p = v['panel']; say(f'  {name} {sc} {r}: fps {v["dump"]["fps"]:.1f} dropped {v["dump"]["dropped"]}, >17 ms {p["a"]} of {p["n"]} ({p["share"]:.2f} %, display {p["dshare"]:.2f} %), missed {v["dump"]["missed"]}, frameReady {v["ready"]:.3f} ms over {v["rows"]} rows')
        sh('input keyevent 31'); time.sleep(5)          # C: the next renderer
    if why: break
    if sc != 'layout': sh('input keyevent 93'); time.sleep(5)          # PAGE_DOWN: the next entry
open(out + '/logcat.log', 'wb').write(adb('logcat', '-v', 'epoch', '-d')); hash_ok('after', WANT); after = state_line(); sh(f'am force-stop {APP}')
t = read.text(out + '/logcat.log')
if read.touched(t): why.append(read.touched(t))
if re.search(r' E Unity +: \[dashscene\]', t): why.append('the player reported an error')
if not after.endswith('thermal 0'): why.append('thermal status above 0 at the end')
say(f'{mode} {name} end: hash ok; {after}'); bad = read.shader_errors(t) + read.player_errors(t)
if bad: stop(f'{name}: ERROR, EXCEPTION, SHADER OR KEYWORD LINE: ' + bad[0][:300])
if why: refuse(name, out, why)
