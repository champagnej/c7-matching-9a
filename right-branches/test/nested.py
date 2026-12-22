"""Frozen levels. One bank per changed column, plus its descendant banks."""
from itertools import product,combinations
from pathlib import Path
import json
from tiles import split
def build(books,plan,frames):
 from raw import plus,times,list_books
 from verify import SEED,physical
 layers=json.loads(Path(__file__).with_name('recipe.json').read_bytes())
 assert len(layers)==3
 symbols='BNADOHV'
 def sym(p):return set(map(tuple,p))|{(v,u) for u,v in p}
 rel=sym('BH BV NH NV NA ND AD AH DV'.split())
 seeds=dict(zip(symbols,SEED,strict=True))
 assert all(not physical(seeds[x])[0]&physical(seeds[y])[1] for x,y in rel)
 extra=sym('IH IX XV IT ID TH TV TD JH KV JD KI JK'.split())
 target=rel|extra
 def tree(s,path):
  if s in ('a','b'):
   z=dict(zip(symbols,'BNADOHV' if s=='a' else 'BNDAOVH'))
   assert all((z[x],z[y]) in rel for x,y in rel)
   v={x:{1:len(seeds[y])} for x,y in z.items()}
   v.update(I=v['A'],X=plus([v['N'],v['D']]),L=v['N'],R=v['D'],T=v['N'],J=plus([v['N'],v['A']]),K=v['D'])
   return 1,v
  l,r=split(s)
  m,u=tree(l,path);n,v=tree(r,None)
  rules=dict(B='BB HD VA DV AH',H='HN NV',V='VN NH',N='NN AA AD DA DD',A='AN ND',D='DN NA')
  E=rel
  if path is not None:
   if m in path:
    path.remove(m);u['P'],u['Q']=PQ[m]
   else:u['P'],u['Q']=u['N'],plus([u['A'],u['D']])
   u['*']={0:1}
   rules.update(I='IN PD',X='XN QD *A',L='LN QD',R='RN *A',T='TN QD AA DA',J='JN *D',K='KN *A')
   E=target|sym('PQ QN'.split())
  R={k:t.split() for k,t in rules.items()}
  if path is not None:trace.append((u,R))
  def gap(a,b):return (a[0],b[0]) in E or (a[1],b[1]) in rel
  assert all(gap(a,b) for W in R.values() for a,b in combinations(W,2))
  for x,y in (target if path is not None else rel):
   assert all(gap(a,b) for a,b in product(R[x],R[y])),(x,y)
  return m+n,{k:plus(times(u[a],v[b]) for a,b in W) for k,W in R.items()}
 import link
 frames=dict(frames)
 link.join(frames,json.loads(Path(__file__).with_name("joins.json").read_text()))
 import conditional
 conditional.augment_base(frames)
 import arm_apply
 trace=[]
 PQ={}
 for level,entries in enumerate(layers):
  nextpq={};seen=set();high=0
  for key,w,W,changes in entries:
   outer=level==2
   sh=tuple(key) if outer else (key,)
   assert sh not in seen and 2<=len(w)<=4 and W
   seen.add(sh)
   assert all(1<=k<=14 or 19<=k<19+len(plan['private']) for k in w)
   assert all(len(word)==len(w) and all(t!='*' or w[i]>18 for i,t in enumerate(word)) for word in W)
   assert [k for k in sh if k<=18]==[k for k in w if k<=18]
   assert len(sh)==len(w) or sum(k<=18 for k in sh)==1
   assert len(changes)<=3 and (level or not changes)
   assert [i for i,s,u in changes]==sorted(set(i for i,s,u in changes))
   roots=[]
   new=w.copy();tables=dict(frames);span=0
   for i,s,steps in changes:
    path=set(steps);assert 0<=i<len(w) and w[i]>18 and len(path)==len(steps)
    size,tab=tree(s,path)
    roots.append(trace[-1])
    assert not path and size<=15
    span+=size
    alias=dict(zip('ABDFHNVWXZJKLR','IBDTHTVTXTJKLR'))
    assert all(r[i] in alias or r[i]=='*' for r in W)
    E={(x,y) for x,y in product(alias,repeat=2) if (alias[x],alias[y]) in target}
    E|=sym('LH LR LA LV RA RV'.split())
    new[i]=90+i;tables[new[i]]=E,{**{k:({},tab[z],{},{}) for k,z in alias.items()},'*':({},{0:1},{},{})}
   span+=sum((len(plan['private'][z-19])+2)//3 for z in new if 18<z<90)
   assert span<=40
   if changes:W=arm_apply.adapt(level,key,changes,roots,alias,PQ,new,W,tables,tree,target,rel,sym)
   new=tuple(new);data=list_books(tables,{len(w):W},{new})[new]
   high=max(high,max(max(p) for p in data.values()))
   compact={tuple(a for a,k in zip(r,w) if k<=18):p for r,p in data.items()}
   assert len(compact)==len(data) and all(not a for r in data for a,k in zip(r,w) if k>18)
   if not outer:
    assert 1<=key<=14 and set(compact)=={(0,),(1,)}
    nextpq[key]=[compact[a,] for a in (0,1)]
   else:
    assert all(k<=18 or k<19+len(plan['private']) for k in sh)
    updated={}
    for r,p in compact.items():
     a=iter(r);updated[tuple(next(a) if k<=18 else 0 for k in sh)]=p
    assert set(books[sh])==set(updated)
    books[sh]=updated
  print('level',level,'lists',len(entries),'max degree',high,flush=True)
  PQ=nextpq
