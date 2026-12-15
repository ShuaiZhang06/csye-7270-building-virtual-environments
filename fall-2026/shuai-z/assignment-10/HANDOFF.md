# HANDOFF — Run 4: the re-pin

Claude Code (Claude Opus 5.5) wrote this at the end of Run 4, on 2026-12-14 and 15.

**The task.** `CHANGE-BRIEF.md` section 9, Run 4, "The re-pin": the earlier assertions in Revision 2, R2.3, and in Revision 4, R4.2. Each changes only as its column "What Run 4 does" says.

**The author's words:**
- "起草修订 4" ("draft Revision 4"), then "接受并提交" ("accept and commit"), committed in `65b55219`;
- "接着跑计划" ("go on with the plan");
- for the plan: "批准，含死亡计时" ("approved, timed with the deaths in it").

The plan session is `44239d04-98f0-4ad9-8c4f-42171484cecd`. Run 3b's handoff is in git: `git show 26c79593:fall-2026/shuai-z/assignment-10/HANDOFF.md`.

**Nothing was committed, and Run 5 was not started.**

**Every test passes.** "Tests that fail on purpose" is now empty: every row of R2.3 and R4.2 passes, and every "follows" row passes unchanged.

## The start of the run

Everything in Run 3b's handoff was rerun before any edit, in its bracket and forms.

**The first attempt stopped at its first test.** `test_real_folder_before` failed RF1 on the author's own `progress.json`, so the session stopped and reported. The author then wrote Revision 4 (`65b55219`).

**The second start matched R4.4 exactly:**
- the nine tests Run 3b lists under "Tests that fail on purpose" failed, each as written there;
- RF1 failed at the start of the bracket and RF4 at its end, each only on `["progress.json"]`;
- RF3 passed: `(1 files; changes [])`;
- every other test passed with Run 3b's counts.

## Files changed

`git status --short` after `godot --headless --path game --import` (exit 0):
```
 M game/app/main.gd
 M game/tests/checks.gd
 M game/tests/invulnerable_tint_checks.gd
 M game/tests/test_level_flow_pin.gd
 M game/tests/test_real_folder_after.gd
 M game/tests/test_real_folder_before.gd
 M game/tests/test_run_dust_state.gd
 M game/tests/test_save_game_unwritable.gd
 M game/tests/test_scorpion_r01_buried.gd
 M game/tests/test_scorpion_r13_go_on.gd
 M game/tests/test_scorpion_r14_flow.gd
?? logs/
?? sessions/approval-run4-plan-2.txt
?? sessions/approval-run4.txt
?? sessions/session-run4-plan-2-answer.md
?? ../scratch-home/
```
These are the eleven files the plan named. The import created no new file: no test file was added, so there is no new `.uid`. The `sessions/` files are the author's.

**`game/app/main.gd`: the doc comment on `level_path` only** (lines 75-78). "It survives a restart, so Enter on the end card plays it again." became:

> It survives a reload. Enter on an end card sets it to the next level in the level list, or back to Level 1's own after the last level, before the reload (D4).

**The helpers the tests gained:**
- **`_tap_key(code)`**, in `checks.gd`, `invulnerable_tint_checks.gd` and `test_run_dust_state.gd`. None of the three had a key helper. It is shaped like `_tap`: press, 2 physics frames, release. It sends `InputEventKey`s with both `keycode` and `physical_keycode` through `Input.parse_input_event` (Revision 3).
- **A read-only tick counter**, in `test_level_flow_pin.gd`, `test_scorpion_r13_go_on.gd` and `test_scorpion_r14_flow.gd`. Its `_physics_process` adds 1 to `_ticks_of[current_scene.get_instance_id()]` on each tick where the current scene is a ready `Main` in PLAYING or DYING (S10).
  - Keeping the count per Main instance means a reload never mixes two levels' counts, and no "follows" step needed a line changed.
  - Each expected time line is `"Time %.2f s" % (ticks / 60.0)`, from the counted ticks, never from Main's counter.

