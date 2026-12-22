"""Check all custom lists and variants. Reconstruct both terminal pairs from their leaves. Python standard library only.
Read the trial's inputs without importing any adapted replay or rule.py.
This script does not check the matching proof, weights or endpoint balances."""
import json,sys
from pathlib import Path
from itertools import product,combinations
from functools import cache
if not __debug__:raise RuntimeError('Enable assertions')
here=Path(__file__).resolve().parent
folder=Path(sys.argv[1]) if len(sys.argv)>1 else here
base=json.loads((folder/'base.json').read_bytes())
sched=json.loads((folder/'schedule.json').read_bytes())
ref=base['refinement'];nodes=list(ref['nodes'])
sets={**base['atoms'],**ref['additional']}
roots=[None]+[dict(r) for r in ref['roots']]
def node(p,q):
    nodes.append([p,q]);return len(nodes)-1
# Reconstruct from the last suffix back to a single unaltered entry.
@cache
def helper(k,short=False):
    if k==1:return roots[1]['A'],roots[1]['X']
    r=3 if k>=8 else 2 if k>=6 or short else 1
    j,b=helper(k-r,k-r==5)
    one,two,u,v={1:(0,2,5,5),2:(66,68,69,85),3:(122,124,121,146)}[r]
    return node((r-k,one),(j,u)),node((r-k,two),(b,v))
for k in range(2,10):
    roots[k]['J'],roots[k]['K']=helper(k)
# Compare every leaf using the literal 243 offsets on the torus.
@cache
def hood(x):
    return frozenset(sum(((x//7**j+delta)%7)*7**j for j,delta in enumerate(step))
                     for step in product((-1,0,1),repeat=5))
@cache
def cloud(name):
    a=sets[name]
    assert len(a)==len(set(a)) and all(0<=x<7**5 for x in a)
    assert all(hood(x).intersection(a)=={x} for x in a)
    return frozenset().union(*(hood(x) for x in a))
@cache
def shape(n):
    if n<0:return -n
    u=nodes[n]
    if type(u)==str:
        cloud(u)
        return 1
    (l,r),={(shape(i),shape(j)) for i,j in u}
    for (a,b),(c,d) in combinations(u,2):assert gap(a,c) or gap(b,d)
    return l+r
@cache
def gap(i,j):
    if min(i,j)<0:return False
    a=nodes[i];b=nodes[j]
    if type(a)==str:
        assert type(b)==str
        return cloud(a).isdisjoint(sets[b])
    assert type(b)!=str
    return all(gap(u,w) or gap(v,x) for u,v in a for w,x in b)
# Verify all edges advertised for both fresh labels.
for k in range(2,10):
    r=roots[k]
    for a,b in ['JH','JK','KV']:
        assert shape(r[a])==shape(r[b])==k and gap(r[a],r[b])
# Private coordinates use the original edge relation certified at every node
# by the main replays. Reconstruct that relation here as well.
flip=dict(zip('ABDFHNVWXYZ','DBAFVNHZYXW'))
@cache
def parse(s,tie):
    if s=='a':return roots[1]
    if s=='b':return {k:roots[1][v] for k,v in flip.items()}
    depth=0
    for i,c in enumerate(s[1:],2):
        depth+=(c=='(')-(c==')')
        if not depth:break
    l,r=parse(s[1:i],tie),parse(s[i:-1],tie)
    l={**l,'*':-shape(l['B'])}
    rules=dict(A='AF FD',B='BB HD VA DV AH',D='DF FA',F='FF AA AD DA DD',H='HW WV',
               N='NN AA AD DA DD',V='VZ ZH',W='WZ AA AD DA DD',X='XZ AD DD *A',
               Y='YW AA DA *D',Z='ZW AA AD DA DD')
    out={}
    for k,parts in rules.items():
        out[k]=len(nodes)
        nodes.append([(l[a],r[b]) for a,b in parts.split()])
    # The private helper uses the leftmost leaf as the tie breaker.
    first,second=tie
    out['J']=node((-shape(l['B']),r['D']),(l.get('J',l[first]),r['N']))
    out['K']=node((-shape(l['B']),r['A']),(l.get('K',l[second]),r['N']))
    return out
from tiles import TILES,shape as cutshape
@cache
def table(k):
    if k<=9:return roots[k]
    t=base['private'][k-19]
    tie='YD' if k<34 else 'AX'
    return compound(t,tie)
@cache
def compound(t,tie):
    out=dict(parse(t,tie))
    for target,(parts,rows) in TILES.get(t,{}).items():
        # Rebuild the actual product tree. A wildcard occupies its whole child.
        root=cutshape(t,parts)
        tables=[compound(s,tie) for s in parts]
        @cache
        def pair(x,y):
            nodes.append([(x,y)])
            return len(nodes)-1
        def walk(v,w):
            if type(v)==int:
                z=tables[v]
                return z[w[v]] if w[v]!='*' else -shape(z['B'])
            left,right=v
            return pair(walk(left,w),walk(right,w))
        u=[(walk(root[0],w),walk(root[1],w)) for w in rows]
        out[target]=len(nodes)
        nodes.append(u)
        r=out[target]
        assert shape(r)==shape(out['B'])
        for b in ('AV' if target=='X' else 'DH'):assert gap(r,out[b])
    return out
for k in range(19,19+len(base['private'])):table(k)
def check(sh,W):
    for k in sh:assert k in range(1,10) or 19<=k<19+len(base['private'])
    for row in W:
        for k,a in zip(sh,row,strict=True):
            if a!='*':assert shape(table(k)[a])==(k if k<=9 else sum(c in 'ab' for c in base['private'][k-19]))
    for w,z in combinations(W,2):
        assert any(gap(table(k)[a],table(k)[b]) for k,a,b in zip(sh,w,z,strict=True) if '*' not in (a,b)),(sh,w,z)
    return len(W)*(len(W)-1)//2
count=lists=trips=0
for sh,W in base['custom']:
    if W:
        count+=check(sh,W);lists+=1
for h,j,n,W in sched['variants']:
    if W:
        _,dist,*w=sched['policies'][h][j]
        assert all(t[dist]!='*' for t in W)
        count+=check([(k%100-1)%9+1 for k in w],W);trips+=1
assert lists>=12 and trips==len(sched["variants"])
print('PASS geometry',trips,'variants',lists,'custom lists',count,'pair comparisons')
