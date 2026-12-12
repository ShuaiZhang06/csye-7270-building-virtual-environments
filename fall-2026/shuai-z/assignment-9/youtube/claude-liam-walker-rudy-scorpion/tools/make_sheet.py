#!/usr/bin/env python3
"""Author beat_sheet.json for the walker-rudy Assignment 9 film: the sand scorpion's state machine, and teaching it.

Every code excerpt is cut by line range from the files at 98906be9, so the text on screen is the text in the file.
Gameplay frame numbers are frames of capture/<take>.mp4; every state, distance and tick said over them is read from
capture/<take>-run.log and asserted below, so a narration line cannot drift from its footage. Timing fields
(durationSeconds, cue times) are filled later by build_reel.py from the measured narration.

    python3 tools/make_sheet.py        # from the reel folder
"""
import json
from common import REEL, A9, REV, FULL_REV, GAME_REV, frames, events, camera_left

TITLE = "The Sand Scorpion's State Machine."
SLUG = "claude-liam-walker-rudy-scorpion"
TOPIC = "WALKER-RUDY · GAME AI IN GODOT 4.7"
PROJECT = f"Walker Rudy · assignment-9 @ {REV}"
CHIP = "SCRIPTED INPUT · a film-only driver on a copy presses the game's own keys"
WHO = "CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST"
CHIPS = (CHIP, WHO)
TEACH_CHIP = "SCRIPTED INPUT · a film-only driver on a copy of teach/starter presses F3, Enter and D"

PLAY = frames("play-01")
EV = events("play-01")
LEFT = camera_left("play-01")


def lines(path, a, b):
    return "\n".join((A9 / path).read_text().splitlines()[a - 1:b])


def code(bid, act, path, a, b, title, narration, cues, notes, output, components, font=25, source_note=""):
    return {
        "beat_id": bid, "act": act, "narration_text": narration, "components": components,
        "shot": {"type": "REMOTION", "lane": "code", "remotion": {"pattern": "GodotDevWorkbench", "props": {
            "mode": "code", "title": title, "project": PROJECT, "path": "res://" + path.split("/", 2)[-1] if path.startswith("teach/") else "res://" + path.split("/", 1)[1],
            "source": f"Source: assignment-9/{path}, lines {a}–{b} (verbatim, at {REV}). Godot editor reconstruction.{source_note}",
            "code": lines(path, a, b), "startLine": a, "codeFontSize": font,
            "inspectorLabel": "Source notes — not Inspector values",
            "notes": [{"label": k, "value": v} for k, v in notes],
            "output": output}},
            "cue_phrases": [{"phrase": p, "line": ln, "label": lb} for p, ln, lb in cues]},
        "excerpt": {"path": path, "start_line": a, "end_line": b},
    }


def still(bid, act, image, observation, narration, components=(), title_box=True):
    qc = {"full_bleed": False}
    if title_box:
        qc.update({"contrast_regions": [{"label": "card title", "box": [0.052, 0.05, 0.62, 0.098]}],
                   "contrast_reason": "Recorded output, code or engine frames fill much of this card; the whole-frame ink average measures them, not text. The title is measured locally."})
    return {"beat_id": bid, "act": act, "narration_text": narration, "components": list(components),
            "shot": {"type": "VIDEO", "lane": "evidence", "source": "own", "treatment": "none",
                     "evidence_media": f"stills/{image}", "still_plan": {"image": f"stills/{image}"},
                     "observation": observation},
            "qc": qc}


def gameplay(bid, act, segments, observation, narration, components, chips=CHIPS):
    return {"beat_id": bid, "act": act, "components": components, "narration_text": narration,
            "shot": {"type": "VIDEO", "lane": "gameplay", "source": "own", "treatment": "none", "evidence_media": f"media/{bid}.mp4",
                     "capture_plan": {"segments": segments, "chips": list(chips)}, "observation": observation},
            "qc": {"full_bleed": True, "full_bleed_reason": "Engine capture renders edge to edge at 3840x2160; the film's chips sit inside the title-safe inset. Only the edge-bleed check is waived."}}


def seg(take, a, b, speed=1.0, label="", crop=None):
    d = {"capture": take, "from": a, "to": b, "speed": speed, "label": label}
    if crop:
        d["crop"] = list(crop)
    return d


def around(a, b, *who, rudy=True):
    """A 2x enlargement (1920 x 1080 of the 4K frame) centred on Rudy and the named scorpions over frames a..b-1, from the
    camera model in common.py; the ground line sits at about y 1680 of the 4K frame, so y 860 keeps the debug text, the
    jump and the ground in view."""
    xs = []
    for f in range(a, b):
        r = PLAY[f]
        if rudy:
            xs.append((r["x"] - LEFT[f]) * 2)
        xs += [(r["sc"][s]["x"] - LEFT[f]) * 2 for s in who]
    cx = (min(xs) + max(xs)) / 2
    assert max(xs) - min(xs) < 1700, (a, b, who, min(xs), max(xs))
    return (round(min(max(cx - 960, 0), 1920)), 860, 1920, 1080)


def at(f, s=None):
    return PLAY[f] if s is None else PLAY[f]["sc"][s]


def event(field, before, after):
    hits = [f for f, k, a, b, _ in EV if k == field and a == before and b == after]
    assert hits, (field, before, after)
    return hits


