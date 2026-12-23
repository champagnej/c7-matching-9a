# Eighteen separated products in a partial code for the seven-cycle

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.25885680** as a provisional lower bound for the Shannon capacity of the seven-cycle. This is 0.00000001 above our [previous result](terminal/README.md) and 0.00000360217083 above [Pulikkoonattu and Shivaram’s joint optimization](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3d28e9f8cf86f83ddf8ed526bd2835dfa4b23f39/experiments/dual-joint). Independent mathematical review remains open.

After 13 rounds, 18 products form a partial code. The construction checks every pair for a distinguishing coordinate. Ten pairs use the separation between labels K and L. The resulting weight exceeds one even when the 18 contributions are rounded down individually.

- [Proof, example and all eighteen weights](closure/README.md)
- [Finite certificate](closure/closure.json) and [replay commands](closure/README.md#computation)
- [Integer check](closure/closure_check.py) and [decimal check](closure/inside_audit.py)

From this repository run both commands with Python 3.10 or later. Neither needs third-party packages.

```sh
python -I -B -S closure/closure_check.py closure/closure.json 325885680 100000000 13
python -I -B -S closure/inside_audit.py closure/closure.json 325885680 100000000 13
```

## Citation

Jason Champagne (2026). *Eighteen separated products in a partial code for the seven-cycle*. [Champagne2026-9a-closure](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-closure/closure). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
