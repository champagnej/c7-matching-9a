# Conditional parent requests for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v9

We propose **Θ(C₇) > 3.258852172652700**. This provisional computational result uses the matching argument with the changes below. It has not been peer reviewed.

| Comparison | Lower threshold | Increase |
| --- | ---: | ---: |
| [Pulikkoonattu and Shivaram](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) | 3.25885212735487616 | 4.529782384 × 10⁻⁸ |
| [Champagne v8](https://github.com/champagnej/c7-matching-9a/tree/d5863e9c473904c60d985f12e27cbae98b8893e9) | 3.258852163679515 | 8.973185 × 10⁻⁹ |
| [Separate submission #1378](https://github.com/teorth/optimizationproblems/pull/1378) | 3.25885216367969595 | 8.97300405 × 10⁻⁹ |

## What changed

Previously each product in a request list used the same parent places. In v9 a product can leave a place unused if every pair of distinct products still separates at a position both use. Think of numbered seats. If a product skips seat one, seat two must remain seat two so two assignments agree on which places to compare.

Eight variants of three-entry requests in policies 12–14 split probability mass from existing actions. Each keeps its distinguished factor. We count only the parent places actually used, then refit the weights. The comparison with v8 includes changes to the input menus and weights as well as this rule.

Read [the omission argument](OMISSION.md) together with [the inherited supply schedule](SCHEDULE.md). The [v5 note](https://github.com/champagnej/c7-matching-9a/tree/f2a8110ecf07a598e25d09265454c72125ea1671) describes the inherited row exchange, the 36-pool estimates, and the earlier work of Pulikkoonattu and Shivaram, [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and [Nazeeh Abdul-Hadi](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Certificate

Use **both** input files. The threshold in base.json is the intermediate result before scheduling. The final trial numerator is 3258852172652700000000000000000 over 10³⁰.

| File | Role | SHA-256 |
| --- | --- | --- |
| [base.json](base.json) | Geometry, row exchange, product lists and initial policies | `526e1abd3523d0363203f15d11db803f08b965504756a3dfa1c8636fba262b24` |
| [schedule.json](schedule.json) | Final numerator, fitted parameters, policies, joint events and omission variants | `ffdb8c0e0fc3cd92588cbb32f0682d4ae49130edb73a694e541b84270a7dd202` |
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

All three local checks passed. The audits reproduced the same 656 gain floors with minimum 3324323473740515832186276. The expansion counted 7,799,323,819 alternatives. The SHA-256 of the hexadecimal total is `c7d4f7820f15bd617c7284cfbf971d07a1fc79a9ab871e4d2098bfe3b5b11d9f`. These programs share input data, upstream routines and the row helper. They do not constitute an independent peer review or a formal proof of the schedule argument.

## Citation and disclosure

Jason Champagne (2026). *Conditional parent requests for the Shannon capacity of the seven-cycle*. Champagne2026-9a-v9. Cite the pinned evidence commit for the version used.

Jason Champagne directed the investigation and reviewed the claim and references. OpenAI ChatGPT and Codex assisted with design, implementation, computation, proof analysis, verification and drafting. Anthropic Claude contributed earlier research suggestions and reviewed the research notes. Google Gemini Neon suggested expanding the search over request policies and grouping candidates by their conflicts.
