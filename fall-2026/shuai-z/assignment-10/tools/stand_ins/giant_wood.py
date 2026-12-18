"""Level 3's Giant Wood half: one stand-in drawing per row of
game/content/giant_wood/art/placeholders.json (CHANGE-BRIEF.md, Revision 9,
R9.2, the art table; Revision 7, R7.3).

Run through the driver, never on its own:

    python3 tools/draw_stand_ins.py giant_wood

Each draw_ function returns its row's image, RGBA, at the row's texture size,
with the row's origin where the scene's Sprite2D offset points. The looks
follow the GDD (../assignment-8/pitch/GDD.md:210-211, :279, :290, :295): green
shade with shafts of light, giant bark, moss and mushroom caps, then sand at
the forest's edge. No image prompts exist for this level. Names starting with
"_" are helpers for these drawings. Characters are drawn facing right; the
game mirrors them (flip_h) when they face left.

Drawn by Claude Code (Claude Opus 5.5) in the Level 3 session, 2026-12-17.
My own images replace these files later, under the same names.
"""
import math
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from draw_stand_ins import (OUTLINE, S, blank, blur, box, clip, down, ellipse_mask, fill, line_mask, mask, part,
                            poly_mask, sc, shifted)

MOSS = (104, 138, 66, 255)
MOSS_SHADE = (74, 104, 50, 255)
MOSS_LIGHT = (140, 170, 86, 255)
BARK = (118, 88, 62, 255)
BARK_SHADE = (88, 64, 46, 255)
BARK_DARK = (66, 48, 36, 255)
WOOD_CUT = (196, 160, 112, 255)
SAND = (226, 202, 148, 255)
SAND_SHADE = (200, 172, 118, 255)
WET = (170, 140, 92, 255)
WET_SHADE = (142, 114, 74, 255)
VINE_GREEN = (84, 128, 58, 255)
VINE_SHADE = (60, 96, 42, 255)
LEAF = (98, 150, 70, 255)
LEAF_SHADE = (70, 116, 52, 255)
ROPE = (204, 180, 126, 255)
ROPE_SHADE = (168, 144, 96, 255)
PLANK = (156, 116, 76, 255)
PLANK_SHADE = (120, 88, 58, 255)
CAP = (184, 148, 66, 255)  # ochre
CAP_RIM = (136, 128, 60, 255)  # olive
CAP_SHADE = (140, 108, 48, 255)
GILLS = (110, 88, 60, 255)
STALK = (230, 220, 190, 255)
STALK_SHADE = (198, 184, 150, 255)
VENT = (58, 40, 34, 255)
SPORE = (216, 228, 132, 255)
SPORE_SHADE = (178, 196, 100, 255)


def _wrap(w, draw_fn):
    """Draws a feature at -w, 0 and +w, so a tile repeats without a seam."""
    for off in (-w, 0, w):
        draw_fn(off)


def _gradient_body(w, h, top, bottom, wobble=0.0, period=40.0):
    """An opaque w x h block shading from `top` to `bottom`, with faint bands."""
    body = Image.new("RGBA", (w, h))
    px = body.load()
    for y in range(h):
        t = y / max(1, h - 1)
        for x in range(w):
            band = wobble * math.sin(2 * math.pi * (y / period + 0.3 * math.sin(2 * math.pi * x / w * 2)))
            c = tuple(max(0, min(255, int((top[k] + (bottom[k] - top[k]) * t) * (1 + band)))) for k in range(3))
            px[x, y] = c + (255,)
    return body


# --- The ground tiles: 448 x 676, the walk line at row 194, seamless at 448 ---

GW, GH, LINE = 448, 676, 194


