# HANDOFF — Level 3 as one level, Giant Wood to the dunes (brief Revision 14)

Claude Code (Claude Opus 5.5) wrote this at the end of the "Level 3 as one level" session, on 2026-12-18. The session ran in the worktree `recursing-fermi-cc2587`, on branch `claude/recursing-fermi-cc2587`, from `c90413de` (Level 4, merged). Level 4's handoff is in git: `git show c90413de:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Its sections that a later level session needs are carried forward below, with what this session learned added: "How a level session uses the contract" and "For the sound work".

**The task.** On 2026-12-18 the author played Level 4 and said that the dunes feel odd standing alone as a level. The GDD's Level 3 is "Giant Wood to the dunes", one level (`../assignment-8/pitch/GDD.md:161`, `:193`, `:210-212`). The session was asked to plan, probe and draft a dated revision of `CHANGE-BRIEF.md` that makes the game's Level 3 one level, and to edit nothing in the repository until the author accepted it. The author accepted Revision 14 on 2026-12-18, taking Claude's recommendation for each of J1–J6: "接受，开始做" ("accept, start").

**Committed on the author's word** ("玩过了没有问题可以提交", "played it, no problem, it can be committed"), on this branch, after the author's play. Nothing was merged, pushed or tagged.

**Where it stands:**
- **One level.** Giant Wood's scene goes on into the desert: the dunes' stretch, from scorpion A's territory to the right bound, moved 7660 px, with QuicksandC between A's and B's territories, a second sword stand by the waystone, and the circle at x 12460 by an oasis. The dunes left the level list. `dunes.tscn` is unchanged and stays as the stage of Assignment 9's rule tests, which load it by path.
- **The list:** `level_1`, `level_2`, `giant_wood`, `level_4`. Giant Wood's card leads to Level 4.
- **The walk test** passes 21 checks twice, with the same `COUNTED:` lines both times: Level 1 734, Level 2 931, Giant Wood 1329, Level 4 1205. There are 0 hits on every level.
- **`test_giant_wood`** passes 20 checks (Revision 9's 17, with Revision 14's DS1–DS3), in the scratch form and plain. Each of the 7 mutations, j1–j7, fails its named check.
- **The re-pins:** every row of R14.6 is re-pinned, with X12's constant and helper.
- **RF1–RF4** pass, and the author's real save is unchanged (`99dac845…389402`).
- **The art:** `--check giant_wood` reports 15 `stand-in`, the two new rows among them.
- **Played once.** The author played Level 3 under this worktree's `../play-home` after the final rerun and found no problem.

## The start of the run

Before planning, the session reran every test in Level 4's handoff, in its bracket and forms, on `c90413de` (`logs/l3one-start/rerun/`, summary `logs/l3one-start/summary.txt`; the script is `logs/l3one-gate/run_all.sh`, Level 4's with its paths taken from the environment):
- the three imports exited 0;
- every game test exited 0 with Level 4's counts: R13 9 PASS in 1328 frames, R14 6 PASS in 842, the menu title 9 PASS in 123, the end card 9 PASS in 1664, `test_giant_wood` 17 PASS in 2997, `test_level_4` 19 PASS in 3051;
- the walk test passed 26 checks twice: Level 1 734, Level 2 931, Giant Wood 926, the dunes 481, Level 4 1205;
- the audit's digest was `3793a39b…`, unchanged;
- RF1–RF4 passed on the author's `progress.json`: 168 bytes, `99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402`;
- no forbidden line appeared;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, each on an assertion;
- both self-tests, and `--check` for `level_2` (11), `giant_wood` (13) and `level_4` (20), exited 0.

**The probes,** on throwaway copies outside the repository, are R14.1 in the brief (`logs/l3one-probe/`):
- **the suites** on the candidate (`logs/l3one-probe/candidate/candidate.diff`) failed exactly LV1–LV4, TM8, R13 (an abort at `NEAR_PORTAL_GW`), R14.4, R14.5, EC4's fixture (the same abort), SG4 and WR1; NW2 passed but half of it no longer tested anything;
- **with `NEAR_PORTAL_GW` alone moved** to (12160, 840), the next failures were exactly the R14.6 rows that remain;
- **the stretch is the dunes, moved:** the ground, the seeds and the places agreed at 2071 sample points, and three deliberate breakages were each caught (`logs/l3one-probe/step2/`);
- **a new id:** with `giant_wood` renamed `level_3`, both art tools refused Giant Wood's manifest, which is why J2 keeps the id.

