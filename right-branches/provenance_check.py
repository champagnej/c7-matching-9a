"""Verify exact provenance of every changed row and the unchanged matching choices."""
from pathlib import Path
from collections import Counter
import json
def load(p):return json.loads(Path(p).read_bytes())
assert __debug__
src=Path('parent')
q=load(src/'schedule.json')
s=load('parent/conditional.json')
t=load('test/schedule.json')
assert t.keys()==s.keys() and {i for i in t if t[i]!=s[i]}=={'numerator','x','u'}
assert t['numerator']==3258853060280010000000000000000
assert len(load('test/arms.json'))==35
print('PASS new threshold and weights, 35 right branch records')
assert q.keys()==s.keys() and {i for i in q if q[i]!=s[i]}=={'x','u','numerator'}
assert q['numerator']==3258852987729600000000000000000 and s['numerator']==3258853005485320000000000000000
b=load('test/base.json')
lists={tuple(w):W for w,W in b['custom']}
r=load(src/'recipe.json')
final=load('test/recipe.json')
assert list(map(len,r))==[9,11,25] and list(map(len,final))==[9,11,72]
def named(batch):return {str(x[0]):x for x in batch}
for key,w,W,ch in final[2][25:]:
 assert key==w and not ch
 r[2].append([key,w,lists[tuple(w)],[]])
delta=load('edits.json');hist=Counter();unique=set()
for layer,key,ws,estimate,u,v,edits,js in delta:
 level=min(layer,2)
 t,m,W,ch=named(r[level])[str(key)]
 assert ws==m and u in W and v in W
 i,=[i for i,(x,y) in enumerate(zip(u,v))if x+y=='AX']
 assert ws[i]>18 and all(x==y or {x,y}=={'H','V'} for j,(x,y)in enumerate(zip(u,v)) if j!=i)
 assert list(js)==sorted(set(js)) and all(u[j]==v[j]=='X' and ws[j]>18 for j in js)
 rows=[]
 for word,letter in [(u,'J'),(v,'K')]:
  cur=list(word)
  for j in js:
   cur[j]='R';rows.append(''.join(cur));cur[j]='L'
  cur[i]=letter;rows.append(''.join(cur))
 assert js and edits==rows
 W.remove(u);W.remove(v);W.extend(rows)
 hist[level,len(js)]+=1;unique.add((level,str(key)))
assert r==final and len(unique)==84 and len(delta)==103
print('PASS parent comparison, 103 exchanges in 84 lists',hist)
