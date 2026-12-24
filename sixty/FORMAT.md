# Certificate format and argument

This file explains the format of [iter.json](iter.json) and the argument that turns it into a lower bound on Θ(C₇). The format, labels and rules are the same as in the previous public release. The [README](README.md) has the bound, the replay steps and the list of what rests on argument.

## Why a partial code suffices

A partial word on M positions uses letters in ℤ/7ℤ and free positions. Two words separate if some position fixed in both has circular distance at least two. Let C be a finite set of partial words whose distinct words separate. Write d(c) for the number of fixed positions of c. Suppose every d(c) is positive and

    ∑ over c in C of t^(−d(c)) > 1.

By continuity the same holds for some r > t. Let a(n) be the independence number of the nth strong power, with a(0) = 1. For each n ≥ M, put each c on the first M positions and use a code of size a(n−d(c)) on its remaining free positions in increasing order, including positions after M. Different c already separate, and for the same c the separation comes from the appended code. This gives

    a(n) ≥ ∑ over c in C of a(n−d(c)).

Take b to be the minimum of a(j)r^(−j) for 0 ≤ j < M. Induction gives a(n) ≥ b rⁿ. Taking nth roots shows Θ(C₇) ≥ r > t. The argument only needs M to be finite, so the very large number of unused coordinates in recursive calls has no asymptotic cost.

## Reconstructing the certificate

Start by setting the eleven pairs to the ordinary parity split. Apply the first table for the number of rounds specified by start. Then apply each [repetitions, table] entry of later in order. Each table gives one ordered vector of private trees per public width. Within each width, all rows use those same trees and aligned coordinates. Compute all eleven pairs using only the pairs from the round before. There are 60 rounds in total, from start equal to 1 and the repetitions 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3 and 46.

After this, read inner as [patterns, trees]. Use the three trees on three disjoint coordinate intervals, with previous-pair calls supplied from round 60. Form the product indicated by each of the following 18 patterns, then take their union.

    BBB BIV HBY HVV HIK HJZ VLK VKZ VKK THJ TVK IVB IKV GHB LKH JLV KLH KKH

Every pair separates in at least one tree, and there is no public factor in this last union. This is the only code used to get the capacity lower bound. Every label fixes at least one five-letter group by induction, since every product rule fixes a group in its right child. The derivation does not assume any catalytic effect or matching argument.

The additional label comparisons are GL, JR and KL in either order. The integer checker verifies their base cases and every product in the induction along with the previous comparisons. K and R have identical leaf sets and recursive definitions, so K inherits the separation of R from L.

## Encoding and separation

One group holds five letters. Integers from 0 to 16806 encode five base-seven digits with the least significant digit first. A negative public index −k means k free groups. A public leaf is a set of encoded words. An internal node is a separated union of ordered products of earlier nodes. Products at a node all split at the same position. The public words in this file are already in the orientation in which contact is measured.

The ordinary auxiliary words are N, A, D of sizes 322, 19, 26, and the seed sets B, H, V have sizes 359, 8, 8. Call N even and A or D odd. On m groups use the parity of the number of odd factors. The two starting lists P₀(m), Q₀(m) are the even and odd parts of this ordinary product. A free group touches both parities, where touching means that a pair fails to separate.

For each later round, build all eleven lists using only results from the round before. A row specifies its public node on m groups and a label in each of its private trees. Take the product and then the union over rows. Give the private trees disjoint intervals and keep these intervals aligned across rows. Then split the resulting independent list into P and Q. P contains the words whose public projection touches at least one ordinary even word, and Q contains the rest. This gives the two properties we need. P separates from Q, and Q separates from the ordinary even product on the public interval alone.

The private trees have two leaf orientations. Orientation a uses the given seed. Orientation b exchanges A with D and H with V. The leaf outputs are B,H,V and

    T=N, I=A, G=D, X=N+D, L=N, R=D, J=N+A, K=D.

Here addition means separated union. An internal record [left,right,i,j] has a left interval of m groups. Use the previous P(m), Q(m) as p,q when i is one, and ordinary N,A+D when i is zero. The same rule with j gives u,v. All ordinary labels on the left have the recursive definitions in the first verifier's std table. The right labels are extended outputs. Writing two labels next to each other means their product.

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

The star frees the left interval. A two-entry record [left,right] uses neither call. Substitute T,I,G for the ordinary left N,A,D everywhere in the table, including the default pairs. A four-entry node requires its left operand to supply the ordinary labels as well. Along that operand's left spine the right children must be ordinary. Both verifiers enforce these restrictions.

For a physical placement, reserve a separate finite region for every call node of every tree. A call replaces the left interval by the public part of the preceding list and uses the reserved region for that list's private part, including its descendants. All uses of the same call at the same node use the same placement, including opposite roles in different rows. Leave all unneeded regions free. The depth decreases at each call, so finitely many positions are enough. This construction does not require any two distinct calls to share private coordinates. Regions are reserved round by round, and a call made in round r holds a fresh copy of the layout of the round r − 1 list, so a table that repeats never reuses a region from an earlier round.

No program builds this layout. All three checkers assume two facts that rest on it and on the argument above. The first is that P and Q separate when they are placed at the same call. The second is that Q separates from the ordinary even product on the public interval. Every other separation in the certificate is checked by code.

