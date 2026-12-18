"""Level 2, The Ashen Reach: one stand-in drawing per row of
game/content/level_2/art/placeholders.json (CHANGE-BRIEF.md, Revision 7, R7.2).

Run through the driver, never on its own:

    python3 tools/draw_stand_ins.py level_2

Each draw_ function returns its row's image, RGBA, at the row's texture size,
with the row's origin where the scene's Sprite2D offset points. The looks
follow the image prompts for Level 2 (art-prompts/level_2.md, commit 17f39aeb),
which follow the GDD (../assignment-8/pitch/GDD.md:200, :278). Names starting
with "_" are helpers for these drawings. The three grey goblin frames are
recoloured from Level 1's goblin frames, which are only read.

Drawn by Claude Code (Claude Opus 5.5) in the Level 2 session, 2026-12-16.
My own images replace these files later, under the same names.
"""
import colorsys
import math
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from draw_stand_ins import (OUTLINE, S, blank, blur, box, clip, down, ellipse_mask, fill, game_image,
                            line_mask, mask, part, poly_mask, sc, shifted)

EMBER = (181, 100, 60, 255)  # #B5643C
ASH = (207, 203, 195, 255)
ASH_SHADE = (183, 178, 169, 255)
ROCK = (122, 111, 102, 255)  # #7A6F66
ROCK_SHADE = (95, 86, 80, 255)
HEART_RED = (200, 64, 52, 255)  # the red of UI-HEART-FULL.png
HEART_SHADE = (158, 47, 39, 255)


# --- The beetle: 256 x 160, feet on row 152 ---

BW, BH = 256, 160
SHELL = (85, 81, 77, 255)
SHELL_SHADE = (62, 59, 56, 255)
THORN = (58, 55, 53, 255)
THORN_SHADE = (40, 38, 36, 255)
LEG = (62, 59, 56, 255)


def _dome_top(x, cx, cy, rx, ry):
    t = (x - cx) / rx
    return cy - ry * math.sqrt(max(0.0, 1 - t * t))


def _thorn(img, base_x, base_y, half, height, lean):
    tip = (base_x + lean, base_y - height)
    m = poly_mask(BW, BH, [(base_x - half, base_y + 4), tip, (base_x + half, base_y + 4)])
    part(img, m, THORN, THORN_SHADE, light=(-1, 0), shade_depth=half * 0.7)
    # the ember tip: the top 40 % of the thorn
    tx = base_x + lean * 0.6
    ty = base_y - height * 0.6
    hw = half * 0.4
    tipm = ImageChops.multiply(poly_mask(BW, BH, [(tx - hw, ty), tip, (tx + hw, ty)]), m)
    fill(img, tipm, EMBER)


def _leg(img, hip, knee, foot, colour=LEG, width=6.5):
    part(img, line_mask(BW, BH, [hip, knee, foot], width), colour, None, outline=2)


