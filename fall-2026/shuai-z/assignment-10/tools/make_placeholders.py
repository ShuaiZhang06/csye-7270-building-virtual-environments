#!/usr/bin/env python3
"""Make a level's placeholder art from its manifest, in one style for every
level session (CHANGE-BRIEF.md, Revision 5, R5.2).

Run from the assignment folder (assignment-10/):

    python3 tools/make_placeholders.py game/content/<level_id>/art/placeholders.json
    python3 tools/make_placeholders.py --check game/content/<level_id>/art/placeholders.json
    python3 tools/make_placeholders.py --self-test

The manifest, beside the PNGs it makes:

    {"format": "walker-rudy.placeholders", "version": 1, "level": "<id>",
     "assets": [{"name": "ENEMY-BEETLE-WALK-A", "kind": "ENEMY",
                 "game_size": [179, 141], "density": 2,
                 "origin": [179, 269], "shape": "ellipse"}, ...]}

- Every key is required and no other key is allowed. `level` must be an id in
  game/app/levels.gd's list (read as text; Godot is not run).
- `name` matches ^(ENV|PROP|ENEMY|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$ and its prefix
  equals `kind`. The file is <name>.png beside the manifest: the name the real
  image will have. Names are unique in the manifest, and a name that already
  exists under game/content/ outside the manifest's own folder is refused.
- Texture size = game_size x density (density 1 or 2), both whole numbers,
  16 to 4096 px a side. `origin` is in texture px, inside the canvas.
- `shape` is rect, ellipse, triangle, capsule, tile or backdrop. A tile's
  texture width must be a multiple of the stripe period (32 px), so its
  stripes repeat without a seam.
- A manifest inside game/ must be game/content/<level>/art/placeholders.json.
  Outside game/, it must lie outside assignment-10/ altogether.

The one style: RGBA, transparent outside the shape; one flat grey per kind with
16 px diagonal stripes (low contrast for ENV); a 4 px magenta (#FF00FF)
border, dashed with black on tiles and backdrops; a white label box reading
PLACEHOLDER and the asset's name (repeated every 512 px on tiles and
backdrops); a small cross at `origin`. The font is Pillow's default,
ImageFont.load_default(size=...), which needs FreeType and no network.

Writing: every manifest row is validated before any file is written. Each PNG
is rendered in memory, saved with no metadata (compress_level 9, no pnginfo),
written, read back, and checked: the PNG signature; only IHDR, IDAT and IEND
chunks, each with a good CRC; RGBA at the expected size; the same bytes as the
render. A file already there that differs from its placeholder is the real
image: it is reported "replaced, kept" and never overwritten. The script prints
the Pillow, zlib and FreeType versions, and each file's name, size, density and
SHA-256. The same manifest gives the same bytes only with the same versions.

--check writes nothing. Each file must be its placeholder (the same bytes), or
a replacement: a PNG in RGBA at the placeholder's size. Anything else fails,
naming the asset. Exit 1 on any failure, in every mode.

--self-test writes only under ../scratch-home/placeholder-selftest/ and
refuses any output folder inside assignment-10/. It shows: two renders, and
two runs on disk, give the same bytes; ten damaged manifests are each
rejected, naming the row; six damaged outputs are each caught; a replacement
is reported "replaced" and survives a rerun; and no file under game/ changed.

Written by Claude Code (Claude Opus 5.5) for Assignment 10, Run 6a.
"""

import argparse
import copy
import hashlib
import io
import json
import os
import re
import shutil
import struct
import sys
import zlib
from pathlib import Path

import PIL
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, features

HERE = Path(__file__).resolve().parent.parent  # assignment-10/
GAME = HERE / "game"
CONTENT = GAME / "content"
LEVELS_GD = GAME / "app" / "levels.gd"
SELFTEST_DIR = HERE.parent / "scratch-home" / "placeholder-selftest"

