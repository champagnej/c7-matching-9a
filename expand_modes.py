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
assert set(delta)-{'policies'}=={'numerator','x','u','modes'}
manifest=json.loads((HERE/(name+'-rows.json')).read_bytes())
sys.argv=['spread.py','--plan',str(HERE/'base.json'),'--claim',str(HERE/(name+'-totals.json'))]
assert sha256((HERE/'base.json').read_bytes()).hexdigest()=='373a68412da444f38b7830453e8b4f7cdc6ce20a668ed2d2e2f798cfabb65088'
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
                    yield (('event',n,((k,r),(l,role))),),()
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
namespace=dict(__name__='__main__',__file__=str(ROOT/'audit/spread.py'),events=events,renamed=renamed,delta=delta)
exec(compile(source,str(CHECK/'audit/spread.py'),'exec'),namespace)
