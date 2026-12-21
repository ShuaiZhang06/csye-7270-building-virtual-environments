"""Frozen-frame check (Assignment 7's, as Assignment 9's film adapted it; Film 2 uses it unchanged on its own log format). Movie Maker writes one MJPEG packet per frame; two identical packets in a
row are two identical images. From each "frame N ..." line of the driver's log this builds what that frame should draw:
Rudy's place, mode, hearts and gear, Main's state and the pause, and for each scorpion its state, place and facing, plus,
while the debug view shows, the numbers its label prints (Rudy's distance, the tick count of a timed state (a DEFEATED one stops at 24/24), the give-up
count while chasing). Fields the screen does not show (a buried scorpion's tick count) are left out. A repeated image is
allowed only where that drawn state did not change; a repeat where it did means the window did not draw, and the take is
void. So is any "draw" line that says false, or an AVI whose frame count differs from the log's."""
import re, subprocess, sys
avi, log = sys.argv[1], sys.argv[2]
md5 = [l.split(",")[-1].strip() for l in subprocess.run(["ffmpeg", "-v", "error", "-i", avi, "-map", "0:v", "-c", "copy", "-f", "framemd5", "-"],
       capture_output=True, text=True, check=True).stdout.splitlines() if l and not l.startswith("#")]

def drawn(rest):
    head, *scs = rest.split(" | ")
    view = " view true" in head
    key = [re.sub(r" (t|d|out) \S+", "", head)]  # the stand-in's line in the teaching takes also carries t and d below
    for s in scs:
        f = s.split()
        name, st = (f[0], f[1]) if f[0] != "scorpion" else ("S", f[1])
        g = dict(zip(f[2::2], f[3::2]))
        k = [name, st, g.get("x"), g.get("face")]
        if view:
            k.append(round(float(g["d"])) if "d" in g else None)
            if st in ("EMERGING", "BURROWING"):
                k.append(g.get("t"))
            if st == "DEFEATED":  # the label stops at SQUASH_TICKS: mini(t + 1, 24) (scorpion_debug.gd:55)
                k.append(min(int(g["t"]) + 1, 24))
            if st == "CHASING":
                k += [g.get("out"), g.get("probe")]
        key.append(tuple(k))
    return tuple(key)

state = {}
for l in open(log, errors="replace"):
    m = re.match(r"^frame (\d+) (.*)$", l.rstrip("\n"))
    if m: state[int(m.group(1))] = drawn(m.group(2))
draws = [l.strip() for l in open(log, errors="replace") if l.startswith("draw ")]
reps = [i for i in range(1, len(md5)) if md5[i] == md5[i - 1]]
bad = [i for i in reps if i in state and i - 1 in state and state[i] != state[i - 1]]
print(f"{avi.split('/')[-1]}: {len(md5)} frames, log frames {min(state)}-{max(state)}, {len(reps)} repeated images, "
      f"{len(bad)} where the drawn state changed {bad[:20]}; draw lines {draws}")
for i in bad[:3]:
    print("  ", i - 1, state[i - 1]); print("  ", i, state[i])
ok = not bad and len(draws) == 1 and draws[0].endswith("true") and len(md5) == max(state) + 1
sys.exit(0 if ok else 1)
