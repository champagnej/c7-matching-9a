# Branch-specific helpers for the Shannon capacity of the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v2

**Provisional lower bound** Θ(C₇) > 3.25885212753964121, conditional on the matching argument. The trial rate is 3258852127539641218245106597888 / 10³⁰. This exceeds the displayed reference by 1.84765058245106597888E-10. Independent review is pending.

## What changed

Start with the [Pulikkoonattu and Shivaram plan](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a). It builds on [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and Nazeeh Abdul-Hadi. The reference trial rate is 3.25885212735487616. A helper used in several products has to satisfy comparisons from every use. Giving one branch its own copy lets it change words while the other branches keep their original choices.

We searched for compatible products, then used weighted integer optimization to select helper words under the separation constraints. We refitted the numerical parameters and checked the resulting certificate. The refinement has 340 nodes and 55 additional sets, up from 330 and 45. Only refinement, x, u and numerator change. The [first version](https://github.com/champagnej/c7-matching-9a/tree/4fd696d4247d1c55b914493e1b0b066edbaadc99) used two helper substitutions. Apply this revision directly to the reference plan.

## Replay

Run `python apply.py original/plan.json candidate.json` with the cited Pulikkoonattu and Shivaram input and a fresh output path. The expected candidate SHA-256 is `687c1e51f1b45d977611f161ba1187088ae4af88ed8d78a6f86efd00c52b078b`. The patch supplies all four changed fields. Replay verifies the result without repeating the heuristic search.

Use [Abdul-Hadi's pinned checker suite](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7) from its problem directory. Set CANDIDATE and PROOF in the shell to absolute paths for the new candidate and the new proof file. Keep assertions on.

```sh
cc -O3 -std=c11 audit/allpairs.c -o allpairs
cc -O3 -std=c11 audit/bilateral.c -o bilateral
python3 matching/bilateral.py --plan "$CANDIDATE" --save "$PROOF"
python3 audit/bilateral.py ./allpairs ./bilateral "$CANDIDATE" "$PROOF"
python3 audit/spread.py --plan "$CANDIDATE" --claim "$PROOF"
```

All three checks passed locally. They test the finite certificate under the upstream argument. This revision has no separate Lean proof or peer review.

## Assistance

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, implementation, computation, checks and drafting. Anthropic Claude provided research suggestions.
