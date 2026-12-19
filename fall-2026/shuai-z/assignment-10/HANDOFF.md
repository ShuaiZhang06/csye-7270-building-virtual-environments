# HANDOFF — Level 4, The port and the crossing (the third level session)

Claude Code (Claude Opus 5.5) wrote this at the end of the Level 4 session, on 2026-12-18. The session ran in the worktree `level-4-1fa5d7`, on branch `claude/level-4-1fa5d7`, from `495c6916` (brief Revision 10). Level 3's handoff, with the main session's check and merge of it, is in git: `git show 43055b0f:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Its sections that a later level session needs are carried forward below, with what this session learned added: "How a level session uses the contract" and "For the sound work".

**The task.** Build Level 4, The port and the crossing, id `level_4`, as a level session (brief D6; Revision 5, R5.4; Revision 7, R7.4; Revision 10). The session worked under `CHANGE-BRIEF.md` Revision 11, which it drafted before any edit. The author accepted Revision 11 on 2026-12-18, taking Claude's recommendation for each of H1–H6: "接受，开始做" ("accept, start").

**After the author's first play** (2026-12-18, under `../play-home`), two more revisions, each drafted by the session and accepted by the author before any edit for it:
- **Revision 12:** the sword at x 500, at the start, and a second sword stand, `Enemies/SwordStand`, at x 3950 by the waystone. Losing the last heart still starts the level over from its opening: that is GDD M-11, built since Level 1, which the author had taken for a bug (the session's probe, R12.1). Accepted with "接受" ("accept").
- **Revision 13:** an archer aims only from 15° above level to 75° below it; outside that it does not draw, and a Rudy who leaves it during a draw gets an arrow along the nearer edge. The author had seen arrows shot straight up into the sky. Accepted with "接受，开始做" ("accept, start").
- **Not for this session:** the author also found the dunes odd as a level of their own. The GDD's Level 3 is Giant Wood and the dunes together. A session of its own, "Level 3 as one level", was proposed for it; it stopped at its first step because Level 4 is not merged yet, and waits for that merge.

**Committed on the author's word** ("提交", "commit"), on this branch, after the author's second play. Nothing was merged, pushed or tagged.

**Where it stands:**
- **The list:** Level 4 is the last id, after the dunes. The dunes' end card now leads to it, and its own card returns to the title.
- **The walk test** passes 26 checks twice, with the same `COUNTED:` lines both times: Level 1 734, Level 2 931, Giant Wood 926, the dunes 481, Level 4 1205. There are 0 hits on every level.
- **`test_level_4`** passes its 19 checks (R11.4's 14, R12.3's SW1 and SW2, R13.3's AR11–AR13), in the scratch form and plain. Each of the 24 mutations, a1–a24, fails its named check ("`test_level_4` and its mutations", below).
- **The re-pins:** every row of R11.5 is re-pinned, with X8's constants and helper. Every other suite keeps its count; only the end card's frame count changes (1659 → 1664), by the fixture R11.5 adds.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **The art:** all 20 images are stand-ins drawn in code (Revision 7). `python3 tools/draw_stand_ins.py --check level_4` reports 20 `stand-in`.
- **Played twice.** The author played Level 4 once before Revisions 12 and 13, and reported what those revisions answer. After them the author played it again and found no problem ("玩过了，没有问题", "played it, no problem"). The mock frames in `logs/level4-mock/` show the sword at R11.2's x 2300 and no second stand: they were not redrawn.

## The start of the run

Before any edit, the session reran every test in Level 3's handoff, in its bracket and forms (`logs/level4-start/rerun/`, script `logs/level4-start/run_all.sh`):
- the three imports exited 0;
- every game test exited 0 with that handoff's counts: R13 9 PASS in 1328 frames, R14 6 PASS in 842, the menu title 9 PASS in 123, the end card 9 PASS in 1659;
- the walk test passed 21 checks twice: Level 1 734, Level 2 931, Giant Wood 926, the dunes 481;
- RF1–RF4 passed on the author's `progress.json`: 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests, `--check level_2` (11 `stand-in`) and `--check giant_wood` (13 `stand-in`) exited 0.

**Two probes**, both on throwaway copies outside the repository, before the plan (Revision 11, R11.1):
- **The suite probe** (`logs/level4-probe/suites/`, its stand-in level and route in `logs/level4-probe/stand-in-level/`) used a stand-in `level_4` after the dunes, with Level 1's goblin and Giant Wood's mushroom under `Enemies`. It failed as R10.3 predicted: LV1, LV4, TM7, R13.7, R14.4, R14.5 and EC4. **One correction:** EC3, EC5 and EC6.1–EC6.4 then did not run, because EC3 starts from the title that Enter on the dunes' card used to give.
- **The mechanics probe** (`logs/level4-probe/mechanics/`) showed, with Main, `portal.gd`, `goblin.gd` and `rudy.gd` unchanged:
  - an arrow aimed at release passes through a one-way yard and hits a Rudy who stands still;
  - a Rudy who runs from the release tick is missed, and the arrow bursts on the solid deck;
  - a subclass of `Portal` with a list of guards ignores Rudy while a guard lives, and gives COMPLETE within 5 frames once the last falls;
  - a jump from a step at y 700 lands on a one-way yard at y 560.

## Files changed

`git status --short .`, run from this folder after the final rerun and one more import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line, `logs/level4-gate/final-r13/import_after.log`). `HANDOFF.md` is listed because this file is it:
```
 M CHANGE-BRIEF.md
 M HANDOFF.md
 M game/app/levels.gd
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_levels_list.gd
 M game/tests/test_menu_end_card.gd
 M game/tests/test_menu_title.gd
 M game/tests/test_scorpion_r13_go_on.gd
 M game/tests/test_scorpion_r14_flow.gd
