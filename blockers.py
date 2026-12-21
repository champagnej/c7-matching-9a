"""Reconstruct right-side blockers directly from the original rows and state contacts."""
from pathlib import Path
from itertools import combinations
from collections import Counter
import sys
if not __debug__:
    raise RuntimeError("Enable assertions")
sys.path.insert(0,str(Path.cwd() / 'audit'))
import bilateral

def inspect_rows(doc, states, contact, plan, keys, edits):
    changes = plan['row_variations']
    assert set(changes) == {'right'}
    right = changes['right']
    mapping = {(slot,old): new for slot,old,new in edits}
    paired = {i for group in plan['couplings'] for i in group['rows']}
    old_rows = []
    def tags(row,ids):
        slots = [j for j,x in enumerate(row) if states[x][5]]
        return {j:(g,states[row[j]][5]) for j,g in zip(slots,ids,strict=True)}
    for block, rows in enumerate(doc['blocks']):
        for _, raw, _ in rows:
            old = [mapping.get((s,x),x) for s,x in enumerate(raw)]
            i = len(old_rows)
            # Paired policies occupy their own namespace, disjoint from all additions.
            old_rows.append((block,old,{} if i in paired else tags(old,plan['tags'][i])))
    assert len(old_rows) == 6329
    edges = {(0,1),(0,3),(1,4),(2,3),(2,4)}
    def unresolved(a,b):
        i,x,u = a
        j,y,v = b
        if i!=j and tuple(sorted((i,j))) not in edges:
            return False
        if any(not contact(s,t) for s,t in zip(x,y,strict=True)):
            return False
        return not any(v.get(slot)==(g,-sign) for slot,(g,sign) in u.items())
    targets = [(b,row,tags(row,ids)) for b,row,ids,order in right['add']]
    assert len(targets)==14 and not any(unresolved(x,y) for x,y in combinations(targets,2))
    hits = Counter()
    for row in targets:
        blockers = [i for i,old in enumerate(old_rows) if unresolved(row,old)]
        print(row[0],row[1],blockers)
        hits.update(blockers)
    assert set(hits)==set(right['drop']) and len(hits)==len(right['drop'])==140
    assert not set(hits)&paired
    print('PASS blocker multiplicities',Counter(hits.values()),'by block',Counter(old_rows[i][0] for i in hits))
    raise SystemExit(0)

bilateral.structure = inspect_rows
bilateral.run()