def draw_env_forest_ground_tile(asset):
    rng = random.Random(301)
    img = blank(GW, GH)
    body = _gradient_body(GW, GH - LINE, (92, 70, 50), (48, 36, 28), wobble=0.035, period=52)
    img.paste(body.resize((GW * S, (GH - LINE) * S), Image.Resampling.NEAREST), (0, LINE * S))
    d = ImageDraw.Draw(img)
    # roots winding through the loam
    for _ in range(6):
        x0 = rng.uniform(0, GW)
        y0 = rng.uniform(LINE + 30, GH - 120)
        pts = [(x0, y0)]
        for _ in range(5):
            pts.append((pts[-1][0] + rng.uniform(-30, 30), pts[-1][1] + rng.uniform(12, 30)))
        wdt = rng.uniform(4, 8)
        k = 1.0 - 0.45 * (y0 - LINE) / (GH - LINE)
        col = tuple(int(c * k) for c in (132, 100, 70)) + (255,)

        def root(off, pts=pts, wdt=wdt, col=col):
            p = [(x + off, y) for x, y in pts]
            part(img, line_mask(GW, GH, p, wdt), col, None, outline=1.4)
        _wrap(GW, root)
    # small stones
    for _ in range(12):
        x = rng.uniform(0, GW)
        y = rng.uniform(LINE + 50, GH - 20)
        r = rng.uniform(5, 12)
        k = 1.0 - 0.45 * (y - LINE) / (GH - LINE)

        def stone(off, x=x, y=y, r=r, k=k):
            m = ellipse_mask(GW, GH, (x + off - r, y - r * 0.7, x + off + r, y + r * 0.7))
            part(img, m, tuple(int(c * k) for c in (128, 118, 100)) + (255,),
                 tuple(int(c * k) for c in (96, 88, 74)) + (255,), light=(-1, -1), shade_depth=2, outline=1.2)
        _wrap(GW, stone)
    # the moss band, a straight top edge on the walk line
    d.rectangle(box((0, LINE, GW, LINE + 22)), fill=MOSS)
    d.rectangle(box((0, LINE + 14, GW, LINE + 22)), fill=MOSS_SHADE)
    d.line(sc([(0, LINE), (GW, LINE)]), fill=(56, 80, 40, 255), width=int(2 * S))
    for i in range(0, GW, 8):  # its ragged lower edge into the loam
        y = LINE + 22 + 4 * math.sin(2 * math.pi * i / GW * 9)
        d.ellipse(box((i - 5, y - 4, i + 5, y + 4)), fill=MOSS_SHADE)
    # leaf litter and fern tufts above the line, none higher than row 150
    for _ in range(10):
        x = rng.uniform(0, GW)
        col = rng.choice([(150, 112, 60, 255), (170, 128, 64, 255), (124, 140, 66, 255)])
        ang = rng.uniform(-0.5, 0.5)

        def leaf(off, x=x, col=col, ang=ang):
            cx, cy = x + off, LINE - 3
            pts = [(cx - 9 * math.cos(ang), cy - 9 * math.sin(ang) + 2), (cx, cy - 5),
                   (cx + 9 * math.cos(ang), cy + 9 * math.sin(ang) + 2), (cx, cy + 2)]
            part(img, poly_mask(GW, GH, pts), col, None, outline=1)
        _wrap(GW, leaf)
    for _ in range(5):
        x = rng.uniform(0, GW)
        hgt = rng.uniform(22, 40)

        def fern(off, x=x, hgt=hgt):
            for k in (-1, 0, 1):
                tip = (x + off + k * hgt * 0.45, LINE - hgt * (1 - 0.25 * abs(k)))
                part(img, line_mask(GW, GH, [(x + off, LINE + 2), ((x + off + tip[0]) / 2, (LINE + tip[1]) / 2 - 4), tip],
                                    3), MOSS_LIGHT, None, outline=1)
        _wrap(GW, fern)
    return down(img, GW, GH)


