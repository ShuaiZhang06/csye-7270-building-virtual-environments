#!/usr/bin/env python3
"""Write gdd-evidence.json, the ledger ./art godot-gdd --check reads: the GDD's hash, every `## ` section with the beats
that explain it, every excerpt shown on screen (cut from GDD.md by line number), and every evidence file in this reel
with its SHA-256, how it was made and what it supports.

    python3 tools/make_evidence.py        # after make_sheet.py and make_stills.py

The captures' MP4s are not listed: they stay out of git, so a clone could not check them. Their hashes are in
CAPTURE.md; the run logs that every on-screen state, tick and distance is read from are listed here.

Written by Claude Code (Claude Opus 5.5) for Film 2 at shuai-z's request, 2026-12-20.
"""
import hashlib, json
from common import REEL, GDD, GDD_SHA, REV, GAME_REV

sheet = json.loads((REEL / "beat_sheet.json").read_text())
beats = {b["beat_id"]: b for b in sheet["beats"]}
assert hashlib.sha256(GDD.read_bytes()).hexdigest() == GDD_SHA
lines = GDD.read_text().splitlines()

SECTIONS = {
    "0. Metadata": ["G01"],
    "Vision: the game in brief": ["G02"],
    "1. Design pillars": ["G03"],
    "2. Core gameplay loop": ["G04"],
    "3. Player experience goals": ["G04", "BHTF"],
    "4. Core mechanics": ["G05"],
    "5. Systems": ["G06", "G07", "G08", "G09", "G10", "G11", "G12"],
    "6. Progression": ["G13"],
    "7. World and environment": ["G13"],
    "8. Narrative": ["G14"],
    "9. Characters": ["G14"],
    "10. Art direction": ["G15"],
    "11. Sound and music": ["G16"],
    "12. Feature list": ["G17"],
    "13. Out of scope": ["G17", "G02"],
    "14. Technical requirements": ["G18"],
    "15. Risks": ["G19"],
    "16. Open questions": ["G19", "G11"],
    "Changes from v2": ["L02"],
    "Sources and who did what": ["BVD3"],
}
headings = [l[3:].strip() for l in lines if l.startswith("## ")]
assert sorted(SECTIONS) == sorted(headings), set(SECTIONS) ^ set(headings)

excerpts = []
for b in sheet["beats"]:
    if "gdd_excerpt" not in b:
        assert not b["shot"].get("remotion", {}).get("props", {}).get("excerpt"), b["beat_id"]
        continue
    a, z = b["gdd_excerpt"]["start_line"], b["gdd_excerpt"]["end_line"]
    text = "\n".join(lines[a - 1:z])
    assert b["shot"]["remotion"]["props"]["excerpt"] == text, b["beat_id"]
    # the section the excerpt sits in
    sec = [h for n, h in ((i + 1, l[3:].strip()) for i, l in enumerate(lines) if l.startswith("## ")) if n < a][-1]
    assert b["beat_id"] in SECTIONS[sec], (b["beat_id"], sec)
    excerpts.append({"beat_id": b["beat_id"], "start_line": a, "end_line": z, "section": sec, "text": text})

CAP = ("Godot 4.7.2 Movie Maker (--write-movie, --fixed-fps 60, 3840x2160) on an isolated copy of game/ at "
       f"{REV} (unchanged since {GAME_REV}) outside the repository, with its own HOME; input only key events from "
       "capture/film_driver.gd; frozen.py and compare.py passed (every frame, tick and key line equal to the headless dry run)")
