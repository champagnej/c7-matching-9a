# Conditional supply schedules for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v8

We propose **Θ(C₇) > 3.258852163679515**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 3.632463884 × 10⁻⁸ |
| [Champagne v5](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) | 3.2588521367925766 | 2.68869384 × 10⁻⁸ |
| [Champagne v6](https://github.com/champagnej/c7-matching-9a/tree/4d019f0123aaea4a518cc9cc3f4b2366f1bdbcab) | 3.258852139068279 | 2.4611236 × 10⁻⁸ |
| [Champagne v7](https://github.com/champagnej/c7-matching-9a/tree/ea245e08a9b34eac6e1b3c8271aa9c3595e24f8f) | 3.258852145143101 | 1.8536414 × 10⁻⁸ |

## What changed

We retain the v5 right-side exchange and the v6 conditional scheduling argument. Compared with v7, we added 124 request choices across 33 policies. Each new choice uses three columns. We screened candidates by their predicted gain, then refitted the probabilities and conditional schedule together. All 24 eligible left-side classes now switch with positive probability.

The checker tests separation within each product list. The adapted programs then check the schedule using integer arithmetic. The numerical search only proposes inputs.

A child needs places in its parent. When comparing two assignments, we must be able to identify the same first place in both. Some rows previously lacked such a place. In the new schedule, when a class switches to supply, its singleton row fills an unused prefix with a real first place. This lets it use the same ordering as the other rows in its class. The decision is shared across the class at a given copy. Choosing separately for every row would invalidate the comparison.

See [the schedule argument](SCHEDULE.md) for the required witnesses, probabilities and counting changes. The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the inherited row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **both** input files. The threshold in base.json is the intermediate result before scheduling. The final trial numerator is 3258852163679515000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `373a68412da444f38b7830453e8b4f7cdc6ce20a668ed2d2e2f798cfabb65088` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies and joint events | `71c0ed1ab56b226dbf7502e4fc6c88755ecd8c0700c72fa4aaea9ded033e1d93` |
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

All three local checks passed. The audits reproduced the same 664 gain floors with minimum 1956561753706502739803118. The expansion counted 1,227,778,549 alternatives. The SHA-256 of the hexadecimal total is `b437dc989afb42f66dbf2401772614c5810903d63d9b4a9e9e6e7eb5973a6f7f`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Conditional supply schedules for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v8. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts.
