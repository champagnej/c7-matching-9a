# Reusing frozen pairs on right branches in a matching construction for the seven-cycle

Jason Champagne · 22 December 2026

We propose the provisional lower bound

$$\Theta(C_7)>\frac{325885306028001}{10^{14}}=3.25885306028001.$$

The [conditional construction](../conditional/README.md) gave 3.25885300548532. This revision increases the cutoff by **0.00000005479469**. The [certificate](test/), [replay instructions](REPLAY.md) and [arithmetic evidence](evidence/) accompany the result. The placement, matching and finite conversion arguments remain open to independent mathematical review.

## Why use the right branch?

In a product construction, two words are distinguishable if some shared coordinate separates their symbols by at least two steps around the cycle. The previous construction reused a previously computed pair of lists inside the left child of a private column. It kept the right child ordinary. This restriction excluded a second use of the pair, even when that use could occupy separate coordinates.

There is a cost to the second use. An enlarged family of words can lose a separation that the old family supplied. A change to a second family can restore the separation. If several enlargements need the same change, we pay for it once. If another column already separates the words, we may avoid that cost altogether.

The search represented each proposed enlargement and its required changes as vertices of a directed graph. Implication edges required every accepted enlargement to include its costs. A minimum cut selected a set of changes using estimated weights. The final checks use the [selected records](test/arms.json) and the integer schedule. They make no optimality assumption about this selection.

## Local rule and example

Use the notation of the [recursive construction](../recursive/PROOF.md) and [conditional lists](../conditional/README.md). Within a chosen column, split its right child into a prefix and a suffix. Write O for the ordinary union of A and D on the prefix. The frozen pair P and Q comes from the preceding level at the same prefix width. P and Q are separated using the extended coordinates. Q is separated from ordinary N on the prefix alone. Juxtaposition denotes a product on consecutive positions. A plus denotes a disjoint union.

| Right symbol | Original expansion | Permitted change |
|---|---|---|
| A | AN + ND | Replace ND with PD |
| D | DN + NA | Replace NA with PA |
| N | NN + OD + OA | Replace OD with QD when needed for A, and OA with QA when needed for D |

For example, compare the new term PD with the terms in an N expansion. Against NN or a term ending in A, the suffix D supplies separation. Against a term also ending in D, the suffix cannot help. Changing OD to QD lets P and Q supply separation in the same extended prefix. The other A term, AN, separates from QD on the suffix. Against H = HN + NV, the D suffix separates from N and V. Reflection interchanges A with D and H with V. Within a modified N, NN separates from both odd suffixes and the two odd suffixes separate from each other. Each obligation is local to a specified row and root summand.

The [geometry program](geometry_arms.py) expands the affected terms into three factors and checks their internal pairs and the remaining comparisons across rows. It checks **46,198** additional pairs of terms. The public joins and matching choices remain fixed. The [parent comparison](provenance_check.py) checks that only the threshold, prices and multipliers changed in the schedule.

| Quantity | Count |
|---|---:|
| Intermediate and outer lists changed | 11 + 24 = 35 |
| Prefixes of width one and two | 21 + 14 = 35 |
| Replacements in A and D | 270 + 193 = 463 |
| Corresponding changes in N | 814 |
| Total changes | 1,277 |

The [record format](REPLAY.md#reading-the-records) permits direct reconstruction. The reported increment includes the refit of the balancing weights. The counts alone do not quantify the separate effects of the substitutions.

## Placement of simultaneous calls

Retain the first 2,100 letters and the eight addresses used for three primary slots and one internal terminal on each side. Reserve four regions per address. The first three serve outer left calls in increasing column order. The fourth serves the one additional right call in the list. At address $a$ and region $i$, both zero-based, the first letter is $2100+5\cdot137(4a+i)$.

The first 35 groups of five letters in a region serve the nondistinguished columns of the intermediate list. The remaining three subregions each contain 34 groups. Two serve the intermediate left calls in increasing column order, and one serves the additional right call. The innermost lists require no further calls. The maximum private spans from the inner to the outer level are 34, 35 and 36 groups, with the outer span using the original private space. The total extent is

$$2100+8\cdot4\cdot5(35+3\cdot34)=24020.$$

A left call and a right call can occur together because they use disjoint prefixes and different storage. A comparison using P versus Q requires the same preceding list, ordered prefix and region at a given address. Q versus ordinary N uses only the prefix. Within one term, distinct realizations descend to a differing factor. Unused positions remain free. No right summand choice changes a subsequent matching decision.

The program checks local separation and the region indices. The inherited argument must still identify a shared physical address whenever different requests require a joint comparison. This condition, the matching argument and the passage to a finite code merit independent review. The finite code itself has not been enumerated.

## Evidence and attribution

The integer, packed and per-word calculations agree on the total digest and the minimum over 1,045 gain floors. They share the matching framework and balance basis. The [precision note](REPLAY.md#precision-and-correction) explains a discrepancy in the first computation and its correction.

This work extends the [conditional release](../conditional/README.md) and uses [Nazeeh Abdul-Hadi's matching framework](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching). Earlier notes acknowledge the related contributions of Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. Jason Champagne directed the research. OpenAI ChatGPT and Codex assisted with search, implementation, verification and writing.

Please cite the [research note and software](../CITATION.bib) with the revision used.
