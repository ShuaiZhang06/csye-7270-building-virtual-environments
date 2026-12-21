#!/usr/bin/env python3
"""Take the image data URIs out of beat_sheet.json after the scenes are rendered.

build_reel.py puts each beat's shot.image_file into props.image as a data URI (the toolkit renders from the sheet and
has no public folder). After remotion_scenes.py and ./art final, run

    python3 tools/images.py --strip

to replace each data URI with "", keeping shot.image_file and shot.image_sha256, so the committed sheet records which
image each scene showed without carrying it. --check confirms every image still has the recorded SHA-256.

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20.
"""
import argparse, hashlib, json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]

ap = argparse.ArgumentParser()
ap.add_argument("--strip", action="store_true")
ap.add_argument("--check", action="store_true")
a = ap.parse_args()
path = REEL / "beat_sheet.json"
sheet = json.loads(path.read_text())
n = 0
for b in sheet["beats"]:
    shot = b["shot"]
    if not shot.get("image_file"):
        continue
    sha = hashlib.sha256((REEL / shot["image_file"]).read_bytes()).hexdigest()
    assert shot.get("image_sha256") == sha, (b["beat_id"], shot.get("image_sha256"), sha)
    if a.strip:
        shot["remotion"]["props"]["image"] = ""
    n += 1
    print(f"{b['beat_id']:5} {shot['image_file']:28} {sha}")
if a.strip:
    path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
print(f"{n} images {'stripped' if a.strip else 'checked'}")
