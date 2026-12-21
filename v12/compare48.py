"""Check the numerical and structural differences from trial 47 to trial 48."""
import json
from decimal import Decimal, getcontext
from pathlib import Path

if not __debug__:
    raise RuntimeError("Enable assertions")
getcontext().prec = 60
root = Path(__file__).resolve().parent


def inputs(name):
    return [json.loads((root / trial / name).read_bytes())
            for trial in ("trial47", "trial48")]


for filename in ("rule.py", "privaterule.py", "separator.json", "geometry.py",
                 "verify.py", "diamond_right_edit.py"):
    assert (root / "trial47" / filename).read_bytes() == (root / "trial48" / filename).read_bytes()

for file, expected in [
    ("base.json", {"policies", "custom"}),
    ("schedule.json", {"policies", "variants", "x", "u", "numerator"}),
]:
    before, after = inputs(file)
    assert before.keys() == after.keys()
    assert {key for key in before if before[key] != after[key]} == expected
    changes = additions = 0
    for old, new in zip(before["policies"], after["policies"], strict=True):
        assert [v[1:] for v in old] == [v[1:] for v in new[:len(old)]]
        assert sum(v[0] for v in new) == 10**42
        changes += old != new
        additions += len(new) - len(old)
    assert (changes, additions) == (32, 48)
    if file == "base.json":
        assert all(row in after["custom"] for row in before["custom"])
        assert len(after["custom"]) - len(before["custom"]) == 13
    else:
        assert (len(before["variants"]), len(after["variants"])) == (31, 38)
        assert after["numerator"] == 3258852373170000000000000000000
        print("Rate increase", Decimal(after["numerator"] - before["numerator"]) / 10**30)
print("PASS 32 changed policies, 48 additional entries, 13 additional custom lists")
