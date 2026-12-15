# HANDOFF — Run 2a: the level list and the save module

Written by Claude Code (Claude Opus 5.5) at the end of Run 2a, 2026-12-14. The task is `CHANGE-BRIEF.md` section 9, Run 2, split by the author into 2a (the module) and 2b (the game). This file covers **2a only**. Run 2b has not started. Nothing was committed. Run 1's handoff is in git (`git show 19eab4c1:fall-2026/shuai-z/assignment-10/HANDOFF.md`).

The author approved the plan with three changes ("批准并按三处改", "approve, and make the three changes"):
1. **Level 1's id.** The level list maps `""`, which is how Main runs Level 1 (`main.gd:57`, `:79`), to `level_1`: `id_of_path("")` is `"level_1"`, and `next_path("")` is the dunes. `test_levels_list` checks both (LV3, LV4).
2. **`play_ticks` is not in the test contract.** No test will read it. In 2b, a test's expected time comes only from ticks the test counts itself. (2a adds no counter to Main.)
3. **Top-level keys.** The module drops unknown top-level keys and keeps unknown level ids. This is a decision S3 does not make; it is recorded under "Decisions" below.

## The start of the run
Every test the Run 1 handoff listed was rerun once at 60 fps before any edit:
- `test_input_map_pin.gd`: 4 PASS;
- `test_level_flow_pin.tscn`: 5 PASS;
- R1–R15: 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6 and 3 PASS (57 in all), 0 FAIL;
- `audit_scorpion_after_hit.tscn 60 300`: exit 0, 6,804 frames, `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, the same digest as Run 1.

No log had a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line.

## Files changed

**One existing file changed.** `git diff` shows only this:
```
--- a/fall-2026/shuai-z/assignment-10/game/project.godot
+++ b/fall-2026/shuai-z/assignment-10/game/project.godot
@@ -19,6 +19,7 @@
 Sfx="*res://systems/audio/sfx.gd"
 Music="*res://systems/audio/music.gd"
+Progress="*res://systems/save/progress.gd"
```

**New files:**

| File | What |
|---|---|
| `game/app/levels.gd` | `class_name Levels`. `LIST` holds `level_1` (`res://content/level_1/level_1.tscn`), then `dunes` (`res://content/dunes/dunes.tscn`). Static functions: `ids()`, `path_of(id)`, `id_of_path(path)` (`""` → `level_1`), `next_path(path)` (`""` → the dunes; after the last level, `""`). Nothing reads it yet |
| `game/systems/save/progress.gd` | The save module, the autoload `Progress` (S1–S10). Public API below |
| `game/tests/save_test.gd` | The save tests' shared base: the scratch folder, fixtures with bytes and SHA-256, and PASS/FAIL/RESULT. It holds the brief's texts and format, copied from the brief |
| `game/tests/real_folder_test.gd` | The shared base of the two real-folder tests |
| `game/tests/test_user_dir_probe.gd` | The HOME probe (`--script`) |
| `game/tests/test_levels_list.{gd,tscn}` | LV1–LV5 |
| `game/tests/test_save_read.{gd,tscn}` | RD1, RD2.1–RD2.17, RD3 (F3), RD4 (S4) |
| `game/tests/test_save_newer.{gd,tscn}` | NW1–NW3 (S6, F2) |
| `game/tests/test_save_write.{gd,tscn}` | WR1–WR6 (unknown id kept; S7; S5 replacement) |
| `game/tests/test_save_unwritable.{gd,tscn}` | UW1–UW3 (S7, S8) |
| `game/tests/test_save_round_trip_write.{gd,tscn}`, `test_save_round_trip_read.{gd,tscn}` | RT1, then RT2–RT3 in a second process |
| `game/tests/test_save_guard.{gd,tscn}` | GD0–GD4: S9 in code, scratch HOME only |
| `game/tests/test_real_folder_before.{gd,tscn}`, `test_real_folder_after.{gd,tscn}` | RF0–RF4: S9, the real folder |
| one `.uid` beside every new `.gd` (16) | **Created by the import.** They should be committed |

`godot --headless --path game --import` ran once, after the files were written. Afterwards `git status --short` showed `M game/project.godot` plus the new files above as `??`. The import changed no tracked file. One more import was not needed: the later fix to `test_levels_list.gd` (below) changed only its contents.

