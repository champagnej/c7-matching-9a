"""Enumerate feasible paired substitutions. Python 3.10+, standard library only."""
from contextlib import redirect_stdout
from io import StringIO
from itertools import combinations
from pathlib import Path
import json
import runpy
import sys

ROOT = Path(__file__).resolve().parent


def candidates(words, separates, active, replacements="FZ"):
    """Yield legal edits. separates(i, a, b) tests column i, indexed from zero."""
    words = list(words)
    if not words or len(set(words)) != len(words) or len(set(map(len, words))) != 1:
        raise ValueError("Expected distinct rows of equal length")

    def witnesses(a, b):
        return [i for i, (u, v) in enumerate(zip(a, b))
                if "*" not in (u, v) and separates(i, u, v)]

    if any(not witnesses(a, b) for a, b in combinations(words, 2)):
        raise ValueError("An input comparison lacks a separating column")

    for i in active:
        for a in words:
            if a[i] != "A":
                continue
            for b in words:
                if b[i] != "X":
                    continue
                j = a[:i] + "J" + a[i+1:]
                k = b[:i] + "K" + b[i+1:]
                rest = [w for w in words if w not in (a, b)]
                if any(not witnesses(k, w) for w in rest):
                    continue
                for h, symbol in enumerate(a):
                    if h == i or symbol not in replacements:
                        continue
                    x = j[:h] + "N" + j[h+1:]
                    if not witnesses(x, k) or any(not witnesses(x, w) for w in rest):
                        continue
                    yield {"old": [a, b], "new": [x, k], "columns": [i, h],
                           "transfers": [{"row": w, "before": witnesses(a, w),
                                          "after": witnesses(x, w)}
                                         for w in rest if not witnesses(j, w)]}


def example(branch="paired"):
    """Enumerate candidates before comparing them with the stored selections."""
    if not __debug__:
        raise RuntimeError("Enable assertions")
    assert branch in ("paired", "trial47")
    folder = ROOT / branch
    parent = "trial46" if branch=="trial47" else "trial45"
    saved = sys.argv
    try:
        sys.argv = [str(folder / "geometry.py"), str(folder)]
        with redirect_stdout(StringIO()):
            tables = runpy.run_path(sys.argv[0])
    finally:
        sys.argv = saved
    base = json.loads((ROOT / parent / "base.json").read_bytes())
    sched = json.loads((ROOT / parent / "schedule.json").read_bytes())
    custom = {tuple(key): words for key, words in base["custom"]}
    default = "AHB AZH BAV BBB BDH HXX VAX VBA VHV XHA XVX XZV".split()
    # The final base supplies only the shape inventory for implicit lists.
    for shape, _ in tables["base"]["custom"]:
        if tuple(shape) not in custom:
            assert len(shape) == 3
            custom[tuple(shape)] = default
    cases = [(key, key, words) for key, words in custom.items()]
    for index, (h, j, _, words) in enumerate(sched["variants"]):
        shape = [(k % 100 - 1) % 9 + 1 for k in sched["policies"][h][j][2:]]
        cases.append((("v", index), shape, words))
    results = []
    for key, shape, words in cases:
        blocks = [tables["table"](k) for k in shape]

        def separates(i, a, b):
            block = blocks[i]
            return a in block and b in block and tables["gap"](block[a], block[b])

        active = [i for i, k in enumerate(shape) if 2 <= k <= 9]
        for edit in candidates(words, separates, active):
            results.append({"key": key, **edit})
    selected = json.loads((folder / "recipe.json").read_bytes())["edits"]
    found = {(r["key"], tuple(r["old"]), tuple(r["new"])) for r in results}
    assert len(selected) == (39 if branch=="trial47" else 44)
    assert all((tuple(k), tuple(a), tuple(b)) in found for k, a, b in selected)
    print(f"{len(cases)} lists, {len(results)} feasible edits, all {len(selected)} selected edits recovered",
          file=sys.stderr)
    return results


if __name__ == "__main__":
    print(json.dumps(example(sys.argv[1] if len(sys.argv)>1 else "paired"), indent=2))