def draw_env_sand_ground_tile(asset):
    rng = random.Random(302)
    img = blank(GW, GH)
    body = _gradient_body(GW, GH - LINE, (214, 186, 132), (150, 118, 78), wobble=0.03, period=38)
    img.paste(body.resize((GW * S, (GH - LINE) * S), Image.Resampling.NEAREST), (0, LINE * S))
    d = ImageDraw.Draw(img)
    # buried pebbles and layered streaks
    for _ in range(10):
        x = rng.uniform(0, GW)
        y = rng.uniform(LINE + 40, GH - 20)
        r = rng.uniform(4, 9)
        k = 1.0 - 0.3 * (y - LINE) / (GH - LINE)

        def pebble(off, x=x, y=y, r=r, k=k):
            m = ellipse_mask(GW, GH, (x + off - r, y - r * 0.7, x + off + r, y + r * 0.7))
            part(img, m, tuple(int(c * k) for c in (176, 150, 112)) + (255,),
                 tuple(int(c * k) for c in (140, 116, 86)) + (255,), light=(-1, -1), shade_depth=2, outline=1.2)
        _wrap(GW, pebble)
    for row in range(LINE + 60, GH - 20, 70):
        y = row + rng.uniform(-10, 10)
        k = 1.0 - 0.3 * (y - LINE) / (GH - LINE)
        col = tuple(int(c * k) for c in (188, 158, 106)) + (255,)
        pts = [(x, y + 5 * math.sin(2 * math.pi * x / GW * 3 + row)) for x in range(-8, GW + 9, 16)]
        d.line(sc(pts), fill=col, width=int(2 * S), joint="curve")
    # the sand's top: a straight edge on the walk line, a pale band, then ripples
    d.rectangle(box((0, LINE, GW, LINE + 20)), fill=SAND)
    d.rectangle(box((0, LINE + 13, GW, LINE + 20)), fill=SAND_SHADE)
    d.line(sc([(0, LINE), (GW, LINE)]), fill=(170, 140, 92, 255), width=int(2 * S))
    for k in range(3):
        y = LINE + 5 + k * 4
        pts = [(x, y + 1.5 * math.sin(2 * math.pi * x / GW * 6 + k)) for x in range(-8, GW + 9, 8)]
        d.line(sc(pts), fill=SAND_SHADE, width=int(1.2 * S), joint="curve")
    # low drifts and a few dry grass tufts above the line, none higher than row 150
    for _ in range(4):
        x = rng.uniform(0, GW)
        w = rng.uniform(60, 120)
        h = rng.uniform(6, 14)

        def drift(off, x=x, w=w, h=h):
            m = clip(ellipse_mask(GW, GH, (x + off - w / 2, LINE - h, x + off + w / 2, LINE + h)), (0, 0, GW, LINE + 1))
            part(img, m, (232, 210, 160, 255), None, outline=0)
        _wrap(GW, drift)
    for _ in range(4):
        x = rng.uniform(0, GW)
        hgt = rng.uniform(16, 30)

        def tuft(off, x=x, hgt=hgt):
            for k in (-1, -0.4, 0.3, 1):
                tip = (x + off + k * hgt * 0.5, LINE - hgt * (1 - 0.2 * abs(k)))
                part(img, line_mask(GW, GH, [(x + off, LINE + 1), tip], 2), (164, 158, 88, 255), None, outline=0.8)
        _wrap(GW, tuft)
    return down(img, GW, GH)


# --- The quicksand's front: 448 x 512, the walk line at row 32, seamless ---

QW, QH, QLINE = 448, 512, 32


def draw_env_quicksand_tile(asset):
    rng = random.Random(303)
    img = blank(QW, QH)
    body = _gradient_body(QW, QH - QLINE, (176, 146, 96), (96, 74, 48), wobble=0.02, period=30)
    img.paste(body.resize((QW * S, (QH - QLINE) * S), Image.Resampling.NEAREST), (0, QLINE * S))
    d = ImageDraw.Draw(img)
    # swirls: concentric arcs, the sand slowly turning
    for _ in range(9):
        x = rng.uniform(0, QW)
        y = rng.uniform(QLINE + 40, QH - 60)
        k = 1.0 - 0.4 * (y - QLINE) / (QH - QLINE)
        col = tuple(int(c * k) for c in (140, 112, 70)) + (255,)
        start = rng.uniform(0, 360)

        def swirl(off, x=x, y=y, col=col, start=start):
            for i, r in enumerate((10, 20, 30)):
                d.arc(box((x + off - r, y - r * 0.55, x + off + r, y + r * 0.55)), start + i * 40,
                      start + i * 40 + 230, fill=col, width=int(2.2 * S))
        _wrap(QW, swirl)
    # the rippled lip, rising up to 16 px above the walk line, opaque below it
    lip = [(0, QLINE + 12)]
    for x in range(0, QW + 1, 4):
        lip.append((x, QLINE - 6 - 6 * (0.5 + 0.5 * math.sin(2 * math.pi * x / QW * 5))
                    - 3 * math.sin(2 * math.pi * x / QW * 11)))
    lip.append((QW, QLINE + 12))
    part(img, poly_mask(QW, QH, lip), WET, WET_SHADE, light=(0, -1), shade_depth=5, outline=0)
    for k in range(3):
        y = QLINE + 4 + k * 7
        pts = [(x, y + 2 * math.sin(2 * math.pi * x / QW * 7 + k * 1.3)) for x in range(-8, QW + 9, 8)]
        d.line(sc(pts), fill=WET_SHADE, width=int(1.6 * S), joint="curve")
    d.line(sc([(x, QLINE - 6 - 6 * (0.5 + 0.5 * math.sin(2 * math.pi * x / QW * 5))
                - 3 * math.sin(2 * math.pi * x / QW * 11)) for x in range(0, QW + 1, 4)]),
           fill=(120, 94, 60, 255), width=int(2 * S), joint="curve")
    return down(img, QW, QH)


# --- The fallen log: 512 x 400; its box's top-left at (16, 32), 480 x 360 ---

