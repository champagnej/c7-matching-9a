# Enumerating paired substitutions

The function `candidates` in [search_pairs.py](search_pairs.py) enumerates a restricted family of edits to product lists. Its input consists of distinct rows of the same length, a symmetric separation predicate and a set of eligible columns. It requires Python 3.10 or later and the standard library. The function can be used with other block tables without the matching optimizer.

## Reproducing the inventory

From the v12 directory, run

```sh
python -B search_pairs.py trial47 > candidates.json
```

The [trial 47 inventory](trial47/feasible.json) contains 173 feasible edits over 253 lists. The program starts with the trial 46 rows and uses the final shape inventory to identify five previously implicit lists. It recovers all [39 selected changes](trial47/exchanges.tsv). Of the 173 candidates, 114 are custom triples, 28 are custom quartets and 31 are variants. The 114 triples and 31 variants each restore one lost comparison. These counts describe feasible edits before any numerical ranking.

## Earlier comparison

Running the command without the trial47 argument reproduces the earlier calculation. The [reference inventory](feasible.json) contains 177 distinct feasible edits over 243 lists. The calculation uses 209 custom shapes and 34 variants. It starts with the trial 45 rows and uses the final inventory to identify six previously implicit shapes. The program consults the recorded selections only after enumerating the candidates. All 44 selected edits occur in the output.

| List type | Feasible edits | Edits restoring a lost comparison with a third row |
|---|---:|---:|
| Custom triples | 115 | 115 |
| Custom quartets | 28 | 0 |
| Schedule variants | 34 | 34 |

These counts refer to the supplied lists and the specified substitution rule. They are independent of numerical price estimates. Feasibility alone does not imply any improvement in the matching rate.

## Applying the procedure to another list

The following minimal example specifies only the comparisons needed for three rows. It illustrates the interface. The complete C₇ tables are reconstructed by [geometry.py](paired/geometry.py).

```python
from search_pairs import candidates

edges = [{"AX", "XA", "JK", "KJ"}, {"NV", "VN"}, {"VX", "XV"}]

def separates(column, a, b):
    return a + b in edges[column]

edits = list(candidates(["AZH", "XZV", "XVX"], separates, active=[0]))
assert edits[0]["new"] == ["JNH", "KZV"]
assert edits[0]["transfers"] == [{"row": "XVX", "before": [0], "after": [1]}]
```

Column numbers are zero-based. A key beginning with `v` identifies a schedule variant. Other keys contain the physical block types. The two entries in `columns` specify the J/K substitution and the N substitution, respectively. The field `transfers` records comparisons of the first modified row with unchanged rows that would fail without N.

The predicate must describe the actual block sets, and each replacement must be internally admissible. A star never witnesses separation. The procedure checks the original list and both modified rows against all remaining rows. When combining edits, check the complete resulting list again. The [44 selected edits](paired/exchanges.tsv) and [recipe](paired/recipe.json) provide a reference case.

## Attribution and scope

For results using the substitution rule, reference the [research note](PAPER.md). For experiments using the program or inventory, identify the version and the input tables. [BibTeX](../CITATION.bib) and [CITATION.cff](../CITATION.cff) are provided. The [software license](SEARCH-LICENSE.txt) covers only the new enumeration program. Upstream materials retain their respective terms.