**Outside this folder:** the tests created `../scratch-home/`, with these inside it:
- `save-tests/<test>/`, the save tests' folders;
- `real-folder/listing.json`, the real-folder listing;
- `Library/Application Support/Godot/app_userdata/Walker Rudy/`, Godot's own user folder under the scratch HOME (its `logs/` and the probe's `home_probe.txt`).

**`git status` lists `../scratch-home/` as untracked**, because it sits inside the repository (`fall-2026/shuai-z/scratch-home`). It must not be committed. No `.gitignore` was edited, because that was not in the plan: the author decides how to keep it out.

`HANDOFF.md` is this file.

## The module's public API (what tests may call or read)

| Kind | Name | Notes |
|---|---|---|
| Call | `use_path(path)` | Sets the path and turns saving on ("a test has set a path", S9). Memory is empty again, with `last_load` `NOT_LOADED` |
| Call | `load_progress() -> Load` | Returns `DISABLED`, `MISSING`, `LOADED`, `CORRUPT` or `NEWER` |
| Call | `record(level_id, ticks) -> Save` | Returns `WRITTEN`, `NOT_BETTER`, `BLOCKED`, `FAILED`, `DISABLED`, `NOT_LOADED`, `UNKNOWN_LEVEL` or `BAD_TIME`. A save needs a load first (`NOT_LOADED`), so an unread file is never overwritten |
| Read | `saving_enabled()`, `is_completed(id)`, `best_seconds(id)` | `best_seconds` is −1 when the level is not completed |
| Read only | `last_load`, `load_warning`, `save_warning`, `save_path` | Each setter pushes an error |

**S9 in code.** The module decides once, by a call deferred from its `_ready()`. Saving is on only if the scene Godot launched (`current_scene.scene_file_path`) is `application/run/main_scene`. In that case the path is `user://progress.json`. The decision is made once because the rule tests later make a Main from `main.tscn` the current scene (`scorpion_rule_test.gd:62`). **In 2a the module does not load at launch;** that is 2b's job.

