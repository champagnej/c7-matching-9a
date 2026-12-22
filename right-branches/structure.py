"""Check the extra list comparisons and storage assignments using the trial 60 geometry.
Run with the path to the frozen certificate and to data/bpz_seed.json.
No imports from the recursive arithmetic programs. Assertions must be enabled.
"""
import json
import sys
from itertools import combinations, product
from pathlib import Path
from fractions import Fraction

if not __debug__:
    raise RuntimeError("Assertions must be enabled")
root = Path(__file__).resolve().parents[1]
folder = Path(sys.argv[1])
seed = json.loads(Path(sys.argv[2]).read_bytes())
sys.path.insert(0, str(folder.resolve()))
import geometry as g  # Also tests all inherited product lists and variants.

def load(name):
    return json.loads((folder / name).read_bytes())

def edges(description):
    return {p for ab in description.split() for p in (ab, ab[::-1])}

ordinary = edges('BH BV NH NV NA ND AD AH DV')
extended = ordinary | edges('IH IX XV IT ID TH TV TD JH KV JD KI JK LH LR LI LV RI RV')
normal = dict(B='BB HD VA DV AH', H='HN NV', V='VN NH', N='NN AA AD DA DD',
              A='AN ND', D='DN NA')
private = dict(normal, I='IN PD', X='XN QD *A', L='LN QD', R='RN *A', T='TN QD AA DA', J='JN *D', K='KN *A')
public = dict(normal, F=normal['N'], W=normal['N'], Z=normal['N'],
              X='XN AD DD *A', Y='YN AA DA *D', J='JN *D', K='KN *A')

# Literal five-letter conflicts, including all required relations at reflected leaves.
H, V, X = map(set, (seed['PH'], seed['PV'], seed['X']))
B = set(seed['I0']) - {p for p, q in seed['private_pairs']}
def near(S):
    return set().union(*(g.hood(i) for i in S))
A, D = X & near(V), X & near(H)
N = X - A - D
assert A.isdisjoint(D) and list(map(len, (B, N, A, D, H, V))) == [359,322,19,26,8,8]
for s in (B, X, H, V):
    assert all(g.hood(x) & s == {x} for x in s)
for a,d,h,v in ((A,D,H,V), (D,A,V,H)):
    leaf = dict(A=a,D=d,H=h,V=v,B=B,N=N,I=a,T=N,X=N|d,J=N|a,K=d,L=N,R=d)
    assert all(near(leaf[x]).isdisjoint(leaf[y]) for x,y in extended)

# Verify the induction once for arbitrary children satisfying the listed hypotheses.
for rules, goal in ((normal, ordinary), (private, extended)):
    left = goal | edges('PQ QN')
    for x,y in goal | {x+x for x in rules}:
        terms = combinations(rules[x].split(),2) if x==y else product(rules[x].split(),rules[y].split())
        for (a,b),(c,d) in terms:
            assert a+c in left or b+d in ordinary, (x,y,a,b,c,d)

# Rebuild both public joins as actual nodes of the geometry checker.
joins = load('joins.json')
assert joins == {'10':[7,3,0,1], '11':[8,3,0,1]}
tables = {k:g.table(k) for k in (*range(1,10), *range(19,19+len(g.base['private'])))}
for k,(a,b,_,_) in joins.items():
    left = dict(tables[a], **{'*':-a})
    right = {x.translate(str.maketrans('ADHVXYJK','DAVHYXKJ')):y for x,y in tables[b].items()}
    new = {}
    for label,words in public.items():
        new[label] = len(g.nodes)
        g.nodes.append([(left[x],right[y]) for x,y in words.split()])
        assert g.shape(new[label]) == int(k)
    tables[int(k)] = new

def tree(text):
    it = iter(text)
    def visit():
        c = next(it)
        if c in 'ab':
            return 1, set()
        assert c == '('
        a, path = visit()
        b, _ = visit()
        assert next(it) == ')'
        return a+b, path|{a}
    result = visit()
    assert next(it,None) is None
    return result

alias = dict(A='I', B='B', D='D', H='H', V='V', X='X', J='J', K='K',
             F='T', N='T', W='T', Z='T',L='L',R='R')
layers = load('recipe.json')
assert len(layers)==3
def separate(k,x,y):
    if k>18 and {x,y} in ({'L','R'},{'L','H'}):return True
    return g.gap(*(tables[k]['X' if t in 'LR' else t] for t in (x,y)))
available = set()
parents = {tuple(s) for s,w in g.base['custom']}
# Two inherited requests use the default row table, so they do not occur
# in the list of custom row tables. Verify their exact policy and option.
for h, width in ((45,9),(48,8)):
    for source in (g.base,g.sched):
        assert source['policies'][h][0][1:] == [1,25,width,31]
    parents.add((25,width,31))
