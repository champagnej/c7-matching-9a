# Using even words to separate different request policies

> Historical background. Counts and file names below describe the earlier schedule. The [v12 research note](../PAPER.md) and [paired inputs](../paired/) specify the current construction.

## Local proof

Use the pinned upstream files matching/geometry.tex and matching/arrays.tex for the definition of role Q and the sets N, A and D. A Q word in a width-k mark separates from **every** word of the even code I_k. Thus a P endpoint filled exclusively from I_k needs no common instruction with its opposing Q. This is one-sided. A general P word can be confusable with a Q word. In particular, an all-free P word separates from nothing.

Number right rows from zero in block order, after applying the existing edits and row variations as in rowvariations.primary_inputs. Use [separator.json](../paired/separator.json), whose records give the row index, old policy, role and selector in order. Only slot 0 in unpaired rows is changed. Rows absent from the file keep their old policies. Selector zero denotes a fixed local parity code. A positive selector is a policy index in the existing list.

| Old policy | Width | New instruction | P rows | Q rows |
|---|---:|---|---:|---:|
| 6 | 1 | Even or odd product code | 12 | 229 |
| 6 | 1 | Ordinary request policy 76 | 1 | 17 |
| 39 | 2 | Even or odd product code | 2 | 315 |
| 39 | 2 | Ordinary policy 37, a free word on P and no word on Q | 2 | 34 |

There are 612 overrides. Policy 37 eliminates 34 Q rows. Policy 76 uses its full probability distribution. All 43 coupled groups are unchanged.

The parity code uses exactly the specified width, with no parent entry or private letters. For k = 1,2 its P and Q polynomials have degree k in the five-letter convention and coefficients

    ((367^k + 277^k)/2, (367^k - 277^k)/2).

These give (322,45) and (105709,28980). Even words are precisely I_k. Odd words have role Q and hence give the original fixed-write guarantees. Within a single row, distinct parity words separate since the entire product is a code. The new factors are disjoint from the remaining marks and their private coordinates. Replacing one mark by a length-k fixed code in its own slot stays within the original degree bound of 70.

For two distinct rows, old fixed witnesses persist because every surviving changed position respects the original marked role. Enumerate the remaining right comparisons on the original conservative contact set. Of 11,480 contacts, 72 have a deleted endpoint and 11,374 retain a common instruction or common parity code. The other 34 have an even P at slot 0 opposite a Q of the same width. They separate at this slot by the definition above. No match of request lists or reservation addresses is needed on these 34 comparisons. For every retained request witness, use the original common list and reservations, including any existing coupled rule. The schedule addressing and all requests outside the override are unchanged, so the induction on subtrees in matching/construction.tex goes through with the [supply schedule](SCHEDULE.md).

Fixed parity choices multiply the unmarked row polynomial. Remove their request factor, keeping the original per-copy denominator. Positive selectors use the original request arithmetic. Deleted rows contribute zero. There is no increase in label count, row count, signature length or number of reservations. In the finite alternative estimate each parity coefficient is part of the aggregated weight of a fixed factor. The same endpoint inequalities apply.
