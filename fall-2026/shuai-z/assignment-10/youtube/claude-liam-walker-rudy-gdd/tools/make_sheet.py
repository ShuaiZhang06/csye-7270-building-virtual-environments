#!/usr/bin/env python3
"""Author beat_sheet.json for Film 2 (godot-gdd, walker modifier): walker-rudy's GDD v3, checked against the game.

Every GDD excerpt is cut from GDD.md by line number, so the text on screen is the committed text (gdd-evidence.json
records each one, and ./art godot-gdd --check compares them). Gameplay segments name physics ticks of a take's log
(capture/<take>-run.log); every state, distance and tick said over the footage is read from that log and asserted
below. Timing fields (durationSeconds, cue times) are filled later by build_reel.py from the measured narration.

    python3 tools/make_sheet.py        # from the reel folder

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20.
"""
import json
from common import REEL, A10, REV, FULL_REV, GAME_REV, GDD_SHA, frames, events, keys, gdd_line

TITLE = "Walker Rudy's GDD, Checked Against the Game."
SLUG = "claude-liam-walker-rudy-gdd"
TOPIC = "WALKER-RUDY · GDD v3 IN GODOT 4.7"
SCRIPTED = "SCRIPTED INPUT · CAPTURED BY CLAUDE AT SHUAI-Z'S REQUEST · NOT A HUMAN PLAYTEST"
STAND_IN = "LEVELS 2–6: STAND-IN ART DRAWN BY CLAUDE'S CODE"
SOURCE = f"Source: GDD.md v3 (sha256 {GDD_SHA[:12]}…), line {{}}, verbatim; game shown at {REV}."

G1, G2, G3 = frames("gdd-01"), frames("gdd-02"), frames("gdd-03")
E1, E2, E3 = events("gdd-01"), events("gdd-02"), events("gdd-03")


def ev(E, field, before, after):
    hits = [f for f, k, a, b, _ in E if k == field and a == before and b == after]
    assert hits, (field, before, after)
    return hits


# ── what the footage shows, asserted from the logs ──────────────────────────
# gdd-01: a fresh HOME. The title without Continue; Level 1; a hit takes the sword; the card; Level 2; its card.
assert G1[2]["ui"] == "title" and ev(E1, "main", "TITLE", "PLAYING") == [154]
assert ev(E1, "gear", "1", "0") == [484] and G1[484]["mode"] == "HURT" and G1[484]["hearts"] == 3
assert ev(E1, "main", "PLAYING", "COMPLETE") == [938, 2269] and ev(E1, "ui", "play", "card") == [1079, 2410]
assert ev(E1, "level", "level_1", "level_2") == [1323]
# gdd-02: relaunched on that HOME: Continue; Level 3; F3; Scorpion A wakes, chases, waits at its edge, gives up.
assert G2[2]["ui"] == "title" and ev(E2, "level", "level_1", "giant_wood") == [196]
WAKE = ev(E2, "ScorpionA", "BURIED", "EMERGING")[0]
assert WAKE == 1274 and round(G2[WAKE]["sc"]["A"]["d"], 1) == 241.7
assert ev(E2, "ScorpionA", "EMERGING", "CHASING") == [1298]
assert G2[1367]["sc"]["A"]["state"] == "CHASING" and G2[1367]["sc"]["A"]["x"] == 8660.0 and round(G2[1367]["sc"]["A"]["d"], 1) == 358.0
assert ev(E2, "ScorpionA", "CHASING", "BURROWING") == [1606] and G2[1606]["sc"]["A"]["out"] == 76
assert ev(E2, "ScorpionA", "BURROWING", "BURIED") == [1630] and G2[1630]["sc"]["A"]["x"] == 8660.0
assert not G2[1136]["view"] and G2[1140]["view"]
KEYS2 = {(f, k, d) for f, k, d in keys("gdd-02")}
assert {(1137, "F3", "down"), (1228, "D", "down"), (1304, "A", "down"), (1517, "A", "down"), (1533, "A", "up")} <= KEYS2
assert round(G2[1533]["sc"]["A"]["d"], 1) == 473.7 and round(G2[1606]["sc"]["A"]["d"], 1) == 506.3
assert (1467, "D", "up") in keys("gdd-03") and not [k for k in keys("gdd-03") if k[0] > 1467 and k[2] == "down"]
assert ev(E3, "ScorpionD", "BURIED", "EMERGING") == [1420]
# gdd-03: Level 3 again; Rudy lands near the gap with the sword, slides to 22.4 px from it and stands; D's hit; the fall; the respawn.
assert round(G3[1467]["x"], 1) == 11714.2 and G3[1467]["gear"] == 1
assert all(G3[f]["x"] == 11737.6 and G3[f]["floor"] for f in range(1472, 1488)) and round(11760 - 11737.6, 1) == 22.4
assert ev(E3, "mode", "PLAY", "HURT")[-1] == 1488 and ev(E3, "gear", "1", "0") == [1488]
assert ev(E3, "hearts", "3", "2") == [1519] and ev(E3, "mode", "FALLEN", "RESPAWNING") == [1555]
assert G3[1555]["x"] == 5720.0 and ev(E3, "mode", "RESPAWNING", "PLAY") == [1596]

B = []


