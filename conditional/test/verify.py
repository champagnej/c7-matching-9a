"""Integer replay of the conditional schedule on the pinned base."""
from schedule_base import *
import json as _j
changes=_j.loads((HERE/'separator.json').read_bytes())
assert len(changes)==len({a[0] for a in changes})==612
assert _j.loads((HERE/'schedule.json').read_bytes())['policies'][37]==[[10**42,0,-2]]
import schedule_base as sb
from diamond_right_edit import transform
right=sb.right=transform(sb,changes)
from fractions import Fraction
from math import gcd
from itertools import combinations
import matching.check as upstream

G=v4.G
DEN=v4.DEN

def validate(data):
    assert set(data)-{'policies'}=={'numerator','x','u','modes'}
    if 'policies' in data:
        for before,after in zip(plan['policies'],data['policies'],strict=True):
            assert [z[1:] for z in before]==[z[1:] for z in after]
            if before[0][1]<0:assert before==after
    candidate={**plan,**data}
    assert v4.decode(candidate)[0]==specs
    masses=defaultdict(dict)
    for c,k,l,n in data['modes']:
        assert all(type(i) is int for i in (c,k,l,n))
        assert c in local and n>0 and l in pools and (k,l) not in masses[c]
        h,i,s=local[c]
        assert (l%100-1)%9+1==rows.width[c]
        assert len(plan['policies'][policy[c]])==1 and c not in offers
        assert k in {pool for p,j,pool in plan['policies'][policy[h]]}
        masses[c][k,l]=n
    for c,pairs in masses.items():
        h,i,s=local[c]
        for w,j,k in plan['policies'][policy[h]]:
            assert j==-1 and sum(n for (a,b),n in pairs.items() if a==k)<=w
        assert all(len(rows.code[r])==1 and i==r or len(rows.code[r])==2 and rows.code[r][1-z]==h
                   for r,z in rows.classes[c])
        u=rows.right[i][0][s]
        while g.ops[u][0]=='x':u=g.ops[u][1]
        assert g.ops[u][0]=='*' and g.width[u]>=rows.width[h]
        assert all(rows.right[r][2][z][:2]==(s,rows.width[h]) for r,z in rows.classes[h])
    return candidate,masses

def layouts(i,on):
    _,_,tags=rows.right[i]
    marks={s:(s,c,a) for c,(s,k,a) in zip(rows.code[i],tags,strict=True)}
    S=[marks[s] for s in plan['order'][i]]
    D=[z for z in marks.values() if z[1] not in offers]
    assert set(S).isdisjoint(D) and len(S)+len(D)==len(tags)
    changed=[z for z in D if z[1] in on]
    if not changed:return [(S,D)]
    assert len(changed)==len(D)==1
    s,c,a=changed[0]
    h,j,slot=local[c]
    if i==j:
        assert not S and slot!=s
        assert a==0
        return [([(slot,h,0)],[]), ([(slot,h,1),(s,c,a)],[])]
    assert len(S)==1 and S[0][:2]==(slot,h)
    if S[0][2]==0:
        assert a==1
        return []
    return [(S+changed,[])]

def aligned(A,B):
    S,D=A
    T,E=B
    if any((s,c,1-a) in E for s,c,a in D):return 'request'
    for j,(v,w) in enumerate(zip(S,T)):
        if v!=w:
            assert v[:2]==w[:2] and v[2]!=w[2]
            return 'supply'+str(j)
    raise AssertionError((A,B))

def check_pairs(active):
    tests=Counter()
    for i,j in conflicts:
        relevant=sorted(active.intersection(rows.code[i]+rows.code[j]))
        for flags in product((0,1),repeat=len(relevant)):
            on={c for c,flag in zip(relevant,flags) if flag}
            for a,b in product(layouts(i,on),layouts(j,on)):
                tests[aligned(a,b)]+=1
    for c in active:
        i=local[c][1]
        a,b=layouts(i,{c})
        assert aligned(a,b)=='supply0'
        tests['within']+=1
    print('local comparisons',dict(tests),'over contacts',len(conflicts),flush=True)

def tagged_tables(masses):
    """Each term has a concrete supply signature and one jointly drawn event."""
    active=set(masses)
    tables=[defaultdict(Counter) for _ in range(5)]
    ordinary=[defaultdict(Counter) for _ in range(5)]
    for i,(_,b,tags) in enumerate(rows.right):
        changed=active.intersection(rows.code[i])
        S,D=layouts(i,set())[0]
        requests=tuple((policy[c],a) for s,c,a in D)
        if not changed:
            ordinary[b][tuple((policy[c],a) for s,c,a in S),requests].update(weights[i])
            continue
        c,=changed
        assert len(D)==1 and D[0][1]==c
        h,j,slot=local[c]
        pairs=masses[c]
        offers_h=plan['policies'][policy[h]]
        budget=0
        if i==j:
            unused=Z-sum(pairs.values())
            if unused:tables[b][(),requests,unused].update(weights[i])
            budget+=unused
        else:
            for w,_,k in offers_h:
                unused=w-sum(n for (a,l),n in pairs.items() if a==k)
                if unused:tables[b][((k,S[0][2]),),requests,unused].update(weights[i])
                budget+=unused
        for (k,l),n in pairs.items():
            for seq,demand in layouts(i,active):
                assert not demand and len(seq)==1+seq[0][2]
                sig=tuple((pool,tag[2]) for pool,tag in zip((k,l),seq))
                tables[b][sig,(),n].update(weights[i])
            budget+=n
        assert budget==Z
    return ordinary,tables

