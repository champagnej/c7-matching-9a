# Coordinated changes of separating coordinates in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v12

## Abstract

We propose the provisional lower bound **Θ(C₇) > 3.2588523407287** for the Shannon capacity of the seven-cycle. We modify 44 product lists while retaining the supply modes and request policies of the reference schedule. In every selected list, changing a pair of helper labels alone fails. One additional letter change restores separation. The resulting schedule passes three local arithmetic checks. The [replication guide](README.md) includes the inputs and code.

## 1. Separation in product lists

Let M(n) denote the maximum number of mutually distinguishable messages of length n. The Shannon capacity Θ(C₇) is the supremum of M(n) raised to the power 1/n over positive integers n. The matching construction combines blocks of different types to obtain an asymptotic lower bound.

On the seven-cycle, two symbols are confusable when they coincide or are neighbors, including 0 and 6. Two messages can be distinguished when some coordinate separates them. For blocks, each letter below names a set of messages. A column separates two rows if every possible message from one set is distinguishable from every message in the other.

Take the list for block types (9, 32, 30). Replace AZH and XZV with JNH and KZV. Keep the row XVX fixed. The critical comparison is with that unchanged neighbor.

| Stage | Changed pair | Which column separates the first row from XVX? |
|---|---|---|
| Original | **A**ZH and XZV | Column 1, A against X |
| Change A and X to J and K | JZH and KZV | None. The list fails. |
| Also change Z to N | J**N**H and KZV | Column 2, N against V |

The final substitution restores separation in column 2. A search restricted to valid intermediate lists would exclude this sequence of substitutions. The [complete table](paired/exchanges.tsv) uses zero-based column indices, so columns 1 and 2 in this example appear as 0 and 1 in that file.

## 2. Construction and separation criterion

Choose two rows with A and X in the same column. Replace those letters with J and K. In the first row, replace an F or Z in a different column with N. Test the entire resulting list. The [recipe](paired/recipe.json) contains 38 F changes and 6 Z changes, one in each of 33 variant lists and 11 custom lists.

For two product rows with nonempty factors, separation of all realizations is equivalent to having at least one separating column. One such column suffices. Conversely, if every column admits a confusable pair, choose one pair in each column. The product of those choices gives confusable realizations. This reasoning uses the Cartesian product structure. Internal validity of each factor and the passage from these lists to the global matching schedule require separate checks.

See the [recursive construction of J and K](METHOD.md) and the [changes to the verification programs](paired/loader.diff).

## 3. Computational verification

The [enumeration procedure](REUSE.md) recovers 177 feasible substitutions on the stated inventory of 243 lists, including all 44 used in the proposed construction. In 149 of these substitutions, introducing N restores a comparison with an unchanged row. The [candidate data](feasible.json) include the original and replacement rows and the corresponding separating columns. These counts measure local feasibility. The numerical claim concerns only the combined selection and fitted schedule.

From this packet run the following with Python 3.10 or later.

```sh
python -B check_exchange.py paired
python -B test_pairs.py
```

The first command rebuilds both candidate inputs from trial 45 and the supplied recipe, including its fitted vectors. The second checks 42,651 comparisons across 34 variants and 209 custom lists. It then tests each of the 44 selected lists before, during and after the change. All originals and final lists pass. All intermediate lists fail. This is a test of the selected examples, without a claim that all profitable moves have this form.

The integer verifier and the packed audit report the same minimum gain floor of 251289540419056680802400 over 1,045 signatures. The expansion checks 48,157,805,057 choices, 72 balance equations, finite endpoints and 21 direct inequalities.

For the rate, run the [arithmetic replay](README.md#reproduce-the-arithmetic) with the directory named `paired`. The numerator is 3258852340728700000000000000000 over 10³⁰. Compare the [schedule](logs/paired/verify.log), [mode audit](logs/paired/audit_modes.log) and [expansion](logs/paired/expand_modes.log). Check the 1,045 gain floors, 72 balances, finite endpoints and 21 direct inequalities against the shared totals digest in the guide.

## 4. Comparison at a common starting schedule

| Construction | Checked cutoff | Gain over trial 45 in billionths |
|---|---:|---:|
| Trial 45 | 3.25885227762332 | 0 |
| [Trial 46](RESULT.md) | 3.25885228741434 | 9.79102 |
| [56-edit exchange](EXCHANGE.md) | 3.25885233897121 | 61.34789 |
| 44 paired changes | **3.2588523407287** | **63.10538** |

The variants and custom lists change while the trial 45 request policies, supply modes and helper rules remain fixed. The gains include numerical refitting. The 44-pair and 56-edit runs differ in their choices, so the comparison does not isolate the effect of removing twelve edits.

## 5. Limitations and attribution

The checks share mathematical assumptions and parts of the code. The principal questions for independent review are whether the [matching schedule](background/SCHEDULE.md) permits the new three-entry custom lists, whether the [role decisions](background/POST_ROLE.md) use only information available at the time, and whether [omitted requests](background/OMISSION.md) remain correctly accounted for. The packet reproduces the proposed inputs and checks. It does not reconstruct the exploratory optimization process.

This work builds on [Nazeeh Abdul-Hadi’s construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7), refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram, and [our earlier matching schedules](https://github.com/champagnej/c7-matching-9a/tree/18107a24bf907902ac909f871689b61c428a96a2). AI assistants contributed to the search, code and writing. No claim of priority or optimality is made.