**Doc comments.** The header comments of the touched tests now describe the new pins. They are comments, not assertions.

## Every row changed

The kinds are R2.3's. "(Rev 4)" marks the rows that Revision 4, R4.2, added.
Each file:line is where the check call, or the changed line, now stands.

| File:line (now) | Id | Old message / expected | New message / expected | Kind |
|---|---|---|---|---|
| `checks.gd:430-432` | (unnamed) | "Enter on the end card plays the level again" / `_restart_requests == 1` | "Enter on Level 1's end card goes on to the dunes: one restart request, and Main.level_path is now the dunes' scene" / `_restart_requests == 1 and Main.level_path == "res://content/dunes/dunes.tscn"` (`DUNES_SCENE`, from brief section 1) | re-pinned |
| `checks.gd:136-142` | `_start_level()` | instances Main with whatever static `Main.level_path` holds | sets `Main.level_path = ""` before `MAIN.instantiate()` and prints `FIXTURE: Main.level_path set to "" before Main is instanced, as a new start of the game would` | fixture |
| `checks.gd:1169` (was `:1163`) | "Enter starts play on the same screen…", "then he is the player's at once…" | `await _tap(&"restart")` | `await _tap_key(KEY_ENTER)`. Messages and expected values unchanged | new input |
| `checks.gd:1226` (was `:1220`) | "Enter starts play under the same music…" | `await _tap(&"restart")` | `await _tap_key(KEY_ENTER)`, unchanged otherwise | new input |
| `invulnerable_tint_checks.gd:192` | setup "Enter starts play" | `await _tap(&"restart")` | `await _tap_key(KEY_ENTER)` | new input |
| `test_run_dust_state.gd:100` | D2 | `await _tap(&"restart")` | `await _tap_key(KEY_ENTER)` | new input |
| `test_scorpion_r01_buried.gd:27-33`, `:44` | R1.1, R1.2, R1.3 | Space pressed at tick 20 and released at 23; measured text "Space and J pressed" | `KEY_W` at ticks 20 and 23; measured text "W and J pressed". Expected values unchanged | new input |
| `test_level_flow_pin.gd:108` | L1 | "Level 1's end card shows exactly its three lines" / `["Level complete", "Press Enter to play again", "Press → to go on to the dunes"]` | "Level 1's end card shows exactly its lines under decision F, with no save path" / `["Level complete", "Time <t> s", "Press Enter to go on"]`, with t counted in play | re-pinned |
| `test_level_flow_pin.gd:115`, `:122` | L3 | "Enter on the card plays Level 1 again" / Level 1, PLAYING, no title, Rudy PLAY, hearts 3, gear NONE | "Enter on Level 1's card goes on to the dunes" / the dunes' scene, PLAYING, no title, Rudy PLAY, hearts 3, gear NONE | re-pinned |
| `test_level_flow_pin.gd:131-135` | L2 | — | `Main.level_path = ""`, then `get_tree().reload_current_scene()`, printed as `FIXTURE: Main.level_path set back to "" and the scene reloaded…`, before the second Level 1 card. L2's assertion is unchanged | fixture |
| `test_scorpion_r13_go_on.gd:82` | R13.3 | "Level 1's end card shows the go_on line under its two lines" / `LEVEL_1_CARD` (the 3 old lines) | "Level 1's end card shows its lines under decision F" / `["Level complete", "Time <t> s", "Press Enter to go on"]` | re-pinned |
| `:100` | R13.4 | "Enter on Level 1's card still plays Level 1 again" / Level 1, PLAYING, no title, hearts 3 | "Enter on Level 1's card goes on to the dunes, arriving as go_on does" / the dunes, PLAYING, no title, Rudy PLAY within 1 px of (300, 840), hearts 3, gear NONE, and four scorpions each BURIED, visible, at its `SCORPION_STARTS` x on y 840. **Still one check.** It walks the level's `Enemies` itself, not `scorpions()`: an enemy that is not a Scorpion (Level 1's goblins, if Enter led back there) makes the check false and is listed as "<name> not a scorpion", and nothing else is read from it. A missing `Enemies` node is listed the same way. This is the fix after the author's gate (see below) | re-pinned |
| `:109-113` | before R13.5 | — | the same `level_path = ""` and reload fixture, printed | fixture |
| `:174` | R13.7 | `DUNES_CARD` = `["Level complete", "Press Enter to play again"]` | `["Level complete", "Time <t> s", "Press Enter to return to the title"]`, with t from the dunes Main's own count. The rest of R13.7 is unchanged | re-pinned |
| `test_scorpion_r14_flow.gd:96` | R14.4 | "…shows the end card, with its two lines" / COMPLETE, CELEBRATING, `["Level complete", "Press Enter to play again"]` | "…shows the end card, with the last level's lines under decision F" / COMPLETE, CELEBRATING, `["Level complete", "Time <t> s", "Press Enter to return to the title"]`. t counts R14.2's and R14.3's falls and respawns (S10; "approved, timed with the deaths in it") | re-pinned |
| `:107`, `:114` | R14.5 | "Enter on the card plays the stretch again, from its start" / dunes, PLAYING, no title, Rudy at (300, 840), hearts 3, gear NONE, checkpoint start | "Enter on the dunes' card returns to the title over Level 1, New journey focused" / a new Main on Level 1's scene, TITLE, the title showing, `gui_get_focus_owner()` the Button "New journey", Rudy WAITING, hearts 3, gear NONE, checkpoint start. The dunes' start position is dropped | re-pinned |
| `:124-125` | before R14.6 | — | `await fresh_main(DUNES, false)` and `FIXTURE: a fresh Main on the stretch, in play at its start…`. R14.6's assertion is unchanged | fixture |
| `test_save_game_unwritable.gd:31`, `:35` | GU2 | "S8: the game stays playable: Enter on the card plays Level 1 again, in play" / PLAYING, Rudy PLAY, hearts 3, no card, Level 1 | "S8: the game stays playable: Enter on the card goes on to the dunes, in play" / the same, with the dunes' scene | re-pinned |
| `test_real_folder_before.gd:18` | RF1 | "the real folder has no progress.json or progress.json.tmp" / neither key | "the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read" / no `progress.json.tmp`. The measured text shows the `progress.json` entry, or "none" | re-pinned (Rev 4) |
| `test_real_folder_after.gd:29` | RF4 | "the real folder has no progress.json or progress.json.tmp" / neither key | "the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before" / no `.tmp`, and `listing.has("progress.json") == stored.has("progress.json")` | re-pinned (Rev 4) |

