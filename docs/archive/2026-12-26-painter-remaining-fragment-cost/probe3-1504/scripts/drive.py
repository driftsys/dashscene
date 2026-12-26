"""Probe 3 driver (#1504), from probe 2's. One launch per call; arms are switched in the player by key.
usage: drive.py shots <entry> <arm,arm,...> [dir]           player of probe 3, one picture an arm
       drive.py read <round> <entry> <arm,arm,...>          player of probe 3
       drive.py old <round> <entry> <arm,arm,...>           probe 2's player 2 (arms a, xc, canvas)
A reading is refused unless every line of it names the wanted arm, renderer, entry, extent and the
keywords read back from the drawn materials, and every window's mean and maximum are in 0.1..100 ms."""
import subprocess as sp, sys, time, re, os, hashlib
ADB = '<android-sdk>/platform-tools/adb'; S = '<device-serial>'
P = 'com.driftsys.dashscene.showcase'; L = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
mode = sys.argv[1]
if mode == 'shots': RND, ENTRY, ARMS = 'shots', sys.argv[2], sys.argv[3].split(',')
else: RND, ENTRY, ARMS = sys.argv[2], sys.argv[3], sys.argv[4].split(',')
OLD = mode == 'old'
APK = L + ('/../probe2-1504/apks/player2.apk' if OLD else f"/apks/player{os.environ.get('PLAYER', '1')}.apk")
DOCS = ['scene surfaces', 'scene typography', 'scene layout', 'diag S1', 'diag RR1', 'diag G1', 'diag A6']
IDX = [d.split()[1] for d in DOCS].index(ENTRY); DOC = DOCS[IDX]
OUT = f'{L}/' + (sys.argv[4] if len(sys.argv) > 4 else 'shots') if mode == 'shots' else f'{L}/raw/r{RND}'
os.makedirs(OUT, exist_ok=True)
LOG = f'{OUT}/{ENTRY}-{"old-" if OLD else ""}{time.strftime("%H%M%S")}.log'
WIN = 6  # the first is dropped, five are kept
# Probe keywords on every drawn material, and the added programs an arm may draw.
WANT = {'p': '', 'ramp': 'RAMP', 'radsel': 'RADSEL', 'layout': 'LAYOUT', 'textk': '', 'all': 'ALL', 'port': 'PORT',
        'k': 'CONST', 'sq': '', 'sg': '', 'w': '', 'wq': 'RAMP', 'wqa': 'ALL'}
FINE = {'sq': {'SQUARE'}, 'sg': {'SQUARE', 'LINEAR', 'RADIAL', 'ANGULAR', 'DIAMOND'}}
for a in ('w', 'wq', 'wqa'): FINE[a] = FINE['sg'] | {'RING/v24'}
def matches(arm, mat):
    if arm in ('canvas', 'none'): return mat == '-'
    if OLD: return mat.split(':')[1] == {'xc': 'KIND+LEAN', 'a': ''}[arm]
    n, every, some, programs = mat.split(':')
    every, some = set(filter(None, every.split('+'))), set(filter(None, some.split('+')))
    names = {x.split('=')[0] for x in programs.split(',')}
    texts = {x for x in names if x.startswith('TEXT')}
    want = {WANT[arm]} - {''}
    if arm in ('textk', 'wq', 'wqa') and texts:
        if texts == names: want = want | {'TEXTONLY'}
        elif some != {'TEXTONLY'}: return False
    elif some: return False
    kinds = {x.replace('/box', '').replace('/loop', '') for x in names - texts}
    allowed = {'SOLID', 'GRADIENT', 'STROKE'} | FINE.get(arm, set())
    if arm in ('sg', 'w', 'wq', 'wqa'): allowed = allowed - {'GRADIENT'}
    if arm in ('w', 'wq', 'wqa'): allowed = allowed - {'STROKE'}
    return every == want and kinds <= allowed and int(n) >= 1
def adb(*a): return sp.run([ADB, '-s', S, *a], capture_output=True).stdout
def sh(c): return adb('shell', c).decode(errors='replace').replace('\r', '').strip()
def say(m): print(m, flush=True); open(OUT + '/run.log', 'a').write(m + '\n')
def text(): return open(LOG, errors='replace').read().replace('\r', '')
lc = None
def stop(m, code=1):
    say(f'REFUSED {ENTRY} {m}')
    if lc: lc.terminate()
    sh(f'am force-stop {P}'); sys.exit(code)
def wait(pred, t, what):
    e = time.time() + t
    while time.time() < e:
        r = pred(text())
        if r: return r
        time.sleep(.3)
    stop('TIMEOUT ' + what, 3)
def temp(): return int(sh('dumpsys battery | grep temperature').split()[-1]) / 10
def device(): return (sh(f'sha256sum $(pm path {P} | sed s/^package://)').split() or [''])[0]
# Launch: install if needed, verify the hash after the install and again straight before the launch.
sh(f'am force-stop {P}'); want = hashlib.sha256(open(APK, 'rb').read()).hexdigest()
if device() != want:
    adb('install', '-r', APK)
    if device() != want: stop('HASH after install')
sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; input keyevent KEYCODE_HOME; wm size reset'); time.sleep(2)
if 'mDreamingLockscreen=true' in sh('dumpsys window'): stop('KEYGUARD')
sh('settings put system accelerometer_rotation 0'); time.sleep(2)
sh('settings put system user_rotation 1'); time.sleep(1)
got = sh('settings get system accelerometer_rotation; settings get system user_rotation').split()
if got != ['0', '1']: stop(f'ROTATION {got}', 3)
adb('logcat', '-G', '16M'); adb('logcat', '-c')
lc = sp.Popen([ADB, '-s', S, 'shell', '-tt', 'logcat -v epoch -s Unity'], stdin=sp.DEVNULL, stdout=open(LOG, 'wb'))
act = sh(f'cmd package resolve-activity --brief {P}').split('\n')[-1]
args = f'-renderer painter -pulse 0 -probe {ARMS[0]}' if OLD else f'-renderer painter -pulse 0 -arms {",".join(ARMS)}'
if device() != want: stop('HASH before launch')
sh(f"am start -n {act} -e unity '{args}'")
mark = f'[probe] launch argument {ARMS[0]},' if OLD else f'[probe] launch arms {",".join(ARMS)}\n'
wait(lambda t: mark in t, 40, 'launch readback'); time.sleep(6)
if '[showcase] pulse: off' not in text(): stop('PULSE')
if 'graphics: Vulkan' not in text(): stop('GRAPHICS')
thermal = sh("dumpsys thermalservice | grep -m1 'Thermal Status'")
say(f'== launch {"probe2-player2" if OLD else os.path.basename(APK)} {ENTRY} {",".join(ARMS)} hash {want[:12]} '
    f'{time.strftime("%H:%M:%S")} battery {temp()} C, {thermal}, rotation {got[1]}, {sh("wm size")}')
def last(t, m): return t.split(m)[-1].split('\n')[0].strip()
def press(k, mark):
    n = text().count(mark)
    for _ in range(5):
        sh(f'input keyevent {k}'); e = time.time() + 4
        while time.time() < e:
            if text().count(mark) > n: time.sleep(1); return
            time.sleep(.2)
        say(f'   key {k} had no effect, sent again')
    stop('KEY', 3)
def check(arm):
    t = text(); drew = last(t, '[showcase] drew ')
    if last(t, '[probe] arm: ') != arm or not drew.startswith(DOC + ':'):
        stop(f'STATE want {arm} got {drew[:40]} / {last(t, "[probe] arm: ")}')
    # Error-level lines. Probe 2's player asks each text material for a stroke keyword it does not declare.
    bad = [x for x in re.findall(r' E Unity.*', t) if "keyword DS_HAS_STROKES doesn't exist" not in x
           and x.split(': ', 1)[-1].strip() and not re.search(r': (UnityEngine|Driftsys|System|#|\(Filename)', x)]
    if bad: stop('PLAYER ERROR ' + bad[0][:200])
    return drew
PAT = re.compile(r'gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.eE+]+) p50 ([\d.eE+]+) p95 \S+ '
                 r'max ([\d.eE+]+) ms, unread (\d+) \| arm (\S+), renderer (\S+), materials (\S+)')
for _ in range(IDX): press(93, '[showcase] drew ')
for i, arm in enumerate(ARMS):
    if OLD:
        while last(text(), '[probe] arm: ') != arm: press(42, '[probe] arm:')
    elif i: press(42, '[probe] arm:')
    time.sleep(1); drew = check(arm)
    if mode == 'shots':
        time.sleep(float(os.environ.get('REST', '4'))); check(arm)
        open(f'{OUT}/{ENTRY}-{arm}.png', 'wb').write(adb('exec-out', 'screencap', '-p'))
        say(f'shot {ENTRY} {arm}: ' + (drew[:50] if arm in ('canvas', 'none') else last(text(), '[probe] drawn '))); continue
    start = len(text())
    sound = lambda x: 0.1 <= float(x[3]) <= 100 and 0.1 <= float(x[5]) <= 100
    # The first window is dropped. A window outside 0.1..100 ms is refused, and one more is read.
    def enough(t):
        x = PAT.findall(t[start:]); good = [w for w in x[1:] if sound(w)]
        return (x, x[:1] + good[:WIN - 1]) if len(good) >= WIN - 1 else None
    seen, m = wait(enough, 120, f'windows {arm}')
    for x in seen[1:]:
        if not sound(x): say(f'   refused window: {ENTRY} {arm} mean {x[3]} max {x[5]} ms')
    ren = arm if arm in ('canvas', 'none') else 'painter'
    for x in m:
        if (x[0], x[1], x[7], x[8]) != (DOC, '2340x1080', arm, ren) or not matches(arm, x[9]): stop(f'want {arm} got {x}')
    check(arm); k = [float(x[3]) for x in m[1:]]
    say(f'{RND}|{ENTRY}|{"old-" if OLD else ""}{arm}|{sum(k) / len(k):.4f}|{min(k):.3f}|{max(k):.3f}|{len(k)}|'
        f'unread {sum(int(x[6]) for x in m[1:])}|{m[0][9]}|{drew[:60]}')
events = adb('logcat', '-d', '-v', 'time', '-b', 'all').decode(errors='replace')
for l in events.split('\n'):
    if 'swipe-up (server) is stealing touch' in l or (
            'ActivityTaskManager' in l and ' START ' in l and P not in l and 'android.intent.category.HOME' not in l):
        stop('TOUCHED ' + l[:160], 3)
lc.terminate(); sh(f'am force-stop {P}')
if device() != want: stop('HASH after the launch', 3)
say(f'== done {ENTRY} {time.strftime("%H:%M:%S")} battery {temp()} C')
