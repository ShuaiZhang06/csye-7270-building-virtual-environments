#!/usr/bin/env python3
"""Conform every beat of Film 1 (adapted from the Assignment 9 film's script) to its measured narration, and build the
gameplay and still media. Run after generate_audio_kokoro.py and before remotion_scenes.py:

    python3 tools/build_reel.py [--only G04 G05]

Remotion beats: duration = lead + narration + tail, frame-aligned; cue times are placed on the narration's own words; the
props get durationSeconds.

Engine-capture beats (shot.capture_plan): each segment names its take (launch-1, launch-2) by frames of the 60-frame take.
capture/<take>.mp4 holds the take's even frames at 30 fps, so take frame f is mp4 frame f/2 and a 1.0x segment plays the
take at its own speed, frame for frame from that hashed file. Slowed segments are labelled REPLAY; a segment with a "crop"
box shows that 16:9 region of the same frames scaled up to 3840x2160 (Lanczos), and its label says ENLARGED; if narration
outlasts the footage, the last frame is held and labelled. Nothing is sped up, centre-cut or retimed to fit a sentence.

The film is muted (shuai-z's decision): no sound from the game is used, only Liam's narration. Every gameplay frame carries
the scripted-input chip; every frame whose run-log line names Levels 2–6 also carries the stand-in chip; each segment
carries its provenance chip. Chips sit at the bottom, or at the top for a beat whose footage puts text there (the pause
screen's controls line).

Each beat's audio becomes mix/beat-<ID>.wav (48 kHz stereo), named in audio_file; compile.py takes it as that beat's sound.
Written by Claude Code (Claude Opus 5.5), 2026-12-20.
"""
import os
import argparse, json, math, subprocess, wave
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from common import frames

REEL = Path(__file__).resolve().parents[1]
FONTS = Path(os.environ.get("BRUTALIST_ART", Path.home() / "csye7270/brutalist.art")) / "runtime/fonts"   # the toolkit checkout
FPS, SR, W, H = 30, 48000, 3840, 2160
NARR_LEAD = 0.3      # s of silence before narration in evidence beats
TAIL = 0.5           # s after the last word, before the cut
CHIP_BOTTOM = H - 130   # bottom edge of the lowest row of chips, inside the 5 % title-safe inset
CHIP_TOP = 170          # top edge of the highest row when chips sit at the top: below the HUD's hearts (4K y 60–150)
GAP = 16

CAPTURES = {"launch-1": "capture/launch-1.mp4", "launch-2": "capture/launch-2.mp4"}
_LOGS = {}


def log(take):
    if take not in _LOGS:
        _LOGS[take] = frames(take)
    return _LOGS[take]


def sh(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"command failed: {' '.join(map(str, cmd))}\n{r.stderr[-1500:]}")
    return r.stdout