## Decisions (not made by the brief)
- **Top-level keys (the author's change 3).** Unknown top-level keys in a version-1 file are **dropped** on the next write: only `version`, `format` and `levels` are written. Unknown **level ids** with valid entries are **kept**, and so are extra keys inside a level entry. S3 does not say which to do with unknown top-level keys. WR1 prints the written top-level keys `["version", "format", "levels"]`.
- **Numbers are rewritten, not copied.** A number written back is the same value but may not be the same text: the fixture's `"beetles": 4` comes back as `"beetles": 4.0` (WR1). Godot's JSON parser reads every number as a float. "Unchanged" in WR1 means equal after parsing.
- **A failed load leaves memory as it was (S4 taken literally).** RD4 checks this: after a good load, a bad file leaves `level_1` at 12.65. At launch memory is empty, so this matches S5's "play goes on with empty progress".
- **A path that is a folder is corrupt (UW3 hits this).** Reading a folder could print `Cannot open file`, which the wrapper fails on, so the module checks for a folder first.
- **The module never creates a folder.** This is what makes UW1's failure (S8) real.
- **The temporary file is removed only if it is a regular file.** UW2's folder named `progress.json.tmp` is left alone.
- **Two `JSON.stringify` settings.** `full_precision` is `true` (the 4th parameter exists on 4.7.2: no error, and WR2/WR4/RT2 compare `ticks / 60.0` exactly). `sort_keys` is `false`, so keys keep their order.
- **The time is `float(ticks) / 60.0`, with 60 written in the module.** It does not read `Engine.physics_ticks_per_second`.

## How "unwritable" is made (no chmod, no process)
- **UW1 (S8):** the save path's folder does not exist. `FileAccess.open(...tmp, WRITE)` returns null (error 7, `ERR_FILE_NOT_FOUND`).
- **UW2:** a non-empty folder takes the temporary file's name, `progress.json.tmp/keep.txt`. Opening it for writing fails (error 12, `ERR_FILE_CANT_OPEN`). The old `progress.json` is checked byte for byte.
- **UW3:** `progress.json` is itself a non-empty folder. The temporary file is written and closed, then `DirAccess.rename_absolute` fails (error 1, `FAILED`), because a file cannot replace a folder. The module then removes the temporary file, and UW3 checks that it is gone.

## Why the real-folder test is safe
- **Its only writes are under scratch-home.** `test_real_folder_before` and `_after` only list `~/Library/Application Support/Godot/app_userdata/Walker Rudy/`: they open files for reading, `FileAccess.get_length` and `FileAccess.get_sha256`. They never call `Progress`. The listing is stored at `../scratch-home/real-folder/listing.json`.
- **What the listing leaves out.** It is recursive and includes hidden files, but leaves out top-level `logs/` and `shader_cache/`, which Godot writes itself (P2).
- **It refuses a scratch HOME (RF0).**
- **Only one test saves without a path: `test_save_guard`.** It refuses to touch `Progress` unless HOME is scratch-home (GD0). Every other save test writes only to absolute paths under `../scratch-home/save-tests/`, worked out from `res://`, never from HOME.

## Test commands and their real results

Every command was run from this folder. Exit status is shown as "0" where the tool reported no non-zero exit, as in Run 1. One run (`checks`) did exit 1, and that is shown below.

### The HOME probe (S9), both forms: user:// follows HOME on this Mac

`./scripts/run-test.sh test_user_dir_probe.gd 60`
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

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
`HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh test_user_dir_probe.gd 60`
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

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
**Result:** on this Mac, with Godot 4.7.2, `HOME` moves `user://`, and a real write follows it. This settles the "HOME override" item that `CLAUDE.md` lists as unconfirmed.

### Round B: the save tests with the real HOME, bracketed by the real-folder listings
The order: `before`, then the six tests, then `round_trip_read`, then `after`.

`./scripts/run-test.sh test_real_folder_before.tscn 60`
```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
LISTING before: /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy, 0 files (logs/ and shader_cache/ left out)
FIXTURE: /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json, 2 bytes, sha256 44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a: {}
PASS  RF1 the real folder has no progress.json or progress.json.tmp  ([])
PASS  RF2 the listing is stored  (/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json)
RESULT PASS: 3 checks, 0 failed
```
`./scripts/run-test.sh test_levels_list.tscn 60`, first version: 5 PASS, with LV3 using a made-up path. That version was then fixed; see "One fix during the run". The output of the fixed version:
```
PASS  LV1 the list is level_1, then dunes  (["level_1", "dunes"])
PASS  LV2 each id has its scene path  (level_1 res://content/level_1/level_1.tscn, dunes res://content/dunes/dunes.tscn, level_9 "")
PASS  LV3 "" and Level 1's path are level_1; the dunes' path is dunes; main.tscn, a scene that is no level, is no level  ("" -> level_1, level_1.tscn -> level_1, dunes.tscn -> dunes, main.tscn -> "")
PASS  LV4 after "" and after Level 1 comes the dunes; after the dunes, nothing  ("" -> res://content/dunes/dunes.tscn, level_1.tscn -> res://content/dunes/dunes.tscn, dunes.tscn -> "")
PASS  LV5 every level's scene loads and has the nodes Main reads  (missing [])
RESULT PASS: 5 checks, 0 failed
```
`./scripts/run-test.sh test_save_read.tscn 60`. The result lines are below. Every `FIXTURE:` line printed the file's bytes and SHA-256, and every corrupt case printed one `WARNING: Progress: … could not be read (<reason>)` from `push_warning`.
```
PASS  RD1 a missing file is empty progress: no warning, nothing written  (loaded MISSING, warning "", files in folder [])
PASS  RD2.1 not JSON is corrupt: S5's line, empty progress, the file untouched  (loaded CORRUPT, warning "Saved progress could not be read. It will be replaced when you next finish a level.", level_1 completed false, sha256 same true, tmp false)
PASS  RD2.2 not an object is corrupt: … (same measured values)
PASS  RD2.3 version missing is corrupt: …
PASS  RD2.4 version 1.5 is corrupt: …
PASS  RD2.5 version "1" is corrupt: …
PASS  RD2.6 version 0 is corrupt: …
PASS  RD2.7 version true is corrupt: …
PASS  RD2.8 wrong format is corrupt: …
PASS  RD2.9 format missing is corrupt: …
PASS  RD2.10 levels missing is corrupt: …
PASS  RD2.11 levels not an object is corrupt: …
PASS  RD2.12 entry not an object is corrupt: …
PASS  RD2.13 best_seconds missing is corrupt: …
PASS  RD2.14 best_seconds 0 is corrupt: …
PASS  RD2.15 best_seconds -3 is corrupt: …
PASS  RD2.16 best_seconds "12.65" is corrupt: …
PASS  RD2.17 best_seconds 1e999 is corrupt: …
PASS  RD3 F3: valid but for its last level entry, the file leaves progress empty; level_1 is not applied  (loaded CORRUPT, level_1 completed false, best -1.0)
PASS  RD4 S4: after a good load (level_1 12.65), loading a bad file changes nothing in memory  (first LOADED best 12.65; then CORRUPT, best 12.65, dunes completed false)
RESULT PASS: 20 checks, 0 failed
```
(The "…" lines above are shortened here. In the log, each RD2 line has the same measured part as RD2.1.)

`./scripts/run-test.sh test_save_newer.tscn 60`
```
FIXTURE: …/save-tests/newer/progress.json, 131 bytes, sha256 95d542cce642e3bceecb3cef03b7b3b970e91ed99d3b633dff68bcace7e0b0dd: {\"version\": 2, \"format\": \"walker-rudy.progress.v2\", \"levels\": [{\"id\": \"level_9\", \"best_seconds\": 3.5}], \"settings\": {\"music\": 0.5}}
WARNING: Progress: …/save-tests/newer/progress.json is from a newer version (2.0); it will not be written this session
PASS  NW1 version 2, whatever its other fields, is newer: S6's line, empty progress  (loaded NEWER, warning "Saved progress is from a newer version. This session will not be saved.")
PASS  NW2 F2: two completions write nothing; the file is byte for byte the same, with no .tmp  (record BLOCKED, BLOCKED; sha256 95d542cce642e3bceecb3cef03b7b3b970e91ed99d3b633dff68bcace7e0b0dd -> 95d542cce642e3bceecb3cef03b7b3b970e91ed99d3b633dff68bcace7e0b0dd; tmp false)
FIXTURE: …/save-tests/newer/progress.json, 97 bytes, sha256 46f462399a6cdd722477a0503b7a22075ba39464932b6f8441dddc1b8266a152: {\"version\": 2.0, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 99.0}}}
PASS  NW3 a version-2 file in version 1's shape is newer too, and a faster level_1 (10 s < 99 s) is not written  (loaded NEWER, record BLOCKED, sha256 same true, tmp false)
RESULT PASS: 3 checks, 0 failed
```
`./scripts/run-test.sh test_save_write.tscn 60`
```
FIXTURE: …/save-tests/write/progress.json, 145 bytes, sha256 66c3a844a982a692cc1305a09de14c6bb17b9568ca4dee8a5313329ddedb41b7: {\"version\": 1, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}, \"level_2\": {\"best_seconds\": 30.5, \"beetles\": 4}}}
WRITTEN: top-level keys ["version", "format", "levels"]; {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 12.65\n\t\t},\n\t\t\"level_2\": {\n\t\t\t\"best_seconds\": 30.5,\n\t\t\t\"beetles\": 4.0\n\t\t},\n\t\t\"dunes\": {\n\t\t\t\"best_seconds\": 20.0\n\t\t}\n\t}\n}
PASS  WR1 level_2, not in the list, is kept and written back unchanged beside level_1 and the new dunes  (loaded LOADED, record WRITTEN, levels { "level_1": { "best_seconds": 12.65 }, "level_2": { "best_seconds": 30.5, "beetles": 4.0 }, "dunes": { "best_seconds": 20.0 } }, tmp false)
WRITTEN: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 12.65\n\t\t}\n\t}\n}
PASS  WR2 a first completion in 759 ticks writes S2's object, level_1 best exactly 759 / 60, and leaves no .tmp  (record WRITTEN, file best 12.65, memory best 12.65, files ["progress.json"])
PASS  WR3 a slower (800) or equal (759) time writes nothing  (record NOT_BETTER, NOT_BETTER; sha256 same true)
PASS  WR4 a faster time (700 ticks) replaces the best with exactly 700 / 60  (record WRITTEN, file best 11.6666666666667, memory best 11.6666666666667)
FIXTURE: …/save-tests/write-corrupt/progress.json, 15 bytes, sha256 92628a747890d02d1459c6eb45fd13cfa63bbb6d346412cff190297cf9c33d39: not json at all
PASS  WR5 S5: a corrupt file is replaced by the next save, with a valid file  (loaded CORRUPT, record WRITTEN, now {…level_1 best_seconds 12.65…})
ERROR: Progress.record: level_9 is not in the level list
PASS  WR6 an id not in the level list is not recorded  (record UNKNOWN_LEVEL)
RESULT PASS: 6 checks, 0 failed
```
(WR4's "11.6666666666667" is how `%s` prints the float. The check compares the parsed file value with `700 / 60.0` exactly, and it passed.)

`./scripts/run-test.sh test_save_unwritable.tscn 60`
```
FIXTURE: save path …/save-tests/unwritable/no_such_folder/progress.json, whose folder does not exist
WARNING: Progress: not saved, cannot open …/no_such_folder/progress.json.tmp: error 7
PASS  UW1 S8: into a folder that does not exist, the save fails with S7's line, writes nothing and keeps memory  (loaded MISSING, record FAILED, warning "Progress could not be saved.", folder made false)
FIXTURE: …/unwritable/u2/progress.json, 96 bytes, sha256 1e4f4bdedeea9f3912b3b804dcea2385dc1d02e8a22851904957f7ad58886684: {\"version\": 1, \"format\": \"walker-rudy.progress\", \"levels\": {\"level_1\": {\"best_seconds\": 12.65}}}
FIXTURE: folder …/unwritable/u2/progress.json.tmp made (error 0)
FIXTURE: …/unwritable/u2/progress.json.tmp/keep.txt, 4 bytes, sha256 6ca7ea2feefc88ecb5ed6356ed963f47dc9137f82526fdd25d618ea626d0803f: keep
WARNING: Progress: not saved, cannot open …/u2/progress.json.tmp: error 12
PASS  UW2 with .tmp taken by a folder, a faster save fails: S7's line, progress.json byte for byte, memory still 12.65  (loaded LOADED, record FAILED, warning "Progress could not be saved.", sha256 same true, best 12.65, keep.txt intact true)
FIXTURE: folder …/unwritable/u3/progress.json made (error 0)
FIXTURE: …/unwritable/u3/progress.json/keep.txt, 4 bytes, sha256 6ca7ea2feefc88ecb5ed6356ed963f47dc9137f82526fdd25d618ea626d0803f: keep
WARNING: Progress: …/u3/progress.json could not be read (the path is a folder); it will be replaced on the next save
WARNING: Progress: not saved, cannot rename …/u3/progress.json.tmp over …/u3/progress.json: error 1
PASS  UW3 when the rename fails, the written .tmp is removed: S7's line, no .tmp, memory unchanged  (loaded CORRUPT, record FAILED, warning "Progress could not be saved.", tmp false, files in u3 [])
RESULT PASS: 3 checks, 0 failed
```
`./scripts/run-test.sh test_save_round_trip_write.tscn 60`, then `./scripts/run-test.sh test_save_round_trip_read.tscn 60`:
```
ROUND TRIP: wrote /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/save-tests/round-trip/progress.json, sha256 f9c0b5e4692b5d2824715fdecb5f8c06484d125cc68e3d26e5c723dc244ec769: {\n\t\"version\": 1,\n\t\"format\": \"walker-rudy.progress\",\n\t\"levels\": {\n\t\t\"level_1\": {\n\t\t\t\"best_seconds\": 12.65\n\t\t}\n\t}\n}
PASS  RT1 from no file, level_1 in 759 ticks is written as exactly 759 / 60  (loaded MISSING, record WRITTEN)
RESULT PASS: 1 checks, 0 failed
---
FIXTURE: …/save-tests/round-trip/progress.json, left by test_save_round_trip_write, sha256 f9c0b5e4692b5d2824715fdecb5f8c06484d125cc68e3d26e5c723dc244ec769: {…}
PASS  RT2 a new process loads level_1's best as exactly 759 / 60, and nothing else  (loaded LOADED, best 12.65)
PASS  RT3 loading changed nothing on disk  (sha256 f9c0b5e4692b5d2824715fdecb5f8c06484d125cc68e3d26e5c723dc244ec769)
RESULT PASS: 2 checks, 0 failed
```
The SHA-256 the writer printed equals the one the reader printed: `f9c0b5e4…c769`.

`./scripts/run-test.sh test_real_folder_after.tscn 60`
```
PASS  RF0 this run sees the real user:// folder  (HOME /Users/eric, user data /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy)
FIXTURE: the listing from test_real_folder_before, /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/real-folder/listing.json, sha256 44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a
LISTING after: /Users/eric/Library/Application Support/Godot/app_userdata/Walker Rudy, 0 files (logs/ and shader_cache/ left out)
PASS  RF3 every file in the real folder is the same, by size and SHA-256, and none is new  (0 files; changes [])
PASS  RF4 the real folder has no progress.json or progress.json.tmp  ([])
RESULT PASS: 3 checks, 0 failed
```
Apart from `logs/`, the real folder held no files before or after; there is no `shader_cache/` in it. So in 2a, RF3 can only show that **no file appeared**. It will mean more once the real folder has a save of the author's.

### Round A: the same tests under the scratch HOME, plus the guard
Each command was `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home ./scripts/run-test.sh <test> 60`.

| Test | Result | Notes |
|---|---|---|
| `test_save_guard.tscn` | 4 PASS, 0 FAIL | output below |
| `test_levels_list.tscn` | 5 PASS (the fixed version) | |
| `test_save_read.tscn` | 20 PASS | **See note** |
| `test_save_newer.tscn` | 3 PASS | the same SHA-256 values as round B |
| `test_save_write.tscn` | 6 PASS | |
| `test_save_unwritable.tscn` | 3 PASS | the same errors 7, 12 and 1 |
| `test_save_round_trip_write.tscn`, then `_read.tscn` | 1 + 2 PASS | SHA-256 `f9c0b5e4…c769` both times |

**Note on `test_save_read`.** This one call was piped: `HOME=… ./scripts/run-test.sh test_save_read.tscn 60 | grep -E "^(PASS|FAIL|RESULT|ERROR|SCRIPT|run-test)"`. That is not the exact form the author allowed, so its exit status is grep's, not the wrapper's. The output had 20 PASS lines, `RESULT PASS: 20 checks, 0 failed`, and no `SCRIPT`, `ERROR` or `run-test.sh: FAILED` line. The unpiped real-HOME run of the same test is pasted above.

The guard's output:
```
FIXTURE: HOME /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home, user data /Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home/Library/Application Support/Godot/app_userdata/Walker Rudy; no path set
PASS  GD1 launched from a test scene, saving is off  (enabled false)
PASS  GD2 load_progress() loads nothing  (DISABLED)
PASS  GD3 record() saves nothing  (DISABLED)
PASS  GD4 no progress.json or .tmp in the scratch user:// folder  (files ["home_probe.txt"])
RESULT PASS: 4 checks, 0 failed
```

### Regression with the autoload in place (real HOME, 60 fps)

| Command | Result |
|---|---|
| `./scripts/run-test.sh test_input_map_pin.gd 60` | 4 PASS, `RESULT PASS: 4 checks, 0 failed`. The input map is unchanged |
| `./scripts/run-test.sh test_level_flow_pin.tscn 60` | 5 PASS (L1–L5, the same lines as before), 492 frames |
| R1–R15, each `./scripts/run-test.sh test_scorpion_rNN_<name>.tscn 60`, once | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 PASS = 57, 0 FAIL. R12's trace SHA-1 is `a0d5c72c…`, as before |
| `./scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300` | exit 0, 6,804 frames, `AUDIT DIGEST sha1 3793a39b6d0533e388e9a8d72abb973856f16193`, unchanged |
| `./scripts/run-test.sh checks.tscn 60 300` | **First run: exit 1**, with 1 FAIL (see "One fix during the run"). **After the fix:** 141 PASS and `all checks passed`, counted with `grep -c "^PASS" logs/game_checks_60fps.log`. That second call was piped through grep too, so its exit status is grep's; the output had no `FAIL` line and no `run-test.sh: FAILED` line |
| `./scripts/run-test.sh cost_scorpions.gd 60 300` | `PASS  budget: 0.0044 ms per scorpion per frame (at most 0.0047) <= 0.05 ms` (baseline 0.0043, at most 0.0047). One process only, not the three that `CLAUDE.md` asks for |
| `./scripts/run-test.sh cost_effects.gd 60 300` | effect_a − game_off +0.0067 ms (baseline +0.0058); effect_b − game_off_running +0.0006 ms, with the ranges overlapping (baseline +0.0015). One process. These are noise-level differences, and the script has no pass line. Whether they count as "the same" is for the author to judge |

## One fix during the run
The first `checks.tscn` run failed one check:
```
FAIL  every file the scenes, resources and scripts name by a res:// path is in the project  (139 paths; missing: res://nope.tscn (named in res://tests/test_levels_list.gd))
```
- **The cause** was my new test, not the game. LV3 used a made-up path, `"res://nope.tscn"`, for "a path that is no level", and `checks.gd` fails on any `res://` path a script names that does not exist.
- **The fix:** LV3 now uses a real scene that is not a level, `res://app/main.tscn` (the constant `NOT_A_LEVEL`).
- **No earlier assertion or test changed.** After the fix, `checks` gives 141 PASS, and `test_levels_list` gives 5 PASS in both forms.

## `ERROR:` lines, and what they mean
- **`ERROR: N resources still in use at exit`**, beside `WARNING: N ObjectDB instances were leaked at exit`. Godot prints these at shutdown when a test quits with nodes still referenced. They appear as before in the game suites, with counts that vary from run to run (checks printed 7, then 8). They are not failures.
- **`ERROR: Progress.record: level_9 is not in the level list`** (`test_save_write`, WR6). The module's own `push_error`, which WR6 provokes on purpose. It is expected.

`WARNING:` lines, none of which the wrapper matches:
- `WARNING: Progress: …` from the module's `push_warning`, as S5–S7 require;
- `WARNING: Exponent too high` (`core/string/ustring.cpp`), printed by Godot's JSON parser on RD2.17's `1e999`.

**Clean by `CLAUDE.md`'s rule:** every unpiped run exited 0, except the first `checks` run, which was fixed. No log had a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line, and the wrapper never printed `run-test.sh: FAILED on an error line`.

## What Run 2b may rely on
- **`Levels`:** `ids()`, `path_of()`, `id_of_path("")` → `level_1`, and `next_path("")` / `next_path(level_1)` → the dunes, then `""`.
- **`Progress`'s API, as above.** To finish a level in 2b, Main calls `Progress.record(Levels.id_of_path(Main.level_path), ticks)`. The title shows `Progress.load_warning`, and the end card shows `Progress.save_warning`.
- **What 2b must add to the module.** It must call `load_progress()` at a main-scene launch, after the S9 decision; 2a deliberately does not.
- **In every test-launched run, saving is off.** Every existing suite that reaches a teleport circle will get `DISABLED` and write nothing, unless a test calls `use_path()`.
- **The scratch HOME form works** and moves `user://`.
- **The real-folder pair can bracket 2b's F1 run.** Run `before` first, then every suite under the scratch HOME, then `after`.
- **Tests to rerun at the start of 2b:**
  - this run's save tests, in round B's order with the real HOME (`before`, the six tests, `round_trip_read`, `after`);
  - the guard and the probe under the scratch HOME, and the probe with the real HOME too;
  - `test_input_map_pin.gd`, `test_level_flow_pin.tscn`, R1–R15, `checks.tscn 60 300`;
  - `audit_scorpion_after_hit.tscn 60 300` (digest `3793a39b…`).

## What is unverified
- **That saving is on in real play.** The launch decision with saving on can't be reached through the wrapper: a test scene is never the main scene. It needs the author's human check in 2b: play, finish a level, and look for the file.
- **The S9 decision's timing.** Its deferred call relies on running before a test's own deferred calls. The guard passing shows that saving stayed off in a test-launched run, but not the order itself.
- **The rest of the baseline was not rerun in 2a:** clips, states, edges, pin, invulnerable tint, slash sparks, run dust and the teaching projects. They name no new class, but the new autoload is in every scene run.
- **The cost scripts ran once each, not in three fresh processes.**
- **Two runs were piped through `grep`:** `test_save_read` under the scratch HOME, and the second `checks` run. Their exit statuses were not seen directly.
- **Exit statuses** are reported as in Run 1: no non-zero exit was reported, except the first `checks` run.
- **Saving on the Web** (browser storage) is not tested (D2, F10).
- **A Windows `APPDATA` override** is not tested (S9).
