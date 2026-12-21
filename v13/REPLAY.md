# Trial 53 verification

Use a disposable copy of this directory. The local replay uses the prepared Windows installation from v12. These POSIX commands follow the [pinned v12 setup](https://github.com/champagnej/c7-matching-9a/blob/3294989a048446cc5d8d88818cbfc57894089483/v12/README.md#reproduce-the-arithmetic) and still require replication on a separate installation. Install Git, Python 3.10 or later, NumPy, SciPy, gmpy2 and a C11 compiler. Keep assertions enabled.

```sh
set -eu
E="$PWD"
python3 -B check.py
git clone https://github.com/nazeeh111/open-mathematics.git
cd open-mathematics
git checkout 0a939e165ae0679b2c36bb6efc2550636bdbe60f
git apply --directory=problems/40-shannon-capacity-c7 "$E/pools.patch"
cd problems/40-shannon-capacity-c7
cc -O3 -UNDEBUG -std=c11 audit/allpairs.c -o allpairs
cc -O3 -UNDEBUG -std=c11 audit/bilateral.c -o bilateral
for t in trial53; do
  python3 -B "$E/$t/verify.py"
  python3 -B "$E/$t/audit_modes.py"
  python3 -B "$E/$t/expand_modes.py"
done
```

The verifier writes totals. The audit writes the row manifest needed by the expansion. Use each trial's own files together. To repeat the earlier comparisons, replace trial53 in the loop with trial48, trial49b, trial50, trial51 or trial52.

| Check | Expected result |
|---|---|
| [Geometry](trial53/geometry.log) | 53 variants, 246 custom lists, 53,545 pair comparisons |
| [Schedule](trial53/verify.log) | Numerator 3258852515584280000000000000000 over 10³⁰ |
| [Mode audit](trial53/audit_modes.log) | 1,045 gain floors, minimum 250939425325603049910129 |
| [Expansion](trial53/expand_modes.log) | 83,165,517,325 choices, 72 equalities, finite endpoints, 21 direct inequalities |

All three arithmetic paths must print PASS and the same SHA-256 of the hexadecimal matching total.

`3604467674a85f95e3d47fff19c2a3068426d4dc440a6dbe777e23bd91d5b1f0`

The file manifest checks the integrity of the supplied files. Its hashes are distinct from the arithmetic digest. For a replication report, record the environment, upstream revision, digest, and the first discrepancy if a check fails.