def board(bid, title, section, line, status, design_status, visual_label, cards, cue_cards, narration, layout="cards",
          image="", lines=None, note=""):
    a, b = lines or (line, line)
    excerpt = "\n".join(gdd_line(n) for n in range(a, b + 1))
    src = SOURCE.format(f"{a}" if a == b else f"{a}–{b}")
    if note:
        src += " " + note
    props = {"title": title, "section": section, "excerpt": excerpt, "source": src, "status": status,
             "visualLabel": visual_label, "layout": layout, "cards": [{"label": l, "text": t} for l, t in cards]}
    shot = {"type": "REMOTION", "lane": "design", "remotion": {"pattern": "GodotDesignBoard", "props": props},
            "cue_cards": cue_cards}
    if image:
        shot["image_file"] = f"stills/{image}"
        props["image"] = ""
    B.append({"beat_id": bid, "act": "BODY", "design_status": design_status, "narration_text": narration,
              "components": ["gdd"], "shot": shot, "gdd_excerpt": {"start_line": a, "end_line": b}})


def figure(bid, title, status, design_status, image, image_label, cards, cue_cards, narration, source, line=None):
    props = {"title": title, "status": status, "image": "", "imageLabel": image_label, "source": source,
             "cards": [{"label": l, "text": t} for l, t in cards]}
    b = {"beat_id": bid, "act": "BODY", "design_status": design_status, "narration_text": narration,
         "components": ["gdd"], "shot": {"type": "REMOTION", "lane": "design", "image_file": f"stills/{image}",
                                         "remotion": {"pattern": "GodotDesignFigure", "props": props}, "cue_cards": cue_cards}}
    if line:
        props["excerpt"] = gdd_line(line)
        b["gdd_excerpt"] = {"start_line": line, "end_line": line}
    B.append(b)


def seg(take, a, b, speed=1.0, label="", stand_in=False):
    """A stretch of a take, in physics ticks of its log [a, b); its frames in the 30 fps take are a//2 .. b//2."""
    assert a % 2 == 0 and b % 2 == 0, (take, a, b)
    d = {"capture": take, "tick_from": a, "tick_to": b, "from": a // 2, "to": b // 2, "speed": speed, "label": label}
    if stand_in:
        d["chips"] = [STAND_IN]
    return d


def gameplay(bid, segments, observation, narration):
    B.append({"beat_id": bid, "act": "BODY", "design_status": "observed", "components": ["gameplay"], "narration_text": narration,
              "shot": {"type": "VIDEO", "lane": "gameplay", "source": "own", "treatment": "none", "evidence_media": f"media/{bid}.mp4",
                       "capture_plan": {"segments": segments, "chips": [SCRIPTED], "muted": True}, "observation": observation},
              "qc": {"full_bleed": True, "full_bleed_reason": "Engine capture renders edge to edge at 3840x2160; the film's chips sit inside the title-safe inset. Only the edge-bleed check is waived."}})


# ── walker bookends ─────────────────────────────────────────────────────────
B.append({"beat_id": "B00", "act": "cold open — the Walker ask", "components": [],
  "role_note": "walker modifier B00. Reconstructed prompt, said out loud; not a transcript.",
  "narration_text": "Kumusta, this is Liam, in for Bear. That prompt is a reconstruction, not something anyone typed. What is real "
                    "is underneath it: walker-rudy, shuai-z's 2D platformer in Godot 4.7, now six levels long, and its design "
                    "document, version three, which gives every feature one of four labels. This film reads that document against the "
                    "game.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Kumusta, Liam", "topic": TOPIC, "segment": TITLE,
    "command": "Please use Walker to convert my game design document about Walker Rudy — a ten-year-old from Ambervale who walks "
               "home through six regions with a sword and shield, past a sand scorpion that hides, wakes and chases, to the archmage "
               "Aldric Voss — into a Godot 4.7 game, and label every feature tested, implemented, proposed or human decision pending.",
    "runningText": "reconstructed prompt — illustrative, not a transcript…",
    "output": [f"walker-rudy · shuai-z's course fork, assignment-10/ at {REV} · Godot 4.7.2 · GL Compatibility · Web preset, source-ready.",
               "Built: six levels, the title and pause menus, saving, the scorpion's state machine, the shield block. GDD.md v3: four labels.",
               "Claude Code: code, tests, proposals, the GDD draft · shuai-z: decisions, play, judgments, approval · film: Claude, at shuai-z's request."],
    "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})
B.append({"beat_id": "B01", "act": "BLUF — what the document claims", "components": [], "lead_silence_s": 0.8,
  "role_note": "EXECUTIVE-SUMMARY LAW. The correction is the misconception: not every feature is tested; every feature has one of four labels.",
  "narration_text": "The short version. The tempting claim is that every feature in the G D D is tested. It is not. Every feature "
                    "has one of four labels: tested, implemented, proposed, or human decision pending. Keeping those four apart "
                    "is the whole job, and the rest of this film is that job, section by section.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "BrutalistHesitantWriter", "props": {
    "text": "Every feature\nin the GDD\nis tested.", "triggerWords": "is tested", "replacementWords": "has one of four labels",
    "seed": "walker-rudy-gdd-bluf-2026-12-20", "face": "serif", "fontSize": 120, "lineSpacing": 1.4, "align": "center",
    "charMs": 24, "jitter": 6, "mistakeRate": 3, "hesitateWithin": 1, "hesitateBetween": 4, "banner": ""}}},
  "qc": {"sparse_by_design": True, "sparse_reason": "BrutalistHesitantWriter types the overview token by token; mid-beat frames are mostly cream by design."}})

