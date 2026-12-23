"""Supplementary integer breakdown. Check 18 terms and 4 paired controls."""
from pathlib import Path
import json,runpy
root=Path(__file__).resolve().parent
a=runpy.run_path(str(root/'iter_check.py'))
x=json.loads((root/'iter.json').read_bytes())
u=a['U'];a['laws']()
restore=str.maketrans('YZW','ILX')
rows=[[[i,s.translate(restore)]for i,s in group]for group in x['rows']]
assert [sum(v!=w for v,w in zip(p,q))for p,q in zip(x['rows'],rows)]==[12,12,12,3,3,3,3,0,0,0,0]
m=a['physical'](x)
assert m==a['physical'](dict(x,rows=rows))
def val(ss,R):
    t=dict(x,inner=[ss,x['inner'][1]],rows=R)
    return sum(a['solve'](t,m,325885684,100000000,15)[0])
def show(v):return str(v//u)+'.'+str(v%u).zfill(60)
ss=x['inner'][0];old=[s.translate(restore)for s in ss]
assert len(ss)==18 and sum(s!=t for s,t in zip(ss,old))==3
for r,rows0 in [('original',rows),('updated',x['rows'])]:
    for t,words in [('original',old),('updated',ss)]:
        value=val(words,rows0)
        print('intermediate',r,'terminal',t,show(value),flush=True)
        assert (value>u)==(r==t=='updated')
total=0
for s in ss:
    w=val([s],x['rows']);total+=w
    print(s,show(w))
assert total==value and total>u
print('PASS sum of 18 contributions and four paired comparisons')
