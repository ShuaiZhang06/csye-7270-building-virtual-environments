Copied by tools/make_stills.py from README.md at ea2b9a47, the section "The pitch ledger", unchanged.

## The pitch ledger

My Assignment 8 pitch's "will exist" list (`../assignment-8/pitch/PROJECT-BRIEF.md:123-134`), word for word, and what happened. **3 delivered, 8 changed, 1 dropped.** Each change has an entry in [FRICTIONAL.md](FRICTIONAL.md).

| # | Will exist (Assignment 8) | Outcome | Evidence or reason |
|---|---|---|---|
| 1 | Level 2, The Ashen Reach: grey goblins, the beetle, crumbling ledges, the first health pack, the miller. | changed | built (`87f8af90`; `test_level_2`, 17). No miller (item 7); one waystone and one sword stand; stand-in art |
| 2 | Level 3, Giant Wood to the dunes: mushrooms and their spores, swaying vines, quicksand, sand scorpions, the shepherd girl. | changed | built as one level (`17319a64`, `c9dee6b3`; `test_giant_wood`, 22; R1–R15). No shepherd girl; quicksand does not halve the jump (Revision 9, G2); stand-in art |
| 3 | Level 4, The port and the crossing: the first staff stands, goblin archers, climbing ropes and rigging across two ships, the baker's boy. | changed | built (`c90413de`; `test_level_4`, 25). No staff stands, no climbing (footholds and rope swings instead), no baker's boy; stand-in art |
| 4 | Level 5, The border mountains: the avalanche chase (the screen scrolls on its own at 480 px/s), shield guards in the fortress, the blacksmith. | changed | built (`ec81f74f`; `test_level_5`, 18). The avalanche is a snow wall inside the level that follows at 480 px/s, not a screen that scrolls; no blacksmith; stand-in art |
| 5 | Level 6, Ambervale, after: a short approach, then Aldric Voss in three phases (24 health; amber volleys; shards and spike lines; the floor crumbling under a sweeping beam). | delivered | `3b95fb82`; `test_level_6`, 22 (VS1–VS16); LW `level_6`. Every part named is built; its art is stand-ins drawn in code, as my pitch's cut order allowed |
| 6 | Rudy's new moves: the shield block (hold K or C), the magic staff and its bolt, climbing; each a state in his state machine, with edge tests. | changed | the block only (`a7994213`; BL1–BL12), as a state inside play, not a new mode. The staff and climbing are dropped (Revision 10, L2) |
| 7 | Golden hearts from the four villagers: with all four, Rudy has 7 hearts. | dropped | no villagers: the first thing my pitch's cut order removed |
| 8 | The six levels played in order; a title menu with New journey, Continue and a controls hint; a pause menu with Resume, Restart level and Title; the "Level complete" card showing the level's time and its villager. | changed | all as promised (LW0–LW5, `test_menu_title`, `test_menu_pause`, `test_menu_end_card`), plus Quit and a pause line of every key. The card shows the time and the best, not a villager |
| 9 | Saving to `user://`, under rules written before the code: the levels completed, each level's best time and the villagers found, tested to survive a restart. | changed | completion and best time per level (S1–S10, written in `799317c2` before the save code in `d8074a21`); the round-trip test, and my quit-and-relaunch check. No villagers |
| 10 | One enemy driven by my Assignment 9 game-AI technique, with its tests. | delivered | the sand scorpion in Level 3; R1–R15, run three times each; the audit; my play against it |
| 11 | A Web build (`export_presets.cfg`, the package's SHA-256, played in a browser) with its frame time measured on a named machine and browser; or, if it fails, the exact blocker and a macOS build. | changed | the preset, the pack listing and the release attempt; the blocker is the missing templates, which I chose not to download. No macOS build either, since it needs templates too |
| 12 | A test report a stranger can rerun from a clean clone of the final tag. | delivered | [TEST-REPORT.md](TEST-REPORT.md), and the clean clone of `a10` |
