"""Recompute a private tree with J and K as extra labels."""
def private_pair(aux,frames,expr,tie):
    assert tie in ('YD','AX')
    from itertools import combinations,product
    from raw import plus,times
    edges,bins=frames[1]
    vals={k:plus(v) for k,v in bins.items()}
    stream=iter(expr)
    def parse():
        a=next(stream)
        if a=='a':return edges,vals
        if a=='b':
            swap=aux['flip']
            return {(swap[u],swap[v]) for u,v in edges},{x:vals[swap[x]] for x in vals}
        assert a=='('
        e,l=parse();f,r=parse()
        assert next(stream)==')'
        rules=dict(aux['binary'],J=['*D','JN' if 'J' in l else tie[0]+'N'],K=['*A','KN' if 'K' in l else tie[1]+'N'])
        def apart(x,y):return (x[0],y[0]) in e or (x[1],y[1]) in f
        l={**l,'*':{0:1}}
        for ps in rules.values():assert all(apart(x,y) for x,y in combinations(ps,2))
        out={k:plus(times(l[i],r[j]) for i,j in ps) for k,ps in rules.items()}
        new={(x,y) for x,y in product(rules,repeat=2) if all(apart(a,b) for a,b in product(rules[x],rules[y]))}
        return new,out
    e,v=parse()
    assert next(stream,None) is None
    return e,{x:({},w,{},{}) for x,w in v.items()}
