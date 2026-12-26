"""Summarize one CSV of positive frame intervals in milliseconds per run."""
import argparse
import csv
import math
from pathlib import Path
from statistics import median


def read_frames(path):
    values = []
    with path.open(encoding="utf-8-sig", newline="") as f:
        rows = csv.DictReader(f)
        if not rows.fieldnames or rows.fieldnames.count("frame_ms") != 1:
            raise ValueError("Expected exactly one frame_ms column")
        for row in rows:
            try:
                t = float(row["frame_ms"])
            except (TypeError, ValueError):
                raise ValueError(f"{path} line {rows.line_num} has an invalid interval") from None
            if not math.isfinite(t) or t <= 0:
                raise ValueError(f"{path} line {rows.line_num} must be finite and positive")
            values.append(t)
    if not values:
        raise ValueError(f"{path} contains no frames")
    return sorted(values)


def summary(values, budget):
    return (len(values), median(values), values[math.ceil(.95 * len(values)) - 1],
            max(values), sum(t > budget for t in values))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("files", type=Path, nargs="+")
    p.add_argument("--budget-ms", type=float, required=True)
    args = p.parse_args()
    if not math.isfinite(args.budget_ms) or args.budget_ms <= 0:
        p.error("Set a positive finite budget")
    for path in args.files:
        try:
            n, med, p95, worst, over = summary(read_frames(path), args.budget_ms)
        except (ValueError, OSError, csv.Error) as err:
            p.error(str(err))
        print(f"{path.name} | n={n} | median={med:.2f} ms | p95={p95:.2f} ms | "
              f"max={worst:.2f} ms | over={over}/{n} ({over/n:.1%})")
        if n < 100:
            print("Short sample. Interpret tail estimates with caution.")


if __name__ == "__main__":
    main()
