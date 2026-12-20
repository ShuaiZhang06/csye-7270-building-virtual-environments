"""Level 5, The border mountains: one stand-in drawing per row of
game/content/level_5/art/placeholders.json (CHANGE-BRIEF.md, Revision 16,
R16.2, the art table; Revision 7, R7.3).

Run through the driver, never on its own:

    python3 tools/draw_stand_ins.py level_5

Each draw_ function returns its row's image, RGBA, at the row's texture size,
with the row's origin where the scene's Sprite2D offset points. The looks
follow the GDD (../assignment-8/pitch/GDD.md:222-224, :281, :292): a cold,
clear morning on the snowy pass, then the torch-lit stone of the border
fortress under amber banners. Snow and its blue shadows carry the pass; rock,
the weak colour against Rudy's outline, stays in the far peaks and the wall
footings. No image prompts exist for this level. Names starting with "_" are
helpers for these drawings. Characters are drawn facing right; the game
mirrors them (flip_h) when they face left. The shield guards are recoloured
from Level 1's goblin frames, with their helmets, tabards and kite shields
drawn in code.

Drawn by Claude Code (Claude Opus 5.5) in the Level 5 session, 2026-12-19.
My own images replace these files later, under the same names.
"""
import colorsys
import math
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from draw_stand_ins import (OUTLINE, S, blank, blur, box, down, ellipse_mask, fill, game_image, line_mask, mask, part,
                            poly_mask, sc)

SNOW = (242, 246, 252, 255)
SNOW_SHADE = (198, 212, 236, 255)  # the blue shadow on snow
SNOW_DEEP = (170, 188, 222, 255)
PACKED = (222, 230, 244, 255)
GRANITE = (120, 122, 134, 255)
GRANITE_SHADE = (92, 94, 108, 255)
GRANITE_LIGHT = (150, 152, 164, 255)
BARK = (112, 80, 58, 255)
BARK_SHADE = (82, 58, 42, 255)
BARK_DARK = (62, 44, 34, 255)
WOOD_CUT = (210, 172, 122, 255)
WOOD_RING = (170, 130, 86, 255)
STONE = (156, 152, 148, 255)  # the fortress's dressed stone
STONE_SHADE = (124, 120, 118, 255)
STONE_LIGHT = (180, 176, 170, 255)
STONE_DARK = (96, 92, 92, 255)
MORTAR = (106, 102, 100, 255)
FLAG = (170, 164, 156, 255)
FLAG_SHADE = (136, 130, 124, 255)
AMBER = (228, 152, 42, 255)  # Voss's amber
AMBER_SHADE = (184, 112, 28, 255)
AMBER_LIGHT = (246, 192, 92, 255)
SIGIL = (62, 38, 32, 255)
IRON = (132, 138, 150, 255)
IRON_SHADE = (96, 102, 116, 255)
IRON_LIGHT = (184, 192, 204, 255)
IRON_DARK = (70, 74, 86, 255)
POLE = (96, 70, 48, 255)
POLE_SHADE = (70, 50, 34, 255)
FLAME = (252, 176, 64, 255)
FLAME_CORE = (255, 240, 184, 255)
FLAME_OUTER = (236, 106, 38, 255)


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


# --- The skies: 1920 x 1080, opaque; the band behind Rudy (y 380-840) stays pale ---

SKY_STOPS = [(0, (118, 166, 220)), (300, (164, 198, 236)), (620, (212, 228, 246)), (860, (232, 240, 250)),
             (1080, (222, 232, 246))]


def _sky_base(W, H):
    sky = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(sky)
    for y in range(H):
        for (y0, c0), (y1, c1) in zip(SKY_STOPS, SKY_STOPS[1:]):
            if y0 <= y <= y1:
                t = (y - y0) / (y1 - y0)
                c = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3))
                break
        d.line([(0, y), (W, y)], fill=c + (255,))
    # a low winter sun, upper left, with a soft glow
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((150, 40, 470, 360), fill=(255, 250, 230, 130))
    sky = Image.alpha_composite(sky, blur(glow, 50))
    ImageDraw.Draw(sky).ellipse((262, 152, 358, 248), fill=(255, 252, 238, 255))
    return sky


def _peaks(W, H, rng, base, heights, tone, snow, rock, rock_from, blur_r):
    """A ridge of peaks from `base` up; snow on them, rock (granite) only above row rock_from."""
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    rocks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rocks)
    shape = Image.new("L", (W, H), 0)
    for cx, top, half in heights:
        pts = [(cx - half, base)]
        steps = 14
        for i in range(steps + 1):
            t = i / steps
            x = cx - half + 2 * half * t
            peak = 1 - abs(2 * t - 1)
            y = base - (base - top) * (peak ** 1.3) + rng.uniform(-10, 10) * (0.3 + peak)
            pts.append((x, y))
        pts.append((cx + half, base))
        ld.polygon(pts, fill=snow)
        ImageDraw.Draw(shape).polygon(pts, fill=255)
        # the blue shadow side, the right flank
        shade = [(cx, top + 4)] + [p for p in pts if p[0] >= cx] + [(cx + half * 0.1, base)]
        ld.polygon(shade, fill=tone)
        # bare granite faces near the summit, above rock_from, inside the peak
        if top < rock_from:
            for k in range(4):
                rx = cx + rng.uniform(-half * 0.12, half * 0.12)
                ry = top + rng.uniform(26, min(110, rock_from - top))
                rw = rng.uniform(10, 26)
                rd.polygon([(rx - rw * 0.5, ry + rw * 2.2), (rx, ry), (rx + rw * 0.4, ry + rw * 2.6)], fill=rock)
    r_, g_, b_, a_ = rocks.split()
    rocks = Image.merge("RGBA", (r_, g_, b_, ImageChops.multiply(a_, shape)))
    lay = Image.alpha_composite(lay, rocks)
    return blur(lay, blur_r)


