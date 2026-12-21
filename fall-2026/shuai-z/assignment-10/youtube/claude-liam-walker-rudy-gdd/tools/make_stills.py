#!/usr/bin/env python3
"""Compose Film 2's still images from committed files.

    python3 tools/make_stills.py        # from the reel folder; writes stills/ and evidence/

Each image is one of three kinds, and its board says which:
  - a copy of one of the GDD's own figures (figures/), byte for byte;
  - a chart or sheet drawn here from numbers and text read out of committed records (the audit, the README's ledger,
    the export logs), every quoted phrase asserted to be in its file, so an image cannot drift from its source;
  - a reconstructed view of a file or log: the lines are the file's own, re-set in one place, labelled so.

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20.
"""
import os, re, shutil, subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from common import REEL, A10, SHUAI, FULL_REV

ART = Path(os.environ.get("BRUTALIST_ART", Path.home() / "csye7270/brutalist.art"))
FONTS = ART / "runtime/fonts"
OUT, EV = REEL / "stills", REEL / "evidence"
PAGE, INK, MUTED, LINE = (255, 253, 248), (52, 45, 36), (98, 86, 72), (207, 198, 181)
# The dataviz skill's default categorical slots 1-3, validated on this cream page (validate_palette.js, light mode):
# every check passed except a contrast WARN, so every band carries a direct text label as well as its colour.
ORANGE, BLUE, AQUA = (0xF4, 0x72, 0x30), (0x25, 0x7D, 0xE0), (0x00, 0xB8, 0x94)
GAP = (58, 52, 46)


def font(name, size):
    p = {"sans": FONTS / "Inter/static/Inter_28pt-Regular.ttf", "bold": FONTS / "Inter/static/Inter_28pt-Medium.ttf",
         "serif": FONTS / "EB_Garamond/static/EBGaramond-Regular.ttf", "mono": FONTS / "PT_Mono/PTMono-Regular.ttf",
         "cjk": Path("/System/Library/Fonts/Hiragino Sans GB.ttc")}[name]
    return ImageFont.truetype(str(p), size)


CJK = re.compile(r"([　-鿿＀-￯]+)")


def mtext(d, xy, text, f, fill):
    """Text that may hold shuai-z's Chinese: CJK runs in Hiragino Sans GB (macOS), the rest in f."""
    x, y = xy
    for run in CJK.split(text):
        if not run:
            continue
        ff = font("cjk", f.size) if CJK.fullmatch(run) else f
        d.text((x, y), run, font=ff, fill=fill)
        x += d.textlength(run, font=ff)
    return x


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


def para(d, x, y, text, f, width, fill, gap=1.3):
    for r in wrap(d, text, f, width):
        mtext(d, (x, y), r, f, fill)
        y += round(f.size * gap)
    return y


def quoted(text, *phrases):
    for p in phrases:
        assert p in text, f"not in the source: {p!r}"


def git_show(rev, path):
    return subprocess.run(["git", "show", f"{rev}:{path}"], cwd=A10, capture_output=True, text=True, check=True).stdout


# ── The GDD's own figures, copied ────────────────────────────────────────────
def copies():
    for n in ["level-2", "rudy"]:
        shutil.copyfile(A10 / f"figures/{n}.jpg", OUT / f"{n}.jpg")


