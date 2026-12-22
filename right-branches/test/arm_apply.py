"""Rebuild all affected occurrences as triples left, right prefix, right suffix."""
from itertools import combinations,product
from pathlib import Path
import json
from tiles import split
from raw import plus,times
def index(level,key):return (level,tuple(key)if isinstance(key,list)else key)
changes={index(a,b):row for a,b,row in json.loads(Path(__file__).with_name('arms.json').read_bytes())}
def adapt(level,key,edits,roots,alias,PQ,new,W,tables,tree,target,rel,sym):
    rec=changes.get(index(level,key))
    if rec is None:return W
    col,k,operation=rec
    i=next(i for i,z in enumerate(edits)if z[0]==col)
    s=edits[i][1]
    p,q=split(split(s)[1])
    size,a=tree(p,None)
    assert size==k
    _,b=tree(q,None)
    a['P'],a['Q']=PQ[k]
    u,rules=roots[i]
    left=target|sym('PQ QN LH LR LI LV RI RV'.split())
    middle=rel|sym('PQ QN'.split())
    assert not any((x,x) in left for x in u)
    choices=set(map(tuple,operation))
    assert len(choices)==len(operation)
    chunks={}
    masses={}
    normal=dict(B='BB HD VA DV AH',H='HN NV',V='VN NH',N='NN AA AD DA DD',A='AN ND',D='DN NA')
    def gap(x,y):
        return (x[0],y[0]) in left or (x[1],y[1]) in middle or (x[2],y[2]) in rel
    revised=[]
    for j,word in enumerate(W):
        if word[col]=='*':
            blocks=[('*','*','*')]
            mass={0:1}
        else:
            blocks=[]
            for t,(x,y) in enumerate(rules[alias[word[col]]]):
                terms=normal[y].split()
                if y in 'AD' and (j,t,y) in choices:
                    choices.remove((j,t,y))
                    terms[1]='P'+terms[1][1]
                if y=='N':
                    for side,suffix in [('A','D'),('D','A')]:
                        if (j,t,side) in choices:
                            choices.remove((j,t,side))
                            terms=[term for term in terms if term[1]!=suffix]+['Q'+suffix]
                blocks.extend((x,l,r)for l,r in terms)
            assert all(gap(x,y)for x,y in combinations(blocks,2)),(level,key,j)
            mass=plus(times(u[x],a[l],b[r])for x,l,r in blocks)
        chunks[j]=blocks
        masses[j]=({},mass,{},{})
        row=list(word);row[col]=j;revised.append(row)
    assert not choices
    edges={(i,j)for i,j in product(chunks,repeat=2)if all(gap(x,y)for x,y in product(chunks[i],chunks[j]))}
    tables[new[col]]=edges,masses
    return revised
