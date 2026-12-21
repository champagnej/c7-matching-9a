"""Rebuild GAINS.md from the historical cutoffs with standard Python."""
from decimal import Decimal, getcontext
from pathlib import Path
import csv
import json

getcontext().prec = 60
root = Path(__file__).resolve().parent
with (root / "gains.csv").open(encoding="utf8", newline="") as f:
    rows = list(csv.DictReader(f))
base = previous = Decimal(rows[0]["rate"])
unit = Decimal("1e-9")
bars, detail, gains = [], [], []
for row in rows[1:]:
    name, rate, change = row["checkpoint"], Decimal(row["rate"]), row["change"]
    if name in {"T42", "T43", "T44", "T45", "T46"}:
        data = json.loads((root / ("trial" + name[1:]) / "schedule.json").read_bytes())
        if rate != Decimal(data["numerator"]) / 10**30:
            raise ValueError(name)
    gain = (rate - previous) / unit
    if gain <= 0:
        raise ValueError(name)
    gains.append(gain)
    blocks, part = divmod(round(gain * 8), 8)
    bar = "█" * blocks + " ▏▎▍▌▋▊▉"[part].strip()
    bars.append(f"| {name} | {gain:.5f} | `{bar or '·'}` | {change} |")
    detail.append(f"| {name} | {rate} | {gain.normalize():f} |")
    previous = rate
if sum(gains) * unit != previous - base:
    raise ValueError("The increments do not reconcile")
exchange = Decimal(json.loads((root / "exchange/schedule.json").read_bytes())["numerator"]) / 10**30
shared = Decimal(next(row["rate"] for row in rows if row["checkpoint"] == "T45"))
delta = (exchange - shared) / unit
short = Decimal(json.loads((root / "paired/schedule.json").read_bytes())["numerator"]) / 10**30
latest = Decimal(json.loads((root / "trial47/schedule.json").read_bytes())["numerator"]) / 10**30

final = Decimal(json.loads((root / "trial48/schedule.json").read_bytes())["numerator"]) / 10**30
page = f"""# Numerical comparison of the seven-cycle schedules

## Results relative to trial 45

All five comparisons use trial 45 ({shared}) as the reference. The increases overlap and cannot be added. Each full block in this figure denotes 2 × 10⁻⁹ in the rate.

| Construction | Reported threshold | Increase in units of 10⁻⁹ | Relative magnitude |
|---|---:|---:|:---|
| [Trial 46](RESULT.md) | {previous} | {gains[-1]:f} | `{"█"*round(gains[-1]/2)}` |
| [56 exchanges](EXCHANGE.md) | {exchange} | {delta:f} | `{"█"*round(delta/2)}` |
| [44 paired changes](PAPER.md) | {short} | {(short-shared)/unit:f} | `{"█"*round((short-shared)/unit/2)}` |
| [Trial 47](PAPER.md) | {latest} | {(latest-shared)/unit:f} | `{"█"*round((latest-shared)/unit/2)}` |
| [Trial 48](PAPER.md) | **{final}** | **{(final-shared)/unit:f}** | `{"█"*round((final-shared)/unit/2)}` |

Trial 48 expands the request menus and gains {(final-latest)/unit:f} in units of 10⁻⁹ over trial 47. Trial 47 applies the substitution rule to trial 46. Its increment over that parent is {(latest-previous)/unit:f} in units of 10⁻⁹. The difference relative to the 44-change result is {(latest-short)/unit:f} in the same units.

## Historical comparisons through trial 46

Each increment is measured from the preceding listed threshold, beginning at the Pulikkoonattu–Shivaram reference of {base}. Each full block in this table denotes 10⁻⁹. A dot indicates a positive increment below the plotting resolution.

| Step | Increase in units of 10⁻⁹ | Relative magnitude | Principal change |
|---|---:|:---|---|
""" + "\n".join(bars) + """

## Input thresholds

| Step | Reported threshold | Increase in units of 10⁻⁹ |
|---|---:|---:|
""" + "\n".join(detail) + """

The v entries are earlier proposals. The T entries are experimental checkpoints. The differences include refitting and the choice of a conservative cutoff. They do not isolate causal effects. Trial 38 used a different family of constructions and is excluded.

Run `python chart.py` to regenerate this table from [gains.csv](gains.csv) and the supplied schedules. The program checks the five historical cutoffs for trials 42–46 against their numerical inputs.
"""
(root / "GAINS.md").write_bytes(page.encode("utf8"))
