"""One step of the phone session. usage:
  session.py install <apk>                      install, then check the installed hash
  session.py cost <name> <renderer> <state>     one launch of measure/android/unity-frame-cost.sh, unchanged, 25 s an entry
Exit 4: the 30 Hz test of RULES.md (rule 5). Exit 3: refused for another reason. Both are moved to logs/refused/. Exit 1: stop the session."""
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
def refuse(name, out, why, code=3):
    n = 1
    while os.path.exists(f'{LOGS}/refused/{name}-{n}'): n += 1
    if any('readback' in x or 'exited' in x or 'entries drawn' in x or 'graphics is not' in x or 'reported an error' in x for x in why): stop(f'{name}: ' + ' | '.join(why)[:900])
    os.makedirs(LOGS + '/refused', exist_ok=True); os.rename(out, f'{LOGS}/refused/{name}-{n}')
    say(f'REFUSED {name}, kept as logs/refused/{name}-{n}: ' + ' | '.join(why)[:900]); usable(); sys.exit(code)
mode = sys.argv[1]
if mode == 'install':
    usable(); sh(f'am force-stop {APP}'); r = sp.run([ADB, '-s', SERIAL, 'install', '-r', sys.argv[2]], capture_output=True, text=True)
    hash_ok('after the install', digest(sys.argv[2])); say(f'install {sys.argv[2].split("/")[-1]}: {r.stdout.split()[-1]}, installed hash {digest(sys.argv[2])}; {state_line()}'); sys.exit(0)
WANT = 'b1fe55456102dd09c425cf3ae2da5549bec9f3d8c2ae8391fea17f120346b522'; assert WANT == digest(OUT + '/../retake2-1504/apks/unity-retake2-1504.apk')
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
    k = res['surfaces']; rate = k['dump']['composed'] / k['span']; say(f'  {name} surfaces: composed {k["dump"]["composed"]}, missed {k["dump"]["missed"]}, {rate:.2f} composed frames per second')
    if rate < 50 and not name.startswith('u-'): refuse(name, out, [f'30 Hz test: {rate:.2f} composed frames per second, below 50'], 4)
    sys.exit(0)
