# A fifteen-round partial code for the seven-cycle

Jason Champagne · 22 December 2026

We propose the provisional lower bound

$$\Theta(C_7)>\frac{325885684}{100000000}=3.25885684.$$

This is 0.00000004 above our [previous result](../closure/README.md) and 0.00000364217083 above [Pulikkoonattu and Shivaram’s joint optimization](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3d28e9f8cf86f83ddf8ed526bd2835dfa4b23f39/experiments/dual-joint). The [finite certificate](iter.json) and [replay instructions](#computation) are self-contained. Independent mathematical review remains open.

## Why the two changes work together

A partial word can leave coordinates free for another code. Two words must remain distinguishable after those positions are filled. The construction therefore records which families of words are guaranteed to separate, and uses those guarantees when it combines the families.

This version introduces three labels, Y, Z and W. They let selected products use ordinary parity on short left intervals while other products can still use a list from the previous round. We change 48 of the 214 intermediate rows and three of the 18 final products. The six initial sets, 294 public nodes and first tree table are unchanged from the previous release.

The [four comparisons](#paired-comparisons) use the same 15 rounds and trees. Updating the intermediate rows brings the lower estimate close to one. Updating the last three products as well pushes it above one. Both changes are needed for this particular calculation to certify the stated cutoff. The earlier 13-round certificate uses a different schedule.

## Why a partial code suffices

Write a partial word on M positions using letters in ℤ/7ℤ and free positions. Two words separate if some position fixed in both has circular distance at least two. Let C be a finite collection whose distinct words separate. Write d(c) for the number of fixed positions of c. Suppose every d(c) is positive and

    ∑ over c in C of t^(−d(c)) > 1.

By continuity the same holds for some r > t. Let a(n) be the independence number of the nth strong power, with a(0) = 1. For each n ≥ M put each c on the first M positions and use a code of size a(n−d(c)) on its remaining free positions in increasing order, including positions after M. Different c already separate. For the same c separation comes from the appended code. Hence

    a(n) ≥ ∑ over c in C of a(n−d(c)).

Take b to be the minimum of a(j)r^(−j) for 0 ≤ j < M. Induction gives a(n) ≥ b rⁿ. Taking nth roots shows Θ(C₇) ≥ r > t. Only finiteness of M is needed. In particular the very large number of unused coordinates in recursive calls has no asymptotic cost in this argument.

## Reconstructing the certificate

Initialize the eleven pairs to the ordinary parity split. Apply the first table for the number of rounds specified by start. Then apply each [repetitions, table] entry of later in order. Each table gives one ordered vector of private trees per public width. Within each width all rows use those same trees and aligned coordinates. Compute all eleven pairs using only the preceding round's pairs. There are 15 rounds in total.

After this, read inner as [patterns, trees]. Use the three trees on three disjoint coordinate intervals, with previous-pair calls supplied from round 15. Form the product indicated by each of the following 18 patterns, then take their union.

    BBB BIV HBY HVV HIK HJZ VLK VKZ VKK THJ TVK IVB IKV GHB LKH JLV KLH KKH

Every pair separates in at least one tree. There is no public factor in this last union. This is the only code used to infer the capacity lower bound. Every label fixes at least one five-letter group by induction, since every product rule fixes a group in its right child. The derivation does not assume any catalytic effect or matching argument.

The additional label comparisons are GL, JR and KL in either order. The integer checker verifies their base cases and every product in the induction along with the previous comparisons. In particular K and R have identical leaf sets and recursive definitions, so K inherits the separation of R from L.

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

The star frees the left interval. A two-entry record [left,right] uses neither call. Substitute T,I,G for the ordinary left N,A,D everywhere in the table, including the default pairs. A four-entry node requires its left operand to supply the ordinary labels as well. Along that operand's left spine the right children must be ordinary. Both verifiers enforce these restrictions.

For a physical placement reserve a separate finite region for every call node of every tree. A call replaces the left interval by the public part of the preceding list and uses the reserved region for that list's private part, including its descendants. All uses of the same call at the same node use the same placement, including opposite roles in different rows. Leave all unneeded regions free. The depth decreases at each call, so finitely many positions suffice. This construction does not require any two distinct calls to share private coordinates.

## Three additional labels in the intermediate and terminal products

At a leaf let Y = I and Z = L. At each node take

    Y = Y T + f G
    Z = Z T + g G

For a two-entry node use f = T and g = I + G on its left child. At a four-entry node [left,right,i,j] of left width m, use f = P and g = Q from the preceding round only if i = 1 and m exceeds the field yz, here 5. Otherwise use ordinary f = N and g = A + D. These definitions leave every earlier label unchanged. Each pair f and g separates. When using previous-round lists, retain the same placement for P and Q at that node as for the other labels.

We require Y to separate from H, K and Z, and require Z to separate from H, V and K. The leaf sets satisfy all six comparisons. For the induction the terms ending in T use the left child comparison or a right child separation. The terms ending in G separate from T, I and V on the right. In the comparison between Z and V the remaining pair is g G against n H, where n is the left factor of the second summand in V. In each case g separates from n. For Y against Z, use f against g in the comparison of the two terms ending in G. This proves the six comparisons at every node and also gives independence within each union. Both verifiers check the comparisons computationally.

The label W is the separated union Z + K at every node, including a leaf. W separates from Y and V by the six comparisons and the existing KV relation. Since R equals K at the leaf and has the same rule at every node, the comparisons YR and ZR also follow. The letter W here refers only to this additional private label.

The label change affects 12 rows in each of the first three lists and three rows in each of the next four lists. The last four lists are unchanged. Use the updated lists in every one of the 15 rounds. At termination the products HBY, HJZ and VKZ replace HBI, HJL and VKL. The integer checker verifies every listed comparison. The second checker reconstructs the separated pairs from the tree terms and the underlying letters.

Within each product union every pair of terms separates in at least one factor. Between two labels required to separate, every pair of their terms likewise separates in a factor. At a previous-list call the only added comparisons are P with Q and Q with ordinary N. A comparison P against Q therefore uses identical placement, while Q against N uses only the corresponding public interval. Comparisons inside a single term descend to its differing factor. The checks start from the concrete five-letter words. Induct through the tree and then through rounds. The public row checks ensure that any two distinct rows separate on the public projection or in one of the private trees.

## Computation

Weight a word by t raised to the negative number of fixed letters. Multiply on disjoint intervals, add on separated unions and give a free interval weight one. The first verifier rounds down after each product with scale 10 to the power 60. The second does separate downward decimal arithmetic using 90 significant digits. They bound the terminal weight from below by 1.00000008501680153258. The ordinary public sums in the final round can all be smaller than one.

Run from this folder with Python 3.10 or later and assertions enabled. The standard library suffices. The [manifest](replay.json) records the rational cutoff and certificate digest. [SHA-256 checksums](SHA256SUMS) cover all research files.

    python -I -B -S iter_check.py iter.json 325885684 100000000 15
    python -I -B -S iter_audit.py iter.json 325885684 100000000 15
    python -I -B -S iter_terms.py

The optional third command uses the integer checker to list all 18 contributions and reproduce the four comparisons below. The first checker compares direct neighborhoods and verifies formal separation laws. The second uses cell boxes, computes separation at actual tree nodes and evaluates the reduced recurrence independently by the equalities of weights H = V, K = R and X = L + R.

The saved [integer](iter_check.log) and [decimal](iter_audit.log) runs give lower estimates of the same weight. The checks share the finite construction. The [third transcript](iter_terms.log) records the terms and comparisons.

## Paired comparisons

Hold all 13 successive tree tables, the 15-round schedule, the final three trees and the evaluation point fixed. Restore Y, Z and W to I, L and X respectively in the indicated groups. The integer lower scores, truncated to 15 places, are

| Intermediate lists | Terminal patterns | Score |
|---|---|---:|
| Restored | Restored | 0.999990327281775 |
| Restored | Updated | 0.999992305535927 |
| Updated | Restored | 0.999998149695656 |
| Updated | Updated | 1.000000085016801 |

Only the last score clears one with this check. These comparisons isolate the label changes on the same trees. They give no upper bound for other choices of trees, schedules or capacity.

## Contributions to the final weight

Each entry below is rounded down to 15 decimal places. These 18 contributions sum to **1.000000085016793**. They are weights within one construction. The increase in the capacity cutoff is measured separately.

| Product | Weight | Product | Weight |
|---|---:|---|---:|
| BBB | 0.773797435663443 | THJ | 0.016201609588540 |
| BIV | 0.016939168661796 | TVK | 0.016999976439489 |
| HBY | 0.015132498195476 | IVB | 0.018234930499249 |
| HVV | 0.000495973036459 | IKV | 0.008688029411624 |
| HIK | 0.010416660956655 | GHB | 0.024746369609985 |
| HJZ | 0.011522982805794 | LKH | 0.010130370627247 |
| VLK | 0.010520569720918 | JLV | 0.009847581063784 |
| VKZ | 0.011064579021065 | KLH | 0.008637429094977 |
| VKK | 0.020111939354514 | KKH | 0.016511981265778 |

## Attribution

The construction develops the [eighteen-product partial code](../closure/README.md) and its [fourteen-product predecessor](../terminal/README.md). The earlier notes describe the work of Nazeeh Abdul-Hadi, Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram that informed this search. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search, implementation, verification, writing and submission. [Citation](../CITATION.bib).
