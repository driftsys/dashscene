"""One complete serial-bound session after a successful build."""
import hashlib, re, shlex, subprocess as sp, time, sys
sys.dont_write_bytecode=True
import read,tables
O=tables.O
APP=read.APP
adb=['<android-sdk>/platform-tools/adb','-s','<device-serial>']
apk=None
old=O/'apks/b-as-found.apk'
def say(s):
    with (O/'session.log').open('a') as f:
        line=time.strftime('%F %T ')+str(s)
        print(line,flush=True); print(line,file=f)
def run(*a):
    return sp.check_output(adb+list(a),timeout=120)
def sh(c):
    return run('shell',c).decode(errors='replace').strip()
def save(d,k,c):
    v=sh(c); (d/k).write_text(v+'\n'); return v
def check(ok,why):
    if not ok: raise RuntimeError(why)
def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
def path():
    p=sh('pm path '+APP).splitlines()
    check(len(p)==1 and p[0].startswith('package:'),p)
    return p[0][8:]
def verify(p):
    check(sh('sha256sum '+shlex.quote(path())).split()[0]==digest(p),'hash mismatch')
def install(p):
    say(run('install','-r',str(p)))
    verify(p); say('verified '+digest(p))
def thermal():
    raw=sh("dumpsys battery | grep temperature; dumpsys thermalservice | grep -m1 'Thermal Status'")
    t,s=[int(l.split()[-1]) for l in raw.splitlines()]
    check(t<=380,("temperature",t))
    return t,s
def wait_cool():
    while True:
        t,s=thermal()
        if t<=380 and s==0: return t,s
        say(('waiting for cooling',t,s))
        time.sleep(10)
def state(k):
    sp.run(['bash',str(O/'scripts/phone-state.sh'),str(O/f'b-phone-as-{k}.txt')],check=True)
def inspect(d,r,n,pulse,full=True):
    t=tables.raw(d,'player.log')
    if full:
        for k,w in [('renderer',r),('interval',str(n)),('graphics','Vulkan'),('pulse','off')]:
            values=set(re.findall(r'\[showcase\] '+k+r': ([^,\n]+)',t))
            check(values=={w},(k,w,values))
        check(set(re.findall(r'\[showcase\] drew (.+?):',t))=={'scene surfaces'},'scene')
        bad=read.shader_errors(t)+read.player_errors(t)
        check(not bad,bad[:1])
    return scan(t)

def scan(t):
    bad=re.search(r'^.*(?: [EF] Unity *:| Unity *: .*?(?:exception\b|shader|keyword)).*$',t,re.I|re.M)
    check(not bad,bad and bad[0])
    return t
def landscape(t):
    return set(re.findall(r'\[showcase\] drawable: (\S+)',t))=={'2340x1080'}

