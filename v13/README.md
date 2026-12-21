# Four-column substitutions in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v13

## Abstract

We propose the provisional lower bound **Θ(C₇) > 3.25885251558428**. The increase over the [published trial 48 evidence](https://github.com/champagnej/c7-matching-9a/tree/3294989a048446cc5d8d88818cbfc57894089483/v12) is 0.00000014241428. The largest contribution comes from coordinated replacements in 14 four-column lists. Two of these lists also determine the weights of larger blocks. Three local arithmetic computations agree on the proposed cutoff. Independent verification of the extension of the matching argument remains outstanding.

## 1. A comparison that changes columns

A row denotes a Cartesian product of sets of words. A column separates two rows when every word in one factor is distinguishable from every word in the other. One such column suffices. If no column separates, a confusable pair may be selected in each factor, yielding a confusable pair in the product. This criterion assumes nonempty factors and does not establish internal validity of the factors.

For the list indexed by (20, 24, 2, 25), replace FVZA and ZHNX with NVZJ and NHNK. The pair remains separated in column 4 by J and K. A comparison with a third row, VANX, explains the additional substitution in the first column.

| First row | Comparison row | Separating columns |
|---|---|---|
| FVZA | VANX | 4, by A against X |
| FVZJ | VANX | None |
| NVZJ | VANX | 1, by N against V |

Column indices start at one. The same transfer occurs for FVFA, FVFJ and NVFJ against VANX in (23, 22, 3, 26). The [comparison program](check.py) reconstructs both examples from the underlying tables. The [14 substitutions](quartets.tsv) give the changes in full.

## 2. Why two lists have a larger effect

The two examples above occur in the closed tables used to evaluate reserved positions. Their contribution therefore enters both the request calculation and the weights assigned to larger blocks. After editing the lists, the computation must rebuild the closed tables before evaluating the dependent rows. Updating only the ordinary requests omits this second effect.

At the trial 49b cutoff, the two changed rows in (20, 24, 2, 25) have the following weights. Here P and Q are the two roles of the distinguished third entry. Values are rounded for display.

| Replacement | P before | P after | Q before | Q after |
|---|---:|---:|---:|---:|
| FVZA → NVZJ | 0.00703234 | 0.01889411 | 0.00005822 | 0.00015643 |
| ZHNX → NHNK | 0.02752076 | 0.01567279 | 0.00001146 | 0.00000653 |
| Combined | 0.03455310 | 0.03456690 | 0.00006968 | 0.00016295 |

The first row gains more than the second loses in each role. In table 20, F, Z and N have equal weight. Changing the first letter therefore restores separation without sacrificing the weight obtained by changing the last letter.

Restoring only the two old closed lists in the trial 50 calculation changes 6,055 of 6,329 right-side row weights. At the fixed trial 49b cutoff, all 6,055 affected rows have higher weight with the new lists. The [comparison script](weight_comparison.py) checks the signs by clearing the common denominator. From the patched upstream directory in the replay instructions run `python3 -B "$E/weight_comparison.py"`. This diagnostic concerns row weights before rebalancing. It does not by itself prove the change in rate.

The checked difference between trials 49b and 50 is **113.65953 × 10⁻⁹**. The schedule probabilities are identical. Only the custom lists, fitted vectors and cutoff change. A separate [numerical comparison](split50.log) retaining just the two closed-list changes estimated a gain of about 85.6 × 10⁻⁹ over trial 49b. This comparison depends on the order in which edits are introduced. It is neither an exact cutoff nor a separate gain to add to trial 50.

## 3. Successive cutoffs

Each bar uses the same scale. One full block represents 5 × 10⁻⁹ in the rate. A dot denotes a smaller positive change below the plotting resolution. The numerical column gives each difference in billionths.

| Trial | Checked cutoff | Increment | Relative magnitude | Main change |
|---|---:|---:|:---|---|
| 48 | 3.25885237317 | — | | Published v12 reference |
| 49b | 3.25885239003430 | 16.86430 | `███▍` | Two terminal choices for each of 15 private trees |
| 50 | 3.25885250369383 | 113.65953 | `██████████████████████▊` | Two rows replaced in each of 14 quartet lists |
| 51 | 3.25885250376465 | 0.07082 | `·` | Request probabilities refitted |
| 52 | 3.25885250893483 | 5.17018 | `█` | 37 of 43 deterministic paired requests changed |
| 53 | **3.25885251558428** | 6.64945 | `█▍` | Six additional tree placements from eight contexts |

The 14 substitutions account for 113.65953 / 142.41428 = 79.8% of the observed increase, rounded to one decimal place. This fraction refers to this sequence of experiments, not to the unknown gap to the true capacity. The increases include refitting and cutoff rounding. The rejected trial 49 placed a free coordinate in the wrong position in three lists. Trial 49b permutes the coordinates and their designated roles together, retaining the packed audit's ordering requirement. The rejected export is excluded.

Trial 49b uses two terminal choices for each of 15 private binary trees. Tables 19–33 terminate the recursion for J and K with Y and D, respectively. Tables 34–48 use A and X. The [recursive implementation](trial53/privaterule.py) checks separation within each union and reconstructs cross comparisons. Trial 50 modifies the 14 four-column lists while retaining the trial 49b schedule probabilities. Trial 51 refits request probabilities. Trial 52 changes [37 paired requests](paired_requests.tsv) while retaining both ordered public roles. The first two entries in each query are zero-based indices into the four following block types. The TSV records the complete queries before and after the change.

The final step combines the paired requests with the [tree choices](trial53/choices.json). The computation uses identifiers 21 and 23 for new expressions after moving earlier uses to equivalent copies 36 and 38. The ordinary, paired and closed requests must be interpreted with the same assignments. In trial 53 the two closed lists have identifiers (20, 24, 2, 21) and (38, 22, 3, 21). The identifiers in Sections 1 and 2 refer to the controlled comparison between trials 49b and 50.

## 4. Reproducibility and scope

Run `python -B check.py` with Python 3.10 or later. It checks the saved logs and changes, recomputes the two examples and tests the geometry of trials 50 and 53. The [arithmetic replay](REPLAY.md) is separate. The numerical inputs and selected comparisons are included. The packet does not reproduce the exploratory optimizer.

The main review questions are whether the rebuilt closed-table weights account for every use of the changed lists, whether copied private trees preserve the relevant roles, and whether the paired requests respect the order in which information becomes available. The computations share code and mathematical assumptions. No claim of priority, optimality or independent certification is made.

The construction builds on [Nazeeh Abdul-Hadi’s matching framework](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7), refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram, and the [earlier coordinated substitutions](https://github.com/champagnej/c7-matching-9a/blob/3294989a048446cc5d8d88818cbfc57894089483/v12/PAPER.md). OpenAI ChatGPT and Codex assisted with the search, software, verification and drafting.