def _beetle_walking(step_a):
    img = blank(BW, BH)
    rng = random.Random(7)
    ground = 152
    cx, cy, rx, ry = 120, 108, 84, 50
    # far legs, darker, behind the body
    for i, x in enumerate((88, 126, 162)):
        s = 1 if (i % 2 == 0) == step_a else -1
        _leg(img, (x + 6, 132), (x + 6 + s * 10, 138), (x + 6 + s * 16, ground - 2), colour=THORN_SHADE, width=5.5)
    # the shell, a dome cut off at the belly line
    dome = clip(ellipse_mask(BW, BH, (cx - rx, cy - ry, cx + rx, cy + ry)), (0, 0, BW, 136))
    part(img, dome, SHELL, SHELL_SHADE, light=(-1, -1), shade_depth=10)
    belly = clip(ellipse_mask(BW, BH, (cx - rx + 8, 118, cx + rx - 4, 146)), (0, 136 - 12, BW, BH))
    part(img, belly, SHELL_SHADE, None, outline=2)
    # two ember seams between the plates
    d = ImageDraw.Draw(img)
    for sx in (96, 144):
        top = _dome_top(sx, cx, cy, rx, ry)
        d.line(sc([(sx, top + 6), (sx + 4, (top + 134) / 2), (sx + 2, 132)]), fill=EMBER,
               width=int(1.6 * S), joint="curve")
    # ash dust on the shell's top
    for _ in range(26):
        x = rng.uniform(52, 190)
        top = _dome_top(x, cx, cy, rx, ry)
        y = rng.uniform(top + 4, top + 22)
        r = rng.uniform(0.8, 1.8)
        d.ellipse(box((x - r, y - r, x + r, y + r)), fill=ASH)
    # the head, low at the front, with mandibles and an eye
    part(img, ellipse_mask(BW, BH, (194, 104, 232, 140)), SHELL, SHELL_SHADE, light=(-1, -1), shade_depth=6)
    part(img, poly_mask(BW, BH, [(224, 124), (248, 120), (236, 128), (246, 136), (226, 134)]), THORN, None,
         outline=2)
    d = ImageDraw.Draw(img)
    d.ellipse(box((213, 111, 223, 121)), fill=(30, 26, 24, 255))
    d.ellipse(box((215, 113, 218, 116)), fill=(235, 232, 225, 255))
    # five thorns standing up along the back: the "do not stomp" tell, by shape
    for bx, h in ((72, 26), (98, 32), (124, 36), (150, 32), (176, 26)):
        _thorn(img, bx, _dome_top(bx, cx, cy, rx, ry) + 3, 9, h, 0)
    # near legs, in front; WALK-B swaps their step
    for i, x in enumerate((80, 118, 156)):
        s = -1 if (i % 2 == 0) == step_a else 1
        _leg(img, (x, 134), (x + s * 12, 141), (x + s * 18, ground))
    return down(img, BW, BH)


def draw_enemy_beetle_walk_a(asset):
    return _beetle_walking(True)


def draw_enemy_beetle_walk_b(asset):
    return _beetle_walking(False)


def draw_enemy_beetle_defeat(asset):
    img = blank(BW, BH)
    ground = 152
    cx, cy, rx, ry = 122, 150, 96, 36
    # legs splayed flat out to the sides
    for x, dx in ((70, -40), (104, -30), (150, 34), (176, 44)):
        _leg(img, (x, 146), (x + dx * 0.55, 142), (x + dx, 150), width=6)
    dome = clip(ellipse_mask(BW, BH, (cx - rx, cy - ry, cx + rx, cy + ry)), (0, 0, BW, 148))
    part(img, dome, SHELL, SHELL_SHADE, light=(-1, -1), shade_depth=8)
    belly = clip(ellipse_mask(BW, BH, (cx - rx + 6, 136, cx + rx - 6, 158)), (0, 0, BW, ground))
    part(img, belly, SHELL_SHADE, None, outline=2)
    part(img, ellipse_mask(BW, BH, (204, 124, 238, 152)), SHELL, SHELL_SHADE, light=(-1, -1), shade_depth=5)
    # the eye shut: a short curved line
    ImageDraw.Draw(img).arc(box((216, 132, 228, 142)), 200, 340, fill=OUTLINE, width=int(2 * S))
    # thorns drooping back
    for bx, h in ((80, 18), (104, 22), (128, 24), (152, 22), (174, 18)):
        _thorn(img, bx, _dome_top(bx, cx, cy, rx, ry) + 2, 7, h, -16)
    # the sword's cut: a pale crack with dark edges across the shell
    crack = [(84, 122), (100, 130), (112, 124), (128, 136), (142, 128), (160, 140)]
    d = ImageDraw.Draw(img)
    d.line(sc(crack), fill=OUTLINE, width=int(5 * S), joint="curve")
    d.line(sc(crack), fill=(226, 221, 212, 255), width=int(2 * S), joint="curve")
    return down(img, BW, BH)


# --- The health pack: 184 x 186, origin in the middle ---

HW, HH = 184, 186


