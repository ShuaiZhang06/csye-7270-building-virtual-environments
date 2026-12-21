#!/usr/bin/env python3
"""Author beat_sheet.json for Film 1 of walker-rudy's Assignment 10: what the finished game does, from launch.

Gameplay segments name frames of the 60-frame takes (capture/<take>-run.log numbers them; capture/<take>.mp4 holds every
second one, so every boundary is even). Every state, place, time and count said over a segment is read from that run log
and asserted below, so a narration line cannot drift from its footage. Timing fields (durationSeconds, cue times) are
filled later by build_reel.py from the measured narration.

    python3 tools/make_sheet.py        # from the reel folder; LOGKIND=dry drafts from the headless dry runs

Written by Claude Code (Claude Opus 5.5), 2026-12-20, from the Assignment 9 film's script.
"""
import json
from common import REEL, REV, FULL_REV, GAME_REV, frames, events, keys, cards, STAND_IN_LEVELS

TITLE = "Walker Rudy, finished: six levels, a scorpion, and a save that survives"
SLUG = "claude-liam-walker-rudy-walkthrough"
TOPIC = "WALKER-RUDY · THE FINISHED GAME IN GODOT 4.7"
LABEL = "SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST"
STAND_IN = "LEVELS 2–6: STAND-IN ART DRAWN IN CODE · NOT THE FINAL IMAGES"

L1, L2 = frames("launch-1"), frames("launch-2")
E1, E2 = events("launch-1"), events("launch-2")
K1, K2 = keys("launch-1"), keys("launch-2")
C1, C2 = cards("launch-1"), cards("launch-2")


def ev(E, field, before, after):
    hits = [f for f, k, a, b, _ in E if k == field and a == before and b == after]
    assert hits, (field, before, after)
    return hits


def first(E, field, after, start=0):
    return next(f for f, k, a, b, _ in E if k == field and b.startswith(after) and f >= start)


def down(K, key, a, b):
    return [f for f, k, d in K if k == key and d == "down" and a <= f < b]


def gameplay(bid, act, segments, observation, narration, components, chips_at="bottom"):
    return {"beat_id": bid, "act": act, "components": components, "narration_text": narration,
            "shot": {"type": "VIDEO", "lane": "gameplay", "source": "own", "treatment": "none", "evidence_media": f"media/{bid}.mp4",
                     "capture_plan": {"segments": segments, "chips": [LABEL], "stand_in_chip": STAND_IN,
                                      "stand_in_levels": sorted(STAND_IN_LEVELS), "chips_at": chips_at},
                     "observation": observation},
            "qc": {"full_bleed": True, "full_bleed_reason": "Engine capture renders edge to edge at 3840x2160; the film's chips sit inside the title-safe inset. Only the edge-bleed check is waived."}}


def seg(take, a, b, speed=1.0, label="", crop=None):
    assert a % 2 == 0 and b % 2 == 0 and a < b, (take, a, b)   # the mp4 holds the take's even frames
    d = {"capture": take, "from": a, "to": b, "speed": speed, "label": label}
    if crop:
        assert crop[2] * 9 == crop[3] * 16 and crop[0] + crop[2] <= 3840 and crop[1] + crop[3] <= 2160, crop
        z = 3840 / crop[2]
        assert f"ENLARGED {z:g}× ·" in label, (label, z)          # the label states the crop's own scale
        d["crop"] = list(crop)
    return d


def still(bid, act, image, observation, narration, components=()):
    return {"beat_id": bid, "act": act, "narration_text": narration, "components": list(components),
            "shot": {"type": "VIDEO", "lane": "evidence", "source": "own", "treatment": "none",
                     "evidence_media": f"stills/{image}", "still_plan": {"image": f"stills/{image}"}, "observation": observation},
            "qc": {"full_bleed": False, "contrast_regions": [{"label": "card title", "box": [0.052, 0.05, 0.62, 0.098]}],
                   "contrast_reason": "A recorded file or a diagram fills much of this card; the whole-frame ink average measures it, not text. The title is measured locally."}}


