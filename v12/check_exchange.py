"""Reconstruct the exchange inputs from their reference schedule. No optimizer or third-party modules."""
from pathlib import Path
from decimal import Decimal, getcontext
import json, sys
branch = sys.argv[1] if len(sys.argv)>1 else "exchange"
assert branch in ("exchange", "paired", "trial47")
parent = "trial46" if branch == "trial47" else "trial45"

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
getcontext().prec = 60
root = Path(__file__).resolve().parent


def read(folder, name):
    return json.loads((root / folder / (name + ".json")).read_bytes())


base = read(parent, "base")
schedule = read(parent, "schedule")
recipe = read(branch, "recipe")
custom = {tuple(key): words for key, words in base["custom"]}
assert len(custom) == len(base["custom"])
ordinary = "AHB AZH BAV BBB BDH HXX VAX VBA VHV XHA XVX XZV".split()
affected = set()
for key, remove, add in recipe["edits"]:
    key = tuple(key)
    affected.add(key)
    if key[0] == "v":
        words = schedule["variants"][key[1]][3]
    else:
        if key not in custom:
            assert len(key) == 3
            custom[key] = ordinary.copy()
        words = custom[key]
    assert set(remove) <= set(words)
    words[:] = [w for w in words if w not in remove] + add
    assert len(words) == len(set(words))
base["custom"] = [[list(key), words] for key, words in custom.items()]
schedule.update({key: recipe[key] for key in ("x", "u", "numerator")})
assert base == read(branch, "base")
assert schedule == read(branch, "schedule")
for name in ("rule.py", "privaterule.py", "separator.json", "verify.py", "diamond_right_edit.py"):
    assert (root / parent / name).read_bytes() == (root / branch / name).read_bytes()
assert (len(recipe["edits"]), len(affected)) == {"exchange": (56,44), "paired": (44,44), "trial47": (39,39)}[branch]
print("PASS", len(recipe["edits"]), "edits across", len(affected), "lists. Both inputs reconstructed.")
rate = Decimal(schedule["numerator"]) / 10**30
for folder in ("trial45", "trial46"):
    other = Decimal(read(folder, "schedule")["numerator"]) / 10**30
    print(folder, branch, rate - other)
print(branch, "cutoff", rate)
