#!/usr/bin/env python3
"""Draw a level's stand-in art in code, over its grey placeholders, so the
level can be played with images that look like the GDD's until my own images
replace them (CHANGE-BRIEF.md, Revision 7, R7.3, decisions 8-13).

Run from the assignment folder (assignment-10/), after make_placeholders.py:

    python3 tools/draw_stand_ins.py <level_id>
    python3 tools/draw_stand_ins.py --check <level_id>
    python3 -I tools/draw_stand_ins.py --self-test

The level's rows are its manifest, game/content/<level_id>/art/placeholders.json,
read and validated by tools/make_placeholders.py (imported from its path; it
does not change). The drawings are tools/stand_ins/<level_id>.py, which holds
one drawing function per manifest row:

    def draw_enemy_beetle_walk_a(asset): ...   # for ENEMY-BEETLE-WALK-A

- A row's function is "draw_" + its name in lower case with "-" as "_". It
  takes the row (a dict with name, kind, size = texture px, origin, ...) and
  returns a PIL image, RGBA, at the row's texture size, with the row's origin
  where the scene's Sprite2D offset points. A module missing a row's function,
  or with a draw_ function for no row, is refused, naming it. Names starting
  with "_" are that module's own helpers for its drawings.
- The module imports the shared helpers below with
  `from draw_stand_ins import ...` (the driver registers itself under that
  name, so this works under python3 -I too).
- Both files are outside game/, so they never ship.

Writing (decision 10). Every row is classified first:
- its grey placeholder (the same bytes make_placeholders.py renders): drawn;
- the stand-in this driver last wrote, recorded by name and SHA-256 in
  game/content/<level_id>/art/stand_ins.json: drawn again;
- anything else that is a PNG in RGBA at the row's size: my real image,
  reported "replaced, kept" and never touched;
- a missing file, or anything else: FAIL.
On any FAIL, or a bad record, nothing is written. Then every drawing to be
written is rendered in memory and checked (an image, RGBA, the row's size,
PNG bytes with only IHDR, IDAT and IEND) before the first file is written.
Each file is read back and checked. The record lists exactly the rows that are
stand-ins after the run. Statuses: written (over the placeholder), redrawn
(over an older stand-in), unchanged, replaced, kept.

--check writes nothing and draws nothing (decision 11). Each row is
"stand-in" (its SHA-256 is the record's), "placeholder", "replaced" (any other
PNG in RGBA at the right size: my image) or FAIL, naming the problem. Exit 1 on
any FAIL, in every mode.

The same code gives the same bytes only with the same Pillow and zlib versions
(decision 12), which every mode prints, with each file's SHA-256. Randomness
comes only from random.Random with a fixed seed per drawing.

--self-test writes only under ../scratch-home/stand-in-selftest/ and refuses
any output folder inside assignment-10/. It shows: two renders of every Level 2
drawing are the same bytes; a placeholder is drawn over and --check then says
stand-in; a rerun leaves its own stand-ins unchanged, records them again if
the record was lost, and redraws an older recorded one; a different RGBA PNG standing for my image survives as
"replaced, kept" and --check says replaced; a module missing a row's function,
or with one for no row, and a drawing of the wrong size or in RGB, are each
refused, naming it, with nothing written; a missing file and a damaged record
are refused with nothing written; and no file under game/ changed.

Written by Claude Code (Claude Opus 5.5) for Assignment 10, in the Level 2
session, under the brief's Revision 7.
"""

import argparse
import importlib.util
import json
import shutil
import sys
import types
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

sys.dont_write_bytecode = True  # no __pycache__ beside the tools
sys.modules.setdefault("draw_stand_ins", sys.modules[__name__])

TOOLS = Path(__file__).resolve().parent


def _load(name, path):
    if name in sys.modules:
        return sys.modules[name]
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


mp = _load("make_placeholders", TOOLS / "make_placeholders.py")

HERE = mp.HERE  # assignment-10/
GAME = mp.GAME
CONTENT = mp.CONTENT
MODULES = TOOLS / "stand_ins"
RECORD = "stand_ins.json"
RECORD_FORMAT = "walker-rudy.stand-ins"
RECORD_VERSION = 1
SELFTEST_DIR = HERE.parent / "scratch-home" / "stand-in-selftest"


class StandInError(Exception):
    """Something that stops the run before any file is written."""


