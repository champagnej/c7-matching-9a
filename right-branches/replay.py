from pathlib import Path
from hashlib import sha256
import sys,json,subprocess
assert __debug__
target=3258853060280010000000000000000
digest='f0e480249fafa2054aa22fa9bb71df4797a6e9f6b12b861def2b07def9296bf0'
floor=228667083951718916805548
def read(p):return json.loads(Path(p).read_bytes())
def files():return {x:sha256((Path('test')/x).read_bytes()).hexdigest() for x in ('schedule.json','recipe.json','joins.json','base.json','separator.json','splits.json','arms.json')}
def audit(logs=Path('.'),results=Path('test')):
 data=read(results/'schedule-totals.json')
 assert data['threshold']==target==read('test/schedule.json')['numerator']
 assert len(data['demand'])==72 and len(data['gains'])==1045 and min(data['gains'])==floor
 assert sha256(data['total'].encode('ascii')).hexdigest()==digest
 for n in ['verify','audit_modes','expand_modes']:
  s=(logs/(n+'.log')).read_text()
  assert digest in s and str(floor) in s and 'PASS' in s and 'Traceback' not in s,n
 for n,words in [('structure',['PASS geometry','2699','2411','23688','PASS recursive geometry','PASS 30 private splits']),('geometry_arms',['PASS stage 2 72 lists 23688','PASS right subtree comparisons 46198 changes 1277','PASS allocation arithmetic, 24020']),('contact_check',['PASS public width 10','PASS public width 11'])]:
  s=(logs/(n+'.log')).read_text()
  assert all(x in s for x in words) and 'Traceback' not in s,n
 print('PASS geometry, contact masks, three arithmetic paths',target,digest,floor)
 print('inputs',json.dumps(files(),sort_keys=True))
def replay():
 frozen=files()
 for file in ('structure','geometry_arms','contact_check','test/verify','test/audit_modes','test/expand_modes'):
  assert files()==frozen
  print('running',file,flush=True)
  with open(Path(file).name+'.log','xb')as log:
   args=['test','data/bpz_seed.json'] if file=='structure' else []
   subprocess.run([sys.executable,'-B','-u',file+'.py',*args],stdout=log,stderr=subprocess.STDOUT,check=True)
  assert files()==frozen
 audit()
 for name in ('schedule-totals.json','schedule-rows.json'):assert read(Path('test')/name)==read(Path('evidence')/name)
 print('PASS recomputed demand, totals, gain floors, conditional manifest and basis')
if __name__=='__main__':
 if sys.argv[1:]==['run']:replay()
 elif sys.argv[1:]==['receipts']:audit(Path('evidence'),Path('evidence'))
 elif not sys.argv[1:]:audit()
 else:raise ValueError('use run or receipts')