def _sky_with_peaks(seed):
    W, H = 1920, 1080
    rng = random.Random(seed)
    sky = _sky_base(W, H)
    # far peaks: granite near their summits, high above Rudy's band
    far = _peaks(W, H, rng, 900, [(260, 150, 360), (760, 90, 420), (1320, 170, 380), (1780, 120, 360)],
                 (176, 192, 220, 255), (226, 234, 248, 255), (132, 138, 158, 255), 330, 1.6)
    sky = Image.alpha_composite(sky, far)
    # nearer snow shoulders, pale, low, all snow
    near = _peaks(W, H, rng, 900, [(120, 470, 420), (700, 520, 480), (1260, 480, 440), (1900, 500, 420)],
                  (206, 218, 238, 255), (238, 243, 251, 255), (0, 0, 0, 0), 0, 2.4)
    sky = Image.alpha_composite(sky, near)
    return sky, rng


def _snowfield(sky, rng):
    """A pale snowfield below row 860, with sparkles."""
    W, H = sky.size
    d = ImageDraw.Draw(sky)
    for y in range(860, H):
        t = (y - 860) / (H - 860)
        c = tuple(int((236, 242, 251)[k] + ((214, 226, 244)[k] - (236, 242, 251)[k]) * t) for k in range(3))
        d.line([(0, y), (W, y)], fill=c + (255,))
    sparkle = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sparkle)
    for _ in range(160):
        x, y = rng.uniform(0, W), rng.uniform(870, H)
        sd.ellipse((x - 1.2, y - 1.2, x + 1.2, y + 1.2), fill=(255, 255, 255, int(rng.uniform(120, 230))))
    return Image.alpha_composite(sky, sparkle)


def draw_env_pass_sky(asset):
    sky, rng = _sky_with_peaks(501)
    # a few dark pines on the near shoulders, small and far apart
    pines = Image.new("RGBA", sky.size, (0, 0, 0, 0))
    pd = ImageDraw.Draw(pines)
    for x in (90, 180, 610, 1190, 1250, 1840):
        y = 880 + rng.uniform(-10, 10)
        h = rng.uniform(46, 70)
        pd.polygon([(x - h * 0.24, y), (x, y - h), (x + h * 0.24, y)], fill=(120, 142, 160, 200))
    sky = Image.alpha_composite(sky, blur(pines, 1.4))
    # drifting snow in the air, sparse, never thick in Rudy's band
    flakes = Image.new("RGBA", sky.size, (0, 0, 0, 0))
    fd = ImageDraw.Draw(flakes)
    for _ in range(220):
        x, y = rng.uniform(0, 1920), rng.uniform(0, 1080)
        r = rng.uniform(1.2, 2.6)
        fd.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, int(rng.uniform(90, 180))))
    sky = Image.alpha_composite(sky, blur(flakes, 0.6))
    sky = _snowfield(sky, rng)
    return _grain(sky, rng)


def draw_env_fortress_sky(asset):
    sky, rng = _sky_with_peaks(502)
    W, H = sky.size
    # far battlements and towers, hazy grey-blue, pale enough for Rudy's band
    far = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(far)
    wall_top = 640
    fd.rectangle((0, wall_top, W, 900), fill=(186, 192, 210, 255))
    for x in range(0, W, 48):  # crenellations
        fd.rectangle((x, wall_top - 22, x + 26, wall_top), fill=(186, 192, 210, 255))
    towers = [(160, 440, 120), (690, 380, 150), (1180, 470, 110), (1640, 400, 140)]
    for cx, top, wdt in towers:
        fd.rectangle((cx - wdt / 2, top, cx + wdt / 2, 900), fill=(176, 182, 202, 255))
        for k in range(4):
            x = cx - wdt / 2 + k * wdt / 3.5
            fd.rectangle((x, top - 24, x + wdt / 7, top), fill=(176, 182, 202, 255))
        for k in range(2):  # arrow slits
            fd.rectangle((cx - 4, top + 50 + k * 90, cx + 4, top + 84 + k * 90), fill=(140, 146, 170, 255))
    sky = Image.alpha_composite(sky, blur(far, 1.4))
    # small amber banners on the towers, and a warm torch glow at their feet
    marks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(marks)
    for cx, top, wdt in towers:
        md.line([(cx, top - 24), (cx, top - 80)], fill=(110, 100, 104, 255), width=3)
        md.polygon([(cx + 1, top - 80), (cx + 40, top - 72), (cx + 1, top - 60)], fill=(232, 160, 60, 255))
        md.rectangle((cx - wdt / 2 + 16, top + 30, cx - wdt / 2 + 34, top + 66), fill=(226, 150, 46, 230))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for x in range(120, W, 300):
        gd.ellipse((x - 40, wall_top + 40, x + 40, wall_top + 120), fill=(255, 190, 110, 90))
        md.ellipse((x - 5, wall_top + 70, x + 5, wall_top + 84), fill=(255, 214, 140, 255))
    sky = Image.alpha_composite(sky, blur(glow, 18))
    sky = Image.alpha_composite(sky, blur(marks, 0.8))
    sky = _snowfield(sky, rng)
    return _grain(sky, rng)


