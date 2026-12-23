"""Reproduce the 18 summands and the integer lower bound in the note."""
from pathlib import Path
from itertools import combinations
from hashlib import sha256
import json
import runpy

assert __debug__
folder = Path(__file__).resolve().parent
source = (folder / "closure.json").read_bytes()
assert sha256(source).hexdigest() == "00208265449a04ee3662ae5260088ce522e8aed8ffa42013b8ef6ed714be0025"
data = json.loads(source)
patterns, trees = data["inner"]
assert len(patterns) == 18 and len(trees) == 3
check = runpy.run_path(str(folder / "closure_check.py"))
check["laws"]()
mass = check["physical"](data)
scale = check["U"]
args = (mass, 325885680, 100000000, 13)
total = check["solve"](data, *args)[0][0]
assert total > scale
previous = check["full"] - check["both"]("GL JR KL")
missing = []
for a, b in combinations(patterns, 2):
    labels = {u + v for u, v in zip(a, b, strict=True)}
    if labels.isdisjoint(previous):
        assert labels & check["full"] in ({"KL"}, {"LK"}, {"KL", "LK"})
        missing.append((a, b))
assert len(missing) == 10
print("Pairs requiring KL in the extended table", missing)
print("Pairs of final patterns", len(list(combinations(patterns, 2))))
print("Pattern   Weight rounded down to 15 decimal places")
parts = []
for tag in patterns:
    single = dict(data, inner=[[tag], trees])
    value = check["solve"](single, *args)[0][0]
    parts.append(value)
    print(f"{tag}       {value // scale}.{value % scale // 10**45:015d}")
assert sum(parts) == total
assert sum(v // 10**45 for v in parts) > 10**15
print("Sum of displayed lower bounds", sum(v // 10**45 for v in parts), "units of 1e-15")
print("Total at full precision", total, "units of 1e-60")
