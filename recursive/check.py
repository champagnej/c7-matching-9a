"""Validate the saved certificate or replay it in a fresh temporary directory."""
import argparse
import csv
from decimal import Decimal
from hashlib import sha256
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

if not __debug__:
    raise RuntimeError("Use Python with assertions enabled.")
HERE = Path(__file__).resolve().parent
CERT = HERE/'certificate'
TARGET = 3258852987729600000000000000000
TOTAL = 'ec97b08ef9320102eabb52873e8621a2ad285d756a52d063df40a553b0351848'
FLOOR = 4533155973612168428993134
SCHEDULE = 'd14697726e15e492cee8d78a570ec3ff7f2e968c92ac4ed5d7308883ee05108d'
STEPS = ('verify','audit_modes','expand_modes')

def read(p):
    return json.loads(p.read_bytes())

def pin():
    for line in (HERE/'SHA256SUMS.txt').read_text().splitlines():
        h, path = line.split('  ',1)
        assert sha256((HERE/path).read_bytes()).hexdigest()==h, path
    assert sha256((CERT/'schedule.json').read_bytes()).hexdigest()==SCHEDULE
    base = HERE.parent/'v14'/'trial60'
    for name in ('base.json','separator.json','geometry.py','tiles.py'):
        assert (base/name).read_bytes().replace(b'\r\n',b'\n') == (CERT/name).read_bytes().replace(b'\r\n',b'\n'), name
    old, new = [read(loc/'schedule.json') for loc in (base,CERT)]
    assert new['numerator']==TARGET and old['modes']==new['modes']
    for a,b in zip(old['policies'],new['policies'],strict=True):
        assert [r[1:] for r in a]==[r[1:] for r in b]
    for a,b in zip(old['variants'],new['variants'],strict=True):
        assert a[:2]+a[3:]==b[:2]+b[3:]
    for field,n in (('policies',19),('variants',55)):
        assert sum(a!=b for a,b in zip(old[field],new[field],strict=True))==n
    with (HERE/'checkpoints.csv').open(encoding='utf8') as stream:
        rows = list(csv.DictReader(stream))
    for a,b in zip(rows,rows[1:]):
        assert (Decimal(b['cutoff'])-Decimal(a['cutoff']))*10**9 == Decimal(b['step_billionths'])
    assert Decimal(rows[-1]['cutoff'])*10**30==TARGET

def reports(where):
    s = (where/'structure.log').read_text(encoding='utf8')
    assert 'PASS geometry 59 variants 257 custom lists 55951 pair comparisons' in s
    assert 'PASS recursive geometry' in s
    assert [int(l.split('row pairs ')[1].split()[0]) for l in s.splitlines() if l.startswith('level ')]==[1842,1662,3834]
    for step in STEPS:
        text = (where/(step+'.log')).read_text(encoding='utf8')
        assert 'Traceback' not in text and 'PASS' in text and TOTAL in text and str(FLOOR) in text, step
        if step!='expand_modes':
            assert str(TARGET) in text and '1045' in text
        else:
            assert '72 equalities, finite endpoints, 21 direct inequalities' in text

def replay(source):
    source=source.resolve()
    assert (source/'rowvariations.py').is_file(), 'See REPLAY.md'
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        work = tmp/'certificate'
        shutil.copytree(CERT,work)
        assert not any(work.glob('schedule-*.json'))
        for step in ('structure',*STEPS):
            args = [str(HERE/'structure.py'),str(work),str(source/'data'/'bpz_seed.json')] if step=='structure' else [str(work/(step+'.py'))]
            print('Running',step,flush=True)
            with (tmp/(step+'.log')).open('wb') as stream:
                r = subprocess.run([sys.executable,'-B','-u',*args],cwd=source,stdout=stream,stderr=subprocess.STDOUT)
            output = (tmp/(step+'.log')).read_text(encoding='utf8')
            print(output,flush=True)
            r.check_returncode()
            for p in CERT.iterdir():
                if p.is_file():
                    assert (work/p.name).read_bytes()==p.read_bytes(), p
        t=read(work/'schedule-totals.json')
        assert t['threshold']==TARGET and sha256(t['total'].encode('ascii')).hexdigest()==TOTAL
        assert len(t['gains'])==1045 and min(t['gains'])==FLOOR>10**23
        reports(tmp)
    print('PASS fresh arithmetic replay')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--replay', type=Path, help='Path to patched upstream problem directory')
    args=parser.parse_args()
    pin()
    reports(HERE/'evidence')
    print('PASS saved input hashes, changes, increments and report consistency')
    if args.replay:
        replay(args.replay)
