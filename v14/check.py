"""Check the file manifest, geometry, nested packing, and saved arithmetic reports."""
from decimal import Decimal, getcontext
from hashlib import sha256
from itertools import product
from pathlib import Path
import json
import re
import runpy
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
TOTAL = "3d421d211c9a0dbeefdda4203b881710e8a92e9b9244d88113ebbd8ea6c7d836"
getcontext().prec = 60


def load(i, field):
    folder = ROOT if i != 53 else ROOT.parent / "v13"
    return json.loads((folder / f"trial{i}" / (field + ".json")).read_bytes())


def checksums():
    for line in (ROOT / "SHA256SUMS.txt").read_text().splitlines():
        expected, path = line.split("  ", 1)
        assert sha256((ROOT / path).read_bytes()).hexdigest() == expected, path


def packing():
    # This grid check is a diagnostic for the packing search. The geometry
    # program tests the underlying products and their external comparisons.
    tables = runpy.run_path(str(ROOT / "trial60/tiles.py"))["TILES"]
    grid = {"A": "A", "D": "D", "N": "N", "X": "DN", "Y": "AN", "*": "ADN"}
    counts = {"X": 0, "Y": 0}
    nested = 0
    for tree, labels in tables.items():
        for target, (parts, rows) in labels.items():
            counts[target] += 1
            used = set()
            for row in rows:
                assert len(row) == len(parts)
                cells = set(product(*(grid[a] for a in row)))
                assert not cells.intersection(used), (tree, target, row)
                used.update(cells)
                for part, a in zip(parts, row):
                    if a in tables.get(part, {}):
                        assert len(part) < len(tree) and a == "X"
                        nested += 1
    assert counts == {"X": 14, "Y": 1} and nested > 0
    print("Disjoint boxes within each rule", counts, "nested X occurrences", nested)


def comparison():
    for i in (55, 56):
        assert load(i, "base") == load(53, "base")
        old, new = load(53, "schedule"), load(i, "schedule")
        assert old.keys() == new.keys()
        assert {k for k in old if old[k] != new[k]} == {"x", "u", "numerator"}
    for i in range(55, 61):
        assert load(i, "schedule")["modes"] == load(53, "schedule")["modes"]
        assert load(i, "separator") == load(53, "separator")
        if i > 56:
            assert (ROOT / f"trial{i}/tiles.py").read_bytes() == (ROOT / "trial56/tiles.py").read_bytes()
    for i in (57, 60):
        a, b = [load(j, "schedule")["policies"] for j in (i-1, i)]
        print("Changed policies", i, sum(x != y for x, y in zip(a, b, strict=True)))
    a, b = [load(j, "base")["couplings"] for j in (57, 58)]
    assert len(a) == len(b) == 43
    assert sum(x != y for x, y in zip(a, b)) == 32
    for x, y in zip(a, b):
        def roles(c):
            i, j, *q = c["query"]
            return q[i], q[j]
        assert roles(x) == roles(y)
    assert load(58, "base")["closed"] == [[2,20,24,2,21], [2,38,22,3,21]]
    assert load(59, "base")["closed"] == [[2,29,20,2,21], [2,24,27,3,21]]
    assert load(59, "base")["closed"] == load(60, "base")["closed"]


def reports():
    previous = first = Decimal(load(53, "schedule")["numerator"]) / 10**30
    for i in range(55, 61):
        folder = ROOT / f"trial{i}"
        n = load(i, "schedule")["numerator"]
        cutoff = Decimal(n) / 10**30
        assert cutoff > previous
        digests = set()
        for name in ("verify", "audit_modes", "expand_modes", "geometry"):
            log = (folder / (name + ".log")).read_text()
            assert re.search("^PASS ", log, re.M), (i, name)
            if name in ("verify", "audit_modes"):
                assert str(n) in log
            if name != "geometry":
                digests.add(re.search(r"(?:total SHA-256|Z digest) ([0-9a-f]{64})", log)[1])
        assert len(digests) == 1
        print(i, cutoff, "increment", cutoff - previous, flush=True)
        previous = cutoff
    assert digests == {TOTAL}
    assert cutoff == Decimal("3.25885254044938")
    assert cutoff - first == Decimal("0.00000002486510")


if __name__ == "__main__":
    if not __debug__:
        sys.exit("Enable Python assertions")
    checksums()
    comparison()
    packing()
    reports()
    for i in range(55, 61):
        subprocess.run([sys.executable, "-B", str(ROOT / f"trial{i}/geometry.py")], check=True)
    print("PASS file hashes, changes, grid, saved reports and geometry. See REPLAY.md for arithmetic.")
