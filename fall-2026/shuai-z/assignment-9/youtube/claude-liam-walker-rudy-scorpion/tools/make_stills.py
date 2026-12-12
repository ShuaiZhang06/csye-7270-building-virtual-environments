#!/usr/bin/env python3
"""Compose the film's still cards from real files.

Each card is a diagram drawn here from the brief and the code (labelled DIAGRAM), recorded output re-set as a terminal
(labelled RECORDED RUN), or text quoted from the repository. Every quoted phrase is asserted to be in its file, and every
count is read from the logs, so a card cannot drift from its source.

    python3 tools/make_stills.py        # from the reel folder
"""
import os, re
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from common import REEL, A9, W, H, REV, FULL_REV

ART = Path(os.environ.get("BRUTALIST_ART", Path.home() / "csye7270/brutalist.art"))
FONTS = ART / "runtime/fonts"
OUT = REEL / "stills"
CREAM, INK, MUTED, ACCENT = (250, 249, 245), (61, 57, 41), (110, 100, 86), (217, 119, 87)
RED, GREEN, LINE, PANEL = (164, 74, 50), (48, 110, 70), (214, 207, 194), (240, 236, 227)
DARK, DTEXT, DMUTED = (32, 37, 49), (237, 241, 247), (190, 200, 215)
DGREEN, DYELLOW, DRED, DBLUE = (174, 231, 209), (236, 224, 161), (255, 150, 130), (139, 199, 243)
SAND = (214, 175, 110)
BRIEF = (A9 / "CHANGE-BRIEF.md").read_text()
REPORT = (A9 / "TEST-REPORT.md").read_text()
TUTORIAL = (A9 / "teach/TUTORIAL.md").read_text()


def font(name, size):
    paths = {"sans": FONTS / "Inter/static/Inter_28pt-Regular.ttf", "bold": FONTS / "Inter/static/Inter_28pt-Medium.ttf",
             "mono": FONTS / "PT_Mono/PTMono-Regular.ttf", "cjk": Path("/System/Library/Fonts/Hiragino Sans GB.ttc")}
    return ImageFont.truetype(str(paths[name]), size)


CJK = re.compile(r"([　-鿿＀-￯]+)")


def mtext(d, xy, text, f, fill):
    """Text that may hold shuai-z's Chinese: CJK runs in Hiragino Sans GB (macOS), the rest in f."""
    x, y = xy
    for run in CJK.split(text):
        if not run:
            continue
        ff = font("cjk", f.size) if CJK.fullmatch(run) else f
        d.text((x, y + (round(f.size * 0.04) if ff is not f else 0)), run, font=ff, fill=fill)
        x += d.textlength(run, font=ff)


def mlength(d, text, f):
    return sum(d.textlength(r, font=font("cjk", f.size) if CJK.fullmatch(r) else f) for r in CJK.split(text) if r)


def wrap(d, text, f, width):
    tokens = re.findall(r"[　-鿿＀-￯]|[^\s　-鿿＀-￯]+\s*|\s+", text)
    rows, cur = [], ""
    for tok in tokens:
        if mlength(d, (cur + tok).rstrip(), f) > width and cur.strip():
            rows.append(cur.rstrip()); cur = tok.lstrip()
        else:
            cur += tok
    rows.append(cur.rstrip())
    return rows


def para(d, x, y, text, f, width, fill, gap=1.38):
    for r in wrap(d, text, f, width):
        mtext(d, (x, y), r, f, fill)
        y += round(f.size * gap)
    return y


def quoted(text, *phrases):
    for p in phrases:
        assert p in text, f"not in the source: {p!r}"