**Not touched:**
- RF3;
- every "follows" row: `checks.gd` from the old `:431` on, run dust D3–D11, D13 and D14, R13.5, R13.6, R13.8, R13.9 and R14.6.

Each of them passes unchanged.

## How `_start_level()` fixes every stop in `checks`

- `checks.gd:142` is the only `MAIN.instantiate()` in the file. Every part that makes a new Main does so through `_start_level()`.
- With `level_path = ""`, `_take_level()` keeps the scene's own `Level1` (`main.gd:106-107`).
- So the 18 SCRIPT ERRORs Run 3b listed are gone: 9 at the old `:140`, and 9 at each part's first `Level1` access.
- The log has 14 `FIXTURE: Main.level_path set to ""` lines, one for each `_start_level()` call, and no SCRIPT ERROR.

## The final rerun

**The order:**
1. `./scripts/run-test.sh test_real_folder_before.tscn 60`.
2. Every suite as `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60` (realtime for run dust config), plus `test_menu_end_card`. Independent tests ran as parallel calls; round trip write then read ran in one call.
3. `cost_scorpions.gd 60 300`, then `cost_effects.gd 60 300`, each alone, scratch form.
4. Scratch `test_user_dir_probe.gd 60`, then `test_no_progress_anywhere.tscn 60`.
5. Plain `./scripts/run-test.sh test_menu_end_card.tscn 60`.
6. `./scripts/run-test.sh test_real_folder_after.tscn 60`.
7. Plain `./scripts/run-test.sh test_user_dir_probe.gd 60`.
8. The teaching checks in the plain form: `GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e{1_emerge,2_give_up,3_ledge}.tscn 60`, and the same three with `GODOT_PROJECT=teach/starter`, one command each.

