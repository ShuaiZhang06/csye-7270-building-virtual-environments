#!/usr/bin/env python3
"""Conform every beat of Film 2 to its measured narration, build the gameplay media, and mix each beat's sound.
Run after generate_audio_kokoro.py and before remotion_scenes.py:

    python3 tools/build_reel.py [--only G08 G10]

The film is muted by shuai-z's decision (2026-12-20, "影片静音"): no beat carries the game's sound, only Liam's narration.

Remotion beats: duration = lead + narration + tail, frame-aligned; cue times sit on the narration's own words (the
character position of the phrase in the line); the props get durationSeconds. A beat with shot.image_file gets that
image as a data URI in props.image, because the toolkit renders from beat_sheet.json with no public folder;
tools/images.py --strip takes the data URIs out again after rendering, so the committed sheet stays small and records
each image's SHA-256 instead.

Engine-capture beats (shot.capture_plan): each segment names its take (gdd-01, gdd-02 or gdd-03) and a span of the
take's physics ticks. A 1.0x segment is copied frame for frame from the take's 30 fps encode (every second tick); a
slowed segment is labelled REPLAY and taken from the 60 fps encode, which has every tick, so a ½× replay shows every
physics tick once and a ¼× replay each twice. A segment after a cut carries its own label. If the narration outlasts
the footage, the last frame is held and labelled. Nothing is sped up or retimed to fit a sentence.

Each beat's audio becomes mix/beat-<ID>.wav (48 kHz stereo), named in audio_file.

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20, from Assignment 9's
tools/build_reel.py (../../assignment-9/youtube/claude-liam-walker-rudy-scorpion/).
"""
import argparse, base64, hashlib, json, math, os, subprocess, wave
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
FONTS = Path(os.environ.get("BRUTALIST_ART", Path.home() / "csye7270/brutalist.art")) / "runtime/fonts"
FPS, SR, W, H = 30, 48000, 3840, 2160
NARR_LEAD = 0.3      # s of silence before narration in gameplay beats
TAIL = 0.5           # s after the last word, before the cut
CHIP_Y = H - 130     # baseline row of chips, inside the 5% title-safe inset
GAP = 16

# take → (30 fps encode, 60 fps encode, the name on the provenance chip)
CAPTURES = {t: (f"capture/{t}.mp4", f"capture/{t}-60.mp4", t) for t in ("gdd-01", "gdd-02", "gdd-03")}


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


def chip(text, size=46, bg=(20, 18, 16, 235), fg=(255, 255, 255, 255)):
    f = ImageFont.truetype(str(FONTS / "Inter/static/Inter_28pt-Medium.ttf"), size)
    box = ImageDraw.Draw(Image.new("RGBA", (4, 4))).textbbox((0, 0), text, font=f)
    w, h = box[2] - box[0] + 48, box[3] - box[1] + 30
    img = Image.new("RGBA", (w, h), bg)
    ImageDraw.Draw(img).text((24, 15 - box[1]), text, font=f, fill=fg)
    return img