# ── G11: the audit, as a strip ──────────────────────────────────────────────
def audit_chart():
    report = (A10 / "TEST-REPORT.md").read_text()
    gdd = (A10 / "GDD.md").read_text()
    handoff = git_show("19eab4c1", "fall-2026/shuai-z/assignment-10/HANDOFF.md")
    quoted(report, "3860–3980: three hits on the ledge, no fall", "3990–4040: the first hit leaves him on the ledge, the second knocks him into the gap",
           "4050–4090: the first hit knocks him into the gap", "`3793a39b…`")
    quoted(handoff, "**3860–3980** (13 starts)", "**3990–4040** (6 starts)", "**4050–4090** (5 starts)",
           "Every first hit came from D's side (D on his left)", "hearts 3 → 0", "hearts 3 → 1")
    quoted(gdd, "我觉得公平，就不用改了", "I think it is fair, so it does not need changing")
    # Keep the record the chart is read from inside the reel.
    a = handoff.index("### What it measured")
    b = handoff.index("## The repetitions")
    (EV / "audit-run1-what-it-measured.md").write_text(
        "Copied by tools/make_stills.py from `git show 19eab4c1:fall-2026/shuai-z/assignment-10/HANDOFF.md` "
        "(Run 1's handoff), unchanged. The chart stills/audit-chart.png is drawn from part (b).\n\n" + handoff[a:b].rstrip() + "\n")
    gap_left = 4100                     # the dunes' gap starts at x 4100 (CLAUDE.md, "The dunes' stage")
    starts = list(range(3860, 4100, 10))
    assert len(starts) == 24

    def outcome(s):
        return "never" if s <= 3980 else ("second" if s <= 4040 else "first")
    col = {"never": AQUA, "second": BLUE, "first": ORANGE}

    W_, H_ = 3200, 1150
    c = Image.new("RGB", (W_, H_), PAGE)
    d = ImageDraw.Draw(c)
    x0, x1, y0, y1 = 120, 2780, 380, 560
    cw = (x1 - x0) / 24
    for i, s in enumerate(starts):
        xa, xb = x0 + i * cw + 2, x0 + (i + 1) * cw - 2          # a 2 px page gap between cells (mark spec)
        d.rounded_rectangle((xa, y0, xb, y1), radius=8, fill=col[outcome(s)])
        dist = gap_left - s
        t = str(dist)
        f = font("sans", 34)
        d.text(((xa + xb) / 2 - d.textlength(t, font=f) / 2, y1 + 18), t, font=f, fill=INK)
    # The gap, to the right of the strip
    d.rectangle((x1 + 10, y0 - 40, x1 + 230, y1 + 120), fill=GAP)
    f = font("bold", 40)
    for k, t in enumerate(["the", "gap"]):
        d.text((x1 + 120 - d.textlength(t, font=f) / 2, y0 + 40 + 56 * k), t, font=f, fill=PAGE)
    # Direct labels over each band
    bands = [("never fell: three hits on the ledge", "13 starts, 120–240 px", 0, 13, AQUA),
             ("knocked in by the second hit", "6 starts, 60–110 px", 13, 19, BLUE),
             ("knocked in by the first hit", "5 starts, 10–50 px", 19, 24, ORANGE)]
    for name, sub, a_, b_, cl in bands:
        xa, xb = x0 + a_ * cw + 2, x0 + b_ * cw - 2
        d.line((xa, y0 - 30, xb, y0 - 30), fill=INK, width=4)
        d.line((xa, y0 - 30, xa, y0 - 12), fill=INK, width=4)
        d.line((xb, y0 - 30, xb, y0 - 12), fill=INK, width=4)
        d.rounded_rectangle((xa, y0 - 150, xa + 30, y0 - 120), radius=6, fill=cl)
        d.text((xa + 44, y0 - 160), name, font=font("bold", 40), fill=INK)
        d.text((xa + 44, y0 - 108), sub, font=font("sans", 34), fill=MUTED)
    # Where scorpion D comes from
    d.text((x0, 40), "Scorpion D comes from the left; Rudy stands still, no gear, between D and the edge", font=font("sans", 36), fill=MUTED)
    ax = font("sans", 34)
    d.text((x0, y1 + 70), "Rudy's start, px from the gap's edge (the dunes' stage, starts every 10 px from x 3860 to 4090)", font=ax, fill=MUTED)
    # This film's take gdd-03: Level 3's desert half is the same stretch moved 7660 px right (CLAUDE.md)
    mx = x0 + (240 - 22.4) / 10 * cw + cw / 2
    d.polygon([(mx, y1 + 140), (mx - 18, y1 + 172), (mx + 18, y1 + 172)], fill=INK)
    for k, tl in enumerate(["This film's take gdd-03, in Level 3: stood 22 px from the gap, with the sword;",
                            "D's first hit took the sword and knocked him in (one heart for the fall)."]):
        f = font("sans", 34)
        d.text((mx + 40 - d.textlength(tl, font=f), y1 + 186 + 46 * k), tl, font=f, fill=INK)
    # The judgment, in shuai-z's words
    y = 900
    d.line((x0, y - 20, W_ - 120, y - 20), fill=LINE, width=3)
    d.text((x0, y), "Q-10, answered 2026-12-20 by shuai-z after playing against it:", font=font("sans", 36), fill=MUTED)
    x = mtext(d, (x0, y + 56), "“我觉得公平，就不用改了”", font("bold", 50), INK)
    d.text((x + 30, y + 62), "“I think it is fair, so it does not need changing.” (GDD S-09, Q-10; aedfd87d)", font=font("sans", 40), fill=INK)
    d.text((x0, H_ - 60), "Source: game/tests/audit_scorpion_after_hit.tscn, Run 1 (19eab4c1); measured, asserts nothing; AUDIT DIGEST sha1 3793a39b… on every run since.",
           font=font("sans", 30), fill=MUTED)
    c.save(OUT / "audit-chart.png", optimize=True)


