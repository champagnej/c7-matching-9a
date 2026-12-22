"""Concatenate two public frames and retain guaranteed contact and separation data."""
from itertools import combinations,product
def cover():
 return {z:r.split() for z,r in dict(A='AN ND',B='BB HD VA DV AH',D='DN NA',H='HN NV',V='VN NH',N='NN AA AD DA DD',X='XN AD DD *A',Y='YN AA DA *D',J='JN *D',K='KN *A',W='NN AA AD DA DD',F='NN AA AD DA DD',Z='NN AA AD DA DD').items()}
def join(frames,links):
 from raw import times,plus
 from verify import combine
 flip=str.maketrans('ADHVXYJK','DAVHYXKJ')
 for k,(a,b,x,y) in links.items():
  k=int(k)
  assert k==a+b and 10<=k<=14 and 2<=a<=9 and 2<=b<=9
  def oriented(w,t):
   E,T=frames[w]
   def f(z):return z.translate(flip) if t else z
   return {(f(i),f(j)) for i,j in E},{f(l):s for l,s in T.items()}
  e,L=oriented(a,x);d,R=oriented(b,y)
  L['*']=({},{},{},{0:1})
  rows=cover()
  def gap(r,s):return (r[0],s[0]) in e or (r[1],s[1]) in d
  assert all(gap(u,v) for w in rows.values() for u,v in combinations(w,2))
  edges={(u,v) for u,v in product(rows,repeat=2) if all(gap(i,j) for i,j in product(rows[u],rows[v]))}
  codes={}
  for u,ws in rows.items():
   parts=[[] for _ in range(4)]
   for i,j in ws:
    for p,q in product(range(4),repeat=2):
     parts[combine(p,q)].append(times(L[i][p],R[j][q]))
   codes[u]=tuple(plus(r) for r in parts)
  frames[k]=edges,codes