def draw_prop_health_pack(asset):
    # a faint warm glow behind, at least 12 px inside the canvas
    glow = Image.new("L", (HW, HH), 0)
    gd = ImageDraw.Draw(glow)
    for r in range(78, 0, -2):
        gd.ellipse((92 - r, 93 - r, 92 + r, 93 + r), fill=int(70 * (1 - r / 78) ** 1.4))
    glow = glow.filter(ImageFilter.GaussianBlur(4))
    base = Image.new("RGBA", (HW, HH), (255, 214, 150, 0))
    base.putalpha(glow)

    img = blank(HW, HH)
    # the cork
    cork = mask(HW, HH)
    ImageDraw.Draw(cork).rounded_rectangle(box((80, 26, 104, 48)), radius=5 * S, fill=255)
    part(img, cork, (160, 112, 70, 255), (122, 84, 52, 255), light=(-1, 0), shade_depth=6)
    # the neck and lip of glass
    neck = mask(HW, HH)
    ImageDraw.Draw(neck).rounded_rectangle(box((78, 42, 106, 84)), radius=4 * S, fill=255)
    part(img, neck, (214, 228, 230, 255), (176, 194, 198, 255), light=(-1, 0), shade_depth=6)
    # the round belly, filled with the red draught
    part(img, ellipse_mask(HW, HH, (50, 70, 134, 154)), (214, 228, 230, 255), None)
    liquid = ImageChops.multiply(ellipse_mask(HW, HH, (55, 75, 129, 149)),
                                 clip(ellipse_mask(HW, HH, (0, 0, HW, HH)), (0, 86, HW, HH)))
    fill(img, liquid, HEART_RED)
    fill(img, ImageChops.subtract(liquid, shifted(liquid, -int(12 * S), -int(10 * S))), HEART_SHADE)
    d = ImageDraw.Draw(img)
    # a glass highlight, upper left
    d.arc(box((60, 80, 124, 144)), 200, 250, fill=(250, 252, 250, 255), width=int(4 * S))
    # a linen strip around the neck, with a short tail
    strip = mask(HW, HH)
    sd = ImageDraw.Draw(strip)
    sd.rectangle(box((76, 58, 108, 68)), fill=255)
    sd.polygon(sc([(104, 64), (118, 80), (112, 84), (100, 68)]), fill=255)
    part(img, strip, (236, 228, 210, 255), (206, 196, 174, 255), light=(0, -1), shade_depth=3, outline=2)
    # a linen label with a red heart
    part(img, ellipse_mask(HW, HH, (72, 98, 112, 138)), (236, 228, 210, 255), (206, 196, 174, 255),
         light=(-1, -1), shade_depth=4, outline=2)
    heart = mask(HW, HH)
    hd = ImageDraw.Draw(heart)
    hd.ellipse(box((79, 106, 93, 120)), fill=255)
    hd.ellipse(box((91, 106, 105, 120)), fill=255)
    hd.polygon(sc([(80, 115), (104, 115), (92, 130)]), fill=255)
    part(img, heart, HEART_RED, HEART_SHADE, light=(-1, -1), shade_depth=3, outline=1.5)
    return Image.alpha_composite(base, down(img, HW, HH))


# --- The crumbling ledge: 384 x 128, its top at row 16 ---

LW, LH = 384, 128