# ── G13: the world, figures 2-8 ─────────────────────────────────────────────
def world_sheet():
    gdd = (A10 / "GDD.md").read_text()
    figs = [("level-2", "Figure 2 · Level 2, The Ashen Reach"), ("level-3-forest", "Figure 3 · Level 3, Giant Wood"),
            ("level-3-desert", "Figure 4 · Level 3, the desert half"), ("level-4", "Figure 5 · Level 4, the port"),
            ("level-5-chase", "Figure 6 · Level 5, the chase"), ("level-5-fortress", "Figure 7 · Level 5, the fortress"),
            ("level-6", "Figure 8 · Level 6, the arena")]
    for n, _ in figs:
        quoted(gdd, f"(figures/{n}.jpg)")
    quoted(gdd, "*Figure 2. Level 2. In-engine capture at `293869eb`; Rudy placed by a capture script, not a playtest. Art: stand-ins drawn by Claude's code (section 10).*",
           "The scorpion's frames are Assignment 9's; the desert's sky is a stand-in.")
    W_, H_ = 3200, 1080
    c = Image.new("RGB", (W_, H_), PAGE)
    d = ImageDraw.Draw(c)
    m, g = 20, 20
    cw = (W_ - 2 * m - 3 * g) // 4
    ch = round(cw * 9 / 16)
    f = font("sans", 32)
    for i, (n, cap) in enumerate(figs):
        r, k = divmod(i, 4)
        x, y = m + k * (cw + g), m + r * (ch + 70)
        im = Image.open(A10 / f"figures/{n}.jpg").convert("RGB").resize((cw, ch), Image.LANCZOS)
        c.paste(im, (x, y))
        d.text((x, y + ch + 12), cap, font=f, fill=INK)
    x, y = m + 3 * (cw + g), m + ch + 70
    d.rectangle((x, y, x + cw, y + ch), outline=LINE, width=3)
    yy = para(d, x + 30, y + 30, "In-engine captures of the game at 293869eb, Rudy placed by a capture script, not a playtest.",
              font("sans", 32), cw - 60, INK)
    para(d, x + 30, yy + 18, "Art in Levels 2–6: stand-ins drawn by Claude's code. In figure 4 the scorpion's frames are Assignment 9's.",
         font("bold", 32), cw - 60, INK)
    c.save(OUT / "world-sheet.jpg", quality=92)


