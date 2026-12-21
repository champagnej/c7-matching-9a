# Changing two rows together in a matching construction for the seven-cycle

Jason Champagne · Trial 46 · 21 December 2026 · Draft for independent review

**Provisional result.** We give a schedule at **3.25885228741434** for the matching construction for the Shannon capacity of C₇. The schedule passes three local arithmetic checks and a separate check of the changed product lists. The proposed strict lower bound depends on the inherited matching argument applying to these choices. That implication remains open for independent review.

## A move that a single-edit search misses

In a product list, each letter stands for a set of possible blocks. Two rows are distinguished if some column separates every block in one set from every block in the other. In one trial 42 list, ANVF and XZHN rely on their first column. Replacing A with J alone loses that separation. Replacing X with K alone also loses it. Changing both succeeds, because J and K separate. This pattern recurs in eleven lists. [Run the example](README.md#a-two-row-example) to check all 22 failed single edits and all 11 successful pairs.

**Why the local test works.** Fix a column. Join two rows by an edge whenever no other column separates them. A change confined to the chosen column preserves separation of the list exactly when every edge remains separated there. For a pair without an edge, a different column still separates it. For a pair with an edge, the chosen column is its only possible witness. This proves both directions for fixed other columns. Each replacement set must also be a code internally. If multiple columns change, rebuild the comparisons on the final list.

This observation lets us use a different helper for one connected group. Inside the helper, a suffix that already separates two products can leave the prefix unconstrained for that comparison. We apply this recursively, checking all remaining obligations. [The construction](METHOD.md) gives the J and K rules. A free prefix within a helper and an omitted parent request have different meanings in the schedule.

## Why trial 46 improved on trial 45

Several locally attractive requests competed for the same supplies. We refitted their probabilities together, recomputed the values of the scarce supplies, and used those values to select further alternatives. The 46 conditional supply modes remained fixed. The request menus grew from 712 to 767 entries. The [search log](EXPERIMENTS.md) includes the unsuccessful tests and iteration limits.

| Comparison | Rate | Increase to trial 46 |
|---|---:|---:|
| Pulikkoonattu–Shivaram reference | 3.25885212735487616 | 0.00000016005946384 |
| [Earlier v11 evidence](https://github.com/champagnej/c7-matching-9a/tree/18107a24bf907902ac909f871689b61c428a96a2) | 3.2588521874537 | 0.00000009996064 |
| Trial 45 | 3.25885227762332 | 0.00000000979102 |

The numerical fit reached its iteration limit. The exact computation tests a fixed, slightly lower cutoff using the integer numerator in [schedule.json](trial46/schedule.json) divided by 10³⁰. The comparison includes the refit and rounding margin. It does not establish optimality.

## Independent verification

1. Run [the geometry check](README.md#check-the-geometry-separately). Expect 12,684 comparisons across 27 triples and 26 quartets. Try finding a pair that the tables classify as separated but that has a confusable realization.
2. Follow the [replay instructions](README.md#reproduce-the-arithmetic) on a clean checkout. For trial 46 compare the [schedule](logs/46/verify.log), [mode audit](logs/46/audit_modes.log) and [expansion](logs/46/expand_modes.log). Check the shared digest, 1,045 gain floors, 72 balances, 21 direct inequalities and finite endpoints.
3. Review the logical step from the schedule to a code. Can the construction decide each request from information available when it is made? Do the role and omission rules still hold for the expanded lists? Agreement of the computations alone cannot settle those questions.

This work builds on Nazeeh Abdul-Hadi’s [matching construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7) and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [gain chart](GAINS.md) tracks selected checkpoints in this research program. It makes no priority claim.
