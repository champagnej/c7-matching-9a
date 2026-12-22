# Conditional substitutions in recursive product lists for the seven-cycle

Jason Champagne · 22 December 2026

We propose the provisional lower bound

$$\Theta(C_7)>\frac{325885300548532}{10^{14}}=3.25885300548532.$$

The [previous construction](../recursive/README.md) gives 3.2588529877296. The increase is **0.00000001775572**. The [frozen certificate](test/), [computational evidence](evidence/) and [replay instructions](REPLAY.md) accompany the claim. Independent review of the matching and placement arguments remains open.

## Why a conditional substitution helps

The goal is to keep words distinguishable. Two words are separated when, in at least one shared coordinate, their symbols are at least two steps apart on the seven-cycle. In a product list each letter names a family of partial words. A replacement that works for some members of a family can fail for others.

Consider the rows `AHNX` and `XVNX`. Split their common last factor X into two separated parts, L and R. Every member of L is separated from every member of H on those same coordinates. We can now treat the two parts differently.

| Original row | Last factor in R | Last factor in L |
|---|---|---|
| AHNX | AHNR | JHNL |
| XVNX | XVNR | KVNL |

The R cases keep the original first factors. In the L cases we can use J and K, which are separated from one another. A comparison between an L case and an R case is settled by the last factor. The additional separation from H can settle comparisons against other rows. All pairs in each resulting list must still pass the geometry check. The calculation then evaluates the entire schedule, since an improvement in one list can change the value of another.

For two tested positions, partition by the first R. Require L at every earlier tested position and leave later ones unchanged. Replace the first factors only when both tests give L. These alternatives are disjoint and cover every original case. The partition is fixed inside the product list and supplies no extra information to a scheduling decision.

## What changed

The [edit record](edits.json) contains **103 substitutions in 84 distinct lists**. The [comparison program](provenance_check.py) reconstructs the final rows from the previous release. It verifies that only the prices, multipliers and threshold changed in the schedule.

| Stage | Tests at one position | Tests at two positions | Total substitutions | Row pairs checked |
|---|---:|---:|---:|---:|
| 0 | 9 | 4 | 13 | 2,699 |
| 1 | 11 | 3 | 14 | 2,411 |
| 2 | 64 | 12 | 76 | 23,688 |
| Total | 84 | 19 | 103 | 28,798 |

Stage 2 makes 47 formerly implicit lists explicit at their original addresses. Those lists account for 54 substitutions. All stages retain their public joins, column dimensions and prefix choices. The numerical increase above measures the full change including the balancing weights. It does not assign separate gains to individual substitutions.

## Separation and placement

For an ordinary private tree, L consists of the X partial words separated from every H word at the same positions. R is the complement in X. The [structure check](structure.py) counts these parts for all 30 private tables by inclusion and exclusion. An unspecified coordinate cannot witness separation.

At an oriented recursive leaf put L = N and R = D. At an internal node, juxtaposition denotes the product on the existing left and right positions, and a plus denotes disjoint union. The symbol ∗ denotes the free left child. Use the expansions

```text
L = L_left N_right + Q_left D_right
R = R_left N_right + ∗ A_right
H = H_left N_right + N_left V_right
```

Here Q is the frozen odd role on a selected prefix, or A + D at an unselected prefix. Adding the L and R expressions recovers the original expansion of X. To compare L with the first term of H, use either the inductive separation of L from H on the left or that of D from N on the right. Against the second term of H, use N or D versus V on the right. The leaf comparisons also hold under reflection. L and R inherit separation from I and V as subsets of X. Distinct parts are separated by the product expansion, descending to the leaf when necessary.

The two parts use the existing ordered coordinates. Entering Q ends descent on the selected prefix, and the other child is ordinary. R adds no call. Thus the change uses the same storage assignment as the [recursive construction](../recursive/PROOF.md). The [additional geometry test](geometry_extra.py) checks the local induction and storage indices. The [contact test](contact_check.py) recomputes the public joins of widths 10 and 11. A review of physical alignment across requests, simultaneous use and the inherited finite conversion remains necessary.

## Evidence and attribution

The integer, packed and per-word computations agree on the total digest and the least of 1,045 gain floors. The packed path forms R by recurrence and subtracts it from X. The per-word path constructs both parts separately. The three paths share assumptions and the latter two share a row manifest. The finite code itself has not been enumerated.

This work builds on [Nazeeh Abdul-Hadi’s matching framework](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching), [trial 60](../v14/README.md) and the [recursive product lists](../recursive/README.md). See the earlier notes for the contributions of Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search, implementation, calculation, verification and preparation of the submission.

Please cite the [research note and software](../CITATION.bib) with the revision used.
