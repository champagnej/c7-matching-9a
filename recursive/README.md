# Recursive product lists for a matching construction on the seven-cycle

Jason Champagne · 22 December 2026

## Result

We propose the provisional lower bound

$$\Theta(C_7)>\frac{32588529877296}{10^{13}}=3.2588529877296.$$

Here $\Theta(C_7)$ is the supremum of $\alpha(C_7^{\boxtimes n})^{1/n}$ over positive integers $n$. A code consists of words over the seven symbols of the cycle. Two words must differ by at least two steps around the cycle in some coordinate. The calculation uses a matching construction and a finite conversion argument. It does not enumerate a code of the final length.

The increase over [our previous release](../v14/README.md) is 0.00000044728022. The increase over the [public submission of Pulikkoonattu and Shivaram](https://github.com/teorth/optimizationproblems/pull/1390), open on 22 December, is 0.0000004284096. Independent review of the mathematical argument remains open.

## Why changing the composition of a list helps

A matching calculation can use a partial word in more than one way. Some words can be distinguished from every member of a designated even class by looking only at the public coordinates. Call these words Q. Call the remaining words P. A Q word can satisfy a comparison that some P words cannot.

Suppose a particular use values a unit of P at $a$ and a unit of Q at $b$. Moving weight $\varepsilon$ from P to Q changes the contribution by $(b-a)\varepsilon$, even if the total weight is constant. For example, if $a=0.95$ and $b=1$, moving 0.01 changes the contribution by 0.0005. These illustrative numbers explain why the search tracks both classes. The actual valuations depend on all uses, so we re-evaluate the complete matching calculation after choosing a substitution.

The main construction takes a list that already separates P from Q and uses it inside another list. It puts the distinguished part on an existing prefix and reserves extra private coordinates for the remaining columns. This lets an improved list serve several requests. The comparison must still examine the same coordinates in both words. The [placement argument](PROOF.md) explains that constraint.

## Where the gains occurred

The first row is an outside comparison. Each subsequent row compares consecutive cutoffs along one search path. One unit in the last column is $10^{-9}$. Bars show approximately ten units per full block.

| Construction | Cutoff | Increase in billionths | Relative size |
|---|---:|---:|:---|
| Pulikkoonattu and Shivaram | 3.25885255932 | — | |
| First use of frozen prefix lists | 3.2588527934632 | 234.1432 | ███████████████████████▍ |
| Second level of reuse | 3.2588528715148 | 78.0516 | ███████▊ |
| Reuse across widths and new private partners | 3.2588529230032 | 51.4884 | █████▏ |
| Two additional requests | 3.2588529429265 | 19.9233 | ██ |
| Prefixes of widths 10 and 11 | **3.2588529877296** | **44.8031** | ████▌ |

The first comparison includes differences between two research groups' constructions. The intermediate rows are historical search checkpoints. They include refitting and conservative rounding, so the differences do not isolate causal effects. The [certificate](certificate/) and [replay](REPLAY.md) cover the final row. The [table as CSV](checkpoints.csv) allows comparisons without rounding the cutoffs to floating point.

## From trial 60 to the new certificate

The [input lists](certificate/base.json) and [right-row substitutions](certificate/separator.json) are unchanged from [trial 60](../v14/trial60/). We preserve the request options, ordered public widths, conditional modes and variant words. The fit changes the masses in 19 policy menus and 55 variants, together with the 72 prices and 72 multipliers. The two additional requests come from option zero of policies 45 and 48, using zero-based indices.

The [recipe](certificate/recipe.json) has three stages. Its nine initial lists have no recursive calls. The next eleven use 22 changed private columns with 134 selected prefix sites. The final 25 lists use 46 changed columns with 250 selected sites. The last two widths come from [joining](certificate/joins.json) existing blocks of seven or eight groups to a reflected three-group block. Each group contains five coordinates. The larger widths occur inside the construction without enlarging the public requests.

To extend this work, start with a copy of the certificate. Each stage record gives the key, the ordered columns, the product rows and the edited columns. An edit gives a zero-based column, a parenthesized binary tree and the widths at which to call an earlier list. Recheck the entire chain after changing an earlier stage. The simplest control is to keep the tree and its partners fixed while varying the selected sites. Measure the new role weights, then test the complete schedule. Changes on separate branches may overlap.

## Evidence and scope

The original computation saved a cutoff and an integer calculation before its environment became unavailable. We rebuilt the construction from trial 60 and the recorded search steps. The new numerical fit gave the same conservative cutoff with slightly different integer inputs. All verification data here refer to that single, newly frozen certificate. The original total is not used as evidence for the new one.

The [structure check](structure.py) tests 55,951 inherited row pairs, 7,338 recursive row pairs, the private induction, both public joins and the storage limits. The three arithmetic calculations use different representations and share mathematical assumptions. The [proof extension](PROOF.md) states the remaining dependencies. This is a computational proposal for review.

## Attribution and citation

The construction uses [Nazeeh Abdul-Hadi's matching framework](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching) and its [source acknowledgments](https://github.com/nazeeh111/open-mathematics/blob/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/NOTICE.md). We thank Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram for related refinements and comparisons. See [trial 60](../v14/README.md) for the earlier lineage. Jason Champagne directed the research. OpenAI ChatGPT and Codex assisted with search design, implementation, reconstruction, verification and drafting.

Please cite the [research note and software](../CITATION.bib) with the revision you used. For numerical comparisons, include the cutoff and the digest of the matching total.
