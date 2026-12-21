#!/usr/bin/env python3
"""Write coverage.json, the godot-waikthrough evidence contract (schema_version 1).

build_id is the SHA-256 of `git ls-tree -r ea2b9a47 -- game` run in assignment-10/: every blob hash and path of the game at
the revision shown, so it names the source exactly. Each capture records its MP4's SHA-256, its input log (the driver's
run log: every key it pressed, by frame) and how it was played (scripted input). Each feature names the beat that shows it
and the capture interval: visible before (start_s), the action (action_s), after (end_s), in seconds of that capture. The
MP4 holds every second frame of the 60-frame take at 30 fps, so take frame f is at f / 60 s. Every action frame is asserted
against the run log.

The walkthrough is partial by shuai-z's approval: the features in not_shown_in_play are in the game and its tests but in no
beat, as the plan shuai-z approved on 2026-12-20 listed them. The skill's verifier reads only `features`.

    python3 tools/make_coverage.py        # from the reel folder, after the captures exist

Written by Claude Code (Claude Opus 5.5), 2026-12-20, from the Assignment 9 film's script.
"""
import hashlib, json, subprocess
from common import REEL, A10, FULL_REV, GAME_REV, frames, events, keys, cards

out = subprocess.run(["git", "ls-tree", "-r", FULL_REV, "--", "game"], cwd=A10, capture_output=True, check=True).stdout
BUILD = hashlib.sha256(out).hexdigest()