## Files changed

`git status --short .`, run from this folder after the final rerun. `HANDOFF.md` is listed because this file is it:
```
 M CHANGE-BRIEF.md
 M HANDOFF.md
 M game/app/levels.gd
 M game/content/giant_wood/art/placeholders.json
 M game/content/giant_wood/art/stand_ins.json
 M game/content/giant_wood/giant_wood.tscn
 M game/tests/level_routes/giant_wood.json
 M game/tests/scorpion_rule_test.gd
 M game/tests/test_giant_wood.gd
 M game/tests/test_levels_list.gd
 M game/tests/test_menu_end_card.gd
 M game/tests/test_menu_title.gd
 M game/tests/test_save_game_best.gd
 M game/tests/test_save_newer.gd
 M game/tests/test_save_write.gd
 M game/tests/test_scorpion_r13_go_on.gd
 M game/tests/test_scorpion_r14_flow.gd
 M tools/stand_ins/giant_wood.py
?? game/content/giant_wood/art/ENV-DUNES-SKY.png
?? game/content/giant_wood/art/ENV-DUNES-SKY.png.import
?? game/content/giant_wood/art/ENV-OASIS.png
?? game/content/giant_wood/art/ENV-OASIS.png.import
?? game/content/giant_wood/backdrop_fade.gd
?? game/content/giant_wood/backdrop_fade.gd.uid
?? logs/
```
`logs/` and `../scratch-home/` are untracked, as in the main checkout, and are not for committing. The new script has its `.uid`, and each new PNG its `.png.import`, so a fresh clone's import should create nothing outside `.godot/` (P3).

| File | Change |
|---|---|
| `CHANGE-BRIEF.md` | Revision 14 appended, as drafted, with its status line saying it was accepted and three wording changes that follow from that: "Who wrote what" says the choices are the author's, the table's column reads "Recommended, and chosen", and R14.8 is "not chosen and not probed" |
| `game/app/levels.gd` | X9: the `dunes` entry replaced by a comment saying why it left and that the scene stays as the rule tests' stage; Giant Wood's comment says it is Level 3, Giant Wood to the dunes. The helpers do not change |
| `game/content/giant_wood/giant_wood.tscn` | R14.3's rows: SandC to 9460, `Hazards/QuicksandC` (9460, width 520), SandD, the gap (11760–11960), SandE; `Enemies/SwordStand` (5850); `Enemies/ScorpionA`–`D` from `scorpion.tscn` at 8960, 10560, 10860, 11510 with seeds 1300, 2900, 3200, 3850; `Portal` 12460; `Bounds/Right` and `PitShade` to 12760; `Sky/DunesBackdrop` with `backdrop_fade.gd`; `Oasis` at (12560, 840) |
| `game/content/giant_wood/backdrop_fade.gd`, `.gd.uid` | new: the desert sky's alpha, 0 left of camera x 5800, 1 right of 6400, linear between. It reads the viewport's camera and writes only its own `modulate.a` |
| `game/content/giant_wood/art/` | two manifest rows, `ENV-DUNES-SKY` (backdrop, 1920 × 1080, density 1) and `ENV-OASIS` (rect, 800 × 560, density 2, origin (0, 520)); their PNGs (stand-ins) and `.import` files, mipmaps off for the sky and on for the oasis; `stand_ins.json` records the two new SHA-256s |
| `tools/stand_ins/giant_wood.py` | `draw_env_dunes_sky` and `draw_env_oasis`, with their colours and a `_palm()` helper. The 13 older drawings are unchanged, byte for byte (the driver reported each `unchanged`) |
| `game/tests/level_routes/giant_wood.json` | the desert's steps: the dunes' route moved 7660 px, with two hops through QuicksandC; `max_ticks` 2600 (was 2000); the `about` text says so. 48 steps |
| `game/tests/scorpion_rule_test.gd` | X12: `NEAR_PORTAL_GW` is (12160, 840), with a comment that it was (8400, 840); new `LEVEL_3_SCORPIONS` and `level_3_scorpions()` |
| `game/tests/test_giant_wood.gd` | X10: DS1–DS3 and their helpers, after GP1; the header says what they check and who added them |
| the eight re-pinned tests | X11: R14.6's rows, below. Each file's header says what Revision 14 changed |