# ── the GDD, section by section ─────────────────────────────────────────────
board("G01", "Four labels, defined before anything is claimed", "§0 Metadata · the status labels", None,
      "COMPARISON · tested ≠ implemented ≠ proposed ≠ pending", "comparison",
      "What each label promises, and what it does not (explanation)",
      [("tested", "In the game, and a named headless check pins the rule. A pass shows the rule holds in the cases tried, not that it is fun or fair."),
       ("implemented", "In the game; no check pins the rule. Seen in play, or crossed only by a scripted route."),
       ("proposed · human decision pending", "Proposed: only in the document, nearly all in section 13. Pending: feel, fairness, readability, licence or scope; shuai-z's to decide."),
       ("the revision", f"GDD v3 describes 293869eb; this film shows {REV}. game/, teach/ and scripts/ are unchanged since {GAME_REV[:7]}: the same game.")],
      [("Tested means", 0), ("Implemented means", 1), ("Proposed lives", 2), ("The document describes", 3)],
      "Section zero defines the labels before it uses them. Tested means a named headless check pins the rule, and the "
      "document states the limit itself: a pass shows the rule holds in the cases tried, not that the feature is fun or fair. "
      "Implemented means it is in the game, but nothing pins it. Proposed lives only on paper, and human decision pending is "
      "shuai-z's call. The document describes the game at one commit; this film shows a later one, and the game's folders did "
      "not change in between.", lines=(20, 21))
board("G02", "The vision, in the tool's own sentence", "Vision: the game in brief", 44,
      "COMPARISON · the mechanics are tested; the promise is a feeling", "comparison",
      "One sentence, split into what is built and what is felt (explanation)",
      [("Built, and tested", "Run, jump, stomp, sword and block; a hit takes the gear before a heart."),
       ("Not built, and said so", "No staff, no villagers, no story cards: section 13, proposed."),
       ("Never ends: tested", "No game over and no lives (M-11)."),
       ("Stings: a feeling", "Human decision pending: no check can sign it.")],
      [("Most of the mechanics", 0), ("What it leaves out", 1), ("Never ends is", 2), ("Stings is a feeling", 3)],
      "The vision is one sentence in the shape the G D D tool, Zelda, asks for: a short story platformer for players about ten "
      "and up, where a mistake stings but never ends the game. Most of the mechanics in that sentence are built and tested: the "
      "run, the jump, the stomp, and a hit that takes the sword before a heart. What it leaves out is said plainly: no staff, no "
      "villagers. Never ends is a tested rule: there is no game over. Stings is a feeling, and no check can sign that.")
board("G03", "Pillar two: read every threat", "§1 Design pillars · P2", 57,
      "TESTED (nine named checks) · HUMAN DECISION PENDING (whether they read)", "comparison",
      "One pillar, split into a check and a judgment (explanation)",
      [("The rule", "Every attack has a tell: the swell, the ripple, the draw, the slow turn, the glow."),
       ("Tested", "Their timing or their frames: MU2, MU9, AR2, AR9, SH2, SH8, VS3, VS9, VS10."),
       ("Pending", "Whether players read them in play, with the sound off. No muted playtest is recorded.")],
      [("every attack has a tell", 0), ("Nine checks", 1), ("Whether a player", 2)],
      "Pillar two is the one this film leans on: read every threat. The document turns it into a rule: every attack has a tell. "
      "A mushroom swells, the sand ripples over a scorpion, an archer draws. Nine checks named in the row test the tells, their "
      "timing or their frames, and the scorpion's has rule tests of its own. Whether a player actually reads them, with the sound off, is still pending. A tell that lasts exactly "
      "half a second can still be missed.")
board("G04", "Experience goals: none can be checked headless", "§2 Core gameplay loop · §3 Player experience goals", 73,
      "HUMAN DECISION PENDING · six goals; PX-04 moved to section 13", "pending",
      "The loop is tested; what it is for is not (explanation)",
      [("The loop, tested", "All three scales: sections 4–5, the walk test (LW0–LW5) on all six levels, Continue and the saves."),
       ("The goals, pending", "Quick, warned in time, stung but ready, a world worth crossing, rewarded, the fight learned. PX-04 left with the staff."),
       ("What is recorded", "shuai-z played every level and recorded no problem, and no verdict on any goal. No muted playtest.")],
      [("three scales", 0), ("feelings cannot", 1), ("shuai-z has played", 2)],
      "The core loop has three scales, from seconds to what brings a player back, and all three are pinned by tests, down to the "
      "walk test crossing all six levels. Section three says what that loop is for, and then says the honest thing: feelings cannot "
      "be checked by a headless test. Six goals are human decision pending; the seventh left with the staff. shuai-z has played every level and "
      "recorded no problem, but no verdict on any goal, and no muted playtest.")
board("G05", "M-09: a hit takes the gear before a heart", "§4 Core mechanics · M-09", 111,
      "TESTED · checks.tscn, test_rudy_pin, invulnerable_tint_checks", "observed",
      "Rule → gear first → owner → check (explanation)",
      [("Rule", "Knocked back at (350, 400) px/s; no control for 0.35 s; invulnerable for 1.2 s, flashing."),
       ("Gear first", "With the sword: it flies off, no heart lost. Without: one heart."),
       ("One owner", "rudy.gd writes hearts and gear; a hit reaches them only through take_hit()."),
       ("Checked", "checks.tscn: what a hit does; test_rudy_pin T9: 21 ticks of HURT; the flash: invulnerable_tint_checks at 30, 60, 144 fps.")],
      [("A hit knocks", 0), ("With the sword", 1), ("One script owns", 2), ("what a hit does", 3)],
      "Section four is the mechanics, each with a rule, its edges and a status. M nine carries pillar three. A hit knocks Rudy "
      "back, takes control for point three five seconds, and makes him invulnerable for one point two seconds, flashing. With the "
      "sword, the sword flies off and no heart is lost. One script owns his hearts and gear, Rudy's own, and a hit reaches them "
      "only through take hit. Checks dot T S C N tests what a hit does, the pin test its point three five seconds, and the flash "
      "has its own check at three frame rates.", layout="flow")
