# Separation and placement of recursive product lists

This argument extends [trial 60](../v14/README.md) in the [bilateral matching construction](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching/construction.tex). It specifies the additional local codebooks, the coordinates they occupy, and the use of the finite conversion estimates. It assumes the earlier matching and partial-word conversion lemmas. The numerical checks are reproducible. Review of the mathematical argument is welcome.

Write t for the candidate rate 3.2588529877296. The [data](certificate/recipe.json) and [structure checker](structure.py) specify and test the finite lists below.

## Meaning of the lists

One group occupies five coordinates of a power of the seven-cycle. A partial word fixes some groups and leaves the others free. Distinct words in a code require a pair of fixed letters at the same coordinate at cyclic distance at least two. A word with d fixed groups contributes t⁻⁵ᵈ. A separated union adds weights and a Cartesian product on disjoint positions multiplies weights.

For a public column of width m, record which parity classes of the ordinary auxiliary seed product have any point confusable with the emitted word. This gives a two-bit mask. The product of two masks is the set of XORs of their members. The inherited emission isometry (turn in verify.py) is applied to the appropriate public seed coordinates before computing the masks. Role Q has no even contact, and P contains all other words. All private columns have one dummy role and are counted by total weight. If every pair of product rows separates somewhere and each factor is a code, the union is a code. Thus distinct roles P and Q separate on the full list. A Q separates on the distinguished public coordinates alone from the even class at those coordinates.

## Ordinary and extended private columns

Use the physical BPZ seed of sizes (B,N,A,D,H,V) = (359,322,19,26,8,8). A reflected leaf interchanges A with D and H with V. This physical parity seed is distinct from the refined public atoms. The following ordinary recursion gives N equal to the even class of the product of N+A+D with parities 0,1,1. The union A+D is exactly the odd class. These identities follow directly by induction and are invariant under reflection.

| Label | Ordinary union |
|---|---|
| B | BB + HD + VA + DV + AH |
| H | HN + NV |
| V | VN + NH |
| N | NN + AA + AD + DA + DD |
| A | AN + ND |
| D | DN + NA |

On the left spine, at a selected split of left width m, use a frozen joint pair P,Q of that width. At all other splits use ordinary P=N, Q=A+D. The right child uses only ordinary labels. A star is a free left word.

| Label | Leaf | Internal union |
|---|---|---|
| I | A | IN + PD |
| X | N+D | XN + QD + ∗A |
| T | N | TN + QD + AA + DA |
| J | N+A | JN + ∗D |
| K | D | KN + ∗A |

Externally A denotes I, each of F,N,W,Z denotes T, and B,D,H,V remain ordinary. J,K permit changes to previously restricted columns. In particular the AA and DA in T use ordinary A. The guaranteed undirected relations among the actual labels are BH, BV, NH, NV, NA, ND, AD, AH, DV, IH, IX, XV, IT, ID, TH, TV, TD, JH, KV, JD, KI and JK. The leaf cases follow from the physical separation test and the disjoint unions shown. For the inductive step, compare each pair of product terms of the same label and each pair across a required relation. A separation in either child suffices. The extra left relations are PQ and QN. The [integer replay](certificate/nested.py) tests every such comparison at every used node. For instance KI uses KI in the left child for KN against IN, and ND, AN and AD on the right for the remaining comparisons. JK uses the left JK and the right NA, DN and DA. QN is needed for QD versus NH. The test repeats all pair comparisons across the actual rows of each list using only the exposed guarantees.

## How widths 10 and 11 are constructed

The only new public columns occur in frozen internal pairs. They have widths 7+3 and 8+3. Both children are existing refined public columns with their existing emission order. In the right child exchange A,D and H,V and X,Y and J,K by relabeling. The new labels B,H,V,N,A,D follow the ordinary union table above, F,W,Z use the N expansion, X uses XN + AD + DD + ∗A, Y uses YN + AA + DA + ∗D, J uses JN + ∗D and K uses KN + ∗A. Each rule is applied once to the public children. No unproved parity identity for a refined label is needed.

The verifier derives all edges from the actual child edges after relabeling and checks the internal disjointness of every union. It computes the two-bit masks by XOR convolution. The second arithmetic path uses the product of each of the total count, pure-contact count and signed pure-contact difference. The third applies the masks directly to the concatenated public factors. The Q versus ordinary even separation is consequently available for both new widths. In particular F, W and Z here use the N expansion. Changing any of these rules requires rechecking separation.

## Information order and physical placement

The recipe has three arrays of records. Each record is [key, physical columns, product rows, changed columns]. A changed column is [zero-based index, binary tree, selected left widths]. Stage zero builds ordinary pairs. Stage one reads only stage zero. Stage two reads only stage one. Stages zero and one have one public column of width equal to the key. Stage two uses an original shape as its key. In particular, a width can occur at several stages without a cycle.

Before any matching choices, freeze all three arrays, including all trees, partners, row labels and public isometries. The values used by the search are offline weights. A realization of a frozen pair generates no supply, request, conditional branch in the parent, or extra message about the parent's symbol. Its nondistinguished columns occupy only private coordinates. It is a fixed local codebook just like a private label in the original matching construction.

