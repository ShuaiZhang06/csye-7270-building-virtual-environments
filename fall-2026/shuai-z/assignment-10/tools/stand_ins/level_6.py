"""Level 6, Ambervale, after: one stand-in drawing per row of
game/content/level_6/art/placeholders.json (CHANGE-BRIEF.md, Revision 19,
R19.2, the art table; Revision 7, R7.3).

Run through the driver, never on its own:

    python3 tools/draw_stand_ins.py level_6

Each draw_ function returns its row's image, RGBA, at the row's texture size,
with the row's origin where the scene's Sprite2D offset points. The looks
follow the GDD (../assignment-8/pitch/GDD.md:226, :252, :282, :293-295):
overcast, lit from below by the crater's amber glow; bare earth, stubble and
amber crystal; grief, then hope. Rudy's outline reads 6.80 against the sky and
6.84 against amber, and earth is the weak colour (3.09), so the earth stays the
ground under his feet and the sky behind him stays a calm, middling grey. The
tells are brightness: Voss's CAST frame is his LAND and HOVER robes with the
embroidery and hands lit (GDD :295). No image prompts exist for this level.
Names starting with "_" are helpers for these drawings. Characters are drawn
facing right; the game mirrors them (flip_h) when they face left.

Drawn by Claude Code (Claude Opus 5.5) in the Level 6 session, 2026-12-19.
My own images replace these files later, under the same names.
"""
import math
import random

from PIL import Image, ImageChops, ImageDraw

from draw_stand_ins import (S, blank, blur, box, down, ellipse_mask, fill, line_mask, mask, part, poly_mask, sc)

EARTH = (148, 112, 78, 255)  # the walkable earth: the weak colour, under his feet
EARTH_SHADE = (118, 88, 62, 255)
EARTH_DARK = (84, 62, 46, 255)
EARTH_LIGHT = (170, 134, 96, 255)
STRAW = (206, 180, 120, 255)  # wheat stubble
STRAW_SHADE = (168, 140, 88, 255)
ROCK = (82, 68, 64, 255)  # the crater's scorched rock
ROCK_SHADE = (60, 50, 48, 255)
ROCK_LIGHT = (110, 94, 86, 255)
STONE = (134, 126, 120, 255)  # the floating platforms
STONE_SHADE = (104, 96, 92, 255)
STONE_LIGHT = (164, 156, 148, 255)
AMBER = (236, 164, 52, 255)
AMBER_SHADE = (190, 116, 32, 255)
AMBER_LIGHT = (252, 206, 110, 255)
AMBER_CORE = (255, 244, 204, 255)
ROBE = (58, 46, 66, 255)  # Voss's dark robe
ROBE_SHADE = (40, 32, 48, 255)
ROBE_DULL = (70, 64, 72, 255)
SKIN = (216, 200, 184, 255)
SKIN_SHADE = (178, 160, 148, 255)
HAIR = (200, 200, 206, 255)
HAIR_SHADE = (158, 158, 168, 255)
WOOD = (152, 114, 72, 255)
WOOD_SHADE = (114, 84, 54, 255)
ROOT = (98, 72, 52, 255)


def _wrap(w, draw_fn):
    """Draws a feature at -w, 0 and +w, so a tile repeats without a seam."""
    for off in (-w, 0, w):
        draw_fn(off)


def _rect(w, h, x0, y0, x1, y1):
    m = mask(w, h)
    ImageDraw.Draw(m).rectangle(box((x0, y0, x1, y1)), fill=255)
    return m


def _gradient(img, x0, y0, x1, y1, c0, c1):
    """A vertical gradient from c0 at y0 to c1 at y1, painted into img (supersampled)."""
    d = ImageDraw.Draw(img)
    for y in range(int(y0 * S), int(y1 * S)):
        t = (y - y0 * S) / max(1, (y1 - y0) * S)
        c = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3)) + (255,)
        d.line([(x0 * S, y), (x1 * S, y)], fill=c)


def _grain(img, rng, amount=7):
    """Fine grain over an opaque full-size picture."""
    w, h = img.size
    noise = Image.frombytes("L", (w, h), bytes(125 + (b % amount) for b in rng.randbytes(w * h)))
    r_, g_, b_, a_ = img.split()
    r_, g_, b_ = (ImageChops.add(c, noise, 1.0, -128) for c in (r_, g_, b_))
    return Image.merge("RGBA", (r_, g_, b_, a_))


def _glow(img, m, colour, radius, alpha=255):
    """A soft glow of colour where m is set, blurred by radius texture px, composited under nothing: over img."""
    lay = Image.new("RGBA", img.size, colour[:3] + (0,))
    lay.paste(Image.new("RGBA", img.size, colour[:3] + (alpha,)), (0, 0), m)
    return Image.alpha_composite(img, blur(lay, radius * S))


