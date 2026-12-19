"""Level 4, The port and the crossing: one stand-in drawing per row of
game/content/level_4/art/placeholders.json (CHANGE-BRIEF.md, Revision 11,
R11.2, the art table; Revision 7, R7.3).

Run through the driver, never on its own:

    python3 tools/draw_stand_ins.py level_4

Each draw_ function returns its row's image, RGBA, at the row's texture size,
with the row's origin where the scene's Sprite2D offset points. The looks
follow the GDD (../assignment-8/pitch/GDD.md:214-220, :280, :291): dusk at
sea; wet timber, canvas sails, rope, dark water; the sail and the dusk sky
bright, the timber and the sea dark, and the sea always below the deck. No
image prompts exist for this level. Names starting with "_" are helpers for
these drawings. Characters are drawn facing right; the game mirrors them
(flip_h) when they face left. The archers and pirate goblins are recoloured
from Level 1's goblin frames, with their bows, quivers, bandanas and stripes
drawn in code.

Drawn by Claude Code (Claude Opus 5.5) in the Level 4 session, 2026-12-18.
My own images replace these files later, under the same names.
"""
import colorsys
import math
import random

from PIL import Image, ImageChops, ImageDraw

from draw_stand_ins import (OUTLINE, S, blank, blur, box, down, ellipse_mask, fill, game_image, line_mask, mask, part,
                            poly_mask, sc)

WET = (120, 96, 76, 255)  # wet wharf timber
WET_SHADE = (88, 70, 56, 255)
WET_LIGHT = (150, 124, 100, 255)
PILE = (70, 54, 44, 255)
PILE_SHADE = (50, 38, 32, 255)
WATER = (30, 44, 64)
WATER_DEEP = (18, 26, 42)
DECK = (182, 136, 86, 255)  # Rudy's ship: honey planks
DECK_SHADE = (146, 104, 64, 255)
HULL = (96, 64, 44, 255)
HULL_SHADE = (72, 48, 34, 255)
WALE = (156, 112, 70, 255)
TAR = (84, 66, 56, 255)  # the pirates' ship
TAR_SHADE = (62, 48, 42, 255)
PHULL = (54, 42, 40, 255)
PHULL_SHADE = (40, 30, 30, 255)
STRIPE = (150, 44, 38, 255)
STRIPE_SHADE = (116, 32, 30, 255)
SPAR = (146, 106, 66, 255)
SPAR_SHADE = (110, 78, 48, 255)
ROPE = (176, 146, 98, 255)
ROPE_SHADE = (132, 106, 70, 255)
TARRED = (112, 86, 56, 255)
TARRED_SHADE = (80, 60, 40, 255)
CANVAS = (238, 226, 196, 255)
CANVAS_SHADE = (204, 188, 154, 255)
DARK_SAIL = (88, 74, 70, 255)
DARK_SAIL_SHADE = (66, 54, 52, 255)
PATCH = (128, 104, 80, 255)
CRATE = (176, 138, 88, 255)
CRATE_SHADE = (138, 104, 64, 255)
CRATE_DARK = (108, 80, 50, 255)
WALL = (118, 98, 80, 255)
WALL_SHADE = (92, 76, 62, 255)
ROOF = (86, 70, 66, 255)
ROOF_SHADE = (64, 52, 50, 255)
DOOR = (72, 56, 46, 255)
LANTERN = (255, 206, 120, 255)
BOW = (124, 84, 48, 255)
BOW_SHADE = (92, 60, 34, 255)
STRING = (232, 222, 196, 255)
SHAFT = (96, 70, 46, 255)
IRON = (120, 124, 130, 255)
IRON_SHADE = (84, 88, 94, 255)
FLETCH = (236, 230, 214, 255)
FLETCH_SHADE = (200, 190, 170, 255)
QUIVER = (110, 70, 44, 255)
QUIVER_SHADE = (82, 52, 32, 255)
BANDANA = (196, 46, 40, 255)
BANDANA_SHADE = (150, 32, 30, 255)


def _wrap(w, draw_fn):
    """Draws a feature at -w, 0 and +w, so a tile repeats without a seam."""
    for off in (-w, 0, w):
        draw_fn(off)


def _band(img, y0, y1, colour, w):
    ImageDraw.Draw(img).rectangle(box((0, y0, w, y1)), fill=colour)