def _ledge(cracked):
    rng = random.Random(21)
    img = blank(LW, LH)
    # the underside: ragged hanging chunks below the solid slab
    pts = [(2, 78)]
    x = 2
    while x < LW - 2:
        x = min(LW - 2, x + rng.uniform(18, 34))
        edge = min(x, LW - x)
        depth = 82 + min(36, edge * 0.35) * rng.uniform(0.4, 1.0)
        pts.append((x - rng.uniform(4, 9), depth))
        pts.append((x, 80 + rng.uniform(0, 6)))
    pts.append((LW - 2, 78))
    part(img, poly_mask(LW, LH, pts), ROCK_SHADE, (74, 67, 62, 255), light=(0, -1), shade_depth=10)
    # the solid slab, its top level at row 16 across the full width
    slab = poly_mask(LW, LH, [(0, 16), (LW, 16), (LW, 46), (LW - 4, 60), (LW - 1, 80), (1, 80), (4, 58), (0, 42)])
    part(img, slab, ROCK, ROCK_SHADE, light=(0, -1), shade_depth=22, outline=2.5)
    d = ImageDraw.Draw(img)
    # hairline cracks and rock grain
    for _ in range(9):
        x0 = rng.uniform(20, LW - 20)
        y0 = rng.uniform(30, 72)
        line = [(x0, y0)]
        for _ in range(3):
            x0 += rng.uniform(-10, 10)
            y0 += rng.uniform(4, 9)
            line.append((x0, min(y0, 78)))
        d.line(sc(line), fill=(84, 76, 70, 255), width=int(1.2 * S))
    # the thin ash crust on top: its top edge between rows 7 and 12, its base at 22
    crust = [(0, 22), (0, 12)]
    x = 0
    while x < LW:
        x = min(LW, x + rng.uniform(16, 30))
        crust.append((x, rng.uniform(7, 12)))
    crust.append((LW, 22))
    part(img, poly_mask(LW, LH, crust), ASH, ASH_SHADE, light=(0, -1), shade_depth=4, outline=2)
    if cracked:
        # three deep jagged cracks, each with an ember line inside
        for cx in (96, 194, 290):
            line = [(cx, 6)]
            y, x = 6, cx
            while y < 100:
                y += rng.uniform(10, 18)
                x += rng.uniform(-9, 9)
                line.append((x, min(y, 104)))
            d.line(sc(line), fill=OUTLINE, width=int(6 * S), joint="curve")
            d.line(sc(line[1:-1]), fill=EMBER, width=int(2 * S), joint="curve")
        # crumbs falling from the underside
        for _ in range(10):
            x = rng.uniform(40, LW - 40)
            y = rng.uniform(104, 122)
            r = rng.uniform(2, 4.5)
            m = poly_mask(LW, LH, [(x - r, y), (x, y - r), (x + r, y + r * 0.4), (x - r * 0.3, y + r)])
            part(img, m, ROCK_SHADE, None, outline=1.2)
    return down(img, LW, LH)


def draw_env_crumble_ledge(asset):
    return _ledge(False)


def draw_env_crumble_ledge_cracked(asset):
    return _ledge(True)


# --- The ground tile: 448 x 676, the walk line at row 194, seamless at 448 ---

GW, GH, LINE = 448, 676, 194


def draw_env_ash_ground_tile(asset):
    rng = random.Random(33)
    img = blank(GW, GH)

    def wrap(draw_fn):
        # every feature is drawn again one tile to the left and right, so it repeats
        for off in (-GW, 0, GW):
            draw_fn(off)

    # the rock body, banded, darkening to about 60 % at the bottom
    rock = Image.new("RGBA", (GW, GH - LINE), (0, 0, 0, 0))
    px = rock.load()
    for y in range(GH - LINE):
        k = 1.0 - 0.4 * y / (GH - LINE - 1)
        for x in range(GW):
            band = 0.03 * math.sin(2 * math.pi * (y / 46.0 + 0.35 * math.sin(2 * math.pi * x / GW * 2)))
            f = k * (1 + band)
            px[x, y] = (int(122 * f), int(111 * f), int(102 * f), 255)
    img.paste(rock.resize((GW * S, (GH - LINE) * S), Image.Resampling.NEAREST), (0, LINE * S))
    d = ImageDraw.Draw(img)
    # embedded stones
    for _ in range(16):
        x = rng.uniform(0, GW)
        y = rng.uniform(LINE + 40, GH - 20)
        rw = rng.uniform(14, 30)
        rh = rw * rng.uniform(0.5, 0.75)
        shade = 1.0 - 0.4 * (y - LINE) / (GH - LINE)

        def stone(off, x=x, y=y, rw=rw, rh=rh, shade=shade):
            pts = []
            for i in range(7):
                ang = 2 * math.pi * i / 7
                pts.append((x + off + math.cos(ang) * rw * rng.uniform(0.8, 1.0),
                            y + math.sin(ang) * rh * rng.uniform(0.8, 1.0)))
            base = tuple(int(c * shade) for c in (150, 142, 134)) + (255,)
            sh = tuple(int(c * shade) for c in (110, 102, 96)) + (255,)
            part(img, poly_mask(GW, GH, pts), base, sh, light=(-1, -1), shade_depth=5, outline=1.6)
        wrap(stone)
    # dark fissures with ember flecks deep in them
    for _ in range(7):
        x0 = rng.uniform(0, GW)
        y0 = rng.uniform(LINE + 60, GH - 60)
        pts = [(x0, y0)]
        for _ in range(4):
            pts.append((pts[-1][0] + rng.uniform(-14, 14), pts[-1][1] + rng.uniform(10, 20)))

        def fissure(off, pts=pts):
            p = [(x + off, y) for x, y in pts]
            d.line(sc(p), fill=(52, 46, 42, 255), width=int(2.4 * S), joint="curve")
            mx, my = p[2]
            d.ellipse(box((mx - 1.6, my - 1.6, mx + 1.6, my + 1.6)), fill=EMBER)
        wrap(fissure)
    # the pale ash crust, with a straight top edge at the walk line
    d.rectangle(box((0, LINE, GW, LINE + 26)), fill=ASH)
    d.rectangle(box((0, LINE + 18, GW, LINE + 26)), fill=ASH_SHADE)
    d.line(sc([(0, LINE), (GW, LINE)]), fill=(94, 90, 85, 255), width=int(2 * S))
    for i in range(0, GW, 8):  # its wavy lower edge into the rock
        y = LINE + 26 + 3 * math.sin(2 * math.pi * i / GW * 7)
        d.ellipse(box((i - 5, y - 4, i + 5, y + 3)), fill=ASH_SHADE)
    # low ash drifts and pebbles above the line, none higher than row 146
    for _ in range(5):
        x = rng.uniform(0, GW)
        w = rng.uniform(50, 110)
        h = rng.uniform(8, 18)

        def drift(off, x=x, w=w, h=h):
            m = clip(ellipse_mask(GW, GH, (x + off - w / 2, LINE - h, x + off + w / 2, LINE + h)), (0, 0, GW, LINE + 1))
            part(img, m, (214, 210, 202, 255), None, outline=0)
        wrap(drift)
    for _ in range(9):
        x = rng.uniform(0, GW)
        r = rng.uniform(3, 6)

        def pebble(off, x=x, r=r):
            m = ellipse_mask(GW, GH, (x + off - r, LINE - r * 1.4, x + off + r, LINE + 1))
            part(img, m, (140, 132, 124, 255), (104, 97, 91, 255), light=(-1, -1), shade_depth=2, outline=1.2)
        wrap(pebble)
    # two charred twigs
    for x, ang in ((140, -0.35), (360, 0.3)):
        def twig(off, x=x, ang=ang):
            p = [(x + off, LINE - 2), (x + off + 26 * math.cos(ang), LINE - 2 - 10 - 26 * abs(math.sin(ang)))]
            part(img, line_mask(GW, GH, p, 2.6), (70, 64, 60, 255), None, outline=1)
        wrap(twig)
    return down(img, GW, GH)


