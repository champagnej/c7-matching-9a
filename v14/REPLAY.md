# Reproducing trial 60

Use a fresh checkout of this repository and Python 3.10 or newer with assertions enabled. Run the following from the repository root.

```sh
cd v14
python3 -B check.py
```

This uses the standard library to check the file hashes, compare the schedules with [trial 53](../v13/trial53/), test the selected boxes, inspect the saved arithmetic reports and recompute geometry for trials 55 through 60. For the arithmetic itself, continue from the same directory in a disposable copy.

## Arithmetic

The local replay used the prepared Windows installation. These POSIX commands follow the [earlier setup](https://github.com/champagnej/c7-matching-9a/blob/3294989a048446cc5d8d88818cbfc57894089483/v12/README.md#reproduce-the-arithmetic). They require Git, a C11 compiler, NumPy, SciPy and gmpy2. Independent replication on another installation remains welcome.

```sh
set -eu
E="$PWD"
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
for t in trial60; do
  python3 -B "$E/$t/verify.py"
  python3 -B "$E/$t/audit_modes.py"
  python3 -B "$E/$t/expand_modes.py"
done
```

The first command in the loop writes totals. The audit writes the row manifest for the expansion. Keep each trial's inputs, programs and output files together. To check all cutoffs replace `trial60` in the loop with `trial55 trial56 trial57 trial58 trial59 trial60`.

| Check | Expected trial 60 result |
|---|---|
| [Geometry](trial60/geometry.log) | 59 variants, 257 custom lists, 55,951 pair comparisons |
| [Schedule](trial60/verify.log) | Numerator 3258852540449380000000000000000 over 10³⁰ |
| [Mode audit](trial60/audit_modes.log) | 1,045 gain floors, minimum 205823963529471935483526 |
| [Expansion](trial60/expand_modes.log) | 94,075,019,382 expanded choices, 72 equalities, finite endpoints, 21 direct inequalities |

The arithmetic programs must each report PASS with the same SHA-256 of the hexadecimal matching total.

`3d421d211c9a0dbeefdda4203b881710e8a92e9b9244d88113ebbd8ea6c7d836`

The schedule verifier and mode audit use the same helper separation routine. The word expansion rebuilds the weights from the cuts. The geometry check reconstructs products and tests separation down to the five-coordinate sets. These checks establish computational agreement under shared assumptions. Please include your environment, upstream revision and first discrepancy when reporting a failed replay.
