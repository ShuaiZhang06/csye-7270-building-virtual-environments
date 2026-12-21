"""Shared by the film's tools: paths, the revision shown, and the capture logs.

Every capture frame number in the film's tools is a frame of the 60-frame take, as the driver's log numbers them (one
"frame N ..." line per frame of capture/<take>-run.log). capture/<take>.mp4 holds every second frame of the take, at 30 fps:
its frame i is the take's frame 2i, so the film plays the take at its own speed. Every state, place and time quoted for a
frame is read from that run log. Written by Claude Code (Claude Opus 5.5), 2026-12-20.
"""
import os, re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
A10 = REEL.parents[1]                     # fall-2026/shuai-z/assignment-10
W, H, FPS, TAKE_FPS = 3840, 2160, 30, 60
REV, FULL_REV = "ea2b9a47", "ea2b9a472fc8415af07ef19235b596256b78c875"
GAME_REV = "5da58145"                     # game/, teach/ and scripts/ last changed here (git diff --stat 5da58145 ea2b9a47: empty)

FRAME = re.compile(r"^frame (\d+) (\S+) (\S+) rudy x ([\d.-]+) y ([\d.-]+) (\S+) hearts (\d) gear (\d) face (-?1) floor (\w+) "
                   r"paused (\w+) title (\w+) card (\w+) view (\w+) fade ([\d.]+)(.*)$")
SCORP = re.compile(r"\| (\w) (\w+) x ([\d.-]+) t (\d+) out (\d+)/(\d+) d ([\d.]+) face (-?1) probe (\w+) (\w+)")
VOSS = re.compile(r"\| voss (\w+) x ([\d.-]+) y ([\d.-]+) hp (\d+) phase (\d) t (\d+)")


KIND = os.environ.get("LOGKIND", "run")   # LOGKIND=dry reads the headless dry runs, for drafting before the window takes exist
STAND_IN_LEVELS = {"level_2", "giant_wood", "level_4", "level_5", "level_6"}


def log_path(take, kind=None):
    return REEL / f"capture/{take}-{kind or KIND}.log"


def frames(take, kind=None):
    """take frame -> dict, from capture/<take>-run.log."""
    out = {}
    for line in log_path(take, kind).read_text(errors="replace").splitlines():
        m = FRAME.match(line)
        if not m:
            continue
        f, level, main, rx, ry, mode, hearts, gear, face, floor, paused, title, card, view, fade, rest = m.groups()
        sc = {s[0]: {"state": s[1], "x": float(s[2]), "t": int(s[3]), "out": int(s[4]), "give_up": int(s[5]),
                     "d": float(s[6]), "face": int(s[7]), "probe_fresh": s[8] == "true", "probe_hit": s[9] == "true"}
              for s in SCORP.findall(rest)}
        v = VOSS.search(rest)
        out[int(f)] = {"level": level, "main": main, "x": float(rx), "y": float(ry), "mode": mode, "hearts": int(hearts),
                       "gear": int(gear), "face": int(face), "floor": floor == "true", "paused": paused == "true",
                       "title": title == "true", "card": card == "true", "view": view == "true", "fade": float(fade), "sc": sc,
                       "voss": {"state": v.group(1), "x": float(v.group(2)), "y": float(v.group(3)), "hp": int(v.group(4)),
                                "phase": int(v.group(5))} if v else None}
    assert out, take
    for f in range(max(out) + 1):            # a few frames at a level's reload have no line: carry the last one
        if f not in out:
            out[f] = dict(out[f - 1], missing=True)
    return out


def events(take, kind=None):
    """The driver's tick lines: (frame, field, before, after, rest)."""
    rx = re.compile(r"^tick (\d+) frame (\d+): (\S+) (.+?) -> (.+?)( at x .*)?$")
    out = []
    for line in log_path(take, kind).read_text(errors="replace").splitlines():
        m = rx.match(line)
        if m:
            out.append((int(m.group(2)), m.group(3), m.group(4), m.group(5), (m.group(6) or "").strip()))
    return out


def keys(take, kind=None):
    rx = re.compile(r"^key (\d+): (\S+) (down|up)$")
    return [(int(m.group(1)), m.group(2), m.group(3))
            for m in map(rx.match, log_path(take, kind).read_text(errors="replace").splitlines()) if m]


def steps(take, kind=None):
    rx = re.compile(r"^step (\d+): (.*)$")
    return [(int(m.group(1)), m.group(2)) for m in map(rx.match, log_path(take, kind).read_text(errors="replace").splitlines()) if m]


def cards(take, kind=None):
    rx = re.compile(r"^card (\d+): (\S+): (.*)$")
    return [(int(m.group(1)), m.group(2), m.group(3).split(" / "))
            for m in map(rx.match, log_path(take, kind).read_text(errors="replace").splitlines()) if m]
