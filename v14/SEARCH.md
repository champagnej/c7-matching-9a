# Search record for the nested substitutions

These are local experiments and numerical controls. The [cutoffs](README.md) come from separate arithmetic checks.

## Order of the experiments

1. Keep the two shared lists fixed. Look for a packing of products inside one private factor on a cut of its tree. Use the separation comparisons as constraints. Reuse improved X products on smaller subtrees, then rebuild both shared tables. The full collection of selected rules is in [tiles.py](trial56/tiles.py).
2. Price three-column and four-column request patterns using the current balances. Keep improving candidates for each policy and refit probabilities with constrained sequential quadratic programming. Repeat five times, updating the prices. The two demand searches, before trials 57 and 60, each allowed 110 optimizer iterations per round. The first three rounds in the first search and round three in the second hit that cap. The final rounds terminated successfully. This does not establish a global optimum.
3. After trial 57, rank 120 pattern orientations over 4,017,216 paired placements. Take the best improving placement per pair, preserve the order of the distinguished roles, and solve again. This yielded trial 58.
4. At trial 58, compare 320 orientations across 14,042,880 placements for the two shared lists. Limit the combined private width to 40 and use 28 eligible private identifiers. Check each winner against its actual separation relation. Change both lists and the direct use of the first together before recomputing trial 59.
5. Refit the requests to obtain trial 60. At the final weights, the paired and shared placement scans above found no further positive change in their respective menus.

## Misses and limitations

An early screen treated two copies of a restricted relation differently. The validity assertion rejected a proposal before it could be fitted. We grouped the three-column placements by actual relation, excluded both restricted copies from the four-column proposal scan, and retested selected lists for separation. This excludes some possible placements. No rejected candidate entered the results.

A separate trial 58 search held the private factors fixed and removed one, two or three rows at a time from either shared list. The search tried all 56 single removals, 756 double removals and 6,552 triple removals. Two double and 344 triple searches reached their node budgets. For each list and each size four and five we also tried the first 350 removal sets ranked by the heuristic. There were 425 capped searches among those 1,400. None of these searches produced an improvement. A cap leaves the case unresolved. The budgets were 150,000 nodes per single or double removal and 12,000 per larger removal.

The scans favor patterns from previous schedules, and placement scores use local estimates. A move that only works in conjunction with another can be missed. Changing the private factors and then rerunning the placement search helped here.

## Controls

For these diagnostics we kept the trial 60 schedule choices and probabilities, substituted different helper definitions, rebuilt all affected tables and solved again for the balance vectors and approximate cutoff.

| Helper rules | Numerical estimate |
|---|---:|
| Original binary products | 3.25885252318 |
| Trial 55 definitions | 3.25885253869 |
| Trial 56 nested definitions | 3.25885254045 |

The values are rounded model estimates, unsuitable as lower bounds. To repeat the comparison, work on three temporary copies of trial 60. Append `TILES = {}` to the first copy of `tiles.py`, replace the second copy with the trial 55 file, and leave the third intact. Rebuild the private factors, books and block tables before solving the balance equations in each copy. The final integer vectors belong only to the third case. The included programs check supplied certificates. They do not perform the numerical optimization.

In a second control we allowed only the existing trial 56 choices to change probability across the same 36 policies considered for trial 57. This refit moved the estimated rate by less than 10⁻¹². Adding new choices had a substantially larger effect in that comparison.
