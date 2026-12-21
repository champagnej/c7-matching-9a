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
assert sha256((HERE/"base.json").read_bytes()).hexdigest()=="ceab2547fba4944323015776b8a91c7f21edbea6c9d9956b5bab3df6d2f65edd"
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
books=v4.revised_books(doc,v4.private(doc['auxiliary'],frames,plan['private']),sides,need,plan['custom'])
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
