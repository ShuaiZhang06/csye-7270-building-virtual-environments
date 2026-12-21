"""Shared by Film 2's tools: paths, the revision shown, and the capture logs.

Every frame number in the capture plan is a physics tick of the take, as the driver's log counts it
(capture/<take>-run.log: one "frame N ..." line per tick at --fixed-fps 60). The encoded take keeps every
second tick at 30 fps, so log frame N is frame N // 2 of capture/<take>.mp4.

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20, from Film 1 of
Assignment 9 (../../assignment-9/youtube/claude-liam-walker-rudy-scorpion/tools/common.py).
"""
import re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
A10 = REEL.parents[1]                     # fall-2026/shuai-z/assignment-10
SHUAI = A10.parent                        # fall-2026/shuai-z
W, H, FPS = 3840, 2160, 30
LOG_FPS = 60                              # the takes run at --fixed-fps 60: one log frame per physics tick
REV, FULL_REV = "ea2b9a4", "ea2b9a472fc8415af07ef19235b596256b78c875"
GAME_REV = "5da58145"                     # game/, teach/ and scripts/ last changed (git diff 5da58145 HEAD is empty)
GDD = A10 / "GDD.md"
GDD_SHA = "9d658dcc5f179597277cccde9d85a87f02ce7cc48018664be5cda4ea53731469"

FRAME = re.compile(r"^frame (\d+) (\S+) (\S+) rudy x ([\d.-]+) y ([\d.-]+) (\S+) hearts (\d) gear (\d) face (-?1) "
                   r"floor (\w+) paused (\w+) view (\w+) ui (\w+)(.*)$")
SCORP = re.compile(r"(\w) (\w+) x ([\d.-]+) t (\d+) out (\d+)/(\d+) d ([\d.inf]+) face (-?1) probe (\w+) (\w+)")


def log_lines(take):
    """The window run's log. FILM2_DRY=1 reads the headless dry run instead, only while a window take is still to come:
    compare.py makes every frame, tick and key line of a valid take equal to its dry run's."""
    import os
    kind = "dry" if os.environ.get("FILM2_DRY") == "1" else "run"
    return (REEL / f"capture/{take}-{kind}.log").read_text(errors="replace").splitlines()


def frames(take):
    """log frame -> dict, from capture/<take>-run.log."""
    out = {}
    for line in log_lines(take):
        m = FRAME.match(line)
        if not m:
            continue
        f, level, main, rx, ry, mode, hearts, gear, face, floor, paused, view, ui, rest = m.groups()
        sc = {s[0]: {"state": s[1], "x": float(s[2]), "t": int(s[3]), "out": int(s[4]), "give_up": int(s[5]),
                     "d": float(s[6]), "face": int(s[7])} for s in SCORP.findall(rest)}
        out[int(f)] = {"level": level, "main": main, "x": float(rx), "y": float(ry), "mode": mode,
                       "hearts": int(hearts), "gear": int(gear), "face": int(face), "floor": floor == "true",
                       "paused": paused == "true", "view": view == "true", "ui": ui, "sc": sc}
    assert out, take
    return out


def events(take):
    """The driver's tick lines: (frame, field, before, after, rest)."""
    rx = re.compile(r"^tick (\d+) frame (\d+): (\S+) (\S+) -> (\S+)(.*)$")
    return [(int(m.group(2)), m.group(3), m.group(4), m.group(5), m.group(6).strip())
            for m in map(rx.match, log_lines(take)) if m]


def keys(take):
    rx = re.compile(r"^key (\d+): (\S+) (down|up)$")
    return [(int(m.group(1)), m.group(2), m.group(3)) for m in map(rx.match, log_lines(take)) if m]


def gdd_line(n):
    """Line n (1-based) of GDD.md, exactly as committed."""
    return GDD.read_text().splitlines()[n - 1]
