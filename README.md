# Nested product substitutions in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v14

We propose **Θ(C₇) > 3.25885254044938** as a provisional lower bound for the Shannon capacity of the seven-cycle. The increase over [v13](https://github.com/champagnej/c7-matching-9a/tree/18c89bf7a77b66143ce21c8f45eb2148ac502620) is 0.00000002486510. Three local arithmetic calculations agree. Independent mathematical review remains outstanding.

## What changed

We rebuilt two types of factors inside the existing product lists, reused improved factors in larger products, and changed which products the matching schedule requests. The first change preserves the earlier lists. The later steps adapt the requests and both shared lists to the new factors.

- [Research note with a worked example and six checkpoints](v14/README.md)
- [Search record, controls and limitations](v14/SEARCH.md)
- [Final inputs and verification programs](v14/trial60/) and [checksums](v14/SHA256SUMS.txt)
- [Arithmetic replay and expected digest](v14/REPLAY.md)

## Replication

From the repository root, use Python 3.10 or newer with assertions enabled.

```sh
cd v14
python -B check.py
```

This checks the saved reports and reconstructs the geometry. The [arithmetic replay](v14/REPLAY.md) uses a pinned upstream checkout and additional dependencies.

## Citation

Jason Champagne (2026). *Nested product substitutions in a matching construction for the seven-cycle*. Champagne2026-9a-v14. [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier work and attribution

See [v13](v13/README.md) for the four-column substitutions and [v12](v12/PAPER.md) for the earlier construction. The verification files at the repository root belong to v11. Use the files within each trial together.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. See the [research note](v14/README.md) for references.

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification, drafting and submission. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
