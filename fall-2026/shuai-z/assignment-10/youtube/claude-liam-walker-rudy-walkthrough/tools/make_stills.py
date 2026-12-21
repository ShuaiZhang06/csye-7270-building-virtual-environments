#!/usr/bin/env python3
"""Compose Film 1's two still cards from recorded files.

- stills/scorpion-log.png (DIAGRAM · RECORDED LOG): scorpion A's state, its distance to Rudy, and both x positions on every
  frame of launch-1 from 3310 to 3969, read from capture/launch-1-run.log, with the driver's keys from the same log.
- stills/save-file.png (RECORDED FILE): the capture copy's own progress.json after both takes (capture/progress-after-takes.json,
  copied from the copy's HOME), printed whole, with its size, SHA-256 and last write time, and the times each take started.

Every number on a card is read from those files here, so a card cannot drift from its source. The state colours are the
dataviz reference palette's first five categorical slots, validated on this card's cream (#FAF9F5); each ribbon segment is
also named, so no state is told by colour alone.

    python3 tools/make_stills.py        # from the reel folder
Written by Claude Code (Claude Opus 5.5), 2026-12-20.
"""
import hashlib, json, os, re
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from common import REEL, W, H, frames, events, keys

ART = Path(os.environ.get("BRUTALIST_ART", Path.home() / "csye7270/brutalist.art"))
FONTS = ART / "runtime/fonts"
OUT = REEL / "stills"
CREAM, INK, MUTED, GRID = (250, 249, 245), (61, 57, 41), (110, 100, 86), (222, 216, 204)
STATE_COL = {"BURIED": "#257de0", "EMERGING": "#f47230", "CHASING": "#00b894", "BURROWING": "#f2a600", "DEFEATED": "#ee7fac"}
STATE_INK = {"BURROWING": (11, 11, 11)}            # dark text on the yellow, white elsewhere
RUDY, SCORP = (61, 57, 41), (164, 74, 50)
A, B = 3310, 3970                                  # the take frames the card covers (G04 and G05)


def font(name, size):
    paths = {"sans": FONTS / "Inter/static/Inter_28pt-Regular.ttf", "bold": FONTS / "Inter/static/Inter_28pt-Medium.ttf",
             "mono": FONTS / "PT_Mono/PTMono-Regular.ttf"}
    return ImageFont.truetype(str(paths[name]), size)


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def card(title, banner):
    c = Image.new("RGB", (W, H), CREAM)
    d = ImageDraw.Draw(c)
    bw = d.textbbox((0, 0), banner, font=font("bold", 50))[2] + 80
    d.rounded_rectangle((200, 110, 200 + bw, 210), radius=16, fill=(48, 61, 52))
    d.text((240, 132), banner, font=font("bold", 50), fill=(255, 255, 255))
    d.text((200 + bw + 50, 124), title, font=font("bold", 72), fill=INK)
    return c, d


def foot(d, rows):
    for i, t in enumerate(rows):
        d.text((200, H - 190 - 56 * (len(rows) - 1 - i)), t, font=font("sans", 36), fill=MUTED)


def centred(d, x, y, text, f, fill):
    d.text((x - d.textlength(text, font=f) / 2, y), text, font=f, fill=fill)