def sha(p):
    h = hashlib.sha256()
    with open(REEL / p, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


L1, L2 = frames("launch-1"), frames("launch-2")
E1, E2 = events("launch-1"), events("launch-2")
K1, K2 = keys("launch-1"), keys("launch-2")
C1, C2 = cards("launch-1"), cards("launch-2")
LOG = {"launch-1": L1, "launch-2": L2}


def ev(E, field, a, b):
    return [f for f, k, x, y, _ in E if k == field and x == a and y == b]


def down(K, key, a=0, b=10 ** 9):
    return [f for f, k, d in K if k == key and d == "down" and a <= f < b]


T = lambda f: round(f / 60, 4)
COMMON = {"build_id": BUILD, "method": "scripted-input",
          "project": "game/ at ea2b9a47 (a copy in the scratchpad, plus capture/film_driver.gd; its only other change is capture/game-project.godot.diff)",
          "engine": "Godot 4.7.2.stable.official.ed1daf0bf, GL Compatibility, Movie Maker (Ogg Theora) at --fixed-fps 60; the MP4 is every "
                    "second frame at 30 fps (H.264, CRF 14), so the game plays at its own speed; the capture's audio is dropped",
          "window": "--screen 0 --resolution 3840x2160 on a 5K display at scale 2: a native 3840x2160 drawable",
          "checks": "capture/frozen.py (no repeated image where the drawn state changed) and capture/compare.py (window log = headless dry run)"}
CAP = {"launch-1": "a fresh HOME with no save: the title, New journey, Levels 1-6 in order, the last card, back to the title",
       "launch-2": "a new process with the same HOME: the title with Continue, the pause menu, a fall, Level 1's card with the saved best"}
captures = {k: dict(COMMON, path=f"capture/{k}.mp4", sha256=sha(f"capture/{k}.mp4"), input_log=f"capture/{k}-run.log", what=v)
            for k, v in CAP.items()}


def feat(fid, what, rule, beat, take, a, act, b, observation, riff):
    assert a < act < b, fid
    assert a in LOG[take] and b - 1 in LOG[take], fid
    return {"id": fid, "status": "implemented", "what": what, "rule": rule,
            "evidence": [{"capture": take, "beat_id": beat, "start_s": T(a), "action_s": T(act), "end_s": T(b),
                          "frames": [a, act, b], "observation": observation, "riff": riff}]}


# ── action frames, from the run logs ──────────────────────────────────────────
F = {"enter_title": down(K1, "Enter", 0, 164)[0], "play": ev(E1, "main", "TITLE", "PLAYING")[0],
     "sword1": ev(E1, "gear", "0", "1")[0], "circle1": ev(E1, "mode", "PLAY", "CELEBRATING")[0],
     "card1": ev(E1, "card", "false", "true")[0], "lv2": ev(E1, "level", "level_1", "level_2")[0],
     "cut2": down(K1, "J", 1193, 2419)[0], "lv3": ev(E1, "level", "level_2", "giant_wood")[0],
     "f3": down(K1, "F3", 3300, 4000)[0], "wakeA": ev(E1, "ScorpionA", "BURIED", "EMERGING")[0],
     "chaseA": ev(E1, "ScorpionA", "EMERGING", "CHASING")[0], "burrowA": ev(E1, "ScorpionA", "CHASING", "BURROWING")[0],
     "buriedA": ev(E1, "ScorpionA", "BURROWING", "BURIED")[0], "touch": ev(E1, "mode", "PLAY", "HURT")[0],
     "stompA": ev(E1, "ScorpionA", "CHASING", "DEFEATED")[0], "wakeB": ev(E1, "ScorpionB", "BURIED", "EMERGING")[0],
     "circle3": ev(E1, "mode", "PLAY", "CELEBRATING")[2], "lv4": ev(E1, "level", "giant_wood", "level_4")[0],
     "circle4": ev(E1, "mode", "PLAY", "CELEBRATING")[3], "lv5": ev(E1, "level", "level_4", "level_5")[0],
     "circle5": ev(E1, "mode", "PLAY", "CELEBRATING")[4], "lv6": ev(E1, "level", "level_5", "level_6")[0],
     "card6": ev(E1, "card", "false", "true")[5], "title_again": ev(E1, "main", "COMPLETE", "TITLE")[0],
     "continue": ev(E2, "focus", "New journey", "Continue")[0], "pause": ev(E2, "paused", "false", "true")[0],
     "resume": ev(E2, "paused", "true", "false")[0], "fall": ev(E2, "hearts", "3", "2")[0],
     "back": ev(E2, "main", "DYING", "PLAYING")[0], "card_l2": ev(E2, "card", "false", "true")[0]}
VOSS = [(f, b) for f, k, a, b, _ in E1 if k == "voss"]
F["land1"] = next(f for f, b in VOSS if b.startswith("LAND hp 24"))
F["cut_voss"] = next(f for f, b in VOSS if b.startswith("LAND hp 22"))
F["phase2"] = next(f for f, b in VOSS if b.startswith("HOVER hp 16 phase 2"))
F["phase3"] = next(f for f, b in VOSS if b.startswith("HOVER hp 8 phase 3"))
F["voss_down"] = next(f for f, b in VOSS if b.startswith("DEFEATED hp 0"))
F["edgeA"] = next(f for f in range(F["chaseA"], F["burrowA"]) if L1[f]["sc"]["A"]["x"] == 8660.0)
assert (F["enter_title"], F["play"], F["sword1"], F["circle1"], F["card1"], F["lv2"]) == (162, 164, 398, 898, 1039, 1193), F
assert (F["cut2"], F["lv3"], F["f3"], F["wakeA"], F["chaseA"], F["burrowA"], F["buriedA"]) == (1935, 2419, 3337, 3453, 3477, 3628, 3652), F
assert (F["touch"], F["stompA"], F["wakeB"], F["circle3"], F["lv4"], F["circle4"]) == (3776, 3888, 4118, 4339, 4634, 5839), F
assert (F["lv5"], F["circle5"], F["lv6"], F["card6"], F["title_again"]) == (6134, 7348, 7643, 11294, 11448), F
assert (F["land1"], F["cut_voss"], F["phase2"], F["phase3"], F["voss_down"]) == (8845, 8900, 8984, 10716, 11046), F
assert (F["continue"], F["pause"], F["resume"], F["fall"], F["back"], F["card_l2"]) == (76, 233, 384, 1038, 1115, 1625), F
assert L1[F["wakeA"]]["sc"]["A"]["d"] < 250 <= L1[F["wakeA"] - 1]["sc"]["A"]["d"]
assert L1[F["burrowA"]]["sc"]["A"]["give_up"] == 76 and L1[F["touch"]]["hearts"] == 3 and L1[F["touch"]]["gear"] == 0
assert L2[F["fall"]]["hearts"] == 2 and L2[F["back"]]["x"] == 4120.0 and L2[F["back"]]["gear"] == 0
assert C2[0][2][1] == "Time 19.48 s · Best 12.23 s" and C1[0][2][1] == "Time 12.23 s · Best 12.23 s · New best"
assert C1[5][2][2] == "Press Enter to return to the title"

features = [
    feat("title-menu", "The title menu by keyboard: New journey focused from frame 1, the second; ↑/↓ move the focus; Enter starts play",
         "M1, M2, M3", "G01", "launch-1", 0, F["enter_title"], 200,
         "New journey focused on frame 1; ↓ on 75 focuses Quit (76), ↑ on 126 New journey (127); Enter on 162, PLAYING on 164.",
         "No mouse needed: the focus is set the moment the menu shows."),
    feat("level-1", "Level 1, Harvest Fields, in Assignment 2's art: goblins, spikes, the sword, the circle", "GDD Level 1", "G01",
         "launch-1", 164, F["circle1"], 1060,
         "D held from 164 with seven timed jumps; the sword on 398; the circle on 898; no heart lost.",
         "The level every earlier assignment built on, unchanged."),
    feat("end-card-time", "The end card shows the level's time, its best, and New best when a save was written", "M6, S7, S10", "G01",
         "launch-1", 1000, F["card1"], 1190,
         "Card on frame 1039: \"Level complete\", \"Time 12.23 s · Best 12.23 s · New best\", \"Press Enter to go on\".",
         "734 ticks of play ÷ 60, the walk test's own count."),
    feat("end-card-chain", "Enter on a level's card goes on to the next level in the list", "D4", "G02", "launch-1", 1150, F["lv2"], 1240,
         "Enter on frame 1191; Level 2 from 1193, in play, 3 hearts, no gear.", "The card is a door now, not a replay."),
    feat("level-2", "Level 2, The Ashen Reach (stand-in art): grey goblins, beetles, crumbling ledges", "Revisions 6-8", "G02",
         "launch-1", 1193, F["cut2"], 2124,
         "The sword on 1539; J on 1935 and 2006 cut two beetles, with Assignment 6's sparks; the circle on 2124.",
         "Beetles can't be stomped, so the sword earns its place."),
    feat("level-3-forest", "Level 3, Giant Wood (stand-in art): mushrooms, vine planks, quicksand", "Revisions 9, 14", "G03",
         "launch-1", 2419, 2636, 3310,
         "Giant Wood from 2419; the sword on 2636; the forest by the walk test's route.",
         "The forest half, then the desert half in the same level."),
    feat("debug-view", "F3 shows the scorpion's debug view: its state, distance, circles and territory", "R12", "G04", "launch-1",
         3310, F["f3"], 3400, "F3 on frame 3337; the view on from 3338.", "The state the tests assert, drawn on screen."),
    feat("scorpion-wake", "BURIED → EMERGING on the first tick Rudy is within 250 px; EMERGING 24 ticks, then CHASING", "R2, R3",
         "G04", "launch-1", 3400, F["wakeA"], 3500,
         "A wakes on frame 3453 with Rudy 246.8 px away; CHASING on 3477.", "The tick he crosses 250 px is the tick it wakes."),
    feat("scorpion-territory", "It never chases beyond its territory; it waits at the edge, still CHASING", "R15", "G04", "launch-1",
         F["chaseA"], F["edgeA"], 3628, f"A reaches x 8660 on frame {F['edgeA']} and stays there, CHASING.",
         "shuai-z's Assignment 9 playtest asked for it."),
    feat("scorpion-give-up", "CHASING → BURROWING after Rudy stays beyond 450 px for its seeded time; BURIED 24 ticks later",
         "R7, R8", "G04", "launch-1", 3560, F["burrowA"], 3700,
         "Out count reaches 76 ticks on frame 3628: BURROWING; BURIED on 3652 at x 8660.", "It gives up where it is."),
    feat("failure-touch", "A touch from a chasing scorpion: the hit takes the sword first; Rudy flashes while invulnerable",
         "R4, M-09", "G05", "launch-1", 3731, F["touch"], 3860,
         "HURT on frame 3776: gear 1 → 0, hearts still 3; play again on 3797; the flash and the hearts' tint for 1.2 s.",
         "A failure with a recovery built into the rules."),
    feat("scorpion-stomp", "A stomp from above defeats a chasing scorpion", "R4, R9", "G05", "launch-1", 3840, F["stompA"], 3960,
         "Rudy jumps straight up on 3846 and comes down on A: DEFEATED on 3888.", "No sword needed."),
    feat("scorpions-desert", "Scorpions B, C and D wake and chase as Rudy passes; the gap; Level 3's circle", "R2-R4", "G06",
         "launch-1", 3970, F["wakeB"], 4480, "B, C and D wake on frames 4118, 4160 and 4220; the circle on 4339.",
         "The same machine, four times, in real play."),
    feat("level-4", "Level 4, The port and the crossing (stand-in art): archers, rope swings, the gated circle", "Revisions 11-13, 17, 18",
         "G07", "launch-1", F["lv4"], F["circle4"], 6000,
         "The goal line from 4634; the sword on 4658; the circle reached on 5839 once its three archers are down.",
         "The circle stays dark until the last guard falls."),
    feat("level-5", "Level 5, The border mountains (stand-in art): the snow wall, shield guards", "Revisions 16, 17", "G08", "launch-1",
         F["lv5"], F["circle5"], 7500, "The sword on 6158; the snow wall behind Rudy, then settled; the circle on 7348.",
         "A chase built inside the level, so Main's camera never changed."),
    feat("level-6-voss", "Level 6, Ambervale (stand-in art): Aldric Voss, cut only while he kneels, 2 health a cut", "Revisions 19, 20",
         "G09", "launch-1", F["land1"] - 60, F["cut_voss"], 8984,
         "Voss lands on frame 8845; the first cut on 8900 takes him 24 → 22; HURT at 16, phase 2 from 8984.",
         "The arena camera holds the fight on one screen."),
    feat("voss-phases", "Voss's three phases: volleys; shards and spikes; the beam", "Revision 19", "G10", "launch-1", 8984,
         F["phase3"], 10900, "Phase 2 from 8984, phase 3 from 10716.", "A bot's recorded tick counts, replayed exactly."),
    feat("completion", "Voss defeated; the last card says return to the title; Enter does", "D4, M6", "G11", "launch-1",
         F["voss_down"], F["title_again"], 11574,
         "DEFEATED on 11046; the card on 11294, \"Time 58.52 s · Best 58.52 s · New best\" and \"Press Enter to return to the title\"; the title on 11448.",
         "Six levels, in order, ending where they began."),
    feat("persistence-continue", "After a restart with the same save, the title shows Continue", "S2, S3, M1", "G12", "launch-2", 0,
         F["continue"], 230, "A new process; the title has New journey, Continue and Quit; ↓ on 75 focuses Continue (76).",
         "Continue exists only when a level is saved as completed."),
    feat("pause-menu", "Esc pauses: Resume focused, and two rows of text name every key", "M4, Revision 21", "G13", "launch-2", 200,
         F["pause"], 390, "Esc on 231; paused from 233, Resume focused, the controls line at the bottom; Esc again, play from 384.",
         "Nothing advances while paused."),
    feat("failure-fall", "A fall into a gap: a heart lost, back at the lit waystone without the sword", "M-10", "G14", "launch-2", 900,
         F["fall"], 1200, "DYING on 1038, hearts 3 → 2; RESPAWNING on 1074, the sword gone; play again on 1115 at x 4120.",
         "A failure on purpose, and the game's own recovery."),
    feat("persistence-best", "Level 1's card shows the best time saved by the first launch; a slower run saves nothing", "S7, S10",
         "G15", "launch-2", 1484, F["card_l2"], 1838, "The card on 1625: \"Time 19.48 s · Best 12.23 s\", no New best.",
         "12.23 is loaded from the file the first launch wrote."),
    feat("slash-sparks", "Assignment 6's Effect A: sparks on a sword cut", "Assignment 6", "G02", "launch-1", 1900, F["cut2"], 1990,
         "J on frame 1935 cuts a beetle; the sparks show.", "An earlier layer, in a level it was never designed for."),
]
not_shown = [{"id": i, "status": "implemented", "approved_partial": True, "reason": r} for i, r in [
    ("shield-block", "In the game since Revision 15 (K/C, sword only, on the ground). No beat shows it: the plan shuai-z approved on "
     "2026-12-20 left it out. test_rudy_block checks it (12 PASS); shuai-z played it once."),
    ("health-pack-heal", "In Levels 2, 3, 5 and 6 (Revisions 6, 8, 22). No beat shows a heal: launch 1 loses no heart, so the pack is "
     "never needed. test_level_2's HP1-HP6 and GP1 check it; shuai-z listened to its sound in play."),
    ("mute-keys", "M and N mute the music and the sound effects. The film is muted, so they would show nothing. In the input map pin (P2); checks.gd taps both (checks.gd:1274-1282)."),
    ("f1-debug", "F1's debug line. Left out by the approved plan. checks.tscn checks only that it starts hidden (GDD.md, the controls table); no test or recorded play presses it."),
    ("f9-vsync", "F9's vsync toggle (read in code). Left out by the approved plan. No test toggles it; shuai-z pressed it in the full session (evidence/human-checks/final/play.log)."),
    ("pause-restart-title", "The pause menu's Restart level and Title. Left out by the approved plan; test_menu_pause checks them (TP5-TP7), and shuai-z used both in the full session (TEST-REPORT.md, human checks)."),
    ("pause-quit", "Quit. No test activates it (brief Revision 2); shuai-z checked by hand that it closes the game "
     "(evidence/human-checks/run3b). A take that pressed it would end the capture."),
]]
cov = {"schema_version": 1,
       "game": {"name": "walker-rudy, Assignment 10: the finished 2D game (game/)", "build_id": BUILD,
                "build_id_command": f"cd assignment-10 && git ls-tree -r {FULL_REV} -- game | shasum -a 256",
                "revision": FULL_REV, "game_unchanged_since": GAME_REV, "engine": "Godot 4.7.2.stable.official.ed1daf0bf"},
       "scope": "What the finished game does from launch, in two scripted takes: the title, Levels 1-6 in order, the scorpion with its "
                "debug view, two failures and their recoveries, the pause menu, completion, and the save loaded back after a restart. "
                "Partial by approval: not_shown_in_play lists what is in the game but in no beat. Not a playtest: fun and fairness rest "
                "on shuai-z's own play (TEST-REPORT.md, human checks).",
       "captures": captures, "features": features, "not_shown_in_play": not_shown}
(REEL / "coverage.json").write_text(json.dumps(cov, indent=1, ensure_ascii=False) + "\n")
print(f"coverage.json: build {BUILD[:12]}…, {len(captures)} captures, {len(features)} features, {len(not_shown)} not shown in play")
