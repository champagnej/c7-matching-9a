"""Audit of the v9 schedule using the upstream packed geometry and direct arithmetic."""
import sys
import os
import json
from collections import Counter, defaultdict
from itertools import product
from math import prod
from pathlib import Path
from hashlib import sha256

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
HERE=Path(__file__).resolve().parent
ROOT=CHECK=Path.cwd()
assert (ROOT/'rowvariations.py').is_file(), 'Run in the patched C7 directory'
os.chdir(ROOT)
sys.path.insert(0,str(ROOT/'audit'))
source=(CHECK/'audit/bilateral.py').read_text()
name='schedule'
delta=json.loads((HERE/(name+'.json')).read_bytes())
assert set(delta)-{'policies','variants'}=={'numerator','x','u','modes'}
ext='.exe' if os.name=='nt' else ''
sys.argv=['bilateral.py','./allpairs'+ext,'./bilateral'+ext,str(HERE/'base.json'),str(HERE/(name+'-totals.json'))]
assert sha256((HERE/'base.json').read_bytes()).hexdigest()=='c678b5f20d1df7fb5b68497ec36bde7343bc787ae94c5a13f607d76dd989cd03'
P=10**42
G=10**45
bridge=defaultdict(list)
for c,k,l,n in delta['modes']:
    assert type(n) is int and n>0 and (k,l) not in [(p,q) for p,q,m in bridge[c]]
    bridge[c].append((k,l,n))
graph={(0,1),(0,3),(1,4),(2,3),(2,4)}

def conservative_pairs(hist,states,touch):
    loc=[defaultdict(int) for _ in range(3)]
    masks=[0]*5
    for i,(b,row,_) in enumerate(hist):
        masks[b]|=1<<i
        for s,v in enumerate(row):loc[s][v]|=1<<i
    compatible=[{v:sum(mask for u,mask in allstates.items() if touch(u,v))
                  for v in allstates} for allstates in loc]
    possible=[sum(mask for d,mask in enumerate(masks) if d==b or tuple(sorted((b,d))) in graph) for b in range(5)]
    for i,(b,row,_) in enumerate(hist):
        prev=possible[b]&((1<<i)-1)
        for s,v in enumerate(row):prev&=compatible[s][v]
        while prev:
            first=prev&-prev
            prev-=first
            yield i,first.bit_length()-1

def components(hist,states,edges):
    # Independent BFS on physical occurrences, ignoring the plan's policy sharing.
    marks=[{s:states[v][5] for s,v in enumerate(row) if states[v][5]} for b,row,_ in hist]
    neighbors={(i,s):set() for i,tags in enumerate(marks) for s in tags}
    for i,j in edges:
        slot,=[s for s,a in marks[i].items() if marks[j].get(s)==-a]
        neighbors[i,slot].add((j,slot))
        neighbors[j,slot].add((i,slot))
    seen={}
    groups=[]
    for start in sorted(neighbors):
        if start in seen:continue
        group=[]
        queue=[start]
        while queue:
            item=queue.pop()
            if item in seen:continue
            seen[item]=len(groups)
            group.append(item)
            queue.extend(neighbors[item])
        groups.append(sorted(group))
    assert len(groups)==594
    return marks,groups,seen

