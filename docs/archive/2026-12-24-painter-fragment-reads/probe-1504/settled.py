# settled screenshots of layout and surfaces: a b c, then a again
import sys; sys.argv=['x','shots']
src=open(sys.path[0]+'/drive.py').read(); src=src[:src.index("if mode=='shots':")].replace("else f'{L}/shots'","else f'{L}/shots-settled'")
__file__=sys.path[0]+'/drive.py'; exec(src)
launch('a')
for d in (0,2):
    for n,a in (('a','a'),('b','b'),('c','c'),('a2','a')):
        goto(d,ARMS.index(a),1,1 if n!='a2' else -1); time.sleep(7); check()
        open(f'{OUT}/{DOCS[d].split()[1]}-{n}.png','wb').write(adb('exec-out','screencap','-p'))
finish()