FORMAT = "walker-rudy.placeholders"
VERSION = 1
KEYS = {"name", "kind", "game_size", "density", "origin", "shape"}
TOP_KEYS = {"format", "version", "level", "assets"}
KINDS = ("ENV", "PROP", "ENEMY", "CHAR")
NAME_RE = re.compile(r"^(ENV|PROP|ENEMY|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$")
SHAPES = ("rect", "ellipse", "triangle", "capsule", "tile", "backdrop")
FULL_SHAPES = ("tile", "backdrop")
MIN_SIDE = 16
MAX_SIDE = 4096
STRIPE = 16  # px per stripe; the pattern repeats every 2 * STRIPE
PERIOD = 2 * STRIPE
INSET = 8  # px between a sprite's shape and its canvas edge
BORDER = 4
DASH = 16
LABEL_EVERY = 512
PNG_SIG = b"\x89PNG\r\n\x1a\n"
ALLOWED_CHUNKS = {"IHDR", "IDAT", "IEND"}

MAGENTA = (255, 0, 255, 255)
BLACK = (0, 0, 0, 255)
WHITE = (255, 255, 255, 255)
GREYS = {  # (flat grey, stripe grey); low contrast for ENV
    "ENV": ((196, 196, 196, 255), (176, 176, 176, 255)),
    "PROP": ((178, 178, 178, 255), (128, 128, 128, 255)),
    "ENEMY": ((150, 150, 150, 255), (96, 96, 96, 255)),
    "CHAR": ((206, 206, 206, 255), (150, 150, 150, 255)),
}


class ManifestError(Exception):
    """A failed assertion about the manifest; row is an asset index or None."""

    def __init__(self, row, message, name=None):
        where = "manifest" if row is None else f"row {row}" + (f" ({name})" if name else "")
        super().__init__(f"{where}: {message}")
        self.row = row


def versions():
    return (f"Pillow {PIL.__version__}, FreeType {features.version('freetype2')}, "
            f"zlib {features.version('zlib')} (Python's runtime zlib {zlib.ZLIB_RUNTIME_VERSION})")


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def inside(path, folder):
    path, folder = Path(path).resolve(), Path(folder).resolve()
    return path == folder or folder in path.parents


def level_ids():
    return re.findall(r'\{\s*"id"\s*:\s*"([^"]+)"', LEVELS_GD.read_text())


def is_number(v):
    return isinstance(v, (int, float)) and not isinstance(v, bool)


# --- The manifest ---

def guard_manifest_dir(manifest_dir, level):
    """Where a manifest may live, so the script writes only there."""
    manifest_dir = Path(manifest_dir).resolve()
    if inside(manifest_dir, GAME):
        want = (CONTENT / level / "art").resolve()
        if manifest_dir != want:
            raise ManifestError(None, f"a manifest inside game/ must be in {want.relative_to(HERE)}/, "
                                      f"not {manifest_dir}")
    elif inside(manifest_dir, HERE):
        raise ManifestError(None, f"output folder {manifest_dir} is inside {HERE.name}/ but not a "
                                  f"level's art folder")


def existing_names(manifest_dir):
    """Asset names already used under game/content/, outside the manifest's own folder."""
    names = set()
    own = Path(manifest_dir).resolve()
    for root, _dirs, files in os.walk(CONTENT):
        if Path(root).resolve() == own:
            continue
        for f in files:
            names.add(f.split(".")[0])
    return names