def _crystal(img, w, h, base, tip, half, light=True, glow=True):
    """One faceted amber crystal from its base's middle to its tip, `half` px either side at the base."""
    bx, by = base
    tx, ty = tip
    ang = math.atan2(ty - by, tx - bx)
    nx, ny = -math.sin(ang), math.cos(ang)
    mx, my = bx + (tx - bx) * 0.72, by + (ty - by) * 0.72
    left = [(bx - nx * half, by - ny * half), (mx - nx * half * 0.92, my - ny * half * 0.92), (tx, ty)]
    right = [(tx, ty), (mx + nx * half * 0.92, my + ny * half * 0.92), (bx + nx * half, by + ny * half)]
    whole = poly_mask(w, h, left + right)
    part(img, whole, AMBER, None, outline=2.0)
    fill(img, poly_mask(w, h, [(bx, by), (mx, my), (tx, ty)] + right), AMBER_SHADE)
    if light:
        fill(img, poly_mask(w, h, [left[0], left[1], (tx, ty), (mx - nx * half * 0.2, my - ny * half * 0.2),
                                   (bx - nx * half * 0.3, by - ny * half * 0.3)]), AMBER_LIGHT)
        fill(img, line_mask(w, h, [(bx - nx * half * 0.55, by - ny * half * 0.55),
                                   (mx - nx * half * 0.5, my - ny * half * 0.5)], max(1.5, half * 0.16)), AMBER_CORE)
    return whole


# --- The sky: 1920 x 1080, opaque; the band behind Rudy (y 380-840) stays calm and middling ---

SKY_STOPS = [(0, (118, 118, 128)), (380, (166, 164, 168)), (640, (184, 182, 184)), (820, (196, 190, 184)),
             (858, (220, 194, 152)), (880, (168, 140, 108)), (1080, (118, 94, 74))]


def draw_env_ambervale_sky(asset):
    W, H = 1920, 1080
    rng = random.Random(600)
    sky = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(sky)
    for y in range(H):
        for (y0, c0), (y1, c1) in zip(SKY_STOPS, SKY_STOPS[1:]):
            if y0 <= y <= y1:
                t = (y - y0) / (y1 - y0)
                c = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3))
                break
        d.line([(0, y), (W, y)], fill=c + (255,))
    # a low overcast: soft darker banks of cloud in the top third, none in Rudy's band
    clouds = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(clouds)
    for _ in range(46):
        cx, cy = rng.uniform(-100, W + 100), rng.uniform(-40, 330)
        rw, rh = rng.uniform(140, 380), rng.uniform(30, 80)
        tone = int(rng.uniform(96, 128))
        cd.ellipse((cx - rw, cy - rh, cx + rw, cy + rh), fill=(tone, tone, tone + 8, int(rng.uniform(70, 130))))
    sky = Image.alpha_composite(sky, blur(clouds, 26))
    # the crater's amber glow, low on the horizon, warming the cloud bases a little
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((300, 780, 1700, 940), fill=(246, 176, 80, 120))
    gd.ellipse((700, 820, 1300, 900), fill=(255, 196, 110, 120))
    sky = Image.alpha_composite(sky, blur(glow, 46))
    # the scarred plain below the horizon (y 862 on): old field lines, then stumps where the village stood
    plain = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(plain)
    y, step = 872.0, 6.0
    while y < H:
        pd.line([(0, y), (W, y)], fill=(104, 82, 64, 150), width=2)
        y += step
        step *= 1.32
    for k in range(-14, 15):  # furrows toward the glow
        x_far = 1000 + k * 40
        x_near = 1000 + k * 260
        pd.line([(x_far, 866), (x_near, H)], fill=(110, 88, 68, 90), width=2)
    for k in range(9):  # scorch marks
        cx, cy = rng.uniform(80, W - 80), rng.uniform(900, 1040)
        rw = rng.uniform(40, 120)
        pd.ellipse((cx - rw, cy - rw * 0.18, cx + rw, cy + rw * 0.18), fill=(70, 54, 44, 110))
    sky = Image.alpha_composite(sky, blur(plain, 1.2))
    marks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(marks)
    for x in (140, 410, 520, 1320, 1580, 1650, 1830):  # tree stumps, small and far
        h = rng.uniform(10, 18)
        md.polygon([(x - 9, 864), (x - 6, 864 - h), (x + 1, 864 - h - 4), (x + 6, 864 - h), (x + 9, 864)],
                   fill=(86, 70, 60, 230))
    for x, h in ((760, 34), (1180, 26)):  # two broken chimneys, all that stands of the houses
        md.polygon([(x - 10, 866), (x - 10, 866 - h), (x - 2, 866 - h + 6), (x + 4, 866 - h - 4), (x + 10, 866 - h),
                    (x + 10, 866)], fill=(98, 84, 76, 230))
    sky = Image.alpha_composite(sky, blur(marks, 0.8))
    return _grain(sky, rng)