board("G06", "S-05: the boss is tested; its fairness is not", "§5 Systems · S-04 enemies, S-05 the boss", 125,
      "TESTED (VS1–VS16, BB1) · HUMAN DECISION PENDING (fair, readable)", "comparison",
      "The boss, split into what is checked and what is judged (explanation)",
      [("A read-only state", "The mushroom, scorpion, archer, shield guard and Voss; the goblins and the beetle by whether they are defeated."),
       ("Built, and tested", "Voss: 24 health, three phases, 2 a cut, only while he kneels (VS1–VS16, BB1)."),
       ("In play", "Level 6 won in 184.03 s, then 69.75 s; how is not recorded."),
       ("Pending", "Whether the fight is fair and readable.")],
      [("Most enemies", 0), ("Aldric Voss", 1), ("shuai-z has beaten", 2), ("Whether the fight", 3)],
      "Section five is the systems. Most enemies have a read-only state that tests read instead of their insides; the goblins "
      "and the beetle are read by whether they are defeated. The boss is the clearest split in the document. Aldric Voss: twenty-four health, three phases, two damage a "
      "cut, and only while he kneels. Sixteen checks pin that. shuai-z has beaten him in play; how was not recorded. Whether the fight "
      "is fair and readable is still marked pending.")
board("G07", "S-07: the save rules came before the code", "§5 Systems · S-07 saving", 152,
      "TESTED · the save suites · quit and relaunch checked by hand", "observed",
      "S1–S10 were committed in the brief (799317c2) before the save module (d8074a21)",
      [("Version first", "A newer file is never overwritten (test_save_newer)."),
       ("Validate, then change", "A bad file changes nothing; a warning, and the game stays playable (test_save_read, 20)."),
       ("Temporary file, then rename", "A failed write leaves the old file as it was (test_save_write, test_save_unwritable)."),
       ("Tests never save for real", "In code, by HOME, and the real folder listed before and after (RF1–RF4, GD1–GD4).")],
      [("Read the version", 0), ("Validate the whole", 1), ("Write to a temporary", 2), ("a test never", 3)],
      "Saving is where the document is strictest, and the order matters. The rules, S one to S ten, were committed in the brief "
      "before any save code existed. Read the version before any other field, so a newer file is never overwritten. Validate "
      "the whole file before anything changes. Write to a temporary file, then rename. And a test never touches the player's "
      "real save. Each rule has its own test; quitting and relaunching was checked by hand.")
gameplay("G08", [
    seg("gdd-01", 0, 152, label="A FRESH HOME · THE TITLE: NEW JOURNEY, QUIT"),
    seg("gdd-01", 152, 520, label="LEVEL 1 · THE WALK TEST'S OWN ROUTE"),
    seg("gdd-01", 900, 1200, label="CUT · LEVEL 1'S CIRCLE AND CARD: THE SAVE IS WRITTEN (S7)"),
    seg("gdd-01", 2380, 2560, label="CUT · LEVEL 2'S CARD", stand_in=True),
    seg("gdd-02", 0, 196, label="CUT · RELAUNCHED ON THE SAME HOME: CONTINUE"),
    seg("gdd-02", 196, 300, label="CONTINUE → LEVEL 3, THE FIRST LEVEL WITH NO BEST TIME", stand_in=True)],
  "gdd-01, a fresh HOME: the title shows New journey and Quit only (tick 2); Enter at 152; Level 1 by the walk test's route; "
  "the hit at tick 484 takes the sword (gear 1 → 0, hearts stay 3); the circle at 938 and the card at 1079: 'Time 13.07 s · "
  "Best 13.07 s · New best'; Level 2's card at 2410: 'Time 15.77 s · Best 15.77 s · New best'. "
  "gdd-02, relaunched on that HOME: New journey, Continue, Quit; ↓ at 152, Enter on Continue at 193 → giant_wood at 196.",
  "A fresh home folder, scripted input: the title offers only New journey and Quit. Level one, by the walk test's route; a "
  "hit takes the sword, not a heart. At the circle, the card: time, best, new best. The save is written. Level two, the same. "
  "Then the game is closed and launched again on that folder. The title now offers Continue, which starts the first level "
  "with no best time: level three.")
board("G09", "S-09: why a state machine", "§5 Systems · S-09, the Module 14 choice", 129,
      "TESTED (R1–R15, 57 assertions) · AUDITED · PLAYED by shuai-z", "observed",
      "BURIED → EMERGING → CHASING → BURROWING, or DEFEATED: one read-only state",
      [("Why this technique", "The smallest structure that names its decisions"),
       ("Hysteresis", "Wakes within 250 px, loses Rudy beyond 450 px (R6)"),
       ("Territory", "300 px each side, after shuai-z's stacking playtest (R15)"),
       ("What tests read", "state, read-only; no test calls _decide() or sets it")],
      [("Why a state machine", 0), ("It wakes inside", 1), ("Its territory", 2), ("Tests read", 3)],
      "The Module fourteen choice, game A I, is S nine: the sand scorpion's state machine, carried over from assignment nine and "
      "finished here. Why a state machine? It is the smallest structure that names its decisions: five states, every transition "
      "in one function. It wakes inside two hundred and fifty pixels and gives up only beyond four hundred and fifty, so the band "
      "between cannot flicker. Its territory came from shuai-z's own playtest, where scorpions stacked up. Tests read its state "
      "and never set it.", layout="flow")
