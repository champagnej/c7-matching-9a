"""Third arithmetic path, using the original spread expansion and audited class manifest."""
import json
import os
import sys
from collections import defaultdict
from pathlib import Path
from hashlib import sha256

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
HERE=Path(__file__).resolve().parent
ROOT=CHECK=Path.cwd()
assert (ROOT/'rowvariations.py').is_file(), 'Run in the patched C7 directory'
os.chdir(ROOT)
name='schedule'
delta=json.loads((HERE/(name+'.json')).read_bytes())
assert set(delta)-{'policies','variants'}=={'numerator','x','u','modes'}
manifest=json.loads((HERE/(name+'-rows.json')).read_bytes())
sys.argv=['spread.py','--plan',str(HERE/'base.json'),'--claim',str(HERE/(name+'-totals.json'))]
assert sha256((HERE/'base.json').read_bytes()).hexdigest()=='c678b5f20d1df7fb5b68497ec36bde7343bc787ae94c5a13f607d76dd989cd03'
source=(CHECK/'audit/spread.py').read_text()
renamed={}
for c,item in manifest.items():
    for i in item['rows']:
        assert i not in renamed
        renamed[i]=int(c),item['policy']

def events(i,sig,demand,p):
    # Flatten to intervals of the uniform seed, then regroup equal decisions.
    c,h=renamed[i]
    assert len(demand)==1 and len(sig)<=1
    role=demand[0][1]
    count=0
    for size,j,k in p['policies'][h]:
        assert j<0
        for a,b,l,n in delta['modes']:
            if a==c and b==k:
                size-=n
                count+=n
                for r in ([sig[0][1]] if sig else [0,1]):
                    if (r,role)==(0,1):continue
                    places=((k,r),(l,role))[:r+1]
                    yield (('event',n,places),),()
        assert size>=0
        if size and sig:yield (('event',size,((k,sig[0][1]),)),),demand
        if sig:count+=size
    if not sig and count<10**42:
        yield (('event',10**42-count,()),),demand
    assert count<=10**42 and (not sig or count==10**42)

def once(original,replacement):
    global source
    assert source.count(original)==1
    source=source.replace(original,replacement)

once("p=json.loads(args.plan.read_bytes())","p=json.loads(args.plan.read_bytes())\np.update(delta)")
once("            store[sig,demand].update(poly(*(side[x] for x in chosen)))","""            if left and original in renamed:
                for key in events(original,sig,demand,p):
                    store[key].update(poly(*(side[x] for x in chosen)))
            else:
                store[sig,demand].update(poly(*(side[x] for x in chosen)))""")
once("        for selected in it.product(*(places[y] for y in S)):","""        is_event=S and S[0][0]=='event'
        if is_event:
            (_,amount,signature),=S
            all_terms=[((amount*G//P,signature),)]
        else:
            all_terms=it.product(*(places[y] for y in S))
        for selected in all_terms:""")
once("            sig=tuple(o for u,o in selected)","            sig=signature if is_event else tuple(o for u,o in selected)")
PACKED="""
    for g,z,n,strings in plan['variants']:
        assert type(n) is int and n>0 and 0<=g<len(plan['policies']) and 0<=z<len(plan['policies'][g])
        _,j,*w=plan['policies'][g][z]
        assert 0<=j<3 and len(w)==3 and all((k,0) in T for k in w)
        shape=[(k%100-1)%9+1 for k in w]
        assert strings and all(len(r)==3 and r[j]!='*' for r in strings)
        for a,b in combinations(strings,2):
            assert any(s+t in frames[k][1] for k,s,t in zip(shape,a,b,strict=True) if '*' not in (s,t))
        profiles=Counter()
        for row in strings:
            physical=[]
            for c,d in zip(row,shape,strict=True):
                if c=='*':
                    physical.append({None:1})
                else:
                    count,pure,signed=frames[d][0][c]
                    qpart,rem=divmod(pure-signed,2)
                    assert not rem and 0<=qpart<=count
                    physical.append({0:count-qpart,1:qpart})
            for roles in product(*physical):
                profiles[roles]+=prod(v[r] for v,r in zip(physical,roles,strict=True))
        for roles,value in profiles.items():
            if not value:continue
            demand=[(k,r) for i,(k,r) in enumerate(zip(w,roles,strict=True)) if i!=j and r is not None]
            amount=n*wt(unpack(value,sum(shape)))*prod(price[k] for k in demand)//(P*DEN**len(demand))
            assert amount>0
            group=g,roles[j]
            pay[group]+=amount
            alternatives[group]+=1
            for key in demand:need[group][key]+=amount
    print('independent conditional products checked',len(plan['variants']),flush=True)
"""

SPREAD="""
for v,(g,z,n,words) in enumerate(p['variants']):
    _,j,*w=p['policies'][g][z]
    assert n>0 and 0<=j<3 and len(w)==3 and all((k,0) in x for k in w)
    tab=defaultdict(Counter)
    for word in words:
        assert word[j]!='*'
        choices=[{2:{0:1}} if a=='*' else dict(enumerate(select(k,a))) for k,a in zip(w,word,strict=True)]
        for vector in it.product(*choices):
            zpoly=poly(*(entry[a] for entry,a in zip(choices,vector,strict=True)))
            if zpoly:tab[vector].update(zpoly)
    for vector,zpoly in tab.items():
        entries=tuple((k,r) for i,(k,r) in enumerate(zip(w,vector,strict=True)) if i!=j and r!=2)
        amount=mass(zpoly)*n*prod(x[y] for y in entries)//(P*D**len(entries))
        assert amount>0
        order[g,vector[j]].append((amount,entries,('variant',v,vector)))
print('independent per-word mask expansion',len(p['variants']),flush=True)
"""

