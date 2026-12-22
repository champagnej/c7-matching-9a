# Recursive product lists for a matching construction on the seven-cycle

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.2588529877296** as a provisional lower bound for the Shannon capacity of the seven-cycle. This improves the [previous release](v14/README.md) by **0.00000044728022**. Geometry and three arithmetic calculations agree on one frozen certificate. Independent mathematical review remains open.

The construction reuses a pair of lists inside a larger product. One class of words can be distinguished using the public coordinates alone. The other class may need additional private coordinates. The gain comes from improving how the construction uses both classes and allowing longer prefixes inside the product.

- [Research note, worked example and individual gains](recursive/README.md)
- [Separation and placement argument](recursive/PROOF.md)
- [Frozen inputs and verification programs](recursive/certificate/)
- [Full replay instructions](recursive/REPLAY.md) and [saved evidence](recursive/evidence/)

For a quick check of the saved files, run `python -B recursive/check.py` from the repository root. The full arithmetic replay uses the pinned matching code and two patches.

## Citation

Jason Champagne (2026). *Recursive product lists for a matching construction on the seven-cycle*. [Champagne2026-9a-recursive](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-recursive/recursive). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