# ── what the footage shows, asserted from the log ─────────────────────────────
WAKE_A = event("ScorpionA", "BURIED", "EMERGING")[0]
assert WAKE_A == 693 and round(at(693, "A")["d"]) == 249 and event("ScorpionA", "EMERGING", "CHASING")[0] == 705
assert at(760, "A")["x"] == 1000.0 and at(760, "A")["state"] == "CHASING" and at(760)["x"] == 496.0 and at(760, "A")["give_up"] == 76
assert event("paused", "false", "true") == [762] and event("paused", "true", "false") == [808]
assert at(785, "A")["out"] == 33 and at(762, "A")["out"] == 33          # out 0.55 / 1.27 s through the pause
assert event("ScorpionA", "CHASING", "BURROWING")[0] == 829 and event("ScorpionA", "BURROWING", "BURIED")[0] == 841
assert event("ScorpionA", "CHASING", "DEFEATED") == [941] and 1018 in event("gear", "0", "1")
assert event("ScorpionB", "CHASING", "DEFEATED") == [1083] and round(at(1083, "B")["d"]) == 81 and at(1083, "B")["state"] == "DEFEATED"
assert event("ScorpionC", "BURIED", "EMERGING")[0] == 1139 and event("ScorpionD", "BURIED", "EMERGING")[0] == 1174
assert at(1215, "D")["x"] == 4063.0 and not at(1215, "D")["probe_hit"] and at(1215, "D")["state"] == "CHASING"
assert event("ScorpionC", "CHASING", "BURROWING")[0] == 1221 and at(1221, "C")["x"] == 3500.0 and at(1221, "C")["give_up"] == 70
assert event("hearts", "3", "2") == [1289] and event("mode", "FALLEN", "RESPAWNING") == [1307]
assert all(at(1307, s)["state"] == "BURIED" for s in "ABCD") and [at(1307, s)["x"] for s in "ABCD"] == [1300.0, 2900.0, 3200.0, 3850.0]
assert event("ScorpionD", "CHASING", "DEFEATED") == [1501]
assert event("ScorpionB", "CHASING", "BURROWING") == [1569] and round(at(1569, "B")["d"]) == 639 and at(1569, "B")["give_up"] == 90
assert at(1600, "C")["state"] == "CHASING" and round(at(1600, "C")["d"]) == 339 and at(1600, "C")["out"] == 0
assert event("hearts", "2", "1") == [1647] and at(1647, "B")["state"] == "BURIED" and round(at(1647, "B")["d"]) == 358
assert event("ScorpionC", "CHASING", "BURROWING")[1] == 1755 and at(1755, "C")["give_up"] == 70
assert event("main", "PLAYING", "COMPLETE")[-1] == 1761 and event("main", "COMPLETE", "PLAYING")[-1] == 1924

B = []

# ── walker bookends ─────────────────────────────────────────────────────────
B.append({"beat_id": "B00", "act": "cold open — the Walker ask", "components": [],
  "role_note": "walker modifier B00. Reconstructed prompt, said out loud; not a transcript.",
  "narration_text": "Jambo, this is Liam, in for Bear. That prompt is an illustrative reconstruction, not something anyone typed. "
                    "What is real is underneath it: walker-rudy, shuai-z's 2D game, now with an enemy that decides for itself. "
                    "A sand scorpion in a new desert stretch, run by a finite state machine, and a small kit that teaches you to write one.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Jambo, Liam", "topic": TOPIC, "segment": TITLE,
    "command": "Please use Walker to convert my game design document about Walker Rudy — a chibi boy with a sword who crosses a desert "
               "after the Harvest Fields — into a playable Godot stretch with a sand scorpion that decides for itself: a finite state machine "
               "that lies buried, bursts out when Rudy comes within 250 px, chases him, stops at gaps and at the edge of its territory, and "
               "gives up when he gets away; with a debug view, tests that name the exact physics tick, and a teaching kit — a starter, a "
               "solution and three checks — so a classmate can write the rules themselves.",
    "runningText": "reconstructed prompt — illustrative, not a transcript…",
    "output": [f"Repo walker-rudy · assignment-9 at {REV} · Godot 4.7.2 · GL Compatibility · one 2D game.",
               "Built: the scorpion's state machine, a desert stretch after Level 1, an F3 debug view; teach/: a starter, a solution, three checks.",
               "Code and tests: Claude Code · objectives, exercise plan, tutorial prose, every human check and approval: shuai-z · film: Claude, at shuai-z's request."],
    "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})

B.append({"beat_id": "B01", "act": "BLUF — what was actually built", "components": [], "lead_silence_s": 0.8,
  "role_note": "EXECUTIVE-SUMMARY LAW. The correction is the misconception: the scorpion decides by its state, not by distance alone.",
  "qc": {"sparse_by_design": True, "sparse_reason": "BrutalistHesitantWriter types the overview token by token; mid-beat frames are mostly cream by design."},
  "narration_text": "A sand scorpion that decides by its state, not by distance alone. About three hundred and fifty pixels from Rudy, a buried "
                    "scorpion stays buried, and a chasing one keeps chasing. Same distance, two answers. Five states, one function that "
                    "decides every transition, sixty times a second. And a starter kit, so you can write the first rule yourself.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
    "text": "A sand scorpion\nthat decides\nby distance.",
    "triggerWords": "distance", "replacementWords": "its state",
    "seed": "walker-rudy-scorpion-bluf-2026-12-11", "face": "serif", "fontSize": 120, "lineSpacing": 1.4,
    "align": "center", "charMs": 24, "jitter": 6, "mistakeRate": 3, "hesitateWithin": 1, "hesitateBetween": 4, "banner": ""}}}})

# ── EXPLAIN ─────────────────────────────────────────────────────────────────
B.append(still("E01", "explain — what a finite state machine is", "fsm-figure.png",
  "A diagram drawn by the film's script from CHANGE-BRIEF.md section 4.1 (the states and their rules) and scorpion.gd lines 143–150 "
  "(sense, decide, act once per physics tick). Labelled DIAGRAM.",
  "First, the idea. A finite state machine is a fixed set of named states, exactly one of them current, and for each state, the rules "
  "for leaving it. The scorpion has five: buried, emerging, chasing, burrowing, and defeated. Once every physics tick, it senses: how "
  "far Rudy is, whether he is in play, whether he is touching it. It decides whether a rule fires. Then it acts: it chases, with a "
  "ray for the ground ahead, it hurts, or it hides. Every moment has a name, so a test can read it, and a debug view can draw it.", ["fsm"]))

