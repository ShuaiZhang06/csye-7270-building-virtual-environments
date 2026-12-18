# HANDOFF — Level 3's Giant Wood half (the second level session)

Claude Code (Claude Opus 5.5) wrote this at the end of the Level 3 session, on 2026-12-18. The session ran in the worktree `level-3-72ace0`, on branch `claude/level-3-72ace0`, from `be7b918c`. Level 2's handoff, with the main session's check and merge of it, is in git: `git show be7b918c:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Its sections that a later level session needs are carried forward below, with what this session learned added: "How a level session uses the contract" and "For the sound work". After the merge, on 2026-12-18, Claude Code in the main session corrected "Committed and merged", "Where it stands" and the first item of "What is unverified", added its check, the main checkout's play command and a note on the list for `CLAUDE.md`.

**The task.** Build Level 3's Giant Wood half, id `giant_wood`, as a level session (brief D6; Revision 5, R5.4; Revision 7, R7.4). The session worked under `CHANGE-BRIEF.md` Revision 9, which it drafted before any edit. The author accepted Revision 9 on 2026-12-17, taking Claude's recommendation for each of G1–G4: "接受，开始做" ("accept, start").

**Committed and merged.** The author committed this work on the worktree branch as `17319a64` on 2026-12-18 ("提交吧", "commit it"). The main session checked that commit on a clean copy, and on the author's word ("合并", "merge") fast-forwarded `shuai-z/assignment-10` to it, the same day ("The main session's check and merge", below). Nothing was pushed or tagged. (This paragraph said "Nothing is committed" until the main session corrected it after the merge.)

**Where it stands:**
- **The list:** Giant Wood sits between Level 2 and the dunes, so Level 2's end card leads to it, and its own card leads to the dunes.
- **The walk test** passes 21 checks twice, with the same `COUNTED:` lines both times: Level 1 734, Level 2 931, Giant Wood 926, the dunes 481. There are 0 hits on every level.
- **`test_giant_wood`** passes its 17 checks (R9.4), in the scratch form and plain. Each of R9.4's 14 mutations, g1–g14, fails its named check. g10 needed a second form, explained below.
- **The re-pins:** every row of R9.5 is re-pinned. Every other suite keeps its count, and only R13's and the end card's frame counts change, each by the one more card it now passes.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **The art:** all 13 images are stand-ins drawn in code (Revision 7). `python3 tools/draw_stand_ins.py --check giant_wood` reports 13 `stand-in`.
- **Played:** the author played Giant Wood on 2026-12-18, before the commit, and found no obvious problem ("暂时没发现什么明显的问题", "no obvious problem found for now"). The mock frames in `logs/level3-mock/` were for a look before that play. (This item said the author had not played it until the main session corrected it after the merge.)

## The start of the run

Before any edit, the session reran every test in Level 2's handoff, in its bracket and forms (`logs/level3-start/rerun/`, script `logs/level3-start/run_all.sh`):
- the three imports exited 0;
- every game test exited 0 with that handoff's counts;
- the walk test passed 16 checks twice: Level 1 734, Level 2 931, the dunes 481;
- RF1–RF4 passed on the author's `progress.json`: 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests and `--check level_2` (11 `stand-in`) exited 0.

**Two probes**, both on throwaway copies outside the repository, before the plan (Revision 9, R9.1):
- **The suite probe** (`logs/level3-probe/suites/`) used a stand-in `giant_wood` with Level 1's goblin and Level 2's health pack under `Enemies`. It failed exactly as Level 2's handoff predicted: LV1, LV4 and TM7, plus the aborts in R13 and in EC4's fixture.
- **The motion probe** (`logs/level3-probe/motion/`) showed:
  - Godot carries Rudy on an `AnimatableBody2D` floor moved each physics tick, with 0.00 px of drift;
  - jumping off adds the floor's velocity for 3 ticks, about 4 px;
  - a sinking floor carries him down;
  - a jump from 40 px down still rises 279 px.

## Files changed

`git status --short`, run from this folder after the final rerun and one more import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line, `logs/level3-final/import.log`). A listing of `game/` taken before and after that import shows no file added:
```
 M CHANGE-BRIEF.md
 M game/app/levels.gd
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_levels_list.gd
 M game/tests/test_menu_end_card.gd
 M game/tests/test_menu_title.gd
 M game/tests/test_scorpion_r13_go_on.gd