def draw_env_fallen_log(asset):
    W, H = 512, 400
    rng = random.Random(304)
    img = blank(W, H)
    top, bottom, left, right = 32, 392, 16, 496
    # the trunk: a thick section seen from the side, its broken left end ragged
    pts = [(left + 10, top), (right - 20, top), (right - 4, top + 30), (right, (top + bottom) / 2),
           (right - 4, bottom - 30), (right - 20, bottom)]
    y = bottom
    while y > top:
        pts.append((left + rng.uniform(-6, 14), y))
        y -= rng.uniform(26, 44)
    part(img, poly_mask(W, H, pts), BARK, BARK_SHADE, light=(-1, -1), shade_depth=26, outline=3)
    d = ImageDraw.Draw(img)
    # bark ridges along the trunk
    for i in range(9):
        y0 = top + 36 + i * 38 + rng.uniform(-6, 6)
        x0 = left + rng.uniform(20, 60)
        x1 = right - rng.uniform(30, 70)
        pts = [(x, y0 + 4 * math.sin(x / 37.0 + i)) for x in range(int(x0), int(x1), 12)]
        d.line(sc(pts), fill=BARK_DARK, width=int(rng.uniform(2.5, 4) * S), joint="curve")
    # a knot hole
    part(img, ellipse_mask(W, H, (300, 220, 344, 252)), BARK_DARK, None, outline=2.5)
    part(img, ellipse_mask(W, H, (308, 226, 336, 246)), (40, 30, 24, 255), None, outline=0)
    # the cut end on the right: pale wood with rings
    end = ellipse_mask(W, H, (right - 58, top + 8, right + 6, bottom - 8))
    end = clip(end, (right - 30, 0, W, H))
    part(img, end, WOOD_CUT, (170, 136, 92, 255), light=(-1, 0), shade_depth=6, outline=2.5)
    for r in (8, 16, 24):
        d.arc(box((right - 12 - r * 0.45, (top + bottom) / 2 - r * 6, right - 12 + r * 0.45, (top + bottom) / 2 + r * 6)),
              -70, 70, fill=(150, 116, 76, 255), width=int(1.6 * S))
    # moss over the top: its top edge from row 16 to 26, so Rudy stands in it
    moss = [(left + 4, top + 26)]
    x = left + 4
    while x < right - 16:
        x = min(right - 16, x + rng.uniform(14, 26))
        moss.append((x, top - rng.uniform(4, 14)))
    moss += [(right - 10, top + 20), (right - 24, top + 34)]
    x = right - 24
    while x > left + 6:
        x -= rng.uniform(18, 34)
        moss.append((max(left + 6, x), top + rng.uniform(22, 40)))
    part(img, poly_mask(W, H, moss), MOSS, MOSS_SHADE, light=(0, -1), shade_depth=6, outline=2)
    for _ in range(14):
        x = rng.uniform(left + 20, right - 30)
        y = rng.uniform(top - 4, top + 10)
        r = rng.uniform(2, 4)
        d.ellipse(box((x - r, y - r, x + r, y + r)), fill=MOSS_LIGHT)
    # grass at its foot
    for _ in range(10):
        x = rng.uniform(left, right)
        hgt = rng.uniform(10, 22)
        part(img, line_mask(W, H, [(x, H - 4), (x + rng.uniform(-6, 6), H - 4 - hgt)], 2.4), MOSS_LIGHT, None,
             outline=0.8)
    return down(img, W, H)


# --- The canopy branch: 1024 x 128; its box's top-left at (32, 16), 960 x 64 ---