# --- The ground tiles: 448 x 676, the walk line at row 194, seamless at 448 ---

GW, GH, LINE = 448, 676, 194


def draw_env_earth_ground_tile(asset):
    rng = random.Random(601)
    img = blank(GW, GH)
    _gradient(img, 0, LINE, GW, GH, EARTH, (72, 54, 42))
    d = ImageDraw.Draw(img)
    for k in range(6):  # old furrows in the soil, wavy
        y0 = LINE + 56 + k * 70
        amp, ph = rng.uniform(3, 7), rng.uniform(0, 2 * math.pi)
        pts = [(x, y0 + amp * math.sin(2 * math.pi * x / GW * 2 + ph)) for x in range(0, GW + 1, 8)]
        d.line(sc(pts), fill=(100, 74, 54, 255), width=int(2 * S))
    for _ in range(8):  # stones and clods
        cx, cy = rng.uniform(0, GW), rng.uniform(LINE + 50, GH - 30)
        rw, rh = rng.uniform(9, 22), rng.uniform(6, 12)

        def stone(off, cx=cx, cy=cy, rw=rw, rh=rh):
            part(img, ellipse_mask(GW, GH, (cx + off - rw, cy - rh, cx + off + rw, cy + rh)), (124, 106, 92, 255),
                 (94, 80, 70, 255), light=(-1, -1), shade_depth=3, outline=1.6)
        _wrap(GW, stone)
    # the crust: tilled topsoil under the walk line, its top straight
    part(img, _rect(GW, GH, -4, LINE, GW + 4, LINE + 28), EARTH_LIGHT, EARTH_SHADE, light=(0, -1), shade_depth=8,
         outline=2.2)
    # wheat stubble standing above the line, in loose rows, none higher than row 150
    for _ in range(44):
        x = rng.uniform(0, GW)
        h = rng.uniform(14, 40)
        lean = rng.uniform(-6, 6)

        def straw(off, x=x, h=h, lean=lean):
            part(img, line_mask(GW, GH, [(x + off, LINE + 4), (x + off + lean, LINE + 4 - h)], 3.2), STRAW,
                 STRAW_SHADE, light=(-1, 0), shade_depth=1.2, outline=1.2)
        _wrap(GW, straw)
    return down(img, GW, GH)


def _vein(rng, y_mid, spread):
    """A wandering line across exactly one tile width, its ends at the same height, so it wraps."""
    pts = [(0, y_mid)]
    y = y_mid
    for x in range(28, GW - 27, 28):
        y = min(max(y + rng.uniform(-spread, spread), LINE + 40), GH - 30)
        pts.append((x, y))
    pts.append((GW, y_mid))
    return pts


def draw_env_crater_ground_tile(asset):
    rng = random.Random(602)
    img = blank(GW, GH)
    _gradient(img, 0, LINE, GW, GH, ROCK, (40, 32, 32))
    d = ImageDraw.Draw(img)
    for _ in range(6):  # dark cracks in the scorched plates
        x, y = rng.uniform(0, GW), rng.uniform(LINE + 40, GH - 40)
        pts = [(x, y)]
        for _k in range(4):
            x, y = x + rng.uniform(-30, 30), y + rng.uniform(10, 34)
            pts.append((x, y))
        for off in (-GW, 0, GW):
            d.line(sc([(px + off, py) for px, py in pts]), fill=(42, 34, 34, 255), width=int(2 * S))
    # amber crystal veins, glowing faintly
    veins = mask(GW, GH)
    cores = mask(GW, GH)
    for y_mid in (LINE + 110, LINE + 260, LINE + 400):
        pts = _vein(rng, y_mid, 18)
        for off in (-GW, 0, GW):
            moved = [(px + off, py) for px, py in pts]
            veins = ImageChops.lighter(veins, line_mask(GW, GH, moved, 7))
            cores = ImageChops.lighter(cores, line_mask(GW, GH, moved, 2.4))
    img = _glow(img, veins, AMBER, 6, 150)
    fill(img, veins, AMBER_SHADE)
    fill(img, cores, AMBER_LIGHT)
    # the crust: a scorched lip with small crystal nubs, its top straight at the walk line
    part(img, _rect(GW, GH, -4, LINE, GW + 4, LINE + 24), ROCK_LIGHT, ROCK_SHADE, light=(0, -1), shade_depth=7,
         outline=2.2)
    for _ in range(5):
        x = rng.uniform(0, GW)
        h = rng.uniform(12, 28)
        lean = rng.uniform(-8, 8)

        def nub(off, x=x, h=h, lean=lean):
            _crystal(img, GW, GH, (x + off, LINE + 6), (x + off + lean, LINE + 6 - h), 5)
        _wrap(GW, nub)
    return down(img, GW, GH)


