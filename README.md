# A fourteen-row exchange for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v5

We propose **Θ(C₇) > 3.2588521367925766** under the matching argument. The trial numerator is 3258852136792576600000000000000 over 10³⁰. This is 9.43770044 × 10⁻⁹ above the displayed [Pulikkoonattu and Shivaram bound](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) and about 5.086 × 10⁻⁹ above [v4](https://github.com/champagnej/c7-matching-9a/tree/80d6c32024422e911cab132caf1e47b22a10330c). The result is provisional and awaits independent review.

## The exchange

A row represents a family of partial words. Its contribution depends on the positions it specifies and on the matching requests it makes. A smaller list of rows can have greater total weight.

We retain v4’s left side, 36 pools, 39 custom product lists and policy definitions. On the right, we remove 140 of 6,329 rows and add 14, leaving 6,203. We refit the numerical parameters. The entries below are zero-based grammar state IDs after the original slot replacements.

| Right block | Three states | Request policy IDs in slot order | Rows |
|---|---|---|---:|
| 0 | (943, 445, 1113 + 5j), j = 0 through 6 | none | 7 |
| 2 | (940, 1442, 1123 + 5j), j = 0 through 4 | 6 | 5 |
| 2 | (940, 1442, 1117) | 6, 93 | 1 |
| 2 | (940, 1442, 1112) | 6, 37 | 1 |

We first found the seven unmarked rows in block 0. Each conflicts with four original rows under the witness tests. Searching additional request policies in block 2 yielded seven more rows with 17 conflicts each. Seven original rows occur twice, so the union has 7 × 4 + 7 × 17 − 7 = 140 rows. The search charged each deletion once and refitted the surviving configuration. Overlap by itself gives no guarantee of improvement.

The optional blockers.py scan reconstructs this union from the original lists and the audit’s state contacts without using the patch’s row reconstruction helper. It also checks the comparisons required among the additions. Blocks 0 and 2 are nonadjacent, so cross-comparisons between them are unnecessary.

## Why the argument still applies

The comparison tests in matching/geometry.tex apply within each block and across edges 01, 03, 14, 23 and 24. Deletion preserves the witnesses for surviving rows. The added rows have slot widths 7, 13 and 10, and at most two request marks. The right side has no supplies. Each required comparison involving a new row has a fixed witness or a same-slot, same-policy request with opposite roles. No paired row was removed. We remap their indices after deletion. The outer selector, reserved positions and scheduling rules are unchanged.

The row count on either side is bounded by 6,329 and no new policies or roles are needed. This preserves the finite estimates below. Only the local weights and their fitted parameters have to be recomputed.

## Inherited construction

[Version 3](https://github.com/champagnej/c7-matching-9a/tree/aa99a3210a9ebeb1e192372066994a6a42701e2d) used 36 matching pools. It chose one standard list of products for many different requests. But a product that works well at one width may be less useful at another. In v4 we kept the pools and policies fixed and replaced the lists for 39 ordered combinations of widths and private codes. We tried local exchanges of products and refitted the numerical parameters. The v4 increase over v3 is about 2.584 × 10⁻⁹.

In plan.json each entry of custom gives an ordered physical shape and its complete replacement list. Each string names one Cartesian product, with one symbol per entry. A star leaves a private entry free and cannot witness separation. Unlisted shapes keep their previous lists.

The starting refinement builds on [our earlier branch-specific helpers](https://github.com/champagnej/c7-matching-9a/tree/455afa338a219aca4ebc90817319ec9cb48a9dbc), the conditional product splits of Pulikkoonattu and Shivaram, [Kamieth’s refinement](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af), and [Abdul-Hadi’s matching construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Changes to the argument

Use the definitions and proofs in the cited matching directory with q = 36. Pool k and its duplicate 100 + k, for 1 ≤ k ≤ 18, have the same physical width 1 + ((k − 1) mod 9). The identifiers are distinct in the schedule, price vectors, signature counts and balance equations. Private labels still start at 19. The qualified pool identifiers are never private codes. Singleton code selection is unchanged.

For each shape, every pair of distinct products has a coordinate whose two symbols are separated in that coordinate’s physical frame. Thus their union is separated across products. Within a product the original component codes apply. The shape determines the entire list before roles are selected, so competing assignments at the same request use the same list. Sum product weights separately for each role vector as before. The same replacements apply to both closed lists inside the grammar. The list sizes affect the weights, but there are still at most 16 role vectors for four entries.

The order of supply marks and the two distinguished positions of each coupled request stay fixed. The separation proof uses agreement of the instruction at a common address, hence agreement of the pool, followed by agreement of the reserved positions. Duplicating pools preserves that implication. Every block has at most two supply marks. The reservation argument still uses at most 6 × 192 × 3 < 4096 entries per pool per copy. There are 107 ordinary policies and 43 paired policies.

The counting argument in count.tex now has at most 1 + 72 + 72² = 5257 signatures. The first-batch factor uses 37 choices including absence. The spare-place coefficient is 36 × 8192 = 294912. For the end-effects estimate take L = R = 10⁴⁰, h = 10²⁴, N = 10⁵⁰⁰ Z and copy length 2100. Then 1 + 1/L + 294912/R < 2, preserving the induction for interior sizes. With log 37 < 4, log 10 < 3 and log 4 < 7/5, the revised cost is at most

    4/L + 2100 (2/L + 294912/R) (7/5) + (294912/R)(1 + 41 × 3)
    = 903616252 / 10^40 < 10^(-31).

The parameter count is at most 5 × 6329² × (512 × 16)⁴ + 5257 + 1 < 10³⁰. The final expansion checks the remaining finite inequalities with the actual totals. This does not extend any Lean proof to the new input.

## Checks and limitations

The primary checker, C-assisted audit and expansion passed locally. The first two check 12,875,466 required left comparisons and 12,326,526 right comparisons. The C scanner accepts two fields on one geometry, so we run it once per side with the actual tags in the first field. A redundant second field converts ordered supplies to same-slot requests. A real supply witness also passes this weaker test. The first field must pass in its own right.

The arithmetic checks agree on the total and 486 gain floors. The least scaled gain is 7943015447213424411832439, above 10²³. The expansion covers 57,460,032 alternatives, 72 balance equations and 21 final inequalities. The total digest is `4788c467c51fb67c9963f3c446acc89b7f9d6f8d37ae8ff926b02f067c2e1b83`. The local primary run accelerated integer elimination with GMP and rechecked the equations with Python integers. The commands below use ordinary Python integers.

The programs share input data and a row reconstruction helper. They provide computational checks of this specific plan, without external peer review or formal verification.

## Replay

The older apply.py and patch.json are unused here. Use a fresh checkout of the pinned upstream revision. Set E to the absolute directory containing this note. Use a new output path for totals. Keep Python assertions enabled.

```sh
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
python3 matching/bilateral.py --plan "$E/plan.json" --save totals.json
python3 audit/bilateral.py ./allpairs ./bilateral "$E/plan.json" totals.json
python3 audit/spread.py --plan "$E/plan.json" --claim totals.json
python3 "$E/blockers.py" ./allpairs ./bilateral "$E/plan.json" totals.json
```

The last command is optional. The patch also sets binary input and output for the all-pairs scanner on Windows. Keep assertions enabled in Python and C.

Plan SHA-256 is `df6725dc3c5408b99d413e78651324e9fad3e2f2d81a55b282220221e47672ad`. Patch SHA-256 is `fe7148d86c2313100e402a5207e04ce83e3d6abefa6069d6093dd06f7331c9ba`.

## Citation and disclosure

Jason Champagne (2026). *A fourteen-row exchange for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v5. Cite the exact Git commit of the evidence you use.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, verification and drafting. Anthropic Claude provided earlier research suggestions. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts.
