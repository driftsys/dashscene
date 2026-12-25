"""p1504 driver. usage: drive.py shots | round <n> <fwd|back> [docs] [arms]
One launch per round; arms are switched inside the player by key (N next, B back).
A reading is refused unless every line of it names the wanted arm, renderer,
material keyword, document and 2340x1080."""
import subprocess as sp,sys,time,re,os,hashlib
ADB='<android-sdk>/platform-tools/adb'; S='11181FDD4002MY'
P='com.driftsys.dashscene.showcase'; L=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APK=os.environ.get('APK',L+'/apks/player3.apk')
ARMS=os.environ.get('ARMS','a a0 d e de dc ec xc xc2 xf xg k kx kg canvas none').split()
# What the drawn materials must carry, arm by arm: keywords on every one of them.
WANT={'a':'','a0':'MEDIUM','d':'LEAN','e':'KIND','de':'KIND+LEAN','xc':'KIND+LEAN','xc2':'KIND+LEAN','xf':'KIND+LEAN','k':'CONST','kx':'CONST+KIND+LEAN','xg':'KIND+LEAN','kg':'CONST+KIND+LEAN','dc':'LEAN','ec':'KIND'}
# The clip programs the drawn materials must carry on a scene that has clips.
CLIPS={'a':{'LOOP'},'e':{'LOOP'},'de':{'LOOP'},'ec':{'NOCLIP','CLIP1'},'xc':{'NOCLIP','CLIP1'},'xc2':{'NOCLIP','LOOP'}}
def matches(arm,mat,doc):
    if arm in('canvas','none'): return mat=='-'
    n,every,some=mat.split(':')
    if arm in CLIPS and {w for w in some.split('+') if w in('NOCLIP','CLIP1','LOOP')}!=(CLIPS[arm] if doc in('scene surfaces','scene typography') else {'NOCLIP'}): return False
    fine=any(w in some for w in('SQUARE','LINEAR','RING','RADIAL','ANGULAR','DIAMOND'))
    if every!=WANT[arm] or int(n)<1: return False
    if arm in('e','de') and (fine or 'CLIP1' in some): return False
    if ('RING' in some or 'RADIAL' in some) and arm not in('xg','kg'): return False
    return not(arm in('xc','xc2','ec','dc') and fine)
DOCS=['scene surfaces','scene typography','scene layout','diag S1','diag RR1','diag G1','diag A6']
WIN=5 # first dropped, four kept
def adb(*a,**k): return sp.run([ADB,'-s',S,*a],capture_output=True,**k).stdout
def sh(c): return adb('shell',c).decode(errors='replace').replace('\r','').strip()
def say(m):
    print(m,flush=True); open(OUT+'/run.log','a').write(m+'\n')
def text(): return open(LOG,errors='replace').read().replace('\r','')
def wait(pred,t,what):
    e=time.time()+t
    while time.time()<e:
        r=pred(text())
        if r: return r
        time.sleep(.3)
    print('TIMEOUT',what,file=sys.stderr); sys.exit(3)
def key(k): sh(f'input keyevent {k}')
def launch(arm):
    sh(f'am force-stop {P}')
    want=hashlib.sha256(open(APK,'rb').read()).hexdigest()
    dev=sh(f'sha256sum $(pm path {P} | sed s/^package://)').split()
    if not dev or dev[0]!=want:
        adb('install','-r',APK); dev=sh(f'sha256sum $(pm path {P} | sed s/^package://)').split()
    if not dev or dev[0]!=want: sys.exit(f'HASH MISMATCH {dev} {want}')
    sh('input keyevent KEYCODE_WAKEUP; wm dismiss-keyguard; wm size reset'); time.sleep(3)
    sh('settings put system accelerometer_rotation 0; settings put system user_rotation 1'); time.sleep(1)
    adb('logcat','-G','16M'); adb('logcat','-c')
    global lc; lc=sp.Popen([ADB,'-s',S,'shell','-tt','logcat -v epoch -s Unity'],stdin=sp.DEVNULL,stdout=open(LOG,'wb'))
    act=sh(f'cmd package resolve-activity --brief {P}').split('\n')[-1]
    sh(f"am start -n {act} -e unity '-renderer painter -pulse 0 -probe {arm}'")
    wait(lambda t:f'[probe] launch argument {arm},' in t,40,'launch readback'); time.sleep(6)
    t=text()
    if '[showcase] pulse: off' not in t: sys.exit('PULSE')
    say(f'== launch {arm} hash {want[:12]} {time.strftime("%H:%M:%S")} temp {sh("dumpsys battery | grep temperature")} rot {sh("settings get system user_rotation")} {sh("wm size")}')