# --- The dig's ledges: 384 x 128, the walk line at row 16 across the full width ---

LW, LH, LTOP = 384, 128, 16


def _dig_ledge():
    rng = random.Random(603)
    img = blank(LW, LH)
    bottom = [(LW, 62)]
    for x in range(LW - 24, 0, -32):
        bottom.append((x, rng.uniform(72, 106)))
    bottom.append((0, 66))
    slab = poly_mask(LW, LH, [(0, LTOP), (LW, LTOP)] + bottom)
    part(img, slab, EARTH, EARTH_SHADE, light=(-1, -1), shade_depth=6, outline=2.4)
    d = ImageDraw.Draw(img)
    for _ in range(5):  # roots hanging out of the cut earth
        x = rng.uniform(20, LW - 20)
        pts = [(x, 46)]
        y = 46.0
        for _k in range(4):
            x, y = x + rng.uniform(-8, 8), y + rng.uniform(10, 18)
            pts.append((x, min(y, 120)))
        part(img, line_mask(LW, LH, pts, 2.6), ROOT, None, outline=0.8)
    for _ in range(9):  # clods in the cut face
        cx, cy = rng.uniform(16, LW - 16), rng.uniform(46, 70)
        r = rng.uniform(3, 6)
        d.ellipse(box((cx - r, cy - r * 0.7, cx + r, cy + r * 0.7)), fill=EARTH_DARK)
    # the plank laid along the lip: its top is the walk line
    part(img, _rect(LW, LH, 0, LTOP, LW, LTOP + 16), WOOD, WOOD_SHADE, light=(0, -1), shade_depth=4, outline=2.2)
    d = ImageDraw.Draw(img)
    for x in (6, 120, 250, 372):
        d.line(sc([(x, LTOP + 3), (x, LTOP + 13)]), fill=WOOD_SHADE, width=int(1.6 * S))
    for x in (14, 366):
        d.ellipse(box((x - 2, LTOP + 6, x + 2, LTOP + 10)), fill=(70, 66, 66, 255))
    return img


def draw_env_dig_ledge(asset):
    return down(_dig_ledge(), LW, LH)


def draw_env_dig_ledge_cracked(asset):
    img = _dig_ledge()
    rng = random.Random(604)
    for x0 in (96, 196, 300):  # three deep jagged cracks, through the plank and the earth
        pts = [(x0, LTOP)]
        x, y = float(x0), float(LTOP)
        while y < 96:
            x, y = x + rng.uniform(-10, 10), y + rng.uniform(10, 16)
            pts.append((x, y))
        part(img, line_mask(LW, LH, pts, 4.6), (52, 36, 28, 255), None, outline=0)
    for _ in range(9):  # clods falling below
        cx, cy = rng.uniform(40, LW - 40), rng.uniform(104, 124)
        r = rng.uniform(2.5, 5)
        part(img, ellipse_mask(LW, LH, (cx - r, cy - r, cx + r, cy + r)), EARTH, EARTH_SHADE, shade_depth=1.4,
             outline=1.2)
    return down(img, LW, LH)


# --- The arena's floating platforms: 544 x 128; the box from x 32 to 512, its top at row 16 ---

def draw_env_arena_platform(asset):
    W, H = 544, 128
    rng = random.Random(605)
    img = blank(W, H)
    bottom = [(518, 30), (490, 62)]
    for x in range(456, 80, -38):
        bottom.append((x, rng.uniform(70, 100) - 18 * math.cos((x - 272) / 240 * math.pi / 2)))
    bottom += [(56, 64), (26, 30)]
    slab = poly_mask(W, H, [(26, 16), (518, 16)] + bottom)
    part(img, slab, STONE, STONE_SHADE, light=(-1, -1), shade_depth=7, outline=2.4)
    d = ImageDraw.Draw(img)
    for _ in range(6):  # seams in the stone
        x = rng.uniform(60, 480)
        d.line(sc([(x, 22), (x + rng.uniform(-8, 8), rng.uniform(46, 70))]), fill=STONE_SHADE, width=int(1.8 * S))
    part(img, _rect(W, H, 26, 16, 518, 26), STONE_LIGHT, None, outline=0)
    # amber crystal binding it at either end, glowing a little
    bands = mask(W, H)
    for x in (92, 452):
        bands = ImageChops.lighter(bands, poly_mask(W, H, [(x - 14, 10), (x + 14, 10), (x + 10, 92), (x - 10, 92)]))
    img = _glow(img, bands, AMBER, 8, 140)
    for x in (92, 452):
        _crystal(img, W, H, (x, 96), (x + 4, 6), 14)
    for _ in range(7):  # crumbs floating below
        cx, cy = rng.uniform(80, 470), rng.uniform(104, 122)
        r = rng.uniform(2.5, 5)
        part(img, ellipse_mask(W, H, (cx - r, cy - r, cx + r, cy + r)), STONE, STONE_SHADE, shade_depth=1.4,
             outline=1.2)
    return down(img, W, H)