gameplay("G10", [
    seg("gdd-02", 1000, 1720, label="LEVEL 3, THE DESERT HALF · F3: THE SCORPIONS' DEBUG VIEW", stand_in=True),
    seg("gdd-02", 1500, 1640, speed=0.5, label="REPLAY ½× · OUT 76/76 TICKS: A BURROWS AT ITS EDGE", stand_in=True)],
  "gdd-02 after Continue, from tick 1000: F3 at 1137 turns the debug view on. Scorpion A wakes at tick 1274 with Rudy 241.7 px "
  "away and chases from 1298; he backs off and A waits at its territory's edge, x 8660, still CHASING with him 358.0 px away "
  "(1367); he walks left from 1517 and lets go at 1533, 473.7 px away; A burrows at 1606, out 76/76, with him 506.3 px away, "
  "and is BURIED at 1630 at x 8660. Then a ½× replay of ticks 1500–1639, every tick.",
  "Here it is in play, F three's view on. Rudy walks in; inside two-fifty it wakes and chases. He backs off, and it stops at "
  "its territory's edge, still chasing. Past four-fifty it counts seventy-six ticks, then gives up. Again at half speed, "
  "every tick: the count runs out, and it burrows.")
figure("G11", "The audit, and the judgment no check can make", "MEASURED, ASSERTS NOTHING · JUDGED BY SHUAI-Z: FAIR", "comparison",
       "audit-chart.png", "",
       [("120–240 px", "never fell"), ("60–110 px", "in on the 2nd hit"), ("10–50 px", "in on the 1st hit"), ("Q-10, 2026-12-20", "fair, no change")],
       [("Further back", 0), ("from sixty", 1), ("from fifty", 2), ("Is that fair", 3)],
       "Assignment nine's rules stop at the touch: a scorpion's touch costs a hit. What happens next was never specified, so run "
       "one audited it, measuring and asserting nothing. With Rudy standing between scorpion D and the gap, from fifty pixels or "
       "closer the first hit knocks him in; from sixty to a hundred and ten, the second. Further back, he never fell. Is that "
       "fair? No check can say. shuai-z played it and answered: I think it is fair, so it does not need changing.",
       "Chart drawn by tools/make_stills.py from the audit's record (19eab4c1, Run 1's handoff); the quote is GDD.md line 161 (S-09); Q-10 is line 436, shown above.",
       line=436)
gameplay("G12", [
    seg("gdd-03", 1120, 1690, label="LEVEL 3 · NO INPUT FROM THE LANDING ON", stand_in=True),
    seg("gdd-03", 1456, 1540, speed=0.25, label="REPLAY ¼× · 22 PX FROM THE GAP, WITH THE SWORD: D'S FIRST HIT", stand_in=True)],
  "gdd-03: the route through the desert half from tick 1120; D wakes at 1420; Rudy lands at x 11714.2 (tick 1467) with the "
  "sword, and the driver presses nothing more; he slides to x 11737.6, 22.4 px from the gap at 11760, and stands there from "
  "1472. D's hit at 1488 takes the sword (hearts stay "
  "3); he falls at 1519 (hearts 3 → 2) and gets up at the waystone, x 5720, at 1555; D is BURIED again at x 11510. Then a "
  "¼× replay of ticks 1456–1539, each tick shown twice.",
  "The same place in level three, with the sword. Rudy lands just short of the gap, slides to twenty-two pixels from it, "
  "and stands still. D's hit, the fall, the waystone. Again at quarter speed: the first hit takes the sword and knocks him in. "
  "One heart, for the fall.")
figure("G13", "Six levels built; their art is stand-ins", "TESTED · STAND-IN ART · PENDING (length)",
       "comparison", "world-sheet.jpg", "",
       [("Walk test", "LW0–LW5, all six levels"), ("Scripted routes", "12.2 to 58.5 s"), ("Levels 2–6 art", "81 stand-ins, drawn in code"),
        ("Pending", "too short? does the order teach?")],
       [("The walk test", 0), ("scripted routes take", 1), ("stand-in drawn", 2), ("Too short", 3)],
       "Sections six and seven are the levels and the world: six regions, each bringing one or two new ideas. Levels two to six "
       "were built one after another, each in a session of its own. The walk test crosses every one from its opening to its "
       "circle with no death. Every new image in levels two to six is a stand-in drawn by Claude's code. And the scripted routes take twelve to fifty-nine seconds, against v "
       "two's two to four minutes. Too short? That is marked pending.",
       "GDD.md figures 2–8 (in-engine captures at 293869eb, scripted placement), composed by tools/make_stills.py; GDD.md line 179, verbatim.",
       line=179)
board("G14", "The story shows only in play", "§8 Narrative · §9 Characters", 236,
      "IMPLEMENTED · PROPOSED · PENDING: does the story read?", "comparison",
      "Figure 9 · Rudy: reference and game frames; generated art (Assignment 2), from v2",
      [("In the game", "Rudy and his moves, tested; Voss in stand-in art"),
       ("Proposed, or pending", "14 story cards, villagers: section 13. Reads without them?")],
      [("Rudy is built", 0), ("The four villagers", 1)],
      "Sections eight and nine are the most candid in the document. In v two the story was told by fourteen story cards. None is "
      "in the game, so the story shows only in play: the castle on the horizon, the ash, the crossing, Voss's banners. Rudy is "
      "built, every move tested. The four villagers are not; a player meets none of them. Whether the story reads at all without "
      "the cards is marked pending.", layout="image", image="rudy.jpg")