def _water(img, w, y0, y1, rng):
    """Dark water from row y0 to y1, deeper toward the bottom, with gold glints."""
    d = ImageDraw.Draw(img)
    for y in range(y0, y1):
        t = (y - y0) / max(1, y1 - y0)
        c = tuple(int(WATER[k] + (WATER_DEEP[k] - WATER[k]) * t) for k in range(3)) + (255,)
        d.rectangle(box((0, y, w, y + 1)), fill=c)
    for _ in range(14):
        x = rng.uniform(0, w)
        y = rng.uniform(y0 + 8, y1 - 8)
        ln = rng.uniform(10, 26)
        a = int(rng.uniform(60, 130) * (1 - (y - y0) / (y1 - y0)))

        def glint(off, x=x, y=y, ln=ln, a=a):
            d.line(sc([(x + off - ln / 2, y), (x + off + ln / 2, y)]), fill=(214, 176, 110, a), width=int(1.6 * S))
        _wrap(w, glint)


# --- The ground tiles: 448 x 676, the walk line at row 194, seamless at 448 ---

GW, GH, LINE = 448, 676, 194


def draw_env_wharf_tile(asset):
    rng = random.Random(401)
    img = blank(GW, GH)
    _water(img, GW, LINE + 40, GH, rng)
    # piles under the boards, every 112 px, with a cross brace between two
    for x in (40, 152, 264, 376):
        part(img, mask_rect(x - 13, LINE + 30, x + 13, GH), PILE, PILE_SHADE, light=(-1, 0), shade_depth=6,
             outline=2)
        for k in range(4):  # weed and wet marks near the waterline
            y = LINE + 150 + k * 9
            ImageDraw.Draw(img).line(sc([(x - 12, y), (x + 12, y + 3)]), fill=(58, 70, 52, 255), width=int(2 * S))
    part(img, line_mask(GW, GH, [(40, LINE + 60), (152, LINE + 200)], 7), PILE_SHADE, None, outline=1.6)
    part(img, line_mask(GW, GH, [(264, LINE + 200), (376, LINE + 60)], 7), PILE_SHADE, None, outline=1.6)
    # the boards' thickness: a beam under the walk line
    part(img, mask_rect(-4, LINE, GW + 4, LINE + 40), WET, WET_SHADE, light=(0, -1), shade_depth=10, outline=2.2)
    d = ImageDraw.Draw(img)
    d.line(sc([(0, LINE + 2), (GW, LINE + 2)]), fill=WET_LIGHT, width=int(3 * S))
    for x in range(0, GW, 112):  # board ends and nail heads
        d.line(sc([(x + 56, LINE + 4), (x + 56, LINE + 38)]), fill=WET_SHADE, width=int(2 * S))
        for y in (LINE + 12, LINE + 28):
            d.ellipse(box((x + 48, y - 2, x + 52, y + 2)), fill=(60, 50, 44, 255))
            d.ellipse(box((x + 60, y - 2, x + 64, y + 2)), fill=(60, 50, 44, 255))
    # a puddle sheen and a coil of rope above the line, none higher than row 166
    d.ellipse(box((110, LINE - 4, 190, LINE + 3)), fill=(160, 150, 150, 120))
    for r in (14, 10, 6):
        m = ellipse_mask(GW, GH, (330 - r * 1.6, LINE - r * 1.1 - 2, 330 + r * 1.6, LINE + 2))
        part(img, m, ROPE, ROPE_SHADE, light=(-1, -1), shade_depth=2, outline=1.4)
    return down(img, GW, GH)


def mask_rect(x0, y0, x1, y1, w=GW, h=GH):
    m = mask(w, h)
    ImageDraw.Draw(m).rectangle(box((x0, y0, x1, y1)), fill=255)
    return m