cur=[0,0]
def sync():
    t=text(); d=t.split('[showcase] drew ')[-1]; cur[0]=[d.startswith(x+':') for x in DOCS].index(True)
    cur[1]=ARMS.index(t.split('[probe] arm: ')[-1].split('\n')[0].strip())
def step(k,mark):
    n=text().count(mark)
    for _ in range(5):
        key(k); e=time.time()+4
        while time.time()<e:
            if text().count(mark)>n: time.sleep(1); return sync()
            time.sleep(.2)
        say(f'   key {k} had no effect, sent again')
    sys.exit('KEY')
def goto(d,a,sd,sa):
    sync()
    while cur[0]!=d: step(93 if sd>0 else 92,'[showcase] drew ')
    while cur[1]!=a: step(42 if sa>0 else 30,'[probe] arm:')
def check():
    t=text(); w=DOCS[cur[0]]; a=ARMS[cur[1]]
    got=t.split('[probe] arm: ')[-1].split('\n')[0].strip(); drew=t.split('[showcase] drew ')[-1].split('\n')[0]
    if got!=a or not drew.startswith(w+':'): sys.exit(f'STATE want {w}/{a} got {drew}/{got}')
    bad=[x for x in re.findall(r' E Unity.*',t) if "keyword DS_HAS_STROKES doesn't exist" not in x and len(x.split(': ',1)[-1].strip())>0 and not re.search(r': (UnityEngine|Driftsys|System|#|\(Filename)',x)]
    if bad: sys.exit('PLAYER ERROR '+bad[0][:200])
    return drew
def read():
    d,a=DOCS[cur[0]],ARMS[cur[1]]; drew=check(); start=len(text())
    pat=re.compile(r'gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.]+) p50 ([\d.]+) p95 \S+ max \S+ ms, unread (\d+) \| arm (\S+), renderer (\S+), materials (\S+)')
    m=wait(lambda t:(lambda x:x if len(x)>=WIN else None)(pat.findall(t[start:])),90,f'windows {d} {a}')[:WIN]
    ren=a if a in('canvas','none') else 'painter'
    for x in m:
        if (x[0],x[1],x[6],x[7])!=(d,'2340x1080',a,ren) or not matches(a,x[8],d): sys.exit(f'REFUSED want {d} {a} got {x}')
    check(); k=[float(x[3]) for x in m[1:]]
    say(f'{RND}|{d}|{a}|{sum(k)/len(k):.3f}|{min(k):.3f}|{max(k):.3f}|{len(k)}|unread {sum(int(x[5]) for x in m[1:])}/{sum(int(x[2])+int(x[5]) for x in m[1:])}|{m[0][8]}|p50 {" ".join(x[4] for x in m[1:])}|{drew[:60]}')
def finish():
    lc.terminate(); sh(f'am force-stop {P}'); say('== done '+time.strftime('%H:%M:%S')+' '+sh('dumpsys battery | grep temperature'))
mode=sys.argv[1]
RND=sys.argv[2] if mode=='round' else 'shots'
OUT=f'{L}/raw/r{RND}' if mode=='round' else f'{L}/'+os.environ.get('SHOTS','shots'); os.makedirs(OUT,exist_ok=True); LOG=OUT+f'/player-{sys.argv[4]}.log' if mode=='round' else OUT+'/player.log'
if mode=='shots':
    launch(ARMS[0])
    for d in range(3):
        for a in range(len(ARMS)):
            if ARMS[a] not in('xc','xc2'): continue
            goto(d,a,1,1); time.sleep(float(os.environ.get('REST','4'))); check()
            open(f'{OUT}/{DOCS[d].split()[1]}-{ARMS[a]}.png','wb').write(adb('exec-out','screencap','-p'))
    finish()
else:
    back=sys.argv[3]=='back'; s=-1 if back else 1
    keep=sys.argv[4].split(',') if len(sys.argv)>4 else None
    arms=sys.argv[5].split(',') if len(sys.argv)>5 else None
    first=ARMS[-1] if back else ARMS[0]; launch(first); cur[1]=ARMS.index(first)
    ds=list(range(len(DOCS)))[::s]; as_=list(range(len(ARMS)))[::s]
    for d in ds:
        if keep and DOCS[d].split()[1] not in keep: continue
        for a in as_:
            n=ARMS[a]
            if arms:
                if n not in arms: continue
            elif n in('dc','ec') and d>2: continue # no clip in the documents: the same programs as d and e
            goto(d,a,s,s); read()
    finish()