# --- The ground tiles: 448 x 676, the walk line at row 194, seamless at 448 ---

GW, GH, LINE = 448, 676, 194


def draw_env_snow_ground_tile(asset):
    rng = random.Random(503)
    img = blank(GW, GH)
    # packed snow from the walk line down, bluer and deeper toward the bottom
    _gradient(img, 0, LINE, GW, GH, PACKED, SNOW_DEEP)
    d = ImageDraw.Draw(img)
    # layered drift lines in the snow
    for k in range(7):
        y0 = LINE + 60 + k * 58
        amp = rng.uniform(4, 9)
        ph = rng.uniform(0, 2 * math.pi)
        pts = [(x, y0 + amp * math.sin(2 * math.pi * x / GW * 2 + ph)) for x in range(0, GW + 1, 8)]
        d.line(sc(pts), fill=(190, 204, 230, 255), width=int(2 * S))
    # granite only far down: one buried stone showing through the deep snow, faint
    for cx, cy, rw, rh in ((140, 610, 40, 16),):
        def stone(off, cx=cx, cy=cy, rw=rw, rh=rh):
            part(img, ellipse_mask(GW, GH, (cx + off - rw, cy - rh, cx + off + rw, cy + rh)), (142, 152, 178, 255),
                 (120, 130, 160, 255), light=(-1, -1), shade_depth=4, outline=0)
            part(img, ellipse_mask(GW, GH, (cx + off - rw * 1.1, cy - rh - 8, cx + off + rw * 0.9, cy - rh * 0.3)),
                 SNOW_DEEP, None, outline=0)
        _wrap(GW, stone)
    # the crust: a bright band under the walk line, with a blue shadow below it
    part(img, _rect(GW, GH, -4, LINE, GW + 4, LINE + 30), SNOW, SNOW_SHADE, light=(0, -1), shade_depth=9,
         outline=2.2)
    d.line(sc([(0, LINE + 3), (GW, LINE + 3)]), fill=(255, 255, 255, 255), width=int(3 * S))
    # small snow lumps and glints above the line, none higher than row 170
    for _ in range(5):
        cx, w_ = rng.uniform(0, GW), rng.uniform(24, 60)
        h_ = rng.uniform(8, 20)

        def lump(off, cx=cx, w_=w_, h_=h_):
            part(img, ellipse_mask(GW, GH, (cx + off - w_, LINE - h_, cx + off + w_, LINE + h_)), SNOW, SNOW_SHADE,
                 light=(-1, -1), shade_depth=3, outline=1.6)
        _wrap(GW, lump)
    d = ImageDraw.Draw(img)
    for _ in range(18):
        x, y = rng.uniform(0, GW), rng.uniform(LINE + 36, GH - 10)
        d.ellipse(box((x - 1.4, y - 1.4, x + 1.4, y + 1.4)), fill=(255, 255, 255, 230))
    return down(img, GW, GH)


def draw_env_fortress_ground_tile(asset):
    rng = random.Random(504)
    img = blank(GW, GH)
    # the footing: big courses of stone below the flagstones, darker downward
    _gradient(img, 0, LINE + 40, GW, GH, (128, 124, 122), (78, 76, 80))
    d = ImageDraw.Draw(img)
    for row, y in enumerate(range(LINE + 40, GH, 72)):
        d.line(sc([(0, y), (GW, y)]), fill=(70, 66, 66, 255), width=int(2 * S))
        off = 0 if row % 2 == 0 else 112
        for x in range(off, GW + 224, 224):
            d.line(sc([(x % GW, y), (x % GW, y + 72)]), fill=(70, 66, 66, 255), width=int(2 * S))
    # the flagstones' edge: a slab band under the walk line, joints every 112 px
    part(img, _rect(GW, GH, -4, LINE, GW + 4, LINE + 40), FLAG, FLAG_SHADE, light=(0, -1), shade_depth=10,
         outline=2.2)
    d = ImageDraw.Draw(img)
    for x in range(56, GW, 112):
        d.line(sc([(x, LINE + 4), (x, LINE + 38)]), fill=FLAG_SHADE, width=int(2 * S))
    d.line(sc([(0, LINE + 3), (GW, LINE + 3)]), fill=(196, 190, 182, 255), width=int(3 * S))
    # a dusting of snow on the flagstones, and drifts in the corners
    for _ in range(6):
        cx, w_ = rng.uniform(0, GW), rng.uniform(20, 48)

        def dust(off, cx=cx, w_=w_):
            part(img, ellipse_mask(GW, GH, (cx + off - w_, LINE - 7, cx + off + w_, LINE + 5)), SNOW, SNOW_SHADE,
                 light=(-1, -1), shade_depth=2, outline=1.4)
        _wrap(GW, dust)
    return down(img, GW, GH)


