# Role-dependent supply schedules for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v11

We propose **Θ(C₇) > 3.2588521874537**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 6.009882384 × 10⁻⁸ |
| [Champagne v10](https://github.com/champagnej/c7-matching-9a/tree/0dda03911dc1164fe4105c7e4f5d161529690323) | 3.2588521852631 | 2.1906 × 10⁻⁹ |
| [Separate submission #1378](https://github.com/teorth/optimizationproblems/pull/1378) | 3.25885216367969595 | 2.377400405 × 10⁻⁸ |

## What changed

In v10, an active left row offered two places. In v11 the first role determines whether the second place exists. If the first role is P, the singleton offers only the first place and we exclude the competing P,Q row in that branch. If it is Q, both places remain. Keeping the competing row could leave two assignments with no separating position.

The [role-dependent rule](POST_ROLE.md) applies to all 51 active events across 24 classes. It keeps the event labels and probabilities fixed. We also refitted request probabilities, so the increase over v10 includes both changes.

## Inherited construction

We reused request lists across different widths. A product can skip a parent place when each pair of products still separates at a position both use. The remaining places keep their original numbers. See [the omission argument](OMISSION.md) and [the supply schedule](SCHEDULE.md).

We retain the right side of v10. Starting with 6,329 rows, we removed 172 and added 32. The resulting 6,189 rows are numbered before applying 612 changes to the first slot. In 34 comparisons, an even code on one side separates from every possible opposing word of role Q. This allows the two rows to use different requests. See [the parity argument](SEPARATOR.md).

The numerical search alternated changes to the lists and rows with refits of the request probabilities. A row change that lost at fixed probabilities improved after refitting. The replay below checks a specific construction, without assuming optimization converged.

The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the earlier row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **all three JSON inputs** below. Only schedule.json gives the final threshold. The final trial numerator is 3258852187453700000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `ceab2547fba4944323015776b8a91c7f21edbea6c9d9956b5bab3df6d2f65edd` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies, joint events and omission variants | `b5ce647f1456027503e03c7bac2b2043533b8e282fa054403ec7eab0840e97dd` |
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

All three local checks passed. The audits reproduced the same 554 gain floors with minimum 5124177349181902475529335. The expansion counted 33,162,363,895 alternatives. The SHA-256 of the hexadecimal total is `1c3525d50a62238aaa27fcfa5a8c67f24bbf4dd06f3471450c284be884f51cab`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Role-dependent supply schedules for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v11. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts, and reviewed the screening comparison.