DRY = "the same take run headless first (capture/takes.sh); compare.py requires the window run to match it line for line"
EV = [
    ("capture/gdd-01-run.log", CAP, "G08: the title without Continue on a fresh HOME; Level 1 by the walk test's route; the hit at tick 484 "
     "taking the sword (hearts stay 3); both end cards ('Time 13.07 s · Best 13.07 s · New best', 'Time 15.77 s · Best 15.77 s · New best')"),
    ("capture/gdd-02-run.log", CAP, "G08: Continue on the relaunch and Level 3 at tick 196; G10: Scorpion A wakes at 241.7 px (1274), "
     "chases (1298), waits at its edge x 8660 (1367), burrows out 76/76 (1606), BURIED at 8660 (1630)"),
    ("capture/gdd-03-run.log", CAP, "G11 marker and G12: Rudy lands at x 11714.2, 46 px from the gap, with the sword (1467); D's hit "
     "takes the sword (1488); the fall, hearts 3 → 2 (1519); back at the waystone x 5720 (1555)"),
    ("capture/gdd-01-dry.log", DRY, "the reference gdd-01-run.log was compared with"),
    ("capture/gdd-02-dry.log", DRY, "the reference gdd-02-run.log was compared with"),
    ("capture/gdd-03-dry.log", DRY, "the reference gdd-03-run.log was compared with"),
    ("capture/film_driver.gd", "the capture's autoload, written by Claude Code; it sends key events only (both codes) and logs state",
     "that the footage is scripted input, not a playtest, and what each take pressed and when"),
    ("capture/takes.sh", "the capture script: dry run, then up to three window attempts, the save restored before each",
     "how the takes were recorded and voided; that the real save was never used"),
    ("capture/compare.py", "line-by-line comparison of a window run's log with its dry run", "that each window take matches its dry run"),
    ("capture/frozen.py", "checks every repeated image in take.avi against the log's drawn state", "that no frame was dropped or frozen while the state changed"),
    ("capture/game-project.godot.diff", "diff of the isolated copy's project.godot from game/project.godot",
     "the only change to the copy: the film's autoload, a 3840x2160 window and Movie Maker settings"),
    ("stills/level-2.jpg", "copied byte for byte from GDD.md figure 2 (figures/level-2.jpg)", "G15's image"),
    ("stills/rudy.jpg", "copied byte for byte from GDD.md figure 9 (figures/rudy.jpg)", "G14's image"),
    ("stills/world-sheet.jpg", "composed by tools/make_stills.py from GDD.md figures 2-8, unaltered but scaled",
     "G13: six levels built, Levels 2-6 in stand-in art drawn by Claude's code"),
    ("stills/audit-chart.png", "drawn by tools/make_stills.py from the audit's record (evidence/audit-run1-what-it-measured.md)",
     "G11: from 10-50 px the first hit knocks Rudy into the gap, from 60-110 px the second, from 120-240 px never; Q-10's answer"),
    ("stills/export-evidence.png", "reconstructed view drawn by tools/make_stills.py from the files in evidence/ it names",
     "G18: the Web preset, the pack export (exit 0, 447 entries, none under tests/ or previews/), the release export's error"),
    ("stills/ledger-1.png", "drawn by tools/make_stills.py from evidence/readme-pitch-ledger.md and CHANGE-BRIEF.md section 5",
     "L01: pitch items 1-6, word for word, predicted and outcome"),
    ("stills/ledger-2.png", "the same", "L02: pitch items 7-12; predicted 2/5/5, outcome 3/8/1"),
    ("evidence/audit-run1-what-it-measured.md", "extracted by tools/make_stills.py from HANDOFF.md at 19eab4c1, TEST-REPORT.md and GDD.md, each phrase asserted",
     "G11: what the audit measured, and that it asserts nothing"),
    ("evidence/readme-pitch-ledger.md", "README.md's section 'The pitch ledger', copied by tools/make_stills.py", "L01, L02"),
    ("evidence/export_presets.cfg", "game/export_presets.cfg, copied", "G18: one Web preset, tests/* and previews/* excluded, thread support off"),
    ("evidence/export_pack.log", "copied from evidence/clean-clone-aedfd87d/logs-export-rerun/ (the rehearsal clone at aedfd87d)", "G18: the pack export exits 0"),
    ("evidence/pack_listing.txt", "the same", "G18: 447 entries, none under tests/ or previews/"),
    ("evidence/pack_sha.txt", "the same", "G18: the pack's size and SHA-256"),
    ("evidence/export_release.log", "the same", "G18: the release export exits 1 with no export template found"),
]
evidence = []
for path, method, supports in EV:
    f = REEL / path
    evidence.append({"path": path, "sha256": hashlib.sha256(f.read_bytes()).hexdigest(), "bytes": f.stat().st_size,
                     "method": method, "supports": supports})

ledger = {
    "schema_version": 1,
    "document": {"path": "../../GDD.md", "sha256": GDD_SHA, "version": "v3", "describes": "293869eb",
                 "film_shows": REV, "game_unchanged_since": GAME_REV, "evidence_date": "2026-12-20"},
    "status_map": {"tested": "observed", "implemented": "implemented", "proposed": "proposed",
                   "human decision pending": "pending", "a beat that sets two or more apart": "comparison"},
    "sections": [{"heading": h, "beat_ids": SECTIONS[h]} for h in headings],
    "excerpts": excerpts,
    "evidence": evidence,
}
for h in SECTIONS.values():
    for bid in h:
        assert beats[bid]["narration_text"].strip(), bid
(REEL / "gdd-evidence.json").write_text(json.dumps(ledger, indent=1, ensure_ascii=False) + "\n")
print(f"gdd-evidence.json: {len(headings)} sections, {len(excerpts)} excerpts, {len(evidence)} evidence files")
