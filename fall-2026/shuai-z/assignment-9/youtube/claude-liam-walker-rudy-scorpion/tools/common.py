"""Shared by the film's tools: paths, the capture logs, and where the game's camera put things on screen.

Every frame number in the film is a frame of capture/<take>.mp4, and every state, distance and position quoted for it is
read from capture/<take>-run.log, the driver's log of the same window run (one "frame N ..." line per frame).
"""
import re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
A9 = REEL.parents[1]                      # fall-2026/shuai-z/assignment-9
W, H, FPS = 3840, 2160, 30
REV, FULL_REV = "98906be", "98906be9e65d94802219988fc7e99d38f490073b"
GAME_REV = "5754d32"                      # game/ source last changed (step 6); cb462ddb added only the cost test and its arena

FRAME = re.compile(r"^frame (\d+) (\S+) (\S+) rudy x ([\d.-]+) y ([\d.-]+) (\S+) hearts (\d) gear (\d) face (-?1) floor (\w+) "
                   r"paused (\w+) view (\w+)(.*)$")
SCORP = re.compile(r"(\w) (\w+) x ([\d.-]+) t (\d+) out (\d+)/(\d+) d ([\d.inf]+) face (-?1) probe (\w+) (\w+)")


def frames(take):
    """frame -> dict, from capture/<take>-run.log (the game take; the teaching takes have their own format)."""
    out = {}
    for line in (REEL / f"capture/{take}-run.log").read_text(errors="replace").splitlines():
        m = FRAME.match(line)
        if not m:
            continue
        f, level, main, rx, ry, mode, hearts, gear, face, floor, paused, view, rest = m.groups()
        sc = {s[0]: {"state": s[1], "x": float(s[2]), "t": int(s[3]), "out": int(s[4]), "give_up": int(s[5]),
                     "d": float(s[6]), "face": int(s[7]), "probe_fresh": s[8] == "true", "probe_hit": s[9] == "true"}
              for s in SCORP.findall(rest)}
        out[int(f)] = {"level": level, "main": main, "x": float(rx), "y": float(ry), "mode": mode, "hearts": int(hearts),
                       "gear": int(gear), "face": int(face), "paused": paused == "true", "view": view == "true", "sc": sc}
    assert out, take
    return out


def events(take):
    """The driver's tick lines: (frame, field, before, after, rest)."""
    rx = re.compile(r"^tick (\d+) frame (\d+): (\S+) (\S+) -> (\S+)(.*)$")
    return [(int(m.group(2)), m.group(3), m.group(4), m.group(5), m.group(6).strip())
            for m in map(rx.match, (REEL / f"capture/{take}-run.log").read_text(errors="replace").splitlines()) if m]


def keys(take):
    rx = re.compile(r"^key (\d+): (\S+) (down|up)$")
    return [(int(m.group(1)), m.group(2), m.group(3))
            for m in map(rx.match, (REEL / f"capture/{take}-run.log").read_text(errors="replace").splitlines()) if m]


def camera_left(take, limit_right=5100):
    """World x of the screen's left edge in each Dunes frame, as Main's Camera2D puts it (app/main.tscn: position smoothing
    at speed 6, process callback idle, so a weight of 6 x 1/30 per frame under --fixed-fps 30; main.gd sets its target x to
    Rudy's on every physics tick and snaps it on a level load and a reset; limit_left 0, limit_right the level's right
    bound). Only used to choose where an enlarged replay crops; every crop is checked by eye in _qc/crops.png."""
    fr = frames(take)
    snaps = {f for f, field, a, b, _ in events(take) if (field == "level" and b == "Dunes") or (field == "mode" and b == "RESPAWNING")
             or (field == "main" and a == "COMPLETE" and b == "PLAYING")}
    left, cam = {}, None
    for f in sorted(fr):
        if fr[f]["level"] != "Dunes":
            cam = None
            continue
        target = fr[f]["x"]
        cam = target if cam is None or f in snaps else cam + (target - cam) * 0.2
        left[f] = min(max(cam - 960.0, 0.0), limit_right - 1920.0)
    return left
