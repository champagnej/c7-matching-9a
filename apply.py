"""Usage: python apply.py path/to/original/plan.json output.json"""
import json,sys,hashlib
from pathlib import Path
raw=Path(sys.argv[1]).read_bytes().replace(b'\r\n',b'\n')
if hashlib.sha256(raw).hexdigest()!='850b897e21596c5abac3bd6a7a7b1726a6c0d545ea0b6a6dc868ed1540ea6890':
    raise ValueError('Expected Pulikkoonattu-Shivaram matching-split-9a plan at 3231bcb2530f')
p=json.loads(raw)
edit=json.loads(Path(__file__).with_name('patch.json').read_bytes())
a=p['refinement']['additional']
for new,old in edit.pop('substitutions').items():a[new]=a[old]
p.update(edit)
with Path(sys.argv[2]).open('x') as f:json.dump(p,f)
