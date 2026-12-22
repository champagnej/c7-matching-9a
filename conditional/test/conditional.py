from pathlib import Path
from collections import Counter
import json
G=json.loads(Path(__file__).with_name('splits.json').read_bytes())
def augment(E,D,L,R):
 d=dict(D,L=({},L,{},{}),R=({},R,{},{}))
 e=set(E)|set(map(tuple,['LH','HL','LR','RL']))
 for a,b in E:
  if a=='X':e.update((c,b)for c in 'LR')
  if b=='X':e.update((a,c)for c in 'LR')
 return e,d
def augment_base(frames):
 for i,s in G.items():
  k=int(i);e,d=frames[k];u,v=({int(a):b for a,b in s[x].items()}for x in 'LR')
  assert d['X']==({},dict(Counter(u)+Counter(v)),{},{})
  frames[k]=augment(e,d,u,v)