**Exit status:** every game test exited 0, the three solution checks exited 0, and the three starter checks exited non-zero, as designed.

**Forbidden lines.** A Grep of every current `logs/game_*`, `logs/solution_*` and `logs/starter_*` log found **no** match for `SHADER ERROR|SCRIPT ERROR|Failed loading resource|couldn't resolve track|Cannot open file|Resource file not found|Parse Error|Error loading resource|Failed to load script|run-test.sh: FAILED`. The only matches are under `logs/gate-run3b/`, the author's saved copies from Run 3b.

**Two kinds of logs this run did not write:**
- `logs/gamemut_*`: mutation logs from an earlier gate, which show FAILs on purpose;
- `logs/gate-*`: the author's saved gate logs.

### The real folder at both ends of the bracket

| When | `progress.json` (the author's own save) |
|---|---|
| Before (`test_real_folder_before`, RF1) | `168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402` |
| After (`test_real_folder_after`, RF4) | `168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402` |

The stored listing is `scratch-home/real-folder/listing.json`, 88 bytes, sha256 `4c9bf9ef3d425ddf66f8a954889fa9b3ec43d039e6b10dcc44ee5ece069bf99c`.

```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  RF1 the real folder has no progress.json.tmp; a progress.json there is the player's own, listed by size and SHA-256 and never read  (keys ["progress.json"]; progress.json 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
PASS  RF2 the listing is stored  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json)
RESULT PASS: 3 checks, 0 failed
...
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (1 files; changes [])
PASS  RF4 the real folder has no progress.json.tmp, and progress.json exists after exactly when it existed before  (keys ["progress.json"]; progress.json before 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402, after 168 99dac8451bc736a55e8b20406f55f4ef12eb9dc6f1d3dbbaf36f2bb7db389402)
RESULT PASS: 3 checks, 0 failed
```

### The re-pinned tests, pasted

`checks.tscn 60 300`: 141 `PASS` lines, then `all checks passed`. The re-pinned and new-input lines:
```
PASS  Enter on Level 1's end card goes on to the dunes: one restart request, and Main.level_path is now the dunes' scene  (restart requests 1, level_path "res://content/dunes/dunes.tscn")
PASS  Enter starts play on the same screen, fading the title out and the hearts in  (playing true, fading true, hearts alpha 1.00)
PASS  Enter starts play under the same music: it does not start again  (starts 1)
```

`test_level_flow_pin.tscn 60`:
```
PASS  L5 D on the title changes no level  (same Main true, state TITLE, title shown true, Rudy WAITING, x 300.0 -> 300.0)
PASS  L4 D during play changes no level  (same Main true, state PLAYING, Level 1 true, end card false, Rudy at x 650.0)
PASS  L1 Level 1's end card shows exactly its lines under decision F, with no save path  (lines ["Level complete", "Time 1.72 s", "Press Enter to go on"]; expected ["Level complete", "Time 1.72 s", "Press Enter to go on"] from 103 ticks counted in play)
PASS  L3 Enter on Level 1's card goes on to the dunes  (new Main, level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY, hearts 3, gear NONE)
PASS  L2 a fresh press of D on Level 1's card goes on to the desert stretch, in play  (new Main, level res://content/dunes/dunes.tscn, state PLAYING, title false)
RESULT PASS: 5 checks, 0 failed, 496 frames
```

`test_scorpion_r13_go_on.tscn 60`:
```
PASS  R13.1 D and the right arrow on the title change no level  (same Main true, state TITLE, level res://content/level_1/level_1.tscn)
PASS  R13.2 D in play, tapped and held, changes no level  (same Main true, state PLAYING, level res://content/level_1/level_1.tscn, Rudy at x 724.7)
PASS  R13.3 Level 1's end card shows its lines under decision F  (lines ["Level complete", "Time 2.55 s", "Press Enter to go on"]; expected ["Level complete", "Time 2.55 s", "Press Enter to go on"])
PASS  R13.4 Enter on Level 1's card goes on to the dunes, arriving as go_on does  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE; ScorpionA BURIED at 1300, ScorpionB BURIED at 2900, ScorpionC BURIED at 3200, ScorpionD BURIED at 3850)
PASS  R13.5 D held from play into the card does not go on  (same Main true, end card true, 30 frames after it showed with D still held)
PASS  R13.6 the right arrow on Level 1's card starts the stretch in play, 3 hearts, no gear  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE)
PASS  R13.9 go_on's stretch has its four scorpions, every one BURIED at its place  (ScorpionA BURIED at 1300, ScorpionB BURIED at 2900, ScorpionC BURIED at 3200, ScorpionD BURIED at 3850)
PASS  R13.7 the stretch's card has no go_on line, and the right arrow and D do nothing there  (lines ["Level complete", "Time 0.48 s", "Press Enter to return to the title"] (expected ["Level complete", "Time 0.48 s", "Press Enter to return to the title"]), same Main true, end card true)
PASS  R13.8 D on Level 1's card starts the stretch in play, 3 hearts, no gear  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE)
RESULT PASS: 9 checks, 0 failed, 972 frames
```

`test_scorpion_r14_flow.tscn 60`:
```
PASS  R14.1 the stretch starts in play, at its start, with 3 hearts and no gear  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE)
PASS  R14.2 a fall in the gap before the waystone is lit brings Rudy back to the start  (checkpoint start, Rudy at (300.0, 840.0), hearts 2)
PASS  R14.3 a fall in the gap after the waystone is lit brings Rudy back to the waystone  (checkpoint waystone, Rudy at (2420.0, 840.0), waystone spawn (2420.0, 840.0), hearts 1)
PASS  R14.4 the teleport circle shows the end card, with the last level's lines under decision F  (state COMPLETE, Rudy CELEBRATING, lines ["Level complete", "Time 4.77 s", "Press Enter to return to the title"]; expected ["Level complete", "Time 4.77 s", "Press Enter to return to the title"] from 286 ticks counted in play, two falls included)
PASS  R14.5 Enter on the dunes' card returns to the title over Level 1, New journey focused  (level res://content/level_1/level_1.tscn, state TITLE, title true, focus New journey, Rudy WAITING, hearts 3, gear NONE, checkpoint start)
PASS  R14.6 defeated by scorpion A before the waystone, Rudy starts over at the start, and every scorpion is back, BURIED  (Rudy DEFEATED after 3 hits, A had chased to x 1000; then checkpoint start, Rudy at (300.0, 840.0), hearts 3; ScorpionA BURIED at 1300, ScorpionB BURIED at 2900, ScorpionC BURIED at 3200, ScorpionD BURIED at 3850)
RESULT PASS: 6 checks, 0 failed, 842 frames
```
**R14.4 is the first exact timing of a run with deaths in it.** Main's card time (4.77 s) equals the test's own count: 286 ticks, two falls and respawns included. So Main counts deaths and respawns as S10 says, at least for falls.

`test_scorpion_r01_buried.tscn 60`:
```
PASS  R1.1 with Rudy on its spot while the title shows, A stays BURIED and nothing hurts anyone  (BURIED on 120 of 120 ticks, title true, Rudy WAITING 0.0 px away, hearts 3 -> 3, hurt +0, stomp +0, W and J pressed)
PASS  R1.2 while BURIED, its ripple shows and its body is hidden  (ripple shown on 120, body hidden on 120 of 120 ticks)
PASS  R1.3 once play starts, A wakes on the first tick it sees Rudy in play, 0 px away  (Rudy in play from sample 2 after Enter; A then EMERGING)
RESULT PASS: 3 checks, 0 failed, 125 frames
```

`test_save_game_unwritable.tscn 60`:
```
PASS  GU1 when the save fails, the end card's last line is S7's, nothing is written and progress stays empty  (card ["Level complete", "Time 0.45 s", "Press Enter to go on", "Progress could not be saved."]; folder made false; level_1 completed false)
PASS  GU2 S8: the game stays playable: Enter on the card goes on to the dunes, in play  (state PLAYING, Rudy PLAY, hearts 3, level res://content/dunes/dunes.tscn)
RESULT PASS: 2 checks, 0 failed, 176 frames
```

**Other new-input tests:**
- `invulnerable_tint_checks.tscn` at 30, 60 and 144: 15 `PASS` lines each, then `all checks passed`.
- `test_run_dust_state.tscn 60`: 14 `PASS` lines, then `all checks passed`.

### Every test, with its result

| Test | Result |
|---|---|
| `test_real_folder_before` / `_after` (plain) | `RESULT PASS: 3 checks, 0 failed` each (above) |
| clips / states / edges 60 / edges 30 / pin | `RESULT PASS`: 51 / 99 / 108 / 66 / 20 |
| `checks.tscn 60 300` | 141 PASS, `all checks passed` |
| invulnerable tint at 30 / 60 / 144 | 15 PASS each, `all checks passed` |
| slash sparks config / state | `PASS  test_slash_sparks_config: 0 failure(s)` / 14 PASS, `all checks passed` |
| run dust config at 60 and realtime | `PASS  test_run_dust_config: 0 failure(s)` each |
| run dust state | 14 PASS, `all checks passed` |
| input map | `RESULT PASS: 4 checks, 0 failed` |
| level flow | `RESULT PASS: 5 checks, 0 failed, 496 frames` |
| R1 | `RESULT PASS: 3 checks, 0 failed, 125 frames` (Run 2b's frame count) |
| R2–R12, R15 | 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 3: each `RESULT PASS` with Run 2b's frame counts (89, 110, 808, 136, 395, 777, 518, 412, 652, 241, 1822, 396) |
| R13 | `RESULT PASS: 9 checks, 0 failed, 972 frames`, again after the R13.4 fix (below) |
| R14 | `RESULT PASS: 6 checks, 0 failed, 842 frames` |
| audit | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193` (unchanged) |
| levels list / save read / newer / write / unwritable | 5 / 20 / 3 / 6 / 3, each `RESULT PASS` |
| round trip write, then read | `RESULT PASS: 1 checks`, then `RESULT PASS: 2 checks` |
| guard | `RESULT PASS: 4 checks, 0 failed` |
| 2b: best / pause / title / unwritable | 4 / 2 / 5 / 2, each `RESULT PASS` |
| probe / menu title / menu pause | 8 / 9 / 7, each `RESULT PASS` |
| `test_menu_end_card`, scratch then plain | `RESULT PASS: 9 checks, 0 failed, 1307 frames` each |
| `test_user_dir_probe.gd`, scratch then plain | `FORM: scratch HOME`, then `FORM: real HOME; this run writes nothing`; `RESULT PASS: 3 checks, 0 failed` each |
| `test_no_progress_anywhere` | `PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])`, `RESULT PASS: 2 checks, 0 failed` |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0046) <= 0.05 ms, at 8 scorpions CHASING, view off` |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0065 ms; effect_b − game_off_running +0.0033 ms; effect_b − game_off +0.0026 ms (round-mean ranges overlap: not told apart) |
| solution E1 / E2 / E3 | `RESULT PASS: 3 checks, 0 failed` each |
| starter E1 / E2 / E3 | `RESULT FAIL: 3 checks, 2 failed` (E1.2, E1.3) / `1 failed` (E2.3) / `2 failed` (E3.2, E3.3), each on an assertion, as designed |