def draw_env_canopy_branch(asset):
    W, H = 1024, 128
    rng = random.Random(305)
    img = blank(W, H)
    top, low = 16, 80
    # leaves hanging below, behind the branch
    for _ in range(26):
        x = rng.uniform(40, W - 50)
        y = rng.uniform(70, 112)
        r = rng.uniform(8, 15)
        ang = rng.uniform(-0.6, 0.6)
        pts = [(x, y - r), (x + r * 0.6 + ang * 4, y), (x, y + r), (x - r * 0.6 + ang * 4, y)]
        part(img, poly_mask(W, H, pts), rng.choice([LEAF, LEAF_SHADE, MOSS]), None, outline=1.4)
    # the branch: flat on top, a broken stub on the left, tapering at the right
    pts = [(14, top + 6), (40, top), (W - 70, top), (W - 20, top + 14), (W - 4, top + 30), (W - 24, top + 40),
           (W - 80, low - 6), (60, low), (30, low - 8), (8, low - 20), (20, top + 30)]
    part(img, poly_mask(W, H, pts), BARK, BARK_SHADE, light=(-1, -1), shade_depth=14, outline=3)
    d = ImageDraw.Draw(img)
    for i in range(3):
        y0 = top + 18 + i * 16
        pts = [(x, y0 + 3 * math.sin(x / 41.0 + i * 2)) for x in range(60, W - 90, 14)]
        d.line(sc(pts), fill=BARK_DARK, width=int(2.6 * S), joint="curve")
    # the broken stub's pale end
    part(img, ellipse_mask(W, H, (4, top + 10, 26, low - 10)), WOOD_CUT, None, outline=2)
    # moss on top: its top edge between rows 8 and 16
    moss = [(36, top + 12)]
    x = 36
    while x < W - 70:
        x = min(W - 70, x + rng.uniform(16, 30))
        moss.append((x, top - rng.uniform(2, 8)))
    moss += [(W - 64, top + 10)]
    x = W - 64
    while x > 40:
        x -= rng.uniform(22, 40)
        moss.append((max(40, x), top + rng.uniform(8, 14)))
    part(img, poly_mask(W, H, moss), MOSS, MOSS_SHADE, light=(0, -1), shade_depth=4, outline=2)
    # a few leaves in front
    for _ in range(8):
        x = rng.uniform(60, W - 100)
        y = rng.uniform(low - 6, low + 20)
        r = rng.uniform(7, 11)
        pts = [(x, y - r), (x + r * 0.6, y), (x, y + r), (x - r * 0.6, y)]
        part(img, poly_mask(W, H, pts), LEAF, LEAF_SHADE, light=(-1, -1), shade_depth=2, outline=1.4)
    return down(img, W, H)


# --- The vine plank: 384 x 96; its box's top centre at (192, 16), 320 x 48 ---

def draw_env_vine_plank(asset):
    W, H = 384, 96
    img = blank(W, H)
    top, low = 16, 64
    # three boards, side by side
    for x0, x1 in ((32, 136), (136, 248), (248, 352)):
        m = mask(W, H)
        ImageDraw.Draw(m).rounded_rectangle(box((x0 + 1, top, x1 - 1, low)), radius=5 * S, fill=255)
        part(img, m, PLANK, PLANK_SHADE, light=(0, -1), shade_depth=12, outline=2.5)
    d = ImageDraw.Draw(img)
    for x0, x1 in ((32, 136), (136, 248), (248, 352)):  # wood grain
        for k in range(2):
            y = top + 14 + k * 14
            d.line(sc([(x0 + 10, y), ((x0 + x1) / 2, y + 2), (x1 - 10, y)]), fill=PLANK_SHADE, width=int(1.6 * S),
                   joint="curve")
    # rope lashings where the vines tie on, at +-128 from the centre
    for cx in (64, 320):
        for k in range(3):
            part(img, line_mask(W, H, [(cx - 12 + k * 9, top - 4), (cx - 6 + k * 9, low + 4)], 4), ROPE, ROPE_SHADE,
                 light=(-1, 0), shade_depth=1.5, outline=1.4)
        part(img, ellipse_mask(W, H, (cx - 10, 0, cx + 10, top + 4)), ROPE, ROPE_SHADE, light=(-1, -1),
             shade_depth=3, outline=1.6)
    # a few leaves of vine curling round the knots
    for cx, s in ((64, -1), (320, 1)):
        pts = [(cx + s * 12, top + 4), (cx + s * 26, top + 12), (cx + s * 18, top + 22)]
        part(img, poly_mask(W, H, pts), LEAF, LEAF_SHADE, light=(-1, -1), shade_depth=2, outline=1.4)
    return down(img, W, H)


# --- One vine: 32 x 544; its top centre at (16, 8), 520 px to the plank ---

def draw_env_vine(asset):
    W, H = 32, 544
    rng = random.Random(306)
    img = blank(W, H)
    # two strands twisted round each other
    for phase, col, sh in ((0.0, VINE_GREEN, VINE_SHADE), (math.pi, (96, 140, 64, 255), VINE_SHADE)):
        pts = [(16 + 5 * math.sin(2 * math.pi * y / 70 + phase), y) for y in range(8, 537, 6)]
        part(img, line_mask(W, H, pts, 5), col, sh, light=(-1, 0), shade_depth=1.6, outline=1.6)
    # a few small leaves along it
    for _ in range(7):
        y = rng.uniform(30, 510)
        s = rng.choice((-1, 1))
        pts = [(16, y), (16 + s * 13, y + 4), (16 + s * 8, y + 12)]
        part(img, poly_mask(W, H, pts), LEAF, LEAF_SHADE, light=(-1, -1), shade_depth=2, outline=1.2)
    return down(img, W, H)


