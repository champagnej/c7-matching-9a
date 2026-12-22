# Reproducing 3.25885306028001

The starting point is the exact [schedule](test/schedule.json) and [right-branch choices](test/arms.json). The discovery search and numerical fit are unnecessary for verification. Use Python 3.10 or later with assertions enabled.

## Quick check

Run `python -B right-branches/check.py` from the repository root. This compares SHA-256 values, the earlier schedules, the list and operation counts, the arithmetic increment, and the saved logs against the saved total. It does not recompute the matching problem.

## Full replay

The following POSIX commands prepare a fresh checkout of the upstream problem, build the two C11 scanners and run the checks. Apply the three patches in order. Preserve LF line endings, including on Windows. The first two patches prepare the parent arithmetic. The third applies the precision and degree changes in this release.

```sh
set -eu
E="$PWD"
python3 -m pip install numpy scipy gmpy2
W=$(mktemp -d)
git init -q "$W"
git -C "$W" remote add origin https://github.com/nazeeh111/open-mathematics.git
git -C "$W" sparse-checkout set problems/40-shannon-capacity-c7
git -C "$W" fetch --depth=1 --filter=blob:none origin 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git -C "$W" -c core.autocrlf=false checkout --detach FETCH_HEAD
P=problems/40-shannon-capacity-c7
git -C "$W" -c core.autocrlf=false apply --directory="$P" "$E/v14/pools.patch"
git -C "$W" -c core.autocrlf=false apply --directory="$P" "$E/recursive/arithmetic.patch"
git -C "$W" -c core.autocrlf=false apply --directory="$P" "$E/right-branches/precision.patch"
cd "$W/$P"
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
python3 -B "$E/right-branches/check.py" --replay "$W/$P"
```

The driver creates an isolated directory, copies the patched matching sources and frozen inputs, checks the geometry and contacts, and runs the three evaluations in order. It compares the entire resulting totals and row manifest with [the saved evidence](evidence/). The local Windows runs used CPython 3.10.8, gmpy2 2.3.2 and existing `allpairs.exe` and `bilateral.exe` binaries. Use the matching filenames on Windows.

| Check | Expected result |
|---|---|
| Threshold numerator over 10³⁰ | `3258853060280010000000000000000` |
| SHA-256 of schedule.json | `64ce231aadaade818fce27e064ce981b55bed5ce95dcde0ee0faef031b9a8316` |
| SHA-256 of arms.json | `f1ba560c076baf3479267d5d0093469fc8becb9ff80c36934ac732288044725b` |
| SHA-256 of the ASCII hexadecimal total including 0x | `f0e480249fafa2054aa22fa9bb71df4797a6e9f6b12b861def2b07def9296bf0` |
| Minimum of 1,045 gain floors | `228667083951718916805548` |
| Balance equations and direct inequalities | 72 and 21 |
| Comparisons of terms on right branches | 46,198 |
| Copy extent | 24,020 letters |

The [integer path](test/arm_apply.py) expands products of three factors. The [packed path](test/packed.inc) updates the original counts using differences on the prefix. The [per-word path](test/extended.inc) builds the four possibilities for the two decisions on N. It reads the packed path's class manifest. The calculations share the underlying matching framework and balance basis. Their agreement checks the arithmetic under those assumptions. Independent mathematical review remains open.

## Reading the records

Each entry in [arms.json](test/arms.json) has the form `[level, key, [column, width, operations]]`. Level and key identify a list in [recipe.json](test/recipe.json). Column gives the changed private position and width gives the prefix length in groups. Each operation is a triple of row index, root summand index and obligation letter A or D. Indices start at zero. The summands follow the order in [nested.py](test/nested.py), including TN, QD, AA, DA for T. See the [local rule](README.md#local-rule-and-example).

## Precision and correction

The new products reach degree 412, above the previous cap of 370. The [precision patch](precision.patch) and certificate programs use a cap of 600. A packed coefficient occupies 8,704 bits. For a separated family of partial words, the sets of full completions are disjoint. At degree at most 600, at most 7³⁰⁰⁰ words of a given degree fit, and 7³⁰⁰⁰ is less than 2⁸⁷⁰⁴.

An earlier integer computation at 1,060 decimal places gave an incorrect total. Direct rational evaluation detected a disagreement on a degree-412 polynomial. Its digest beginning `9b60fc0f` is superseded. The inputs and cutoff did not change. The corrected integer computation uses 2,000 decimal places for the power table. The per-word calculation compares the resulting 45-place floors with direct rational floors. Rational evaluations cancel common factors before exponentiation. Only the digest above belongs to the released certificate.

The minimum gain floor must exceed 10²³. At the new copy extent the conversion cost bound is 9.953937084 × 10⁻³¹, below 10⁻³⁰. The [integer](evidence/verify.log), [packed](evidence/audit_modes.log) and [per-word](evidence/expand_modes.log) logs record the checks. The [solver log](evidence/solve.log) contains a floating-point estimate. The claim uses the exact integer threshold in the schedule.