# --- The wall tile: 448 x 1600, its top (the walk line) at row 48, seamless at 448 ---

WW, WH, WTOP = 448, 1600, 48


def draw_env_wall_tile(asset):
    rng = random.Random(505)
    img = blank(WW, WH)
    # dressed stone in courses, the footings darker low down
    _gradient(img, 0, WTOP, WW, WH, STONE[:3], (92, 90, 94))
    d = ImageDraw.Draw(img)
    course = 64
    for row, y in enumerate(range(WTOP + 36, WH, course)):
        d.line(sc([(0, y), (WW, y)]), fill=MORTAR, width=int(2.2 * S))
        off = 0 if row % 2 == 0 else 56
        for x in range(off, WW + 112, 112):
            xx = x % WW
            d.line(sc([(xx, y), (xx, y + course)]), fill=MORTAR, width=int(2.2 * S))
            # a lit top edge and a shaded bottom edge on each stone
            d.line(sc([(xx + 3, y + 3), (xx + 108, y + 3)]), fill=(255, 255, 255, 40), width=int(2 * S))
            d.line(sc([(xx + 3, y + course - 4), (xx + 108, y + course - 4)]), fill=(0, 0, 0, 40),
                   width=int(2 * S))
    for _ in range(10):  # chips and weathering
        x, y = rng.uniform(0, WW), rng.uniform(WTOP + 60, WH - 20)
        r = rng.uniform(3, 7)
        d.ellipse(box((x - r, y - r * 0.6, x + r, y + r * 0.6)), fill=(110, 106, 106, 160))
    # the coping: a flat capstone course under the top
    part(img, _rect(WW, WH, -4, WTOP, WW + 4, WTOP + 36), STONE_LIGHT, STONE_SHADE, light=(0, -1),
         shade_depth=8, outline=2.2)
    d = ImageDraw.Draw(img)
    for x in range(28, WW, 112):
        d.line(sc([(x, WTOP + 4), (x, WTOP + 34)]), fill=STONE_SHADE, width=int(1.8 * S))
    # a snow cap along the top, in lumps no higher than row 30
    part(img, _rect(WW, WH, -4, WTOP - 6, WW + 4, WTOP + 4), SNOW, None, outline=1.6)
    for _ in range(6):
        cx, w_ = rng.uniform(0, WW), rng.uniform(24, 56)
        h_ = rng.uniform(8, 16)

        def lump(off, cx=cx, w_=w_, h_=h_):
            part(img, ellipse_mask(WW, WH, (cx + off - w_, WTOP - h_, cx + off + w_, WTOP + 6)), SNOW,
                 SNOW_SHADE, light=(-1, -1), shade_depth=2.5, outline=1.6)
        _wrap(WW, lump)
    return down(img, WW, WH)


# --- A boulder: 272 x 260; its box from (16, 32) to (256, 212) ---

def draw_env_snow_rock(asset):
    W, H = 272, 260
    img = blank(W, H)
    body = poly_mask(W, H, [(18, 214), (14, 140), (36, 78), (90, 40), (170, 34), (230, 62), (256, 130),
                            (258, 214)])
    part(img, body, GRANITE, GRANITE_SHADE, light=(-1, -1), shade_depth=14, outline=2.6)
    part(img, poly_mask(W, H, [(60, 120), (110, 84), (150, 96), (120, 150)]), GRANITE_LIGHT, None, outline=0)
    d = ImageDraw.Draw(img)
    for pts in ([(80, 160), (110, 190), (104, 214)], [(190, 110), (210, 160)], [(140, 140), (170, 176)]):
        d.line(sc(pts), fill=GRANITE_SHADE, width=int(2.4 * S), joint="curve")
    # a cap of snow over its top, hanging a little down its sides
    cap = poly_mask(W, H, [(26, 92), (40, 46), (90, 14), (170, 8), (232, 34), (250, 76), (226, 66), (200, 84),
                           (170, 62), (130, 74), (100, 60), (60, 86), (40, 112)])
    part(img, cap, SNOW, SNOW_SHADE, light=(-1, -1), shade_depth=6, outline=2.2)
    # a drift at its foot
    part(img, ellipse_mask(W, H, (0, 196, 272, 240)), SNOW, SNOW_SHADE, light=(0, -1), shade_depth=5, outline=2)
    return down(img, W, H)


# --- A fallen pine: 432 x 180; its box from (16, 32) to (416, 152) ---

