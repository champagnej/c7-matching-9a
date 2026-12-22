# Reusing frozen pairs on right branches in a matching construction for the seven-cycle

Jason Champagne · 22 December 2026

We propose **Θ(C₇) > 3.25885306028001** as a provisional lower bound for the Shannon capacity of the seven-cycle. This improves the [previous release](conditional/README.md) by **0.00000005479469**. The geometry checks passed and three arithmetic calculations agree on the same frozen certificate. Independent mathematical review remains open.

The construction reuses a pair of previously computed lists on the right branch of a product. Several enlargements can share the same compensating change. The certificate records 1,277 changes in 35 lists and reserves separate coordinates for calls that can occur together.

- [Research note, example and placement argument](right-branches/README.md)
- [Right-branch substitutions](right-branches/test/arms.json) and [the parent construction](conditional/README.md)
- [Frozen inputs and verification programs](right-branches/test/)
- [Full replay instructions](right-branches/REPLAY.md), [precision correction](right-branches/REPLAY.md#precision-and-correction) and [saved evidence](right-branches/evidence/)

For a quick check of the saved files, run `python -B right-branches/check.py` from the repository root. The full arithmetic replay uses the pinned matching code and three patches.

## Citation

Jason Champagne (2026). *Reusing frozen pairs on right branches in a matching construction for the seven-cycle*. [Champagne2026-9a-right](https://github.com/champagnej/c7-matching-9a/tree/Champagne2026-9a-right/right-branches). [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier results and credits

[Trial 60](v14/README.md) introduced the preceding nested substitutions. See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. Verification files at the repository root belong to v11. Each release has its own inputs.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. The [research note](recursive/README.md) links the sources. Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, writing and publication. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
