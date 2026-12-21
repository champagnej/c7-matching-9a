# Coordinated changes of separating coordinates in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v12

We propose the provisional lower bound **Θ(C₇) > 3.2588523407287**. The construction changes two rows in each of 44 product lists. In each instance a comparison with a third row moves from one column to another. The construction retains the underlying matching schedule of trial 45 and refits its numerical parameters.

The three local arithmetic checks agree. Independent review of the matching argument and replication on a separate installation remain outstanding.

## Evidence and reproducibility

- [Reusable search procedure](v12/REUSE.md) with a Python implementation and a machine-readable inventory of 177 feasible edits
- [Research note](v12/PAPER.md) with a worked example, the separation criterion and the scope of the claim
- [Table of all 44 changes](v12/paired/exchanges.tsv) and [changes to the verification programs](v12/paired/loader.diff)
- [Numerical comparisons](v12/GAINS.md) and [experimental record](v12/EXPERIMENTS.md)
- [Replication instructions](v12/README.md) and [file checksums](v12/SHA256SUMS.txt)

The following commands require Python 3.10 or later and its standard library. They reconstruct the inputs and check the product lists. The separate [arithmetic replay](v12/README.md#reproduce-the-arithmetic) is necessary to test the numerical threshold.

```sh
cd v12
python -B check_exchange.py paired
python -B test_pairs.py
python -B search_pairs.py > candidates.json
```

## Citation

Jason Champagne (2026). *Coordinated changes of separating coordinates in a matching construction for the seven-cycle*. Champagne2026-9a-v12. [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Version history and attribution

The [v11 proposal](https://github.com/champagnej/c7-matching-9a/tree/18107a24bf907902ac909f871689b61c428a96a2) gave 3.2588521874537. The increase at the reported cutoffs is 0.0000001532750. All v12 inputs and scripts are under [v12/](v12/). The verification files at the repository root belong to v11.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. See the [research note](v12/PAPER.md) for references. Please cite the version and commit used.

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification and drafting. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
