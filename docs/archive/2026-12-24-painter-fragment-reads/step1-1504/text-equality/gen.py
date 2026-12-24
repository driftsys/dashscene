"""gen.py <before.glsl> <after.glsl> <out.cpp>: both texts as C++, in one namespace per stage."""
import re
import sys

DECL = r'^(vec[234]|ivec[234]|uvec[234]|bvec[234]|float|int|uint|bool) \w+(\[\d+\])?;$'


def conv(text, name):
    head, body = text.split('void main()', 1)
    body = body[:body.rindex('return;')] + 'return;\n}\n'
    decl, ins, outs = [], [], []
    for line in head.split('\n'):
        m = re.match(r'^(?:layout\(location = \d+\) )?(?:flat )?(in|out) (?:highp |mediump |lowp )?\s*(\w+) (\w+);', line)
        if m:
            (ins if m[1] == 'in' else outs).append((m[2], m[3]))
        elif re.match(DECL, line):
            decl.append(line)
        elif re.match(r'^(mediump|lowp|highp) (\w+) (\w+);$', line):
            decl.append(re.sub(r'^\w+ ', '', line))
    io = '\n'.join('%s %s;' % x for x in ins + outs)
    code = 'namespace %s {\n%s\n%s\nvoid stage_main()%s}\n' % (name, io, '\n'.join(decl), body)
    return re.sub(r'(?<![\w.])(\d+\.\d+(?:e[-+]\d+)?)', r'\1f', code), ins, outs


out, info = ['#include "glsl.h"'], {}
for ns, path in (('B', sys.argv[1]), ('A', sys.argv[2])):
    text = open(path).read()
    at = text.index('#ifdef FRAGMENT')
    for which, part in (('V', text[:at]), ('F', text[at:])):
        code, ins, outs = conv(part, ns + which)
        out.append(code)
        info[ns + which] = (ins, outs)

run = ['void run_all(vec4&rb,vec4&ra,vec4&pb,vec4&pa){']
for ns in 'BA':
    for _, name in info[ns + 'V'][0]:
        run.append(' %sV::%s=%s;' % (ns, name, 'h_pos' if 'POSITION' in name else 'h_other'))
    run.append(' %sV::stage_main(); p%s=gl_Position;' % (ns, ns.lower()))
    written = {name for _, name in info[ns + 'V'][1]}
    for _, name in info[ns + 'F'][0]:
        if name in ('vs_TEXCOORD0', 'vs_TEXCOORD1'):
            run.append(' %sF::%s=h_%s;' % (ns, name, name))
        else:
            assert name in written, (ns, name, written)
            run.append(' %sF::%s=%sV::%s;' % (ns, name, ns, name))
    run.append(' %sF::stage_main(); r%s=%sF::SV_Target0;' % (ns, ns.lower(), ns))
run.append('}\n#include "harness.h"\n')
open(sys.argv[3], 'w').write('\n'.join(out + run))
