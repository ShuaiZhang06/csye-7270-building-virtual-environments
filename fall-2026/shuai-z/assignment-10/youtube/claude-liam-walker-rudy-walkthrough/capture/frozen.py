"""Frozen-frame check (Assignment 9's capture/frozen.py, adapted to this film's log). Movie Maker writes one image per frame;
two identical images in a row are two identical pictures. From each "frame N ..." line of the driver's log this builds what
that frame should draw: the level, Main's state, Rudy's place (to the whole pixel), mode, hearts, gear and facing, the pause,
the title and the card, and for each scorpion its state, place and facing, plus, while the debug view shows, the numbers its
label prints; Voss's state, place, health and phase. While the HUD's black fade is fully up (alpha 1.00) and no card shows,
the screen is black whatever happens behind it, so the drawn state is just "black". A repeated image is allowed only where
that drawn state did not change; a repeat where it did means the window did not draw, and the take is void. So is any "draw"
line that says false, or a file whose frame count differs from the log's.

    python3 frozen.py <take.avi|take.ogv> <run.log>

An MJPEG AVI is compared by its packets; any other file by its decoded frames. In an Ogg Theora take, Godot's writer
stores a frame identical to the one before as an empty packet, which a decoder skips: launch-1's take has 11574 packets,
796 of them empty. So for an OGV the images are indexed by their pts (time base 1/60, so pts = frame), every pts the
decoder skips must be an empty packet (ffprobe lists them), and it counts as a repeat of the frame before. Written by
Claude Code (Claude Opus 5.5), 2026-12-20; the OGV indexing added the same day, after the first check of launch-1 counted
10778 decoded frames against 11574 log frames.
"""
import re, subprocess, sys

media, log = sys.argv[1], sys.argv[2]
copy = ["-c", "copy"] if media.endswith(".avi") else []
rows = [l.split(",") for l in subprocess.run(
    ["ffmpeg", "-v", "error", "-i", media, "-map", "0:v"] + copy + ["-f", "framemd5", "-"],
    capture_output=True, text=True, check=True).stdout.splitlines() if l and not l.startswith("#")]
if media.endswith(".avi"):
    md5 = [r[-1].strip() for r in rows]
else:
    pk = [l.split(",") for l in subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "packet=pts,size",
          "-of", "csv=p=0", media], capture_output=True, text=True, check=True).stdout.split()]
    sizes = {int(p): int(z) for p, z in pk}
    assert sorted(sizes) == list(range(len(sizes))), "packet pts are not 0..n-1"
    decoded = {int(r[2]): r[-1].strip() for r in rows}
    empty = {p for p, z in sizes.items() if z == 0}
    assert set(decoded) == set(sizes) - empty, "a skipped frame is not an empty packet, or an empty packet decoded"
    assert 0 in decoded
    md5 = []
    for p in range(len(sizes)):
        md5.append(decoded[p] if p in decoded else md5[-1])
    print(f"{media.split('/')[-1]}: {len(sizes)} packets, {len(empty)} empty (a repeat of the frame before)")


def drawn(rest):
    head, *parts = rest.split(" | ")
    g = head.split()
    level, main = g[0], g[1]
    kv = dict(zip(g[2::2], g[3::2]))   # rudy x .. y .. (mode is a bare word; recovered below)
    mode = g[g.index("y") + 2] if "y" in g else ""
    if float(kv.get("fade", "0")) >= 0.995 and kv.get("card") != "true":
        return ("black",)
    rx = float(g[g.index("x") + 1])
    # The debug view is drawn by each scorpion's own AiDebug child, so it shows only for a scorpion that is not hidden (a
    # DEFEATED one hides after SQUASH_TICKS, 24: scorpion.gd:264-265) and whose 450 px circle reaches the screen (taken as
    # Rudy's x +- 960, plus 100 px for the camera's smoothing). With none such, F3 changes no pixel (launch-1 frame 3939:
    # A hidden, B-D 1608 px and more away; the frames were looked at).
    def shown(f):
        return not (f[1] == "DEFEATED" and int(dict(zip(f[2::2], f[3::2]))["t"]) >= 24) and \
            abs(float(dict(zip(f[2::2], f[3::2]))["x"]) - rx) <= 960 + 450 + 100
    view = kv.get("view") == "true" and any(shown(p.split()) for p in parts if not p.startswith("voss"))
    key = [level, main, round(rx), round(float(g[g.index("y") + 1])), mode, kv.get("hearts"),
           kv.get("gear"), kv.get("face"), kv.get("paused"), kv.get("title"), kv.get("card"), view]
    for p in parts:
        f = p.split()
        if f[0] == "voss":
            v = dict(zip(f[2::2], f[3::2]))
            key.append(("voss", f[1], round(float(v["x"])), round(float(v["y"])), v["hp"], v["phase"]))
            continue
        name, st = f[0], f[1]
        s = dict(zip(f[2::2], f[3::2]))
        k = [name, st, round(float(s["x"])), s.get("face")]
        if view and shown(f):
            k.append(round(float(s["d"])))
            if st in ("EMERGING", "BURROWING"):
                k.append(s.get("t"))
            if st == "DEFEATED":  # the label stops at SQUASH_TICKS: mini(t + 1, 24) (scorpion_debug.gd)
                k.append(min(int(s["t"]) + 1, 24))
            if st == "CHASING":
                k += [s.get("out"), s.get("probe")]
        key.append(tuple(k))
    return tuple(key)


state = {}
for l in open(log, errors="replace"):
    m = re.match(r"^frame (\d+) (.*)$", l.rstrip("\n"))
    if m:
        state[int(m.group(1))] = drawn(m.group(2))
draws = [l.strip() for l in open(log, errors="replace") if l.startswith("draw ")]
reps = [i for i in range(1, len(md5)) if md5[i] == md5[i - 1]]
bad = [i for i in reps if i in state and i - 1 in state and state[i] != state[i - 1]]
print(f"{media.split('/')[-1]}: {len(md5)} frames, log frames {min(state)}-{max(state)}, {len(reps)} repeated images, "
      f"{len(bad)} where the drawn state changed {bad[:20]}; draw lines {draws}")
for i in bad[:3]:
    print("  ", i - 1, state[i - 1])
    print("  ", i, state[i])
ok = not bad and len(draws) == 1 and draws[0].endswith("true") and len(md5) == max(state) + 1
sys.exit(0 if ok else 1)
