"""Right slot 0. Selector zero fixes an even/odd word. 37 and 76 are v8 policies."""
from collections import Counter
from copy import deepcopy

def transform(m,edits):
    table=deepcopy(m.right)
    mods={i:(h,r,d) for i,h,r,d in edits}
    assert len(mods)==len(edits)
    hist=[]
    for b,block in enumerate(m.rd['blocks']):
        for _,row,_ in block:
            tags=tuple((s,*m.markers[v]) for s,v in enumerate(row) if m.markers[v] is not None)
            hist.append((row,b,tags))
    assert len(hist)==6189 and set(mods)<=set(range(len(hist)))
    assert m.plan['policies'][37]==[[m.Z,0,-2]]
    for i,(h,r,d) in mods.items():
        row,b,tags=hist[i]
        assert h in (6,39) and d in {6:(0,76),39:(0,37)}[h]
        k=1 if h==6 else 2
        assert i not in m.pairs and tags[0]==(0,k,r) and m.ids[i][0]==h
        if d:assert m.specs[d]==(False,k)
        D=tuple((z,a) for z,(_,_,a) in zip(m.ids[i],tags,strict=True))
        raw=m.v4.times(*(m.value(s,v) for s,v in enumerate(row)))
        temp=Counter(table[b][(),D])
        temp.subtract(raw)
        assert min(temp.values())>=0
        if +temp:table[b][(),D]=+temp
        else:del table[b][(),D]
        if d==37 and r:continue
        if d:D=((d,r),)+D[1:]
        else:
            D=D[1:]
            raw=m.v4.times(raw,{k:(367**k+(-1)**r*277**k)//2})
        val=Counter(table[b].get(((),D),{}))
        val.update(raw)
        table[b][(),D]=val
    counts=Counter()
    for i,j in m.sc.contacts(m.g,hist):
        if i not in mods and j not in mods:continue
        if any(mods.get(x)==(39,1,37) for x in (i,j)):
            counts['deleted']+=1
            continue
        a,b=hist[i][2],hist[j][2]
        matches=[s for s,k,r in a if (s,k,1-r) in b]
        if any(matches): # all changes are in slot zero
            counts['other']+=1
            continue
        assert matches==[0]
        assert i not in m.pairs and j not in m.pairs
        hi=mods[i][2] if i in mods else m.ids[i][0]
        hj=mods[j][2] if j in mods else m.ids[j][0]
        if hi==hj:counts['same']+=1
        else:
            assert (hi==0 and a[0][2]==0) or (hj==0 and b[0][2]==0),(i,j,hi,hj)
            counts['even P']+=1
    print('right edits',len(edits),Counter(mods.values()),'affected contacts',counts,flush=True)
    return table