### Against the plan's expected counts
They all match:
- checks 141;
- tint 15 at each of 30, 60 and 144;
- run dust state 14, R1 3, level flow 5, R13 9, R14 6;
- `test_save_game_unwritable` 2;
- RF before 3 and after 3.

Frame counts moved only where the plan said they would, because of the reload fixtures: level flow 492 → 496, R13 969 → 972, R14 839 → 842.

### Tests that fail on purpose

**None.** Every row of R2.3's two tables and of R4.2 now passes, and so does every "follows" row. The starter's teaching checks fail by design; they are not earlier assertions.

## The R13.4 fix, after the author's gate

**The author's words:** "先修 R13.4" ("fix R13.4 first").

**What the gate found.** At the gate, the author ran a mutation: in `main.gd`, the `_go_on_from_card()` call was replaced by `_restart()`, so Enter on Level 1's card replays Level 1. Under it, `test_scorpion_r13_go_on` failed only by a SCRIPT ERROR, with no FAIL line:
```
SCRIPT ERROR: Invalid access to property or key 'name' on a base object of type 'Nil'.
```
**The cause.** R13.4 walked `scorpions()` before knowing which level was running. On Level 1 the enemies are goblins, `child as Scorpion` gives null, and `s.name` crashed.

**The fix**, in `test_scorpion_r13_go_on.gd`'s R13.4 only:
- it walks `main.get_child(0)`'s `Enemies` itself;
- a child that is not a Scorpion sets the check false and is listed as "<name> not a scorpion", with nothing else read from it;
- a missing `Enemies` node is listed as "no Enemies node".