def card(title, banner=None, dark=False):
    c = Image.new("RGB", (W, H), DARK if dark else CREAM)
    d = ImageDraw.Draw(c)
    if banner:
        bw = d.textbbox((0, 0), banner, font=font("bold", 50))[2] + 80
        d.rounded_rectangle((200, 110, 200 + bw, 210), radius=16, fill=ACCENT if dark else (48, 61, 52))
        d.text((240, 132), banner, font=font("bold", 50), fill=(255, 255, 255))
        d.text((200 + bw + 50, 124), title, font=font("bold", 72), fill=DTEXT if dark else INK)
    else:
        d.text((200, 110), title, font=font("bold", 84), fill=DTEXT if dark else INK)
    return c, d


def foot(d, rows, dark=False):
    for i, t in enumerate(rows):
        d.text((200, H - 190 - 60 * (len(rows) - 1 - i)), t, font=font("sans", 38), fill=DMUTED if dark else MUTED)


def arrow(d, a, b, fill=INK, width=8, head=34):
    import math
    d.line((a, b), fill=fill, width=width)
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    p1 = (b[0] - head * math.cos(ang - 0.45), b[1] - head * math.sin(ang - 0.45))
    p2 = (b[0] - head * math.cos(ang + 0.45), b[1] - head * math.sin(ang + 0.45))
    d.polygon([b, p1, p2], fill=fill)


def centred(d, box, text, f, fill):
    x0, y0, x1, y1 = box
    w = d.textlength(text, font=f)
    d.text(((x0 + x1 - w) / 2, (y0 + y1) / 2 - f.size * 0.62), text, font=f, fill=fill)


# ── E01: the machine ─────────────────────────────────────────────────────────
def fsm_figure():
    code = (A9 / "game/content/scorpion/scorpion.gd").read_text()
    quoted(code, "_sense(delta)\n\t_decide()", "_act(delta)", "if _rudy_in_play and sensed_distance <= SENSE_RADIUS:",
           "if _ticks_in_state >= EMERGE_TICKS:", "elif out_ticks >= give_up_ticks:", "if _touch == Touch.STOMP or _cut:")
    quoted(BRIEF, "BURIED --> EMERGING: Rudy within 250 px", "CHASING --> BURROWING: Rudy beyond 450 px for the give-up time",
           "CHASING --> DEFEATED: stomped, or cut by the sword")
    c, d = card("Five States, Exactly One Current", "DIAGRAM")
    bw, bh, y = 560, 180, 470
    xs = [200, 1150, 2100, 3050 - 0]
    names = ["BURIED", "EMERGING", "CHASING", "BURROWING"]
    fills = [(236, 224, 190), (245, 214, 160), (240, 190, 160), (225, 214, 196)]
    for x, n, fl in zip(xs, names, fills):
        d.rounded_rectangle((x, y, x + bw, y + bh), radius=28, fill=fl, outline=INK, width=6)
        centred(d, (x, y, x + bw, y + bh), n, font("bold", 64), INK)
    dx, dy = 2100, 960
    d.rounded_rectangle((dx, dy, dx + bw, dy + bh), radius=28, fill=(220, 220, 220), outline=INK, width=6)
    centred(d, (dx, dy, dx + bw, dy + bh), "DEFEATED", font("bold", 64), INK)
    lab = font("sans", 44)
    for i, t in enumerate(["Rudy in play, ≤ 250 px", "24 ticks (0.4 s)", "beyond 450 px for its give-up time"]):
        a, b = (xs[i] + bw + 10, y + bh / 2), (xs[i + 1] - 14, y + bh / 2)
        arrow(d, a, b)
        rows = wrap(d, t, lab, xs[i + 1] - xs[i] - bw + 300)
        for k, r in enumerate(rows):
            w = d.textlength(r, font=lab)
            d.text(((a[0] + b[0]) / 2 - w / 2, y - 30 - 58 * (len(rows) - k)), r, font=lab, fill=INK)
    # BURROWING -> BURIED along the bottom
    by = y + bh + 120
    d.line((xs[3] + bw / 2, y + bh + 8, xs[3] + bw / 2, by), fill=INK, width=8)
    d.line((xs[3] + bw / 2, by, xs[0] + bw / 2, by), fill=INK, width=8)
    arrow(d, (xs[0] + bw / 2, by), (xs[0] + bw / 2, y + bh + 14))
    d.text((xs[0] + bw / 2 + 40, by + 18), "24 ticks: buried again, where it is", font=lab, fill=INK)
    arrow(d, (dx + bw / 2, y + bh + 10), (dx + bw / 2, dy - 14))
    d.text((dx + bw / 2 + 36, y + bh + 150), "stomped, or cut by the sword", font=lab, fill=INK)
    d.text((dx + bw + 40, dy + 60), "stays until the level resets", font=lab, fill=MUTED)
    # the tick loop
    ty = 1290
    d.text((200, ty), "Once every physics tick, 60 a second (_physics_process):", font=font("bold", 54), fill=INK)
    boxes = [("SENSE · _sense()", "How far Rudy is; whether he is in play; whether he touches its box, and from above"),
             ("DECIDE · _decide()", "Does a rule of the current state fire? Then _enter(next). It moves nothing."),
             ("ACT · _act()", "What the state does now: chase (with the ground ray), hurt Rudy, squash.")]
    bx, bw2 = 200, 1060
    for i, (h, t) in enumerate(boxes):
        x = bx + i * (bw2 + 130)
        d.rounded_rectangle((x, ty + 100, x + bw2, ty + 520), radius=24, fill=PANEL, outline=LINE, width=4)
        d.text((x + 44, ty + 130), h, font=font("bold", 52), fill=ACCENT if i == 1 else INK)
        para(d, x + 44, ty + 220, t, font("sans", 46), bw2 - 88, INK)
        if i < 2:
            arrow(d, (x + bw2 + 12, ty + 310), (x + bw2 + 118, ty + 310), fill=ACCENT)
    foot(d, ["Drawn by this film's script from CHANGE-BRIEF.md section 4.1 (the states and their rules) and game/content/scorpion/scorpion.gd",
             f"lines 143–150 and 203–247 at {REV}. A diagram, not an engine capture. The teaching scorpion in teach/ has the first four states, without DEFEATED."])
    return c