def _ship_tile(seed, plank, plank_shade, hull, hull_shade, wale, wale_shade, portholes):
    rng = random.Random(seed)
    img = blank(GW, GH)
    waterline = 600
    _water(img, GW, waterline, GH, rng)
    # the hull's strakes, from the rail down to the waterline
    part(img, mask_rect(-4, LINE + 34, GW + 4, waterline + 6), hull, hull_shade, light=(0, -1), shade_depth=10,
         outline=2.2)
    d = ImageDraw.Draw(img)
    for y in range(LINE + 70, waterline, 36):
        d.line(sc([(0, y), (GW, y)]), fill=hull_shade, width=int(2.2 * S))
        for x in range(int(rng.uniform(0, 80)), GW, 160):  # butt joints, staggered
            d.line(sc([(x, y), (x, y + 36)]), fill=hull_shade, width=int(1.6 * S))
    # the wale, a thick band along the hull
    part(img, mask_rect(-4, LINE + 96, GW + 4, LINE + 124), wale, wale_shade, light=(0, -1), shade_depth=6,
         outline=2)
    if portholes:
        for cx in (112, 336):
            part(img, ellipse_mask(GW, GH, (cx - 22, LINE + 160, cx + 22, LINE + 204)), (168, 150, 120, 255),
                 (130, 114, 90, 255), outline=2)
            part(img, ellipse_mask(GW, GH, (cx - 14, LINE + 168, cx + 14, LINE + 196)), (40, 48, 64, 255), None,
                 outline=0)
    else:
        for cx in (112, 336):  # shut gunports
            part(img, mask_rect(cx - 26, LINE + 156, cx + 26, LINE + 202), (70, 54, 48, 255), (52, 40, 36, 255),
                 light=(-1, -1), shade_depth=4, outline=2)
            d.line(sc([(cx - 26, LINE + 179), (cx + 26, LINE + 179)]), fill=OUTLINE, width=int(1.6 * S))
    # the deck planks' edge and the rail cap
    part(img, mask_rect(-4, LINE, GW + 4, LINE + 34), plank, plank_shade, light=(0, -1), shade_depth=8, outline=2.2)
    d.line(sc([(0, LINE + 2), (GW, LINE + 2)]), fill=tuple(min(255, c + 28) for c in plank[:3]) + (255,),
           width=int(3 * S))
    for x in range(0, GW, 64):
        d.line(sc([(x + 20, LINE + 6), (x + 20, LINE + 32)]), fill=plank_shade, width=int(1.6 * S))
    # wet sheen at the waterline
    d.line(sc([(0, waterline + 2), (GW, waterline + 2)]), fill=(150, 170, 190, 160), width=int(2 * S))
    return down(img, GW, GH)


def draw_env_deck_tile(asset):
    return _ship_tile(402, DECK, DECK_SHADE, HULL, HULL_SHADE, WALE, (120, 84, 52, 255), True)


def draw_env_pirate_deck_tile(asset):
    return _ship_tile(403, TAR, TAR_SHADE, PHULL, PHULL_SHADE, STRIPE, STRIPE_SHADE, False)


# --- A spar: 448 x 64, its top (the walk line) at row 16; the gangplank, ratlines and yards ---

def draw_env_spar_tile(asset):
    W, H = 448, 64
    img = blank(W, H)
    part(img, mask_rect(-4, 16, W + 4, 62, W, H), SPAR, SPAR_SHADE, light=(0, -1), shade_depth=10, outline=2.2)
    d = ImageDraw.Draw(img)
    d.line(sc([(0, 19), (W, 19)]), fill=(178, 136, 92, 255), width=int(2.5 * S))
    for x in range(0, W, 30):  # grain
        d.line(sc([(x, 34), (x + 18, 36)]), fill=SPAR_SHADE, width=int(1.2 * S))
    for cx in (56, 168, 280, 392):  # rope lashings
        for k in range(3):
            part(img, line_mask(W, H, [(cx - 9 + k * 7, 12), (cx - 5 + k * 7, 64)], 4), ROPE, ROPE_SHADE,
                 light=(-1, 0), shade_depth=1.4, outline=1.2)
    return down(img, W, H)


# --- The warehouse: 1232 x 600; its box from (16, 32) to (1216, 592), the roof on row 32 ---

