# Reproducing the cutoff

The research result concerns the frozen [certificate](certificate/). Verification starts from the integer inputs. Repeating the floating-point search is unnecessary and can change the fitted integers on a different machine.

## Quick check

From the repository root, run `python -B recursive/check.py` with Python 3.10 or later and assertions enabled. This checks file hashes, compares the request structure with trial 60, verifies the decimal increments and reads the saved logs. It does not calculate the matching total.

## Full replay

Use a fresh checkout, a C11 compiler and Git. The commands below assume a POSIX shell and a Python environment with NumPy, SciPy and gmpy2. Our local Windows verification used Python 3.10.8, NumPy 1.24.1, SciPy 1.15.3, gmpy2 2.3.2 and the existing C scanners. The commands build those scanners from the corresponding sources. Use a filesystem that preserves case, and keep assertions enabled.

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
cd "$W/$P"
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
python3 -B "$E/recursive/check.py" --replay "$W/$P"
```

The [first patch](../v14/pools.patch) implements the earlier pool changes. The [second patch](arithmetic.patch) increases the polynomial limits and precision, adapts the length bound and uses GMP integers. The driver copies the certificate to a new temporary directory, tests the structure, then runs three paths in order.

1. [Integer evaluation](certificate/verify.py) reconstructs the tables, solves for 72 balance multipliers and writes the exact totals.
2. [Packed evaluation](certificate/audit_modes.py) verifies the inherited geometry, forms the recursive lists using packed coefficients, checks the total and writes the row manifest.
3. [Mask expansion](certificate/expand_modes.py) uses that manifest to recompute block contributions and tests the finite conversion inequalities. The computation groups equivalent choices. It does not loop over every assignment in the final code.

Each path must complete successfully with the same total digest and minimum. A single run of a search script is insufficient. Run the checks in sequence because later checks read files from earlier ones.

## Expected values

| Field | Expected value |
|---|---|
| Threshold numerator over $10^{30}$ | `3258852987729600000000000000000` |
| SHA-256 of schedule.json | `d14697726e15e492cee8d78a570ec3ff7f2e968c92ac4ed5d7308883ee05108d` |
| SHA-256 of the ASCII hexadecimal total including the 0x prefix | `ec97b08ef9320102eabb52873e8621a2ad285d756a52d063df40a553b0351848` |
| Total bit length | 54,799 |
| Minimum over 1,045 gain floors | 4533155973612168428993134 |
| Required strict threshold | $10^{23}$ |
| Minimizing signature | `((110, 1), (110, 1))` |

The [saved logs](evidence/) give the complete output for each check. The three calculations use distinct representations of the same inputs and share the matching assumptions described in the [argument](PROOF.md).