# ── what the footage shows, asserted from the log ─────────────────────────────
# launch 1: the title, New journey by keyboard, the six levels, back to the title.
assert down(K1, "Down", 0, 164) and down(K1, "Up", 0, 164) and down(K1, "Enter", 0, 164) == [162]
assert ev(E1, "main", "TITLE", "PLAYING") == [164] and ev(E1, "title", "true", "false") == [186]
LEVEL_AT = {lv: first(E1, "level", lv) for lv in ("level_2", "giant_wood", "level_4", "level_5", "level_6")}
assert LEVEL_AT == {"level_2": 1193, "giant_wood": 2419, "level_4": 4634, "level_5": 6134, "level_6": 7643}, LEVEL_AT
CARD = {c[1]: c for c in C1}
assert CARD["level_1"][2] == ["Level complete", "Time 12.23 s · Best 12.23 s · New best", "Press Enter to go on"]
assert CARD["level_2"][2][1] == "Time 15.52 s · Best 15.52 s · New best" and CARD["giant_wood"][2][1] == "Time 32.00 s · Best 32.00 s · New best"
assert CARD["level_4"][2][1] == "Time 20.10 s · Best 20.10 s · New best" and CARD["level_5"][2][1] == "Time 20.23 s · Best 20.23 s · New best"
assert CARD["level_6"][2] == ["Level complete", "Time 58.52 s · Best 58.52 s · New best", "Press Enter to return to the title"]
assert [f for f, k, a, b, _ in E1 if k == "hearts"] == [0], "launch 1 loses no heart"
assert down(K1, "J", 1193, 2419) == [1935, 2006] and not down(K1, "J", 0, 1193)
# the scorpion scene (giant_wood's desert half)
assert down(K1, "F3", 3300, 4000) == [3337, 3938] and L1[3336]["view"] is False and L1[3340]["view"] is True and L1[3940]["view"] is False
WAKE = ev(E1, "ScorpionA", "BURIED", "EMERGING")
assert WAKE == [3453, 3731] and round(L1[3453]["sc"]["A"]["d"]) == 247, L1[3453]["sc"]["A"]
assert ev(E1, "ScorpionA", "EMERGING", "CHASING") == [3477, 3755]
assert ev(E1, "ScorpionA", "CHASING", "BURROWING") == [3628] and ev(E1, "ScorpionA", "BURROWING", "BURIED") == [3652]
assert L1[3628]["sc"]["A"]["x"] == 8660.0 and L1[3628]["sc"]["A"]["give_up"] == 76
assert ev(E1, "mode", "PLAY", "HURT") == [3776] and 3776 in ev(E1, "gear", "1", "0") and L1[3776]["hearts"] == 3
assert ev(E1, "ScorpionA", "CHASING", "DEFEATED") == [3888]
assert [ev(E1, f"Scorpion{s}", "BURIED", "EMERGING")[0] for s in "BCD"] == [4118, 4160, 4220]
assert [ev(E1, f"Scorpion{s}", "CHASING", "BURROWING")[0] for s in "BCD"] == [4315, 4313, 4388]
# Voss
VOSS = [(f, b) for f, k, a, b, _ in E1 if k == "voss"]
cuts = [f for f, b in VOSS if " hp " in b and int(b.split(" hp ")[1].split()[0]) < 24]
hp = [int(b.split(" hp ")[1].split()[0]) for f, b in VOSS]
assert first(E1, "voss", "HOVER hp 16 phase 2") == 8984 and first(E1, "voss", "HOVER hp 8 phase 3") == 10716
assert first(E1, "voss", "DEFEATED hp 0") == 11046 and ev(E1, "main", "COMPLETE", "TITLE") == [11448]
assert sorted(set(hp), reverse=True) == [24, 22, 20, 18, 16, 14, 12, 10, 8, 6, 4, 2, 0]
assert len(down(K1, "J", 7643, 11448)) == 15
# launch 2: the same HOME; the title with Continue, the pause, a fall, Level 1's card with the saved best.
assert ev(E2, "paused", "false", "true") == [233] and ev(E2, "paused", "true", "false") == [384]
assert ev(E2, "hearts", "3", "2") == [1038] and ev(E2, "main", "DYING", "PLAYING") == [1115] and L2[1115]["x"] == 4120.0
assert C2[0][2] == ["Level complete", "Time 19.48 s · Best 12.23 s", "Press Enter to go on"]

