## Every test HANDOFF.md lists passes, so the run can start

I ran each one once at 60 fps through `./scripts/run-test.sh`. Every count matches, and no log has a `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. The only `ERROR:` line anywhere is `N resources still in use at exit`, next to an ObjectDB leak warning. Godot prints that at shutdown when a test quits with nodes still referenced; it isn't a failure.

| Test | PASS / FAIL |
|---|---|
| `test_input_map_pin.gd` | 4 / 0 |
| `test_level_flow_pin.tscn` | 5 / 0 |
| R1–R15 | 3, 3, 4, 7, 2, 2, 3, 4, 3, 2, 3, 3, 9, 6, 3 = 57 / 0 |
| `audit_scorpion_after_hit.tscn` (300 s) | exit 0, 6,804 frames, digest `3793a39b6d0533e388e9a8d72abb973856f16193`, the same as Run 1 |

---

# Plan for Run 2 (nothing edited yet)

## One fact from the code that shapes S9
The scorpion tests and the level-flow pin set `get_tree().current_scene = main`, a Main loaded from `res://app/main.tscn` (`scorpion_rule_test.gd:62`, `test_level_flow_pin.gd:51`). So "is the current scene the main scene?" can't tell a test from the game. The module therefore decides **once, at launch**, from the scene Godot started with:
- **The check:** a deferred call queued in the autoload's `_ready()`. It runs before any test's own deferred `add_child`.
- **The rule:** saving is on only if that first `current_scene.scene_file_path` equals `ProjectSettings.get_setting("application/run/main_scene")`.
- **Other cases:** a `--script` run, where `current_scene` is null, has saving off. Only an explicit `use_path()` turns saving on later.

---

## Run 2a: the module

### What changes
| File | Change |
|---|---|
| `game/project.godot` | **One line only**, under `[autoload]` after `Music`: `Progress="*res://systems/save/progress.gd"` |
| `game/app/levels.gd` (new) | `class_name Levels`, a `RefCounted` holding only data and static functions. `LIST` holds `{id: "level_1", path: "res://content/level_1/level_1.tscn"}` and `{id: "dunes", path: "res://content/dunes/dunes.tscn"}`, in that order. Static functions: `ids()`, `path_of(id)`, `id_of_path(path)`, `next_path(path)` (returns `""` after the last level). Nothing reads it yet; Main is untouched in 2a |
| `game/systems/save/progress.gd` (new) | The save module, the only writer of progress (S1–S10). No `_process` or `_physics_process` |
| `game/tests/save_test.gd` (new) | Shared base for the save tests:<ul><li>works out the scratch folder from `res://` as `<assignment-10>/../scratch-home/save-tests/<test>/`</li><li>writes fixtures and prints `FIXTURE:` with each file's bytes and SHA-256</li><li>handles PASS/FAIL/RESULT and exit 1</li></ul> |
| Test files (`.gd` + `.tscn`, new) | Listed under "The 2a tests" |
| `.uid` files | Created by `godot --headless --path game --import`, run once after writing; then `git status --short` |

### The module's public API (what tests may call or read)
- **`use_path(path)`** sets the save path, turns saving on, and resets memory to empty with status `NOT_LOADED`. This is "a test has set a path" (S9).
- **`load_progress()`** returns a `Load` value: `DISABLED`, `MISSING`, `LOADED`, `CORRUPT` or `NEWER`.
  - It reads in S3's order: JSON, then object, then `version` before anything else, then `format`, then `levels` and each entry.
  - It builds a whole new dictionary and swaps it in only after every check passes (S4).
  - A corrupt file gets `push_warning` and S5's warning; the file is left as it is.
  - A newer file gets `push_warning` and S6's warning, and blocks all writes to that path for the session.
- **`record(level_id, ticks)`** returns a `Save` value: `WRITTEN`, `NOT_BETTER`, `BLOCKED`, `FAILED`, `DISABLED`, `NOT_LOADED` or `UNKNOWN_LEVEL`.
  - It writes only when the level is completed for the first time, or when `ticks / 60.0` is less than the best.
  - It writes the whole object to `<path>.tmp`, closes it, then calls `DirAccess.rename_absolute(tmp, path)`.
  - If open, write or rename fails: `push_warning`, S7's warning, the temporary file is removed only if it is a regular file, and memory is unchanged.