## The labels Y, Z and W

At a leaf let Y = I and Z = L. At each node take

    Y = Y T + f G
    Z = Z T + g G

For a two-entry node use f = T and g = I + G on its left child. At a four-entry node [left,right,i,j] of left width m, use f = P and g = Q from the preceding round only if i = 1 and m is greater than the field yz, which is 5 here. Otherwise use ordinary f = N and g = A + D. These definitions leave every earlier label unchanged, and each pair f and g separates. When using lists from the previous round, keep the same placement for P and Q at that node as for the other labels.

We need Y to separate from H, K and Z. We also need Z to separate from H, V and K. The leaf sets satisfy all six comparisons. For the induction the terms ending in T use the left child comparison or a right child separation. The terms ending in G separate from T, I and V on the right. In the comparison between Z and V the remaining pair is g G against n H, where n is the left factor of the second summand in V. In each case g separates from n. For Y against Z, use f against g in the comparison of the two terms ending in G. This proves the six comparisons at every node and also gives independence within each union. Both verifiers check the comparisons computationally.

The label W is the separated union Z + K at every node, including a leaf. W separates from Y and V by the six comparisons and the existing KV relation. Since R equals K at the leaf and has the same rule at every node, the comparisons YR and ZR also follow. The letter W here refers only to this additional private label. No row or terminal pattern of this certificate uses W, but the checkers still verify its comparisons.

Within each product union every pair of terms separates in at least one factor. Between two labels required to separate, every pair of their terms likewise separates in a factor. At a previous-list call, the only added comparisons are P with Q and Q with ordinary N. A comparison P against Q therefore uses identical placement, while Q against N uses only the corresponding public interval. Comparisons inside a single term descend to its differing factor. The checks start from the concrete five-letter words, and the induction goes through the tree and then through the rounds. The public row checks make sure that any two distinct rows separate on the public projection or in one of the private trees.

## Computation

Weight a word by t raised to the negative number of fixed letters. Weights multiply on disjoint intervals and add on separated unions, and a free interval has weight one. The first verifier rounds down after each product with scale 10 to the power 60. The second does separate decimal arithmetic with 90 significant digits and rounds down at each step. The one exception is Python's Decimal integer power. It is not strictly directed and can be off by about one unit in the 90th digit, which is far below the margin. The two verifiers bound the terminal weight from below by 1.00000000000092349518. The margin above one is small because the cutoff was pushed as high as the certificate allows at 13 decimal places.

Run the commands below from this folder with Python 3.10 or later. Keep assertions enabled, so never use -O. The first two checkers only need the standard library. The review checker uses psutil for below-normal priority and a memory guard if it is installed, and without psutil it runs with neither. The [manifest](replay.json) records the rational cutoff and certificate digest. [SHA-256 checksums](SHA256SUMS) cover all research files.

    python -I -B -S iter_check.py iter.json 32588576710968 10000000000000 60
    python -I -B -S iter_audit.py iter.json 32588576710968 10000000000000 60
    python -B iter15_review_check.py iter.json 32588576710968 10000000000000 60 --log rerun_review.log

The first checker compares direct neighborhoods and verifies formal separation laws. The second uses cell boxes, computes separation at actual tree nodes and evaluates the reduced recurrence independently by the equalities of weights H = V, K = R and X = L + R. Both are byte-identical to the checkers in the previous release. The third checker was written separately and imports no code from the other two. It was adapted from an earlier review checker using the published README, and its header still names the bound of the release it was first written for. It rebuilds the labels at all 10320 nodes of the 302 trees, checks all 38844 row pairs and all 153 terminal pairs, and sums the weight with directed rounding. It took between three and six minutes and about 400 MB in our runs.

The saved [integer](iter_check.log), [decimal](iter_audit.log) and [review](iter15_review_check.log) runs give lower estimates of the same weight. All three checkers also pass at the 11-digit cutoff 325885767109/10^11 ([integer](iter_check_11.log), [decimal](iter_audit_11.log), [review](iter15_review_check_11.log)). Raising the last digit of either cutoff by one makes the two main checkers fail, and the review checker also fails at 32588576710969/10^13.

The previous release also shipped iter_terms.py, which reproduced its paired comparisons. We left that script out because it is tied to the previous certificate's cutoff, its 15 rounds and its specific label swaps, so it does not apply here.

## Contributions to the final weight

Each entry below is the review checker's lower weight, rounded to 15 decimal places. These 18 contributions sum to 1.000000000021761 after rounding. They are weights within one construction, and the increase in the capacity cutoff is measured separately.

| Product | Weight | Product | Weight |
|---|---:|---|---:|
| BBB | 0.773893141872412 | THJ | 0.016209465505858 |
| BIV | 0.016880078304079 | TVK | 0.016866382242175 |
| HBY | 0.015251549840573 | IVB | 0.018533439392074 |
| HVV | 0.000494903371942 | IKV | 0.008792002098493 |
| HIK | 0.010386512254120 | GHB | 0.024629325555887 |
| HJZ | 0.011574298077114 | LKH | 0.010111740883663 |
| VLK | 0.010492531380641 | JLV | 0.009896785912035 |
| VKZ | 0.011110200794969 | KLH | 0.008529741502180 |
| VKK | 0.020049207293169 | KKH | 0.016298693740377 |
