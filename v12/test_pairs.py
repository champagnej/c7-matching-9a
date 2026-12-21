"""Test the selected switches, with and without the N edit."""
from pathlib import Path
from itertools import combinations
from collections import Counter
import runpy, sys, json

if not __debug__:
    raise RuntimeError("Enable assertions")
branch = sys.argv[1] if len(sys.argv)>1 else "paired"
assert branch in ("paired", "trial47")
folder = Path(__file__).resolve().parent / branch
sys.argv = [str(folder / "geometry.py"), str(folder)]
g = runpy.run_path(sys.argv[0])
custom = {tuple(k): v for k, v in g["base"]["custom"]}
schedule = g["sched"]
counts = Counter()
for key, old, new in json.loads((folder / "recipe.json").read_bytes())["edits"]:
    if key[0] == "v":
        h, j, _, words = schedule["variants"][key[1]]
        shape = [(k % 100 - 1) % 9 + 1 for k in schedule["policies"][h][j][2:]]
    else:
        shape, words = key, custom[tuple(key)]
    assert len(old) == len(new) == 2 and set(new) <= set(words)
    a, b = old
    x, y = new
    col, = [i for i in range(len(b)) if b[i] != y[i]]
    assert (a[col], b[col], x[col], y[col]) == ("A", "X", "J", "K")
    partial = a[:col] + "J" + a[col+1:]
    other, = [i for i in range(len(a)) if partial[i] != x[i]]
    assert a[other] in "FZ" and x[other] == "N"
    counts[a[other]] += 1
    tables = [g["table"](k) for k in shape]
    def witnesses(u, v):
        return [i+1 for i, (t, c, d) in enumerate(zip(tables, u, v, strict=True))
                if "*" not in (c, d) and g["gap"](t[c], t[d])]
    rest = [w for w in words if w not in new]
    assert all(witnesses(u, v) for u, v in combinations(rest + old, 2))
    failures = [(u,v) for u,v in combinations(rest + [partial,y],2) if not witnesses(u,v)]
    assert failures, key
    if sum(counts.values()) == 1:
        print("First list", key, "without N", failures, "with N", new)
assert counts == ({"F":38,"Z":6} if branch=="paired" else {"F":34,"Z":5})
print("PASS", sum(counts.values()), "original and final lists separate. All intermediate lists fail.")
