# Coordinated row exchanges in a matching construction for C₇

Jason Champagne · 21 December 2026 · Provisional computational result

**We propose Θ(C₇) > 3.25885233897121**, conditional on the matching argument extending to the supplied schedule. Three local arithmetic paths agree on the integer totals. A separate geometry program checks the custom lists and variants. The proof still needs independent review.

## Construction

The [paired example](README.md#a-two-row-example) changes a single column while keeping the others fixed. Here we also let the column responsible for distinguishing a pair change. A candidate only survives if every pair in the resulting list has a separating column.

For example, in block types (9, 32, 30), replace **AZH and XZV with JNH and KZV**. The first column changes in both rows, and the middle column changes from Z to N in the first row. This gives the search options that a fixed choice of the other two columns would exclude. The check compares the replacements against every retained row as well as each other.

The [recipe](exchange/recipe.json) records 56 edits across 33 variant lists and 11 custom lists. Some lists change more than once. The request policies, mode masses, helper rules and separator of trial 45 stay fixed. The fitted vectors and rate change. The gain belongs to the combined construction and fit. The example alone has no claimed numerical gain.

## Two comparisons

| Starting point | Rate | Difference to exchange |
|---|---:|---:|
| Trial 45, actual parent | 3.25885227762332 | +0.00000006134789 |
| Trial 46, separate search | 3.25885228741434 | +0.00000005155687 |

Both searches began with trial 45. Their gains cannot be added. The [chart](GAINS.md) shows the branches side by side.

## Reproduce and review

From the extracted packet, run these commands with ordinary Python 3.10 or newer and assertions enabled.

```sh
python -B check_exchange.py
python -B exchange/geometry.py exchange
```

The first program rebuilds the base and schedule from trial 45 and the recipe, which includes both fitted vectors. The second checks 42,516 pair comparisons over 34 variants and 209 custom lists. The geometry check uses a broader list inventory than the earlier trial 46 check.

For the numerical claim, follow [the arithmetic instructions](README.md#reproduce-the-arithmetic). Use the exchange directory for this result. Require PASS from [verify](logs/exchange/verify.log), [audit_modes](logs/exchange/audit_modes.log) and [expand_modes](logs/exchange/expand_modes.log). Their shared digest is `b080f6a99c72719af67ae6f7314ef35930e901596ae95849a26d0c491a0d7055`. The trial numerator is 3258852338971210000000000000000 over 10³⁰.

**Review priorities.** Check the use of three-entry custom lists in [schedule_base.py](exchange/schedule_base.py), especially where other computations formerly assumed four entries. Check the decision order and omitted-parent accounting against the [inherited schedule](background/SCHEDULE.md) and [omission argument](background/OMISSION.md). The arithmetic paths share assumptions and routines. The packet reproduces the selected candidate, including its fitted inputs. It does not recreate the exploratory optimizer.

The implementation builds on [Abdul-Hadi’s matching framework](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7) and the refinements of Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. AI assistants contributed to the search, coding and preparation of this draft. No novelty or optimality claim is made.