- **Read-only state:** `last_load`, `load_warning` (the title line), `save_warning` (the end card line), `is_completed(id)`, `best_seconds(id)` (−1 if none), `saving_enabled()`.
- **Kept fields:** unknown level ids with valid entries, and any extra keys inside an entry, are kept and written back.
- **Not kept:** unknown top-level keys are not.

### Two API points to check before relying on them (I'm not sure they exist on 4.7.2)
- **`JSON.stringify`'s 4th parameter, `full_precision`.** I need it so `ticks / 60` survives the round trip exactly. I'll check it with `ClassDB` or a read-back before relying on it.
- **Whether `store_string()` returns `bool` on 4.7.** I'll check this too. If it doesn't, I'll use `get_error()` before `close()`.

### The 2a tests (expected values from the brief, never from the module)
| Test | Covers |
|---|---|
| `test_user_dir_probe.gd` (`--script`) | The HOME probe: prints `HOME`, `OS.get_user_data_dir()` and `globalize_path("user://")`.<ul><li>**Fails** unless user data is `$HOME/Library/Application Support/Godot/app_userdata/Walker Rudy`.</li><li>**Under the scratch HOME only:** it also writes `user://home_probe.txt` and checks that the file exists at that absolute path under scratch-home.</li><li>**Under the real HOME:** it writes nothing.</li></ul>Run twice, once in each form |
| `test_levels_list.tscn` | Ids are `level_1` then `dunes`, with those paths. Each scene loads and has the nodes Main reads: StartPoint, Bounds/Right, Enemies, Waystone, Portal, SwordPickup. `next_path` gives dunes after level_1, and `""` after dunes |
| `test_save_read.tscn` | **Missing file:** `MISSING`, no warning, no file created.<br>**Corrupt fixtures**, each giving `CORRUPT`, S5's exact text, nothing completed, bytes unchanged, no `.tmp`:<ul><li>not JSON</li><li>`[1,2]`</li><li>no `version`</li><li>`version` 1.5, `"1"` and 0</li><li>wrong `format`</li><li>`levels` not an object</li><li>entries: missing `best_seconds`, 0, −3, `"12"` and `1e999` (inf)</li></ul>**F3:** a valid `level_1` first and a bad last entry: `level_1` is not completed.<br>**S4:** load a good file, change it to a bad one, load again: memory is unchanged |
| `test_save_newer.tscn` | **F2/S6:** a `version: 2` fixture with a different `format`, an unknown level and `levels` as an array.<ul><li>Load gives `NEWER` and S6's text.</li><li>Two `record` calls give `BLOCKED`.</li><li>The file's SHA-256 is the same afterwards, and there is no `.tmp`.</li></ul> |
| `test_save_write.tscn` | **Unknown id:** a fixture with `level_1` plus `level_2` loads; `record("dunes", 1200)` writes both back unchanged, plus `dunes` = 1200/60.<br>**S7:** first, slower and faster writes. The written file parses to S2's shape, and no `.tmp` is left.<br>**S5:** a corrupt file is replaced by the next write |
| `test_save_unwritable.tscn` | Three real OS failures, with no chmod and no processes:<ul><li>**U1, S8:** the save folder doesn't exist, and the module never creates folders, so the open fails.</li><li>**U2:** a valid `progress.json`, with `progress.json.tmp` set up as a non-empty directory. The open fails (EISDIR); the old file is byte for byte the same.</li><li>**U3:** `progress.json` is itself a non-empty directory. The temp write succeeds and the rename fails, because a file can't replace a directory. This is the only case where a temporary file really exists to remove.</li></ul>Each must give `FAILED`, S7's exact text, no regular file at `.tmp`, and memory unchanged |
| `test_save_round_trip_write.tscn`, then `_read.tscn` | Two processes. **Write:** removes its old fixture, records `level_1` at 759 ticks, and prints the file's SHA-256. **Read:** loads that file and checks `best_seconds == 759/60.0` exactly, and that the SHA-256 matches what it reads |
| `test_save_guard.tscn` | **S9 in code; scratch HOME only.** If HOME isn't scratch-home, it fails **before** touching the module. Otherwise it checks:<ul><li>`saving_enabled()` is false</li><li>`load_progress()` and `record()` both return `DISABLED`</li><li>there is no `progress.json` or `.tmp` in the scratch `user://`</li></ul> |
| `test_real_folder_before.tscn` and `test_real_folder_after.tscn` | **S9: the real folder.** See below |