Nothing else changed. In particular, none of these:
- `scorpion.gd`, `scorpion.tscn` or `scorpion_debug.gd` (section 1);
- `dunes.tscn`, its positions and seeds, or `game/tests/level_routes/dunes.json`;
- Main, `rudy.gd`, `rudy.tscn`, the HUD, the save module or its format;
- the walk test, `tools/make_placeholders.py` or `tools/draw_stand_ins.py`;
- Level 1, Level 2, Level 4, or Giant Wood's forest;
- `game/shaders/`, the wrapper or `teach/`.

Giant Wood's `quicksand.tscn` and `wood_ground.gd`, `scorpion.tscn`, and Level 1's `sword_pickup.tscn` are used as they are.

## Level 3 as built

The layout is R14.3's table, node for node; the forest is Revision 9's, unchanged. No node moved while the route was tuned. A playthrough on the route takes 1329 ticks in play, 22.2 s (the forest half alone took 926).

- **The scorpions** are `scorpion.tscn`, instanced as the dunes instance it, with `rng_seed` set in the scene to the dunes' values. Their territories are 8660–9260 (A), 10260–10860 (B), 10560–11160 (C) and 11210–11810 (D). QuicksandC (9460–9980) lies 200 px clear of A's and 280 px clear of B's.
- **The second sword stand** is Level 1's `sword_pickup.tscn` under `Enemies`, at x 5850, 130 px right of the waystone's `SpawnPoint` (x 5720). It is Level 4's Revision 12 pattern: Main's reset of `Enemies` brings it back.
- **The desert sky** fades in over the forest's as the camera passes x 5800 to 6400. Main's camera stops at `Bounds/Right` (`main.gd:121`), so at the circle the view spans x 10840–12760.
- **The oasis** is art only, behind the circle, from x 12560.
- **`Enemies` holds 9 nodes:** three mushrooms, the health pack, the second stand and four scorpions.

### The art

- `python3 tools/make_placeholders.py game/content/giant_wood/art/placeholders.json` wrote the 2 new placeholders and reported the 13 existing stand-ins `replaced, kept`.
- One import (exit 0), mipmaps set on `ENV-OASIS`, a second import (exit 0).
- `python3 tools/draw_stand_ins.py giant_wood` wrote 2 and left 13 `unchanged`. `--check giant_wood`: `counts: 15 stand-in`. `make_placeholders.py --check`: exit 0.
- An import after drawing changed no `.import` file (compared with the listing taken after the second import, `logs/l3one-build/imports_after_2nd.txt`).
- The new stand-ins' SHA-256s:
  - `ENV-DUNES-SKY.png` `07a358da21537449677c32471e241e48761ce85b5d67a3eb92b8434f017cec38`
  - `ENV-OASIS.png` `1ecba8c4ccc0c0c0e7c9fb738ca0ff9484dc72443640b7334311e28e3003b03e`
- **A fix while drawing:** the first oasis drawing clipped a palm's fronds at the image's left edge, which would show beside the circle. The palms moved to x 214, 356 and 600; columns 0 and 799 are now transparent from row 0 to 470.

### The mock frames

`logs/l3one-build/mock_frames.py` composes four frames from the scene's positions and the stand-ins, at game scale, with Rudy's idle frame: `mock_1_fade.png` (the sky half faded in), `mock_2_scorpion_a.png`, `mock_3_bcd_gap.png` and `mock_4_oasis.png`, and a contact sheet, `mock_sheet.png`. They are for the author to look at before playing; no test reads pixels.

**One thing they show:** at the circle, only the oasis's left half is on screen. It starts at x 12560, and the view ends at the bound, 12760. R14.3 put it there, and it was kept as accepted. Moving it left, or the circle and the bound right, would be a dated amendment.

## The gate, after the level and before the re-pin

`bash logs/l3one-gate/run_all.sh logs/l3one-gate/build`, the whole bracket, after the level, its art, its scene and its route (R14.9, step 2). It failed exactly as R14.1 says, and nothing else failed:
- `test_levels_list`: LV1–LV4;
- `test_menu_title`: TM8 (9 checks, 1 failed, 116 frames);
- `test_scorpion_r13_go_on`: 6 checks, 1 failed, then an abort, `Rudy did not reach Giant Wood's circle (at (9208.447…))`;
- `test_scorpion_r14_flow`: R14.4 and R14.5;
- `test_menu_end_card`, scratch and plain: 2 checks, 1 failed, 646 frames, the same abort;
- `test_save_game_best`: SG4; `test_save_write`: WR1;
- the starter: 2, 1 and 2, as designed.