def replace_one(text,old,new):
    assert text.count(old)==1,(old,text.count(old))
    return text.replace(old,new)

def packed(source):
    source=replace_one(source,'def numbers(plan,tables,books,claim,links):','def numbers(plan,tables,books,claim,links,frames):')
    source=replace_one(source,"numbers(plan,tables,arrays,claim,doc['scheme']['rows'])","numbers(plan,tables,arrays,claim,doc['scheme']['rows'],frames)")
    source=replace_one(source,"        for n,j,*w in policy:", """        for ordinal,(n,j,*w) in enumerate(policy):
            n-=sum(v for h,z,v,_ in plan['variants'] if (h,z)==(g,ordinal))
            assert n>0""")
    return replace_one(source,"    basis=[int(w,16) for w in claim['basis']]",PACKED+"    basis=[int(w,16) for w in claim['basis']]")

def spread(source):
    source=replace_one(source,"    for prob,j,*w in rows:", """    for ordinal,(prob,j,*w) in enumerate(rows):
        prob-=sum(n for h,z,n,_ in p['variants'] if h==g and z==ordinal)
        assert prob>0""")
    return replace_one(source,"for g,rec in enumerate(p.get('couplings',[]),len(p['policies'])):",
                SPREAD+"for g,rec in enumerate(p.get('couplings',[]),len(p['policies'])):")

source=spread(source)
namespace=dict(__name__='__main__',__file__=str(ROOT/'audit/spread.py'),events=events,renamed=renamed,delta=delta)
import json as _j
changes=_j.loads((HERE/'separator.json').read_bytes())
assert len(changes)==len({a[0] for a in changes})==612
assert _j.loads((HERE/'schedule.json').read_bytes())['policies'][37]==[[10**42,0,-2]]
mods={i:(h,r,d) for i,h,r,d in changes}

once('for left,total in ((True,L),(False,R)):', 'right_index=-1'+chr(10)+'for left,total in ((True,L),(False,R)):')
once('            if left and original in renamed:', '''            if not left:right_index+=1
            if not left and right_index in mods:
                h,r,d=mods[right_index]
                k=1 if h==6 else 2
                assert not sig and original not in shared and tags[0]==(k,r) and demand[0]==(h,r)
                if d==37 and r:continue
                extra={0:1}
                if d:demand=((d,r),)+demand[1:]
                else:
                    demand=demand[1:]
                    coeff=sum(322**(k-s)*45**s*__import__('math').comb(k,s) for s in range(r,k+1,2))
                    extra={k:coeff}
                store[sig,demand].update(poly(extra,*(side[x] for x in chosen)))
            elif left and original in renamed:''')
namespace.update(mods=mods)

once("def parse(t):",'''import rule
more=rule.alternative(p)['refinement']
for rects in more['nodes'][len(store):]:
    store.append(plus(fold(part(i),part(j)) for i,j in rects))
for d in rule.folds:
    for k,old in zip("JK","AX"):
        assert k not in T[d]
        T[d][k]=store[more['roots'][d-1][old]]
def parse(t):''')
once("    return k+l,combine(x,y)",'''    z=combine(x,y)
    z['J']=plus([fold(star,y['D']),fold(x.get('J',x['Y' if j<34 else 'A']),y['N'])])
    z['K']=plus([fold(star,y['A']),fold(x.get('K',x['D' if j<34 else 'X']),y['N'])])
    return k+l,z''')
once('    T[j]=t','''    from tiles import TILES
    def sub(tree):
        degree,seed=parse(tree)
        result=dict(seed)
        for target,(cut,words) in TILES.get(tree,{}).items():
            assert all(len(s)<len(tree) for s in cut)
            parts=[sub(s) for s in cut]
            assert sum(u for u,table in parts)==degree
            def direct(word):
                z=star
                for a,(u,table) in zip(word,parts,strict=True):
                    if a!='*':z=fold(z,table[a])
                return z
            result[target]=plus(direct(w) for w in words)
        return degree,result
    T[j]=sub(expr)[1]''')
namespace["joins"]=json.loads((HERE/"joins.json").read_bytes())
namespace["splits"]=json.loads((HERE/"splits.json").read_bytes())
namespace["arm_records"]={(a,str(b)):v for a,b,v in json.loads((HERE/"arms.json").read_bytes())}
namespace["recipe"]=json.loads((HERE/"recipe.json").read_bytes())
once("inside=sides.copy()",(HERE/"extended.inc").read_text()+"\ninside=sides.copy()")
once("range(70 if closed","range(600 if closed")
once("copy=2100","copy=24020")
once("logcost<Fr(1,","logcost<Fr(10,")
exec(compile(source,str(CHECK/'audit/spread.py'),'exec'),namespace)