def draw_env_warehouse(asset):
    W, H = 1232, 600
    rng = random.Random(404)
    img = blank(W, H)
    # walls of vertical planks
    part(img, mask_rect(16, 40, 1216, 592, W, H), WALL, WALL_SHADE, light=(-1, -1), shade_depth=14, outline=2.5)
    d = ImageDraw.Draw(img)
    for x in range(16, 1216, 40):
        d.line(sc([(x, 64), (x, 590)]), fill=WALL_SHADE, width=int(2 * S))
        if rng.random() < 0.3:
            y = rng.uniform(120, 520)
            d.line(sc([(x + 6, y), (x + 34, y)]), fill=(100, 82, 66, 255), width=int(1.4 * S))
    # stone footing
    part(img, mask_rect(10, 572, 1222, 600, W, H), (120, 116, 108, 255), (96, 92, 86, 255), light=(0, -1),
         shade_depth=4, outline=2)
    for x in range(10, 1222, 64):
        d.line(sc([(x, 574), (x, 598)]), fill=(90, 86, 80, 255), width=int(1.4 * S))
    # the loading door, cross-braced, and a small window
    part(img, mask_rect(520, 300, 760, 572, W, H), DOOR, (56, 44, 36, 255), light=(-1, -1), shade_depth=8,
         outline=2.5)
    for a, b in (((520, 300), (760, 572)), ((760, 300), (520, 572))):
        part(img, line_mask(W, H, [a, b], 10), (96, 74, 58, 255), None, outline=1.6)
    part(img, mask_rect(240, 180, 340, 260, W, H), (60, 66, 84, 255), None, outline=2.5)
    d.line(sc([(290, 180), (290, 260)]), fill=OUTLINE, width=int(3 * S))
    d.line(sc([(240, 220), (340, 220)]), fill=OUTLINE, width=int(3 * S))
    d.rectangle(box((248, 188, 286, 216)), fill=(214, 170, 110, 255))  # a lamp lit inside
    # a lantern by the door, glowing
    glow = blank(W, H)
    ImageDraw.Draw(glow).ellipse(box((840, 240, 940, 340)), fill=(255, 200, 110, 120))
    img.alpha_composite(blur(glow, 18 * S))
    part(img, mask_rect(878, 270, 902, 306, W, H), LANTERN, (220, 160, 80, 255), outline=1.8)
    part(img, line_mask(W, H, [(890, 270), (890, 250), (930, 250)], 3), (60, 50, 44, 255), None, outline=0)
    # the flat roof: a dark shingled slab, its top on row 32, eaves 16 px either side
    part(img, mask_rect(0, 32, W, 72, W, H), ROOF, ROOF_SHADE, light=(0, -1), shade_depth=10, outline=2.5)
    for x in range(0, W, 48):
        d.line(sc([(x, 36), (x + 8, 70)]), fill=ROOF_SHADE, width=int(1.6 * S))
    d.line(sc([(0, 34), (W, 34)]), fill=(118, 100, 94, 255), width=int(2.5 * S))
    # a sign board: blank planks, no lettering
    part(img, mask_rect(480, 100, 800, 150, W, H), (150, 118, 80, 255), (120, 92, 62, 255), light=(-1, -1),
         shade_depth=4, outline=2)
    return down(img, W, H)


# --- One crate: 256 x 256; its box from (8, 8) to (248, 248) ---

def draw_env_crate(asset):
    W, H = 256, 256
    img = blank(W, H)
    part(img, mask_rect(8, 8, 248, 248, W, H), CRATE, CRATE_SHADE, light=(-1, -1), shade_depth=10, outline=2.5)
    d = ImageDraw.Draw(img)
    for y in range(8, 248, 48):  # boards
        d.line(sc([(10, y), (246, y)]), fill=CRATE_SHADE, width=int(1.6 * S))
    # the frame and the diagonal brace
    for b in ((8, 8, 248, 30), (8, 226, 248, 248), (8, 8, 30, 248), (226, 8, 248, 248)):
        part(img, mask_rect(*b, W, H), CRATE_DARK, None, outline=1.6)
    part(img, line_mask(W, H, [(30, 226), (226, 30)], 18), CRATE_DARK, None, outline=1.6)
    # a stencilled mark: an anchor in a ring, no lettering
    d.ellipse(box((150, 150, 210, 210)), outline=(80, 58, 38, 255), width=int(4 * S))
    d.line(sc([(180, 160), (180, 200)]), fill=(80, 58, 38, 255), width=int(4 * S))
    d.line(sc([(166, 196), (180, 204), (194, 196)]), fill=(80, 58, 38, 255), width=int(4 * S), joint="curve")
    # rope bound round it
    part(img, line_mask(W, H, [(4, 128), (252, 128)], 8), ROPE, ROPE_SHADE, light=(0, -1), shade_depth=2,
         outline=1.4)
    return down(img, W, H)


# --- A mast: 400 x 1720; its foot at (200, 1712), the top of the view at row 0 ---