# Crop boxes in 4K take pixels (x, y, w, h), 16:9, chosen by Claude from the window takes' own frames. Each holds Rudy, the
# scorpion and its debug label on every frame of its replay, and keeps the ground above output y 1700, clear of the chips
# (their top row starts at y 1728). In the view the ground is at y 1680 (4K) and Rudy's head about 340 px above his feet;
# the camera holds him near the centre. A 1920 x 1080 box is 2x; the jumps (Rudy up to world y 546) need 2560 x 1440, 1.5x.
CROP_WAKE = (1200, 860, 1920, 1080)       # 3440-3509: Rudy x 8601-8746, A x 8817-8960, all on the ground
CROP_EDGE = (1520, 860, 1920, 1080)       # 3592-3667: Rudy still at 8148 (view centre), A at its edge 8660, 512 px right
CROP_TOUCH = (800, 600, 2560, 1440)       # 3764-3819: the touch, the knock-back and the jump (Rudy up to y 548)
CROP_STOMP = (800, 600, 2560, 1440)       # 3840-3899: the jump straight up (y 546) and the stomp
CROP_TITLE = (640, 330, 2560, 1440)      # launch 2, 60-175: the title (4K y 360-620), the controls line (x 800-3040) and the
                                          # three buttons (y 1000-1440, so output y <= 1665, above the chips), 1.5x
CROP_CARD = (960, 120, 1920, 1080)        # launch 2, 1700-1789: the card's three lines (4K y 280-740, x 1460-2380), 2x
# The pause screen's line of keys spans 4K x 520-3320 at y 1880-2040: no 16:9 box that holds it keeps it clear of the chips
# and "Paused" clear of the top chips, so G13's replay is the whole frame, slowed, not enlarged.

B = []

# ── walker bookends ─────────────────────────────────────────────────────────
B.append({"beat_id": "B00", "act": "cold open — the Walker ask", "components": [],
  "role_note": "walker modifier B00. Reconstructed prompt, said out loud; not a transcript.",
  "narration_text": "Merhaba, this is Liam, in for Bear. That prompt is an illustrative reconstruction, not something anyone typed. "
                    "What is real is underneath it: walker-rudy, shuai-z's 2D game, finished. Six levels from a title menu, "
                    "Assignment nine's sand scorpion in real play, and a save that survives a restart. Every gameplay shot after this is "
                    "the engine itself, driven by scripted keys; the diagrams and cards are labelled.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Merhaba, Liam", "topic": TOPIC, "segment": TITLE,
    "command": "Please use Walker to convert my game design document about Walker Rudy — a boy with a sword who crosses six lands, "
               "from the Harvest Fields to Ambervale, to face Aldric Voss — into a finished, playable Godot game: six levels in order "
               "from a title menu, with a pause menu and an end card that goes on; Assignment 9's sand scorpion state machine in "
               "Level 3's desert; each level's completion and best time saved under rules written before the code; and a Web "
               "export preset.",
    "runningText": "reconstructed prompt — illustrative, not a transcript…",
    "output": [f"walker-rudy · assignment-10 in shuai-z's course fork, at {REV} · Godot 4.7.2 · GL Compatibility · one 2D game.",
               "Built: six levels in order; title and pause menus, the end-card chain; the save; a Web preset (source-ready, no build).",
               "Code, tests and stand-in art: Claude Code · decisions, play checks, approvals: shuai-z · film: Claude, at shuai-z's request."],
    "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})

B.append({"beat_id": "B01", "act": "BLUF — what was actually built", "components": [], "lead_silence_s": 0.8,
  "role_note": "EXECUTIVE-SUMMARY LAW. The correction is the slice's limit: levels two to six are stand-in art.",
  "qc": {"sparse_by_design": True, "sparse_reason": "BrutalistHesitantWriter types the overview token by token; mid-beat frames are mostly cream by design."},
  "narration_text": "Walker Rudy, finished. Six levels, played in order, from Harvest Fields to Aldric Voss. A sand scorpion that "
                    "decides by its own state. A save that survives a restart. And one limit, said up front: from level two on, "
                    "each level's own art is stand-ins drawn in code, and the Web export is source-ready, not built.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
    "text": "Six levels,\na scorpion,\na save that survives,\nfinal art.",
    "triggerWords": "final art", "replacementWords": "stand-in art",
    "seed": "walker-rudy-walkthrough-bluf-2026-12-20", "face": "serif", "fontSize": 120, "lineSpacing": 1.4,
    "align": "center", "charMs": 24, "jitter": 6, "mistakeRate": 3, "hesitateWithin": 1, "hesitateBetween": 4, "banner": ""}}}})

