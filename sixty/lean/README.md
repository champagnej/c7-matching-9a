# Lean formalization

This folder holds a Lean 4 proof that the certificate in [../iter.json](../iter.json) gives Θ(C₇) > 32588576710968/10^13. The final theorem is `C7.q1_bound` in `C7/Q1Bound.lean`, and none of the files use `sorry`.

The main capacity lemma turns a partial code of weight above one into a lower bound on Θ(C₇). It comes from Felix Kamieth's [shannon-c7-9a-lean](https://github.com/brainsandmolecules/shannon-c7-9a-lean), released under the MIT license.

The proof uses Lean 4.37.1 and Mathlib v4.37.1. Build it from this folder with

    lake build C7.Q1Bound

The theorem uses the standard axioms `propext`, `Classical.choice` and `Quot.sound`. It also uses two `native_decide` axioms, one for the certificate check and one for the weight.

## What Lean does not prove

1. The two `native_decide` steps trust the Lean compiler.
2. A script, `tools/to_lean.py`, converts iter.json into the Lean data file. The data file records the SHA-256 digest of iter.json, but the conversion itself is not proved.
3. The definition of Θ(C₇) in `C9a/Defs.lean` was read and not proved. A definition has to be checked by a person.
