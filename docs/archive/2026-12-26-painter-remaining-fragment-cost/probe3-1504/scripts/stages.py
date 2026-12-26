"""Compare the dumped GLES text of programs. usage: stages.py"""
import difflib, os, re
L = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def stages(p):
    s = open(p, errors='replace').read(); i = s.index('#ifdef FRAGMENT'); return s[:i], s[i:]
new = lambda n: stages(f'{L}/gles/{n}.glsl')
base = lambda n: stages(f'{L}/logs/gles-player0/{n}.glsl')
xc = lambda n: stages(f'{L}/../../2026-12-24-painter-run-programs/probe2-1504/gles/{n}.glsl')
print('P in this player against the unmodified tree 67fbd84f (vertex equal, fragment equal):')
for n in ('UnlitOverlay-P-solid', 'UnlitOverlay-P-solid-box', 'UnlitOverlay-P-gradient', 'UnlitOverlay-P-gradient-box',
          'UnlitOverlay-P-stroke', 'Text-P-text', 'Text-P-text-box'):
    a, b = new(n), base(n); print('  ', n, a[0] == b[0], a[1] == b[1])
print("PORT against probe 2's XC programs:")
for a, b in (('UnlitOverlay-PORT-solid', 'UnlitOverlay-DE-solid'), ('UnlitOverlay-PORT-stroke', 'UnlitOverlay-DE-stroke'), ('Text-PORT-text', 'Text-DE')):
    x, y = new(a), xc(b); print('  ', a, x[0] == y[0], x[1] == y[1])
def show(a, b):
    print(f'\n### fragment, {a} -> {b}')
    x, y = new(a)[1], new(b)[1]
    print('\n'.join(l for l in difflib.unified_diff(x.split('\n'), y.split('\n'), n=0, lineterm='') if not l.startswith(('---', '+++', '@@'))) or 'identical')
for a, b in (('UnlitOverlay-P-solid', 'UnlitOverlay-RAMP-solid'), ('UnlitOverlay-RAMP-solid', 'UnlitOverlay-PORT-solid'),
             ('UnlitOverlay-P-solid', 'UnlitOverlay-RADSEL-solid'), ('UnlitOverlay-P-solid', 'UnlitOverlay-LAYOUT-solid'), ('Text-P-text', 'Text-RAMP-text')): show(a, b)
print('\n### fragment stage of each program: statements, uniform buffer read, samples, branches, inputs read; vertex outputs')
for f in sorted(os.listdir(L + '/gles')):
    v, g = new(f[:-5]); b = g[g.index('void main()'):]
    print(f'{f[:-5]:34} stmts {b.count(";"):3}  ubo {"yes" if "_DsGlobals" in b else "no ":3}  samples {len(re.findall(r"texture(?:Lod)?[(]", b))}  '
          f'if {len(re.findall(r"if ?[(]", b))}  inputs {len(re.findall(r"^layout.* in ", g, re.M))}  outputs {len(re.findall(r"^layout[(]location.* out ", v, re.M))}')
for n in ('Text-P-text', 'UnlitOverlay-WQ-square', 'UnlitOverlay-K-solid'):
    g = new(n)[1]; print(f'\n### {n}\n' + g[g.index('void main()'):])
