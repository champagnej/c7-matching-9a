"""Reproduce the 14 summands and the integer lower bound in the note."""
from pathlib import Path
from itertools import combinations
from hashlib import sha256
import json
import runpy

assert __debug__
folder = Path(__file__).resolve().parent
source = (folder / "inside.json").read_bytes()
assert sha256(source).hexdigest() == "f038f09e33547f19778b8832ca24711ec0c9d93b961338b5f26b2961409ac4b4"
data = json.loads(source)
patterns, trees = data["inner"]
shared = {1, 3, 5, 7}
common = set.intersection(*(set(data["public"][i]) for i in shared))
assert len(common) == 32
assert [s for i, s in data["rows"][0] if i in shared] == patterns
check = runpy.run_path(str(folder / "inside_check.py"))
check["laws"]()
mass = check["physical"](data)
scale = check["U"]
args = (mass, 325885679, 100000000, 15)
total = check["solve"](data, *args)[0][0]
assert total > scale
print("Shared five-letter words", len(common))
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