class CoolingNeeded(Exception): pass
def launch(d,r,n,pulse,mode):
    time.sleep(2)
    for k,v in [('accelerometer_rotation',0),('user_rotation',1)]:
        sh(f'settings put system {k} {v}')
        time.sleep(2)
    if save(d,'rotation','settings get system user_rotation')!='1': return 'rotation'
    check(not sh('pidof '+APP+' || true'),'another session is running')
    verify(apk)
    before=wait_cool(); say((d.name,'start',before))
    check('mDreamingLockscreen=true' not in sh('dumpsys window'),'locked')
    args=f'-renderer {r} -pulse 0 -interval {n}' + (' -wake '+mode if mode else '')
    activity=sh('cmd package resolve-activity --brief '+APP).splitlines()[-1]
    check(activity.startswith(APP+'/'),activity)
    log=(d/'player.log').open('wb')
    proc=sp.Popen(adb+['logcat','-v','epoch','-T','1'],stdout=log,stderr=sp.STDOUT)
    started=False
    try:
        time.sleep(.3)
        response=save(d,'launch',f'am start -W -n {activity} -e unity '+shlex.quote(args))
        check('Status: ok' in response and 'Error' not in response,response)
        pid=sh('pidof '+APP); check(pid.isdigit(),pid)
        started=True
        for i in range(60):
            time.sleep(.25)
            if '[showcase] drew ' in inspect(d,r,n,pulse,False): break
        t=inspect(d,r,n,pulse)
        check(re.findall(r'\[probe\] wake (.*)',t)==([mode+' seed 1522029'] if mode else []),'wake readback')
        if not landscape(t): return 'portrait or missing drawable'
        cursor=0
        def monitor():
            check(proc.poll() is None,'logcat ended')
            nonlocal cursor
            check(sh('pidof '+APP+' || true')==pid,'player exited')
            temp,status=thermal()
            if temp>380 or status:
                say(('thermal excursion',temp,status))
                raise CoolingNeeded()
            with (d/'player.log').open('rb') as stream:
                stream.seek(cursor)
                chunk=stream.read()
                cursor+=chunk.rfind(b'\n')+1
                return scan(chunk.decode(errors='replace'))
        if not pulse:
            for i in range(8):
                time.sleep(1); monitor()
        layers=save(d,'layers','dumpsys SurfaceFlinger --list')
        layer=next((x for x in layers.splitlines() if APP in x and '(BLAST)' in x and 'SurfaceView' in x),'')
        latency='dumpsys SurfaceFlinger --latency '+shlex.quote(layer) if layer else 'echo unavailable'
        if pulse:
            sf='dumpsys SurfaceFlinger --timestats '
            sh(sf+'-enable; '+sf+'-clear')
            try:
                deadline=time.monotonic()+300
                with (d/'votes').open('w') as f:
                    while time.monotonic()<deadline:
                        print(sh('echo poll $(date +%s.%N); '+sf+'-dump --maxlayers 8'),file=f,flush=True)
                        if '[probe] complete' in monitor(): break
                        time.sleep(.2)
            finally: sh(sf+'-disable')
        else:
            save(d,'hz','getconf CLK_TCK || echo 100')
            snapshot=f'date +%s.%N; cat /proc/{pid}/stat; cat /proc/{pid}/task/*/stat 2>&1; true'
            sf='dumpsys SurfaceFlinger --timestats '
            save(d,'system-start',f'dumpsys gfxinfo {APP}; cat /sys/class/kgsl/kgsl-3d0/{{gpubusy,gpu_busy_percentage}} 2>&1; true')
            sh(sf+'-enable; '+sf+'-clear')
            try:
                begin=time.monotonic()
                save(d,'start',snapshot)
                for i in range(24):
                    time.sleep(max(0,begin+i+1-time.monotonic())); monitor()
                time.sleep(max(0,begin+25-time.monotonic()))
                save(d,'end',snapshot)
                save(d,'sf',sf+'-dump --maxlayers 8')
            finally: sh(sf+'-disable')
            save(d,'latency',latency)
            save(d,'system-end',f'dumpsys gfxinfo {APP}; cat /sys/class/kgsl/kgsl-3d0/{{gpubusy,gpu_busy_percentage}} 2>&1; true')
        check(sh('pidof '+APP)==pid,'player exited')
        verify(apk)
    finally:
        proc.terminate(); proc.wait(); log.close()
        if started and sh('pidof '+APP+' || true')==pid: sh('am force-stop '+APP)
        after=thermal(); say((d.name,'end',after))
    t=inspect(d,r,n,pulse)
    if mode.startswith('boost'):
        targets=set(re.findall(r'\[probe\] target (\d+)',t))
        check(targets==({'3600','60'} if pulse else {'3600'}),'target readback')
    if not landscape(t): return 'orientation'
    if after[0]>380 or after[1]: return 'thermal'
    if read.touched(t): return read.touched(t)
    try:
        if pulse: tables.delay(d,n)
        else:
            row=tables.cost(d,n); say(row)
            if n==1 and row['display']<50: return 'low display rate'
    except (AssertionError,IndexError,ValueError) as e: return 'invalid window or pairs '+repr(e)