B.append(still("E02", "explain — why games use it, with sources", "in-games.png",
  "A card of two cited sources: Orkin, GDC 2006 (pp. 1–3, 10) and Isla, GDC 2005 (sections Behavior and The Brute Force Approach to "
  "Common Sense), each paraphrased with its page or section; no claim beyond them.",
  "Games have done this for a long time. Jeff Orkin, in his 2006 G D C paper on the AI of Fear, writes that nearly every game with "
  "any AI uses some form of finite state machine. His had only three states: go to, animate, and use a smart object. What his team "
  "moved out of the machine was the logic of when to switch, into a planner. Late in an earlier game, adding one behaviour had meant "
  "revisiting the state machine inside every goal. Damian Isla, at G D C 2005, describes the AI of Halo 2 as a hierarchical state machine, "
  "or behaviour tree, of the order of fifty behaviours. What the AI knows, he writes, needs a container, ideally one that addresses scalability, "
  "modularity and transparency. The lesson for one small "
  "enemy: naming states is cheap. The rules between them are the work.", ["fsm"]))

B.append(still("E03", "explain — the learner and the objectives", "learner.png",
  "shuai-z's learner (CHANGE-BRIEF.md section 2) and objectives O1–O3 (section 3): Claude's English translation beside shuai-z's "
  "Chinese original, which is the authority; each objective with its exercise and check file.",
  "Who this is for, in shuai-z's words, translated from their Chinese: classmates who have finished the first seven assignments of this "
  "course, and are writing game AI for a non-player character for the first time. They can run a Godot project, read GDScript, and "
  "read a test's PASS and FAIL lines. Three objectives. One: make the scorpion go from buried, to emerging, to chasing, from the "
  "distance, Rudy's mode, and the physics tick. Two: chase and give up, with a two hundred and fifty pixel wake radius, a four hundred "
  "and fifty pixel lose radius, and a timer for continuous time out of range. Three: a ground probe, so a chasing scorpion stops before "
  "a gap.", ["teach"]))

# ── SHOW ────────────────────────────────────────────────────────────────────
B.append(gameplay("S01", "show — the way in: Level 1's end card, go_on, F3",
  [seg("play-01", 47, 380), seg("play-01", 510, 660)],
  "The real Main in Godot 4.7.2 Compatibility, Movie Maker at 3840x2160 and 30 fps, scripted input (play-01): Level 1 from the title "
  "(frames 47–379, unchanged by this assignment); after a cut, Level 1's end card with its new line \"Press → to go on to the dunes\", "
  "→ on frame 563, the desert stretch from frame 565 with four buried scorpions, F3 on frame 605: the debug view.",
  "Here is the game, captured from the engine, with scripted input. Level one, unchanged by this assignment. On its end card, one new "
  "line: press right to go on to the dunes. Right arrow, and the desert stretch starts, with four buried scorpions. F3 turns on the "
  "debug view: the state, the distance to Rudy, the wake and lose circles, and the territory.", ["go-on", "debug-view"]))

# The workbench does not scroll and its smallest code size is 23: each excerpt is a range whose rows (wrapped lines counted) fit
# the panel at its size, so every cued line is on screen (_qc/preflight). _decide() is too long for one panel: C01 and C01B.
B.append(code("C01", "show — every transition, in one function", "game/content/scorpion/scorpion.gd", 203, 214, "Every Transition, in One Function",
  "This is the whole decision. Every transition is decided in this one function, and it moves nothing; only a reset after a "
  "death starts it over. Buried: if Rudy is in play and "
  "within two hundred and fifty pixels, enter emerging. Emerging: after twenty-four ticks, four tenths of a second, enter chasing. "
  "Chasing: count the ticks Rudy has spent beyond four hundred and fifty pixels in a row, back to zero the moment he comes within it. A "
  "stomp or a sword cut means defeated.",
  [("Buried: if Rudy", 206, "BURIED → EMERGING: in play, ≤ 250 px"), ("Emerging: after", 209, "EMERGING → CHASING: 24 ticks"),
   ("count the ticks", 212, "out_ticks: +1 beyond 450 px, else 0"), ("A stomp or a sword", 213, "stomp or cut → DEFEATED")],
  [("Clock", "_physics_process: 60 ticks a second"), ("Each tick", "_sense() → _decide() → _act()"), ("Rules", "CHANGE-BRIEF R2–R9")],
  ["game/content/scorpion/scorpion.gd · _decide(), lines 203–214"], ["fsm"], font=25))

B.append(code("C01B", "show — the same function, continued", "game/content/scorpion/scorpion.gd", 211, 221, "The Same Function, Continued",
  "The same function, further down. Otherwise, once the count reaches this chase's give-up time, burrow. Burrowing: after "
  "twenty-four ticks, buried again. Defeated stays defeated until the level resets.",
  [("once the count reaches", 215, "out_ticks ≥ give_up_ticks → BURROWING"), ("Burrowing: after", 218, "BURROWING → BURIED: 24 ticks"),
   ("Defeated stays", 221, "DEFEATED: until reset()")],
  [("Give-up time", "drawn when CHASING starts, in _enter()"), ("Rules", "CHANGE-BRIEF R7–R9")],
  ["game/content/scorpion/scorpion.gd · _decide(), lines 211–221"], ["fsm"], font=25))

