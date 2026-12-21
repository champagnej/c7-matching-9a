# Two helper substitutions in the conditional product-split certificate

Jason Champagne · December 21, 2026

**Provisional result.** The three checks described below support a strict lower bound of 3.25885212741246519 for the Shannon capacity of the seven-cycle under the cited matching argument. Independent review is pending.

Start with the [Pulikkoonattu and Shivaram plan](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3231bcb2530fc88633128dc810dc2d97f84eda28/matching-split-9a). It builds on [Felix Kamieth](https://github.com/brainsandmolecules/shannon-c7-9a/tree/d067644b6138c1f1d15a3d10216b6b74e6eca7af) and Nazeeh Abdul-Hadi. The reference trial rate is 3.25885212735487616. Replace the list at a1 with a copy of a0 and the list at d2 with a copy of d1. These are existing lists. Relative to the reference this replaces 14733 by 2385 and 10219 by 12277 respectively. Keep all product instructions and policies fixed. Refit x and u and adjust the trial rate.

The d2 substitution by itself fails a product separation check. The a1 substitution by itself scores worse in a numerical refit (0.9999999947662843 at the original rate). The latter is a heuristic observation, not an impossibility proof. The combined certificate is the basis of the claim.

Run `python apply.py original/plan.json candidate.json` using the cited file as input. The candidate SHA256 is cb49552e6e24f84d45f91cc87b12c8f7457cfc17c02899b30535de6f17284f8c. Use [Abdul-Hadi's pinned checker suite](https://github.com/nazeeh111/open-mathematics/tree/0a939e165ae0679b2c36bb6efc2550636bdbe60f/problems/40-shannon-capacity-c7) from its problem directory. Set CANDIDATE and PROOF in the shell to absolute paths for the new candidate and the new proof file. Keep assertions on.

```sh
cc -O3 -std=c11 audit/allpairs.c -o allpairs
cc -O3 -std=c11 audit/bilateral.c -o bilateral
python3 matching/bilateral.py --plan "$CANDIDATE" --save "$PROOF"
python3 audit/bilateral.py ./allpairs ./bilateral "$CANDIDATE" "$PROOF"
python3 audit/spread.py --plan "$CANDIDATE" --claim "$PROOF"
```

The numerical rate proposal is 3258852127412465194267698003968 / 10^30. These finite checks rely on the upstream matching argument. The upstream Lean checks concern the original inputs only. No Lean claim for this patch.
All three checks passed locally on December 21 at 03:50 Central. The Windows build used binary stdin for allpairs. Total digest cd9553f0762351485e4d8817091f4f41b1f8808fef5d21521f9ba0e91c1de4d9. Minimum scaled gain 136950360863492459838003. The threshold exceeds the reference by 0.000000000057589034267698003968.

## Assistance

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, implementation, computation, checks and drafting. Anthropic Claude provided research suggestions.
