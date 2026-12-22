"""Check the published inputs, or regenerate the three evaluations in isolation."""
import argparse
import json
from decimal import Decimal
from hashlib import sha256
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
PARENT = HERE.parent / 'conditional' / 'test'
ANCESTOR = HERE.parent / 'recursive' / 'certificate'
CUTOFF = Decimal('3.25885306028001')
MIN = 228667083951718916805548
DIGEST = 'f0e480249fafa2054aa22fa9bb71df4797a6e9f6b12b861def2b07def9296bf0'


def check_inputs():
    for line in (HERE / 'SHA256SUMS').read_text(encoding='ascii').splitlines():
        digest, filename = line.split('  ', 1)
        assert sha256((HERE / filename).read_bytes()).hexdigest() == digest, filename
    for name in ('base.json', 'joins.json', 'separator.json', 'geometry.py', 'tiles.py', 'recipe.json', 'splits.json'):
        assert (PARENT / name).read_bytes() == (HERE / 'test' / name).read_bytes(), name
    before = json.loads((PARENT / 'schedule.json').read_bytes())['numerator']
    after = json.loads((HERE / 'test/schedule.json').read_bytes())['numerator']
    assert Decimal(after).scaleb(-30) == CUTOFF
    assert Decimal(after - before).scaleb(-30) == Decimal('0.00000005479469')
    arms = json.loads((HERE / 'test/arms.json').read_bytes())
    assert len(arms) == len({(level, str(key)) for level, key, entry in arms}) == 35
    assert [sum(a[0] == k for a in arms) for k in (1, 2)] == [11, 24]
    assert [sum(a[2][1] == k for a in arms) for k in (1, 2)] == [21, 14]
    assert sum(len(a[2][2]) for a in arms) == 1277
    assert 2100 + 8 * 4 * 5 * (35 + 3 * 34) == 24020
    assert 7**3000 < 2**8704
    saved = json.loads((HERE / 'evidence/schedule-totals.json').read_bytes())
    assert saved['threshold'] == after
    assert sha256(saved['total'].encode('ascii')).hexdigest() == DIGEST
    assert len(saved['gains']) == 1045 and min(saved['gains']) == MIN > 10**23


def run(source):
    with TemporaryDirectory(prefix='c7-replay-') as folder:
        work = Path(folder)
        for name in ('test', 'evidence'):
            shutil.copytree(HERE / name, work / name)
        assert not list((work / 'test').glob('schedule-*.json'))
        (work / 'parent').mkdir()
        for name in ('schedule.json', 'recipe.json'):
            shutil.copyfile(ANCESTOR / name, work / 'parent' / name)
        shutil.copyfile(PARENT / 'schedule.json', work / 'parent/conditional.json')
        for name in ('provenance_check.py', 'edits.json', 'geometry_arms.py', 'contact_check.py',
                     'structure.py', 'replay.py'):
            shutil.copyfile(HERE / name, work / name)

        def invoke(*args):
            subprocess.run([sys.executable, '-B', '-u', *args], cwd=work, check=True)

        invoke('provenance_check.py')
        invoke('replay.py', 'receipts')
        print('PASS saved evidence and parent comparison', CUTOFF, flush=True)
        if source is None:
            return
        for name in ('matching', 'audit', 'marks', 'data'):
            shutil.copytree(source / name, work / name, ignore=shutil.ignore_patterns('__pycache__'))
        for name in ('verify.py', 'rowvariations.py', 'allpairs', 'bilateral'):
            filename = name + '.exe' if sys.platform == 'win32' and '.' not in name else name
            shutil.copy2(source / filename, work / filename)
        try:
            invoke('replay.py', 'run')
        except subprocess.CalledProcessError:
            for log in sorted(work.glob('*.log')):
                print(log.name, log.read_text(errors='replace')[-1500:], file=sys.stderr)
            raise
        for name in ('schedule-totals.json', 'schedule-rows.json'):
            assert json.loads((work / 'test' / name).read_bytes()) == json.loads((HERE / 'evidence' / name).read_bytes())
        print('PASS fresh replay', CUTOFF, DIGEST, MIN)


if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError('Run with assertions enabled')
    parser = argparse.ArgumentParser()
    parser.add_argument('--replay', type=Path, help='Patched C7 checkout with compiled scanners')
    args = parser.parse_args()
    check_inputs()
    run(args.replay)