B.append(gameplay("S02", "show — S1: the wake tick, the tell, the chase",
  [seg("play-01", 660, 714), seg("play-01", 686, 712, 0.25, "REPLAY ¼× · ENLARGED 2× · A wakes at 249 px", around(686, 712, "A")),
   seg("play-01", 690, 709, 0.125, "REPLAY ⅛× · ENLARGED 2× · EMERGING counts to 24 (30 fps draws every other tick), then CHASING", around(690, 709, "A"))],
  "play-01 frames 660–713: D held, scorpion A (x 1300) wakes on frame 693 with Rudy 248.7 px away (label \"Rudy 249 px\"), EMERGING "
  "from 1/24 (30 fps draws every other tick: the last drawn is 23/24, frame 704), CHASING on frame 705; then frames 686–711 replayed at ¼× and 690–708 at ⅛×, enlarged 2× around A and Rudy.",
  "Scorpion A. Rudy walks in. On the first tick it senses him within two hundred and fifty pixels, two forty-nine here, it wakes: "
  "emerging, twenty-four ticks of it, the tell. Then it chases.", ["fsm", "wake", "debug-view"]))

B.append(code("C02", "show — how it chases, and where it stops", "game/content/scorpion/scorpion.gd", 272, 282, "Toward Rudy, Inside Its Territory",
  "How it chases. It faces Rudy, and steps toward him along x at two hundred and sixty pixels a second, never past him. Rudy runs at "
  "five hundred and sixty, so he can get away. Then the step is clamped to its territory: three hundred pixels either side of where it "
  "started. The limit was shuai-z's idea, after a playtest in which three scorpions stacked into one at the gap's edge; stopping "
  "at the edge, and the three hundred pixels, were Claude's proposal, which they accepted. And the step is taken "
  "only if there is ground under its front after the step. Where it cannot go, it waits: still chasing, still facing him.",
  [("It faces Rudy", 274, "_face_rudy()"), ("steps toward him", 276, "SPEED 260 px/s × delta, never past him"),
   ("clamped to its territory", 277, "start x ± TERRITORY 300 px (R15)"), ("ground under its front", 281, "_ground_ahead(front after the step)"),
   ("it waits", 279, "no step: wait, facing him")],
  [("Rudy runs", "560 px/s"), ("Territory", "R15, CHANGE-BRIEF Revision 3"), ("Why", "shuai-z's 4a playtest: B, C, D stacked")],
  ["game/content/scorpion/scorpion.gd · _chase()"], ["chase", "territory"], font=25))

B.append(gameplay("S03", "show — S1: the territory edge, the pause, the give-up",
  [seg("play-01", 714, 760), seg("play-01", 740, 770, 0.5, "REPLAY ½× · ENLARGED 2× · A at its territory edge, x 1000: the out count runs", around(740, 770, "A")),
   seg("play-01", 770, 852), seg("play-01", 750, 812, 1.0, "REPLAY 1× · ENLARGED 2× · paused: out 0.55 / 1.27 s holds", around(750, 812, "A")),
   seg("play-01", 815, 845, 0.25, "REPLAY ¼× · ENLARGED 2× · out 1.25 / 1.27 s, the last drawn; then BURROWING, then BURIED", around(815, 845, "A"))],
  "play-01 frames 714–851: A held, Rudy runs back to x 496; A stops at its territory edge, x 1000, still CHASING and facing him, 504 px "
  "away; Esc pauses on frame 762 with out 0.55 / 1.27 s, unchanged until Esc on frame 808; BURROWING on frame 829 when out reaches 76 "
  "ticks (1.27 s; the last value drawn is 1.25 s on frame 828, and BURROWING is first drawn as 2/24), BURIED on 841 at x 1000; replays, enlarged 2× around A: frames 740–769 at ½×, 750–811 at 1×, 815–844 at ¼×.",
  "Rudy runs back, past A's territory. A stops at its edge, still chasing, facing him, five hundred and four pixels away, so the "
  "out count runs. Escape pauses the game: the count holds at point five five. Resume, and at one point two seven seconds, it burrows.", ["territory", "give-up", "pause"]))

B.append(code("C03", "show — the two ways to win", "game/content/rudy/rudy.gd", 247, 257, "One New Branch in Rudy's Swing",
  "The two ways to win. The sword: Rudy's swing asks the physics space what its live box touches. It already defeated goblins; one new "
  "branch, these two lines, lets it cut a scorpion too, with a taller cut box added to the scorpion. That is the only code change to "
  "Rudy's script. The stomp is on the scorpion's side: its sensor reports a stomp when Rudy is falling, and his feet were no more "
  "than four pixels below its top. Either one counts only while it is chasing. Buried, "
  "emerging or burrowing, it is harmless and untouchable.",
  [("asks the physics space", 253, "intersect_shape(): what the live box touches"), ("one new branch", 256, "elif Scorpion: defeat(&\"slash\")"),
   ("only code change to", 257, "the only code change to rudy.gd (step 5)")],
  [("Stomp", "scorpion.gd:190–191: falling, ≤ 4 px below its top"), ("Cut box", "CutShape, scorpion.tscn"), ("Counts", "CHASING only (:213)")],
  ["game/content/rudy/rudy.gd · _swing()"], ["stomp-cut"], font=23))

B.append(gameplay("S04", "show — S4: a stomp without the sword, then a cut",
  [seg("play-01", 862, 1100), seg("play-01", 931, 948, 0.25, "REPLAY ¼× · ENLARGED 2× · no sword: the stomp, DEFEATED", around(931, 948, "A")),
   seg("play-01", 1074, 1090, 0.25, "REPLAY ¼× · ENLARGED 2× · with the sword: one cut, DEFEATED", around(1074, 1090, "B"))],
  "play-01 frames 862–1099: A wakes again (frame 890), Rudy jumps it while it emerges, it chases, he stomps it on frame 941 (DEFEATED); "
  "the sword picked up on frame 1018; B wakes (1056), chases (1068), J on frame 1081, cut on frame 1083 at 80.7 px; then frames 931–947 "
  "and 1074–1089 replayed at ¼×, enlarged 2×.",
  "No sword yet. A wakes again. Rudy jumps it while it emerges, and lands beyond it. It chases; he jumps, and comes down on it: "
  "defeated. He picks up the sword. Scorpion B wakes, chases, and one cut, at eighty-one pixels, defeats it.", ["stomp-cut", "wake"]))