# --- The crystal gate: 192 x 1720; the wall from x 48 to 144, rows 0 to 1680 (the walk line) ---

def draw_env_crystal_gate(asset):
    W, H = 192, 1720
    rng = random.Random(606)
    img = blank(W, H)
    edge_r = [(140 + rng.uniform(-6, 6), y) for y in range(40, 1700, 60)]
    edge_l = [(52 + rng.uniform(-6, 6), y) for y in range(1660, 0, -60)]
    body = poly_mask(W, H, [(70, 0), (122, 0)] + edge_r + [(140, 1700), (52, 1700)] + edge_l)
    img = _glow(img, body, AMBER, 14, 120)
    part(img, body, AMBER, AMBER_SHADE, light=(-1, 0), shade_depth=16, outline=2.6)
    d = ImageDraw.Draw(img)
    for y in range(40, 1680, 90):  # facets across the column
        d.line(sc([(56, y + rng.uniform(-10, 10)), (136, y + rng.uniform(20, 50))]), fill=AMBER_SHADE,
               width=int(2 * S))
    d.line(sc([(76, 20), (72, 1660)]), fill=AMBER_CORE, width=int(3 * S))
    for _ in range(22):  # shards jutting out either side
        y = rng.uniform(60, 1640)
        side = rng.choice((-1, 1))
        root_x = 96 + side * 40
        tip = (96 + side * rng.uniform(70, 92), y - rng.uniform(30, 70))
        _crystal(img, W, H, (root_x, y), tip, rng.uniform(9, 15))
    for _ in range(8):  # rubble at its foot
        cx = rng.uniform(20, 172)
        r = rng.uniform(6, 12)
        part(img, ellipse_mask(W, H, (cx - r, 1690 - r * 0.6, cx + r, 1690 + r * 0.6)), ROCK, ROCK_SHADE,
             shade_depth=2, outline=1.4)
    return down(img, W, H)


# --- The crystal spikes: 1280 x 240; the crater's 640 px line, the tallest tips at row 4, the floor at row 224 ---

def draw_env_crystal_spikes(asset):
    W, H = 1280, 240
    rng = random.Random(607)
    img = blank(W, H)
    x = 10.0
    tall = True
    while x < W - 10:
        half = rng.uniform(16, 26)
        h = 220 if tall else rng.uniform(140, 200)
        lean = rng.uniform(-10, 10)
        _crystal(img, W, H, (x + half, 226), (x + half + lean, 226 - h), half)
        x += half * 1.6
        tall = not tall
    part(img, _rect(W, H, 0, 218, W, 236), AMBER_SHADE, None, outline=2.0)
    return down(img, W, H)


# --- Aldric Voss: 320 x 440, his feet (the hem) at row 424, his box from x 88 to 232, rows 64 to 424 ---

VW, VH, FEET = 320, 440, 424


def _head(img, cx, cy, tilt=0.0, bowed=False, dull=False):
    """His gaunt head facing right, about 46 px wide: grey hair swept back, a long pointed beard."""
    rot = math.radians(tilt)

    def p(x, y):  # a point of the head, turned by tilt about its middle
        return (cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot))

    hair_back = poly_mask(VW, VH, [p(-10, -30), p(-30, -14), p(-34, 20), p(-30, 56), p(-18, 70), p(-8, 30)])
    part(img, hair_back, HAIR, HAIR_SHADE, light=(-1, -1), shade_depth=3, outline=2.0)
    face = poly_mask(VW, VH, [p(-18, -30), p(8, -32), p(20, -18), p(22, -4), p(30, 6), p(22, 10), p(20, 22),
                              p(10, 34), p(-12, 32), p(-20, 6)])
    part(img, face, SKIN, SKIN_SHADE, light=(1, -1), shade_depth=4, outline=2.0)
    beard = poly_mask(VW, VH, [p(-4, 24), p(20, 18), p(18, 40), p(12, 64 if not bowed else 56), p(4, 40)])
    part(img, beard, HAIR, HAIR_SHADE, light=(-1, -1), shade_depth=3, outline=1.8)
    hair_top = poly_mask(VW, VH, [p(-22, -18), p(-10, -36), p(10, -36), p(20, -24), p(4, -26), p(-12, -14)])
    part(img, hair_top, HAIR, HAIR_SHADE, light=(-1, -1), shade_depth=2, outline=1.8)
    d = ImageDraw.Draw(img)
    brow = [p(6, -10), p(20, -8)]
    d.line(sc(brow), fill=(70, 60, 60, 255), width=int(2.4 * S))
    eye = p(14, -2) if not bowed else p(14, 2)
    d.ellipse(box((eye[0] - 2.6, eye[1] - 1.4, eye[0] + 2.6, eye[1] + 1.4)),
              fill=(60, 50, 50, 255) if dull else AMBER_LIGHT)


