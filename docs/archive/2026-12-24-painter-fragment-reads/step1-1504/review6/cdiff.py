import re,difflib
R='docs/archive/2026-12-24-painter-fragment-reads/step1-1504/gles/'
def frag(p,kind):
    t=open(R+p).read(); i=t.index('#ifdef FRAGMENT'); t=t[i:] if kind=='f' else t[:i]
    # C: TC2 quad,3 corners,4 shade,(5 pivot),6 paint,7 row0,8 row1 ; AF: 2,3,4,5 paint,6,7
    return t
def norm(t,c):
    if c:
        t=re.sub(r'(vs_TEXCOORD)([678])',lambda m:m[1]+str(int(m[2])-1),t); t=t.replace('vs_TEXCOORD4.x','vs_TEXCOORD4')
    t=t.replace('u_xlat16_','u_xlat').replace('mediump ','').replace('highp ','')
    return [re.sub(r'\s+',' ',l.strip()) for l in t.splitlines()]
for s,ks in (('UnlitOverlay',('','-DS_HAS_CLIPS','-DS_HAS_STROKES','-DS_HAS_CLIPS-DS_HAS_STROKES')),('Text',('','-DS_HAS_CLIPS'))):
    for k in ks:
        for kind in 'f':
            a=norm(frag(f'probe-b-c/{s}-DASHSCENE_PROCEDURAL+DS_PROBE_C{k}.glsl',kind),1); b=norm(frag(f'arms/AFTER_FLOAT+{s}-DASHSCENE_PROCEDURAL{k}.glsl',kind),0)
            print('##',s,k,kind,len(a),len(b)); print('\n'.join(l for l in difflib.unified_diff(a,b,lineterm='',n=0) if not l.startswith(('---','+++','@@'))))
