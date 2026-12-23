# Eighteen separated products in a partial code for the seven-cycle

Jason Champagne · 22 December 2026

We propose the provisional lower bound

$$\Theta(C_7)>\frac{325885680}{100000000}=3.25885680.$$

This increases the [fourteen-product cutoff](../terminal/README.md) by 0.00000001. The gain over [Pulikkoonattu and Shivaram’s joint optimization](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3d28e9f8cf86f83ddf8ed526bd2835dfa4b23f39/experiments/dual-joint) is 0.00000360217083. Both computations start from the [finite certificate](closure.json). Independent mathematical review remains open.

## Why the new products fit together

A partial word leaves some letters free. Two partial words need a fixed difference somewhere that will still distinguish them after the free letters are filled. To assemble a larger code we can use a table of which pairs of labels guarantee this separation.

The previous table already distinguished R from L. K has the same initial set and the same recursive rule as R, so it also separates from L. For example, **VLK and VKK** agree in the first and last factors. The middle factors L and K supply the needed separation. The new table includes GL, JR and KL in both orders. The integer checker verifies these relations at the leaves and under every product rule. The unchanged decimal checker computes the separations directly at the actual tree nodes.

Of the 153 unordered pairs among the 18 final products, 143 have a separating factor in the previous table. The [other ten pairs](breakdown.log) all use KL or LK in the extended table. This comparison explains why these 18 products can coexist. It does not isolate a numerical gain for a single rule. The later tree tables and the final three trees also changed.

| Construction | Rounds | Final products | Pairs checked at the final step | Strict cutoff |
|---|---:|---:|---:|---:|
| [Previous](../terminal/README.md) | 15 | 14 | 91 | 3.25885679 |
| This certificate | 13 | 18 | 153 | 3.25885680 |

## Contributions to the final weight

At the stated rational cutoff, the following 18 weights rounded down individually sum to **1.000000088094845**. A sum above one gives the strict bound by the induction below. The entries measure parts of a single code's weight, so they cannot be interpreted as separate improvements to the capacity bound.

| Pattern | Weight | Pattern | Weight |
|---|---:|---|---:|
| BBB | 0.773053085260960 | THJ | 0.016464181974915 |
| BIV | 0.017121092393071 | TVK | 0.016743146466397 |
| HBI | 0.015524548443242 | IVB | 0.018215286818004 |
| HVV | 0.000501187177835 | IKV | 0.008780663553718 |
| HIK | 0.010261596905583 | GHB | 0.024719730844055 |
| HJL | 0.011651036874529 | LKH | 0.010238394513049 |
| VLK | 0.010360804089023 | JLV | 0.009950303958708 |
| VKL | 0.011188427379604 | KLH | 0.008727523141269 |
| VKK | 0.019811049713421 | KKH | 0.016688028587462 |

## Why a partial code suffices

Write a partial word on M positions using letters in ℤ/7ℤ and free positions. Two words separate if some position fixed in both has circular distance at least two. Let C be a finite collection whose distinct words separate. Write d(c) for the number of fixed positions of c. Suppose every d(c) is positive and

    ∑ over c in C of t^(−d(c)) > 1.

By continuity the same holds for some r > t. Let a(n) be the independence number of the nth strong power, with a(0) = 1. For each n ≥ M put each c on the first M positions and use a code of size a(n−d(c)) on its remaining free positions in increasing order, including positions after M. Different c already separate. For the same c separation comes from the appended code. Hence

    a(n) ≥ ∑ over c in C of a(n−d(c)).

Take b to be the minimum of a(j)r^(−j) for 0 ≤ j < M. Induction gives a(n) ≥ b rⁿ. Taking nth roots shows Θ(C₇) ≥ r > t. Only finiteness of M is needed. In particular the very large number of unused coordinates in recursive calls has no asymptotic cost in this argument.

## Reconstructing the certificate

Use the six sets in `seed`, the 294 nodes in `public` and the 214 rows in `rows`. Initialize the eleven pairs to the ordinary parity split. Apply the first table for the number of rounds specified by `start`. Then apply each `[repetitions, table]` entry of `later` in order. Each table gives one ordered vector of private trees per public width. Within each width all rows use those same trees and aligned coordinates. Compute all eleven pairs using only the preceding round's pairs. There are 13 rounds in total.

After this, read inner as [patterns, trees]. Use the three trees on three disjoint coordinate intervals, with previous-pair calls supplied from round 13. Form the product indicated by each of the following 18 patterns, then take their union.

    BBB BIV HBI HVV HIK HJL VLK VKL VKK THJ TVK IVB IKV GHB LKH JLV KLH KKH

Every pair separates in at least one tree. There is no public factor in this last union. This is the only code used to infer the capacity lower bound. Every label fixes at least one five-letter group by induction, since every product rule fixes a group in its right child. The derivation does not assume any catalytic effect or matching argument.

## Encoding and separation

