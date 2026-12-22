# Reproducing 3.25885300548532

Use a checkout of this repository at the cited revision. Keep Python assertions enabled. No numerical fit is needed.

## Quick check

Run `python -B conditional/check.py` from the repository root with Python 3.10 or later. This checks the file hashes, reconstructs the 103 substitutions from the parent, verifies the cutoff and the exact increment, and compares the saved total and minimum with the three logs. This mode reads existing arithmetic results.

## Full replay

The following commands use a POSIX shell, a C11 compiler and a Python environment with NumPy, SciPy and gmpy2. They use the same pinned upstream code and patches as the [parent replay](../recursive/REPLAY.md). If the matching source and scanners have already been prepared, only the last command is needed with the paths adjusted.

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
python3 -B "$E/conditional/check.py" --replay "$W/$P"
```

On Windows the two compiled scanners are named `allpairs.exe` and `bilateral.exe`. The local checks used Python 3.10.8 and gmpy2 2.3.2 with those existing scanners. The wrapper copies the inputs to a temporary directory. It checks the geometry and public contacts, then runs the integer evaluation, packed evaluation and per-word expansion in that order. It compares the complete regenerated totals and row manifest with the saved files.

| Quantity | Expected value |
|---|---|
| Threshold numerator over 10³⁰ | `3258853005485320000000000000000` |
| SHA-256 of the schedule | `47732748f8f5b6613f5f4e8875dfff51154aee7415dbe233519588e8d95f6cf7` |
| SHA-256 of the ASCII hexadecimal total, including 0x | `daa00759a476fc2faaa9ec026ea66874bb08717ab19f100a3570a28c4f18dfe5` |
| Minimum of 1,045 gain floors | `255560844628865149324792` |
| Balance equalities | 72 |
| Direct inequalities | 21 |

The [solver log](evidence/solve.log) records a floating-point estimate. The integer test requires a uniform gain floor greater than 10²³. The published threshold is deliberately conservative. The [integer log](evidence/verify.log), [packed log](evidence/audit_modes.log) and [per-word log](evidence/expand_modes.log) apply to the numerator above.

The [note](README.md) states the assumptions that remain open to independent mathematical review.