?? game/content/level_4/
?? game/tests/level_routes/level_4.json
?? game/tests/test_level_4.gd
?? game/tests/test_level_4.gd.uid
?? game/tests/test_level_4.tscn
?? logs/
?? tools/stand_ins/level_4.py
```
`logs/` and `../scratch-home/` are untracked, as in the main checkout, and are not for committing. Every new script has its `.uid`, and every PNG has its `.png.import`, so a fresh clone's import should create nothing outside `.godot/` (P3).

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revisions 11, 12 and 13 appended, each word for word as drafted, with its status line saying it was accepted |
| `game/app/levels.gd` | one list entry, `{"id": "level_4", "path": "res://content/level_4/level_4.tscn"}`, after `dunes` |
| `game/content/level_4/` (55 files) | the level: `level_4.tscn` (with Revision 12's sword at x 500 and `Enemies/SwordStand`); `archer.gd` (with Revision 13's aim) and `.tscn`, `arrow.gd`, `gated_portal.gd` and `.tscn`, `pirate_goblin.gd` and `.tscn`, `rope_swing.tscn`, each script with its `.uid`; `art/placeholders.json`, 20 PNGs (the stand-ins) with their `.import` files, and `art/stand_ins.json`, the driver's record |
| `tools/stand_ins/level_4.py` | Level 4's drawings: one `draw_` function per manifest row, and its own helpers |
| `game/tests/level_routes/level_4.json` | the route; Revision 12 changed only its `about` text |
| `game/tests/test_level_4.tscn`, `.gd`, `.gd.uid` | X7 (R11.3): 19 checks, R11.4's 14, R12.3's SW1 and SW2, R13.3's AR11–AR13 |
| `game/tests/scorpion_rule_test.gd` | X8: `LEVEL_4` (the scene path), `LEVEL_4_STARTS` (each archer's and pirate goblin's start), `LEVEL_4_SWORDS` (Revision 12: both swords' places), `LEVEL_4_FRESH` and `level_4_fresh()`, which also checks both swords and counts 10 nodes under `Enemies`. No line from before this session changed |
| `test_levels_list.gd`, `test_menu_title.gd`, `test_scorpion_r13_go_on.gd`, `test_scorpion_r14_flow.gd`, `test_menu_end_card.gd` | X8: the re-pins of R11.5, below |

Nothing else changed. In particular, none of these:
- `rudy.gd` or `rudy.tscn` (L2);
- Main, its camera (H3), the HUD, the goblin, `portal.gd`, the scorpion, the dunes, Level 2 or Giant Wood;
- the save module or the walk test;
- `tools/make_placeholders.py` or `tools/draw_stand_ins.py`;
- `game/shaders/`, the wrapper or `teach/`.

Level 1's goblin, portal, waystone and sword pickup, and Giant Wood's `vine_plank.gd` and `wood_ground.gd`, are used as they are.

## Level 4 as built

The layout is R11.2's table, node for node, as Revision 12 amends it: `SwordPickup` at x 500 (not 2300) and `Enemies/SwordStand` at x 3950. No node moved while the route was tuned. A playthrough on the route takes 1205 ticks in play, 20.1 s, before and after Revisions 12 and 13.

**The things**, each as R11.2 says:
- **The archer** (`archer.gd`, `class_name Archer`) extends `Goblin`. It replaces:
  - `_patrol()`, its state machine;
  - `_show_frame()`;
  - `reset()`: alive, IDLE, facing left, its arrow burst.

  The goblin's own `_touch()` and its 40 × 118 px box give the stomp; Rudy's `_swing()` defeats it as any `Goblin`. How it behaves:
  - States IDLE, DRAWING and SHOOTING, with `state` read-only (its setter pushes an error) and `ticks_in_state`.
  - Awake while Rudy is within 900 px of it in x. In IDLE and DRAWING it turns to face him.
  - After at least 72 ticks in IDLE, with Rudy in range and within its aim, it draws for 36, then shoots for 12, launching its arrow on SHOOTING's first tick. While he stays in range and within its aim, that makes one arrow every 120 ticks.
  - **Its aim** (Revision 13): the line from its bow to his chest, ahead of the bow on the side it faces, from 15° above level to 75° below it (`AIM_UP_DEG`, `AIM_DOWN_DEG`; `_aim_angle()`, `_in_cone()`). Outside it no draw starts; it waits in IDLE, still facing him. If he leaves it during a draw, the arrow leaves along the nearer edge. A shot inside it is computed exactly as before (`(chest - from).normalized()`), so AR3's line still passes 0.000 px from his chest.
- **The arrow** (`arrow.gd`, `class_name Arrow`) is the archer's child `Arrow`, `top_level`.
  - It appears at the bow, 30 px in front of the archer and 72 px above its feet, aimed at Rudy's chest (64 px above his feet) as he is on that tick, held within the archer's aim. It stays still that tick, then flies 9 px a tick along that line, turned to it, for at most 1080 px.
  - Each tick it asks the physics space (layers 1 and 2) with its 24 × 12 box. It skips a one-way shape: `shape_find_owner()` and `shape_owner_get_owner()` give the `CollisionShape2D`, whose `one_way_collision` says which it is (R11.1). It bursts on solid terrain, on a Rudy who can be touched (then `take_hit()`), or at 1080 px.
  - It is on no physics layer and is not a `Goblin`, so Rudy's swing never finds it.
  - It bursts when its archer is hidden, 0.4 s after a defeat, as R11.2 says. (A `top_level` child is hidden with its parent: Level 3's fact 1.)
- **The gated circle** (`gated_portal.gd`, `class_name GatedPortal`) extends `Portal`. `gated_portal.tscn` has `portal.tscn`'s children, plus `LockHint` (a `Label` in `FullHint`'s style) and `Ring` (drawn by code). Its `guards` are `../Enemies/ArcherC`, `ArcherD` and `ArcherE`.
  - `unlocked` is read-only and derived on every tick: true exactly when every guard is `dead`.
  - Locked: dim (`modulate` Color(0.45, 0.45, 0.5)); a new touch shows `N archers left` (or `1 archer left`) for exactly 60 ticks, rising 24 px and fading.
  - When it unlocks: `modulate` white, and the ring spreads once over 40 ticks.
  - Unlocked: it emits `reached` once, on the first tick Rudy is in it, also if he was already standing in it.
  - Main's reset brings the guards back, so it is dim and locked again, and the hint forgets the last touch.
  - It reads whether Rudy is inside with a shape query on the Player layer each physics tick, and overrides `Portal`'s `_on_body_entered()` to do nothing, so standing in it when the last guard falls still counts.
- **The pirate goblin** (`pirate_goblin.gd`) extends `Goblin` and replaces only `_show_frame()`, as Level 2's grey goblin does.
- **The two swords** (Revision 12) are Level 1's `sword_pickup.tscn`, unchanged: the level's `SwordPickup` at x 500, 200 px right of the start, and `Enemies/SwordStand` at x 3950, 130 px right of the waystone's `SpawnPoint` (x 3820). The stand is under `Enemies`, so Main's reset after a death brings it back, as it does Level 2's health pack; Main needs nothing for it. A Rudy who already has the sword passes it and leaves it.
- **The rope swings** (`rope_swing.tscn`) are Giant Wood's `vine_plank.gd` under Level 4's rope art, at R11.2's pivots.
- **The ground** is Giant Wood's `wood_ground.gd` with Level 4's textures: solid for the wharf, gangplank, decks, crates, warehouse and cargo; one-way for the ratlines and yards.

**One difference from R11.2's numbers:** the masts' origin is (200, 1712), not R11.2's (200, 1720). `tools/make_placeholders.py` refused 1720, because an origin must lie inside the canvas, and the canvas is 1720 px high (rows 0 to 1719). The scene's offset is (−200, −1712) to match, so the masts stand 4 game px lower than R11.2's numbers say. No test reads it. Whether to note it in a dated amendment is the author's call.

### The placeholder art, then the stand-ins

The commands, in order, each with its output in `logs/level4-build/`:
1. `python3 -I tools/make_placeholders.py game/content/level_4/art/placeholders.json` exited 0 with 20 rows `written` (`01_placeholders.txt`).
2. One import (`02_import1.log`). Then `mipmaps/generate=true` went into every `.png.import` but the sky's, and a second import (`03_import2.log`). Both exited 0.
3. `--check` gave every row `placeholder` (`04_placeholders_check.txt`).
4. Every non-PNG file under `game/content/level_4/` was listed by SHA-256 (`05_nonpng_before.txt`).
5. `python3 tools/draw_stand_ins.py level_4` exited 0 (`06_draw.txt`):
```
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
level level_4: 20 rows in …/assignment-10/game/content/level_4/art
name                             texture  status          sha256
ENV-PORT-DUSK-SKY            1920 x 1080  written         29ce64906fd75ac0dd246f764cd0c2d3918a56a88694bd7ac32d0db8b751f9b4
ENV-WHARF-TILE                 448 x 676  written         1d4ca61bc6939f239692736a516e517a047486b005c38c7d13d9460c2ed1b64f
ENV-DECK-TILE                  448 x 676  written         5ac408b92e5f0b6717a444dac64953d93e9df7a9bd1f4fb63b3b602423e27840
ENV-PIRATE-DECK-TILE           448 x 676  written         24c8d7222b2269a961acaa3ea9be8ebbc768e1ff4b58ce10991259877c6cb63f
ENV-SPAR-TILE                   448 x 64  written         1d3ecb4111e0deb85c5119c7a8f4187e99595eb71b8bb36865ea792d3405634f
ENV-WAREHOUSE                 1232 x 600  written         1b518dd78b0d3cc9386722e7b9c8648cf89e7ff66543aaac9fba82f2f0283623
ENV-CRATE                      256 x 256  written         b4fb96ac394a75bae8c4b4ca0b53a6e0ca7bc63498e3b7ef5794c9a39456839d
ENV-MAST-A                    400 x 1720  written         b4ce39d80e477fe5f56e442f134f89239b5938d85b96de0bd926f03b609139a4
ENV-MAST-B                    400 x 1720  written         2e45f812a9e52c13c31c59f71e5727e546733c616ff5c7b1013a6ec6d96558c1
ENV-ROPE                        32 x 544  written         a5d2cb339dada04ea101e17dc9e6575cd9817252022ee1907520aed0ab20d7d2
ENV-ROPE-PLANK                  384 x 96  written         06596a0eab723ebbd925b4eb11e3ed93707bbb43f8d8f199fba90650dbe602fe
ENV-BOOM                       1800 x 64  written         c4a78289f5ead770c94687581e18b23fbd6c68b60384117d384fcd394f35c20e
ENEMY-ARCHER-IDLE              358 x 282  written         7e190dbd3f768d4d64d09a4e07dd71fedbda7bafefd8f70fe7214835cbd1d039
ENEMY-ARCHER-DRAW              358 x 282  written         47e3b01ffe72f71a19c31770e6d03c699dedbb6a4c7405fe46071afc5bb356d2
ENEMY-ARCHER-SHOOT             358 x 282  written         7e7139d95f43e5730a04bbb0671dd607652adf9ffcca95717dc0453c4d574e30
ENEMY-ARCHER-SQUASH            358 x 282  written         a2c3d2df87c65d2e459e9d2a2d9e109d62780fa9e85b6371401ebb22f28cef70
ENEMY-GOBLIN-PIRATE-WALK-A     358 x 282  written         b3f2f689d94464b7618e845c0b6a85f4fed276e9c4bd5343526b7001b6687042
ENEMY-GOBLIN-PIRATE-WALK-B     358 x 282  written         92eb84534876c8601dd0f244a258072dea6c126f393fa9693197ebf9049ead7f
ENEMY-GOBLIN-PIRATE-SQUASH     358 x 282  written         898a8398e2d887e986edaada3fc3bdfdba0144bd7a9af8be5208e0235ee1d717
PROP-ARROW                      112 x 32  written         67b80519f24bd0eca6809fe41c74f61f454f00129dfd12de17d8af115feaedb3
counts: 20 written
```
6. `--check level_4` gave `counts: 20 stand-in` (`07_check.txt`). `make_placeholders.py --check` exited 0, with every row `replaced`, as R7.3's decision 11 says it must (`08_mp_check.txt`).
7. One import (`09_import3.log`, exit 0). Then the same listing again (`10_nonpng_after.txt`). The only difference is the new `art/stand_ins.json` (`e8b53b56…fd37`): **no `.import` file and no uid changed.** The 20 PNGs in the folder now have exactly the SHA-256s above.

The looks are R11.2's Art table. The archers and pirate goblins are recoloured from Level 1's goblin frames, with the bow, bandana and shirt drawn in code over them; the rest is drawn. `logs/level4-build/contact_sheet.png` shows all 20.

**The mock frames**, for the author to look at before playing, are in `logs/level4-mock/`: `frame_1_docks.png`, `frame_2_deck_a.png`, `frame_3_crossing.png`, `frame_4_rigging_locked.png`, `frame_5_circle_lit.png`, and all five on `frames_sheet.png`.
- `mock_frames.py`, beside them, composes them in Pillow. It reads `game/` only and places each sprite at the scene's real position and offset, at half scale.
- They are not screenshots, since no window was opened. They have no outline shader, no animation and no HUD. The lock hint and the ring in frames 4 and 5 are drawn by the mock, after the game's rules.

### The route

`game/tests/level_routes/level_4.json`: `max_ticks` 2000, 43 steps, only R5.3's keys and conditions. Its `about`:

> Level 4, the port and the crossing, from the opening (x 300) with D held: take the sword at 500 (Revision 12) on the way; jump at 560 over pirate goblin A; jump at 980 onto the crates, and at once from them onto the warehouse roof; from the roof at once a jump with D for 25 ticks, then no key, that comes down on archer A, a stomp; jump at 2460 over pirate goblin B; across the gangplank, past the waystone and the second sword stand at 3950 (he has the sword, so it stays), jump at 5120 over pirate goblin C, under archer B on yard A; stop at the gap's edge (from 6120), stand 65 ticks while rope A swings near, then jump onto it, from it at once onto rope B, and from that at once onto the cargo; cut archer C from 7320; jump at 7600 onto ratline B, from it at once onto yard B1, and cut archer D at once; jump straight up onto yard B2, walk to 8510 and cut archer E, so the circle lights; walk off yard B2 onto pirate goblin D, a stomp, and on to the circle at 9600. …

Revision 12 changed only these words: the keys and steps are the same, and the walk still counts 1205 ticks with 0 hits. Revision 13 changed neither.

**How it was tuned.** A scratch walker in a copy of `game/`, outside the repository, generated routes from a short step language and ran them. The rope wait reaches the cargo for any wait from 50 to 80 ticks: with 55 an arrow hit him later, and 65 and 75 were clean, so the route uses 65. The jump onto ratline B is clean from 7580 to 7620 (from 7640, archer D's arrow hit him), so the route uses 7600. Hits are printed, never asserted (R5.3).

## The gate, after the level and before the re-pin

R11.6, step 2. Every suite ran in the bracket (`logs/level4-gate/gate/`; the script is `logs/level4-gate/run_all.sh`, the start's plus `--check level_4`, `test_level_4` in the batch once it exists, and `test_level_4` plain after the bracket). Exactly R11.5's rows failed, each as R11.1 showed:

| Suite | Result |
|---|---|
| `test_levels_list` | `RESULT FAIL: 5 checks, 2 failed`: LV1 and LV4 |
| `test_menu_title` | `RESULT FAIL: 9 checks, 1 failed, 123 frames`: TM7, Continue ran `level_4` |
| `test_scorpion_r13_go_on` | `RESULT FAIL: 9 checks, 1 failed, 1328 frames`: R13.7, the dunes' card ends `Press Enter to go on` |
| `test_scorpion_r14_flow` | `RESULT FAIL: 6 checks, 2 failed, 842 frames`: R14.4 (the same line) and R14.5 (Enter ran `level_4`, in play) |
| `test_menu_end_card`, scratch and plain | `RESULT FAIL: 3 checks, 2 failed, 878 frames`: EC4, then `setup: New journey did not have the focus` |
| `test_level_walk`, twice | `RESULT PASS: 26 checks, 0 failed, 5010 frames`; `COUNTED:` 734, 931, 926, 481, 1205; 0 hits |

- Every other suite gave the start rerun's `RESULT` line, the audit's digest included.
- No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line appeared.
- `--check level_4` gave `counts: 20 stand-in`.

## `test_level_4` and its mutations

`HOME=<scratch> ./scripts/run-test.sh test_level_4.tscn 60 300` gives `RESULT PASS: 19 checks, 0 failed, 3051 frames`, and so does the plain form. A sample, from the final rerun (`logs/level4-gate/final-r13/level_4.txt`); AR2 to GC2 are as they were before Revisions 12 and 13:
```
PASS  SW1 with no input at the start he has no sword; walking right he takes it before x 600  (after 30 ticks at x 300: gear NONE, taken false; D held: gear SWORD at x 454, taken true, pickup sounds +1)
PASS  SW2 after a fall past the waystone he gets up without gear by the second stand and takes its sword; after another fall it is back  (stand untouched on the first pass true; up at x 3820, gear NONE, stand taken false, visible true; D held: sword true at x 3909, pickup sounds +1; after the second fall: taken false, visible true, at (3950.0, 840.0))
PASS  AR13 Rudy below the aim: Archer D, awake and facing him, never draws  (300 frames with Rudy at (8420.0, 840.0): states ["IDLE"], arrow shown false, faced him throughout true)
PASS  AR11 Rudy above the aim: Archer D, awake and facing him, never draws; inside it, it draws at once  (300 frames with Rudy at (8600.0, 380.0): states ["IDLE"], arrow shown false, faced him throughout true; then at (9100.0, 840.0): DRAWING on frame 0)
PASS  AR12 Rudy gone above the aim during the draw: the arrow leaves along its upper edge, 15 degrees above level, and flies straight  (launched at (8410.0, 488.0), -15.000 degrees from level; off its line at most 0.0001 px; 9 px a tick true; Rudy at (8600.0, 380.0), hearts 3, hurt sounds +0)
PASS  AR2 DRAWING lasts exactly 36 ticks, then SHOOTING with the arrow shown at the bow (1930, 488); a draw every 120 ticks  (draws start at frames [68, 188, 308, 428] (gaps [120, 120, 120]), last [36, 36, 36, 36] ticks, then SHOOTING true; arrow on SHOOTING's first tick ["true at (1930.00, 488.00)", …] …)
PASS  AR3 aimed at release: its line passes Rudy's chest where he was then, 9 px a tick, through yard A, and on reaching him he loses a heart  (launched at (4870.00, 488.00); its line passes 0.000 px from (4500, 776); bad steps []; crosses y 560 at x 4777.5; seen below yard A true; hidden on tick 48 after launch, hearts then 2; hurt sounds +1)
PASS  AR4 running dodges an arrow: it flies on through yard A and ratline A and bursts on the deck  (its line crosses y 560 at x 4727.5 and y 700 at x 4450.4; seen past the ratline true; hidden 85 ticks after launch at y 833.0; Rudy at x 3595, hearts 3, hurt sounds +0)
PASS  AR6 a swing through an arrow does not cut it: it reaches Rudy and takes the sword  (arrow hidden on frame 5 after the press, sword lost on frame 5; gear NONE, hearts 3, hurt sounds +1)
PASS  GC1 locked, the circle ignores Rudy, shows 3 archers left for 60 ticks, and is dim  (120 frames: Main PLAYING throughout true, locked throughout true; hint shown on frame 1 reading 3 archers left, hidden on frame 61; Art modulate (0.45, 0.45, 0.5, 1.0))
PASS  GC3 after a fall the guards are back and the circle is locked and dim again  (guards alive and visible true; locked true, Art modulate (0.45, 0.45, 0.5, 1.0); a touch: hint 3 archers left, Main PLAYING throughout true)
PASS  GC2 with two guards down the circle says 1 archer left and stays shut; the last one down lights it, and then it ends the level  (C, D down, on the circle 30 frames: PLAYING and locked true, hint 1 archer left; E down: unlocked after 0 frames, Art white true, Ring shown true; on a fresh Main with all three down: unlocked true, COMPLETE on frame 1 after the placement)
```
The test reads only R11.4's new row in section 2 (Revision 12's checks read each sword's `taken`, `visible` and position, as Level 2's health pack checks do), and every placement of Rudy is a `FIXTURE:` line.

**Where it differs from the revisions' wording.** The test's header says each of these:
- **SW1 and SW2 run first.** a19 (the sword back at x 2300) at first aborted in AR6's fixture, which takes the sword at `SWORD_X`, before SW1 ran. With SW1 and SW2 first, a19 fails SW1.
- **SW2 finds the stand by name** (`find_child("SwordStand")`), so a20, which moves it out of `Enemies`, fails SW2 on its reset, not on a missing node. That it sits under `Enemies` is checked by `level_4_fresh()`.
- **AR13, AR11 and AR12 run in that order on one fresh Main**, after Archer E is stomped, since E stands on yard B2 where the fixtures put Rudy.
- **GC2 is split in two, with GC3 between.** COMPLETE ends the level, and GC3 needs the circle unlocked and the level still running. So GC2's first part defeats C, D and E and checks the lock, the white art and the ring; GC3 then falls into the water and checks the relock; GC2's second part defeats C, D and E again on a fresh Main and checks COMPLETE within 5 ticks of the placement. GC2 passes only if both parts do.
- **GC2 reports early if the level ends with a guard alive.** After C and D fall, Rudy stands on the circle for 30 ticks. If Main is no longer PLAYING then, GC2 fails at once with what it saw, instead of aborting later on Archer E's stomp. Mutation a13 found this.
- **AR3's move** happens when `ticks_in_state` reads 19 in DRAWING, which is the draw's 20th tick (it counts from 0).
- **AR6's swing** is pressed when the arrow is 90 px or less from Rudy, so the live hitbox (56 × 70 at 50 px in front) overlaps it.
- **`_landed()`** waits one frame before it waits for the floor (Level 3's fact 3).

**The mutations.** Each was applied alone to a copy of `game/` in the session's scratchpad, outside the repository. It ran under its own scratch `HOME`, through the copy's own wrapper, and the copy was restored after each. The script (`mutations.py`), its runner, its summary and every log are in `logs/level4-mutations/`.

**After Revisions 12 and 13** the whole set, a0–a24, ran again on the final code and the final test (`logs/level4-mutations-r13/`: `mutations.py`, `one.sh`, `summary.txt` and every output). The first run, against R11.4's 14 checks, stays in `logs/level4-mutations/`. One match changed: a3's now names the launch's line in `_enter()`, since `_aim_angle()` computes the same chest.

| # | Mutation | Result (final run) |
|---|---|---|
| a0 | none (the control) | `RESULT PASS: 19 checks, 0 failed, 3051 frames` |
| a1 | the draw lasts 24 ticks | `FAIL ['AR2']` |
| a2 | an arrow every 90 ticks | `FAIL ['AR2']` |
| a3 | the arrow aims at Rudy as he was when the draw began | `FAIL ['AR3']` |
| a4 | arrows fly 12 px a tick | `FAIL ['AR3', 'AR12']` |
| a5 | arrows burst on one-way shapes | `FAIL ['AR3', 'AR4', 'setup:']` (8 checks, then "Archer B's arrow never came within 90 px of Rudy") |
| a6 | arrows pass through solid terrain | `FAIL ['AR2', 'AR5', 'AR4']` |
| a7 | a live swing within 80 px bursts an arrow | `FAIL ['AR6']` |
| a8 | the archer cannot be stomped: every touch is a hit | `FAIL ['AR7', 'setup:']` (13 checks, then "Rudy's fall did not defeat Archer E") |
| a9 | the archer keeps the goblin's frames | `FAIL ['AR9', 'AR8']` |
| a10 | `reset()` leaves a defeated archer dead | `FAIL ['AR10', 'GC3']` |
| a11 | the circle completes while locked | `FAIL ['GC1', 'GC2']` |
| a12 | the circle never unlocks | `FAIL ['GC2']` |
| a13 | the circle unlocks when any one guard falls | `FAIL ['GC2']` |
| a14 | no hint | `FAIL ['GC1', 'GC3', 'GC2']` |
| a15 | the pirate goblin keeps the goblin's frames | `FAIL ['PG1']` |
| a16 | the circle stays unlocked once unlocked | `FAIL ['GC3']` |
| a17 | the archer is awake at any distance | `FAIL ['AR1', 'AR13', 'AR11', 'AR12']` |
| a18 | the arrow turns toward Rudy on every tick | `FAIL ['AR4', 'AR12']` |
| a19 (R12.3) | `SwordPickup` back at x 2300 | `FAIL ['SW1', 'setup:']` (8 checks, then AR6's "Rudy did not take the sword") |
| a20 (R12.3) | the stand a child of the level, not of `Enemies` | `FAIL ['SW2']` |
| a21 (R13.3) | no aim limit at all (R11.2's archer) | `FAIL ['AR13', 'AR11', 'AR12']` |
| a22 (R13.3) | 30° up in place of 15° | `FAIL ['AR12']` |
| a23 (R13.3) | it draws whatever the angle, and clamps at release | `FAIL ['AR13', 'AR11', 'setup:']` (15 checks, then "Archer D did not draw at Rudy inside its aim") |
| a24 (R13.3) | no lower limit (90°) | `FAIL ['AR13', 'AR11', 'AR12']` |

No mutated run had a `SCRIPT ERROR` line. In the first run a13 aborted in setup instead of failing GC2: with the circle open after one guard, Rudy's 30 ticks on it completed the level, and the later stomp on Archer E found no level. The test was changed to report GC2 there (above). In the second, a19 aborted in AR6's fixture before SW1 ran, and SW1 and SW2 were moved first (above).

## The re-pin (R11.5), file by file

No assertion was deleted, and no expected value was weakened. Each file's header now says what Revision 11 changed. Each file keeps its number of checks. Right after the re-pin, the five files passed alone under the scratch `HOME` (`logs/level4-repin/`): 5, 9, 9 (1328 frames), 6 (842 frames) and 9 (1664 frames) checks.

| Where | Was | Now |
|---|---|---|
| LV1 (`test_levels_list.gd`) | "the list is level_1, level_2, giant_wood, then dunes": `[LEVEL_1, LEVEL_2, GIANT_WOOD_ID, DUNES]` | "the list is level_1, level_2, giant_wood, dunes, then level_4": `[…, DUNES, LEVEL_4_ID]` |
| LV4 | … after Giant Wood, the dunes; after the dunes, nothing | … after Giant Wood, the dunes; after the dunes, Level 4; after Level 4, nothing. Two constants added for it: `LEVEL_4_ID` and `L4_PATH` |
| TM7 (`test_menu_title.gd`) | fixture `level_1`, `level_2`, `giant_wood`, `dunes`; "Continue runs the last level, the dunes", every scorpion BURIED | fixture gains `level_4`; "Continue runs the last level, Level 4", in play with no title, 3 hearts, no gear, and `level_4_fresh()`. `_continue_to()` gained a branch for Level 4 |
| R13.7 (`test_scorpion_r13_go_on.gd`) | the dunes' card is `Level complete`, the time, `Press Enter to return to the title` (`TO_TITLE_LINE`); → and D do nothing there | the dunes' card is `Level complete`, the time, `Press Enter to go on` (`GO_ON_LINE`); → and D still do nothing there. Its label, "the stretch's card has no go_on line, and the right arrow and D do nothing there", is still true and unchanged |
| R14.4 (`test_scorpion_r14_flow.gd`) | "the teleport circle shows the end card, with the last level's lines": last line `TO_TITLE_LINE` | "… with a middle level's lines": last line `GO_ON_LINE` (a new constant in this file) |
| R14.5 | "Enter on the dunes' card returns to the title over Level 1, New journey focused": Level 1, TITLE, New journey focused, Rudy WAITING, 3 hearts, no gear, checkpoint start | "Enter on the dunes' card goes on to Level 4, in play at its start, with 3 hearts and no gear, everything fresh": `level_4.tscn`, `Main.level_path` Level 4, PLAYING, no title, Rudy PLAY within 2 px of `LEVEL_4_START` (300, 840, a new constant in this file), checkpoint start, and `level_4_fresh()` |
| EC4 (`test_menu_end_card.gd`) | "the dunes' card says Press Enter to return to the title, and Enter there gives the title over Level 1 with New journey focused" (`level_path` "", `title_shown` false) | "the dunes' card says Press Enter to go on, and Enter there goes on to Level 4, in play with no title, 3 hearts, no gear, everything fresh": `level_4.tscn`, `Main.level_path` Level 4, `title_shown` true, PLAYING, and `level_4_fresh()`. The time line, `Time · Best · New best`, is unchanged |
| EC3, EC5, EC6.1–EC6.4's start, a fixture | they started from the title that EC4's Enter gave | after EC4, `await fresh_main(LEVEL_1, true)`, printed as `FIXTURE: a fresh Main on the title over Level 1 (Main.level_path "", title_shown false), as a new start of the game, for EC3, EC5 and EC6`. The checks are unchanged; the end card now runs 1664 frames (1659) |

**Left in place, now unused:** `TO_TITLE_LINE` in `test_scorpion_r13_go_on.gd` and `test_menu_end_card.gd`, and `TO_TITLE_LINE` and `NEW_JOURNEY` in `test_scorpion_r14_flow.gd`. No log shows a warning for them, and removing them was not one of R11.5's rows. Whether to remove them is for the main session or the author.

Unchanged, as R11.5 says: every row that reads Level 1's, Level 2's or Giant Wood's card (`checks.gd:430`, L2, L3, R13.4, R13.6, R13.8, R13.9, EC1, EC5, TM6, GU2), and R14.6, which starts on a fresh dunes.

## The final rerun

After Revisions 12 and 13 (R12.4 and R13.4, step 4), on 2026-12-18. The bracket opened at 22:17:32 and closed at 22:17:51, the times of `real_folder_before.txt` and `real_folder_after.txt` (headless runs at fixed fps are fast). The outputs, `status.txt`, copies of the game's logs and both walk logs are in `logs/level4-gate/final-r13/`; the script is `logs/level4-gate/run_all.sh`, run as `bash logs/level4-gate/run_all.sh logs/level4-gate/final-r13`. Before it, one import (`logs/level4-build/15_import_r13.log`, exit 0, no `ERROR:` or `WARNING:` line).

The first final rerun, after the re-pin and before Revisions 12 and 13 (R11.6, step 6; bracket 18:16:50–18:17:08), is in `logs/level4-gate/final/`. This one was compared with it, output by output.

**The order**, from this folder (Level 3's, with `test_level_4` added):
1. `./scripts/run-test.sh test_real_folder_before.tscn 60` (plain `HOME`).
2. `HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-4-1fa5d7/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300`, twice. Each log is copied to `game_test_level_walk_60fps.run1.log` and `.run2.log`.
3. Every other frame-counted suite in the same scratch form, six at a time: the audit, `test_level_2.tscn`, `test_giant_wood.tscn 60 300` and `test_level_4.tscn 60 300` among them. `checks.tscn` and the audit ran with `300`.
4. Round trip write, then read; dust config at `realtime`; `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone.
5. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
6. Plain `test_menu_end_card.tscn 60`, `test_real_folder_after.tscn 60`, `test_user_dir_probe.gd 60`; then plain `test_giant_wood.tscn 60 300` and `test_level_4.tscn 60 300`.
7. `GODOT_PROJECT=teach/solution` and then `teach/starter`, each with `test_e1_emerge.tscn`, `test_e2_give_up.tscn` and `test_e3_ledge.tscn` at 60.
8. Tool checks:
   - `python3 -I tools/make_placeholders.py --self-test`;
   - `python3 -I tools/draw_stand_ins.py --self-test`;
   - `python3 tools/draw_stand_ins.py --check level_2`, `--check giant_wood` and `--check level_4`.

**What it showed:**
- **Exit status.** Every game test exited 0. The three solution checks exited 0, and the three starter checks exited 1, as designed. Both self-tests and the three checks exited 0.
- **Forbidden lines.** A grep of every output and log for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** A scratch script compared every output's `RESULT` line (or its suite's summary line, the audit's digest, the walk test's `COUNTED:` lines and the tools' lines) with the first final rerun's, across 76 outputs. All are the same, except:
  - `test_level_4`, both forms: `RESULT PASS: 19 checks, 0 failed, 3051 frames` (14 checks, 1943 frames), with the same PASS lines in both;
  - the cost scripts' timings, below.

  Against the start rerun, as the first final rerun showed: the walk test now has five levels, `RESULT PASS: 26 checks, 0 failed, 5010 frames` (21 checks, 3661 frames at the start); `test_menu_end_card`, both forms, runs 1664 frames (1659), because of the fixture after EC4; `--check level_4` is new, `counts: 20 stand-in`.
- **RF1–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends, and still is after the run.
- **GD4 and NP2.** GD4 found only `home_probe.txt`, and NP2 found nothing.

### The walk test, both runs
```
HITS: level_1: 0 hurt sounds; hearts at the circle 3        (both runs)
COUNTED: level_1: 734 ticks in play                          (both runs)
COUNTED: level_2: 931 ticks in play                          (both runs)
COUNTED: giant_wood: 926 ticks in play                       (both runs)
COUNTED: dunes: 481 ticks in play                            (both runs)
COUNTED: level_4: 1205 ticks in play                         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 26 checks, 0 failed, 5010 frames                (both runs)
```
The `HITS`, `COUNTED`, `EARLY` and `RESULT` lines of the two runs are identical (`diff` of the two).

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
```

### The cost scripts

Both exited 0 in the bracket:
```
PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0046) <= 0.05 ms, at 8 scorpions CHASING, view off
  effect_a           - game_off           +0.0053 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0018 ms  (round-mean ranges overlap: not told apart)