# ── PLAY: launch 1 ──────────────────────────────────────────────────────────
B.append(gameplay("G01", "launch 1 — the title, New journey, Level 1",
  [seg("launch-1", 0, 1192)],
  "launch-1 frames 0–1191 (a fresh HOME, no save): the title over Level 1 with New journey and Quit, New journey focused; ↓ on "
  "frame 75 (Quit, 76), ↑ on 126 (127), Enter on 162; play from 164; Level 1 crossed with jumps only, the sword taken on frame 398; the "
  "circle on 898; the card on 1039: \"Time 12.23 s · Best 12.23 s · New best\"; Enter on 1191.",
  "Launched fresh, with no save. The title has New journey and Quit, and the focus is already on New journey: down, up, "
  "Enter. Level one, Harvest Fields, in Assignment two's art. He jumps the goblins and the spikes, takes the sword, and "
  "reaches the circle: twelve point two three seconds, a new best.", ["menus", "level-1", "earlier-layers"]))

B.append(gameplay("G02", "Level 2, The Ashen Reach",
  [seg("launch-1", 1192, 2418)],
  "launch-1 frames 1192–2417: Enter on Level 1's card goes on (frame 1193); Level 2's grey goblins, beetles and crumbling ledges; "
  "the sword on 1539; J on 1935 and 2006; the circle on 2124; the card on 2265, \"Time 15.52 s\"; Enter on 2417.",
  "Enter goes on, to level two, the Ashen Reach. From here on, each level's own art is stand-ins drawn in code; Rudy and the props keep Assignment two's, and the "
  "chip on screen says so. Grey goblins, crumbling ledges, and beetles you can't stomp: one cut each, with the sparks from "
  "Assignment six.",
  ["levels", "stand-ins", "earlier-layers"]))

B.append(gameplay("G03", "Level 3, Giant Wood",
  [seg("launch-1", 2418, 3310)],
  "launch-1 frames 2418–3309: Giant Wood's forest: the mushrooms, the vine planks, the waystone, the quicksand, by the walk "
  "test's route; the sword on 2636.",
  "Level three, Giant Wood: spore mushrooms, vine planks, quicksand. The earlier layers run throughout: Assignment five's "
  "outline shader, Assignment six's run dust, Assignment seven's animation clips.",
  ["levels", "stand-ins", "earlier-layers"]))

B.append(gameplay("G04", "the scorpion: wake, chase, the territory's edge, give up",
  [seg("launch-1", 3310, 3700),
   seg("launch-1", 3440, 3510, 0.25, "REPLAY ¼× · ENLARGED 2× · A wakes, EMERGING for 24 ticks, then CHASING", CROP_WAKE),
   seg("launch-1", 3592, 3668, 0.5, "REPLAY ½× · ENLARGED 2× · out of range 1.27 s (76 ticks): BURROWING, then BURIED at its edge", CROP_EDGE)],
  "launch-1 frames 3310–3699: the desert; F3 on frame 3337 (the debug view); D held; A wakes on frame 3453 with Rudy 246.8 px "
  "away, CHASING on 3477; A held from 3485, Rudy runs back past A's territory; A stops at its edge, x 8660; its out count "
  "reaches 76 ticks on frame 3628: BURROWING, BURIED on 3652. Replays enlarged 2×: frames 3440–3509 at ¼×, 3592–3667 at ½×.",
  "Then the desert, and the AI element. F3 shows the scorpion's debug view. Inside two hundred and fifty pixels it wakes, "
  "emerges and chases. Rudy runs back past its territory; it stops at the edge, and gives up.",
  ["scorpion", "debug-view"]))