# --- Shared drawing helpers, for the level modules ---
#
# Shapes are drawn on a canvas S times the texture size, then scaled down with
# premultiplied alpha, so edges are smooth and transparent pixels add no dark
# rims. Coordinates passed to the helpers are texture px.

S = 4  # supersampling factor
OUTLINE = (58, 42, 36, 255)  # #3A2A24, the dark-brown outline


def blank(w, h, s=S):
    """A transparent RGBA canvas, supersampled."""
    return Image.new("RGBA", (w * s, h * s), (0, 0, 0, 0))


def mask(w, h, s=S):
    """An empty L mask, supersampled."""
    return Image.new("L", (w * s, h * s), 0)


def sc(points, s=S):
    """Texture-px points to supersampled ones."""
    return [(x * s, y * s) for x, y in points]


def box(b, s=S):
    """A texture-px box to a supersampled one."""
    return [v * s for v in b]


def shifted(m, dx, dy):
    """A mask moved by (dx, dy) supersampled px."""
    out = Image.new("L", m.size, 0)
    out.paste(m, (dx, dy))
    return out


def down(img, w, h):
    """A supersampled RGBA canvas to its texture size, alpha premultiplied."""
    return img.convert("RGBa").resize((w, h), Image.Resampling.LANCZOS).convert("RGBA")


def fill(img, m, colour):
    """Paints colour into img wherever m is set."""
    img.paste(Image.new("RGBA", img.size, colour), (0, 0), m)


def part(img, m, base, shade, light=(-1, -1), shade_depth=7, outline=2.5):
    """One cel-shaded part: an outline, a flat base, one flat shadow on the side
    away from the light. Works only inside the mask's bounding box, grown by the
    outline and the shadow."""
    bb = m.getbbox()
    if bb is None:
        return
    k = int(outline * S) * 2 + 1 if outline else 1
    d = int(shade_depth * S)
    pad = k + d + 2
    x0, y0 = max(0, bb[0] - pad), max(0, bb[1] - pad)
    x1, y1 = min(m.width, bb[2] + pad), min(m.height, bb[3] + pad)
    sub = m.crop((x0, y0, x1, y1))
    region = img.crop((x0, y0, x1, y1))
    if outline:
        fill(region, sub.filter(ImageFilter.MaxFilter(k)), OUTLINE)
    fill(region, sub, base)
    if shade:
        lit = shifted(sub, light[0] * -d, light[1] * -d)
        fill(region, ImageChops.subtract(sub, lit), shade)
    img.paste(region, (x0, y0))


def blur(img, r):
    """A Gaussian blur with premultiplied alpha, so edges get no dark rim."""
    return img.convert("RGBa").filter(ImageFilter.GaussianBlur(r)).convert("RGBA")


def poly_mask(w, h, pts):
    m = mask(w, h)
    ImageDraw.Draw(m).polygon(sc(pts), fill=255)
    return m


def ellipse_mask(w, h, b):
    m = mask(w, h)
    ImageDraw.Draw(m).ellipse(box(b), fill=255)
    return m


def line_mask(w, h, pts, width):
    """A polyline of the given width (texture px), with round joints and ends."""
    m = mask(w, h)
    d = ImageDraw.Draw(m)
    d.line(sc(pts), fill=255, width=int(width * S), joint="curve")
    r = width * S / 2
    for x, y in sc(pts):
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    return m


def clip(m, b):
    """m kept only inside box b (texture px)."""
    k = Image.new("L", m.size, 0)
    ImageDraw.Draw(k).rectangle(box(b), fill=255)
    return ImageChops.multiply(m, k)


def game_image(rel):
    """An image under game/, read only (e.g. a frame a stand-in is recoloured from)."""
    with Image.open(GAME / rel) as img:
        return img.convert("RGBA")


# --- The module ---

def function_name(name):
    return "draw_" + name.lower().replace("-", "_")