# ── G18: the export, as a reconstructed view ────────────────────────────────
def export_evidence():
    src = A10 / "evidence/clean-clone-aedfd87d/logs-export-rerun"
    for n in ["pack_listing.txt", "pack_sha.txt", "export_release.log", "export_pack.log"]:
        shutil.copyfile(src / n, EV / n)
    preset = (A10 / "game/export_presets.cfg").read_text().splitlines()
    shown = [3, 4, 9, 11, 12, 26]
    want = ['name="Web"', 'platform="Web"', 'export_filter="all_resources"', 'exclude_filter="tests/*, previews/*"',
            'export_path="../build/web/index.html"', 'variant/thread_support=false']
    assert [preset[n - 1] for n in shown] == want, [preset[n - 1] for n in shown]
    shutil.copyfile(A10 / "game/export_presets.cfg", EV / "export_presets.cfg")
    listing = (src / "pack_listing.txt").read_text().splitlines()
    n_all = len(listing)
    n_tests = sum(1 for l in listing if l.startswith("tests/"))
    n_prev = sum(1 for l in listing if l.startswith("previews/"))
    n_sample = sum(1 for l in listing if l.endswith(".sample"))
    n_json = sum(1 for l in listing if l.endswith(".json"))
    assert (n_all, n_tests, n_prev, n_sample, n_json) == (447, 0, 0, 7, 13), (n_all, n_tests, n_prev, n_sample, n_json)
    sha = (src / "pack_sha.txt").read_text().split()[0]
    report = (A10 / "TEST-REPORT.md").read_text()
    quoted(report, "22,475,847 bytes", sha, "Exit 1. No `index.html`", "\"在预期路径处未找到导出模板\" means \"No export template found at the expected path.\"")
    rel = (src / "export_release.log").read_text()
    quoted(rel, 'ERROR: Cannot export project with preset "Web" due to configuration errors:', "在预期路径处未找到导出模板：",
           "/export_templates/4.7.2.stable/web_nothreads_debug.zip", "/export_templates/4.7.2.stable/web_nothreads_release.zip",
           'ERROR: Project export for preset "Web" failed.')

    W_, H_ = 3200, 1000
    c = Image.new("RGB", (W_, H_), PAGE)
    d = ImageDraw.Draw(c)
    cols = [(20, 1050), (1075, 2125), (2150, 3180)]
    heads = ["game/export_presets.cfg (committed)", "--export-pack \"Web\" · exit 0", "--export-release \"Web\" · exit 1"]
    for (a, b), h in zip(cols, heads):
        d.rounded_rectangle((a, 20, b, H_ - 120), radius=16, outline=LINE, width=3, fill=PAGE)
        d.text((a + 34, 46), h, font=font("bold", 42), fill=INK)
    mono = font("mono", 44)
    y = 140
    for n, t in zip(shown, want):
        d.text((cols[0][0] + 34, y), f"{n:>2}", font=mono, fill=MUTED)
        d.text((cols[0][0] + 120, y), t, font=mono, fill=INK)
        y += 84
    para(d, cols[0][0] + 34, y + 30, "Tests and development previews excluded; thread support off; no credentials file.", font("sans", 40), 960, MUTED)
    rows = [("game.zip", "22,475,847 bytes"), ("SHA-256", sha[:16] + "…"), ("entries", str(n_all)), ("under tests/", str(n_tests)),
            ("under previews/", str(n_prev)), ("sounds (.sample)", str(n_sample)), ("JSON, shipped, not needed", str(n_json))]
    y = 140
    for k, v in rows:
        d.text((cols[1][0] + 34, y), k, font=font("sans", 42), fill=INK)
        d.text((cols[1][1] - 34 - d.textlength(v, font=font("mono", 42)), y), v, font=font("mono", 42), fill=INK)
        y += 80
    para(d, cols[1][0] + 34, y + 30, "A data pack, not a runnable build: needs no templates.", font("sans", 40), 960, MUTED)
    y = 140
    lines = ['ERROR: Cannot export project with', 'preset "Web" due to configuration errors:', "在预期路径处未找到导出模板：",
             "…/export_templates/4.7.2.stable/", "    web_nothreads_debug.zip", "在预期路径处未找到导出模板：",
             "…/export_templates/4.7.2.stable/", "    web_nothreads_release.zip", 'ERROR: Project export for preset "Web" failed.']
    for t in lines:
        mtext(d, (cols[2][0] + 34, y), t, font("mono", 36), INK)
        y += 60
    para(d, cols[2][0] + 34, y + 24, "在预期路径处未找到导出模板 = “No export template found at the expected path.” No index.html: source-ready, not export-ready.",
         font("sans", 38), 960, MUTED)
    d.text((20, H_ - 70), "RECONSTRUCTED VIEW · the lines are the files' own, re-set: game/export_presets.cfg and evidence/clean-clone-aedfd87d/logs-export-rerun/ "
           "(the rehearsal clone at aedfd87d; game/ unchanged since 5da58145). Paths shortened with …", font=font("sans", 30), fill=MUTED)
    c.save(OUT / "export-evidence.png", optimize=True)


# ── L01, L02: the pitch ledger ──────────────────────────────────────────────
PREDICTED = {1: "changed", 2: "changed", 3: "dropped", 4: "dropped", 5: "dropped", 6: "dropped", 7: "dropped",
             8: "changed", 9: "changed", 10: "delivered", 11: "changed", 12: "delivered"}
SHORT = {1: "87f8af90; test_level_2, 17 · no miller; stand-in art",
         2: "17319a64, c9dee6b3; test_giant_wood, 22 · no shepherd girl; quicksand does not halve the jump",
         3: "c90413de; test_level_4, 25 · no staff, no climbing (footholds, rope swings), no baker's boy",
         4: "ec81f74f; test_level_5, 18 · a snow wall inside the level, not a scrolling screen; no blacksmith",
         5: "3b95fb82; test_level_6, 22 · every part named is built; stand-in art",
         6: "a7994213; BL1–BL12 · the block only; the staff and climbing dropped",
         7: "no villagers: the first thing the pitch's cut order removed",
         8: "LW0–LW5 and the menu tests · plus Quit and a line of every key; the card shows time and best",
         9: "S1–S10 in 799317c2 before the save code, d8074a21 · no villagers",
         10: "the sand scorpion in Level 3: R1–R15, three times each; the audit; shuai-z's play",
         11: "the preset, the pack listing and the release attempt · no templates, so no build",
         12: "TEST-REPORT.md · the clean clone of a10 waits for the tag; the rehearsal at aedfd87d passed after one fix"}