B.append(gameplay("G05", "the scorpion: a touch, and the stomp",
  [seg("launch-1", 3700, 3970),
   seg("launch-1", 3764, 3820, 0.25, "REPLAY ¼× · ENLARGED 1.5× · a touch: the sword knocked away, the hit flash", CROP_TOUCH),
   seg("launch-1", 3840, 3900, 0.5, "REPLAY ½× · ENLARGED 1.5× · a jump straight up, and the stomp", CROP_STOMP)],
  "launch-1 frames 3700–3969: D held; A wakes again (3731) and chases (3755); the touch on frame 3776: HURT, the sword knocked "
  "away, hearts still 3; play again on 3797; Rudy jumps A into its territory, stops, jumps straight up on 3846, and comes down "
  "on A: DEFEATED on 3888; F3 off on 3938. Replays enlarged 1.5×: frames 3764–3819 at ¼×, 3840–3899 at ½×.",
  "Again, and this time it touches him: the sword goes first, and he flashes while he can't be hurt. "
  "He jumps over it, then straight up, and lands on top.",
  ["scorpion", "failure", "earlier-layers"]))

B.append(still("S01", "the scorpion's eleven seconds, from the log", "scorpion-log.png",
  "A diagram drawn by the film's script from capture/launch-1-run.log: scorpion A's distance to Rudy and its state on every "
  "frame from 3310 to 3969, with the 250 px and 450 px lines and the driver's keys. Labelled DIAGRAM · RECORDED LOG.",
  "Here are those eleven seconds, from the run log. The scorpion is a finite state machine: buried, emerging, chasing, "
  "burrowing, defeated, and in play one function decides every change, sixty times a second. It wakes inside two hundred and fifty "
  "pixels, but gives up only beyond four hundred and fifty, after a seeded time: seventy-six ticks, here. Between the two "
  "lines it keeps chasing, but never past its territory, three hundred pixels either side of its start. Its code is unchanged since Assignment nine; what's new is the game around it.",
  ["scorpion"]))

B.append(gameplay("G06", "the desert, three more scorpions, the circle",
  [seg("launch-1", 3970, 4634)],
  "launch-1 frames 3970–4633: the route again from quicksand C; scorpions B, C and D wake (frames 4118, 4160, 4220) and chase; "
  "Rudy jumps each and the gap; the circle on 4339; the card on 4480, \"Time 32.00 s\"; Enter on 4632.",
  "Three more wake as he passes, and he jumps each one, then the gap. Thirty-two seconds for level three.",
  ["scorpion", "levels"]))

B.append(gameplay("G07", "Level 4, The port and the crossing",
  [seg("launch-1", 4634, 6134)],
  "launch-1 frames 4634–6133: Level 4's goal line; the sword on 4658; archers, rope swings and two ships; the circle on 5839; "
  "the card on 5980, \"Time 20.10 s\"; Enter on 6132.",
  "Level four, the port and the crossing. The goal line says what lights the circle: three archers on the pirate ship. "
  "Each archer draws for six tenths of a second, then shoots where Rudy is. Two rope swings over open water, then the "
  "pirates' deck, and once the third archer falls, the circle lights.",
  ["levels", "stand-ins"]))

B.append(gameplay("G08", "Level 5, The border mountains",
  [seg("launch-1", 6134, 7642)],
  "launch-1 frames 6134–7641: the sword on 6158; the snow wall runs down the pass behind Rudy and settles; shield guards; the "
  "circle on 7348; the card on 7489, \"Time 20.23 s\"; Enter on 7641.",
  "Level five, the border mountains. Once he starts down the pass, a snow wall follows, never more than eight hundred "
  "and forty pixels behind him, and where it passes there's no ground. It settles at the bottom. Then the fortress, where "
  "shield guards turn to face him once he gets behind them.",
  ["levels", "stand-ins"]))

B.append(gameplay("G09", "Level 6: the approach, and Voss's first phase",
  [seg("launch-1", 7642, 8984)],
  "launch-1 frames 7642–8983: Level 6's approach; the sword on 7667; the arena; Voss wakes, three volleys, LAND on 8845; cuts on "
  "8900, 8918, 8936 and 8954 (24 → 16, HURT); phase 2 from 8984.",
  "Level six, Ambervale. A short approach, then the arena shuts behind him: Aldric Voss, twenty-four health. Every attack "
  "glows first. Three volleys, then he kneels, and only then does a cut land: two health each. Four cuts land.",
  ["voss", "stand-ins", "earlier-layers"]))

