# A second supply conditional on the first role

> Historical background. Counts and file names below describe the earlier schedule. The [v12 research note](../PAPER.md) and [paired inputs](../paired/) specify the current construction.

Start with the [padded left schedule](SCHEDULE.md). The change below applies to every active event in schedule.json. It keeps the supply pools, rank permutations and matching order. See [the request argument](OMISSION.md) and [the right-side parity rule](SEPARATOR.md) for the other parts of this construction.

## Local rule

Write the role P as 0 and Q as 1. Fix a class c with first class h and singleton i. In a physical copy draw the first pool k with probability q_h(k). Every class sharing h sees that same draw. For each c conditional on k, draw an activation with label l with probability z_c(k,l)/q_h(k). Here z is the input joint mass, in units of 10^-42. The remaining probability selects the original request. Zero-mass k can be ignored. All these choices belong to the schedule fixed before comparing assignments.

In request mode keep the original rows, including the original singleton with no first supply. In active mode start from the padded choices. Row i has a real first offer in slot 0, filling a free prefix, followed by c with role P in slot 2. Its first role can be P or Q. Each other row has h first and c second. There is exactly one other row d with h of role P, and its c role is Q. All other doubles have h of role Q. The new active table is as follows.

| Padded active choice | New active choice |
|---|---|
| Singleton i, roles P,P | Offer only h in pool k with role P. Leave c entirely free. |
| Row d, roles P,Q | Exclude the row. |
| Any first Q, including the singleton | Keep h in k and c in l with both prescribed roles. |

An all-free word of the prescribed width has role P and weight one by matching/geometry.tex and matching/arrays.tex. No place is reserved or consumed at the omitted c. This never changes the number of fixed letters outside the marks. Both singleton alternatives retain the real h prefix in active mode. The deleted row stays available in request mode.

## Separation and common reservations

The rule keeps old fixed witnesses because c was a mark and the inserted prefix was free. A request witness still has a shared physical address, instruction and reservations. For comparisons left over, use the padded proof through the first differing supply. The only truncation in the new table is after an active h of role P. A padded witness in position two could be lost only if both first marks agreed, one side had the shortened singleton and the other side had c of role Q. A position-two witness in the padded proof requires the same c on both sides. Its common schedule then forces the other side to be the deleted row d. This comparison cannot occur. The two remaining alternatives in one singleton separate by their first roles. The right-side parity rule is unchanged from v10.

Consequently, given a common schedule and incoming reservations, two nonseparated assignments have identical first locations and pools in each batch. As in matching/construction.tex the same permutation gives the same reservations for the first child. The subtree induction identifies its words and releases, and then those of each subsequent child. Once the first words agree, so do their roles and the second locations and pools, including absence. Apply the same argument to the second step. No choice of second action is made separately by either assignment. The rule only reads a role already resolved at that step.

## Event counting

Keep a proposal's entire label (c,k,l), **including l when the second supply is absent**. As in matching/count.tex, propose the alternatives and test the proposed instructions once at their physical copies. Uniform matching permutations are independent of these tests. The new singleton P choice has the one-type signature ((k,P)) and probability factor z_c(k,l). Different l for the same k describe disjoint schedule events even though the physical signature agrees. At a fixed schedule exactly one label can pass for that c and k. There are 22 such two-label cases in this input. Grouping equal numerators can add the polynomial coefficients for those labels. It never gives two copies of a word under a fixed schedule. The other singleton choice has signature ((k,Q),(l,P)) and the same event factor. It is separated from the first by the first role. A deleted choice contributes zero. Residual request-mode probabilities are exactly those of the original conditional schedule.

For G = 10^45 and z = n/10^42 the shortened left term before multiplying the right block is the rounded unmarked polynomial numerator times (n G / 10^42) G. It has no request factor. The same tagged denominator and per-signature normalization apply as in the padded case. The additional absence belongs to the existing second-pool choice zero after first type (k,P). Rank counts, availability of every filling of a specified role, the multinomial cancellation and endpoint bounds need no new cases. The number of labels, reservations and alternatives is bounded by the padded counts. The original 36-pool finite inequalities are replayed in the verifier.
