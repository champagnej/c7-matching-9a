"""Supplement to trial60 geometry. Run from a frozen packet via python -B geometry_extra.py."""
import sys,json,runpy
from pathlib import Path
from itertools import combinations,product
from functools import cache
assert __debug__
root=Path.cwd()
sys.path.insert(0,str(root))
from verify import SEED
sys.path.insert(0,str(root/'test'))
g=runpy.run_path('test/geometry.py')
nodes,shape,gap,table,hood=[g[x] for x in ('nodes','shape','gap','table','hood')]
layers=json.loads(Path('test/recipe.json').read_bytes())
joins=json.loads(Path('test/joins.json').read_bytes())
assert joins=={'10':[7,3,0,1],'11':[8,3,0,1]}
assert list(map(len,layers))==[9,11,72]
standard=dict(B='BB HD VA DV AH',N='NN AA AD DA DD',H='HN NV',V='VN NH',A='AN ND',D='DN NA')
extended=dict(I='IN PD',X='XN QD *A',L='LN QD',R='RN *A',T='TN AA DA QD',J='JN *D',K='KN *A')
outer=dict(standard,X='XN AD DD *A',Y='YN AA DA *D',J='JN *D',K='KN *A')
for c in 'FWZ':outer[c]=outer['N']
tables={}
for length in (10,11):
 L={**table(length-3),'*':3-length}
 R={c.translate(str.maketrans('ADHVXYJK','DAVHYXKJ')):v for c,v in table(3).items()}
 T=tables[length]={}
 for k,terms in outer.items():
  T[k]=len(nodes)
  nodes.append([(L[i],R[j]) for i,j in terms.split()])
  assert shape(T[k])==length
 print('join',length,'undirected edges',sum(gap(a,b) for a,b in combinations(T.values(),2)))
def symmetric(keys):return set(keys)|{k[::-1] for k in keys}
base=symmetric('BH BV NH NV NA ND AD AH DV'.split())
required=base|symmetric('IH IX XV IT ID TH TV TD JH KV JD KI JK LH LR LI LV RI RV'.split())
for mirror in [False,True]:
 seed=dict(zip('BNDAOVH' if mirror else 'BNADOHV',SEED,strict=True))
 seed.update(I=seed['A'],X=seed['N']+seed['D'],L=seed['N'],R=seed['D'],T=seed['N'],J=seed['N']+seed['A'],K=seed['D'])
 for a in set(''.join(required)):
  assert len(set(seed[a]))==len(seed[a])
  assert all(hood(x).intersection(seed[a])=={x} for x in seed[a])
 for a,b in required:assert all(hood(x).isdisjoint(seed[b]) for x in seed[a]),(a,b)
for rules,edges in [(standard,base),({**standard,**extended},required)]:
 left=edges|symmetric(['PQ','QN'])
 def ok(x,y):return x[0]+y[0] in left or x[1]+y[1] in base
 for terms in rules.values():assert all(ok(x,y) for x,y in combinations(terms.split(),2))
 for a,b in edges:assert all(ok(x,y) for x,y in product(rules[a].split(),rules[b].split())),(a,b)
print('PASS physical leaves, ordinary and extended induction assuming PQ and QN')
@cache
def width(s):
 if s in ('a','b'):return 1,()
 assert s[0]=='(' and s[-1]==')'
 depth=0
 for i,ch in enumerate(s[1:-1],2):
  depth+=(ch=='(')-(ch==')')
  if depth==0:break
 n,path=width(s[1:i])
 return n+width(s[i:-1])[0],(n,*path)
alias=dict(zip('ABDFHNVWXZJKLR','IBDTHTVTXTJKLR'))
previous=set()
for level,batch in enumerate(layers):
 keys=set(); comparisons=0; spans=[]
 for key,dims,words,edits in batch:
  k=tuple(key) if level==2 else (key,)
  assert k not in keys
  keys.add(k)
  visible=[x for x in dims if x<=18]
  assert visible==[x for x in k if x<=18]
  assert k==tuple(dims) or len(visible)==1
  assert 1<=len(visible) and len(dims)<=4 and len(edits)<=(0,2,3)[level]
  changed={i for i,t,u in edits}
  assert [i for i,t,u in edits]==sorted(changed)
  sizes={}
  for i,t,u in edits:
   assert dims[i]>18
   sz,path=width(t)
   assert len(set(u))==len(u) and set(u)<=set(path) and all((m,) in previous for m in u)
   sizes[i]=sz
  for i,z in enumerate(dims):
   if z>18 and i not in changed:sizes[i]=width(g['base']['private'][z-19])[0]
  assert max(sizes.values())<=15 and sum(sizes.values())<=40
  spans.append(sum(sizes.values()))
  def separate(i,z,a,b):
   if '*' in (a,b):return False
   if i in changed:return alias[a]+alias[b] in required
   tab=tables[z] if z in tables else table(z)
   if 'L' in (a,b) or 'R' in (a,b):
    assert z>18
    if {a,b} in ({'L','H'},{'L','R'}):return True
    a,b=['X' if x in 'LR' else x for x in (a,b)]
   return gap(tab[a],tab[b])
  for a,b in combinations(words,2):
   assert len(a)==len(b)==len(dims) and any(separate(i,z,a[i],b[i]) for i,z in enumerate(dims)),(key,a,b)
   comparisons+=1
 print('PASS stage',level,len(keys),'lists',comparisons,'row pairs, maximum private span',max(spans))
 previous=keys
banks=[12*a+4*i+j for a in range(8) for i in range(3) for j in range(4)]
assert sorted(banks)==list(range(96)) and 2100+200*(max(banks)+1)==21300
print('PASS bank index arithmetic. Matching alignment, simultaneous-use and parity assumptions require proof review.')
