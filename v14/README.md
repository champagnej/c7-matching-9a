# Nested product substitutions in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v14

We propose the provisional lower bound **Θ(C₇) > 3.25885254044938** for the Shannon capacity of the seven-cycle. The increase over [v13](https://github.com/champagnej/c7-matching-9a/blob/18c89bf7a77b66143ce21c8f45eb2148ac502620/v13/README.md) is **0.00000002486510**. Three local arithmetic calculations agree. The matching argument and its implementation await independent review.

## 1. Where the increase came from

The previous construction used lists of products with four columns. Two lists also determine weights inside larger blocks. Small edits to their rows gave little room for improvement. We kept those rows fixed and changed how the factors in their columns were built. The first two steps below do just that. Once the new factors were available, it became useful to change which products the schedule requests.

| Trial | Change from preceding row | Provisional cutoff | Increase × 10⁹ |
|---|---|---:|---:|
| [53](../v13/trial53/) | v13 reference | 3.25885251558428 | |
| [55](trial55/) | Repack private factors | 3.25885252872811 | 13.14383 |
| [56](trial56/) | Revise the packing and reuse improved factors inside larger ones | 3.25885253077195 | 2.04384 |
| [57](trial57/) | Add request choices and refit their probabilities | 3.25885253922383 | 8.45188 |
| [58](trial58/) | Change 32 of the 43 paired requests | 3.25885253942120 | 0.19737 |
| [59](trial59/) | Reassign the factors in both shared lists | 3.25885254004507 | 0.62387 |
| [60](trial60/) | Search the request choices and refit again | **3.25885254044938** | **0.40431** |

The final column gives consecutive differences in billionths. The order matters. These increments measure the path taken. They need not be additive effects in a different order. Trial 54 was a search with fixed factors and produced no new certificate.

## 2. An example from the first rule

A private factor is assembled on a binary tree. A cut partitions the tree into ordered subtrees. A row selects one label per subtree. Two rows are separated if one position separates every possible pair of words selected from those two factors. In the first X rule in [the table](trial60/tiles.py), consider two of the products on a six-part cut.

| Product | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| First | D | N | N | N | * | A |
| Second | N | A | N | N | D | * |

The D and N factors in position 1 already separate this pair. The stars omit a factor in positions 5 and 6 respectively. Each omission contributes weight one and cannot witness separation. The pair illustrates why a star can be useful. Each product still has to pass every other comparison in its list and the external comparisons for X.

### Finding the products

For the packing search, encode each of A, D and N by its own symbol. Encode X by {D,N}, Y by {A,N}, and a star by {A,D,N}. These are labels for a search grid. They do not identify X or Y with a union of the original word sets. A row occupies the Cartesian product of its symbol sets. Keep rows satisfying the required external comparisons, and maximize total weight subject to at most one selected row covering each grid cell. A useful reduction is to begin with single cells and score a larger box by its weight minus the weight displaced. Select disjoint profitable boxes and retain the unused admissible single cells.

The final table specifies 14 X rules and one Y rule. Its cuts have four to six parts. The [comparison program](check.py) checks grid disjointness separately within each rule and finds 73 occurrences of a revised X in the selected child positions. The actual separations are checked on the product trees. Disjointness on the search grid alone would be insufficient.

### Why nesting preserves the required comparisons

The [private rule](trial60/privaterule.py) gives a relation on the labels that records which pairs are separated. At a changed X the required neighbors are A and V. At a changed Y they are D and H. The other labels at that node keep their original definitions. No comparison between the two replacement labels is required.

For each replacement, [the rule checker](trial60/tiles.py) first verifies that the cut reconstructs the same tree in order. It checks every pair of distinct products for a separating part. It also expands each required neighbor on that cut and checks every replacement product against every term of the expansion. An unchanged child satisfies its original comparisons. Every changed child is strictly smaller, so induction supplies the advertised comparisons there. The parent may therefore use each checked child relation. The sum of the product weights replaces the old weight of that label. The [geometry program](trial60/geometry.py) separately reconstructs the substitutions and tests the comparisons down to the five-coordinate factors.

## 3. Fitting the schedule

Trials 55 and 56 retain the v13 base data. Only the cutoff and the balance vectors x and u change in the schedule. The new product definitions live in the replay programs, so copying the new schedule into the old verifier would miss the change.

Trial 57 changes 34 request policies. The paired step holds the two distinguished roles in order and changes their surrounding products. Trial 59 changes the closed lists from (20,24,2,21) and (38,22,3,21) to (29,20,2,21) and (24,27,3,21). The first also appears directly in policy 39. We changed that use too and rebuilt the internal weights. Trial 60 changes 13 policies. The separator data and schedule modes remain fixed throughout.

We ranked choices by the change predicted at the current weights, optimized mixtures, rounded probabilities to integer numerators, and recomputed the balances and total. A favorable prediction never establishes the cutoff. [The search record](SEARCH.md) gives the controls, limits and unsuccessful tests.

## 4. Verification and scope

Run [the checks](REPLAY.md) from a full copy of this repository. The files include all selected inputs and checkers. Regenerating the exploratory search is separate from verifying the result. The local calculations share code and mathematical assumptions. In particular, independent scrutiny of the interpretation of omitted factors, the two uses of the closed lists, and the information available when requests are made would be valuable. We make no claim of optimality or priority.

This work builds on [Nazeeh Abdul-Hadi’s matching construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7), refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram, and the earlier [schedule and proof changes](../v12/PAPER.md) and [four-column substitutions](../v13/README.md). Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, implementation, computation, verification and drafting. Anthropic Claude and Google Gemini Neon contributed to earlier exploration and review as described in the [repository overview](../README.md).