def audit_structure(hist,S,touch,p,tables,unpack):
    edges=list(conservative_pairs(hist,S,touch))
    assert len(edges)==11766
    marks,groups,cls=components(hist,S,edges)
    policy={(i,s):h for i,tags in enumerate(marks) for s,h in zip(tags,p['left'][i],strict=True)}
    connected={}
    manifest={}
    for c,branches in bridge.items():
        members=groups[c]
        assert len(members)==20
        assert all(s==2 and s not in p['order'][i] for i,s in members)
        assert len({policy[i,s] for i,s in members})==1
        r,=[i for i,s in members if len(marks[i])==1]
        H={cls[i,0] for i,s in members if i!=r}
        h,=H
        ph,={policy[i,0] for i,s in groups[h]}
        assert all(s==0 and p['order'][i][0]==0 for i,s in groups[h])
        free=S[hist[r][1][0]]
        while free[1]:
            assert len(free[1])==1 and len(free[1][0])==2
            free=S[free[1][0][0]]
        assert free[2][0]=='*' and free[0]>=abs(marks[groups[h][0][0]][0])
        marginal={k:n for n,j,k in p['policies'][ph] if j==-1}
        assert sum(marginal.values())==P
        for k,l,n in branches:
            assert k in marginal and l in list(range(1,19))+list(range(101,119))
            assert ((l%100-1)%9+1)==abs(marks[r][2])
            marginal[k]-=n
        assert min(marginal.values())>=0
        for i,s in members:
            assert i not in connected and p['order'][i]==([] if i==r else [0])
            assert marks[i].keys()==({2} if i==r else {0,2})
            connected[i]=(c,h,r,ph,marginal)
        manifest[c]=dict(first=h,policy=ph,rows=[i for i,s in members],singleton=r)
    def views(i,on):
        rs={(s,cls[i,s],a) for s,a in marks[i].items() if s not in p['order'][i]}
        seq=[(s,cls[i,s],marks[i][s]) for s in p['order'][i]]
        if i not in connected or connected[i][0] not in on:return [(rs,seq)]
        c,h,r,ph,marginal=connected[i]
        end=(2,c,marks[i][2])
        assert rs=={end}
        if i==r:
            width=abs(marks[groups[h][0][0]][0])
            assert end[-1]<0
            return [(set(),[(0,h,-width)]),(set(),[(0,h,width),end])]
        if seq[0][2]<0:
            assert end[-1]>0
            return []
        return [(set(),seq+[end])]
    def valid(v,w):
        a,S=v
        b,T=w
        if any((s,c,-role) in b for s,c,role in a):return True
        for x,y in zip(S,T):
            if x!=y:return x[:2]==y[:2] and x[2]==-y[2]
        return False
    total=0
    for i,j in edges:
        relevant=sorted({connected[z][0] for z in (i,j) if z in connected})
        for mask in range(1<<len(relevant)):
            on={c for b,c in enumerate(relevant) if mask>>b&1}
            for X,Y in product(views(i,on),views(j,on)):
                assert valid(X,Y)
                total+=1
    for c,info in manifest.items():
        assert valid(*views(info['singleton'],{c}))
    print('BFS class reconstruction, linked comparisons',len(edges),'conditional views',total,'within rows',len(manifest))
    # Regroup packed left polynomials after extracting the affected rows.
    L,R=tables
    extras=[defaultdict(int) for _ in range(5)]
    for i,(c,h,r,ph,marginal) in connected.items():
        b,row,_=hist[i]
        a=int(marks[i][2]>0)
        d=((policy[i,2],a),)
        seq=() if i==r else ((ph,int(marks[i][0]>0)),)
        num=prod(S[v][4] for v in row)
        single=unpack(num,600)
        reduced=Counter(L[b][seq,d])
        reduced.subtract(single)
        assert min(reduced.values())>=0
        if +reduced:L[b][seq,d]=dict(+reduced)
        else:del L[b][seq,d]
        def add(sig,requests,w):
            if w:extras[b][(('joint',w,sig),),requests]+=num
        if i==r:add((),d,sum(marginal.values()))
        else:
            for k,n in marginal.items():add(((k,seq[0][1]),),d,n)
        for k,l,n in bridge[c]:
            for a0 in (0,1) if i==r else (seq[0][1],):
                if a0:add(((k,1),(l,a)),(),n)
                elif not a:add(((k,0),),(),n)
    for b,terms in enumerate(extras):
        for key,v in terms.items():
            assert key not in L[b]
            L[b][key]=unpack(v,600)
    (HERE/(name+'-rows.json')).write_text(json.dumps(manifest,sort_keys=True,indent=2)+'\n')

def insert_once(s,old,new):
    assert s.count(old)==1
    return s.replace(old,new)

source=insert_once(source,'    spec,physical=check_policies(plan)',"""    plan.update(delta)
    spec,physical=check_policies(plan)""")
source=insert_once(source,'        output.append(tables)','        if side==0:left_history=hist\n        output.append(tables)')
source=insert_once(source,'    return output',"""    audit_structure(left_history,S,touch,plan,output,unpack)
    return output""")
source=insert_once(source,'            assert all(places[h] for h in S)',"""            if S and S[0][0]=='joint':
                (_,w,sig),=S
                assert 0<w<=P
                yield sig,A,x*(G//P)*w
                continue
            assert all(places[h] for h in S)""")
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

source=packed(source)
namespace=dict(__file__=str(ROOT/'audit/bilateral.py'),__name__='__main__',delta=delta,audit_structure=audit_structure)
import json as _j
changes=_j.loads((HERE/'separator.json').read_bytes())
assert len(changes)==len({a[0] for a in changes})==612
assert _j.loads((HERE/'schedule.json').read_bytes())['policies'][37]==[[10**42,0,-2]]
mods={i:(h,r,d) for i,h,r,d in changes}