def load_module(level, path=None):
    path = Path(path) if path else MODULES / f"{level}.py"
    if not path.is_file():
        raise StandInError(f"no drawing module {path}")
    spec = importlib.util.spec_from_file_location(f"stand_ins_{level}", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def drawings(module, assets):
    """{row name: its function}; refuses a missing function or one for no row."""
    want = {function_name(a["name"]): a["name"] for a in assets}
    have = {n for n in dir(module) if n.startswith("draw_") and callable(getattr(module, n))}
    missing = [f"{want[f]} (needs {f})" for f in want if f not in have]
    extra = sorted(have - set(want))
    problems = []
    if missing:
        problems.append("no drawing function for " + ", ".join(missing))
    if extra:
        problems.append("drawing functions for no manifest row: " + ", ".join(extra))
    if problems:
        raise StandInError("; ".join(problems))
    return {want[f]: getattr(module, f) for f in want}


def render(asset, fn):
    """The drawing's PNG bytes, checked before anything is written."""
    name, size = asset["name"], tuple(asset["size"])
    img = fn(dict(asset))
    if not isinstance(img, Image.Image):
        raise StandInError(f"{name}: the drawing returned {type(img).__name__}, not an image")
    if img.mode != "RGBA":
        raise StandInError(f"{name}: the drawing is {img.mode}, not RGBA")
    if img.size != size:
        raise StandInError(f"{name}: the drawing is {img.size[0]} x {img.size[1]}, "
                           f"not {size[0]} x {size[1]}")
    data = mp.png_bytes(img)
    chunks, rest = mp.png_chunks(data)
    types_ = [t for t, _ok in chunks or []]
    if chunks is None or set(types_) - mp.ALLOWED_CHUNKS or rest or not all(ok for _t, ok in chunks):
        raise StandInError(f"{name}: the PNG has chunks {types_}; only IHDR, IDAT and IEND are allowed")
    return data


# --- The record ---

def read_record(folder, level):
    """{name: sha256} of the stand-ins last written in folder; {} if none yet."""
    path = Path(folder) / RECORD
    if not path.exists():
        return {}
    try:
        data = json.loads(path.read_text())
    except (OSError, ValueError) as e:
        raise StandInError(f"{path}: cannot be read: {e}")
    ok = (isinstance(data, dict) and set(data) == {"format", "version", "level", "drawn_with", "files"}
          and data["format"] == RECORD_FORMAT and data["version"] == RECORD_VERSION
          and data["level"] == level and isinstance(data["files"], dict)
          and all(isinstance(k, str) and isinstance(v, str) and len(v) == 64
                  and all(c in "0123456789abcdef" for c in v) for k, v in data["files"].items()))
    if not ok:
        raise StandInError(f"{path}: not a {RECORD_FORMAT} version {RECORD_VERSION} record for {level}")
    return data["files"]


def record_bytes(level, files):
    data = {"format": RECORD_FORMAT, "version": RECORD_VERSION, "level": level,
            "drawn_with": mp.versions(), "files": files}
    return (json.dumps(data, indent=1) + "\n").encode()


# --- The two modes ---

def manifest_of(level):
    return CONTENT / level / "art" / "placeholders.json"


def _assets(level):
    manifest = manifest_of(level)
    if not manifest.is_file():
        raise StandInError(f"no manifest {manifest}: run make_placeholders.py first")
    try:
        got, assets = mp.read_manifest(manifest)
    except mp.ManifestError as e:
        raise StandInError(str(e))
    if got != level:
        raise StandInError(f"{manifest} is for level {got!r}, not {level!r}")
    return manifest, assets


def _folder(level, out_folder):
    folder = Path(out_folder) if out_folder else manifest_of(level).parent
    try:
        mp.guard_manifest_dir(folder, level)
    except mp.ManifestError as e:
        raise StandInError(str(e).replace("manifest: ", "", 1))
    return folder


def classify(assets, folder, record):
    """[(asset, kind, sha256, problems)]: placeholder, stand-in, replaced or FAIL."""
    out = []
    for a in assets:
        path = folder / f"{a['name']}.png"
        if not path.is_file():
            out.append((a, "FAIL", "-", ["does not exist: run make_placeholders.py first"]))
            continue
        data = path.read_bytes()
        sha = mp.sha256_bytes(data)
        if data == mp.render_bytes(a):
            out.append((a, "placeholder", sha, []))
        elif record.get(a["name"]) == sha:
            problems = mp.placeholder_problems(path, a, data)
            out.append((a, "stand-in" if not problems else "FAIL", sha, problems))
        else:
            problems = mp.image_problems(path, a["size"])
            out.append((a, "replaced" if not problems else "FAIL", sha, problems))
    return out


def draw(level, out_folder=None, module=None, quiet=False):
    """Draws the stand-ins. Returns [(asset, status, sha256, problems)]; raises
    StandInError, having written nothing, if the run cannot go ahead."""
    _manifest, assets = _assets(level)
    folder = _folder(level, out_folder)
    module = module if module is not None else load_module(level)
    fns = drawings(module, assets)
    record = read_record(folder, level)
    rows = classify(assets, folder, record)
    bad = [f"{a['name']}.png {p}" for a, kind, _s, ps in rows if kind == "FAIL" for p in ps]
    if bad:
        raise StandInError("; ".join(bad))
    planned = {a["name"]: render(a, fns[a["name"]]) for a, kind, _s, _p in rows if kind != "replaced"}
    results, files = [], {}
    for a, kind, sha, _p in rows:
        path = folder / f"{a['name']}.png"
        if kind == "replaced":
            # A file that is already this drawing, byte for byte, is a stand-in whose
            # record was lost: recorded again, never written. Anything else is mine.
            data = render(a, fns[a["name"]])
            if path.read_bytes() != data:
                results.append((a, "replaced, kept", sha, []))
                continue
            planned[a["name"]] = data
        data = planned[a["name"]]
        if path.read_bytes() == data:
            status = "unchanged"
        else:
            path.write_bytes(data)
            status = "written" if kind == "placeholder" else "redrawn"
        problems = mp.placeholder_problems(path, a, data)
        problems = [p.replace("placeholder's render", "drawing") for p in problems]
        results.append((a, status if not problems else "FAIL", mp.sha256_bytes(path.read_bytes()), problems))
        if not problems:
            files[a["name"]] = mp.sha256_bytes(data)
    rec = folder / RECORD
    new = record_bytes(level, files)
    if not rec.exists() or rec.read_bytes() != new:
        rec.write_bytes(new)
    if not quiet:
        report(level, folder, results)
    return results


def check(level, out_folder=None, quiet=False):
    """Writes nothing and draws nothing. Returns [(asset, status, sha256, problems)]."""
    _manifest, assets = _assets(level)
    folder = _folder(level, out_folder)
    try:
        record = read_record(folder, level)
        record_problem = None
    except StandInError as e:
        record, record_problem = {}, str(e)
    results = classify(assets, folder, record)
    names = {a["name"] for a in assets}
    stray = sorted(set(record) - names)
    if not quiet:
        report(level, folder, results)
        if record_problem:
            print(f"FAIL {record_problem}")
        if stray:
            print(f"FAIL {RECORD} names rows not in the manifest: {', '.join(stray)}")
    if record_problem or stray:
        results.append(({"name": RECORD, "kind": "-", "size": (0, 0)}, "FAIL", "-",
                        [record_problem or f"names rows not in the manifest: {stray}"]))
    return results


def report(level, folder, results):
    print(mp.versions())
    print(f"level {level}: {len(results)} rows in {folder}")
    print(f"{'name':<28} {'texture':>11}  {'status':<15} sha256")
    counts = {}
    for a, status, sha, problems in results:
        w, h = a["size"]
        counts[status] = counts.get(status, 0) + 1
        print(f"{a['name']:<28} {f'{w} x {h}':>11}  {status:<15} {sha}")
        for p in problems:
            print(f"FAIL {a['name']}.png {p}")
    print("counts: " + ", ".join(f"{n} {s}" for s, n in counts.items()))


def failed(results):
    return any(status == "FAIL" for _a, status, _s, _p in results)


# --- The self-test ---

def _listing(folder):
    return {p.name: mp.sha256_bytes(p.read_bytes()) for p in sorted(Path(folder).iterdir()) if p.is_file()}


def _fresh(folder, assets):
    """folder emptied, then holding the grey placeholders only."""
    if folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)
    for a in assets:
        (folder / f"{a['name']}.png").write_bytes(mp.render_bytes(a))