B.append(code("C04", "show — the ground probe", "game/content/scorpion/scorpion.gd", 285, 295, "A Ray for the Ground Ahead",
  "An Area 2D has no gravity, so nothing stops it from walking on air. So, the ground probe: a short ray, from ten pixels above the "
  "ground line to ten below, at the scorpion's front after the step. It hits only the world. A hit means ground: take the step. No hit "
  "means a gap: stay. The ray starts above the ground, because a ray that starts inside a body does not hit it.",
  [("a short ray", 289, "from: ground line − 10 px"), ("ten below", 290, "to: ground line + 10 px"),
   ("It hits only the world", 293, "intersect_ray(): WORLD_LAYER only"), ("starts above the ground", 286, "a ray starting inside a body misses it")],
  [("Front", "origin + step + 36 px"), ("Rule", "R5: front within 10 px of the edge"), ("Debug view", "green on ground, red on a gap")],
  ["game/content/scorpion/scorpion.gd · _ground_ahead()"], ["ledge"], font=24))

B.append(gameplay("S05", "show — S2: the gap's edge",
  [seg("play-01", 1100, 1240), seg("play-01", 1196, 1226, 0.25, "REPLAY ¼× · ENLARGED 2× · D at the gap: the ray red, its front 1 px short", around(1196, 1226, "D")),
   seg("play-01", 1212, 1236, 0.25, "REPLAY ¼× · ENLARGED 2× · C at its territory edge: 70 ticks out, BURROWING", around(1212, 1236, "C", rudy=False))],
  "play-01 frames 1100–1239: C wakes (1139) and D (1174); Rudy jumps each, then the gap (4100–4300); D stops at x 4063, front 4099, "
  "its ray red over the gap, CHASING and facing him; C stops at its territory edge, x 3500, and burrows on frame 1221 after 70 ticks out; "
  "then frames 1196–1225 (around D) and 1212–1235 (around C) replayed at ¼×, enlarged 2×.",
  "Scorpions C and D wake, one after the other. Rudy jumps each, then the gap. D runs to the edge and stops: the ray turns red, its "
  "front one pixel short of the drop. C stops at its own territory's edge, and after seventy ticks, gives up.", ["ledge", "territory", "give-up"]))

B.append(code("C05", "show — after a death", "game/content/scorpion/scorpion.gd", 160, 170, "After a Death, the Same Draws Again",
  "When Rudy dies, Main calls reset on every enemy in the level. Each scorpion goes back to where it started, in its start state, "
  "visible again, and its random number generator is reseeded from its own seed. So after a death, the same scorpion draws the same "
  "give-up times again.",
  [("goes back to where it started", 163, "position.x = start x"), ("reseeded", 164, "_rng.seed = rng_seed: the draws repeat"),
   ("start state", 170, "_enter(start_state): BURIED in the game")],
  [("Called by", "Main, for every child of the level's Enemies"), ("Rule", "R10")],
  ["game/content/scorpion/scorpion.gd · reset()"], ["reset"], font=24))

B.append(gameplay("S06", "show — a failure, and the recovery",
  [seg("play-01", 1240, 1350), seg("play-01", 1260, 1292, 0.25, "REPLAY ¼× · ENLARGED 2× · into the gap: FALLEN, hearts 3 → 2", around(1260, 1292)),
   seg("play-01", 1318, 1350, 0.5, "REPLAY ½× · back at the waystone; every scorpion at its start, BURIED")],
  "play-01 frames 1240–1349: A held, Rudy walks back into the gap (frame 1263), falls (DYING, hearts 3 → 2, frame 1289), the fade, "
  "and comes back at the lit waystone (x 2420, frame 1307); every scorpion back at its start, BURIED: A at 1300, B 2900, C 3200, D 3850; replays: frames 1260–1291 at ¼× (enlarged 2×), 1318–1349 at ½×.",
  "A failure, on purpose: Rudy walks back into the gap. He falls, loses a heart, and comes back at the waystone he lit. Every scorpion "
  "is back at its start, buried. The defeated ones too.", ["reset", "failure"]))

B.append(code("C06", "show — entering a state", "game/content/scorpion/scorpion.gd", 236, 247, "Entering a State Sets It Up, Once",
  "Entering a state sets it up, once; this is the end of the enter function. Chasing draws this chase's give-up time: one second, "
  "plus up to half a second from the scorpion's own generator, rounded up to whole ticks, and the out count starts at zero. Each "
  "scorpion's seed is its start x, so B draws ninety ticks, and C draws seventy. They do not burrow in step. Defeated by a stomp plays "
  "the stomp sound, and bounces Rudy.",
  [("draws this chase's give-up time", 239, "ceil((1.0 + rng 0–0.5 s) × 60) ticks"),
   ("out count starts at zero", 240, "out_ticks = 0"), ("stomp sound", 246, "one stomp sound, Rudy bounces")],
  [("Above, lines 226–235", "BURIED; EMERGING: face Rudy, body flat"), ("Draws (seed = start x)", "A 76, then 90 · B 90 · C 70 · D 71")],
  ["game/content/scorpion/scorpion.gd · _enter(), its end · R7"], ["give-up", "fsm"], font=24))

