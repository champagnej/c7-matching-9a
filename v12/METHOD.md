# Saving coordinates when the suffix already separates a pair

Jason Champagne · C₇ working note · Supplementary methods

The question was whether the extra switches found in the short product construction could also help the matching construction. The useful part turned out to be **where the helper can change**. The 1,440 extra pairs from the length-15 experiment do not appear in the new schedule.

Consider two rows of a product code. If some other entry already separates them, they can do anything in this entry. Draw an edge between two rows precisely when all other entries fail to separate them. Preserving separation along each edge suffices. A pair of rows in one component can therefore use a different helper than a pair in another component. This test must be repeated after any other entry changes.

## What the two letters mean

A partial word can leave whole groups of five coordinates free. A free group matches everything, so it cannot witness separation. Its weight is 1. A specified group contributes a factor of \(t^{-5}\). Dropping a prefix saves weight only if all necessary comparisons still work and the new role counts repay the cost of the change.

In the components we change, the helper at A must miss H, the helper at X must miss V, and they must miss each other. Write \(P\perp Q\) when every word on one side separates from every word on the other. The new pair J, K has exactly the obligations

\[
  J\perp H,\qquad K\perp V,\qquad J\perp K.
\]

Both J and K must also be codes internally. The old A and X remain available where the obligations differ. This matters in a single quartet such as the one used by policy 69. We replace FVNX and NHFA by FVNK and NHFJ, leaving 26 other rows alone. Changing every A and X in the entry would impose extra tests.

## Private intervals

Use the existing binary tree of helper tables. Adjacent letters denote a product of the left and right factors. A plus denotes a separated union. The ordinary transversals in these tables obey \(H'=HW+WV\) and \(V'=VZ+ZH\). Use the following additional labels, with a star covering the entire left child.

\[
  J'={*}D+JN,\qquad K'={*}A+KN .
\]

A right address in D or A settles the choice. Only N carries the earlier decision forward. The terminal pair can be either A, X or Y, D if the three comparisons above hold there. Trial 45 uses Y, D in the private tree.

To check the rule, D misses both W and V, so \({*}D\) misses both parts of \(H'\). The J in JN misses H on the left and the N misses V on the right. Likewise A misses Z and H, so \({*}A\) misses both parts of \(V'\). KN misses those parts by K against V and N against H. A, D and N are mutually separated. This proves internal separation, all cross comparisons involving a star, and leaves only J against K in the left child. The packed and polynomial checks use the actual tables, including the reflected leaves.

An equivalent calculation of the weights is
\(j'=d_R+j_L n_R\) and \(k'=a_R+k_L n_R\).
In particular the sum is unchanged when equal total weight is moved from the terminal X-heavy option to the J-heavy option. The two uses have slightly different values to policy 69. The new terminal choice directs the heavier part to the more valuable use.

## Entries with roles

At a parent or distinguished entry, eligibility for the two roles depends on the whole partial word. The scalar recurrence alone is insufficient. The actual construction is in rule.py. Start with A, X at the first leaf. Each next suffix has four existing nodes \(u,v,f,n\). Append \({*}u+Jf\) and \({*}v+Kn\). The indices below refer to the frozen refinement in base.json.

| Suffix width | u | v | f | n |
|---|---:|---:|---:|---:|
| 1 | 0 | 2 | 5 | 5 |
| 2 | 66 | 68 | 69 | 85 |
| 3 | 122 | 124 | 121 | 146 |

Use single leaves up to width 5. At widths 6, 7, 8 and 9 the ordered block sizes including the first leaf are 11112, 11122, 11123 and 111123. The final two widths use a three-block suffix. Here the incumbent H and V are refined, and the private-table induction does not by itself establish the edges. We check the new nodes against those actual roots. We then test every pair of products in the joint list. The independent geometry script constructs closed neighborhoods from all \(3^5\) offsets at each five-letter leaf and composes the comparisons recursively.

The parity mask records which of even and odd addresses can meet a word. Products combine masks by XOR of the possible parities. A free block has both parities and degree zero. We recompute the role polynomials after each change. A free prefix **inside** a label retains its entry, including the original role and demand rules. A star **in the outer row string** omits the corresponding parent as in the earlier omission argument. This distinction is essential.

## Scope of the evidence

Every helper and every schedule probability is fixed in advance. The decision to leave a prefix free is encoded by separated products in the joint code. It requires no lookahead into a future supply realization. The previous matching theorem, the order of supply tests, the role policy, parent omission convention, and endpoint argument still need to apply to the expanded lists. The three adapted computations and the extra geometry check give evidence for this application. They share inputs and parts of the mathematical argument. A separate proof review and a current prior-art check remain outstanding.
