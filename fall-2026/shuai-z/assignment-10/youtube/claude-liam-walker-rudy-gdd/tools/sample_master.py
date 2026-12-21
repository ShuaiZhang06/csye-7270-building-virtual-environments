#!/usr/bin/env python3
"""Sample the rendered master for the frame review: for every beat, frames at 10 %, 50 % and 90 % of its slot, read from the
master itself at the beat's start time (the running sum of actual_duration_s), tiled into contact sheets in _qc/frames/, plus
per-beat loudness (EBU R128 integrated, true peak) of the master's audio.

    python3 sample_master.py ../exports/landscape/<slug>.mp4      # from tools/

The film is muted: the audio is Liam's narration only, so the loudness rows measure the voice.

Copied by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20, from the Assignment 9 film's
tools/sample_master.py, unchanged but for this docstring.
"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image
from common import REEL

master = Path(sys.argv[1]).resolve()
out = REEL / "_qc/frames"
out.mkdir(parents=True, exist_ok=True)
beats = json.loads((REEL / "beat_sheet.json").read_text())["beats"]
dur = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(master)]))
total = sum(b["actual_duration_s"] for b in beats)
print(f"master {dur:.3f} s, sheet {total:.3f} s, difference {dur - total:+.3f} s")

t0, tiles, rows = 0.0, [], []
for b in beats:
    d = b["actual_duration_s"]
    for f in (0.1, 0.5, 0.9):
        t = t0 + d * f
        p = out / f"{b['beat_id']}-{int(f * 100):02d}.jpg"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.3f}", "-i", str(master), "-frames:v", "1", "-vf", "scale=960:-1",
                        "-q:v", "3", str(p)], check=True)
        tiles.append((b["beat_id"], p))
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-ss", f"{t0:.3f}", "-t", f"{d:.3f}", "-i", str(master), "-vn",
                        "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    i = [l for l in r.splitlines() if l.strip().startswith("I:")][-1].split()[1]
    pk = [l for l in r.splitlines() if l.strip().startswith("Peak:")][-1].split()[1]
    rows.append(f"{b['beat_id']:5} {t0:8.2f} s  {d:6.2f} s  I {i:>6} LUFS  TP {pk:>6} dBFS")
    t0 += d

per = 12  # 4 beats x 3 frames per sheet
for k in range(0, len(tiles), per):
    group = tiles[k:k + per]
    w, h = Image.open(group[0][1]).size
    sheet = Image.new("RGB", (w * 3, h * ((len(group) + 2) // 3)), "white")
    for j, (_, p) in enumerate(group):
        sheet.paste(Image.open(p), ((j % 3) * w, (j // 3) * h))
    sheet.save(out / f"sheet-{k // per:02d}.jpg", quality=85)
(out / "loudness.txt").write_text("\n".join(rows) + "\n")
print("\n".join(rows))
