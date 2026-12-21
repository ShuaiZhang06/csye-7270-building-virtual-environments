"""Compare a windowed Movie Maker log with its headless dry run: every frame, tick and key line must match.
(Assignment 9's capture/compare.py, unchanged.)

    python3 compare.py <dry.log> <run.log>"""
import sys
def lines(path, prefixes):
    return [l.rstrip("\n") for l in open(path, errors="replace") if l.startswith(prefixes)]
dry, win = sys.argv[1], sys.argv[2]
bad = 0
for prefixes, name in ((("frame ",), "frame"), (("tick ",), "tick"), (("key ",), "key")):
    a, b = lines(dry, prefixes), lines(win, prefixes)
    diffs = [(i, x, y) for i, (x, y) in enumerate(zip(a, b)) if x != y]
    bad += len(diffs) + abs(len(a) - len(b))
    print(f"{name}: dry {len(a)}, window {len(b)}, differing {len(diffs)}")
    for i, x, y in diffs[:5]:
        print("  dry:", x[:200]); print("  win:", y[:200])
sys.exit(1 if bad else 0)