def draw_env_snow_log(asset):
    W, H = 432, 180
    img = blank(W, H)
    part(img, _rect(W, H, 16, 40, 400, 152), BARK, BARK_SHADE, light=(0, -1), shade_depth=16, outline=2.6)
    d = ImageDraw.Draw(img)
    rng = random.Random(507)
    for _ in range(16):  # bark ridges
        x = rng.uniform(26, 390)
        y = rng.uniform(56, 140)
        d.line(sc([(x, y), (x + rng.uniform(30, 60), y + rng.uniform(-3, 3))]), fill=BARK_DARK, width=int(2 * S))
    # a broken branch stub
    part(img, poly_mask(W, H, [(110, 62), (90, 22), (104, 18), (126, 58)]), BARK, BARK_SHADE, outline=2)
    # the cut end, with its rings
    part(img, ellipse_mask(W, H, (372, 36, 424, 156)), WOOD_CUT, WOOD_RING, light=(-1, -1), shade_depth=5,
         outline=2.4)
    for r in (16, 28, 40):
        d.ellipse(box((398 - r * 0.42, 96 - r, 398 + r * 0.42, 96 + r)), outline=WOOD_RING, width=int(1.6 * S))
    # snow along its top
    cap = poly_mask(W, H, [(14, 46), (30, 28), (120, 22), (240, 26), (360, 22), (404, 34), (406, 50), (360, 46),
                           (300, 54), (220, 46), (150, 56), (80, 48)])
    part(img, cap, SNOW, SNOW_SHADE, light=(-1, -1), shade_depth=4, outline=2)
    part(img, ellipse_mask(W, H, (380, 24, 422, 46)), SNOW, SNOW_SHADE, outline=1.8)
    return down(img, W, H)


# --- The snow wall: 1920 x 1080, its front at x 1840, 80 px of spray ahead ---

def draw_env_avalanche(asset):
    W, H, FRONT = 1920, 1080, 1840
    rng = random.Random(508)
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # the body behind the front: grey-white inside, lighter toward the front
    for x in range(0, FRONT - 120):
        t = x / (FRONT - 120)
        c = tuple(int((176, 186, 206)[k] + ((226, 232, 244)[k] - (176, 186, 206)[k]) * t) for k in range(3))
        d.line([(x, 0), (x, H)], fill=c + (255,))
    # churning billows: rounds piled up the front edge, shaded blue on their lower right
    billows = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bd = ImageDraw.Draw(billows)
    for _ in range(260):
        y = rng.uniform(-60, H + 60)
        r = rng.uniform(50, 140)
        x = rng.uniform(FRONT - 520, FRONT - r * 0.55)
        bd.ellipse((x - r, y - r, x + r, y + r), fill=(150, 168, 204, 255))
        bd.ellipse((x - r, y - r, x + r * 0.82, y + r * 0.8), fill=(214, 224, 242, 255))
        bd.ellipse((x - r * 0.9, y - r * 0.92, x + r * 0.5, y + r * 0.4), fill=(246, 249, 253, 255))
    img = Image.alpha_composite(img, blur(billows, 2.0))
    # tumbling chunks inside: ice blocks, rocks and broken branches
    chunks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(chunks)
    for _ in range(12):
        x, y = rng.uniform(FRONT - 300, FRONT - 70), rng.uniform(40, H - 40)
        s = rng.uniform(12, 34)
        a = rng.uniform(0, math.pi)
        pts = [(x + s * math.cos(a + k * 2.1), y + s * math.sin(a + k * 2.1)) for k in range(3)]
        tone = rng.choice([(110, 114, 128, 255), (196, 214, 236, 255), (96, 72, 54, 255)])
        cd.polygon(pts, fill=tone, outline=OUTLINE)
    img = Image.alpha_composite(img, chunks)
    # spray ahead of the front, thinning out over 80 px
    spray = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spray)
    for _ in range(900):
        y = rng.uniform(0, H)
        x = FRONT - 60 + rng.expovariate(1 / 34)
        if x > W - 4:
            continue
        r = rng.uniform(2, 9)
        sd.ellipse((x - r, y - r, x + r, y + r), fill=(250, 252, 255, int(rng.uniform(120, 240))))
    img = Image.alpha_composite(img, blur(spray, 1.0))
    # a dark rim along the billows' front edge, so it reads against pale snow
    a = img.split()[3].point(lambda v: 255 if v > 200 else 0)
    edge = ImageChops.subtract(a.filter(ImageFilter.MaxFilter(5)), a)
    rim = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rim.paste(Image.new("RGBA", (W, H), (112, 128, 168, 200)), (0, 0), edge)
    return Image.alpha_composite(rim, img)


# --- The shield guards: Level 1's goblin frames, recoloured; 358 x 282, origin (179, 269) ---

FW, FH = 358, 282


def _recolour(frame):
    """One of Level 1's goblin frames: the green skin to steel grey, the brown
    tunic and rope to Voss's amber."""
    im = game_image(f"content/goblin/frames/{frame}.png")
    px = im.load()
    out = Image.new("RGBA", im.size)
    po = out.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                po[x, y] = (r, g, b, a)
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            if v < 0.24:  # the outline and the darkest lines stay
                po[x, y] = (r, g, b, a)
            elif 0.15 <= h <= 0.55:  # the green skin: a cool steel grey
                po[x, y] = _clamp((lum * 0.84 + 12, lum * 0.88 + 14, lum * 0.98 + 22)) + (a,)
            elif 0.02 <= h < 0.15 and s > 0.18:  # the tunic and rope: the amber tabard
                k = lum / 120.0
                po[x, y] = _clamp((232 * k, 150 * k, 44 * k)) + (a,)
            else:
                po[x, y] = (r, g, b, a)
    return out


