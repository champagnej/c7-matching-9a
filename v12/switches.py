"""Enumerate valid connected A/X switches using only the Python standard library."""
import json
from itertools import combinations
from pathlib import Path

HERE = Path(__file__).resolve().parent


def conflicts(words, edges):
    """Yield pairs with no separating position."""
    for a, b in combinations(words, 2):
        if not any((a[i], b[i]) in e for i, e in enumerate(edges)):
            yield a, b


def candidates(words, edges):
    """Return (position, replacements, resulting list) for each valid group."""
    if any(len(w) != len(edges) for w in words) or list(conflicts(words, edges)):
        raise ValueError("Expected a separated list with one symbol per block")
    for pos, allowed in enumerate(edges):
        if ("J", "K") not in allowed:
            continue
        graph = {w: set() for w in words if w[pos] in "AX"}
        for a, b in combinations(graph, 2):
            if not any(i != pos and (a[i], b[i]) in e for i, e in enumerate(edges)):
                graph[a].add(b)
                graph[b].add(a)
        unseen = set(graph)
        while unseen:
            stack = [min(unseen)]
            group = set()
            while stack:
                w = stack.pop()
                if w in unseen:
                    unseen.remove(w)
                    group.add(w)
                    stack.extend(graph[w])
            edits = {w: w[:pos] + {"A": "J", "X": "K"}[w[pos]] + w[pos+1:]
                     for w in sorted(group)}
            result = [edits.get(w, w) for w in words]
            if not list(conflicts(result, edges)):
                yield pos, edits, result


def main():
    data = json.loads((HERE / "examples.json").read_bytes())
    base = json.loads((HERE / "trial42/base.json").read_bytes())
    target = {tuple(k): sorted(v) for k, v in base["custom"]}
    count = 0
    for case in data["cases"]:
        blocks, words = case["blocks"], case["words"]
        edges = [set(map(tuple, data["edges"][str(k)])) for k in blocks]
        matches = [(i, edits) for i, edits, new in candidates(words, edges)
                   if sorted(new) == target[tuple(blocks)]]
        if len(matches) != 1 or len(matches[0][1]) != 2:
            raise ValueError(f"Unexpected switch at {blocks}")
        i, edits = matches[0]
        print(blocks, "position", i+1, edits)
        for old, new in edits.items():
            alone = [new if w == old else w for w in words]
            failures = list(conflicts(alone, edges))
            if not failures:
                raise ValueError(f"Unexpected legal single edit at {blocks}")
            if count == 0:
                print("  Changing only", old, "leaves a conflict", failures[0])
        count += 1
    if count != 11:
        raise ValueError("Expected 11 lists")
    print("PASS 11 paired switches, 22 single edits rejected")


if __name__ == "__main__":
    main()
