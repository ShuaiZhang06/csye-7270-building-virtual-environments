# HANDOFF — Level 5, The border mountains (brief Revisions 16, 17 and 18)

Claude Code (Claude Opus 5.5) wrote this at the end of the Level 5 session, on 2026-12-19, and updated it the same day after Revisions 17 and 18. The session ran in the worktree `level-5-05cecb`, on branch `claude/level-5-05cecb`, from `9461db11` (`CLAUDE.md` and `HANDOFF.md` after the three merges). The shield session's handoff, which this one replaces, is in git: `git show 9461db11:fall-2026/shuai-z/assignment-10/HANDOFF.md`. The sections a later level session needs are carried forward below, with what this session learned added: "How a level session uses the contract", "For the sound work" and "What is unverified". After the merge, on 2026-12-19, Claude Code in the main session corrected "Committed and merged", added its check of `ec81f74f` on a clean copy and the main checkout's play command, and noted on the list for `CLAUDE.md` that it was done.

**The task.** Revision 10 opened Levels 4–6 one at a time (L1). Level 4 is merged, so the main session started this one for Level 5, id `level_5`. As every level session does, it reran the handoff's tests, probed on throwaway copies, and drafted a dated revision before editing anything. The author accepted Revision 16 on 2026-12-19 as drafted, with Claude's recommendation for each of K1–K6 ("接受，开始做", "accept, start").

**Revision 17.** The author then played from Level 1 under this worktree's `../play-home` and found no Level 5: Level 4's circle stays dark until Archers C, D and E fall, and nothing said so before the circle. They asked for two changes:
- a line at Level 4's start saying the three archers must fall;
- at the end of the chase, the snow should "shudder twice in place, then be gone" ("原地抖2下，然后就没了"), or a nicer vanish of Claude's choosing.

The session prototyped both on a copy, made mock frames, and drafted Revision 17. The author accepted it on 2026-12-19 as drafted, with Claude's recommendation for each of U1–U3 ("接受，开始做").

**Revision 18.** The author then played Level 4 and found its last two archers hard: Archer D could only be cut, never stomped, because yard B2 lay over it and every jump from yard B1 landed on B2. They asked for the upper level to be moved so that D can be stomped without the sword. The session probed it on copies and drafted Revision 18. The author accepted it on 2026-12-19 as drafted, with Claude's recommendation for V1 and V2 ("接受，开始做"): Archer D moves from x 8380 to x 8200, and the walk test's LW3 compares the saved time with `is_equal_approx`.

**Committed and merged.** The author committed this work on this branch as `ec81f74f` on 2026-12-19 ("提交吧", "commit it"), after playing Levels 4 and 5. The main session then checked `ec81f74f` on a clean copy ("The main session's check", below), and on the author's word ("合并", "merge") fast-forwarded `shuai-z/assignment-10` from `9461db11` to it. Nothing was pushed or tagged. (This paragraph said "Nothing is committed" until the main session corrected it after the merge.) The session itself ran no git command that writes.

**Where it stands:**
- **Level 5 is built** as R16.2 says. Its pieces:
  - the snow wall of the avalanche chase, inside the level;
  - the pass in three terraces, with two goblins and two gaps;
  - one waystone at the foot of the pass, and two swords (x 500 and a stand at the wall);
  - the fortress, with five shield guards and the health pack on the tower;
  - the far gate and the teleport circle.

  It is last in the list: Level 4's card leads to it, and its own card returns to the title.
- **The art** is 16 stand-ins drawn in code (`tools/stand_ins/level_5.py`), over the grey placeholders. `--check level_5` reports `counts: 16 stand-in`.
- **The settle** (Revision 17, U1 and U2): when the snow wall's front reaches x 6000 it shudders twice in place, fades out under a cloud of powder, and is hidden 96 ticks later. The pass under it is mended then, so the ground it took is solid again.
- **Level 4's goal line** (Revision 17, U3): a strip at the top of the screen says "Defeat the 3 archers on the pirate ship to light the teleport circle" for 4 s from Level 4's first tick. Boarding the pirates' ship says how many are left, while any is.
- **`test_level_5`**, the new suite (X20), passes 18 checks in 4226 frames, scratch and plain:
  - AV1–AV8, the snow wall: AV6 and AV7 re-pinned by Revision 17, AV8 new;
  - SH1–SH9, the shield guard;
  - FP1, the health pack on the tower.

  Every one of v1–v26 makes its named check fail; v0, the control, passes all of them.