def _mast(sail, sail_shade, patched, pennant):
    W, H = 400, 1720
    img = blank(W, H)
    # the pole, tapering a little toward its cap
    part(img, poly_mask(W, H, [(176, 1716), (224, 1716), (216, 60), (184, 60)]), SPAR, SPAR_SHADE, light=(-1, 0),
         shade_depth=9, outline=2.5)
    d = ImageDraw.Draw(img)
    for y in range(120, 1700, 220):  # iron hoops
        d.line(sc([(180, y), (220, y)]), fill=IRON_SHADE, width=int(5 * S))
    part(img, mask_rect(178, 40, 222, 64, W, H), SPAR_SHADE, None, outline=2)  # the cap
    # an upper yard (scenery) with its sail furled along it
    part(img, mask_rect(12, 380, 388, 404, W, H), SPAR, SPAR_SHADE, light=(0, -1), shade_depth=5, outline=2)
    bundle = [(20, 404)]
    for k in range(13):
        x = 20 + k * 30
        bundle.append((x + 15, 446 + 10 * math.sin(k * 1.7)))
    bundle.append((380, 404))
    part(img, poly_mask(W, H, bundle), sail, sail_shade, light=(0, -1), shade_depth=12, outline=2.2)
    for x in range(40, 380, 60):  # gaskets tying the bundle
        part(img, line_mask(W, H, [(x, 400), (x + 4, 450)], 5), ROPE, ROPE_SHADE, light=(-1, 0), shade_depth=1.4,
             outline=1.2)
    if patched:
        for x, y in ((90, 418), (250, 424)):
            part(img, mask_rect(x, y, x + 34, y + 18, W, H), PATCH, None, outline=1.4)
    # shrouds: two rope lines down from the cap, inside the canvas
    for x in (20, 380):
        d.line(sc([(200, 70), (x, 1500)]), fill=(70, 56, 44, 200), width=int(3 * S))
    for y in range(700, 1500, 90):  # their rungs, scenery only
        t = (y - 70) / 1430
        d.line(sc([(200 + (20 - 200) * t, y), (200 + (380 - 200) * t, y)]), fill=(70, 56, 44, 150),
               width=int(2 * S))
    if pennant:
        part(img, poly_mask(W, H, [(222, 44), (330, 64), (222, 84)]), BANDANA, BANDANA_SHADE, light=(0, -1),
             shade_depth=4, outline=1.8)
    return down(img, W, H)


def draw_env_mast_a(asset):
    return _mast(CANVAS, CANVAS_SHADE, False, False)


def draw_env_mast_b(asset):
    return _mast(DARK_SAIL, DARK_SAIL_SHADE, True, True)


# --- A rope: 32 x 544; its top centre at (16, 8), 520 px to the plank ---

def draw_env_rope(asset):
    W, H = 32, 544
    img = blank(W, H)
    for phase, col in ((0.0, TARRED), (math.pi, (128, 100, 66, 255))):
        pts = [(16 + 4 * math.sin(2 * math.pi * y / 26 + phase), y) for y in range(8, 537, 4)]
        part(img, line_mask(W, H, pts, 5.5), col, TARRED_SHADE, light=(-1, 0), shade_depth=1.6, outline=1.6)
    return down(img, W, H)


# --- The rope plank: 384 x 96; its box's top centre at (192, 16), ropes at x 64 and 320 ---

def draw_env_rope_plank(asset):
    W, H = 384, 96
    img = blank(W, H)
    top, low = 16, 64
    m = mask(W, H)
    ImageDraw.Draw(m).rounded_rectangle(box((32, top, 352, low)), radius=6 * S, fill=255)
    part(img, m, SPAR, SPAR_SHADE, light=(0, -1), shade_depth=12, outline=2.5)
    d = ImageDraw.Draw(img)
    for k in range(2):
        y = top + 16 + k * 16
        d.line(sc([(48, y), (192, y + 2), (336, y)]), fill=SPAR_SHADE, width=int(1.6 * S), joint="curve")
    for cx in (64, 320):  # the ropes' knots
        part(img, ellipse_mask(W, H, (cx - 14, 0, cx + 14, top + 8)), TARRED, TARRED_SHADE, light=(-1, -1),
             shade_depth=3, outline=1.6)
        for k in range(3):
            part(img, line_mask(W, H, [(cx - 10 + k * 9, top - 2), (cx - 6 + k * 9, low + 4)], 4), TARRED,
                 TARRED_SHADE, light=(-1, 0), shade_depth=1.4, outline=1.2)
    return down(img, W, H)


# --- The boom over the gap: 1800 x 64; from x 6200 to 7100, rope blocks at 440 and 1360 ---

def draw_env_boom(asset):
    W, H = 1800, 64
    img = blank(W, H)
    part(img, poly_mask(W, H, [(0, 18), (W, 22), (W, 42), (0, 48)]), SPAR, SPAR_SHADE, light=(0, -1),
         shade_depth=8, outline=2.2)
    d = ImageDraw.Draw(img)
    for x in range(0, W, 36):
        d.line(sc([(x, 30), (x + 20, 32)]), fill=SPAR_SHADE, width=int(1.2 * S))
    for cx in (440, 1360):  # the blocks the ropes hang from
        part(img, ellipse_mask(W, H, (cx - 20, 26, cx + 20, 62)), (98, 74, 52, 255), (72, 54, 38, 255),
             light=(-1, -1), shade_depth=4, outline=2)
        d.ellipse(box((cx - 6, 38, cx + 6, 50)), fill=IRON_SHADE)
    for cx in (220, 900, 1580):  # lashings
        for k in range(3):
            part(img, line_mask(W, H, [(cx - 9 + k * 7, 14), (cx - 5 + k * 7, 52)], 4), ROPE, ROPE_SHADE,
                 light=(-1, 0), shade_depth=1.4, outline=1.2)
    return down(img, W, H)


