# A sixty-round partial code for the seven-cycle

Jason Champagne · 24 December 2026

We propose the provisional lower bound

$$\Theta(C_7)>\frac{32588576710968}{10000000000000}=3.2588576710968.$$

This is 0.0000008310968 above our [previous result](https://github.com/champagnej/c7-matching-9a/tree/c59c1cd47f37592ab201237984a53ed03434d751/iterated), which gave 3.25885684. It is also 0.00000008570071 above 3.25885758539609, the provisional entry PS2026-9a-retuned-180 by Pulikkoonattu and Shivaram in the [public table](https://teorth.github.io/optimizationproblems/constants/9a.html). We have not rechecked that entry, and our own result still needs independent mathematical review.

## The construction in brief

The certificate [iter.json](iter.json) is a finite partial code built with the same recursion as our previous release. Each round builds eleven lists from public nodes and private label trees, using only the lists from the round before. The final code is a union of 18 products of three terminal trees. If its words are pairwise separated, each fixes at least one letter, and their weights add up to more than one at t, then Θ(C₇) > t. The full format and the argument are in [FORMAT.md](FORMAT.md).

Several parts carry over from the previous release. These are the six seed sets, the 294 public nodes, the Y, Z and W labels with yz equal to 5 and the 18 terminal products. The recursion now runs for 60 rounds with 220 intermediate rows and 13 tree tables. Width 1 uses three private trees, while widths 2 to 11 use two.

## What worked

We made five changes from the previous release.

1. The recursion runs for 60 rounds instead of 15, because the last tree table repeats 46 times.
2. Widths 2 and 3 use two private trees instead of three. This idea comes from the public [README](https://github.com/geekymode/shannon_capacity_graph_c7/tree/810a446ba28295fc199670fbba3cbd314dad6dcd/experiments/c7-two-tree) of Pulikkoonattu and Shivaram's two-tree experiment.
3. All 13 tree tables and the three terminal trees are new.
4. The row lists at widths 1 to 7 are new. We found them with a large-neighbourhood search over row lists that used an exact integer solver for each piece. Its last step changed six rows at widths 2 and 3, where a Y or Z label became I or L.
5. In the last tree table, which repeats 46 times, both private trees at width 2 and one at width 10 were replaced. The new pair was chosen from about 2,100 candidate trees by scoring every pair at once against the existing rows. Swapping one tree at a time could not find it. The rows did not change.

## What we tried that gave nothing

- We tried a fourth private tree at width 1, a third at widths 2 and 3, and a fourth terminal tree. No row or product used the extra tree in the candidates we tried.
- We looked at wider row libraries. The labels X, R and W add nothing new, because X is the union of L and R, R equals K, and W is the union of Z and K. Any row that uses them can be rewritten without them, so we did not run this search. Mirrored, permuted and enlarged public nodes gave no gain either.
- We tried yz thresholds other than 5 and other tree schedules. Every other threshold we tried scored lower, and every schedule variant we tried tied to 14 digits.
- We re-solved the 18 terminal products. We searched every change of up to four products exactly and none of them helped.
- We ran exact solves of whole row lists. Before the last tree step, exact solves showed that no row list at widths 3 and 7 to 9 beats the current one by more than 10⁻¹⁰, with the trees and the other widths' weights held fixed. These solver runs are not in this package. The other widths are local optima under extensive search, which is not a proof.

## How it is verified

| Check | Scope | Result | Log |
|---|---|---|---|
| iter_check.py, integer flooring at scale 10⁻⁶⁰ | the whole finite certificate | PASS, weight above 1 + 2.17e-11 | [iter_check.log](iter_check.log) |
| iter_audit.py, cell boxes and directed decimal arithmetic | the whole finite certificate | PASS | [iter_audit.log](iter_audit.log) |
| iter15_review_check.py, separately written review checker | all 10320 tree nodes, 38844 row pairs and 153 terminal pairs | PASS | [iter15_review_check.log](iter15_review_check.log) |
| All three at the 11-digit cutoff 325885767109/10^11 | as above | PASS | [integer](iter_check_11.log), [decimal](iter_audit_11.log), [review](iter15_review_check_11.log) |
| All three with the last digit of the cutoff raised by one | negative control | each fails on the weight | rerun with 32588576710969 |
| Real codewords built for the first four rounds | sampled words and pairs, exhaustive for small nodes | PASS | not in this package |
| Lean formalization | the whole certificate | proved, trusting the Lean compiler for two computations | see [lean](lean/README.md) |

The first two checkers are byte-identical to the ones in the previous release, and the third imports no code from them. All three agree on the weight to more than 30 digits.

Run the commands below from this folder with Python 3.10 or later. Keep assertions enabled, so never use -O. The first two checkers only need the standard library. The review checker uses psutil for a memory guard and lower priority if it is installed, and it also runs without it. It took between three and six minutes and about 400 MB in our runs. The [manifest](replay.json) records the cutoff and the certificate digest, and [SHA256SUMS](SHA256SUMS) covers every file. Check it first with `sha256sum -c SHA256SUMS`.

    python -I -B -S iter_check.py iter.json 32588576710968 10000000000000 60
    python -I -B -S iter_audit.py iter.json 32588576710968 10000000000000 60
    python -B iter15_review_check.py iter.json 32588576710968 10000000000000 60 --log rerun_review.log

## What still rests on argument

The three Python checkers do not check the four steps below. Each one is argued in [FORMAT.md](FORMAT.md). The Lean proof covers them for its own version of the certificate, and its limits are listed in [lean](lean/README.md).

1. A finite separating code whose weights add up to more than one at t gives Θ(C₇) > t. This is the standard recursive argument.
2. One finite layout exists. Every call gets its own region and the regions are reserved round by round, so no two calls share private coordinates.
3. All three checkers assume two facts that rest on that layout. The first is that P and Q separate when they are placed at the same call. The second is that Q separates from the ordinary even product on the public interval. Every other separation is checked by code.
4. The induction carries the result from one round to the next. The checkers verify every rule and every row and product pair for all 13 tables, but the step to the next round is an argument. Rounds 5 to 60 were never built as real words.

## Attribution

This construction builds on the [fifteen-round partial code](https://github.com/champagnej/c7-matching-9a/tree/c59c1cd47f37592ab201237984a53ed03434d751/iterated) and the earlier releases it cites. Those notes describe the work of Nazeeh Abdul-Hadi, Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram that informed this search. The main capacity lemma in the Lean proof is Felix Kamieth's. The two-tree tables at widths 2 and 3 follow an idea in the public README of Pulikkoonattu and Shivaram's two-tree experiment.

Jason Champagne directed this work, and AI did much of it. Models from Anthropic, OpenAI and Google were used for the search, the code, the checks, the Lean proof and the writing. [Citation](https://github.com/champagnej/c7-matching-9a/blob/c59c1cd47f37592ab201237984a53ed03434d751/CITATION.bib).