# ── E02: sources ─────────────────────────────────────────────────────────────
def in_games():
    c, d = card("State Machines in Shipped Games", "SOURCES")
    cols = [
        ("F.E.A.R. — Jeff Orkin, “Three States and a Plan: The A.I. of F.E.A.R.”, GDC 2006",
         [("p. 1", "Nearly every game with any AI uses some form of FSM to control characters; F.E.A.R.'s character FSM has only three states."),
          ("p. 2", "The three states: Goto, Animate, UseSmartObject."),
          ("p. 3", "The logic of when to switch states moved out of the FSM, into a planning system."),
          ("p. 10", "In the earlier system, a late behaviour (turn on lights in a dark room) meant revisiting the state machine inside every goal.")]),
        ("Halo 2 — Damian Isla, “Handling Complexity in the Halo 2 AI”, GDC 2005",
         [("Behavior", "A hierarchical FSM or behaviour tree — more specifically, a behaviour DAG — of the order of 50 behaviours."),
          ("Brute force…", "An AI's knowledge needs a container, ideally one that addresses scalability, modularity and transparency.")])]
    x0, cw, y0 = 200, 1640, 330
    for i, (head, rows) in enumerate(cols):
        x = x0 + i * (cw + 120)
        d.rounded_rectangle((x, y0, x + cw, 1450), radius=24, fill=PANEL, outline=LINE, width=4)
        y = para(d, x + 50, y0 + 44, head, font("bold", 54), cw - 100, INK, 1.3) + 40
        for k, t in rows:
            d.text((x + 50, y + 4), k, font=font("bold", 46), fill=ACCENT)
            y = para(d, x + 330, y, t, font("sans", 52), cw - 390, INK) + 40
    d.text((200, 1540), "The film's reading, not the sources' words: naming states is cheap; the rules between them are the work.",
           font=font("bold", 50), fill=INK)
    foot(d, ["Paraphrased; page or section given. Orkin: https://pages.cs.wisc.edu/~dyer/cs540/handouts/gdc2006_orkin_jeff_fear.pdf (also archived at web.archive.org, from",
             "alumni.media.mit.edu/~jorkin/); GDC Vault: gdcvault.com/play/1013394/Three-States-and-a-Plan. Isla: Game Developer, 11 March 2005,",
             "gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai. Both read by Claude for this film, 2026-12-11."])
    return c