# --- The goblins of the port: Level 1's goblin frames, recoloured; 358 x 282, origin (179, 269) ---

FW, FH = 358, 282


def _recolour(frame, skin, tunic_fn):
    """One of Level 1's goblin frames with its skin and tunic recoloured.
    skin(lum) gives the skin's colour; tunic_fn(x, y, lum) the tunic's."""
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
            if v < 0.24:  # the outline and the darkest lines stay as they are
                po[x, y] = (r, g, b, a)
            elif 0.15 <= h <= 0.55:  # the green skin
                po[x, y] = skin(lum) + (a,)
            elif 0.02 <= h < 0.15 and s > 0.18:  # the brown tunic and rope
                po[x, y] = tunic_fn(x, y, lum) + (a,)
            else:
                po[x, y] = (r, g, b, a)
    return out


def _clamp(c):
    return tuple(max(0, min(255, int(v))) for v in c)


def _archer_skin(lum):
    return _clamp((lum * 0.92 + 18, lum * 0.98 + 8, lum * 0.62))  # a dusky olive


def _archer_tunic(x, y, lum):
    return _clamp((lum * 0.55 + 8, lum * 0.66 + 10, lum * 0.42 + 4))  # a dark green leather


def _pirate_skin(lum):
    return _clamp((lum * 0.86 + 14, lum * 1.02 + 6, lum * 0.78))  # Level 1's green, a little warmer


