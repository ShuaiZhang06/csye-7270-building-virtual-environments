# HANDOFF — Run 2b: the game saves (S5–S10), and the F1 sweep

Written by Claude Code (Claude Opus 5.5) at the end of Run 2b, 2026-12-14. The task is `CHANGE-BRIEF.md` section 9, Run 2, the part the author split off as 2b. The author's words were "跑 Run 2b" ("run Run 2b"). Run 2a's handoff is in git: `git show d8074a21:fall-2026/shuai-z/assignment-10/HANDOFF.md`. Nothing was committed.

The author's three changes to the 2a plan still hold:
1. Level 1 is `""` in Main, and `Levels.id_of_path("")` is `level_1`.
2. **No test reads Main's tick counter.** `_play_ticks` is private, and every expected time is ticks the test counts itself.
3. Unknown top-level keys are dropped, and unknown level ids are kept (2a's "Decisions").

**No earlier assertion changed**, and none failed at any point in this run.

## The start of the run
**The tests 2a's handoff listed** were rerun before any edit, in its order, and all passed:
- `test_real_folder_before` 3;
- `test_levels_list` 5, `test_save_read` 20, `test_save_newer` 3, `test_save_write` 6, `test_save_unwritable` 3;
- round-trip write 1, then read 2;
- `test_real_folder_after` 3, with 0 files apart from `logs/`;
- with the scratch HOME, the guard 4;
- the probe 3 in each form;
- `test_input_map_pin` 4, `test_level_flow_pin` 5, `checks.tscn 60 300` 141 with "all checks passed";
- R1–R15: 57;
- the audit, digest `3793a39b6d0533e388e9a8d72abb973856f16193`.

Those logs have since been overwritten by later runs of the same tests, so only their counts are given here. The output pasted below comes from the final runs.

## Files changed

| File | Change |
|---|---|
| `game/tests/test_user_dir_probe.gd` | **The author's gate fix, made first.** Under the scratch HOME, `user://home_probe.txt` is written only when all of these hold: H1, H2, and both paths start with `<scratch-home>/`. Otherwise H3 fails with "nothing written". Under the real HOME it still writes nothing |
| `game/systems/save/progress.gd` | `_decide_launch()`: when the launched scene is the main scene, it now calls `load_progress()` once. The header comment says so. No other change |
| `game/app/main.gd` | See the diff below |
| `game/ui/hud.gd` | `set_title_warning(warning)` (S5, S6) is new. `show_end_card(duration, offer_go_on := false, save_warning := "")` takes the S7 line. A line is hidden when its text is `""`. `show_title()` is unchanged |
| `game/ui/hud.tscn` | Two new `Label`s, both hidden at first, in the existing font style (26 px, outline 8): `Title/Warning`, after `Hint` and wrapping, and `EndCard/Lines/SaveWarning`, after `GoOn` |
| `game/tests/save_game_test.gd` | **New.** The base of the 2b tests. It extends `scorpion_rule_test.gd`, so the real Main runs at 60 fps with input sent by `Input.parse_input_event`. Its tick counter counts the test node's own `_physics_process` ticks while Main is PLAYING or DYING. It also has the scratch-folder fixture helpers and the brief's three texts, copied from S5, S6 and S7 |
| `game/tests/test_save_game_best.{gd,tscn}` | **New.** SG1–SG4 (S7, S10) |
| `game/tests/test_save_game_pause.{gd,tscn}` | **New.** PA1–PA2 (F8) |
| `game/tests/test_save_game_title.{gd,tscn}` | **New.** TT1–TT5 (S5, S6, F2, S10's "the title does not count") |
| `game/tests/test_save_game_unwritable.{gd,tscn}` | **New.** GU1–GU2 (S7's card line, S8) |
| `game/tests/test_no_progress_anywhere.{gd,tscn}` | **New.** NP1–NP2 (F1). It runs under the scratch HOME only, and searches `<scratch-home>/Library` for `progress.json` or `.tmp` |
| six `.uid` files beside the new `.gd` files | **Created by the import**, and they should be committed |

**The `main.gd` diff**, the substance of the run:
```
+var _play_ticks := 0 ## S10: physics ticks in play on this level; private, no test reads it
+var _save_line := "" ## S7: the end card's line, after the save on the circle
...
 		_hud.show_title()
+		_show_load_warning.call_deferred()
...
+func _show_load_warning() -> void:
+	if state == State.TITLE:
+		_hud.set_title_warning(Progress.load_warning)
...
 func _physics_process(_delta: float) -> void:
+	if state == State.PLAYING or state == State.DYING:
+		_play_ticks += 1
...
-		level_path = DUNES
+		level_path = Levels.next_path(level_path)
...
 	state = State.COMPLETE # entered once; input stops
+	Progress.record(Levels.id_of_path(level_path), _play_ticks) # S7: it writes only a first or a better time
+	_save_line = Progress.save_warning
...
-	_hud.show_end_card(FADE_TIME, level_path == "")
+	_hud.show_end_card(FADE_TIME, level_path == "", _save_line)
```
`const DUNES` is removed, so Main no longer names a level. A doc paragraph above the class explains the timer and the save. `git diff --stat` for tracked files: 5 files, the four game files plus the probe.

**After the edits:** `godot --headless --path game --import` ran once. Then `git status --short` showed the five `M` files and the new files as `??`, as listed. The import changed no other tracked file. Also untracked: `logs/`, `sessions/approval-run2b.txt` (the author's) and `../scratch-home/`, which must not be committed (2a's note).

## One bug found and fixed during the run
The first version passed every test, but it would have failed in real play.
- **The cause.** At the game's own launch, `Progress` loads the save in a call it defers from its `_ready()`. Main's `_ready()` runs before deferred calls are flushed. So Main read `Progress.load_warning` while it was still `""`, and the S5/S6 title line would never have shown.
- **Why no test caught it.** The tests call `use_path()` and `load_progress()` before they make Main, and a test scene is never the main scene.
- **The fix.** Main now sets the line in `_show_load_warning()`, deferred from its own `_ready()`. Deferred calls run in the order they were queued, and Progress queued its call first, from an autoload's `_ready()`, before the main scene's `_ready()`.
- **What was rerun.** Every suite that loads Main was rerun under the scratch HOME after the fix, inside a fresh real-folder bracket (below).
- **Still unverified.** That the line shows at a real launch; see "What is unverified".

## Decisions (not made by the brief)
- **What the timer counts.** It counts Main's physics ticks while Main is `PLAYING` or `DYING`. S10 says deaths and respawns count, and in this game a respawn happens inside `DYING`. A pause is excluded because Main stops with the tree (PA1 shows 0 ticks during 120 paused frames). The title is excluded because its state is `TITLE`, so TT2 counts 0 title ticks. `_play_ticks` starts at 0 in every new Main, and every level start reloads Main.
- **`record()` is called before the celebration**, on the tick the circle is reached, so S10's "to the tick Rudy reaches its teleport circle" is exact. The end card shows the warning only after the fade, as before.
- **`go_on` still works only on Level 1's card** (`level_path == ""`), as Assignment 9 and R13.7 have it. Run 2b only takes its destination from the level list. D4's Enter-goes-on is Run 3's job.
- **The S7 line is the last line of the card,** under the go_on line. The card's other lines are unchanged, and `card_lines()` reads only visible labels, so L1 and R13.3 still see exactly their three lines.

## Test commands and their real results
Every command was run from this folder, through `./scripts/run-test.sh`, unpiped. Every run listed exited 0, and the wrapper never printed `run-test.sh: FAILED`. The scratch-HOME form is `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60`, written `HOME=…scratch-home` below.

### The probe, after the gate fix
`./scripts/run-test.sh test_user_dir_probe.gd 60`
```
HOME: /Users/eric
OS.get_user_data_dir(): /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy
globalize_path("user://"): /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy/
scratch-home: /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FORM: real HOME; this run writes nothing
PASS  H1 user data is $HOME + the app_userdata path for Walker Rudy  (expected /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  H2 user:// globalizes to the same folder  (/Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy/)
PASS  H3 user data is not under scratch-home  (/Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
RESULT PASS: 3 checks, 0 failed
```
`HOME=…scratch-home ./scripts/run-test.sh test_user_dir_probe.gd 60`
```
HOME: /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
OS.get_user_data_dir(): /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy
globalize_path("user://"): /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/
scratch-home: /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FORM: scratch HOME
PASS  H1 user data is $HOME + the app_userdata path for Walker Rudy  (expected /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  H2 user:// globalizes to the same folder  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/)
FIXTURE: wrote user://home_probe.txt (opened true)
PASS  H3 a file written to user:// lands under scratch-home  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/home_probe.txt)
RESULT PASS: 3 checks, 0 failed
```

### The 2b tests
Each ran four times:
1. under the real HOME, before the fix (their first run);
2. under the scratch HOME, before the fix (sweep 1);
3. under the real HOME, before the fix, inside the second real-folder pair;
4. under the scratch HOME, after the fix (sweep 2).

All four gave the same tick counts, file contents and SHA-256 values. The final runs follow, with the `push_warning` backtraces shortened to their first line.

`HOME=…scratch-home ./scripts/run-test.sh test_save_game_best.tscn 60`
```
FIXTURE: test folder /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/save-tests/game-best, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: save path /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/save-tests/game-best/progress.json; Progress.load_progress() -> MISSING
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: Level 1, run 1: 57 ticks; file: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 0.95\n\t\t}\n\t}\n}
PASS  SG1 a first completion of Level 1 writes its best as exactly the ticks the test counted / 60, with no save line on the card  (57 ticks; file best 0.95, ticks / 60 = 0.95; card ["Level complete", "Press Enter to play again", "Press → to go on to the dunes"])
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: Level 1, run 2: 117 ticks
PASS  SG2 a slower completion writes nothing  (117 ticks > 57; sha256 d6dfaf231e7fc297f99aa3c59c634d6dbaaa51f2c8b7ece6465a643810b26431 -> d6dfaf231e7fc297f99aa3c59c634d6dbaaa51f2c8b7ece6465a643810b26431)
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: Level 1, run 3: 28 ticks; file: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 0.4666666666666667\n\t\t}\n\t}\n}
PASS  SG3 a faster completion replaces the best with exactly its ticks / 60  (28 ticks < 57; file best 0.46666666666667, ticks / 60 = 0.46666666666667)
FIXTURE: Rudy placed at (4500.0, 840.0), 300 px left of the stretch's teleport circle
COUNTED: the dunes: 37 ticks; file: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 0.4666666666666667\n\t\t},\n\t\t\"dunes\": {\n\t\t\t\"best_seconds\": 0.6166666666666667\n\t\t}\n\t}\n}
PASS  SG4 completing the dunes writes its own best under "dunes", and Level 1's stays  (37 ticks; dunes 0.61666666666667, ticks / 60 = 0.61666666666667; level_1 0.46666666666667)
RESULT PASS: 4 checks, 0 failed, 386 frames
WARNING: 11 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 3 resources still in use at exit (run with --verbose for details).
```
`HOME=…scratch-home ./scripts/run-test.sh test_save_game_pause.tscn 60`
```
FIXTURE: test folder …/save-tests/game-pause-a, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: test folder …/save-tests/game-pause-b, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: save path …/save-tests/game-pause-a/progress.json; Progress.load_progress() -> MISSING
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: run A, no pause: 57 ticks; file best 0.95
FIXTURE: save path …/save-tests/game-pause-b/progress.json; Progress.load_progress() -> MISSING
INPUT: Esc after 12 counted ticks
INPUT: Esc after 120 paused frames
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: run B, with the pause: 57 ticks; file best 0.95
PASS  PA1 run B stayed paused for 120 frames, and no tick of play ran meanwhile  (120 paused frames; counted ticks 13 before, 13 after)
PASS  PA2 the same route with and without a 120-frame pause writes the same best_seconds  (A 0.95 (57 ticks), B 0.95 (57 ticks))
RESULT PASS: 2 checks, 0 failed, 239 frames
WARNING: 9 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 3 resources still in use at exit (run with --verbose for details).
```
`HOME=…scratch-home ./scripts/run-test.sh test_save_game_title.tscn 60`
```
FIXTURE: test folder …/save-tests/game-corrupt, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: …/save-tests/game-corrupt/progress.json, 25 bytes, sha256 ba5e997a82cd3921ec95159c084f94c5815d4dd1f9b80db26eb0a8e28b8eaba6: {\"version\": 1, \"format\": 
WARNING: Progress: …/save-tests/game-corrupt/progress.json could not be read (not JSON: Expected value, got 'EOF' at line 0); it will be replaced on the next save
FIXTURE: save path …/save-tests/game-corrupt/progress.json; Progress.load_progress() -> CORRUPT
PASS  TT1 a corrupt save shows S5's line on the title  (loaded CORRUPT; title lines ["Walker Rudy", "Level 1 · Harvest Fields", "Press Enter to start", "Saved progress could not be read. It will be replaced when you next finish a level."])
INPUT: Enter on the title
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
COUNTED: 26 ticks in play (0 while the title showed); file: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 0.43333333333333335\n\t\t}\n\t}\n}
PASS  TT2 after Enter, a real completion replaces the corrupt file, timed from play, not from the title  (title ticks 0; file best 0.43333333333333, ticks / 60 = 0.43333333333333)
FIXTURE: test folder …/save-tests/game-newer, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: …/save-tests/game-newer/progress.json, 125 bytes, sha256 3bd12c6b160943dee59f8dee4c1d21b66ce7d4abcea045bcf7de7af1e6eddd68: {\"version\": 2, \"format\": \"walker-rudy.progress.v2\", \"levels\": {\"level_9\": {\"best_seconds\": 3.5}}, \"settings\": {\"music\": 0.5}}
WARNING: Progress: …/save-tests/game-newer/progress.json is from a newer version (2.0); it will not be written this session
FIXTURE: save path …/save-tests/game-newer/progress.json; Progress.load_progress() -> NEWER
PASS  TT3 a newer save shows S6's line on the title  (loaded NEWER; title lines ["Walker Rudy", "Level 1 · Harvest Fields", "Press Enter to start", "Saved progress is from a newer version. This session will not be saved."])
INPUT: Enter on the title
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
PASS  TT4 F2: a real completion leaves the newer file byte for byte, and the card has no save line  (sha256 3bd12c6b160943dee59f8dee4c1d21b66ce7d4abcea045bcf7de7af1e6eddd68 -> 3bd12c6b160943dee59f8dee4c1d21b66ce7d4abcea045bcf7de7af1e6eddd68; card ["Level complete", "Press Enter to play again", "Press → to go on to the dunes"])
FIXTURE: test folder …/save-tests/game-missing, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: save path …/save-tests/game-missing/progress.json; Progress.load_progress() -> MISSING
PASS  TT5 with no save file, the title has no warning line  (title lines ["Walker Rudy", "Level 1 · Harvest Fields", "Press Enter to start"])
RESULT PASS: 5 checks, 0 failed, 216 frames
WARNING: 7 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 3 resources still in use at exit (run with --verbose for details).
```
`HOME=…scratch-home ./scripts/run-test.sh test_save_game_unwritable.tscn 60`
```
FIXTURE: test folder …/save-tests/game-unwritable, emptied (make: error 0); HOME is /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home
FIXTURE: save path …/save-tests/game-unwritable/no_such_folder/progress.json; Progress.load_progress() -> MISSING
FIXTURE: Rudy placed at (6900.0, 840.0), 300 px left of Level 1's teleport circle
WARNING: Progress: not saved, cannot open …/save-tests/game-unwritable/no_such_folder/progress.json.tmp: error 7
         [3] _on_portal_reached (res://app/main.gd:240)
PASS  GU1 when the save fails, the end card's last line is S7's, nothing is written and progress stays empty  (card ["Level complete", "Press Enter to play again", "Press → to go on to the dunes", "Progress could not be saved."]; folder made false; level_1 completed false)
INPUT: Enter on the card
PASS  GU2 S8: the game stays playable: Enter on the card plays Level 1 again, in play  (state PLAYING, Rudy PLAY, hearts 3, level res://content/level_1/level_1.tscn)
RESULT PASS: 2 checks, 0 failed, 176 frames
WARNING: 8 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 3 resources still in use at exit (run with --verbose for details).
```
(The "…" is `/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home`. Only this file shortens it; the log prints it in full.)

**What the tick counts mean.** Each run starts Level 1 in play with no title. It lets play run for a set number of counted ticks, then places Rudy 300 px left of a circle (a printed fixture) and holds D until Main is `COMPLETE`:
- run 1 waits 32 ticks first and counts 57;
- run 2 waits 92 and counts 117;
- run 3 waits none and counts 28.

These counts come from the test node's own `_physics_process`, never from Main. The written `best_seconds` equals `ticks / 60.0` exactly, compared as floats after parsing.

### F1: every existing suite under the scratch HOME, inside the real-folder pair
The F1 sweep ran twice, each time between a `test_real_folder_before` and a `test_real_folder_after` under the real HOME:
- **Sweep 1** came before the fix above, and covered every suite.
- **Sweep 2** came after the fix, and covered every suite that loads Main.

Both bracket pairs gave the same output: before, 0 files and `listing.json` SHA-256 `44136fa3…`; after, RF3 and RF4 passed. The final pair:

`./scripts/run-test.sh test_real_folder_before.tscn 60`
```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
LISTING before: /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy, 0 files (logs/ and shader_cache/ left out)
FIXTURE: /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json, 2 bytes, sha256 44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a: {}
PASS  RF1 the real folder has no progress.json or progress.json.tmp  ([])
PASS  RF2 the listing is stored  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json)
RESULT PASS: 3 checks, 0 failed
```
… sweep 2 (table below) …

`HOME=…scratch-home ./scripts/run-test.sh test_no_progress_anywhere.tscn 60` (the last scratch run)
```
FIXTURE: searched /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library (user data /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy); 6 files
  Application Support/Godot/app_userdata/Walker Rudy/home_probe.txt
  Application Support/Godot/app_userdata/Walker Rudy/logs/godot.log
  Application Support/Godot/app_userdata/Walker Rudy/logs/godot2026-12-14T22.03.22.log
  Application Support/Godot/app_userdata/Walker Rudy/logs/godot2026-12-14T22.03.23.log
  Application Support/Godot/app_userdata/Walker Rudy/logs/godot2026-12-14T22.03.24.log
  Application Support/Godot/app_userdata/Walker Rudy/logs/godot2026-12-14T22.03.30.log
PASS  NP1 the scratch HOME's user:// tree exists, under scratch-home  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy)
PASS  NP2 no progress.json or progress.json.tmp anywhere in it  (found [])
RESULT PASS: 2 checks, 0 failed
```
`./scripts/run-test.sh test_real_folder_after.tscn 60`
```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
FIXTURE: the listing from test_real_folder_before, /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json, sha256 44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
LISTING after: /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy, 0 files (logs/ and shader_cache/ left out)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (0 files; changes [])
PASS  RF4 the real folder has no progress.json or progress.json.tmp  ([])
RESULT PASS: 3 checks, 0 failed
```
**F1 holds.** Every suite that reaches a teleport circle ran under the scratch HOME, and none wrote a `progress.json`, either in the scratch `user://` (NP2) or in the real folder (RF4). The checks, level flow, R13 and R14 suites all reach a circle. This shows the in-code S9 rule at work, not only the HOME backstop.

**The suites in the sweeps**, each `HOME=…scratch-home ./scripts/run-test.sh <test> <fps> [timeout]`. The quoted text is the log's own result line.

| Test | Sweep 1 (before the fix) | Sweep 2 (after the fix) |
|---|---|---|
| `test_rudy_clips.tscn 60` | 51 PASS | `RESULT PASS: 51 checks, 0 failed` |
| `test_rudy_states.tscn 60` | 99 | `RESULT PASS: 99 checks, 0 failed, 6933 ticks` |
| `test_rudy_edges.tscn 60` / `30` | 108 / 66 | `RESULT PASS: 108 checks, 0 failed, 6517 ticks, 60 fps` / `RESULT PASS: 66 checks, 0 failed, 642 ticks, 30 fps` |
| `test_rudy_pin.tscn 60` | 20 | `RESULT PASS: 20 checks, 0 failed, 953 ticks` |
| `checks.tscn 60 300` | all checks passed | `all checks passed`; 141 `PASS` lines (Grep count on `logs/game_checks_60fps.log`) |
| `invulnerable_tint_checks.tscn` at 30, 60 and 144 | 15 each | `all checks passed`, 15 PASS each |
| `test_slash_sparks_config.gd 60` | `PASS  test_slash_sparks_config: 0 failure(s)` | not rerun: it loads no Main |
| `test_slash_sparks_state.tscn 60` | 14 | `all checks passed`, 14 PASS |
| `test_run_dust_config.gd` at 60 and realtime | `0 failure(s)` each | not rerun: it loads no Main |
| `test_run_dust_state.tscn 60` | 14 | `all checks passed`, 14 PASS |
| `test_input_map_pin.gd 60` | `RESULT PASS: 4 checks, 0 failed` | not rerun: it loads no Main |
| `test_level_flow_pin.tscn 60` | 5 | `RESULT PASS: 5 checks, 0 failed, 492 frames` |
| R1–R15, each `test_scorpion_rNN_<name>.tscn 60` | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 = 57 | the same, 57. R12's trace SHA-1 is `a0d5c72c…` both times |
| `audit_scorpion_after_hit.tscn 60 300` | digest `3793a39b…` | `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, 6804 frames |
| `cost_scorpions.gd 60 300` | `PASS  budget: 0.0043 ms per scorpion per frame (at most 0.0046) <= 0.05 ms` | not rerun |
| `cost_effects.gd 60 300` | effect_a − game_off +0.0055 ms; effect_b − game_off_running +0.0002 ms; both ranges overlap | not rerun |
| 2a's save tests: levels 5, read 20, newer 3, write 6, unwritable 3, round-trip write 1 then read 2 | as counted | not rerun: they make no Main |
| `test_save_guard.tscn 60` | 4 | `RESULT PASS: 4 checks, 0 failed`, `files ["home_probe.txt"]` |
| the four 2b tests | as above | as pasted above |

The cost scripts each ran alone, once.

### Every log, searched
A Grep of `logs/` for `SCRIPT ERROR|SHADER ERROR|Failed loading resource|couldn't resolve track|run-test.sh: FAILED` found **no match**.

## `ERROR:` lines, and what they mean
- **`ERROR: N resources still in use at exit`** (N from 2 to 8), beside `WARNING: N ObjectDB instances were leaked at exit`. Godot prints these at shutdown when a scene test quits with nodes still referenced. They appear in the same suites as at the baseline. They are not failures.
- **`ERROR: Progress.record: level_9 is not in the level list`** (`test_save_write`, WR6). The module's own `push_error`, which WR6 triggers on purpose.

The `WARNING:` lines are the module's `push_warning`s, which S5–S7 require, plus RD2.17's `Exponent too high` from Godot's JSON parser.

**Clean by `CLAUDE.md`'s rule:** every run exited 0, and no log has a forbidden line.

## What Run 3 may rely on
- **Main's level flow goes through `Levels`.** `level_path` holds a level's scene path, or `""` for Level 1. `Levels.next_path(level_path)` gives the next level, and `""` after the last one. For D4, Enter on a card can call `Levels.next_path(level_path)` and return to the title when it gives `""`.
- **The save is wired.** Main calls `Progress.record(Levels.id_of_path(level_path), _play_ticks)` once per circle, before the celebration. The card's last line is `Progress.save_warning`. The title's warning is set by `_show_load_warning()`, deferred, only while Main is in `TITLE`.
- **The HUD's API:** `show_title()`, `set_title_warning(text)` and `show_end_card(duration, offer_go_on, save_warning)`. M6 will change the card's lines, and the time and best can come from `Progress.best_seconds(id)` plus the run's ticks. Note that `_play_ticks` is private, and the author's change 2 keeps it out of tests.
- **Continue (M3)** can use `Progress.is_completed(id)` over `Levels.ids()`. At a real launch, the save is loaded before Main's deferred calls run.
- **Test helpers:** `save_game_test.gd` (scratch save folders, the test's own tick count, `to_circle`, `wait_for_card`, `title_lines`). The scratch-HOME form and the real-folder pair work as a bracket.
- **Tests to rerun at the start of Run 3:**
  - the four 2b tests and `test_no_progress_anywhere`, under the scratch HOME;
  - 2a's save tests, the guard and the probe, as 2a listed;
  - `test_input_map_pin`, `test_level_flow_pin`, R1–R15, `checks.tscn 60 300` and the audit (digest `3793a39b…`);
  - the real-folder pair around them.

## What is unverified
- **A real launch.** Saving at the game's own launch can't be reached through the wrapper, because a test scene is never the main scene. That covers `_decide_launch()` → `load_progress()`, the deferred title warning, and a real `user://progress.json` being written. It needs the author's human check, which also avoids the real folder:
  1. `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --path game`.
  2. Finish Level 1, quit, and look for `progress.json` under `scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy/`.
  3. Write a broken file there, relaunch, and look for S5's line on the title.

  The first step opens a Godot window, which this run is not allowed to do.
- **The order of deferred calls.** The fix relies on Godot running deferred calls in the order they were queued, so that Progress's (queued from an autoload's `_ready()`) runs before Main's. This is Godot's documented message-queue behaviour as I understand it, but no test here observes the order at a real launch.
- **No mutation runs of the 2b tests.** Mutations would show that each test can fail: for example, counting `TITLE` ticks (TT2 should fail), not stopping on pause (PA1/PA2), or dropping `_save_line` (GU1). None were run.
- **A death during a timed run.** S10 says deaths count, and the timer counts `DYING`, but no 2b test times a run with a death in it.
- **The cost scripts ran once each,** not in three fresh processes, and only before the fix. The fix adds one deferred call on the title.
- **The teaching projects** (`teach/solution`, `teach/starter`) were not run. Nothing in `teach/` changed.
- **Saving on the Web** and **a Windows `APPDATA` override** are not tested (D2, F10, S9).
