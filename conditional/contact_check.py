"""Compare the physical contact masks and every polynomial coefficient to the two join frames."""
from geometry_extra import tables,nodes,hood,g,SEED,cache,joins
from collections import Counter
from itertools import product
import sys
from pathlib import Path
sys.path.insert(0,str(Path.cwd()))
import schedule_base,link
actual=dict(schedule_base.folded)
link.join(actual,joins)
even=set(SEED[1]);odd=set(SEED[2])|set(SEED[3])
def emit(x):
 a,b,c,d,e=[(x//7**k)%7 for k in range(5)]
 return a+7*((2-c)%7)+49*e+343*b+2401*((2-d)%7)
assert len({emit(x) for x in range(7**5)})==7**5
@cache
def count(n):
 if n<0:return Counter({(0,True,True):1})
 obj=nodes[n]
 out=Counter()
 if isinstance(obj,str):
  for point in g['sets'][obj]:
   cloud=hood(emit(point))
   out[1,bool(cloud&even),bool(cloud&odd)]+=1
 else:
  for l,r in obj:
   for (i,e,o),a in count(l).items():
    for (j,f,p),b in count(r).items():
     out[i+j,(e and f) or (o and p),(o and f) or (e and p)]+=a*b
 return out
for width,tab in tables.items():
 edges,expected=actual[width]
 assert tab.keys()==expected.keys()
 for letter,n in tab.items():
  h=count(n)
  assert all(e or o for d,e,o in h)
  frame=tuple({d:v for (d,e,o),v in h.items() if e+2*o==t} for t in range(4))
  assert frame==expected[letter],(width,letter)
  for u,v in edges:assert g['gap'](tab[u],tab[v])
 print('PASS public width',width,'physical contact polynomials',len(tab),'directed edges',len(edges))