```
- Effect A is told apart from its control, close to the baseline's +0.0058 ms (+0.0056 in the first final rerun).
- Effect B is not told apart from its control, as in Level 2's and Level 3's reruns (+0.0015 ms at the baseline).
- Neither script loads Level 4.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 26 checks, 0 failed, 5010 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 19 checks, 0 failed, 3051 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 17 checks, 0 failed, 2997 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 17 checks, 0 failed, 1479 frames` |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1328 frames), 6 (842 frames), 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1664 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | budget PASS, 0.0043 ms per scorpion per frame (at most 0.0046) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0053 ms (ranges apart); effect_b − game_off_running +0.0018 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` (18 PASS lines) |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` | `counts: 11 stand-in` / `counts: 13 stand-in` / `counts: 20 stand-in`, exit 0 each |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/level4-gate/final-r13/`):
- **`ERROR: N resources still in use at exit`**, 40 lines (42 in the first final rerun), with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`. WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests (their fixtures' unreadable, newer and unwritable files), and **`WARNING: Exponent too high`** in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` line appears. The imports in `logs/level4-build/` have no `ERROR:` or forbidden line.

## How to play it

The author plays the level by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-4-1fa5d7/fall-2026/shuai-z/play-home godot --path game
```
- **The worktree's `../play-home` is empty**, so the title shows no Continue. New journey runs Level 1, and Enter on each card goes on: Level 2, Giant Wood, the dunes, then Level 4. Enter on Level 4's card returns to the title.
- **Finishing a level saves into `../play-home` only.** After Levels 1, 2, Giant Wood and the dunes are done there once, Continue goes straight to Level 4.
- **`godot --path game` with the real `HOME`** plays on the author's own save, where Level 1 and the dunes are completed, so Continue runs Level 2. Finishing a level there changes the real save's SHA-256; RF1–RF4 allow that.

What to look at:
- **The sword at the start** (Revision 12): a few steps right of where Rudy appears. After a fall past the waystone he gets up without it, beside the second stand.
- **Where the archers aim** (Revision 13): from 15° above level to 75° below. Standing above an archer, or right under it, it waits and does not draw. Leave its aim during the 0.6 s draw and the arrow still comes, along the nearer edge.
- **Archer A on the warehouse roof:** the bow bends for 0.6 s (the tell), then the arrow flies straight at where Rudy stood. From the wharf below, its arrows burst on the roof's edge. Up the crates, a jump from the roof comes down on it.
- **Dodging:** keep running and an arrow misses; on the same level, jump it. A swing does not cut an arrow: it still hits.
- **Deck A:** Archer B on yard A shoots down through the yard. The ratline foothold leads up to it, or walk under it fast.
- **The crossing:** two rope swings over open water, as Giant Wood's planks. A fall costs a heart and brings every archer back.
- **The pirates' ship:** Archer C on the cargo, Archer D on yard B1 and Archer E on yard B2. The circle stays dim while any of them lives; touching it shows how many are left. When the last falls, it lights with a ring.
- **The stand-ins at game scale,** especially the bow poses (IDLE, DRAW, SHOOT) and whether the dusk sky and dark sea read well behind the decks.
- **The masts and the boom** are scenery; nothing stands on them.

## How a level session uses the contract

This is Level 3's section, still true, with what this session learned added. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9 and 11 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after, as `logs/level4-build/05_…` and `10_…` do;
   - compose mock frames at the scene's positions for the author to look at before playing (`logs/level4-mock/mock_frames.py` is Level 4's; Giant Wood's is `logs/level3-mock/mock_frames.py` in Level 3's worktree, `level-3-72ace0`, untracked like every log).
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death.
5. **Every suite in the bracket,** with the walk test twice.

**What Level 2 learned:**
- **Probe before planning.** Run every suite on a throwaway copy with a stand-in level in the list (R6.1).
- **Give the probe's stand-in level at least one enemy that is not a scorpion,** such as a goblin.
- **Each worktree has its own scratch folder,** `../scratch-home`, beside its `assignment-10/`.
- **New things can reuse existing classes.** A subclass of `Goblin` is defeated by Rudy's sword with no change to Rudy. Main resets `Enemies`' children after a death, so a pickup that must come back belongs there.
- **Rudy's hearts have one writer.** `heal()` is the public way to add one.
- **Grey placeholders give no feel of play.** Draw the stand-ins before the author's first play (Revision 7).
- **Never give the author a play command under the tests' `../scratch-home`.** Use `../play-home`.
- **A rule that does nothing needs a sign** (Revision 8).
- **The stand-in self-test uses Level 2's module and manifest as its sample**, so it keeps working after the author's images replace Level 2's PNGs.

**What Level 3 learned:**
- **Level 2's prediction held exactly.** A level between two others re-pins the list rows (LV1, LV4) and TM7's "every level" fixture. Each fixture that crosses the cards it sits between needs one more card (R13.9's path, EC4's fixture).
- **Facts about Godot 4.7.2 found in that session:**
  1. **A `top_level` child is hidden when its parent is hidden.** `top_level` frees the transform, not the visibility.
  2. **On an `AnimatableBody2D` with `sync_to_physics`, set `position` and `rotation` in one assignment** (`transform = …`), or set only one.
  3. **Right after a test places Rudy, `is_on_floor()` still reports the tick before.** Wait one frame before waiting for him to land.
  4. **The waystone respawns Rudy at its `SpawnPoint`, 120 px right of the stone.**
- **Moving floors need no change to Rudy.** An `AnimatableBody2D` moved in `_physics_process` carries him through his own `move_and_slide()`.
- **Read a mutation's numbers, not only CAUGHT or MISSED.**

**What Level 4 learned:**
- **R10.3's prediction held, with one correction.** Appending a level after the last one re-pins the list rows, TM7, and every row that read the old last level's card or where its Enter led (R13.7, R14.4, R14.5, EC4). Checks that ran after such a row and started from the title it gave (EC3, EC5, EC6.1–EC6.4) need a printed fixture that starts a fresh Main on the title.
- **H6: once a level is a middle level, keep it a middle level.** The dunes' rows now read a middle level's card. The last card's rule lives in LW4 and LW5, which follow the list, so the next level appended does not re-pin those rows again.
- **A "follows" row can fail on its setup, not its own assertion.** EC3 aborted with `setup: New journey did not have the focus`; the probe must read the abort line, not only the failed check IDs.
- **Main's single `Portal` can still be gated.** A subclass of `Portal` in the level's own folder, with its own `_physics_process`, holds the circle shut without touching Main (R11.1, P3). Read Rudy's presence with a shape query every tick, so standing in it when the guards fall still counts.
- **One-way terrain and projectiles.** `intersect_shape()` returns one-way shapes too. To let a projectile pass them, find the shape's `CollisionShape2D` with `shape_find_owner()` and `shape_owner_get_owner()`, and read its `one_way_collision`.
- **A test that ends the level cannot check what comes after in the same Main.** COMPLETE ends play, so a rule after "the circle opens" needs its own fresh Main (GC2's two parts).
- **A guard on the setup turns a mutation's abort into a named failure.** a13 aborted until GC2 checked Main's state before going on; the fixed test reports GC2 with what it saw.
- **`make_placeholders.py` wants an origin strictly inside the canvas.** A sprite whose anchor is its bottom edge needs an origin one row up from the canvas height (the masts' 1712, against 1720).
- **Tune a route with a scratch walker and a step language.** Measure the window that works (the rope wait 50–80, the ratline jump 7580–7620), then pick its middle; the route's `about` records the window.
- **A second pickup needs no change to Main.** Main takes one *named* `SwordPickup`, but a second instance of `sword_pickup.tscn` under `Enemies` gives the sword by itself and comes back after a death through Main's reset of `Enemies` (Revision 12, R12.1). The GDD's second stands in later levels can be built the same way. Remember that `level_4_fresh()`-style helpers count the nodes under `Enemies`.
- **"I got up at the start" is usually M-11, not a bug.** Losing the last heart starts the level over from its opening, with the waystone dark; a fall with hearts left gets up at the waystone. In a long level with ranged enemies that happens often. Probe it (R12.1's three falls) before changing anything.
- **Aim a projectile at the player only within a range of angles.** A straight arrow aimed anywhere ends up shot into the sky. Limit the angle at the bow, start no attack outside it, and send a shot whose target left the range along its nearer edge, so the tell still ends in a shot (Revision 13). Keep the inside-the-range computation exactly as it was, so earlier checks on it do not move.
- **Run a pickup's own checks before any fixture that uses that pickup**, or a mutation that moves it aborts in the fixture instead of failing its check (a19). Find a node by name when a mutation may move it (a20).

**Level 5, predicted** (not probed; its session's probe decides). With `level_5` appended after `level_4`, under H6:
- **re-pinned:** LV1 and LV4 (the list), and TM7: its fixture's "every level" gains `level_5`, and Continue then runs the last level, Level 5, so its expected value and its arrival check (`level_4_fresh()` today) change to Level 5's;
- **unchanged:** R13.7, R14.4, R14.5 and EC4, which read the dunes' card and lead to Level 4, as now; `test_level_4`, which never presses Enter on Level 4's card; every row that reads Level 1's, Level 2's or Giant Wood's card;
- **follows the list, no re-pin:** LW4 and LW5. The walk test then has 31 checks;
- **unknown until probed:** whether Level 5 needs an X item for Main, as R10.3 warns (the avalanche's scrolling screen, a vertical follow on the slope).

## What the next run may rely on

- **Level 4**, as R11.2 lays it out (the masts' origin 1712, above), with Revision 12's two swords (x 500, and `Enemies/SwordStand` at x 3950) and Revision 13's aim (15° up to 75° down), last in the list after the dunes. Its route passes with 0 hits in 1205 ticks on every run.
- **`test_level_4`**: 19 PASS, 3051 frames, scratch and plain. Each of the 24 mutations (R11.4's a1–a18, R12.3's a19–a20, R13.3's a21–a24) fails its check.
- **The walk test**: 26 PASS, with Level 1 734, Level 2 931, Giant Wood 926, the dunes 481 and Level 4 1205 on both runs.
- **`LEVEL_4`, `LEVEL_4_STARTS`, `LEVEL_4_FRESH` and `level_4_fresh()`** in `scorpion_rule_test.gd`, for any test that reaches Level 4. `level_4_fresh()` checks every archer alive, visible, IDLE and at its place, every pirate goblin alive, visible and no more than 20 px right of its start, both swords not taken, visible and in place (`SwordPickup` at (500, 840), `Enemies/SwordStand` at (3950, 840)), the circle a locked `GatedPortal`, and exactly 10 children under `Enemies`.
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.
- **`--check level_4`** says `stand-in` for all 20 rows, by the SHA-256s above.
- **A PNG drawn over a placeholder keeps its `.import` file and uid.** This has now been checked on 44 stand-ins: Level 2's 11, Giant Wood's 13 and Level 4's 20.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it):
- **"Every run":** a level session also follows "What Level 4 learned", beside the lists for Levels 2 and 3.
- **The level list:** now five ids, `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4`. That applies to "What this assignment added to Main" and "The level contract".
- **"Project context":**
  - add a Level 4 bullet: the archer, its aim (Revision 13: 15° up to 75° down) and its arrow, the gated circle, the pirate goblin, the two swords (x 500, and `Enemies/SwordStand` at x 3950, Revision 12), the rope swings (Giant Wood's `vine_plank.gd`) and the ground (Giant Wood's `wood_ground.gd`); no health pack;
  - in the dunes' bullet, "the last level in the list" is no longer true: the dunes' card leads to Level 4 by Enter, and Continue reaches Level 4 once every earlier level has a best time.
- **The test list:**
  - the walk test, 26 PASS with `COUNTED` 734, 931, 926, 481 and 1205;
  - `test_level_4`, 19 PASS: SW1, SW2, AR1–AR13, PG1, GC1–GC3, under the scratch `HOME` inside the bracket, and also plain;
  - `test_menu_end_card`, 9 PASS in 1664 frames (was 1659);
  - `--check level_4`, `counts: 20 stand-in`;
  - `LEVEL_4`, `LEVEL_4_STARTS`, `LEVEL_4_SWORDS`, `LEVEL_4_FRESH` and `level_4_fresh()` for tests that reach Level 4.
- **The re-pin blocks:** add "Level 4's re-pins": LV1, LV4, TM7, R13.7, R14.4, R14.5 and EC4 re-pinned; EC3, EC5 and EC6.1–EC6.4 start from a printed fixture (the table above). Note the unused `TO_TITLE_LINE` and `NEW_JOURNEY` constants.
- **"One authority":**
  - an archer's `state`, only by `archer.gd`, read-only to everything else;
  - a gated circle's `unlocked` is derived from its guards' `dead`, never written.
- **"Godot 4 names":** the one-way shape test in "What Level 4 learned" (`shape_find_owner()`, `shape_owner_get_owner()`, `one_way_collision`).
- **"Out of scope":** Levels 4–6 are opened by Revision 10; Level 4 is done on this branch, pending the author's play, commit and merge. "A level after the dunes would make them no longer the last level" is now done, by Revision 11.
- **"Unconfirmed":** Level 4 in play, as below.
- **The play command** for this worktree is the one above. The main checkout's stays as `CLAUDE.md` gives it.

## For the sound work

- **A heal sound** (from Level 2). The GDD's sound table (`../assignment-8/pitch/GDD.md:336-355`) needs a row for it, say SFX-HEAL, and `game/systems/audio/sfx.gd` an entry. Then `health_pack.gd` plays it in place of `Sfx.play(&"pickup")`. That change re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1 does not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Giant Wood and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2).
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`). Its visual twins are built: the draw pose and the arrow. A sound on SHOOTING's first tick, when the arrow leaves, would be the place for it; a sound for the circle lighting would go where its ring starts. No test counts a sound there yet; AR3 and AR6 count `hurt` sounds only, and AR7 `stomp`.