def build_gameplay(b, narr_path):
    plan = b["shot"]["capture_plan"]
    assert plan.get("muted"), b["beat_id"]
    narr = decode(narr_path)
    nsec = len(narr) / SR
    # Timeline in output frames. A 1.0x segment: frames [from, to) of the 30 fps encode. A slowed one: ticks
    # [tick_from, tick_to) of the 60 fps encode, each tick held 1 / (2 · speed) output frames.
    timeline, t = [], 0
    for s in plan["segments"]:
        if s["speed"] == 1.0:
            n = s["to"] - s["from"]
        else:
            k = 1.0 / (2 * s["speed"])
            assert abs(k - round(k)) < 1e-9 and round(k) >= 1, s      # ½× → 1 frame a tick, ¼× → 2
            n = (s["tick_to"] - s["tick_from"]) * round(k)
        timeline.append({**s, "out_from": t, "out_frames": n}); t += n
    action = t
    need = frames_for(NARR_LEAD + nsec + TAIL)
    hold = max(0, need - action)
    total = action + hold
    dur = total / FPS
    # ---- overlays: (png, x, y, t0, t1)
    work = REEL / "clips_work" / b["beat_id"]; work.mkdir(parents=True, exist_ok=True)
    overlays = []
    row = chip("Ag", 48).height
    seg_chips = {c for s in timeline for c in s.get("chips", [])}
    assert len(seg_chips) <= 1, seg_chips
    left2 = max((chip(c, 48).width for c in seg_chips), default=0)
    provs = [chip(f"GODOT 4.7.2 · MOVIE MAKER · 4K ENGINE CAPTURE · {CAPTURES[s['capture']][2]} · ticks {s['tick_from']}–{s['tick_to'] - 1}"
                  + (" · every tick" if s["speed"] != 1.0 else ""), 40) for s in timeline]
    prov_y = CHIP_Y - row - GAP - provs[0].height      # the row above the bottom row of chips
    if left2 and W - 200 - max(p.width for p in provs) < 200 + left2 + 32:
        prov_y -= row + GAP                            # a stand-in chip on the left of that row: go up one row
    prov_boxes = []
    for i, (s, prov) in enumerate(zip(timeline, provs)):
        p = work / f"prov{i}.png"; prov.save(p)
        t1 = (s["out_from"] + s["out_frames"]) / FPS if i < len(timeline) - 1 else dur
        overlays.append((p, W - 200 - prov.width, prov_y, s["out_from"] / FPS, t1))
        prov_boxes.append((W - 200 - prov.width, prov.width, prov.height))
    for i, c in enumerate(plan.get("chips", [])):          # every frame: the scripted-input label
        im = chip(c, 48); p = work / f"chip{i}.png"; im.save(p)
        overlays.append((p, 200, CHIP_Y - im.height - i * (im.height + GAP), 0, dur))
    base_rows = len(plan.get("chips", []))
    for i, s in enumerate(timeline):                       # per segment: the stand-in-art label, held over a held frame too
        for j, c in enumerate(s.get("chips", [])):
            im = chip(c, 48); p = work / f"segchip{i}_{j}.png"; im.save(p)
            t1 = (s["out_from"] + s["out_frames"]) / FPS if i < len(timeline) - 1 else dur
            overlays.append((p, 200, CHIP_Y - im.height - (base_rows + j) * (im.height + GAP), s["out_from"] / FPS, t1))
    label_y = prov_y - GAP - row
    for s in timeline:
        if s.get("label"):
            im = chip(s["label"], 48, bg=(61, 57, 41, 225)); p = work / f"seg{s['out_from']}.png"; im.save(p)
            overlays.append((p, W - 200 - im.width, label_y, s["out_from"] / FPS, (s["out_from"] + s["out_frames"]) / FPS))
    if hold:
        im = chip(f"HELD FINAL FRAME · {hold / FPS:.1f} s · no gameplay", 48, bg=(61, 57, 41, 225)); p = work / "hold.png"; im.save(p)
        overlays.append((p, W - 200 - im.width, label_y, action / FPS, dur))
    # ---- video graph: one input per (take, encode), split into its segments
    keys = list(dict.fromkeys((s["capture"], s["speed"] != 1.0) for s in timeline))
    inputs, idx = [], {}
    for k in keys:
        idx[k] = len(idx)
        inputs += ["-i", str(REEL / CAPTURES[k[0]][1 if k[1] else 0])]
    uses = {k: [i for i, s in enumerate(timeline) if (s["capture"], s["speed"] != 1.0) == k] for k in keys}
    fc = [f"[{idx[k]}:v]split={len(uses[k])}" + "".join(f"[s{i}]" for i in uses[k]) for k in keys]
    parts = []
    for i, s in enumerate(timeline):
        if s["speed"] == 1.0:
            fc.append(f"[s{i}]trim=start_frame={s['from']}:end_frame={s['to']},setpts=PTS-STARTPTS[g{i}]")
        else:
            rep = round(1.0 / (2 * s["speed"]))
            fc.append(f"[s{i}]trim=start_frame={s['tick_from']}:end_frame={s['tick_to']},setpts=PTS-STARTPTS,"
                      f"setpts=N*{rep}/({FPS}*TB),fps={FPS},tpad=stop_mode=clone:stop={rep},"
                      f"trim=end_frame={s['out_frames']},setpts=PTS-STARTPTS[g{i}]")
        parts.append(f"[g{i}]")
    fc.append("".join(parts) + f"concat=n={len(timeline)}:v=1:a=0,tpad=stop_mode=clone:stop={hold}[base]")
    prev, n_in = "base", len(keys)
    for j, (png, x, yy, t0, t1) in enumerate(overlays):
        inputs += ["-i", str(png)]
        # Half a frame early at both ends, so that on the first frame of a segment its own label shows, not the last one's
        # (frame k sits at t = k/30 exactly, and between() includes both ends).
        h = 0.5 / FPS
        fc.append(f"[{prev}][{j + n_in}:v]overlay={x}:{yy}:enable='between(t,{t0 - h:.4f},{t1 - h:.4f})'[o{j}]")
        prev = f"o{j}"
    out = REEL / f"media/{b['beat_id']}.mp4"; out.parent.mkdir(exist_ok=True)
    sig = json.dumps({"plan": plan, "total": total, "overlays": [(Path(o[0]).name, o[1], o[2], round(o[3], 4), round(o[4], 4)) for o in overlays],
                      "src": [(REEL / CAPTURES[k[0]][1 if k[1] else 0]).stat().st_size for k in keys], "v": 4}, sort_keys=True, ensure_ascii=False)
    sig_path = work / "video-signature.json"
    if not (out.exists() and sig_path.exists() and sig_path.read_text() == sig):
        sh(["ffmpeg", "-v", "error", "-y"] + inputs + ["-filter_complex", ";".join(fc), "-map", f"[{prev}]",
            "-frames:v", str(total), "-r", str(FPS), "-c:v", "libx264", "-preset", "medium", "-crf", "14",
            "-pix_fmt", "yuv420p", "-an", str(out)])
        sig_path.write_text(sig)
    got = int(sh(["ffprobe", "-v", "error", "-select_streams", "v", "-count_frames", "-show_entries",
                  "stream=nb_read_frames", "-of", "csv=p=0", str(out)]).strip())
    if got != total:
        raise SystemExit(f"{b['beat_id']}: built {got} frames, planned {total}")
    # ---- audio: the narration alone (muted film)
    mix = np.zeros((round(dur * SR), 2), np.float32)
    o = round(NARR_LEAD * SR); mix[o:o + len(narr)] += narr[:len(mix) - o]
    plan.update({"action_frames": action, "held_final_frames": hold, "total_frames": total,
                 "captures": list(dict.fromkeys(s["capture"] for s in timeline))})
    px = max(x for x, w, h in prov_boxes); pw = min(w - (px - x) for x, w, h in prov_boxes); ph = min(h for x, w, h in prov_boxes)
    b.setdefault("qc", {}).update({
        "contrast_regions": [{"label": "provenance chip", "box": [round((px + 8) / W, 4), round((prov_y + 4) / H, 4),
                                                                  round((px + pw - 8) / W, 4), round((prov_y + ph - 4) / H, 4)]}],
        "contrast_reason": "Engine capture: the whole-frame ink average measures the game's art, not text. The film's own essential text is its chips; the provenance chip is on every frame and is measured locally."})
    return dur, mix


