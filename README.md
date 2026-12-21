# Four-column substitutions in a matching construction for the seven-cycle

Jason Champagne · 21 December 2026 · Champagne2026-9a-v13

We propose the provisional lower bound **Θ(C₇) > 3.25885251558428** for the Shannon capacity of the seven-cycle. The increase over [v12](https://github.com/champagnej/c7-matching-9a/tree/3294989a048446cc5d8d88818cbfc57894089483) is 0.00000014241428. Three local arithmetic checks agree. Independent mathematical review remains outstanding.

## Main result

A four-column product list can retain separation after the distinguishing comparison moves to another column. Applying this change to 14 lists accounts for 79.8% of the observed increase from trials 48 to 53. Two of the lists also determine internal block weights. At a fixed reference rate, the changes to those two lists increase the weights of 6,055 of 6,329 right-side rows. This comparison concerns the intermediate weights. The final bound requires the full matching calculation.

- [Research note, worked example and numerical comparisons](v13/README.md)
- [All 14 quartet substitutions](v13/quartets.tsv) and [37 paired request changes](v13/paired_requests.tsv)
- [Trial 53 inputs and verification programs](v13/trial53/) and [file checksums](v13/SHA256SUMS.txt)
- [Arithmetic replay and expected digest](v13/REPLAY.md)

## Replication

Run the following from the repository root with Python 3.10 or later and assertions enabled.

```sh
cd v13
python -B check.py
```

This checks the saved results and reconstructs the geometry for trials 50 and 53. The arithmetic replay requires a pinned upstream checkout and the additional dependencies in the [replication guide](v13/REPLAY.md).

## Citation

Jason Champagne (2026). *Four-column substitutions in a matching construction for the seven-cycle*. Champagne2026-9a-v13. [BibTeX](CITATION.bib) · [Citation File Format](CITATION.cff)

## Earlier work and attribution

The [v12 research note](v12/PAPER.md), [enumeration tool](v12/REUSE.md) and [candidate data](v12/trial47/feasible.json) remain available. The verification files at the repository root belong to v11. Use the files in [v13](v13/) together for the current result.

This work builds on the matching construction of Nazeeh Abdul-Hadi and refinements by Felix Kamieth, Rethna Pulikkoonattu and Pavan Shivaram. See the [research note](v13/README.md) for references. Please cite the version and commit used.

Jason Champagne directed the investigation. OpenAI ChatGPT and Codex assisted with search design, computation, implementation, verification and drafting. Anthropic Claude contributed earlier research suggestions and review. Google Gemini Neon suggested a search over request policies and reviewed an earlier comparison.