# --- The sky: 1920 x 1080, opaque ---

def draw_env_ashen_sky(asset):
    W, H = 1920, 1080
    rng = random.Random(44)
    sky = Image.new("RGB", (W, H))
    px = sky.load()
    stops = [(0, (190, 186, 179)), (380, (207, 204, 197)), (600, (220, 218, 211)), (850, (216, 213, 206)),
             (900, (176, 170, 163)), (1080, (94, 85, 80))]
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

    # the pale sun through the haze, upper right
    halo = layer()
    hd = ImageDraw.Draw(halo)
    for r in range(320, 60, -8):
        hd.ellipse((1480 - r, 210 - r, 1480 + r, 210 + r), fill=(246, 244, 238, int(70 * (1 - r / 320) ** 1.6)))
    sky = Image.alpha_composite(sky, blur(halo, 18))
    sun = layer()
    ImageDraw.Draw(sun).ellipse((1420, 150, 1540, 270), fill=(244, 242, 236, 200))
    sky = Image.alpha_composite(sky, blur(sun, 6))
    # haze streaks
    streaks = layer()
    sd = ImageDraw.Draw(streaks)
    for _ in range(14):
        y = rng.uniform(60, 560)
        x = rng.uniform(-300, W)
        w = rng.uniform(500, 1100)
        h = rng.uniform(14, 40)
        sd.ellipse((x, y, x + w, y + h), fill=rng.choice([(232, 230, 224, 46), (176, 171, 164, 30)]))
    sky = Image.alpha_composite(sky, blur(streaks, 14))

    def ridge(base_y, top_y, tone, blur_r, seed):
        # a faint layer of flat-topped mesas, fading into the haze below
        r = random.Random(seed)
        m = layer()
        pts = [(0, H)]
        x = -40
        while x < W + 80:
            run = r.uniform(120, 320)
            if r.random() < 0.45:
                top = top_y + r.uniform(-20, 20)
                pts += [(x, base_y), (x + 30, top), (x + run - 30, top), (x + run, base_y)]
            else:
                pts += [(x, base_y + r.uniform(-14, 6))]
            x += run
        pts += [(W, H)]
        ImageDraw.Draw(m).polygon(pts, fill=tone)
        fade = Image.new("L", (W, H), 0)
        fd = ImageDraw.Draw(fade)
        for yy in range(H):
            fd.line([(0, yy), (W, yy)], fill=255 if yy < base_y else max(0, int(255 * (1 - (yy - base_y) / 90))))
        m.putalpha(ImageChops.multiply(m.getchannel("A"), fade))
        return blur(m, blur_r)

    sky = Image.alpha_composite(sky, ridge(560, 470, (198, 194, 187, 150), 3, 5))
    sky = Image.alpha_composite(sky, ridge(600, 525, (188, 183, 176, 150), 2, 6))
    # three small pale dead trees, far off
    trees = layer()
    td = ImageDraw.Draw(trees)
    for tx, ty, hgt in ((310, 548, 64), (1180, 590, 48), (1700, 586, 56)):
        col = (166, 160, 152, 210)
        td.line([(tx, ty), (tx + 2, ty - hgt)], fill=col, width=3)
        for k, (bx, by) in enumerate(((-16, -0.75), (14, -0.6), (-10, -0.95), (12, -0.9))):
            sy = ty - hgt * (0.45 + 0.13 * k)
            td.line([(tx + 1, sy), (tx + bx, ty + hgt * by)], fill=col, width=2)
    sky = Image.alpha_composite(sky, blur(trees, 0.8))
    # sparse ember flecks, above the calm band behind Rudy
    flecks = layer()
    fd = ImageDraw.Draw(flecks)
    for _ in range(24):
        x = rng.uniform(40, W - 40)
        y = rng.uniform(80, 560)
        r = rng.uniform(1.2, 2.6)
        fd.ellipse((x - r, y - r, x + r, y + r), fill=(181, 100, 60, int(rng.uniform(110, 200))))
    sky = Image.alpha_composite(sky, blur(flecks, 0.6))
    # fine grain
    noise = Image.frombytes("L", (W, H), bytes(125 + (b % 7) for b in rng.randbytes(W * H)))
    r_, g_, b_, a_ = sky.split()
    r_, g_, b_ = (ImageChops.add(c, noise, 1.0, -128) for c in (r_, g_, b_))
    return Image.merge("RGBA", (r_, g_, b_, a_))


