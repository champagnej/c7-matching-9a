"""Load base geometry, including the v5 right-row substitutions."""
import os
import sys
import json
from collections import Counter, defaultdict
from pathlib import Path
from itertools import product
from math import prod
from hashlib import sha256
from importlib.util import module_from_spec, spec_from_file_location

if not __debug__:
    raise RuntimeError("Run with assertions enabled")

for key in ("OMP_NUM_THREADS","OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","NUMEXPR_NUM_THREADS","BLIS_NUM_THREADS"):
    os.environ[key]="1"

HERE=Path(__file__).resolve().parent
ROOT=CHECK=Path.cwd()
assert (ROOT/'rowvariations.py').is_file(), 'Run in the patched C7 directory'
sys.path.insert(0,str(ROOT/"matching"))
sys.path.insert(0,str(ROOT))
os.chdir(ROOT)
spec=spec_from_file_location("v4_bilateral",CHECK/"matching/bilateral.py")
v4=module_from_spec(spec)
spec.loader.exec_module(v4)
import matching.search as sc
from leafdag import refined

def read(path):
    return json.loads(path.read_bytes())

plan=read(HERE/"base.json")
assert sha256((HERE/"base.json").read_bytes()).hexdigest()=="c678b5f20d1df7fb5b68497ec36bde7343bc787ae94c5a13f607d76dd989cd03"
Z=v4.PROB
assert (v4.G,Z,v4.DEN)==(10**45,10**42,10**30)
types=v4.TYPES
pools=[k for k,a in types if not a]
index={t:i for i,t in enumerate(types)}
doc=v4.inputs()
prepared=v4.prepare(doc,True)
_,_,_,g,markers,sides=prepared
edits=read(ROOT/"matching/slots.json")
rows=sc.Rows(doc,prepared,edits,read(ROOT/"matching/labels-plan.json"))
size=len(rows.classes)
specs,need=v4.decode(plan)
paired=v4.coupled_rows(plan,need)
closed=v4.closed_tables(doc,plan)
need.update(w for j,w in closed.values())
frames=refined(plan,v4.joint_frames(doc,plan))
import rule
from raw import list_books
folded=rule.joinframes(v4.private(doc['auxiliary'],frames,plan['private']),plan)
from privaterule import private_pair
import tiles
for k,expr in enumerate(plan['private'],19):
    folded[k]=tiles.revised(doc['auxiliary'],frames,expr,'YD' if k<34 else 'AX',private_pair)
    e,b=folded[k]
    folded[k]=e,dict(b,**{'*':({},{0:1},{},{})})
custom=[(s,W) for s,W in plan['custom'] if any(set(w)&set('JK') for w in W)]
ordinary=[(s,W) for s,W in plan['custom'] if not any(set(w)&set('JK') for w in W)]
assert len({tuple(s) for s,W in plan['custom']})==len(plan['custom'])
books=v4.revised_books(doc,folded,sides,need,ordinary)
for dims,W in custom:
    sh=tuple(dims)
    assert len(sh) in (3,4) and sh in need and W
    assert all(len(w)==len(sh) and all(c in 'ABDFHNVWXYZJK' or (c=='*' and k>18) for c,k in zip(w,sh)) for w in W)
    books.update(list_books(folded,{len(sh):W},{sh}))
import nested
nested.build(books,plan,folded)
value=v4.substitute(g,closed,books)
weights=[v4.times(*(value(s,t) for s,t in enumerate(rr))) for rr,_,_ in rows.right]
from rowvariations import primary_inputs
rd,ids,_,pairs=primary_inputs(doc,edits,plan,False,paired)
right=v4.blocks(rd,g,markers,[],specs,ids,False,value=value,paired=pairs)
left=v4.blocks(doc,g,markers,edits,specs,plan["left"],True,plan["order"],value)
policy=[]
for key in ('left','tags'):
    for group in rows.classes:
        ident,={plan[key][i][j] for i,j in group}
        policy.append(ident)
offers={c for c in range(size) if specs[policy[c]][0]}
conflicts=list(sc.contacts(g,rows.right))
assert len(conflicts)==11766
local={}
for c in sorted(set(range(size))-offers):
    members=rows.classes[c]
    alone=[i for i,j in members if len(rows.code[i])==1]
    partners={rows.code[i][1-j] for i,j in members if len(rows.code[i])==2}
    if len(alone)!=1 or len(partners)!=1 or not partners<=offers:continue
    h,=partners
    i,=alone
    s,={rows.right[r][2][j][0] for r,j in rows.classes[h]}
    u=rows.right[i][0][s]
    while g.ops[u][0]=='x':u=g.ops[u][1]
    if g.ops[u][0]=='*' and g.width[u]>=rows.width[h]:
        local[c]=(h,i,s)
assert all(len(set(group)&set(local))<=1 for group in rows.code)
