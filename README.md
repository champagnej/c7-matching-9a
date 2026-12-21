# Conditional supply schedules for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v6

We propose **Θ(C₇) > 3.258852139068279**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 1.171340284 × 10⁻⁸ |
| [Champagne v5](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) | 3.2588521367925766 | 2.2757024 × 10⁻⁹ |

## What changed

Version 5 replaced 140 right-side rows with 14. We keep that exchange and the 36 matching pools. The new construction changes 12 product lists and allows five classes of marks on the left to switch from requests to supply. We fit request probabilities and schedule probabilities together. The search selects the data. The verification uses integer arithmetic.

A child needs places in its parent. When comparing two assignments, we must be able to identify the same first place in both. Some rows previously lacked such a place. In the new schedule, when a class switches to supply, its singleton row fills an unused prefix with a real first place. This lets it use the same ordering as the other rows in its class. The decision is shared across the class at a given copy. Choosing separately for every row would invalidate the comparison.

See [the schedule argument](SCHEDULE.md) for the required witnesses, probabilities and counting changes. The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the inherited row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **both** input files. The threshold in base.json is the intermediate result before scheduling. The final trial numerator is 3258852139068279000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `740d825d1f8e507f9ec38e124fa9b271f662af3afd7065075007f3f3a181c496` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies and joint events | `97292c1d0f5cfb703540d8c5b19d1441c425995c1e805c25621503b570af19c4` |
| [pools.patch](pools.patch) | Combined patch against the pinned upstream revision | `e05895020f1e8504ea2e9657bf29a69c7042a7882eba525a96995d0354db1f24` |

## Replay

Use a fresh copy of this evidence directory and a separate upstream checkout. Start in the evidence directory. Use Python 3.10 or newer with NumPy and SciPy, a C11 compiler and Git. The default solver uses gmpy2 and checks all 72 equations with Python integers. To omit gmpy2, run verify.py with --slow. Keep assertions enabled.

```sh
E="$PWD"
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
python3 "$E/verify.py"
python3 "$E/audit_modes.py"
python3 "$E/expand_modes.py"
```

Run in that order. The first writes schedule-totals.json in the evidence directory. The second reconstructs the classes and writes schedule-rows.json. The third expands the alternatives using that class manifest. The audit scripts adapt the patched upstream scripts in memory. The older apply.py and patch.json are unused. The optional blockers.py from v5 takes base.json and reconstructs the inherited right-side exchange only.

All three local checks passed. The audits reproduced the same 506 gain floors with minimum 1961726509282361642122006. The expansion counted 57,847,058 alternatives. The SHA-256 of the hexadecimal total is `0a57ef61bacbb9de9ffd08fee08e49fcbf16b83e487a3c7a0b46b9f8bd724fa5`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Conditional supply schedules for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v6. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts.
