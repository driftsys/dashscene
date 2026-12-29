"""One complete serial-bound session after a successful build."""
import hashlib, re, shlex, subprocess as sp, time, sys
sys.dont_write_bytecode=True
import read,tables
O=tables.O
APP=read.APP
adb=['<android-sdk>/platform-tools/adb','-s','<device-serial>']
apk=O/'apks/unity-probe-1522.apk'
old=O/'apks/as-found.apk'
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
    check(t<=380,raw)
    return t,s
def state(k):
    sp.run(['bash',str(O/'scripts/phone-state.sh'),str(O/f'phone-as-{k}.txt')],check=True)
def inspect(d,r,n,pulse,full=True):
    t=tables.raw(d,'player.log')
    if full:
        for k,w in [('renderer',r),('interval',str(n)),('graphics','Vulkan'),('pulse','every 4 s' if pulse else 'off')]:
            values=set(re.findall(r'\[showcase\] '+k+r': ([^,\n]+)',t))
            check(values=={w},(k,w,values))
        check(set(re.findall(r'\[showcase\] drew (.+?):',t))=={'scene surfaces'},'scene')
        bad=read.shader_errors(t)+read.player_errors(t)
        check(not bad,bad[:1])
    bad=re.search(r'^.*(?: [EF] Unity *:| Unity *: .*?(?:exception\b|shader|keyword)).*$',t,re.I|re.M)
    check(not bad,bad and bad[0])
    return t
def launch(d,r,n,pulse,picture):
    time.sleep(2)
    for k,v in [('accelerometer_rotation',0),('user_rotation',1)]:
        sh(f'settings put system {k} {v}')
        time.sleep(2)
    check(save(d,'rotation','settings get system user_rotation')=='1','rotation')
    verify(apk)
    before=thermal(); say((d.name,'start',before))
    check(before[1]==0,'thermal before start')
    check('mDreamingLockscreen=true' not in sh('dumpsys window'),'locked')
    args=f'-renderer {r} -pulse {pulse} -interval {n}'
    activity=sh('cmd package resolve-activity --brief '+APP).splitlines()[-1]
    check(activity.startswith(APP+'/'),activity)
    log=(d/'player.log').open('wb')
    proc=sp.Popen(adb+['logcat','-v','epoch','-T','1'],stdout=log,stderr=sp.STDOUT)
    started=False
    try:
        time.sleep(.3)
        response=save(d,'launch',f'am start -W -n {activity} -e unity '+shlex.quote(args))
        check('Status: ok' in response and 'Error' not in response,response)
        started=True
        pid=sh('pidof '+APP); check(pid.isdigit(),pid)
        for i in range(60):
            time.sleep(.25)
            if '[showcase] drew ' in inspect(d,r,n,pulse,False): break
        check('[showcase] drawable: 2340x1080' in inspect(d,r,n,pulse),'rotation lost')
        def monitor():
            check(proc.poll() is None,'logcat ended')
            thermal()
            return inspect(d,r,n,pulse,False)
        if not pulse:
            for i in range(8):
                time.sleep(1); monitor()
        layers=save(d,'layers','dumpsys SurfaceFlinger --list')
        layer=next((x for x in layers.splitlines() if APP in x and '(BLAST)' in x and 'SurfaceView' in x),'')
        latency='dumpsys SurfaceFlinger --latency '+shlex.quote(layer) if layer else 'echo unavailable'
        if pulse:
            save(d,'clock-start','dumpsys gfxinfo '+APP)
            deadline=time.monotonic()+110
            with (d/'latency').open('w') as f:
                while time.monotonic()<deadline:
                    print(sh('echo clock $(date +%s.%N) $(cut -d" " -f1 /proc/uptime) $(date +%s.%N); '+latency),file=f,flush=True)
                    if monitor().count('[probe] render ')>=20:
                        time.sleep(.3); print(sh(latency),file=f); break
                    time.sleep(.45)
            save(d,'clock-end','dumpsys gfxinfo '+APP)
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
            if picture:
                save(d,'picture-before','date +%s.%N')
                (O/'pictures'/(d.name+'.png')).write_bytes(run('exec-out','screencap','-p'))
                save(d,'picture-after','date +%s.%N'); time.sleep(1)
        check(sh('pidof '+APP)==pid,'player exited')
        verify(apk)
    finally:
        proc.terminate(); proc.wait(); log.close()
        if started: sh('am force-stop '+APP)
        after=thermal(); say((d.name,'end',after))
    t=inspect(d,r,n,pulse)
    if after[1]: return 'thermal'
    if read.touched(t): return read.touched(t)
    try:
        if pulse: tables.delay(d)
        else:
            row=tables.cost(d); say(row)
            if n==1 and row['display']<50: return 'low display rate'
    except (AssertionError,IndexError,ValueError) as e: return 'invalid window or pairs '+repr(e)
def position(name,r,n,pulse=0,picture=False):
    if name in dict(l.split() for l in (O/'accepted').read_text().splitlines()): return
    for attempt in range(3):
        if (O/'logs'/f'{name}-{attempt}').exists(): continue
        d=O/'logs'/f'{name}-{attempt}'; d.mkdir()
        for i in range(30):
            if thermal()[1]==0: break
            time.sleep(10)
        why=launch(d,r,n,pulse,picture)
        if not why:
            with (O/'accepted').open('a') as f: print(name,d.name,file=f)
            return
        say(('invalid',d.name,why))
    raise RuntimeError('retakes exhausted')
def main():
    check(apk.exists() and old.exists(),'need new build and fresh backup destination')
    check(digest(apk)==(O/'apk.sha256').read_text().split()[0],'probe hash')
    check(run('get-state').strip()==b'device','device')
    state('resume')
    check(not sh('pidof '+APP+' || true'),'another session is running')
    verify(old)
    (O/'apks/as-found.sha256').write_text(digest(old)+'  as-found.apk\n')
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
        changed=True; install(apk)
        arms=[('painter',1),('painter',60),('none',1),('none',60)]
        for i in range(1,7):
            for r,n in arms[::1 if i%2 else -1]:
                position(f'r{i}-{r}-{n}',r,n,0,i==1 and r=='painter')
        for n in [1,60]: position(f'delay-{n}','painter',n,4)
    finally:
        try:
            if changed: install(old)
        finally:
            for k,v in zip(keys,values):
                sh('settings delete '+k if v=='null' else 'settings put '+k+' '+v)
            if locked or asleep: sh('input keyevent KEYCODE_SLEEP')
            if locked and not asleep: time.sleep(1); sh('input keyevent KEYCODE_WAKEUP')
            time.sleep(1); state('left')
if __name__=='__main__': main()
