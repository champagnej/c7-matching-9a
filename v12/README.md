# Replication guide for Champagne2026-9a-v12

The [research note](PAPER.md) describes the proposed bound. The [comparison table](GAINS.md) reports the individual changes. Run the following commands from the v12 directory.

```sh
python -B trial48/geometry.py trial48
python -B compare48.py
python -B check_exchange.py trial47
python -B test_pairs.py trial47
```

Trial 48 is the principal result. Its geometry check covers 49,240 comparisons. The comparison script verifies 48 additional entries across 32 policies. The last two commands reproduce the preceding trial 47 calculation, with 39 reconstructed changes and 47,923 comparisons. These checks concern the inputs and geometry. The [arithmetic replay](#reproduce-the-arithmetic) tests the proposed threshold.

## A two-row example

The following earlier example illustrates why simultaneous substitutions can be necessary.

Run `python switches.py` from this directory with Python 3.10 or later. No packages or network access are needed. Start with the first two rows affected in the list for block IDs (6, 28, 29, 2).

| First row | Second row | What separates them? |
|---|---|---|
| ANVF | XZHN | A and X in column 1 |
| JNVF | XZHN | Nothing in the supplied tables |
| ANVF | KZHN | Nothing in the supplied tables |
| JNVF | KZHN | J and K in column 1 |

The last three columns cannot help this pair. If a search keeps only valid single edits, it misses the last row of the table. The script also checks the other 27 rows in this list. Across all 11 examples it should finish with `PASS 11 paired switches, 22 single edits rejected`.

**Application to other lists.** In [switches.py](switches.py), call `candidates(words, edges)` with a list of equal-length strings and one set of ordered separating pairs per column. Include both orientations of a symmetric pair. For each column the function links A/X rows that rely on that column, switches a connected group at a time, and checks all pairs again. It yields the zero-based column, replacements and new list. Try allowing several groups to switch together. Keep the final all-pairs check.

[examples.json](examples.json) contains trial 41 separation tables and the 11 selected starting lists. The script enumerates feasible switches before comparing them with the trial 42 certificate. These are selected examples. They test feasibility given the tables. They cannot establish the rate, the completeness of the search or the validity of the underlying tables.

## From a valid change to a better rate

Different sets can keep the same rows distinguishable while changing how many blocks of each kind are available. The matching calculation checks whether those supplies can meet the requests of the construction. A valid switch can still be unhelpful. To assess it, refit the weights and verify a proposed rate using integer arithmetic.

| Checkpoint | Rate under test | Change |
|---|---:|---|
| 41, starting comparison | 3.25885224583698 | Original lists used in the experiment |
| 42 | 3.25885225350236 | Eleven paired switches and a refit |
| 43 | 3.25885227574295 | One more pair in a custom tree and a refit |

Trial 43 extends J and K to block 26 using [a recursive rule](trial43/privaterule.py). In the list (19, 22, 4, 26), FVNX becomes FVNK and NHFA becomes NHFJ. Compare the two base.json files. The schedules retain the same policies, 34 variants and 46 modes. Their fitted vectors and integer rate numerators differ. The increase of 0.00000002224059 includes the refit.

Trial 44 gave that pair its own tree of width 12, identified as block 33. Trial 45 changed its terminal letters from A and X to Y and D. The two helpers retained the same total weight at each degree. Giving a larger share to the more valuable row raised the checked rate again.

| Trial | Rate under test | Gain over previous trial |
|---|---:|---:|
| 44 | 3.25885227718671 | 0.00000000144376 |
| 45 | **3.25885227762332** | 0.00000000043661 |
| 46 | **3.25885228741434** | 0.00000000979102 |

Read [the separation argument](METHOD.md) for the recursive rule and [the experiment log](EXPERIMENTS.md) for the search decisions and unsuccessful tests. The log names local discovery scripts outside this packet. The packet includes the fixed inputs needed to check the results.

## Check the geometry separately

Run `python -B review.py trial46` from this folder. This standard-library check reconstructs the helper tables without importing the replay rules. Expect 27 triples, 26 quartets and 12,684 pair comparisons. Trials 43–45 each have 30 triples, 12 quartets and 7,346 comparisons. Trial 42 has 11 quartets and 6,968 comparisons. Geometry alone cannot verify the rate.

## Reproduce the arithmetic

Use a fresh copy of this folder. The following POSIX shell commands assume Git, Python 3.10+, NumPy, SciPy, gmpy2 and a C11 compiler. Leave assertions enabled. The upstream revision and patch are pinned below. Local tests used an already prepared Windows checkout. The POSIX instructions have not yet been verified on a separate installation.

```sh
set -eu
E="$PWD"
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
for t in trial48; do
  python3 "$E/$t/verify.py"
  python3 "$E/$t/audit_modes.py"
  python3 "$E/$t/expand_modes.py"
done
```

To reproduce the comparisons, replace trial48 in the loop with trial47, paired, exchange, trial45, trial46, trial42, trial43 or trial44. The first script creates the totals, the second reconstructs the rows, and the third expands the choices. Require PASS from each and compare all three printed digests with the corresponding value below. The numerator in schedule.json has denominator 10³⁰. The [saved logs](logs) are comparison material.

| Trial | SHA-256 of the reported totals |
|---|---|
| **Trial 48** | 7884414a645aa0fe68a31e37eab60e28c143f6dbd94bfe5dac4c7d57dc9b20a9 |
| Trial 47 | 5885c6d212a0d96cd2eb850129696dc278bb64e265ae7c6380b703476049079a |
| 44 pairs (paired) | `4743062fb2946a157843bf261d132b38fe2152bb837d34d29dc244a9cd591114` |
| Exchange | `b080f6a99c72719af67ae6f7314ef35930e901596ae95849a26d0c491a0d7055` |
| 42 | `5e5c4b6c9985e3109d159ff76a630596f2da245a63cffd1d36d2bed56e8d7edb` |
| 43 | `2361636d853fa9f70123755604c3c049e7fbbcf84e595bedc78663d0ede14ee6` |
| 44 | `3283f2bc9bc7a9c26ede35293f28a5b977db0be8fbe4c1cfe88798ea14cbf56c` |
| 45 | `33883a05eceb7760c208246e15e1550c74a25f642d189a84d152827fd7b83f49` |
| 46 | 11d2ef7a9ea48c4d28aeeb373c2bd2539184c2bd7a12033e7a91c26790dd040c |

## Scope of independent review

The checks share code and inputs. Independent review of the mathematical implication for Θ(C₇) is still needed. In particular, check that the helper choices are available at the moment they are used and that the recursive rule preserves the required separations. The [schedule](background/SCHEDULE.md), [role choices](background/POST_ROLE.md), [omission argument](background/OMISSION.md) and [parity comparisons](background/SEPARATOR.md) describe earlier versions. Use the trial files for the actual numerical inputs and later helper rules.

This work builds on the matching framework and refinements of Nazeeh Abdul-Hadi, Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. See the [earlier evidence and attribution](https://github.com/champagnej/c7-matching-9a/tree/18107a24bf907902ac909f871689b61c428a96a2). When reporting a replication, include the trial, upstream commit, environment, three digests and any differing row or failed check. No optimality or priority claim is made.