Everything else kept the start rerun's counts: `test_giant_wood` 17 PASS in 2997 frames and `test_level_4` 19 in 3051, scratch and plain; the audit `3793a39b…`; the walk test 21 PASS twice, 4787 frames, with Level 3 at 1329 ticks and 0 hits; `--check giant_wood` 15 `stand-in`. No forbidden line. RF1–RF4 passed. The `ERROR:` lines were the exit-time "resources still in use" lines, and three that the failures above explain: `Progress.record:  is not in the level list` (SG4's dunes Main), `dunes is not in the level list` (WR1) and `level_9` (WR6, on purpose).

## DS1–DS3 and their mutations

`HOME=<this worktree's ../scratch-home> scripts/run-test.sh test_giant_wood.tscn 60 300`: `RESULT PASS: 20 checks, 0 failed, 3430 frames`. They run after GP1, in the order DS2, DS3, DS1, because DS1 ends the test (it frees Main):
- **DS2:** scorpion A was CHASING at x 8955.7 before the fall into the gap; afterwards every scorpion was BURIED, visible and at its start, and every mushroom, the pack and the stand were back.
- **DS3:** up at x 5720.0 with no gear, the stand not taken and visible; D held, the sword at x 5808.7 with 1 `pickup` sound; after a second fall the stand was back at (5850, 840).
- **DS1:** the four scorpions at their twins' x + 7660 with their twins' seeds; the ground the same at 2071 points, every 2 px from the dunes' x 960 to 5100; 3 pits, none within 336 px of a scorpion's start; the circle and the bound at the dunes' + 7660.

**Mutations,** each in a copy outside the repository (`/private/tmp/claude-501/s/388168014239/scratchpad/probe-j/`, `mutate.py` and `run_mutations.sh`), each exiting 1. Diffs and outputs are in `logs/l3one-build/mutations/`:

| # | Mutation | Failed |
|---|---|---|
| j1 | ScorpionD 50 px right | DS2 and DS1 |
| j2 | D's seed set to its new x, 11510 | DS1 |
| j3 | QuicksandC moved into A's territory, at 9200 | DS1 (the pit within A's territory; the ground differs at 129 points) |
| j4 | the gap's far bank 20 px closer | DS1 (10 points differ, from the dunes' x 4280) |
| j5 | ScorpionB a child of the level, not of `Enemies` | DS2 and DS1 |
| j6 | the stand a child of the level, not of `Enemies` | DS2 and DS3 |
| j7 | no stand | DS2 and DS3 (`Level 3 has no SwordStand`) |

R14.5 named one check per mutation; each named check failed, and j1 and j5–j7 also failed DS2, which counts the nodes under `Enemies` and their places.

## The re-pin (R14.6), file by file

Each file's header says what Revision 14 changed. None is deleted, and no expected value is weakened.

| File | Rows | What changed | Result alone, scratch `HOME` |
|---|---|---|---|
| `test_levels_list.gd` | LV1–LV4 | LV1 `level_1, level_2, giant_wood, level_4`. LV2 `path_of("giant_wood")` is Giant Wood's path; `dunes` and `level_9` give `""`. LV3 `id_of_path(giant_wood.tscn)` is `giant_wood`; `dunes.tscn` is no level. LV4 Giant Wood → Level 4 → `""`, and `dunes.tscn` → `""` | 5 PASS |
| `test_menu_title.gd` | TM8's fixture | only `giant_wood` completed; Continue runs Level 1, unchanged | 9 PASS, 123 frames |
| `test_scorpion_r13_go_on.gd` | R13.9's path, R13.9, R13.7 | Level 2's card, Enter, Level 3 (the Giant Wood card step is gone); R13.9 reads `level_3_scorpions()` against `LEVEL_3_SCORPIONS`; R13.7 reads Level 3's card from `NEAR_PORTAL_GW` | 9 PASS, 1150 frames (was 1328) |
| `test_scorpion_r14_flow.gd` | R14.4, R14.5 | the stage's card ends `Press Enter to return to the title`; Enter there gives the title over Level 1, `Main.level_path` `""`, New journey focused, Rudy WAITING, 3 hearts, no gear (J6, Run 4's wording) | 6 PASS, 842 frames |
| `test_menu_end_card.gd` | EC4's path, EC4 | Level 2's card (tick count 0 before Enter), Level 3, its circle from `NEAR_PORTAL_GW`; the same lines and the same arrival in Level 4 | 9 PASS, 1488 frames (was 1664) |
| `test_save_game_best.gd` | SG4 | a fresh Giant Wood Main, `NEAR_PORTAL_GW`, the best under `giant_wood` (37 ticks, 0.6167 s), Level 1's kept | 4 PASS, 386 frames |
| `test_save_write.gd` | WR1's id | `record("giant_wood", 1200)`; `level_9` and `level_1` kept beside it, three entries | 6 PASS |
| `test_save_newer.gd` | NW2's second id | `giant_wood`; both records now `BLOCKED` by the newer file | 3 PASS |
| `scorpion_rule_test.gd` | X12 | `NEAR_PORTAL_GW` (12160, 840); `LEVEL_3_SCORPIONS`; `level_3_scorpions()` | — |