board("G15", "Readability: the contrast check was not run", "§10 Art direction", 268,
      "IMPLEMENTED (81 stand-ins) · HUMAN DECISION PENDING (contrast)", "pending",
      "Figure 2 · Level 2, in-engine capture at 293869eb; stand-ins drawn in code",
      [("Generated art (Assignment 2)", "Level 1, Rudy, the goblin, the hearts, the props"),
       ("Drawn in code", "81 stand-ins, Levels 2–6 (Claude); A9's polygon scorpion")],
      [("Level one and Rudy", 0), ("eighty-one stand-ins", 1)],
      "Section ten keeps generated art and stand-ins apart. Level one and Rudy are generated art from assignment two. Levels two to six "
      "are eighty-one stand-ins drawn by Claude's code, none of them model output. v two promised a contrast check on Rudy's "
      "outline against each generated layer. None exists for those levels, and the check has not been run on the stand-ins. "
      "Run it on them, or judge them by eye: that is pending. No warning relies on hue alone.", layout="image", image="level-2.jpg")
board("G16", "Every sound has a visual twin", "§11 Sound and music", 301,
      "TESTED (seven sounds) · THIS FILM IS MUTED, BY SHUAI-Z'S DECISION", "observed",
      "Sound decides nothing: Sfx.play(id) comes after the state change (explanation)",
      [("Seven sounds", "Assignment 2's six and SFX-HEAL (Revision 22); a route played muted runs tick for tick the same (checks.tscn)."),
       ("Their twins", "The rising pose, the squashed frame, the flash, the sword form, the swing, the rising light, the pack taken."),
       ("This film", "Muted: you see only the twins. Watching a muted film is not a muted playtest of PX-02.")],
      [("Seven sound effects", 0), ("seeing only the twins", 1), ("not a muted playtest", 2)],
      "Section eleven makes a promise that suits this film: every sound has a visual twin, so the game reads with the sound off. "
      "Seven sound effects are built and tested, the heal is the newest, and a check plays a route muted and gets the same game, "
      "tick for tick. This film is muted, by shuai-z's decision, so you have been seeing only the twins. But watching a muted "
      "film is not a muted playtest. That one is still owed.")
board("G17", "F-11: a label that went out of date", "§12 Feature list · §13 Out of scope", 344,
      "COMPARISON · GDD v3 says proposed; a later commit wrote the report", "comparison",
      "Reconciled here, not edited in the GDD (explanation)",
      [("The list", "Of v2's 11 musts, ten are in the game; everything not built moved to section 13, all proposed."),
       ("Out of date in v3", "F-11, proposed: “TEST-REPORT.md and the clean clone of a10 are not written yet” (lines 344, 354); line 390: “PERFORMANCE.md will compare”."),
       ("Since then", "ef6fbf88 wrote TEST-REPORT.md and PERFORMANCE.md; the clean-clone rehearsal at aedfd87d passed after one fix. The clean clone of a10 waits for the tag."),
       ("Not fixed here", "The film reports the difference to shuai-z; it does not edit the GDD.")],
      [("Section twelve", 0), ("F eleven", 1), ("A later commit", 2), ("rather than", 3)],
      "Section twelve lists the features, and section thirteen holds everything not built, all of it proposed: the staff, "
      "climbing, the villagers, a Web build. Some rows have gone out of date. F eleven, the test report, is marked proposed; it "
      "was labelled before the report existed. A later commit wrote it, and a clean-clone rehearsal passed after one fix. The "
      "frame-budget row still promises a performance report that the same commit wrote. The clean clone of the final tag waits "
      "for the tag itself. The film reports these differences rather than quietly editing the document.")
figure("G18", "Export: source-ready, with its evidence", "IMPLEMENTED · SOURCE-READY", "implemented",
       "export-evidence.png", "",
       [("Preset", "Web; tests, previews out"), ("Pack", "exit 0 · 447 entries"), ("Release", "exit 1 · no template"),
        ("Unverified", "anything in a browser")],
       [("one committed Web preset", 0), ("The pack export", 1), ("The release export", 2), ("nothing has run", 3)],
       "Section fourteen is the export, and the claim is source-ready, not export-ready. The evidence: one committed Web preset, "
       "with the tests and previews excluded and thread support off. The pack export needs no templates, exits zero, and its "
       "listing of four hundred and forty-seven entries has nothing from tests or previews. The release export exits one: no "
       "export template found at the expected path. shuai-z chose not to download them, so nothing has run in a browser.",
       "Reconstructed view of game/export_presets.cfg and evidence/clean-clone-aedfd87d/logs-export-rerun/ (tools/make_stills.py); GDD.md line 387, verbatim.",
       line=387)
board("G19", "Risks and open questions, as they stand", "§15 Risks · §16 Open questions", 421,
      "R-01, R-02 (SCOPE) PENDING · R-03 OPEN · Q-10, Q-11 ANSWERED", "comparison",
      "Each row's status, as GDD v3 records it",
      [("R-01, the art", "Stand-ins first, so play never waited for art. Ship them or replace them: pending."),
       ("R-02, the scope", "Six levels built, the cut order never used. The scope as a whole: pending."),
       ("R-03, the Web", "Open: nothing has run in a browser; the claim is source-ready."),
       ("Answered", "Q-10: the audit's knock is fair, no change. Q-11: SFX-HEAL on ElevenLabs' free plan.")],
      [("Art:", 0), ("Scope:", 1), ("The Web export", 2), ("two questions", 3)],
      "Section fifteen keeps three risks. Art: the stand-ins meant play never waited for it, and whether to ship them is pending. "
      "Scope: all six levels were built, and the cut order was never used; the scope as a whole is still shuai-z's call. The Web "
      "export stays open. In section sixteen, two questions were answered by shuai-z on December twentieth: the audit's knock into "
      "the gap is fair, and the heal sound was made on ElevenLabs' free plan.")

