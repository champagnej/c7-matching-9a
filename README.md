# A partial code for the seven-cycle from fourteen separated products

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.25885679** as a provisional lower bound for the Shannon capacity of the seven-cycle. This is 0.00000359217083 above [Pulikkoonattu and Shivaram's joint optimization](https://github.com/geekymode/shannon_capacity_graph_c7/tree/3d28e9f8cf86f83ddf8ed526bd2835dfa4b23f39/experiments/dual-joint) and 0.00000372971999 above our [previous release](right-branches/README.md). Independent mathematical review remains open.

Fourteen products already separate from one another on three sets of coordinates. Removing a common five-letter word leaves those distinctions intact and gives more room for a code on the remaining positions. At the claimed cutoff the resulting weight exceeds one, which implies the strict lower bound.

- [Proof, construction and all fourteen weights](terminal/README.md)
- [Finite certificate](terminal/inside.json) and [replay commands](terminal/README.md#computation)
- [Integer check](terminal/inside_check.py) and [decimal check](terminal/inside_audit.py)

From this repository run both commands with Python 3.10 or later. Neither needs third-party packages.

```sh
python -I -B -S terminal/inside_check.py terminal/inside.json 325885679 100000000 15
python -I -B -S terminal/inside_audit.py terminal/inside.json 325885679 100000000 15
```

## Citation

Jason Champagne (2026). *A partial code for the seven-cycle from fourteen separated products*. [Champagne2026-9a-terminal](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-terminal/terminal). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