**Left in place, unused afterwards** (R14.6): `NEAR_PORTAL_DUNES` (`save_game_test.gd:20`, `test_scorpion_r13_go_on.gd:43`), and the dunes branch of `test_menu_title.gd`'s `_continue_to()`. `save_test.gd`'s `DUNES` id is still used by `test_save_read` and the round trip, which ask `is_completed("dunes")` of a file.

## The final rerun

After the re-pin (R14.9, step 6), on 2026-12-18. Before it, one import (`godot --headless --path game --import`, exit 0, no `ERROR:` or `WARNING:` line, `logs/l3one-build/import_final.log`). Then, from this folder:
```bash
bash logs/l3one-gate/run_all.sh logs/l3one-gate/final
bash logs/l3one-gate/summarize.sh logs/l3one-gate/final > logs/l3one-gate/final_summary.txt
```
The script is Level 4's `run_all.sh` with its paths taken from the environment, so the order is Level 4's: the real-folder pair brackets everything; the walk test twice under the scratch `HOME`; every other suite in the scratch form; the round trip, the dust config at `realtime` and the two cost scripts alone; the scratch probe and `test_no_progress_anywhere`; plain `test_menu_end_card`, `test_real_folder_after`, the plain probe, then plain `test_giant_wood` and `test_level_4`; the teaching projects; the tool checks. The bracket opened at 23:20:40 and closed at 23:20:58, the times of `real_folder_before.txt` and `real_folder_after.txt`. Outputs, `status.txt` and both walk logs are in `logs/l3one-gate/final/`, the summary in `logs/l3one-gate/final_summary.txt`.

**What it showed:**
- **Exit status.** Every game test exited 0. The three solution checks exited 0, and the three starter checks exited 1, as designed, each on assertions (E1.2, E1.3; E2.3; E3.2, E3.3). Both self-tests and the three `--check`s exited 0.
- **Forbidden lines.** A grep of every output for `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource` and `couldn't resolve track` found **none**.
- **Counts.** Compared line by line with the start rerun's summary (`logs/l3one-start/summary.txt`), every line is the same except these, each as Revision 14 says, and the cost scripts' timings:

  | Output | Start (`c90413de`) | Final |
  |---|---|---|
  | `test_giant_wood`, scratch and plain | 17 checks, 2997 frames | 20 checks, 3430 frames |
  | the walk test, both runs | 26 checks, 5010 frames | 21 checks, 4787 frames |
  | `test_menu_end_card`, scratch and plain | 9 checks, 1664 frames | 9 checks, 1488 frames |
  | R13 | 9 checks, 1328 frames | 9 checks, 1150 frames |
  | `--check giant_wood` | 13 `stand-in` | 15 `stand-in` |

- **RF0–RF4** passed. The author's real save was 168 bytes, `99dac845…389402`, at both ends, and still is after the run.
- **GD4 and NP2.** GD4 found only `home_probe.txt`, and NP2 found nothing.

### The walk test, both runs
```
COUNTED: level_1: 734 ticks in play                          (both runs)
COUNTED: level_2: 931 ticks in play                          (both runs)
COUNTED: giant_wood: 1329 ticks in play                      (both runs)
COUNTED: level_4: 1205 ticks in play                         (both runs)
EARLY: 0 for every level, both runs
HITS: 0 hurt sounds and 3 hearts at the circle, every level, both runs
RESULT PASS: 21 checks, 0 failed, 4787 frames                (both runs)
```
Every `COUNTED`, `EARLY`, `HITS` and `RESULT` line appears exactly twice, once per run.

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
  effect_a           - game_off           +0.0076 ms  (round-mean ranges apart)
  effect_b           - game_off_running   +0.0010 ms  (round-mean ranges overlap: not told apart)