# --- The mushroom: 300 x 300, its feet at row 288, facing right ---

MW, MH, FEET, MX = 300, 300, 288, 150


def _mushroom(img, cap_rx, cap_top, cap_rim, vent):
    """A rooted mushroom: root flare, a squat stalk with a face, gills and a
    ridged cap. vent: "open" (resting), "pucker" (swelling) or "burst" (puffing).
    The vent is at row 168, 60 game px above the feet, by where the spore leaves."""
    rng = random.Random(307)
    stalk_top = cap_rim - 4
    # the root flare
    for dx in (-64, -34, 36, 66):
        part(img, line_mask(MW, MH, [(MX + dx * 0.55, FEET - 8), (MX + dx, FEET - 1)], 7), STALK_SHADE, None,
             outline=2)
    # the stalk: squat and wide, a little narrower at the top
    stalk = [(MX - 48, FEET - 2), (MX - 38, stalk_top), (MX + 38, stalk_top), (MX + 48, FEET - 2)]
    part(img, poly_mask(MW, MH, stalk), STALK, STALK_SHADE, light=(-1, -1), shade_depth=12, outline=3)
    # the gills: a dark band under the rim
    gills = ellipse_mask(MW, MH, (MX - cap_rx + 12, cap_rim - 14, MX + cap_rx - 12, cap_rim + 7))
    part(img, gills, GILLS, None, outline=2.5)
    d = ImageDraw.Draw(img)
    for k in range(-5, 6):
        gx = MX + k * (cap_rx - 22) / 6
        d.line(sc([(gx, cap_rim - 4), (gx * 0.9 + MX * 0.1, cap_rim + 4)]), fill=(84, 66, 46, 255),
               width=int(1.4 * S))
    # the cap: a broad dome, ochre on top and olive at the rim, with ridges
    cap = clip(ellipse_mask(MW, MH, (MX - cap_rx, cap_top, MX + cap_rx, 2 * cap_rim - cap_top)), (0, 0, MW, cap_rim + 2))
    part(img, cap, CAP, CAP_SHADE, light=(-1, -1), shade_depth=14, outline=3)
    rim = ImageChops.multiply(cap, clip(mask(MW, MH).point(lambda v: 255), (0, cap_rim - 16, MW, MH)))
    fill(img, rim, CAP_RIM)
    d = ImageDraw.Draw(img)
    d.line(sc([(MX - cap_rx + 6, cap_rim), (MX + cap_rx - 6, cap_rim)]), fill=OUTLINE, width=int(3 * S))
    for k in (-3, -2, -1, 0, 1, 2, 3):  # radial ridges, so the swell reads as a shape
        bx = MX + k * cap_rx / 4.2
        tx = MX + k * cap_rx / 9
        ty = cap_top + (cap_rim - cap_top) * (0.18 + 0.05 * abs(k))
        d.line(sc([(tx, ty), (bx, cap_rim - 4)]), fill=CAP_SHADE, width=int(2.2 * S))
    # a highlight on the dome
    d.arc(box((MX - cap_rx * 0.7, cap_top + 8, MX + cap_rx * 0.2, cap_top + (cap_rim - cap_top) * 1.4)), 200, 250,
          fill=(226, 196, 120, 255), width=int(4 * S))
    # the face, turned to the right: two narrow slanted eye slits under the rim, the vent below
    ey = cap_rim + 16
    for ex in (MX - 6, MX + 20):
        d.polygon(sc([(ex - 8, ey - 2), (ex + 8, ey - 5), (ex + 7, ey + 1), (ex - 7, ey + 3)]), fill=VENT)
    vx, vy = MX + 24, 168
    if vent == "open":
        part(img, ellipse_mask(MW, MH, (vx - 8, vy - 7, vx + 8, vy + 7)), VENT, None, outline=2)
    elif vent == "pucker":
        part(img, ellipse_mask(MW, MH, (vx - 12, vy - 11, vx + 12, vy + 11)), STALK_SHADE, None, outline=2.5)
        part(img, ellipse_mask(MW, MH, (vx - 4, vy - 4, vx + 4, vy + 4)), VENT, None, outline=1)
    else:  # burst: the vent wide open and a cloud of spore dust in front of it
        part(img, ellipse_mask(MW, MH, (vx - 10, vy - 12, vx + 12, vy + 12)), VENT, None, outline=2)
        for _ in range(9):
            x = rng.uniform(vx + 22, vx + 84)
            y = vy + rng.uniform(-22, 22)
            r = rng.uniform(5, 11) * (1 - (x - vx - 22) / 120)
            part(img, ellipse_mask(MW, MH, (x - r, y - r, x + r, y + r)), SPORE, SPORE_SHADE, light=(-1, -1),
                 shade_depth=2, outline=1.4)