def position(name,r,n,mode=""):
    if name in dict(l.split() for l in (O/'b-accepted').read_text().splitlines()): return
    for attempt in range(3):
        if (O/'logs'/f'{name}-{attempt}').exists(): continue
        d=O/'logs'/f'{name}-{attempt}'; d.mkdir()
        wait_cool()
        try:
            why=launch(d,r,n,mode in ('delay','boost'),mode)
        except CoolingNeeded:
            inspect(d,r,n,False)
            wait_cool()
            why='thermal' 
        verify(apk)
        if not why:
            with (O/'b-accepted').open('a') as f: print(name,d.name,file=f)
            return
        say(('invalid',d.name,why))
    raise RuntimeError('retakes exhausted')
def main():
    global apk
    check(__debug__,'enable Python assertions')
    builds=[O/'apks'/f'{arm}.apk' for arm in 'ab']
    for p in builds:
        check(digest(p)==p.with_suffix('.sha256').read_text().split()[0],'probe hash')
    check(digest(builds[0])!=digest(builds[1]),'identical builds')
    check(not old.exists() and not (O/'b-accepted').exists(),'fresh session required')
    check(digest(builds[1])=='25c621e697b557340eb771b172e3e84c21d88d4e6ba7a7f5ca08696cc0446039','B')
    check(digest(O/'RULES.md')=='5761a25f75949506b68c4e9e057c3fbae5d7b5dc037f9dc22ea512ef3e56d731','rules')
    say('Part 3 APK B only. Boost closed without a valid result. Delay 1 then 60, cost 1 then 60. See b-accepted.')
    check(run('get-state').strip()==b'device','device')
    state('found')
    check(not sh('pidof '+APP+' || true'),'another session is running')
    run('pull',path(),str(old))
    verify(old); say("saved and verified "+digest(old)); thermal()
    (O/'apks/b-as-found.sha256').write_text(digest(old)+'  b-as-found.apk\n')
    (O/'b-accepted').touch()
    say('RULES sha256 '+digest(O/'RULES.md'))
    keys=['system accelerometer_rotation','system user_rotation','global stay_on_while_plugged_in']
    values=[sh('settings get '+k) for k in keys]
    asleep='mWakefulness=Awake' not in sh('dumpsys power')
    locked='mDreamingLockscreen=true' in sh('dumpsys window')
    changed=False
    try:
        if asleep: sh('input keyevent KEYCODE_WAKEUP')
        if locked: sh('wm dismiss-keyguard'); time.sleep(1)
        check('mDreamingLockscreen=true' not in sh('dumpsys window'),'credential lock')
        for k,v in zip(keys,['0','1','15']):
            sh('settings put '+k+' '+v); time.sleep(2)
        check([sh('settings get '+k) for k in keys]==['0','1','15'],'settings')
        changed=True
        apk=builds[1]
        install(apk)
        for n in [1,60]: position(f'b-delay-{n}','painter',n,'delay')
        for n in [1,60]: position(f'b-cost-{n}','painter',n)
    finally:
        try:
            if changed: install(old)
        finally:
            for k,v in zip(keys,values):
                sh('settings delete '+k if v=='null' else 'settings put '+k+' '+v)
            if locked or asleep: sh('input keyevent KEYCODE_SLEEP')
            if locked and not asleep: time.sleep(1); sh('input keyevent KEYCODE_WAKEUP')
            time.sleep(1); state('left')
            verify(old)
            check([sh('settings get '+k) for k in keys]==values,'restore settings')
            check(('mWakefulness=Awake' not in sh('dumpsys power'))==asleep,'restore power')
            check(('mDreamingLockscreen=true' in sh('dumpsys window'))==locked,'restore lock')
            say(('restored',values,asleep,locked,thermal()))
if __name__=='__main__': main()