```
- Effect A is told apart from its control (+0.0058 ms at the baseline, +0.0065 at this session's start).
- Effect B is not told apart from its control here; at this session's start it was (+0.0025 ms). It has gone both ways across the level sessions' reruns (+0.0015 ms at the baseline).
- Neither script loads Level 3: the scorpion cost runs in its own arena (`cost_scorpions_arena.tscn`).

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each |
| `test_level_walk.tscn 60 300`, twice | `RESULT PASS: 21 checks, 0 failed, 4787 frames` each |
| `test_giant_wood.tscn 60 300`, scratch then plain | `RESULT PASS: 20 checks, 0 failed, 3430 frames` each |
| `test_level_4.tscn 60 300`, scratch then plain | `RESULT PASS: 19 checks, 0 failed, 3051 frames` each |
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
| `cost_scorpions.gd 60 300` | budget PASS, 0.0043 ms per scorpion per frame (at most 0.0046) |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0076 ms (ranges apart); effect_b − game_off_running +0.0010 ms (overlap) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL`: 2 / 1 / 2 failed, on assertions, as designed |
| `make_placeholders.py --self-test` | `self-test: PASS` |
| `draw_stand_ins.py --self-test` | `self-test: PASS` (18 PASS lines) |
| `draw_stand_ins.py --check level_2` / `giant_wood` / `level_4` | `counts: 11 stand-in` / `counts: 15 stand-in` / `counts: 20 stand-in`, exit 0 each |

## `ERROR:` and `WARNING:` lines, and what they mean

