# Splitting the matching pools for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v3

Proposed threshold for the Shannon capacity of the seven-cycle: **3.25885212912277639**. The trial numerator is 3258852129122776395605914681344 over 10³⁰. The gain over the displayed [Pulikkoonattu and Shivaram result](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a) is about 1.768 × 10⁻⁹. This is a provisional computational claim under the matching argument. It has not been peer reviewed.

## Idea

A pool joins places offered by a parent to entries requested by a child. Two groups can use the same width yet have different proportions of the two roles P and Q. We split each of the existing pools into two of the same width. On each side we ordered the groups by estimated P share and selected a cut using the fitted weights. We kept the two-entry requests deterministic. Refitting the numerical parameters produced the input to the exact computations. The heuristic selects the data only.

The starting refinement builds on [our earlier branch-specific helpers](https://github.com/champagnej/c7-matching-9a/tree/455afa338a219aca4ebc90817319ec9cb48a9dbc), the conditional product splits of Pulikkoonattu and Shivaram, [Kamieth’s refinement](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af), and [Abdul-Hadi’s matching construction](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7/matching).

## Changes to the argument

Use the definitions and proofs in the cited matching directory with q = 36. Pool k and its duplicate 100 + k, for 1 ≤ k ≤ 18, have the same physical width 1 + ((k − 1) mod 9). The identifiers are distinct in the schedule, price vectors, signature counts and balance equations. Private labels still start at 19. The qualified pool identifiers are never private codes. Singleton code selection is unchanged.

The order of supply marks and the two distinguished positions of each coupled request stay fixed. The separation proof uses agreement of the instruction at a common address, hence agreement of the pool, followed by agreement of the reserved positions. Duplicating pools preserves that implication. Every block has at most two supply marks. The reservation argument still uses at most 6 × 192 × 3 < 4096 entries per pool per copy. There are 107 ordinary policies and 43 paired policies.

The counting argument in count.tex now has at most 1 + 72 + 72² = 5257 signatures. The first-batch factor uses 37 choices including absence. The spare-place coefficient is 36 × 8192 = 294912. For the end-effects estimate take L = R = 10⁴⁰, h = 10²⁴, N = 10⁵⁰⁰ Z and copy length 2100. Then 1 + 1/L + 294912/R < 2, preserving the induction for interior sizes. With log 37 < 4, log 10 < 3 and log 4 < 7/5, the revised cost is at most

    4/L + 2100 (2/L + 294912/R) (7/5) + (294912/R)(1 + 41 × 3)
    = 903616252 / 10^40 < 10^(-31).

The parameter count is at most 5 × 6329² × (512 × 16)⁴ + 5257 + 1 < 10³⁰. The final expansion checks the remaining finite inequalities with the actual totals. This does not extend any Lean proof to the new input.

## Local checks

All three adapted programs passed on 21 December 2026. The two audits reproduced the same total and 486 gain floors. All 72 balance equations held. The smallest scaled gain was 1931545223836635609870114, above the required 10²³. The SHA-256 of the hexadecimal total is `1dd35ad3c254d2669ffad6b78698c0943be45e5db853d54e5fdf8fbbebc5908b`. These are local computations using related programs. Independent review is pending.

## Replay

Use a fresh checkout of the pinned upstream revision. Set E to the absolute directory containing this note. Use a new output path for totals. Keep Python assertions enabled.

```sh
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -std=c11 audit/allpairs.c -o allpairs
cc -O3 -std=c11 audit/bilateral.c -o bilateral
python3 matching/bilateral.py --plan "$E/plan.json" --save totals.json
python3 audit/bilateral.py ./allpairs ./bilateral "$E/plan.json" totals.json
python3 audit/spread.py --plan "$E/plan.json" --claim totals.json
```

Plan SHA-256: `e3178eab3c3392c95f5fae27bc308966b6df7ebe47b5d21510d201399e3a139a`.

The patch changes three Python programs to handle 72 types and the revised finite estimate. Review the patch along with the data. The original 18-pool checkers cannot read this plan.

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with the search, implementation, proof analysis, checks and drafting. Anthropic Claude provided earlier research suggestions.