def validate(data, manifest_dir):
    """Asserts the whole manifest; returns the assets with their texture sizes."""
    if not isinstance(data, dict):
        raise ManifestError(None, "not a JSON object")
    keys = set(data)
    if keys != TOP_KEYS:
        raise ManifestError(None, f"keys {sorted(keys)}, expected exactly {sorted(TOP_KEYS)}")
    if data["format"] != FORMAT:
        raise ManifestError(None, f"format {data['format']!r}, expected {FORMAT!r}")
    if not isinstance(data["version"], int) or isinstance(data["version"], bool) or data["version"] != VERSION:
        raise ManifestError(None, f"version {data['version']!r}, expected {VERSION}")
    ids = level_ids()
    if data["level"] not in ids:
        raise ManifestError(None, f"level {data['level']!r} is not in game/app/levels.gd's list {ids}")
    guard_manifest_dir(manifest_dir, data["level"])
    assets = data["assets"]
    if not isinstance(assets, list) or not assets:
        raise ManifestError(None, "assets is not a non-empty list")
    taken = existing_names(manifest_dir)
    seen = set()
    out = []
    for row, a in enumerate(assets):
        if not isinstance(a, dict):
            raise ManifestError(row, "not a JSON object")
        name = a.get("name")
        keys = set(a)
        if keys != KEYS:
            missing, extra = sorted(KEYS - keys), sorted(keys - KEYS)
            raise ManifestError(row, f"missing keys {missing}, unknown keys {extra}", name)
        if not isinstance(name, str) or not NAME_RE.match(name):
            raise ManifestError(row, f"name {name!r} does not match {NAME_RE.pattern}", name)
        if a["kind"] not in KINDS or name.split("-")[0] != a["kind"]:
            raise ManifestError(row, f"kind {a['kind']!r} does not match the name's prefix "
                                     f"{name.split('-')[0]!r}", name)
        if a["shape"] not in SHAPES:
            raise ManifestError(row, f"shape {a['shape']!r} is not one of {list(SHAPES)}", name)
        d = a["density"]
        if d not in (1, 2) or isinstance(d, bool):
            raise ManifestError(row, f"density {d!r} is not 1 or 2", name)
        gs = a["game_size"]
        if not (isinstance(gs, list) and len(gs) == 2 and all(is_number(v) and v > 0 for v in gs)):
            raise ManifestError(row, f"game_size {gs!r} is not two positive numbers", name)
        size = []
        for v in gs:
            t = v * d
            if not float(t).is_integer():
                raise ManifestError(row, f"game_size {gs} x density {d} = {t}, not a whole number of px", name)
            size.append(int(t))
        w, h = size
        if not (MIN_SIDE <= w <= MAX_SIDE and MIN_SIDE <= h <= MAX_SIDE):
            raise ManifestError(row, f"texture {w} x {h} is outside {MIN_SIDE}..{MAX_SIDE} px a side", name)
        o = a["origin"]
        if not (isinstance(o, list) and len(o) == 2 and all(isinstance(v, int) and not isinstance(v, bool)
                                                            for v in o)):
            raise ManifestError(row, f"origin {o!r} is not two whole numbers", name)
        if not (0 <= o[0] < w and 0 <= o[1] < h):
            raise ManifestError(row, f"origin {o} lies outside the canvas {w} x {h}", name)
        if a["shape"] == "tile" and w % PERIOD != 0:
            raise ManifestError(row, f"tile width {w} px is not a multiple of the stripe period "
                                     f"{PERIOD} px, so its stripes would show a seam", name)
        if name in seen:
            raise ManifestError(row, f"name {name} appears twice in the manifest", name)
        seen.add(name)
        if name in taken:
            raise ManifestError(row, f"name {name} already exists under game/content/ outside this "
                                     f"manifest's folder", name)
        out.append(dict(a, size=(w, h)))
    return data["level"], out


def read_manifest(path):
    path = Path(path)
    try:
        data = json.loads(path.read_text())
    except (OSError, ValueError) as e:
        raise ManifestError(None, f"cannot read {path}: {e}")
    return validate(data, path.parent)


# --- Drawing ---

_fonts = {}


def font_of(size):
    if size not in _fonts:
        f = ImageFont.load_default(size=size)
        if not isinstance(f, ImageFont.FreeTypeFont):
            raise SystemExit("FAIL this Pillow has no FreeType: the one style needs Pillow's scalable "
                             "default font")
        _fonts[size] = f
    return _fonts[size]