B.append(gameplay("G10", "Voss's second phase",
  [seg("launch-1", 8984, 10716)],
  "launch-1 frames 8984–10715: phase 2: shards, volleys and crystal spikes, twice; LAND on 9749 and 10604; cuts to 12 on 9831 "
  "and to 8 on 10686 (HURT); phase 3 from 10716.",
  "Phase two: shards fall where the ground glowed, and crystal spikes rise from the crater. One thing to know about this "
  "fight: these keys aren't decided live. They're a bot's recorded tick counts, the walk test's own route, replayed exactly "
  "at sixty ticks a second. It wins because it was recorded to.",
  ["voss"]))

B.append(gameplay("G11", "Voss's last phase, the last card, back to the title",
  [seg("launch-1", 10716, 11574)],
  "launch-1 frames 10716–11573: phase 3: the beam; LAND on 10989; cuts to 0, DEFEATED on 11046; the circle on 11153; the card "
  "on 11294: \"Time 58.52 s · Best 58.52 s · New best\" and \"Press Enter to return to the title\"; Enter, the title on 11448.",
  "The last phase: the beam, at head height. He kneels once more, and four cuts finish him. The last card says return to "
  "the title, and Enter does.",
  ["voss", "completion"]))

# ── PLAY: launch 2 ──────────────────────────────────────────────────────────
B.append(gameplay("G12", "launch 2 — the same save: Continue on the title",
  [seg("launch-2", 0, 230),
   seg("launch-2", 60, 176, 0.5, "REPLAY ½× · ENLARGED 1.5× · the focus moves to Continue and back", CROP_TITLE)],
  "launch-2 frames 0–229, a new process with the same HOME: the title now has New journey, Continue and Quit; ↓ on frame 75 "
  "focuses Continue (76), ↑ on 126 New journey (127), Enter on 162; play from 164. Replay enlarged 1.5×: frames 60–175 at ½×.",
  "Closed, and launched again with the same save folder. Now the title has Continue: levels are saved as done.",
  ["persistence", "menus"]))

B.append(gameplay("G13", "the pause menu and its line of keys",
  [seg("launch-2", 230, 390),
   seg("launch-2", 240, 380, 0.5, "REPLAY ½× · the pause screen and its line of keys")],
  "launch-2 frames 230–389: Esc on frame 231; paused from 233, Resume focused, the controls line across the bottom; Esc again "
  "on 382, play from 384. Replay: frames 240–379 at ½×.",
  "Escape pauses. Resume has the focus, and two rows across the bottom name every key the game reads.",
  ["menus"], chips_at="top"))

B.append(gameplay("G14", "a failure, and the recovery",
  [seg("launch-2", 390, 1200)],
  "launch-2 frames 390–1199: Rudy runs, takes the sword (591), passes the waystone, and runs into the second gap: DYING on "
  "frame 1038, hearts 3 → 2; RESPAWNING on 1074, the sword gone; play again on 1115 at x 4120, by the lit waystone.",
  "A failure, on purpose: he runs into the second gap. A heart lost, the fade, and he's back at the waystone he lit, "
  "without the sword.",
  ["failure", "persistence"]))

B.append(gameplay("G15", "Level 1's card, with the best from the first launch",
  [seg("launch-2", 1200, 1838),
   seg("launch-2", 1700, 1790, 1.0, "REPLAY · ENLARGED 2× · the card's time line", CROP_CARD)],
  "launch-2 frames 1200–1837: the circle on 1484; the card on 1625: \"Time 19.48 s · Best 12.23 s\", no New best. Replay "
  "enlarged: frames 1700–1789 at 1×.",
  "To the circle. Nineteen point four eight seconds this time, and the best is still twelve point two three, loaded from "
  "the file the first launch wrote. Slower, so nothing is saved.",
  ["persistence", "completion"]))

