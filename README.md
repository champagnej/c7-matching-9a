# Conditional supply schedules for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v7

We propose **Θ(C₇) > 3.258852145143101**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 1.778822484 × 10⁻⁸ |
| [Champagne v5](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) | 3.2588521367925766 | 8.3505244 × 10⁻⁹ |
| [Champagne v6](https://github.com/champagnej/c7-matching-9a/tree/4d019f0123aaea4a518cc9cc3f4b2366f1bdbcab) | 3.258852139068279 | 6.074822 × 10⁻⁹ |

## What changed

We retain the right-side exchange from v5 and the conditional scheduling argument from v6. We replace the 12-product lists for the ordered width triples (7, 2, 6), (8, 2, 6) and (9, 1, 9) with 15-product lists. Each string in base.json names one product. The separation test checks every pair in each replacement list. All other product lists remain unchanged from v6.

The number of products alone does not determine the gain. The changes also alter how weight is distributed between roles at the marks. We refit the request probabilities and schedule together. Seven left-side classes now have positive switching probability. The lists have the same widths and role-vector limits as before. The verification uses integer arithmetic.

A child needs places in its parent. When comparing two assignments, we must be able to identify the same first place in both. Some rows previously lacked such a place. In the new schedule, when a class switches to supply, its singleton row fills an unused prefix with a real first place. This lets it use the same ordering as the other rows in its class. The decision is shared across the class at a given copy. Choosing separately for every row would invalidate the comparison.

See [the schedule argument](SCHEDULE.md) for the required witnesses, probabilities and counting changes. The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the inherited row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **both** input files. The threshold in base.json is the intermediate result before scheduling. The final trial numerator is 3258852145143101000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `e2326c9e1f2b4e7588ab047cc6a2d3f89bd3f62a8706473c9ea1f7372051fe29` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies and joint events | `ffe124a8fed1a508621d98e046469b98bd4171662c35e92223937547a930b188` |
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

All three local checks passed. The audits reproduced the same 516 gain floors with minimum 1960653780044779273434445. The expansion counted 58,070,048 alternatives. The SHA-256 of the hexadecimal total is `e5632cec7698335ed8f072108e69ae22a4f9760ed51be656bd03085d65080f29`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Conditional supply schedules for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v7. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts.