def shape_mask(shape, w, h):
    mask = Image.new("L", (w, h), 0)
    if shape in FULL_SHAPES:
        mask.paste(255, (0, 0, w, h))
        return mask
    d = ImageDraw.Draw(mask)
    box = [INSET, INSET, w - 1 - INSET, h - 1 - INSET]
    if shape == "rect":
        d.rectangle(box, fill=255)
    elif shape == "ellipse":
        d.ellipse(box, fill=255)
    elif shape == "triangle":
        d.polygon([(INSET, h - 1 - INSET), (w // 2, INSET), (w - 1 - INSET, h - 1 - INSET)], fill=255)
    elif shape == "capsule":
        r = min(w, h) // 2 - INSET
        d.rounded_rectangle(box, radius=max(r, 1), fill=255)
    return mask


def stripes(w, h, a, b):
    tile = Image.new("RGBA", (PERIOD, PERIOD))
    tile.putdata([a if ((x + y) // STRIPE) % 2 == 0 else b for y in range(PERIOD) for x in range(PERIOD)])
    layer = Image.new("RGBA", (w, h))
    for y in range(0, h, PERIOD):
        for x in range(0, w, PERIOD):
            layer.paste(tile, (x, y))
    return layer


def dashed_border(draw, w, h):
    for x in range(0, w, DASH):
        c = MAGENTA if (x // DASH) % 2 == 0 else BLACK
        x1 = min(x + DASH - 1, w - 1)
        draw.rectangle([x, 0, x1, BORDER - 1], fill=c)
        draw.rectangle([x, h - BORDER, x1, h - 1], fill=c)
    for y in range(0, h, DASH):
        c = MAGENTA if (y // DASH) % 2 == 0 else BLACK
        y1 = min(y + DASH - 1, h - 1)
        draw.rectangle([0, y, BORDER - 1, y1], fill=c)
        draw.rectangle([w - BORDER, y, w - 1, y1], fill=c)


def label(draw, cx, cy, lines, max_w, max_h, canvas_w, margin):
    """A white box with a black border, the lines centred in it; the largest
    font size from 32 down to 6 that fits max_w x max_h. The box is moved in
    to stay at least `margin` px inside the canvas's left and right edges."""
    for size in range(32, 5, -1):
        font = font_of(size)
        boxes = [draw.textbbox((0, 0), t, font=font) for t in lines]
        heights = [b[3] - b[1] for b in boxes]
        gap, pad = max(2, size // 4), max(3, size // 4)
        bw = max(b[2] - b[0] for b in boxes) + 2 * pad
        bh = sum(heights) + gap * (len(lines) - 1) + 2 * pad
        if bw <= max_w and bh <= max_h:
            break
    x0, y0 = round(cx - bw / 2), round(cy - bh / 2)
    x0 = max(margin, min(x0, canvas_w - margin - bw))
    cx = x0 + bw / 2
    draw.rectangle([x0, y0, x0 + bw - 1, y0 + bh - 1], fill=WHITE, outline=BLACK, width=2)
    y = y0 + pad
    for t, b, th in zip(lines, boxes, heights):
        draw.text((round(cx - (b[2] - b[0]) / 2) - b[0], y - b[1]), t, font=font, fill=BLACK)
        y += th + gap


def render(asset):
    """The placeholder as an RGBA image."""
    w, h = asset["size"]
    shape = asset["shape"]
    flat, stripe = GREYS[asset["kind"]]
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    mask = shape_mask(shape, w, h)
    img.paste(stripes(w, h, flat, stripe), (0, 0), mask)
    draw = ImageDraw.Draw(img)
    lines = ["PLACEHOLDER", asset["name"]]
    if shape in FULL_SHAPES:
        dashed_border(draw, w, h)
        centres = list(range(LABEL_EVERY // 2, w, LABEL_EVERY)) if w >= LABEL_EVERY else [w // 2]
        for cx in centres:
            label(draw, cx, h // 2, lines, min(w, LABEL_EVERY) - 2 * DASH, h - 2 * DASH, w, DASH)
    else:
        edge = ImageChops.subtract(mask, mask.filter(ImageFilter.MinFilter(2 * BORDER + 1)))
        img.paste(MAGENTA, (0, 0), edge)
        label(draw, w // 2, h // 2, lines, w - 2 * INSET - 8, h - 2 * INSET - 8, w, INSET)
    ox, oy = asset["origin"]
    for width, colour in ((5, WHITE), (2, BLACK)):
        draw.line([(ox - 10, oy), (ox + 10, oy)], fill=colour, width=width)
        draw.line([(ox, oy - 10), (ox, oy + 10)], fill=colour, width=width)
    return img


def png_bytes(img):
    buf = io.BytesIO()
    img.save(buf, format="PNG", compress_level=9, optimize=False)
    return buf.getvalue()


def render_bytes(asset):
    return png_bytes(render(asset))


# --- Checking files ---

def png_chunks(data):
    """[(type, crc_ok)] of a PNG's chunks, and the bytes left after IEND; None if not a PNG."""
    if data[:8] != PNG_SIG:
        return None, b""
    pos, out = 8, []
    while pos + 8 <= len(data):
        (length,) = struct.unpack(">I", data[pos:pos + 4])
        ctype = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        crc = data[pos + 8 + length:pos + 12 + length]
        ok = len(crc) == 4 and (zlib.crc32(ctype + body) & 0xFFFFFFFF) == struct.unpack(">I", crc)[0]
        out.append((ctype.decode("latin-1"), ok))
        pos += 12 + length
        if ctype == b"IEND":
            break
    return out, data[pos:]


def image_problems(path, size):
    """PNG, RGBA, the expected size: what a replacement must be too."""
    try:
        with Image.open(path) as img:
            img.load()
            fmt, mode, got = img.format, img.mode, img.size
    except Exception as e:  # noqa: BLE001 - any unreadable file is a failure
        return [f"cannot be read as an image: {e}"]
    problems = []
    if fmt != "PNG":
        problems.append(f"is {fmt}, not PNG")
    if mode != "RGBA":
        problems.append(f"is {mode}, not RGBA")
    if got != tuple(size):
        problems.append(f"is {got[0]} x {got[1]}, not {size[0]} x {size[1]}")
    return problems


def placeholder_problems(path, asset, expected):
    """Everything a placeholder written by this script must be."""
    path = Path(path)
    if not path.is_file():
        return ["does not exist"]
    data = path.read_bytes()
    chunks, rest = png_chunks(data)
    if chunks is None:
        return [f"is not a PNG (starts with {data[:8]!r})"] + image_problems(path, asset["size"])
    problems = []
    types = [t for t, _ok in chunks]
    extra = sorted(set(types) - ALLOWED_CHUNKS)
    if extra:
        problems.append(f"has chunks {extra}; only IHDR, IDAT and IEND are allowed")
    if not types or types[0] != "IHDR" or types[-1] != "IEND" or rest:
        problems.append("does not run IHDR ... IEND with nothing after")
    if not all(ok for _t, ok in chunks):
        problems.append("has a chunk with a bad CRC")
    problems += image_problems(path, asset["size"])
    if data != expected:
        why = "its bytes differ from the placeholder's render"
        if not problems:
            with Image.open(path) as a, Image.open(io.BytesIO(expected)) as b:
                pa, pb = a.convert("RGBA").tobytes(), b.convert("RGBA").tobytes()
            n = sum(1 for i in range(0, len(pb), 4) if pa[i:i + 4] != pb[i:i + 4])
            why += f" ({n} of {len(pb) // 4} pixels differ)"
        problems.append(why)
    return problems


# --- The two modes ---

def generate(manifest, quiet=False):
    """Writes the missing placeholders. Returns [(name, status, sha256, problems)]."""
    manifest = Path(manifest)
    level, assets = read_manifest(manifest)
    folder = manifest.parent
    results = []
    for a in assets:
        path = folder / f"{a['name']}.png"
        expected = render_bytes(a)
        if path.exists() and path.read_bytes() != expected:
            problems = image_problems(path, a["size"])
            status = "replaced, kept" if not problems else "FAIL"
            results.append((a, status, sha256_bytes(path.read_bytes()), problems))
            continue
        status = "unchanged" if path.exists() else "written"
        if status == "written":
            path.write_bytes(expected)
        problems = placeholder_problems(path, a, expected)
        results.append((a, status if not problems else "FAIL", sha256_bytes(path.read_bytes()), problems))
    if not quiet:
        report(manifest, level, results)
    return results


def check(manifest, quiet=False):
    """Writes nothing. Each file is its placeholder, or a valid replacement."""
    manifest = Path(manifest)
    level, assets = read_manifest(manifest)
    results = []
    for a in assets:
        path = manifest.parent / f"{a['name']}.png"
        if not path.is_file():
            results.append((a, "FAIL", "-", ["does not exist"]))
            continue
        data = path.read_bytes()
        if data == render_bytes(a):
            problems = placeholder_problems(path, a, data)
            results.append((a, "placeholder" if not problems else "FAIL", sha256_bytes(data), problems))
        else:
            problems = image_problems(path, a["size"])
            results.append((a, "replaced" if not problems else "FAIL", sha256_bytes(data), problems))
    if not quiet:
        report(manifest, level, results)
    return results


def report(manifest, level, results):
    print(versions())
    print(f"manifest {manifest} (level {level}): {len(results)} assets")
    print(f"{'name':<28} {'kind':<6} {'shape':<9} {'texture':>11} {'d':>2}  {'status':<15} sha256")
    for a, status, sha, problems in results:
        w, h = a["size"]
        print(f"{a['name']:<28} {a['kind']:<6} {a['shape']:<9} {f'{w} x {h}':>11} {a['density']:>2}  "
              f"{status:<15} {sha}")
        for p in problems:
            print(f"FAIL {a['name']}.png {p}")


def failed(results):
    return any(status == "FAIL" for _a, status, _s, _p in results)


# --- The self-test ---

SAMPLE = {
    "format": FORMAT, "version": VERSION, "level": "level_1",
    "assets": [
        {"name": "CHAR-SAMPLE-HERO", "kind": "CHAR", "game_size": [205, 193], "density": 2,
         "origin": [205, 370], "shape": "capsule"},
        {"name": "ENEMY-SAMPLE-BEETLE", "kind": "ENEMY", "game_size": [179, 141], "density": 2,
         "origin": [179, 269], "shape": "ellipse"},
        {"name": "PROP-SAMPLE-STAND", "kind": "PROP", "game_size": [92, 93], "density": 2,
         "origin": [92, 92], "shape": "rect"},
        {"name": "ENV-SAMPLE-SPIKES", "kind": "ENV", "game_size": [118, 76], "density": 2,
         "origin": [118, 140], "shape": "triangle"},
        {"name": "ENV-SAMPLE-GROUND-TILE", "kind": "ENV", "game_size": [224, 338], "density": 2,
         "origin": [0, 194], "shape": "tile"},
        {"name": "ENV-SAMPLE-SKY", "kind": "ENV", "game_size": [1920, 1080], "density": 1,
         "origin": [0, 0], "shape": "backdrop"},
    ],
}


def write_manifest(folder, data):
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / "placeholders.json"
    path.write_text(json.dumps(data, indent=2) + "\n")
    return path


def game_listing():
    out = {}
    for root, _dirs, files in os.walk(GAME):
        for f in files:
            p = Path(root) / f
            out[str(p.relative_to(GAME))] = sha256_bytes(p.read_bytes())
    return out


def add_text_chunk(data):
    body = b"Comment\x00added by the self-test"
    chunk = struct.pack(">I", len(body)) + b"tEXt" + body + struct.pack(">I", zlib.crc32(b"tEXt" + body) & 0xFFFFFFFF)
    ihdr_end = 8 + 12 + struct.unpack(">I", data[8:12])[0]
    return data[:ihdr_end] + chunk + data[ihdr_end:]


def self_test():
    ok = True

    def verdict(passed, text):
        nonlocal ok
        ok = ok and passed
        print(f"{'PASS' if passed else 'FAIL'}  {text}")

    print(versions())
    # The output folder: outside assignment-10/, and the guard refuses one inside it.
    if inside(SELFTEST_DIR, HERE) or SELFTEST_DIR.name != "placeholder-selftest" \
            or SELFTEST_DIR.parent.name != "scratch-home":
        print(f"FAIL  self-test folder {SELFTEST_DIR} is not ../scratch-home/placeholder-selftest")
        sys.exit(1)
    try:
        guard_manifest_dir(HERE / "tools", "level_1")
        verdict(False, "the guard refuses an output folder inside assignment-10/ (tools/): it did not")
    except ManifestError as e:
        verdict(True, f"the guard refuses an output folder inside assignment-10/ (tools/): {e}")
    if SELFTEST_DIR.exists():
        shutil.rmtree(SELFTEST_DIR)
    SELFTEST_DIR.mkdir(parents=True)
    print(f"self-test folder (outside {HERE.name}/): {SELFTEST_DIR}")
    before = game_listing()
    print(f"game/ listed before: {len(before)} files, by SHA-256")

    # 1. The same manifest gives the same bytes.
    sample = write_manifest(SELFTEST_DIR / "sample", SAMPLE)
    first = generate(sample)
    verdict(not failed(first) and all(s == "written" for _a, s, _h, _p in first),
            "the sample manifest writes all 6 placeholders, each checked after writing")
    _level, assets = read_manifest(sample)
    same = all(render_bytes(a) == render_bytes(a) for a in assets)
    verdict(same, "two renders in memory of every sample asset are byte for byte the same")
    again = generate(sample, quiet=True)
    verdict([(a["name"], h) for a, _s, h, _p in again] == [(a["name"], h) for a, _s, h, _p in first]
            and all(s == "unchanged" for _a, s, _h, _p in again),
            "a second run on the same manifest finds every file unchanged, with the same SHA-256")
    sample2 = write_manifest(SELFTEST_DIR / "sample-again", SAMPLE)
    second = generate(sample2, quiet=True)
    verdict([h for _a, _s, h, _p in second] == [h for _a, _s, h, _p in first],
            "a second folder from the same manifest gets the same SHA-256 for all 6 files")

    # 2. Ten damaged manifests, each rejected, naming its row.
    def damaged(change):
        data = copy.deepcopy(SAMPLE)
        change(data)
        return data

    def put(row, key, value):
        return lambda d: d["assets"][row].__setitem__(key, value)

    cases = [
        ("a lowercase name", put(0, "name", "CHAR-sample-hero"), 0),
        ("ENEMY- with kind PROP", put(1, "kind", "PROP"), 1),
        ("a duplicate name", lambda d: d["assets"][2].update(name="CHAR-SAMPLE-HERO", kind="CHAR"), 2),
        ("a game_size that gives a fractional size at density 2", put(2, "game_size", [92.25, 93]), 2),
        ("an origin outside the canvas", put(3, "origin", [236, 10]), 3),
        ("an unknown shape", put(0, "shape", "star"), 0),
        ("a tile whose width breaks the stripe period", put(4, "game_size", [220, 338]), 4),
        ("a missing key", lambda d: d["assets"][5].pop("density"), 5),
        ("a level not in the list", lambda d: d.__setitem__("level", "level_9"), None),
        ("a name that already exists under game/content/", lambda d: d["assets"][3].__setitem__("name", "ENV-PORTAL"), 3),
    ]
    for i, (what, change, row) in enumerate(cases):
        path = write_manifest(SELFTEST_DIR / "damaged-manifests" / f"case{i}", damaged(change))
        try:
            generate(path, quiet=True)
            verdict(False, f"damaged manifest: {what}: it was accepted")
        except ManifestError as e:
            pngs = list(path.parent.glob("*.png"))
            want = "manifest" if row is None else f"row {row}"
            verdict(e.row == row and not pngs,
                    f"damaged manifest: {what}: rejected at {want}, nothing written ({e})")

    # 3. Six damaged outputs, each caught. The placeholder check (run after
    # writing) catches all six; --check also fails the four that are not a
    # valid replacement, and takes the other two for a real image.
    prop = SAMPLE["assets"][2]
    src = SELFTEST_DIR / "sample" / f"{prop['name']}.png"

    def dmg_pixel(p):
        with Image.open(p) as img:
            img = img.copy()
        x, y = img.size[0] // 2, img.size[1] // 2 + 30
        r, g, b, a = img.getpixel((x, y))
        img.putpixel((x, y), ((r + 1) % 256, g, b, a))
        p.write_bytes(png_bytes(img))

    def dmg_text(p):
        p.write_bytes(add_text_chunk(p.read_bytes()))

    def dmg_rgb(p):
        with Image.open(p) as img:
            p.write_bytes(png_bytes(img.convert("RGB")))

    def dmg_short(p):
        with Image.open(p) as img:
            p.write_bytes(png_bytes(img.crop((0, 0, img.size[0] - 1, img.size[1]))))

    def dmg_jpeg(p):
        with Image.open(p) as img:
            buf = io.BytesIO()
            img.convert("RGB").save(buf, format="JPEG", quality=90)
        p.write_bytes(buf.getvalue())

    def dmg_missing(p):
        p.unlink()

    outputs = [
        ("one pixel changed", dmg_pixel, "replaced"),
        ("an added tEXt chunk", dmg_text, "replaced"),
        ("saved as RGB", dmg_rgb, "FAIL"),
        ("one pixel short", dmg_short, "FAIL"),
        ("a JPEG named .png", dmg_jpeg, "FAIL"),
        ("a missing file", dmg_missing, "FAIL"),
    ]
    for i, (what, damage, check_status) in enumerate(outputs):
        folder = SELFTEST_DIR / "damaged-outputs" / f"case{i}"
        path = write_manifest(folder, dict(SAMPLE, assets=[prop]))
        png = folder / f"{prop['name']}.png"
        shutil.copyfile(src, png)
        damage(png)
        _l, (asset,) = read_manifest(path)
        problems = placeholder_problems(png, asset, render_bytes(asset))
        got = check(path, quiet=True)[0][1]
        verdict(bool(problems) and got == check_status,
                f"damaged output: {what}: the placeholder check names {prop['name']}.png "
                f"({'; '.join(problems) or 'nothing'}); --check says {got}, expected {check_status}")

    # 4. A real image dropped over its placeholder.
    folder = SELFTEST_DIR / "replacement"
    path = write_manifest(folder, dict(SAMPLE, assets=[prop]))
    generate(path, quiet=True)
    png = folder / f"{prop['name']}.png"
    real = Image.new("RGBA", (184, 186), (0, 0, 0, 0))
    ImageDraw.Draw(real).ellipse([20, 20, 160, 170], fill=(170, 120, 60, 255))
    real.save(png, format="PNG")
    sha_real = sha256_bytes(png.read_bytes())
    got = check(path, quiet=True)[0][1]
    verdict(got == "replaced", f"a real image of the right size and mode: --check says {got}")
    rerun = generate(path, quiet=True)[0]
    verdict(rerun[1] == "replaced, kept" and sha256_bytes(png.read_bytes()) == sha_real,
            f"a rerun of the generator reports {rerun[1]!r} and leaves it as it was (sha256 {sha_real})")

    # 5. Nothing under game/ changed.
    after = game_listing()
    changed = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    verdict(not changed, f"game/ listed after: {len(after)} files; changed, added or removed: {changed}")
    print(f"sample SHA-256 (first folder): " + ", ".join(f"{a['name']} {h}" for a, _s, h, _p in first))
    print("self-test: " + ("PASS" if ok else "FAIL"))
    sys.exit(0 if ok else 1)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("manifest", nargs="?", help="a level's placeholders.json")
    parser.add_argument("--check", action="store_true", help="check the files; write nothing")
    parser.add_argument("--self-test", action="store_true",
                        help="show the checks can fail; writes only under ../scratch-home/placeholder-selftest/")
    args = parser.parse_args()
    if args.self_test:
        self_test()
    if not args.manifest:
        parser.error("a manifest is required, or --self-test")
    try:
        results = check(args.manifest) if args.check else generate(args.manifest)
    except ManifestError as e:
        print(f"FAIL {e}", file=sys.stderr)
        sys.exit(1)
    sys.exit(1 if failed(results) else 0)


if __name__ == "__main__":
    main()
