# Conditional requests and parity separation for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v10

We propose **Θ(C₇) > 3.2588521852631**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 5.790822384 × 10⁻⁸ |
| [Champagne v9](https://github.com/champagnej/c7-matching-9a/tree/85b67a0b92159655ccc5f500c1f02517ac45d025) | 3.258852172652700 | 1.26104 × 10⁻⁸ |
| [Separate submission #1378](https://github.com/teorth/optimizationproblems/pull/1378) | 3.25885216367969595 | 2.158340405 × 10⁻⁸ |

## What changed

We reused request lists across different widths. A product can skip a parent place when each pair of products still separates at a position both use. The remaining places keep their original numbers. See [the omission argument](OMISSION.md) and [the supply schedule](SCHEDULE.md).

We also changed the right side. Starting with 6,329 rows, we removed 172 and added 32. The resulting 6,189 rows are numbered before applying 612 changes to the first slot. In 34 comparisons, an even code on one side separates from every possible opposing word of role Q. This allows the two rows to use different requests. See [the parity argument](SEPARATOR.md).

The numerical search alternated changes to the lists and rows with refits of the request probabilities. A row change that lost at fixed probabilities improved after refitting. The replay below checks a specific construction, without assuming optimization converged.

The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the earlier row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **all three JSON inputs** below. Only schedule.json gives the final threshold. The final trial numerator is 3258852185263100000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `f3f3b951aca6a0668f3306a5f06d151f9f9873c4150bc3226ae7408239d64fdb` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies, joint events and omission variants | `6f6a89bba4cdcae0be1ae3c81ac58d8535c4d26f338e5a7355240ff9f129965d` |
| [separator.json](separator.json) | Right-side slot changes in block order | `ad4a61ad195708d453f6a4268f94332a01d9815dc2e455c6b2d47af964d51e91` |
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

Run in that order. The first writes schedule-totals.json in the evidence directory. The second reconstructs the classes and writes schedule-rows.json. The third expands the alternatives using that class manifest. The audit scripts adapt the patched upstream scripts in memory. The older apply.py and patch.json are unused. The historical blockers.py is unused.

All three local checks passed. The audits reproduced the same 656 gain floors with minimum 5363307998673032472324568. The expansion counted 27,259,231,393 alternatives. The SHA-256 of the hexadecimal total is `c90c93a556a58514b7cd1e7bbb652b643ecc17bbdba0c65e95faa01086492f01`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Conditional requests and parity separation for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v10. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts, and reviewed the screening comparison.