B.append(still("S02", "the save file between the two launches", "save-file.png",
  "The capture copy's own progress.json (its HOME under the scratchpad, never the player's real save), printed whole with its "
  "size, SHA-256 and time; the two launches' start times from the take logs; the real save's SHA-256 before and after.",
  "The file itself. Version one, six levels, each with its best time, written as each circle was reached in the first launch, "
  "before the second one began. It lives in the capture copy's own home folder. shuai-z's real save was only hashed, never looked at, and its "
  "hash is the same before and after the recording.",
  ["persistence"]))

# ── verdict, your turn, outro ───────────────────────────────────────────────
B.append({"beat_id": "BVD1", "act": "verdict — what the takes show, and what they don't prove", "components": [], "lead_silence_s": 0.4,
  "narration_text": "Verdict. Observed in these two takes, with scripted keys: the title and pause menus by keyboard; in the first, "
                    "all six levels in order without losing a heart; the scorpion's states with its debug view, a touch and a fall with their "
                    "recoveries; and a best time loaded back after a restart. Claude saw no defect in the logs, or in the frames it checked. What they don't prove: "
                    "that it's fun or fair. That rests on shuai-z's own play, one full session on December twentieth, in which no "
                    "level had an obvious bug. And no Web build exists: the export is source-ready only.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "What the takes show, and what they don't prove",
    "artifactLines": ["Observed (scripted input, two launches): menus by keyboard, New journey focused from the second frame; Levels 1–6 in order in the first launch, no heart lost; the scorpion's wake, chase, territory edge, give-up, touch and stomp, with F3; the pause line; a fall and the respawn at the lit waystone; Level 1's best loaded back after a relaunch.",
                      "Defects Claude saw in the takes (the logs, and frames at the film's moments): none. frozen.py and compare.py check the recording, not the game.",
                      "Not proved by a scripted run: fun, fairness, readability. shuai-z's play: one full session on 2026-12-20, \"no level had an obvious bug\"; the scorpion's wake and give-up judged fair (TEST-REPORT, human checks).",
                      "Not built: a Web build (source-ready only: no templates); final images for Levels 2–6 (stand-ins drawn in code); the staff, climbing and villagers (dropped)."]}}}})
B.append({"beat_id": "BVD2", "act": "verdict — what this film leaves out, and why", "components": [],
  "narration_text": "Left out of this film, though they're in the game: the shield block, the health pack's heal, the mute keys, "
                    "F1 and F9, and the pause menu's Restart level, Title and Quit. Tests cover the block, the heal, the "
                    "mute keys and the pause menu; shuai-z's play covers the block, the heal, F9, Restart level and Title; "
                    "Quit only by hand. F1 is only checked to start hidden. Left out of the game: Assignment three's Blender props. They were made for a 3D world "
                    "map that the pitch cut, and the game is 2D. And the film is muted, because the game's sounds come with "
                    "free-plan terms.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "What this film leaves out, and why",
    "artifactLines": ["In the game, not shown here: the shield block (K/C; BL1–BL12), the health pack's heal (HP1–HP6), M/N mute (checks.gd), F1 (only checked to start hidden), F9 (shuai-z's play only), and the pause menu's Restart level and Title (TP5–TP7, and shuai-z's play) and Quit (by shuai-z's hand only).",
                      "Not in the game: Assignment 3's Blender props (the waystone, the portal, the spikes in 3D). They were for the world map the Assignment 8 pitch cut, and the game is 2D (README; brief D5).",
                      "Muted: six of the game's seven sounds are ElevenLabs free-plan takes (the jump is Adobe Firefly's) and its music a Suno free-plan track, so the film plays none of them (README, Generated assets). Only Liam's narration.",
                      "The scorpion's code is Assignment 9's, unchanged; Levels 2–6 were each built in a session of their own."]}}}})