# ── the pitch ledger ────────────────────────────────────────────────────────
figure("L01", "The pitch ledger, items 1–6", "COMPARISON · PREDICTED BEFORE THE FIRST RUN vs OUTCOME", "comparison",
       "ledger-1.png", "README.md's ledger; the “will exist” text word for word from the Assignment 8 pitch",
       [("Levels 2, 3", "changed, as predicted"), ("Levels 4, 5", "dropped → changed"), ("Level 6", "dropped → delivered"),
        ("New moves", "dropped → changed (block)")],
       [("Levels two and three", 0), ("Levels four, five and six", 1), ("Level six counts", 2), ("Rudy's new moves", 3)],
       "Now the pitch ledger: the twelve things the assignment eight pitch said would exist, word for word. Before the first run, "
       "the brief predicted the outcome of each. Levels two and three, predicted changed, are changed. Levels four, five and six "
       "were predicted dropped; all three were built, one at a time, after two and three were done. Level six counts as "
       "delivered: every part the pitch named is in it. Rudy's new moves: only the block.",
       "README.md, “The pitch ledger” (copied to this film's evidence/readme-pitch-ledger.md); predictions: CHANGE-BRIEF.md section 5 (799317c2). Drawn by tools/make_stills.py.")
figure("L02", "Items 7–12, and the changes from v2", "COMPARISON · 2/5/5 PREDICTED → 3/8/1", "comparison",
       "ledger-2.png", "README.md's ledger; the “will exist” text word for word from the Assignment 8 pitch",
       [("Villagers", "dropped"), ("Menus, saving, export", "changed"), ("The scorpion", "delivered"), ("Item 12", "clean clone after the tag")],
       [("The villagers", 0), ("The menus", 1), ("The scorpion is", 2), ("Item twelve", 3)],
       "Items seven to twelve. The villagers were the first thing the pitch's own cut order removed: dropped. The menus, saving "
       "and the export changed, each with a reason in FRICTIONAL. The scorpion is delivered. Item twelve, the report a stranger "
       "can rerun, is claimed delivered; its final clean clone waits for the tag. Predicted: two delivered, five changed, five "
       "dropped. Outcome: three, eight, one. The G D D's last table, changes from v two, lists each change and who decided it.",
       "README.md, “The pitch ledger”; GDD.md, “Changes from v2”. Drawn by tools/make_stills.py.")

# ── verdict, your turn, outro ───────────────────────────────────────────────
B.append({"beat_id": "BVD1", "act": "verdict — what the checks prove, and what they don't", "components": ["tests"], "lead_silence_s": 0.4,
  "narration_text": "Verdict. What the checks prove: on a clean-clone rehearsal of the same game, every suite exits zero at "
                    "its count, after one fix to how the exports are run, and the walk test crosses all six levels with no death, three times, the same ticks each time. So "
                    "every row labelled tested holds for the cases its named check tries. What they don't prove: that the game "
                    "is fun, that the tells read with the sound off, that the stand-ins have enough contrast, that the boss is fair, or that "
                    "it runs in a browser. One "
                    "person has played it start to finish, and that person is shuai-z. The footage in this film is scripted, not "
                    "a playtest.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "What the checks prove, and what they don't",
    "artifactLines": ["Proved: on the clean-clone rehearsal at aedfd87d (game/ unchanged since 5da58145), every suite exits 0 at its count, no SCRIPT ERROR, after one fix: a failed release export had left a lock file that tripped RF3, so the exports now run under the scratch HOME. The walk test crosses all six levels with no death, three runs, the same COUNTED ticks.",
                      "So each row labelled tested holds in the cases its named check tries. The audit measures and asserts nothing.",
                      "Not proved: fun; that the tells read with the sound off (PX-02, no muted playtest); the stand-ins' contrast (not checked); that Voss is fair; anything in a browser (no templates, no build).",
                      "Played start to finish by one person, shuai-z (2026-12-20). This film's footage is scripted input on an isolated copy, not a playtest."]}}}})
B.append({"beat_id": "BVD2", "act": "verdict — plausibility, problem formulation, tool orchestration", "components": [],
  "narration_text": "Three of the supervisory capacities, each with a moment. Plausibility auditing: in level two every health "
                    "pack test passed, and the rule matched the G D D. In play, at full hearts, shuai-z touched it, nothing "
                    "happened, and reported a bug: I can't drink it; there is no way to interact. The rule was right and the "
                    "experience wrong, so revision eight added a shake and Hearts full. Problem formulation: the save rules were "
                    "committed before the save code. Tool orchestration: eight scoped Claude runs, each from the last handoff, "
                    "with shuai-z approving each plan and making each commit; the first six in the order the brief set, then "
                    "one session per level, one at a time, then two more runs.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "PA · PF · TO",
    "artifactLines": ["PA, Plausibility Auditing: Level 2's health pack passed every test; in play at full hearts shuai-z reported “我喝不了，没有办法交互” (“I can't drink it; there is no way to interact”). Revision 8: a shake and “Hearts full”, no rule changed (87f8af90).",
                      "PF, Problem Formulation: S1–S10, the save rules, committed in the brief (799317c2) before the save module (d8074a21).",
                      "TO, Tool Orchestration: eight scoped claude -p runs (19eab4c1 to 5da58145), each from HANDOFF.md, its plan approved and its commit made by shuai-z. Runs 1–6 in the order the brief set; then one session per level, one at a time (Revision 10, 495c6916), the main session checking each merge on a clean copy (the three of 19 December together, at a7994213, just after they were merged); Runs 7 and 8 after Level 6 (Revisions 21, 22).",
                      "All three as FRICTIONAL.md records them; shuai-z's words quoted from its committed records, with Claude's translation."]}}}})