One group holds five letters. Integers from 0 to 16806 encode five base-seven digits, least significant first. A negative public index −k is k free groups. A public leaf is a set of encoded words. An internal node is a separated union of ordered products of earlier nodes. Products at a node all split at the same position. The public words in this file are already in the orientation in which contact is measured.

The ordinary auxiliary words are N, A, D of sizes 322, 19, 26. Call N even and A or D odd. On m groups use the parity of the number of odd factors. The two starting lists P₀(m), Q₀(m) are the even and odd parts of this ordinary product. A free group touches both parities. Here touching means that a pair fails to separate.

For each subsequent round build all eleven lists using only results from the preceding round. A row specifies its public node on m groups and a label in each of its private trees. Take the product and then the union over rows. Give the private trees disjoint intervals and keep these intervals aligned across rows. Split the resulting independent list into P and Q. P contains words whose public projection touches at least one ordinary even word. The remaining words are Q. This gives the two needed properties. P separates from Q, and Q separates from the ordinary even product on the public interval alone.

The private trees have two leaf orientations. Orientation a uses the given seed. Orientation b exchanges A with D and H with V. The leaf outputs are B,H,V and

    T=N, I=A, G=D, X=N+D, L=N, R=D, J=N+A, K=D.

Here addition denotes separated union. An internal record [left,right,i,j] has a left interval of m groups. Use the previous P(m), Q(m) as p,q when i is one, and ordinary N,A+D when i is zero. Apply the same rule with j for u,v. All ordinary labels on the left have the recursive definitions in the first verifier's std table. The right labels are extended outputs. Juxtaposition denotes a product.

| Output | Terms |
|---|---|
| B | BB + HG + VI + DV + AH |
| H | HT + NV |
| V | VT + NH |
| I | IT + pG |
| G | GT + uI |
| T | TT + qG + vI |
| X | XT + qG + ∗I |
| L | LT + qG |
| R | RT + ∗I |
| J | JT + ∗G |
| K | KT + ∗I |

The star frees the left interval. A two-entry record `[left,right]` uses neither call. For this case substitute T,I,G for the ordinary left N,A,D everywhere in the table, including the default pairs. A four-entry node requires its left operand to supply the ordinary labels as well. Along that operand's left spine the right children must be ordinary. Both verifiers enforce these restrictions.

In the ordinary recursion B, H and V expand as BB + HD + VA + DV + AH, HN + NV and VN + NH respectively. N expands as NN + AA + AD + DA + DD. A and D expand as AN + ND and DN + NA. In particular, the N recursion selects exactly the products of even total parity. Swapping A with D at a leaf preserves the even set and the union of odd sets.

For a physical placement reserve a separate finite region for every call node of every tree. A call replaces the left interval by the public part of the preceding list and uses the reserved region for that list's private part, including its descendants. All uses of the same call at the same node use the same placement, including opposite roles in different rows. Leave all unneeded regions free. The depth decreases at each call, so finitely many positions suffice. This construction does not require any two distinct calls to share private coordinates.

Within each product union every pair of terms separates in at least one factor. Between two labels required to separate, every pair of their terms likewise separates in a factor. At a previous-list call the only added comparisons are P with Q and Q with ordinary N. A comparison P against Q therefore uses identical placement, while Q against N uses only the corresponding public interval. Comparisons inside a single term descend to its differing factor. The checks start from the concrete five-letter words. Induct through the tree and then through rounds. The public row checks ensure that any two distinct rows separate on the public projection or in one of the private trees.

## Computation

Weight a word by t raised to the negative number of fixed letters. Multiply on disjoint intervals, add on separated unions and give a free interval weight one. The first verifier rounds down after each product with scale 10 to the power 60. The second does separate downward decimal arithmetic using 90 significant digits. They bound the terminal weight from below by 1.00000008809485318552. The ordinary public sums in the final round can all be smaller than one.

Run from this directory with Python 3.10 or later. The standard library suffices. Keep assertions enabled.

    python -I -B -S closure_check.py closure.json 325885680 100000000 13
    python -I -B -S inside_audit.py closure.json 325885680 100000000 13
    python -I -B -S breakdown.py

The first checker compares direct neighborhoods and verifies formal separation laws. The second uses cell boxes, computes separation at actual tree nodes and evaluates the reduced recurrence independently by the equalities of weights H = V, K = R and X = L + R. They share the same finite code and mathematical argument.

The third command reproduces the 18 weights and the ten pairs using the first checker. The [replay manifest](replay.json) identifies the exact parameters, input digest and both verification logs. The integer excess is positive in units of 10⁻⁶⁰. Compare the [integer log](closure_check.log), [decimal log](closure_audit.log) and [table log](breakdown.log). [SHA-256 checksums](SHA256SUMS) identify the release files.

## Attribution

The search grew out of [earlier right-branch work](../right-branches/README.md) in the matching framework of Nazeeh Abdul-Hadi and related improvements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The partial-word argument above uses only the finite certificate. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search, implementation, verification, writing and submission. [Citation](../CITATION.bib).
