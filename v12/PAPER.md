# Coordinated changes of separating coordinates in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v12

## Abstract

We propose the provisional lower bound **Θ(C₇) > 3.25885237317** for the Shannon capacity of the seven-cycle. In a first stage we modify 39 product lists while retaining the supply modes and request policies of the reference schedule. In every selected list, changing a pair of helper labels alone fails. One additional letter change restores separation. In a second stage we expand the request menus and refit the probabilities. The resulting schedule passes three local arithmetic checks. The [replication guide](README.md) includes the inputs and code.

## 1. Separation in product lists

Let M(n) denote the maximum number of mutually distinguishable messages of length n. The Shannon capacity Θ(C₇) is the supremum of M(n) raised to the power 1/n over positive integers n. The matching construction combines blocks of different types to obtain an asymptotic lower bound.

On the seven-cycle, two symbols are confusable when they coincide or are neighbors, including 0 and 6. Two messages can be distinguished when some coordinate separates them. For blocks, each letter below names a set of messages. A column separates two rows if every possible message from one set is distinguishable from every message in the other.

For an illustration from the earlier 44-change construction, take the list for block types (9, 32, 30). Replace AZH and XZV with JNH and KZV. Keep the row XVX fixed. The critical comparison is with that unchanged neighbor.

| Stage | Changed pair | Which column separates the first row from XVX? |
|---|---|---|
| Original | **A**ZH and XZV | Column 1, A against X |
| Change A and X to J and K | JZH and KZV | None. The list fails. |
| Also change Z to N | J**N**H and KZV | Column 2, N against V |

The final substitution restores separation in column 2. A search restricted to valid intermediate lists would exclude this sequence of substitutions. The [complete table](paired/exchanges.tsv) uses zero-based column indices, so columns 1 and 2 in this example appear as 0 and 1 in that file.

## 2. Construction and separation criterion

Choose two rows with A and X in the same column. Replace those letters with J and K. In the first row, replace an F or Z in a different column with N. Test the entire resulting list. The initial [44-change construction](paired/recipe.json) used trial 45. We applied the same rule to trial 46, whose request probabilities and lists differ. We selected the rows by their contents, since the variant indices differ between the schedules. The [trial 47 recipe](trial47/recipe.json) contains 34 changes from F to N and five from Z to N across 31 variant lists and eight custom lists.

For example, in variant 0 of trial 46, the rows AFH and XFV become JNH and KFV. The intermediate row JFH fails against FVK. Replacing F with N in the middle column restores separation. See the [complete trial 47 table](trial47/exchanges.tsv).

For two product rows with nonempty factors, separation of all realizations is equivalent to having at least one separating column. One such column suffices. Conversely, if every column admits a confusable pair, choose one pair in each column. The product of those choices gives confusable realizations. This reasoning uses the Cartesian product structure. Internal validity of each factor and the passage from these lists to the global matching schedule require separate checks.

See the [recursive construction of J and K](METHOD.md) and the [changes to the verification programs](paired/loader.diff).

## 3. Extension of the request menus

Starting from trial 47, we evaluated placements of three-entry lists and updated the request probabilities as the relative values of the available supplies changed. Trial 48 retains all existing request instructions and adds 48 entries, increasing the total from 767 to 815. The changes affect 32 policies. The number of custom lists increases from 222 to 235 and the number of variants from 31 to 38. The supply modes and separator are unchanged.

The numerical search reached its iteration limit. We rounded the probabilities on an integer grid, normalized the mass of each policy and refitted the two balance vectors at the proposed threshold. The exact checks apply to the supplied schedule. They do not establish optimality of the fit.

## 4. Computational verification

The [enumeration procedure](REUSE.md) recovers 173 feasible substitutions on the stated inventory of 253 lists, including all 39 selected in trial 47. In 145 of these substitutions, introducing N restores a comparison with an unchanged row. The [candidate data](trial47/feasible.json) include the original and replacement rows and the corresponding separating columns. These counts measure local feasibility. The numerical claim concerns only the combined selection and fitted schedule.

From this packet run the following with Python 3.10 or later.

```sh
python -B check_exchange.py trial47
python -B test_pairs.py trial47
```

The first command rebuilds both trial 47 inputs from trial 46 and the supplied recipe, including its fitted vectors. The second checks 47,923 comparisons across 31 variants and 222 custom lists. It then tests each of the 39 selected lists before, during and after the change. All originals and final lists pass. All intermediate lists fail. This is a test of the selected examples, without a claim that all profitable moves have this form.

For the principal result, run these two additional checks.

```sh
python -B compare48.py
python -B trial48/geometry.py trial48
```

The first compares both input files with trial 47 and checks the policy masses. The second verifies 49,240 comparisons across 38 variants and 235 custom lists. The integer verifier and the packed audit report the same minimum gain floor of 215084629571448985258592 over 1,045 signatures. The expansion checks 62,488,299,998 choices, 72 balance equations, finite endpoints and 21 direct inequalities.

For the rate, run the [arithmetic replay](README.md#reproduce-the-arithmetic) with the directory named `trial48`. The numerator is 3258852373170000000000000000000 over 10³⁰. Compare the [schedule](logs/48/verify.log), [mode audit](logs/48/audit_modes.log) and [expansion](logs/48/expand_modes.log). Check the 1,045 gain floors, 72 balances, finite endpoints and 21 direct inequalities against the shared totals digest in the guide.

## 5. Numerical comparisons

| Construction | Checked cutoff | Gain over trial 45 in billionths |
|---|---:|---:|
| Trial 45 | 3.25885227762332 | 0 |
| [Trial 46](RESULT.md) | 3.25885228741434 | 9.79102 |
| [56-edit exchange](EXCHANGE.md) | 3.25885233897121 | 61.34789 |
| 44 paired changes | 3.2588523407287 | 63.10538 |
| Trial 47 | 3.25885234687395 | 69.25063 |
| Trial 48 | **3.25885237317** | **95.54668** |

Trial 48 improves the trial 47 cutoff by 0.00000002629605. Trial 47 improves the cutoff by 0.00000005945961 over its parent, trial 46, and by 0.00000000614525 over the earlier 44-change construction. It retains the trial 46 request policies, supply modes and helper rules. The gains from the two branches overlap. The gains include numerical refitting. The 44-pair and 56-edit runs differ in their choices, so the comparison does not isolate the effect of removing twelve edits.

## 6. Limitations and attribution

The checks share mathematical assumptions and parts of the code. The principal questions for independent review are whether the [matching schedule](background/SCHEDULE.md) permits the new three-entry custom lists, whether the [role decisions](background/POST_ROLE.md) use only information available at the time, and whether [omitted requests](background/OMISSION.md) remain correctly accounted for. The packet reproduces the proposed inputs and checks. It does not reconstruct the exploratory optimization process.

This work builds on [Nazeeh Abdul-Hadi’s construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7), refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram, and [our earlier matching schedules](https://github.com/champagnej/c7-matching-9a/tree/18107a24bf907902ac909f871689b61c428a96a2). AI assistants contributed to the search, code and writing. No claim of priority or optimality is made.