R13.4's message, its expected value and every other condition are unchanged. No other file changed: `scorpion_rule_test.gd` is untouched.

**The rerun.** Only this test was rerun, as the author asked:

`HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_scorpion_r13_go_on.tscn 60`, exit 0:
```
PASS  R13.4 Enter on Level 1's card goes on to the dunes, arriving as go_on does  (level res://content/dunes/dunes.tscn, state PLAYING, title false, Rudy PLAY at (300.0, 840.0), hearts 3, gear NONE; ScorpionA BURIED at 1300, ScorpionB BURIED at 2900, ScorpionC BURIED at 3200, ScorpionD BURIED at 3850)
RESULT PASS: 9 checks, 0 failed, 972 frames
```
The log has no SCRIPT ERROR, SHADER ERROR or Failed loading resource line.

**Not done.** The mutation was not rerun in this session. Whether R13.4 now fails on its assertion under it is for the author's gate.

## `ERROR:` lines, and what they mean

- **`ERROR: N resources still in use at exit`**, with the ObjectDB leak warning, in many logs, as at every earlier gate. The wrapper does not match them (`CLAUDE.md`, "Tests").
- **`ERROR: Progress.record: level_9 is not in the level list`**, in `test_save_write`: WR6 checks it on purpose.

No other `ERROR:` line appears in any current log.

