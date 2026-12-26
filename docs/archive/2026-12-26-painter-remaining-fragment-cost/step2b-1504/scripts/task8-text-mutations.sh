#!/bin/bash
# Task 8's mutations that a cargo test sees. usage: task8-text-mutations.sh <worktree>
cd "$1" || exit 1
git diff --quiet || { echo "unstaged changes"; exit 1; }
run() { # name, test target
  cargo test -p package-gate --test "$2" 2>&1 | grep -A2 "panicked at" | grep -v "^--\|RUST_BACKTRACE" | cut -c1-330 | sed "s|^|[$1] |"
  [ "${PIPESTATUS[0]}" -eq 0 ] && echo "[$1] SURVIVED"
  git checkout -- unity justfile
}
j() { python3 - "$1" <<'PY'
import json,sys
p='unity/render-gate/stroke.json'; d=json.load(open(p))
root=d['document']['children'][0]['children'][0]
def find(n,name):
    if n.get('name')==name: return n
    for c in n.get('children',[]):
        f=find(c,name)
        if f: return f
N=lambda name: find(root,name)
exec(sys.argv[1])
json.dump(d,open(p,'w'),indent=2)
PY
UPDATE_GOLDENS=1 cargo test -q -p package-gate --test order_fixture the_stroke_fixture_is >/dev/null 2>&1; }
s() { python3 - "$@" <<'PY'
import sys
p,a,b=sys.argv[1:]; t=open(p).read(); assert t.count(a)==1,(a,t.count(a)); open(p,'w').write(t.replace(a,b))
PY
}
G=unity/render-gate/DashsceneRenderGate.cs; P=unity/com.driftsys.dashscene/Runtime/Engine/BrgPainter.cs
j "root['children']=[c for c in root['children'] if c['name']!='cover']"; run no-black-solid order_fixture
j "root['children'].insert(0, root['children'].pop(-2))"; run solid-below order_fixture
j "root['children']=[c for c in root['children'] if c['name']!='turned-7-half']"; run no-half-twin order_fixture
j "N('turned-7-half')['strokes'][0]['opacity']=1.0"; run half-is-opaque order_fixture
j "[c.update(strokeAlign='INSIDE') for c in root['children'] if c['name'].startswith('turned')]"; run one-alignment order_fixture
j "[N(k).update(rotation=3.14159265/4) for k in ('turned-7','turned-7-half')]"; run at-45 order_fixture
j "[N(k).update(strokeWeight=9) for k in ('turned-7','turned-7-half')]"; run no-hole order_fixture
j "N('pill')['cornerRadius']=60"; run small-radius order_fixture
j "N('thick')['strokeWeight']=15"; run thin-thick order_fixture
j "N('zero-width')['strokeWeight']=1"; run some-width order_fixture
j "N('zero-size')['absoluteBoundingBox']['width']=2"; run some-size order_fixture
j "N('inner-clip')['absoluteBoundingBox'].update(x=560,y=480,width=200,height=120)"; run box-cuts-nothing order_fixture
j "root['fills'][0]['color']['r']=0.2"; run grey-root order_fixture
j "N('thick')['absoluteBoundingBox']['x']=60"; run overlap order_fixture
j "N('thick')['strokes'][0]['color']['g']=0.5"; run not-white order_fixture
s unity/render-gate/stroke.json '"strokeWeight": 30' '"strokeWeight": 31'; run source-alone order_fixture
s justfile 'cp "${stroke}"' '# cp "${stroke}"'; run not-staged order_gate_claims
s $G 'private const int MostStrokeLevels = 1;' 'private const int MostStrokeLevels = 2;'; run limit-2 kind_set_keywords
s $G '                    JudgeStrokePictures("stroke-loop", "stroke-full");' ''; run no-compare kind_set_keywords
s $G '                JudgeStroke(StrokeTakes[_take]);' ''; run no-judge kind_set_keywords
s $G '? !BeginStroke()' '? true'; run no-phase kind_set_keywords
s $G 'new Take("stroke-full", "FullQuadStrokes",' 'new Take("stroke-full", "None",'; run no-full-take kind_set_keywords
s $G 'if (own == full || ' 'if ('; run no-identity-check kind_set_keywords
s $P 'run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip,' 'run.Clip,'; run pin-one-box single_instance_commands
git diff --stat