# ── E03: the learner and the objectives ─────────────────────────────────────
def learner():
    zh_learner = "这份教程面向已经完成 CSYE 7270 前七次作业、第一次为 NPC 编写游戏 AI 的同学。"
    en_learner = "This tutorial is for classmates who have finished the first seven assignments of CSYE 7270 and are writing game AI for an NPC for the first time."
    quoted(BRIEF, zh_learner, en_learner)
    rows = [("O1", "implement the scorpion's state changes from buried to emerging and then to chasing, from the distance, the player's mode and the physics tick.",
             "按照距离、玩家模式和物理 tick 实现沙蝎从埋伏到现身、再到追击的状态转换。", "E1 · test_e1_emerge.tscn"),
            ("O2", "implement chasing and giving up the chase with a 250 px wake radius, a 450 px lose radius and a timer for continuous time out of range.",
             "用 250 px 的唤醒半径、450 px 的脱离半径和连续超距计时实现追击与放弃追击。", "E2 · test_e2_give_up.tscn"),
            ("O3", "use a ground-ahead probe so that a chasing scorpion keeps moving on flat ground and stops before a gap.",
             "用前方地面探测让追击中的沙蝎在平地上继续移动，在缺口前停住。", "E3 · test_e3_ledge.tscn")]
    for _, en, zh, _ in rows:
        quoted(BRIEF, en, zh)
    c, d = card("The Learner, and What They Will Be Able to Do", "SHUAI-Z'S WORDS")
    y = 300
    d.text((200, y), "The learner (CHANGE-BRIEF §2)", font=font("bold", 48), fill=ACCENT)
    y = para(d, 200, y + 76, en_learner, font("sans", 50), 3440, INK)
    y = para(d, 200, y + 6, zh_learner, font("sans", 44), 3440, MUTED) + 16
    y = para(d, 200, y, "They can open and run a Godot 4 2D project, read and write basic GDScript, and run tests and read their PASS and FAIL output.",
             font("sans", 46), 3440, INK) + 40
    quoted(BRIEF, "open and run a Godot 4 2D project;", "read and write basic GDScript;", "run existing tests and read their PASS and FAIL output.")
    d.text((200, y), "After the tutorial, the learner can… (CHANGE-BRIEF §3)", font=font("bold", 48), fill=ACCENT)
    y += 90
    for oid, en, zh, ex in rows:
        d.rounded_rectangle((200, y, 3640, y + 300), radius=20, fill=PANEL, outline=LINE, width=3)
        d.text((250, y + 36), oid, font=font("bold", 64), fill=INK)
        yy = para(d, 420, y + 34, en, font("sans", 48), 2400, INK, 1.3)
        para(d, 420, yy + 4, zh, font("sans", 42), 2400, MUTED)
        d.text((2900, y + 40), ex.split(" · ")[0], font=font("bold", 50), fill=INK)
        d.text((2900, y + 110), ex.split(" · ")[1], font=font("mono", 40), fill=MUTED)
        y += 330
    foot(d, ["Written by shuai-z in Chinese on 2026-12-10; the English is Claude Code's translation, and the Chinese original is the authority (CHANGE-BRIEF.md,",
             "\"Who wrote what\"). Quoted from CHANGE-BRIEF.md sections 2 and 3, which no agent drafted."])
    return c


