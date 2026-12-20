# HANDOFF — Level 6, Ambervale, after (brief Revisions 19 and 20)

Claude Code (Claude Opus 5.5) wrote this at the end of the Level 6 session, on 2026-12-19. The session ran in the worktree `level-6-98476b`, on branch `claude/level-6-98476b`, from `e9a55cad` (`CLAUDE.md` and `HANDOFF.md` after Level 5's merge). Level 5's handoff, which this one replaces, is in git: `git show e9a55cad:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Below, the sections a later session needs are carried forward with what this session learned added: "How a level session uses the contract", "For the sound work" and "What is unverified". After the merge, on 2026-12-20, Claude Code in the main session corrected "Committed and merged", added its check of `3b95fb82` on a clean copy, and noted on the list for `CLAUDE.md` that it was done.

**The task.** Revision 10 opened Levels 4–6 one at a time (L1). Level 5 is merged, so the main session started this one for Level 6, id `level_6`, the last level. As every level session does, it reran the handoff's tests, probed on throwaway copies, and drafted a dated revision before editing anything. The author accepted Revision 19 on 2026-12-19 as drafted, with Claude's recommendation for each of Y1–Y10 ("接受，开始做", "accept, start").

**Revision 20.** CM1, the camera check, was first written as "within 60 ticks the view's left edge is 5600 ± 0.5". On the built level it took 73 ticks. Claude had guessed 60 from a probe's rough "40–50". Claude asked how to fix it. Its recommendation was 90 ticks at ± 0.5. The author chose "60 帧内，放宽到 ±2 px" ("within 60 ticks, widened to ± 2 px"). Revision 20 records that choice, and the test follows it.

**Committed and merged.** After playing Level 6, the author said "提交" ("commit") on 2026-12-20. This work, this file included, was then committed on this branch as `3b95fb82`. Before that word, the session ran no git command that writes. The main session then checked `3b95fb82` on a clean copy ("The main session's check", below), and on the author's word ("合并", "merge") fast-forwarded `shuai-z/assignment-10` from `e9a55cad` to it. Nothing was pushed or tagged. (This paragraph said "Nothing is merged, pushed or tagged" until the main session corrected it after the merge.)

**Where it stands:**
- **Level 6 is built** as R19.2 says. Its pieces:
  - a short approach: three shield guards, the dig's two crumbling ledges, and the health pack on a mound;
  - the arena, x 5600–7520, exactly one screen wide, with a crater, two one-way platforms, and a crystal gate that closes behind Rudy;
  - **Aldric Voss**, in three phases at 24, 16 and 8 health: amber volleys; then shards and spike lines; then the outer floors crumble and a beam sweeps at head height. Every attack glows first. After each round of attacks he kneels, and only then can the sword cut him, 2 health a swing;
  - the bar with his health at the top centre, and the circle that appears where he fell.

  It is last in the list. Level 5's card leads to it, and its own card returns to the title.
- **The camera** (X28): once Rudy passes x 5600, Main's camera eases onto the arena and stays there. Main reads `Bounds/ArenaLeft` from the level. A level without that marker is unaffected, and every earlier suite kept its count.
- **The art** is 19 stand-ins drawn in code (`tools/stand_ins/level_6.py`), over the grey placeholders. `--check level_6` reports `counts: 19 stand-in`.
- **`test_level_6`**, the new suite (X29), passes 22 checks in 8029 frames, both scratch and plain:
  - VS1–VS16, Voss;
  - AS1, the arena stand;
  - BB1, the bar;
  - DL1, a dig ledge;
  - LP1, the pack on the mound;
  - CM1 and CM2, the camera.

  Every one of y1–y28 makes its named check fail.
- **The re-pins** are exactly R19.5's three rows, LV1, LV4 and TM7, plus X30's constants and `level_6_fresh()`. Nothing followed.
- **The walk test** passes 31 checks twice, with the same `COUNTED:` lines: `level_1` 734, `level_2` 931, `giant_wood` 1329, `level_4` 1206, `level_5` 1214, `level_6` 3511.
- **Every other suite** keeps its count, frame counts included.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **Played once, from Level 1 to the end of Level 6.** The mock frames were sent before play (`logs/level6-build/mock/contact.png`). The author played under this worktree's `../play-home` and found no problem: "我试完了第6关，没有发现什么问题。可以的，是一个可以用的版本。" ("I've played Level 6 and found no problem. It's fine, a usable version.")
  - The play began at 00:01:37 on 2026-12-20, the time in the play's own terminal output. That was after the final rerun (23:52:57–23:53:23 on 2026-12-19). No file under `game/` or `tools/` changed between them.
  - Its save, written at 00:08:37, holds all six levels: 394 bytes, SHA-256 `479e2f7f…41614f8`. Level 6 took 184.03 s ("How to play it").

## The start of the run

Before planning, the session reran every test in Level 5's handoff, in its bracket and forms, on `e9a55cad`. The rerun is in `logs/level6-start/rerun/`, with its summary in `logs/level6-start/summary.txt`. The results:
- the three imports exited 0, with no `ERROR:` line;
- every game test exited 0 with that handoff's counts, line for line:
  - the walk test, 26 PASS twice, `COUNTED` 734 / 931 / 1329 / 1206 / 1214;
  - `test_level_5` 18 in 4226 frames, `test_level_4` 25 in 4532, `test_giant_wood` 22 in 3882, `test_level_2` 17 in 1479, `test_rudy_block` 12 in 792;
  - clips 51, states 99, edges 108 and 66, pin 20, checks 141;
  - R13 9 in 1150 frames, the end card 9 in 1488, the title 9 in 123;
- the audit's digest was `3793a39b…`, unchanged;
- RF0–RF4 passed on the author's `progress.json`: 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests passed, and `--check` exited 0 for `level_2` (11), `giant_wood` (15), `level_4` (20) and `level_5` (16).

**The probes,** on throwaway copies outside the repository, are R19.1 in the brief (`logs/level6-plan/`). In short:
- copy A, the suites with a stand-in `level_6`: they failed exactly LV1, LV4 and TM7, as Level 5's handoff predicted;
- copy B, adding X28 and a grey-box level: still only those three, so X28 changes nothing for Levels 1–5;
- copy C: a bot beat Voss with no hit, using four landings. The real walk test crossed the grey box in 3526 ticks.

## Files changed

From `git status --short .`. Tracked files changed:
```
 M CHANGE-BRIEF.md                    Revisions 19 and 20, at the end; no earlier line changes
 M game/app/levels.gd                 one entry, level_6, after level_5
 M game/app/main.gd                   X28: _arena_left (:95, :128), _hold_camera() (:400-405), called at :178 and in _snap_camera() (:392)
 M game/tests/scorpion_rule_test.gd   X30: LEVEL_6, LEVEL_6_START, LEVEL_6_STARTS, LEVEL_6_SWORDS, LEVEL_6_PACK, LEVEL_6_HOME, LEVEL_6_FRESH (:77-87), level_6_fresh() (:321)
 M game/tests/test_levels_list.gd     LV1, LV4 re-pinned (R19.5)
 M game/tests/test_menu_title.gd      TM7 re-pinned, and a Level 6 branch in _continue_to() (R19.5)
```
New files:
```
?? game/content/level_6/                  the level: scripts and their .uid files, scenes, art/ (19 PNGs with their .import files, placeholders.json, stand_ins.json)
?? game/tests/level_routes/level_6.json   the route, 141 steps, max_ticks 6000
?? game/tests/test_level_6.gd             X29, 22 checks
?? game/tests/test_level_6.gd.uid         made by the import; commit it with the test
?? game/tests/test_level_6.tscn
?? tools/stand_ins/level_6.py             19 drawing functions
?? logs/                                  every log; never committed
```
`../scratch-home/` (beside this folder) is the tests' scratch `HOME`, and `../play-home/` is the author's play `HOME`. Neither is committed.

The level's scripts, all in `game/content/level_6/`:

| Script | What it is |
|---|---|
| `voss.gd`, `voss.tscn` | Voss. Extends `Goblin` |
| `amber_bolt.gd` | a bolt; three are Voss's `top_level` children |
| `amber_shard.gd` | a shard; three |
| `amber_beam.gd` | the beam: its line, then its bar |
| `crystal_spikes.gd` | the crater's spike line |
| `arena_gate.gd` | the crystal gate |
| `arena_floor.gd` | the two outer floors that crumble |
| `arena_stand.gd` | extends `SwordPickup`; fills again 180 ticks after it is taken |
| `voss_portal.gd` | extends `GatedPortal`; hidden while locked |
| `voss_bar.gd` | the health bar, a `CanvasLayer` |
| `dig_ledge.gd`, `dig_ledge.tscn` | extends `CrumblingLedge`; only its art differs |
| `level_6.tscn` | the level |

## Level 6 as built

As R19.2 says, with its layout table and its things table. What this session found or decided beyond R19.2:
- **19 art rows, not 18.** R19.2's art table lists 19 rows, but its count line says "18 rows", and R19.6 expected "18 `stand-in`". The table is right, and the build follows it: `--check level_6` gives 19.
- **Two origins moved one row inward.** `make_placeholders.py` wants an origin strictly inside the canvas, as Level 4 found. `ENV-DIGGERS` was moved from (480, 300) to (480, 296), and `ENV-AMBER-HEART` from (240, 360) to (240, 356). On screen the art moves by 2 px.
- **The attack slot is 150 ticks,** as R19.2 says. The prototype's was 151, one too many, and was corrected before the build.
- **The bar is processed after Rudy.** `VossBar` has `process_physics_priority = 1` in `level_6.tscn`, so a cut shows on the bar in the same tick. At priority 0 the bar lagged by one tick, and BB1 caught it (mutation y27). The session checked that 4.7.2 has the property, with a probe outside the repository.
- **The arena stand counts from the tick after the take.** The pickup's signal arrives before the stand's own tick, so the stand's countdown lost its first tick and the stand was back after 179 ticks. AS1 found this. The stand now records `Engine.get_physics_frames()` at the take and does not count on that tick (`arena_stand.gd`).
- **Shapes change with `set_deferred()`.** The gate's and the floors' collision shapes, and Voss's `monitorable`, are changed during physics callbacks, so they change at the end of the tick.
- **The beam's state outlives its look.** BEAM lasts until the bar has crossed the arena and is hidden. Tests that wait for the next beam must wait for BEAM to end first (VS13).
- **Read-only fields** have setters that push an error: Voss's `state`, `health`, `phase` and `awake`, and the bar's `lit_pips`. Tests also read `aiming` and `direction`. Only `amber_beam.gd` writes them, and on the bolts only `amber_bolt.gd` writes `direction`.

## The X28 gate, before the level

X28 was built first, on its own, and gated against the start rerun (`logs/level6-x28/`, summary `logs/level6-x28/summary.txt`). `diff` against the start summary shows only the two cost scripts' timings: scorpions 0.0044 ms against 0.0043, and the effects' run-to-run spread. Every count and every frame count is the same. The walk test gave 26 checks twice, 6147 frames, with the same `COUNTED:` lines. No level had `Bounds/ArenaLeft` yet, so `_hold_camera()` returned at once everywhere.

## The gate after the level, before the re-pins

After the level, its art and its route, every suite ran in the bracket (`logs/level6-build/gate/`, summary `logs/level6-build/summary.txt`). Against the start, `diff` shows only:
- `test_levels_list` 5 checks, 2 failed: LV1 (`[… "level_5", "level_6"]`) and LV4;
- `test_menu_title` 9 checks, 1 failed: TM7, where Continue ran `level_6`;
- the walk test, 31 checks twice, 9802 frames, with `COUNTED: level_6: 3511` added. The route was made again on the built level from the bot's (`logs/level6-build/bot/`), so it is 3511 ticks, not the grey box's 3526;
- the effects' timings.

These are exactly R19.5's rows, as R19.1 showed. Nothing else failed, and no forbidden line appeared.

**The stand-ins changed no `.import` file and no uid.** Level 6's art is new and untracked, so `git diff` cannot show this. The session listed the 19 `.import` files with SHA-256 before and after drawing the stand-ins and importing (`logs/level6-build/import_before_standins.sha256`, `import_after_standins.sha256`). The two listings are byte for byte the same. Each `.import` file holds its uid, so the uids are unchanged too. The import logs have no `ERROR:` line.

**The mock frames** are `logs/level6-build/mock/01-start.png` to `12-circle.png`, with `contact.png` and `mock_frames.py`. They were composed in Pillow from the stand-ins at the real camera positions, as R19.6 step 4 lists, and sent to the author before play.

## `test_level_6` and its mutations

The test runs as `HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_level_6.tscn 60 300`, and also plain. It extends `scorpion_rule_test.gd`, drives Rudy only with key events carrying both codes, and prints each placement as a `FIXTURE:`. It lowers Voss's health only by real swings. It runs in four parts, each on a fresh Main:
- **Part 1:** AS1, then the whole fight to Voss's end, for BB1 and VS14. It runs first, so that a broken stand (y22) fails AS1 and not a setup step;
- **Part 2:** VS1–VS13, VS15, VS16 and CM2. VS7 is checked inside phases 2 and 3;
- **Part 3:** DL1 and LP1;
- **Part 4:** CM1.

Every frame goes through one recorder (`step()`, which calls `_snap()`), so each check reads exact frame numbers.

**What it measured** (final rerun, `logs/level6-final/out/level_6.txt`):

| Check | Measured |
|---|---|
| VS1 | 430 frames asleep; waystone lit, gear SWORD |
| VS2 | awake 1 tick after x 5920; gate closed; 12 lit pips; 47 steps of 12 px to (7120, 320) |
| VS3 | tells 36, 36, 36 with CAST throughout; volleys 150 ticks apart; LAND 120 ticks at (6560, 960) |
| VS4 | middle bolt off by 0.000°; the others at ±14.000°; steps of 8.000 px; hit 44 frames after release, hearts 3 → 2 |
| VS5 | 3 of 3 middle bolts burst at his shield; no hurt sound, hearts 3, gear SWORD |
| VS6 | refused swing: the ward shown for 18 ticks, health 24; in LAND, health 24 → 22 over 9 live ticks, then 22 → 20 |
| VS7 | hovering touch: one hurt, the sword lost. Falling onto him while he kneels: no stomp, no hurt, health 12 → 12 |
| VS8 | 18 → 16; HURT 30 ticks from the cut; a swing in HURT left 16; then phase 2, the tell for SHARDS |
| VS9 | spots at x and ±220; glow 48 ticks; on the middle spot holding K: hit, sword lost; 80 px off: no hit |
| VS10 | glow 48 ticks, then rising; in the crater holding K: hit; on PlatformA while they rose to 110 px: no hit |
| VS11 | tells SHARDS, VOLLEY, SPIKES, VOLLEY at 0, 150, 300, 450; LAND 90 |
| VS12 | 10 → 8; HURT 30; phase 3, the tell for BEAM; both floors shook 36 ticks and lost their shapes; placed on FloorR he fell; the crater and PlatformA held |
| VS13 | `beam_y` 860 with his feet at 960; bar steps of −18 px. Blocking: no hit, x unchanged. Jumping: no hit. Standing: hit |
| VS14 | DEFEATED at 0, nothing amber shown; dead and hidden 90 ticks later; on that tick the circle shown and unlocked, the bar hidden; COMPLETE |
| VS15 | hearts 2 → 1; up at (5840, 840) 35 frames after the fall; health 8, phase 3, awake; Voss HOVER on tick 1 of a new cycle; floors crumbled, gate closed |
| VS16 | back at (300, 840) 35 frames after the fall; waystone dark; `level_6_fresh()` a frame later |
| AS1 | back 180 ticks after the take; the sword again 1 tick later; passed with the sword, it stayed |
| BB1 | 1946 frames from wake to death, 12 changes of health; lit pips = health ÷ 2 on every frame |
| DL1 | TOUCHED on frame 9, CRACKED on 45, FALLEN on 69; textures `ENV-DIG-LEDGE.png` then `-CRACKED.png` |
| LP1 | hearts 2 → 3, taken; after a fall: back at (4020, 720), under `Enemies` |
| CM1 | following below x 5600; left edge 5598.10 at tick 60 (within 2 px); 0 of 600 frames off afterwards |
| CM2 | left edge 0.00 as drawn on the first frame at (300, 840) |

**Mutations.** Each was run in a copy outside the repository, four copies at a time, with their own `HOME`. The script, `mutations.py` and `run_mutations.sh`, and the outputs are in the session's scratchpad (`/private/tmp/claude-501/s/824179609707/scratchpad/mut/`). They are not committed and may be cleared. Every mutation failed its named check. The control, the unmutated test, passes all 22 (the final rerun).

| # | Mutation | Named check | Failed |
|---|---|---|---|
| y1 | he wakes at once | VS1 | VS1, then a setup step |
| y2 | the gate never closes | VS2 | VS2, as a setup step ("only down to 16 in one landing") |
| y3 | the volley's glow lasts 24 ticks | VS3 | VS3, VS11 |
| y4 | he kneels 90 ticks in phase 1 | VS3 | VS3 |
| y5 | the bolts aimed at Rudy's feet | VS4 | VS4 |
| y6 | the bolts never ask `block_shot()` | VS5 | VS5, VS4, then a setup step |
| y7 | every live tick of a swing counts | VS6 | VS6, VS7, VS8, VS9, VS11, VS12 |
| y8 | a cut counts outside LAND | VS6 | VS6, VS8 |
| y9 | his touch is harmless while he hovers | VS7 | VS7, VS4, VS15, VS16, CM2 |
| y10 | landing on him while he kneels hurts him | VS7 | VS7 |
| y11 | no stagger (HURT 1 tick) | VS8 | VS8, VS12 |
| y12 | cuts count while he staggers | VS8 | VS8, VS11, VS12 |
| y13 | the shard spots fixed at the arena's middle | VS9 | VS9 |
| y14 | the spikes ask `block_shot()` | VS10 | VS10 |
| y15 | phase 2 kneels after three attacks | VS11 | VS11, then a setup step |
| y16 | the outer floors never crumble | VS12 | VS12, VS13, then a setup step |
| y17 | the beam at Rudy's feet | VS13 | VS13 |
| y18 | the beam never asks `block_shot()` | VS13 | VS13, then a setup step |
| y19 | the circle shown from the start | VS14 | VS14, VS16 |
| y20 | `reset()` always restarts the fight | VS15 | VS15, then a setup step |
| y21 | `reset()` always carries on | VS16 | VS16 |
| y22 | the arena stand never fills again | AS1 | AS1, then a setup step |
| y23 | one pip per 4 health | BB1 | BB1, VS2 |
| y24 | the dig ledge keeps Level 2's art | DL1 | DL1 |
| y25 | the pack sits outside `Enemies` | LP1 | LP1, VS16 |
| y26 | X28 reverted in `main.gd` | CM1 | CM1 |
| y27 | the bar at priority 0 (session's addition) | BB1 | BB1 |
| y28 | the arena limit kept after a respawn at the opening (session's addition) | CM2 | CM2 |

y1–y26 are R19.4's list. The session added y27 and y28 for the two rules it found while building.

## The re-pins (R19.5), file by file

**`test_levels_list.gd`.** A header line records Revision 19. New constants `LEVEL_6_ID := "level_6"` and `L6_PATH` (X30).

| Check | Old | New |
|---|---|---|
| LV1 | "the list is level_1, level_2, giant_wood, level_4, then level_5": `ids == [LEVEL_1, LEVEL_2, GIANT_WOOD_ID, LEVEL_4_ID, LEVEL_5_ID]` | "the list is level_1, level_2, giant_wood, level_4, level_5, then level_6": the same list with `LEVEL_6_ID` appended |
| LV4 | "… after Level 4, Level 5; after Level 5, nothing; after dunes.tscn, nothing": `next_path(L5_PATH) == ""` | "… after Level 4, Level 5; after Level 5, Level 6; after Level 6, nothing; after dunes.tscn, nothing": `next_path(L5_PATH) == L6_PATH` and `next_path(L6_PATH) == ""`. The measured text names `level_6.tscn` too |

**`test_menu_title.gd`.** The header's TM7 description and a Revision 19 paragraph are updated.

| Check | Old | New |
|---|---|---|
| TM7 | fixture `save_with("menu-title-all", [… "level_4", "level_5"])`; `_continue_to(LEVEL_5, "TM7", "the last level, Level 5, …")`, arriving at `LEVEL_5_START` as `level_5_fresh()` checks | fixture `[… "level_4", "level_5", "level_6"]`; `_continue_to(LEVEL_6, "TM7", "the last level, Level 6, …")`, arriving at `LEVEL_6_START` as `level_6_fresh()` checks |
| `_continue_to()` | Level 5 branch | a Level 6 branch added beside it, for `fresh` and `ok` (Rudy within 1 px of `LEVEL_6_START`). The hint names "Revisions 6, 11, 16 and 19" |

Both files pass at their start counts: `test_levels_list` 5 PASS, `test_menu_title` 9 PASS in 123 frames.

## Revision 20

R19.4 asked CM1 for "within 60 ticks of his x reaching 5600 the view's left edge is 5600 ± 0.5". The camera eases into its limit (smoothing speed 6), closing about a tenth of the gap each tick. It was at 4535.4 when Rudy reached x 5600, at 5598.10 at tick 60, and within 0.5 px only from tick 73. After that, 0 of 600 frames were off. The 60 came from Claude's rough reading of a probe. The author chose ± 2 px within 60 ticks ("60 帧内，放宽到 ±2 px"), and Revision 20's R20.1 replaces R19.4's row. The test's constant is `CAM_TOL := 2.0`, commented with R20.1. The margin is small, 1.9 px against 2. y26 still fails CM1.

## The final rerun

After the tests, the mutations and the re-pins, on 2026-12-19, came one import of the game. It exited 0, with no `ERROR:` line, and `git status` showed only `test_level_6.gd.uid` as new. Then, from this folder:
```bash
bash logs/level6-final/run_all_final.sh logs/level6-final/out
bash logs/level6-final/summarize.sh logs/level6-final/out > logs/level6-final/final_summary.txt
```
`run_all_final.sh` is the start's `run_all.sh` (`logs/level6-start/`), which is Level 5's, pointed at this worktree, with three additions:
- `test_level_6`, in the scratch form in the batch and plain after the bracket;
- `--check level_6`;
- `make_placeholders.py --check` on Level 6's manifest.

The order is Level 5's:
- the real-folder pair brackets everything;
- the walk test runs twice under the scratch `HOME`;
- every other suite runs in the scratch form;
- the round trip, the dust config at `realtime` and the two cost scripts run alone;
- the scratch probe and `test_no_progress_anywhere`;
- then plain: the end card, `test_real_folder_after`, the plain probe, `test_giant_wood`, `test_level_4`, `test_rudy_block`, `test_level_5` and `test_level_6`;
- the teaching projects;
- the tool checks.

The bracket opened at 23:52:57 and closed at 23:53:23, the times of `real_folder_before.txt` and `real_folder_after.txt`. The whole run took 2 min 3 s. An earlier final run, `logs/level6-final/out-superseded/`, is not counted. `test_level_6.gd` was edited while it ran, so its stand-in self-test failed on that edit ("game/ listed after … changed: ['tests/test_level_6.gd']").

**What it showed:**
- **Exit status.** 84 outputs exited 0. The three starter checks exited 1, as designed, each on its assertions: E1.2 and E1.3; E2.3; E3.2 and E3.3.
- **Forbidden lines.** A grep of every output for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** `diff` of the final summary against the start's (`logs/level6-start/summary.txt`) shows only these lines, each as Revision 19 says, and the cost scripts' timings:

  | Output | Start (`e9a55cad`) | Final |
  |---|---|---|
  | `test_level_walk`, both runs | 26 checks, 6147 frames | 31 checks, 9802 frames; `COUNTED`, `EARLY` and `HITS` lines for `level_6` added |
  | `test_level_6`, scratch and plain | — | 22 checks, 8029 frames |
  | `draw_stand_ins.py --check level_6` | — | `counts: 19 stand-in` |
  | `make_placeholders.py --check` on Level 6's manifest | — | exit 0 (an empty last line) |

  `test_levels_list` (5) and `test_menu_title` (9, 123 frames) are at their start counts, now passing with the re-pins.
- **RF0–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends, and still is after the run.

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play                          (both runs)
COUNTED: level_2: 931 ticks in play                          (both runs)
COUNTED: giant_wood: 1329 ticks in play                      (both runs)
COUNTED: level_4: 1206 ticks in play                         (both runs)
COUNTED: level_5: 1214 ticks in play                         (both runs)
COUNTED: level_6: 3511 ticks in play                         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 31 checks, 0 failed, 9802 frames                (both runs)
```
Every `COUNTED`, `EARLY`, `HITS` and `RESULT` line appears exactly twice, once per run. Level 6's 3511 is also the gate's. The route's fight steps are tick counts recorded from the bot (Y10), and they replayed tick for tick in four runs.

### The real folder at both ends of the bracket
```
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
```

### The cost scripts

Both exited 0 in the bracket:
```
PASS  budget: 0.0042 ms per scorpion per frame (at most 0.0044) <= 0.05 ms, at 8 scorpions CHASING, view off
  effect_a           - game_off           +0.0059 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0004 ms  (round-mean ranges overlap: not told apart)
```
At the start rerun they were 0.0043 ms, +0.0067 ms and +0.0016 ms. Neither script loads Level 6, so the differences are run-to-run spread.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 31 checks, 0 failed, 9802 frames` each |
| `test_level_6.tscn 60 300`, scratch then plain | `RESULT PASS: 22 checks, 0 failed, 8029 frames` each |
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
| `cost_scorpions.gd 60 300` | budget PASS, 0.0042 ms per scorpion per frame (at most 0.0044) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0059 ms (ranges apart); effect_b − game_off_running +0.0004 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` / `level_5` / `level_6` | `counts: 11 stand-in` / `15` / `20` / `16` / `19`, exit 0 each |
| `make_placeholders.py --check` on the five manifests | exit 0 each; it reports every stand-in as `replaced`, as Revision 7 says |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/level6-final/out/*.txt`):
- **`ERROR: N resources still in use at exit`**, 49 lines (N from 2 to 7), with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it. Both `test_level_6` runs show it (3 and 5 resources), and so does the walk test (6).
- **`ERROR: Progress.record: level_9 is not in the level list`**, once in `test_save_write`. WR6 checks it on purpose.
- **`WARNING: Progress: …`** in the save tests, from their fixtures' unreadable, newer and unwritable files. **`WARNING: Exponent too high`**, once, in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` or `WARNING:` line appears. The imports in `logs/level6-start/`, `logs/level6-x28/` and `logs/level6-build/` have no `ERROR:` line.

## How to play it

The author plays by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/level-6-98476b/fall-2026/shuai-z/play-home godot --path game
```
- **This worktree's `../play-home` holds the author's own play save.** It has all six levels completed: 394 bytes, SHA-256 `479e2f7f24c656e04de353db8377b8937a406a32f77d3ab549371cebe41614f8`, written at 00:08:37 on 2026-12-20 by their play from Level 1. The bests are Level 1 13.63 s, Level 2 27.05 s, Giant Wood 28.38 s, Level 4 108.55 s, Level 5 24.98 s and Level 6 184.03 s. Before that play the folder was empty, and nothing in this session wrote to it. With every level completed, Continue runs the last level, Level 6 (M3), and New journey runs Level 1.
- **Every level starts without gear.** In Level 6 the sword is 200 px right of the start, and the arena stand by the waystone fills again 3 s after it is taken.

What to look at:
- **The approach,** about 10 s: three shield guards (cut from behind or stomp the helmet), the two crumbling ledges over the dig, and the health pack on the mound.
- **The camera at the gate:** past x 5600 the view eases onto the arena in about a second and then holds the whole arena.
- **The wake:** at x 5920 the gate closes behind Rudy, the bar shows, and Voss flies to the side farther from him.
- **Phase 1:** he glows for 0.6 s, then fires three bolts in a fan. Hold K (or C) with the sword to block them, or jump them. After the third volley he kneels in the crater for 2 s. That is the time to cut, 2 health a swing, once per swing.
- **Phase 2,** from 16: glowing spots on the ground, then shards (not blockable), and the crater glowing, then spikes (stand on a platform). He kneels after every fourth attack, for 1.5 s.
- **Phase 3,** from 8: both outer floors shake and fall away. A thin line at head height shows where the beam will sweep. Jump it or block it.
- **A fall in the fight** puts Rudy back at the waystone, and the fight carries on where it was. Losing the last heart starts the level over.
- **The end:** he falls, and the circle appears where he knelt. Walking into it ends the level; Enter on its card returns to the title.
- **The stand-ins at game scale,** above all Voss's frames, the glows and the beam, and the bar's place under the HUD.

**In the main checkout, after a merge,** the same command uses that checkout's own folder, as `CLAUDE.md` gives it. On 2026-12-20, after the merge, that folder did not exist yet, so it holds no save:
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

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11, 14, 15, 16 and 19 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions, at the real camera positions, for the author to look at before playing. Level 6's is `logs/level6-build/mock/mock_frames.py` in `level-6-98476b`; Level 5's is `logs/level5-build/mock/mock.py` in `level-5-05cecb`. Both are untracked, like every log.
3. **The scene,** with the six nodes LW1 needs: `StartPoint`, `Bounds/Right`, `Enemies`, `Waystone`, `Portal` and `SwordPickup`. Every child of `Enemies` needs `reset()`. A level may also hold `Bounds/ArenaLeft` (X28): past its x, Main's camera holds `limit_left` there.
4. **The route.** Tune it from the `STEP` lines until it reaches the circle with no death. A fight that cannot be scripted by x conditions can be recorded from a bot as `{"until": {"ticks": N}}` steps (Y10).
5. **Every suite in the bracket,** with the walk test twice.

**A new shot** (from Revision 15): a projectile that the shield should stop calls `rudy.block_shot(travel)` first, with its direction of travel, and `take_hit()` only if that returns false, as `spore.gd:91`, `arrow.gd:94`, `amber_bolt.gd` and `amber_beam.gd` do. A hazard that the shield should not stop calls `take_hit()` alone, as `amber_shard.gd` and `crystal_spikes.gd` do. Either is the level's own file; `rudy.gd` does not change for it.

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
- **The prediction held exactly.** With Level 4 kept a middle level by H6, appending Level 5 re-pinned only LV1, LV4 and TM7. Nothing followed.
- **Every level starts without gear.** A fresh Main and `respawn_at()` both give NONE. Put the sword where the level should give it.
- **A hazard that follows the player can live in the level.** The GDD's screen that scrolls on its own became a wall under `Enemies` that cuts the level's own ground. Being caught is then Main's own fall, Main's reset brings the wall back, and Main and the camera did not change.
- **A lead keeps a chase on screen** (R16.1).
- **The level is processed before Rudy.** Main's child 0 is the level, so within a level script's tick Rudy's position is the one from the tick before. Compare positions from the same instant.
- **An enemy marches while Rudy gets up.** After a death, Main resets `Enemies`, then Rudy's respawn runs for about 42 ticks while the enemies move. Read "back at its start" on the tick the reset brings it back.
- **The lambda trap still catches.** After writing a lambda for `until()`, look for `=` inside it.
- **A setup step inside one check's part should fail that check, not the run,** when the parts after it are independent.
- **Mock frames found three problems before any play.**
- **`level_5_fresh()` counts the nodes under `Enemies`** (10), as `level_4_fresh()` does.
- **(Revision 17) A goal the player cannot see needs saying early.**
- **(Revision 17) Ground a hazard took must come back when the hazard goes.**
- **(Revision 17) In one long test function, every new name must be new to the whole function.**
- **(Revision 17) A scene's default can make a mutation test the wrong thing.** Hide what only a script should show.
- **(Revision 18) Check that every stompable enemy can be stomped by input.**
- **(Revision 18) Moving one enemy moves its fixtures into other enemies' reach.**
- **(Revision 18) A mutation's premise is a prediction too.**
- **(Revision 18) Compare saved floats with a tolerance.**
- **(Revision 18) When a route is hit, print every tick in a copy.**

Level 5's handoff gives each in full (`git show e9a55cad:fall-2026/shuai-z/assignment-10/HANDOFF.md`).

**What Level 6 learned:**
- **The prediction held exactly, a third time.** Appending Level 6 re-pinned only LV1, LV4 and TM7, with a Level 6 branch in `_continue_to()`. Nothing followed.
- **A Main change can be gated first, on its own.** X28 was built and gated before the level existed. With no level holding the marker, every suite gave the start's counts, so the later gate could blame only the level for any change. Put the Main change behind something a level must opt into, here `Bounds/ArenaLeft`.
- **Measure a settle time before writing it into the brief.** Camera smoothing closes about a tenth of the gap each tick. It is fast at first and slow at the end, so "within N ticks to ± 0.5 px" depends mostly on the tolerance. Claude wrote 60 ticks from a rough look at a probe, and the built level needed 73, which took a revision to fix (Revision 20). Run the probe to the exact tolerance first.
- **`reset_smoothing()` during a physics step leaves the camera's screen centre stale until it is drawn.** Read on that frame's `process_frame`, `get_screen_center_position()` gave 4410.6, a value between the old view and the new. After `await get_tree().physics_frame`, the drawn view was exact (0.00). Read a camera after it has been drawn (CM2).
- **A pickup's signal arrives before its own tick.** Area signals are flushed at the start of the physics frame, before any `_physics_process`. A countdown started in the signal and decremented in the same frame's tick loses one tick: the arena stand came back after 179 ticks. Record `Engine.get_physics_frames()` at the take, and skip that frame. The number is the same all through one frame.
- **A reader that must see a writer's change in the same tick needs a higher `process_physics_priority`.** Within one priority, nodes run in tree order, and the level, the bar included, comes before Rudy. A cut changes Voss's health inside Rudy's own tick, through his `_swing()`, so at priority 0 the bar showed it one tick late. At priority 1 it runs after every node at 0, so a cut shows on the bar in the same tick.
- **Change collision shapes with `set_deferred()` inside physics callbacks.** The gate, the floors and Voss's `monitorable` do this.
- **A reset can be followed at once by the next step.** Voss's `reset()` after a fall starts a new cycle in the same tick, so he is never "at home" on a frame anyone can read. VS15 reads him on the frame Rudy is back at the waystone, at home or one 12 px step from it, at tick 1 or less.
- **A state can outlive what shows.** BEAM lasts until the bar has left the arena. A test that waits for "the next beam" must first wait for BEAM to end. Otherwise it returns at once, on the old beam (VS13).
- **One recorder for every frame.** `test_level_6` records every frame in one place (`step()`), and all its wait helpers go through it, so a check can ask on which frames something was true. Many checks read runs of a state from that record (`_runs()`, `_gaps()`, `_first()`).
- **An `and` chain with a short-circuited `await` can skip a whole phase.** `check(…, a and await b())` never runs `b()` when `a` is false, so phases that `b()` drives never happen. Do the awaited work first, then check.
- **`:=` cannot infer a type from an `and` chain of Variant or Dictionary values.** Write `var ok: bool = …`, or the test does not parse.
- **Order the parts of a long test so that each mutation fails its own check.** The stand's check runs first, before any fight needs the stand. Otherwise y22 stopped a setup step before AS1 could fail.
- **A fight can be routed by ticks.** The walk test's step language has no condition for "Voss kneels". A bot found a winning line, and its steps were recorded as tick counts. The game is deterministic at a fixed tick, so they replay exactly. If Voss's timings change, the bot is run again and the route replaced (Y10). The bot is `logs/level6-build/bot/probe_l6_bot.gd`, not committed.

## What a later level would need

All six levels in the GDD are built. The list is `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5`, `level_6`. No seventh level is planned. A later level, or any change that moves the end of the list, would need:
- **a dated revision first,** with a probe on a copy, as for every level;
- **the re-pins** LV1, LV4 and TM7, with a branch for it in `test_menu_title.gd`'s `_continue_to()`, as each of Levels 4–6 did. Level 6 would become a middle level. Its card would say "Press Enter to go on", and LW4 and LW5 follow that by themselves. `test_level_6` never presses Enter on Level 6's card, so it needs no re-pin;
- **CM2 and the camera:** a level appended after Level 6 starts on a fresh Main. Main reads `_arena_left` per level in `_ready()`, so a level without `Bounds/ArenaLeft` keeps the old camera;
- **the credits** (S-06), if they come back: Main's and the HUD's, an X item. Today Enter on the last card returns to the title (D4);
- **the controls guide** the main session adds next (`hud.gd`). The bar is in `level_6.tscn`, not the HUD, so the two do not touch.

## The main session's check, 2026-12-20

Claude Code wrote this section in the main session, after the author asked it to look at this session's hand-over ("第6关做完了，你看一下共享笔记", "Level 6 is done, look at the shared notes"). The check came before the merge, and the merge waited for the author's word. Its scripts and logs are outside the repository and are not committed. The mutations y1–y28 are this session's (`logs/` in its worktree); the main session did not rerun them.

**Scope.** Every file `3b95fb82` changes falls under the revision that names it:
- `CHANGE-BRIEF.md` only gains Revisions 19 and 20 at its end; no earlier line changes;
- `game/shaders/`, `teach/`, `scripts/`, Rudy's files, `game/animations/`, `game/ui/`, the save module, the scorpion's files, `dunes.tscn`, `project.godot`, `export_presets.cfg`, both tools, the walk test, and every earlier level's files are unchanged;
- `game/app/main.gd` changes by X28 alone, 21 added lines and none removed: a header comment, the variable `_arena_left`, read in `_ready()` with `get_node_or_null()`, and `_hold_camera()`, called after the camera follows Rudy and in `_snap_camera()`. It returns at once when the level has no `Bounds/ArenaLeft`, and only `level_6.tscn` has one;
- outside Level 6's footprint, the other changes are X29 (`test_level_6`) and X30: LV1, LV4, TM7 with a Level 6 branch in `_continue_to()`, and 78 added lines in `scorpion_rule_test.gd`, none removed;
- no check is removed from any test, and no expected value is weakened. `test_level_6` reads state and positions, never sets a `state`, calls no handler and reads no member whose name starts with `_`.

**A clean copy.** `git archive 3b95fb82` of this folder was unpacked into a scratch folder, so no uncommitted file from any worktree could help it, and put in a throwaway git repository to show what an import adds:

| Check | Result |
|---|---|
| Import of `game`, `teach/solution`, `teach/starter` | exit 0 each, no `ERROR`; `git status --short` shows nothing outside `logs/` and `../scratch-home/`, before and after every suite |
| The walk test, twice under the copy's scratch `HOME` and once plain | `RESULT PASS: 31 checks, 0 failed, 9802 frames` each; `COUNTED:` 734, 931, 1329, 1206, 1214, 3511 each time |
| `test_level_6`, scratch and plain | `RESULT PASS: 22 checks, 0 failed, 8029 frames` each |
| `test_level_2`, `test_giant_wood`, `test_level_4`, `test_level_5`, `test_rudy_block`, scratch and plain | 17 PASS in 1479 frames, 22 in 3882, 25 in 4532, 18 in 4226, 12 in 792, each |
| Every other suite in `CLAUDE.md`'s list, in the bracket | the counts of "Every test, with its result" above: clips 51, states 99, edges 108 and 66, pin 20, checks 141, input map 4, R13 9 PASS in 1150 frames, R14 6 in 842, the end card 9 in 1488, the title 9 in 123; the audit's digest `3793a39b…` |
| The teaching projects | solution 3 of 3 on each exercise; starter fails 2, 1 and 2, on assertions |
| `make_placeholders.py --self-test`; `draw_stand_ins.py --self-test`; `draw_stand_ins.py --check` on `level_2`, `giant_wood`, `level_4`, `level_5` and `level_6`; `make_placeholders.py --check` on all five manifests | all exit 0; `counts: 11`, `15`, `20`, `16` and `19 stand-in` |
| Forbidden lines | none. The `ERROR:` lines are only "resources still in use at exit" (55) and WR6's `level_9` line (2) |
| Costs | scorpions 0.0045 ms (at most 0.0048) against 0.05; effect A +0.0061 ms, ranges apart; effect B +0.0019 ms against the running baseline, ranges overlap. Neither script loads Level 5 or Level 6 |
| The author's real save | unchanged at both ends, `99dac845…389402` |

**The merge** came after this check, on the author's word, as a fast-forward. An import in the main checkout afterwards exited 0 with no `ERROR` and added no file.

## What the next run may rely on

- **Level 6,** as "Level 6 as built" says, last in the list. `Voss`, `AmberBolt`, `AmberShard`, `AmberBeam`, `CrystalSpikes`, `ArenaGate`, `ArenaFloor`, `ArenaStand`, `VossPortal`, `VossBar` and `DigLedge` are its classes. Voss's `state`, `health`, `phase` and `awake`, and the bar's `lit_pips`, are read-only to everything else.
- **X28:** Main's camera holds `limit_left` at a level's `Bounds/ArenaLeft` while Rudy's x is at least its x, eased in with `limit_smoothed`. Elsewhere `limit_left` is 0. Only Level 6 has the marker.
- **`test_level_6`:** 22 PASS, 8029 frames, scratch and plain. Each of y1–y28 fails its named check.
- **From `scorpion_rule_test.gd`,** a test that reaches Level 6 uses `LEVEL_6`, `LEVEL_6_START`, `LEVEL_6_STARTS`, `LEVEL_6_SWORDS`, `LEVEL_6_PACK`, `LEVEL_6_HOME`, `LEVEL_6_FRESH` and `level_6_fresh()`, which counts 6 nodes under `Enemies`.
- **The walk test:** 31 PASS, with Level 1 734, Level 2 931, Giant Wood 1329, Level 4 1206, Level 5 1214 and Level 6 3511 on both runs.
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it). The main session updated `CLAUDE.md` for this list after its check and the merge (its history line says so):
- **"Every run":** "its lists of what Levels 2–5 and Revisions 14 and 15 learned" gains Level 6.
- **The level list,** wherever it is named: six ids, ending `level_5`, `level_6`.
- **"Level 5, The border mountains":** "It is the last level in the list … its own card returns to the title" is no longer true. Its card now leads to Level 6, and Continue reaches Level 5 only when it is the first level with no best time.
- **A bullet for Level 6** in "Project context", from "Level 6 as built" and R19.2:
  - the approach: three shield guards, two dig ledges, the pack on the mound, the sword at x 500;
  - the arena, x 5600–7520, with the gate, the crater, two platforms and the outer floors;
  - Voss: his three phases, his attacks and their tells, cuts only while he kneels (2 a swing, once per swing), the staggers at 16 and 8;
  - the arena stand that fills again, the bar, the circle that shows when he is dead;
  - a fall carries on and the last heart starts over (Y7);
  - 19 stand-ins (`tools/stand_ins/level_6.py`).
- **"What this assignment added to Main":** X28, `_arena_left` (`main.gd:95`, read at `:128`) and `_hold_camera()` (`:400-405`), called at `:178` and in `_snap_camera()` (`:390-393`). A level opts in with `Bounds/ArenaLeft`. X28's 21 lines move every later line of `main.gd`: by 5 after line 29 (a header comment), 6 after 89, 7 after 121, 8 after 170, 9 after 383 and 21 after 386 (`git diff -U0 e9a55cad -- game/app/main.gd`). So nearly every Main citation in `CLAUDE.md` is now off, for example `:79`, `:104`, `:169`, `:180-182`, `:186`, `:194-236`, `:264-265`, `:313`, `:324`, `:344` and `:358`. Check each again.
- **"The level contract":** a level may hold `Bounds/ArenaLeft` (X28). And the route of a fight may be tick counts recorded from a bot (Y10).
- **"Rudy's public API":** `amber_bolt.gd` and `amber_beam.gd` ask `block_shot()` first; `amber_shard.gd` and `crystal_spikes.gd` call `take_hit()` alone.
- **"One authority":** rows for:
  - Voss's `state`, `health`, `phase` and `awake`: `voss.gd`, read-only;
  - the gate's shape, written only through `close()` and `open()`, which only Voss calls;
  - the outer floors, written only through `crumble()` and `mend()`, which only Voss calls;
  - the spikes and the beam: their own scripts, started only by Voss;
  - the bar's nodes: `voss_bar.gd` only. It reads Voss and writes nothing else;
  - the camera's `limit_left` and `limit_smoothed`: Main's `_hold_camera()` only.
- **"Godot 4 names":** `process_physics_priority` orders physics callbacks across the tree (a higher number runs later). `reset_smoothing()` mid-physics leaves the screen centre stale until drawn. Area signals come before every `_physics_process` in a frame. `Engine.get_physics_frames()` is the same all through one frame.
- **The test list:**
  - `test_level_6.tscn 60 300`, 22 PASS: VS1–VS16, AS1, BB1, DL1, LP1, CM1, CM2 (Revisions 19 and 20), 8029 frames, in the bracket under the scratch `HOME` and plain after;
  - the walk test's count, 31, with `COUNTED` `level_6` 3511;
  - `--check level_6` with `counts: 19 stand-in`;
  - the Level 6 helpers from `scorpion_rule_test.gd`.
- **The re-pin blocks:** add "Level 6's re-pins (R19.5)": LV1, LV4 and TM7, from "The re-pins (R19.5), file by file" above. Add a line for Revision 20: CM1's tolerance, ± 2 px within 60 ticks.
- **"Ownership":** Main changed once more, by X28.
- **"Out of scope":** "Level 6 is next" becomes "Level 6 is done; every level of the GDD is built". Its pointer to "Level 6, predicted" goes.
- **"Unconfirmed":** Level 6 was played once, from Level 1 to its end, and the author found no problem. What that one play does not settle is below.
- **The controls guide** (the main session's own note): it is due now that Level 6 is built, after the merge. It needs a dated revision for `hud.gd`.

**Not in this session's footprint, for later documents:** R10.4 changes pitch ledger item 5 (Level 6) from dropped to changed once it is merged, with a `FRICTIONAL.md` entry. It was built with stand-in art and the sword alone, with no staff stand, no beam push-back, no credits and no story ending. Neither file was touched here.

## For the sound work

- **Designed for Level 6 and not built:** SFX-VOSS-CHARGE, SFX-VOSS-SHARD, SFX-VOSS-BEAM and SFX-VOSS-LAND (D6: no new sound). Their visual twins are built: his glow, the glowing ground, the beam's line and bar, and the kneel. A refused cut (the ward) has no sound either. `test_level_6` counts only `hurt` and `stomp` sounds, so a new sound would not re-pin it unless it reused one of those.
- **Designed for Level 5 and not built:** the avalanche's rumble, and a shield clank for a refused cut.
- **A block sound,** SFX-BLOCK (`../assignment-8/pitch/GDD.md:343`), designed and not built (B6, D6). The place for it is the shot's branch where `block_shot()` returned true, in `spore.gd`, `arrow.gd`, `amber_bolt.gd` and `amber_beam.gd`. That needs a dated revision first.
- **A heal sound** (from Level 2). `health_pack.gd` plays `pickup` today. A heal sound re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1, FP1 and LP1 do not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Level 3 and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second stand; a new pickup sound would re-pin it too.
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`).

## What is unverified

- **Level 6 in play.** Played once, from Level 1 to the end, and the author found no problem: "可以的，是一个可以用的版本" ("it's fine, a usable version"). How they beat Voss was not recorded: which attacks they blocked or jumped, how many landings they needed, and whether they fell. Level 6 took 184.03 s. No window was opened in this session, and no test judges these, so they rest on that one play:
  - whether the fight is fair and readable: the glows' length, the fan's spread, whether 2 s and 1.5 s of kneeling leave time for cuts by hand (the bot needed four landings);
  - whether the camera's ease onto the arena feels right, and whether a hit's screen shake and the end card's zoom still look right under the arena limit;
  - whether the stand-ins read at game scale: Voss's frames and `flip_h`, the ward, the glows, the beam's line, the crater and the crumbled floors;
  - whether the bar sits well under the HUD at the top centre;
  - whether going back to the gate for the sword, 3 s after the stand is taken, feels fair (Y9).
- **CM1's margin.** At tick 60 the view's left edge is 1.9 px from 5600 against a 2 px tolerance. A change to Rudy's walking speed, or to the smoothing speed in `main.tscn`, could fail it although the camera still works.
- **The route replays exactly only at a fixed tick.** Level 6's fight steps are tick counts (Y10). A change to any of Voss's timings, or to Rudy's movement, breaks the route: it must be recorded again from the bot, not tuned by hand.
- **Paths not reached by a check:** losing the sword to a shard and walking back to the stand during a fight is not walked by input. VS9 and AS1 cover the pieces apart. A pause during the fight is not checked on Level 6; R11 and the pause tests cover the pause elsewhere. A beam blocked while walking is checked only standing (VS13).
- **The cost scripts** do not load Level 6. Voss's cost is not measured.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
- **Level 5 and the earlier levels,** as Level 5's handoff says, unchanged by this session except for X28, which their suites show does nothing to them.