terminal = {tuple(w) for j,*w in g.base['closed']}
for level, records in enumerate(layers):
    seen = set()
    pairs = changes = sites = max_span = 0
    for key,cols,rows,edits in records:
        signature = tuple(key) if level==2 else (key,)
        assert signature not in seen and rows and 2<=len(cols)<=4
        seen.add(signature)
        visible = [k for k in cols if k<=18]
        assert visible == [k for k in signature if k<=18] and visible
        if level<2:
            assert visible == [key]
        else:
            assert signature in parents and (list(key)==cols or len(visible)==1)
        widths = {i:tree(g.base['private'][k-19])[0] for i,k in enumerate(cols) if k>18}
        assert [i for i,s,p in edits]==sorted({i for i,s,p in edits})
        assert len(edits) <= (0,2,3)[level] and len(widths)<=3
        edited = set()
        for i,s,p in edits:
            assert i in widths and len(set(p)) == len(p)
            widths[i], path = tree(s)
            assert set(p) <= path & available
            edited.add(i)
            sites += len(p)
        changes += len(edited)
        assert max(widths.values(),default=0)<=15 and sum(widths.values())<=40
        max_span = max(max_span,sum(widths.values()))
        assert max_span<=(34,35,40)[level]
        for row in rows:
            for i,(k,x) in enumerate(zip(cols,row,strict=True)):
                if x=='*':
                    assert k>18
                elif i in edited:
                    assert x in alias
                else:
                    if x in 'LR':assert k>18
                    assert g.shape(tables[k]['X' if x in 'LR' else x]) == widths.get(i,k)
        for row,other in combinations(rows,2):
            for i,(k,x,y) in enumerate(zip(cols,row,other,strict=True)):
                if '*' in (x,y): continue
                if (alias[x]+alias[y] in extended if i in edited else separate(k,x,y)):
                    break
            else:
                raise AssertionError((level,key,row,other))
            pairs += 1
    if level==2:
        assert terminal<=seen
    else:
        available = {x for x, in seen}
    print('level',level,'lists',len(seen),'edited columns',changes,'sites',sites,
          'row pairs',pairs,'max private groups',max_span)

# Distinct banks for simultaneous calls. The argument explaining when calls align
# is mathematical and must still be reviewed.
addresses = [4*a+r for a,r in product(range(8),range(4))]
assert sorted(addresses)==list(range(32))
length = 2100+5*(35+3*34)*len(addresses)
h = 10**24
cost = Fraction(4,10**40)+length*Fraction(294914,10**40)*Fraction(7,5)+124*Fraction(294912,10**40)
lower = (h-1)*(Fraction(1,10**13)-cost)-13-4*length*Fraction(7,5)
assert length==24020 and cost < Fraction(1,10**30)
assert lower>10**10 and length*(3+2*h)<5*10**28
assert 7**3000 < 2**8704
print('PASS recursive geometry, local placement limits and endpoint estimates', cost)

from collections import Counter
from functools import cache
sets,nodes=g.sets,g.nodes
@cache
def blocked(a,b):
    return {x for x in sets[a] if any(all((x//k-y//k)%7 in (0,1,6)for k in [2401,343,49,7,1]) for y in sets[b])}
@cache
def miss(i,S):
    if any(j<0 for j in S):return {}
    if i<0:return {} if S else {0:1}
    u=nodes[i]
    if isinstance(u,str):
        count=len(set(sets[u])-set().union(*(blocked(u,nodes[j])for j in S)))
        return {1:count} if count else {}
    Z=set((a,b) for j in S for a,b in nodes[j])
    K=sorted({a for a,b in Z})
    ans=Counter()
    for l,r in u:
        counts={}
        for d in range(len(K),-1,-1):
            for sub in combinations(K,d):
                I=frozenset(sub)
                p=Counter(miss(l,I))
                for J,v in counts.items():
                    if I<J:p.subtract(v)
                assert all(n>=0 for n in p.values())
                if not +p:continue
                counts[I]=+p
                q=miss(r,frozenset(b for a,b in Z if a not in I))
                for j,n in p.items():
                    for h,m in q.items():ans[j+h]+=n*m
    return dict(+ans)

splits=load('splits.json')
assert set(map(int,splits))==set(range(19,49))
for key,parts in splits.items():
    T=tables[int(key)]
    safe=miss(T['X'],frozenset({T['H']}))
    allx=miss(T['X'],frozenset())
    l,r=({int(i):n for i,n in parts[c].items()} for c in 'LR')
    assert l==safe and all(v>0 for v in r.values()) and Counter(l)+Counter(r)==allx
print('PASS',len(splits),'private splits by complementary counting')
