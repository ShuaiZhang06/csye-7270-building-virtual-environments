#!/usr/bin/env python3
"""Write coverage.json, the godot-waikthrough evidence contract (schema_version 1).

build_id is the SHA-256 of `git ls-tree -r 98906be9 -- game teach` run in assignment-9/: every blob hash and path of the
game and the teaching projects at the revision shown, so it names the source exactly. Each capture records its MP4's
SHA-256, its input log (the driver's run log: every key it pressed, by frame) and how it was played (scripted input).
Each feature names the beat that shows it and the capture interval: visible before (start_s), the action (action_s),
after (end_s), in seconds of that capture (frame / 30). Every action frame is asserted against the run log.

    python3 tools/make_coverage.py        # from the reel folder, after the captures exist
"""
import hashlib, json, subprocess
from common import REEL, A9, FULL_REV, frames, events

out = subprocess.run(["git", "ls-tree", "-r", FULL_REV, "--", "game", "teach"], cwd=A9, capture_output=True, check=True).stdout
BUILD = hashlib.sha256(out).hexdigest()


def sha(p):
    h = hashlib.sha256()
    with open(REEL / p, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


PLAY = frames("play-01")
EV = events("play-01")


def ev(field, a, b):
    return [f for f, k, x, y, _ in EV if k == field and x == a and y == b]


def teach_tick(take, state):
    for line in (REEL / f"capture/{take}-run.log").read_text().splitlines():
        if line.startswith("tick ") and f"-> {state}" in line:
            return int(line.split("frame ")[1].split(":")[0])


T = lambda f: round(f / 30, 4)
CAP = {
    "play-01": {"path": "capture/play-01.mp4", "input_log": "capture/play-01-run.log", "project": "game/ (a copy, plus capture/film_driver.gd and capture/game-project.godot.diff)"},
    "try-01": {"path": "capture/try-01.mp4", "input_log": "capture/try-01-run.log", "project": "teach/starter (a copy, untouched, plus capture/teach_driver.gd and capture/teach-project.godot.diff)"},
    "try-02": {"path": "capture/try-02.mp4", "input_log": "capture/try-02-run.log", "project": "teach/starter with the E1 fix of capture/try/02-e1-fix.diff (a copy, plus the same driver)"},
}
captures = {k: {"path": v["path"], "sha256": sha(v["path"]), "build_id": BUILD, "method": "scripted-input", "input_log": v["input_log"],
                "project": v["project"], "engine": "Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility, Movie Maker (MJPEG AVI) at --fixed-fps 30",
                "window": "--screen 0 --resolution 3840x2160 on a 5K display at scale 2: a native 3840x2160 drawable",
                "checks": "capture/frozen.py (no frozen frame where the drawn state changed) and capture/compare.py (window log = headless dry run)"}
            for k, v in CAP.items()}


def feat(fid, what, rule, beat, take, a, act, b, observation, riff):
    assert a < act < b, fid
    if take == "play-01":
        assert a in PLAY and b in PLAY, fid
    return {"id": fid, "status": "implemented", "what": what, "rule": rule,
            "evidence": [{"capture": take, "beat_id": beat, "start_s": T(a), "action_s": T(act), "end_s": T(b),
                          "frames": [a, act, b], "observation": observation, "riff": riff}]}


# action frames, from the run log
F = {"go_on": 563, "f3": 605, "wakeA": ev("ScorpionA", "BURIED", "EMERGING")[0], "chaseA": ev("ScorpionA", "EMERGING", "CHASING")[0],
     "edgeA": 740, "pause": ev("paused", "false", "true")[0], "burrowA": ev("ScorpionA", "CHASING", "BURROWING")[0],
     "stompA": ev("ScorpionA", "CHASING", "DEFEATED")[0], "cutB": ev("ScorpionB", "CHASING", "DEFEATED")[0], "edgeD": 1213,
     "fall": ev("hearts", "3", "2")[0], "reset": ev("mode", "FALLEN", "RESPAWNING")[0], "burrowB": ev("ScorpionB", "CHASING", "BURROWING")[0],
     "hurt": ev("hearts", "2", "1")[0], "burrowC2": ev("ScorpionC", "CHASING", "BURROWING")[1], "replay": ev("main", "COMPLETE", "PLAYING")[-1]}
assert F["wakeA"] == 693 and F["chaseA"] == 705 and F["pause"] == 762 and F["burrowA"] == 829 and F["stompA"] == 941 and F["cutB"] == 1083
assert PLAY[740]["sc"]["A"]["x"] == 1000.0 and PLAY[739]["sc"]["A"]["x"] != 1000.0
assert PLAY[1213]["sc"]["D"]["probe_fresh"] and not PLAY[1213]["sc"]["D"]["probe_hit"] and PLAY[1213]["sc"]["D"]["x"] == 4063.0
assert PLAY[565]["level"] == "Dunes" and PLAY[562]["level"] == "Level1" and PLAY[604]["view"] is False and PLAY[606]["view"] is True
assert all(PLAY[f]["level"] == "Dunes" for f in range(651, 693))     # D (go_on's key too) held in play: the level never changes
w1, w2, c2 = teach_tick("try-01", "EMERGING"), teach_tick("try-02", "EMERGING"), teach_tick("try-02", "CHASING")
assert w1 is None and (w2, c2) == (87, 99)

features = [
    feat("go-on", "Level 1's end card: → (go_on) starts the desert stretch in play", "R13", "S01", "play-01", 510, F["go_on"], 600,
         "The card shows its new line \"Press → to go on to the dunes\"; → on frame 563; the dunes from frame 565, four buried scorpions, 3 hearts, no gear.",
         "One new line on the card, and the only way in; Enter still replays Level 1, as before."),
    feat("debug-view", "F3 (toggle_ai_debug) shows every scorpion's state, distance, circles and territory", "R12", "S01", "play-01", 590, F["f3"], 640,
         "F3 on frame 605: A's label \"BURIED · Rudy 1000 px\", the 250 px circle bright, the 450 px circle dim, the territory bar.",
         "The view draws what the tests assert, so a viewer can read the state on screen."),
    feat("go-on-only-on-card", "D, go_on's key, held in play changes no level", "R13", "S02", "play-01", 651, 670, 692,
         "D held from frame 651 to 693 to walk Rudy right: the stretch stays loaded on every frame.",
         "go_on shares D with move_right, and Main reads it only on Level 1's end card."),
    feat("wake", "BURIED → EMERGING on the first tick Rudy, in play, is within 250 px", "R2", "S02", "play-01", 660, F["wakeA"], 705,
         "A wakes on frame 693 with Rudy 248.7 px away (label 249 px).", "The tick he crosses 250 px is the tick it wakes."),
    feat("emerge", "EMERGING lasts 24 ticks, harmless, then CHASING", "R3", "S02", "play-01", 690, F["chaseA"], 712,
         "EMERGING over frames 693–704, counting to 24 (30 fps draws every other tick: 1/24 … 23/24); CHASING on 705 (24 ticks at 2 per frame).", "The tell: 0.4 s to see it coming."),
    feat("chase", "CHASING: faces Rudy and moves toward him along x at 260 px/s", "R4", "S03", "play-01", 714, 725, 740,
         "Rudy runs left; A turns and follows him toward x 1000.", "Slower than his 560 px/s, so he can escape."),
    feat("territory", "It never chases beyond start x ± 300; it waits at the edge, still CHASING, facing Rudy", "R15", "S03", "play-01", 714, F["edgeA"], 760,
         "A reaches x 1000 on frame 740 and stays there, CHASING, facing Rudy 504 px away.", "shuai-z's playtest asked for it: no more stacking."),
    feat("pause", "While the game is paused, nothing about it advances", "R11", "S03", "play-01", 755, F["pause"], 808,
         "Esc on frame 760; paused from 762 to 808 with A's count at out 0.55 / 1.27 s on every frame.", "The machine runs on physics ticks, which pause."),
    feat("give-up", "CHASING → BURROWING after Rudy has stayed beyond 450 px for its seeded give-up time; BURROWING 24 ticks, then BURIED where it is",
         "R7, R8", "S03", "play-01", 812, F["burrowA"], 845,
         "Out count reaches 76 ticks (1.27 s) on frame 829: BURROWING; BURIED on 841 at x 1000.", "It gives up where it is, and can wake again from there."),
    feat("stomp", "A stomp from above defeats a chasing scorpion and bounces Rudy (no sword needed)", "R4, R9", "S04", "play-01", 925, F["stompA"], 960,
         "Rudy, without the sword, comes down on A on frame 941: DEFEATED, squashed.", "The only answer before the sword."),
    feat("cut", "One live sword cut defeats a chasing scorpion", "R4", "S04", "play-01", 1070, F["cutB"], 1100,
         "J on frame 1081; B DEFEATED on 1083 at 80.7 px.", "One new branch in Rudy's swing."),
    feat("ledge", "It never leaves the ground: at a gap's edge it stops, its ray red, facing Rudy", "R5", "S05", "play-01", 1190, F["edgeD"], 1240,
         "D at x 4063 (front 4099) from frame 1212; its ray red over the gap from 1213; CHASING, facing Rudy across the gap.", "An Area2D has no gravity; the probe is its floor."),
    feat("failure-recovery", "A fall into the gap: a heart lost, back at the lit waystone", "R14", "S06", "play-01", 1255, F["fall"], 1340,
         "Rudy walks into the gap; FALLEN, hearts 3 → 2 on frame 1289; back at x 2420 on 1307, in play on 1327.", "A failure on purpose, and the game's own recovery."),
    feat("reset", "After a death every scorpion is back at its start, BURIED, its RNG reseeded", "R10", "S06", "play-01", 1290, F["reset"], 1340,
         "On frame 1307: A 1300, B 2900, C 3200, D 3850, all BURIED (A and B had been DEFEATED, D CHASING).", "Everything as it began; the draws repeat."),
    feat("hysteresis", "Between 250 and 450 px a chase goes on; beyond 450 px for its time it ends", "R6, R7", "S07", "play-01", 1556, F["burrowB"], 1600,
         "Rudy at x 3838.7: B 638.7 px away burrows on frame 1569 after 90 ticks; C 338.7 px away stays CHASING.", "Same rule, two answers: one is in the band."),
    feat("touch", "Touching a chasing scorpion costs Rudy a heart", "R4", "S08", "play-01", 1626, F["hurt"], 1660,
         "Rudy walks into C: HURT on frame 1647, hearts 2 → 1; B, BURIED, 358 px away, stays buried.", "A chasing scorpion is a hazard; a buried one at 358 px is not."),
    feat("same-draw", "Reseeded after the death, C draws 70 ticks again", "R7, R10", "S08", "play-01", 1740, F["burrowC2"], 1775,
         "C burrows on frame 1755 at its edge after 70 ticks out, as on frame 1221 before the fall.", "Deterministic enough to test."),
    feat("stretch-end", "The stretch's end card: → does nothing; Enter plays the stretch again", "R13, R14", "S08", "play-01", 1860, F["replay"], 1960,
         "End card without the → line; → on frame 1876 changes nothing; Enter on 1922: the stretch again, 3 hearts, every scorpion BURIED.", "go_on is Level 1's card only."),
    feat("teach-starter", "teach/starter, untouched: E1's scorpion stays BURIED with Rudy inside 250 px", "E1 (O1)", "T02", "try-01", 70, 87, 120,
         "The stand-in walks to 236.7 px (frame 87), then 213.3 px; BURIED to the last frame.", "What the learner starts from: the check will say why."),
    feat("teach-fixed", "teach/starter with the E1 fix: EMERGING at 246 px, CHASING 24 ticks later", "E1 (O1)", "T06", "try-02", 80, w2, 110,
         "EMERGING on frame 87 (wake tick 172, the stand-in 246.0 px away by the event log); CHASING on frame 99.", "The same walk, after four lines."),
]
not_shown = [
    {"id": "buried-untouchable", "rule": "R1", "reason": "In play Rudy wakes a buried scorpion (250 px) long before he can touch or stomp it, so a buried "
     "scorpion's harmlessness cannot be reached by normal input; test_scorpion_r01_buried checks it with a printed fixture on the title (3 PASS)."},
    {"id": "defeated-ignores-hits", "rule": "R9", "reason": "Not played in the take: a second stomp or cut on a squashed scorpion. test_scorpion_r09_defeated checks it (3 PASS)."},
    {"id": "view-changes-nothing", "rule": "R12", "reason": "Not visible by nature: test_scorpion_r12_debug compares 900 ticks with the view off and on (identical)."},
]
cov = {"schema_version": 1,
       "game": {"name": "walker-rudy, Assignment 9: the sand scorpion's state machine (game/) and its teaching projects (teach/)",
                "build_id": BUILD, "build_id_command": f"cd assignment-9 && git ls-tree -r {FULL_REV} -- game teach | shasum -a 256",
                "revision": FULL_REV, "engine": "Godot 4.7.2.stable.official.ed1daf0bf"},
       "scope": "This assignment's layer: the scorpion's rules R2–R15 as they show in play, the way into the stretch, the F3 view, and the "
                "teaching starter before and after the E1 fix. Level 1, Rudy's moves and every earlier assignment's feature are unchanged "
                "and outside it (Assignments 2–7 have their own films).",
       "captures": captures, "features": features, "not_shown_in_play": not_shown}
(REEL / "coverage.json").write_text(json.dumps(cov, indent=1, ensure_ascii=False) + "\n")
print(f"coverage.json: build {BUILD[:12]}…, {len(captures)} captures, {len(features)} features, {len(not_shown)} not shown in play")