def _clamp(c):
    return tuple(max(0, min(255, int(v))) for v in c)


def _layered(back_fn, body, front_fn):
    """The recoloured body at its own pixels, with drawings behind and in front
    of it, each drawn supersampled and scaled down first."""
    back, front = blank(FW, FH), blank(FW, FH)
    back_fn(back)
    front_fn(front)
    return Image.alpha_composite(Image.alpha_composite(down(back, FW, FH), body), down(front, FW, FH))


def _helmet(img, dx=0, back=False):
    """A round iron helmet over the crown, with a brim and a nasal guard on the
    face's side; with `back`, the face is turned to the left."""
    dome = ellipse_mask(FW, FH, (148 + dx, 8, 244 + dx, 110))
    dome = ImageChops.multiply(dome, _rect(FW, FH, 0, 0, FW, 74))
    part(img, dome, IRON, IRON_SHADE, light=(-1, -1), shade_depth=8, outline=2.4)
    d = ImageDraw.Draw(img)
    d.arc(box((160 + dx, 18, 226 + dx, 90)), 200, 260, fill=IRON_LIGHT, width=int(4 * S))  # the shine
    part(img, _rect(FW, FH, 138 + dx, 66, 252 + dx, 80), IRON_SHADE, None, outline=2.2)  # the brim
    for x in (156, 190, 224):  # rivets
        d.ellipse(box((x + dx - 2.5, 70.5, x + dx + 2.5, 75.5)), fill=IRON_LIGHT)
    nx = 160 + dx if back else 228 + dx
    part(img, _rect(FW, FH, nx, 76, nx + 8, 104), IRON_SHADE, None, outline=1.8)  # the nasal


def _sigil(img, cx, cy, r):
    """Voss's sigil: a dark diamond round an amber eye. Invented for this game."""
    part(img, poly_mask(FW, FH, [(cx, cy - r), (cx + r * 0.7, cy), (cx, cy + r), (cx - r * 0.7, cy)]), SIGIL, None,
         outline=0)
    part(img, ellipse_mask(FW, FH, (cx - r * 0.34, cy - r * 0.2, cx + r * 0.34, cy + r * 0.2)), AMBER_LIGHT, None,
         outline=0)


def _kite_shield(img, cx, top, bottom, half):
    """A tall kite shield seen face on: iron rim, a dark face, an amber stripe and boss."""
    pts = [(cx - half, top + 10), (cx - half * 0.6, top), (cx + half * 0.6, top), (cx + half, top + 10),
           (cx + half * 0.92, top + (bottom - top) * 0.45), (cx, bottom),
           (cx - half * 0.92, top + (bottom - top) * 0.45)]
    part(img, poly_mask(FW, FH, pts), IRON, IRON_SHADE, light=(-1, -1), shade_depth=4, outline=2.6)
    inner = [(cx - half + 8, top + 14), (cx - half * 0.6 + 4, top + 7), (cx + half * 0.6 - 4, top + 7),
             (cx + half - 8, top + 14), (cx + half * 0.92 - 8, top + (bottom - top) * 0.45), (cx, bottom - 16),
             (cx - half * 0.92 + 8, top + (bottom - top) * 0.45)]
    part(img, poly_mask(FW, FH, inner), (64, 70, 92, 255), (50, 54, 74, 255), light=(-1, -1), shade_depth=5,
         outline=0)
    part(img, _rect(FW, FH, cx - 7, top + 8, cx + 7, bottom - 24), AMBER, AMBER_SHADE, light=(-1, 0),
         shade_depth=2, outline=1.4)
    part(img, ellipse_mask(FW, FH, (cx - 13, top + 40, cx + 13, top + 66)), AMBER_LIGHT, AMBER_SHADE,
         light=(-1, -1), shade_depth=3, outline=1.8)


def _shield_edge_on(img, cx, top, bottom):
    """The shield swinging round: seen nearly edge on, a narrow iron sliver."""
    part(img, poly_mask(FW, FH, [(cx - 10, top), (cx + 8, top + 6), (cx + 10, bottom - 30), (cx, bottom),
                                 (cx - 8, bottom - 36)]), IRON, IRON_SHADE, light=(1, -1), shade_depth=4,
         outline=2.4)
    part(img, _rect(FW, FH, cx - 2, top + 10, cx + 4, bottom - 30), AMBER, None, outline=0)


def _guard_front(img, walk_b=False):
    _helmet(img)
    _sigil(img, 172, 160, 18)
    _kite_shield(img, 238, 118, 252 if not walk_b else 250, 34)


def draw_enemy_guard_walk_a(asset):
    return _layered(lambda img: None, _recolour("ENEMY-GOBLIN-WALK-A"), _guard_front)