## What is unverified

- **Level 4 in play.** The author played it twice, the second time after Revisions 12 and 13, and found no problem then. No window was opened in this session, and no test judges these; they rest on that play:
  - the sword at the start and the second stand by the waystone (Revision 12);
  - whether 15° up and 75° down feel like a reasonable aim, and whether an archer that waits while Rudy stands above it reads clearly (Revision 13);
  - whether a 0.6 s draw is enough warning, and whether 540 px/s arrows are fair to dodge;
  - the rope swings over water, and the feel of jumping to the cargo;
  - the circle's dim, hint and ring;
  - the stand-ins at game scale with the outline shader.
- **The masts' origin**, 1712 against R11.2's 1720: a wording question for a dated amendment, if the author wants one.
- **The mock frames** in `logs/level4-mock/` were not redrawn for Revision 12: they show the sword at x 2300 and no second stand.
- **The aim at the other archers.** AR11–AR13 measure Archer D only. Every archer runs the same script, and R13.1's arithmetic says Archer C still reaches yard B1 (about 13° up); no test measures C, A, B or E at the edges of their aim.
- **The route** is one way across. It stomps Archer A from the roof, walks under Archer B without defeating it, and never takes the ratline A foothold up to yard A. AR7 and AR8 defeat Archer B from fixtures; no test climbs to yard A through play.
- **Arrows from two archers at once** (C and D, or D and E, can both be awake): each is checked alone; together they were seen only in the route, which takes 0 hits.
- **The cost scripts** ran once each in the bracket, not in three fresh processes. Neither loads Level 4.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
- **Level 5's prediction,** above, is not probed.
