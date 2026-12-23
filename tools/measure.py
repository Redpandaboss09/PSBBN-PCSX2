"""Summarize the last N complete Music timing intervals from patched PCSX2."""
import argparse
import re
from collections import deque

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("log")
parser.add_argument("--seconds", type=int, default=60)
args = parser.parse_args()
if not 1 <= args.seconds <= 3600:
    parser.error("choose 1 to 3600 seconds")
pattern = re.compile(r"^\[\s*([\d.]+)\] Music timing divisor=(\d+) quiet=(\d+) longest=(\d+) jumps=\d+ underruns=(\d+)")
rows = deque(maxlen=args.seconds + 1)
with open(args.log, encoding="utf8", errors="replace") as log:
    for line in log:
        match = pattern.match(line)
        if match:
            time, *values = match.groups()
            rows.append((float(time), *map(int, values)))
if len(rows) != args.seconds + 1:
    parser.error(f"need {args.seconds + 1} samples, found {len(rows)}")
samples = list(rows)[1:]
periods = [b[0] - a[0] for a, b in zip(rows, samples)]
if min(periods) <= 0 or len({r[1] for r in rows}) != 1:
    parser.error("choose one continuous run with a fixed divisor")
print(f"{args.seconds}s at divisor {rows[0][1]}")
print(f"Average {100 * args.seconds / sum(periods):.2f}% | slowest {100 / max(periods):.2f}%")
print(f"Longest quiet run {max(r[3] for r in samples) / 48:.1f} ms")
print(f"Silent intervals {sum(r[2] == 48000 for r in samples)} | host underruns {sum(r[4] for r in samples)}")