?? game/content/giant_wood/
?? game/tests/level_routes/giant_wood.json
?? game/tests/test_giant_wood.gd
?? game/tests/test_giant_wood.gd.uid
?? game/tests/test_giant_wood.tscn
?? logs/
?? tools/stand_ins/giant_wood.py
?? ../scratch-home/
```
`HANDOFF.md` changes with this file. `logs/` and `../scratch-home/` are untracked, as in the main checkout, and are not for committing. Every new script has its `.uid`, and every PNG has its `.png.import`, so a fresh clone's import should create nothing outside `.godot/` (P3).

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revision 9 appended, word for word as drafted, with its status line saying it was accepted |
| `game/app/levels.gd` | one list entry, `{"id": "giant_wood", "path": "res://content/giant_wood/giant_wood.tscn"}`, between `level_2` and `dunes` |
| `game/content/giant_wood/` (42 files) | the level: `giant_wood.tscn`; `mushroom.gd` and `.tscn`, `spore.gd`, `vine_plank.gd` and `.tscn`, `quicksand.gd` and `.tscn`, `wood_ground.gd`, each script with its `.uid`; `art/placeholders.json`, 13 PNGs (the stand-ins) with their `.import` files, and `art/stand_ins.json`, the driver's record |
| `tools/stand_ins/giant_wood.py` | Giant Wood's drawings: one `draw_` function per manifest row, and its own helpers |
| `game/tests/level_routes/giant_wood.json` | the route |
| `game/tests/test_giant_wood.tscn`, `.gd`, `.gd.uid` | X5 (R9.3): R9.4's 17 checks |
| `game/tests/scorpion_rule_test.gd` | X6: two constants, `GIANT_WOOD` (the scene path) and `NEAR_PORTAL_GW` (8400, 840). No existing line changed |
| `test_levels_list.gd`, `test_menu_title.gd`, `test_scorpion_r13_go_on.gd`, `test_menu_end_card.gd` | X6: the re-pins of R9.5, below |

Nothing else changed. In particular, none of these:
- `rudy.gd` or `rudy.tscn` (G2, G3);
- Main, the HUD, the goblin, the scorpion, the dunes or Level 2;
- the save module or the walk test;
- `tools/make_placeholders.py` or `tools/draw_stand_ins.py`;
- `game/shaders/`, the wrapper or `teach/`.

Level 2's `health_pack.tscn`, and Level 1's goblin, waystone, portal and sword pickup, are used as they are.

## Giant Wood as built

The layout is R9.2's table, node for node, and no node moved while the route was tuned. A playthrough on the route takes 926 ticks in play, 15.4 s. Level 2's takes 931.

**The things**, each as R9.2 says, with two exceptions marked:
- **The mushroom** (`mushroom.gd`) extends `Goblin`. It replaces:
  - `_patrol()`, its state machine;
  - `_touch()`, a stomp measured from its own 104 px top;
  - `_show_frame()`;
  - `reset()`: alive, IDLE, facing left, its spore burst.

  How it behaves:
  - It has states IDLE, SWELLING and PUFFING, with `state` read-only (its setter pushes an error) and `ticks_in_state`.
  - It is awake while Rudy is within 900 px of it in x, and in IDLE it turns to face him.
  - After at least 108 ticks in IDLE, it swells for 30 ticks, then puffs for 12, launching its spore on PUFFING's first tick. While he stays in range, that makes one spore every 150 ticks.
  - `mushroom.tscn` sets `patrol_distance` and `speed` to 0, and a box of 72 × 104 px.
- **The spore** (`spore.gd`) is the mushroom's child `Spore`, `top_level`, so it is drawn and moves in world space.
  - It stays still on its launch tick, then flies level at 6 px a tick for at most 900 px.
  - Each tick it asks the physics space, as the goblin does. It bursts on terrain (layer 1), on a Rudy who can be touched (then `take_hit()`), or at 900 px.
  - It is on no physics layer and is not a `Goblin`, so Rudy's swing never finds it.
  - **Exception 1, against R9.2's "a defeated mushroom's spore already in the air flies on":** it flies on only while the squashed frame shows (0.4 s, the goblin's `SQUASH_TIME`), and bursts when its mushroom is hidden. On 4.7.2 a `top_level` child is hidden with its parent: a probe, kept in `logs/level3-probe/top-level/`, read `is_visible_in_tree()` false. A spore that flew on after that would hurt Rudy while unseen. No check reads this, and whether to amend R9.2 is the author's call.
- **The vine plank** (`vine_plank.gd`) is an `AnimatableBody2D` with a 160 × 24 px one-way box.
  - Each physics tick its position is pivot + 260 × (sin, cos) of 25° × sin(2π (ticks + phase) / 180).
  - Its vines are sprites rotated about their tops.
  - **It never sets `rotation`.** Setting `rotation` after `position` in the same tick undid the move (fact 2, below).
- **The quicksand** (`quicksand.gd`) is an `AnimatableBody2D` with states STILL, SINKING, RISING and SWALLOWED, all read-only, plus `depth` and `ticks_in_state`.
  - Rudy counts as on it when he is on the floor, his x is at least 20 px inside the pit, and his soles are within 4 px of its top.
  - It sinks 2/3 px a tick while he is on it, and rises twice as fast when he is not.
  - On the 180th tick of sinking it is SWALLOWED: its shape is disabled (deferred), and he falls to Main's kill line.
  - 90 ticks after the swallow, on the first tick he is not inside it, it is back: STILL at the walk line.
  - Its `Front`, at `z_index` 1, is sand tiles drawn over Rudy from 16 px above the walk line down, moved up as the floor sinks.
- **The ground, log and branch** (`wood_ground.gd`, `@tool`) take the tile texture and the `one_way` flag as exports. Each builds its own box and draws its tile along its width, cutting the last tile.
- **The health pack** is Level 2's `health_pack.tscn`, instanced under `Enemies` at (5180, 420) on the branch.
- **Exception 2, not R9.2's wording but R9.4's:** QS3 says he gets up "at the waystone (x 5600)". Main puts him back at the lit waystone's `SpawnPoint` (`main.gd:314`), which `waystone.tscn`, unchanged since Level 1, sets 120 px right of the stone. So he gets up at x 5720 (fact 4).

### The placeholder art, then the stand-ins

The commands, in order, each with its output in `logs/level3-build/`:
1. `python3 -I tools/make_placeholders.py game/content/giant_wood/art/placeholders.json` exited 0 with 13 rows `written` (`01_placeholders.txt`).
2. One import (`02_import1.log`). Then `mipmaps/generate=true` went into every `.png.import` but the sky's, and a second import (`03_import2.log`). Both exited 0 with no `ERROR:` or `WARNING:` line. `grep -L "mipmaps/generate=true" game/content/giant_wood/art/*.png.import` lists only `ENV-GIANT-WOOD-SKY.png.import`.
3. `--check` gave every row `placeholder` (`04_placeholders_check.txt`).
4. Every non-PNG file under `game/content/giant_wood/` was listed by SHA-256 (`05_nonpng_before.txt`, 14 files).
5. `python3 tools/draw_stand_ins.py giant_wood` exited 0 (`06_draw.txt`):
```
Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 (Python's runtime zlib 1.2.13)
level giant_wood: 13 rows in …/assignment-10/game/content/giant_wood/art
name                             texture  status          sha256
ENV-GIANT-WOOD-SKY           1920 x 1080  written         0430f9e202e4ba43041d8960343fd3c09da909257f6f2e841a4d21cf6dfd67b0
ENV-FOREST-GROUND-TILE         448 x 676  written         8a91bbd1b502483834e7b74a8729649af9f452884740d5916f586b9ec11a91c3
ENV-SAND-GROUND-TILE           448 x 676  written         0d9dd09954d34e1bcd002645bd44ef19d597d1df105155ae2e49317dae2107f4
ENV-QUICKSAND-TILE             448 x 512  written         5e1495cc27ab87f6923beef1c12f69513fbdc7daa7a1225d83cd0258f0b55ab5
ENV-FALLEN-LOG                 512 x 400  written         d3d09bfa27c2de375013848d497165133a852a56637bc8b39dbbe32b37749680
ENV-CANOPY-BRANCH             1024 x 128  written         4ebe9d056e9a30e63814a5290930d32bed1f227e18ef0a96d671d04c612b0845
ENV-VINE-PLANK                  384 x 96  written         3b7c9d58247b73aa46f9ef3383a381857ac3d1d7a1f5640dd2a405d3513e85d0
ENV-VINE                        32 x 544  written         6b3d73e1acf4222684f3ca520933d258b5b9a053f6522b10eeb19c2b32eaf061
ENEMY-MUSHROOM-IDLE            300 x 300  written         35706e73b9b590e098f5d71731135d19b380b3273e743b0ccaaceddd6da0c9eb
ENEMY-MUSHROOM-SWELL           300 x 300  written         80594ba95091a9a69e7242f5f06b16e1da9aee2e763fc847d1369f10a37b6569
ENEMY-MUSHROOM-PUFF            300 x 300  written         22609b0459ad2800432f9e1a0d188f670aac26ac27e20a5c1076b1c1892f7c33
ENEMY-MUSHROOM-SQUASH          300 x 300  written         6257069eb8605e7020f402a25e3991a79e33fef33f3659ad866b68c063990170
PROP-SPORE                       80 x 80  written         8bd1241ced161bdf950d895a123a18b76290c5ff8e5319eae1fac91100f1a14e
counts: 13 written
```
6. `--check giant_wood` gave `counts: 13 stand-in` (`07_check.txt`). `make_placeholders.py --check` exited 0, with every row `replaced`, as R7.3's decision 11 says it must (`08_mp_check.txt`).
7. One import (`09_import3.log`, exit 0, no `ERROR:` or `WARNING:` line). Then the same listing again (`10_nonpng_after.txt`). The only difference is the new `art/stand_ins.json` (`d2850752…0bb5`): **no `.import` file and no uid changed.**

The record lists the same 13 SHA-256s, with Pillow 10.4.0, FreeType 2.13.2, zlib 1.3.1 and Python's runtime zlib 1.2.13. The looks are R9.2's Art table.
- The mushroom has a squat stalk and a broad ridged cap, with its eye slits and spore vent on the stalk. It has no spots and no feet, so it does not recall any well-known game's mushroom.
- SWELL is visibly larger and rounder, PUFF is squeezed with a burst at the vent, and SQUASH is flat.

**The mock frames**, for the author to look at before playing, are `logs/level3-mock/frame_1_log.png`, `frame_2_chasm.png`, `frame_3_quicksand.png` and `frames_sheet.png`.
- `mock_frames.py`, beside them, composes them in Pillow. It reads `game/` only and places each sprite at the scene's real position and offset, at half scale.
- They are not screenshots, since no window was opened. They have no outline shader, no animation and no HUD.
- **One thing they show:** each vine's top ends in mid-air at its pivot, with nothing drawn above it. The GDD's canopy would hide it. Whether that reads well is for the author's play.

### The route

`game/tests/level_routes/giant_wood.json`: `max_ticks` 2000, 30 steps, only R5.3's keys and conditions. Every `x_at_least` step has a limit of 300. Its `about`:

> Giant Wood, from the opening (x 300) with D held: jump at 1260 onto the fallen log, and from it at 1560 over mushroom A and its spores; take the sword at 2300; jump at 2700, over mushroom B's spore, and come down on mushroom B, a stomp; stop at the chasm's edge (from 3420), stand 27 ticks while plank A swings near, then jump onto it, from it at once onto plank B, and from that at once toward the middle ground (he lands on plank C and runs off it); past the waystone, cross quicksand A from 6120 in two hops and quicksand B from 7120 in three, each hop on the tick he lands, so the sand never sinks far; on to the teleport circle at 8700. It leaves the canopy detour and its health pack. Each jump is SPACE for 3 frames, then D alone until he lands. The level session's tuning found the plank jump lands for any wait from 18 to 36 ticks.

**How it was tuned.** A scratch walker, `tune_gw.gd`, ran in a copy of `game/`, with the routes tried: `r1.json` (the first 13 steps), `r2.json` and `rw.json`. All are kept in `logs/level3-walk-tuning/`; their outputs were read in the session and not saved. The chasm needs a wait for the planks, and every wait from 18 to 36 ticks reached the circle with 0 hits. The route uses 27, the middle of that window. Hits are printed, never asserted (R5.3).

## The gate, after the level and before the re-pin

R9.6, step 2. Every suite ran in the bracket (`logs/level3-gate/run/`; the script is `logs/level3-gate/run_all.sh`, the start's plus `--check giant_wood`; the summary is `logs/level3-gate/SUMMARY.txt`). Exactly R9.5's rows failed, each as R9.1 showed:

| Suite | Result |
|---|---|
| `test_levels_list` | `RESULT FAIL: 5 checks, 2 failed`: LV1 and LV4 |
| `test_menu_title` | `RESULT FAIL: 9 checks, 1 failed`: TM7, Continue ran `giant_wood` |
| `test_scorpion_r13_go_on` | 6 checks, then `setup: Enter on Level 2's card did not go on to the stretch (level res://content/giant_wood/giant_wood.tscn)` |
| `test_menu_end_card`, scratch and plain | 2 checks, then `setup: Rudy did not reach the dunes's circle (at (5596.686, 840.0))` |
| `test_level_walk`, twice | `RESULT PASS: 21 checks, 0 failed, 3661 frames`; `COUNTED:` 734, 931, 926, 481; 0 hits |

- Every other suite gave the start rerun's `RESULT` line.
- No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line appeared. Unlike Level 2's gate, every "follows" row stopped on a named abort, not an error: Level 2's re-pins made those helpers check the level before reading its things.

## `test_giant_wood` and its mutations

`HOME=<scratch> ./scripts/run-test.sh test_giant_wood.tscn 60 300` gives `RESULT PASS: 17 checks, 0 failed, 2997 frames`, and so does the plain form. Logs: `logs/level3-build/17_test_scratch.log`, `18_test_plain.log`, and both runs of the final rerun. A sample:
```
PASS  MU2 SWELLING lasts exactly 30 ticks, then PUFFING with the spore shown 40 px in front and 64 px above its feet; a swell every 150 ticks  (swells start at frames [0, 150, 300, 450] (gaps [150, 150, 150]), last [30, 30, 30, 30] ticks, then PUFFING true; spore on PUFFING's first tick [… "true at (1800.00, 776.00)" …], expected (1800, 776))
PASS  MU6 a swing through a spore does not cut it: it reaches Rudy and takes the sword  (spore hidden on frame 10 after the press, sword lost on frame 10; gear NONE, hearts 3, hurt sounds +1)
PASS  VP2 Rudy rides Plank A: on the floor every tick, no drift, his soles on its top  (360 frames: off the floor 0, drift 0.000 px, soles off its top up to 0.010 px)
PASS  QS2 a jump from about 40 px down still clears the bank  (jumped from 41.33 px down; highest point 238.7 px above the walk line)
PASS  QS3 quicksand swallows Rudy on its 180th tick of sinking: a fall, a heart, and he gets up at the waystone  (SWALLOWED on sinking tick 180; FALLEN 21 frames later, hearts 2; back up 98 frames after the swallow at x 5720.0)
PASS  QS4 quicksand rises back at 80 px/s once he is off it, and is solid again after a swallow  (left 41.33 px down, STILL with depth 0 after 31 ticks; STILL again 90 ticks after the swallow; holds him true at y 840.0)
```
The test reads only R9.4's new row in section 2, and every placement of Rudy is a `FIXTURE:` line.

**Where it differs from R9.4's wording.** The test's header says each of these:
- **QS3**'s waystone x is 5720, the `SpawnPoint`, not R9.4's 5600 (exception 2, above). This is the one expected value that is not the brief's own number. A dated amendment could correct R9.4's "(x 5600)"; that is the author's call.
- **MU3**'s "the tick it reaches him" is the first tick its box overlaps his body, 20 px either side of his x.
- **MU5**'s "within 1 tick of reaching it" is checked as: hidden on the tick its next step would reach the log's face. The last visible left edge is 1642.
- **QS4**'s return after a swallow is counted from the swallow (90 ticks), not from the respawn.
- **MU2** watches four swells, so it sees three gaps.
- **`health_pack()`** finds the pack by name anywhere in the level, as `test_level_2` does, so g14 fails GP1 instead of breaking the test.
- **`_landed()`** waits one frame before it waits for the floor. Right after a placement, `is_on_floor()` still reports the tick before (fact 3).

**The mutations.** Each was applied alone to a copy of `game/` in the session's scratchpad, outside the repository. It ran under its own scratch `HOME`, through the copy's own wrapper, and the copy was restored after each. The script (`mutations.py`), its output and every log are in `logs/level3-mutations/`.

| # | Mutation (R9.4) | Result |
|---|---|---|
| g1 | the swell lasts 18 ticks | `FAIL ['MU2']` |
| g2 | a spore every 120 ticks | `FAIL ['MU2']` |
| g3 | spores fly 9 px a tick | `FAIL ['MU3']` |
| g4 | spores pass through terrain | `FAIL ['MU5']` |
| g5 | a live swing within 80 px bursts a spore | `FAIL ['MU6']` |
| g6 | the mushroom cannot be stomped: every touch is a hit | `FAIL ['MU7', 'VP2']` |
| g7 | the mushroom keeps the goblin's frames | `FAIL ['MU9', 'MU8']` |
| g8 | `reset()` leaves a defeated mushroom dead | `FAIL ['MU10']` |
| g9 | the plank swings 35° | `FAIL ['VP1', 'setup:']` (11 checks, then an abort) |
| g10 | the plank tilts with its swing | `FAIL ['VP1', 'VP2']`, in its second form (below) |
| g11 | the sand sinks at 60 px/s | `FAIL ['QS1']` |
| g12 | the sand never swallows | `FAIL ['QS3', 'QS4']` |
| g13 | the sand never rises back | `FAIL ['QS4']` |
| g14 | the pack sits outside `Enemies` | `FAIL ['GP1']` |

No mutated run had a `SCRIPT ERROR` line.

**g10 took two forms.**
- **The first form** set `rotation = angle` before `position` in `_place()`. It passed 17 of 17 (`g10-first-try.log`), and VP1 read `rotation` 0 on every one of 360 frames: the mutation never tilted the plank, so VP1 rightly passed.
- **The second form** sets the whole transform in one assignment, `transform = Transform2D(angle, _pivot + hang)`. The plank then tilts: VP1 fails with `frames with rotation 360`, and VP2 fails too, because Rudy drifts 0.906 px on it (`g10.log`, `mutations-g10.out`).
- So a separate set of `rotation` or `position` on this synced body does not combine with the other set in the same tick (fact 2). This also explains the build-time finding.

## The re-pin (R9.5), file by file

No assertion was deleted, and no expected value was weakened. Each file's header now says what Revision 9 changed. Each file keeps its number of checks.

| Where | Was | Now |
|---|---|---|
| LV1 (`test_levels_list.gd`) | "the list is level_1, level_2, then dunes": `[LEVEL_1, LEVEL_2, DUNES]` | "the list is level_1, level_2, giant_wood, then dunes": `[LEVEL_1, LEVEL_2, GIANT_WOOD_ID, DUNES]` |
| LV4 | after `""` and Level 1 comes Level 2; after Level 2, the dunes; after the dunes, nothing | after `""` and Level 1 comes Level 2; after Level 2, Giant Wood; after Giant Wood, the dunes; after the dunes, nothing. Two constants added for it: `GIANT_WOOD_ID` and `GW_PATH` |
| TM7 (`test_menu_title.gd`) | fixture `level_1`, `level_2`, `dunes`; expects the dunes, every scorpion BURIED | fixture `level_1`, `level_2`, `giant_wood`, `dunes`; the expected value is unchanged |
| R13.9's path (`test_scorpion_r13_go_on.gd`), a fixture | after Level 2's card, the test aborted unless Enter reached the dunes | after Level 2's card, the test aborts, named, unless Enter reached Giant Wood. Then it places Rudy at `NEAR_PORTAL_GW`, holds D to the circle, and aborts, named, unless Enter on Giant Wood's card reaches the dunes. R13.9, R13.7 and R13.8 are unchanged |
| R13.9's label | "the stretch, reached from Level 2's card, has its four scorpions, …" | "the stretch, reached from Giant Wood's card, has its four scorpions, …": the wording only, which would otherwise be false. The condition is unchanged |
| EC4's fixture (`test_menu_end_card.gd`) | Level 2's card, then Enter to the dunes, with the tick count reset before that Enter | Level 2's card and Enter, a named abort unless Enter reached Giant Wood, then Giant Wood's card from `NEAR_PORTAL_GW`, then Enter to the dunes, with the tick count reset before that last Enter. EC4, EC3, EC5 and EC6.1–EC6.4 are unchanged |

Unchanged, as R9.5 says: `checks.gd:430`, L2, L3, R13.4, R13.6, R13.8, EC1, EC5, TM6 and GU2. They lead from Level 1's card to Level 2. Right after the re-pin, the four files passed alone under the scratch `HOME` (`logs/level3-repin/`): 5, 9, 9 and 9 checks.

## The final rerun

R9.6, step 6, after the re-pin, on 2026-12-18. The bracket opened at 00:11:34 and closed at 00:11:51, the times of `real_folder_before.txt` and `real_folder_after.txt`. The outputs, `status.txt`, copies of the game's logs and the script are in `logs/level3-final/run/` and `logs/level3-final/run_all.sh`. The script is the gate's with two changes: `test_giant_wood.tscn 60 300` is in the scratch batch, and it runs once more plain after the bracket closes.

**The order**, from this folder:
1. `./scripts/run-test.sh test_real_folder_before.tscn 60` (plain `HOME`).
2. `HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-3-72ace0/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_level_walk.tscn 60 300`, twice. Each log is copied to `game_test_level_walk_60fps.run1.log` and `.run2.log`.
3. Every other frame-counted suite in the same scratch form, six at a time: the audit, `test_level_2.tscn` and `test_giant_wood.tscn 60 300` among them. `checks.tscn` and the audit ran with `300`.
4. Round trip write, then read; dust config at `realtime`; `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone.
5. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
6. Plain `test_menu_end_card.tscn 60`, `test_real_folder_after.tscn 60`, `test_user_dir_probe.gd 60`; then plain `test_giant_wood.tscn 60 300`.
7. `GODOT_PROJECT=teach/solution` and then `teach/starter`, each with `test_e1_emerge.tscn`, `test_e2_give_up.tscn` and `test_e3_ledge.tscn` at 60.
8. Three tool checks:
   - `python3 -I tools/make_placeholders.py --self-test`;
   - `python3 -I tools/draw_stand_ins.py --self-test`;
   - `python3 tools/draw_stand_ins.py --check level_2` and `--check giant_wood`.

**What it showed:**
- **Exit status.** Every game test exited 0. The three solution checks exited 0, and the three starter checks exited 1, as designed. Both self-tests and both checks exited 0.
- **Forbidden lines.** A grep of every output and log for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** Every suite gave the start rerun's result line, frame counts included, except:
  - the walk test, now with four levels;
  - `test_scorpion_r13_go_on`: `RESULT PASS: 9 checks, 0 failed, 1328 frames` (1150 at the start), because R13.9's path now crosses Giant Wood;
  - `test_menu_end_card`, both forms: `RESULT PASS: 9 checks, 0 failed, 1659 frames` (1483), because EC4's fixture now crosses Giant Wood;
  - the new `test_giant_wood`: `RESULT PASS: 17 checks, 0 failed, 2997 frames`, scratch and plain;
  - the cost scripts' timings, below.
- **RF1–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends.
- **GD4 and NP2.** GD4 found only `home_probe.txt`, and NP2 found nothing.
- **Stand-in checks.** `--check level_2` gave `counts: 11 stand-in`, and `--check giant_wood` gave `counts: 13 stand-in`.

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play       (both runs)
COUNTED: level_2: 931 ticks in play       (both runs)
COUNTED: giant_wood: 926 ticks in play    (both runs)
COUNTED: dunes: 481 ticks in play         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 21 checks, 0 failed, 3661 frames   (both runs)
```
The `HITS`, `COUNTED` and `EARLY` lines of the two runs are identical (`diff` of the two).

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac845…389402, after 168 99dac845…389402)
```

### The cost scripts

Both exited 0 in the bracket. Effect A was not told apart from its control there, as in Level 2's rerun after Revision 8:
```
PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0045) <= 0.05 ms, at 8 scorpions CHASING, view off
  effect_a           - game_off           +0.0086 ms  (round-mean ranges overlap: not told apart)
  effect_b           - game_off_running   +0.0001 ms  (round-mean ranges overlap: not told apart)
```
Rerun at once, alone, under the same scratch `HOME`, with a load average of 3.49 (outputs `cost_effects_rerun.txt`, `cost_scorpions_rerun.txt`, `cost_rerun_uptime.txt`):
```
  effect_a           - game_off           +0.0050 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0004 ms  (round-mean ranges overlap: not told apart)
PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0049) <= 0.05 ms, at 8 scorpions CHASING, view off
```
- Effect A is told apart again, close to the baseline's +0.0058 ms.
- Effect B is not told apart from its control, as in Level 2's rerun (+0.0015 ms at the baseline).
- Neither script loads Giant Wood, so I read the bracket's numbers as load on the machine.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 21 checks, 0 failed, 3661 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 17 checks, 0 failed, 2997 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 17 checks, 0 failed, 1479 frames` |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1328 frames), 6, 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1659 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | budget PASS, 0.0043 ms per scorpion per frame, in the bracket and alone |
| `cost_effects.gd 60 300` | alone: effect_a − game_off +0.0050 ms (ranges apart); effect_b − game_off_running +0.0004 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --check level_2` / `--check giant_wood` | `counts: 11 stand-in` / `counts: 13 stand-in`, exit 0 each |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/level3-final/run/`):
- **`ERROR: N resources still in use at exit`**, 39 lines, with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`. WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests, and **`WARNING: Exponent too high`** in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` line appears. The imports in `logs/level3-build/` and `logs/level3-final/import.log` have no `ERROR:` or `WARNING:` line.

## How to play it

The author plays the level by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-3-72ace0/fall-2026/shuai-z/play-home godot --path game
```
- **The worktree's `../play-home` is empty**, so the title shows no Continue. New journey runs Level 1; Enter on its card goes to Level 2, and Enter on Level 2's card goes to Giant Wood.
- **Finishing a level saves into `../play-home` only.** After Level 1 and Level 2 are done there once, Continue goes straight to Giant Wood.
**In the main checkout, after the merge** (added by the main session), the same command uses that checkout's own folder, which holds no save:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home godot --path game
```
- **`godot --path game` with the real `HOME`** plays on the author's own save. Level 1 and the dunes are completed there, so Continue runs Level 2. Finishing a level there changes the real save's SHA-256; RF1–RF4 allow that.

What to look at:
- **Mushroom A behind the fallen log:** its cap swells (the tell), it puffs, and its spores burst on the log while Rudy stands safe on top.
- **Mushroom B on open ground:** jump its spore, stomp it, or cut it. A swing does not cut a spore: it still hits.
- **The planks across the chasm:** two swing toward and away from each other, and he rides them level. A fall costs a heart.
- **The canopy detour:** Plank C swings up to the branch, where Mushroom C guards the health pack. It is safe to miss.
- **The waystone, then the sand:** the quicksand sinks under him, the sand front hides him as he goes down, and after 3 s it swallows him, a fall back to the waystone. A jump gets him out at any depth until then. The GDD's "half-height jump" is not built (G2).
- **The stand-ins at game scale,** and whether each vine's top hanging in mid-air reads well.
- **Spores after a mushroom is defeated:** they burst when its squashed frame disappears (exception 1). Whether that reads well is the author's call.

## How a level session uses the contract

This is Level 2's section, still true, with what this session learned added. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7 and 9 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after, as `logs/level3-build/05_…` and `10_…` do;
   - compose mock frames at the scene's positions for the author to look at before playing (`logs/level3-mock/mock_frames.py` is Giant Wood's. Level 2's is `logs/level-2-stand-ins/mock_frames.py` in Level 2's worktree, `level-2-945f25`, untracked like every log).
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
- **Facts about Godot 4.7.2 found in this session:**
  1. **A `top_level` child is hidden when its parent is hidden.** `is_visible_in_tree()` reads false (`logs/level3-probe/top-level/`). `top_level` frees the transform, not the visibility.
  2. **On an `AnimatableBody2D` with `sync_to_physics`, set `position` and `rotation` in one assignment** (`transform = …`), or set only one. Set separately in the same tick, the second set lost the first: `rotation` after `position` undid the move (found while building), and `position` after `rotation` left it level (g10's first form). Why is inferred from what was seen, not read in the engine's source.
  3. **Right after a test places Rudy, `is_on_floor()` still reports the tick before.** Wait one frame before waiting for him to land.
  4. **The waystone respawns Rudy at its `SpawnPoint`, 120 px right of the stone** (`waystone.tscn`, `main.gd:314`). A test's expected respawn x is the stone's x + 120.
- **Moving floors need no change to Rudy.** An `AnimatableBody2D` moved in `_physics_process` carries him through his own `move_and_slide()`. That includes a pendulum plank and a sinking floor.
- **Read a mutation's numbers, not only CAUGHT or MISSED.** g10's first form was a no-op, and VP1 rightly passed it. Only the log's "frames with rotation 0" showed that the mutation, not the test, was wrong.
- **A level after the dunes** (Level 4 in the GDD's order, which follows Level 3, whose desert half is the dunes) would make the dunes no longer the last level. That is predicted, not probed. It would change the rows that read the last level's card or Continue's last level:
  - R13.7 and EC4: the dunes' card says "Press Enter to return to the title";
  - R14.4 and R14.5: Enter on the dunes' card returns to the title;
  - TM7: Continue with every level done runs the dunes;
  - LV1 and LV4.

  LW4 and LW5 follow the list. Levels 4–6 need a dated revision first (D6).

## The main session's check and merge, 2026-12-18

Claude Code wrote this section in the main session, after the author asked it to look at the commit ("第3关做完了，你看一下共享笔记", "Level 3 is done, look at the shared notes"). Its scripts and logs are outside the repository and are not committed.

**Scope.** All 55 files in `17319a64` fall under Revision 9:
- `CHANGE-BRIEF.md` only gains Revision 9 at its end; no earlier line changes;
- `rudy.gd`, `rudy.tscn`, Main, the HUD, Level 2, the dunes, the walk test, both tools, `game/shaders/` and `teach/` are unchanged (G2, G3; R9.3);
- `levels.gd` gains one entry, and `scorpion_rule_test.gd` the two constants of X6, with no line removed;
- the four re-pinned test files keep their number of checks: `test_levels_list.gd` 5, `test_menu_end_card.gd` 10, `test_menu_title.gd` 9, `test_scorpion_r13_go_on.gd` 10, each the same before and after. Their changes are R9.5's rows: LV1, LV4, TM7's fixture, and one more card in R13.9's path and EC4's fixture, with R13.9's label saying "reached from Giant Wood's card";
- the rest is the footprint (R5.4, R7.4) and X5.

**A clean copy.** `git archive 17319a64` of this folder was unpacked into a scratch folder, so no uncommitted file from the worktree could help it, and put in a throwaway git repository to show what an import adds:

| Check | Result |
|---|---|
| Import of `game`, `teach/solution`, `teach/starter` | exit 0 each, no `ERROR`; `git status --short` shows nothing outside `logs/` and `../scratch-home/`, before and after every suite |
| The walk test, twice under the copy's scratch `HOME` and once plain | `RESULT PASS: 21 checks, 0 failed, 3661 frames` each; `COUNTED:` 734, 931, 926, 481 each time |
| `test_giant_wood`, scratch and plain | `RESULT PASS: 17 checks, 0 failed, 2997 frames` each |
| `test_level_2`, scratch and plain | `RESULT PASS: 17 checks, 0 failed, 1479 frames` each |
| Every other suite in `CLAUDE.md`'s list, in the bracket | the counts of "Every test, with its result": R13 9 PASS in 1328 frames, the end card 9 PASS in 1659; the audit's digest `3793a39b…` |
| The teaching projects | solution 3 of 3 on each exercise; starter fails 2, 1 and 2, on assertions |
| `make_placeholders.py --self-test`; `draw_stand_ins.py --self-test`; `draw_stand_ins.py --check` on `level_2` and `giant_wood`; `make_placeholders.py --check` on both manifests | all exit 0; `counts: 11 stand-in` and `counts: 13 stand-in` |
| Forbidden lines | none. The `ERROR:` lines are only "resources still in use at exit" (49) and WR6's `level_9` line (2) |
| Costs | scorpions 0.0046 ms (at most 0.0047); effect A +0.0050 ms, effect B +0.0015 ms, each within its control's range |
| The author's real save | unchanged at both ends, `99dac845…389402` |

**The merge.** Asked whether to fast-forward, the author answered "合并" ("merge"). `shuai-z/assignment-10` was fast-forwarded to `17319a64`, and one import in the main checkout added no file.

## What the next run may rely on

- **Giant Wood**, as R9.2 lays it out, between Level 2 and the dunes in the list. Its route passes with 0 hits in 926 ticks on every run.
- **`test_giant_wood`**: 17 PASS, scratch and plain. Each of R9.4's 14 mutations fails its check (g10 in its second form).
- **The walk test**: 21 PASS, with Level 1 734, Level 2 931, Giant Wood 926 and the dunes 481 on both runs.
- **`GIANT_WOOD` and `NEAR_PORTAL_GW`** in `scorpion_rule_test.gd`, for any test that reaches Giant Wood.
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.
- **`--check giant_wood`** says `stand-in` for all 13 rows, by the SHA-256s above.
- **A PNG drawn over a placeholder keeps its `.import` file and uid.** This has now been checked on 24 stand-ins, Level 2's 11 and Giant Wood's 13.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it). The main session updated `CLAUDE.md` for all of these after the merge (its history line says so):
- **The level list:** now four ids, `level_1`, `level_2`, `giant_wood`, `dunes`. That applies to "What this assignment added to Main" and "The level contract". The latter still says Giant Wood "goes between" them, as a plan.
- **"Project context":**
  - add a Giant Wood bullet: the mushroom, spore, vine plank and quicksand, and the health pack instanced from Level 2;
  - in the dunes' bullet, "Level 2's end card leads to it" becomes Giant Wood's card. Continue still reaches it once every earlier level has a best time.
- **The test list:**
  - the walk test, 21 PASS with `COUNTED` 734, 931, 926 and 481;
  - `test_giant_wood`, 17 PASS: MU1–MU10, VP1, VP2, QS1–QS4 and GP1, under the scratch `HOME` inside the bracket, and also plain;
  - `--check giant_wood`, `counts: 13 stand-in`;
  - `GIANT_WOOD` and `NEAR_PORTAL_GW` for tests that reach Giant Wood.
- **The re-pin blocks:**
  - add "Level 3's re-pins": LV1, LV4 and TM7's fixture re-pinned; R13.9's path and EC4's fixture given one more card (the table above);
  - remove "Unconfirmed: Level 3's re-pins", which this session's probe and gate confirmed.
- **"One authority":**
  - a mushroom's `state` is written only by `mushroom.gd`, and read-only to everything else;
  - a quicksand pit's `state` and `depth`, only by `quicksand.gd`;
  - a vine plank's position, only by `vine_plank.gd`, which never sets `rotation`.
- **"Godot 4 names":** facts 1 and 2 above.
- **"Out of scope":** "Level 3's Giant Wood half comes next" is done on this branch, pending the author's play, commit and merge.
- **The play command** for this worktree is the one above. The main checkout's stays as `CLAUDE.md` gives it.

## For the sound work

- **A heal sound** (from Level 2). The GDD's sound table (`../assignment-8/pitch/GDD.md:336-355`) needs a row for it, say SFX-HEAL, and `game/systems/audio/sfx.gd` an entry. Then `health_pack.gd` plays it in place of `Sfx.play(&"pickup")`. That change re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1 does not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Giant Wood and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). Their visual twins are built: the swell and the spore, and the sinking. A sound on the puff, on PUFFING's first tick, would be the place for SFX-SPORE. No test counts a sound there yet.

## What is unverified

- **Giant Wood in play, beyond one session.** The author played it once, on 2026-12-18, and found no obvious problem; no one else has played it. No window was opened in this session, so these were judged by the tests, the Pillow mock frames and that one play only:
  - the planks' feel;
  - the sand front hiding Rudy;
  - the spores' speed against a player's reaction;
  - the stand-ins at game scale with the outline shader.
- **Exception 1, the spore after a defeat.** No check reads it. It was reasoned from fact 1, not watched.
- **Fact 2's cause.** What happens was seen twice; why it happens is inferred.
- **QS3's x**, 5720 against R9.4's 5600 (exception 2). That is a wording question for a dated amendment, if the author wants one.
- **The route** is one way across. It leaves the canopy detour, so the walk test never takes Plank C to the branch. GP1 places Rudy on the branch; no test jumps there from Plank C. The layout says the branch is in reach from Plank C; that is unchecked in play.
- **The half-height jump in quicksand** is not built (G2). QS2 shows his full jump from 40 px down.
- **The cost scripts** ran once each in the bracket and once more alone, not in three fresh processes.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