def _sleeve(img, pts, dull, glow_hand):
    """An arm in a wide sleeve, shoulder to wrist, with an amber cuff and a pale hand beyond it."""
    sx, sy = pts[-2]
    hx, hy = pts[-1]
    part(img, line_mask(VW, VH, pts[:-1], 26), ROBE_DULL if dull else ROBE, ROBE_SHADE, light=(-1, -1),
         shade_depth=5, outline=2.2)
    ang = math.atan2(hy - sy, hx - sx)
    cx, cy = sx + math.cos(ang) * 4, sy + math.sin(ang) * 4
    part(img, ellipse_mask(VW, VH, (cx - 16, cy - 16, cx + 16, cy + 16)), (128, 110, 96, 255) if dull else AMBER,
         None if dull else AMBER_SHADE, shade_depth=3, outline=2.0)
    part(img, ellipse_mask(VW, VH, (hx - 8, hy - 8, hx + 8, hy + 8)), SKIN, SKIN_SHADE, shade_depth=2, outline=1.8)
    if glow_hand:
        fill(img, ellipse_mask(VW, VH, (hx - 4, hy - 4, hx + 4, hy + 4)), AMBER_CORE)


def _robe(img, top_y, dull, bright):
    """The standing robe: high shoulders, widening to a ragged hem that tapers off above the ground."""
    hem = []
    for i, x in enumerate(range(222, 95, -16)):
        hem.append((x, FEET - (0 if i % 2 else 16)))
    robe = poly_mask(VW, VH, [(124, top_y + 12), (196, top_y + 12), (212, top_y + 120), (224, FEET - 20)] + hem +
                     [(96, FEET - 20), (108, top_y + 120)])
    part(img, robe, ROBE_DULL if dull else ROBE, ROBE_SHADE, light=(-1, -1), shade_depth=12, outline=2.6)
    trim = AMBER_LIGHT if bright else (AMBER if not dull else (128, 110, 96, 255))
    band = poly_mask(VW, VH, [(152, top_y + 24), (170, top_y + 24), (176, FEET - 22), (146, FEET - 22)])
    fill(img, band, trim)
    d = ImageDraw.Draw(img)
    for y in range(top_y + 50, FEET - 30, 36):  # chevrons of embroidery down the band
        d.line(sc([(150, y), (161, y + 10), (172, y)]), fill=ROBE_SHADE, width=int(2 * S))
    hem_line = [(x, FEET - (6 if i % 2 else 20)) for i, x in enumerate(range(222, 95, -16))]
    d.line(sc(hem_line), fill=trim, width=int(4 * S), joint="curve")
    collar = poly_mask(VW, VH, [(126, top_y + 16), (136, top_y - 14), (160, top_y + 6), (184, top_y - 14),
                                (194, top_y + 16), (160, top_y + 30)])
    part(img, collar, ROBE_DULL if dull else ROBE, ROBE_SHADE, shade_depth=3, outline=2.2)
    d = ImageDraw.Draw(img)
    d.line(sc([(126, top_y + 16), (136, top_y - 14)]), fill=trim, width=int(3 * S))
    d.line(sc([(194, top_y + 16), (184, top_y - 14)]), fill=trim, width=int(3 * S))


def _upright(arms, bright=False, aura=False):
    """Voss floating upright, facing right. `arms` is (back arm points, front arm points)."""
    img = blank(VW, VH)
    hem_glow = ellipse_mask(VW, VH, (100, FEET - 26, 220, FEET + 10))
    img = _glow(img, hem_glow, AMBER, 10, 200 if bright else 130)
    if aura:
        body = poly_mask(VW, VH, [(120, 70), (200, 70), (232, FEET), (88, FEET)])
        img = _glow(img, body, AMBER_LIGHT, 22, 150)
    back, front = arms
    _sleeve(img, back, False, bright)
    _robe(img, 150, False, bright)
    _head(img, 160, 100)
    _sleeve(img, front, False, bright)
    if bright:
        for hx, hy in (back[-1], front[-1]):
            img = _glow(img, ellipse_mask(VW, VH, (hx - 12, hy - 12, hx + 12, hy + 12)), AMBER_LIGHT, 9, 255)
            fill(img, ellipse_mask(VW, VH, (hx - 6, hy - 6, hx + 6, hy + 6)), AMBER_CORE)
    return img


def draw_enemy_voss_hover(asset):
    img = _upright(([(130, 168), (114, 238), (112, 292), (110, 306)], [(190, 168), (206, 238), (210, 292), (212, 306)]))
    return down(img, VW, VH)


