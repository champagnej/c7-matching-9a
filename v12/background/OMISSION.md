# Conditional consumption of reserved parent places

> Historical background. Counts and file names below describe the earlier schedule. The [v12 research note](../PAPER.md) and [paired inputs](../paired/) specify the current construction.

Jason Champagne · 21 December 2026 · Champagne2026-9a-v12-draft

Use base.json, schedule.json and separator.json together. The 28 variants extend the v9 rule across additional widths. Apply [the parity changes](SEPARATOR.md) to the right rows. The left schedule uses the [role-dependent rule](POST_ROLE.md).

## Reservation rule

In an ordinary policy let the nonnegative distinguished index be j and the full template be b. For each pool k, reserve the same three possible ranks per child copy, side, physical slot and policy as in the upstream matching argument. For each parent entry i of b assign an ordinal equal to one plus the number of earlier parent entries of that same pool in the **full template**. Fix these ordinals before choosing a product word. Skipping a parent entry never shifts the later ordinals. Unconsumed reservations stay reserved until the whole child has finished, then return to the unused list.

A variant [h,z,n,W] uses policy h and its original action number z. Its unconditional probability is n divided by 10⁴². Subtract n from the probability numerator of the ordinary action before drawing the schedule. This splits existing masses and preserves the sum exactly. The schedule chooses a single action including any variant at the usual common address. It is independent of the chosen assignment. Each of the 28 variants uses a three-entry template having one distinguished position and two potential parent positions. Its W is a list of products of the original labeled factors. A star in a parent position means the joint word consumes no place at that position, contributes no role or demand for it, and has weight factor one there. The distinguished entry always carries an actual factor. Private intervals of other instructions and ordinary actions follow the original conventions.

## Separation

The exact test requires every two different product strings in W to have a coordinate present in both with a certified separating edge of the corresponding factor system. Equal product strings use the same places and form a product of codes. Thus every two distinct choices of joint word separate in the common distinguished slot or a commonly consumed parent position. At a request witness the schedule gives the same template and variant in both assignments. The distinguished roles differ, so the joint words differ. Common parent entries have identical ranks by the ordinal rule, even when an earlier entry is present in only one assignment. Separation follows. The same reasoning identifies joint words within an identical row.

The earlier schedule proof identifies ordered supply positions and their pools for the two assignments before comparing the corresponding child subtrees. Under the induction hypothesis of common incoming reservations, a child therefore has all the locations needed for the argument above. After all its local words agree, the same reservations were consumed and the same ranks are released. The next child sees the same available order. No comparison requires a parent's role to be known before assigning a rank.

## Counting

Refine an alternative by its scheduled action, set M of present positions, and role vector on M. Let H(M,a) be the total weight of the products of that variant with this mask and roles. For a variant of numerator n, include the request term

    (n / 10⁴²) H(M,a) ∏_{i in M, i ≠ j} x_(b_i,a_i).

The demand vector counts only the parent entries in this product, with multiplicity. One schedule factor suffices because the mask is determined by the actual product, not separately sampled. The same policy is read at most once at a physical slot. Root, spare and terminal conventions carry over. For each proposed assignment to ranks, consumed and released ranks are determined independently of their parent labels. Fixed exact role counts therefore give the same hypergeometric calculation as in matching/count.tex. The local cancellation and finite argument apply with the refined alternatives. All changed entries are from three-entry lists and fewer than 512 × 16 role-and-mask classes per ordinary policy are checked. The 192-policy and three-reservations-per-pool caps continue to apply. The trial uses the established integer denominators and rounds the request term down after grouping products by mask and role vector.

## Exact replay

Follow the [replay instructions](../README.md#reproduce-the-arithmetic).

The primary path uses raw.list_books on the projected factors for each mask after checking all cross-mask comparisons. The packed audit recomputes the masked terms with signed counts and independently checks the separating edges. Spread enumerates the omitted-coordinate symbol separately from both roles, computes each remaining role polynomial, and expands the blocks. They share data and substantial upstream code. Mathematical review is still required for the new argument.