def _fake(module, drop=None, add=None, replace=None):
    """An in-memory copy of a level module, damaged as asked."""
    fake = types.ModuleType("stand_ins_selftest_fake")
    for n in dir(module):
        if n.startswith("draw_") and n != drop:
            setattr(fake, n, getattr(module, n))
    for n, fn in (add or {}).items():
        setattr(fake, n, fn)
    for n, fn in (replace or {}).items():
        setattr(fake, n, fn)
    return fake


def self_test():
    ok = True

    def verdict(passed, text):
        nonlocal ok
        ok = ok and passed
        print(f"{'PASS' if passed else 'FAIL'}  {text}")

    print(mp.versions())
    level = "level_2"
    if mp.inside(SELFTEST_DIR, HERE) or SELFTEST_DIR.name != "stand-in-selftest" \
            or SELFTEST_DIR.parent.name != "scratch-home":
        print(f"FAIL  self-test folder {SELFTEST_DIR} is not ../scratch-home/stand-in-selftest")
        sys.exit(1)
    before = mp.game_listing()
    print(f"game/ listed before: {len(before)} files, by SHA-256")
    tools_before = _listing(TOOLS)
    try:
        draw(level, out_folder=TOOLS, quiet=True)
        verdict(False, "the guard refuses an output folder inside assignment-10/ (tools/): it did not")
    except StandInError as e:
        verdict(_listing(TOOLS) == tools_before,
                f"the guard refuses an output folder inside assignment-10/ (tools/), writing nothing: {e}")
    if SELFTEST_DIR.exists():
        shutil.rmtree(SELFTEST_DIR)
    SELFTEST_DIR.mkdir(parents=True)
    print(f"self-test folder (outside {HERE.name}/): {SELFTEST_DIR}")
    _manifest, assets = _assets(level)
    module = load_module(level)
    fns = drawings(module, assets)
    by_name = {a["name"]: a for a in assets}

    # 1. The same code gives the same bytes.
    first = {a["name"]: render(a, fns[a["name"]]) for a in assets}
    second = {a["name"]: render(a, fns[a["name"]]) for a in assets}
    same = [n for n in first if first[n] == second[n]]
    verdict(len(same) == len(assets) == 11,
            f"two renders in memory of all {len(assets)} Level 2 drawings are byte for byte the same "
            f"({len(same)} of {len(assets)}), each RGBA at its row's size")

    # 2. Placeholders are drawn over; --check then says stand-in.
    run = SELFTEST_DIR / "run"
    _fresh(run, assets)
    res = draw(level, out_folder=run, module=module, quiet=True)
    verdict(not failed(res) and all(s == "written" for _a, s, _h, _p in res)
            and all((run / f"{n}.png").read_bytes() == first[n] for n in first),
            f"over {len(assets)} grey placeholders: every row written, each file the drawing's bytes")
    got = [s for _a, s, _h, _p in check(level, out_folder=run, quiet=True)]
    verdict(got == ["stand-in"] * len(assets), f"--check then says stand-in for every row ({set(got)})")
    rec = read_record(run, level)
    verdict(rec == {n: mp.sha256_bytes(first[n]) for n in first},
            f"{RECORD} records all {len(rec)} rows by SHA-256")

    # 3. A rerun over its own stand-ins: unchanged. An older recorded stand-in: redrawn.
    listing = _listing(run)
    res = draw(level, out_folder=run, module=module, quiet=True)
    verdict(all(s == "unchanged" for _a, s, _h, _p in res) and _listing(run) == listing,
            "a rerun finds every stand-in unchanged and leaves the folder byte for byte the same")
    (run / RECORD).unlink()
    res = draw(level, out_folder=run, module=module, quiet=True)
    verdict(all(s == "unchanged" for _a, s, _h, _p in res) and _listing(run) == listing,
            f"with {RECORD} lost, a rerun finds every file is its drawing byte for byte, writes no PNG, "
            f"and records all {len(assets)} again")
    older = "ENV-CRUMBLE-LEDGE"
    old = Image.new("RGBA", tuple(by_name[older]["size"]), (120, 110, 100, 255))
    old_bytes = mp.png_bytes(old)
    (run / f"{older}.png").write_bytes(old_bytes)
    (run / RECORD).write_bytes(record_bytes(level, dict(rec, **{older: mp.sha256_bytes(old_bytes)})))
    res = {a["name"]: s for a, s, _h, _p in draw(level, out_folder=run, module=module, quiet=True)}
    verdict(res[older] == "redrawn" and (run / f"{older}.png").read_bytes() == first[older]
            and sum(1 for s in res.values() if s == "unchanged") == len(assets) - 1,
            f"an older stand-in in the record ({older}) is redrawn; the other {len(assets) - 1} unchanged")

    # 4. My image survives.
    mine = "ENEMY-BEETLE-WALK-A"
    img = Image.new("RGBA", tuple(by_name[mine]["size"]), (0, 0, 0, 0))
    ImageDraw.Draw(img).ellipse((20, 20, 236, 150), fill=(30, 140, 90, 255))
    mine_bytes = mp.png_bytes(img)
    (run / f"{mine}.png").write_bytes(mine_bytes)
    res = {a["name"]: s for a, s, _h, _p in draw(level, out_folder=run, module=module, quiet=True)}
    verdict(res[mine] == "replaced, kept" and (run / f"{mine}.png").read_bytes() == mine_bytes,
            f"a different RGBA PNG of the right size, standing for my image ({mine}), "
            f"survives a rerun as {res[mine]!r}, byte for byte")
    got = {a["name"]: s for a, s, _h, _p in check(level, out_folder=run, quiet=True)}
    verdict(got[mine] == "replaced" and mine not in read_record(run, level)
            and sum(1 for s in got.values() if s == "stand-in") == len(assets) - 1,
            f"--check says {got[mine]!r} for it and stand-in for the rest; the record no longer lists it")

    # 5. Damaged modules and drawings: refused, naming it, nothing written.
    def refused(text, folder, expect, **kwargs):
        listing = _listing(folder)
        try:
            draw(level, out_folder=folder, quiet=True, **kwargs)
            verdict(False, f"{text}: not refused")
        except StandInError as e:
            verdict(expect in str(e) and _listing(folder) == listing,
                    f"{text}: refused, nothing written: {e}")

    damaged = SELFTEST_DIR / "damaged"
    _fresh(damaged, assets)
    pack = function_name("PROP-HEALTH-PACK")
    refused("a module missing a row's function", damaged, "PROP-HEALTH-PACK",
            module=_fake(module, drop=pack))
    refused("a module with a function for no manifest row", damaged, "draw_env_not_in_manifest",
            module=_fake(module, add={"draw_env_not_in_manifest": lambda a: None}))
    refused("a drawing of the wrong size", damaged, "PROP-HEALTH-PACK",
            module=_fake(module, replace={pack: lambda a: Image.new("RGBA", (92, 93))}))
    refused("a drawing in RGB", damaged, "PROP-HEALTH-PACK",
            module=_fake(module, replace={pack: lambda a: Image.new("RGB", tuple(a["size"]))}))
    (damaged / "ENV-ASHEN-SKY.png").unlink()
    refused("a row with no file (no placeholder yet)", damaged, "ENV-ASHEN-SKY", module=module)
    (damaged / "ENV-ASHEN-SKY.png").write_bytes(mp.render_bytes(by_name["ENV-ASHEN-SKY"]))
    (damaged / RECORD).write_text('{"format": "walker-rudy.stand-ins", "version": 2}\n')
    refused("a damaged record", damaged, RECORD, module=module)
    (damaged / RECORD).unlink()
    (damaged / f"{mine}.png").write_bytes(b"\xff\xd8\xff\xe0 not a png")
    refused("a row whose file is no PNG", damaged, mine, module=module)

    # 6. Nothing under game/ changed.
    after = mp.game_listing()
    changed = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    verdict(not changed, f"game/ listed after: {len(after)} files; changed, added or removed: {changed}")
    print("drawing SHA-256: " + ", ".join(f"{n} {mp.sha256_bytes(b)}" for n, b in first.items()))
    print("self-test: " + ("PASS" if ok else "FAIL"))
    sys.exit(0 if ok else 1)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("level", nargs="?", help="a level id with a manifest and a drawing module")
    parser.add_argument("--check", action="store_true", help="say what each row's file is; write nothing")
    parser.add_argument("--self-test", action="store_true",
                        help="show the checks can fail; writes only under ../scratch-home/stand-in-selftest/")
    args = parser.parse_args()
    if args.self_test:
        self_test()
    if not args.level:
        parser.error("a level id is required, or --self-test")
    try:
        results = check(args.level) if args.check else draw(args.level)
    except StandInError as e:
        print(mp.versions())
        print(f"FAIL {e}", file=sys.stderr)
        sys.exit(1)
    sys.exit(1 if failed(results) else 0)


if __name__ == "__main__":
    main()