def draw_enemy_voss_cast(asset):
    img = _upright(([(132, 166), (176, 132), (214, 104), (226, 96)], [(190, 168), (236, 176), (266, 160), (278, 154)]),
                   bright=True, aura=True)
    return down(img, VW, VH)


def _kneeling(dull):
    """Voss down on one knee, facing right, one hand flat on the ground."""
    img = blank(VW, VH)
    if not dull:
        img = _glow(img, ellipse_mask(VW, VH, (200, FEET - 10, 290, FEET + 8)), AMBER, 10, 200)
    pool = [(70, FEET), (250, FEET), (236, FEET - 30), (214, FEET - 44), (204, 330), (182, 282), (132, 272),
            (104, 330), (88, 390)]
    part(img, poly_mask(VW, VH, pool), ROBE_DULL if dull else ROBE, ROBE_SHADE, light=(-1, -1), shade_depth=12,
         outline=2.6)
    trim = (128, 110, 96, 255) if dull else AMBER
    d = ImageDraw.Draw(img)
    d.line(sc([(74, FEET - 4), (246, FEET - 4)]), fill=trim, width=int(4 * S))
    d.line(sc([(170, 290), (178, FEET - 8)]), fill=trim, width=int(8 * S))
    knee = ellipse_mask(VW, VH, (176, FEET - 56, 236, FEET - 18))
    part(img, knee, ROBE_DULL if dull else ROBE, ROBE_SHADE, shade_depth=5, outline=2.2)
    collar = poly_mask(VW, VH, [(140, 284), (156, 258), (180, 272), (204, 256), (210, 288), (176, 300)])
    part(img, collar, ROBE_DULL if dull else ROBE, ROBE_SHADE, shade_depth=3, outline=2.2)
    if dull:
        _head(img, 196, 296, tilt=40, bowed=True, dull=True)
        _sleeve(img, [(150, 300), (176, 360), (200, 400), (206, 414)], True, False)
        _sleeve(img, [(198, 296), (226, 352), (244, 404), (250, 418)], True, False)
    else:
        _head(img, 198, 240, tilt=22, bowed=True)
        _sleeve(img, [(150, 300), (160, 350), (188, 372), (198, 374)], False, False)
        _sleeve(img, [(204, 290), (232, 346), (250, 402), (256, 416)], False, True)
    return img


def draw_enemy_voss_land(asset):
    return down(_kneeling(False), VW, VH)


def draw_enemy_voss_defeat(asset):
    return down(_kneeling(True), VW, VH)


def draw_enemy_voss_hurt(asset):
    img = _upright(([(130, 166), (96, 140), (70, 118), (60, 112)], [(190, 168), (238, 128), (258, 98), (264, 88)]))
    # thrown back: the whole figure leans away from his facing, about his hem
    img = img.rotate(16, resample=Image.Resampling.BICUBIC, center=(160 * S, FEET * S))
    rng = random.Random(608)
    for _ in range(9):  # amber cracking off him
        cx, cy = rng.uniform(90, 250), rng.uniform(110, 330)
        a = rng.uniform(0, math.tau)
        r = rng.uniform(7, 12)
        pts = [(cx + r * math.cos(a + k * 2.2), cy + r * math.sin(a + k * 2.2)) for k in range(3)]
        part(img, poly_mask(VW, VH, pts), AMBER_LIGHT, AMBER_SHADE, shade_depth=2, outline=1.6)
    return down(img, VW, VH)


# --- His amber things ---

def draw_prop_amber_bolt(asset):
    W = H = 64
    img = blank(W, H)
    trail = poly_mask(W, H, [(2, 30), (2, 34), (32, 44), (32, 20)])
    img = _glow(img, trail, AMBER, 3, 140)
    img = _glow(img, ellipse_mask(W, H, (14, 14, 50, 50)), AMBER, 5, 230)
    part(img, ellipse_mask(W, H, (20, 20, 44, 44)), AMBER, AMBER_SHADE, light=(1, -1), shade_depth=4, outline=2.0)
    fill(img, ellipse_mask(W, H, (28, 24, 40, 36)), AMBER_CORE)
    return down(img, W, H)


def draw_prop_amber_shard(asset):
    W, H = 96, 176
    img = blank(W, H)
    img = _glow(img, poly_mask(W, H, [(48, 168), (68, 40), (60, 12), (36, 12), (28, 40)]), AMBER, 6, 150)
    _crystal(img, W, H, (48, 14), (48, 166), 20)
    return down(img, W, H)


def draw_prop_amber_beam(asset):
    W, H = 432, 88
    img = blank(W, H)
    bar = mask(W, H)
    ImageDraw.Draw(bar).rounded_rectangle(box((16, 16, 416, 72)), radius=28 * S, fill=255)
    img = _glow(img, bar, AMBER, 8, 210)
    part(img, bar, AMBER, AMBER_SHADE, light=(0, -1), shade_depth=6, outline=2.0)
    core = mask(W, H)
    ImageDraw.Draw(core).rounded_rectangle(box((30, 34, 402, 52)), radius=9 * S, fill=255)
    fill(img, core, AMBER_CORE)
    return down(img, W, H)


