# A sixty-round partial code for the seven-cycle

Jason Champagne · 24 December 2026

We propose **Θ(C₇) > 3.2588576710968** as a provisional lower bound for the Shannon capacity of the seven-cycle. This is 0.0000008310968 above our [previous result](iterated/README.md) and 0.00000008570071 above 3.25885758539609, the provisional entry PS2026-9a-retuned-180 by Pulikkoonattu and Shivaram in the [public table](https://teorth.github.io/optimizationproblems/constants/9a.html). Three checkers and a Lean proof confirm the bound. Independent mathematical review remains open.

The construction extends the previous release to 60 rounds with new tree tables and 220 intermediate rows. Widths 2 and 3 use two private trees.

- [Proof and construction](sixty/README.md) and [format and argument](sixty/FORMAT.md)
- [Finite certificate](sixty/iter.json), [integer check](sixty/iter_check.py), [decimal check](sixty/iter_audit.py) and [review check](sixty/iter15_review_check.py)
- [Lean proof](sixty/lean/README.md)

Run from the repository root with Python 3.10 or later. The first two checkers need only the standard library.

```sh
python -I -B -S sixty/iter_check.py sixty/iter.json 32588576710968 10000000000000 60
python -I -B -S sixty/iter_audit.py sixty/iter.json 32588576710968 10000000000000 60
```

## Citation

Jason Champagne (2026). *A sixty-round partial code for the seven-cycle*. [Champagne2026-9a-sixty](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-sixty/sixty). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

The [fifteen-round partial code](iterated/README.md) precedes this release. [Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation, and AI did much of the work. Models from Anthropic, OpenAI and Google were used for the search, the code, the checks, the Lean proof and the writing. The main capacity lemma in the Lean proof is Felix Kamieth's.