B.append(gameplay("S07", "show — S3: two seeds, and hysteresis",
  [seg("play-01", 1350, 1612), seg("play-01", 1488, 1505, 0.25, "REPLAY ¼× · ENLARGED 2× · D stomped", around(1488, 1505, "D")),
   seg("play-01", 1556, 1584, 0.25, "REPLAY ¼× · ENLARGED 2× · B 639 px: BURROWING · C 339 px: still CHASING", around(1556, 1584, "B", "C"))],
  "play-01 frames 1350–1611: B wakes (1387) and C (1407), Rudy jumps both; D wakes (1460) and is stomped (1501); Rudy stops at x 3838.7: "
  "B (at its territory edge, x 3200) 638.7 px away, C (x 3500) 338.7 px; B burrows on frame 1569 after its 90 ticks out, BURIED on 1581; "
  "C stays CHASING, out 0.00 / 1.17 s; then frames 1488–1504 and 1556–1583 replayed at ¼×, enlarged 2×.",
  "Second try. B and C wake, and Rudy jumps both. D wakes, and is stomped. Now he stands where B is six hundred and thirty-nine pixels "
  "away, and C three hundred and thirty-nine. B gives up after its ninety ticks. C, inside four fifty, keeps chasing at its territory's "
  "edge. That's hysteresis.", ["give-up", "hysteresis", "stomp-cut"]))

B.append(gameplay("S08", "show — a touch, the finish, and again",
  [seg("play-01", 1612, 1800), seg("play-01", 1636, 1656, 0.25, "REPLAY ¼× · ENLARGED 2× · a touch: HURT, hearts 2 → 1; B, BURIED, 358 px", around(1636, 1656, "B", "C")),
   seg("play-01", 1746, 1770, 0.25, "REPLAY ¼× · ENLARGED 2× · C at its edge: 70 ticks out again, BURROWING", around(1746, 1770, "C", rudy=False)),
   seg("play-01", 1840, 1970)],
  "play-01 frames 1612–1799: A held, Rudy walks into C, still CHASING; on frame 1647 HURT, hearts 2 → 1, while B, BURIED, is 358 px "
  "away; he runs right and jumps the gap; C, at its edge (x 3500) throughout, burrows on frame 1755 after 70 ticks out (the same draw as before the "
  "fall); the teleport circle on frame 1761; replays at ¼×, enlarged 2×, of frames 1636–1655 and 1746–1769. After a cut, frames 1840–1969: the stretch's end card (no → line), → on frame 1876 changes "
  "nothing, Enter on frame 1922 plays the stretch again with 3 hearts.",
  "Then he walks into C, still chasing: one touch costs a heart. B, buried, three hundred and fifty-eight pixels away, stays buried. He "
  "runs for the circle, over the gap. C, held at its edge, gives up after seventy ticks: the same draw as before the fall. Here the "
  "end card has no right-arrow line, and Enter plays the stretch again.", ["touch", "give-up", "hysteresis", "go-on"]))

B.append(still("S09", "show — what the machine checked, and what eyes checked", "evidence.png",
  "Recorded results read from TEST-REPORT.md and the logs: the fifteen rule tests and their assertion counts, the baseline counts, the "
  "cost table (three processes), and shuai-z's human checks in their words with Claude's translation.",
  "What the machine checked. Fifteen rule tests drive the real game with key presses, never set the state, and assert on the exact "
  "tick: fifty-seven assertions, all passing, and faults written on purpose make them fail. Every earlier test keeps its count. The "
  "cost: about point zero zero four three milliseconds per scorpion per frame, against a budget of point zero five, with eight "
  "scorpions chasing, in three fresh processes. What only eyes could check, shuai-z checked in a window: the debug view, and several "
  "runs of the game, with no problem reported.", ["tests"]))

# ── TRY ─────────────────────────────────────────────────────────────────────
B.append(code("T01", "try — the starter's TODOs", "teach/starter/scorpion/scorpion.gd", 120, 130, "Exercise 1, in the Starter",
  "Now you build it. This is the starter, a stand-alone Godot project in teach, slash, starter: greybox only. The same decide function, "
  "but its first three branches are placeholders. Exercise one is the first two: wake on the first tick Rudy is in play, within two "
  "hundred and fifty pixels, and after twenty-four ticks, chase. Burrowing is already written for you, as a model.",
  [("first three branches", 123, "TODO (E1): wake up, into EMERGING"), ("after twenty-four ticks", 125, "TODO (E1): emerge time, into CHASING"),
   ("already written for you", 129, "the model: BURROWING → BURIED")],
  [("Project", "teach/starter, Godot 4.7, MIT licence"), ("Rudy", "a greybox stand-in on the game's keys"), ("Tutorial", "teach/TUTORIAL.md, E1")],
  ["teach/starter/scorpion/scorpion.gd · _decide()"], ["teach"], font=24))

B.append(gameplay("T02", "try — the untouched starter, in a window",
  [seg("try-01", 0, 208), seg("try-01", 74, 110, 0.5, "REPLAY ½× · ENLARGED 2× · 237 px, then 213 px: still BURIED", (1500, 860, 1920, 1080))],
  "try-01: the unedited starter's scenes/e1_wake.tscn in a 3840x2160 window, Movie Maker at 30 fps, scripted input: F3 on frame 30, "
  "Enter on 61, D from frame 77 to 87 (released 236.7 px away); the stand-in stops 213.3 px from the scorpion, which stays BURIED to the "
  "last frame, 207; then frames 74–109 replayed at ½×, enlarged 2×.",
  "The starter, untouched, in a window. A stand-in for Rudy, on the game's keys. F3 on, Enter, and he walks in: two hundred and "
  "thirty-seven pixels, two thirteen. The scorpion stays buried.", ["teach"], chips=(TEACH_CHIP, WHO)))