def draw_enemy_mushroom_idle(asset):
    img = blank(MW, MH)
    _mushroom(img, cap_rx=96, cap_top=66, cap_rim=134, vent="open")
    return down(img, MW, MH)


def draw_enemy_mushroom_swell(asset):
    # the tell: the cap visibly larger and rounder, the vent puckered
    img = blank(MW, MH)
    _mushroom(img, cap_rx=120, cap_top=20, cap_rim=136, vent="pucker")
    return down(img, MW, MH)


def draw_enemy_mushroom_puff(asset):
    # the cap squeezed down flat, the burst at the vent
    img = blank(MW, MH)
    _mushroom(img, cap_rx=104, cap_top=96, cap_rim=138, vent="burst")
    return down(img, MW, MH)


def draw_enemy_mushroom_squash(asset):
    img = blank(MW, MH)
    # the stalk squashed short and wide, the cap collapsed onto it
    stalk = [(MX - 56, FEET), (MX - 46, FEET - 34), (MX + 46, FEET - 34), (MX + 56, FEET)]
    part(img, poly_mask(MW, MH, stalk), STALK, STALK_SHADE, light=(-1, -1), shade_depth=8, outline=3)
    cap = clip(ellipse_mask(MW, MH, (MX - 118, 214, MX + 118, 298)), (0, 0, MW, 262))
    part(img, cap, CAP, CAP_SHADE, light=(-1, -1), shade_depth=8, outline=3)
    rim = ImageChops.multiply(cap, clip(mask(MW, MH).point(lambda v: 255), (0, 248, MW, MH)))
    fill(img, rim, CAP_RIM)
    d = ImageDraw.Draw(img)
    d.line(sc([(MX - 112, 262), (MX + 112, 262)]), fill=OUTLINE, width=int(3 * S))
    for k in (-2, -1, 0, 1, 2):
        d.line(sc([(MX + k * 20, 228), (MX + k * 46, 258)]), fill=CAP_SHADE, width=int(2 * S))
    # eyes shut: two short curves on the squashed stalk
    for ex in (MX + 4, MX + 26):
        d.arc(box((ex - 7, 266, ex + 7, 278)), 200, 340, fill=OUTLINE, width=int(2.2 * S))
    # a puff of spent spores
    rng = random.Random(308)
    for _ in range(6):
        x = MX + rng.uniform(-90, 90)
        y = rng.uniform(190, 214)
        r = rng.uniform(4, 8)
        part(img, ellipse_mask(MW, MH, (x - r, y - r, x + r, y + r)), SPORE, None, outline=1.2)
    return down(img, MW, MH)


# --- The spore: 80 x 80, its centre at (40, 40), flying right ---

def draw_prop_spore(asset):
    W, H = 80, 80
    rng = random.Random(309)
    img = blank(W, H)
    # a faint trail behind it
    for x, r, a in ((6, 4, 90), (14, 5, 130), (22, 6, 170)):
        part(img, ellipse_mask(W, H, (x - r, 40 - r + (x % 7) - 3, x + r, 40 + r + (x % 7) - 3)),
             SPORE[:3] + (a,), None, outline=0)
    # the puffball: a bumpy round body, 28 px across its box
    pts = []
    for i in range(18):
        ang = 2 * math.pi * i / 18
        r = 26 + (4 if i % 2 == 0 else 0) + rng.uniform(-1.5, 1.5)
        pts.append((44 + math.cos(ang) * r * 0.95, 40 + math.sin(ang) * r))
    part(img, poly_mask(W, H, pts), SPORE, SPORE_SHADE, light=(-1, -1), shade_depth=7, outline=2.5)
    d = ImageDraw.Draw(img)
    for _ in range(7):  # darker specks
        ang = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(0, 16)
        x, y = 44 + math.cos(ang) * rr, 40 + math.sin(ang) * rr
        d.ellipse(box((x - 2, y - 2, x + 2, y + 2)), fill=(150, 164, 82, 255))
    d.arc(box((28, 22, 56, 50)), 200, 260, fill=(244, 248, 200, 255), width=int(3 * S))
    return down(img, W, H)


# --- The sky: 1920 x 1080, opaque ---