- **Archer D can be stomped** (Revision 18): it stands at x 8200 on yard B1, out from under yard B2. A running jump from ratline B comes down on it. Level 4's route now stomps it instead of cutting it.
- **`test_level_4`** passes 25 checks in 4532 frames, scratch and plain: its 21, OB1–OB3 for the goal line, and AR16, the stomp on Archer D by input (Revision 18). Each of o1–o5 makes its named check fail, and so does d1 for AR16; d2 does not, because R18.5 predicted it wrongly ("Revision 18", below).
- **LW3** (Revision 18, X27) compares the saved best with `is_equal_approx`, since Godot 4.7.2's JSON parser reads some saved times back a little off. One tick more still fails it (w1).
- **One bug found by the new test and fixed** in `shield_guard.gd`, before the final rerun: the guard missed Rudy's crossing whenever its own step carried it past his x ("The shield guard's crossing", below). The rule is R16.2's, unchanged.
- **The re-pins** are exactly R16.5's three rows, LV1, LV4 and TM7, and R17.5's two, AV6 and AV7, which are Revision 16's own checks and were never committed. Revision 18 re-pinned the fixtures that follow Archer D (X25), with one that R18.5 did not foresee (Archer C stomped first in AR13–AR12's opening), and LW3's comparison (X27).
- **The walk test** passes 26 checks twice, with the same `COUNTED:` lines: `level_1` 734, `level_2` 931, `giant_wood` 1329, `level_4` 1206 (1205 before Revision 18's route), `level_5` 1214.
- **Every other suite** keeps its count, frame counts included.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **Played three times.** Before Revision 17, through Level 3; after it, Level 4, which the author found too hard at Archer D and did not finish; after Revision 18, Levels 4 and 5 to the end, and the author found no problem with either ("我试玩过了，第4关和第5关应该都没有什么问题了", "I've played it; Levels 4 and 5 should both be fine now"). That play began at 20:43:22 under this worktree's `../play-home`, after the final rerun (20:23:42–20:24:03), and no file under `game/` or `tools/` changed between them. Its save gained `level_4` (75.92 s) and `level_5` (40.20 s) at 20:45:26 ("How to play it").

## The start of the run

Before planning, the session reran every test in the shield session's handoff, in its bracket and forms, on `9461db11` (`logs/level5-start/rerun/`, summary `logs/level5-start/summary.txt`). The results:
- the three imports exited 0, with no `ERROR:` line;
- every game test exited 0 with that handoff's counts, line for line:
  - the walk test 21 PASS twice (734 / 931 / 1329 / 1205);
  - `test_rudy_block` 12 in 792 frames, `test_giant_wood` 22 in 3882, `test_level_4` 21 in 3401, `test_level_2` 17 in 1479;
  - clips 51, states 99, edges 108 and 66, pin 20, checks 141;
  - R13 9 in 1150 frames, the end card 9 in 1488;
- the audit's digest was `3793a39b…`, unchanged;
- RF0–RF4 passed on the author's `progress.json`, 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests passed, and `--check` exited 0 for `level_2` (11), `giant_wood` (15) and `level_4` (20).

**The probes,** on throwaway copies outside the repository, are R16.1 in the brief (`logs/level5-probe/`). In short:
- the suites with a stand-in `level_5` failed exactly LV1, LV4 and TM7;
- the snow wall and the guard were measured in a probe scene;
- the layout was built in grey boxes, and the real walk test crossed it in 1214 ticks with no hit.

The probes also corrected the old handoff's "Rudy can block from Level 5's first tick". Every level starts without gear (R16.1).

## Files changed

`git status --short .`, run from this folder after Revision 18's final rerun, while this file was being updated:
```
 M CHANGE-BRIEF.md
 M HANDOFF.md
 M game/app/levels.gd
 M game/content/level_4/level_4.tscn
 M game/tests/level_routes/level_4.json
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_level_4.gd
 M game/tests/test_level_walk.gd
 M game/tests/test_levels_list.gd
 M game/tests/test_menu_title.gd
?? game/content/level_4/objective_banner.gd
?? game/content/level_4/objective_banner.gd.uid
?? game/content/level_5/
?? game/tests/level_routes/level_5.json
?? game/tests/test_level_5.gd
?? game/tests/test_level_5.gd.uid
?? game/tests/test_level_5.tscn
?? logs/
?? tools/stand_ins/level_5.py
```
- `logs/` and `../scratch-home/` are untracked, as in the main checkout, and are not for committing.
- `game/content/level_5/` holds 43 files:
  - the three scripts, each with its `.uid`: `avalanche.gd`, `pass_ground.gd`, `shield_guard.gd`;
  - three scenes: `avalanche.tscn`, `shield_guard.tscn`, `level_5.tscn`;
  - under `art/`: `placeholders.json`, `stand_ins.json`, and 16 PNGs, each with its `.import`.

  So a fresh clone's import should create nothing outside `.godot/` (P3). After the final import, `git status` showed nothing new.

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revision 16 appended (from line 2199), Revision 17 (from line 2517) and Revision 18 (from line 2677), each as drafted, with its status line saying it was accepted |
| `game/app/levels.gd` | `level_5` after `level_4`: one line |
| `game/content/level_5/avalanche.gd`, `avalanche.tscn` | the snow wall (R16.2, K1): `class_name Avalanche`, states WAITING, RUNNING, SETTLING (Revision 17), SPENT, read-only `state`, with `ticks_in_state` and `front`. Its art is ENV-AVALANCHE, drawn over Rudy; `Powder`, a `Node2D` child drawn over it, holds the settle's puffs (R17.3; inside Level 5's footprint, R17.4) |
| `game/content/level_5/pass_ground.gd` | `class_name PassGround`, extends Giant Wood's `WoodGround` (which does not change). Read-only `cut`, `cut_to(x)` (grows only) and `mend()`; its box covers only what is left |
| `game/content/level_5/shield_guard.gd`, `shield_guard.tscn` | the shield guard (R16.2, K2): extends `Goblin` (which does not change). States MARCHING, TURNING, read-only `state`, with `ticks_in_state`; `defeat()` refuses a cut from its front with the `Clank` sparks; it marches at 80 px/s and turns 48 ticks after Rudy crosses it |
| `game/content/level_5/level_5.tscn` | the level, laid out as R16.2's table says. `Enemies` holds 10 nodes: the Avalanche, GoblinA and B, GuardA–E, the SwordStand and the HealthPack |
| `game/content/level_5/art/` | the manifest (16 rows), the PNGs and their `.import` files (mipmaps on for every row but the two skies), and `stand_ins.json` |
| `tools/stand_ins/level_5.py` | the 16 drawing functions |
| `game/tests/level_routes/level_5.json` | the route: 49 steps, 16 jumps, `max_ticks` 2000 |
| `game/tests/test_level_5.tscn`, `.gd`, `.gd.uid` | X20: new, AV1–AV8, SH1–SH9, FP1; AV6 and AV7 re-pinned and AV8 added by Revision 17 |
| `game/content/level_4/objective_banner.gd`, `.gd.uid` | X22 (Revision 17): new, `class_name ObjectiveBanner`, the goal line's timing and count |
| `game/content/level_4/level_4.tscn` | X22: one `ext_resource` and three nodes appended, `Objective` (a `CanvasLayer` with the script), `Objective/Band` (hidden in the scene) and `Objective/Band/Text`. X24 (Revision 18): `Enemies/ArcherD` at (8200, 560), not (8380, 560). Nothing else in the file changed |
| `game/tests/test_level_4.gd` | X23 (Revision 17): OB1–OB3, two constants (`START_LINE`, `BOARD_AT`) and three helpers (`_board()`, `banner()`, `banner_text()`). X25 (Revision 18): the constants that follow Archer D, one new (`RATLINE_B_SPOT`), Archer C stomped first in AR13–AR12's opening, and AR16. Its header says what each revision added. 21 checks become 25 |
| `game/tests/level_routes/level_4.json` | X26 (Revision 18): steps 33–43 retuned for Archer D at x 8200 (a stomp on it, a stand while Archer E's arrow passes, a stand on yard B2 before the walk off it), and its `about` |
| `game/tests/test_level_walk.gd` | X27 (Revision 18): LW3's `best == t / 60.0` becomes `best is float and is_equal_approx(best, t / 60.0)`; its header says why and who changed it |
| `game/tests/scorpion_rule_test.gd` | X21: `LEVEL_5`, `LEVEL_5_START`, `LEVEL_5_STARTS`, `LEVEL_5_SWORDS`, `LEVEL_5_PACK`, `LEVEL_5_FRONT`, `LEVEL_5_FRESH` (`:63-75`) and `level_5_fresh()` (`:255`). X25 (Revision 18): `LEVEL_4_STARTS["ArcherD"]` is (8200, 560), with a comment line |
| `game/tests/test_levels_list.gd`, `test_menu_title.gd` | X21: R16.5's re-pins, below. Each file's header says what Revision 16 changed |

Nothing else changed. In particular, none of these:
- `rudy.gd`, `rudy.tscn`, Main, the camera, the HUD or the save module;
- `goblin.gd`, `wood_ground.gd`, `backdrop_fade.gd`, `sword_pickup.tscn`, `health_pack.tscn`, `waystone.tscn` and `portal.tscn`, which Level 5 uses as they are;
- every earlier level and its tests, the scorpion and `dunes.tscn`, except Level 4's scene, route and test (Revisions 17 and 18). Level 4's scripts and art did not change;
- the shared tools, and the walk test except LW3's comparison (X27);
- `game/shaders/`, the wrapper or `teach/`.

## Level 5 as built

As R16.2, with one fix to the guard's code (below).
- **The snow wall** waits, hidden, at x 60. It runs from the tick after Rudy's x first goes from below 900 to 900 or more. Each tick its front moves to the larger of front + 8 (480 px/s) and his x − 840, at most x 6000. Every block of `Ground/Pass` is cut to it. Where it has passed there is no ground, so a Rudy it reaches falls below Main's kill line: one heart with or without gear, back at the last checkpoint. Main's reset after a death puts it back, WAITING at x 60, and mends the pass.
- **The settle** (Revision 17, R17.3, replacing R16.2's "SPENT … and so does the cut"). On the tick its front reaches x 6000 it is SETTLING, and the front stays there:
  - SETTLING's ticks 1–24 are two shudders: `Art` swings 18 px, then 10 px, and is back at x 0 on tick 24;
  - over ticks 25–72 `Art` fades out, while `Powder` draws 120 soft puffs, seeded with 6000, that bloom over its face and drift forward and up. The last is gone by tick 96;
  - the cut stays while it settles;
  - on tick 96 it is SPENT and hidden, and every block of the pass is mended, so the ground it took is solid again. It stays SPENT until Main's reset.
- **Level 4's goal line** (Revision 17, R17.3), in Level 4's scene, not the HUD. `Objective` is a `CanvasLayer` outside `Enemies`, and `Band` is hidden in the scene:
  - from Level 4's first physics tick, the start line, "Defeat the 3 archers on the pirate ship to light the teleport circle": fully shown for 240 ticks, then a 30-tick fade, hidden on tick 270;
  - when Rudy's x goes from below 7100 to 7100 or more with any of the circle's guards alive, "3 archers left on this ship" (or 2, or "1 archer"): 180 ticks, the same fade, hidden on tick 210;
  - it counts physics ticks, so the pause stops it. A death neither shows the start line again nor hides a line that is showing.
- **The shield guard** marches its beat at 80 px/s and turns at each end at once, as the goblin does.
  - On the tick after Rudy's x crosses its x from its front to its back, it is TURNING: it stands still, and on its 48th tick it faces the side he is on and is MARCHING again.
  - A cut while he is on its front side is refused: `Clank` shows on the shield for 18 ticks, no sound, and he keeps the sword.
  - A cut from behind defeats it, and so does a stomp on the helmet.
  - Any other touch is a hit.
- **Two swords:** `SwordPickup` at (500, 560) and `Enemies/SwordStand` at (6650, 840). **One waystone** at x 6300, whose SpawnPoint is x 6420. **The health pack** on the tower at (9700, 380). **The circle** at x 11300.
- **The camera** is Main's, fixed at y 540. The pass comes down in terraces at y 560, 700 and 840.

### The shield guard's crossing

`test_level_5`'s first run failed SH2, SH6 and SH8: jumped over, the guard never turned. A debug copy in the session's scratchpad, with a per-frame print, showed why (not kept):
- The guard read Rudy's side at the start of its tick, stepped 4/3 px, then stored his side again for the next tick's comparison.
- Rudy's x was 8225.32 and the guard's 8224.05 before the step. After the step the guard stood at 8225.38, so the stored side was already "behind".
- On the next tick both reads said "behind", and the crossing was never seen.

The probe's guard (R16.1, G1) turned only because its timing never put the step across his x.

**The fix** (`shield_guard.gd`, `_patrol()` and a new `_side_of(x)`): the side it stores is read from where both stood at the start of the tick, with the facing the guard has after it. The level is processed before Rudy, so within the guard's tick his position is the one from the tick before. The guard now turns on the tick after the crossing, as R16.2 says (SH2: crossed on frame 17, TURNING on 18, MARCHING again on 66). This changes no rule and no value in the brief.

## The gate, after the build and before the re-pins

Run on the build before `test_level_5` existed (`logs/level5-gate/run_all.sh logs/level5-gate/gate1`, 1:39 wall clock):
- every suite at its count except exactly R16.5's three rows. LV1 failed on `[… "level_4", "level_5"]` and LV4 on `level_4.tscn -> "res://content/level_5/level_5.tscn"`; TM7's Continue ran `level_5`;
- the walk test 26 PASS twice, 6146 frames, `COUNTED: level_5: 1214`, 0 hurt sounds;
- RF0–RF4 passed, and the author's save was unchanged;
- no forbidden line.

**The mock frames** (`logs/level5-build/mock/`, composed by `mock.py` from the stand-ins at the real camera positions; contact sheet `contact.jpg`) show eleven views:
- the start, the trigger and the chase with the wall at the screen's edge;
- the second gap, and a caught frame;
- the foot with the waystone and the stand, the outer wall with GuardA, a courtyard, and a `Clank`;
- the tower, and the far gate.

Reviewing them led to three changes before the gate: one faint buried stone in the snow tile in place of four, gap shades so the gaps do not read as pale empty space, and fewer chunks at the wall's front.

## The new checks and their mutations

`test_level_5` (X20) runs the real Main on Level 5, drives Rudy only with key events carrying both codes, and prints every placement as a `FIXTURE:`. Expected values come from R16.2, never from the scripts' constants. Every part that needs fresh things starts a fresh Main, printed. Its header lists each check; the final results are in "Every test, with its result".

**Two changes to the test after its first run,** both before the mutations were run again:
- **SH9 reads the guards on the tick they come back.** A guard marches while Rudy gets up, about 42 ticks or 56 px, so read when he is back in play they were past the 20 px that `level_5_fresh()` allows for a start. SH9 now reads them on the first tick both are alive again, the tick Main's reset brought them back: 1.33 px, one step, from their starts.
- **Two setup steps fail their own check instead of stopping the run.** Under v12 and v16 the first mutation run stopped at a setup step before the named check ran: SH5's wait for GuardB to reach x 7900, and the two stomps before AV7's death. Now a guard that never reaches x 7900 fails SH5 by name, and a stomp that does not defeat its guard fails SH9 by name, and the run goes on. The same change fixed a lambda in SH5 that assigned to an outer local (`ever_turning`). GDScript captures it by value, so it could never become true; it is now a `Dictionary` entry, as the shield session's lesson says.

**Mutations** (Revision 16's, run on its 17-check test; Revision 17's are in the next section but one), each in a fresh copy of this worktree's `game/` and `scripts/` outside the repository, under its own scratch `HOME`: `logs/level5-mutations/mutate_l5.py` and `run_mutation_l5.sh`; results in `logs/level5-mutations/summary.txt` and `results/`. Five ran at a time. Every replacement matched exactly once.

| # | Mutation | Fails (R16.4 names in bold) |
|---|---|---|
| v0 | none (control) | nothing: `RESULT PASS: 17 checks, 0 failed, 4077 frames` |
| v1 | the front moves 10 px a tick | AV2, **AV3** |
| v2 | no lead: 8 px a tick only | **AV2**, AV6, then AV7's setup (he never falls at x 6000, the wall never reached it) |
| v3 | a lead of 960 px | **AV2** |
| v4 | the wall starts at once | **AV1**, AV2, AV4, AV5, AV7, SH1 |
| v5 | the pass is never cut | **AV4**, AV5, then AV7's setup |
| v6 | being caught is a hit, not a fall | **AV4**, AV5, then AV7's setup |
| v7 | `reset()` leaves the wall where it was | **AV4**, AV5 |
| v8 | `reset()` does not mend the pass | AV4, **AV5** |
| v9 | the wall never stops | **AV6** |
| v10 | the guard keeps walking while TURNING | **SH2** |
| v11 | the turn takes 30 ticks | **SH2**, SH6 |
| v12 | it turns whenever Rudy is behind it | SH9, SH1, **SH5** |
| v13 | a cut from the front defeats it | **SH3**, SH4 |
| v14 | a cut from behind is refused too | **SH5**, **SH6** |
| v15 | no `Clank` | **SH3**, SH4 |
| v16 | every touch is a hit, no stomp | AV7, SH9, **SH7**, SH8 |
| v17 | the goblin's frames, no TURN frame | SH5, **SH8** |
| v18 | `reset()` leaves a defeated guard dead | **SH9** |
| v19 | it marches at 100 px/s | **SH1**, SH2, SH3, SH4 |
| v20 | the pack sits outside `Enemies` | **FP1** |

Every run exited 0 for v0 and 1 for v1–v20, with no forbidden line. A first run of the same 21, before the two test changes above, gave the same named failures except v12 (SH9 and SH1, then SH5's setup stopped the run) and v16 (the stomp before AV7's death stopped the run).

**`level_5_fresh()` can fail.** The re-pinned `test_menu_title` was also run in v20's copy: TM7 failed on `HealthPack missing; 9 nodes under Enemies, expected 10` (`logs/level5-mutations/tm7_under_v20.txt`).

## The re-pins (R16.5), file by file

Each row is exactly R16.5's; none is deleted, and no expected value is weakened.

| Where | Old | New |
|---|---|---|
| LV1 (`test_levels_list.gd`) | "the list is level_1, level_2, giant_wood, then level_4" | "the list is level_1, level_2, giant_wood, level_4, then level_5". Constants `LEVEL_5_ID` and `L5_PATH` added |
| LV4 (the same file) | …after Giant Wood, Level 4; after Level 4, nothing; after `dunes.tscn`, nothing | …after Giant Wood, Level 4; after Level 4, Level 5; after Level 5, nothing; after `dunes.tscn`, nothing |
| TM7 (`test_menu_title.gd`) | fixture `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4`; Continue runs Level 4, `level_4_fresh()` | fixture gains `level_5`; Continue runs Level 5, Rudy within 1 px of `LEVEL_5_START`, and `level_5_fresh()`. `_continue_to()` gains a Level 5 branch beside Level 4's |

After the re-pins: `test_levels_list` 5 PASS, `test_menu_title` 9 PASS in 123 frames, the counts they had before Level 5.

## Revision 17: the gate, the tests and their mutations

**The gate,** after the build and before any test changed (`logs/level5-r17-gate/gate1/`, summary `logs/level5-r17-gate/gate1_summary.txt`, 19:28:41 to 19:30:31). It went as R17.6 predicted:
- every suite kept Revision 16's final counts, except `test_level_5`, scratch and plain. That one failed AV6 on its old wording: it saw SETTLING, then SPENT, where it expected SPENT at once. Then AV7's setup stopped the run, "Rudy did not fall left of x 6000 (at (5340.006, 839.9995))", because the pass was mended by then;
- `test_level_4` passed its 21: the goal line changes nothing it measures;
- the walk test passed 26 checks twice, with the same `COUNTED:` lines;
- RF0–RF4 passed, and no forbidden line appeared.

**The mock frames** (`logs/level5-revision17/`, made by `mock_r17.py`):
- the settle at its ticks 0, 3, 9, 15, 36, 50, 66 and 96 (`l5_settle_contact.jpg`);
- Level 4's start line and boarding line (`l4_contact.jpg`).

They are composed in Pillow at the real camera positions. The powder there has the built sizes, speeds and fade, but not the same puffs.

**The test changes** (R17.5). None is deleted, and no expected value is weakened:

| Where | Old | New |
|---|---|---|
| AV6 (`test_level_5.gd`) | "the front reaches x 6000 and stops there, SPENT, for 120 more ticks; hearts stay 3" | "the front reaches x 6000 and settles there: two shudders (at most 18 px, back at 0 on tick 24), a fade over ticks 25-72, hidden and SPENT on tick 96, then SPENT and hidden for 120 ticks; hearts stay 3". It reads `Art`'s position, scale and alpha on every SETTLING tick |
| AV7 (the same) | "after the waystone, a fall where the spent snow took the ground: one heart, up at x 6420; the wall waits while he walks the fortress" | "after the waystone, onto the settled pass, on the floor at y 840 down to x 5600; then a fall into the second gap: one heart, up at x 6420; the wall waits while he walks the fortress". A fixture at (3750, 600), `SECOND_GAP`, gives the fall |
| AV8 (new) | — | "the cut while it settles: slope 2's cut is 2100 on every SETTLING tick, and every block's cut is 0 on the tick the wall is hidden" |
| OB1–OB3 (`test_level_4.gd`, new) | — | the goal line, as R17.5 words them. OB1 starts its own Main and times the line in physics ticks from Main's `ready`. OB2 and OB3 board by a fixture on deck A, then one on deck B at (7600, 840), `BOARD_AT`, right of the cargo. OB3's last part starts a fresh Main, defeats C, D and E with the file's own helpers, and waits for the lines their fixtures showed to hide before it boards |

SH9 still reads the guards after AV7's death, which is now the fall into the second gap. Its expected values are unchanged.

**Two parse errors on the first runs.** `test_level_5`'s `_ready()` holds every check in one function. AV6's new counter `t` and its `hidden_on` were already declared later in it, by SH1 and SH3. GDScript refuses a second declaration in the same scope ("There is already a variable named …"), so nothing ran. They are now `st` and `wall_hidden_on`.

**Mutations,** each in a fresh copy of this worktree's `game/` and `scripts/` outside the repository, under its own scratch `HOME`. The scripts are `logs/level5-revision17/mutations/mutate_r17.py` and `run_mutation_r17.sh`; the results are in `summary.txt` and `results/` beside them. Every replacement matched exactly once.

| # | Mutation | Fails (R17.5's names in bold) |
|---|---|---|
| v0 | none, `test_level_5` | nothing: `RESULT PASS: 18 checks, 0 failed, 4226 frames` |
| v21 | no shudder | **AV6** (largest swing 0.00 px) |
| v22 | shudders of 30 px | **AV6** (30.00 px) |
| v23 | hidden at once when the front reaches 6000 (SPENT, hidden and mended on that tick) | **AV6**, AV8 |
| v24 | never hidden | **AV6**, AV8 |
| v25 | the pass is not mended when it is hidden | **AV8**, **AV7** (he fell at x 5990), SH9 (it then read the guards after that fall) |
| v26 | the pass is mended when it starts to settle | **AV8** (slope 2's cut 0 from tick 1) |
| v0 | none, `test_level_4` | nothing: `RESULT PASS: 24 checks, 0 failed, 4471 frames` |
| o1 | the start line never shows | **OB1** (never seen) |
| o2 | the start line never hides | **OB1** (alpha still 1 after tick 240) |
| o3 | the boarding line restarts on every tick past x 7100 | **OB2** (never hidden) |
| o4 | the count is always 3 | **OB3** ("3 archers left" with C down) |
| o5 | the boarding line shows with every guard dead | **OB3** |

Every mutation exited 1, and both controls exited 0, with no forbidden line.

**A scene default found by o1.** The first run of o1 failed OB1, but for the wrong reason: `Band` was visible in the scene, so with `_say()` gone it showed from the start and never hid. o1 was testing "never hides", as o2 does. `Band` is now hidden in `level_4.tscn` (`visible = false`), so only the script shows it, and the script's header says so. o1 then showed nothing and failed OB1, and v0 and o2–o5 gave the same results as before. In the game nothing changes: `_ready()` shows the strip on the level's first tick. The first run is kept in `results/first-run-l4/`.

## Revision 18: the gate, the route, the tests and their mutations

**Why.** After Revision 17 the author played Level 4 under `../play-home` and found Archer D could only be cut, never stomped: yard B2 was 62 px over its head, and from yard B1 every jump, always the full 294 px, landed on B2 first. The probes and the decisions are R18.1 and R18.2 in the brief. The author accepted Revision 18 on 2026-12-19 with V1 (Archer D from x 8380 to x 8200) and V2 (LW3 compares with `is_equal_approx`), as drafted.

**The change** (X24): one line in `level_4.tscn`, `Enemies/ArcherD`'s position, (8380, 560) to (8200, 560). Nothing else in the level moved.

**The route** (X26), retuned in copies outside the repository (`logs/level4-r18/route-tuning/`: `make_route.py`, `run_route.sh`, `debug_walk.py`, `summary.txt`). Steps 0–32 are unchanged; from ratline B:
- a running jump with D held 3 + 20 ticks, then no key, comes down on Archer D, a stomp. With 22 or 24 he was hit instead;
- he lands on yard B1 and stands 10 ticks. Jumping at once, he was hit by Archer E's arrow, fired at him in the air on tick 961, which crossed x 8190 at head height on tick 1004 (`dbg20_hit_after_stomp.txt`, a per-tick print from a copy of the walk test). With 20, a stand of 6 to 18 ticks was clean;
- a running jump onto yard B2, a walk to 8510, and a cut on Archer E, as before;
- a stand of 40 ticks on yard B2, then the walk off it onto pirate goblin D, a stomp. With the old 20, he landed beside the goblin and was hit (`dbg20w10_goblin_d.txt`); 36 to 48 were clean, and 40 is the middle.

The route's `about` says all of this. `COUNTED: level_4` goes from 1205 to 1206, with 0 hits.

**The gate,** after the move and the route and before any test changed (`logs/level4-r18-gate/gate1/`, summary `gate1_summary.txt`). One import first, exit 0 with no `ERROR:` or `WARNING:` line (`logs/level4-r18-build/import_gate.log`). It went exactly as R18.6 predicted:
- `test_level_4`, scratch and plain: 19 checks, 4 failed, 3171 frames. AR13, AR11 and AR12 failed on their old fixtures, then `_defeat_c_and_d()` stopped the run: "one cut did not defeat Archer D";
- `test_menu_end_card`, scratch and plain: 9 checks, EC4 failed, because `level_4_fresh()` expected D at x 8380;
- the walk test passed 26 checks twice, 6147 frames, with the same `COUNTED:` lines (Level 4 1206);
- every other suite kept its count, RF0–RF4 passed, and no forbidden line appeared.

**The test changes** (X25, X27). None is deleted, and no expected value is weakened:

| Where | Old | New |
|---|---|---|
| `LEVEL_4_STARTS["ArcherD"]` (`scorpion_rule_test.gd`), read by `level_4_fresh()` and so by EC4 | (8380, 560) | (8200, 560) |
| `ARCHER_D` (`test_level_4.gd`), read by `_defeat_c_and_d()` (Rudy 70 px left of it) | (8380, 560) | (8200, 560) |
| `BOW_D_RIGHT` | (8410, 488) | (8230, 488) |
| `ABOVE_D` (AR11, AR12), about 42° above D's bow | (8600, 380) | (8420, 380) |
| `BELOW_D` (AR13), about 88° below | (8420, 840) | (8240, 840) |
| `IN_AIM_D` (AR11) | (9100, 840), about 23° below | (8580, 840), about 40° below: at the same offset it would sit in pirate goblin D's patrol |
| AR13–AR12's opening fixture | Archer E stomped first | Archers **C** and E stomped first, with a wait on deck A between (below) |
| AR16 (new) | — | on a fresh Main, Rudy without the sword on ratline B at (7965, 700); D and Space pressed together, Space released after 3 frames and D after 24: within 40 ticks Archer D is dead, and on that tick one more stomp sound, hearts 3, gear NONE |
| LW3 (`test_level_walk.gd`) | `best == t / 60.0` | `best is float and is_equal_approx(best, t / 60.0)`; its header says why |

**One fixture R18.5 did not foresee.** The first run after the re-pins failed AR13, AR11 and AR12 again. AR13 saw D go into DRAWING at Rudy below its aim, and AR12 ended with hearts 1. The cause was Archer C, not D: at the new `BELOW_D`, x 8240, Rudy is 840 px from C (x 7400), inside its 900 px wake range, and in its aim, so C shot him, and the knockback carried him into D's aim. At the old x 8420 he was 1020 px from C. So the block now stomps C first. D may then draw at him by C, so he waits on deck A at x 6100, out of D's range, until D is IDLE with its arrow gone, and then E is stomped as before. The expected values are unchanged.

**A parse error on the first run.** AR16's `dead_on` and `at_death` were already declared earlier in `_ready()`, by AR7. They are now `dead16` and `at16`. The run with the error had not ended by itself at 120 s; the session stopped it.

**Mutations,** each in a fresh copy of this worktree's `game/` and `scripts/` outside the repository, under its own scratch `HOME` (`logs/level4-r18/mutations/`: `mutate_r18.py`, `run_mutation_r18.sh`, `summary.txt`, `results/`). Every replacement matched exactly once.

| # | Mutation | Fails (R18.5's names in bold) |
|---|---|---|
| v0 | none, `test_level_4` | nothing: `RESULT PASS: 25 checks, 0 failed, 4532 frames` |
| d1 | Archer D back at x 8380 | **AR16** (D never dead), AR13, AR11, AR12, then `_defeat_c_and_d()`'s abort |
| d2 | yard B2 widened left to x 8100–8660, over Archer D again | **nothing**: 25 PASS. R18.5's prediction was wrong (below) |
| v0 | none, the walk test | nothing: `RESULT PASS: 26 checks, 0 failed, 6147 frames` |
| w1 | Main saves `_play_ticks + 1` | **LW3** for all five levels (and LW4, whose time line then shows the saved best) |

**Why d2 does not fail AR16.** From ratline B (walk line 700) the full jump peaks with Rudy's feet at y 406, below yard B2's walk line, 380. A one-way yard catches him only when he comes down on it from above, so B2 never stops this jump, wherever it lies. What kept D from being stomped from the ratline was its distance: from x 8380 the jump landed on yard B1 short of it (R18.1, 0 of 99). B2 over D blocked only the hops from yard B1, which AR16 does not take. The probe's B1 hops show the difference: with D at 8200, 7 of 36 stomped D, with D held 4 to 12 ticks (`probe_d_stomp_dA8200.log`). So AR16 checks the run the route takes and the author is most likely to try; it does not check a hop from yard B1. That is listed under "What is unverified".

## The final rerun

After Revision 18's tests and mutations, on 2026-12-19. The earlier final reruns, in the same form, are kept: Revision 16's in `logs/level5-gate/final/` (bracket 01:32:05 to 01:32:25), Revision 17's in `logs/level5-r17-gate/final/` (19:39:37 to 19:40:01). Before this one, one import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line, `logs/level4-r18-build/import_final.log`). Then, from this folder:
```bash
bash logs/level5-gate/run_all_final.sh logs/level4-r18-gate/final
bash logs/level5-gate/summarize.sh logs/level4-r18-gate/final > logs/level4-r18-gate/final_summary.txt
```
`run_all_final.sh` is the gate's `run_all.sh`, which is the shield session's `run_all_r15.sh` pointed at this worktree, with three additions:
- `test_level_5`, in the scratch form in the batch and plain after the bracket;
- `--check level_5`;
- `make_placeholders.py --check` on all four manifests.

The order is the shield session's:
- the real-folder pair brackets everything;
- the walk test runs twice under the scratch `HOME`;
- every other suite runs in the scratch form;
- the round trip, the dust config at `realtime` and the two cost scripts run alone;
- the scratch probe and `test_no_progress_anywhere`;
- then plain: the end card, `test_real_folder_after`, the plain probe, `test_giant_wood`, `test_level_4`, `test_rudy_block` and `test_level_5`;
- the teaching projects;
- the tool checks.

The bracket opened at 20:23:42 and closed at 20:24:03, the times of `real_folder_before.txt` and `real_folder_after.txt`. Outputs, `status.txt` and both walk logs are in `logs/level4-r18-gate/final/`, the summary in `logs/level4-r18-gate/final_summary.txt`.

**What it showed:**
- **Exit status.** Every game test exited 0. The three solution checks exited 0. The three starter checks exited 1, as designed, each on its assertions: E1.2 and E1.3; E2.3; E3.2 and E3.3. Both self-tests, the four `draw_stand_ins.py --check`s and the four `make_placeholders.py --check`s exited 0.
- **Forbidden lines.** A grep of every output for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** `diff` of the summary against the start rerun's (`logs/level5-start/summary.txt`) shows only these lines, each as Revisions 16–18 say, and the cost scripts' timings. Against Revision 17's final rerun, only `test_level_4` (24 → 25 checks) and the walk test's frames (6146 → 6147, Level 4's route one tick longer) differ:

  | Output | Start (`9461db11`) | Revision 16's final | Revision 17's final | Final |
  |---|---|---|---|---|
  | `test_level_walk`, both runs | 21 checks, 4787 frames | 26 checks, 6146 frames; `COUNTED`, `EARLY` and `HITS` lines for `level_5` added | the same | 26 checks, 6147 frames; `COUNTED: level_4` 1206 |
  | `test_level_4`, scratch and plain | 21 checks, 3401 frames | 21 checks, 3401 frames | 24 checks, 4471 frames | 25 checks, 4532 frames |
  | `test_level_5`, scratch and plain | — | 17 checks, 4077 frames | 18 checks, 4226 frames | the same |
  | `draw_stand_ins.py --check level_5` | — | `counts: 16 stand-in` | the same | the same |

  The four `make_placeholders.py --check` lines are new in the summary, empty, and exited 0: the summary keeps the last line of each output.

  `test_levels_list` (5) and `test_menu_title` (9, 123 frames) are at their start counts, now passing with the re-pins.
- **RF0–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends, and still is after the run.

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play                          (both runs)
COUNTED: level_2: 931 ticks in play                          (both runs)
COUNTED: giant_wood: 1329 ticks in play                      (both runs)
COUNTED: level_4: 1206 ticks in play                         (both runs)
COUNTED: level_5: 1214 ticks in play                         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 26 checks, 0 failed, 6147 frames                (both runs)
```
Every `COUNTED`, `EARLY`, `HITS` and `RESULT` line appears exactly twice, once per run. Level 5's 1214 is the gate's and the grey box's, so neither the guard's fix nor Revision 17 changed the route: the settle happens behind Rudy, and the goal line moves nothing. Level 4's 1206 is Revision 18's retuned route (1205 before); LW3 passes on it with the exact comparison too, so X27 did not decide it.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
```

### The cost scripts

Both exited 0 in the bracket:
```
PASS  budget: 0.0044 ms per scorpion per frame (at most 0.0046) <= 0.05 ms, at 8 scorpions CHASING, view off
  effect_a           - game_off           +0.0080 ms  (round-mean ranges apart)
  effect_b           - game_off_running   -0.0000 ms  (round-mean ranges overlap: not told apart)
```
At the start rerun they were 0.0045 ms, effect A +0.0073 ms and effect B +0.0019 ms; at Revision 16's final, 0.0042 ms, +0.0060 ms and +0.0008 ms; at Revision 17's, 0.0040 ms, +0.0068 ms and +0.0004 ms. Neither script loads Level 4 or Level 5, so these are run-to-run spread.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 26 checks, 0 failed, 6147 frames` each |
| `test_level_5.tscn 60 300`, scratch then plain | `RESULT PASS: 18 checks, 0 failed, 4226 frames` each |
| `test_rudy_block.tscn 60`, scratch then plain | `RESULT PASS: 12 checks, 0 failed, 792 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 3882 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 25 checks, 0 failed, 4532 frames` each |
| `test_level_2.tscn` | `RESULT PASS: 17 checks, 0 failed, 1479 frames` |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 (6933 ticks) / 108 (6517 ticks) / 66 (642 ticks) / 20 (953 ticks) |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS |
| run dust config at 60 and realtime / state | `0 failure(s)` each / 14 PASS |
| input map / level flow | 4 / 5 (496 frames), `RESULT PASS` |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9 (1150 frames), 6 (842 frames), 3, each `RESULT PASS` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | 1, then 2, `RESULT PASS` |
| `test_save_guard` | `RESULT PASS: 4 checks, 0 failed` |
| game best / pause / title / unwritable | 4 (386 frames) / 2 (239) / 5 (216) / 2 (176), `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 (123 frames) / 7 (203 frames), `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1488 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | 3 PASS each |
| `test_no_progress_anywhere` | `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | budget PASS, 0.0044 ms per scorpion per frame (at most 0.0046) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0080 ms (ranges apart); effect_b − game_off_running −0.0000 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` / `level_5` | `counts: 11 stand-in` / `15` / `20` / `16`, exit 0 each |
| `make_placeholders.py --check` on the four manifests | exit 0 each; it reports every stand-in as `replaced`, as Revision 7 says |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/level4-r18-gate/final/`):
- **`ERROR: N resources still in use at exit`**, 43 lines (N from 1 to 7; 44 at Revision 17's final, 45 at Revision 16's), with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it. Both `test_level_4` runs show it (7 resources), as most game tests do.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`. WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests (their fixtures' unreadable, newer and unwritable files), and **`WARNING: Exponent too high`** in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` line appears. The imports in `logs/level5-build/`, `logs/level5-r17-build/` and `logs/level4-r18-build/` have no `ERROR:`, `WARNING:` or forbidden line.

## How to play it

The author plays by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-5-05cecb/fall-2026/shuai-z/play-home godot --path game
```
- **This worktree's `../play-home` holds the author's own play save,** now with Levels 1–5 completed (346 bytes, SHA-256 `7e05ca6f…012dcd`, written by their play after Revision 18). Before that play it held Levels 1–3 (SHA-256 `56eac014…`), unchanged by their play of Level 4 after Revision 17, which they did not finish. With every level completed, Continue runs the last level, Level 5 (M3); Level 5's card returns to the title. New journey runs Level 1.
  - For the "no Level 5" report, the session had added a `level_4` entry to that save (the walk test's time, 1205/60 s) so that Continue ran Level 5. After Revision 17 it put the author's save back as it was (SHA-256 `56eac014…`), so that Level 4's goal line is seen first. Both versions are in the session's scratchpad: `play-home-progress.before-skip.json` and `play-home-progress.with-level4-skip.json`.
- **Every level starts without gear.** In Level 5 the sword is 200 px to the right of the start.

What to look at:
- **Archer D** (Revision 18), the second archer up the pirates' rigging, now on yard B1 left of the mast, with nothing over it. From ratline B, a running jump toward it comes down on its head; a short hop from yard B1 can too.
- **Level 4's goal line** (Revision 17): the strip at the top as the level starts, and again on landing on the pirates' ship, with the count. Whether it is read in time, sits well below the hearts, and fades out quietly is for play to judge.
- **The chase:** the wall appears when Rudy passes x 900 and stays at the screen's left edge while he runs. Stop, and it reaches him: the ground goes, he falls, one heart, back at the start. Whether it presses without feeling unfair is for play to judge.
- **The two gaps and the goblins** on the way down, and the waystone at the foot, where the wall stops.
- **The settle** (Revision 17): at the foot of the pass the wall shudders twice, then fades under the powder in about 1.6 s. Walking back up the pass afterwards, the ground holds.
- **The guards:** a cut from the front sparks and does nothing. Jump over one and cut it from behind before it turns (0.8 s), or stomp the helmet. Its touch is a hit, front or back.
- **The tower:** the health pack, and the far gate behind the circle.
- **The stand-ins at game scale,** above all the wall, the guards' frames and the two skies.

**In the main checkout, after the merge** (added by the main session), the same command uses that checkout's own folder, which does not exist yet and so holds no save:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home godot --path game
```

## How a level session uses the contract

This is the earlier handoffs' section, still true, with what this session learned added. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11, 14, 15 and 16 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions, at the real camera positions, for the author to look at before playing. Level 5's is `logs/level5-build/mock/mock.py` in `level-5-05cecb`; Level 4's is `logs/level4-mock/mock_frames.py` in `level-4-1fa5d7`. Both are untracked, like every log.
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death.
5. **Every suite in the bracket,** with the walk test twice.

**A new shot** (from Revision 15): a projectile that the shield should stop calls `rudy.block_shot(travel)` first, with its direction of travel, and `take_hit()` only if that returns false, as `spore.gd:91` and `arrow.gd:94` do. A hazard that the shield should not stop calls `take_hit()` alone. Either is the level's own file; `rudy.gd` does not change for it.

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
- **H6: once a level is a middle level, keep it a middle level.** The last card's rule lives in LW4 and LW5, which follow the list, so the next level appended does not re-pin those rows again.
- **A "follows" row can fail on its setup, not its own assertion.** The probe must read the abort line, not only the failed check IDs.
- **Main's single `Portal` can still be gated.** A subclass of `Portal` in the level's own folder holds the circle shut without touching Main (R11.1, P3).
- **One-way terrain and projectiles.** `intersect_shape()` returns one-way shapes too. To let a projectile pass them, find the shape's `CollisionShape2D` with `shape_find_owner()` and `shape_owner_get_owner()`, and read its `one_way_collision`.
- **A test that ends the level cannot check what comes after in the same Main.** COMPLETE ends play, so a rule after "the circle opens" needs its own fresh Main.
- **A guard on the setup turns a mutation's abort into a named failure.**
- **`make_placeholders.py` wants an origin strictly inside the canvas.**
- **Tune a route with a scratch walker and a step language,** and pick the middle of the window that works.
- **A second pickup needs no change to Main.** A second instance of `sword_pickup.tscn` under `Enemies` gives the sword by itself and comes back after a death through Main's reset of `Enemies` (Revision 12). Remember that `level_4_fresh()`-style helpers count the nodes under `Enemies`.
- **"I got up at the start" is usually M-11, not a bug.** Probe it before changing anything.
- **Aim a projectile at the player only within a range of angles** (Revision 13).
- **Run a pickup's own checks before any fixture that uses that pickup.** Find a node by name when a mutation may move it.

**What Revision 14 learned:**
- **A level can grow without a new scene system.** Moving a frozen scene's stretch into another scene, node for node, keeps its rules: the scorpion's code and the dunes stayed frozen, and DS1 ties the copy to the original by its seeds, places and ground. The frozen scene stays useful as a test stage, loaded by path.
- **Removing an id from the list is a bigger change than adding one.** Besides the list rows and the cards, it reaches the save tests (SG4, WR1, NW2), whose ids must be in the list to be written, and fixtures whose only completed level was that id (TM8, which then hid Continue).
- **A test that passes can stop testing anything.** NW2 still passed with `dunes`, because a record of an id outside the list is refused anyway; only reading found it.
- **A scene outside the list ends as the last level** (`next_path()` gives `""`), so rows that run on a stage read the last card's lines. That makes R14.4 and R14.5 independent of the list from now on.
- **Keep an id the tools know.** Renaming `giant_wood` would have made both art tools refuse its manifest, whose `level` must be in the list (J2).
- **A ray that starts inside a `WorldBoundaryShape2D`'s half-plane does not hit it** (`hit_from_inside` is false).
- **A still quicksand pit reads as ground to the scorpion's ray.**
- **Rename a variable with care in a long test.** A regex rename also changes message strings and comments.
- **Look at the art where the camera stops.** The camera stops at the bound, so art placed near it is cut; mock frames at the real camera positions show it.

**What Revision 15 learned:**
- **A new move can leave every old suite's count alone.** Put a new move's tests in a new suite, and add only the checks that need a level to that level's suite.
- **A state inside PLAY is cheaper than a new `Mode`.**
- **A query that changes nothing keeps one writer.** `block_shot()` only answers; `take_hit()` stays the one writer of hearts and gear.
- **GDScript lambdas capture locals by value.** A lambda passed to `until()` cannot set an outer local: it sets its own copy. Put what it records in a `Dictionary` declared outside and set its entries.
- **`until()` checks its condition before its first wait.** After pressing a key, `await wait(1)` before anything that reads its effect.
- **A pickup's signal fires before Rudy's tick.**
- **Know a goblin's patrol before standing in its way.**
- **A guard still turns an abort into a named failure.**
- **Do not name a variable `floor`.** It shadows the built-in function, and Godot warns.

**What Level 5 learned:**
- **The prediction held exactly.** With Level 4 kept a middle level by H6, appending Level 5 re-pinned only LV1, LV4 and TM7. Nothing followed. Level 6 should be the same (below).
- **Every level starts without gear.** A fresh Main and `respawn_at()` both give NONE, so the old handoff's "Rudy can block from Level 5's first tick" was wrong. Put the sword where the level should give it.
- **A hazard that follows the player can live in the level.** The GDD's screen that scrolls on its own became a wall under `Enemies` that cuts the level's own ground (`PassGround`, a `WoodGround` subclass). Being caught is then Main's own fall, Main's reset brings the wall back, and Main and the camera did not change.
- **A lead keeps a chase on screen.** A wall at a fixed 480 px/s falls off screen behind a runner within seconds; "never more than 840 px behind" keeps it at the left edge (R16.1).
- **The level is processed before Rudy.** Main's child 0 is the level, so within a level script's tick Rudy's position is the one from the tick before. A rule about where he is relative to a moving thing must compare positions from the same instant. The shield guard compared his old position with its own new one and missed crossings ("The shield guard's crossing"). The probe passed by luck of timing; a test by input with exact tick numbers found it.
- **An enemy marches while Rudy gets up.** After a death, Main resets `Enemies`, then Rudy's respawn runs for about 42 ticks, and the enemies move all that time. "Back at its start" must be read on the tick the reset brings it back (the first tick it is alive again), not when he is back in play.
- **The lambda trap still catches.** Revision 15's lesson was known and was still broken once, in SH5, where it hid the very failure v12 was meant to show. After writing a lambda for `until()`, look for `=` inside it.
- **A setup step inside one check's part should fail that check, not the run,** when the parts after it are independent. Otherwise a mutation is caught, but not by the check the brief names (v12, v16).
- **Mock frames found three problems before any play:** a repeated stone that read as a dotted line, gaps that read as pale empty sky, and too many chunks at the wall's front.
- **`level_5_fresh()` counts the nodes under `Enemies`** (10), as `level_4_fresh()` does. A new node there changes it.
- **(Revision 17) A goal the player cannot see needs saying early.** Level 4's circle has been gated since Revision 11, and every test knew it, but the author's first play from Level 1 stopped at a dark circle with no idea why. A rule that holds the player back needs a sign at the start, not only at the place it bites (as Revision 8 found for the health pack).
- **(Revision 17) Ground a hazard took must come back when the hazard goes,** or it is a trap the player cannot see: the pass's art was never cut, so after the wall the pass looked whole while its collision was still gone (U2).
- **(Revision 17) In one long test function, every new name must be new to the whole function.** `test_level_5`'s checks share one `_ready()`, and GDScript refuses a name declared again in the same scope even far below. The run then stops before any check, with only a parse error in the log.
- **(Revision 17) A scene's default can make a mutation test the wrong thing.** With `Band` visible in the scene, "the line never shows" behaved as "never hides". Hide what only a script should show, and read why a mutation failed, not only that it did.
- **(Revision 18) Check that every stompable enemy can be stomped by input.** Rudy's jump is always the full 294 px, so a one-way platform less than that above an enemy's head turns every jump from beside it into a landing on the platform. Level 4 shipped with Archer D sword-only, against H1, and only play found it.
- **(Revision 18) Moving one enemy moves its fixtures into other enemies' reach.** AR13's fixture followed Archer D 180 px left and came within Archer C's 900 px wake range, so C shot him and spoiled a check about D. After moving a node, check each moved fixture against every enemy's range, not only the one it follows.
- **(Revision 18) A mutation's premise is a prediction too.** d2 put yard B2 back over D and AR16 still passed: from the ratline the jump's feet never rise above B2, so B2 never caught it. What had kept D safe from that jump was its distance. Read why a mutation passed before calling the check weak.
- **(Revision 18) Compare saved floats with a tolerance.** Godot 4.7.2's JSON parser reads 6 % of whole-tick times back a little off, so an exact `==` on a time read from a save passes or fails by the tick count's luck.
- **(Revision 18) When a route is hit, print every tick in a copy.** A one-off per-tick print of Rudy, the archers' states and their arrows, added to a copy of the walk test, showed in one run which arrow hit him and when; the `STEP` lines alone did not.

## Level 6, predicted

Not probed; its session's probe decides. With `level_6` appended after `level_5`:
- **re-pinned:** LV1 and LV4 (the list), and TM7. TM7's fixture's "every level" gains `level_6`, and Continue then runs Level 6. Its expected value and its arrival check (`level_5_fresh()` today, with `LEVEL_5_START`) change to Level 6's, with a Level 6 branch in `_continue_to()`;
- **unchanged:**
  - R13.7, EC4, R14.4 and R14.5, as for Level 5;
  - `test_level_5`, which never presses Enter on Level 5's card;
  - every row that reads Level 1's or Level 2's card;
- **follows the list, no re-pin:** LW4 and LW5. The walk test then has 31 checks;
- **Rudy starts Level 6 without gear,** like every level. Voss's bolts and beam (R10.2) are blockable only if they call `block_shot()` ("A new shot", above);
- **likely X items, unknown until probed** (R10.3):
  - Voss's health shown on screen would be the HUD's;
  - credits after Level 6 would be Main's and the HUD's. Without them, Enter on Level 6's card returns to the title, as D4 says.

## The main session's check, 2026-12-19

Claude Code wrote this section in the main session, after the author asked it to look at this session's hand-over ("第5关做完了，你看一下共享笔记", "Level 5 is done, look at the shared notes"). The check came before the merge, and the merge waited for the author's word. Its scripts and logs are outside the repository and are not committed. The mutations are this session's (`logs/` in its worktree); the main session did not rerun them.

**Scope.** Every file `ec81f74f` changes falls under the revision that names it:
- `CHANGE-BRIEF.md` only gains Revisions 16–18 at its end; no earlier line changes;
- `game/shaders/`, `teach/`, `scripts/`, Rudy's files, `game/animations/`, Main, `game/ui/`, the save module, the scorpion's files, `dunes.tscn`, `project.godot`, `export_presets.cfg`, both tools, and Level 4's `archer.gd`, `arrow.gd` and `gated_portal.gd` are unchanged;
- outside Level 5's footprint, the changes are X20–X27: `test_level_5` (X20); LV1, LV4, TM7 and the `LEVEL_5_*` helpers (X21); Level 4's `Objective` and `objective_banner.gd` (X22); OB1–OB3 (X23); Archer D's one line in `level_4.tscn` (X24); the fixtures that follow it and AR16 (X25); Level 4's route (X26); LW3's comparison (X27);
- no check is removed from any test, and no expected value is weakened: the re-pins change the list, TM7's fixture and expected level, and the places that follow Archer D.

**A clean copy.** `git archive ec81f74f` of this folder was unpacked into a scratch folder, so no uncommitted file from any worktree could help it, and put in a throwaway git repository to show what an import adds:

| Check | Result |
|---|---|
| Import of `game`, `teach/solution`, `teach/starter` | exit 0 each, no `ERROR`; `git status --short` shows nothing outside `logs/` and `../scratch-home/`, before and after every suite |
| The walk test, twice under the copy's scratch `HOME` and once plain | `RESULT PASS: 26 checks, 0 failed, 6147 frames` each; `COUNTED:` 734, 931, 1329, 1206, 1214 each time |
| `test_level_5`, scratch and plain | `RESULT PASS: 18 checks, 0 failed, 4226 frames` each |
| `test_level_4`, scratch and plain | `RESULT PASS: 25 checks, 0 failed, 4532 frames` each |
| `test_level_2`, `test_giant_wood`, `test_rudy_block`, scratch and plain | 17 PASS in 1479 frames, 22 in 3882, 12 in 792, each |
| Every other suite in `CLAUDE.md`'s list, in the bracket | the counts of "Every test, with its result" above: clips 51, states 99, edges 108 and 66, pin 20, checks 141, input map 4, R13 9 PASS in 1150 frames, R14 6 in 842, the end card 9 in 1488, the title 9 in 123; the audit's digest `3793a39b…` |
| The teaching projects | solution 3 of 3 on each exercise; starter fails 2, 1 and 2, on assertions |
| `make_placeholders.py --self-test`; `draw_stand_ins.py --self-test`; `draw_stand_ins.py --check` on `level_2`, `giant_wood`, `level_4` and `level_5`; `make_placeholders.py --check` on all four manifests | all exit 0; `counts: 11`, `15`, `20` and `16 stand-in` |
| Forbidden lines | none. The `ERROR:` lines are only "resources still in use at exit" (53) and WR6's `level_9` line (2) |
| Costs | scorpions 0.0044 ms (at most 0.0046) against 0.05; effect A +0.0062 ms, ranges apart; effect B +0.0023 ms, ranges overlap. Neither script loads Level 5 |
| The author's real save | unchanged at both ends, `99dac845…389402` |

**The merge** came after this check, on the author's word, as a fast-forward. An import in the main checkout afterwards exited 0 with no `ERROR` and added no file.

## What the next run may rely on

- **Level 5,** as "Level 5 as built" says, last in the list. `Avalanche`, `PassGround` and `ShieldGuard` are its classes. Each keeps its state read-only to everything else.
- **The settle** (Revision 17): `Avalanche` has a SETTLING state between RUNNING and SPENT, and its SPENT mends the pass.
- **Level 4's goal line,** `ObjectiveBanner` in `objective_banner.gd`, a `CanvasLayer` in Level 4's scene. It reads Rudy's position and the circle's guards and changes nothing.
- **`test_level_5`:** 18 PASS, 4226 frames, scratch and plain. Each of v1–v26 fails its named checks.
- **`test_level_4`:** 25 PASS, 4532 frames, scratch and plain. Each of o1–o5 fails its named check, and d1 fails AR16.
- **Archer D at (8200, 560)** (Revision 18). Any fixture near it is within Archer C's 900 px wake range west of x 8300.
- **From `scorpion_rule_test.gd`,** a test that reaches Level 5 uses `LEVEL_5`, `LEVEL_5_START`, `LEVEL_5_STARTS`, `LEVEL_5_SWORDS`, `LEVEL_5_PACK`, `LEVEL_5_FRONT` and `level_5_fresh()`.
- **The walk test:** 26 PASS, with Level 1 734, Level 2 931, Giant Wood 1329, Level 4 1206 and Level 5 1214 on both runs. LW3 compares the saved best with `is_equal_approx` (X27).
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it). The main session updated `CLAUDE.md` for this list after its check and the merge (its history line says so):
- **"Every run":** "its lists of what Levels 2–4 and Revisions 14 and 15 learned" gains Level 5.
- **The level list,** wherever it is named: five ids, `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5`.
- **"Level 4, The port and the crossing":** "It is the last level in the list … its own card returns to the title" is no longer true. Its card now leads to Level 5, and Continue reaches Level 4 only when it is the first level with no best time.
- **A bullet for Level 5** in "Project context", from "Level 5 as built" above: the snow wall and its settle (SETTLING, then SPENT with the pass mended), `PassGround`, the shield guard and its crossing rule, two swords, one waystone, the pack on the tower, 16 stand-ins (`tools/stand_ins/level_5.py`).
- **"Level 4, The port and the crossing":** a sub-bullet for the goal line (Revision 17): `objective_banner.gd` and `Objective` in `level_4.tscn`, the start line for 4 s and the boarding line with the count, `Band` hidden in the scene. And Revision 18: Archer D stands at (8200, 560), out from under yard B2, so it can be stomped.
- **"Rudy's state machine":** the shield guard extends `Goblin` too, so the sword reaches it; its `defeat()` refuses a cut from its front.
- **"Godot 4 names"** (or "Project context"): the level is Main's child 0 and is processed before Rudy, so a level script reads his position from the tick before.
- **"One authority":** rows for the snow wall's `state` and `front` (`avalanche.gd`; `state` read-only), a pass block's `cut` (only the wall, through `cut_to()` and `mend()`; `cut` read-only), a shield guard's `state` (`shield_guard.gd`; read-only), and the goal line's `Band` `visible`, `modulate.a` and `Text` (`objective_banner.gd` only).
- **The test list:**
  - `test_level_5.tscn 60 300`, 18 PASS (AV1–AV8, SH1–SH9, FP1; Revisions 16 and 17), in the bracket under the scratch `HOME` and plain after;
  - `test_level_4.tscn 60 300`, 25 PASS: SW1, SW2, AR1–AR16, PG1, GC1–GC3, OB1–OB3 (Revisions 11–13, 15, 17 and 18);
  - the walk test's count, 26, with `COUNTED` `level_4` 1206 and `level_5` 1214; and the walk test's bullet: LW3 compares with `is_equal_approx` (Revision 18, X27);
  - `--check level_5` with `counts: 16 stand-in`;
  - the Level 5 helpers from `scorpion_rule_test.gd`.
- **The re-pin blocks:** add "Level 5's re-pins (R16.5)": LV1, LV4 and TM7, from "The re-pins (R16.5), file by file" above. And "Revision 18's re-pins": the fixtures that follow Archer D (`LEVEL_4_STARTS`, AR11–AR13's, with C stomped first) and LW3's comparison, from "Revision 18" above.
- **"Ownership":** the walk test changed once more, by Revision 18's X27.
- **"Out of scope":** "Level 5 is next, from this branch, then Level 6" becomes "Level 5 is done; Level 6 is next", and its pointer to "Level 5, predicted" becomes "Level 6, predicted".
- **"Unconfirmed":** Level 5, Archer D and Level 4's goal line were played once each, after Revision 18, and the author found no problem; what that one play does not settle is below.
- **The play command** for this worktree is the one above. The main checkout's stays as `CLAUDE.md` gives it.

**Not in this session's footprint, for later documents:** R10.4 changes pitch ledger item 4 (Level 5) from dropped to changed once it is merged, with a `FRICTIONAL.md` entry: built with stand-in art, the chase as a wall in the level, the fortress with one waystone, no blacksmith, no high road, no staff stand. Neither file was touched here.

## For the sound work

- **Designed for Level 5 and not built:** the avalanche's rumble, and a shield clank for a refused cut. A clank sound would go where `defeat()` shows `Clank`. SH3 counts only `stomp` sounds and SH4 counts `hurt` sounds, so neither would re-pin.
- **A block sound,** SFX-BLOCK (`../assignment-8/pitch/GDD.md:343`), designed and not built (B6, D6). The place for it is the shot's branch where `block_shot()` returned true, in `spore.gd` and `arrow.gd`. That needs a dated revision first.
- **A heal sound** (from Level 2). `health_pack.gd` plays `pickup` today. A heal sound re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1 and FP1 do not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Level 3 and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second stand; a new pickup sound would re-pin it too.
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`).

## What is unverified

- **Level 5 in play.** Played once, to the end, after Revision 18; the author found no problem. No window was opened in this session, and no test judges these; they rest on that one play:
  - whether the chase presses without feeling unfair, with the wall at the screen's left edge;
  - whether the settle looks good: the two shudders, the fade and the powder (Revision 17). No test reads the powder, by R17.5;
  - whether the guard's 0.8 s turn leaves time for "over, turn, cut" by hand (G4 did it in 28–36 ticks by script);
  - whether the stand-ins read at game scale: the wall over Rudy, the guards' frames and their `flip_h`, the gap shades, the two skies and their fade.
- **Archer D in play** (Revision 18). AR16 and the route stomp it by script from ratline B. The author finished Level 4 after Revision 18 and found no problem; how they beat D (stomp or cut) was not recorded.
- **A hop from yard B1 onto Archer D** is not checked. AR16 takes only the run from ratline B, which yard B2 can never block ("Why d2 does not fail AR16"). The probe found B1 hops that stomp D (7 of 36), but no test keeps that true.
- **Level 4's goal line in play** (Revision 17). The author played Level 4 from its start after Revision 18 and found no problem. Two things no test checks:
  - OB2 and OB3 board by fixture. The walk test boards by the rope swings, by input, but does not read the line;
  - if the player pauses while a line shows, the line stays up, because the pause stops its count. It and the HUD are both on canvas layer 1, and which is drawn on top was not checked.
- **The route skips the tower.** The walk test passes under it and FP1 places Rudy on it. No check walks to the pack by input.
- **GuardC to GuardE** are measured only by the walk test's route (no hit). SH1–SH9 use GuardB, and SH9 and AV7 use GuardA.
- **The chase a second time.** AV4 shows the wall waiting again after a death in the pass, and AV7 after a death past the waystone. No check runs the whole chase again by input after a respawn at the start.
- **The cost scripts** do not load Level 5. The snow wall and five guards are not costed.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
- **Level 6's prediction,** above, is not probed.