def ledger():
    readme = (A10 / "README.md").read_text()
    brief = (A10 / "CHANGE-BRIEF.md").read_text()
    pitch = (SHUAI / "assignment-8/pitch/PROJECT-BRIEF.md").read_text()
    quoted(readme, "**3 delivered, 8 changed, 1 dropped.**")
    quoted(brief, "Predicted counts: **2 delivered, 5 changed, 5 dropped.**")
    rows = {}
    for line in readme.splitlines():
        m = re.match(r"^\| (\d+) \| (.+?) \| (delivered|changed|dropped) \| (.+) \|$", line)
        if m:
            rows[int(m.group(1))] = (m.group(2), m.group(3), m.group(4))
    assert sorted(rows) == list(range(1, 13)), sorted(rows)
    for i, (text, out, ev) in rows.items():
        quoted(pitch, text)                                       # word for word from the pitch
        pm = re.search(rf"^\| {i} \| {re.escape(text)} \| (\w+) \|", brief, re.M)
        assert pm and pm.group(1) == PREDICTED[i], (i, pm and pm.group(1))
    assert [rows[i][1] for i in range(1, 13)].count("delivered") == 3
    assert [PREDICTED[i] for i in range(1, 13)].count("dropped") == 5
    for c_ in ["87f8af90", "17319a64", "c9dee6b3", "c90413de", "ec81f74f", "3b95fb82", "a7994213", "799317c2", "d8074a21"]:
        assert c_ in readme, c_
    (EV / "readme-pitch-ledger.md").write_text(
        f"Copied by tools/make_stills.py from README.md at {FULL_REV[:8]}, the section \"The pitch ledger\", unchanged.\n\n"
        + readme[readme.index("## The pitch ledger"):readme.index("\n## ", readme.index("## The pitch ledger") + 5)].rstrip() + "\n")

    tone = {"delivered": AQUA, "changed": BLUE, "dropped": ORANGE}
    for part, items in (("1", range(1, 7)), ("2", range(7, 13))):
        W_, H_ = 3200, 1240
        c = Image.new("RGB", (W_, H_), PAGE)
        d = ImageDraw.Draw(c)
        xs = [20, 100, 1640, 1955, 2270]
        heads = ["#", "Will exist (Assignment 8 pitch, word for word)", "predicted", "outcome", "evidence (README ledger)"]
        for x, h in zip(xs, heads):
            d.text((x, 24), h, font=font("bold", 36), fill=MUTED)
        d.line((20, 80, W_ - 20, 80), fill=LINE, width=3)
        y = 96
        rh = (H_ - 96 - 70) / 6
        for i in items:
            text, out, _ = rows[i]
            d.text((xs[0], y + 6), str(i), font=font("bold", 40), fill=INK)
            para(d, xs[1], y + 6, text, font("sans", 38), 1500, INK, gap=1.2)
            for x, word, strong in ((xs[2], PREDICTED[i], False), (xs[3], out, True)):
                f = font("bold" if strong else "sans", 37)
                w = d.textlength(word, font=f)
                d.rounded_rectangle((x, y + 4, x + w + 54, y + 54), radius=10, outline=tone[word], width=6 if strong else 3)
                d.rounded_rectangle((x + 12, y + 20, x + 30, y + 38), radius=4, fill=tone[word])
                d.text((x + 40, y + 10), word, font=f, fill=INK if strong else MUTED)
            para(d, xs[4], y + 6, SHORT[i], font("sans", 35), W_ - xs[4] - 30, INK, gap=1.2)
            y += rh
            d.line((20, y - 8, W_ - 20, y - 8), fill=LINE, width=2)
        foot = ("Predicted in the brief before the first run (799317c2): 2 delivered, 5 changed, 5 dropped. "
                "Outcome in the README at ea2b9a4: 3 delivered, 8 changed, 1 dropped.")
        d.text((20, H_ - 58), foot, font=font("sans", 34), fill=MUTED)
        c.save(OUT / f"ledger-{part}.png", optimize=True)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True); EV.mkdir(exist_ok=True)
    copies(); audit_chart(); world_sheet(); export_evidence(); ledger()
    for p in sorted(OUT.iterdir()):
        im = Image.open(p)
        print(f"{p.name}: {im.size[0]} x {im.size[1]}, {p.stat().st_size} bytes")