For each stage-two substitution the public widths and their order must agree with the key. Where there is more than one public column, the entire original shape is retained. Where only one remains, place that unique public column at the original public address regardless of its index in the new row. Use the remaining private slots in order. There are at most three of these, each at most 15 groups. An internal terminal instead has 40 groups for all its private columns together. Each row within a list uses the same placement. The ordered public role vector maps back to the original public indices and the private entries receive dummy zeros. The resulting set of role vectors must match the previous support exactly. This gives exactly the original external requests and ordered pool indices. In particular the relocated private partners never change the location of a marked comparison.

A realization in a changed column can enter at most one frozen pair on its left spine. Every other branch either stays in the ordinary right tree, ends, or continues to a smaller left child. Put the distinguished m groups of the called pair on that left child in order. Put its remaining entries, in order, in a bank of 40 groups. The extra coordinates can witness separation within a called list, including two distinct members of one role. When comparing different terms, the only cross-role comparison needing these coordinates is P against Q at the same split. The Q against N witness occurs on the ordinary prefix. To see why one bank suffices along a spine, follow the inductive test for a pair of terms. A right-child witness uses ordinary coordinates. A left-child witness either descends to the same smaller node on both sides, uses Q against N, or compares P and Q at this split. None of these cases compares two bank contents from different depths. For two distinct words in one term, the product has a differing factor, to which the same within-list argument applies. This argument repeats for the frozen pair's own columns.

Use eight addresses a, one per side/primary slot and one ordinary internal terminal per side. For specificity number the three slots on side zero 0–2, the three on side one 3–5, and the internal terminals 6 and 7. The inherited matching rule for paired requests keeps the same primary slot across all four cases. Rank changed private columns by increasing physical column index. For rank r = 0,1,2 at address a use bank 12a+4r. For its descendant of rank j use bank 12a+4r+1+j. A bank b spans letters 2100+200b through 2299+200b inclusive, zero based. Unused positions are free. This safely allows three descendants, although the saved stage-one lists use at most two.

The indexing uses three properties of the inherited construction.

1. For an [ordinary request](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching/construction.tex), a request witness under equal incoming reservations uses the same copy, slot, width and policy. The schedule fixes the option there. If the list has just one public column, the new partners occupy the private intervals of that very slot. There is no second public column to reassign. If there are multiple public columns, the whole ordered shape is retained. Thus public reservations agree, including those at the parent.
2. For a [grouped request](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching/coupled.tex), the primary slot is fixed in all four rows. The secondary slot receives no additional instruction. Even when the witness is in the secondary slot, the policy fixes the same pair of slots and the same primary address. Opposite required roles give disjoint subsets of the same joint code. Conditional choices retain their original modes and branch indices. The replay tests the conditional views and their linked comparisons. Once an instruction is selected, its internal word supplies no new information to a later choice.
3. For the two [internal terminal widths](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching/reassign.tex), the inherited location check gives 6,055 rows with a possible terminal and 274 without one. There is at most one such use per side per realization, at offset 16 within the block. A P versus Q comparison at the same width therefore has a common terminal address. A Q versus even comparison uses the distinguished entry alone.

Within a realization, simultaneous uses have distinct addresses, distinct ranks at a common address, or distinct descendant ranks. In a comparison using a given list, the same order of columns gives the same ranks. This is the step that connects separation of formal product rows to separation at actual coordinates. The finite bank check verifies the indices and sizes. It presupposes the matching argument just described.

## Degree and finite conversion

The copy bound is 2100 + 8·12·200 = 21300 letters. The polynomial degree caps are independent of this physical bound. The computational cap of 370 fixed groups is checked for the profiles and block calculations. The packed radix 2⁵⁵⁰⁴ exceeds 7¹⁸⁵⁰. Indeed, in a separated partial code the sets of full completions are disjoint. A word of degree d occupies a fraction 7⁻⁵ᵈ of the ambient space, so at most 7⁵ᵈ words have degree d. For d at most 370 this is below the radix. The expanded calculation also checks fixed-point evaluation against the direct rational floor.

The number of externally visible choices is unchanged because each internal choice contributes only to a polynomial weight. With h = 10²⁴, L = R = 10⁴⁰, and N = 10⁵⁰⁰ times the exact matching total, the endpoint cost is bounded by

```
4/L + 21300 (2/L + 294912/R) (7/5) + (294912/R) 124
= 8.830904572 × 10⁻³¹ < 10⁻³⁰.
```

The logarithmic weight divided by S still exceeds 10¹⁰ and the length ratio is at most 21300(3+2h) < 5·10²⁸. The verifier compares the resulting finite conversion inequalities directly. This step invokes the matching, counting and partial-word conversion lemmas in the upstream framework. The final finite code is not enumerated.

## Scope of verification

The physical tests and arithmetic replays do not constitute a formal proof of the matching theorem. A review should pay particular attention to the emission order after reflection, the agreement of addresses across conditional and paired requests, the exclusion of simultaneous calls at a single address, and the [finite counting argument](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching/count.tex). The proposal is conditional on the validity of these steps.