B.append({"beat_id": "BVD3", "act": "verdict — who made what, revision", "components": [],
  "narration_text": "Who made what. shuai-z made the decisions: the brief's six, which levels were built first, the block, one new sound. They "
                    "played every level as it was built, judged the scorpion fair, and approved every commit. Claude Code wrote "
                    "this assignment's code, tests and stand-in art, and made this film. The revision shown is e a two b nine "
                    "a four seven; the game's code is unchanged since five d a five eight one four five.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "Who made what · revision",
    "artifactLines": ["shuai-z: D1–D6 and every later decision (levels 2–3 first, then 4–6; the block; one new sound); played each level as built and the full game; judged the scorpion fair; approved every commit (SOURCES, What I did).",
                      "Claude Code (Opus 5.5): the brief's drafts, this assignment's code and tests, the 81 stand-in images drawn in code, the documents' drafts; this film (scripted captures on an isolated copy; narration: Liam, Kokoro am_onyx).",
                      "Earlier layers: Assignment 2's generated art and sound (Gemini, Firefly, ElevenLabs), Suno music; the shaders, effects and animation of Assignments 5–7.",
                      f"Shown: walker-rudy assignment-10 at {REV}; game/, teach/ and scripts/ unchanged since {GAME_REV}. Godot 4.7.2, GL Compatibility, macOS 15.1, Apple M3."]}}}})
B.append({"beat_id": "BHTF", "act": "your turn", "components": [],
  "narration_text": "Your turn. Here's the prompt; read it with me. Don't change the game. On a Mac, run it with HOME set to a new, "
                    "empty folder, finish level one, quit, and note the save file's hash. Then, before you finish level one again, "
                    "slower, predict: does the file change, and what will the card's time line say? Check your answer against "
                    "rule S7 in the brief, and its Revision 2, decision F. Make your prediction first. Liam, in for Bear.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Your turn.", "topic": TOPIC, "segment": TITLE,
    "command": "Read README.md, CHANGE-BRIEF.md section 3 (the save rules) and its Revision 2, decision F (the end card's lines). Don't change the game. On macOS, help me run it with HOME "
               "set to a new empty folder, finish Level 1, quit, and print progress.json's SHA-256. Then, before I finish Level 1 "
               "again, slower, ask me to predict whether the file changes and what the end card's time line will say. Then check "
               "my prediction against S7 and decision F.",
    "runningText": "paste this into your own Claude session…", "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})
B.append({"beat_id": "BOUT", "act": "outro", "components": [], "kind": "outro_voice",
  "role_note": "OUTRO-LOCK: exact title, @NikBearBrown, slug-seeded mascot, no subline; spoken, never scored; 1.0 s tail.",
  "narration_text": f"{TITLE}. At Nik Bear Brown.", "tail_s": 1.0,
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG}}}})

SEGMENT = {"B00": "open", "B01": "open", "G": "play", "S": "play", "BV": "close", "BH": "close", "BO": "close"}
for b in B:
    b.setdefault("voice", "am_onyx")
    b.setdefault("engine", "kokoro")
    bid = b["beat_id"]
    b["segment"] = SEGMENT.get(bid) or SEGMENT.get(bid[:2]) or SEGMENT[bid[0]]

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "register": "Walkthrough",
    "audience": "Claude", "brand": "claude-liam", "persona": "Liam (in for Bear)", "voice": "am_onyx", "engine": "kokoro",
    "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "greeting": "Merhaba, Liam",
    "folderLabel": "@NikBearBrown", "in_for_bear": True, "aspect_ratio": "16:9", "fps": 30,
    "skill": "godot-waikthrough (walker modifier)", "student": "shuai-z",
    "game": {"name": "walker-rudy (assignment-10: game/)", "revision": FULL_REV, "short_revision": REV,
             "engine": "4.7.2.stable.official.ed1daf0bf", "folders": ["assignment-10/game"]}},
    "beats": B}
(REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
print(f"wrote beat_sheet.json: {len(B)} beats, {sum(len(b['narration_text'].split()) for b in B)} words")
for b in B:
    cp = b["shot"].get("capture_plan")
    foot = sum((s["to"] - s["from"]) / 60 / s["speed"] for s in cp["segments"]) if cp else 0
    n = len(b["narration_text"].split())
    need = n / 3.0 + 0.8
    flag = "  OVER" if cp and need > foot else ""
    print(f"{b['beat_id']:5} {b['segment']:6} {n:4} words" + (f"  footage {foot:5.1f} s, at 3.0 words/s {need:5.1f} s{flag}" if cp else ""))
