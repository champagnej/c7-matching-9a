# A fifteen-round partial code for the seven-cycle

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.25885684** as a provisional lower bound for the Shannon capacity of the seven-cycle. This is 0.00000004 above our [previous result](closure/README.md) and 0.00000364217083 above [Pulikkoonattu and Shivaram’s joint optimization](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3d28e9f8cf86f83ddf8ed526bd2835dfa4b23f39/experiments/dual-joint). Independent mathematical review remains open.

The construction changes 48 intermediate rows and three final products. With the same 15 rounds and tree choices, only the combined change gives a computed lower weight above one. The note explains how this strict inequality yields the capacity bound.

- [Proof and construction](iterated/README.md)
- [Four comparisons](iterated/README.md#paired-comparisons) and [all eighteen weights](iterated/README.md#contributions-to-the-final-weight)
- [Finite certificate](iterated/iter.json), [integer check](iterated/iter_check.py) and [decimal check](iterated/iter_audit.py)

Run from the repository root with Python 3.10 or later. The standard library suffices. The third command reproduces the two tables.

```sh
python -I -B -S iterated/iter_check.py iterated/iter.json 325885684 100000000 15
python -I -B -S iterated/iter_audit.py iterated/iter.json 325885684 100000000 15
python -I -B -S iterated/iter_terms.py
```

## Citation

Jason Champagne (2026). *A fifteen-round partial code for the seven-cycle*. [Champagne2026-9a-iterated](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-iterated/iterated). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
