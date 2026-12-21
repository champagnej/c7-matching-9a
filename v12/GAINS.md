# Numerical comparison of the seven-cycle schedules

## Results relative to trial 45

All five comparisons use trial 45 (3.25885227762332) as the reference. The increases overlap and cannot be added. Each full block in this figure denotes 2 × 10⁻⁹ in the rate.

| Construction | Reported threshold | Increase in units of 10⁻⁹ | Relative magnitude |
|---|---:|---:|:---|
| [Trial 46](RESULT.md) | 3.25885228741434 | 9.79102 | `█████` |
| [56 exchanges](EXCHANGE.md) | 3.25885233897121 | 61.34789 | `███████████████████████████████` |
| [44 paired changes](PAPER.md) | 3.2588523407287 | 63.10538 | `████████████████████████████████` |
| [Trial 47](PAPER.md) | 3.25885234687395 | 69.25063 | `███████████████████████████████████` |
| [Trial 48](PAPER.md) | **3.25885237317** | **95.54668** | `████████████████████████████████████████████████` |

Trial 48 expands the request menus and gains 26.29605 in units of 10⁻⁹ over trial 47. Trial 47 applies the substitution rule to trial 46. Its increment over that parent is 59.45961 in units of 10⁻⁹. The difference relative to the 44-change result is 6.14525 in the same units.

## Historical comparisons through trial 46

Each increment is measured from the preceding listed threshold, beginning at the Pulikkoonattu–Shivaram reference of 3.25885212735487616. Each full block in this table denotes 10⁻⁹. A dot indicates a positive increment below the plotting resolution.

| Step | Increase in units of 10⁻⁹ | Relative magnitude | Principal change |
|---|---:|:---|---|
| v1 | 0.05759 | `·` | Change two helpers together |
| v2 | 0.12718 | `▏` | Give branches separate helpers |
| v3 | 1.58314 | `█▋` | Split 18 pools into 36 |
| v4 | 2.58371 | `██▋` | Tailor 39 product lists |
| v5 | 5.08609 | `█████▏` | Replace 140 right-side rows with 14 |
| v6 | 2.27570 | `██▎` | Share a conditional supply rule |
| v7 | 6.07482 | `██████▏` | Expand three product lists |
| v8 | 18.53641 | `██████████████████▌` | Add 124 request choices across 33 policies |
| v9 | 8.97318 | `█████████` | Request parent space only when needed |
| v10 | 12.61040 | `████████████▋` | Use parity to distinguish more requests |
| v11 | 2.19060 | `██▎` | Adapt supply to the first observed role |
| T31 | 0.48100 | `▌` | Refit requests and supplies together |
| T36b | 0.00470 | `·` | Change component 89 |
| T37 | 0.00033 | `·` | Also change component 75 |
| T39 | 30.27743 | `██████████████████████████████▎` | Leave prefixes free when endings suffice |
| T40 | 17.11961 | `█████████████████▏` | Apply the same rule recursively |
| T41 | 10.50021 | `██████████▌` | Offer more choices at smaller widths |
| T42 | 7.66538 | `███████▋` | Switch linked pairs in 11 lists |
| T43 | 22.24059 | `██████████████████████▎` | Adapt a helper to one pair of rows |
| T44 | 1.44376 | `█▌` | Give that pair its own tree |
| T45 | 0.43661 | `▍` | Rebalance the two terminal choices |
| T46 | 9.79102 | `█████████▊` | Refit competing four-entry requests together |

## Input thresholds

| Step | Reported threshold | Increase in units of 10⁻⁹ |
|---|---:|---:|
| v1 | 3.258852127412465194267698003968 | 0.057589034267698003968 |
| v2 | 3.258852127539641218245106597888 | 0.12717602397740859392 |
| v3 | 3.258852129122776395605914681344 | 1.583135177360808083456 |
| v4 | 3.258852131706489812978507972608 | 2.583713417372593291264 |
| v5 | 3.2588521367925766 | 5.086086787021492027392 |
| v6 | 3.258852139068279 | 2.2757024 |
| v7 | 3.258852145143101 | 6.074822 |
| v8 | 3.258852163679515 | 18.536414 |
| v9 | 3.258852172652700 | 8.973185 |
| v10 | 3.2588521852631 | 12.6104 |
| v11 | 3.2588521874537 | 2.1906 |
| T31 | 3.2588521879347 | 0.481 |
| T36b | 3.2588521879394 | 0.0047 |
| T37 | 3.25885218793973 | 0.00033 |
| T39 | 3.25885221821716 | 30.27743 |
| T40 | 3.25885223533677 | 17.11961 |
| T41 | 3.25885224583698 | 10.50021 |
| T42 | 3.25885225350236 | 7.66538 |
| T43 | 3.25885227574295 | 22.24059 |
| T44 | 3.25885227718671 | 1.44376 |
| T45 | 3.25885227762332 | 0.43661 |
| T46 | 3.25885228741434 | 9.79102 |

The v entries are earlier proposals. The T entries are experimental checkpoints. The differences include refitting and the choice of a conservative cutoff. They do not isolate causal effects. Trial 38 used a different family of constructions and is excluded.

Run `python chart.py` to regenerate this table from [gains.csv](gains.csv) and the supplied schedules. The program checks the five historical cutoffs for trials 42–46 against their numerical inputs.