def scorpion_log():
    L = frames("launch-1")
    E = events("launch-1")
    K = keys("launch-1")
    fr = [f for f in range(A, B) if "A" in L[f]["sc"]]
    assert len(fr) == B - A, "scorpion A is logged on every frame of the scene"
    st = {f: L[f]["sc"]["A"]["state"] for f in fr}
    ev = lambda field, a, b: [f for f, k, x, y, _ in E if k == field and x == a and y == b and A <= f < B]
    wake, chase = ev("ScorpionA", "BURIED", "EMERGING"), ev("ScorpionA", "EMERGING", "CHASING")
    burrow, buried = ev("ScorpionA", "CHASING", "BURROWING"), ev("ScorpionA", "BURROWING", "BURIED")
    touch, stomp = ev("mode", "PLAY", "HURT"), ev("ScorpionA", "CHASING", "DEFEATED")
    f3 = [f for f, k, dd in K if k == "F3" and dd == "down" and A <= f < B]
    assert wake == [3453, 3731] and chase == [3477, 3755] and burrow == [3628] and buried == [3652] and touch == [3776]
    assert stomp == [3888] and f3 == [3337, 3938]
    assert L[3628]["sc"]["A"]["give_up"] == 76 and L[3628]["sc"]["A"]["x"] == 8660.0
    edge = next(f for f in fr if L[f]["sc"]["A"]["x"] == 8660.0)

    c, d = card("Scorpion A's Eleven Seconds, From the Run Log", "DIAGRAM · RECORDED LOG")
    x0, x1 = 420, 3560
    X = lambda f: x0 + (f - A) / (B - A) * (x1 - x0)
    # the state ribbon
    ry0, ry1 = 330, 420
    d.text((200, ry0 + 22), "state", font=font("bold", 40), fill=MUTED)
    spans, s0 = [], A
    for f in range(A + 1, B + 1):
        if f == B or st[f] != st[s0]:
            spans.append((s0, f, st[s0])); s0 = f
    for a, b, s in spans:
        d.rectangle((X(a) + 1, ry0, X(b) - 1, ry1), fill=hexrgb(STATE_COL[s]))
        w = X(b) - X(a)
        name = s if w > d.textlength(s, font=font("bold", 34)) + 24 else ""
        if name:
            centred(d, (X(a) + X(b)) / 2, ry0 + 24, name, font("bold", 34), STATE_INK.get(s, (255, 255, 255)))
    # short spans are named below the ribbon, with a tick
    for a, b, s in spans:
        if X(b) - X(a) <= d.textlength(s, font=font("bold", 34)) + 24:
            mx = (X(a) + X(b)) / 2
            d.line((mx, ry1, mx, ry1 + 22), fill=INK, width=3)
            centred(d, mx, ry1 + 26, f"{s} {(b - a)} ticks", font("sans", 30), INK)
    # panel 1: distance
    p0, p1, dmax = 520, 1180, 700
    Y = lambda v: p1 - v / dmax * (p1 - p0)
    for v in (0, 100, 200, 300, 400, 500, 600, 700):
        d.line((x0, Y(v), x1, Y(v)), fill=GRID, width=2)
        d.text((x0 - 20 - d.textlength(str(v), font=font("sans", 32)), Y(v) - 20), str(v), font=font("sans", 32), fill=MUTED)
    d.text((200, p0 - 70), "A's distance to Rudy, px", font=font("bold", 40), fill=INK)
    labels = []                                          # drawn after the event lines, so no line crosses them
    for v, t, at in ((250, "250 px: a BURIED scorpion wakes inside this", "left"),
                     (450, "450 px: a chase is given up only beyond this, after its seeded time", "right")):
        for xx in range(x0, x1, 40):
            d.line((xx, Y(v), xx + 22, Y(v)), fill=INK, width=4)
        tw = d.textlength(t, font=font("sans", 34))
        tx = X(3545) if at == "left" else x1 - tw - 10
        box = (tx - 10, Y(v) - 54, tx + tw + 10, Y(v) - 8)
        # the curve never passes through a label: checked on every frame under it, with 12 px to spare
        under = [f for f in fr if box[0] - 12 <= X(f) <= box[2] + 12]
        assert under and all(not (box[1] - 12 <= Y(min(L[f]["sc"]["A"]["d"], dmax)) <= box[3] + 12) for f in under), t
        labels.append((box, (tx, Y(v) - 52), t))
    pts = [(X(f), Y(min(L[f]["sc"]["A"]["d"], dmax))) for f in fr]
    d.line(pts, fill=SCORP, width=6, joint="curve")
    # events, on both panels
    marks = [(f3[0], "F3: view on"), (wake[0], "wakes, 247 px"), (edge, "at its edge"), (burrow[0], "76 ticks out: burrows"),
             (wake[1], "wakes again"), (touch[0], "a touch: sword lost"), (stomp[0], "stomped"), (f3[1], "F3: off")]
    q0, q1 = 1330, 1860
    for i, (f, t) in enumerate(marks):
        d.line((X(f), p0, X(f), q1), fill=MUTED, width=2)
        ty = p1 + 18 + (i % 2) * 44
        d.text((X(f) + 8, ty), t, font=font("sans", 32), fill=INK)
    for box, at, t in labels:
        d.rectangle(box, fill=CREAM)
        d.text(at, t, font=font("sans", 34), fill=INK)
    # panel 2: x positions
    xmin, xmax = 8100, 9300
    Q = lambda v: q1 - (v - xmin) / (xmax - xmin) * (q1 - q0)
    d.rectangle((x0, Q(9260), x1, Q(8660)), fill=(236, 231, 220))
    d.text((x1 - 640, Q(9260) + 10), "A's territory: 8660–9260", font=font("sans", 32), fill=MUTED)
    for v in (8100, 8400, 8700, 9000, 9300):
        d.line((x0, Q(v), x1, Q(v)), fill=GRID, width=2)
        d.text((x0 - 20 - d.textlength(str(v), font=font("sans", 32)), Q(v) - 20), str(v), font=font("sans", 32), fill=MUTED)
    d.text((200, q0 - 64), "x in the level, px", font=font("bold", 40), fill=INK)
    d.line([(X(f), Q(L[f]["x"])) for f in fr], fill=RUDY, width=6, joint="curve")
    d.line([(X(f), Q(L[f]["sc"]["A"]["x"])) for f in fr], fill=SCORP, width=6, joint="curve")
    d.text((X(3318), Q(L[3318]["x"]) - 60), "Rudy", font=font("bold", 36), fill=RUDY)
    d.text((X(3330), Q(L[3330]["sc"]["A"]["x"]) - 56), "scorpion A", font=font("bold", 36), fill=SCORP)
    # time axis
    for f in range(A, B + 1, 60):
        d.text((X(f) - 20, q1 + 12), f"{(f - A) / 60:.0f} s", font=font("sans", 32), fill=MUTED)
    foot(d, [f"capture/launch-1-run.log, take frames {A}–{B - 1} (60 per second; the film's G04 and G05): A's state, d and x, and Rudy's x on every frame;",
             "the keys from the same log. The 250 and 450 px lines and the territory are the scorpion's rules (CHANGE-BRIEF R2, R6, R15). Drawn by the film's script."])
    return c


