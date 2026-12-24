import sys
t=open(sys.argv[1]).read()
if sys.argv[2]=='swap':
    i=t.index('void main()',t.index('#ifdef FRAGMENT')); t=t[:i]+t[i:].replace('vs_TEXCOORD6','@').replace('vs_TEXCOORD7','vs_TEXCOORD6').replace('@','vs_TEXCOORD7')
else:
    a='u_xlat0.x = u_xlat0.x * vs_TEXCOORD4;\n        SV_Target0.w = u_xlat0.x * vs_TEXCOORD6.w;'
    assert t.count(a)==1,t.count(a)
    t=t.replace(a,'SV_Target0.w = u_xlat0.x * (vs_TEXCOORD4 * vs_TEXCOORD6.w);')
open(sys.argv[3],'w').write(t)