def draw_env_giant_wood_sky(asset):
    W, H = 1920, 1080
    rng = random.Random(310)
    sky = Image.new("RGB", (W, H))
    px = sky.load()
    # green shade above, lit mist in the band behind Rudy, dark loam below the walk line
    stops = [(0, (40, 62, 40)), (240, (88, 118, 80)), (480, (170, 192, 154)), (700, (196, 212, 176)),
             (840, (186, 200, 164)), (880, (78, 78, 58)), (1080, (38, 36, 28))]
    for y in range(H):
        for i in range(len(stops) - 1):
            if stops[i][0] <= y <= stops[i + 1][0]:
                (y0, c0), (y1, c1) = stops[i], stops[i + 1]
                t = (y - y0) / (y1 - y0)
                t = t * t * (3 - 2 * t)
                c = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3))
                break
        for x in range(W):
            px[x, y] = c
    sky = sky.convert("RGBA")

    def layer():
        return Image.new("RGBA", (W, H), (0, 0, 0, 0))

    def trunks(xs, tone, blur_r, seed, base=860):
        r = random.Random(seed)
        lay = layer()
        ld = ImageDraw.Draw(lay)
        for x, wdt in xs:
            flare = wdt * 0.35
            pts = [(x - wdt / 2 - flare, base), (x - wdt / 2, base - 90), (x - wdt / 2 + r.uniform(-6, 6), -10),
                   (x + wdt / 2 + r.uniform(-6, 6), -10), (x + wdt / 2, base - 90), (x + wdt / 2 + flare, base)]
            ld.polygon(pts, fill=tone)
            for k in range(4):  # faint bark lines
                bx = x - wdt / 2 + wdt * (k + 0.5) / 4
                ld.line([(bx, 0), (bx + r.uniform(-4, 4), base - 60)], fill=tuple(int(c * 0.9) for c in tone[:3])
                        + (tone[3],), width=2)
        # the mist swallows their bases
        fade = Image.new("L", (W, H), 0)
        fd = ImageDraw.Draw(fade)
        for yy in range(H):
            fd.line([(0, yy), (W, yy)], fill=255 if yy < 560 else max(60, int(255 * (1 - (yy - 560) / 380))))
        lay.putalpha(ImageChops.multiply(lay.getchannel("A"), fade))
        return blur(lay, blur_r)

    # far trunks, pale in the mist, then nearer ones, darker; all far apart
    sky = Image.alpha_composite(sky, trunks([(160, 90), (620, 120), (1060, 80), (1500, 110), (1850, 90)],
                                            (132, 150, 120, 150), 3, 1))
    sky = Image.alpha_composite(sky, trunks([(380, 150), (1280, 170)], (96, 106, 82, 200), 1.5, 2))
    # the canopy: dark leaf masses, only in the top quarter
    canopy = layer()
    cd = ImageDraw.Draw(canopy)
    for _ in range(90):
        x = rng.uniform(-60, W + 60)
        y = rng.uniform(-40, 200)
        r = rng.uniform(40, 110)
        cd.ellipse((x - r, y - r * 0.6, x + r, y + r * 0.6), fill=rng.choice([(30, 50, 32, 235), (42, 66, 40, 225),
                                                                            (52, 78, 46, 210)]))
    canopy = blur(canopy, 4)
    sky = Image.alpha_composite(sky, canopy)
    # shafts of light falling from the upper left
    shafts = layer()
    sd = ImageDraw.Draw(shafts)
    for x0, wdt, a in ((240, 90, 46), (700, 140, 40), (1120, 70, 50), (1540, 120, 36)):
        sd.polygon([(x0, 120), (x0 + wdt, 120), (x0 + wdt + 320, 860), (x0 + 320, 860)], fill=(246, 240, 190, a))
    sky = Image.alpha_composite(sky, blur(shafts, 22))
    # motes drifting in the light
    motes = layer()
    md = ImageDraw.Draw(motes)
    for _ in range(60):
        x = rng.uniform(0, W)
        y = rng.uniform(200, 760)
        r = rng.uniform(1.2, 2.4)
        md.ellipse((x - r, y - r, x + r, y + r), fill=(250, 246, 210, int(rng.uniform(90, 170))))
    sky = Image.alpha_composite(sky, blur(motes, 0.6))
    # fine grain
    noise = Image.frombytes("L", (W, H), bytes(125 + (b % 7) for b in rng.randbytes(W * H)))
    r_, g_, b_, a_ = sky.split()
    r_, g_, b_ = (ImageChops.add(c, noise, 1.0, -128) for c in (r_, g_, b_))
    return Image.merge("RGBA", (r_, g_, b_, a_))