From the final rerun's outputs (`logs/l3one-gate/final/`):
- **`ERROR: N resources still in use at exit`**, 41 lines, with ObjectDB leak warnings. This is exit-time noise, as at every gate, and the wrapper does not match it.
- **`ERROR: Progress.record: level_9 is not in the level list`**, once, in `test_save_write`. WR6 checks it on purpose. The gate's two other `Progress.record` lines (SG4's and WR1's) are gone with their re-pins.
- **`WARNING: Progress: …`** in the save tests (their fixtures' unreadable, newer and unwritable files), and **`WARNING: Exponent too high`** in `test_save_read`. These are their fixtures' warnings, as before.
- No other `ERROR:` line appears. The imports in `logs/l3one-build/` have no `ERROR:` or forbidden line.

## How to play it

The author plays the level by hand; this session never opened a window. Run it from this folder (`fall-2026/shuai-z/assignment-10` in the worktree), with a `HOME` of its own, never the tests' `../scratch-home`:
```bash
mkdir -p ../play-home
HOME=/Users/eric/csye7270/course-fork/.claude/worktrees/recursing-fermi-cc2587/fall-2026/shuai-z/play-home godot --path game
```
- **This worktree's `../play-home` was empty before the author's play**, so the title showed no Continue. New journey runs Level 1, and Enter on each card goes on: Level 2, Level 3 (Giant Wood to the dunes), then Level 4. Enter on Level 4's card returns to the title.
- **A `giant_wood` best saved before Revision 14,** in another `play-home` or in the real save, is the forest-only time and now stale (J2). It stays as it is until a faster time replaces it, which the full level will not give.
- **`godot --path game` with the real `HOME`** plays on the author's own save. Its `dunes` entry is now an id outside the list, kept and written back unchanged (S3). Continue still runs Level 2. Finishing a level there changes the real save's SHA-256; RF1–RF4 allow that.

What to look at:
- **The seam:** past the waystone (5600) and the second stand (5850), the sky fades from forest to desert between camera x 5800 and 6400, over QuicksandA and B.
- **Scorpion A alone,** then QuicksandC, then B and C together, then D before the gap: the dunes' stretch, with the dunes' seeds.
- **The second stand** after a fall past the waystone: Rudy gets up without the sword, and it is a few steps right.
- **The circle by the oasis,** and whether the oasis cut at the right edge reads well (the mock frames' note).
- **The length:** about 22 s on the route at full speed, against the forest's 15.

## How a level session uses the contract

This is Level 4's section, still true, with what this session learned added. A level session adds only:
- one entry in `game/app/levels.gd`'s list;
- its scene and art under `game/content/<id>/`, with the stand-ins' record `art/stand_ins.json` (R7.4);
- its route, `game/tests/level_routes/<id>.json`;
- its drawing module, `tools/stand_ins/<id>.py` (R7.4).

Anything else needs a dated revision of the brief first, as Revisions 6, 7, 9, 11 and 14 show. `tools/draw_stand_ins.py` and `tools/make_placeholders.py` are shared: a change to either needs a dated revision first.

**Steps** (Run 6b's handoff gives each in full: `git show a9fe6c5c:fall-2026/shuai-z/assignment-10/HANDOFF.md`):
1. **The list entry.**
2. **The art.** Write the manifest, run the script, import, set mipmaps on everything but backdrops, then import again. Then **the stand-ins** (R7.3):
   - write `tools/stand_ins/<id>.py`, with one `draw_<name>` function per manifest row, each looking like the GDD and the level's image prompts. Import the shared helpers with `from draw_stand_ins import …`;
   - run `python3 tools/draw_stand_ins.py <id>`, then `--check <id>`, which must say `stand-in` for every row;
   - import once, and check that no `.import` file changed. For files git does not track yet, compare SHA-256 listings before and after;
   - compose mock frames at the scene's positions for the author to look at before playing (`logs/l3one-build/mock_frames.py` is this session's; Level 4's is `logs/level4-mock/mock_frames.py` in its worktree, `level-4-1fa5d7`, untracked like every log).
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
- **A ray that starts inside a `WorldBoundaryShape2D`'s half-plane does not hit it** (`hit_from_inside` is false). DS1 can load the dunes and Giant Wood side by side, 4000 px apart in y, and cast the scorpion's own ray in each without either seeing the other's boundary.
- **A still quicksand pit reads as ground to the scorpion's ray.** DS1 compares the ground, so it also counts the pits and keeps them out of every territory.
- **Rename a variable with care in a long test.** A regex rename of `stand` to `second_stand` also changed two message strings and a comment; they were put back by hand.
- **Look at the art where the camera stops.** The camera stops at the bound, so art placed near it is cut; mock frames at the real camera positions show it.

**Level 5, predicted** (not probed; its session's probe decides). With `level_5` appended after `level_4`:
- **re-pinned:** LV1 and LV4 (the list), and TM7: its fixture's "every level" gains `level_5`, and Continue then runs the last level, Level 5, so its expected value and its arrival check (`level_4_fresh()` today) change to Level 5's;
- **unchanged:** R13.7 and EC4, which read Level 3's card and lead to Level 4; R14.4 and R14.5, which read the stage, a scene outside the list, and end as the last level does whatever the list holds; `test_level_4`, which never presses Enter on Level 4's card; every row that reads Level 1's or Level 2's card; SG4, WR1 and NW2;
- **follows the list, no re-pin:** LW4 and LW5. The walk test then has 26 checks;
- **unknown until probed:** whether Level 5 needs an X item for Main, as R10.3 warns (the avalanche's scrolling screen, a vertical follow on the slope).

## What the next run may rely on

- **Level 3**, Giant Wood to the dunes, as R9.2 and R14.3 lay it out, between Level 2 and Level 4. Its route passes with 0 hits in 1329 ticks on every run.
- **`test_giant_wood`**: 20 PASS, 3430 frames, scratch and plain. Each of the 7 mutations j1–j7 fails its check, as do Revision 9's g1–g14 (Level 3's handoff).
- **The walk test**: 21 PASS, with Level 1 734, Level 2 931, Giant Wood 1329 and Level 4 1205 on both runs.
- **`GIANT_WOOD`, `NEAR_PORTAL_GW` (12160, 840), `LEVEL_3_SCORPIONS` and `level_3_scorpions()`** in `scorpion_rule_test.gd`, for any test that reaches Level 3 or its scorpions. `scorpions()` still reads the dunes' stage.
- **`dunes.tscn`** is unchanged and loaded by path by R1–R15, the audit, TP5 and TP6, and DS1. It is in no list; a Main that runs it ends on the last card's lines.
- **Every documented test passes** in its bracket (the final rerun), and the author's real save was unchanged at both ends.
- **`--check giant_wood`** says `stand-in` for all 15 rows.
- **A PNG drawn over a placeholder keeps its `.import` file and uid.** This has now been checked on 46 stand-ins: Level 2's 11, Giant Wood's 15 and Level 4's 20.

**Stale in `CLAUDE.md`, for the main session to fix** (a level session does not edit it):
- **"Every run":** a level session also follows "What Revision 14 learned", beside the lists for Levels 2–4.
- **The level list:** now four ids, `level_1`, `level_2`, `giant_wood`, `level_4`. That applies to "What this assignment added to Main" (which also cites `levels.gd`'s lines) and "The level contract".
- **"Project context":**
  - Giant Wood's bullet becomes Level 3, Giant Wood to the dunes: the desert half (R14.3), the four scorpions with the dunes' seeds, QuicksandC, the second stand at 5850, the desert sky's fade, the oasis, the circle at 12460 and the bound at 12760; "between Level 2 and the dunes" becomes "between Level 2 and Level 4"; 15 stand-ins;
  - the desert stretch's bullet: no longer a level, but the rule tests' stage, loaded by path; not in the list, so no card leads to it and Continue never runs it;
  - the scorpion's bullet: it plays in Level 3's desert half; its code does not change.
- **The test list:**
  - the walk test, 21 PASS with `COUNTED` 734, 931, 1329 and 1205;
  - `test_giant_wood`, 20 PASS: MU1–MU10, VP1, VP2, QS1–QS4, GP1, DS1–DS3, 3430 frames;
  - R13 9 PASS in 1150 frames; `test_menu_end_card` 9 PASS in 1488 frames;
  - `--check giant_wood`, `counts: 15 stand-in`;
  - `NEAR_PORTAL_GW` (12160, 840), `LEVEL_3_SCORPIONS` and `level_3_scorpions()` for tests that reach Level 3.
- **The re-pin blocks:** add "Revision 14's re-pins": LV1–LV4, R13.9, R13.7, R14.4, R14.5, EC4 and SG4 re-pinned; R13.9's path, EC4's path, TM8, WR1 and NW2 as fixtures (the table above). Note the unused `NEAR_PORTAL_DUNES` and the dunes branch of `_continue_to()`.
- **Section 1's claim**, as `CLAUDE.md` repeats it ("Out of scope": "the scorpion and the dunes"): the dunes are frozen as a stage; the scorpion plays in Level 3. R14.7 gives the new wording of section 1's three rows.
- **"Godot 4 names":** `hit_from_inside` on a `WorldBoundaryShape2D` (above).
- **"Unconfirmed":** Level 3 in play, as below.
- **The play command** for this worktree is the one above. The main checkout's stays as `CLAUDE.md` gives it.

## For the sound work

- **A heal sound** (from Level 2). The GDD's sound table (`../assignment-8/pitch/GDD.md:336-355`) needs a row for it, say SFX-HEAL, and `game/systems/audio/sfx.gd` an entry. Then `health_pack.gd` plays it in place of `Sfx.play(&"pickup")`. That change re-pins HP1, HP2, HP4 and HP5, which count `pickup` sounds, so it needs a dated revision first. GP1 does not count sounds.
- **Designed for Level 2 and not built:** SFX-BEETLE and SFX-CRUMBLE (R6.2).
- **Designed for Level 3 and not built:** SFX-SPORE (`GDD.md:345`) and SFX-SAND (R9.2). DS3 counts `pickup` sounds at the second stand; a new pickup sound would re-pin it too.
- **Designed for Level 4 and not built:** SFX-ARROW (`GDD.md:346`). A sound on SHOOTING's first tick, when the arrow leaves, would be the place for it.

## What is unverified

- **Level 3 in play.** The author played it once and found no problem. No window was opened in this session, and no test judges these; they rest on that play:
  - the seam between forest and desert, and whether the fade reads well;
  - the level's new length, about 22 s at full speed;
  - the oasis cut at the right edge of the view;
  - the two new stand-ins at game scale with the outline shader.
- **The mock frames** were composed in Pillow from the scene's numbers, not captured from the game.
- **The canopy detour** is still not walked by any test: the route skips it, and GP1 places Rudy on the branch.
- **The route** is one way across. It jumps over every scorpion and never fights one; DS2 wakes only scorpion A.
- **The cost scripts** ran once each in the bracket, not in three fresh processes. The scorpion cost runs in its own arena, not in Level 3, so the cost of Level 3 as a whole (four scorpions, three mushrooms, three pits and two backdrops in one scene) is not measured.
- **The same bytes on another machine,** for both tools, as before. Mipmaps in play are also unchecked, as before.
- **Level 5's prediction,** above, is not probed.