def data_uri(path):
    data = path.read_bytes()
    mime = "image/png" if path.suffix == ".png" else "image/jpeg"
    return f"data:{mime};base64," + base64.b64encode(data).decode(), hashlib.sha256(data).hexdigest()


def build_remotion(b, narr_path):
    narr = decode(narr_path)
    nsec = len(narr) / SR
    lead = float(b.get("lead_silence_s", 0.0))
    total = frames_for(lead + nsec + float(b.get("tail_s", TAIL)))
    dur = total / FPS
    mix = np.zeros((round(dur * SR), 2), np.float32)
    o = round(lead * SR); mix[o:o + len(narr)] += narr[:len(mix) - o]
    shot = b["shot"]; props = shot["remotion"]["props"]
    props["durationSeconds"] = round(dur, 4)
    if shot.get("image_file"):
        props["image"], shot["image_sha256"] = data_uri(REEL / shot["image_file"])
    if shot.get("cue_cards"):
        props["cues"] = sorted(({"at": cue_time(b["narration_text"], p, lead, nsec), "card": k} for p, k in shot["cue_cards"]),
                               key=lambda c: c["at"])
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
        shot = b["shot"]
        dur, mix = build_gameplay(b, narr) if shot.get("capture_plan") else build_remotion(b, narr)
        write_wav(REEL / f"mix/beat-{bid}.wav", mix)
        b["audio_file"] = f"mix/beat-{bid}.wav"
        b["actual_duration_s"] = round(dur, 6)
        extra = ""
        if shot.get("capture_plan"):
            cp = shot["capture_plan"]
            extra = f"  action {cp['action_frames'] / FPS:.1f}s  held {cp['held_final_frames'] / FPS:.1f}s"
        print(f"{bid:5} {dur:7.3f}s  {'gameplay' if shot.get('capture_plan') else shot['remotion']['pattern']}{extra}")
    path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
    print("total", round(sum(b.get("actual_duration_s", 0.0) for b in sheet["beats"]), 2), "s")


if __name__ == "__main__":
    main()