def compute(candidate,masses):
    ordinary,special=tagged_tables(masses)
    V=v4.evaluate(ordinary,right,books,candidate)
    wt=v4.valuation(candidate['numerator'],370)
    _,requests=v4.sum_orders(candidate,books,wt)
    def part(polynomial,D):
        result=v4.scale(wt(polynomial)*G**(2-len(D)),v4.ONE)
        for tag in D:result=v4.cross(result,requests.get(tag,v4.ZERO))
        return result
    for i,j in v4.LINKS:
        R=v4.add(part(p,D) for (S,D),p in right[j].items())
        for (sig,D,w),poly in special[i].items():
            assert w>0 and len(D)<=1
            l=v4.scale(w*(G//Z),v4.scale(wt(poly)*G**(1-len(D)),v4.ONE))
            for tag in D:l=v4.cross(l,requests.get(tag,v4.ZERO))
            if l[0]:
                V[sig]=v4.add((V.get(sig,v4.ZERO),v4.cross(l,R)))
    return V

def fast():
    import gmpy2
    bareiss=upstream.solution
    def solve(A):
        d,sol=bareiss([[gmpy2.mpz(a) for a in row] for row in A])
        den,n=int(d),list(map(int,sol))
        assert len(n)==72 and den>0
        for row in A:assert sum(a*b for a,b in zip(row[:-1],n,strict=True))==den*row[-1]
        return den,n
    upstream.solution=solve

def endpoints(proof):
    total=int(proof['total'],16)
    h=10**24
    L=R=10**40
    N=10**500*total
    # Count modes only through decisions used in a row, marginalizing unused choices.
    pstar=5*(3*6329)**2*(512*16)**4+5257+1
    assert pstar<10**30 and len(proof['gains'])<=5257
    assert len(plan['policies'])+len(plan['couplings'])+len(local)<=192
    assert 6*192*3<4096 and G%Z==0
    cost=Fraction(4,L)+21300*(Fraction(2,L)+Fraction(294912,R))*Fraction(7,5)+Fraction(294912,R)*124
    assert cost<Fraction(10,10**31)
    fee=Fraction(2*pstar*L*(2*N.bit_length()+200*h),N)
    assert fee<1
    lower=(h-1)*(Fraction(1,10**13)-cost)-12-4*21300*Fraction(7,5)-1
    assert lower>10**10 and 10**40*lower>21300*(3+2*h)*Fraction(7,5)
    print('finite endpoint P* bound',pstar,'cost',cost,'log weight/S exceeds 10^10')

from copy import deepcopy
from raw import list_books
F=dict(folded)

import rule
assert F==folded
def split(data):
    # Marginal probabilities in each ordinary menu include all linked variants.
    remaining=deepcopy(data['policies'])
    budget=Counter({h:len(menu)*16 for h,menu in enumerate(remaining)})
    for h,z,n,products in data['variants']:
        assert all(type(v) is int for v in (h,z,n)) and 0<=h<len(remaining) and n>0
        assert 0<=z<len(remaining[h]) and type(products) is list and 0<len(products)<=64
        rec=remaining[h][z]
        rec[0]-=n
        assert rec[0]>0
        j,*w=rec[1:]
        assert len(w)==3 and 0<=j<3 and all(k in pools for k in w)
        shape=v4.physical(tuple(w),True)
        assert all(type(row) is str and len(row)==3 and row[j]!='*'
                   and all(c in 'ABDFHNVWXYZJK*' for c in row) for row in products)
        for leftword,rightword in combinations(products,2):
            assert any((a,b) in F[d][0] for a,b,d in zip(leftword,rightword,shape,strict=True)
                       if a!='*' and b!='*')
        groups=defaultdict(list)
        for row in products:
            keep=tuple(i for i,c in enumerate(row) if c!='*')
            groups[keep].append(''.join(row[i] for i in keep))
        # The star is a missing parent demand. The ordinal of each retained
        # entry is computed in the original full list, before these omissions.
        for keep,words in groups.items():
            dims=tuple(shape[i] for i in keep)
            data0=list_books(F,{len(keep):words},{dims})[dims]
            budget[h]+=len(data0)
            for roles,poly in data0.items():
                needs=tuple((w[i],a) for i,a in zip(keep,roles,strict=True) if i!=j)
                yield (h,roles[keep.index(j)]),n,needs,poly
    assert max(budget.values())<=512*16

def add_omissions(base_orders):
    def orders(candidate,joint,wt):
        reduced=deepcopy(candidate)
        extra=list(split(candidate))
        for h,z,n,words in candidate['variants']:reduced['policies'][h][z][0]-=n
        offers,requests=base_orders(reduced,joint,wt)
        prices=dict(zip(types,candidate['x'],strict=True))
        for key,n,needs,poly in extra:
            cost=n*wt(poly)*prod(prices[s] for s in needs)//(Z*v4.DEN**len(needs))
            assert cost>0
            record=v4.scale(cost,(1,)+tuple(needs.count(s) for s in types))
            requests[key]=v4.add((requests.get(key,v4.ZERO),record))
        return offers,requests
    return orders

def main():
    if '--slow' not in sys.argv:fast()
    name='schedule'
    data=read(HERE/'schedule.json')
    variants=data.pop('variants')
    candidate,masses=validate(data)
    candidate['variants']=variants
    assert all(h not in {policy[c] for c in masses} for h,z,n,w in variants)
    v4.sum_orders=add_omissions(v4.sum_orders)
    check_pairs(set(local))
    check_pairs(set(masses))
    V=compute(candidate,masses)
    proof=v4.prove_tables(candidate,V)
    endpoints(proof)
    path=HERE/(name+'-totals.json')
    if path.exists():
        assert read(path)==proof
    else:
        path.write_text(json.dumps(proof,sort_keys=True)+'\n')
    print('PASS',name,proof['threshold'],'minimum',min(proof['gains']),'total bits',int(proof['total'],16).bit_length())

if __name__=='__main__':main()