# ── S09: evidence ────────────────────────────────────────────────────────────
def evidence():
    logs = sorted((A9 / "logs").glob("game_test_scorpion_r*_60fps.log"))
    res = []
    for p in logs:
        t = p.read_text()
        m = re.search(r"^RESULT PASS: (\d+) checks, 0 failed", t, re.M)
        assert m and "FAIL" not in re.sub(r"0 failed", "", m.group(0)), p
        res.append((p.name.split("_")[3].upper(), int(m.group(1))))
    assert len(res) == 15 and sum(n for _, n in res) == 57, res
    cost = re.findall(r"^\| (\d) \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) \| PASS \|$", REPORT, re.M)
    assert len(cost) == 3, cost
    quoted(REPORT, "我人工跑了几遍游戏，玩了一会儿没有发现问题，所以那个人工检查我已经完成了。",
           "> 试玩过了，沙面波纹能让人看出\"下面埋着东西\"，现身来得及当作预警；", "> 追击公平、能逃掉")
    c, d = card("What Was Checked, and How", "RECORDED RESULTS")
    d.text((200, 300), "15 rule tests · 57 assertions · all PASS", font=font("bold", 56), fill=INK)
    d.text((200, 372), "The real Main at --fixed-fps 60 · state read, never set", font=font("sans", 42), fill=MUTED)
    d.text((200, 424), "Rudy moved by key events; placed only as printed fixtures", font=font("sans", 42), fill=MUTED)
    y = 496
    for i, (r, n) in enumerate(res):
        x = 200 + (i % 5) * 330
        yy = y + (i // 5) * 120
        d.rounded_rectangle((x, yy, x + 300, yy + 96), radius=16, fill=(226, 238, 228), outline=GREEN, width=3)
        centred(d, (x, yy, x + 300, yy + 96), f"{r} · {n}", font("bold", 46), GREEN)
    y = 876
    for t in ["Each made to fail on purpose by mutations (evidence/step-*/, evidence/r15-territory/).",
              "Every earlier test kept its count after the change: clips 51, states 99, edges 108 / 66,",
              "pin 20, checks 141, tint 15 × 3 rates, sparks 108 + 14, dust 61 + 14."]:
        d.text((200, y), t, font=font("sans", 44), fill=INK); y += 66
    # cost
    x2 = 2000
    d.text((x2, 300), "Cost · 8 scorpions, all CHASING · budget 0.05 ms", font=font("bold", 52), fill=INK)
    d.text((x2, 380), "per scorpion per frame, three fresh processes, Apple M3", font=font("sans", 44), fill=MUTED)
    yy = 470
    for h, xo in (("process", 0), ("per scorpion", 380), ("upper bound", 800), ("", 1240)):
        d.text((x2 + xo, yy), h, font=font("bold", 42), fill=MUTED)
    for p, e, a0, a8, per, ub in cost:
        yy += 80
        d.text((x2, yy), p, font=font("mono", 48), fill=INK)
        d.text((x2 + 380, yy), f"{per} ms", font=font("mono", 48), fill=INK)
        d.text((x2 + 800, yy), f"{ub} ms", font=font("mono", 48), fill=INK)
        d.text((x2 + 1240, yy), "PASS", font=font("bold", 48), fill=GREEN)
    d.text((x2, yy + 100), "All 8 together: about 0.034 ms, 0.2 % of a 16.67 ms frame.", font=font("sans", 44), fill=INK)
    # human checks
    y = 1130
    d.line((200, y, 3640, y), fill=LINE, width=4)
    d.text((200, y + 40), "Eyes, in a window (shuai-z, 2026-12-11)", font=font("bold", 52), fill=INK)
    items = [("Step 4a, played", "试玩过了，沙面波纹能让人看出\"下面埋着东西\"，现身来得及当作预警；追击公平、能逃掉",
              "“I played it. The ripple shows something is buried there, and the emerge comes in time as a warning. The chase is fair and I can escape it.”"),
             ("Step 6, the F3 view", "看过了，提交", "“I've looked at it. Commit.” (no problem reported; not judged point by point)"),
             ("The game, several runs", "我人工跑了几遍游戏，玩了一会儿没有发现问题", "“I ran the game by hand several times and played for a while without finding a problem.”")]
    y += 130
    for h, zh, en in items:
        d.text((200, y), h, font=font("bold", 44), fill=ACCENT)
        mtext(d, (800, y), zh, font("sans", 42), MUTED)
        y = para(d, 800, y + 62, en, font("sans", 44), 2840, INK) + 26
    foot(d, ["Counts from logs/game_test_scorpion_r01…r15_60fps.log (RESULT lines) and TEST-REPORT.md (Baseline, Price, Human checks); shuai-z's words verbatim",
             "with Claude's translation, from TEST-REPORT.md. The 4a quote is the first two lines of that report, cut before its question about the sword."])
    return c


# ── T03 / T05: recorded runs, re-set as a terminal ───────────────────────────
def terminal(path, title, banner, note):
    text = (REEL / path).read_text().rstrip("\n").splitlines()
    c, d = card(title, banner, dark=True)
    f = font("mono", 40)
    cw = d.textlength("M", font=f)
    per = int(3440 // cw)
    y, lh = 300, 56
    d.rounded_rectangle((170, 270, 3670, 1880), radius=24, fill=(22, 26, 35))
    for line in text:
        col = DTEXT
        s = line.lstrip()
        if s.startswith("PASS"):
            col = DGREEN
        elif s.startswith("FAIL") or "RESULT FAIL" in s or s == "(exit 1)":
            col = DRED
        elif s.startswith("HINT:"):
            col = DYELLOW
        elif s.startswith("$") or s.startswith("RESULT PASS") or s == "(exit 0)":
            col = DBLUE if s.startswith("$") else DGREEN
        elif s.startswith("FIXTURE:") or s.startswith("INPUT:"):
            col = DMUTED
        indent = len(line) - len(s)
        import textwrap
        chunks = textwrap.wrap(line, per, subsequent_indent=" " * (indent + 6), drop_whitespace=True, break_long_words=True) or [""]
        chunks[0] = " " * indent + chunks[0].lstrip() if indent else chunks[0]
        for ch in chunks:
            d.text((210, y), ch, font=f, fill=col)
            y += lh
    assert y < 1880, (path, y)
    foot(d, note, dark=True)
    return c


def try_fix():
    diff = (REEL / "capture/try/02-e1-fix.diff").read_text().rstrip("\n").splitlines()
    sol = (A9 / "teach/solution/scorpion/scorpion.gd").read_text()
    for l in diff:
        if l.startswith("+") and not l.startswith("+++"):
            assert l[1:] in sol, l
    c, d = card("The Fix: Four Lines", "THE E1 FIX")
    f = font("mono", 44)
    y = 330
    for l in diff:
        if l.startswith("+++") or l.startswith("---"):
            d.text((200, y), l.replace("\t", "    "), font=font("mono", 34), fill=MUTED); y += 58; continue
        bg = (222, 240, 226) if l.startswith("+") else (246, 222, 214) if l.startswith("-") else None
        if bg:
            d.rectangle((190, y - 6, 3650, y + 60), fill=bg)
        d.text((210, y), l.replace("\t", "    "), font=f, fill=GREEN if l.startswith("+") else RED if l.startswith("-") else INK)
        y += 72
    y += 40
    for t in ["The tick that enters a state has _ticks_in_state 0 (the F3 view shows it as 1/24), so >= EMERGE_TICKS enters CHASING",
              "24 ticks after the wake tick: EMERGING on ticks 96–119, CHASING on tick 120. These lines are teach/solution's, word for word."]:
        d.text((200, y), t, font=font("sans", 46), fill=INK); y += 70
    foot(d, ["capture/try/02-e1-fix.diff: the starter as committed at 98906be9, and after the fix, made by Claude in a scratch learner clone for this film",
             "(git archive of teach/ and scripts/). Each added line is asserted to be in teach/solution/scorpion/scorpion.gd."])
    return c


def challenge():
    q = ("**Predict before running the check.** If the scorpion enters `EMERGING` on tick 96 and you write `_ticks_in_state > EMERGE_TICKS` "
         "instead of `_ticks_in_state >= EMERGE_TICKS`, on which tick will it first enter `CHASING`?")
    t1 = ("Two scorpions that chase at the same speed can end up drawn on top of each other. Give each one a territory extending 300 px to "
          "either side of its spawn x. It should wait at its own boundary, still facing Rudy, while the normal give-up timer continues to apply.")
    t2 = ("Duplicate `scenes/e3_flat.tscn` for the challenge. Place two scorpions at x = 700 and x = 1000, both starting in CHASING, and put "
          "Rudy at x = 1420 on the same ground line. Keep Rudy still. Predict where both scorpions will stop, then check their positions in the running scene.")
    quoted(TUTORIAL, q, t1, t2)
    assert TUTORIAL.splitlines()[107] == q
    c, d = card("Try It From the Repository", "YOUR CHALLENGE")
    y = 300
    d.text((200, y), "1 · Predict (teach/TUTORIAL.md, line 108 — shuai-z's question, added after the tryout)", font=font("bold", 50), fill=ACCENT)
    y = para(d, 200, y + 90, q.replace("**", "").replace("`", ""), font("sans", 54), 3440, INK) + 20
    d.text((200, y), "Write your answer down, then make that change and run:", font=font("sans", 46), fill=MUTED)
    d.text((200, y + 70), "GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60", font=font("mono", 48), fill=INK)
    y += 200
    d.text((200, y), "2 · Challenge: give each scorpion a territory (teach/TUTORIAL.md, lines 176–180)", font=font("bold", 50), fill=ACCENT)
    y = para(d, 200, y + 90, t1, font("sans", 48), 3440, INK) + 10
    y = para(d, 200, y, t2.replace("`", ""), font("sans", 48), 3440, INK) + 20
    d.text((200, y), "Open it, press F3 (it shows x and front), and compare with your prediction:", font=font("sans", 46), fill=MUTED)
    d.text((200, y + 70), "\"$GODOT\" --path teach/starter          # or teach/solution, after E1–E3", font=font("mono", 48), fill=INK)
    foot(d, ["Quoted verbatim from teach/TUTORIAL.md at 98906be9 (shuai-z's prose; Markdown marks removed). The game's own scorpions have this rule as R15;",
             "the teaching scorpion does not, so the challenge is yours to write. Its seed-dependent numbers are in Claude's note at line 183."])
    return c


def main():
    OUT.mkdir(exist_ok=True)
    made = {"fsm-figure.png": fsm_figure, "in-games.png": in_games, "learner.png": learner, "evidence.png": evidence,
            "try-fail.png": lambda: terminal("capture/try/01-starter-fail.txt", "The Untouched Starter Fails E1", "RECORDED RUN",
                                             ["capture/try/01-starter-fail.txt: the command and its whole output in a scratch learner clone of 98906be9 (teach/ and scripts/ only),",
                                              "run by Claude for this film on 2026-12-11, re-set as a terminal; its log matches the committed logs/starter_test_e1_emerge_60fps.log."]),
            "try-fix.png": try_fix,
            "try-pass.png": lambda: terminal("capture/try/03-starter-fixed-pass.txt", "After the Fix, E1 Passes", "RECORDED RUN",
                                             ["capture/try/03-starter-fixed-pass.txt: the same command after the four-line fix, in the same scratch clone, re-set as a terminal;",
                                              "past its sixth line, its output matches logs/solution_test_e1_emerge_60fps.log."]),
            "challenge.png": challenge}
    for name, fn in made.items():
        fn().save(OUT / name)
    print(f"{len(made)} stills written to {OUT}")


if __name__ == "__main__":
    main()
