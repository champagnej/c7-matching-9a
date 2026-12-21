"""Check the recorded evidence and compare the selected schedules. Python 3.10+."""
from decimal import Decimal, getcontext
from itertools import combinations
from pathlib import Path
import json, re, runpy, sys

if not __debug__:
    raise RuntimeError("Enable Python assertions")
getcontext().prec = 60
root = Path(__file__).resolve().parent


def load(t, name):
    return json.loads((root / ("trial" + str(t)) / (name + ".json")).read_bytes())


def rates():
    previous = None
    for t in (48, "49b", 50, 51, 52, 53):
        folder = root / f"trial{t}"
        numerator = load(t, "schedule")["numerator"]
        digests = set()
        for name in ("verify", "audit_modes", "expand_modes", "geometry"):
            log = (folder / (name + ".log")).read_text(encoding="utf8")
            assert re.search("^PASS ", log, re.M), (t, name)
            if name != "geometry":
                digests.add(re.search(r"(?:total SHA-256|Z digest) ([0-9a-f]{64})", log)[1])
            if name in ("verify", "audit_modes"):
                assert str(numerator) in log
        assert len(digests) == 1
        value = Decimal(numerator) / 10**30
        increment = (value - previous) * 10**9 if previous else 0
        print(t, value, "increment in billionths", increment)
        previous = value
    assert digests == {"3604467674a85f95e3d47fff19c2a3068426d4dc440a6dbe777e23bd91d5b1f0"}
    assert value == Decimal("3.25885251558428")


def compare():
    a, b = load("49b", "base"), load(50, "base")
    old = {tuple(k): rows for k, rows in a.pop("custom")}
    new = {tuple(k): rows for k, rows in b.pop("custom")}
    assert a == b and old.keys() == new.keys()
    closed = {tuple(k[1:]) for k in a["closed"]}
    edits = load(50, "recipe")["edits"]
    changed = {tuple(k) for k, _, _ in edits}
    assert len(edits) == len(changed) == 14 and len(closed & changed) == 2
    assert changed == {k for k in old if old[k] != new[k]}
    g = runpy.run_path(str(root / "trial50/geometry.py"))
    failures = 0
    for key, remove, add in edits:
        k = tuple(key)
        assert len(remove) == len(add) == 2
        assert set(old[k]) - set(new[k]) == set(remove)
        assert set(new[k]) - set(old[k]) == set(add)
        g["check"](k, old[k])
        g["check"](k, new[k])
        tables = [g["table"](i) for i in k]
        def witnesses(u, v):
            return [j for j, (t, x, y) in enumerate(zip(tables, u, v, strict=True), 1)
                    if "*" not in (x, y) and g["gap"](t[x], t[y])]
        for x, y in (("A", "J"), ("X", "K")):
            prior, = [row for row in remove if row.endswith(x)]
            final, = [row for row in add if row.endswith(y)]
            partial = prior[:-1] + y
            rest = [w for w in old[k] if w not in remove]
            for w in rest:
                if not witnesses(partial, w):
                    failures += 1
                    if k in closed:
                        print(k, prior, partial, final, "against", w,
                              witnesses(prior, w), "->", witnesses(final, w))
    print("Lost comparisons with unchanged rows after terminal substitution alone", failures)
    for before, after in (("49b", 50), (51, 52)):
        x, y = load(before, "schedule"), load(after, "schedule")
        assert x.keys() == y.keys()
        assert {k for k in x if x[k] != y[k]} == {"x", "u", "numerator"}
    x, y = load(51, "base")["couplings"], load(52, "base")["couplings"]
    assert len(x) == len(y) == 43 and sum(i != j for i, j in zip(x, y)) == 37
    assert load(52, "schedule")["modes"] == load(53, "schedule")["modes"]
    assert len(load(53, "choices")) == 8
    print("PASS 14 quartet edits, two closed lists and 37 changed paired requests")


if __name__ == "__main__":
    rates()
    sys.argv = [sys.argv[0], str(root / "trial50")]
    compare()
    sys.argv[1] = str(root / "trial53")
    runpy.run_path(str(root / "trial53/geometry.py"))
