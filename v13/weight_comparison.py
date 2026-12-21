"""Run from the patched upstream C7 folder with the trial50 folder beside this script."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent/'trial50'))
from schedule_base import *
from raw import list_books
from decimal import Decimal as D,getcontext
from functools import lru_cache
getcontext().prec=60
old={tuple(s):w for s,w in read(HERE.parent/'trial49b/base.json')['custom']}
rate=D('3.2588523900343')
num,den=rate.as_integer_ratio()
def evaluate(p):return sum(D(v)/rate**(5*k) for k,v in p.items())
@lru_cache(None)
def factor(k,degree):
    return den**(5*k)*num**(5*(degree-k))
def sign_at_control(new,old):
    terms={k:int(new.get(k,0))-int(old.get(k,0)) for k in new.keys()|old.keys()}
    degree=max(terms)
    return sum(c*factor(k,degree) for k,c in terms.items() if c)
print('rows',len(weights))
shape0=(20,24,2,25)
for word in ('FVZA','ZHNX','FVZJ','NVZJ','NHNK'):
    terms=list_books(folded,{4:[word]},{shape0})[shape0]
    print(word,[float(sum(evaluate(poly) for key,poly in terms.items() if key[2]==role))
                for role in (0,1)])
assert folded[20][1]['F']==folded[20][1]['N']==folded[20][1]['Z']
both={}
for j,s in closed.values():
 prior=list_books(folded,{4:old[s]},{s})
 both.update(prior)
 f=v4.substitute(g,closed,{**books,**prior})
 count=sum(f(1,rr[1])!=value(1,rr[1]) for rr,_,_ in rows.right)
 print(s,count)
 for role in (0,1):
  def total(data):return sum(evaluate(p) for key,p in data[s].items() if key[j]==role)
  a,b=total(prior),total(books)
  print(role,float(a),float(b),float((b/a-1)*100))
f=v4.substitute(g,closed,{**books,**both})
changed=0
up=down=0
for (rr,_,_),new_weight in zip(rows.right,weights,strict=True):
    old_weight=v4.times(*(f(s,t) for s,t in enumerate(rr)))
    if old_weight==new_weight:continue
    changed+=1
    diff=sign_at_control(new_weight,old_weight)
    up+=diff>0
    down+=diff<0
print("Full right row weights changed, higher, lower",changed,up,down)
assert (len(weights),changed,up,down)==(6329,6055,6055,0)