B.append(still("T03", "try — the check fails, with its teaching message", "try-fail.png",
  "Recorded output of GODOT_PROJECT=teach/starter scripts/run-test.sh test_e1_emerge.tscn 60 in a scratch learner clone of 98906be9 "
  "(capture/try/01-starter-fail.txt), re-set as a terminal; exit 1. Its log matches the committed starter log.",
  "Run its check through the course's wrapper. E1 point 1 passes: it stays buried while the title shows. E1 point 2 fails, with the "
  "tick and the distance: Rudy within two fifty on tick ninety-six, two hundred and forty-six pixels, the scorpion still buried. Then "
  "the hint, from shuai-z's exercise plan: check whether the player's mode and the wake distance are judged in the same physics tick. "
  "Exit one.", ["teach"]))

B.append(still("T04", "try — the fix", "try-fix.png",
  "The diff of the E1 fix made in the scratch learner clone (capture/try/02-e1-fix.diff): the BURIED and EMERGING branches filled in, "
  "four lines, the same lines as teach/solution/scorpion/scorpion.gd.",
  "The fix is four lines. In buried: if Rudy is in play, and within the sense radius, enter emerging. In emerging: once the ticks in "
  "this state reach the emerge ticks, enter chasing. Greater than or equal, not greater than: the tick that enters a state counts as "
  "zero.", ["teach"]))

B.append(still("T05", "try — the check passes", "try-pass.png",
  "Recorded output of the same command after the fix (capture/try/03-starter-fixed-pass.txt), re-set as a terminal; exit 0.",
  "Run the same check again. All three pass: emerging on ticks ninety-six to one hundred and nineteen, twenty-four ticks, then chasing "
  "on tick one hundred and twenty. Exit zero.", ["teach"]))

B.append(gameplay("T06", "try — the fixed starter, in a window",
  [seg("try-02", 0, 208), seg("try-02", 80, 104, 0.25, "REPLAY ¼× · ENLARGED 2× · EMERGING 2/24 … 24/24 (every other tick drawn), then CHASING", (1500, 860, 1920, 1080))],
  "try-02: the same scene and input on a copy of the starter with the E1 fix: EMERGING on frame 87 (wake tick 172, the stand-in 246.0 px away by the event log; the frame, a tick later, draws 237 px and 2/24), "
  "CHASING on frame 99 (24/24 drawn on frame 98); the scorpion follows him; then frames 80–103 replayed at ¼×, enlarged 2×.",
  "And in the window, the same walk. On the tick he is within two hundred and fifty pixels, it wakes, emerges for twenty-four ticks, and chases.",
  ["teach"], chips=(TEACH_CHIP.replace("teach/starter", "teach/starter with the E1 fix"), WHO)))

B.append(still("T07", "try — your challenge", "challenge.png",
  "teach/TUTORIAL.md line 108 (shuai-z's prediction question, added after the tryout) and lines 176–180 and 185 (the territory "
  "challenge), quoted verbatim; the commands to run from the repository.",
  "Two things to try, from the repository. First, the tutorial's prediction question, which shuai-z added after the tryout: if the "
  "scorpion enters emerging on tick ninety-six, and you write greater than instead of greater than or equal, on which tick does it first "
  "enter chasing? Write your answer down before you run the check. Second, the challenge at the end of the tutorial: give each scorpion "
  "a territory, three hundred pixels either side of where it starts. Predict where two scorpions stop, then check it with F3.", ["teach"]))

# ── verdict, your turn, outro ───────────────────────────────────────────────
B.append({"beat_id": "BVD1", "act": "verdict — what the checks prove, and what they don't", "components": ["tests"], "lead_silence_s": 0.4,
  "narration_text": "Verdict. What the checks prove: on the game, fifteen rule tests name the exact tick of the timed transitions, with "
                    "Rudy moved by key presses and placed only as printed fixtures, and every earlier test keeps its count. On the teaching projects, all three checks pass on "
                    "the solution, and fail on the starter on an assertion, never a script error; twelve one-fault copies each fail the "
                    "assertion that covers their fault. What they don't prove: that a learner understands why, or that the ripple reads "
                    "as a warning in time and the chase is fair. Those need a person playing. shuai-z, in the step four-a playtest, said "
                    "yes to both. No learner has judged them yet.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "What the checks prove, and what they don't",
    "artifactLines": ["The game: 15 rule tests, 57 assertions, the timed transitions on their exact tick; Rudy moved by key events, placed only as printed fixtures; mutations make them fail; every earlier test at its count; cost about 0.0043 ms per scorpion per frame (budget 0.05).",
                      "teach/: E1–E3 pass 3/3 on the solution and fail on the starter on an assertion with a HINT, never a script error; 12 one-fault copies (m40–m51) each fail the assertion that covers their fault.",
                      "Not proved by any check: that a learner understands why; that the ripple and the emerge warn in time; that a chase is fair and escapable. shuai-z judged the last two yes in the 4a playtest; no learner has judged them.",
                      "Observed by shuai-z in a window: the debug view, several runs of the game, both teaching projects; no problem reported, not judged point by point."]}}}})