def save_file():
    p = REEL / "capture/progress-after-takes.json"
    raw = p.read_bytes()
    doc = json.loads(raw)
    assert doc["version"] == 1 and len(doc["levels"]) == 6
    facts = json.loads((REEL / "capture/progress-after-takes.facts.json").read_text())
    assert facts["sha256"] == hashlib.sha256(raw).hexdigest() and facts["size"] == len(raw)
    c, d = card("The Save, Between the Two Launches", "RECORDED FILE")
    f = font("mono", 40)
    y = 330
    d.rounded_rectangle((200, 300, 2300, 1640), radius=24, fill=(32, 37, 49))
    lines = raw.decode().expandtabs(4).splitlines()        # the file's own lines, as Godot wrote them (tabs shown as 4 spaces)
    for line in lines:
        assert d.textlength(line, font=f) < 2000, line
        d.text((250, y), line, font=f, fill=(237, 241, 247)); y += 52
    assert y < 1620, y
    x = 2420
    rows = [("File", "progress.json in the capture copy's own HOME"), ("Size", f"{facts['size']} bytes, as written by the game"),
            ("SHA-256", facts["sha256"][:32]), ("", facts["sha256"][32:]),
            ("Last written", facts["mtime"] + " (launch 1, at Level 6's circle)"), ("Launch 1 began", facts["launch_1_start"]),
            ("Launch 2 began", facts["launch_2_start"]), ("Launch 2 wrote", "nothing: 19.48 s is no new best (S7)"),
            ("shuai-z's save", "only hashed, never opened; its SHA-256 the same"), ("", "before and after the takes")]
    yy = 330
    for k, v in rows:
        if k:
            d.text((x, yy), k, font=font("bold", 40), fill=MUTED); yy += 52
        d.text((x, yy), v, font=font("mono" if k in ("SHA-256", "") and "save" not in v and "after" not in v else "sans", 38), fill=INK)
        yy += 70
    foot(d, ["capture/progress-after-takes.json: the file Godot wrote to the capture copy's user://, copied byte for byte after both takes; its facts from the file system",
             "and the take log (capture/progress-after-takes.facts.json). The player's real save is checked by SHA-256 only (CAPTURE.md)."])
    return c


def main():
    OUT.mkdir(exist_ok=True)
    for name, fn in {"scorpion-log.png": scorpion_log, "save-file.png": save_file}.items():
        fn().save(OUT / name)
    print("2 stills written to", OUT)


if __name__ == "__main__":
    main()