### The real-folder test, and why it's safe
- **How it lists the folder.** It reads `OS.get_user_data_dir()` and fails unless HOME is the real one. It walks the folder with `DirAccess`, skipping top-level `logs/` and `shader_cache/`, and prints each file's path, size (`FileAccess.get_length`) and `FileAccess.get_sha256`.
- **The before-and-after pair.** *before* stores the listing as a fixture under scratch-home. *after* lists again and asserts the two are identical, with no `progress.json` or `.tmp` in either.
- **Why it's safe.** Both tests only read the real folder and write only under scratch-home. They never call the module. The only test that calls a save without a path is the guard, and it refuses to run unless HOME is scratch-home. Every other save test writes only to explicit absolute paths under scratch-home.

### Order of runs in 2a
1. `mkdir -p ../scratch-home`, then the import.
2. The HOME probe in both forms.
3. `test_real_folder_before` (real HOME).
4. All save tests, `test_levels_list` and the round trip under the real HOME, then `test_real_folder_after`.
5. All of them again under the scratch HOME, plus the guard.
6. The regression set: input map 4, level flow 5, R1–R15 57, the audit digest, `checks` 141 (it runs Main), and the two cost scripts. The new autoload adds a node to root, so the costs could move.

### Expected to fail
Nothing. If any earlier count changes, I stop and tell you which test and why.

---

## Run 2b: the game (after your gate and commit)
- **`main.gd`**
  - A public `play_ticks` counter, counted in `_physics_process` while the state is PLAYING or DYING (S10). Pause stops it because Main pauses with the tree.
  - On reaching the portal: `Progress.record(Levels.id_of_path(current), play_ticks)`.
  - `go_on` uses `Levels.next_path()` in place of `DUNES`, so the behaviour stays the same.
  - `_ready()` passes `Progress.load_warning` to the HUD's title, and the portal passes `save_warning` to the end card.
- **The module.** On a main-scene launch, it loads from the default path.
- **`hud.tscn` / `hud.gd`**
  - Two new `Label`s: a warning line on the title, and a save-failure line on the end card.
  - Both are hidden when their text is empty.
  - The end card's existing lines don't change. In every earlier suite saving is off, so no line appears and L1, R13.3 and R13.7 keep their exact lists.
- **The 2b tests**, all through the real Main, with key events and printed fixtures:
  - a completion writes exactly the test's own tick count divided by 60;
  - a slower completion writes nothing, and a faster one replaces the best;
  - F2 through a real completion;
  - F8: the same route with and without a 120-tick pause, each saved to its own fresh path, gives the same `best_seconds`;
  - the title's line for a corrupt file and for a newer one;
  - the end card's line when the write fails.
- **F1:** every existing suite run under the scratch HOME. Then `test_no_progress_anywhere.tscn`, under the scratch HOME, searches the scratch `user://` for `progress.json` or `.tmp`. The real-folder pair brackets the whole set.

## What must not change (both parts)
- Everything in brief section 8;
- the audit and its digest;
- the input map;
- every earlier assertion and count;
- `scorpion*`, `rudy*`, `game/shaders/`, `teach/` and `scripts/run-test.sh`.

In 2a, `project.godot`'s single autoload line is the only change to an existing file.

## Still unverified at the end of Run 2
- **The launch check with saving on.** Real play from `main.tscn` can't be launched through the wrapper. It is checked by your human check: play, finish a level, and look for the file.
- **Saving on the Web.**

Do you approve this plan? On approval I implement Run 2a only, write `HANDOFF.md`, and stop.