B.append({"beat_id": "BVD3", "act": "verdict — judgment, integration, who made what", "components": [],
  "narration_text": "Interpretive judgment: the audit measured the knock into the gap, and only a person could call it fair. "
                    "shuai-z did, after playing it. Executive integration: the scope moved under one game, two levels first, "
                    "then three more one at a time, the desert folded into level three, the shield brought back, one new sound, "
                    "and every earlier layer rerun at every gate. Who made what: shuai-z made the decisions, chose among Claude's "
                    "proposals, played, judged and approved, and generated the heal sound. Claude Code proposed most values and "
                    "designs, drafted the brief's revisions and the G D D, wrote the code and tests, and made this film.",
  "shot": {"type": "REMOTION", "lane": "card", "remotion": {"pattern": "ClaudeVerdictArtifact", "props": {
    "artifactTitle": TITLE, "artifactHeading": "IJ · EI · who made what · revision",
    "artifactLines": ["IJ, Interpretive Judgment: the audit (19eab4c1) measured the knock into the gap; shuai-z, after playing it: “我觉得公平，就不用改了” (“I think it is fair, so it does not need changing”), aedfd87d.",
                      "EI, Executive Integration: Levels 2 and 3 first, then 4–6 one at a time; the desert into Level 3 (c9dee6b3); the shield back (a7994213); one new sound (5da58145); every layer rerun at every gate. Ledger 2/5/5 → 3/8/1.",
                      "shuai-z: decisions D1–D6, choices among Claude's options, every revision accepted; play, human checks, judgments; the heal sound's takes; the shaders (Assignment 5); commits. Claude Code (Opus 5.5): proposed values and designs, brief revisions, GDD v3 draft, code, tests, stand-ins; this film (scripted captures; Liam, Kokoro am_onyx; muted by shuai-z's decision).",
                      f"Shown: walker-rudy assignment-10 at {REV}; game/, teach/, scripts/ unchanged since {GAME_REV[:7]}. GDD.md v3, sha256 {GDD_SHA[:12]}…. Godot 4.7.2, GL Compatibility."]}}}})
B.append({"beat_id": "BHTF", "act": "your turn", "components": [],
  "narration_text": "Your turn. Here's the prompt; read it with me. Read section three's P X two, warned in time, and section "
                    "eleven. Don't change the game. Help me rewrite P X two as a hypothesis I can test with the sound off: one "
                    "tell, what a player should do, and within how long. Then tell me how to record a muted playtest that could "
                    "prove it wrong, which existing check pins that tell's timing, and what that check cannot tell me. Liam, in "
                    "for Bear.",
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeComposerAsk", "props": {
    "greeting": "Your turn.", "topic": TOPIC, "segment": TITLE,
    "command": "Read GDD.md section 3 (PX-02, “warned in time”) and section 11. Don't change the game. Help me rewrite PX-02 as a "
               "hypothesis I can test with the sound off: one tell, what a player should do, and within how many ticks. Then tell me "
               "how to record a muted playtest that could prove it wrong, which existing check pins that tell's timing, and what "
               "that check cannot tell me.",
    "runningText": "paste this into your own Claude session…", "folderLabel": "@NikBearBrown", "modelLabel": "Opus 5.5", "effortLabel": "High"}}}})
B.append({"beat_id": "BOUT", "act": "outro", "components": [], "kind": "outro_voice",
  "role_note": "OUTRO-LOCK: exact title, @NikBearBrown, slug-seeded mascot, no subline; spoken, never scored; 1.0 s tail.",
  "narration_text": f"{TITLE} At Nik Bear Brown.", "tail_s": 1.0,
  "shot": {"type": "REMOTION", "lane": "bookend", "remotion": {"pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG}}}})

SEGMENT = {"B00": "open", "B01": "open", "G": "gdd", "L": "ledger", "BV": "close", "BH": "close", "BO": "close"}
for b in B:
    b.setdefault("voice", "am_onyx")
    b.setdefault("engine", "kokoro")
    bid = b["beat_id"]
    b["segment"] = SEGMENT.get(bid) or SEGMENT.get(bid[:2]) or SEGMENT[bid[0]]

assert len({b["beat_id"] for b in B}) == len(B)
sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "register": "Teardown",
    "audience": "Claude", "brand": "claude-liam", "persona": "Liam (in for Bear)", "voice": "am_onyx", "engine": "kokoro",
    "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "greeting": "Kumusta, Liam",
    "folderLabel": "@NikBearBrown", "in_for_bear": True, "pronounce": {"Kumusta": "kuːmˈuːstə"}, "aspect_ratio": "16:9", "fps": 30,
    "skill": "godot-gdd (walker modifier)", "student": "shuai-z", "audio": "narration only: no game audio, no music (shuai-z's decision, 2026-12-20: 影片静音)",
    "gdd": {"path": "assignment-10/GDD.md", "version": "v3", "sha256": GDD_SHA, "describes": "293869eb"},
    "game": {"name": "walker-rudy (assignment-10: game/)", "revision": FULL_REV, "short_revision": REV, "game_unchanged_since": GAME_REV,
             "engine": "4.7.2.stable.official.ed1daf0bf", "folders": ["assignment-10/game"]}},
    "beats": B}
(REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
print(f"wrote beat_sheet.json: {len(B)} beats, {sum(len(b['narration_text'].split()) for b in B)} words")
for b in B:
    print(f"{b['beat_id']:5} {b['segment']:7} {b.get('design_status', ''):12} {len(b['narration_text'].split()):4}")