def draw_enemy_guard_walk_b(asset):
    return _layered(lambda img: None, _recolour("ENEMY-GOBLIN-WALK-B"), lambda img: _guard_front(img, True))


def draw_enemy_guard_turn(asset):
    """It looks back over its shoulder (the head mirrored about its neck) while
    the shield swings round to its side: the tell."""
    body = _recolour("ENEMY-GOBLIN-WALK-A")
    neck_x, cut = 190, 122
    head = body.crop((0, 0, FW, cut)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    shift = 2 * neck_x - FW  # the mirror about x = neck_x
    turned = body.copy()
    turned.paste(Image.new("RGBA", (FW, cut), (0, 0, 0, 0)), (0, 0))
    turned.alpha_composite(head.crop((0, 0, FW - shift, cut)), (shift, 0))

    def front(img):
        _helmet(img, dx=2 * neck_x - 2 * 196, back=True)
        _sigil(img, 172, 160, 18)
        _shield_edge_on(img, 214, 126, 246)

    return _layered(lambda img: None, turned, front)


def draw_enemy_guard_squash(asset):
    body = _recolour("ENEMY-GOBLIN-SQUASH")

    def front(img):
        # the helmet knocked off, dented, lying by its head
        part(img, poly_mask(FW, FH, [(22, 262), (26, 236), (46, 220), (62, 232), (76, 222), (96, 236), (100, 262)]),
             IRON, IRON_SHADE, light=(-1, -1), shade_depth=5, outline=2.2)
        part(img, _rect(FW, FH, 14, 258, 108, 268), IRON_SHADE, None, outline=2)
        # the shield down, flat on the ground under its legs
        part(img, poly_mask(FW, FH, [(196, 252), (204, 244), (330, 244), (350, 256), (330, 268), (204, 268)]),
             IRON, IRON_SHADE, light=(0, -1), shade_depth=4, outline=2.2)
        part(img, _rect(FW, FH, 214, 253, 330, 259), AMBER, None, outline=1.2)

    return _layered(lambda img: None, body, front)


# --- The shield's sparks: 96 x 96, the burst's middle at (48, 48) ---

def draw_prop_clank(asset):
    W, H = 96, 96
    img = blank(W, H)
    rng = random.Random(509)
    glow = blank(W, H)
    ImageDraw.Draw(glow).ellipse(box((18, 18, 78, 78)), fill=(255, 224, 140, 120))
    img = Image.alpha_composite(img, blur(glow, 6 * S))
    for k in range(8):
        a = k * math.pi / 4 + rng.uniform(-0.12, 0.12)
        ln = 40 if k % 2 == 0 else 26
        tip = (48 + ln * math.cos(a), 48 + ln * math.sin(a))
        side = 5 if k % 2 == 0 else 3.5
        p1 = (48 + side * math.cos(a + math.pi / 2), 48 + side * math.sin(a + math.pi / 2))
        p2 = (48 + side * math.cos(a - math.pi / 2), 48 + side * math.sin(a - math.pi / 2))
        part(img, poly_mask(W, H, [p1, tip, p2]), (255, 236, 168, 255), None, outline=1.4)
    part(img, ellipse_mask(W, H, (38, 38, 58, 58)), (255, 255, 244, 255), None, outline=1.4)
    d = ImageDraw.Draw(img)
    for _ in range(10):
        a = rng.uniform(0, 2 * math.pi)
        r = rng.uniform(26, 42)
        x, y = 48 + r * math.cos(a), 48 + r * math.sin(a)
        d.ellipse(box((x - 2, y - 2, x + 2, y + 2)), fill=(255, 246, 200, 255))
    return down(img, W, H)


# --- A banner: 160 x 400, hung from its top middle (80, 0) ---

def draw_env_banner(asset):
    W, H = 160, 400
    img = blank(W, H)
    cloth = poly_mask(W, H, [(16, 14), (144, 14), (144, 372), (80, 336), (16, 372)])
    part(img, cloth, AMBER, AMBER_SHADE, light=(-1, 0), shade_depth=14, outline=2.6)
    d = ImageDraw.Draw(img)
    for x in (52, 108):  # folds
        d.line(sc([(x, 24), (x + 4, 330)]), fill=AMBER_SHADE, width=int(3 * S))
    # a dark border and the sigil
    d.line(sc([(26, 24), (26, 356)]), fill=SIGIL, width=int(3 * S))
    d.line(sc([(134, 24), (134, 356)]), fill=SIGIL, width=int(3 * S))
    part(img, poly_mask(W, H, [(80, 110), (122, 176), (80, 242), (38, 176)]), SIGIL, None, outline=0)
    part(img, ellipse_mask(W, H, (58, 162, 102, 190)), AMBER_LIGHT, None, outline=0)
    part(img, ellipse_mask(W, H, (72, 168, 88, 184)), SIGIL, None, outline=0)
    # the pole across its top, with round finials
    part(img, _rect(W, H, 4, 4, 156, 18), POLE, POLE_SHADE, light=(0, -1), shade_depth=3, outline=2)
    for x in (6, 154):
        part(img, ellipse_mask(W, H, (x - 6, 3, x + 6, 19)), AMBER_LIGHT, AMBER_SHADE, outline=1.6)
    return down(img, W, H)


# --- A wall torch: 64 x 200, its bracket's foot at (32, 192) ---

def draw_env_torch(asset):
    W, H = 64, 200
    img = blank(W, H)
    glow = blank(W, H)
    ImageDraw.Draw(glow).ellipse(box((2, 8, 62, 100)), fill=(255, 190, 100, 110))
    img = Image.alpha_composite(img, blur(glow, 8 * S))
    # the iron bracket: a wall plate and an arm up to the cup
    part(img, _rect(W, H, 20, 150, 44, 192), IRON_DARK, None, outline=2)
    part(img, line_mask(W, H, [(32, 160), (32, 118)], 7), IRON, IRON_SHADE, light=(-1, 0), shade_depth=2,
         outline=1.8)
    part(img, poly_mask(W, H, [(18, 96), (46, 96), (40, 122), (24, 122)]), IRON, IRON_SHADE, light=(-1, 0),
         shade_depth=3, outline=2)
    # the flame
    part(img, poly_mask(W, H, [(16, 98), (12, 70), (24, 44), (30, 14), (38, 40), (50, 62), (48, 98)]), FLAME_OUTER,
         None, outline=1.8)
    part(img, poly_mask(W, H, [(22, 96), (20, 72), (30, 50), (34, 34), (40, 58), (44, 96)]), FLAME, None,
         outline=0)
    part(img, poly_mask(W, H, [(27, 96), (27, 78), (32, 62), (38, 80), (38, 96)]), FLAME_CORE, None, outline=0)
    return down(img, W, H)


# --- The far gate: 800 x 1056, an arch whose foot's middle is at (400, 1040) ---

def draw_env_far_gate(asset):
    W, H = 800, 1056
    img = blank(W, H)
    foot = 1040
    # the gatehouse: two piers and a lintel with battlements
    body = _rect(W, H, 0, 90, W, foot)
    for x in range(0, W, 100):
        body = ImageChops.lighter(body, _rect(W, H, x + 10, 40, x + 60, 92))
    opening = mask(W, H)
    od = ImageDraw.Draw(opening)
    od.rectangle(box((170, 380, 630, foot + 8)), fill=255)
    od.ellipse(box((170, 150, 630, 610)), fill=255)
    stone = ImageChops.subtract(body, opening)
    part(img, stone, STONE, STONE_SHADE, light=(-1, -1), shade_depth=14, outline=3)
    joints = mask(W, H)
    jd = ImageDraw.Draw(joints)
    for row, y in enumerate(range(130, foot, 60)):  # courses
        jd.rectangle(box((0, y, W, y + 3)), fill=255)
        off = 0 if row % 2 == 0 else 50
        for x in range(off, W, 100):
            jd.rectangle(box((x, y, x + 3, y + 60)), fill=255)
    fill(img, ImageChops.multiply(joints, stone), MORTAR)
    d = ImageDraw.Draw(img)
    # the arch's voussoirs round the opening
    for k in range(11):
        a = math.pi + k * math.pi / 10
        x0, y0 = 400 + 230 * math.cos(a), 380 + 230 * math.sin(a)
        x1, y1 = 400 + 290 * math.cos(a), 380 + 290 * math.sin(a)
        d.line(sc([(x0, y0), (x1, y1)]), fill=STONE_DARK, width=int(3 * S))
    d.arc(box((110, 90, 690, 670)), 180, 360, fill=OUTLINE, width=int(3 * S))
    # the dark passage, with the raised portcullis's teeth under the arch
    part(img, opening, (70, 72, 86, 255), (52, 54, 66, 255), light=(0, -1), shade_depth=40, outline=0)
    grid = mask(W, H)
    gd = ImageDraw.Draw(grid)
    for x in range(190, 630, 44):
        gd.rectangle(box((x, 150, x + 10, 318)), fill=255)
        gd.polygon(sc([(x - 2, 318), (x + 12, 318), (x + 5, 340)]), fill=255)
    for y in (200, 260):
        gd.rectangle(box((176, y, 624, y + 9)), fill=255)
    grid = ImageChops.multiply(grid, opening)
    part(img, grid, IRON, IRON_SHADE, light=(-1, 0), shade_depth=2, outline=1.6)
    # snow at the foot
    part(img, ellipse_mask(W, H, (-30, 1000, 260, 1070)), SNOW, SNOW_SHADE, light=(0, -1), shade_depth=6,
         outline=2)
    part(img, ellipse_mask(W, H, (540, 1000, 830, 1070)), SNOW, SNOW_SHADE, light=(0, -1), shade_depth=6,
         outline=2)
    # snow on the battlements
    for x in range(0, W, 100):
        part(img, ellipse_mask(W, H, (x + 6, 30, x + 64, 50)), SNOW, None, outline=1.6)
    part(img, _rect(W, H, 0, 84, W, 96), SNOW, SNOW_SHADE, light=(0, -1), shade_depth=3, outline=1.8)
    return down(img, W, H)