def parity_pairs(hist,S,touch):
    counts=Counter()
    def tag(i,s):
        old=hist[i][2][2+s]
        if i in mods and s==0:
            h,r,d=mods[i]
            assert old==(h+1)*(2*r-1)
            return (d+1)*(2*r-1) if d else (10001+abs(S[hist[i][1][0]][5]))*(2*r-1)
        return old
    for i,j in conservative_pairs(hist,S,touch):
        if any(mods.get(z)==(39,1,37) for z in (i,j)):counts['removed']+=1
        elif any(tag(i,s)!=0 and tag(i,s)==-tag(j,s) for s in range(3)):counts['common']+=1
        else:
            p,q=sorted((i,j),key=lambda z:tag(z,0))
            assert p in mods and mods[p][1:]==(0,0)
            assert S[hist[p][1][0]][5]==-S[hist[q][1][0]][5]<0
            counts['even']+=1
    assert len(hist)==6189 and sum(counts.values())==11480 and counts['even']==34
    print('packed right comparisons',dict(counts),flush=True)
source=insert_once(source,'                bins[inputs,jobs]+=prod(S[x][4] for x in row)', '''                raw=prod(S[x][4] for x in row)
                if side==1 and len(hist) in mods:
                    h,r,d=mods[len(hist)]
                    k=1 if h==6 else 2
                    assert original not in paired and slots[0]==0 and jobs[0]==(h,r)
                    assert S[row[0]][5]==(2*r-1)*k and h in (6,39)
                    assert d in ((76,0) if h==6 else (37,0))
                    if d:
                        assert keys[d]==(False,k)
                        jobs=((d,r),)+jobs[1:]
                        if d==37 and r:raw=0
                    else:
                        jobs=jobs[1:]
                        coeff=((322,45),(322*322+45*45,2*322*45))[k-1][r]
                        raw=(raw*coeff)<<(8704*k)
                if raw:bins[inputs,jobs]+=raw''')
source=insert_once(source,'        if side==0:left_history=hist','        if side==0:left_history=hist'+chr(10)+'        else:parity_pairs(hist,S,touch)')
namespace.update(mods=mods,parity_pairs=parity_pairs)

source=insert_once(source,'        frames=measured(plan,frames)', '''        import rule
        frames=measured(plan,frames)
        narrowed={d:(vv,{e for e in edges if d not in rule.folds or rule.allowed(*e)}) for d,(vv,edges) in frames.items()}
        extra=measured(rule.alternative(plan),narrowed)
        for d in rule.folds:
            v1,e1=frames[d]
            v2,e2=extra[d]
            frames[d]=(dict(v1,J=v2['A'],K=v2['X']),e1|{edge.translate(str.maketrans("AX","JK")) for edge in e2})''')
source=insert_once(source,'                for key,words in product_rules.items():', '''                extended=product_rules
                if 19<=label<=48:
                    extended=dict(product_rules,J=['*D',('YN' if label<34 else 'AN') if m==1 else 'JN'],K=['*A',('DN' if label<34 else 'XN') if m==1 else 'KN'])
                for key,words in extended.items():''')
source=insert_once(source,'                    for dest,other in product_rules.items():','                    for dest,other in extended.items():')
source=insert_once(source,'        frames[label]={x:(w,0,0) for x,w in f.items()},edges','''        import tiles
        # Compute packed subproducts directly at the cut. No new label enters a child.
        def segment(s):
            if s=='a':return base,relations
            if s=='b':
                return {x:base[swap[x]] for x in base},{x+y for x in base for y in base if swap[x]+swap[y] in relations}
            left,right=tiles.split(s)
            u,C=segment(left)
            v,D=segment(right)
            def apart(w,q):return w[0]+q[0] in C or w[1]+q[1] in D
            return ({a:sum((1 if x=='*' else u[x])*v[y] for x,y in rule) for a,rule in product_rules.items()},
                    {a+b for a,p1 in product_rules.items() for b,p2 in product_rules.items() if all(apart(w,q) for w,q in product(p1,p2))})
        def relabel(s,vv,ee):
            vals=dict(vv)
            for target,(parts,rows) in tiles.TILES.get(s,{}).items():
                assert all(len(piece)<len(s) for piece in parts)
                tables=[relabel(piece,*segment(piece)) for piece in parts]
                tiles.check(s,target,parts,rows,product_rules,[e for v,e in tables],ee)
                vals[target]=sum(prod((1 if x=='*' else v[x]) for x,(v,e) in zip(word,tables,strict=True)) for word in rows)
            return vals,ee
        f,edges=relabel(expr,f,edges)
        frames[label]={x:(w,0,0) for x,w in f.items()},edges''')
namespace["joins"]=json.loads((HERE/"joins.json").read_bytes())
namespace["splits"]=json.loads((HERE/"splits.json").read_bytes())
namespace["arm_records"]={(a,str(b)):v for a,b,v in json.loads((HERE/"arms.json").read_bytes())}
namespace["recipe"]=json.loads((HERE/"recipe.json").read_bytes())
source=source.replace("def check_policies(plan):",(HERE/"packed.inc").read_text()+"\ndef check_policies(plan):").replace("total<=60","total<=600").replace("70 if","600 if")
exec(compile(source,str(CHECK/'audit/bilateral.py'),'exec'),namespace)