def decode(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-f", "s16le", "-ac", "2", "-ar", str(SR), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16).reshape(-1, 2).astype(np.float32) / 32768.0


def write_wav(path, data):
    path.parent.mkdir(exist_ok=True)
    pcm = (np.clip(data, -1.0, 1.0) * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())


def frames_for(seconds):
    return math.ceil(seconds * FPS - 1e-6)


def cue_time(text, phrase, lead, narr):
    i = text.lower().find(phrase.lower())
    if i < 0:
        raise SystemExit(f"cue phrase not in narration: {phrase!r}")
    return round(lead + narr * i / max(len(text), 1), 2)


def chip(text, size=48, bg=(20, 18, 16, 235), fg=(255, 255, 255, 255)):
    f = ImageFont.truetype(str(FONTS / "Inter/static/Inter_28pt-Medium.ttf"), size)
    d = ImageDraw.Draw(Image.new("RGBA", (4, 4)))
    box = d.textbbox((0, 0), text, font=f)
    ref = d.textbbox((0, 0), "ÅgÉy|", font=f)        # one height for every chip of a size, whatever its glyphs
    w, h = box[2] - box[0] + 48, ref[3] - ref[1] + 30
    img = Image.new("RGBA", (w, h), bg)
    ImageDraw.Draw(img).text((24 - box[0], 15 - ref[1]), text, font=f, fill=fg)
    return img


def rows_y(n_rows, h, at):
    """y of each row's top edge: row 0 is nearest the edge the chips sit on."""
    if at == "top":
        return [CHIP_TOP + r * (h + GAP) for r in range(n_rows)]
    return [CHIP_BOTTOM - h - r * (h + GAP) for r in range(n_rows)]


def runs(flags):
    """[(start, end)) index runs where flags is true."""
    out, s = [], None
    for i, v in enumerate(flags + [False]):
        if v and s is None:
            s = i
        elif not v and s is not None:
            out.append((s, i)); s = None
    return out


def build_gameplay(b, narr_path):
    plan = b["shot"]["capture_plan"]
    at = plan.get("chips_at", "bottom")
    narr = decode(narr_path) if narr_path else np.zeros((0, 2), np.float32)
    nsec = len(narr) / SR
    lead = NARR_LEAD
    timeline, t = [], 0
    for s in plan["segments"]:
        assert s["from"] % 2 == 0 and s["to"] % 2 == 0, s
        n = round((s["to"] - s["from"]) / 2 / s["speed"])
        timeline.append({**s, "out_from": t, "out_frames": n}); t += n
    action = t
    need = frames_for(lead + nsec + TAIL) if nsec else action
    hold = max(0, need - action)
    total = action + hold
    dur = total / FPS
    takes = list(dict.fromkeys(s["capture"] for s in timeline))
    # Which take frame each output frame shows; the held frames show the last one.
    shown = []
    for s in timeline:
        a2 = s["from"] // 2
        shown += [(s["capture"], 2 * (a2 + math.floor(j * s["speed"] + 1e-9))) for j in range(s["out_frames"])]
    shown += [shown[-1]] * hold
    stand = [log(k)[min(f, max(log(k)))]["level"] in set(plan["stand_in_levels"]) for k, f in shown]
    # ---- overlays
    work = REEL / "clips_work" / b["beat_id"]; work.mkdir(parents=True, exist_ok=True)
    overlays = []   # (png, x, y, t0, t1)
    label = chip(plan["chips"][0]); note = chip(plan["stand_in_chip"])
    h = label.height
    assert note.height == h
    y = rows_y(3, h, at)
    left_end = {0: 200 + label.width, 1: 200 + note.width if any(stand) else 200}
    p = work / "chip-label.png"; label.save(p)
    overlays.append((p, 200, y[0], 0, dur))
    p = work / "chip-stand-in.png"; note.save(p)
    for s0, s1 in runs(stand):
        overlays.append((p, 200, y[1], s0 / FPS, s1 / FPS))
    boxes = {"scripted-input chip": (200, y[0], label.width, h)}
    for i, s in enumerate(timeline):
        prov = chip(f"GODOT 4.7.2 MOVIE MAKER · 4K · {s['capture']} · frames {s['from']}–{s['to'] - 1} @ 60", 40)
        px, py = W - 200 - prov.width, y[1] + (h - prov.height) // 2
        assert px > left_end[1] + 40, (b["beat_id"], "the provenance chip meets the stand-in chip", px, left_end[1])
        p = work / f"prov{i}.png"; prov.save(p)
        t1 = (s["out_from"] + s["out_frames"]) / FPS if i < len(timeline) - 1 else dur
        overlays.append((p, px, py, s["out_from"] / FPS, t1))
        if s.get("label"):
            im = chip(s["label"], bg=(61, 57, 41, 225)); p = work / f"seg{i}.png"; im.save(p)
            overlays.append((p, W - 200 - im.width, y[2], s["out_from"] / FPS, (s["out_from"] + s["out_frames"]) / FPS))
    if hold:
        im = chip(f"HELD FINAL FRAME · {hold / FPS:.1f} s · no gameplay", bg=(61, 57, 41, 225)); p = work / "hold.png"; im.save(p)
        overlays.append((p, W - 200 - im.width, y[2], action / FPS, dur))
    # ---- video graph: one input per take, split into its segments
    inputs, idx = [], {}
    for k in takes:
        idx[k] = len(idx)
        inputs += ["-i", str(REEL / CAPTURES[k])]
    fc = []
    uses = {k: [i for i, s in enumerate(timeline) if s["capture"] == k] for k in takes}
    for k in takes:
        fc.append(f"[{idx[k]}:v]split={len(uses[k])}" + "".join(f"[s{i}]" for i in uses[k]))
    parts = []
    for i, s in enumerate(timeline):
        kx = 1.0 / s["speed"]
        crop = ""
        if s.get("crop"):
            cx, cy, cw, ch = s["crop"]
            assert abs(cw / ch - W / H) < 0.01 and "ENLARGED" in s.get("label", ""), s
            crop = f",crop={cw}:{ch}:{cx}:{cy},scale={W}:{H}:flags=lanczos"
        fc.append(f"[s{i}]trim=start_frame={s['from'] // 2}:end_frame={s['to'] // 2},setpts=PTS-STARTPTS" + crop
                  + (f",setpts={kx:.4f}*PTS,fps={FPS}" if s["speed"] != 1.0 else "")
                  + f",trim=end_frame={s['out_frames']},setpts=PTS-STARTPTS[g{i}]")
        parts.append(f"[g{i}]")
    fc.append("".join(parts) + f"concat=n={len(timeline)}:v=1:a=0,tpad=stop_mode=clone:stop={hold}[base]")
    prev = "base"
    n_in = len(takes)
    for j, (png, x, yy, t0, t1) in enumerate(overlays):
        inputs += ["-i", str(png)]
        fc.append(f"[{prev}][{j + n_in}:v]overlay={x}:{yy}:enable='between(t,{t0:.4f},{t1 - 0.0001:.4f})'[o{j}]")
        prev = f"o{j}"
    out = REEL / f"media/{b['beat_id']}.mp4"; out.parent.mkdir(exist_ok=True)
    sig = json.dumps({"plan": plan, "total": total, "overlays": [(Path(o[0]).name, o[1], o[2], round(o[3], 4), round(o[4], 4)) for o in overlays],
                      "src": [(REEL / CAPTURES[k]).stat().st_size for k in takes], "v": 3}, sort_keys=True, ensure_ascii=False)
    sig_path = work / "video-signature.json"
    cached = out.exists() and sig_path.exists() and sig_path.read_text() == sig
    if not cached:
        sh(["ffmpeg", "-v", "error", "-y"] + inputs + ["-filter_complex", ";".join(fc), "-map", f"[{prev}]",
            "-frames:v", str(total), "-r", str(FPS), "-c:v", "libx264", "-preset", "medium", "-crf", "14",
            "-pix_fmt", "yuv420p", "-an", str(out)])
        sig_path.write_text(sig)
    got = int(sh(["ffprobe", "-v", "error", "-select_streams", "v", "-count_frames", "-show_entries",
                  "stream=nb_read_frames", "-of", "csv=p=0", str(out)]).strip())
    if got != total:
        raise SystemExit(f"{b['beat_id']}: built {got} frames, planned {total}")
    # ---- audio: the narration alone (the game is muted)
    mix = np.zeros((round(dur * SR), 2), np.float32)
    if nsec:
        o = round(lead * SR); mix[o:o + len(narr)] += narr[:len(mix) - o]
    b["shot"]["capture_plan"].update({"action_frames": action, "held_final_frames": hold, "total_frames": total, "captures": takes,
                                      "stand_in_chip_frames": sum(stand)})
    # The scripted-input chip is on every frame of the beat, in one place: measure it locally.
    x0, y0, w0, h0 = boxes["scripted-input chip"]
    b.setdefault("qc", {}).update({
        "contrast_regions": [{"label": "scripted-input chip", "box": [round((x0 + 8) / W, 4), round((y0 + 4) / H, 4),
                                                                      round((x0 + w0 - 8) / W, 4), round((y0 + h0 - 4) / H, 4)]}],
        "contrast_reason": "Engine capture: the whole-frame ink average measures the game's art, not text. The film's own essential text is its chips; the scripted-input chip is on every frame and is measured locally."})
    return dur, mix


def build_still(b, narr_path):
    img = Image.open(REEL / b["shot"]["still_plan"]["image"]).convert("RGB")
    canvas = Image.new("RGB", (W, H), (250, 249, 245))
    img.thumbnail((W, H), Image.LANCZOS)
    canvas.paste(img, ((W - img.width) // 2, (H - img.height) // 2))
    work = REEL / "clips_work" / b["beat_id"]; work.mkdir(parents=True, exist_ok=True)
    frame = work / "frame.png"; canvas.save(frame)
    narr = decode(narr_path)
    total = frames_for(NARR_LEAD + len(narr) / SR + TAIL + 0.4)
    dur = total / FPS
    out = REEL / f"media/{b['beat_id']}.mp4"; out.parent.mkdir(exist_ok=True)
    sh(["ffmpeg", "-v", "error", "-y", "-loop", "1", "-i", str(frame), "-frames:v", str(total), "-r", str(FPS),
        "-c:v", "libx264", "-preset", "medium", "-crf", "14", "-pix_fmt", "yuv420p", str(out)])
    mix = np.zeros((round(dur * SR), 2), np.float32)
    o = round(NARR_LEAD * SR); mix[o:o + len(narr)] += narr[:len(mix) - o]
    return dur, mix


def build_remotion(b, narr_path):
    narr = decode(narr_path)
    nsec = len(narr) / SR
    lead = float(b.get("lead_silence_s", 0.0))
    total = frames_for(lead + nsec + float(b.get("tail_s", TAIL)))
    dur = total / FPS
    mix = np.zeros((round(dur * SR), 2), np.float32)
    o = round(lead * SR); mix[o:o + len(narr)] += narr[:len(mix) - o]
    rem = b["shot"]["remotion"]; props = rem["props"]
    props["durationSeconds"] = round(dur, 4)
    text = b["narration_text"]
    if b["shot"].get("cue_phrases"):
        props["cues"] = sorted(({"at": cue_time(text, c["phrase"], lead, nsec), "line": c["line"], "label": c["label"]}
                                for c in b["shot"]["cue_phrases"]), key=lambda c: c["at"])
    return dur, mix


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", nargs="*")
    a = ap.parse_args()
    path = REEL / "beat_sheet.json"
    sheet = json.loads(path.read_text())
    for b in sheet["beats"]:
        bid = b["beat_id"]
        if a.only and bid not in a.only:
            continue
        narr = REEL / f"mp3/beat-{bid}.mp3"
        narr = narr if b.get("narration_text") else None
        shot = b["shot"]
        if shot.get("capture_plan"):
            dur, mix = build_gameplay(b, narr)
        elif shot.get("still_plan"):
            dur, mix = build_still(b, narr)
        else:
            dur, mix = build_remotion(b, narr)
        write_wav(REEL / f"mix/beat-{bid}.wav", mix)
        b["audio_file"] = f"mix/beat-{bid}.wav"
        b["actual_duration_s"] = round(dur, 6)
        b.pop("render_duration_s", None)
        cp = shot.get("capture_plan")
        print(f"{bid:5} {dur:7.3f}s  " + (f"gameplay, {cp['action_frames']} action + {cp['held_final_frames']} held" if cp else
                                         "still" if shot.get("still_plan") else shot["remotion"]["pattern"]))
    path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
    print("total", round(sum(b.get("actual_duration_s", 0.0) for b in sheet["beats"]), 2), "s")


if __name__ == "__main__":
    main()