# --- The grey goblin: Level 1's goblin frames, recoloured; 358 x 282, origin (179, 269) ---

def _recolour_goblin(frame):
    """A goblin of the ash wastes from one of Level 1's goblin frames."""
    im = game_image(f"content/goblin/frames/{frame}.png")
    out = []
    for r, g, b, a in im.getdata():
        if a == 0:
            out.append((r, g, b, a))
            continue
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        if v < 0.24:  # the outline and the darkest lines stay as they are
            out.append((r, g, b, a))
        elif 0.15 <= h <= 0.55:  # the green skin: ash grey with a faint cool tint
            l = lum + 4
            out.append((int(min(255, l - 3)), int(min(255, l - 2)), int(min(255, l + 2)), a))
        elif 0.02 <= h < 0.15 and s > 0.18:  # the brown tunic and rope: soot charcoal
            l = lum * 0.48 + 12
            out.append((int(l + 3), int(l + 1), int(l), a))
        else:  # the nose, mouth and eyes: mostly grey
            out.append((int(r * 0.35 + lum * 0.65), int(g * 0.35 + lum * 0.65), int(b * 0.35 + lum * 0.65), a))
    res = Image.new("RGBA", im.size)
    res.putdata(out)
    return res


def draw_enemy_goblin_grey_walk_a(asset):
    return _recolour_goblin("ENEMY-GOBLIN-WALK-A")


def draw_enemy_goblin_grey_walk_b(asset):
    return _recolour_goblin("ENEMY-GOBLIN-WALK-B")


def draw_enemy_goblin_grey_squash(asset):
    return _recolour_goblin("ENEMY-GOBLIN-SQUASH")