def _pirate_tunic(x, y, lum):
    k = lum / 140.0
    if (y // 12) % 2:
        return _clamp((236 * k, 226 * k, 206 * k))  # cream stripes
    return _clamp((54 * k + 10, 66 * k + 12, 110 * k + 18))  # navy stripes


def _quiver(img):
    """A quiver on its back, behind the body, arrows showing at its top."""
    m = poly_mask(FW, FH, [(112, 118), (138, 108), (166, 204), (142, 214)])
    part(img, m, QUIVER, QUIVER_SHADE, light=(-1, -1), shade_depth=4, outline=2)
    for k, (fx, fy) in enumerate(((112, 98), (122, 92), (132, 96))):
        part(img, line_mask(FW, FH, [(fx + 8, fy + 18), (fx, fy)], 3), SHAFT, None, outline=1)
        part(img, poly_mask(FW, FH, [(fx - 6, fy - 4), (fx + 4, fy - 10), (fx + 6, fy + 4)]), FLETCH, FLETCH_SHADE,
             outline=1.2)


def _bow(img, top, bottom, bend, string_x=None, arrow=False):
    """A bow from `top` to `bottom`, bowed out by `bend` px toward +x; its
    string straight between the tips, or pulled back to string_x with an arrow
    on it."""
    (tx, ty), (bx, by) = top, bottom
    mx, my = (tx + bx) / 2, (ty + by) / 2
    pts = []
    for i in range(21):
        t = i / 20
        x = tx + (bx - tx) * t + bend * math.sin(math.pi * t)
        y = ty + (by - ty) * t
        pts.append((x, y))
    if string_x is None:
        ImageDraw.Draw(img).line(sc([top, bottom]), fill=STRING, width=int(1.8 * S))
    else:
        ImageDraw.Draw(img).line(sc([top, (string_x, my), bottom]), fill=STRING, width=int(1.8 * S))
    part(img, line_mask(FW, FH, pts, 7), BOW, BOW_SHADE, light=(-1, 0), shade_depth=2, outline=1.8)
    part(img, ellipse_mask(FW, FH, (mx + bend - 6, my - 9, mx + bend + 6, my + 9)), (82, 54, 34, 255), None,
         outline=1.4)  # the grip
    if arrow:
        tip = mx + bend + 46
        part(img, line_mask(FW, FH, [(string_x, my), (tip - 10, my)], 3.5), SHAFT, None, outline=1.2)
        part(img, poly_mask(FW, FH, [(tip - 12, my - 7), (tip + 4, my), (tip - 12, my + 7)]), IRON, IRON_SHADE,
             outline=1.4)
        part(img, poly_mask(FW, FH, [(string_x + 2, my), (string_x + 16, my - 8), (string_x + 20, my)]), FLETCH,
             FLETCH_SHADE, outline=1.2)


def _layered(back_fn, body, front_fn):
    """The recoloured body at its own pixels, with drawings behind and in front
    of it, each drawn supersampled and scaled down first."""
    back, front = blank(FW, FH), blank(FW, FH)
    back_fn(back)
    front_fn(front)
    return Image.alpha_composite(Image.alpha_composite(down(back, FW, FH), body), down(front, FW, FH))


def _archer(frame, pose):
    body = _recolour(frame, _archer_skin, _archer_tunic)
    return _layered(_quiver, body, lambda img: _archer_bow(img, pose))


def _archer_bow(img, pose):
    if pose == "idle":  # the bow held low and forward, its tip toward the ground
        _bow(img, (214, 150), (262, 262), 16)
    elif pose == "draw":  # bent hard at chest height, the arrow pulled back: the tell
        _bow(img, (238, 62), (238, 228), 30, string_x=192, arrow=True)
    elif pose == "shoot":  # at chest height, the string forward, the arrow gone
        _bow(img, (240, 66), (240, 224), 18)


def draw_enemy_archer_idle(asset):
    return _archer("ENEMY-GOBLIN-WALK-A", "idle")


def draw_enemy_archer_draw(asset):
    return _archer("ENEMY-GOBLIN-WALK-A", "draw")


def draw_enemy_archer_shoot(asset):
    return _archer("ENEMY-GOBLIN-WALK-B", "shoot")


def _snapped_bow(img):
    """The bow, snapped in two, lying in front of it."""
    part(img, line_mask(FW, FH, [(250, 262), (290, 250), (318, 252)], 6), BOW, BOW_SHADE, light=(-1, -1),
         shade_depth=2, outline=1.6)
    part(img, line_mask(FW, FH, [(296, 268), (330, 262), (350, 266)], 6), BOW, BOW_SHADE, light=(-1, -1),
         shade_depth=2, outline=1.6)


def draw_enemy_archer_squash(asset):
    body = _recolour("ENEMY-GOBLIN-SQUASH", _archer_skin, _archer_tunic)
    return _layered(lambda img: None, body, _snapped_bow)


def _pirate(frame, squashed=False):
    body = _recolour(frame, _pirate_skin, _pirate_tunic)
    return _layered(lambda img: None, body, lambda img: _pirate_gear(img, squashed))


def _pirate_gear(img, squashed):
    if squashed:  # the bandana knocked off, lying beside it
        part(img, poly_mask(FW, FH, [(30, 250), (78, 236), (92, 256), (40, 266)]), BANDANA, BANDANA_SHADE,
             light=(-1, -1), shade_depth=3, outline=1.8)
    else:  # a red bandana over the crown, its knot and tails behind
        part(img, poly_mask(FW, FH, [(150, 52), (172, 30), (206, 22), (232, 34), (236, 56), (196, 50), (160, 62)]),
             BANDANA, BANDANA_SHADE, light=(-1, -1), shade_depth=4, outline=2)
        part(img, ellipse_mask(FW, FH, (140, 50, 160, 68)), BANDANA, BANDANA_SHADE, outline=1.8)
        part(img, poly_mask(FW, FH, [(142, 62), (118, 82), (128, 88), (150, 66)]), BANDANA, BANDANA_SHADE,
             outline=1.6)
        d = ImageDraw.Draw(img)
        for x, y in ((186, 36), (210, 30), (220, 46)):  # white dots
            d.ellipse(box((x - 3, y - 3, x + 3, y + 3)), fill=(240, 230, 210, 255))


def draw_enemy_goblin_pirate_walk_a(asset):
    return _pirate("ENEMY-GOBLIN-WALK-A")


def draw_enemy_goblin_pirate_walk_b(asset):
    return _pirate("ENEMY-GOBLIN-WALK-B")


def draw_enemy_goblin_pirate_squash(asset):
    return _pirate("ENEMY-GOBLIN-SQUASH", squashed=True)


# --- The arrow: 112 x 32, pointing right, its middle at (56, 16) ---

def draw_prop_arrow(asset):
    W, H = 112, 32
    img = blank(W, H)
    part(img, line_mask(W, H, [(14, 16), (92, 16)], 4), SHAFT, None, outline=1.6)
    part(img, poly_mask(W, H, [(88, 8), (108, 16), (88, 24), (92, 16)]), IRON, IRON_SHADE, light=(0, -1),
         shade_depth=2, outline=1.8)
    for s in (-1, 1):
        part(img, poly_mask(W, H, [(8, 16 + s * 12), (30, 16 + s * 2), (34, 16), (14, 16)]), FLETCH, FLETCH_SHADE,
             light=(0, -1), shade_depth=1.5, outline=1.4)
    return down(img, W, H)


# --- The backdrop: 1920 x 1080, opaque; the horizon at row 850, the sea below ---

def draw_env_port_dusk_sky(asset):
    W, H = 1920, 1080
    HORIZON = 850
    rng = random.Random(420)
    sky = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(sky)
    stops = [(0, (104, 86, 132)), (300, (176, 118, 140)), (620, (236, 168, 138)), (HORIZON, (252, 214, 156))]
    for y in range(HORIZON):
        for (y0, c0), (y1, c1) in zip(stops, stops[1:]):
            if y0 <= y <= y1:
                t = (y - y0) / (y1 - y0)
                c = tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3))
                break
        d.line([(0, y), (W, y)], fill=c + (255,))
    # the low sun near the horizon, right of centre, with its glow
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((1380, 640, 1700, 960), fill=(255, 226, 160, 150))
    sky = Image.alpha_composite(sky, blur(glow, 60))
    ImageDraw.Draw(sky).ellipse((1490, 748, 1590, 848), fill=(255, 240, 196, 255))
    # long rose cloud streaks, high, away from Rudy's band
    clouds = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(clouds)
    for _ in range(9):
        x = rng.uniform(-200, W)
        y = rng.uniform(80, 460)
        ln = rng.uniform(260, 620)
        th = rng.uniform(10, 26)
        cd.ellipse((x, y, x + ln, y + th), fill=(250, 196, 176, int(rng.uniform(90, 150))))
        cd.ellipse((x + 30, y + th * 0.5, x + ln - 40, y + th * 1.2), fill=(146, 98, 120, 70))
    sky = Image.alpha_composite(sky, blur(clouds, 6))
    # the far shore and two far sails on the horizon, small and hazy
    far = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(far)
    pts = [(0, HORIZON)]
    for x in range(0, 700, 20):
        pts.append((x, HORIZON - 28 - 18 * math.sin(x / 90) - rng.uniform(0, 6)))
    pts.append((700, HORIZON))
    fd.polygon(pts, fill=(150, 108, 122, 150))
    for sx in (980, 1220):
        fd.polygon([(sx, HORIZON - 4), (sx + 40, HORIZON - 4), (sx + 32, HORIZON + 4), (sx + 6, HORIZON + 4)],
                   fill=(120, 86, 96, 170))
        fd.polygon([(sx + 18, HORIZON - 6), (sx + 18, HORIZON - 58), (sx + 44, HORIZON - 10)],
                   fill=(250, 230, 206, 170))
    sky = Image.alpha_composite(sky, blur(far, 1.2))
    # the sea below the horizon, dark, with the sun's path in gold
    d = ImageDraw.Draw(sky)
    for y in range(HORIZON, H):
        t = (y - HORIZON) / (H - HORIZON)
        c = tuple(int((60, 70, 100)[k] + ((20, 28, 46)[k] - (60, 70, 100)[k]) * t) for k in range(3))
        d.line([(0, y), (W, y)], fill=c + (255,))
    path = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    pd = ImageDraw.Draw(path)
    for _ in range(140):
        y = rng.uniform(HORIZON + 4, H - 10)
        spread = 40 + (y - HORIZON) * 0.9
        x = 1540 + rng.uniform(-spread, spread)
        ln = rng.uniform(8, 40) * (1 + (y - HORIZON) / 200)
        pd.line([(x - ln / 2, y), (x + ln / 2, y)], fill=(255, 214, 140, int(rng.uniform(70, 170))), width=2)
    sky = Image.alpha_composite(sky, blur(path, 0.8))
    ImageDraw.Draw(sky).line([(0, HORIZON), (W, HORIZON)], fill=(255, 226, 176, 200), width=2)
    # fine grain
    noise = Image.frombytes("L", (W, H), bytes(125 + (b % 7) for b in rng.randbytes(W * H)))
    r_, g_, b_, a_ = sky.split()
    r_, g_, b_ = (ImageChops.add(c, noise, 1.0, -128) for c in (r_, g_, b_))
    return Image.merge("RGBA", (r_, g_, b_, a_))