def draw_prop_voss_ward(asset):
    img = blank(VW, VH)
    shell = ellipse_mask(VW, VH, (62, 34, 258, 436))
    fill(img, shell, (246, 180, 70, 78))
    rim = ImageChops.subtract(shell, ellipse_mask(VW, VH, (70, 42, 250, 428)))
    img = _glow(img, rim, AMBER_LIGHT, 4, 220)
    fill(img, rim, (255, 220, 140, 230))
    d = ImageDraw.Draw(img)
    for y in range(80, 420, 52):  # facets across the shell
        for x in range(84, 240, 44):
            ox = 22 if (y // 52) % 2 else 0
            hx = [(x + ox + 18 * math.cos(k * math.pi / 3), y + 18 * math.sin(k * math.pi / 3)) for k in range(7)]
            d.line(sc(hx), fill=(255, 226, 150, 70), width=int(1.6 * S))
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    lay.paste(img, (0, 0), shell)
    return down(lay, VW, VH)


# --- Art only, behind the crater ---

def _villager(img, W, H, x, foot, tall, tool, colour):
    """One small silhouetted villager facing right, with a pick raised or a basket on the back."""
    head = tall * 0.15
    d = ImageDraw.Draw(img)
    d.ellipse(box((x - head * 0.5, foot - tall, x + head * 0.5, foot - tall + head)), fill=colour)
    d.polygon(sc([(x - tall * 0.13, foot - tall + head * 1.1), (x + tall * 0.13, foot - tall + head * 1.1),
                  (x + tall * 0.18, foot - tall * 0.42), (x - tall * 0.18, foot - tall * 0.42)]), fill=colour)
    d.line(sc([(x - tall * 0.08, foot - tall * 0.44), (x - tall * 0.14, foot)]), fill=colour, width=int(tall * 0.08 * S))
    d.line(sc([(x + tall * 0.08, foot - tall * 0.44), (x + tall * 0.14, foot)]), fill=colour, width=int(tall * 0.08 * S))
    if tool == "pick":
        hand = (x + tall * 0.26, foot - tall * 0.92)
        d.line(sc([(x + tall * 0.06, foot - tall * 0.68), hand]), fill=colour, width=int(tall * 0.07 * S))
        d.line(sc([hand, (hand[0] + tall * 0.1, hand[1] - tall * 0.22)]), fill=colour, width=int(tall * 0.05 * S))
        d.line(sc([(hand[0] - tall * 0.08, hand[1] - tall * 0.26), (hand[0] + tall * 0.3, hand[1] - tall * 0.14)]),
               fill=colour, width=int(tall * 0.05 * S))
    else:
        d.ellipse(box((x - tall * 0.42, foot - tall * 0.86, x - tall * 0.1, foot - tall * 0.5)), fill=colour)


def draw_env_diggers(asset):
    W, H = 960, 300
    rng = random.Random(609)
    img = blank(W, H)
    for cx, w, h in ((140, 160, 60), (430, 220, 80), (760, 180, 66)):  # spoil heaps of dug earth
        part(img, ellipse_mask(W, H, (cx - w, 296 - h, cx + w, 296 + h)), (128, 104, 86, 255), (110, 90, 76, 255),
             light=(-1, -1), shade_depth=6, outline=0)
    colour = (92, 82, 80, 255)
    for x, tall, tool in ((80, 128, "pick"), (230, 112, "basket"), (360, 136, "pick"), (560, 120, "basket"),
                          (690, 132, "pick"), (860, 116, "basket")):
        _villager(img, W, H, x + rng.uniform(-10, 10), 296, tall, tool, colour)
    return down(img, W, H)


def draw_env_amber_heart(asset):
    W, H = 480, 360
    img = blank(W, H)
    img = _glow(img, ellipse_mask(W, H, (80, 40, 400, 380)), AMBER, 40, 170)
    for base, tip, half in (((150, 350), (92, 190), 22), ((330, 350), (392, 204), 22), ((196, 352), (168, 120), 28),
                            ((288, 352), (318, 132), 26)):
        _crystal(img, W, H, base, tip, half)
    _crystal(img, W, H, (240, 354), (240, 24), 44)
    rng = random.Random(610)
    for _ in range(12):  # broken crater floor round its foot
        cx = rng.uniform(70, 410)
        r = rng.uniform(10, 22)
        part(img, ellipse_mask(W, H, (cx - r, 350 - r * 0.5, cx + r, 350 + r * 0.5)), ROCK, ROCK_SHADE,
             shade_depth=3, outline=1.6)
    return down(img, W, H)
