# Conditional substitutions in recursive product lists for the seven-cycle

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.25885300548532** as a provisional lower bound for the Shannon capacity of the seven-cycle. This improves the [previous release](recursive/README.md) by **0.00000001775572**. Geometry and three arithmetic calculations agree on one frozen certificate. Independent mathematical review remains open.

The construction splits a shared factor into two parts. It makes a substitution where the split supplies the required separation and preserves the original choices elsewhere. There are 103 substitutions in 84 product lists.

- [Research note, example and placement argument](conditional/README.md)
- [All substitutions](conditional/edits.json) and [the parent construction](recursive/PROOF.md)
- [Frozen inputs and verification programs](conditional/test/)
- [Full replay instructions](conditional/REPLAY.md) and [saved evidence](conditional/evidence/)

For a quick check of the saved files, run `python -B conditional/check.py` from the repository root. The full arithmetic replay uses the pinned matching code and two patches.

## Citation

Jason Champagne (2026). *Conditional substitutions in recursive product lists for the seven-cycle*. [Champagne2026-9a-conditional](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-conditional/conditional). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