## What Run 5 may rely on

- **Every documented test passes in its bracket**, with the counts above. The real folder's `progress.json` (the author's save, `99dac845…389402`) stays byte for byte the same through the bracket.
- **R2.3 and R4.2 are done.** `CLAUDE.md`'s list "Assertions that change on purpose" describes work that is now finished. Whether to reword it is the author's decision.
- **Test helpers:**
  - `_tap_key(code)` exists in `checks.gd`, `invulnerable_tint_checks.gd` and `test_run_dust_state.gd`;
  - the per-Main tick counter exists in level flow, R13 and R14. Its times match Main's card exactly.
- **Main's flow is unchanged since Run 3b.** Only the comment on `level_path` differs.
- **Tests to rerun at Run 5's start:** everything in "The final rerun" above, in the same order and forms.

## What is unverified

- **A real launch.** None of this has been seen on screen. The author's human check after Run 3b used the real `HOME`, and Run 4 changed no game behaviour.
- **No mutation runs of the re-pinned rows.** For example, nobody has run `checks.gd:431` against a Main that leaves `level_path` at `""`, or R14.4 against a Main that stops counting during DYING. Each new expected value is from the brief, and each would fail on the old behaviour by construction, but none was made to fail.
- **A death by a hit inside a timed run.** R14.4 times two falls; no test times a death by a scorpion or the spikes.
- **The cost scripts** ran once each, not in three fresh processes.
- **Quit, and Web-only behaviour** (F10), remain untested.