B.append({"beat_id": "BVD2", "act": "verdict — the tryout, and one next step", "components": ["teach"],
  "narration_text": "The tryout: one classmate, exercise one, from the starter, with the tutorial. Not stuck, and the check passed, three "
                    "of three. Their words, as shuai-z relayed them: no problems found, the code is clear, and following the tutorial it can "
                    "be done step by step. Because nothing went wrong, the off-by-one shuai-z predicted never had a chance to show, so they "
                    "added the prediction question. Nobody has answered it yet. shuai-z also walked the tutorial from a "
                    "fresh clone and found two breaks: a rerun replaced the failing log, and F3 showed no position. Both were fixed that "
                    "day. One next step, the one shuai-z planned in the brief: try "
                    "exercise two with a learner, and first ask what a buried and a chasing scorpion each do at three hundred and fifty pixels.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "The tryout, the walkthrough, and one next step",
    "artifactLines": ["Tryout, 2026-12-11: one classmate, E1 from the starter with the tutorial; not stuck; the check PASS 3/3.",
                      "Their words, as shuai-z relayed them (Claude's translation): “no problems found; the code is clear; following the tutorial, it can be done step by step.”",
                      "In response: shuai-z's prediction question in E1 (teach/TUTORIAL.md:108), since the predicted off-by-one had no chance to show. Not yet answered by anyone.",
                      "The same day, shuai-z's fresh-clone walkthrough found two breaks: a rerun replaced the failing log; F3 showed no x. Fixed by Claude Code, at shuai-z's word: a note to copy the log first; F3 now shows x, front and the ray (TEST-REPORT, Fresh-clone walkthrough).",
                      "Next: try E2 with a learner; first ask what a buried and a chasing scorpion each do with Rudy at 350 px (CHANGE-BRIEF, answer 4)."]}}}})
B.append({"beat_id": "BVD3", "act": "verdict — who made what, sources, revision", "components": [],
  "narration_text": "Who made what. shuai-z chose the technique and the desert stretch; wrote the learner, the objectives, the exercise plan, "
                    "the predicted challenges and the tutorial's prose; played every playable step in a window; found the stacking that led to the "
                    "territory; did the fresh-clone walkthrough and ran the tryout; and approved every commit. Claude Code drafted the "
                    "brief's other sections and every rule, wrote the scorpion, the tests, the teaching projects and their checks, the "
                    "debugging guide and the report, and made this film. The sources: Orkin, G D C 2006, and Isla, G D C 2005. The revision "
                    "shown is nine eight nine oh six b e.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "Who made what · sources · revision",
    "artifactLines": ["shuai-z: chose the technique and the desert stretch; wrote the learner, objectives, exercise plan, predicted challenges and the tutorial's prose; played each playable step in a window (2b, 4a, the territory, 4b, 5, 6); found the stacking (→ R15); fresh-clone walkthrough; tryout; approved every commit.",
                      "Claude Code (Opus 5.5): drafted the rest of CHANGE-BRIEF (R1–R15); wrote the scorpion, the debug view, the tests and mutations, the teaching projects and their checks, the tutorial's 7 labelled notes, DEBUGGING, REPORT; this film (scripted captures, narration: Liam, Kokoro am_onyx).",
                      "Sources: J. Orkin, “Three States and a Plan: The A.I. of F.E.A.R.”, GDC 2006; D. Isla, “Handling Complexity in the Halo 2 AI”, GDC 2005. No art was generated for this assignment.",
                      f"Shown: walker-rudy assignment-9 at {REV} (the game's code unchanged since {GAME_REV}, game/tests/ since cb462dd; teach/ at {REV}). Godot 4.7.2, GL Compatibility."]}}}})
B.append({"beat_id": "BHTF", "act": "your turn", "components": [],
  "narration_text": "Your turn. Here's the prompt; read it with me. Read the tutorial's exercise two and the starter's scorpion. Don't write "
                    "the code for me. First, ask me to predict: with Rudy stopped at three hundred and fifty pixels, what does a buried "
                    "scorpion do, and what does a chasing one do? Then let me write the chasing branch myself, run the E2 check through "
                    "the wrapper, and help me read the first FAIL and its hint. Make your prediction first. Liam, in for Bear.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Your turn.", "topic": TOPIC, "segment": TITLE,
    "command": "Read teach/TUTORIAL.md (E2) and teach/starter/scorpion/scorpion.gd. Don't write the code for me. First ask me to predict: "
               "with Rudy stopped 350 px away, what does a BURIED scorpion do, and what does a CHASING one do? Then let me write the "
               "CHASING branch of _decide() myself, run GODOT_PROJECT=teach/starter scripts/run-test.sh test_e2_give_up.tscn 60, and help "
               "me read the first FAIL and its HINT.",
    "runningText": "paste this into your own Claude session…", "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})
B.append({"beat_id": "BOUT", "act": "outro", "components": [], "kind": "outro_voice",
  "role_note": "OUTRO-LOCK: exact title, @NikBearBrown, slug-seeded mascot, no subline; spoken, never scored; 1.0 s tail.",
  "narration_text": f"{TITLE} At Nik Bear Brown.", "tail_s": 1.0,
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG}}}})

SEGMENT = {"B00": "open", "B01": "open", "E": "explain", "S": "show", "C": "show", "T": "try", "BV": "close", "BH": "close", "BO": "close"}
for b in B:
    b.setdefault("voice", "am_onyx")
    b.setdefault("engine", "kokoro")
    bid = b["beat_id"]
    b["segment"] = SEGMENT.get(bid) or SEGMENT.get(bid[:2]) or SEGMENT[bid[0]]

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "register": "Teardown",
    "audience": "Claude", "brand": "claude-liam", "persona": "Liam (in for Bear)", "voice": "am_onyx", "engine": "kokoro",
    "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "greeting": "Jambo, Liam",
    "folderLabel": "@NikBearBrown", "in_for_bear": True, "aspect_ratio": "16:9", "fps": 30,
    "skill": "godot-waikthrough (walker modifier)", "student": "shuai-z",
    "game": {"name": "walker-rudy (assignment-9: game/ and teach/)", "revision": FULL_REV, "short_revision": REV,
             "engine": "4.7.2.stable.official.ed1daf0bf", "folders": ["assignment-9/game", "assignment-9/teach"]}},
    "beats": B}
(REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
print(f"wrote beat_sheet.json: {len(B)} beats, {sum(len(b['narration_text'].split()) for b in B)} words")
for b in B:
    print(f"{b['beat_id']:5} {b['segment']:8} {len(b['narration_text'].split()):4}")
