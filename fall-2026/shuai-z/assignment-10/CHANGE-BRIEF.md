# CHANGE-BRIEF — Assignment 10: the final project, from brief to export

**Revision 1 — 2026-12-14, committed before the first agent run.** Later changes are added as dated revisions at the end, and this revision stays as it is.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this brief on 2026-12-14 from these sources:
- the assignment text as I pasted it from Canvas on 2026-12-14, which matches upstream `assignments/10-final-project.md` at `f50730b7` in the lines checked;
- `modules/15-final-projects-brief-to-export/lesson.md` at that commit;
- Assignment 9's brief (`git show a9:fall-2026/shuai-z/assignment-9/CHANGE-BRIEF.md`);
- my Assignment 8 pitch (`../assignment-8/pitch/PROJECT-BRIEF.md` and `GDD.md`);
- this folder's code.

The six decisions in section 0 are mine, made in our conversation on 2026-12-14. Values and designs marked *proposed* are Claude's, and so are the pitch ledger's predictions in section 5. *GDD* marks the GDD's own values. I read the draft and accepted all of it on 2026-12-14. Before that I had asked for two changes: D6 now says plainly that every level not built yet gets a session of its own, and Levels 2 and 3 come first.

**Starting point.** This branch, `shuai-z/assignment-10`, starts from tag `a9` (`1432c32e`). Commit `4a3029c8` copied these from `assignment-9/` at `a9`, 322 files in all, each the same blob with the same mode:
- `game/`, `teach/` and `scripts/run-test.sh`;
- `CLAUDE.md`, Assignment 9's brief and `.gitignore`.

On that copy the baseline matches Assignment 9's counts (section 8). The setup is Godot 4.7.2 stable (`4.7.2.stable.official.ed1daf0bf`), GL Compatibility, macOS 15.1 on an Apple M3. As in Assignments 5–9, this folder stands in for the game repository's root: the course's `godot/` paths become `game/`, and `teach/` sits beside `game/`.

**The repository.** The assignment says the game lives in "one repository whose name begins walker-, tagged a3 through a9." Since Assignment 2 mine has lived in my fork of the course repository, one folder per assignment, and the game is named walker-rudy. The tags there are `a3` and `a5`–`a9`; Assignment 4 was submitted on Canvas only. I keep this layout, and the README says so.

## 0. Decisions made before this brief (mine, 2026-12-14)

| # | Decision | What it rules out |
|---|---|---|
| D1 | The work happens on branch `shuai-z/assignment-10`, in `assignment-10/`, copied from `a9`. This carries over Assignment 9's layout; the assignment itself asks only for the same repository and a tag `a10` | editing `assignment-9/` |
| D2 | The export target is **Web**. I will not download the export templates (about 1.3 GB). I claim **source-ready**, with the release export's error kept as evidence | an export-ready claim, a Web build played in a browser, and a package SHA-256 |
| D3 | What is saved: for each level, whether it was completed and its best time | villagers (none exist) and settings |
| D4 | A title menu and a pause menu. Enter on a level's end card goes on to the next level, and on the last level's card it returns to the title. This was my idea in Assignment 9, left for this project (Assignment 9 `TEST-REPORT.md:92-96`) | Enter replaying the level from its end card |
| D5 | Assignment 3's Blender props stay out of the 2D game, and so does Assignment 5's 3D-side work on them (`../assignment-5/godot/`). The README says why: the props were for the world map, which my pitch cut. As for "a 3D interaction with the collision or physics behaviour specified in Assignment 4": my Canvas Assignment 4 was the GDD, so none was ever specified | a 3D scene in the game |
| D6 | Every level not built yet is built in a session of its own, one level per session, each in its own worktree, with placeholder art made by code; none is built in the session that runs this brief. Level 1 and the dunes already exist. The level sessions start once the required work in section 9 and the level contract are done. Levels 2 and 3 come first; Levels 4–6 only if both are done, and then by a dated revision. I generate the real images later from prompts written in another separate session, and make new sound effects only if time remains | building any level in the session that runs this brief |

## 1. The element: the sand scorpion's state machine, finished

**The technique is unchanged.** It is Assignment 9's state machine, the row "State-machine or behaviour-tree character" in the assignment's table. I do not change technique, so there are no rejected options to justify. How the finished game meets that row's minimum:

| The row asks for | Where it is |
|---|---|
| At least three behaviours with explicit transitions | Five states: BURIED, EMERGING, CHASING, BURROWING, DEFEATED. Every transition is in `_decide()` (`game/content/scorpion/scorpion.gd:203`) |
| Hysteresis where a boundary could flicker | It wakes within 250 px *GDD* and loses Rudy beyond 450 px (`scorpion.gd:49`, `:55`). The band between is rule R6 |
| A read-only state property that tests read instead of internals | `state`, whose setter pushes an error (`scorpion.gd:81`) |

**Where it works now.** In real play, not in scenario scenes. Since Assignment 9 it has lived in the desert stretch, `game/content/dunes/dunes.tscn`, which the real `Main` (`game/app/main.gd`) runs in Level 1's place. The stretch has four scorpions, A, B, C and D, at x 1300, 2900, 3200 and 3850, each seeded with its start x. The teaching scenes are separate projects in `teach/`.

**What finishing it means.** The scorpion does its job in a full session from launch. These systems are live around it for the first time:

| New around it | How it touches the scorpion | What must hold |
|---|---|---|
| The title menu's Continue | A new way into the dunes, straight from the title | Every scorpion is BURIED at its start with its first give-up draw, as after R13's `go_on` |
| The pause menu | Restart level, Title and Quit can happen while a scorpion is mid-state | R11 holds with the menu up (nothing advances while paused); Restart level and Title start everything fresh |
| The end-card chain (D4) | Enter on Level 1's card now enters the dunes | R13's arrival state: 3 hearts, no gear, four BURIED scorpions |
| Persistence | Finishing the dunes saves the stretch's completion and best time | The scorpion itself is never saved |
| The Web preset | The same scripts and physics | Never run in a browser (D2) |
| Later levels (D6) | If the dunes become the desert half of Level 3, they move in the level order | The scorpion's code does not change |

**What does not change:**
- `scorpion.gd`, `scorpion.tscn` and `scorpion_debug.gd`;
- the dunes' positions and seeds;
- rules R1–R15 and their 57 assertions, except R13.3 and R13.4, which D4 changes on purpose (section 7).

Any other change to the scorpion needs a dated revision first.

**What its tests cannot show.** The assignment's table names it: "Whether it is fun, fair or readable to play against." My audit (section 6, P1) and my own play look past the tests. The play is the assignment's HUMAN CHECK. I will:
- stand at the edge of its 250 px wake radius;
- stay between 250 and 450 px while it chases;
- come back while it burrows.

## 2. The test contract

Every new test follows these rules:
- It runs the real game at `--fixed-fps 60` through `scripts/run-test.sh`, the Assignment 9 version, which takes `GODOT_PROJECT`.
- It drives the game only with key events sent through `Input.parse_input_event`. It never calls a handler and never presses a button in code. Older tests send actions with `Input.action_press` (`game/tests/checks.gd:1690`); they stay as they are.
- Every placement of Rudy, and every file a test writes as a starting point, is a fixture, printed with `FIXTURE:`.
- Expected values come from this brief, never from the code's constants. This is Assignment 9's rule: a test that copies a constant cannot catch it being wrong.

As in Module 14, where the guard tests read only the guard's mode and positions:

| What | Tests read | Tests never |
|---|---|---|
| The scorpion (unchanged from Assignment 9, section 4.4) | `state`, `ticks_in_state`, positions, `facing`, `give_up_ticks` and `out_ticks`; Rudy's hearts, gear, mode and position; `Sfx` counts | call `_decide()` or `_enter()`, set `state`, or read a member whose name starts with `_` |
| The save | the file at the path the test set, as bytes and as parsed JSON; what the save module says it loaded and the text of its warning; the HUD's visible text; a listing, with sizes and SHA-256, of the real save folder before and after | write to the real `user://`, call private functions, or patch the module |
| The menus | which menu is visible; `get_viewport().gui_get_focus_owner()`; each button's `text`, `accessibility_name` and `visible`; `Main.state`; `get_tree().paused`; the file of the level running | emit `pressed` or call a button's handler |
| The export | `export_presets.cfg` as text, the `--export-pack` listing, and each export command's exit status and output | — |

## 3. Save rules, before any code

Module 15's four rules, applied to this game. All values are *proposed*.

| ID | Rule |
|---|---|
| S1 | **Path.** `user://progress.json`, which on macOS is `~/Library/Application Support/Godot/app_userdata/Walker Rudy/progress.json`. The name comes from `application/config/name` (`game/project.godot:13`; Module 15, section 4). The path is a property of the save module (an autoload, `game/systems/save/progress.gd`), settable before it loads. Normal play uses the default |
| S2 | **Format.** One JSON object: `{"version": 1, "format": "walker-rudy.progress", "levels": {"level_1": {"best_seconds": 12.65}}}`. A level is completed exactly when `levels` has an entry for it. `best_seconds` is a finite number greater than 0. Level ids come from the game's one list of levels (section 9) |
| S3 | **Reading, in this order.** (1) A missing file means empty progress: no warning, nothing written. (2) A file that is not valid JSON, or not an object, is corrupt. (3) Read `version` before any other field. If it is not a whole number of at least 1, the file is corrupt; if it is greater than 1, the file is newer. (4) Then check `format`, then `levels` and each of its entries. An unknown level id, written by a build with more levels, is kept and written back unchanged, provided its entry is valid |
| S4 | **Validate the whole file before any live state changes.** Progress is replaced in one step, after every check has passed. A file that fails anywhere changes nothing |
| S5 | **Corrupt file.** `push_warning`, plus one line on the title: "Saved progress could not be read. It will be replaced when you next finish a level." Play goes on with empty progress, and Continue is hidden. The file stays as it is until the next save replaces it, as in Module 15 |
| S6 | **Newer version.** Never overwrite it, whatever else in the file has changed. `push_warning`, plus one line on the title: "Saved progress is from a newer version. This session will not be saved." Play goes on with empty progress, and nothing is written to that path for the rest of the session |
| S7 | **Writing.** It happens only on reaching a teleport circle, and only when the level is completed for the first time or its time beats its best. The whole object is written to `progress.json.tmp` in the same folder and closed, then `DirAccess.rename()` moves it over `progress.json`, which rename replaces (Module 15, section 4). A failed open, write or rename triggers `push_warning` and one line on the end card: "Progress could not be saved." The temporary file is removed if it exists, the old file is unchanged, and progress in memory stays as it was |
| S8 | **Unwritable.** If the folder cannot be written, S7's failure path runs and the game stays playable |
| S9 | **Tests never touch the player's real save.** *In code:* a run that did not start from the game's main scene (`res://app/main.tscn`, `game/project.godot:15`) loads and saves nothing unless a test has set a path. When in doubt, it saves nothing. *In tests:* a test lists the real folder before and after and asserts that it has not changed. The listing excludes `logs/` and `shader_cache/`, which Godot writes itself (section 6, P2). *Backstop:* save-touching tests run with `HOME` set to a scratch folder, `../scratch-home`. On macOS this moves `user://` (Module 15 confirmed it on macOS). I verify it on my machine with a probe that prints `OS.get_user_data_dir()` with and without `HOME`, and record the result in `TEST-REPORT.md`. On Windows the variable would be `APPDATA`; that is not tested |
| S10 | **What the time measures.** Physics ticks from the first tick in play on the level to the tick Rudy reaches its teleport circle. Deaths and respawns count; the title does not count, and nor does pause, because the tree is paused. `best_seconds` is ticks ÷ 60, shown with two decimals. With 60 fixed ticks per second, a test's time is exact |

## 4. The export target and its renderer

**Target: Web (D2).** The Web target needs the Compatibility renderer and GDScript (Module 15, section 3). The game has used `gl_compatibility` on desktop and mobile since Assignment 2 (`game/project.godot:106-107`) and has no C#. **The renderer does not change.** No earlier suite or look check has to be redone for a switch. Assignment 6's effects were already designed and looked at under this renderer (`../assignment-6/CHANGE-BRIEF.md:22`, `:313`).

**The features the assignment names, in this game:**

| Feature | In this game | Risk under Compatibility on the Web |
|---|---|---|
| Decals | none (the game is 2D) | — |
| Compute shaders | none | — |
| Particle trails | off; Assignment 6 found that Compatibility draws none and made Effect B's trail with an ordinary emitter instead | none while they stay off |
| Particle SDF collision | none: no scene sets a particle collision mode | — |
| Shaders that rely on them | none rely on them. The shaders are `invulnerable_tint.gdshader` and `outline.gdshader` (both `canvas_item`) and `particles_generated.gdshader` (`particles`, for a `GPUParticles2D`) | the `GPUParticles2D` effects under WebGL 2 are never seen in a browser (D2) |

**Web-only risks outside that list.** None of these can be checked without templates, so all are recorded as unverified:
- **Music under the title.** It starts before any key press, and browsers hold back audio until the player does something.
- **Quit.** There is nothing for it to quit on the Web, so the button is hidden there (`OS.has_feature("web")`, *proposed*).
- **Threads.** The preset turns thread support off, so no cross-origin isolation headers are needed, if 4.7.2 has that option. The run must check this, not guess.
- **Saving.** On the Web, `user://` is browser storage.

**The state I expect to claim: source-ready.** The evidence:
- a clean clone of `a10` that imports and passes every documented check;
- a committed `export_presets.cfg`, with tests excluded and no credentials;
- an inspected `--export-pack` listing;
- an attempted `--export-release`, with its error kept.

The claim is not export-ready, because there are no templates (Module 15, section 1).

**The preset** (*proposed*):
- one preset named `Web`, platform Web;
- export path `../build/web/index.html`, the assignment's command;
- exclude filter `tests/*, previews/*`; `previews/` holds Assignments 6 and 7's development preview scenes.

`build/` is ignored by git, and `.godot/export_credentials.cfg` is never committed.

## 5. The pitch ledger: predictions

The "Will exist" list from my Assignment 8 pitch (`../assignment-8/pitch/PROJECT-BRIEF.md:123-134`), copied word for word, with a predicted outcome for each item:

| # | Will exist (Assignment 8) | Prediction | Why |
|---|---|---|---|
| 1 | Level 2, The Ashen Reach: grey goblins, the beetle, crumbling ledges, the first health pack, the miller. | changed | Built after the required work, in its own session, with placeholder art (D6). No miller, because villagers are dropped (item 7) |
| 2 | Level 3, Giant Wood to the dunes: mushrooms and their spores, swaying vines, quicksand, sand scorpions, the shepherd girl. | changed | The dunes and their sand scorpions exist (Assignment 9) and are its desert half. The Giant Wood half, with the mushrooms, vines and quicksand, is built in its own session with placeholder art (D6). No shepherd girl (item 7) |
| 3 | Level 4, The port and the crossing: the first staff stands, goblin archers, climbing ropes and rigging across two ships, the baker's boy. | dropped | My pitch's own cut order: late art ships as a labelled greybox, then the villagers go, then Level 6, 5 and 4; "Levels 1–3 are the floor" (`../assignment-8/pitch/PROJECT-BRIEF.md:64`). I build Levels 2 and 3 first (D6) |
| 4 | Level 5, The border mountains: the avalanche chase (the screen scrolls on its own at 480 px/s), shield guards in the fortress, the blacksmith. | dropped | as item 3 |
| 5 | Level 6, Ambervale, after: a short approach, then Aldric Voss in three phases (24 health; amber volleys; shards and spike lines; the floor crumbling under a sweeping beam). | dropped | as item 3 |
| 6 | Rudy's new moves: the shield block (hold K or C), the magic staff and its bolt, climbing; each a state in his state machine, with edge tests. | dropped | Levels 1–3 do not need them, and Rudy's state machine stays as Assignment 7 left it |
| 7 | Golden hearts from the four villagers: with all four, Rudy has 7 hearts. | dropped | no villagers |
| 8 | The six levels played in order; a title menu with New journey, Continue and a controls hint; a pause menu with Resume, Restart level and Title; the "Level complete" card showing the level's time and its villager. | changed | The menus as promised, plus Quit. The levels in order are the ones that exist. The card shows the time and the best, with no villager |
| 9 | Saving to `user://`, under rules written before the code: the levels completed, each level's best time and the villagers found, tested to survive a restart. | changed | Completion and best time per level, under section 3's rules; no villagers |
| 10 | One enemy driven by my Assignment 9 game-AI technique, with its tests. | delivered | the scorpion in the dunes, R1–R15, and the audit |
| 11 | A Web build (`export_presets.cfg`, the package's SHA-256, played in a browser) with its frame time measured on a named machine and browser; or, if it fails, the exact blocker and a macOS build. | changed | Preset, pack listing and a release attempt, with no Web build (D2). The blocker is the missing templates. A macOS build needs templates too, so there is none |
| 12 | A test report a stranger can rerun from a clean clone of the final tag. | delivered | `TEST-REPORT.md` and the clean clone of `a10` |

Predicted counts: **2 delivered, 5 changed, 5 dropped.** Each "changed" item gets a `FRICTIONAL.md` entry, and each "dropped" item its reason, as the assignment asks.

## 6. Predictions, in writing

**P1. The gap my audit will probe.** Assignment 9's spec says what the scorpion does until it touches Rudy, and nothing about what happens next: R4 says only that a touch costs him a hit. After a hit, his knockback, his invulnerability and the ground decide what happens, and no test measures any of them. Module 14's guards had the same kind of gap: nobody had specified what Search should do.

My audit, `game/tests/audit_scorpion_after_hit.tscn` (*proposed*), measures two things in the real dunes:
- **(a)** After a scorpion's hit, Rudy stands still with no input. The audit counts the ticks between hits and how many hits it takes until he is down.
- **(b)** D is the only scorpion whose territory (3550–4150) reaches a ledge: the gap starts at 4100. Rudy starts between D and the edge, at every 10 px, and is hit from D's side. Does the hit knock him into the gap, so that one mistake costs a hit and a fall?

I predict:
- for (a), the scorpion is on him again when his invulnerability ends, so a Rudy who does not move is hit again at once until he is down;
- for (b), at least one start within about 100 px of the edge sends him into the gap.

Whether either is unfair is for me to judge in play. A change would be an observation-driven revision, with its own dated revision of this brief.

**P2. Where the existing tests' runs will be saved once persistence exists.** Suppose S9's in-code rule were missing. Then every suite that reaches a teleport circle through the real Main would write `progress.json` into my real `user://` folder:
- `checks.tscn`: the whole Level 1 route, then the end card (`checks.gd:415`);
- `test_level_flow_pin.tscn`: a fixture places Rudy 300 px left of Level 1's circle (`test_level_flow_pin.gd:39`, `:138`);
- `test_scorpion_r13_go_on.tscn`: the same fixture (`test_scorpion_r13_go_on.gd:15`);
- `test_scorpion_r14_flow.tscn`: the dunes' circle.

The two fixture runs would save a best of well under a second (300 px at Rudy's 560 px/s is about 32 ticks), the kind of false best Module 15 found (0.0667 s). With S9 they save nothing.

Godot already writes into that folder by itself. `logs/godot.log` and four dated copies there were written at 19:18 today, the minute my step 0 baseline's last game runs finished (each starts "Godot Engine v4.7.2.stable.official.ed1daf0bf"). The project does not set `debug/file_logging/enable_file_logging.pc`, and the logs show that file logging is on. So "the real folder is unchanged" has to leave out `logs/`, and the `HOME` backstop moves the logs as well.

**P3. Which files a fresh clone's import will create that are not committed.** Measured on the copy at step 0, which is not yet a clone: importing the three projects created nothing outside the ignored `.godot/`. A fresh clone of `a10` should give the same result, as long as every new script's `.uid` and every new imported file's `.import` is committed (placeholder PNGs, for example). The gate runs `git status --short` after every run's import, and the clean clone runs it again.

**P4. What the two exports will each do without templates.**
- `--export-pack "Web" ../build/pack/game.zip` needs no templates on 4.7.2 (Module 15, run on 27 September 2026). It exits 0 and writes a zip of the project's data: imported textures and audio, scenes, scripts, and anything else the filters let through. I expect `previews/` to ship unless the filter excludes it, and `tests/` not to.
- `--export-release "Web" ../build/web/index.html` needs the 4.7.2 Web templates. None are installed: `~/Library/Application Support/Godot/export_templates/` was empty on 2026-12-14. It prints an error naming the missing template, exits non-zero and leaves no runnable `index.html`.

## 7. Predicted failure cases, and how each is checked

| ID | What could go wrong | How it is checked |
|---|---|---|
| F1 | An older suite saves for real, Module 15's failure | S9's real-folder test. Every suite is also run with `HOME` at a scratch folder, and that folder must have no `progress.json` either, which proves the in-code rule and not only the backstop |
| F2 | `version` is read after another field, so a newer file is overwritten (also Module 15's) | A version-2 file with a different `format` and an unknown level survives a completion byte for byte |
| F3 | Part of a bad file is applied before validation fails (Module 15: `walker-loading-serialization` failed 9 of 28 such checks) | A file that is valid except for its last level entry leaves progress empty |
| F4 | The title menu breaks earlier checks. `checks.gd` presses actions with `Input.action_press` (`checks.gd:1690`), which a Button never receives, and its title checks tap `restart` to start play | Run 3 lists, before it edits, every assertion it expects to fail; afterwards exactly those fail (below) |
| F5 | Main's static variables survive a reload (`title_shown` and `level_path`, `main.gd:54`, `:57`), so after Title from the dunes, New journey starts in the dunes or skips the title | A menu test: pause in the dunes → Title → the title over Level 1 → New journey → Level 1 |
| F6 | Menu keys leak into play. Space activates a button and is also jump (`jump` is Space, W and ↑ in `game/project.godot`); ↑ moves focus and is also jump | Resume with Space: Rudy's y is unchanged for 30 ticks afterwards. I also check it by hand |
| F7 | A menu appears with nothing focused, so the keyboard does nothing until a click | On the first frame each menu shows, the focus owner is its first visible button |
| F8 | The time counts the wrong span: the title, the pause or the celebration | The same scripted route with and without a 120-tick pause in the middle gives the same `best_seconds` |
| F9 | The pack ships what it should not, or misses what it must: `tests/` or `previews/` inside it, or the six `.wav` sound effects missing. Those effects get past the root `.gitignore` only because of this folder's `.gitignore` | Read the listing |
| F10 | Web only: audio before a key press, Quit, threads, WebGL 2 particles | Cannot be checked without templates (D2). Listed as unverified in the README and `TEST-REPORT.md` |

**Earlier assertions that change on purpose.** The assignment allows a change to earlier tests only if the brief first says why; D4 and the menus are the reason. Each assertion below is re-pinned to the behaviour this brief names, in a run of its own (Run 4). None is deleted and no expected value is weakened. `TEST-REPORT.md` records the old and the new wording side by side.

| Assertion | Now | After |
|---|---|---|
| `checks.gd:425` | "Enter on the end card plays the level again" | Enter on Level 1's card goes on to the dunes |
| `test_level_flow_pin` L1 | Level 1's card shows exactly its three lines | its lines under M6 |
| `test_level_flow_pin` L3 | Enter on the card plays Level 1 again | Enter goes on to the dunes |
| R13.3 | Level 1's card shows the `go_on` line | its lines under M6 |
| R13.4 | Enter still plays Level 1 again | Enter goes on to the dunes, arriving as R13.6 and R13.9 check after `go_on` |
| the title checks that tap `restart` (`checks.gd:1162-1175`, `:1219-1220`) | Enter (the `restart` action) starts play | if F4 holds, they send the Enter key, which activates New journey |

**The menu rules** (*proposed*):

| ID | Rule |
|---|---|
| M1 | The game opens on the title over Level 1's opening, as now, with buttons New journey, Continue (only when at least one level is completed) and Quit (not on the Web), and a line of controls. The first visible button has focus from the first frame (`grab_focus.call_deferred()`) |
| M2 | ↑ and ↓ move the focus; Enter or Space activates the button (Godot's `ui_up`, `ui_down`, `ui_accept`). On the title, Rudy stays `WAITING` |
| M3 | New journey starts Level 1 on the same screen, in play, as Enter does now. Continue starts the first level in the level list that has no best time, or the last level if every level has one, in play with no title |
| M4 | Esc in play pauses as now and shows Resume, Restart level, Title and Quit (not on the Web), with Resume focused. Esc again, or Resume, resumes. The music dips as now |
| M5 | Restart level runs the current level from its opening, with full hearts, in play. Title goes back to the title over Level 1 (both static variables reset). Quit closes the game |
| M6 | The end card shows "Level complete", then "Time 12.65 s · Best 12.65 s" (with "New best" when it is), then "Press Enter to go on". The last level's card says "Press Enter to return to the title" instead. `go_on` (D and →) still goes on from Level 1's card, but its separate line is gone |
| M7 | Every button carries an `accessibility_name` equal to its text, and every menu line is a `Label`, never `draw_string`. A screen reader is optional and not tested |

## 8. The baseline, and what must not change

The step 0 baseline, run on `4a3029c8` before any change. Every run exits 0 with Assignment 9's counts:

| Group | Counts |
|---|---|
| Earlier layers (Assignments 5–7) | clips 51, states 99, edges 108 (66 at 30 fps), pin 20, checks 141, invulnerable tint 15 at each of 30, 60 and 144 fps, slash sparks 108 + 14, run dust 61 (also realtime) + 14 |
| Assignment 9's pins and rules | input map 4, level flow 5, R1–R15 57 assertions in 15 tests |
| Costs | scorpions 0.0043 ms each per frame (at most 0.0047), against a 0.05 ms budget; Assignment 6's effects +0.0058 ms (A) and +0.0015 ms (B) |
| The teaching package | the solution passes 3 of 3 on each exercise; the starter fails on assertions, 2, 1 and 2 |

The only `ERROR:` lines are "N resources still in use at exit", as in Assignment 9 (`CLAUDE.md`, "Tests").

**What must not change:**
- Rudy's script and states;
- the scorpion (section 1);
- the effects, clips and animations;
- `game/shaders/`, which is mine and written by hand;
- `scripts/run-test.sh`;
- `teach/`;
- every earlier test, except the assertions listed in section 7.

**What I expect to change:**
- `main.gd`, for the level list, the timer, the end-card chain and the menus' actions;
- `hud.tscn` and `hud.gd`, for the menus, the end card's lines and the warning lines;
- new files: the save module, the level list, the menus, the tests and the audit, and `export_presets.cfg`.

The input map does not change: the menus use Godot's built-in `ui_*` actions.

## 9. The runs, the gate and the level contract

**Separate agent runs, in this order** (*proposed*). Each run ends by writing `HANDOFF.md`, as the assignment asks: the files changed, the exact test commands with their real results, what the next run may rely on, and what is unverified. Each later run starts by reading it and rerunning every test it lists.

1. **The scorpion in the finished game.** The audit (P1), plus R1–R15 run three times each at 60 fps.
2. **The level list and persistence** (S1–S10). It includes the `HOME` probe and the save tests: round trip, missing, corrupt, newer version, unwritable, and the real folder unchanged.
3. **The menus and the end-card chain** (M1–M7, D4). Before it edits, it lists the assertions it expects to fail; afterwards exactly those fail.
4. **The re-pin.** It changes only the assertions listed in section 7.
5. **The export.** `export_presets.cfg`, the pack listing and the release attempt.

Before Run 1, `CLAUDE.md` is brought up to this assignment and points at `HANDOFF.md`, in a commit of its own.

**Each run starts with the assignment's plan prompt.** Its task line names one run from this list, and nothing is edited until I approve the plan. Runs are scoped as the assignment shows: `claude -p … --permission-mode acceptEdits`, with read-only git, Skills disabled and `--max-turns 60`. How save-touching tests get `HOME` within the allowed tools is settled in Run 2's plan.

**My gate between runs**, the assignment's own steps:
1. Read the session's final result event.
2. Read the diff and `HANDOFF.md`.
3. Import once.
4. Rerun every test myself through the wrapper and read each whole log.
5. Commit, which becomes the next run's baseline.

**The level contract.** Runs 2 and 3 build it, so that later levels can be added in separate sessions (D6) without touching one another's files:
- **One list of levels**, `game/app/levels.gd` (*proposed*), with an id and a scene path for each, in order: `level_1` (Level 1, Harvest Fields), then `dunes` (the desert stretch). A new level is one new entry in it. In the GDD's order, Level 2 goes between them, and Level 3's Giant Wood half goes just before the dunes as an entry of its own, so the dunes, their scorpions and their tests stay as they are (*proposed*). The list then reads `level_1`, `level_2`, `giant_wood`, `dunes`.
- **Inserting Level 2 changes where Level 1's card leads.** R13.6, R13.9 and L2, and the assertions Run 4 re-pins (`checks.gd:425`, L3, R13.4), expect the dunes after Level 1. Once Level 2 is in the list they expect Level 2 instead, so the Level 2 session re-pins them, after a dated revision of this brief says so. It never deletes them.
- **Saves are keyed by level id** (S2). Adding a level changes neither the format nor the version.
- **The end card's Enter goes to the next level in the list.** After the last level, it returns to the title.
- **Before any level session starts:** a placeholder-art script (one style for every session) and a test that walks any level in the list. When Level 2 starts, a separate session writes the image prompts (D6).

**After the runs**, outside them:
- the GDD updated with status labels, using `prompts/zelda-gdd.md` from walker;
- my human checks;
- `PERFORMANCE.md`;
- the clean clone;
- the documents and the two films.

---

## Revision 2 — 2026-12-14, before Run 3 is implemented

**Status: accepted on 2026-12-14.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before Run 3a was approved.

**Why.** Brief F4 asks Run 3 to list, before it edits, every assertion it expects to fail. Run 3's plan session gave that list (session `50e13d7b-c8a3-405c-a98f-f0c64ad17852`; its answer is `sessions/session-run3-plan-answer.md`). Section 7 lists six assertions. The plan found more, and some are in R1 and R14, which section 1 freezes. This revision gives the whole list before I approve Run 3a. Revision 1 above stays as it was; where the two differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-14 from three sources:
- the plan;
- its own reading of the tests;
- its own check of the facts in R2.1.

The decisions in R2.2 and R2.3 are the plan's proposals, plus Claude's proposal for R1. Claude recommended all of them; I asked for this draft with those decisions in it, and then accepted it.

### R2.1 Facts checked before this revision

Claude Code checked these on 2026-12-14 in a throwaway Godot 4.7.2 project outside the repository; it is not committed. Run 3a checks them again inside the game, with a probe test of its own, before it changes Main or the HUD.

1. **F4 holds.** A focused Button receives neither `restart` nor `ui_accept` when they are sent with `Input.action_press`.
2. **Key events reach the menus.** Enter and Space, sent as `InputEventKey` through `Input.parse_input_event`, activate the focused Button, and ↓ moves the focus.
3. **A Button acts on the release of `ui_accept`.** Its default `action_mode` is 1, button release. So F6 needs no special handling: by the time Resume or New journey acts, Space is already up.
4. **The paused tree.** While the tree is paused, a Button in a pausable branch gets no input. One with `PROCESS_MODE_WHEN_PAUSED` or `PROCESS_MODE_ALWAYS` does.
5. **`accessibility_name`.** `Control` has it on 4.7.2; it can be set and read back. `ClassDB.class_has_property()` does not exist on 4.7.2 (a parse error), so check with `"accessibility_name" in button`.

### R2.2 How Run 3 is done, and its decisions

**Run 3 in two parts.** Each part is approved, gated and committed on its own; Run 4, the re-pin, stays a run of its own (section 7):
- **3a, the menus:** M1–M5 and M7. The end card does not change.
- **3b, the end-card chain:** D4 and M6.

**How the menus work:**
- The title starts play only through its focused button. Main no longer reads `restart` on the title (`game/app/main.gd:143`).
- The pause menu, `Hud/Paused`, processes while the tree is paused (R2.1, fact 4).
- `SystemKeys` does not change: Esc still pauses and resumes. Resume calls the same `Main.toggle_pause()`.
- No test activates Quit. Before every Enter or Space, each new test checks which button has focus, and stops without sending the key if it is Quit.

**Decisions** (*proposed* in the plan, accepted with this revision):

| # | Decision |
|---|---|
| A | The title's `Title/Hint` Label becomes the controls line: "←/→ or A/D move · Space jump · J slash · Esc pause · ↑/↓ and Enter choose". The buttons go in a new `Title/Menu` |
| B | Continue shows only when a level in the level list is completed. A save whose only entries are level ids not in the list hides it |
| C | The focus does not wrap: ↑ on the first button and ↓ on the last do nothing |
| D | Main keeps `Progress.record()`'s result, to know when a time is a new best |
| E | The end card's lines are `Title`, `Time` (new), `Hint` and `SaveWarning` (still last). `GoOn` is removed. `go_on` still works as now, on Level 1's card only, and its destination comes from the level list |
| F | M6's strings, below |

**F: the end card's lines.**
1. `Level complete`.
2. The time line:
   - `Time 0.95 s · Best 0.95 s`, with ` · New best` added only when `Progress.record()` returned WRITTEN;
   - the time is the level's ticks ÷ 60 with two decimals (S10), and the best is Progress's best for the level, read after the save.
3. `Press Enter to go on`, or on the last level of the list `Press Enter to return to the title`.
4. S7's `Progress could not be saved.`, only when the write failed, and always last.

When Progress saved nothing, the time line is:

| Case | Time line |
|---|---|
| No save path: a test that set none (S9) | `Time 0.95 s` only |
| A newer file (S6) | `Time 0.95 s` only; the title already said this session will not be saved |
| A failed write (S7) | `Time 0.95 s · Best 1.20 s` if an older best exists, else `Time 0.95 s`; never `New best` |

### R2.3 The earlier assertions that change, replacing section 7's list

This list replaces the table "Earlier assertions that change on purpose" in section 7. Section 7's rule stands: none is deleted, and no expected value is weakened. It also widens section 1's exceptions to R1–R15 from R13.3 and R13.4 to R1.1–R1.3, R13.3–R13.9 and R14.4–R14.6. The scorpion's code still does not change.

There are three kinds:
- **re-pinned:** the expected behaviour changes, because D4 or a menu rule changes it;
- **new input:** the expected value stays, but the test must send a key the menus answer to;
- **follows:** the assertion fails or does not run only because an earlier step of the same test failed or stopped. It passes again, unchanged, once that step is fixed. Run 4 does not touch it.

**After 3a:**

| Where | Fails how | Kind | What Run 4 does |
|---|---|---|---|
| `checks.gd:1168` and `:1173` (the tap at `:1163`) | assertion: `Input.action_press("restart")` no longer starts play on the title | new input | sends the Enter key with `Input.parse_input_event`, which activates New journey |
| `checks.gd:1222` (the tap at `:1220`) | as above | new input | as above |
| `checks.gd:1241`, `:1256`, `:1260`, `:1280`, `:1301` (twice), `:1313`, `:1319`, `:1325` | assertion: Main is still on the title | follows | nothing |
| `invulnerable_tint_checks.gd:194` (the tap at `:192`), at 30, 60 and 144 fps | the setup step "Enter starts play" fails; the rest of `_run_play` does not run | new input | sends the Enter key |
| `test_run_dust_state.gd:104`, D2 (the tap at `:100`) | assertion | new input | sends the Enter key |
| the same test's D3–D11, D13 and D14 | assertion: Rudy stays `WAITING` | follows | nothing |
| R1.1, R1.2 and R1.3 (`test_scorpion_r01_buried.gd:40`, `:46`, `:63`) | Space at tick 20 (`:29`) presses New journey, so play starts with Rudy on A's spot | new input | sends W in place of Space. W is also jump but not a `ui_*` key, so R1 still shows that jump does nothing on the title. Space on the title now starts play by design (M2) |

The plan expects `checks.tscn` to end with 129 PASS and 12 FAIL after 3a. That count is inferred; the gate records the real one.

**After 3b, in addition:**

| Where | Fails how | Kind | What Run 4 does |
|---|---|---|---|
| `checks.gd:425` | It still passes, because it counts restart requests only. That means it can no longer catch the old behaviour | re-pinned | it checks that Enter on Level 1's card goes on to the dunes: one request, with `Main.level_path` now the dunes' scene |
| `checks.gd` from `:431` on | **SCRIPT ERROR** at `:140`: `_start_level()` builds a dunes Main from the static `Main.level_path`, which has no `Level1/Waystone`. Nothing after it runs | follows | `_start_level()` sets `Main.level_path = ""` before it instances Main, and prints it, as a new start of the game would (as R13 does at `test_scorpion_r13_go_on.gd:137-140`). This is a change to a test helper, not to an assertion |
| L1 (`test_level_flow_pin.gd:91`) | assertion | re-pinned | Level 1's lines under F for a run with no save path: `Level complete`, `Time <t> s` (two decimals), `Press Enter to go on` |
| L3 (`:105`) | assertion: the dunes run instead | re-pinned | Enter goes on to the dunes: a new Main, in play, no title, 3 hearts, no gear |
| L2 (`:125`) | stops early: its fixture (6900, 840) lies past the dunes' right bound (5100), so no card shows | follows | sets `Main.level_path = ""` before reaching the second Level 1 card, printed as a fixture |
| R13.3 (`test_scorpion_r13_go_on.gd:55`) | assertion | re-pinned | Level 1's lines under F, as L1 |
| R13.4 (`:65`) | assertion | re-pinned | Enter goes on to the dunes and arrives as R13.6 and R13.9 check after `go_on` |
| R13.5, R13.6, R13.8 and R13.9 | stop early: R13.5 places Rudy at 6900 in the dunes | follows | sets `Main.level_path = ""` before R13.5, printed as a fixture |
| R13.7 (`DUNES_CARD`, `:19`) | stops early as above; once it runs, its lines also differ | re-pinned | the last level's lines under F: `Level complete`, `Time <t> s`, `Press Enter to return to the title` |
| R14.4 (`test_scorpion_r14_flow.gd:73`, `TWO_LINES` at `:18`) | assertion | re-pinned | the last level's lines under F, as R13.7 |
| R14.5 (`:88`) | assertion: the title over Level 1 shows | re-pinned | Enter on the dunes' card returns to the title over Level 1: a new Main, the title showing, New journey focused |
| R14.6 (`:98`) | **SCRIPT ERROR**: `scorpion("ScorpionA")` runs on Level 1 | follows | starts a fresh dunes Main first, printed as a fixture |
| GU2 (`test_save_game_unwritable.gd:34`) | assertion: the dunes run instead of Level 1 | re-pinned | "the game stays playable" now means Enter goes on to the dunes, in play, with 3 hearts |

**Still passing, checked by the plan:**
- `checks.gd:72-73`: decisions A and E keep both `Hint` nodes;
- TT5: the buttons are not Labels, so the title still shows three lines;
- GU1, SG1 and TT4: they check only that S7's line is present or absent;
- L4, L5, R11, R12, `test_rudy_edges`, `test_slash_sparks_state` and the costs.

**At each gate:**
- after 3a, the rows of "After 3a" fail or do not run, each as its row says, and nothing else fails;
- after 3b, the rows of both tables do the same. Two notes:
  - `checks.gd:425` is the one row expected to pass, until Run 4 makes it check where Enter leads;
  - a 3a row in `checks.gd` may not run at all after 3b, if it comes after the SCRIPT ERROR;
- anything else that fails, or a row that does otherwise, stops the work until I decide.

`HANDOFF.md` lists the tests that fail on purpose apart from the tests that pass, and the next run's start checks that exactly those fail. `CLAUDE.md`'s list "Assertions that change on purpose" follows this revision.

---

## Revision 3 — 2026-12-14, after Run 3a stopped at its probe

**Status: accepted on 2026-12-14.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before Run 3a was resumed.

**Why.** Run 3a's first step was a probe test, `game/tests/probe_menu_input.tscn`. It found that R2.1's fact 2 holds only for some key events, and it stopped before changing Main or the HUD, as its approval said to. The evidence:
- the session's answer, `sessions/session-run3a-answer.md` (session `50e13d7b-c8a3-405c-a98f-f0c64ad17852`);
- the probe's log, `logs/game_probe_menu_input_60fps.log`.

Of the three ways the run offered, I chose this one: "先改按键辅助函数" ("change the key helpers first").

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-14. The choice, and the acceptance, are mine.

### R3.1 R2.1's fact 2, corrected

| | |
|---|---|
| **What R2.1 said** | Enter and Space sent through `Input.parse_input_event` activate the focused Button |
| **What holds** | Godot's built-in `ui_*` actions match a key event's `keycode`. This project's own actions match its `physical_keycode`. A real keyboard's events carry both, so a player is not affected. An event that carries only `physical_keycode` never reaches a menu: it neither presses a Button nor moves the focus |
| **Why R2.1 missed it** | Claude's check outside the repository built its events with both codes, so it could not see the difference. The probe tried each form on its own |

Five test helpers build their key events with `physical_keycode` only:
- `game/tests/scorpion_rule_test.gd:161`, the base of R1–R15, the audit and the save tests;
- `game/tests/test_level_flow_pin.gd:184`;
- `game/tests/test_rudy_pin.gd:193`;
- `game/tests/test_rudy_states.gd:182`;
- `game/tests/test_rudy_edges.gd:190`.

### R3.2 The helpers send what a real keyboard sends, before the menus exist

**The first step of Run 3a, before any change to Main or the HUD.** Each of the five helpers also sets `keycode` to the same key as `physical_keycode`. This is the only change to them.
- It changes no assertion and no expected value; it makes each test's input match a real keyboard's.
- At that point the game reads no `ui_*` action and handles no GUI input; a search of `game/app`, `game/content`, `game/ui` and `game/systems` finds none. So the change should be inert.
- **The check:** right after the change, every suite is rerun and must give exactly Run 2b's counts. If any count changes, the run stops.
- This adds the five helpers to section 8's exceptions to "every earlier test must not change".

**The probe states what it saw.** Its check for events that carry only `physical_keycode` asserts what the probe observed: such an event activates no Button. It then passes, and it records why every test helper sends both codes.

**R2.3 stands as written.** Once the helpers send both codes, the earlier tests' Enter and Space reach the menus as R2.3 assumed, R1's Space included. The gates after 3a and 3b check R2.3's rows unchanged.

---

## Revision 4 — 2026-12-14, after Run 4's plan session stopped at its first test

**Status: accepted on 2026-12-14.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before Run 4's plan session was resumed.

**Why.** Run 4's plan session (`44239d04-98f0-4ad9-8c4f-42171484cecd`) reran HANDOFF.md's tests first, as `CLAUDE.md` says. The first one, `test_real_folder_before.tscn`, failed, and the session stopped before planning (`sessions/session-run4-plan-answer.md`):

```
FAIL  RF1 the real folder has no progress.json or progress.json.tmp  (["progress.json"])
```

The file is my own save. I played the game after Run 3b (`26c79593`) with the real `HOME`, as the assignment's HUMAN CHECK asks ("quit, relaunch, confirm"), and it wrote `progress.json`: 168 bytes, SHA-256 `99dac845…389402`, with Level 1 and the dunes completed. The evidence is in `logs/human-check-run3/`. Nothing in the game or the tests is wrong. Of the three ways the session offered, I chose its second, a re-pin after a dated revision: "起草修订 4" ("draft Revision 4"). The session suggested a run of its own for it; this revision puts it in Run 4 instead, which is already the re-pin run.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-14. The choice, and the acceptance, are mine.

### R4.1 What RF1 and RF4 assumed

Run 2a's real-folder pair brackets every save-touching run (S9):

| Check | File | Asserts |
|---|---|---|
| RF1 | `game/tests/test_real_folder_before.gd` | the real folder has no `progress.json` and no `progress.json.tmp` |
| RF2 | the same | the listing (every file's size and SHA-256) is stored under `../scratch-home` |
| RF3 | `game/tests/test_real_folder_after.gd` | every file is the same by size and SHA-256 as in the stored listing, and none is new |
| RF4 | the same | the real folder has no `progress.json` and no `progress.json.tmp` |

RF1 and RF4 assume a machine where nobody has played the game. That held at every gate until my human check. It no longer holds on my machine, and it will not hold for anyone who plays before running the tests. A clean clone of `a10` on this machine would then fail a documented check, which the assignment's "Reproduction" row does not allow.

No other test assumes it: GD4 and NP2 look only at the scratch `user://` folder, and the probe writes only under the scratch `HOME`.

### R4.2 RF1 and RF4 are re-pinned in Run 4

They join R2.3's list as **re-pinned** rows. Run 4 changes them as follows, and nothing else in the pair:

| Check | Now | After |
|---|---|---|
| RF1 | no `progress.json` and no `progress.json.tmp` | no `progress.json.tmp`. A `progress.json` that exists is listed by size and SHA-256 (RF2) and printed, but its contents are never read into the test |
| RF4 | no `progress.json` and no `progress.json.tmp` | no `progress.json.tmp`, and `progress.json` exists after exactly when it existed before |

RF3 does not change. It already fails if a test creates, changes or removes any file in the folder, `progress.json` included.

### R4.3 What this gives up, and what still holds

**What is given up.** Before the bracket starts, RF1 can no longer tell my own save from one that a test wrote in an earlier, unbracketed run. That earlier run is Module 15's failure: suites that saved through game code left a false best of 0.0667 s.

**What still holds**, unchanged:
- **S9 in code.** A run that did not start from the main scene saves nothing unless a test sets a path. GD1–GD4 prove it.
- **F1.** Every suite also runs under the scratch `HOME`, and NP2 then finds no `progress.json` anywhere in that tree. A suite that saved through game code would leave one there, whatever is in the real folder.
- **RF3.** At every gate, and in the clean clone, the real folder is byte for byte the same after all the save-touching runs as before them. A test that wrote to the real save during the bracket fails it.
- **A leftover temporary file** still fails RF1 and RF4. One can only come from a write that did not finish.

**Why this is not weakening to get green.** RF1's "no `progress.json`" checked the machine's state before any test ran, not the game's behaviour. The guarantee S9 asks for, "Tests never touch the player's real save", is carried by the code rule, F1 and RF3, which stay as they are. `TEST-REPORT.md` shows RF1 and RF4's old and new wording side by side, with this reason, and records that the real folder held my save, by its SHA-256, through every bracket from Run 4 on.

### R4.4 How Run 4 goes on

- Run 4's start rerun expects exactly two failures: RF1 here, and RF4 when the bracket closes. Each must fail only on the `progress.json` in my folder. Any other failure stops the run, as before.
- Run 4's scope is R2.3's rows plus these two. R2.3 otherwise stands.
- The plan session resumes from where it stopped, reruns the start, and proposes the plan with these rows in it.

---

## Revision 5 — 2026-12-15, the level contract's two tools, before Run 6a

**Status: accepted on 2026-12-15.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before Run 6a was approved.

**Why.** Section 9 names the level contract's last two pieces in one line: "a placeholder-art script (one style for every session) and a test that walks any level in the list." Run 6's plan session (`460fc9f8-b75b-424e-9b78-a6c8b8645f1a`; its answer is `sessions/session-run6-plan-answer.md`) proposed what each one is. This revision records those decisions before I approve Run 6a, as the prompt asked. Where it and section 9 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-15 from the plan, from its own checks in R5.1, and from two corrections of its own (R5.2). The plan proposed decisions 1–7. Two were left to me, and I chose as Claude recommended: "按建议起草" ("draft as recommended"):
- the walk requires no death, and hits are only printed (R5.3);
- placeholder sprites are imported with mipmaps on, as Level 1's are (R5.2).

### R5.1 Facts checked before this revision

Claude Code checked these on 2026-12-15 on this machine:
- **Pillow 10.4.0** with **FreeType 2.13.2** and zlib 1.3.1 (Python's runtime zlib is 1.2.13). `ImageFont.load_default(size=32)` returns a `FreeTypeFont`, Aileron Regular, which ships inside Pillow and needs no network access.
- **Level 1's art sizes**, in texture pixels:

  | Asset | Size | Mode |
  |---|---|---|
  | `ENEMY-GOBLIN-WALK-A.png` | 358 × 282 | RGBA |
  | Rudy's frames (`CHAR-IDLE.png`) | 410 × 386 | RGBA |
  | `ground_tile.png` | 440 × 676 | RGBA |
  | `ENV-WAYSTONE.png` | 212 × 248 | RGBA |
  | `ENV-PORTAL.png` | 624 × 196 | RGBA |
  | `PROP-SWORDSHIELD.png` | 184 × 186 | RGBA |
  | `ENV-SPIKES.png` | 236 × 152 | RGBA |
  | `sky_castle.jpg` | 2046 × 1080 | RGB |
  | `endcard.jpg` | 1920 × 1080 | RGB |

- **The GDD's rule:** "frames stored at twice game size and drawn at half scale" (`../assignment-8/pitch/GDD.md:297`).
- **Mipmaps:** of the `.import` files under `game/content/level_1/art/` and `game/content/goblin/frames/`, 11 set `mipmaps/generate=true`, the ground tile among them. The 3 that set it false are the full-screen pictures: `sky_castle.jpg`, `fields.png` and `endcard.jpg`. Godot's default is false.

### R5.2 The placeholder-art script (Run 6a)

**The tool.** `tools/make_placeholders.py`, Python 3 with Pillow, outside `game/`, so it never ships in the pack. It has a docstring that says how to run it, assertions, and a `--self-test`, as Assignment 7's tools did. Run 6a makes no level's art.

```
python3 tools/make_placeholders.py game/content/<level_id>/art/placeholders.json
python3 tools/make_placeholders.py --check game/content/<level_id>/art/placeholders.json
python3 tools/make_placeholders.py --self-test
```

| # | Decision |
|---|---|
| 1 | **One manifest per level**, `game/content/<level_id>/art/placeholders.json`, beside the PNGs it makes: `{"format": "walker-rudy.placeholders", "version": 1, "level": "<id>", "assets": [...]}`. Each asset has `name`, `kind`, `game_size`, `density`, `origin` and `shape`, all required; an unknown key fails. `level` must be in `game/app/levels.gd`'s list. A name matches `^(ENV\|PROP\|ENEMY\|CHAR)-[A-Z0-9]+(-[A-Z0-9]+)*$`, and its prefix equals its `kind`. The file is `<name>.png`, the name my real image will have. Names are unique in the manifest, and the script refuses a name that already exists under `game/content/` **outside the manifest's own folder** (Claude's correction: otherwise a second run would be refused by its own first run's files) |
| 2 | **Sizes.** Texture size = `game_size` × `density`, both whole numbers, at most 4096 px a side. Density 2 for characters, enemies, props and ground pieces (GDD:297); 1 for full-screen backdrops and cards. A level session starts from the nearest Level 1 asset in R5.1, or gives a one-line reason for another size. `origin`, in texture pixels inside the canvas, is where the level's `Sprite2D` offset points, so the offset stays right when the real image arrives |
| 3 | **One style for every session**, with no per-level colours: RGBA, transparent outside the shape; one flat grey per kind with 16 px diagonal stripes (low contrast for ENV); a 4 px magenta (`#FF00FF`) border, dashed with black on tiles and backdrops; a white label box reading `PLACEHOLDER` and the asset's name, with a small cross at `origin`, repeated every 512 px on tiles and backdrops. Shapes: `rect`, `ellipse`, `triangle`, `capsule`, `tile`, `backdrop`. The font is Pillow's default (R5.1). Nobody can take a placeholder for finished art in a film |
| 4 | **The same bytes for the same manifest**, promised only with the same Pillow, zlib and FreeType versions, which the script prints. It saves with no metadata and asserts that each file holds only `IHDR`, `IDAT` and `IEND`, then prints each file's name, size, density and SHA-256. **It never overwrites a file that differs from its placeholder:** such a file is my real image, reported `replaced, kept`. `--check` passes a file that is the placeholder, or a PNG in RGBA at the same size; anything else fails, naming the asset |
| — | **The self-test** writes only under `../scratch-home/placeholder-selftest/` and refuses any output folder inside `assignment-10/` (Claude's correction: `../scratch-home` is itself inside the course repository's working tree, untracked, so "inside the repository" would refuse it). It must show: two renders of a sample manifest are byte for byte the same; ten damaged manifests are each rejected, naming the row; six damaged outputs are each caught (one pixel changed, an added `tEXt` chunk, RGB, one pixel short, a JPEG named `.png`, a missing file); a replacement is reported `replaced` and survives a rerun; and every file under `game/` is unchanged |

**What a level session commits:** the manifest, the PNGs, and their `.import` files from one `godot --headless --path game --import`. Then, for every placeholder of kind ENEMY, PROP, CHAR or ENV other than a `backdrop`, it sets `mipmaps/generate=true` in the `.import` file and imports again, as most of Level 1's sprites are imported, so that my real image later looks the same at half scale (my choice). Real images must be PNG, RGBA, at the placeholder's size. That a replacement keeps its `.import` and uid is unverified until one is made.

### R5.3 The level-walk test (Run 6b)

**Files:** `game/tests/test_level_walk.tscn` and `.gd`, extending `save_game_test.gd`; one route per level, `game/tests/level_routes/<id>.json`; today `level_1.json` and `dunes.json`. No game file changes.

| # | Decision |
|---|---|
| 5 | **Routes are data, one file per level id.** `checks.gd`'s computed route reads Level 1's internals (`GroundSegment`, `Spikes.WIDTH`, `Goblin.dead`), so each new obstacle would mean editing a shared file. A route is `{"level", "about", "max_ticks", "steps"}`. Each step holds exactly its `keys` until its condition holds, or fails at its `limit`. Keys: A, D, W, SPACE, J, X, LEFT, RIGHT and UP, each sent with both codes; never Esc, Enter or an F-key. Conditions: `x_at_least`, `x_at_most`, `ticks`, `on_floor`, `complete`. A level in the list with no route file fails, naming its id; it is never skipped. A new condition kind, or any change to the shared walker, needs a dated revision first |
| 6 | **"Walks any level in the list"** means these checks, for every id in list order: **LW0** the list is not empty and every id has a route; **LW1** the scene has `StartPoint` (Marker2D), `Bounds/Right`, `Enemies` (every child has `reset()`), `Waystone`, `Portal` and `SwordPickup`, of the types Main casts them to (`main.gd:95-97`, `:117-120`, `:264`, `:281`); **LW2** the route reaches COMPLETE from the opening with 3 hearts, **with no death**, within `max_ticks`. Hits are printed, not asserted (my choice: difficulty and fairness are judged in play); **LW3** the saved `best_seconds` equals the test's own ticks ÷ 60, and the card's time line is `Time X s · Best X s · New best`; **LW4** the card's lines are exactly `Level complete`, that line, and `Press Enter to go on`, or `Press Enter to return to the title` on the last id; **LW5** Enter leads to the next id's scene, in play, with 3 hearts and no title, or after the last id to the title over Level 1 with New journey focused. Today that is 11 checks |
| — | **The walk is the real chain:** from the title, New journey, Level 1, then Enter on each card. A level that fails is followed by a fresh Main on the next id, printed as a `FIXTURE:`, so each level gets its own verdict. One process, timeout 300 s, under the scratch `HOME` inside the real-folder bracket. The save path is set with `Progress.use_path()` to an emptied `../scratch-home/save-tests/level-walk/` and printed |
| — | **What it reads.** Section 2's rows, plus Rudy's `is_on_floor()`, which this revision adds to what tests may read. It never calls a handler and never reads a member whose name starts with `_` |

### R5.4 A level session's footprint

| # | Decision |
|---|---|
| 7 | A level session adds only: one entry in `game/app/levels.gd`'s list; its own scene and art folder under `game/content/<id>/`, with its manifest and placeholders; its own `game/tests/level_routes/<id>.json`. It touches no other level's files and does not change the walk test. Section 9's rule stays: inserting a level after Level 1 changes where Level 1's card leads, so that session re-pins R13.6, R13.9, L2, `checks.gd:425`, L3 and R13.4 after a dated revision, and never deletes them. LW5 follows the list and needs no re-pin |

A level is done when LW0–LW5 pass for every id and every other suite keeps its count. `HANDOFF.md`'s section "How a level session uses the contract" gives the steps.

### R5.5 How Run 6 is done

- **6a, then 6b.** Each is approved, gated and committed on its own.
- **New files only.** No game file, test, assertion or setting changes; this extends section 8's list of what may be added, not what may change.
- **At my gate** I run mutations in a copy outside the repository. For 6b they include: the dunes without `Portal`; the dunes' route without its jump; Enter on a card replaying the level; a third list entry with no route file; the two Enter lines swapped.

---

## Revision 6 — 2026-12-15, Level 2, The Ashen Reach, before its session edits anything

**Status: accepted on 2026-12-15.** I read the draft and accepted it as written ("接受，开始做", "accept, start"), before the Level 2 session edited anything.

**Why.** Level 2 is the first level session (D6; Revision 5, R5.4). Its start rerun passed: every suite at Run 6b's counts, the walk test 11 PASS twice (Level 1 734 ticks, the dunes 481), RF1–RF4 on my save (`99dac845…389402`). Before planning, the session ran every suite on a throwaway copy outside the repository, with a stand-in `level_2` between `level_1` and `dunes` (R6.1). It found that R5.4's list of six assertions is short: 14 assertions fail outright, 2 more fail only because an earlier step reached Level 2 instead of the dunes, and one passes but no longer tests what it says. Level 2 also needs three changes outside a level session's footprint. This revision lists them all before any edit. Where it and R5.4 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-15 in the Level 2 session, from the GDD (`../assignment-8/pitch/GDD.md`, the level tables at :160 and :192, Level 2 at :200-208, the looks at :278, M-03 at :100, S-02 at :117, S-04 at :130), the pitch ledger (section 5, item 1), this folder's code and the probe in R6.1. Values marked *GDD* are the GDD's; every other value is *proposed*.

### R6.1 The probe

- **The copy:** `game/` copied to the session's scratchpad, outside the repository; `levels.gd` with `{"id": "level_2", …}` between `level_1` and `dunes`; a stand-in `content/level_2/level_2.tscn` (the dunes with no scorpions and no gap, its circle at x 4800) and a route that holds D. It ran under its own scratch `HOME`, never with the real-folder pair, through `GODOT_PROJECT=<copy> scripts/run-test.sh`.
- **What passed:** every suite but the seven below, at its count; the walk test, `RESULT PASS: 16 checks`, with `COUNTED: level_1: 734`, `level_2: 481`, `dunes: 481`.
- **What failed:** `checks.tscn` (140 PASS, 1 FAIL), `test_level_flow_pin` (L2, L3), `test_scorpion_r13_go_on` (R13.4, R13.6, R13.7, R13.8, R13.9), `test_levels_list` (LV1, LV4), `test_menu_end_card` (EC1, EC4, then an abort before EC3 and EC5), `test_menu_title` (TM6, TM7), `test_save_game_unwritable` (GU2). Each failure names Level 2's scene where the dunes were expected.
- **What passed but stops testing what it says:** WR1 (`test_save_write.gd:9`, `:24`): its fixture's "level id not in the list" is `level_2`.

### R6.2 Level 2 as it will be built

**The GDD's beats** (`GDD.md:200-208`), and what is built:

| # | GDD | Built |
|---|---|---|
| 1 | open flats with grey goblins | two grey goblins |
| 2 | the first beetle, alone on flat ground with room to jump it | one beetle |
| 3 | a sword stand before a pair of beetles | the level's one `SwordPickup`, then two beetles |
| 4 | the canyon: crumbling ledges over a pit | three crumbling ledges |
| 5 | waystone 1 | the level's one `Waystone` |
| 6 | the way down: beetles on narrow ledges, the first health pack on a crumbling detour | two narrow ledges with a beetle each; the health pack on a crumbling ledge above the first |
| 7 | the miller | dropped: no villagers (section 5, item 7) |
| 8 | waystone 2, the climb out, the circle on the rim | the circle on the far rim only |

**Not built, and why:** a second sword stand and a second waystone (Main takes one `SwordPickup` and one `Waystone`, `main.gd:95-97`, and Main is outside the footprint); the climb out (the camera follows sideways only, M-13); the horned figure, dead trees and ember flecks; SFX-BEETLE and SFX-CRUMBLE (D6: sound only if time remains). The GDD's 2–3 minutes is for the finished level; this one takes about 20 s at full speed, against Level 1's 13 s.

**The layout.** The walk line is y 840, as in Level 1 and the dunes, except where a ledge says otherwise. A ledge's x is its left end.

| Node | Where |
|---|---|
| `StartPoint` | (300, 840) |
| `Ground/West` | x 0 to 4700 |
| `Enemies/GreyGoblinA`, `GreyGoblinB` | x 1100 and 1900, patrol 400 px each |
| `Enemies/BeetleA` | x 2800, patrol 300 |
| `SwordPickup` | x 3500 |
| `Enemies/BeetleB`, `BeetleC` | x 3900 and 4250, patrol 250 each |
| `Hazards/LedgeA`, `LedgeB`, `LedgeC` (crumbling) | x 4880, 5240, 5600; walk lines 840, 780, 840; the pit below |
| `Ground/Middle` | x 5960 to 6900 |
| `Waystone` | x 6200 |
| `Ground/NarrowA`, `Enemies/BeetleD` | x 7100 to 7548; the beetle at 7160, patrol 328 |
| `Hazards/LedgeD` (crumbling, the detour) | x 7300, walk line 620 |
| `Enemies/HealthPack` | (7396, 620), on LedgeD |
| `Ground/NarrowB`, `Enemies/BeetleE` | x 7748 to 8196; the beetle at 7808, patrol 328 |
| `Ground/East` | x 8396 to 9400 |
| `Portal` | x 9000 |
| `Bounds/Right` | x 9400 |

The route may need a jump moved, never a node: a layout change needs a dated amendment, since the tests' expected positions come from this table.

**The things:**

| Thing | Rule |
|---|---|
| Grey goblin | Level 1's goblin with its own frames. Its script extends `Goblin`, which does not change, and replaces only `_show_frame()`. So it patrols at 100 px/s, a stomp defeats it, any other touch is a hit, and one cut defeats it, all as the goblin's |
| Beetle (thorn-back ash beetle) | Its script extends `Goblin` and replaces `_touch()` and `_show_frame()`. It crawls at **60 px/s** between its start and its start + patrol distance, and turns at each end. The layout sets each span inside its ledge or spot, so it never walks off: the GDD's "turns at ledges", by placement, not by sensing the edge. Box **96 × 56 px**. **Landing on it is a hit, like any touch** (M-03 *GDD*): it is never stomped, and no stomp sound plays. **One sword cut defeats it** (S-04 *GDD*), through Rudy's `_swing()`, which already defeats every `Goblin` (`rudy.gd:254-255`). Main's `reset()` brings it back, as a goblin |
| Crumbling ledge | A platform 192 × 32 px, one-way: Rudy can jump up through it and land on it. States SOLID, TOUCHED, CRACKED, FALLEN. **TOUCHED** starts on the first tick Rudy stands on it (on the floor, his soles on its top). **CRACKED** 36 ticks later (0.6 s *GDD*): the cracked frame and a small shake. **FALLEN** 24 ticks after that (1.0 s after the touch *GDD*): no collision, and its art drops away. **SOLID** again 180 ticks after it fell (3 s *GDD*, read as 3 s after the fall), or on the first tick after that when Rudy is not inside it. Once started, a cycle runs on whether or not he stays. A death does not reset it; it recovers on its own. `state` is read-only (its setter pushes an error), with `ticks_in_state` |
| Health pack | Under `Enemies`, because Main calls `reset()` on that node's children after every death (`main.gd:264-265`), and M-10 *GDD* says every pickup is back after one. On Rudy's touch, while he can be touched: with fewer than 3 hearts, he gets one heart back through `heal()` (X1), and the pack is taken, hidden, with one `pickup` sound; with 3 hearts, nothing happens and it stays (S-02 *GDD*). `reset()` puts it back, not taken |

**Art** (`game/content/level_2/art/placeholders.json`, made by `tools/make_placeholders.py`; each name is the real image's):

| Name | Kind, shape | Texture px | Density | Origin | Like (R5.1), or why not |
|---|---|---|---|---|---|
| `ENV-ASHEN-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | `endcard.jpg`'s size; a still layer behind the play, as the dunes' sky colour, so it needs no scrolling width |
| `ENV-ASH-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the ground tile, 448 wide (R5.2); origin at the walk line, 97 game px below its top as in Level 1 |
| `ENV-CRUMBLE-LEDGE`, `ENV-CRUMBLE-LEDGE-CRACKED` | ENV, rect | 384 × 128 | 2 | 0, 16 | no Level 1 piece is like it: the ledge is 192 px wide, with 8 px of crust above its walk line |
| `ENEMY-GOBLIN-GREY-WALK-A`, `-WALK-B`, `-SQUASH` | ENEMY, capsule | 358 × 282 | 2 | 179, 269 | the goblin's frames, the same origin |
| `ENEMY-BEETLE-WALK-A`, `-WALK-B`, `-DEFEAT` | ENEMY, ellipse | 256 × 160 | 2 | 128, 152 | lower and wider than the goblin, around its 96 × 56 box |
| `PROP-HEALTH-PACK` | PROP, capsule | 184 × 186 | 2 | 92, 93 | the pickup's size; origin in the middle |

Mipmaps are on for every row but `ENV-ASHEN-SKY` (R5.2).

### R6.3 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X1 | `game/content/rudy/rudy.gd` gains one public method, `heal() -> bool`: while he can be touched and has fewer than `max_hearts`, one heart back, `hearts_changed` emitted, and true; otherwise nothing, and false | Rudy's hearts have one writer, `rudy.gd` (`CLAUDE.md`, "One authority"), and it has no way to add a heart. Nothing else in the file changes: no movement, mode, clip, constant or existing method. This is section 8's one exception to "Rudy's script must not change". The Rudy suites must keep their counts |
| X2 | A new test, `game/tests/test_level_2.tscn` and `.gd` (R6.4) | The walk test shows only that the level can be crossed. The rules in R6.2 need checks of their own |
| X3 | The re-pins in R6.5, in eight test files, and three constants and one helper added to `game/tests/scorpion_rule_test.gd`: `LEVEL_2`, `LEVEL_2_START` (300, 840), `NEAR_PORTAL_2` (8700, 840), `level_2_fresh()` | Inserting Level 2 changes where Level 1's card, `go_on` and Continue lead |

Nothing else outside the footprint changes: not Main, the HUD, the goblin, the scorpion, the dunes, the save module, the walk test, `tools/`, `game/shaders/`, the wrapper or `teach/`.

### R6.4 What the tests read, and `test_level_2`'s checks

**Section 2's table gains a row:**

| What | Tests read | Tests never |
|---|---|---|
| Level 2's things | a grey goblin's or beetle's `dead`, `facing`, `visible` and position, and its `Art` sprite's texture path; a ledge's `state` and `ticks_in_state`; the health pack's `taken` and `visible`; Rudy's hearts, gear, mode, position, `velocity.y` and `is_on_floor()`; `Sfx` counts | call `_touch()`, `defeat()`, `heal()`, `reset()` or any handler; set a ledge's `state`; read a member whose name starts with `_` |

**`test_level_2`** runs the real Main on Level 2 at 60 fps, as the scorpion rule tests do (it extends `scorpion_rule_test.gd`), drives Rudy only with key events carrying both codes, and prints every placement of Rudy as a `FIXTURE:`. It runs in the scratch form inside the bracket. Expected values come from R6.2, never from the scripts' constants.

| ID | Checks |
|---|---|
| GG1 | Rudy falling onto a grey goblin defeats it: `dead`, one more `stomp` sound, hearts still 3, and he rises (`velocity.y` < 0) within 2 ticks |
| GG2 | A grey goblin walking into Rudy from the side costs a heart (3 → 2), one more `hurt` sound; it is not defeated |
| GG3 | With the sword, one cut defeats a grey goblin |
| GG4 | A grey goblin shows its own frames: its `Art` texture is `ENEMY-GOBLIN-GREY-WALK-A` or `-WALK-B` under `res://content/level_2/art/` while it walks, and `-SQUASH` once defeated |
| BT1 | Rudy falling onto a beetle, with no gear, is hit: hearts 3 → 2, mode HURT, one more `hurt` sound, no `stomp` sound; the beetle is not defeated |
| BT2 | With the sword, one cut defeats a beetle; its texture is then `ENEMY-BEETLE-DEFEAT` |
| BT3 | BeetleD moves exactly 1 px per tick (60 px/s), turns at 7160 and 7488 and never passes them, so its 96 px box stays on NarrowA (7100–7548), over 400 ticks |
| CL1 | A ledge nobody touches stays SOLID (LedgeA, 300 ticks with Rudy at the start) |
| CL2 | Rudy placed above LedgeA, with no input, lands on it; TOUCHED starts within 1 tick of his landing; CRACKED exactly 36 ticks after TOUCHED; FALLEN exactly 24 ticks after CRACKED |
| CL3 | When it falls, Rudy standing on it falls too: off the floor within 2 ticks, and 10 px below its walk line within 10 ticks |
| CL4 | SOLID exactly 180 ticks after FALLEN, and solid again: Rudy placed above it lands on it at its walk line |
| HP1 | At 3 hearts, touching the pack changes nothing: hearts 3, not taken, visible, no `pickup` sound |
| HP2 | At 2 hearts (after a fall), touching it gives one back: hearts 3, taken, hidden, one `pickup` sound |
| HP3 | After a death, it is back: not taken, visible |

That is 14 checks. **Mutations**, run by the session in a copy outside the repository, each of which must make its check fail: the beetle keeps the goblin's `_touch()` (BT1); the ledge falls at 48 ticks (CL2); `heal()` ignores the 3-heart limit (HP1); the grey goblin keeps the goblin's frames (GG4); the pack sits outside `Enemies` (HP3); the beetle crawls at 100 px/s (BT3).

### R6.5 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. Where an old assertion also checked that the level it reached arrived fresh (four BURIED scorpions), its re-pin checks Level 2's counterpart, `level_2_fresh()`: every grey goblin and beetle alive and visible, no more than 20 px right of its start in R6.2 (each walks right from its start, and the check runs within a few ticks of arrival), and the health pack at (7396, 620), not taken and visible. The four BURIED scorpions are still checked where the dunes are reached, now from Level 2's card.

**Re-pinned** (the expected behaviour changes, because Level 2 now follows Level 1):

| Where | Now | After |
|---|---|---|
| `checks.gd:425` (the tap; the check at `:430`) | Enter on Level 1's card: one restart request, and `Main.level_path` is the dunes' scene | the same, with `Main.level_path` Level 2's scene |
| L3 (`test_level_flow_pin.gd:122`) | Enter on Level 1's card goes on to the dunes: a new Main, in play, no title, 3 hearts, no gear | the same, to Level 2 |
| L2 (`:152`) | a fresh press of D on Level 1's card goes on to the desert stretch, in play | the same, to Level 2 |
| R13.4 (`test_scorpion_r13_go_on.gd:112`) | Enter on Level 1's card goes on to the dunes, arriving as `go_on` does: in play, at (300, 840), 3 hearts, no gear, four BURIED scorpions | Enter goes on to Level 2, arriving as `go_on` does: in play, at `LEVEL_2_START`, 3 hearts, no gear, and `level_2_fresh()` |
| R13.6 (`:161`, via `_check_arrival` `:232`) | → on Level 1's card starts the stretch: in play, at its start, 3 hearts, no gear | the same, to Level 2 |
| R13.8 (`:212`, via `:232`) | D on Level 1's card starts the stretch, as R13.6 | the same, to Level 2 |
| R13.9 (`:171`) | `go_on`'s stretch has its four scorpions, each BURIED at its place | unchanged expected value, reached as a player reaches the dunes now: after R13.6, a fixture carries Rudy to `NEAR_PORTAL_2`, D held to the circle, then Enter on Level 2's card |
| LV1 (`test_levels_list.gd:19`) | the list is `level_1`, `dunes` | `level_1`, `level_2`, `dunes` |
| LV4 (`:25`) | after `""` and Level 1 comes the dunes; after the dunes, nothing | after `""` and Level 1 comes Level 2; after Level 2, the dunes; after the dunes, nothing |
| EC1 (`test_menu_end_card.gd:105`) | Enter on Level 1's card goes on to the dunes: in play, no title, 3 hearts, no gear, four BURIED scorpions | to Level 2: in play, no title, 3 hearts, no gear, and `level_2_fresh()` |
| EC5 (`:166`) | → on Level 1's card goes on to the dunes, in play | the same, to Level 2 |
| TM6 (`test_menu_title.gd:95`) | with only Level 1 completed, Continue runs the dunes, with every scorpion BURIED | Continue runs Level 2, the first level with no best time, and `level_2_fresh()` |
| TM7 (`:98`, `:101`) | with every level completed (fixture `level_1`, `dunes`), Continue runs the last level, the dunes | the fixture's "every level" becomes `level_1`, `level_2`, `dunes`; the expected value, the dunes with every scorpion BURIED, is unchanged |
| GU2 (`test_save_game_unwritable.gd:36`) | after a failed save, Enter on the card goes on to the dunes, in play | the same, to Level 2 |

**Follows** (fails only because an earlier step reached Level 2; passes again, its expected value unchanged, once that step does):

| Where | Fails how | What changes |
|---|---|---|
| R13.7 (`test_scorpion_r13_go_on.gd:186`) | its fixture puts Rudy at the dunes' `NEAR_PORTAL_DUNES` while the level is Level 2 | nothing in the check: it runs in the dunes again, reached as R13.9 says |
| EC4 (`test_menu_end_card.gd:128`), and EC3 and EC5 after it | the same fixture, on Level 2; the abort then stops the test | before EC4, a fixture carries Rudy to `NEAR_PORTAL_2` and to Level 2's card, the tick count is reset, and Enter goes on to the dunes |

**A fixture that stops testing what it says:** WR1's level id "not in the list" (`test_save_write.gd:9`, `:24-25`) is `level_2`, which is now in the list. It becomes `level_9`, the id the other tests already use for a level not in the list (LV2, WR6, TM9). Its expected values, kept unchanged and written back, three entries, are unchanged.

**Still passing, as the probe showed:** LW0–LW5, which follow the list (16 checks with three levels); LV2, LV3; TM5, TM8, TM9; EC2, EC3, EC6.1–EC6.4 once EC4 runs; L1, L4, L5; R13.1–R13.3, R13.5; R14; every save test but WR1's fixture; every earlier layer.

### R6.6 How the session goes

1. This revision is added to the brief, as accepted.
2. Level 2: the list entry, the art, the scenes and scripts, `heal()`, the route. **Gate:** every suite runs; exactly the rows of R6.5's "Re-pinned" and "Follows" fail, each as its row says; the walk test passes 16 twice, with the same `COUNTED:` lines. Anything else stops the work until I decide.
3. `test_level_2` and its mutations.
4. The re-pin, exactly R6.5's rows.
5. The final rerun, as the start's, inside the bracket, and `HANDOFF.md`.

Then I play the level by hand. Commits are mine.

---

## Revision 7 — 2026-12-16, stand-in art drawn in code, before the Level 2 session edits anything

**Status: accepted on 2026-12-16.** I read the draft, with Claude's mock screen and contact sheet of the eleven stand-ins, and accepted it as written ("接受，开始做", "accept, start"), before the Level 2 session drew any stand-in in the repository.

**Why.** I played Level 2 after its session's final rerun (Revision 6). The grey labelled placeholders gave me no feel of play. What I meant by D6's "placeholder art made by code" is images drawn by code that look like the GDD's characters and places, which my generated images replace later, and that for every level. R5.2's decision 3, one grey striped style for every placeholder, was Claude's proposal, and I accepted it; it narrowed D6. This revision changes it for every level session from Level 2 on. Where it and R5.2 or R5.4 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-16 in the Level 2 session. The looks in R7.2 follow the image prompts for Level 2 (`art-prompts/level_2.md`, commit `17f39aeb` on branch `claude/xenodochial-jones-9928e8`, not merged), which follow the GDD (`../assignment-8/pitch/GDD.md:200`, `:130`, `:278`). Before drafting, Claude drew all eleven in a throwaway prototype outside the repository and composed a mock game screen from them at game scale, with Rudy's idle frame for scale (R7.1).

### R7.1 The prototype

- **Where:** the Level 2 session's scratchpad, outside the repository. It read Level 1's goblin frames, Rudy's idle frame and the HUD's heart from `game/`, and wrote nothing there.
- **What it showed:** every image at its manifest size and in RGBA; a mock screen in which the grey goblin, the beetle, the ledges and the health pack all read clearly against the pale ash ground and sky. Copies of the mock screen and the contact sheet are beside this draft in the notes folder.
- **Time:** about 5 s for all eleven, after Claude limited each shading step to its part's bounding box (the first version took 88 s on the ground tile alone).
- **Fixed in the prototype:** a blur on transparent pixels drew dark rims around the sun and the far ridges; blurring with premultiplied alpha removed them.

### R7.2 Level 2's stand-ins

Each has its manifest row's name, texture size and origin (R6.2), so no scene changes. "Drawn" means built from shapes with Pillow: flat base colours, one flat shadow tone, a dark-brown outline (`#3A2A24`), supersampled 4× and scaled down.

| Name | How | Look |
|---|---|---|
| `ENV-ASHEN-SKY` | drawn | pale overcast haze; a pale sun upper right; two faint layers of flat-topped mesas; three small pale dead trees; sparse ember flecks above the band behind Rudy (y 600–840), which stays pale and calm; fine grain. Opaque. No figure (the horned figure is not built) |
| `ENV-ASH-GROUND-TILE` | drawn | a pale ash crust with a straight top edge at the walk line (row 194); low drifts, pebbles and two charred twigs above it, none higher than row 146; grey-brown rock below, darkening to about 60 %, with embedded stones, dark fissures and ember flecks. Seamless at 448 px: every feature near an edge is drawn again one tile to the left and right |
| `ENV-CRUMBLE-LEDGE` | drawn | a slab of the same rock, its top level at row 16 across the full 384 px; a thin ash crust; solid to row 80; ragged hanging chunks below, to row 118 at most; hairline cracks |
| `ENV-CRUMBLE-LEDGE-CRACKED` | drawn | the same slab, the same bytes underneath, with three deep jagged cracks, each with an ember line inside, and crumbs falling below |
| `ENEMY-GOBLIN-GREY-WALK-A`, `-WALK-B`, `-SQUASH` | recoloured | Level 1's goblin frames (`game/content/goblin/frames/`), pixel by pixel: green skin to ash grey with a faint cool tint, the brown tunic and rope to soot charcoal, the outline kept. The same pose, canvas and anchor, so the frames line up with the goblin's code exactly. The image prompts give this as their own fallback |
| `ENEMY-BEETLE-WALK-A`, `-WALK-B` | drawn | a low, wide charcoal shell dusted with ash; five thorns standing up along the back with ember tips (the "do not stomp" tell, by shape, not only colour, GDD:295); two ember seams; a small head with mandibles; six short legs. WALK-B swaps the legs' step; the shell and thorns do not move. Feet on row 152 |
| `ENEMY-BEETLE-DEFEAT` | drawn | collapsed flat, legs splayed, thorns drooping back, eye shut, a pale sword crack across the shell; lowest point on row 152, no wider than 240 px |
| `PROP-HEALTH-PACK` | drawn | a round red flask (the heart's red, `#C84034`, read from `UI-HEART-FULL.png`), corked, with a linen strip at the neck and a linen label with a red heart; a faint warm glow, at least 12 px inside the canvas |

### R7.3 The decisions

| # | Decision |
|---|---|
| 8 | **A stand-in for every row.** From Level 2 on, each manifest row gets a stand-in drawn in code: a PNG with the row's name, texture size and origin, in RGBA, that looks like what the row is, from the GDD and the level's image prompts where they exist. The grey placeholder stays the first step (the manifest, `tools/make_placeholders.py`, the `.import` files with mipmaps, R5.2), and the stand-in is drawn over it. R5.2's decisions 1, 2 and 4 stand. Decision 3's grey style now describes only that first step: a level no longer ships with it |
| 9 | **The tool.** A new shared driver, `tools/draw_stand_ins.py`, and one module per level, `tools/stand_ins/<level_id>.py`, which holds one drawing function per manifest row and nothing else. Both are outside `game/`, so they never ship. `tools/make_placeholders.py` does not change: the driver imports its manifest reading, its validation and its PNG writing (no metadata, only `IHDR`, `IDAT` and `IEND`). Python 3 with Pillow, as R5.1 |
| 10 | **It never overwrites my image.** The driver writes a row's file only when the file is that row's grey placeholder (the same bytes `make_placeholders.py` renders) or the stand-in the driver last wrote, recorded by name and SHA-256 in `game/content/<level_id>/art/stand_ins.json`. Anything else is my real image: it is reported `replaced, kept` and never touched. Every row is validated, and every drawing is checked for size and mode, before any file is written |
| 11 | **`--check` says which is which.** `python3 tools/draw_stand_ins.py --check <level_id>` reports each row as `stand-in`, `placeholder`, `replaced` (my image, a PNG in RGBA at the right size) or `FAIL`, naming the problem, and exits 1 on any `FAIL`. `make_placeholders.py --check` still passes every row, but it reports a stand-in as `replaced`, so it can no longer tell a stand-in from my image. The image prompts file's checking section, which says `replaced` means a real image, needs a line pointing at this check; that file is not on this branch, so the change is left to the prompts session or the main session |
| 12 | **The same bytes for the same code**, promised only with the same Pillow and zlib versions, which the driver prints with each file's name, size and SHA-256. Randomness comes only from `random.Random` with a fixed seed per drawing |
| 13 | **Disclosure.** The stand-ins are drawn by Claude's code; the grey goblin's are recoloured from my Level 1 goblin frames. When the project is submitted, the README and `SOURCES` list which files are still stand-ins, from `--check`. A film that shows a stand-in says so on screen |

**The self-test**, `python3 -I tools/draw_stand_ins.py --self-test`, writes only under `../scratch-home/stand-in-selftest/`, refuses any output folder inside `assignment-10/`, and shows:
- two renders of every Level 2 drawing give the same bytes;
- a grey placeholder is replaced by its stand-in, and `--check` then says `stand-in`;
- a rerun over its own stand-in writes it again, unchanged;
- a different RGBA PNG of the right size, standing for my image, survives a rerun as `replaced, kept`, and `--check` says `replaced`;
- a module missing a row's function, or with a function for a name not in the manifest, is refused, naming it, and nothing is written;
- a drawing of the wrong size, or in RGB, is refused, naming it, and nothing is written;
- every file under `game/` is unchanged.

### R7.4 A level session's footprint

R5.4's decision 7 gains two files per level: `tools/stand_ins/<level_id>.py` and `game/content/<level_id>/art/stand_ins.json`. The driver `tools/draw_stand_ins.py` is shared by every level session, as `tools/make_placeholders.py` is: after this session, a change to it needs a dated revision first. For Level 2 the driver is new, so this revision adds it to R6.3 as **X4**.

### R7.5 What does not change

- No scene, script, test or assertion changes; names, sizes and origins stay as R6.2 has them. GG4 and BT2 read texture paths, which do not change. The walk test and `test_level_2` do not read pixels.
- The `.import` files are expected to stay as they are, uids included. That a replaced image keeps its `.import` file and uid is still unconfirmed in `CLAUDE.md`; this session checks it with `git diff` after the import.
- Level 1, the dunes and their art.

### R7.6 How the session goes

1. This revision is added to the brief, as accepted.
2. The driver and `tools/stand_ins/level_2.py`, from the prototype; the self-test passes.
3. Level 2's stand-ins drawn; `--check` reports 11 `stand-in`; `make_placeholders.py --check` exits 0; one import; `git diff` shows no `.import` change.
4. A mock screen made from the stand-ins, kept under `logs/`, for me to look at before playing.
5. Every suite rerun inside the real-folder bracket, at the final rerun's counts; the walk test twice, with the same `COUNTED:` lines.
6. `HANDOFF.md` updated: the stand-ins' SHA-256s, the new tool and its commands, what a later level session does. `CLAUDE.md` is left to the main session.

Then I play the level again. Commits are mine.

---

## Revision 8 — 2026-12-17, the health pack answers a touch at full hearts, before the Level 2 session edits anything

**Status: accepted on 2026-12-17.** I read the draft and accepted it as written ("接受，开始做", "accept, start"), before the Level 2 session changed anything for it.

**Why.** I played Level 2 with its stand-ins (Revision 7). I touched the health pack, nothing happened, and I reported it as a bug: "我喝不了，没有办法交互". The session reproduced both cases in a copy outside the repository, through the real Main:
- with 2 hearts, after BeetleD's hit, a jump into the flask from NarrowA took it: hearts 2 → 3, the pack hidden, one `pickup` sound;
- with 3 hearts, the same jump reached the flask's circle on the jump's fifth tick, and nothing happened.

So the pack works as R6.2 and S-02 *GDD* say: "a health pack restores one, and does nothing at full health". What is missing is any sign of why: at full hearts a player cannot tell "not now" from "broken". Of the three ways the session offered, I chose "满血时给提示" ("show a hint at full hearts"). The rule stays: at full hearts the pack is not taken and gives nothing. Only what the player sees changes. Where this revision and R6.2 or R6.4 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-17 in the Level 2 session, from my report, its reproduction, `game/content/level_2/health_pack.gd` and `.tscn`, and the HUD's label style (`game/ui/hud.tscn`). The choice is mine; every value below is *proposed*.

### R8.1 The rule, replacing R6.2's "with 3 hearts, nothing happens and it stays"

| Case | What happens |
|---|---|
| A **new touch** at full hearts: Rudy can be touched, his body overlaps the pack's circle on this tick, and it did not on the tick before | The pack stays: not taken, no heart, no `pickup` sound. **The flask shakes:** its `Art` moves side to side, never more than 6 px from its place, for 18 ticks (0.3 s), and is back at x 0 on the 18th. **A line appears above it:** a `Label` named `FullHint`, child of the pack, reading `Hearts full`, in the HUD's style (cream `Color(1, 0.96, 0.86)`, dark-brown outline `Color(0.16, 0.06, 0.05)`, size 28, outline 10), centred about 90 px above the flask's top. It rises 24 px and fades out over its life, and is hidden exactly 60 ticks (1.0 s) after it appeared |
| Rudy **stays** in the circle | Nothing more: the shake and the line run once per touch, not again on every tick of contact |
| Rudy **leaves and comes back** at full hearts | A new touch: both run again from the start |
| A touch with **fewer than 3 hearts** | As R6.2: one heart back through `heal()`, the pack taken and hidden, one `pickup` sound. No shake, no line |
| The pack is **taken**, or **`reset()`** runs (after a death) | The line is hidden, the shake stopped, `Art` back at x 0, and the pack forgets the last touch |

- "Full hearts" is read as `rudy.hearts >= rudy.max_hearts`, before `heal()` is called. `heal()` and `rudy.gd` do not change.
- Every count runs in `_physics_process`, so a test at 60 fps measures it exactly. The flask's bob stays in `_process` and moves only `Art`'s y; the shake moves only its x.
- No new sound (D6), no new art, no new input. The text is a `Label`, never `draw_string` (as M7 asks of menu text).

### R8.2 What the tests read

R6.4's row "Level 2's things" gains: the health pack's `FullHint` Label's `visible` and `text`, and its `Art` sprite's `position.x`. It still never calls `reset()` or any handler, and never reads a member whose name starts with `_`.

### R8.3 `test_level_2`'s new checks

HP1–HP3 do not change. HP1 still holds as written: it measures hearts, `taken`, `visible` and the `pickup` count, none of which the hint changes. Three checks are added, so `test_level_2` has 17. Expected values come from R8.1, never from the script's constants.

| ID | Checks |
|---|---|
| HP4 | At 3 hearts, Rudy placed in the pack's circle (`PACK_TOUCH`, standing on LedgeD): `FullHint` becomes visible within 2 ticks, reading `Hearts full`; it stays visible for exactly 60 ticks, although he is still in the circle for nearly all of them; `Art`'s x leaves 0, never passes 6 px either way, and is back at 0 within 18 ticks of the line appearing; all the while hearts 3, not taken, visible, no `pickup` sound |
| HP5 | At 2 hearts (after a fall), the touch that takes the pack never shows the line: `FullHint` is not visible on any tick from the placement to 10 ticks after it is taken; hearts 3, taken |
| HP6 | At 3 hearts, after the line from HP4's touch is gone, Rudy placed away from the pack for 5 ticks and then in its circle again: the line shows again within 2 ticks |

**Mutations**, run by the session in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| m7 | the line never shows | HP4 |
| m8 | "full hearts" read as `hearts >= max_hearts - 1`, so at 2 hearts the line shows and nothing heals | HP5 |
| m9 | the line restarts on every tick of contact | HP4 |
| m10 | the line shows only on the first touch since the level started (never re-armed) | HP6 |
| m11 | the line never hides | HP4 |
| m12 | the flask does not shake | HP4 |

### R8.4 A level session's footprint

Only three files change, all Level 2's own: `game/content/level_2/health_pack.gd`, `game/content/level_2/health_pack.tscn` (one `Label`, `FullHint`) and `game/tests/test_level_2.gd`.

Nothing else changes: not `rudy.gd`, Main, the HUD, the walk test or its route, any other test or assertion, the art or `tools/`.
- The walk test does not read the pack. If its route's jump past LedgeD at x 7420 grazes the circle at 3 hearts, the line shows there and changes nothing it measures.
- `level_2_fresh()` reads the pack's position, `taken` and `visible`, which do not change.

### R8.5 How the session goes

1. This revision is added to the brief, as accepted.
2. The rule in `health_pack.gd` and `FullHint` in `health_pack.tscn`; one import; `git status` shows no file but these two changed.
3. HP4–HP6 in `test_level_2`, then mutations m7–m12 in a copy outside the repository.
4. Every suite rerun inside the real-folder bracket at the last rerun's counts, `test_level_2` at 17; the walk test twice, with the same `COUNTED:` lines (Level 1 734, Level 2 931, the dunes 481).
5. `HANDOFF.md` updated.

Then I play the level again: the line's look and timing are judged in play, as the tests cannot judge them. Commits are mine.

---

## Revision 9 — 2026-12-17, Level 3's Giant Wood half, before its session edits anything

**Status: accepted on 2026-12-17.** I read the draft, with Claude's layout sketch (`logs/level3-probe/giant_wood_layout.png`, not committed), and accepted it as written, with Claude's recommendation for each of G1–G4 ("接受，开始做", "accept, start"), before the Level 3 session edited anything.

**Why.** Level 3's Giant Wood half, id `giant_wood`, is the second level session (D6; Revision 5, R5.4; Revision 7, R7.4). Its start rerun passed: every suite at the counts of `HANDOFF.md`'s "The final rerun, after Revision 8", the walk test 16 PASS twice (Level 1 734, Level 2 931, the dunes 481), RF1–RF4 on my save (`99dac845…389402`). Before planning, the session ran every suite on a throwaway copy with a stand-in `giant_wood` between `level_2` and `dunes` (R9.1), as `HANDOFF.md`'s "What Level 2 learned" says. It confirmed that list's prediction. It also probed, outside the repository, how vine planks and quicksand can move Rudy without a change to `rudy.gd`. This revision lists the level, every change outside the footprint and every re-pin before any edit. Where it and R5.4 or R7.4 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-17 in the Level 3 session, from:
- the GDD (`../assignment-8/pitch/GDD.md`): the level tables at :161 and :193, Level 3 at :210-212, the looks at :279 and :290, S-04 at :125-131, M-02 at :99, M-05 at :102, M-10 at :107, the tells at :295, SFX-SPORE at :345, F-03 at :378;
- the pitch ledger (section 5, items 2, 6 and 7);
- this folder's code, and the two probes in R9.1.

Values marked *GDD* are the GDD's; every other value is *proposed*. Decisions G1–G4 (R9.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R9.1 The probes

**The suites.**
- **The copy:** this folder's `game/`, `scripts/` and `tools/`, copied to the session's scratchpad, outside the repository. `levels.gd` gained `{"id": "giant_wood", …}` between `level_2` and `dunes`. The stand-in `content/giant_wood/giant_wood.tscn` has one flat ground from 0 to 6400, the sword at 2000, the waystone at 2300, its circle at 6000 (not the dunes' 4800, so that no fixture reaches it by chance) and `Bounds/Right` at 6400. Under `Enemies` it has two things that are not scorpions, as "What Level 2 learned" asks: Level 1's goblin and Level 2's health pack, both at y 400, out of Rudy's way. Its route holds D. Everything ran under the copy's own scratch `HOME`, through the copy's own wrapper, never with the real-folder pair.
- **What passed:** every suite but the four below, at its count, frame counts included. The audit's digest is unchanged (`3793a39b…`). The walk test gave `RESULT PASS: 21 checks, 0 failed, 3345 frames` twice, with the same `COUNTED:` lines: `level_1: 734`, `level_2: 931`, `giant_wood: 610`, `dunes: 481`.
- **What failed:**

  | Suite | Result | How |
  |---|---|---|
  | `test_levels_list` | 5 checks, 2 failed | LV1 (`["level_1", "level_2", "giant_wood", "dunes"]`) and LV4 (`level_2.tscn -> res://content/giant_wood/giant_wood.tscn`) |
  | `test_menu_title` | 9 checks, 1 failed | TM7: with its fixture's "every level" (`level_1`, `level_2`, `dunes`), Continue ran `giant_wood`, the first level with no best time |
  | `test_scorpion_r13_go_on` | 6 checks, then an abort | after R13.6: `setup: Enter on Level 2's card did not go on to the stretch (level res://content/giant_wood/giant_wood.tscn)`. R13.9, R13.7 and R13.8 did not run |
  | `test_menu_end_card` | 2 checks, then an abort | after EC1, EC4's fixture went through Level 2's card to Giant Wood, then placed Rudy at the dunes' `NEAR_PORTAL_DUNES` (4500) there: `setup: Rudy did not reach the dunes's circle (at (5596.686, 840.0))`. EC4, EC3, EC5 and EC6.1–EC6.4 did not run |

- **No error line:** no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` anywhere. The goblin and the pack under `Enemies` tripped no helper, because Level 2's re-pins read scorpions only on the dunes and Level 2's things only on Level 2.
- **Nothing passes that stops testing what it says.** Checked by reading: LV2 and LV3 name `level_1`, `dunes` and `level_9`; TM8 (only the dunes completed) still runs Level 1; WR1's id not in the list is `level_9`; `checks.gd:430`, L2, L3, R13.4, R13.6, R13.8, EC1, EC5, TM6 and GU2 lead from Level 1's card to Level 2, which does not change.
- **`HANDOFF.md`'s prediction holds:** R13.9 and EC4's fixture, LV1, LV4 and TM7's fixture, with the walk test at 21 checks. Two precisions: R13.7 and R13.8 follow R13.9's abort, and EC3, EC5 and EC6.1–EC6.4 follow EC4's.

**How things move Rudy** (G2, G3). A probe scene in the same copy, run through the real Main with `rudy.gd` and `rudy.tscn` unchanged:
- **A plank** hung from vines: an `AnimatableBody2D` 160 × 24 px, one-way, kept level, its position set each physics tick to a 260 px pendulum swinging 25° with a 180-tick period. Rudy placed on it, with no input, for 400 ticks: on the floor every tick, his x minus the plank's x never changed (0.00 px), his soles on its top (0.00 px). The plank's top speed was 256 px/s. Godot's `CharacterBody2D` carries a body standing on a moving floor by itself, in `move_and_slide()`.
- **Jumping off it** at its fastest, with no direction key: his `velocity.x` was −256 px/s on the jump's first tick (the engine adds the floor's velocity when a body leaves it, its default `platform_on_leave`), −162, −69, then 0 on the fourth tick, by his own 5600 px/s² acceleration. That moved him about 4 px. The rest of the jump was his own.
- **A sinking floor:** an `AnimatableBody2D` that moves down 2/3 px a tick (40 px/s) while he stands on it. He stayed on the floor and went down with it, his soles at its top every tick: 40.0 px after 60 ticks. At 120 px it turned its collision off; he fell through, as off any ledge.
- **A jump from that floor** 40 px down: he rose 278.7 px, and his highest point was 240 px above the bank. On flat ground he rose 293.9 px. So the sinking floor does not halve his jump (G2).

### R9.2 Giant Wood as it will be built

**The GDD's forest beats** (`GDD.md:210-211`), and what is built:

| # | GDD | Built |
|---|---|---|
| 1 | the first mushroom faces a wall, so its swell and spore are seen from safety | Mushroom A stands just past a fallen log. It aims at Rudy, and its spores burst on the log, so he sees the swell and the puff from behind it. On the log's top he is above the spores' line |
| 2 | a mushroom ahead of Rudy, whose spores the shield blocks (blocking is new here) | Mushroom B on open ground, after the sword. There is no shield (G1) |
| 3 | swaying vine planks: pendulums with a 3 s period and a 25° swing *GDD* | Planks A and B across a chasm (G3). A fall costs a heart |
| 4 | the shepherd girl, high in the canopy, reached by vines past a mushroom | Plank C swings up to a canopy branch guarded by Mushroom C. The branch holds the level's health pack in her place (G4) |
| 5 | waystone 1 at the forest's edge | the level's one `Waystone`, where the forest ends |
| 6 | the desert's quicksand pits: Rudy sinks at 40 px/s and jumps only half as high *GDD* | two quicksand pits on the first sand past the waystone, then the circle (G2) |

**My decisions** (Claude's recommendation, which I chose, first in each row):

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| G1 | **Spores without the shield.** The GDD's answer to a spore is the block (M-05), which the ledger dropped (item 6) | Dodge or remove: a spore flies level at chest height, slowly enough to **jump over**; or **stomp** the mushroom, or **cut** it once (S-04 *GDD*: stomp yes, sword 1). Spores burst on walls and **cannot be cut** (*GDD*). The tell is the cap's 0.5 s swell, so the player times a jump or a dash against it | (b) build the shield block: a new Rudy state with edge tests, which the ledger dropped and section 8 forbids; (c) spores that drift down onto him, which a jump could not answer |
| G2 | **Quicksand.** The dunes do not change (section 9), and how Rudy moves must not change (section 8) | **In `giant_wood`, at the forest's edge, with no change to `rudy.gd`:** the sand under him sinks at 40 px/s *GDD* and carries him down (R9.1); at 120 px, after 3 s, it swallows him, which is a fall (M-10 *GDD*: sinking all the way into quicksand counts as a fall). His jump stays full: the deeper he is, the higher the bank above him, but he can jump out until it swallows him. The GDD's "jumps only half as high" is **not built** | (b) the GDD's rule exactly, by a dated exception X7 to `rudy.gd`: a public jump scale that the sand sets while he stands in it. It changes how he jumps, gives his movement a second writer, and every Rudy suite would have to show it changes nothing else. Claude does not recommend it; (c) drop quicksand: the level ends at the waystone, about 3500 px shorter |
| G3 | **The swaying vine planks** | **Level planks that the engine carries him on:** each is an `AnimatableBody2D` set to its pendulum position every physics tick, kept level, one-way. His own `move_and_slide()` rides it (R9.1: 0.00 px of drift). Jumping off adds the plank's velocity for at most 3 ticks, about 4 px, by Godot's default. `rudy.gd` and `rudy.tscn` do not change | (b) planks that tilt with the swing: he would slide on them, which his code does not handle; (c) still planks, which drop the GDD's swing |
| G4 | **The canopy detour** with the shepherd girl gone | **Keep it, with the health pack on the branch:** F-03 lists a health pack for Level 3; the GDD put it on a dune crest, and the dunes do not change. The detour is safe to miss: the ground under plank C is solid | (b) drop the detour, plank C and Mushroom C, and put the pack on the ground |

**Not built, and why:**
- the shield block (ledger item 6), the shepherd girl (item 7) and "up to 4 hearts on entry" (item 7);
- a second sword stand and a second waystone: Main takes one `SwordPickup` and one `Waystone` (`main.gd:95-97`). The GDD's waystone 2 is the dunes' own;
- scorpions under ripples, quicksand and scorpions together, the dune-crest health pack and the oasis: the desert half is the dunes, unchanged (section 9);
- the half-height jump in quicksand (G2);
- SFX-SPORE and SFX-SAND (D6: new sound only if time remains). Their visual twins are built: the swell and the spore, the sinking;
- shafts of light, except in the backdrop;
- the GDD's 3 minutes, which is for the finished level. This one should take about 20 s at full speed; the route measures it.

**The layout.** The walk line is y 840, as in every level, except where a row says otherwise. A ground block's x is its left end. Every placement the tests use comes from this table; the route may move a jump, never a node, and a layout change needs a dated amendment.

| Node | Where |
|---|---|
| `StartPoint` | (300, 840) |
| `Ground/West` (forest floor) | x 0 to 3500 |
| `Ground/Log` (a fallen log) | x 1400 to 1640; its top at y 660, 180 px above the walk line |
| `Enemies/MushroomA` | x 1840, facing left at the start |
| `SwordPickup` | x 2300 |
| `Enemies/MushroomB` | x 3100, facing left at the start |
| the chasm | x 3500 to 4400, no ground |
| `Swings/PlankA` | pivot (3720, 560), vines 260 px: at rest its top at (3720, 820); phase 0 |
| `Swings/PlankB` | pivot (4180, 560): at rest its top at (4180, 820); half a period (90 ticks) behind A, so the two swing toward and away from each other |
| `Ground/Middle` (forest floor) | x 4400 to 5800 |
| `Swings/PlankC` | pivot (4620, 360): at rest its top at (4620, 620); phase 0 |
| `Ground/Branch` (one-way) | x 4780 to 5260, walk line y 420 |
| `Enemies/MushroomC` | (4980, 420), on the branch, facing left at the start |
| `Enemies/HealthPack` | (5180, 420), on the branch |
| `Waystone` | x 5600 |
| `Ground/SandA` (sand from here) | x 5800 to 6200 |
| `Hazards/QuicksandA` | x 6200 to 6720 |
| `Ground/SandB` | x 6720 to 7200 |
| `Hazards/QuicksandB` | x 7200 to 7960 |
| `Ground/SandC` | x 7960 to 9100 |
| `Portal` | x 8700; the 300 px before it are flat sand, for the tests' fixture `NEAR_PORTAL_GW` (8400, 840) |
| `Bounds/Right` | x 9100 |

Each plank sweeps 110 px either way of its pivot (260 × sin 25°) and rises 24 px at each end. The branch, 420 px above the walk line, is out of a jump's reach (294 px *GDD* M-02) from the ground and in reach from plank C. The camera stays at y 540 (`main.tscn:29`), so the branch and Mushroom C are on screen.

**The things:**

| Thing | Rule |
|---|---|
| Mushroom (`mushroom.gd`) | Its script extends `Goblin`, which does not change, and replaces `_patrol()` (it never walks), `_touch()`, `_show_frame()` and `reset()`. **Rooted.** States **IDLE**, **SWELLING**, **PUFFING**; defeated is the goblin's `dead`. `state` is read-only (its setter pushes an error), with `ticks_in_state`. **Awake** while Rudy is within 900 px of it in x. In IDLE it turns to face him. When IDLE has lasted at least 108 ticks and he is in range: **SWELLING** for exactly 30 ticks (0.5 s *GDD*; the cap swells, its tell), facing fixed; then **PUFFING** for 12 ticks, its spore leaving on PUFFING's first tick; then IDLE. So while he stays in range a spore leaves every **150 ticks** (2.5 s *GDD*). Box **72 × 104 px**. **Landing on it from above defeats it** with one stomp sound and bounces Rudy, measured from its own 104 px top (S-04 *GDD*: stomp yes); any other touch is a hit. **One sword cut defeats it** (*GDD*), through Rudy's `_swing()`, which defeats every `Goblin`. Its squashed frame shows for the goblin's 0.4 s, then it is hidden. Main's `reset()` brings it back: alive, IDLE, facing left, its spore gone |
| Spore (`spore.gd`, one per mushroom, its child, drawn in world space) | Leaves 40 px in front of the mushroom's centre, 64 px above its feet. Flies **level**, the way the mushroom faced, **6 px a tick** (360 px/s), for at most **900 px** (so one spore at a time). Box **28 × 28 px**. It **bursts**, hidden, on the first tick it touches: Rudy while he can be touched (then `take_hit()`: the sword first, then a heart, M-09 *GDD*); any terrain body (the ground, the log, the branch, a plank); or at 900 px. **It cannot be cut** (*GDD*): it is not a `Goblin`, so Rudy's swing ignores it. A defeated mushroom's spore already in the air flies on |
| Vine plank (`vine_plank.gd`) | An `AnimatableBody2D`, **160 × 24 px, one-way**, its top at the node's origin, hung from two vines 128 px apart, each **260 px** long. Each physics tick its angle is **25° × sin(2π (ticks + phase) / 180)** (3 s, 25° *GDD*), and its position is pivot + 260 × (sin, cos) of that angle. It stays level: `rotation` is always 0. The vines are drawn rotated by the same angle about their tops. `ticks` counts physics ticks since the level loaded: nothing moves while paused, and a death does not reset it. The engine carries Rudy on it (G3) |
| Quicksand (`quicksand.gd`) | An `AnimatableBody2D`, a sand floor filling its pit between two banks, its top on the walk line. States **STILL**, **SINKING**, **RISING**, **SWALLOWED**, read-only (its setter pushes an error), with `depth` in px. **SINKING** while Rudy stands on it (on the floor, his soles on its top, his x at least 20 px inside the pit, his capsule's radius): it moves down **40 px/s** *GDD* (2/3 px a tick) and carries him. At **120 px** (3 s) it is **SWALLOWED**: no collision, so he falls through to Main's kill line, a fall (M-10 *GDD*): a heart, then back at the last lit waystone. **RISING** whenever he is not on it: up **80 px/s** to the walk line, then STILL. After a swallow it is back, STILL at the walk line, 90 ticks later, on the first tick he is not inside its box. A **sand front** (`Front`, `z_index` 1) is drawn over Rudy from 16 px above the walk line to the bottom of the view, so the deeper he sinks the less of him shows. Not under `Enemies`, like Level 2's ledges: it recovers by itself |
| Health pack | Level 2's `health_pack.tscn`, instanced as it is, under `Enemies`, with Revisions 6 and 8's rules: below 3 hearts it heals through `heal()` and is taken; at 3 hearts it stays, shakes and shows "Hearts full" |
| Ground, log and branch (`wood_ground.gd`) | A `@tool` `StaticBody2D` that sizes its box and draws its tile texture along its width, as Level 2's `ash_ground.gd` does (which cannot be reused: its texture is a constant). It takes the texture as an export, and a `one_way` flag for the branch. The log and the branch have one sprite each |

**Art** (`game/content/giant_wood/art/placeholders.json`, made by `tools/make_placeholders.py`, then drawn over by `tools/stand_ins/giant_wood.py` through `tools/draw_stand_ins.py`, Revision 7; each name is the real image's):

| Name | Kind, shape | Texture px | Density | Origin | Like (R5.1), or why not | Stand-in look (R7.3, decision 8) |
|---|---|---|---|---|---|---|
| `ENV-GIANT-WOOD-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | as `ENV-ASHEN-SKY`, a still layer | green shade; giant trunks far apart, with lit mist between them behind Rudy's band (y 600–840); shafts of light; the dark canopy only in the top quarter (GDD:290); opaque |
| `ENV-FOREST-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | as `ENV-ASH-GROUND-TILE` | moss and leaf litter over dark loam, small roots; a straight top at row 194; seamless at 448 px |
| `ENV-SAND-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the same | pale sand with low ripples and a few pebbles, darker below; seamless |
| `ENV-QUICKSAND-TILE` | ENV, tile | 448 × 512 | 2 | 0, 32 | the pit's front: 16 px above the walk line to the bottom of the view (240 px) | darker, wetter sand with swirl lines and a rippled lip; opaque below the lip, so a sinking Rudy is hidden; seamless |
| `ENV-FALLEN-LOG` | ENV, rect | 512 × 400 | 2 | 16, 32 | none like it: its box is 240 × 180, with 8 px of bark either side and 16 px of moss above | a giant fallen trunk seen side on, bark ridges, moss on top, a cut end |
| `ENV-CANOPY-BRANCH` | ENV, rect | 1024 × 128 | 2 | 32, 16 | none like it: its box is 480 × 32, with 16 px either end | a thick branch, bark and moss, leaves hanging below |
| `ENV-VINE-PLANK` | ENV, rect | 384 × 96 | 2 | 192, 16 | none like it: its box is 160 × 24, with the vines' knots at its ends | a lashed board of three planks, rope knots |
| `ENV-VINE` | ENV, rect | 32 × 544 | 2 | 16, 8 | one vine, 260 px, drawn twice per plank | a twisted green vine with a few leaves |
| `ENEMY-MUSHROOM-IDLE`, `-SWELL`, `-PUFF`, `-SQUASH` | ENEMY, ellipse | 300 × 300 | 2 | 150, 288 | goblin-scale, around its 72 × 104 box, feet at row 288 | a squat, pale stalk under a broad ridged cap, olive to ochre, with a dark spore vent and two small eye slits under the rim. SWELL: the cap visibly larger and rounder (the tell is a shape, GDD:295); PUFF: the cap squeezed down and a burst at the vent; SQUASH: flattened. No spots, no walking feet: nothing that recalls a well-known game's mushroom |
| `PROP-SPORE` | PROP, ellipse | 80 × 80 | 2 | 40, 40 | a 40 px puff around its 28 px box | a pale yellow-green puffball with a dark outline and a faint trail |

That is 13 rows. Mipmaps are on for every row but `ENV-GIANT-WOOD-SKY` (R5.2). The health pack, the waystone, the circle and the sword are the scenes Level 2 uses, and their art does not change.

### R9.3 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X5 | A new test, `game/tests/test_giant_wood.tscn` and `.gd` (R9.4) | The walk test shows only that the level can be crossed. R9.2's rules need checks of their own |
| X6 | The re-pins in R9.5, in four test files, and two constants added to `game/tests/scorpion_rule_test.gd`: `GIANT_WOOD` (its scene path) and `NEAR_PORTAL_GW` (8400, 840) | Inserting Giant Wood changes where Level 2's card and Continue lead |

**Used, not changed:** Level 1's `goblin.gd` (the mushroom extends it), `waystone.tscn`, `portal.tscn` and the sword pickup; Level 2's `health_pack.tscn`. No file of theirs changes.

Nothing else outside the footprint changes: not `rudy.gd` or `rudy.tscn` (G2, G3), Main, the HUD, the goblin, the scorpion, the dunes, Level 2, the save module, the walk test, `tools/make_placeholders.py`, `tools/draw_stand_ins.py`, `game/shaders/`, the wrapper or `teach/`.

### R9.4 What the tests read, and `test_giant_wood`'s checks

**Section 2's table gains a row:**

| What | Tests read | Tests never |
|---|---|---|
| Giant Wood's things | a mushroom's `dead`, `facing`, `visible`, `state`, `ticks_in_state`, position, and its `Art` texture path; its `Spore`'s `visible` and position; a plank's position, `rotation` and `ticks`; a quicksand pit's `state`, `depth` and position; the health pack's `taken` and `visible`; Rudy's hearts, gear, mode, position, `velocity` and `is_on_floor()`; `Sfx` counts | call `_touch()`, `defeat()`, `reset()`, `heal()` or any handler; set a `state`; read a member whose name starts with `_` |

**`test_giant_wood`** runs the real Main on Giant Wood at 60 fps (it extends `scorpion_rule_test.gd`), drives Rudy only with key events carrying both codes, prints every placement of Rudy as a `FIXTURE:`, and runs in the scratch form inside the bracket. Expected values come from R9.2, never from the scripts' constants.

| ID | Checks |
|---|---|
| MU1 | With Rudy more than 900 px from Mushroom B, it stays IDLE and its spore stays hidden for 300 ticks |
| MU2 | Rudy on the log's top, in Mushroom A's range: SWELLING lasts exactly 30 ticks, then PUFFING, with the spore shown on PUFFING's first tick 40 px in front of the mushroom and 64 px above its feet; each SWELLING starts exactly 150 ticks after the one before, over three cycles |
| MU3 | Rudy standing 600 px left of Mushroom B, no input: the spore's y never changes and its x falls exactly 6 px a tick; on the tick it reaches him, hearts 3 → 2, one more `hurt` sound, and the spore is hidden |
| MU4 | A jump clears a spore: Rudy jumps when it is 150 px from him; it passes beneath him; hearts stay 3, no `hurt` sound, and the spore flies on past him |
| MU5 | Mushroom A's spores burst on the log: over three puffs, no spore's left edge ever passes the log's right face (x 1640), and each is hidden within 1 tick of reaching it |
| MU6 | Spores cannot be cut: Rudy with the sword, facing Mushroom B's spore, swings so that the live hitbox overlaps it; the spore still reaches him and takes the sword (gear NONE, hearts 3, one more `hurt` sound) |
| MU7 | Rudy falling onto Mushroom B defeats it: `dead`, one more `stomp` sound, hearts 3, and he rises (`velocity.y` < 0) within 2 ticks |
| MU8 | With the sword, one cut defeats Mushroom B; its texture is then `ENEMY-MUSHROOM-SQUASH` |
| MU9 | Its tell: its `Art` texture is `ENEMY-MUSHROOM-IDLE` in IDLE, `-SWELL` on every tick of SWELLING and `-PUFF` in PUFFING, under `res://content/giant_wood/art/` |
| MU10 | After a death (a fall into the chasm), Mushroom B, defeated before it, is back: alive, visible, IDLE, at x 3100, its spore hidden |
| VP1 | Plank A over 360 ticks: its position repeats every 180 ticks (within 0.01 px); its x stays within 3720 ± 109.9 px and comes within 1 px of both ends; its `rotation` is always 0 |
| VP2 | Rudy placed on Plank A with no input rides it for 360 ticks: on the floor every tick, his x minus the plank's x the same within 0.5 px, his soles within 0.5 px of its top |
| QS1 | Rudy placed on QuicksandA with no input: SINKING within 2 ticks; 60 ticks later its `depth` is 40 ± 0.7 px, his soles are at its top, and he was on the floor every tick |
| QS2 | A jump from 40 px down still clears the bank: his highest point is at least 200 px above the walk line |
| QS3 | After a fixture walks Rudy over the waystone, lighting it, he is placed on QuicksandA with no input: 180 ticks after it began sinking it is SWALLOWED; within 60 more ticks Rudy is FALLEN, hearts 3 → 2, and he gets back up at the waystone (x 5600) |
| QS4 | Once he is off it, it rises back at 80 px/s: left 40 px down, it is STILL with `depth` 0 within 31 ticks of his leaving. After a swallow it is STILL at the walk line within 150 ticks, and a placement on it then holds him |
| GP1 | The health pack on the branch: at 2 hearts, touching it gives one back and it is taken; after a death it is back, not taken and visible, at (5180, 420) |

That is 17 checks. **Mutations**, run by the session in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| g1 | the swell lasts 18 ticks | MU2 |
| g2 | a spore every 120 ticks | MU2 |
| g3 | spores fly 9 px a tick | MU3 |
| g4 | spores pass through terrain | MU5 |
| g5 | a live swing within 80 px bursts a spore | MU6 |
| g6 | the mushroom cannot be stomped: every touch is a hit | MU7 |
| g7 | the mushroom keeps the goblin's frames | MU9 |
| g8 | `reset()` leaves a defeated mushroom dead | MU10 |
| g9 | the plank swings 35° | VP1 |
| g10 | the plank tilts with its swing | VP1 |
| g11 | the sand sinks at 60 px/s | QS1 |
| g12 | the sand never swallows | QS3 |
| g13 | the sand never rises back | QS4 |
| g14 | the pack sits outside `Enemies` | GP1 |

### R9.5 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. Level 1's card still leads to Level 2, so `checks.gd:430`, L2, L3, R13.4, R13.6, R13.8, EC1, EC5, TM6 and GU2 do not change.

**Re-pinned** (the expected behaviour changes, because Giant Wood now follows Level 2):

| Where | Now | After |
|---|---|---|
| LV1 (`test_levels_list.gd:22`) | the list is `level_1`, `level_2`, `dunes` | `level_1`, `level_2`, `giant_wood`, `dunes` |
| LV4 (`:28`) | after `""` and Level 1 comes Level 2; after Level 2, the dunes; after the dunes, nothing | after `""` and Level 1, Level 2; after Level 2, Giant Wood; after Giant Wood, the dunes; after the dunes, nothing |
| TM7 (`test_menu_title.gd:103`, `:106`) | with every level completed (fixture `level_1`, `level_2`, `dunes`), Continue runs the last level, the dunes, every scorpion BURIED | the fixture's "every level" becomes `level_1`, `level_2`, `giant_wood`, `dunes`; the expected value, the dunes with every scorpion BURIED, is unchanged |

**Follows** (fails or does not run only because a fixture reaches Giant Wood where it reached the dunes; passes again, its expected value unchanged, once the fixture takes one more card):

| Where | Fails how | What changes |
|---|---|---|
| R13.9 (`test_scorpion_r13_go_on.gd:152-175`), and R13.7 and R13.8 after it | the fixture's Enter on Level 2's card reaches Giant Wood, and the test aborts | after Level 2's card, the test aborts, named, unless Enter reached Giant Wood; then a fixture carries Rudy to `NEAR_PORTAL_GW`, D held to its circle, and Enter on Giant Wood's card goes on to the dunes. R13.9, R13.7 and R13.8 are unchanged |
| EC4's fixture (`test_menu_end_card.gd:117-132`), and EC4, EC3, EC5 and EC6.1–EC6.4 after it | the same: it places Rudy at the dunes' fixture spot in Giant Wood, and aborts | the same extra card: Level 2's card, Giant Wood's (`NEAR_PORTAL_GW`), then the dunes, with the tick count reset after the last Enter. The checks are unchanged |

Each re-pinned file's header says what Revision 9 changed. `HANDOFF.md` gives each row's old and new wording.

**Still passing, as the probe showed:** LW0–LW5, which follow the list (21 checks with four levels); every other assertion in `test_levels_list`, `test_menu_title`, `test_scorpion_r13_go_on` and `test_menu_end_card`; every other suite, at its count.

### R9.6 How the session goes

1. This revision is added to the brief, as accepted, with my choices for G1–G4.
2. **Giant Wood:** the list entry; the manifest, the placeholders, one import, mipmaps, a second import; `tools/stand_ins/giant_wood.py`, the drawing, `--check giant_wood` (13 `stand-in`), one import, and a listing showing no `.import` file changed; the scenes and scripts; the route. **Gate:** every suite runs; exactly the rows of R9.5 fail or stop, each as R9.1 shows; the walk test passes 21 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide.
3. **A mock screen:** frames composed in Pillow at the scene's positions, kept under `logs/`, for me to look at before I play.
4. `test_giant_wood` and its mutations g1–g14.
5. The re-pin, exactly R9.5's rows.
6. The final rerun, as the start's, inside the bracket, with the walk test twice; then `HANDOFF.md`. `CLAUDE.md` is left to the main session, with a list of what to fix.

Then I play the level, under `../play-home`. Commits are mine.

---

## Revision 10 — 2026-12-18, Levels 4–6 opened, before any of their sessions starts

**Status: accepted on 2026-12-18.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before any session for Levels 4–6 started.

**Why.** D6 says: "Levels 2 and 3 come first; Levels 4–6 only if both are done, and then by a dated revision." Both are done: Level 2 (`87f8af90`) and Giant Wood (`17319a64`) are merged into this branch, and `CLAUDE.md` and `HANDOFF.md` were brought up to them in `43055b0f`. On 2026-12-18 I said I would go on to Levels 4–6 ("我准备继续做4到6关了", "I am going on to Levels 4 to 6"). This revision opens them and settles what holds for all three. It designs none of them: each level's session probes first and drafts its own revision, as Revisions 6 and 9 did.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in the main session, from:
- the GDD (`../assignment-8/pitch/GDD.md`): the level tables at :162-164 and :194-196, the levels at :214-220, :222-224 and :226, Rudy's moves M-05 to M-07 at :102-104, the camera M-13 at :110, the enemies at :133-135, the boss S-05 at :137 and :145, the level flow S-06 at :149;
- my pitch's cut order (`../assignment-8/pitch/PROJECT-BRIEF.md:64`) and the pitch ledger (section 5, items 3–6 and 8);
- `HANDOFF.md`'s "What Level 3 learned".

Decisions L1 and L2 (R10.2) are mine: for each I chose Claude's recommendation ("按建议起草", "draft as recommended"). Every other value is *proposed*.

### R10.1 What is opened

- **Three level ids**, appended in the GDD's order after `dunes`, the desert half of Level 3: `level_4` (The port and the crossing, GDD :214), `level_5` (The border mountains, :222) and `level_6` (Ambervale, after, :226). The list then reads `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4`, `level_5`, `level_6`.
- **Each in a session of its own, in its own worktree**, under the level contract (R5.4, R7.4): its list entry, scene, art folder, manifest, stand-in module and route. Anything outside that footprint is an X item in its own revision, before any edit.
- **Art:** stand-ins drawn in code (R7.3), which my generated images may replace later. **Sound:** none new (D6), unless a later revision says otherwise.
- **Villagers stay dropped** (section 5, item 7): no baker's boy, no blacksmith, no golden hearts.

### R10.2 Decisions

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| L1 | **One at a time, or in parallel** | **One at a time, in order: Level 4, then 5, then 6.** Each session starts from this branch after the level before it is merged. Every level after the dunes changes the same lines: the list in `levels.gd`, LV1, LV4, TM7's fixture, and the rows that read the last level's card. Each session's probe needs the level before it in place. If time runs out, what is left out is cut from the end, Level 6 first, as my pitch's cut order says (`PROJECT-BRIEF.md:64`). A level not merged stays out; nothing half-built is merged | (b) the three in parallel worktrees: faster, but each would re-pin the same rows to different values, and every merge conflict would be mine to decide |
| L2 | **Rudy's new moves** (GDD M-05 block, M-06 staff bolt, M-07 climb; ledger item 6) | **None.** `rudy.gd`, `rudy.tscn` and Rudy's suites do not change. Each level's revision proposes substitutes within his current moves (walk, jump, stomp, sword), as G1–G4 did for Giant Wood | (b) add the three moves, each a new state in his state machine with edge tests: section 8 freezes Rudy's script and states, the ledger dropped them, and every Rudy suite would have to show that nothing else changed; (c) add climbing only, for Level 4's rigging: the same cost, for one move |

**What L2 means for each level.** These are starting points for each session, not decisions; its own revision decides:
- **Level 4.** Archers stand where the GDD puts them, on roofs, decks and yards, and Rudy reaches them by jumps, steps or swinging planks, never by ropes. Their arrows are jumped or dodged; an archer can be stomped or cut once (GDD :133). The staff stand, and P1's choice between the sword and the staff (:215), are not built.
- **Level 5.** Shield guards are beaten from behind with one cut, or by a stomp on the helmet (:134), so no block is needed. The avalanche chase (:223) needs a screen that scrolls on its own, which Main's camera does not do (M-13, :110): either Main changes, as an X item, or the chase becomes a hazard that follows Rudy at 480 px/s inside the level's footprint.
- **Level 6.** Voss is fought with the sword alone: 2 damage a cut (:135), so 12 cuts for his 24 health (ledger item 5). His bolts and beam, which the GDD lets the block stop, are dodged, and his landing after every third volley (:145) is when he can be cut.

### R10.3 What each session must expect

**Re-pins.** A level after the dunes makes the dunes no longer the last level. `HANDOFF.md`'s "What Level 3 learned" predicts, without a probe, that Level 4 changes:
- R13.7 and EC4: the dunes' card says "Press Enter to return to the title";
- R14.4 and R14.5: Enter on the dunes' card returns to the title;
- TM7: Continue with every level done runs the dunes;
- LV1 and LV4.

LW4 and LW5 follow the list. R13.7, R14.4 and R14.5 are already among the exceptions R2.3 made to section 1, and the scorpion's code still does not change. Levels 5 and 6 are expected to change only LV1, LV4, TM7's fixture and the rows that read the previous last level's card. Each session first runs every suite on a copy with a stand-in for its level, as Levels 2 and 3 did, and its revision lists exactly what failed. None is deleted, and no expected value is weakened (section 7).

**Changes outside the footprint that may come up**, each an X item in that level's revision, before any edit:
- Main takes one `Waystone`, one `Portal` and one `SwordPickup` per level (`main.gd:95-97`). The GDD's second waystones, its staff stands, and Level 4's circle that lights only when the last archer falls (:220) would all need Main to change.
- Level 4's masts and Level 5's slope want a vertical follow, and the avalanche a screen that scrolls on its own (M-13, :110): both are Main's camera.
- Voss's health shown on screen would be the HUD's.
- The credits after Level 6 (S-06, :149) would be Main's and the HUD's. Without them, Enter on Level 6's card returns to the title, as D4 says.

### R10.4 The pitch ledger

Items 3, 4 and 5 were predicted "dropped" (section 5). A level merged by the submission becomes "changed": built, with stand-in art, without its villager and without the staff, block or climbing, each with a `FRICTIONAL.md` entry. A level not merged stays "dropped", for my pitch's cut-order reason. Item 6, Rudy's new moves, stays "dropped" (L2). Item 8's "six levels played in order" means the levels that exist, in order.

### R10.5 What does not change

- Everything section 8 freezes: Rudy's script and states, the scorpion, the effects, clips and animations, `game/shaders/`, `scripts/run-test.sh` and `teach/`.
- Level 1, Level 2, Giant Wood and the dunes, and their tests, except the re-pins a level's own revision lists.
- The shared tools: `tools/make_placeholders.py`, `tools/draw_stand_ins.py` and the walk test. A change to any of them needs a dated revision first.
- The save format and its version: adding a level changes neither (S2).
- How a level session goes (R6.6, R9.6): a probe on a copy, its own revision, the gates, the re-pin, the final rerun inside the real-folder bracket, `HANDOFF.md`, my play under `../play-home`, and commits on my word. The main session then checks the commit on a clean copy, merges only on my word, and brings `CLAUDE.md` and `HANDOFF.md` up to it.

### R10.6 How it goes

1. I accept this revision, and it is committed.
2. The Level 4 session starts from that commit, in its own worktree. It reruns `HANDOFF.md`'s tests, probes with a stand-in `level_4` after `dunes`, and drafts its own revision before any edit, numbered with the next free number (11, if nothing comes between).
3. When it is committed, the main session checks it on a clean copy, merges it on my word, and refreshes `CLAUDE.md` and `HANDOFF.md`.
4. Then Level 5, from that merge, and then Level 6, the same way.

---

## Revision 11 — 2026-12-18, Level 4, The port and the crossing, before its session edits anything

**Status: accepted on 2026-12-18.** I read the draft, with Claude's layout sketch (`logs/level4-plan/level_4_layout.png`, not committed), and accepted it as written, with Claude's recommendation for each of H1–H6 ("接受，开始做", "accept, start"), before the Level 4 session edited anything.

**Why.** Level 4, id `level_4`, is the first of the levels Revision 10 opened (R10.1, L1). Its start rerun passed: every suite at the counts of `HANDOFF.md`'s final rerun after Level 3, the walk test 21 PASS twice (Level 1 734, Level 2 931, Giant Wood 926, the dunes 481), RF1–RF4 on my save (`99dac845…389402`). Before planning, the session ran every suite on a throwaway copy with a stand-in `level_4` after `dunes` (R11.1), as R10.6 says. It confirmed R10.3's prediction, with one correction. It also probed, outside the repository, an archer and its arrow, and a circle that stays dark until its archers fall, without a change to Main or `portal.gd`. This revision lists the level, every change outside the footprint and every re-pin before any edit. Where it and R5.4, R7.4 or R10.3 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in the Level 4 session, from:
- the GDD (`../assignment-8/pitch/GDD.md`): the level tables at :162 and :194, Level 4 at :214-220, the goblin archer at :133, M-03 at :100, M-13 at :110, S-02 at :117, the look at :280, the contrast at :291, SFX-ARROW at :346, F-12 to F-14 at :387-389;
- Revision 10 (L1, L2, R10.3) and the pitch ledger (section 5, items 3, 6 and 7);
- this folder's code, and the probes in R11.1.

Values marked *GDD* are the GDD's; every other value is *proposed*. Decisions H1–H6 (R11.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R11.1 The probes

**The suites.**
- **The copy:** this folder's `game/`, `scripts/` and `tools/`, copied to the session's scratchpad, outside the repository. `levels.gd` gained `{"id": "level_4", "path": "res://content/level_4/level_4.tscn"}` after `dunes`. The stand-in `content/level_4/level_4.tscn` has one flat ground from 0 to 6400, the sword at 2000, the waystone at 2300, its circle at 6000 and `Bounds/Right` at 6400. Under `Enemies` it has two things that are not scorpions: Level 1's goblin at (3000, 400) and Giant Wood's mushroom at (3600, 300), out of Rudy's way. Its route holds D. Everything ran under the copy's own scratch `HOME`, through the copy's own wrapper, never with the real-folder pair. The stand-in and its route are kept in `logs/level4-probe/stand-in-level/`, the logs in `logs/level4-probe/suites/`.
- **What passed:** every suite but the five below, at its count, frame counts included. The audit's digest is unchanged (`3793a39b…`), and the scorpion cost is 0.0044 ms (at most 0.0047). The walk test gave `RESULT PASS: 26 checks, 0 failed, 4416 frames` twice, with the same `COUNTED:` lines: `level_1: 734`, `level_2: 931`, `giant_wood: 926`, `dunes: 481`, `level_4: 610`. LW4.dunes now reads the go-on line, LW5.dunes leads to `level_4`, and LW4/LW5.level_4 are the last level's.
- **What failed:**

  | Suite | Result | How |
  |---|---|---|
  | `test_levels_list` | 5 checks, 2 failed | LV1 (`[… "dunes", "level_4"]`) and LV4 (`dunes.tscn -> "res://content/level_4/level_4.tscn"`) |
  | `test_menu_title` | 9 checks, 1 failed | TM7: with its fixture's "every level" (`level_1`, `level_2`, `giant_wood`, `dunes`), Continue ran `level_4`, the first level with no best time |
  | `test_scorpion_r13_go_on` | 9 checks, 1 failed | R13.7: the dunes' card ends `Press Enter to go on` |
  | `test_scorpion_r14_flow` | 6 checks, 2 failed | R14.4 (the same line) and R14.5 (Enter on the dunes' card ran `level_4`, in play). R14.6 passes |
  | `test_menu_end_card` | 3 checks, 2 failed, then an abort | EC4 (the line, and Enter ran `level_4`), then `setup: New journey did not have the focus`. EC3, EC5 and EC6.1–EC6.4 did not run |

- **No error line:** no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` in any of the 115 logs.
- **Nothing passes that stops testing what it says.** Checked by reading: LV2 and LV3 name `level_1`, `dunes` and `level_9`; TM8 still runs Level 1; WR1's id not in the list is `level_9`; every row that leads from Level 1's, Level 2's or Giant Wood's card is unchanged.
- **R10.3's prediction holds** (R13.7, EC4, R14.4, R14.5, TM7, LV1, LV4; LW4 and LW5 follow the list; the walk test has 26 checks). **One correction:** EC3, EC5 and EC6.1–EC6.4 follow EC4. They do not run, because EC3 expects the title that Enter on the dunes' card used to give.

**An archer, its arrow and a locked circle.** A probe scene in the same copy, run through the real Main with Main, `portal.gd`, `goblin.gd` and `rudy.gd` unchanged (`logs/level4-probe/mechanics/`):
- **P1, aimed at release.** An archer on a one-way yard at y 560 released an arrow from its bow (1570, 488) at Rudy's chest (1000, 776). The arrow passed through the yard's one-way shape and hit a Rudy standing still: hearts 3 → 2, one more `hurt` sound.
- **P2, dodged.** Rudy running from the release tick on: the arrow missed and burst on the solid deck at (1131, 832); hearts stayed 3.
- **P3, the locked circle.** A script that extends `Portal`, with a list of guard archers, ignored Rudy standing in it while an archer lived: Main stayed PLAYING. After the archer's defeat, Main went COMPLETE within 5 frames, through `reached` as for any circle. Main's cast to `Portal` (`main.gd:96`) accepts the subclass.
- **P4, a step to a yard.** A jump from a step at y 700 landed on a one-way yard at y 560.
- **How an arrow tells one-way from solid:** an arrow reads what it touches with `PhysicsDirectSpaceState2D.intersect_shape()`, then `shape_find_owner()` and `shape_owner_get_owner()` give the `CollisionShape2D`, whose `one_way_collision` says which it is. Checked on 4.7.2 in P1 and P2.

**The layout, in grey boxes.** The layout in R11.2 was built as grey boxes from its numbers and tried with a route tuner (`logs/level4-plan/proto/`): wharf → crate → warehouse roof works, and so does wharf → roof straight up beside its wall; the two rope swings carry Rudy from deck A to the pirates' ship (from x 6120, a wait of 82 or 118 ticks crossed; 78 fell); ship 2's yards are reachable; archers C and E cover their decks. Ratlines 120 px wide were too narrow for a reliable landing, so they are 160 px in R11.2, and the crates two crates wide.

### R11.2 Level 4 as it will be built

**The GDD's beats** (`GDD.md:214-220`), and what is built:

| # | GDD | Built |
|---|---|---|
| 1 | the docks: the first staff stand beside a sword stand (P1); archers on the roofs show what the staff is for | the wharf, crates and a warehouse; Archer A on the warehouse roof, reached by the crates; the level's one `SwordPickup` past it. No staff stand (L2) |
| 2 | boarding the ship; waystone 1 | a gangplank to Rudy's ship; the level's one `Waystone` on its deck |
| 3 | at sea: goblin pirates on the deck, archers on the yards; ropes and rigging lead up the masts; climbing is new here | pirate goblins on deck A; Archer B on yard A, reached by a ratline foothold (H2) |
| 4 | across the boarding plank to the pirates' ship, and up its rigging; waystone 2 | two rope swings across open water to the pirates' ship (H5); a cargo stack, a ratline and two yards up its rigging, with Archers C, D and E. No waystone 2 |
| 5 | the baker's boy, held captive in the pirates' crow's nest | dropped: no villagers (R10.1). The crow's nest is not built |
| 6 | when the last archer on the pirates' ship falls, the teleport circle lights on its deck | the circle on deck B stays dark until Archers C, D and E have all fallen (H4) |

**My decisions** (Claude's recommendation, which I chose, first in each row):

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| H1 | **Archers without the staff or the block.** The GDD answers an archer with the staff bolt (M-06) and its arrow with the block (M-05); L2 builds neither | **Reach them by jumps and steps; jump or dodge their arrows; stomp or cut them.** Each archer stands on a perch (the warehouse roof, a yard, the cargo stack) that Rudy reaches by a jump from a crate, a ratline foothold or the deck. An arrow is **aimed once, at release**, at his chest, and flies **straight**: running on dodges it, and on his own level he jumps over it. The tell is the 0.6 s draw *GDD*. An archer is defeated by **one stomp or one cut** (*GDD* :133: stomp yes, sword 1). Arrows **cannot be cut**, as spores cannot | (b) arrows that fly at a fixed height, like spores: an archer above Rudy could then never hit him on the deck; (c) arrows that arc under gravity: harder to read and to test; (d) arrows that lead him (aim where he will be): a run could no longer dodge them |
| H2 | **Climbing, replaced** (M-07; L2) | **Ratline footholds:** short one-way timbers, 140 px above the deck, 140 px below a yard, that Rudy jumps up through and lands on, as on Giant Wood's branch. The masts above the yards are scenery | (b) climbing ropes: a new Rudy state, which L2 rules out; (c) no rigging: the archers on the yards would be out of reach |
| H3 | **The camera** (M-13 *GDD*: a vertical follow for the masts) | **Keep Main's camera,** fixed at y 540 (`main.tscn:29`). Every walk line in the level is between y 380 and 840, so all of it is on screen | (b) a vertical follow with a dead zone: an X item to Main, used by no other level yet, and every suite that runs Main would have to show it changes nothing there |
| H4 | **The circle that lights when the last archer falls,** with Main taking one `Portal` (`main.gd:96`) | **A `GatedPortal` in Level 4's own folder,** extending `Portal`; `portal.gd` and Main do not change (R11.1, P3). Its guards are Archers C, D and E. While any lives it is dim, and a touch shows how many are left; when the last falls it lights. Main's reset after a fall brings the archers back, and the circle is dark again | (b) change Main, so that any level can hold its circle shut: an X item for one level; (c) a circle that is always lit, dropping beat 6 |
| H5 | **The crossing,** the GDD's boarding plank | **Two rope swings** from a boom over open water: Giant Wood's `vine_plank.gd`, unchanged, in a Level 4 scene with rope art. The gap is Giant Wood's chasm, 900 px, with the same two pendulums, so its numbers are already measured (R9.1, R9.2) | (b) a still boarding plank: the GDD's, but one walk with nothing to judge; (c) a jump: the gap would have to be under 383 px, a full jump's span, which is hardly two ships |
| H6 | **Which tests read the last level's card** | **The dunes' rows re-pin once, to the dunes as a middle level** (R13.7, R14.4, R14.5, EC4), and the last card's rule stays with LW4 and LW5, which follow the list. Level 5 then changes only LV1, LV4 and TM7's fixture. The rest of the "Enter on the last card gives the title" rule stays covered: LW5 on whichever level is last, and Main's static variables after Title by TP6 | (b) re-pin those rows to follow the chain to Level 4's card: each would need a fixture that defeats three archers first, and Level 5 would re-pin them all again |

**Not built, and why:**
- the staff stands, the staff bolt and P1's choice between sword and staff (L2, F-12); the block (L2); climbing (L2, F-13);
- the baker's boy and the crow's nest (R10.1), and "up to 5 hearts on entry";
- a second sword stand and a second waystone: Main takes one `SwordPickup` and one `Waystone` (`main.gd:95-97`);
- the vertical camera (H3);
- SFX-ARROW (D6: new sound only if time remains). Its visual twins are built: the draw pose and the arrow;
- a health pack: the GDD gives Level 4 none (:214-220);
- the GDD's 3 minutes, which is for the finished level. This one should take about 25 s at full speed; the route measures it.

**The layout.** The walk line is y 840 except where a row says otherwise. A block's x is its left end. Every placement the tests use comes from this table; the route may move a jump, never a node, and a layout change needs a dated amendment.

| Node | Where |
|---|---|
| `StartPoint` | (300, 840) |
| `Ground/Wharf` | x 0 to 3100 |
| `Enemies/PirateGoblinA` | x 700, patrol 300 |
| `Ground/Crates` (two crates) | x 1100 to 1340, top y 720 |
| `Ground/Warehouse` (solid) | x 1400 to 2000, roof y 560 |
| `Enemies/ArcherA` | (1900, 560), on the roof, facing left at the start |
| `SwordPickup` | x 2300 |
| `Enemies/PirateGoblinB` | x 2550, patrol 300 |
| `Ground/Gangplank` (solid, 24 px thick, water below) | x 3100 to 3400 |
| `Ground/DeckA` (Rudy's ship) | x 3400 to 6200 |
| `Waystone` | x 3700 |
| `Ground/RatlineA` (one-way) | x 4420 to 4580, walk line y 700 |
| `Ground/YardA` (one-way) | x 4620 to 4980, walk line y 560 |
| `Enemies/ArcherB` | (4900, 560), facing left at the start |
| `Enemies/PirateGoblinC` | x 5200, patrol 400 |
| the gap, open water | x 6200 to 7100, no ground; a fall |
| `Swings/RopeA` | pivot (6420, 560), ropes 260 px: at rest its top at (6420, 820); phase 0 |
| `Swings/RopeB` | pivot (6880, 560): at rest its top at (6880, 820); phase 90 ticks |
| `Ground/DeckB` (the pirates' ship) | x 7100 to 10000 |
| `Ground/Cargo` (three crates) | x 7100 to 7460, top y 720 |
| `Enemies/ArcherC` | (7400, 720), on the cargo, facing left |
| `Ground/RatlineB` (one-way) | x 7880 to 8040, walk line y 700 |
| `Ground/YardB1` (one-way) | x 8080 to 8440, walk line y 560 |
| `Enemies/ArcherD` | (8380, 560), facing left |
| `Ground/YardB2` (one-way) | x 8300 to 8660, walk line y 380 |
| `Enemies/ArcherE` | (8600, 380), facing left |
| `Enemies/PirateGoblinD` | x 8700, patrol 260 |
| `Portal` (a `GatedPortal`) | x 9600; guards ArcherC, ArcherD, ArcherE |
| `Bounds/Right` | x 10000 |
| art only | masts at x 4800 and 8370; the boom over the gap at y 548 |

Rope A and Rope B are Giant Wood's Plank A and Plank B moved 2700 px right, each 220 px from its edge of the gap. Every step up is at most 180 px (yard B1 to yard B2), against a 294 px jump *GDD*. The circle's left edge (9520) is more than 900 px from Archer E, so no archer wakes while Rudy stands on it.

**The things:**

| Thing | Rule |
|---|---|
| Archer (`archer.gd`) | Its script extends `Goblin`, which does not change, and replaces `_patrol()` (it never walks), `_show_frame()` and `reset()`. Its box is the goblin's, 40 × 118 px, so the goblin's own `_touch()` gives the stomp: landing on it from above defeats it with one `stomp` sound and bounces Rudy; any other touch is a hit. **One sword cut defeats it** (*GDD*), through Rudy's `_swing()`. States **IDLE**, **DRAWING**, **SHOOTING**; defeated is the goblin's `dead`. `state` is read-only (its setter pushes an error), with `ticks_in_state`. **Awake** while Rudy is within 900 px of it in x. In IDLE and DRAWING it turns to face him. When IDLE has lasted at least 72 ticks and he is in range: **DRAWING** for exactly 36 ticks (0.6 s *GDD*, its tell); then **SHOOTING** for 12 ticks, its arrow leaving on SHOOTING's first tick; then IDLE. So while he stays in range an arrow leaves every **120 ticks** (2 s *GDD*). Its squashed frame shows for the goblin's 0.4 s, then it is hidden. Main's `reset()` brings it back: alive, IDLE, facing left, its arrow gone |
| Arrow (`arrow.gd`, one per archer, its child, drawn in world space) | On SHOOTING's first tick it appears at the bow, 30 px in front of the archer's centre and 72 px above its feet, **aimed at Rudy's chest (64 px above his feet) as he is on that tick**. It stays there that tick, then flies **9 px a tick** (540 px/s) along that line, turned to it, for at most **1080 px**, so one arrow at a time. Box **24 × 12 px**, turned with it. It **bursts**, hidden, on the first tick it touches: Rudy while he can be touched (then `take_hit()`: the sword first, then a heart, as a spore); a **solid** terrain body (the wharf, gangplank, decks, warehouse, crates, cargo); or at 1080 px. It **passes through one-way** shapes (ratlines, yards, rope planks), so an archer on a yard can shoot down past it. **It cannot be cut**: it is not a `Goblin`, so Rudy's swing ignores it. An arrow in the air when its archer is defeated flies on until the archer is hidden 0.4 s later, and is gone with it |
| Gated circle (`gated_portal.gd`, `gated_portal.tscn`) | Its script extends `Portal`; `portal.gd` and `portal.tscn` do not change. The scene has Portal's children as `portal.tscn` has them (its art, its 160 × 60 shape), plus `LockHint` and `Ring`. `guards` lists Archers C, D and E. **`unlocked`** is read-only and derived on every tick: true exactly when every guard is `dead`. **While locked:** Rudy in it does nothing (no `reached`); its art is dimmed (`modulate` Color(0.45, 0.45, 0.5)); a new touch (he overlaps it now and did not on the tick before) shows `LockHint`, a `Label` in Revision 8's `FullHint` style, reading `3 archers left`, `2 archers left` or `1 archer left`, about 90 px above the circle, rising 24 px and fading, hidden exactly 60 ticks after it appeared. **When it unlocks:** its art at full brightness (`modulate` white) and a ring of light spreading once from it over 40 ticks (`Ring`, drawn by code). **Unlocked:** it emits `reached` once, on the first tick Rudy is in it, also if he was already standing in it when the last guard fell. Main's reset brings the guards back, so it is locked and dim again, and the hint forgets the last touch |
| Pirate goblin (`pirate_goblin.gd`) | Level 1's goblin with its own frames: it extends `Goblin` and replaces only `_show_frame()`, as Level 2's grey goblin does. It patrols at 100 px/s; a stomp defeats it; any other touch is a hit; one cut defeats it |
| Rope swing (`rope_swing.tscn`) | Giant Wood's `vine_plank.gd`, unchanged, under Level 4's rope art (`ENV-ROPE`, `ENV-ROPE-PLANK`): a 160 × 24 px one-way plank on 260 px ropes, swinging 25° with a 180-tick period *GDD* (R9.2). The engine carries Rudy on it (G3) |
| Ground (`wood_ground.gd`) | Giant Wood's `@tool` ground, unchanged, with Level 4's textures: solid for the wharf, gangplank, decks, crates, warehouse and cargo; `one_way` for the ratlines and yards. The warehouse, crates, masts and boom have one sprite each |

**Art** (`game/content/level_4/art/placeholders.json`, made by `tools/make_placeholders.py`, then drawn over by `tools/stand_ins/level_4.py` through `tools/draw_stand_ins.py`, Revision 7; each name is the real image's). The look follows the GDD: dusk at sea; wet timber, canvas sails, rope, dark water (:280); the sail and the dusk sky bright, the timber and the sea dark, and the sea always below the deck (:291).

| Name | Kind, shape | Texture px | Density | Origin | Like (R5.1), or why not | Stand-in look (R7.3, decision 8) |
|---|---|---|---|---|---|---|
| `ENV-PORT-DUSK-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | as `ENV-ASHEN-SKY`, a still layer | a warm dusk sky, pale gold low to dusky rose high; low sun near the horizon; far sails; dark sea below y 850, so the gap shows water; the band behind Rudy (y 600–840) calm; opaque |
| `ENV-WHARF-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | as `ENV-ASH-GROUND-TILE` | weathered wet planks on dark piles, with water glints between them below; a straight top at row 194; seamless |
| `ENV-DECK-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the same | Rudy's ship: honey deck planks over a curved dark hull with a rail line; seamless |
| `ENV-PIRATE-DECK-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the same | the pirates' ship: tarred, darker planks and hull, a red stripe; seamless |
| `ENV-SPAR-TILE` | ENV, tile | 448 × 64 | 2 | 0, 16 | a timber 24 px thick with 8 px above its walk line | a round spar with rope lashings every 112 px; the gangplank, ratlines and yards share it; seamless |
| `ENV-WAREHOUSE` | ENV, rect | 1232 × 600 | 2 | 16, 32 | none like it: its box is 600 × 280, with 8 px of eaves either side and 16 px of roof above | a timber dock warehouse, a shingled flat roof, a loading door, a lantern |
| `ENV-CRATE` | ENV, rect | 256 × 256 | 2 | 8, 8 | one crate, 120 × 120, drawn five times | a rope-bound wooden crate with a stencil mark |
| `ENV-MAST-A`, `ENV-MAST-B` | ENV, rect | 400 × 1720 | 2 | 200, 1720 | none like it: a mast from the deck to the top of the view | a mast with a furled pale canvas sail (A, Rudy's ship) or a patched dark sail and a pennant (B, the pirates'). The yards are separate, so the mast shows none |
| `ENV-ROPE` | ENV, rect | 32 × 544 | 2 | 16, 8 | as `ENV-VINE` | a tarred hemp rope |
| `ENV-ROPE-PLANK` | ENV, rect | 384 × 96 | 2 | 192, 16 | as `ENV-VINE-PLANK` | a short board with rope knots at its ends |
| `ENV-BOOM` | ENV, rect | 1800 × 64 | 2 | 0, 16 | a spar from 6200 to 7100 at y 548 | a long spar with two rope blocks where the ropes hang |
| `ENEMY-ARCHER-IDLE`, `-DRAW`, `-SHOOT`, `-SQUASH` | ENEMY, capsule | 358 × 282 | 2 | 179, 269 | the goblin's canvas and origin | recoloured from Level 1's goblin frames (a dusky olive skin, a leather jerkin and hood), with a bow drawn in code: IDLE the bow held down; DRAW the bow bent with an arrow pulled back (the tell, by shape); SHOOT the string forward, the arrow gone; SQUASH flattened, the bow broken |
| `ENEMY-GOBLIN-PIRATE-WALK-A`, `-WALK-B`, `-SQUASH` | ENEMY, capsule | 358 × 282 | 2 | 179, 269 | the goblin's frames, the same origin | recoloured from Level 1's goblin frames, with a red bandana and a striped shirt drawn in code; the same pose, canvas and anchor |
| `PROP-ARROW` | PROP, rect | 112 × 32 | 2 | 56, 16 | a 56 px arrow around its 24 × 12 box | a dark shaft, an iron head, pale fletching |

That is 20 rows. Mipmaps are on for every row but `ENV-PORT-DUSK-SKY` (R5.2). The waystone, the circle's art and the sword are Level 1's, and their art does not change.

### R11.3 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X7 | A new test, `game/tests/test_level_4.tscn` and `.gd` (R11.4) | The walk test shows only that the level can be crossed. R11.2's rules need checks of their own |
| X8 | The re-pins in R11.5, in five test files, and three constants and one helper added to `game/tests/scorpion_rule_test.gd`: `LEVEL_4` (its scene path), `LEVEL_4_STARTS` (each archer's and pirate goblin's start), `LEVEL_4_FRESH` and `level_4_fresh()` | Appending Level 4 changes where the dunes' card and Continue lead |

**Used, not changed:** Level 1's `goblin.gd` (the archer and the pirate goblin extend it), `portal.gd` (the gated circle extends it), `waystone.tscn` and the sword pickup; Giant Wood's `vine_plank.gd` and `wood_ground.gd`. No file of theirs changes.

Nothing else outside the footprint changes: not `rudy.gd` or `rudy.tscn` (L2), Main, the HUD, the camera (H3), the goblin, the scorpion, the dunes, Level 2, Giant Wood, the save module, the walk test, `tools/make_placeholders.py`, `tools/draw_stand_ins.py`, `game/shaders/`, the wrapper or `teach/`.

### R11.4 What the tests read, and `test_level_4`'s checks

**Section 2's table gains a row:**

| What | Tests read | Tests never |
|---|---|---|
| Level 4's things | an archer's or pirate goblin's `dead`, `facing`, `visible`, position, and its `Art` texture path; an archer's `state` and `ticks_in_state`; its `Arrow`'s `visible`, position and `rotation`; the gated circle's `unlocked`, its `Art`'s `modulate`, its `LockHint`'s `visible` and `text`, and its `Ring`'s `visible`; Rudy's hearts, gear, mode, position, `velocity` and `is_on_floor()`; `Main.state`; `Sfx` counts | call `_touch()`, `defeat()`, `reset()` or any handler; set a `state`; emit `reached`; read a member whose name starts with `_` |

**`level_4_fresh()`**, Level 4 as it arrives: every archer alive, visible, IDLE, at its place in R11.2; every pirate goblin alive, visible, no more than 20 px right of its start; the circle not unlocked; nothing else under `Enemies`.

**`test_level_4`** runs the real Main on Level 4 at 60 fps (it extends `scorpion_rule_test.gd`), drives Rudy only with key events carrying both codes, prints every placement of Rudy as a `FIXTURE:`, and runs in the scratch form inside the bracket. Expected values come from R11.2, never from the scripts' constants.

| ID | Checks |
|---|---|
| AR1 | With Rudy more than 900 px from Archer B (at (3800, 840)), it stays IDLE and its arrow stays hidden for 300 ticks |
| AR2 | Rudy at (2100, 840), below and right of Archer A: DRAWING lasts exactly 36 ticks, then SHOOTING, with the arrow shown on SHOOTING's first tick at (1930, 488), 30 px in front of the archer and 72 px above its feet; each DRAWING starts exactly 120 ticks after the one before, over three cycles. Rudy is safe there: each arrow bursts on the warehouse roof before its edge (AR5) |
| AR3 | Aimed at release: Rudy at (4300, 840) when Archer B starts DRAWING, moved by a fixture to (4500, 840) on its 20th tick. The arrow's line from the bow passes within 1 px of (4500, 776); after its launch tick it moves exactly 9 px a tick; it passes through yard A (its line crosses y 560 at x 4778); on the tick it reaches him, hearts 3 → 2, one more `hurt` sound, and the arrow is hidden |
| AR4 | Running dodges it: Rudy at (4300, 840), holding A from the release tick on. The arrow's line crosses yard A and ratline A (at x 4728 and 4450), and it passes both; hearts stay 3, no `hurt` sound, and the arrow is hidden at the deck's top (its last y at least 830) within 100 ticks of its launch (the line is about 780 px long, 87 ticks) |
| AR5 | Arrows burst on solid timber: over three of Archer A's shots at Rudy at (2100, 840), each arrow's line meets the roof at about x 1972; no arrow's centre ever passes x 2000 or goes more than 12 px below the roof's top (y 560), and each is hidden within 1 tick of touching it |
| AR6 | Arrows cannot be cut: Rudy with the sword, facing Archer B's arrow, swings so that the live hitbox overlaps it; the arrow still reaches him and takes the sword (gear NONE, hearts 3, one more `hurt` sound) |
| AR7 | Rudy falling onto Archer B defeats it: `dead`, one more `stomp` sound, hearts 3, and he rises (`velocity.y` < 0) within 2 ticks |
| AR8 | With the sword, one cut defeats Archer B; its texture is then `ENEMY-ARCHER-SQUASH` |
| AR9 | Its tell: its `Art` texture is `ENEMY-ARCHER-IDLE` in IDLE, `-DRAW` on every tick of DRAWING and `-SHOOT` in SHOOTING, under `res://content/level_4/art/` |
| AR10 | After a fall into the water between the ships, Archer B, defeated before it, is back: alive, visible, IDLE, at (4900, 560), its arrow hidden |
| PG1 | A pirate goblin shows its own frames: `ENEMY-GOBLIN-PIRATE-WALK-A` or `-WALK-B` under `res://content/level_4/art/` while it walks, `-SQUASH` once defeated |
| GC1 | Locked: Rudy placed on the circle with every archer alive; for 120 ticks Main stays PLAYING and `unlocked` is false; `LockHint` shows within 2 ticks reading `3 archers left` and is hidden exactly 60 ticks after it appeared; the circle's `Art` `modulate` is the dimmed colour |
| GC2 | Archers C and D defeated through play from fixtures (a stomp or a cut each); Rudy placed on the circle: still locked, no COMPLETE, the hint reads `1 archer left`. Archer E defeated: `unlocked` within 1 tick, `Art` `modulate` white, `Ring` shown; Rudy placed on the circle: Main COMPLETE within 5 ticks |
| GC3 | After GC2's unlocking, a fall into the water: Archers C, D and E are back, `unlocked` is false, the `Art` dim again; a touch shows `3 archers left` and Main stays PLAYING |

That is 14 checks. **Mutations**, run by the session in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| a1 | the draw lasts 24 ticks | AR2 |
| a2 | an arrow every 90 ticks | AR2 |
| a3 | the arrow aims at Rudy as he was when the draw began | AR3 |
| a4 | arrows fly 12 px a tick | AR3 |
| a5 | arrows burst on one-way shapes | AR3 |
| a6 | arrows pass through solid terrain | AR5 |
| a7 | a live swing within 80 px bursts an arrow | AR6 |
| a8 | the archer cannot be stomped: every touch is a hit | AR7 |
| a9 | the archer keeps the goblin's frames | AR9 |
| a10 | `reset()` leaves a defeated archer dead | AR10 |
| a11 | the circle completes while locked | GC1 |
| a12 | the circle never unlocks | GC2 |
| a13 | the circle unlocks when any one guard falls | GC2 |
| a14 | no hint | GC1 |
| a15 | the pirate goblin keeps the goblin's frames | PG1 |
| a16 | the circle stays unlocked once unlocked | GC3 |
| a17 | the archer is awake at any distance | AR1 |
| a18 | the arrow turns toward Rudy on every tick | AR4 |

### R11.5 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. Level 1's, Level 2's and Giant Wood's cards still lead where they did, so every row that reads them is unchanged.

**Re-pinned** (the expected behaviour changes, because the dunes are no longer the last level):

| Where | Now | After |
|---|---|---|
| LV1 (`test_levels_list.gd:25`) | the list is `level_1`, `level_2`, `giant_wood`, `dunes` | `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4` |
| LV4 (`:31-35`) | … after Giant Wood, the dunes; after the dunes, nothing | … after Giant Wood, the dunes; after the dunes, Level 4; after Level 4, nothing |
| TM7 (`test_menu_title.gd:106`, `:109`, and `_continue_to` at `:130`) | with every level completed (fixture `level_1`, `level_2`, `giant_wood`, `dunes`), Continue runs the last level, the dunes, every scorpion BURIED | the fixture's "every level" gains `level_4`; Continue runs the last level, Level 4, and `level_4_fresh()` |
| R13.7 (`test_scorpion_r13_go_on.gd:194-204`) | the dunes' card is `Level complete`, the time, `Press Enter to return to the title`; → and D do nothing there | the dunes' card is `Level complete`, the time, `Press Enter to go on`; → and D still do nothing there (`go_on` is Level 1's card's only) |
| R14.4 (`test_scorpion_r14_flow.gd:95-96`) | the circle shows the end card with the last level's lines | with a middle level's lines: `Level complete`, `Time t s`, `Press Enter to go on` |
| R14.5 (`:103-114`) | Enter on the dunes' card returns to the title over Level 1, New journey focused, Rudy WAITING | Enter on the dunes' card goes on to Level 4: a new Main, in play, no title, 3 hearts, no gear, at its start, and `level_4_fresh()` |
| EC4 (`test_menu_end_card.gd:156-177`) | the dunes' card shows `Time · Best · New best` and `Press Enter to return to the title`; Enter gives the title over Level 1 (`level_path` "", `title_shown` false), New journey focused | the dunes' card shows `Time · Best · New best` and `Press Enter to go on`; Enter goes on to Level 4, in play, no title, 3 hearts, no gear, and `level_4_fresh()` |

**Follows** (does not run only because EC4's Enter no longer gives the title; passes again, its expected value unchanged, once it starts from the title):

| Where | Fails how | What changes |
|---|---|---|
| EC3, EC5 and EC6.1–EC6.4 (`test_menu_end_card.gd:179` on) | EC3 starts with New journey focused, and aborts on Level 4 | after EC4, a printed fixture starts a fresh Main on the title over Level 1 (`Main.level_path` "", `title_shown` false), as a new start of the game. The checks are unchanged |

**What this gives up.** EC4 and R14.5 no longer read the last card's Enter, and EC4 no longer reads Main's static variables after it. That rule is still checked on whichever level is last by LW4 and LW5, and the static variables after Title by TP6 (F5). Each re-pinned file's header says what Revision 11 changed. `HANDOFF.md` gives each row's old and new wording.

**Still passing, as the probe showed:** LW0–LW5, which follow the list (26 checks with five levels); R14.6, which starts on a fresh dunes; every other assertion in the five files; every other suite, at its count.

### R11.6 How the session goes

1. This revision is added to the brief, as accepted, with my choices for H1–H6.
2. **Level 4:** the list entry; the manifest, the placeholders, one import, mipmaps, a second import; `tools/stand_ins/level_4.py`, the drawing, `--check level_4` (20 `stand-in`), one import, and a listing showing no `.import` file changed; the scenes and scripts; the route. **Gate:** every suite runs; exactly the rows of R11.5 fail or stop, each as R11.1 shows; the walk test passes 26 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide. If the route cannot reach the circle with no death, the layout is amended in a dated note before any node moves.
3. **A mock screen:** frames composed in Pillow at the scene's positions, kept under `logs/`, for me to look at before I play.
4. `test_level_4` and its mutations a1–a18.
5. The re-pin, exactly R11.5's rows, and the constants and helper of X8.
6. The final rerun, as the start's, inside the bracket, with the walk test twice; then `HANDOFF.md`, with "How a level session uses the contract" carried forward, a prediction for Level 5, and a list of what the main session should fix in `CLAUDE.md`.

Then I play the level, under `../play-home`. Commits are mine.

---

## Revision 12 — 2026-12-18, Level 4 after my first play: the sword at the start, and a second sword stand

**Status: accepted on 2026-12-18.** I read the draft and accepted it as written ("接受", "accept"), before the Level 4 session changed anything for it. In the same message I reported the archers' arrows flying up into the sky; that is Revision 13's.

**Why.** I played Level 4 under `../play-home` after the session's final rerun (Revision 11) and reported three things:
1. the sword should be at the very start, so that Rudy has it from his first steps and can fight the pirate goblins with it ("最开头就是主角刚出生就能够获得武器，然后打哥布林");
2. after some deaths he got up at the level's start, not at the waystone, which I took for a bug;
3. the dunes standing alone as a level feel odd.

This revision answers the first two for Level 4. The third concerns Level 3 and the dunes, outside a Level 4 session's footprint, and is left to a session and a revision of its own. Where this revision and R11.2 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in the Level 4 session, from my report, the GDD (`../assignment-8/pitch/GDD.md`: the level table at :194, M-08 at :105, M-10 at :107, M-11 at :108), `game/app/main.gd` (`_die()` and `_back_to_the_opening()`, :251-283), `game/content/sword_pickup/sword_pickup.gd`, and the two probes in R12.1. Every value is *proposed*.

### R12.1 The probes

Both ran in a copy of this folder's `game/` and `scripts/` in the session's scratchpad, outside the repository, under the copy's own `HOME`. The scripts, their logs and the copy's scene diff are in `logs/level4-plan/probe-r12/`.

**Where Rudy gets up** (`probe_respawn.gd`, Level 4 as built). A fixture put Rudy on deck A at x 3500; D held to x 3929 lit the waystone (`checkpoint_name` "waystone"). Then three falls into the water between the ropes, from (6650, 700):

| After | Hearts | Rudy's x | Checkpoint |
|---|---|---|---|
| fall 1 | 2 | 3820 | waystone |
| fall 2 | 1 | 3820 | waystone |
| fall 3, his last heart | 3 | 300 | start |

So a fall that leaves him hearts puts him at the waystone's `SpawnPoint` (x 3820), and losing his last heart starts the level over from its opening, with full hearts and the waystone dark. That is GDD M-11, "When the last heart goes, by a hit or a fall, the level starts over from its opening, with full hearts … The waystones are dark again", built in Main for Level 1 and the same in every level (`main.gd:251-283`). A hit never moves him: only the last heart does. On Level 4, where arrows and pirates cost hearts by hits, that is how a player reaches the opening again. It is not a bug.

**The sword at x 500 and a second stand** (`probe_stand.gd`, the same copy with `SwordPickup` moved to x 500 and a second instance of `sword_pickup.tscn`, `Enemies/SwordStand`, at x 3950):
- Rudy at the start (300, 840) with no input for 30 frames: gear NONE, the pickup not taken. Holding D, he had the sword at x 454, about 20 frames later.
- Past the stand with the sword: the stand is not taken and stays visible (the pickup gives nothing to a Rudy with gear).
- After a fall: up at x 3820, gear NONE (M-08), the stand not taken. Holding D, he took the stand's sword at x 3909.
- After a second fall: gear NONE, the stand back, not taken and visible. Main's reset brings it back, as it does every child of `Enemies`.
- No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` in either log.

### R12.2 My decisions

| # | Question | Recommended | Other ways |
|---|---|---|---|
| K1 | **Where the sword is** | **`SwordPickup` at x 500**, 200 px right of the start and before pirate goblin A (x 700). Rudy sees it from where he appears and takes it in his first steps, about a third of a second at full speed. Every test that starts on Level 4 starts at x 300 and does not touch it | (b) at the `StartPoint` itself, so he has it on the level's first tick: every test that starts on Level 4 would then start with the sword, which changes what AR1–AR10, GC1–GC3 and every arrival check measure; (c) leave it at x 2300 |
| K2 | **After a fall past the waystone,** he gets up without gear (M-08), and the sword is far behind him | **A second sword stand, `Enemies/SwordStand`, at x 3950**, 130 px right of the waystone's `SpawnPoint`: Level 1's `sword_pickup.tscn`, unchanged, instanced under `Enemies`, so Main's reset after a death brings it back (R12.1). The GDD gives Level 4 two sword stands (:194). Main does not change: it takes one *named* `SwordPickup` (`main.gd:97`), but a pickup under `Enemies` needs nothing from it, as Level 2's health pack shows. R11.2's "Not built: a second sword stand" is corrected | (b) no second stand: after any fall from deck A on, he goes on without the sword unless he walks back 3300 px; (c) the stand on the pirates' ship instead, where it would not help after a fall at the gap |
| K3 | **Losing the last heart** | **No change.** M-11 is the GDD's rule, built for Level 1 and the same in every level. A hint that says why he is back at the start is not added either | (b) Main changed so that the last heart puts him at the lit waystone with full hearts: an X item to Main that changes every level, re-pins Level 1's start-over checks, and departs from M-11. If I want it, it is a revision of its own |

### R12.3 What changes

**R11.2's layout table:** the row `SwordPickup` becomes x 500, and a row is added after `Waystone`:

| Node | Where |
|---|---|
| `SwordPickup` | x 500 |
| `Enemies/SwordStand` (Level 1's `sword_pickup.tscn`) | x 3950 |

R11.2's first beat now reads "the level's `SwordPickup` at the start, before pirate goblin A"; "Not built" keeps only the second waystone.

**Files, all within Revision 11's footprint and X items:**
- `game/content/level_4/level_4.tscn`: `SwordPickup`'s position; the new node `Enemies/SwordStand`.
- `game/tests/level_routes/level_4.json`: its `about` text only ("take the sword at 500" in place of "take the sword at 2300"). Its keys and steps do not change: the route walks through x 500 and past the stand with the sword. Its `COUNTED:` line is expected to stay 1205; the gate measures it.
- `game/tests/test_level_4.gd` (X7): `SWORD_X` becomes 500, from this table; two checks are added, so it has 16.
- `game/tests/scorpion_rule_test.gd` (X8): `level_4_fresh()` also checks `SwordPickup` at (500, 840) and `Enemies/SwordStand` at (3950, 840), each not taken and visible, and counts 10 nodes under `Enemies` in place of 9. `LEVEL_4_FRESH`'s text says so. TM7, R14.5 and EC4 use it unchanged.

**The new checks**, expected values from this revision:

| ID | Checks |
|---|---|
| SW1 | Rudy at the start (300, 840) with no input for 30 ticks: gear NONE and `SwordPickup` not taken. Then D held: he has the sword before x 600, with one more `pickup` sound |
| SW2 | After a fixture walks Rudy past the waystone, lighting it, a fall into the water: he gets up at x 3820 with gear NONE, the stand not taken and visible. D held: he takes the stand's sword before x 4050, with one more `pickup` sound. After a second fall the stand is back: not taken, visible, at (3950, 840) |

**Mutations**, in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| a19 | `SwordPickup` back at x 2300 | SW1 |
| a20 | the stand a child of the level, not of `Enemies`, so Main never resets it | SW2 |

a1–a18 are rerun too. AR4's run to the left from x 4300 now passes the stand and takes its sword; AR4 still catches a hit, because a hit that takes the sword plays the `hurt` sound (M-09; AR6 measures it), and AR4 asserts no `hurt` sound. a18, which makes the arrow follow him, must still fail AR4.

**Nothing else changes:** not Main, `portal.gd`, `goblin.gd`, `sword_pickup.gd` or `.tscn`, `rudy.gd`, the walk test, the tools, the art or any other level. No other assertion is re-pinned.

### R12.4 How the session goes

1. This revision is added to the brief, as accepted.
2. The scene and the route's text; one import; `git status` shows nothing new outside Revision 11's files.
3. SW1 and SW2 in `test_level_4`, `level_4_fresh()`'s new lines, and mutations a1–a20.
4. The final rerun, as Revision 11's, inside the real-folder bracket, with the walk test twice; `HANDOFF.md` updated.

Then I play the level again, under `../play-home`. Commits are mine.

---

## Revision 13 — 2026-12-18, Level 4: where an archer may aim

**Status: accepted on 2026-12-18.** I read the draft, with Claude's sketch (`logs/level4-plan/probe-r13/aim_limits.png`, not committed), and accepted it as written, with Claude's recommendation for each of N1–N3 ("接受，开始做", "accept, start"), before the Level 4 session changed anything for it.

**Why.** When I accepted Revision 12, I also reported that the goblin archers shoot at any angle, straight up into the sky included, and that such an arrow flies on and never comes down, which breaks the look of physics ("现在的话都能往天上射，而且这个箭不会掉下来"). Arrows stay straight, with no gravity, as H1 chose; what I asked for is a reasonable range of angles. R11.2's archer aims at Rudy's chest wherever he is. Where this revision and R11.2 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in the Level 4 session, from my report, `game/content/level_4/archer.gd` and `arrow.gd`, R11.2's layout, and the prototype in R13.1. Every value is *proposed*.

### R13.1 The prototype

In a copy of this folder's `game/` and `scripts/` (with Revision 12 built) in the session's scratchpad, outside the repository, under the copy's own `HOME`. The diffs, the logs and a sketch (`aim_limits.png`) are in `logs/level4-plan/probe-r13/`.
- **The archer as built shoots into the sky.** With Archer E stomped and Rudy standing on yard B2 at (8600, 380), up and right of Archer D, D drew and shot at him 52.8° above level, and the arrow hit him (hearts 3 → 2). That is what I saw in play.
- **With the limits in R13.2**, the same Rudy never draws a shot from D in 300 ticks, and neither does a Rudy standing on the deck just past D's bow (88° below it). Placed on deck B at (9100, 840), 23° below, he draws one on the next tick. Moved up onto yard B2 during that draw, the arrow left the bow at exactly 15.000° above level, flew straight (at most 0.0001 px off its line) at 9 px a tick, and passed under his feet.
- **Nothing else moved.** `test_level_4`, with the three checks of R13.3 added, gave 19 PASS. The walk test gave 26 PASS, with `level_4: 1205` ticks and 0 hits, as before. AR3's aimed shot still passes 0.000 px from where Rudy's chest was, because a shot inside the limits is computed exactly as before.
- **Four mutations**, each caught (R13.3).

### R13.2 The rule, and my decisions

| # | Question | Recommended | Other ways |
|---|---|---|---|
| N1 | **The range of angles** | **From 15° above level to 75° below it**, measured at the bow, on the side the archer faces. It still faces Rudy in IDLE and DRAWING. 15° up lets an archer reach a Rudy a little higher than itself, as Archer C on the cargo covers yard B1 (about 13° up), and keeps every arrow on the screen: from the highest bow, Archer E's at y 308, an arrow rises at most 1080 × sin 15° ≈ 280 px within its range, so never above y 28. 75° down keeps it from shooting through the yard under its own feet | (b) 30° up: an archer under a yard can still hit Rudy on it (mutation a22: D hit him on yard B2 at 30°); (c) never up: Archer C could no longer reach yard B1, and an archer on a yard would only ever shoot down; (d) no lower limit |
| N2 | **Rudy outside that range** | **No draw starts.** The archer stays IDLE, still turning to face him, and its IDLE count runs on; as soon as he is inside the range (and in reach, and IDLE has lasted at least 72 ticks), it draws. So getting above or right under an archer is safe from it, which rewards reaching it, as H1 means | (b) it draws anyway and shoots along the nearer edge: it keeps its 2 s rhythm, but shoots arrows that cannot hit, half of them toward the sky; (c) it holds its full draw until he is inside: a new state, and a tell with no end |
| N3 | **Rudy leaves the range during a draw** | **The arrow leaves along the nearer edge** (15° up or 75° down), toward the side it faces. Every draw still ends in a shot, so the 0.6 s tell stays honest | (b) the draw is cancelled: a tell with no shot; (c) it aims at him anyway: the sky shot again |

**In R11.2's archer row**, "When IDLE has lasted at least 72 ticks and he is in range: DRAWING" becomes "When IDLE has lasted at least 72 ticks, he is in range, and his chest is within its aim (N1): DRAWING". **In the arrow row**, "aimed at Rudy's chest (64 px above his feet) as he is on that tick" gains: "held within the archer's aim: if his chest is outside it on that tick, the arrow leaves along the nearer edge (N3)". The arrow is otherwise unchanged: straight, 9 px a tick, at most 1080 px, through one-way shapes, bursting on solid timber or on Rudy.

"Within its aim": the line from the bow to his chest points ahead of the bow, on the side the archer faces, at most 15° above level and at most 75° below it. A chest level with the bow or behind it (on the archer's side of the bow) is outside.

### R13.3 What changes

**Files**, within Revision 11's footprint and X7:
- `game/content/level_4/archer.gd`: the range (15° and 75°), the check before a draw, and the clamp at release. A shot inside the range is computed as before. Its header follows.
- `game/tests/test_level_4.gd` (X7): three checks, so 19 in all; their expected values come from this revision and R11.2's layout.

**The new checks**, each on a fresh Main on which Archer E has been stomped first (it stands on yard B2, where the fixtures put Rudy):

| ID | Checks |
|---|---|
| AR13 | Rudy below the range: on deck B at (8420, 840), just right of Archer D's bow and 288 px under it (about 88° below level). For 300 ticks D stays IDLE, faces him (right), and its arrow stays hidden |
| AR11 | Rudy above the range: on yard B2 at (8600, 380) (about 42° above D's bow's level). For 300 ticks D stays IDLE, faces him, and its arrow stays hidden. Then on deck B at (9100, 840) (about 23° below): D enters DRAWING within 1 tick |
| AR12 | On D's draw's 12th tick, Rudy moved up onto yard B2 at (8600, 380): the arrow leaves from the bow (8410, 488) at 15° above level (within 0.1°), toward the right, and flies straight at 9 px a tick; it passes under him (hearts 3, no `hurt` sound) |

**Mutations**, in a copy outside the repository, each of which must make a check fail (measured in R13.1):

| # | Mutation | Fails |
|---|---|---|
| a21 | no range at all (R11.2's archer) | AR13, AR11, AR12 (the shot at 52.8° hit him) |
| a22 | 30° up in place of 15° | AR12 (the arrow left at 30° and hit him on yard B2) |
| a23 | it draws whatever the angle, and clamps at release | AR13, AR11, then the test stops: D was mid-cycle when it should have drawn |
| a24 | no lower limit (90°) | AR13; AR11 and AR12 then fail too, because D was mid-cycle and Rudy had lost a heart |

a1–a20 are rerun as well; AR1–AR10, PG1, SW1, SW2 and GC1–GC3 are expected to pass unchanged, as in R13.1.

**Nothing else changes:** not the arrow's script, the route, the walk test, Main, `goblin.gd`, `rudy.gd`, the art, any other level or any other assertion. The draw pose, the arrow art and the timings (36, 12 and at least 72 ticks) are as before.

### R13.4 How the session goes

1. This revision is added to the brief, as accepted.
2. The range in `archer.gd`; AR11–AR13 in `test_level_4`; one import.
3. Mutations a1–a24 in copies outside the repository.
4. The final rerun, covering Revisions 12 and 13, inside the real-folder bracket, with the walk test twice; `HANDOFF.md` updated.

Then I play the level again, under `../play-home`. Commits are mine.

---

## Revision 14 — 2026-12-18, Level 3 as one level: Giant Wood and the dunes, before anything is edited

**Status: accepted on 2026-12-18.** I read the draft, with Claude's layout sketch (`logs/l3one-plan/level_3_layout.png`, not committed), and accepted it as written, with Claude's recommendation for each of J1–J6 ("接受，开始做", "accept, start"), before anything was edited for it.

**Why.** On 2026-12-18 I played Level 4 under `../play-home` and said that the dunes feel odd standing alone as a level (Revision 12, "Why", item 3). The GDD makes Level 3 one level, "Giant Wood to the dunes": "forest, then desert, to an oasis" (`../assignment-8/pitch/GDD.md:161`, `:193`, `:210-212`). The game has it as two list entries, `giant_wood` and `dunes`, each with its own end card, time and save entry. Three earlier decisions led there:
- Revision 1's section 9 made Giant Wood "an entry of its own, so the dunes, their scorpions and their tests stay as they are";
- Revision 9's G2 put the quicksand at Giant Wood's end for the same reason;
- section 1 foresaw this change: "If the dunes become the desert half of Level 3, they move in the level order. The scorpion's code does not change" (`CHANGE-BRIEF.md:54`).

Revision 10's L1 runs the levels one at a time. This change belongs between Level 4's merge (`c90413de`) and Level 5. The shield session waits for it, since both touch Giant Wood. This revision lays out the options, lists every assertion that changes, and says what happens to section 1, the audit, R15, my save and Assignment 9's frozen tests.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in a session of its own, from these sources:
- the GDD (`:161`, `:193`, `:210-212`, the look at `:279`);
- sections 1, 6 (P1), 8 and 9, and Revisions 2 (R2.3), 4, 5, 9, 10, 11 and 12;
- this folder's code at `c90413de`;
- the probes in R14.1.

Every value is *proposed*. Decisions J1–J6 (R14.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R14.1 The probes

**The start rerun** (`logs/l3one-start/rerun/`; the script is `logs/l3one-gate/run_all.sh`, Level 4's with its paths taken from the environment). Every test `HANDOFF.md` lists was rerun inside the real-folder bracket, in its form, after a fresh import of the three projects (exit 0 each):
- every game test exited 0 with `HANDOFF.md`'s counts: R13 9 PASS in 1328 frames, R14 6 PASS in 842, the end card 9 PASS in 1664, `test_giant_wood` 17 PASS in 2997 and `test_level_4` 19 PASS in 3051, scratch and plain;
- the walk test passed 26 checks twice, with the same `COUNTED:` lines: Level 1 734, Level 2 931, Giant Wood 926, the dunes 481, Level 4 1205; 0 hits;
- the audit's digest was `3793a39b…`, unchanged;
- RF1–RF4 passed on my `progress.json`: 168 bytes, `99dac845…389402`, unchanged;
- the solution passed 3/3 on each exercise, and the starter failed 2, 1 and 2, on assertions;
- both self-tests passed, and `--check` gave 11, 13 and 20 `stand-in`;
- no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`. The only `ERROR:` lines were "N resources still in use at exit" and WR6's `level_9`.

The cost scripts are not asserted and differ by noise: 0.0045 ms per scorpion (at most 0.0048), and effect B +0.0025 ms, with ranges apart this time.

**The suite probe** (`logs/l3one-probe/suites/`; the candidate's diff is `logs/l3one-probe/candidate/candidate.diff`).
- **The copy:** this folder's `game/`, `scripts/`, `tools/` and `teach/`, copied to the session's scratchpad, outside the repository, and imported there.
- **The candidate is option (a)'s level** (R14.3), without new art:
  - `dunes` leaves `levels.gd`'s list;
  - `giant_wood.tscn` grows the desert half: SandC to x 9460, QuicksandC from 9460 to 9980, SandD from 9980 to 11760, the gap, then SandE from 11960 to 12760;
  - ScorpionA–D are instanced from `scorpion.tscn` at 8960, 10560, 10860 and 11510, with the dunes' seeds;
  - `Enemies/SwordStand` at 5850;
  - the circle moves to 12460 and the right bound to 12760;
  - Giant Wood's route gains the desert steps: the dunes' route moved 7660 px, with two hops through QuicksandC.
- **How it ran:** every suite, in the start rerun's order, under the copy's own scratch `HOME`, through the copy's own wrapper, never with the real-folder pair.

**What passed:** every suite but the seven below, at its count, frame counts included:
- `test_giant_wood`, 17 PASS in 2997 frames;
- R1–R12 and R15;
- the audit, digest `3793a39b…`;
- `test_menu_pause`, TP5 and TP6 on the dunes;
- `test_save_read`, `test_save_newer` and the round trip;
- every earlier layer, and the teaching projects.

The walk test gave `RESULT PASS: 21 checks, 0 failed, 4787 frames` twice, with the same `COUNTED:` lines: `level_1: 734`, `level_2: 931`, `giant_wood: 1329`, `level_4: 1205`. Level 3 had 0 hits and 3 hearts at the circle. The extended route worked on its first run.

**What failed:**

| Suite | Result | How |
|---|---|---|
| `test_levels_list` | 5 checks, 4 failed | LV1 (`["level_1", "level_2", "giant_wood", "level_4"]`); LV2 and LV3, whose sample id is `dunes` (`path_of("dunes")` and `id_of_path(dunes.tscn)` now give `""`); LV4 (`giant_wood.tscn -> level_4.tscn`, `dunes.tscn -> ""`) |
| `test_menu_title` | 9 checks, 1 failed | TM8: its fixture's only completed level is `dunes`, now an id outside the list. Continue is then hidden, as decision B and TM9 say, so "focus Quit after ↓". TM7 passes: its fixture also holds `dunes`, but every id in the list has a best, so Continue runs Level 4 |
| `test_scorpion_r13_go_on` | 6 checks, then an abort | `setup: Rudy did not reach Giant Wood's circle (at (9208.447, 839.9322))`. `NEAR_PORTAL_GW` (8400) is now 4060 px from the circle, and scorpion A stands between. R13.9, R13.7 and R13.8 did not run |
| `test_scorpion_r14_flow` | 6 checks, 2 failed | R14.4: the dunes' card now ends `Press Enter to return to the title`. R14.5: Enter there gave the title over Level 1, not Level 4. Main treats a scene the list does not hold as the last level (`levels.gd:51-56`, `main.gd:351`, `:359-362`). R14.1–R14.3 and R14.6 pass |
| `test_menu_end_card`, scratch and plain | 2 checks, then an abort | the same fixture: `setup: Rudy did not reach Giant Wood's circle`. EC4, EC3, EC5 and EC6.1–EC6.4 did not run |
| `test_save_game_best` | 4 checks, 1 failed | SG4: a finished dunes Main records under `id_of_path(dunes.tscn)`, which is now `""`. `Progress.record()` refuses it (`progress.gd:198-200`), with a new line, `ERROR: Progress.record:  is not in the level list`, and the file has no `dunes` key |
| `test_save_write` | 6 checks, 1 failed | WR1: `Progress.record("dunes", 1200)` gives `UNKNOWN_LEVEL`, with `ERROR: Progress.record: dunes is not in the level list` |

No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` appeared in any output.

**Passes, but stops testing what it says:** NW2 (`test_save_newer.gd:25-29`). It records `level_1` and `dunes` on a newer-version file and asserts that neither is written. A record of `dunes` can no longer be written in any case, so its half of NW2 now tests nothing. The `level_1` half still does. Found by reading.

**The fixture, moved** (`logs/l3one-probe/step2/`). With `NEAR_PORTAL_GW` alone moved to (12160, 840), 300 px left of the new circle, the next failures were:
- R13: `setup: Enter on Giant Wood's card did not go on to the stretch (level res://content/level_4/level_4.tscn)`;
- the end card: `setup: Rudy did not reach the dunes's circle (at (5308.484, 839.9322))`, placed at the dunes' fixture spot on Level 4.

Both are R14.6's rows, as predicted.

**The stretch is the dunes, moved** (`probe_equiv.gd` and `.tscn` in `logs/l3one-probe/step2/`). A probe scene loaded `dunes.tscn`, and the candidate's `giant_wood.tscn` 4000 px lower, side by side with no Main. It cast a ray at every 2 px, from 10 px above the walk line to 10 px below, on the world layer, as the scorpion's own ground probe does (`scorpion.gd:67-68`, `:288`). It found:
- each of ScorpionA–D at its dunes twin's x + 7660, on y 840, with the twin's `rng_seed`;
- the same ground at all 341 points under each scorpion's territory, ±340 px;
- the same ground at all 2071 points from x 960 to 5100 in the dunes (8620 to 12760 in Level 3);
- no quicksand pit within any territory, widened by the scorpion's 36 px half-width;
- the circle and the right bound each at the dunes' + 7660.

Three mutations, each applied alone, were each caught: D's seed set to its new x, QuicksandC moved into A's territory, and the gap's far bank 20 px closer. The last one was caught only after the comparison was widened from the territories to the whole stretch.

A still quicksand pit reads as ground to such a ray, so the whole-stretch comparison passes over QuicksandC. That is why the pits are checked by position.

**A new id** (`logs/l3one-probe/step2/id_level_3_tools.txt`). With the list's `giant_wood` renamed `level_3` in the copy, both tools refused Giant Wood's manifest:
- `python3 tools/draw_stand_ins.py --check giant_wood` exited 1, with `FAIL manifest: level 'giant_wood' is not in game/app/levels.gd's list`;
- `make_placeholders.py --check` did the same (`make_placeholders.py:182-184`).

### R14.2 The decisions

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| J1 | **What "one level" is** | **(a) One scene.** Giant Wood's scene grows the desert half. ScorpionA–D are instanced from `scorpion.tscn`, whose code does not change. QuicksandC lies between scorpions A and B, so quicksand and scorpions come together. The circle stands by an oasis (GDD :212). `dunes` leaves the list. `dunes.tscn` stays, unchanged, as the stage of Assignment 9's rule tests R1–R15 and the audit. No change to Main, Rudy, the HUD, the save module, the walk test or the tools. The probe shows what fails (R14.1) | **(b) Two scenes, one level.** Giant Wood's circle hands over to the dunes with no end card, and the time, the save and the card come once, at the oasis. It needs X items to Main, to `levels.gd`'s shared helpers and to the walk test, and either a way to carry hearts and gear through a reload or a refill at the seam (R14.8). **(c) Keep both entries**, and change only what the two cards say (R14.8). Not probed |
| J2 | **The level's id** | **Keep `giant_wood`,** with its folder, art, stand-in module, record and route. The id is never shown to the player. A save written before this change that completed the forest-only level keeps that best, about 15.4 s, against the new level's 22.2 s. So "New best" would never show for it. My real save has no `giant_wood` entry: Revision 4 records `level_1` and `dunes`, and its SHA-256 has not changed since. Only the `../play-home` saves have one; deleting a play-home folder is my call | (b) **a new id, `level_3`:** every old save would rightly show Level 3 as not done. But the probe shows that both tools refuse Giant Wood's manifest once `giant_wood` leaves the list. So the folder, the manifest's `level`, `tools/stand_ins/giant_wood.py`, `art/stand_ins.json`, the route, `GIANT_WOOD` and every `.import` file's paths would move too, and TM7's fixture would re-pin |
| J3 | **What the desert half is** | **The dunes' stretch, copied 7660 px right,** from scorpion A's territory to the right bound, with the dunes' seeds and the dunes' gap. QuicksandC fills the 1000 px between A's and B's territories, where the dunes had their sword and waystone. Every relative distance the rule tests, the audit and R15 measured on the dunes holds there, and DS1 asserts it (R14.5). It plays as the dunes do, which my route shows: the same jumps at the same offsets reach the circle with 0 hits | (b) **a new desert,** with quicksand inside scorpions' territories, the GDD's "together" taken literally. A scorpion's ground ray reads a still pit as ground (R14.1), so it would chase onto the sand and stop once the sand sinks more than 10 px under its feet. That is untested. Neither the rule tests nor the audit would then describe anything in play. (c) **the stretch copied without QuicksandC**, which drops the GDD's "then quicksand and scorpions together" |
| J4 | **The sword after a fall in the desert** | **A second stand, `Enemies/SwordStand`, at x 5850,** 130 px right of the waystone's `SpawnPoint` (x 5720). It is Level 1's `sword_pickup.tscn`, unchanged, under `Enemies`, so Main's reset brings it back: Level 4's Revision 12 pattern. The GDD gives Level 3 two sword stands (:193). A Rudy who still has the sword passes it and leaves it | (b) **none:** after any fall past the waystone, he faces four scorpions with no sword, unless he walks back 3500 px. (c) **at the dunes' sword place** (2000 + 7660 = 9660), which is QuicksandC under J3 |
| J5 | **How the desert looks** | **Two new stand-ins in Giant Wood's manifest,** drawn by `tools/stand_ins/giant_wood.py`. `ENV-DUNES-SKY` is a hard bright noon over dunes, with palms far off (GDD :279). `ENV-OASIS` is palms and a pool, drawn behind the circle as art only. A small script in Giant Wood's folder, `backdrop_fade.gd`, fades the desert sky in over the forest's as the camera passes x 5800 to 6400. It reads the viewport's camera and writes only its two sprites' `modulate.a`. No test reads pixels; I judge it in play | (b) **keep the forest sky over the desert,** as Giant Wood's sand has it now. (c) **only the oasis,** without a second sky |
| J6 | **R14 on the dunes' stage** | **R14 stays on the stage, and R14.4 and R14.5 re-pin to what Main does at the end of a scene outside the list.** The card says `Press Enter to return to the title`, and Enter gives the title over Level 1, with New journey focused and Rudy WAITING. That is Run 4's wording, and the code's rule for any path not in the list (`levels.gd:51-56`). Level 3's card, a middle level's, is read by R13.7, EC4, LW4 and LW5 | (b) **move R14.4 and R14.5 to Level 3:** a fixture starts Level 3 near its circle, while R14.1–R14.3 and R14.6 stay on the stage. R14 would then run on two scenes for one rule. (c) **put the dunes back in the list after Level 3:** the stage would be a level again, which is the opposite of J1 |

### R14.3 Level 3 as it will be built (J1 (a), J3–J5)

**The GDD's beats** (`GDD.md:210-212`), and what is built. The forest is Revision 9's, unchanged:

| # | GDD | Built |
|---|---|---|
| 1 | the forest; waystone 1 at the forest's edge | as Revision 9 built it, x 0 to 5800, with the waystone at 5600 |
| 2 | quicksand pits, where Rudy sinks at 40 px/s | QuicksandA and B, as Revision 9 built them; the half-height jump stays unbuilt (G2) |
| 3 | scorpions under ripples in the sand | ScorpionA, alone, at 8960 |
| 4 | then quicksand and scorpions together | QuicksandC, right after A's territory; then B and C together, and D before the gap, as in the dunes |
| 5 | a health pack on a dune crest | not built: the level's pack stays on the canopy branch (G4) |
| 6 | waystone 2 | not built: Main takes one `Waystone` (`main.gd:95`). The second sword stand (J4) stands by waystone 1 instead |
| 7 | the teleport circle by the oasis water | the circle at 12460, with `ENV-OASIS` behind it (J5) |

**The layout.** This revision changes only these rows of R9.2's table and adds rows. Every other node stays where R9.2 put it. The walk line is y 840.

| Node | Was (R9.2) | Now |
|---|---|---|
| `Ground/SandC` | x 7960 to 9100 | x 7960 to 9460 |
| `Hazards/QuicksandC` (Giant Wood's `quicksand.tscn`, unchanged) | — | x 9460 to 9980, width 520 |
| `Ground/SandD` | — | x 9980 to 11760 |
| the gap | — | x 11760 to 11960, no ground; a fall |
| `Ground/SandE` | — | x 11960 to 12760 |
| `Enemies/SwordStand` (`sword_pickup.tscn`) | — | x 5850 |
| `Enemies/ScorpionA`, `B`, `C`, `D` (`scorpion.tscn`) | — | x 8960, 10560, 10860, 11510; `rng_seed` 1300, 2900, 3200, 3850, the dunes' |
| `Portal` | x 8700 | x 12460 |
| `Bounds/Right` | x 9100 | x 12760 |
| `PitShade` | to x 9100 | to x 12760 |
| art only | — | `ENV-OASIS` behind the circle, from x 12560; `Sky/DunesBackdrop` faded in from x 5800 to 6400 |

**The dunes' nodes, moved 7660 px.** Scorpion A's 1300 becomes 8960, and its territory 8660–9260. B's 2900 becomes 10560, C's 3200 becomes 10860, and D's 3850 becomes 11510, with D's territory 11210–11810. The gap at 4100–4300 becomes 11760–11960, the circle at 4800 becomes 12460, and the bound at 5100 becomes 12760.

The dunes' sword at 2000 and waystone at 2300 are not copied. That space holds QuicksandC, 200 px clear of A's territory and 280 px clear of B's.

`logs/l3one-plan/level_3_layout.png` draws the whole level, its desert half, and the dunes under it, lined up.

**The things:**

| Thing | Rule |
|---|---|
| Scorpion | `scorpion.tscn`, as the dunes instance it, with `rng_seed` set in the scene. `scorpion.gd`, `scorpion.tscn` and `scorpion_debug.gd` do not change (section 1). Its rules are R1–R15, measured on the dunes' stage |
| Quicksand C | Giant Wood's `quicksand.tscn`, unchanged, with Revision 9's rule |
| Second sword stand | Level 1's `sword_pickup.tscn`, unchanged, under `Enemies` (J4) |
| Desert sky (`backdrop_fade.gd`, Giant Wood's folder) | A second `Sprite2D` in `Sky`, `DunesBackdrop`, with `ENV-DUNES-SKY`. Each frame its `modulate.a` is 0 left of camera x 5800, 1 right of 6400, and linear between. It reads `get_viewport().get_camera_2d()` and writes nothing else |
| The route | `game/tests/level_routes/giant_wood.json` gains the desert's steps, as the probe ran them: the dunes' route moved 7660 px, with two hops through QuicksandC. `max_ticks` becomes 2600 and its `about` says so. The probe counted 1329 ticks |

**Art** (two rows added to `game/content/giant_wood/art/placeholders.json`, made and drawn as Revision 9's were):

| Name | Kind, shape | Texture px | Density | Origin | Stand-in look |
|---|---|---|---|---|---|
| `ENV-DUNES-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | a hard, bright noon: pale hot sky; low dune ridges; a few palms far off; heat shimmer; the band behind Rudy (y 600–840) calm; opaque |
| `ENV-OASIS` | ENV, rect | 800 × 560 | 2 | 0, 520 | two or three palms and a still pool, its bottom edge on the walk line, drawn behind the circle |

That makes 15 rows. Mipmaps are on for `ENV-OASIS` and off for the sky (R5.2). `--check giant_wood` then gives 15 `stand-in`.

### R14.4 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X9 | `game/app/levels.gd`: the `dunes` entry leaves the list, and Giant Wood's comment says it is Level 3, Giant Wood to the dunes. The helpers do not change | A level session adds an entry; removing one changes the shared list (R5.4) |
| X10 | `test_giant_wood` gains DS1–DS3 (R14.5) | Level 3's desert half needs checks of its own, and DS1 ties it to the stage the rule tests use |
| X11 | The re-pins of R14.6, in eight test files: `test_levels_list`, `test_menu_title`, `test_scorpion_r13_go_on`, `test_scorpion_r14_flow`, `test_menu_end_card`, `test_save_game_best`, `test_save_write` and `test_save_newer` | Removing the dunes from the list changes where Giant Wood's card leads, what the stage's card says, and which ids can be saved |
| X12 | `game/tests/scorpion_rule_test.gd`: `NEAR_PORTAL_GW` becomes (12160, 840), 300 px left of the new circle. New: `LEVEL_3_SCORPIONS`, ScorpionA–D's x in R14.3, and `level_3_scorpions()`, the `Scorpion` children of the running level's `Enemies`. `scorpions()` (`:142`) casts every child and stays as it is, for the dunes | Tests that reach Level 3's circle or read its scorpions |

**Used, not changed:** `scorpion.tscn`; Giant Wood's `quicksand.tscn` and `wood_ground.gd`; Level 1's `sword_pickup.tscn`, `waystone.tscn` and `portal.tscn`.

**Nothing else changes:**
- the scorpion's three files;
- `dunes.tscn`, its positions and seeds (section 1);
- `game/tests/level_routes/dunes.json`, which stays, unused by the walk test, as the record of how the stage is crossed;
- Main, `rudy.gd` and `rudy.tscn` (L2), the HUD, the save module and its format;
- the walk test, `tools/make_placeholders.py` and `tools/draw_stand_ins.py`;
- Level 1, Level 2, Level 4;
- `game/shaders/`, the wrapper and `teach/`.

### R14.5 What the tests read, and `test_giant_wood`'s new checks

**R9.4's row "Giant Wood's things" gains:**
- a scorpion's `state`, position, `visible` and exported `rng_seed`;
- a quicksand pit's exported `width`;
- the stand's `taken` and `visible`;
- ray queries against the world layer, as the scorpion's own probe makes them;
- for DS1 only, `dunes.tscn` loaded beside `giant_wood.tscn` with no Main, read the same way.

Tests still never call a scorpion's `_decide()` or `_enter()`, never set a `state`, and never read a member whose name starts with `_`.

| ID | Checks |
|---|---|
| DS1 | **The desert half is the dunes' stretch, moved 7660 px.** ScorpionA–D are each at the dunes twin's x + 7660, on y 840, with the twin's `rng_seed`. From the dunes' x 960 to 5100, every 2 px (2071 points), a ray from 10 px above the walk line to 10 px below finds ground in Level 3 exactly where it does in the dunes. No quicksand pit overlaps any scorpion's start ± 336 px. The circle and the right bound are each at the dunes' + 7660 |
| DS2 | **After a fall, Level 3 is fresh.** Rudy walks to scorpion A until it is CHASING; then a fixture puts him 100 px left of the gap and D held drops him into it. Once he is up again, every scorpion is BURIED, visible and at its start, and every mushroom, the pack and the stand are back. This is Main's reset over an `Enemies` that holds all four kinds |
| DS3 | **The second stand.** A fixture walks Rudy past the waystone, lighting it, and he falls into the gap. He gets up at x 5720 with no gear, and the stand is not taken and visible. D held: he takes its sword before x 5950, with one more `pickup` sound. After a second fall the stand is back: not taken, visible, at (5850, 840) |

That makes 20 checks. **Mutations**, in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| j1 | ScorpionD 50 px right | DS1 |
| j2 | D's seed set to its new x, 11510 | DS1 (the probe caught it) |
| j3 | QuicksandC moved into A's territory, at 9200 | DS1 (the probe caught it) |
| j4 | the gap's far bank 20 px closer | DS1 (the probe caught it, over the whole stretch) |
| j5 | ScorpionB a child of the level, not of `Enemies` | DS2 |
| j6 | the stand a child of the level, not of `Enemies` | DS3 |
| j7 | no stand | DS3 |

### R14.6 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. R13.7, R13.9, R14.4 and R14.5 are within R2.3's exceptions to section 1 (R13.3–R13.9, R14.4–R14.6).

**Re-pinned**, because the dunes leave the list and Level 3 holds the scorpions:

| Where | Now | After |
|---|---|---|
| LV1 (`test_levels_list.gd:28`) | `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4` | `level_1`, `level_2`, `giant_wood`, `level_4` |
| LV2 (`:29`) | `path_of`: Level 1's path; the dunes' path for `dunes`; `""` for `level_9` | Level 1's path; Giant Wood's for `giant_wood`; `""` for `dunes` and for `level_9` |
| LV3 (`:31`) | `id_of_path`: `""` and Level 1's path are `level_1`; `dunes.tscn` is `dunes`; `main.tscn` is no level | the same, except that `giant_wood.tscn` is `giant_wood`, and `dunes.tscn`, the stage, is no level |
| LV4 (`:34-38`) | … after Giant Wood, the dunes; after the dunes, Level 4; after Level 4, nothing | … after Giant Wood, Level 4; after Level 4, nothing; after `dunes.tscn`, nothing |
| R13.9 (`test_scorpion_r13_go_on.gd:187-198`) | the stretch, reached from Giant Wood's card, has its four scorpions, every one BURIED at `SCORPION_STARTS` | Level 3, reached from Level 2's card, has its four scorpions, every one BURIED and visible at `LEVEL_3_SCORPIONS` on the ground line, read through `level_3_scorpions()` |
| R13.7 (`:200-214`) | the dunes' card: `Level complete`, the time, `Press Enter to go on`; → and D do nothing there | Level 3's card, reached from `NEAR_PORTAL_GW`: the same lines, and → and D do nothing there. The expected value is unchanged; the card it reads changes |
| R14.4 (`test_scorpion_r14_flow.gd:96-112`) | the dunes' card has a middle level's lines | the dunes, a scene outside the list, end as the last level does: `Level complete`, the time, `Press Enter to return to the title` (J6) |
| R14.5 (`:114-131`) | Enter there goes on to Level 4, with `level_4_fresh()` | Enter there gives the title over Level 1: a new Main, `Main.level_path` `""`, `title_shown` false, New journey focused, Rudy WAITING, 3 hearts, no gear. That is Run 4's wording (J6) |
| EC4 (`test_menu_end_card.gd:166-190`) | the dunes' card: `Time · Best · New best` and `Press Enter to go on`; Enter goes on to Level 4, with `level_4_fresh()` | Level 3's card: the same lines, and the same arrival in Level 4, with `level_4_fresh()` |
| SG4 (`test_save_game_best.gd:59-71`) | completing the dunes writes its best under `dunes`, and Level 1's stays | completing Level 3, from `NEAR_PORTAL_GW` on a fresh Giant Wood Main, writes its best under `giant_wood`, and Level 1's stays |

**Fixtures:**

| Where | Now | After |
|---|---|---|
| R13.9's path (`test_scorpion_r13_go_on.gd:164-185`) | Level 2's card, Enter, Giant Wood from `NEAR_PORTAL_GW`, its card, Enter, then the dunes | Level 2's card, Enter, then Level 3. The Giant Wood card step goes. R13.8 runs after R13.7 as before |
| EC4's path (`test_menu_end_card.gd:133-164`) | Level 2's card, Giant Wood's card (tick count reset), then the dunes from `NEAR_PORTAL_DUNES` | Level 2's card, then Level 3 (tick count reset), then its circle from `NEAR_PORTAL_GW`. EC3, EC5 and EC6 start from the printed fixture as before |
| TM8 (`test_menu_title.gd:116-120`) | only `dunes` completed; Continue runs Level 1 | only `giant_wood` completed; Continue runs Level 1, the expected value unchanged |
| WR1 (`test_save_write.gd:24-30`) | `record("dunes", 1200)`; the file keeps `level_9` and `level_1` beside the new `dunes` | `record("giant_wood", 1200)`; the same, beside the new `giant_wood`. Three entries |
| NW2 (`test_save_newer.gd:26`) | the second record is `dunes` | `giant_wood`, so that both halves can be written but for the newer file |

**Follows,** with no change of its own: R13.7 and R13.8 follow R13.9's path, and EC4, EC3, EC5 and EC6.1–EC6.4 follow EC4's fixture (R14.1).

**Still passing, as the probe showed:**
- LV5;
- LW0–LW5, which follow the list: 21 checks with four levels;
- TM7. Its fixture's `dunes` is now an id outside the list, as in my own save, and Continue still runs Level 4 with `level_4_fresh()`;
- R13.1–R13.6, and R14.1–R14.3 and R14.6 on the stage;
- R1–R12, R15 and the audit on the stage;
- TP5 and TP6;
- `test_save_read` and the round trip. They ask `is_completed("dunes")`, which reads the file's entries whatever the list holds (`progress.gd:123-124`);
- `test_giant_wood`'s 17 checks;
- every other suite, at its count.

**`level_4_fresh()`'s callers:** TM7 and EC4 still call it; R14.5 no longer does. `scorpions_fresh()` (`menu_test.gd:97`) stays in use: TP5 and TP6 read it on the stage (`test_menu_pause.gd:119`).

**Left in place, unused afterwards:**
- `NEAR_PORTAL_DUNES` (`save_game_test.gd:20`, `test_scorpion_r13_go_on.gd:43`);
- the dunes branch of `test_menu_title.gd`'s `_continue_to()` (`:148-149`, `:157`), already unused since Level 4 re-pinned TM7;
- Level 4's leftover `TO_TITLE_LINE` and `NEW_JOURNEY`, which R14.4 and R14.5 use again in `test_scorpion_r14_flow.gd`.

### R14.7 What this means for section 1, the audit, R15, my save and Assignment 9's tests

**Section 1** says that since Assignment 9 the scorpion "has lived in the desert stretch, `game/content/dunes/dunes.tscn`, which the real `Main` (`game/app/main.gd`) runs in Level 1's place". Under J1 (a), that becomes:
- the scorpion plays in Level 3's desert half, `giant_wood.tscn`, as ScorpionA–D, the dunes' four moved 7660 px with the dunes' seeds;
- `dunes.tscn` is the stage of the rule tests, which load it by path. It is unchanged and no longer in the list, so a player never reaches it;
- the dunes' positions and seeds do not change, and neither does the scorpion's code. The copy has the dunes' seeds, not its own start x.

Section 1's table changes in three rows:

| Row | Becomes |
|---|---|
| Continue | goes into Level 3 at its start, not into the scorpions |
| The end-card chain | Enter on Level 2's card enters Level 3 |
| Persistence | finishing Level 3 saves it under `giant_wood` |

The row "Later levels (D6)" is what this revision does.

**The audit (P1)** measures the stage: its digest is unchanged, `3793a39b…`. Its part (b) is about D's territory reaching the gap, where a hit from D's side can knock Rudy in. DS1 asserts that Level 3's D and gap have exactly that geometry, so what the audit found holds in play by construction. Under J3 (b), a new desert, it would not.

**R15** (a territory of 300 px either side) is measured on the stage. DS1 makes Level 3's territories the same, with the same ground under each.

**My real save** holds a `dunes` key; its contents are never read, by me or by a test (Revision 4, RF1–RF4).
- Under (a), `dunes` becomes an id outside the list. S3 keeps such an id and writes it back unchanged on my next save; WR1 has checked that since Run 2a.
- Continue still shows, because `level_1` is completed, and it runs Level 2, as now.
- The dunes' best stays in the file, unused. `giant_wood` has no entry, so my first Level 3 time is a first completion.
- RF1–RF4 keep listing the file by size and SHA-256 only.

**What Assignment 9's frozen tests still cover:**
- R1–R12 and R15, the scorpion's every rule;
- the audit;
- R14.1–R14.3 and R14.6: falls, the waystone and a defeat, on the stage.

None of these run on the level a player plays any more. What ties them to play is DS1, which shows that every scorpion in Level 3 has the stage twin's ground under its territory and the twin's seed. Then for the same Rudy relative to it, the scorpion's state, motion and give-up draws are the same. That is an inference from the code, which reads only Rudy's distance, the ground ray, its territory and its seed: `scorpion.gd:54`, `:203`, `:268-293`. In Level 3 itself, these measure it directly:
- R13.9 (all four BURIED on arrival);
- DS2 (fresh after a fall);
- the walk test (crossed with 0 hits).

### R14.8 The other two options, not chosen and not probed

**(b) Two scenes, one level.** The list gains a second part for Giant Wood, so `id_of_path(dunes.tscn)` gives `giant_wood`. Giant Wood's circle loads the dunes with no card.

**X items:**
- **`levels.gd`'s helpers:** a part's next path, and an id for both parts. These are shared by every level session.
- **Main:**
  - no record, card or celebration at a first part's circle;
  - `_play_ticks` and the lit waystone carried through the reload, as static state;
  - M-11 restarting the level at Giant Wood's start after the last heart goes in the dunes;
  - Restart level (M5) and Continue (M3) going to the first part.
- **Hearts and gear through the seam.** Rudy's hearts and gear have one writer, `rudy.gd`, and `heal()` only adds one. Carrying them needs a new public method on Rudy, which section 8 and L2 freeze; otherwise Level 3 refills his hearts and empties his hands mid-level.
- **The walk test:** a route that crosses a reload (R5.3, decision 5).

**Re-pins, predicted from reading:**
- LV1–LV4;
- TM8, WR1 and NW2, as in (a);
- R13.9's path and EC4's fixture, through a seam instead of a card;
- SG4, under `giant_wood`.

R13.7, R14.4 and R14.5 would stand as written, since the dunes' card would be Level 3's, a middle level's. So would `level_4_fresh()`'s three callers.

**What it keeps.** Section 1 stays literally true. The rule tests, the audit and R15 measure the scenes a player plays. My save is as in (a).

**What it costs.** Main and the shared helpers change for one level, and so does Rudy or the hearts rule. The fade at the seam stays.

**(c) Keep both entries, change only the cards.** For example, the list gains a display name, Giant Wood's card reads "Level 3 · Giant Wood" and "Press Enter to go on to the dunes", and the dunes' card reads "Level 3 · The dunes".
- **X items:** `levels.gd`'s entries and Main's `_end_card_lines()` (`main.gd:344`).
- **Re-pins:** every check that reads those two cards' lines exactly. That is LW4 for both, which then needs a rule per level (a change to the walk test), R13.7, R14.4 and EC4; and more if the first line changes for every level.
- **What stays:** two cards, two times, two saves and two list entries. Section 1, the audit, R15, the rule tests and my save are unchanged.

It relabels Level 3. It does not make it one level, which is what I asked about.

### R14.9 How the session goes (under J1 (a))

1. This revision is added to the brief, as accepted, with my choices for J1–J6.
2. **Level 3, in this session's worktree, from `c90413de`:**
   - X9 in `levels.gd`;
   - the two art rows: the manifest, `make_placeholders.py`, one import, mipmaps, a second import;
   - the two drawings in `tools/stand_ins/giant_wood.py`, then `--check giant_wood` (15 `stand-in`), one import, and a listing showing no `.import` file changed;
   - the scene's rows in R14.3 and `backdrop_fade.gd`;
   - the route.

   **Gate:** every suite runs. Exactly R14.1's failures appear, each as it shows. The walk test passes 21 checks twice, with the same `COUNTED:` lines and Level 3 at about 1329 ticks. Anything else stops the work until I decide.
3. **A mock screen:** frames of the desert half, the oasis and the sky's fade, composed in Pillow at the scene's positions, kept under `logs/` for me to look at before I play.
4. DS1–DS3 in `test_giant_wood`, then mutations j1–j7.
5. The re-pin, exactly R14.6's rows, with X12's constant and helper. Each re-pinned file's header says what Revision 14 changed.
6. The final rerun, inside the bracket, with the walk test twice. Then `HANDOFF.md`:
   - "How a level session uses the contract", carried forward;
   - what this session learned;
   - what is stale in `CLAUDE.md`: the list, "Project context"'s dunes and Giant Wood bullets, the test list, and section 1's claim;
   - a prediction for Level 5: LV1, LV4 and TM7 only, as Level 4's handoff predicts, with Level 3 now after Level 2.

Then I play Level 3 under `../play-home`; that folder's old `giant_wood` best is stale (J2). Commits are mine. The shield session starts after this is merged.

---

## Revision 15 — 2026-12-19, Rudy's shield block, before anything is edited

**Status: accepted on 2026-12-19.** I read the draft and accepted it as written, with Claude's recommendation for each of B1–B9 ("接受，按照你说的建议做", "accept, do it as you recommended"), before anything was edited for it. In the same message I told Claude to move the shield session's worktree onto the right branch (R15.8, step 2).

**Why.** On 2026-12-18 I asked for Rudy to have a shield that blocks ranged attacks, starting from Level 3 ("给 Rudy 加一个盾牌格挡远程攻击，从第三关开始"). Two levels have ranged attacks today:
- Giant Wood's mushrooms puff spores (`game/content/giant_wood/spore.gd`);
- Level 4's archers shoot arrows (`game/content/level_4/arrow.gd`, aimed within 15° up to 75° down, Revision 13).

Level 1's goblins and spikes, Level 2's grey goblins, beetles and crumbling ledges, and the desert half's scorpions are all touch or melee only.

The GDD designs this move (`../assignment-8/pitch/GDD.md`):
- **M-05, Block** (`:102`): hold to raise the shield toward the way he faces. It stops spores, arrows, amber bolts and Voss's beam, but not touching an enemy. He walks at half speed and cannot attack while blocking. A shot from behind is not blocked. Blocking in the air is open question Q-07 (`:479`).
- **F-04, a must** (`:379`): "the shield block (M-05), with its state and edge tests".
- **Where it is taught:** Level 3, "a mushroom ahead of Rudy, whose spores the shield blocks (blocking is new here)" (`:211`). In the game, Giant Wood's SwordPickup is at x 2300 and Mushroom B, the one ahead of him, at x 3100, so he has the shield when he meets it.
- **The shield is part of Level 1's sword-and-shield pickup** (`:198`), and a hit knocks the gear off (M-09, `:106`).
- **The frame exists:** `game/content/rudy/frames/CHAR-SWORD-BLOCK.png`, already cell 11 of Rudy's sheet (`rudy_look.gd:49`).
- **The planned input action** is `block` (`:444`), on K or C (my pitch, `../assignment-8/pitch/PROJECT-BRIEF.md:128`). The planned state is BLOCKING (`:446`).
- **Sound:** SFX-BLOCK is designed (`:343`). D6 allows no new sound unless a revision says so, and this one does not.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-18 in a session of its own (the shield session, worktree `modest-ptolemy-6e4dbe`), from:
- my request, as quoted above;
- the GDD lines above and my pitch's "Will exist" item 6 (`PROJECT-BRIEF.md:128`);
- sections 0, 5 and 8, and Revisions 9, 10, 11, 13 and 14;
- this folder's code at `c9dee6b3`, where Level 4 and Level 3 as one level are merged;
- the probe in R15.1.

Decisions B1–B9 (R15.2) are mine: for each I chose Claude's recommendation, the first of its options. Every other value is *proposed* unless marked *GDD*.

### R15.0 What this revision overrides, said plainly

These are X items (R15.4). Each one reverses something written earlier:

| Earlier rule | Where | What this revision does |
|---|---|---|
| "Rudy's new moves: **None.** `rudy.gd`, `rudy.tscn` and Rudy's suites do not change." This was my own choice | Revision 10, decision L2 | **The block is added.** The staff bolt and climbing stay out, as L2 says. `rudy.tscn` still does not change; `rudy.gd` and the clip library do |
| "What must not change: Rudy's script and states; … the effects, clips and animations" | Section 8, and R10.5 | `rudy.gd` gains the block, and `game/animations/rudy_animations.tres` gains one clip, `block`. Nothing else of Rudy's changes: not his moves, jump, swing, hit, flash or respawn, his collision shapes or layers, or any other clip |
| "The input map does not change"; `test_input_map_pin` pins eleven actions | Section 8; `CLAUDE.md` ("Input map", "Out of scope") | One action is added, `block`, on K and C. Twelve actions |
| Pitch ledger item 6, "Rudy's new moves", predicted **dropped** ("Rudy's state machine stays as Assignment 7 left it") | Section 5; R10.4 | Item 6 becomes **changed**: the shield block is built, with its state and edge tests; the staff bolt and climbing are not. It gets a `FRICTIONAL.md` entry |
| Spores and arrows always hit a Rudy who can be touched | R9.2 (the spore row), R11.2 (the arrow row) | A spore or an arrow that reaches a blocking Rudy from the front bursts and does not hit him. `spore.gd` and `arrow.gd` change by one call each |
| "Level 6. … His bolts and beam, which the GDD lets the block stop, are dodged" | R10.2, "What L2 means for each level" | No longer forced: Level 6's own revision may let the block stop them through the same call. Level 5's shield guards are unchanged (R10.2) |

### R15.1 The probe

On throwaway copies of this folder at `c9dee6b3` (`git archive`), in the session's scratchpad outside the repository, each under its own `../scratch-home`. Every suite was run in the "probe" form of the Level 3 session's `run_all.sh`: every suite under the scratch `HOME`, six at a time, with no real-folder pair and no plain runs. The candidate's diff, the summaries, the scripts and each mutation's outputs are in `logs/shield-probe/` (not committed).

1. **The base copy, unchanged:** every suite gave `HANDOFF.md`'s counts. The walk test passed 21 checks twice, with `COUNTED` 734 / 931 / 1329 / 1205. `test_giant_wood` gave 20, `test_level_4` 19, clips 51, states 99, edges 108 and 66, pin 20, checks 141, and the audit `3793a39b…`. The starters failed 2, 1 and 2, as designed. No forbidden line appeared.
2. **The candidate:** R15.3's block in `rudy.gd`, the `block` clip, the `block` action, the title's controls line, and the one call in `spore.gd` and `arrow.gd`. Every suite was rerun. **Exactly three suites failed, on exactly these checks:**
   - `test_rudy_clips`: check 7 ("extra block"), check 11 ("block has no frame rate in Revision 5's step table"), and its control line, which fails whenever 7 or 11 does;
   - `test_input_map_pin`: P2 ("12 actions, not pinned: block");
   - `test_menu_title`: TM2 (the controls line).

   Every other result was the same as the base's, line for line, apart from the cost scripts' timings, which vary from run to run (scorpions 0.0044 ms against 0.0043). That includes:
   - **the pin**: 20 PASS and 953 ticks. I9's state order is unchanged, because its script never presses K or C;
   - **the states and edges tests**: 99 PASS, and 108 / 66 PASS;
   - **checks.gd**: 141 PASS. Its pose check leaves the block frame out (`checks.gd:885-891`), so it passes whether the block exists or not;
   - **the walk test**: the same `COUNTED` lines on both runs, with 0 hits. No route presses K or C;
   - **the levels' own checks**: every MU and AR check that assumes a shot hits still passes, because none of them holds K.
3. **The new checks, prototyped** (R15.5):
   - a new suite, `test_rudy_block`: 12 PASS in 792 frames, the same on three runs;
   - MU11 and MU12 in `test_giant_wood`: 22 PASS, 3882 frames;
   - AR14 and AR15 in `test_level_4`: 21 PASS, 3401 frames.
4. **The re-pins, prototyped** (R15.6): P2, clips checks 7 and 11, and TM2 each pass after their re-pin. The clips test's NEGATIVE lines still fail as designed.
5. **Mutations** m1–m19, each in its own copy (R15.7). Every one made at least one new check fail, and m0, the unchanged copy, passed everything.
6. **The controls line still fits.** The default font at 28 px makes it 1112 px wide (1132 px with the outline), against 1920. Before, it was 992 px.

7. **Everything together.** Every suite was run once more on the candidate with the new checks and the re-pins in place, `test_rudy_block` in the scratch form and plain. Every game test exited 0. Compared with the base copy, line by line, only these differ:
   - `test_giant_wood`: 22 checks in 3882 frames, against 20 in 3430, scratch and plain;
   - `test_level_4`: 21 checks in 3401 frames, against 19 in 3051, scratch and plain;
   - `test_rudy_block`: 12 checks in 792 frames, scratch and plain (new);
   - the cost scripts' timings: scorpions 0.0042 ms; effect A +0.0055 ms, and effect B not told apart from its control, as at other reruns.

   The walk test's lines were the same on both runs and the same as the base's. The starters failed 2, 1 and 2, as designed, and no forbidden line appeared.

### R15.2 The decisions

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| B1 | **Does the block need the gear?** | **Yes: only with the sword and shield.** The GDD's pickup is sword *and* shield (`:198`), the frame is a sword-form frame, CHAR-SWORD-BLOCK, and a hit that knocks the gear off (M-09) takes the shield with it. In Level 3 he takes the sword at x 2300, before Mushroom B at 3100 | (b) always: there is no frame for a block without gear, and a new one would be new generated art |
| B2 | **Where it works** | **Wherever he holds the gear.** In Levels 1 and 2 he can raise it, but nothing there shoots, so it first matters in Level 3, as I asked. One rule, nothing to tell Rudy about levels, and the title's controls line holds for every level | (b) only from Level 3 on: Main would have to tell Rudy, which means an X item for Main and a new flag on Rudy, and the controls line would be wrong on Levels 1 and 2 |
| B3 | **A new Mode, or a state inside PLAY?** | **A state inside PLAY, like the slash.** Rudy keeps a private `_blocking`, set each tick, with a read-only `is_blocking()` beside `is_slashing()`. `enum Mode` does not change. Everything that reads `mode` or `can_be_touched()` sees PLAY while he blocks, so goblins, spikes, beetles, mushrooms, scorpions and Main treat him exactly as before (`main.gd:137`, `:244`, `:271`; `scorpion.gd:178`; `goblin.gd:101`). The clip table (`_pick_clip()`) gains `block`, the GDD's BLOCKING state, after `slash` | (b) `Mode.BLOCKING`, appended last (value 7) so the others keep their values: then `can_be_touched()` and "in control" must both include it, or a blocking Rudy could not be touched by goblins or scorpions and could not walk. Main's two `mode` writes and every test's `mode == PLAY` wait would then see a blocking Rudy as not in play |
| B4 | **Its edges** (Q-07 included) | **On the ground only: Q-07 is answered "no".** The rule table in R15.3. In short: held, not pressed; half speed at the run's acceleration; a turn still turns him, and the shield with him; no swing while it is up, and when K and J are read on one tick, the shield wins; no block during a swing, so it rises on swing tick 18, the first tick a new swing could start (the pin's T5); a jump is allowed and lowers it, and it rises again on the tick after he lands if the key is still held. Climbing is not built, so Q-07's second half stays open | (b) blocking in the air too: a shot from behind or above would then meet a shield in a pose drawn for standing; (c) no jump while blocking: a heavier stance, but M-05 forbids only attacking; (d) the slash wins when K and J are read on one tick |
| B5 | **How a spore or an arrow learns it was blocked** | **A new query on Rudy, `block_shot(travel: Vector2) -> bool`.** It returns true when he is blocking and the shot moves toward his front (`travel.x * facing < 0`). It changes nothing. A shot calls it before `take_hit()`, and calls `take_hit()` only if it returns false. `take_hit()` does not change, so a touch (goblins, spikes, beetles, mushrooms' bodies, scorpions) is never blocked, and hearts and gear keep their one writer | (b) `take_hit(from, travel)` with an optional second parameter: one entry point, but every caller would have to be read to know which ones are shots; (c) each shot reads `is_blocking()` and `facing` and decides for itself: the rule would be written twice, and again for Level 6 |
| B6 | **What a blocked shot does** | **It bursts where it meets him, as on terrain, and nothing else happens:** no push-back (the GDD gives one only for Voss's beam, 200 px) and no sound (D6). The sign is the shot vanishing at his shield instead of the hurt flash. SFX-BLOCK waits for the sound work | (b) a small push-back, say 120 px/s for a few ticks: more feel, but it moves him, and every check after it would need a tolerance; (c) a sound now: a dated revision of D6 first |
| B7 | **The clip** | **`block`: one key, cell 11 (CHAR-SWORD-BLOCK), 1.0 s, looping, step 1/60**, with the same two visibility keys as every state clip (Sprite shown, SlashRig hidden). Walking with the shield up shows the same frame: there is no stepping cycle, and drawing one would be new art | (b) no walking while blocking: M-05 says he walks at half speed |
| B8 | **The input and the hint** | **`block` on K and C**, appended after `go_on` in `project.godot`, so no earlier line moves. K and C were free. The title's controls line gains "K block" after "J slash" and does not name C, as it does not name X | (b) another key: K and C are my pitch's keys (`PROJECT-BRIEF.md:128`) and sit beside J and X |
| B9 | **Where the state and edge tests go** | **A new suite, `test_rudy_block`, for Rudy's own edges on Level 1, and two checks each in `test_giant_wood` and `test_level_4` for the shots.** The earlier Rudy suites keep their counts (clips 51, states 99, edges 108 / 66, pin 20, checks 141), which is how this revision shows nothing else of Rudy's changed, the worry behind L2 | (b) new scenarios in `test_rudy_states` (its transition table gains block's rows) and new edges in `test_rudy_edges`: one table, but both baseline counts change, and every change to those two files would have to be shown harmless |

### R15.3 The block as it will be built (B1–B8)

**In `rudy.gd`** (*proposed*; the citations are to `c9dee6b3`):
- **A new export**, `block_speed_scale := 0.5`, under a new "Block" group. *GDD*: half speed.
- **The shield is up** on a tick when all of these hold, decided before his speed is set:
  - he is in PLAY (`in_control`, `:218`);
  - he has the sword and shield (`gear == Gear.SWORD`);
  - he is on the floor;
  - no swing is under way;
  - `block` is held (`Input.is_action_pressed`).
- **While it is up:**
  - his target speed is `run_speed × 0.5`, 280 px/s, reached and left at `run_accel`;
  - a fresh press of slash starts no swing;
  - his facing still follows a direction key, with the ground turn's hold (M-01).
- **A jump** (a fresh press with ground underfoot, unchanged) lowers it on its takeoff tick.
- **It is lowered** in `take_hit()`, `fall_out()`, `respawn_at()` and `celebrate()`, beside each one's `_slash_clock = -1.0`.
- **`is_blocking() -> bool`** reads it. **`block_shot(travel) -> bool`** is B5's query.
- **`_pick_clip()`** returns `&"block"` after `&"slash"`, before the sword form's other clips.

**What this gives, tick by tick** (each row measured in the probe, and checked in R15.5):

| Situation | Result |
|---|---|
| K or C held, standing, with the gear | up on the tick the key is read, down on the tick its release is read |
| K held as he walks into the pickup | up on the tick the sword is his, then 280 px/s |
| K held, no gear | never up; he runs at 560 px/s |
| D held while up | 93.3, 186.7, then 280 px/s; K released, 560 three ticks later |
| A tapped while up | turns at once, the shield with him, and does not step |
| J while up | no swing, no slash sound |
| K up and J down on one tick | the swing starts on that tick |
| K and J down on one tick | up; no swing |
| K held from swing tick 1 | slash pose on ticks 0–16, sword idle on 17, up on 18 |
| Space while up | down on the takeoff tick (vy −1500, CHAR-SWORD-RISE), down in the air, up on the tick after landing |
| K first held in the air | up on the tick after landing |
| a goblin walks into him while up | hit as before: HURT, the gear flies off, hearts unchanged, one hurt sound |
| K still held after that hit | never up again (no gear) |
| a spore or an arrow from his front while up | it bursts on the tick it reaches him; gear, hearts and the shield are kept, with no hurt sound |
| the same from behind | hit as before: the gear flies off, one hurt sound |

**Not reached by a check, and why:**
- walking off a ledge with the shield up: it drops on the first tick off the ground, by the same on-the-floor condition BL9 and BL10 check;
- walking into the circle with the shield up: `celebrate()` lowers it, as it ends a swing.

**Never at once:** blocking and invulnerability. A hit takes the gear, and a respawn starts without it, so whenever he is flashing he cannot block.

**In the shots.** Inside the existing "Rudy who can be touched" branch (`spore.gd:86-88`, `arrow.gd:89-91`), each calls `rudy.block_shot(travel)` first: the spore with `Vector2(_direction, 0)`, the arrow with its unit `_direction`. If it returns false, the shot calls `take_hit()` as now. Either way it returns true, so it bursts. "From behind" is read from the shot's direction of travel, not from where it touches him: a spore flies level, and an arrow comes at most 75° down (Revision 13), so its x part is never zero. A shot that travelled straight down would never be blocked; none exists.

**Elsewhere:**
- **The clip:** B7's `block`, added to `rudy_animations.tres` and to its `_data`.
- **The action:** `block`, with the physical keys K (75) and C (67), after `go_on` in `game/project.godot`.
- **The controls line** (`game/ui/hud.tscn:73`): "←/→ or A/D move · Space jump · J slash · K block · Esc pause · ↑/↓ and Enter choose".
- **Headers and comments:** `rudy.gd`'s header gains the block, `spore.gd`'s and `arrow.gd`'s headers say what a blocked shot does, and `rudy_look.gd:13`'s "CHAR-SWORD-BLOCK waits for blocking (build step 4)" says the block uses it. That last change is a comment only.

### R15.4 Changes outside earlier freezes

| # | What changes | Why |
|---|---|---|
| X13 | `game/content/rudy/rudy.gd`: R15.3's block, `is_blocking()` and `block_shot()`; and a comment in `rudy_look.gd` | Overrides L2 and section 8's freeze of Rudy's script and states |
| X14 | `game/animations/rudy_animations.tres`: the `block` clip (B7) | Overrides section 8's freeze of the clips |
| X15 | `game/project.godot`: the `block` action on K and C (B8) | Overrides section 8's frozen input map |
| X16 | `game/ui/hud.tscn`: the controls line (B8) | The title's one-line hint names the move |
| X17 | `game/content/giant_wood/spore.gd` and `game/content/level_4/arrow.gd`: the `block_shot()` call and their headers (B5) | Each is a level's file (Revisions 9 and 11). The shot is the only thing that knows its direction |
| X18 | New: `game/tests/test_rudy_block.tscn` and `.gd`, BL1–BL12. In `test_giant_wood`, MU11 and MU12; in `test_level_4`, AR14 and AR15 (R15.5) | F-04's state and edge tests (B9) |
| X19 | The re-pins of R15.6, in three test files: `test_input_map_pin.gd`, `test_rudy_clips.gd` and `menu_test.gd` | The new action, the new clip and the new hint |

**Used, not changed:** `rudy.tscn` (its Sprite already slices the sheet's 16 cells, cell 11 included), the sheet and every frame, `mushroom.gd`, `archer.gd`, `goblin.gd`, Main, the HUD's script.

**Nothing else changes:**
- Main, the save module and its format, the level list;
- every level scene and route, and the walk test;
- the scorpion, `dunes.tscn`, and Assignment 9's rule tests;
- the effects, `game/shaders/`, the wrapper and `teach/`;
- every other assertion. `checks.gd`'s pose check still leaves the block frame out, and passes. Its comment "which waits for step 4" (`:885`) goes stale, and is left as it is, so that `checks.gd` does not change at all.

### R15.5 What the tests read, and the new checks

**What the new checks read.** They follow the rule tests' rules (`scorpion_rule_test.gd`): the real Main, key events carrying both codes, and a printed FIXTURE for every placement. They read Rudy's position, velocity, facing, mode, hearts, gear and pose, `is_on_floor()`, `is_slashing()` and `is_blocking()`, his AnimationPlayer's `current_animation`, the shots' visibility and position, and Sfx counts. They never set his state. Expected values come from this revision and the GDD, not from `rudy.gd`'s constants. Tick 0 is the tick that reads a key.

**`test_rudy_block`**, on Level 1, in this order on one Main:

| ID | Checks |
|---|---|
| BL1 | No gear, no block: K held 30 ticks standing, then with D for 40. Never blocking, never the block pose, and he runs at the full 560 px/s |
| BL2 | K and D held into the pickup (a fixture at x 2400): the shield is up on the tick the sword is his, then 280 px/s |
| BL3 | K: up (`is_blocking()`, pose CHAR-SWORD-BLOCK, clip `block`) on the tick it is read; up, still and in place for 30 ticks; down (CHAR-SWORD-IDLE) on the tick its release is read. C does the same |
| BL4 | K, then D: vx 93.33, 186.67, then exactly 280 and staying there, the block pose on every tick. K released with D held: 560 three ticks later. K again: 280 three ticks later |
| BL5 | One tick of A while up: facing −1, the shield up, no step in 10 ticks. A held: left at 280 px/s, up on every tick |
| BL6 | J while up: no swing and no slash sound for 20 ticks. K's release and J read on one tick: a swing on that tick, slash +1 |
| BL7 | K and J read on one tick from standing: up, no swing, no slash sound |
| BL8 | J, then K held from swing tick 1: first up on swing tick 18 |
| BL9 | Space while up: on the takeoff tick down, vy −1500, CHAR-SWORD-RISE; never up in the air; up on the tick after landing |
| BL10 | K first held 5 ticks into a jump: never up in the air; up on the tick after landing (Q-07) |
| BL11 | Up and facing goblin A (a fixture 20 px right of its turn at x 1900): its touch comes within 600 ticks and is not blocked: HURT, gear NONE, hearts 3, one more hurt sound |
| BL12 | K still held through that hurt and 60 ticks after: never up again, and the plain pose CHAR-IDLE |

**In `test_giant_wood`**, after MU6 (MU3's fixture: 600 px left of Mushroom B, with the sword):

| ID | Checks |
|---|---|
| MU11 | Facing Mushroom B, K held from before its spore leaves: up on every tick; the spore hidden on MU3's tick, the one it reaches him (88 after launch); still up, gear SWORD, hearts 3, no hurt sound, mode PLAY |
| MU12 | The same with his back to it (A for one frame first): the spore reaches him on that tick and takes the sword: gear NONE, hearts 3, one more hurt sound |

**In `test_level_4`**, after AR6 (AR3's place, (4300, 840), with the sword):

| ID | Checks |
|---|---|
| AR14 | Facing Archer B, K held from before its arrow leaves: up on every tick; the arrow, coming down and to the left (along (−0.893, 0.451) in the probe), hidden within 60 px of his chest; still up, gear SWORD, hearts 3, no hurt sound |
| AR15 | The same with his back to it: the arrow reaches him and takes the sword: gear NONE, hearts 3, one more hurt sound |

**Counts after the change:** `test_rudy_block` 12, `test_giant_wood` 22, `test_level_4` 21. Every other count stays as it is.

`test_rudy_block` saves nothing: it never reaches a circle. It runs in the bracket under the scratch `HOME`, and once plain after the bracket, as `test_giant_wood` does.

### R15.6 The assertions that change

Each file's header will say what Revision 15 changed. None is deleted, and no expected value is weakened.

| File | Row | Now | After |
|---|---|---|---|
| `test_input_map_pin.gd` | P2 | exactly the nine earlier actions plus `toggle_ai_debug` and `go_on`: eleven | the same plus `block` on K and C: twelve. P1, P3 and P4 are unchanged |
| `test_rudy_clips.gd` | check 7 | exactly section 3's 13 clips, which are exactly the names `_pick_clip()` returns | 14 clips, the 13 and `block`, still exactly the names `_pick_clip()` returns. `CLIPS` gains `block`'s row, so checks 2–4 also check its length, loop mode, key and visibility keys |
| `test_rudy_clips.gd` | check 11 | the slash and the ten one-key clips at a step of 1/60 s | the slash and the eleven one-key clips. `STEP_FPS` gains `block: 60` |
| `menu_test.gd` (TM2 reads it) | `CONTROLS_LINE` | "… J slash · Esc pause …" | "… J slash · K block · Esc pause …" |

The clips test's control line passes again once checks 7 and 11 do. Its NEGATIVE lines are unchanged, and each still fails as designed.

**Unchanged, and why:**
- the pin's I9 state order (`test_rudy_pin.gd:116-150`) and its POSE_STATES: the pin never presses K or C;
- states 99 and edges 108 / 66: neither presses K or C;
- `checks.gd`'s 141, as R15.4 says;
- every MU and AR check that assumes a shot hits (MU3, MU6, AR3, AR6): none of them holds K;
- every walk-test row and `COUNTED` line.

### R15.7 Mutations

Each mutation was made in its own copy outside the repository, and these five suites were run on it: `test_rudy_block`, `test_giant_wood`, `test_level_4`, `test_rudy_clips` and `test_input_map_pin`. m0 is the unchanged candidate: all five passed.

| # | Mutation | Failed |
|---|---|---|
| m1 | the block needs no gear | BL1, BL2, BL12 |
| m2 | full speed while blocking | BL2, BL4, BL5 |
| m3 | it rises only on a fresh press, not while held | BL2–BL11, MU11, MU12, AR14, AR15 |
| m4 | `block` on K only | BL3, P2 |
| m5 | a swing can start while blocking | BL6, BL7 |
| m6 | a block can start during a swing | BL8 |
| m7 | a jump does not lower it on the takeoff tick | BL9 |
| m8 | blocking in the air | BL9, BL10 |
| m9 | a touch is blocked too (`take_hit()` ignored while blocking) | BL11 (no hurt in 600 ticks), MU12, AR15 |
| m10 | no turn while blocking | BL5 |
| m11 | `block_shot()` ignores facing | MU12, AR15 |
| m12 | `block_shot()` never stops a shot | MU11, AR14 |
| m13 | `block_shot()`'s facing reversed | MU11, MU12, AR14, AR15 |
| m14 | the spore ignores `block_shot()` | MU11 |
| m15 | the arrow ignores `block_shot()` | AR14 |
| m16 | a blocked spore flies on instead of bursting | MU11 |
| m17 | the clip shows cell 9, not 11 | BL3–BL7; clips check 4 and the control line |
| m18 | `_pick_clip()` never returns `block` | BL3–BL7; clips check 7 and the control line |
| m19 | a blocked arrow flies on instead of bursting | AR14 |

Every new check fails under at least one mutation. BL12 fails only under m1, because only the gear keeps it from rising again.

### R15.8 How the session goes

1. **This revision is added to the brief, as accepted.**
2. **The worktree is brought up to `c9dee6b3`.** The shield session's worktree branch, `claude/modest-ptolemy-6e4dbe`, was at `495c6916`. `CLAUDE.md` makes git read-only for agents, so I told Claude to do it ("换到正确的 worktree 分支里", "switch to the right worktree branch"), and it ran the one command `git merge --ff-only shuai-z/assignment-10` there, a fast-forward to `c9dee6b3`.
3. **The start rerun:** every test `HANDOFF.md` lists, in its bracket and forms (`CLAUDE.md`, "Every run").
4. **The build:** X13–X17, then one import.
5. **The gate:** every suite in the bracket. Exactly R15.1's three suites should fail, on exactly those checks.
6. **The re-pins** (X19), and the new checks (X18).
7. **Mutations** m0–m19, in copies outside the repository.
8. **The final rerun** inside the real-folder bracket, with the walk test twice, and `test_rudy_block` in the scratch form and plain. Then `HANDOFF.md`, with what `CLAUDE.md` should change, for the main session.

Then I play under `../play-home`: Level 3 from the pickup at x 2300 to Mushroom B at 3100, and Level 4's archers. Commits are mine.

**Where this sits among the sessions.** Revision 10's L1 runs the levels one at a time. This change comes after Level 3 as one level (`c9dee6b3`) and before Level 5, whose session has not started. Level 5's probe will then start from a Rudy who can block.

---

## Revision 16 — 2026-12-19, Level 5, The border mountains, before its session edits anything

**Status: accepted on 2026-12-19.** I read the draft, with Claude's layout sketch (`logs/level5-plan/level_5_layout.png`, not committed), and accepted it as written, with Claude's recommendation for each of K1–K6 ("接受，开始做", "accept, start"), before the Level 5 session edited anything.

**Why.** Level 5, id `level_5`, is the second of the levels Revision 10 opened (R10.1, L1). It starts after Level 4, Level 3 as one level and the shield block were merged (`a7994213`), and after `CLAUDE.md` and `HANDOFF.md` were brought up to them (`9461db11`). Its start rerun passed: every suite at the counts of `HANDOFF.md`'s final rerun, inside the real-folder bracket. The walk test gave 21 PASS twice, with COUNTED 734, 931, 1329 and 1205. RF1–RF4 passed on my save (`99dac845…389402`).

Before planning, the session ran every suite on a throwaway copy with a stand-in `level_5` after `level_4` (R16.1), as `HANDOFF.md`'s "Level 5, predicted" says. It confirmed that prediction, with one correction. It also probed, outside the repository, a snow wall and a shield guard, with no change to Main, the camera or `rudy.gd`. Then it walked a grey box of the layout below with the real walk test.

This revision lists the level, every change outside the footprint and every re-pin before any edit. Where it differs from R5.4, R7.4, R10.2 or R10.3, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-19 in the Level 5 session, from:
- the GDD (`../assignment-8/pitch/GDD.md`):
  - the level tables at :163 and :195, and Level 5 at :222-224;
  - the enemies at :125 and :134;
  - M-03 at :100, M-05 at :102, M-08 at :105, M-10 at :107, M-11 at :108 and M-13 at :110;
  - the look at :281 and the contrast at :292;
  - SFX-AVALANCHE and SFX-CLANK at :351-352, and F-15 at :390;
- Revision 10 (L1, L2, and R10.2's paragraph on Level 5), Revision 12 (the sword at the start) and Revision 15 (the block);
- this folder's code at `9461db11`;
- the probes in R16.1.

Values marked *GDD* are the GDD's; every other value is *proposed*. Decisions K1–K6 (R16.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R16.1 The probes

**The suites.**
- **The copy:** this folder at `9461db11`, made with `git archive`, in the session's scratchpad, outside the repository.
  - `levels.gd` gained `{"id": "level_5", "path": "res://content/level_5/level_5.tscn"}` after `level_4`.
  - The stand-in `content/level_5/level_5.tscn` is Level 4's probe stand-in, renamed: one flat ground from 0 to 6400, the sword at 2000, the waystone at 2300, the circle at 6000 and `Bounds/Right` at 6400.
  - Under `Enemies` it has two things that are not scorpions, Level 1's goblin at (3000, 400) and Giant Wood's mushroom at (3600, 300), both out of Rudy's way.
  - Its route holds D.
  - Everything ran under the copy's own scratch `HOME`, through the copy's own wrapper, never with the real-folder pair (`logs/level5-probe/`).
- **What passed:** every suite but the two below, at its count, frame counts included.
  - The audit's digest is unchanged (`3793a39b…`).
  - The walk test gave `RESULT PASS: 26 checks, 0 failed, 5542 frames` twice, with the same `COUNTED:` lines: `level_1: 734`, `level_2: 931`, `giant_wood: 1329`, `level_4: 1205`, `level_5: 610`.
  - LW4.level_4 now reads the go-on line, and LW5.level_4 leads to `level_5`. LW4 and LW5 for `level_5` read the last level's card.
- **What failed:**

  | Suite | Result | How |
  |---|---|---|
  | `test_levels_list` | 5 checks, 2 failed | LV1 (`[… "level_4", "level_5"]`) and LV4 (`level_4.tscn -> "res://content/level_5/level_5.tscn"`) |
  | `test_menu_title` | 9 checks, 1 failed | TM7: with its fixture's "every level", Continue ran `level_5`, the first level with no best time; its arrival check said "not Level 4" |

- **No error line and no abort.** There is no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line, and no `setup:` line, in any log. The `ERROR:` lines are of the same kinds as the start rerun's: "resources still in use at exit", and WR6's `level_9` line.
- **Nothing passes that stops testing what it says.** Checked by reading:
  - R13.7 and EC4 read Level 3's card, which leads to Level 4, a middle level, as before;
  - R14.4 and R14.5 read the stage, a scene outside the list, which ends as the last level does whatever the list holds;
  - `test_level_4` never presses Enter on Level 4's card;
  - every row that reads Level 1's or Level 2's card is unchanged.
- **`HANDOFF.md`'s prediction holds:** LV1, LV4 and TM7 are re-pinned, LW4 and LW5 follow the list, and the walk test has 26 checks.
- **One correction.** The prediction said "Rudy can block from Level 5's first tick, since he carries the sword in from the pickup." That is wrong.
  - A copy of the walk test printed Rudy's gear at every circle and on every arrival. He reaches every circle with the sword, and arrives at every level, Level 5 included, with gear NONE, 3 hearts and in play. Every level starts without gear (M-08 *GDD*): a fresh scene and `respawn_at()` both give NONE.
  - So he can block only after a pickup, and K4 puts the first one at x 500.

**The snow wall and the guard.** Two passes of a probe scene in a second copy (`logs/level5-probe/mechanics/`), run through the real Main. Main, the camera, `goblin.gd` and `rudy.gd` are unchanged there.

| # | What | Measured |
|---|---|---|
| A1 | The wall before the trigger | WAITING and hidden for 120 ticks with Rudy at the start |
| A2 | The trigger, and the wall standing | RUNNING on the tick after Rudy crossed x 900. With him standing still, the front moved 8.0 px on every tick |
| A3 | The lead | With Rudy running at 560 px/s, the front stayed 840 px behind him, within 11.3 px |
| A4 | Caught | On the tick the front passed his x, he left the floor, since the ground under him was gone. He was FALLEN 24 ticks later: hearts 3 → 2, one more `hurt` sound, then back at the start. The wall was WAITING, hidden, at its start, and the ground was mended: placed where it had been cut, he stood on it |
| A5 | A gap at full speed | A 300 px gap jumped at full speed did not slow him. The wall stopped at its end, SPENT |
| G1 | The turn | Rudy jumped over a guard. It was TURNING on the tick after his x crossed its x, stood still (its x unchanged), and faced him exactly 48 ticks later |
| G2 | A cut from its front | Refused on all 9 live ticks of the swing; the `Clank` showed for 17 ticks; Rudy kept the sword and 3 hearts. Then it walked into him, and its touch knocked the sword off (hearts 3) |
| G3 | A cut from behind | Rudy ran up behind a guard marching away and cut it: defeated. It never turned, because he never passed it |
| G4 | Over it and back, by input | Rudy jumped over it from 140, 180 and 220 px, turned in the air and cut on landing: defeated 36, 32 and 28 ticks after he passed it, each before its 48th tick |
| G5 | A stomp on the helmet | Defeated, one more `stomp` sound, hearts 3 |

**Two rules changed between the passes.**
- **The guard's trigger.** The first guard turned whenever Rudy was behind it within 600 px, and kept walking while it turned. It walked away from a Rudy 550 px behind it, out of range, and never turned. The second pass used the GDD's words instead: it turns "after he passes it". It also stands still while turning.
- **The wall's lead.** The first wall moved only at 8 px a tick. A runner left it 680 px behind at first and 1160 px behind 7 s later, off screen, so it stopped pressing him. The second pass added the 840 px lead (K1).

**The layout, in grey boxes.** R16.2's layout was built from its numbers in the copy, with those scripts and every node of R16.2. The real walk test then gave `RESULT PASS: 26 checks`, with `COUNTED: level_5: 1214`, 0 hits and no death.
- The route has 16 jumps; a bot found them by jumping at fixed terrain x and when an enemy was within 190 px ahead.
- The wall stayed 849 px behind him for the whole chase.
- With the sword at x 500 and a stand at 6650 (K4), the route was the same, tick for tick.
- At first GuardD and GuardE stood 200 px apart: landing past D put Rudy beside E, and he was hit. They were moved apart before the layout below was fixed.

### R16.2 Level 5 as it will be built

**The GDD's beats** (`GDD.md:222-224`), and what is built:

| # | GDD | Built |
|---|---|---|
| 1 | the avalanche chase: the screen scrolls on its own at 480 px/s, a little slower than Rudy's 560 px/s, so a stop or a mistake lets the avalanche catch up | a snow wall that follows him at 480 px/s and is never more than 840 px behind him (K1) |
| 2 | gaps, rocks and fallen logs; goblins to stomp without losing speed | the pass in three terraces, two gaps, two rocks and a log, and Goblins A and B (Level 1's goblin) |
| 3 | the road splits: on the slower, harder high road the blacksmith waits on a ledge | not built (K6) |
| 4 | the chase ends at the foot of the pass; waystone 1 | the wall stops at x 6000, and the level's one `Waystone` stands at 6300 |
| 5 | the fortress: a sword stand and a staff stand at the wall | a sword stand at the outer wall, `Enemies/SwordStand`, and the level's `SwordPickup` at the top of the pass (K4). No staff stand (L2) |
| 6 | shield guards on the walls and in the courtyards | Guards A–E, two on the walls and three in the courtyards (K2) |
| 7 | a health pack on a tower | Level 2's health pack, on the tower |
| 8 | waystone 2 | not built (K4) |
| 9 | the teleport circle at the far gate | the circle at x 11300, under the far gate's arch |

**My decisions** (Claude's recommendation, which I chose, first in each row):

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| K1 | **The avalanche without a scrolling screen.** Main's camera follows Rudy sideways only (M-13); the GDD's chase scrolls the screen on its own | **A snow wall inside the level,** under `Enemies`, so Main's reset brings it back:<br>• WAITING until Rudy first crosses x 900 from its left;<br>• then RUNNING: each tick its front moves on 8 px (480 px/s *GDD*), and is never more than 840 px behind him, so it stays on screen as the GDD's moving edge would (A3);<br>• where the front has passed, the pass's ground is gone, so a Rudy it reaches falls below Main's kill line. That is Main's own fall, one heart with or without gear, back at the start: the GDD counts being caught as a fall (M-10 *GDD*);<br>• SPENT at x 6000, the foot of the pass.<br>Nothing in Main or the camera changes | (b) Main's camera scrolls by itself at 480 px/s through the pass, with Rudy held inside the screen: an X item to Main and its camera for one level, and every suite that runs Main would have to show it changes nothing elsewhere;<br>(c) the wall at 480 px/s with no lead: a runner leaves it off screen within seconds, and the chase stops pressing (R16.1);<br>(d) the wall's touch is a hit (`take_hit()`): with gear it would cost only the sword, while the GDD makes it a fall |
| K2 | **The shield guard** | **Level 1's goblin with a front** (`shield_guard.gd` extends `Goblin`):<br>• it marches its beat at 80 px/s, slower than a goblin, and turns at each end at once, as a goblin does;<br>• on the tick Rudy's x crosses from its front to its back ("after he passes it", *GDD*), it is TURNING: it stands still for 48 ticks (0.8 s *GDD*), then faces him wherever he is and marches on;<br>• a cut while he is on its front side is refused: sparks on the shield (`Clank`) for 18 ticks, no sound, and he keeps his sword;<br>• a cut from its back defeats it (1 cut *GDD*);<br>• a stomp on the helmet defeats it, through the goblin's own `_touch()` and its 40 × 118 box;<br>• any other touch is a hit.<br>Probe G4 shows the GDD's answer works by input: over it, turn, cut, in 28–36 ticks | (b) it turns whenever Rudy is behind it within some range: a guard marching away could never be caught from behind, and in the probe it walked out of range and never turned (R16.1);<br>(c) a taller guard, with its own `_touch()`: jumping over it gets harder, and the goblin's tested stomp is no longer reused |
| K3 | **The camera** (M-13 *GDD*: a vertical follow on the mountain slope) | **Keep Main's camera,** fixed at y 540, as H3 did for Level 4. Every walk line is between y 380 and 840. The pass comes down in three terraces, at 560, 700 and 840, not a slope | (b) a vertical follow with a dead zone: an X item to Main, for one level |
| K4 | **Two halves: waystones and swords.** Main takes one `Waystone` and one `SwordPickup` (`main.gd:95-97`) | **One waystone, two swords.**<br>• The waystone stands at the foot of the pass (the GDD's waystone 1, x 6300). A death in the fortress then gets him up past the chase.<br>• The level's `SwordPickup` is at the top of the pass, x 500, as Revision 12 put Level 4's at its start. So he has a sword from his first steps, the goblins of the chase can be cut or stomped, and he can block.<br>• A second stand, `Enemies/SwordStand` (Level 1's `sword_pickup.tscn`), is at the outer wall, x 6650, the GDD's stand at the wall. A Rudy who loses the sword in the chase, or gets up at the waystone without gear, takes it before the guards.<br>• Waystone 2 and the staff stand are not built | (b) the stand at the wall only, as the GDD has it: the chase is run without gear, stomping only, and the block is first possible at the wall;<br>(c) a second waystone in the fortress: an X item to Main |
| K5 | **The block in Level 5.** Nothing in the GDD's Level 5 shoots, and a guard's touch is never blocked (Revision 15) | **Add nothing for it.** He can hold the shield up anywhere after x 500; it stops nothing here, as the GDD has it | (b) one of Level 4's archers (`archer.tscn`, used, not changed) on the tower beside the health pack, so the block has a use in the fortress. The GDD puts no archer in Level 5 |
| K6 | **The high road and the blacksmith** | **Not built.** The blacksmith is dropped with the other villagers (R10.1), and he was the high road's reward. A side path in a chase that will not wait would need a reward of its own | (b) a short high road over the second gap, holding the health pack, as Giant Wood's canopy holds its pack; the tower then holds nothing |

**Not built, and why:**
- the high road and the blacksmith (K6), and "up to 6 hearts" (R10.1);
- the staff stand and the staff (L2), waystone 2 (K4), and the scrolling screen and vertical follow (K1, K3);
- SFX-AVALANCHE and SFX-CLANK (D6: no new sound). Their visual twins are built, "the snow wall at the screen's edge" and "sparks on the shield" (*GDD* :351-352);
- the story: Garran at the front gate, and the line about the villagers sent home to dig;
- the GDD's 3–4 minutes, which is for the finished level. This one takes about 20 s at full speed: 1214 ticks on the grey box.

**The layout.** A block's x is its left end, and y is its walk line. Every placement the tests use comes from this table. The route may move a jump, never a node; a layout change needs a dated amendment.

| Node | Where |
|---|---|
| `StartPoint` | (300, 560), the top of the pass |
| `SwordPickup` | (500, 560) |
| `Ground/Pass/Summit` | x 0 to 1800, walk line 560 |
| `Ground/Pass/RockA` | x 1300 to 1420, top 470 |
| `Enemies/Avalanche` | the trigger at x 900; the front starts at x 60; the lead is 840 px; the end is x 6000 |
| the first gap | x 1800 to 2050, no ground; a fall |
| `Ground/Pass/Slope1` | x 2050 to 3600, walk line 700 |
| `Enemies/GoblinA` | (2600, 700), patrol 300 |
| `Ground/Pass/LogA` | x 3150 to 3350, top 640 |
| the second gap | x 3600 to 3900 |
| `Ground/Pass/Slope2` | x 3900 to 6000, walk line 840 |
| `Enemies/GoblinB` | (4500, 840), patrol 300 |
| `Ground/Pass/RockB` | x 5200 to 5320, top 750 |
| `Ground/Foot` (the fortress from here) | x 6000 to 7000, walk line 840 |
| `Waystone` | x 6300; its `SpawnPoint` is at 6420 |
| `Enemies/SwordStand` | (6650, 840) |
| `Ground/OuterStep` | x 6820 to 7000, top 700 |
| `Ground/OuterWall` | x 7000 to 7500, top 560 |
| `Enemies/GuardA` | (7060, 560), beat 340 |
| `Ground/Courtyard1` | x 7500 to 8800, walk line 840 |
| `Enemies/GuardB` | (7700, 840), beat 800 |
| `Ground/InnerStep` | x 8800 to 8980, top 700 |
| `Ground/InnerWall` | x 8980 to 9600, top 560 |
| `Enemies/GuardC` | (9020, 560), beat 480 |
| `Ground/Tower` | x 9600 to 9800, top 380 |
| `Enemies/HealthPack` | (9700, 380), on the tower |
| `Ground/Courtyard2` | x 9800 to 11600, walk line 840 |
| `Enemies/GuardD` | (10000, 840), beat 400 |
| `Enemies/GuardE` | (10800, 840), beat 300 |
| `Portal` | x 11300 |
| `Bounds/Right` | x 11600 |
| art only | banners and torches on the walls and the tower; the far gate's arch behind the circle |

Notes on the layout:
- Every step up is at most 280 px, against a 294 px jump (M-02 *GDD*); the outer wall is reached straight from the foot.
- Each beat keeps its guard's 40 px box on its own wall or courtyard.
- The wall's front starts at x 60, so it shows at the screen's left edge on the tick Rudy crosses x 900. `limit_left` is 0, so the view is x 0–1920 there.
- `Enemies` holds 10 nodes.
- The sketch is `logs/level5-plan/level_5_layout.png`, not committed.

**The things:**

| Thing | Rule |
|---|---|
| Snow wall (`avalanche.gd`, `avalanche.tscn`) | A `Node2D` under `Enemies`. States **WAITING**, **RUNNING**, **SPENT**; `state` is read-only (its setter pushes an error), with `ticks_in_state` and `front`.<br>• **WAITING**, hidden, its front at x 60. It starts **RUNNING**, shown, on the first tick after Rudy's x goes from below 900 to 900 or more.<br>• **RUNNING:** on every tick its front becomes the larger of (front + 8) and (Rudy's x − 840), at most 6000, and every block under `Ground/Pass` is cut to it.<br>• **SPENT** when the front reaches 6000. It stays there, and so does the cut.<br>• Its art (`ENV-AVALANCHE`) is drawn over Rudy (`z_index` 1), so a Rudy it reaches vanishes into it as he falls.<br>• `reset()`: WAITING, hidden, front at x 60, every block of the pass mended. Main calls it after every death, after Rudy is back on his feet, so a Rudy who gets up at the waystone never crosses x 900 again unless he walks back up the pass.<br>• Pause stops it, as it stops everything in the tree. It changes nothing of Rudy's: he falls because the ground is gone, and Main's kill line does the rest |
| Ground of the pass (`pass_ground.gd`) | Giant Wood's `WoodGround`, extended, not changed: the same tile drawing and box, plus `cut`, read-only, the px from its left end that the snow has taken.<br>• `cut_to(x)` cuts it back to world x (never less than it was), and its box then covers only what is left; once all of it is taken, its box is off.<br>• `mend()` makes it whole.<br>• Only the snow wall calls them. Its art is not cut; the snow covers it.<br>• The rocks and the log are blocks of the pass too, each with one sprite, so a Rudy standing on one is still caught |
| Shield guard (`shield_guard.gd`, `shield_guard.tscn`) | Its script extends `Goblin`, which does not change. It replaces `_patrol()`, `defeat()`, `_show_frame()` and `reset()`. Its box is the goblin's, 40 × 118 px.<br>• States **MARCHING** and **TURNING**; defeated is the goblin's `dead`. `state` is read-only (its setter pushes an error), with `ticks_in_state`.<br>• **MARCHING:** 80 px/s along its beat, from its start to start + `patrol_distance`, turning at each end at once.<br>• **TURNING** begins on the tick after Rudy's x crosses its x from the side it faces to the side behind it. It stands still. On its 48th tick it faces the side Rudy is on, and is MARCHING again.<br>• **A cut:** Rudy's swing calls `defeat(&"slash")`. While he is on the side it faces, or level with it, the cut is refused: the `Clank` sprite shows on its shield for 18 ticks, and nothing else happens. From behind, it is defeated.<br>• **A stomp** on its top, the helmet, defeats it with one `stomp` sound, as the goblin. Any other touch is a hit, front or back.<br>• Its squashed frame shows for the goblin's 0.4 s, then it is hidden.<br>• `reset()`: alive, at its start, MARCHING, facing right, the `Clank` hidden |
| Goblin | Level 1's `goblin.tscn`, unchanged, on the pass |
| Swords | the level's `SwordPickup`, and `Enemies/SwordStand`, a second instance of Level 1's `sword_pickup.tscn`, which Main's reset brings back as Level 4's stand |
| Health pack | Level 2's `health_pack.tscn`, unchanged, under `Enemies`, with Revisions 6 and 8's rules |
| Ground of the fortress | Giant Wood's `wood_ground.gd`, unchanged, with Level 5's textures: the foot and the courtyards with the flagstone tile, the steps, walls and tower with the wall tile |
| Skies | `Sky` is a `CanvasLayer` at −1 with the pass's sky, and over it the fortress's sky under Giant Wood's `backdrop_fade.gd`, unchanged. Its window, camera x 5800 to 6400, falls at the foot of the pass |

**Art** (`game/content/level_5/art/placeholders.json`, made by `tools/make_placeholders.py`, then drawn over by `tools/stand_ins/level_5.py` through `tools/draw_stand_ins.py`, Revision 7; each name is the real image's). The look follows the GDD: "a cold, clear morning on the snowy pass, then the torch-lit stone of the border fortress, under Voss's amber banners" (:222, :281). Rudy's outline reads 12.14 against snow and 6.27 against blue shadow, and rock is the weak colour (2.74), so rock stays in the distant peaks and the wall footings (:292).

| Name | Kind, shape | Texture px | Density | Origin | Like (R5.1), or why not | Stand-in look (R7.3, decision 8) |
|---|---|---|---|---|---|---|
| `ENV-PASS-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | as `ENV-ASHEN-SKY`, a still layer | a pale clear morning sky; snowy peaks with blue shadows, granite only on the far peaks; the band behind Rudy (y 380–840) pale snow and sky; opaque |
| `ENV-FORTRESS-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | the same; it fades in over the pass's sky | the same morning over far grey battlements and towers, small amber banners and torch glow; the band behind Rudy pale; opaque |
| `ENV-SNOW-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | as `ENV-FOREST-GROUND-TILE` | a snow crust with blue shadows and a straight top at row 194, packed snow, granite only far down; seamless |
| `ENV-FORTRESS-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the same | flagstones dusted with snow over the courtyard's footing; seamless |
| `ENV-WALL-TILE` | ENV, tile | 448 × 1600 | 2 | 0, 48 | none like it: a wall, step or tower is drawn from 24 px above its top to below the view (800 px) | dressed grey stone in courses with a snow cap and a flat top; darker footings low down; seamless |
| `ENV-SNOW-ROCK` | ENV, rect | 272 × 260 | 2 | 16, 32 | none like it: its box is 120 × 90, with 8 px either side and 16 px of snow above | a granite boulder under a cap of snow |
| `ENV-SNOW-LOG` | ENV, rect | 432 × 180 | 2 | 16, 32 | none like it: its box is 200 × 60 | a fallen pine trunk with snow along its top and a cut end |
| `ENV-AVALANCHE` | ENV, rect | 1920 × 1080 | 1 | 1840, 0 | none like it: it fills the view's height at game scale, as a backdrop does; the front is at the origin, with 80 px of spray ahead of it | a towering churning wall of snow, white with blue shadows, lumps and spray at its front, greyer inside |
| `ENEMY-GUARD-WALK-A`, `-WALK-B`, `-TURN`, `-SQUASH` | ENEMY, capsule | 358 × 282 | 2 | 179, 269 | the goblin's canvas and origin; its box is the goblin's | recoloured from Level 1's goblin frames (a steel-grey skin), with a round iron helmet, an amber tabard and a tall kite shield on its front drawn in code. The shield marks the front by shape, not only by colour. WALK-B swaps the legs. TURN shows it looking back over its shoulder with the shield swinging round (the tell). SQUASH shows it flattened, the helmet dented and the shield down |
| `PROP-CLANK` | PROP, ellipse | 96 × 96 | 2 | 48, 48 | a 48 px burst | a star of white-gold sparks |
| `ENV-BANNER` | ENV, rect | 160 × 400 | 2 | 80, 0 | an 80 × 200 px banner hung from its top | Voss's amber banner with a dark sigil, on a short pole |
| `ENV-TORCH` | ENV, rect | 64 × 200 | 2 | 32, 192 | a 32 × 96 px wall torch | an iron bracket and a flame |
| `ENV-FAR-GATE` | ENV, rect | 800 × 1056 | 2 | 400, 1040 | an arch 400 × 520 px around the circle | a stone arch with an open portcullis, snow at its foot |

That is 16 rows. Mipmaps are on for every row but the two skies (R5.2). The waystone, the circle, the swords, the goblin and the health pack keep their own art.

### R16.3 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X20 | A new test, `game/tests/test_level_5.tscn` and `.gd` (R16.4) | The walk test shows only that the level can be crossed. R16.2's rules need checks of their own |
| X21 | The re-pins in R16.5, in `test_levels_list.gd` and `test_menu_title.gd` (TM7, and a Level 5 branch in its `_continue_to()`).<br>Also, added to `game/tests/scorpion_rule_test.gd`:<br>• `LEVEL_5`, its scene path;<br>• `LEVEL_5_START`, (300, 560);<br>• `LEVEL_5_STARTS`, each goblin's and guard's start;<br>• `LEVEL_5_SWORDS`;<br>• `LEVEL_5_FRESH` and `level_5_fresh()` | Appending Level 5 changes where Level 4's card and Continue lead |

**Used, not changed:**
- Level 1's `goblin.gd` and `goblin.tscn` (the guard extends the script), `waystone.tscn`, `portal.tscn` and `sword_pickup.tscn`;
- Level 2's `health_pack.tscn`;
- Giant Wood's `wood_ground.gd` (`pass_ground.gd` extends it) and `backdrop_fade.gd`.

No file of theirs changes.

Nothing else outside the footprint changes:
- not `rudy.gd` or `rudy.tscn`, Main, the HUD or the camera (K1, K3);
- not the goblin, the scorpion, the dunes, or Levels 1–4;
- not the save module, the walk test, `tools/make_placeholders.py`, `tools/draw_stand_ins.py`, `game/shaders/`, the wrapper or `teach/`.

### R16.4 What the tests read, and `test_level_5`'s checks

**Section 2's table gains a row:**

| What | Tests read | Tests never |
|---|---|---|
| Level 5's things | **the snow wall:** its `state`, `ticks_in_state`, `front` and `visible`; a pass block's `cut`<br>**a goblin or guard:** its `dead`, `facing`, `visible`, position and `Art` texture path; a guard's `state` and `ticks_in_state`, and its `Clank`'s `visible`<br>**the pickups:** a sword's `taken` and `visible`; the health pack's `taken` and `visible`<br>**Rudy:** his hearts, gear, mode, position, `velocity` and `is_on_floor()`<br>**the game:** `Main.state`, `Main.checkpoint_name` and `Sfx` counts | call `_touch()`, `defeat()`, `reset()`, `cut_to()`, `mend()` or any handler; set a `state`; read a member whose name starts with `_` |

**`level_5_fresh()`** checks Level 5 as it arrives:
- the wall is WAITING and hidden, its front at x 60, and every block of the pass has `cut` 0;
- every goblin and guard is alive, visible, on its walk line, and no more than 20 px right of its start in R16.2; every guard is MARCHING;
- both swords and the health pack are in place and not taken;
- nothing else is under `Enemies` (10 nodes).

**`test_level_5`** runs the real Main on Level 5 at 60 fps (it extends `scorpion_rule_test.gd`), drives Rudy only with key events carrying both codes, prints every placement of Rudy as a `FIXTURE:`, and runs in the scratch form inside the bracket. Expected values come from R16.2, never from the scripts' constants.

| ID | Checks |
|---|---|
| AV1 | With Rudy at the start and no input for 300 ticks, the wall stays WAITING and hidden, its front at x 60 |
| AV2 | Rudy holds D from the start. The wall is RUNNING and shown within 1 tick of his x reaching 900. While he runs at full speed (560 px/s), its front stays 840 px behind him, within 12 px |
| AV3 | Standing still after the trigger, the front moves exactly 8 px on every tick (480 px/s *GDD*), over 30 ticks |
| AV4 | Caught. Rudy has taken the sword at x 500 and stops past the trigger:<br>• within 1 tick of the front passing his x, he is off the floor, and he is FALLEN within 40 ticks;<br>• hearts 3 → 2 (a fall, not a hit that takes the sword: M-10 *GDD*), and one more `hurt` sound;<br>• he gets up at the start, (300, 560), without gear, in play;<br>• the wall is WAITING, hidden, its front at x 60 |
| AV5 | The pass is mended: after AV4, every block of the pass has `cut` 0, and Rudy placed over the summit at x 1000, which the snow had taken, lands on it at y 560 |
| AV6 | Spent: with the wall running, Rudy is placed at (6400, 840). The front reaches x 6000 and stops: SPENT, front 6000 for 120 more ticks. Hearts stay 3 |
| AV7 | After the waystone. Rudy walks over the waystone (checkpoint "waystone"), then walks left past x 6000, where the spent snow has taken the ground. He falls: hearts 3 → 2, and he gets up at the waystone's `SpawnPoint`, x 6420. The wall is WAITING and stays WAITING for 300 ticks while he walks the fortress |
| SH1 | GuardB, with Rudy at the start, moves exactly 4/3 px a tick (80 px/s) from x 7700, turns at 8500, and never leaves 7700–8500 over 900 ticks |
| SH2 | The turn. Rudy, without gear, stands in front of GuardB as it marches toward him, and jumps over it by input:<br>• it is TURNING on the tick after his x crosses its x;<br>• its x does not change over the next 48 ticks;<br>• on the 48th tick it faces him, MARCHING, and then moves toward him;<br>• hearts stay 3 |
| SH3 | A cut from its front is refused. Rudy with the sword, facing GuardB as it marches at him, swings when it is 75 px away:<br>• it stays alive;<br>• `Clank` shows within 3 ticks and is hidden exactly 18 ticks after it appeared;<br>• he keeps the sword, hearts 3, and no `stomp` sound plays |
| SH4 | Its shield does not stop its touch: after SH3 it walks into him, and the sword is knocked off (gear NONE), hearts 3, one more `hurt` sound (M-09 *GDD*) |
| SH5 | A cut from behind defeats it: Rudy with the sword runs up behind GuardB as it marches away and cuts it. It is `dead`, and it was never TURNING (he never passed it); its texture is then `ENEMY-GUARD-SQUASH` |
| SH6 | Over it and back, by input: Rudy with the sword jumps over GuardB, turns in the air and cuts on landing. It is `dead` while still TURNING, before its 48th tick |
| SH7 | A stomp on the helmet: Rudy falling onto GuardB defeats it, one more `stomp` sound, hearts 3, and he rises (`velocity.y` < 0) within 2 ticks |
| SH8 | Its frames: `ENEMY-GUARD-WALK-A` and `-WALK-B` while it marches (both seen), `-TURN` on every tick of TURNING, and `-SQUASH` once defeated, under `res://content/level_5/art/` |
| SH9 | After a death (AV7's fall), GuardA and GuardB, defeated before it, are back: alive, visible, MARCHING, at their starts, facing right, the `Clank` hidden |
| FP1 | The health pack on the tower: at 2 hearts, touching it gives one back and it is taken. After a death it is back at (9700, 380), not taken and visible |

That is 17 checks.

**Mutations**, run by the session in a copy outside the repository. Each must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| v1 | the front moves 10 px a tick | AV3 |
| v2 | no lead: 8 px a tick only | AV2 |
| v3 | a lead of 960 px | AV2 |
| v4 | the wall starts at once, with no trigger | AV1 |
| v5 | the pass is never cut, so the wall never catches him | AV4 |
| v6 | being caught is a hit (`take_hit()`), not a fall | AV4 |
| v7 | `reset()` leaves the wall where it was | AV4 |
| v8 | `reset()` does not mend the pass | AV5 |
| v9 | the wall never stops | AV6 |
| v10 | the guard keeps walking while TURNING | SH2 |
| v11 | the turn takes 30 ticks | SH2 |
| v12 | the guard turns whenever Rudy is behind it, with no crossing | SH5 |
| v13 | a cut from the front defeats it | SH3 |
| v14 | a cut from behind is refused too | SH5, SH6 |
| v15 | no `Clank` | SH3 |
| v16 | every touch is a hit, with no stomp | SH7 |
| v17 | the guard shows the goblin's frames, with no TURN frame | SH8 |
| v18 | `reset()` leaves a defeated guard dead | SH9 |
| v19 | the guard marches at 100 px/s | SH1 |
| v20 | the pack sits outside `Enemies` | FP1 |

### R16.5 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. Level 1's, Level 2's and Level 3's cards still lead where they did, so every row that reads them is unchanged.

**Re-pinned** (the expected behaviour changes, because Level 4 is no longer the last level):

| Where | Now | After |
|---|---|---|
| LV1 (`test_levels_list.gd:31`) | the list is `level_1`, `level_2`, `giant_wood`, `level_4` | `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5` |
| LV4 (`:40-44`) | after `""` and Level 1, Level 2; after Level 2, Giant Wood; after Giant Wood, Level 4; after Level 4, nothing; after `dunes.tscn`, nothing | the same, except that after Level 4 comes Level 5, and after Level 5, nothing |
| TM7 (`test_menu_title.gd:117`, `:120`, and `_continue_to()` at `:141`) | with every level completed (fixture `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4`), Continue runs the last level, Level 4, and `level_4_fresh()` | the fixture gains `level_5`. Continue runs the last level, Level 5, at `LEVEL_5_START`, and `level_5_fresh()` |

**Follows:** none; the probe found none.

**Still passing, as the probe showed:**
- LW0–LW5, which follow the list: 26 checks with five levels;
- R13.7, EC4, R14.4 and R14.5;
- every other assertion in the two files;
- every other suite, at its count.

Each re-pinned file's header says what Revision 16 changed. `HANDOFF.md` gives each row's old and new wording.

### R16.6 How the session goes

1. This revision is added to the brief, as accepted, with my choices for K1–K6.
2. **Level 5:**
   - the list entry;
   - the manifest, the placeholders, one import, mipmaps, and a second import;
   - `tools/stand_ins/level_5.py`, the drawing, `--check level_5` (16 `stand-in`), one import, and a listing showing that no `.import` file changed;
   - the scenes and scripts;
   - the route, from the grey box's.

   **Gate:** every suite runs. Exactly R16.5's rows fail, each as R16.1 shows. The walk test passes 26 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide. If the route cannot reach the circle with no death, the layout is amended in a dated note before any node moves.
3. **Mock frames:** composed in Pillow from the stand-ins at the real camera positions, kept under `logs/`, for me to look at before I play. They show the top of the pass with the wall at the screen's edge, a gap, the foot with the waystone and the stand, the outer wall with GuardA, the tower, and the far gate.
4. `test_level_5` and its mutations v1–v20.
5. The re-pin: exactly R16.5's rows, and X21's constants and helper.
6. The final rerun, as the start's, inside the bracket, with the walk test twice and `test_level_5` in the scratch form and plain. Then `HANDOFF.md`, with:
   - "How a level session uses the contract", carried forward;
   - what this session learned;
   - a prediction for Level 6;
   - a list of what the main session should fix in `CLAUDE.md`.

Then I play the level, under `../play-home`. Commits are mine.

---

## Revision 17 — 2026-12-19, after my first play of Level 5: Level 4 says its goal, and the snow wall settles

**Status: accepted on 2026-12-19.** I read the draft, with Claude's mock frames (`logs/level5-revision17/l5_settle_contact.jpg` and `l4_contact.jpg`, not committed), and accepted it as written, with Claude's recommendation for each of U1–U3 ("接受，开始做", "accept, start"), before the Level 5 session edited anything for it.

**Why.** I played Levels 1–5 under `../play-home` on 2026-12-19, after the Level 5 session's final rerun (Revision 16). I asked for two changes:
- **Level 4.** "如果说要打败那3个弓箭手才会通过第4关的话，那我觉得在第4关，开头还要加一些提示不然玩家要一直走到最后才知道" ("if the three archers must be defeated to pass Level 4, there should be a hint at its start; otherwise a player learns it only at the end"). Today the goal shows only when Rudy touches the dark circle at x 9600, as `LockHint` ("3 archers left").
- **Level 5.** At the end of the chase, at the fortress, the snow wall should "原地抖2下，然后就没了" ("shake twice where it is, then be gone"). I left the way it goes to Claude: "不一定按照我说的……你想一种比较好看的一种让雪消失的方法" ("not necessarily as I said; think of a good-looking way for the snow to disappear"). Today it stops at x 6000 and stays there, SPENT, and so does the cut under it (R16.2).

Where this revision and Revision 11 or Revision 16 differ, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-19 in the Level 5 session, from my words above, two prototypes in a copy outside the repository (R17.1), and mock frames. Every value below is *proposed*. Decisions U1–U3 (R17.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R17.1 The prototypes

Both ran in a copy of this worktree's `game/` and `scripts/` in the session's scratchpad, through the real Main at 60 fps, under the copy's own scratch `HOME`. Nothing in the repository changed.

**The settle.** `avalanche.gd` with a fourth state, SETTLING, as R17.3 has it. With the wall running, Rudy was placed at (6400, 840):
- the front reached x 6000 55 frames later, and the wall was SETTLING on that tick;
- `Art`'s x swung to 18 px and back twice in the first 12 ticks, then to 10 px and back twice in the next 12, and was 0 on tick 24;
- its alpha fell from tick 25 and was 0 on tick 72;
- on tick 96 it was SPENT and hidden, and every block of the pass had `cut` 0;
- Rudy, placed at (6100, 840), walked left to x 5591 on the floor at y 840 on every tick. Hearts stayed 3.

Claude tried two other ways first, and the mock frames showed their faults:
- the wall sliding down into the ground: the art fills the view's height, so its straight top edge showed as it slid;
- the wall squashed toward the ground: its round lumps became flat ovals.

The third, kept here, fades the wall where it is, under a cloud of powder.

**The goal line.** An `Objective` layer in a copy of `level_4.tscn`, as R17.3 has it:
- the start line was visible on Level 4's first frame, with its text, and hidden 268 frames later. That is the prototype's count; the build counts it exactly;
- after Rudy was placed on the pirates' ship, the line read `3 archers left on this ship`.

In the game's own font, Open Sans SemiBold at size 36, the start line is 1118 px wide and the boarding line 438 px. So the strip is 1320 px wide.

**Mock frames**, composed in Pillow from the levels' art at the real camera positions (`logs/level5-revision17/`, not committed; `mock_r17.py` makes them):
- `l5_settle_contact.jpg`: the settle at ticks 0, 3, 9, 15, 36, 50, 66 and 96, with Rudy at the waystone looking back;
- `l4_contact.jpg`: Level 4's first frame with the start line, and the boarding line as Rudy lands on the cargo beside Archer C.

The powder's puffs come from Python's RNG there, not Godot's. Their pattern differs from the game's; their sizes, speeds and fades are the same.

### R17.2 Decisions

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| U1 | **How the snow wall ends** | **Two shudders in place, then it fades out under a cloud of powder.** It shudders twice, 18 px and then 10 px, over 0.4 s. Then, over 0.8 s, it fades where it stands while soft puffs of powder bloom across its face and drift forward and up. The last puff is gone 1.6 s after it stopped. It never moves down or changes shape | (b) the two shudders, then a plain fade: my words exactly, with no powder;<br>(c) the shudders, then it sinks into the ground: tried in R17.1, and its straight top edge shows;<br>(d) the shudders, then it bursts at once into powder, the wall hidden on the spot: abrupt |
| U2 | **The pass once the wall is gone** | **Mended: the ground is whole and solid again.** The pass's art was never cut (R16.2), so once the wall is gone it looks whole, and it must then be whole | (b) the cut stays: the pass would look whole and be a pit, a trap a player cannot see;<br>(c) the cut stays and new art shows it, such as a drift or a broken path: a new stand-in row, and walking back up the pass is closed for good |
| U3 | **How Level 4 says its goal** | **A line at the top of the screen, twice:**<br>• when the level starts, for 4 s: `Defeat the 3 archers on the pirate ship to light the teleport circle`;<br>• again as Rudy boards the pirates' ship, with the count: `3 archers left on this ship`.<br>It is a layer in Level 4's own scene, so the HUD and Main do not change | (b) the start line only: easy to miss while watching Rudy, and the player cannot tell which archers are the three;<br>(c) a sign board in the world near the start: a new stand-in row for Level 4, and a player can run past it;<br>(d) a counter on the HUD for the whole level: an X item to the HUD, shared by every level |

### R17.3 The rules

**Snow wall** (`avalanche.gd`, `avalanche.tscn`). This replaces R16.2's "SPENT … It stays there, and so does the cut". The rest of its rule is unchanged.
- States **WAITING**, **RUNNING**, **SETTLING**, **SPENT**. `state` is still read-only, with `ticks_in_state` and `front`.
- **RUNNING → SETTLING** on the tick the front reaches x 6000. The front stays at 6000 from then on.
- **SETTLING**, with *t* its `ticks_in_state`, counted from 1:
  - *t* 1–24, two shudders. `Art`'s x is 18 · sin(2π *t* / 12) px while *t* ≤ 12, then 10 · sin(2π *t* / 12) px. It is 0 on *t* 12 and *t* 24, and never more than 18 px either way. `Art`'s y and scale do not change.
  - *t* 25–72, the fade. `Art`'s alpha is 1 − (*t* − 24) / 48, so it is 0 on *t* 72.
  - The powder. `Powder`, a child `Node2D` drawn over Rudy (`z_index` 1), draws 120 soft puffs:
    - each is born between *t* 20 and *t* 56, at a spot across the wall's face: −1760 to +60 px from the front, y 40 to 1060;
    - it drifts 0.6–3.0 px a tick forward and 0.2–1.4 px a tick up;
    - its radius starts at 50–100 px and grows to 1.9 times that;
    - it fades out over its life of 34–40 ticks, so every puff is gone by *t* 96;
    - the draws come from a `RandomNumberGenerator` seeded with 6000, so every settle is the same;
    - the puff is a radial white-to-clear `GradientTexture2D` made in code, so there is no new art row.
  - The cut stays while it settles. A Rudy who walks left past x 6000 then still falls, as before.
- **SPENT** on *t* 96: hidden, and every block of the pass mended (`cut` 0). It stays SPENT and hidden, and never starts again until Main's reset.
- **`reset()`** also puts `Art`'s x back to 0 and its alpha back to 1, and drops the powder.
- It still changes nothing of Rudy's. No sound (D6).

**The goal line** (Level 4: `objective_banner.gd`, and a node `Objective` in `level_4.tscn`).
- **The nodes.** `Objective` is a `CanvasLayer` in Level 4's scene, outside `Enemies`. It holds:
  - `Band`, a strip of `Color(0.08, 0.05, 0.05, 0.55)`, 1320 × 80 px, at the top centre (x 300–1620, y 128–208), below the hearts;
  - `Band/Text`, a `Label` in the HUD's colours and outline (Revision 8's `FullHint`), size 36, centred in the strip.
- **The start line.** `Defeat the 3 archers on the pirate ship to light the teleport circle`, shown from the level's first physics tick:
  - fully shown for 240 ticks (4 s);
  - then it fades over 30 ticks;
  - it is hidden exactly 270 ticks after it appeared.
- **The boarding line.** On the tick Rudy's x goes from below 7100 to 7100 or more, which is the pirates' ship, while any of the circle's guards lives:
  - it reads `3 archers left on this ship`, `2 archers left on this ship` or `1 archer left on this ship`, counted from the circle's `guards` and their `dead`;
  - it is shown for 180 ticks, then fades over 30, and is hidden exactly 210 ticks after it appeared;
  - it replaces a line still showing.
- **What stops or resets it.**
  - It counts physics ticks, so the pause stops it.
  - It is not under `Enemies`, so a death neither shows the start line again nor hides a line that is showing.
  - Restart level and Continue load the level afresh, so the start line shows again.
- **What it touches.** It reads only Rudy's position and the guards' `dead`, and changes nothing. No sound, no art row.

### R17.4 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X22 | Level 4's scene, `game/content/level_4/level_4.tscn`: one `ext_resource` and the nodes `Objective`, `Band` and `Text`. A new script, `game/content/level_4/objective_banner.gd`, with its `.uid` | U3. Nothing else of Level 4 changes: not `gated_portal.gd`, the archers, the arrows, its art, its stand-ins or its route |
| X23 | `game/tests/test_level_4.gd` gains OB1–OB3 (R17.5), so 21 checks become 24 | The goal line's rules need checks of their own |

Inside Level 5's own footprint: `avalanche.gd`, `avalanche.tscn` (the node `Powder`) and `test_level_5.gd`.

Nothing else changes: not Main, the HUD, `rudy.gd`, `gated_portal.gd`, the walk test, the shared tools, `game/shaders/` or `teach/`.

### R17.5 The tests

**Section 2's rows gain:**
- for Level 5's wall, `Art`'s `position` and `modulate.a`;
- for Level 4, the `Objective/Band` node's `visible` and `modulate.a`, and its `Text`'s `text`.

Tests never read the powder: whether it looks good is judged in play.

**`test_level_5`**, 17 → 18 checks:

| ID | Now | After |
|---|---|---|
| AV6 (re-pinned) | the front reaches x 6000 and stops, SPENT, front 6000 for 120 more ticks; hearts 3 | the front reaches x 6000 and stops: SETTLING on that tick.<br>• Over *t* 1–24, `Art`'s x leaves 0, is never more than 18 px either way, and is 0 on *t* 24; its alpha stays 1.<br>• Its alpha then falls on every tick of *t* 25–72, and is 0 on *t* 72.<br>• The wall is hidden and SPENT exactly 96 ticks after SETTLING began, then stays SPENT and hidden, front 6000, for 120 more ticks.<br>• Hearts stay 3 |
| AV7 (re-pinned) | after the waystone, Rudy walks left past x 6000, where the spent snow took the ground, and falls; one heart, up at x 6420; the wall waits for 300 ticks | after the waystone, Rudy walks left past x 6000 onto the settled pass and is on the floor at y 840 on every tick down to x 5600. Then a fixture places him over the second gap, at (3750, 600). He falls: hearts 3 → 2, up at x 6420. The wall is WAITING, and stays WAITING for 300 ticks while he walks the fortress |
| AV8 (new) | — | the cut while it settles: Slope2's `cut` is 2100 on every SETTLING tick, and every block's `cut` is 0 on the tick the wall is hidden |

SH9 still reads the guards after AV7's death, now the fall into the second gap.

**`test_level_4`**, 21 → 24 checks:

| ID | Checks |
|---|---|
| OB1 | On Level 4's arrival, `Band` is visible on the first frame, and `Text` reads the start line. Its alpha is 1 through tick 240, falls after, and it is hidden exactly 270 ticks after it appeared |
| OB2 | Rudy placed on the pirates' ship (a fixture from deck A) with all three guards alive: within 2 ticks the line reads `3 archers left on this ship`; it is hidden exactly 210 ticks after it appeared |
| OB3 | With Archer C defeated by a stomp (a fixture), a new boarding reads `2 archers left on this ship`. With Archers C, D and E all defeated, a boarding shows nothing for 60 ticks |

**Mutations**, in a copy outside the repository. Each must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| v21 | no shudder | AV6 |
| v22 | shudders of 30 px | AV6 |
| v23 | hidden at once when the front reaches 6000 | AV6 |
| v24 | never hidden | AV6 |
| v25 | the pass is not mended when it is hidden | AV7, AV8 |
| v26 | the pass is mended when it starts to settle | AV8 |
| o1 | the start line never shows | OB1 |
| o2 | the start line never hides | OB1 |
| o3 | the boarding line restarts on every tick past x 7100 | OB2 |
| o4 | the count is always 3 | OB3 |
| o5 | the boarding line shows with every guard dead | OB3 |

**The assertions that change:** AV6 and AV7, both Revision 16's and not yet committed. Each is re-pinned to this revision's rule; none is deleted, and no expected value is weakened. No other assertion changes.

**Still passing, predicted:**
- the walk test, 26 checks twice, with the same `COUNTED:` lines (Level 4 1205, Level 5 1214). The goal line moves nothing, and the settle happens behind Rudy;
- `level_4_fresh()` and `level_5_fresh()`, whose `Enemies` counts do not change;
- every other suite, at its count.

### R17.6 How it goes

1. This revision is added to the brief, as accepted, with my choices for U1–U3.
2. The settle in `avalanche.gd` and `avalanche.tscn`; the goal line in Level 4. One import, then `git status` shows only the files R17.4 names.
   **Gate:** every suite runs. Only AV6 and AV7 fail, and each fails on its old wording: AV6 sees SETTLING where it expected SPENT, and AV7's walk left does not fall. The walk test passes 26 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide.
3. The new mock frames, made from the built values.
4. The tests: AV6 and AV7 re-pinned, AV8, OB1–OB3; then mutations v21–v26 and o1–o5.
5. The final rerun inside the real-folder bracket, with the walk test twice, and `test_level_4` and `test_level_5` both in the scratch form and plain. Then `HANDOFF.md`, and the list "Stale in `CLAUDE.md`" gains `test_level_4`'s count.

Then I play Levels 4 and 5 again, under `../play-home`. Commits are mine.

---

## Revision 18 — 2026-12-19, after my second play of Level 4: Archer D out from under yard B2

**Status: accepted on 2026-12-19.** I read the draft, with Claude's mock frame (`logs/level4-r18/d_compare.jpg`, not committed), and accepted it as written, with Claude's recommendation for V1 and V2 ("接受，开始做", "accept, start"), before the Level 5 session edited anything for it.

**Why.** After Revision 17, I played Level 4 under `../play-home` and found its last two archers hard. In my words: "其中有一个哥布林的位置是只能用剑来杀的，就不能踩死，因为上面那个哥布林它踩的那个木板挡住了，我如果按跳的话会直接跳到上层" ("one of them can only be killed with the sword, never stomped: the plank the goblin above stands on is in the way, and pressing jump takes me straight up to the upper level"). I asked for the upper level to be moved, so that a Rudy without the sword can still stomp that archer. The archer is Archer D, and the plank is yard B2. The GDD gives the goblin archer "stomp yes" (`../assignment-8/pitch/GDD.md:133`), and R11.2's H1 says an archer is defeated "by one stomp or one cut". Archer D's place breaks that rule.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-19 in the Level 5 session. It drew on my report, R11.2, Revision 13 and the probes in R18.1. Decisions V1 and V2 (R18.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R18.1 The probes

All of them ran on copies outside the repository, each under its own scratch `HOME`. The scripts, logs and frames are in `logs/level4-r18/`.

**Why D cannot be stomped.**
- Archer D stands at (8380, 560) on yard B1 (x 8080–8440, walk line 560). Its box is x 8360–8400, with its top at y 442.
- Yard B2 (x 8300–8660, walk line 380, one-way) is 62 px above D's head.
- Rudy's jump is always the full 294 px (`rudy.gd:70`); releasing the key early does not shorten it. From yard B1 his feet rise to y 266, through yard B2. Any fall over D therefore meets yard B2 first, and he lands on it.

**Stomps by input** (`probe_d_stomp.gd`). Each trial starts a fresh Level 4 with Rudy, without the sword, standing on ratline B (x 7890–8040) or on yard B1 (from x 8090 to 60 px left of D). D and jump are pressed on the same frame, D is released after 0–32 ticks in steps of 4, and the outcome within 90 ticks is recorded:

| Layout | Stomps from ratline B | Stomps from yard B1 |
|---|---|---|
| Now: D at x 8380 | 0 of 99 (lands on yard B1: 64) | 0 of 144 (lands on yard B2: 95) |
| (a) D at x 8200 | 25 of 99 | 7 of 36 |
| (a') D at x 8180 | 24 of 99 | 6 of 30 |
| (b) yard B2 moved 160 px right, to x 8460–8820 | 0 of 99 | 31 of 144 |

**The same input in both layouts** (`probe_path.gd`). Rudy is on ratline B at x 7965; D and jump are pressed together, and D is released after 24 ticks.
- Now, he lands on yard B1 at x 8198, beside D, with hearts 3.
- With D at x 8200, he comes down on D's head on tick 30 and stomps it, with hearts 3.

So the natural move, a running jump from the ratline toward D, becomes a stomp. The mock frames `d_now.jpg`, `d_moved.jpg` and `d_compare.jpg` draw his real path over Level 4's stand-ins.

**Archer E** (8600, 380) can already be stomped: nothing is above it. From yard B2, 31 of 144 jumps stomp it (`probe_e_stomp_dA8200.log`, with D at 8200).

**The suites with D at x 8200,** before any test or route changes. Five suites were run on the copy:
- `test_level_4` stops after 19 checks with 4 failures. AR13, AR11 and AR12 fail, because their fixtures sit at the old offsets from D. Then `_defeat_c_and_d()` stops the run, "one cut did not defeat Archer D": it places Rudy 70 px left of the old D, which is now behind him.
- `test_menu_end_card`: EC4 fails, because `level_4_fresh()` expects D at its old start.
- The walk test: LW2.level_4 fails, because the route no longer defeats D, so the circle stays shut. LW3–LW5 for Level 4 follow. Then LW3.level_5 failed on a fresh Main (below).
- `test_menu_title` and `test_scorpion_r14_flow` pass.

**A flaw found on the way: LW3 compares floats exactly.**
- LW3 checks `best == t / 60.0`, where `best` is the saved time as read back from the JSON file.
- The save writes full precision (`progress.gd:219`). But Godot 4.7.2's JSON parser reads back a slightly different number for some values: for t from 300 to 3000, 168 of 2701 tick counts (6 %), 1211 among them (`jsonprobe/probe.gd`).
- That is why LW3.level_5 failed at 1211 ticks. It passes at 1214, and Level 4's 1205 passes too, by luck.
- A retuned Level 4 route has a new tick count, so LW3.level_4 could fail for this alone. In play it changes nothing a player sees: the card shows two decimals.

### R18.2 Decisions

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| V1 | **How Archer D is made stompable** | **Archer D moves 180 px left, from x 8380 to x 8200.** It stays on yard B1, 100 px from its left end and 80 px left of yard B2's left end, so nothing is above it. Nothing else moves: the yards, mast B, the art and the other archers stay. A running jump from ratline B comes down on its head (R18.1) | (b) move yard B2 160 px right (x 8460–8820) and leave D. Revision 13's aim fixtures would not move, but yard B2 would no longer cross mast B (x 8270–8470 at game scale) and would hang beside it. Only a hop from yard B1 stomps D, never the run from the ratline;<br>(c) leave it: Archer D stays sword-only, which my report rules out |
| V2 | **LW3's float comparison** | **Fix it in this revision:** LW3 compares with `is_equal_approx(best, t / 60.0)`. At 20 s that allows about 0.0002 s, while one tick is 0.0167 s, so it still tells every tick count apart. One line in the shared walk test | (b) leave LW3 as it is. If the retuned route's count falls in the 6 %, move a jump in the route until it does not. That hides the flaw, and it would trip again on Level 6 or on any route change |

### R18.3 The change

- **`level_4.tscn`:** `Enemies/ArcherD`'s position becomes (8200, 560). R11.2's row `Enemies/ArcherD | (8380, 560), facing left` becomes `(8200, 560), facing left`.
- **What follows from the move,** by R11.2's and Revision 13's own rules, which do not change:
  - D's bow, facing right, is at (8230, 488);
  - it wakes while Rudy is within x 7300–9100;
  - the circle's left edge, x 9520, is 1320 px away, so D never wakes while Rudy stands on the circle.
- **Unchanged:** the rest of Level 4, its art and stand-ins, the goal line (Revision 17), and every other level.

### R18.4 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X24 | `game/content/level_4/level_4.tscn`: ArcherD's position, one line | V1 |
| X25 | The tests that read D's place (R18.5): `LEVEL_4_STARTS["ArcherD"]` in `scorpion_rule_test.gd`, and in `test_level_4.gd` the fixtures that follow D, plus a new check, AR16. `test_level_4` goes from 24 checks to 25 | The fixtures follow the node, and my request needs a check of its own |
| X26 | `game/tests/level_routes/level_4.json`: the steps from ratline B to yard B2, retuned. R11.2 lets the route move a jump, never a node. The walk test's `COUNTED: level_4` changes from 1205 | The route cut D where it used to stand |
| X27 (V2) | `game/tests/test_level_walk.gd`: LW3's `best == t / 60.0` becomes `is_equal_approx(best, t / 60.0)`, with its header saying why | R18.1's flaw. The walk test is shared (R5.3), so it changes only by this dated revision |

### R18.5 The tests

**Fixtures that follow D.** The expected values do not change: IDLE, DRAWING within 1 tick, the launch at the bow, 15°, hearts 3.

| Constant (`test_level_4.gd`) | Now | After | Why |
|---|---|---|---|
| `ARCHER_D` | (8380, 560) | (8200, 560) | the node |
| `BOW_D_RIGHT` | (8410, 488) | (8230, 488) | 30 px in front of D, 72 px above its feet (R11.2) |
| `ABOVE_D` | (8600, 380), about 42° above the bow's level | (8420, 380), about 42° above | on yard B2, at the same offset from the bow |
| `BELOW_D` | (8420, 840), about 88° below | (8240, 840), about 88° below | on deck B, at the same offset |
| `IN_AIM_D` | (9100, 840), about 23° below | (8580, 840), about 40° below | At the same offset it would be (8920, 840), inside PirateGoblinD's patrol (x 8700–8960), and (9100, 840) would be exactly 900 px from D, at the edge of its range. 40° is inside the aim (15° above to 75° below), and x 8580 is clear of the goblin |

`LEVEL_4_STARTS["ArcherD"]` in `scorpion_rule_test.gd` becomes (8200, 560); `level_4_fresh()` reads it, and so EC4 does. The wording of AR11, AR12 and AR13 follows: their positions, and "about 40 degrees below" for IN_AIM_D. `_defeat_c_and_d()` keeps placing Rudy 70 px left of `ARCHER_D`, now x 8130 on yard B1.

**AR16 (new):** Archer D can be stomped by input.
- On a fresh Main, Rudy without the sword stands on ratline B at x 7965 (a fixture).
- D and jump are pressed on one frame, and D is released after 24 ticks.
- Within 40 ticks Archer D is dead, with one more `stomp` sound, hearts 3 and gear NONE.

**Mutations,** in a copy outside the repository. Each must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| d1 | Archer D back at x 8380 | AR16 (and AR11–AR13, whose fixtures then sit at other angles) |
| d2 | yard B2 widened left to x 8100, over D again | AR16 |
| w1 (V2) | Main saves one tick more than it played (`Progress.record(id, _play_ticks + 1)` in a copy of `main.gd`) | LW3, for every level: the tolerance still tells one tick apart |

**Still passing, predicted:** every other suite at its count; `test_level_5` 18; the walk test 26 checks twice, with `COUNTED` unchanged for Levels 1, 2, 3 and 5 and the same new value for Level 4 in both runs; `test_menu_end_card` 9, with EC4 passing again once `LEVEL_4_STARTS` is re-pinned.

### R18.6 How it goes

1. This revision is added to the brief, as accepted, with my choices for V1 and V2.
2. ArcherD is moved and the route retuned; then one import. **Gate:** every suite runs. Exactly these fail, as R18.1 showed: AR13, AR11 and AR12, then `_defeat_c_and_d()`'s abort in `test_level_4`; and EC4 in `test_menu_end_card`. The walk test passes 26 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide.
3. The re-pins and AR16 (X25), and LW3 (X27); then mutations d1, d2 and w1.
4. The final rerun inside the real-folder bracket, with the walk test twice, and `test_level_4` and `test_level_5` both in the scratch form and plain. Then `HANDOFF.md`.

Then I play Level 4 again, under `../play-home`. Commits are mine.

---

## Revision 19 — 2026-12-19, Level 6, Ambervale, after, before its session edits anything

**Status: accepted on 2026-12-19.** I read the draft, with Claude's layout sketch (`logs/level6-plan/level_6_layout.png`, not committed), and accepted it as written, with Claude's recommendation for each of Y1–Y10 ("接受，开始做", "accept, start"), before the Level 6 session edited anything.

**Why.** Level 6, id `level_6`, is the last of the levels Revision 10 opened (R10.1, L1). It starts after Level 5 was merged (`ec81f74f`) and `CLAUDE.md` and `HANDOFF.md` were brought up to it (`e9a55cad`). Its start rerun passed: every suite at the counts of `HANDOFF.md`'s final rerun, inside the real-folder bracket. The walk test gave 26 PASS twice, with COUNTED 734, 931, 1329, 1206 and 1214 (6147 frames). RF1–RF4 passed on my save (`99dac845…389402`).

Before planning, the session ran every suite on a throwaway copy with a stand-in `level_6` after `level_5` (R19.1), as `HANDOFF.md`'s "Level 6, predicted" says. It confirmed that prediction, with no correction. It then built the whole level as a grey box in a second copy, with Voss, his attacks, the arena and one change to Main's camera (X28), and had a bot beat him by input through the real walk test, with no hit.

This revision lists the level, every change outside the footprint and every re-pin before any edit. Where it differs from R5.4, R7.4, R10.2 or R10.3, this revision holds.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-19 in the Level 6 session, from:
- the GDD (`../assignment-8/pitch/GDD.md`):
  - the level tables at :164 and :196, Level 6 at :226, and its story at :239 and :243;
  - the boss: S-05 at :120 and :137, the phases at :143-147, and the boss row at :135;
  - P2 at :49, M-05 at :102, M-08 at :105, M-09 at :106, M-10 at :107, M-11 at :108, M-13 at :110, S-03 at :118;
  - S-06 at :121 and :149;
  - the look at :282 and the contrast at :293;
  - SFX-VOSS-CHARGE, -SHARD, -BEAM and -LAND at :354, and F-16 at :391;
- Revision 10 (L1, L2, and R10.2's paragraph on Level 6), Revision 12 (the sword at the start) and Revision 15 (the block);
- this folder's code at `e9a55cad`;
- the probes in R19.1.

Values marked *GDD* are the GDD's; every other value is *proposed*. Decisions Y1–Y10 (R19.2) are mine: for each I chose Claude's recommendation, the first of its options.

### R19.1 The probes

**The suites (copy A).**
- **The copy:** this folder at `e9a55cad`, made with `git archive`, in the session's scratchpad, outside the repository.
  - `levels.gd` gained `{"id": "level_6", "path": "res://content/level_6/level_6.tscn"}` after `level_5`.
  - The stand-in `content/level_6/level_6.tscn` is Level 5's probe stand-in: one flat ground from 0 to 6400, the sword at 2000, the waystone at 2300, the circle at 6000 and `Bounds/Right` at 6400.
  - Under `Enemies` it has two things that are not scorpions, Level 1's goblin at (3000, 400) and Level 5's shield guard at (3600, 400), both out of Rudy's way.
  - Its route holds D.
  - Everything ran under the copy's own scratch `HOME`, through the copy's own wrapper, never with the real-folder pair.
- **What passed:** every suite but the two below, at its count, frame counts included.
  - The audit's digest is unchanged (`3793a39b…`).
  - The walk test gave `RESULT PASS: 31 checks, 0 failed, 6902 frames` twice, with the same `COUNTED:` lines: `level_1: 734`, `level_2: 931`, `giant_wood: 1329`, `level_4: 1206`, `level_5: 1214`, `level_6: 610`.
  - LW4.level_5 now reads the go-on line, and LW5.level_5 leads to `level_6`. LW4 and LW5 for `level_6` read the last level's card and give the title.
- **What failed:**

  | Suite | Result | How |
  |---|---|---|
  | `test_levels_list` | 5 checks, 2 failed | LV1 (`[… "level_5", "level_6"]`) and LV4 (`level_5.tscn -> "res://content/level_6/level_6.tscn"`) |
  | `test_menu_title` | 9 checks, 1 failed | TM7: with its fixture's "every level", Continue ran `level_6`, the first level with no best time; its arrival check said "not Level 5" |

- **No error line and no abort.** There is no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line, and no `setup:` line, in any log. The `ERROR:` lines are of the same kinds as the start rerun's: "resources still in use at exit", and WR6's `level_9` line.
- **Nothing passes that stops testing what it says.** Checked by reading and by search: no other test reads Level 5's card or claims Level 5 is last. `test_level_5` never presses Enter on Level 5's card; R13.7, EC4, R14.4 and R14.5 read cards that do not change (H6).
- **`HANDOFF.md`'s prediction holds, with no correction:** LV1, LV4 and TM7 are re-pinned (TM7's fixture gains `level_6`, its arrival check moves to Level 6's, through a Level 6 branch in `_continue_to()`), LW4 and LW5 follow the list, and the walk test has 31 checks.
- **Time:** the walk test's 6902 frames took 2.1 s of wall clock, so its 300 s timeout is far off.

**The level as a grey box (copies B and C).** Every node of R19.2's layout was built from its numbers, with Voss, his four attacks, the gate, the floors, the arena stand, the circle and X28's camera lock. Main was changed only by X28; `rudy.gd`, `goblin.gd`, the shield guard, the pickups and the walk test were unchanged.

| # | What | Measured |
|---|---|---|
| B1 | **X28 changes nothing elsewhere** (copy B) | Every suite ran as in copy A: exactly LV1, LV4 and TM7 failed, and every other suite kept its count, frame counts included. The audit's digest was unchanged and the scorpion cost was 0.0039 ms (at most 0.0044). The walk test gave 31 PASS twice with the same `COUNTED:` lines, Levels 1–5 unchanged |
| B2 | **The camera lock** (copy C) | As Rudy crossed x 5600, the view's left edge eased from 4536 to 5600 in 40–50 ticks, then held at exactly 5600.0–7520.0, the arena, for the whole fight |
| B3 | **One cut per landing** (copy B) | A bot beat Voss by input with no hit. The approach took 603 ticks and the fight 7509 (about 125 s): phase 1 to about tick 2900, phase 2 to about 6300, phase 3 to 7509. Through the real walk test: LW2.level_6 COMPLETE, 0 hits, `COUNTED: level_6: 8118`, 31 PASS, 14409 frames |
| B4 | **Every cut while he kneels** (copy C, Y2) | The same bot, swinging whenever it could while he knelt, beat him with no hit, in four landings (one in phase 1, two in phase 2, one in phase 3); the fight took 2917 ticks (about 49 s). Through the real walk test: LW2.level_6 COMPLETE on step 138 of 141, 0 hits, `COUNTED: level_6: 3526`, 31 PASS, 9817 frames |

**What the grey box changed before the layout was fixed.**
- **The beam** was first a bar 240 × 28 px at 24 px a tick, and the bot, jumping when it saw the bar coming, was hit by it. With the bar at 200 px and 18 px a tick, a jump started when the bar is 100–200 px away cleared every beam.
- **The bolts.** A bot that stepped to a spot "beside" a bolt crossed its path and was hit. The route moves only to spots on the same side of every bolt for the bolts' whole flight.
- **The dig.** A jump from the west ground fell short of the second ledge; the route walks onto the first ledge and jumps from x 2330–2392, before it falls (60 ticks after the touch).

**Facts checked on 4.7.2.**
- **The Goblin API Voss relies on exists:** `dead`, `facing`, `defeat(cause)`, `reset()`, `_patrol(delta)` (called every tick while not dead), `_touch(rudy, delta)` (called for each contact), `_show_frame()`, `_art`, `_box` and `_start_x` (`game/content/goblin/goblin.gd`). `_find_rudy()` is not the goblin's: it is the shield guard's (`shield_guard.gd`), so Voss defines his own.
- **Rudy's reads:** `is_slashing()` (`rudy.gd:134`), `is_blocking()` (`:138`), `block_shot(travel)` (`:145`), `take_hit(from)` (`:168`) and `can_be_touched()` (`:126`). His `_swing()` calls `defeat(&"slash")` on every `Goblin` in its live box on every live tick, so "one swing counts once" is Voss's own job (Y2).
- **`block_shot()` faces sideways only:** it is true when the shot's `travel.x` is against his facing. A shard falls straight down, so it could never be blocked even if it asked. Shards and spikes do not ask (Y3).
- **`Camera2D.limit_smoothed`:** with position smoothing on, the camera eases into a new limit instead of jumping (B2).
- **`GatedPortal`** has `guards`, a read-only `unlocked`, and `_show_lock(open)` and `_start_hint()`, which a subclass can replace (`gated_portal.gd:36`, `:39`, `:121`, `:125`).
- **Not probed:** a subclass of Level 2's `CrumblingLedge` that swaps its art (Y8). Its art is a constant set in `_enter()` (`crumbling_ledge.gd:23-24`, `:91`, `:95`); the subclass replaces `_enter()`, calls the parent's, then sets its own texture. DL1 checks it.

### R19.2 Level 6 as it will be built

**The GDD's beats** (`GDD.md:226`, `:137`, `:143-147`), and what is built:

| # | GDD | Built |
|---|---|---|
| 1 | the approach, about 40 s: shield guards, crumbling ground at the edges of the dig, a health pack | three shield guards (Level 5's scene), two crumbling ledges over the dig, the health pack on a mound; about 10 s (Y8) |
| 2 | the waystone at the arena's entrance, with a sword stand and a staff stand | the level's one `Waystone` inside the arena's gate, and an arena stand beside it that fills again (Y9). No staff stand (L2) |
| 3 | the arena, one screen wide, the crater in the middle and two floating stone platforms | the arena, x 5600–7520, exactly the screen's 1920 px, held on screen by X28 (Y1); the crater, two one-way platforms, and a crystal gate that closes behind Rudy |
| 4 | phase 1: amber volleys, a landing for 2 s after every third | as the GDD (Y3) |
| 5 | phase 2: shard rain and spike lines, a landing for 1.5 s after every fourth attack | as the GDD (Y3) |
| 6 | phase 3: the outer floor crumbles; a beam at head height, then a landing for 1.5 s | as the GDD, without the beam's push-back (Y3, Y4) |
| 7 | as Voss falls, the crystal sinks and the diggers are freed; the credits, then the title | the circle appears where he fell; the end card; Enter returns to the title (Y6) |

**My decisions** (Claude's recommendation, which I chose, first in each row):

| # | Question | Recommended, and chosen | Other ways, not chosen |
|---|---|---|---|
| Y1 | **The camera.** The GDD's arena is one screen wide (:137). Main's camera follows Rudy sideways, centred on him (M-13), so in a 1920 px arena the half away from him is off screen. With Rudy on the left floor at x 5920 the view is 4960–6880, and Voss's right side point (7120) is off it: his glow, the tell P2 asks for, would be unseen | **X28: Main's camera holds the arena.** A level may hold one `Marker2D`, `Bounds/ArenaLeft`. While Rudy's x is at least its x, Main's camera's `limit_left` is its x, eased in through `limit_smoothed`, so the view settles on x 5600–7520 and stays there; otherwise `limit_left` is 0, as now. On every level without the marker, nothing changes (B1). Main keeps its own camera, shake and end zoom | (b) a camera of the level's own, made current in the arena: two cameras, Main's shake on a hit and its end zoom lost there, and `_snap_camera()` after a respawn would move the wrong one;<br>(c) keep Main's camera as it is: half the arena off screen, against P2;<br>(d) an arena narrower than the screen: about 960 px, too small for two platforms, a side point each side and the shard spread |
| Y2 | **Voss under the sword.** 24 health, 2 a cut *GDD*, so 12 cuts; no stomp *GDD* (:135) | **Every swing while he kneels counts, once.** In LAND each new swing whose live box overlaps him takes 2; a swing counts on its first overlapping tick and never again (Voss waits until Rudy's `is_slashing()` is false). His health stops at a threshold: at 16 and at 8 he staggers (HURT, 30 ticks), cuts then do nothing, and the next phase begins. So each phase is 4 cuts, in as few landings as the player can manage: one landing a phase is enough if he is beside Voss as he kneels, and the bot needed four landings in all (B4: 49 s).<br>A cut at any other time does nothing but flash his amber ward for 18 ticks, so the player sees why.<br>His touch is a hit, except while he kneels, staggers or falls; then it is nothing (no stomp, no hit) | (b) one cut a landing: 12 landings, about 125 s of fight (B3), and every landing is mostly waiting;<br>(c) two cuts a landing: 6 landings, a cap the player cannot see |
| Y3 | **The attacks and their tells** (P2: "the ground glows before Voss's shards land") | **As the GDD, each with a glow first:**<br>• volley: he glows 36 ticks (0.6 s *GDD*), then a fan of three bolts aimed at Rudy;<br>• shards: three spots glow on the ground 48 ticks (0.8 s *GDD*), then shards fall on them;<br>• spikes: the crater's floor glows 48 ticks, then a line of spikes rises out of it;<br>• beam: a thin line shows at Rudy's head height for 36 ticks, then the bar sweeps across.<br>**Bolts and the beam ask `block_shot()` first** (*GDD*: blockable), as spores and arrows do. **Shards and spikes never ask** (*GDD*: not blockable) | (b) the beam not blockable, so that dropping its push-back (Y4) cannot make the block too safe;<br>(c) shorter tells in phase 3, to make it harder: no GDD value |
| Y4 | **The beam's push-back.** The GDD's block pushes Rudy back 200 px (M-05, :147), toward the edge. Only `rudy.gd` moves Rudy | **Dropped.** A blocked beam bursts at the shield, as a blocked arrow does (Revision 15, B6). The danger left is jumping it in time, or holding the shield while it passes | (b) an X item to `rudy.gd`: a public push that Rudy applies himself, so his movement keeps one writer. It changes how he moves, after Revision 15, and every Rudy suite would have to show it changes nothing else |
| Y5 | **Voss's health on screen** | **A bar inside the level** (`VossBar`, a `CanvasLayer` in `level_6.tscn`, like Level 4's goal line): "Aldric Voss" over 12 pips, one per cut, with a gap after the 4th and the 8th (16 and 8). Top centre, clear of the hearts (top left). Hidden while he sleeps, shown from his wake, hidden when he is dead. It reads Voss and writes only its own nodes. The HUD does not change, so the controls guide the main session adds later meets no other edit there | (b) the HUD shows it: an X item to `hud.gd`/`hud.tscn`, which the main session will change next for the controls guide;<br>(c) none: the player cannot tell how near a phase's end he is |
| Y6 | **The ending.** The circle, and the credits (S-06) | **The circle appears when he is dead.** `Portal` is a `VossPortal`: Level 4's `GatedPortal` with Voss as its one guard, hidden while locked and with no hint, so it shows only when he has fallen, at (6560, 960) where he knelt, with Level 4's ring of light. Then the end card; Enter returns to the title, as on the last level's card already (D4).<br>**The credits are dropped,** and so is the story's ending (the crystal sinking, the freed diggers, the sowing) | (b) the credits: an X item to Main and the HUD, a screen after Level 6's card;<br>(c) the circle always there, dim and locked, as Level 4's: it stands where he kneels, so a player reaching it to cut him meets a "locked" circle every landing |
| Y7 | **After a fall or a death** | **As the GDD:**<br>• **a fall with hearts left, after the waystone is lit** (M-10 *GDD*: "in Voss's arena a fall puts him back on the arena floor and the fight carries on"): Rudy is back at the waystone's `SpawnPoint` (5840), inside the gate. Voss keeps his health and phase; his shots in the air burst; he flies to a side point and starts his phase's list again after 60 ticks. The crumbled floors stay crumbled, and the gate stays shut;<br>• **the last heart** (M-11 *GDD*): Main starts the level over from its opening, the waystone dark, and Main's reset brings Voss back whole: 24 health, phase 1, asleep at home, the gate open, the floors mended. The guards, the pack and the stand come back too.<br>Main's `reset()` of `Enemies` does both: Voss's `reset()` reads whether he is awake and whether the waystone is lit | (b) a fall puts him back at his phase's start (24, 16 or 8): kinder, against M-10's "carries on";<br>(c) every fall restarts the fight: against M-10 |
| Y8 | **The approach, and the sword** | **About 10 s, the GDD's things in it:** three shield guards (Level 5's scene, unchanged), the dig's two crumbling ledges (a Level 6 subclass of Level 2's ledge, with earth art, its rule unchanged), the health pack (Level 2's) on a mound. The diggers are art behind the crater.<br>**The sword at x 500**, the level's `SwordPickup`, as Levels 4 and 5 have it (Revision 12, at my request): he takes it in his first steps and can cut a guard from behind | (b) the GDD exactly: no sword until the arena stand, so the guards are only jumped or stomped;<br>(c) a 40 s approach: more guards and ledges, a longer walk back after every last heart (the GDD: "the approach is short so a retry is quick") |
| Y9 | **The sword in the fight.** A hit knocks the sword away (M-09), and without it Rudy cannot hurt Voss. The GDD's stand stays empty until a respawn (M-08) | **The arena stand fills again 180 ticks (3 s) after it is taken** (`Enemies/ArenaStand`, Level 1's pickup, extended). A Rudy who loses the sword goes back to the gate for it. Any other stand keeps M-08 | (b) M-08 as written: a Rudy who loses the sword must fall into a pit on purpose to get it back;<br>(c) two plain stands, one each side: two swords, then none |
| Y10 | **The walk test** (LW2: COMPLETE by input, no death, only the existing keys and conditions) | **The approach by x conditions, the fight by ticks.** The fight's steps were recorded from the bot (B4) as `{"keys", "until": {"ticks": N}}`, after "x at least 5900 and on the floor". The game is deterministic at a fixed tick, so the steps replay tick for tick (B4 replayed in the real walk test twice). The bot stays under `logs/`, not committed, as Level 5's did. Level 6 adds about 3500 frames, about 1 s. If Voss's timings change, the bot is run again and the route replaced | (b) a fight route of conditions: the walker has no condition on Voss (R5.3), so it cannot wait for "he has landed"; a new condition is a revision of the shared walker;<br>(c) the route skips the fight: LW2 cannot reach COMPLETE |

**Not built, and why:**
- the staff stand and the staff (L2), the beam's push-back (Y4), and the credits and the story's ending (Y6);
- "up to 7 hearts" (R10.1), and the playtest question Q-01, which hangs on it;
- SFX-VOSS-CHARGE, -SHARD, -BEAM and -LAND (D6: no new sound). Their visual twins are built: "his glow, the glowing ground, the beam, the dust" (*GDD* :354);
- Voss's signals `phase_changed` and `defeated` (GDD architecture table): nothing listens for them; the bar and the circle read his fields;
- the GDD's 3 minutes, which is for the finished level. This one takes about 60 s at full speed: 3526 ticks on the grey box.

**The layout.** A block's x is its left end, and y is its walk line. Every placement the tests use comes from this table. The route may move a jump, never a node; a layout change needs a dated amendment.

| Node | Where |
|---|---|
| `StartPoint` | (300, 840) |
| `SwordPickup` | (500, 840) (Y8) |
| `Ground/West` | x 0 to 2200, walk line 840 |
| `Enemies/GuardA` | (1200, 840), beat 300 |
| `Hazards/DigLedgeA`, `DigLedgeB` | x 2200 and 2588, walk line 840; no ground under 2200–2780, the dig |
| `Ground/Middle` | x 2780 to 5920 |
| `Enemies/GuardB` | (3300, 840), beat 300 |
| `Ground/Mound` | x 3900 to 4140, top 720 |
| `Enemies/HealthPack` | (4020, 720), on the mound |
| `Enemies/GuardC` | (4700, 840), beat 300 |
| `Ground/Gate` (the crystal gate) | x 5600, 48 px wide, y 0 to 840; open until Voss wakes |
| `Waystone` | x 5720; its `SpawnPoint` is at 5840 |
| `Enemies/ArenaStand` | (5840, 840) (Y9) |
| `Ground/FloorL` | x 5920 to 6240, walk line 840; crumbles in phase 3 |
| `Ground/Crater` | x 6240 to 6880, walk line 960 |
| `Hazards/Spikes` | the crater's floor, x 6240 to 6880 |
| `Ground/PlatformA`, `PlatformB` (one-way) | x 6120 to 6360 and 6760 to 7000, walk line 700 |
| `Ground/FloorR` | x 6880 to 7520, walk line 840; crumbles in phase 3 |
| `Enemies/Voss` | home (6560, 320); side points (6000, 320) and (7120, 320); kneels at (6560, 960); wakes when Rudy's x reaches 5920 |
| `Portal` (a `VossPortal`) | (6560, 960); its guard is Voss |
| `Bounds/Right` | x 7520 |
| `Bounds/ArenaLeft` (X28) | x 5600 |
| `VossBar` | a `CanvasLayer`, top centre (Y5) |
| art only | the diggers and the Amber Heart behind the crater |

Notes on the layout:
- The arena, x 5600–7520, is 1920 px, the view's width, so X28 holds all of it on screen.
- The camera stays at y 540 (`main.tscn:29`): the view is y 0–1080. The crater's floor at 960 and Voss's home at 320 (his top at 140) are on it.
- Every step up is at most 260 px (the crater's floor to a platform), against a 294 px jump (M-02 *GDD*). From the entrance ledge (x 5920 at most) to PlatformA is 200 px across and 140 up, so a Rudy who gets up at the waystone in phase 3, with FloorL gone, can still reach the fight.
- The circle and Voss's kneeling place are the same: the circle shows only when he is gone.
- `Enemies` holds 6 nodes.
- The sketch is `logs/level6-plan/level_6_layout.png`, not committed.

**The things:**

| Thing | Rule |
|---|---|
| Voss (`voss.gd`, `voss.tscn`) | Its script extends `Goblin`, which does not change. It replaces `_patrol()`, `_touch()`, `defeat()`, `reset()` and `_show_frame()`. An `Area2D` on the goblin's layer and mask; box **72 × 180 px**, his feet at the node's origin; under `Enemies`.<br>• **Read-only** (setters push an error): `state`, `health`, `phase` and `awake`; with `ticks_in_state`, `move` (the attack he is on), `spots` (the shards' x) and `beam_y`.<br>• **States** *GDD*: HOVER, TELEGRAPH, VOLLEY, SHARDS, SPIKES, BEAM, LAND, HURT, DEFEATED; defeated at the end is the goblin's `dead`.<br>• **Asleep:** at home, HOVER, health 24, phase 1, not awake. His touch and a cut do nothing. On the first tick Rudy's x is 5920 or more he is **awake**, and the gate closes.<br>• **A cycle:** he flies at 12 px a tick to the side point farther from Rudy (7120 if Rudy is left of x 6560, else 6000), rests 24 ticks (60 after a fall that carries on), then runs his phase's list, and after its LAND starts a new cycle:<br>  – phase 1: VOLLEY, VOLLEY, VOLLEY, LAND *GDD*;<br>  – phase 2: SHARDS, VOLLEY, SPIKES, VOLLEY, LAND *GDD* ("after every fourth attack");<br>  – phase 3: BEAM, LAND *GDD*.<br>• **Each attack** is TELEGRAPH (his glow, the `CAST` frame), then its own state, then HOVER where he is, so that one attack's tell starts **150 ticks** (2.5 s *GDD*) after the last one's; the beam's slot ends when the bar has crossed.<br>• **LAND:** he flies to (6560, 960) and kneels: 120 ticks in phase 1 (2 s *GDD*), 90 in phases 2 and 3 (1.5 s *GDD*). Then, unless a cut ended the phase, a new cycle.<br>• **A cut** (Rudy's swing calls `defeat(&"slash")`): in LAND, the first overlapping tick of each swing takes **2** (*GDD*), and nothing more of that swing counts. At 16 or 8 he is **HURT** for 30 ticks, the `HURT` frame, and no cut counts; then phase 2, or phase 3 and both outer floors crumble, and a new cycle. At 0 he is **DEFEATED**: everything amber in the air bursts; 90 ticks later he is `dead` and hidden.<br>• Awake, and not in LAND, HURT or DEFEATED, a cut is refused: his `Ward` flashes for 18 ticks.<br>• **His touch** is `take_hit()` while awake and not in LAND, HURT or DEFEATED; otherwise nothing. Landing on him is never a stomp (*GDD*).<br>• **`reset()`:** everything amber bursts, the spikes sink, the ward hides. If he is awake and the waystone is lit (Y7), he keeps his health and phase, is put at home and starts a new cycle with a 60-tick rest; if he was dead or DEFEATED, he stays dead and hidden. Otherwise: health 24, phase 1, asleep at home, the gate open, both floors mended |
| Amber bolt (`amber_bolt.gd`, three per Voss, his `top_level` children) | On VOLLEY's first tick each leaves his hand, **110 px above his feet**: one aimed at Rudy's chest (64 px above his feet) as he is on that tick, the others **14°** either side. Each flies straight, **8 px a tick** (480 px/s), for at most 2400 px. Box 24 × 24. It passes through one-way shapes and bursts on solid terrain, the closed gate, or Rudy: **`block_shot()` first**, then `take_hit()`. Not a `Goblin`, so a swing never cuts one |
| Amber shard (`amber_shard.gd`, three per Voss) | On the tell's first tick the spots are fixed at Rudy's x and 220 px either side, each kept 40 px inside the arena, and each glows on the ground. On SHARDS's first tick each falls from y −40 at **32 px a tick**, box 36 × 72, through one-way shapes; it bursts on solid ground or on Rudy, `take_hit()` only, **never blocked** |
| Crystal spikes (`crystal_spikes.gd`) | The crater's floor, x 6240–6880. On the tell's first tick it glows; on SPIKES's first tick a line of spikes rises over 8 ticks to **110 px**, holds 40, and sinks over 12. While they are up, a Rudy inside them is hit, `take_hit()` only, **never blocked**. SPIKES lasts 72 ticks |
| Amber beam (`amber_beam.gd`) | On the tell's first tick its height is fixed at **Rudy's feet − 100 px**, his head (*GDD*), and a thin line shows across the arena there; Voss glides down at 16 px a tick until his feet are 90 px below it. On BEAM's first tick a bar **200 × 28 px** leaves him toward the arena's far side and sweeps at **18 px a tick**; it passes through terrain and bursts on Rudy: **`block_shot()` first**, then `take_hit()`. No push-back (Y4). BEAM ends when the bar leaves the arena |
| Crystal gate (`arena_gate.gd`) | A `StaticBody2D`, 48 × 840 px at x 5600. Open (no collision, hidden) until Voss wakes; closed (solid, shown) after. Only Voss calls `close()` and `open()` |
| Outer floors (`arena_floor.gd`) | `StaticBody2D`s. `crumble()`: they shake for 36 ticks (0.6 s), then lose their collision and their art drops away; a Rudy on one falls into the pit below, Main's own fall. `mend()` makes them whole. Only Voss calls them |
| Arena stand (`arena_stand.gd`) | Extends Level 1's `SwordPickup`, which does not change. When taken, it is back 180 ticks later, and gives the sword then to a Rudy without gear who stands in it. `reset()` as the pickup's (Y9) |
| The circle (`voss_portal.gd`) | Extends Level 4's `GatedPortal`, which does not change: its guard is Voss; `_show_lock()` also hides it while locked, and `_start_hint()` does nothing. When Voss is `dead` it shows, its ring spreads once, and Rudy in it ends the level |
| The bar (`voss_bar.gd`, `VossBar`) | A `CanvasLayer` outside `Enemies`. `Name` ("Aldric Voss", a `Label`) and 12 pips; lit pips = health ÷ 2. Visible exactly while Voss is awake and not `dead`. It reads Voss's `awake`, `health` and `dead`, and writes only its own nodes |
| Dig ledges (`dig_ledge.gd`) | Extend Level 2's `CrumblingLedge`, which does not change; only their art differs. SOLID, TOUCHED, CRACKED 36 ticks after the touch, FALLEN 24 after that, SOLID 180 after the fall. Under `Hazards` |
| Shield guards | Level 5's `shield_guard.tscn`, unchanged |
| Health pack | Level 2's `health_pack.tscn`, unchanged, under `Enemies` |
| Ground | Giant Wood's `wood_ground.gd`, unchanged, with Level 6's tiles; the platforms one-way |
| Sky | `Sky`, a `CanvasLayer` at −1, with `ENV-AMBERVALE-SKY` |

**Art** (`game/content/level_6/art/placeholders.json`, made by `tools/make_placeholders.py`, then drawn over by `tools/stand_ins/level_6.py` through `tools/draw_stand_ins.py`, Revision 7; each name is the real image's). The look follows the GDD: "overcast, lit from below by the crater's amber glow; bare earth, stubble, amber crystal; grief, then hope" (:282). Rudy's outline reads 6.80 against the sky and 6.84 against amber, and earth is the weak colour (3.09), so earth stays the ground under his feet (:293).

| Name | Kind, shape | Texture px | Density | Origin | Like (R5.1), or why not | Stand-in look |
|---|---|---|---|---|---|---|
| `ENV-AMBERVALE-SKY` | ENV, backdrop | 1920 × 1080 | 1 | 0, 0 | as `ENV-PASS-SKY` | low grey overcast; an empty scarred plain with field lines and a few stumps where the village stood; a warm amber glow low on the horizon; the band behind Rudy (y 380–840) calm; opaque |
| `ENV-EARTH-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | as `ENV-SNOW-GROUND-TILE` | bare brown earth with wheat stubble and furrows, a straight top at row 194, darker below; seamless |
| `ENV-CRATER-GROUND-TILE` | ENV, tile | 448 × 676 | 2 | 0, 194 | the same | dark scorched rock with amber crystal veins glowing faintly; seamless. Also the outer floors' art |
| `ENV-DIG-LEDGE`, `ENV-DIG-LEDGE-CRACKED` | ENV, rect | 384 × 128 | 2 | 0, 16 | as `ENV-CRUMBLE-LEDGE` | a lip of dug earth with roots and a plank edge; the cracked one split, with clods falling |
| `ENV-ARENA-PLATFORM` | ENV, rect | 544 × 128 | 2 | 32, 16 | as `ENV-CANOPY-BRANCH`: its box is 240 × 32, with 16 px either end | a floating slab of stone bound with amber crystal, crumbs below |
| `ENV-CRYSTAL-GATE` | ENV, rect | 192 × 1720 | 2 | 96, 1680 | none like it: a wall 48 px wide and 840 tall, with 24 px either side | a column of jagged amber crystal |
| `ENV-CRYSTAL-SPIKES` | ENV, rect | 1280 × 240 | 2 | 0, 224 | none like it: the crater's 640 px line, 110 px tall | a row of sharp amber crystals. The glow before they rise is drawn in code |
| `ENEMY-VOSS-HOVER`, `-CAST`, `-LAND`, `-HURT`, `-DEFEAT` | ENEMY, capsule | 320 × 440 | 2 | 160, 424 | none like it: his box is 72 × 180, twice the goblin's height | a tall, gaunt archmage in dark robes embroidered with amber, floating (GDD :252). CAST: his hands and robe glowing bright (the tell is brightness, :295). LAND: kneeling, one hand on the ground. HURT: thrown back, amber cracking off him. DEFEAT: slumped, the glow gone |
| `PROP-AMBER-BOLT` | PROP, ellipse | 64 × 64 | 2 | 32, 32 | a 32 px orb around its 24 px box | a bright amber orb with a short trail |
| `PROP-AMBER-SHARD` | PROP, rect | 96 × 176 | 2 | 48, 88 | around its 36 × 72 box | a falling amber crystal shard, point down |
| `PROP-AMBER-BEAM` | PROP, rect | 432 × 88 | 2 | 216, 44 | around its 200 × 28 bar | a hot amber bar with a white core |
| `PROP-VOSS-WARD` | PROP, ellipse | 320 × 440 | 2 | 160, 424 | his canvas | a translucent amber shell over his outline |
| `ENV-DIGGERS` | ENV, rect | 960 × 300 | 2 | 480, 300 | art only, 480 × 150 px | small silhouetted villagers with picks and baskets at the crater's back |
| `ENV-AMBER-HEART` | ENV, rect | 480 × 360 | 2 | 240, 360 | art only, 240 × 180 px | the glowing crystal breaking through the crater's floor, behind where Voss kneels |

That is 18 rows. Mipmaps are on for every row but the sky (R5.2). The waystone, the circle's art, the swords, the shield guards and the health pack keep their own art.

### R19.3 Changes outside a level session's footprint

| # | What changes | Why |
|---|---|---|
| X28 | `game/app/main.gd`: one variable, `_arena_left`, read in `_ready()` from the level's `Bounds/ArenaLeft` (null if it has none); one function, `_hold_camera()`, called after the camera follows Rudy in `_physics_process()` and in `_snap_camera()` before `reset_smoothing()`. With the marker, and Rudy's x at least its x, it sets `limit_left` to the marker's x with `limit_smoothed` on; otherwise `limit_left` 0 and `limit_smoothed` off. Without the marker it returns at once | Y1. Main is outside every level's footprint. B1 shows every other suite unchanged |
| X29 | A new test, `game/tests/test_level_6.tscn` and `.gd` (R19.4) | The walk test shows only that the level can be crossed. R19.2's rules need checks of their own |
| X30 | The re-pins in R19.5, in `test_levels_list.gd` and `test_menu_title.gd` (TM7, and a Level 6 branch in its `_continue_to()`).<br>Also, added to `game/tests/scorpion_rule_test.gd`:<br>• `LEVEL_6`, its scene path;<br>• `LEVEL_6_START`, (300, 840);<br>• `LEVEL_6_STARTS`, each guard's start and Voss's home;<br>• `LEVEL_6_SWORDS` and `LEVEL_6_PACK`;<br>• `LEVEL_6_FRESH` and `level_6_fresh()` | Appending Level 6 changes where Level 5's card and Continue lead |

**Used, not changed:**
- Level 1's `goblin.gd` (Voss extends it), `waystone.tscn` and `sword_pickup.gd`/`.tscn` (the arena stand extends the script);
- Level 2's `crumbling_ledge.gd`/`.tscn` (the dig ledge extends them) and `health_pack.tscn`;
- Giant Wood's `wood_ground.gd`;
- Level 4's `gated_portal.gd`/`.tscn` (the circle extends them);
- Level 5's `shield_guard.tscn`.

No file of theirs changes.

Nothing else outside the footprint changes:
- not `rudy.gd` or `rudy.tscn` (Y4), the HUD (Y5), or Main beyond X28;
- not the goblin, the scorpion, the dunes, or Levels 1–5;
- not the save module, the walk test, `tools/make_placeholders.py`, `tools/draw_stand_ins.py`, `game/shaders/`, the wrapper or `teach/`.

### R19.4 What the tests read, and `test_level_6`'s checks

**Section 2's table gains a row:**

| What | Tests read | Tests never |
|---|---|---|
| Level 6's things | **Voss:** his `state`, `ticks_in_state`, `health`, `phase`, `awake`, `move`, `spots`, `beam_y`, `dead`, `visible`, position and `Art` texture path; his `Ward`'s `visible`; each bolt's, shard's and the beam's `visible`, position and `direction`<br>**the arena:** the gate's and each floor's collision shape `disabled`; the spikes' state and height; the circle's `visible` and `unlocked`; the bar's `visible` and its lit pips<br>**the approach:** a guard's `dead`, `state` and position; a dig ledge's `state`, `ticks_in_state` and `Art` texture path; the swords' and the pack's `taken` and `visible`<br>**Rudy:** his hearts, gear, mode, position, `velocity` and `is_on_floor()`<br>**the game:** `Main.state`, `Main.checkpoint_name`, `Sfx` counts, and the viewport's `Camera2D` (`get_screen_center_position()`) | call `_touch()`, `defeat()`, `reset()`, `crumble()`, `mend()`, `close()`, `open()`, `glow()`, `rise()`, `launch()` or any handler; set a `state`; read a member whose name starts with `_` |

**`level_6_fresh()`** checks Level 6 as it arrives:
- Voss asleep at home, HOVER, health 24, phase 1, visible; no bolt, shard or beam shown; the spikes down;
- the gate open, both outer floors whole; the circle hidden and locked; the bar hidden;
- every guard alive, visible, MARCHING, on its walk line, no more than 20 px right of its start;
- both swords and the health pack in place and not taken;
- nothing else under `Enemies` (6 nodes).

**`test_level_6`** runs the real Main on Level 6 at 60 fps (it extends `scorpion_rule_test.gd`), drives Rudy only with key events carrying both codes, prints every placement of Rudy as a `FIXTURE:`, and runs in the scratch form inside the bracket. Expected values come from R19.2, never from the scripts' constants. Health is lowered only by real swings; hits that a check does not measure are printed, not asserted.

| ID | Checks |
|---|---|
| VS1 | Asleep. With Rudy at the start for 300 ticks, and then placed at (5850, 840), past the gate, for 120 more: Voss HOVER at home, not awake, health 24; the gate open; the bar hidden; no bolt shown |
| VS2 | The wake. From (5850, 840) Rudy walks right: Voss is awake within 1 tick of his x reaching 5920; the gate is closed; the bar shows 12 lit pips; Voss flies toward (7120, 320) at 12 px a tick |
| VS3 | Phase 1's rhythm, from the wake: each TELEGRAPH lasts exactly 36 ticks, with the `CAST` frame on every tick; each VOLLEY starts exactly 150 ticks after the last; after the third he is LAND at (6560, 960) for exactly 120 ticks; then HOVER |
| VS4 | A volley. On VOLLEY's first tick three bolts show at his position + (0, −110). The middle one points at Rudy's position − (0, 64) on that tick, within 0.5°, and the others 14° either side; each moves exactly 8 px a tick. Rudy, without gear and standing still, is hit by the middle one: hearts 3 → 2, one more `hurt` sound, the bolt hidden |
| VS5 | Blocked. Rudy with the sword, on the floor, holding K toward Voss: the bolt that reaches him bursts; hearts 3, gear SWORD, no `hurt` sound |
| VS6 | The cut. While he descends to kneel (HOVER), a swing that overlaps him is refused: health 24, `Ward` shown for exactly 18 ticks. In LAND, one swing takes exactly 2, though its live box overlaps him for several ticks; the next swing 2 more |
| VS7 | His touch. Rudy placed overlapping Voss while he hovers is hit (hearts or gear lost, one more `hurt` sound). Rudy falling onto him while he kneels: no `stomp` sound, no hit, health unchanged |
| VS8 | The first threshold. The swing that brings him to 16 makes him HURT for exactly 30 ticks; a swing during it leaves 16; then phase 2, and his next TELEGRAPH is for SHARDS |
| VS9 | Shards. On SHARDS's tell the three spots are at Rudy's x and 220 px either side, glowing for exactly 48 ticks before the drop. A Rudy on the middle spot holding K is hit (gear lost); a Rudy 80 px off every spot is not |
| VS10 | Spikes. The crater glows for exactly 48 ticks, then the spikes rise. A Rudy in the crater holding K is hit; a Rudy on PlatformA is not |
| VS11 | Phase 2's rhythm: SHARDS, VOLLEY, SPIKES, VOLLEY, each tell 150 ticks after the last; then LAND for exactly 90 ticks |
| VS12 | The second threshold and the floor. The swing that brings him to 8 makes him HURT for 30 ticks; then phase 3, his next TELEGRAPH is for BEAM, and both outer floors shake for 36 ticks and lose their collision: a Rudy placed on FloorR falls. The crater and the platforms still hold him |
| VS13 | The beam. On its tell's first tick `beam_y` is Rudy's feet − 100. The bar moves 18 px a tick. A Rudy standing still is hit. A Rudy who jumps when the bar is 150 px from him is not. A Rudy blocking toward it: it bursts, hearts and gear unchanged, and his x moves no more than his own walking |
| VS14 | The end. The swing that brings him to 0 makes him DEFEATED; every bolt, shard and the beam is hidden; exactly 90 ticks later he is `dead` and hidden, and on that tick the circle shows and the bar hides. Rudy walking into the circle: COMPLETE |
| VS15 | A fall carries on. In phase 3, with the waystone lit, Rudy walks off the crater's edge into the right pit: hearts down by 1; he gets up at (5840, 840); Voss's health and phase are unchanged, he is awake, nothing amber is shown, and he starts a new cycle; both floors are still crumbled and the gate closed |
| VS16 | The last heart starts over. Then Rudy falls until his last heart goes: he is back at (300, 840), the waystone dark, and `level_6_fresh()` holds |
| AS1 | The arena stand. Rudy takes it; it is back exactly 180 ticks later; a Rudy without gear standing in it then has the sword. Passed with the sword, it stays |
| BB1 | The bar. While he is awake and alive, its lit pips equal his health ÷ 2 on every tick, through a phase of cuts |
| DL1 | A dig ledge: Rudy placed on DigLedgeA, TOUCHED, CRACKED 36 ticks later and FALLEN 24 after that; its `Art` texture is `ENV-DIG-LEDGE`, then `-CRACKED`, under `res://content/level_6/art/` |
| LP1 | The health pack on the mound: at 2 hearts, touching it gives one back and it is taken. After a death it is back at (4020, 720), not taken and visible |
| CM1 | The camera (X28). Rudy placed at (5000, 840) walks right: below x 5600 the view's centre follows him; within 60 ticks of his x reaching 5600 the view's left edge (centre − 960) is 5600 ± 0.5, and it stays so for 600 ticks while he moves about the arena (hits there are printed, not asserted) |
| CM2 | Back at the opening. After VS16's start over, on the first tick he is back at (300, 840), the view's left edge is 0 |

That is 22 checks.

**Mutations**, run by the session in a copy outside the repository. Each must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| y1 | he wakes at once, with no wake line | VS1 |
| y2 | the gate never closes | VS2 |
| y3 | the volley's glow lasts 24 ticks | VS3 |
| y4 | he kneels 90 ticks in phase 1 | VS3 |
| y5 | the bolts are aimed at Rudy's feet | VS4 |
| y6 | the bolts never ask `block_shot()` | VS5 |
| y7 | every live tick of a swing counts | VS6 |
| y8 | a cut counts outside LAND | VS6 |
| y9 | his touch is harmless while he hovers | VS7 |
| y10 | landing on him while he kneels hurts him (the goblin's `_touch()`) | VS7 |
| y11 | no stagger: the phase changes at once | VS8 |
| y12 | cuts count while he staggers | VS8 |
| y13 | the shard spots are fixed, not around Rudy | VS9 |
| y14 | the spikes ask `block_shot()` | VS10 |
| y15 | phase 2 kneels after three attacks | VS11 |
| y16 | the outer floors never crumble | VS12 |
| y17 | the beam at Rudy's feet | VS13 |
| y18 | the beam never asks `block_shot()` | VS13 |
| y19 | the circle shows from the start | VS14 (and `level_6_fresh()`) |
| y20 | `reset()` always restarts the fight | VS15 |
| y21 | `reset()` always carries on | VS16 |
| y22 | the arena stand never fills again | AS1 |
| y23 | one pip per 4 health | BB1 |
| y24 | the dig ledge keeps Level 2's art | DL1 |
| y25 | the pack sits outside `Enemies` | LP1 |
| y26 | X28 reverted in a copy of `main.gd` | CM1 |

### R19.5 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened. Level 1's to Level 4's cards still lead where they did, so every row that reads them is unchanged.

**Re-pinned** (the expected behaviour changes, because Level 5 is no longer the last level):

| Where | Now | After |
|---|---|---|
| LV1 (`test_levels_list.gd:35`) | the list is `level_1`, `level_2`, `giant_wood`, `level_4`, `level_5` | the same, then `level_6` |
| LV4 (`:44`) | after `""` and Level 1, Level 2; after Level 2, Giant Wood; after Giant Wood, Level 4; after Level 4, Level 5; after Level 5, nothing; after `dunes.tscn`, nothing | the same, except that after Level 5 comes Level 6, and after Level 6, nothing |
| TM7 (`test_menu_title.gd:123`, `:126`, and `_continue_to()` at `:147`) | with every level completed (fixture `level_1`, `level_2`, `giant_wood`, `dunes`, `level_4`, `level_5`), Continue runs the last level, Level 5, at `LEVEL_5_START`, and `level_5_fresh()` | the fixture gains `level_6`. Continue runs the last level, Level 6, at `LEVEL_6_START`, and `level_6_fresh()` |

**Follows:** none; the probe found none.

**Still passing, as the probe showed:**
- LW0–LW5, which follow the list: 31 checks with six levels;
- R13.7, EC4, R14.4 and R14.5;
- every other assertion in the two files;
- every other suite, at its count, with X28 in place (B1).

Each re-pinned file's header says what Revision 19 changed. `HANDOFF.md` gives each row's old and new wording.

### R19.6 How the session goes

1. This revision is added to the brief, as accepted, with my choices for Y1–Y10.
2. **X28 first, alone:** the change to `main.gd`; one import. **Gate:** every suite runs at the start rerun's counts, the walk test 26 checks twice with the same `COUNTED:` lines. Nothing else may change.
3. **Level 6:**
   - the list entry;
   - the manifest, the placeholders, one import, mipmaps, and a second import;
   - `tools/stand_ins/level_6.py`, the drawing, `--check level_6` (18 `stand-in`), one import, and `git diff` showing that no `.import` file or uid changed;
   - the scenes and scripts, from the grey box's;
   - the route, from the bot's, made again on the built level.

   **Gate:** every suite runs. Exactly R19.5's rows fail, each as R19.1 shows. The walk test passes 31 checks twice, with the same `COUNTED:` lines. Anything else stops the work until I decide. If the route cannot reach the circle with no death, the layout is amended in a dated note before any node moves.
4. **Mock frames:** composed in Pillow from the stand-ins at the real camera positions, kept under `logs/`, for me to look at before I play. They show the start with the sword, the dig, a guard, the mound with the pack, the arena asleep, phase 1's volley with Voss glowing, phase 2's shard spots and spikes, phase 3 with the floors gone and the beam's line, and the circle after his fall.
5. `test_level_6` and its mutations y1–y26.
6. The re-pin: exactly R19.5's rows, and X30's constants and helper.
7. The final rerun, as the start's, inside the bracket, with the walk test twice and `test_level_6` in the scratch form and plain. Then `HANDOFF.md`, with:
   - "How a level session uses the contract", carried forward;
   - what this session learned;
   - what a later level would need, now that the list's six levels are built;
   - a list of what the main session should fix in `CLAUDE.md`, including X28's new lines in `main.gd`.

Then I play the level, under `../play-home`. Commits are mine.

---

## Revision 20 — 2026-12-19, CM1's tolerance, after `test_level_6` was first run

**Status: accepted on 2026-12-19.** Claude put the measurement to me with three ways to go, and I chose "60 帧内，放宽到 ±2 px" ("within 60 ticks, widened to ±2 px"), before `test_level_6`'s CM1 was changed.

**Why.** R19.4's CM1 says: "within 60 ticks of his x reaching 5600 the view's left edge (centre − 960) is 5600 ± 0.5, and it stays so for 600 ticks". The first runs of `test_level_6` measured X28's camera as built:
- he reaches x 5600 with the view's left edge at 4535.4;
- the camera eases into its new limit (`limit_smoothed`, at Main's position smoothing speed of 6), so the edge closes on 5600 by a tenth of the gap each tick: 5598.10 at tick 60, within 0.5 px of 5600 from tick 73;
- from then on it holds, 0 of 600 frames off.

R19.1's grey box (B2) had read "eased from 4536 to 5600 in 40–50 ticks". That reading was rough, and Claude took its figure of 60 ticks from it. No change to the game would reach ± 0.5 px by tick 60 short of easing faster, which would change X28 and how the camera feels.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-19 in the Level 6 session, from the measurement above. The choice is mine. The other two ways were: allow 90 ticks at ± 0.5 px (Claude's recommendation), or ease the camera faster in X28.

### R20.1 CM1, replacing R19.4's row

| ID | Checks |
|---|---|
| CM1 | The camera (X28). Rudy placed at (5000, 840) walks right: below x 5600 the view's centre follows him; within 60 ticks of his x reaching 5600 the view's left edge (centre − 960) is 5600 ± 2, and it stays so for 600 ticks while he moves about the arena (hits there are printed, not asserted) |

Nothing else changes. The margin is small: the edge is 1.9 px off 5600 at tick 60. Mutation y26 (X28 reverted) must still fail CM1.

---

## Revision 21 — 2026-12-20, the controls line on the pause screen, before Run 7

**Status: accepted on 2026-12-20.** I read the draft and accepted it as written, with its two rows at 28 px ("接受并提交", "accept and commit"), before Run 7's prompt was written.

**Why.** On 2026-12-19 I asked for a controls guide once all six levels were built: shown when the game starts, and viewable while paused, with what each key does ("在游戏最开始加一个就是操作指南……然后同时暂停的时候也可以查看，就是每个键的功能"). The six levels are merged (`3b95fb82`, refreshed in `95315833`). On 2026-12-20 I narrowed it: on the pause screen, one line of text like the one at the start of the game, nothing more complex, naming every key the game uses, the debug and mute keys included ("暂停的时候，那个操作说明也就是一排说明文字就行了，就跟游戏开头那个说明文字一样……调试键，包括静音键……所有的键……由一排说明文字显示出来"). The HUD changes only after a dated revision (`CLAUDE.md`, "Out of scope"), so this revision comes first.

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-20 in the main session, from my two requests, `game/ui/hud.tscn`, `game/ui/hud.gd`, the input map (`game/project.godot:32-101`), `game/app/system_keys.gd`, `game/app/vsync_debug.gd`, the tests that read the pause screen, and the measurement in R21.1. The request is mine. The wording, the placement and the checks are *proposed*.

### R21.1 Facts checked before this revision

**Every key the game reads**, as of `95315833`:

| Keys | Does | Read at |
|---|---|---|
| ← or A, → or D (`move_left`, `move_right`) | move | `rudy.gd:332` |
| Space, W or ↑ (`jump`) | jump | `rudy.gd:268` |
| J or X (`slash`) | swing the sword, once it is taken | `rudy.gd:274` |
| K or C, held (`block`) | the shield block, with the sword (Revision 15) | `rudy.gd:259` |
| Esc (`pause`) | pause and resume | `system_keys.gd:19` |
| M (`mute_music`), N (`mute_sfx`) | mute or unmute the Music and SFX buses; they work while paused | `system_keys.gd:21`, `:23` |
| F1 (`toggle_debug`) | the debug line at the top of the screen | `hud.gd:233` |
| F3 (`toggle_ai_debug`) | the scorpions' debug view, where there are scorpions | `scorpion_debug.gd:35` |
| F9 (read in code, no action) | vsync off and on, printed to the Output panel; works while paused | `vsync_debug.gd:15` |
| ↑, ↓, Enter or Space (Godot's `ui_*`) | move the menus' focus and press a button | Godot (brief M2) |
| Enter (`restart`), D or → (`go_on`) | on an end card: go on (D and → on Level 1's card only) | `main.gd:188`, `:194` |

**Widths.** The game sets no theme or font, so its Labels draw with Godot's fallback font. Measured on 4.7.2 with `ThemeDB.fallback_font`, in a throwaway project outside the repository:

| Text, at 28 px (the title line's size) | Width |
|---|---|
| the title's controls line as it is | 1112 px |
| every key in one row | 2201 px: wider than the 1920 px view |
| the same row at 24 px | 1887 px: 33 px to spare, less the outline |
| R21.2's first row | 1404 px |
| R21.2's second row | 1292 px |

A line is 39 px high at 28 px.

**The pause screen.** `Hud/Paused` (process mode always) holds `Dim` and `Lines`, a VBoxContainer centred on the view's middle, 520 px high (y 280–800), with `Title` ("Paused"), `Hint` ("Press Esc to resume") and `Menu` (four buttons). The F1 debug line is at the top (y 16–96). Nothing is drawn below y 800 while paused.

**What reads it.** `test_menu_pause.gd` (TP1–TP7) reads the pause menu's buttons, the focus and process modes, never a Label of the pause screen. `checks.gd:1262` and `invulnerable_tint_checks.gd:393` read only `hud.is_showing_paused()`. TM2 pins the title's line through `menu_test.gd`'s `CONTROLS_LINE`. So a new Label under `Hud/Paused` should change no assertion; Run 7's probe checks it before any edit (R21.5).

### R21.2 Decisions (*proposed*)

| # | Decision |
|---|---|
| K1 | **The guide at the start is the title's controls line, unchanged:** "←/→ or A/D move · Space jump · J slash · K block · Esc pause · ↑/↓ and Enter choose" (Revision 2, decision A; K since Revision 15). It is on the first screen of every launch. TM2 still pins it |
| K2 | **The pause screen gains one `Label`, `Hud/Paused/Controls`**, a child of `Paused` beside `Lines`, not inside it: it shows exactly while the pause screen shows, and the menu does not move. It is anchored to the bottom of the view, full width, centred, from y 930 to y 1030 (anchors top and bottom 1.0, offsets −150 and −50, `horizontal_alignment` and `vertical_alignment` centred). Its style is the title line's: 28 px, cream `Color(1, 0.96, 0.86)`, outline `Color(0.16, 0.06, 0.05)` of size 10 |
| K3 | **Its text is two rows in that one Label**, joined by one line break, because every key in one row at the title line's size is wider than the screen (R21.1). Row 1, the play keys, with every second key: `←/→ or A/D move · Space, W or ↑ jump · J or X slash · hold K or C block · Esc pause · ↑/↓ and Enter choose`. Row 2, the sound and debug keys: `M music on/off · N sound effects on/off · F1 debug line · F3 scorpion debug view · F9 vsync on/off` |
| K4 | **The end card's keys are not on it.** The card says its own key ("Press Enter to go on"), and Enter, D and → are on the line already |
| K5 | **It takes no focus.** A Label's `focus_mode` is none, so Resume keeps the focus (M4). It is a `Label`, never `draw_string` (M7). No change to `hud.gd` is expected: `show_paused()` shows `Paused`, and the Label with it |

**Other ways, not chosen:** one row at 24 px, which fits with 33 px to spare but is smaller than the title line; the new rows inside `Lines`, above the buttons as on the title, which moves the pause menu down about 80 px; the second row on the title too, which re-pins TM2 and was not asked for.

### R21.3 What the tests read

Section 2's row "The menus" gains: `Hud/Paused/Controls`'s class, `text`, `is_visible_in_tree()`, `focus_mode`, its global rect and its theme values (`get_theme_font()`, `get_theme_font_size()`, `get_theme_constant("outline_size")`), `Hud/Paused/Lines/Menu`'s global rect, and the input map's key events (`InputMap.action_get_events()`). Tests still never press a button in code or call a handler.

### R21.4 The new test, `test_pause_controls`

`game/tests/test_pause_controls.tscn` and `.gd`, extending `menu_test.gd`. It runs the real Main at 60 fps, drives it only with key events carrying both codes (Revision 3), reaches no circle and so saves nothing, and runs plain and under the scratch `HOME`, inside the bracket. Expected values come from this revision, never from `hud.tscn`.

| ID | Checks |
|---|---|
| PC1 | On the title, and in play before Esc: `Hud/Paused/Controls` exists, is a `Label`, and is not visible in the tree |
| PC2 | Esc in play: the tree is paused, the Label is visible in the tree, its text is exactly K3's two rows, its `focus_mode` is none, and the focus owner is Resume |
| PC3 | It fits: each row, measured with the Label's own font, size and outline, is at most 1840 px wide (the 1920 px view less 40 px each side); the Label's rect lies inside the view; it does not overlap `Paused/Lines/Menu`'s rect |
| PC4 | Every key bound to the input map's twelve actions, and F9, is named on the line, through a table of names in the test from R21.1 (A, D, W, J, X, K, C, M, N, F1, F3, F9, Esc, Space, Enter, keypad Enter as "Enter", ←, →, ↑). A key bound later and not added to the line fails it |
| PC5 | Esc again: the tree is not paused, and the Label is hidden |

**Mutations**, run at my gate in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| k1 | the Label is a child of `Hud`, not of `Paused` | PC1 |
| k2 | row 2 without "F3 scorpion debug view" | PC2, PC4 |
| k3 | the font size 40 | PC3 |
| k4 | the Label centred on the view, over the menu | PC3 |
| k5 | Z added to `jump` in the copy's `project.godot` | PC4 |
| k6 | `show_paused()` gives the Label the focus (`focus_mode` all, `grab_focus()`) | PC2 |

**What the test cannot show.** Whether the two rows read well over the dimmed game, at the 1280 × 720 window, is mine to judge in play: a headless run draws nothing. Whether a browser takes F1, F3 or F9 before the game sees them cannot be checked without templates (D2, F10).

### R21.5 What changes, and how it goes

**Changes:** one node in `game/ui/hud.tscn`, and the new test's two files. Nothing else: not `hud.gd`, Main, the input map, the title line, `menu_test.gd` or any earlier test. This adds the new test to section 8's list of what may be added; `hud.tscn` was already in it. Every suite keeps its count, `test_menu_pause` at 7 and `test_menu_title` at 9.

1. I accept this revision, and it is committed.
2. **Run 7**, the controls line, as every run: its plan prompt; a read-only plan session that first runs every suite on a copy with the Label added and reports any count that changes; my approval; the run, resumed; my gate (one import, every suite inside the real-folder bracket, `test_pause_controls` plain and scratch, mutations k1–k6 in a copy); a commit on my word. If the probe finds an assertion that changes, or a need to change `hud.gd`, the run stops until I decide.
3. I pause the game in play and look at the line: both rows readable, nothing overlapping.
4. `CLAUDE.md` and `HANDOFF.md` are brought up to it.

---

## Revision 22 — 2026-12-20, the heal sound, before Run 8

**Status: accepted on 2026-12-20.** I read the draft and accepted it as written ("接受并提交", "accept and commit"), before Run 8's prompt was written. R22.5 is still open.

**Why.** On 2026-12-20 I decided that only one new sound is made, for drinking the health pack, and none of the others ("能不能只简化为就是只做一个喝血瓶时的音效，其他都不做了", "can it be simplified to just one sound, for drinking the health pack, and none of the others"). Claude wrote the prompt (`design/generation-prompts.md`). I generated four takes in ElevenLabs and chose the third: "我觉得它的声音就是喝血瓶的声音最清脆，最有辨识度，很明显" ("I think it is the crispest drinking-a-potion sound, the most recognisable, very clear"). The takes, their measurements and my choice are in `generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md`. A new sound changes the game and two tests, so this revision comes first (`CLAUDE.md`, "Out of scope").

**Who wrote what.** Claude Code (Claude Opus 5.5) drafted this revision on 2026-12-20 in the main session, from:
- my decision and my choice of take;
- Assignment 2's method for its six sounds (`../assignment-2/design/tools/prepare_sfx.py`);
- `game/systems/audio/sfx.gd`, `game/content/level_2/health_pack.gd`, `game/content/sword_pickup/sword_pickup.gd`, and the tests that read sounds;
- the measurements and the probe in R22.1.

The decision to make the sound, and the take, are mine. The cut, the wiring and the re-pins are *proposed*.

### R22.1 Facts checked before this revision

**The take**, `generated/raw/SFX-HEAL-03.wav`: 48 kHz, 16-bit stereo, 1.000 s, its two channels almost the same (correlation 0.998); its peak is −7.2 dBFS at 97 ms. From a 10 ms loudness envelope, measured by Claude:
- before 60 ms it is more than 30 dB under its loudest 10 ms, and the sound rises from 70 ms to its peak at 90–100 ms;
- its body ends by about 240 ms; a soft tail follows, 31–52 dB under its loudest 10 ms, to about 680 ms;
- from 680 ms it stays about 40 dB or more under its loudest 10 ms, and from 870 ms more than 60 dB under it.

**A game file made from it** in a copy outside the repository, by Assignment 2's method (Q1): cut 60–880 ms, a 5 ms fade in and a 200 ms fade out, mixed to mono, its peak normalized to −1 dBFS, 16-bit WAV at 48 kHz. It is 820 ms long, 78,764 bytes, SHA-256 `d21cef4b7e8d394c803138d06eecef6a924b525157d81f27713734b7c78e7006` (Python 3 with numpy 2.1.3). Its loudest 100 ms is −13.9 dBFS RMS; the six game files from Assignment 2, measured the same way, are from −9.7 (SFX-HURT) to −14.0 (SFX-JUMP), with SFX-PICKUP at −12.6. So the comment on `TRIM` in `sfx.gd`, "their loudest 100 ms are within 4.3 dB of each other", stays true with seven.

**Where the sound would go:**
- `game/content/level_2/health_pack.gd:71` plays `pickup` on the tick the pack heals, right after `heal()` returns true. At full hearts it plays nothing (Revision 8). The pack is in Levels 2, 3, 5 and 6 (`level_2.tscn`, `giant_wood.tscn`, `level_5.tscn`, `level_6.tscn`), one scene for all four.
- `game/content/sword_pickup/sword_pickup.gd:50` plays `pickup` when Rudy takes a sword. It does not change.
- `game/systems/audio/sfx.gd` holds one table of streams and one of trims, keyed by id. Its `_ready()` makes one player per id, so a new id needs only a line in each table.

**What reads sounds:**
- `checks.gd:1194-1202` plays every id in `Sfx.STREAMS`, checks that each plays `SFX-<ID>.wav` on the SFX bus, and that there are exactly six; `:1203-1207` check that every id the game's scripts play has a file and every file is played somewhere.
- `test_level_2.gd` counts `pickup` at the pack: HP1 (`:270`), HP2 (`:285`) and HP4, through `_pack_kept()` (`:387-388`). HP3, HP5, HP6, `test_giant_wood`'s GP1, `test_level_5`'s FP1 and `test_level_6`'s LP1 count no sound.
- `game/tests/capture.gd`, the film tool, reads every id in `Sfx.counts` generically; it asserts nothing.

**The probe.** In a copy of `62ac8878` outside the repository (`git archive`), with the game file above, `heal` added to both tables in `sfx.gd`, and the pack playing `heal` in place of `pickup`. Every suite ran under the copy's own scratch `HOME`, never with the real-folder pair:
- **What failed:** `checks.tscn`, 140 PASS and 1 FAIL: "Sfx.play starts each of the six sounds from its own file, on the SFX bus" (seven ids now). Its next check, "every sound the game's scripts play has a file, and every file is played somewhere", passed. `test_level_2`, 16 PASS and 1 FAIL: HP2, "pickup sounds +0".
- **What passed but stops testing what it says:** HP1 and HP4. Each still checks that no `pickup` plays at full hearts, while the pack's sound is now `heal`, so a pack that played `heal` at full hearts would pass them.
- **Everything else** kept its count, frame counts included: the walk test 31 PASS with `COUNTED:` 734, 931, 1329, 1206, 1214 and 3511; `test_giant_wood` 22, `test_level_4` 25, `test_level_5` 18, `test_level_6` 22 (8029 frames), `test_pause_controls` 5, `test_rudy_block` 12; R1–R15; the save and menu tests; the audit's digest `3793a39b…`; the scorpions 0.0045 ms each; the teaching projects as before. No `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`; the only `ERROR:` lines are "N resources still in use at exit" and WR6's `level_9`.

**The first import.** The first import of the copy, with the new WAV but no `.import` file for it yet, printed `SCRIPT ERROR: Parse Error: Preload file "res://systems/audio/sfx/SFX-HEAL.wav" has no resource loaders`, and Sfx failed to load as an autoload: `sfx.gd` was compiled before the WAV was imported. A second import was clean, and so was the first import of a copy that already held the `.import` file, as a clone of the committed files will. So the run makes and imports the WAV before it wires it in (R22.6).

**The import settings** Godot gave the new WAV are the same as `SFX-PICKUP.wav.import`'s, line for line below the uid and paths (`compress/mode=2`, no trim, no normalize, no loop).

**Git.** The course repository's root `.gitignore` ignores `*.wav`. This folder's `.gitignore` lets `game/systems/audio/sfx/*.wav` through, so the game file is committed; the takes under `generated/raw/` are ignored until a rule lets them through (Q6).

### R22.2 Decisions (*proposed*)

| # | Decision |
|---|---|
| Q1 | **The game file** is `game/systems/audio/sfx/SFX-HEAL.wav`, made from take 3 by a new tool, `tools/prepare_sfx.py`, outside `game/`, so it never ships. It is Assignment 2's method with one row: cut 60–880 ms, fade in 5 ms and out 200 ms, mono, peak −1 dBFS, 16-bit WAV at 48 kHz. The take has no XMP chunk, so none is copied. The tool refuses to write one of Assignment 2's six files. `python3 -I tools/prepare_sfx.py --check` rebuilds the file in memory and compares it with the game file byte for byte, exiting 1 if it differs. The expected SHA-256 is R22.1's |
| Q2 | **Its id is `heal`**, one line in `Sfx.STREAMS` and one in `Sfx.TRIM`, after `pickup`. Its trim is 0.0 dB, as all six are, until I listen; a change to `heal`'s trim alone, by my ear, needs no new revision and is recorded in `HANDOFF.md` |
| Q3 | **The health pack plays `heal`** in place of `pickup`, once, on the tick it heals, exactly where it plays `pickup` today. At full hearts it still plays nothing (Revision 8). This covers its four levels at once, since they share the scene |
| Q4 | **The sword keeps `pickup`.** Nothing else plays `heal` |
| Q5 | **Comments follow:** `sfx.gd`'s "Each of the six sounds" and `checks.gd:38`'s "each of the six sounds" name seven, the six of Assignment 2 and the heal of this revision; `health_pack.gd:7`'s "pickup sound" names the heal sound |
| Q6 | **The prompt, the takes and the log are committed:** `design/generation-prompts.md`, `generated/raw/SFX-HEAL-01.wav` to `-04.wav` (four takes, 192,078 bytes each) and `generated/logs/2026-12-20-elevenlabs-SFX-HEAL.md`, as Assignment 2 committed its takes and logs. This folder's `.gitignore` gains `!generated/raw/*.wav`, with a comment, and its comment "The game's six sound effects" names seven |

**Other ways, not chosen:** playing both `pickup` and `heal` at the pack, which would layer two sounds on one event; a trim other than 0.0 dB before I have listened; a louder take: after the same normalizing, take 2 would be about 5.8 dB louder than take 3 in its loudest 100 ms (−8.0 dBFS, louder than all six), and I did not choose it.

### R22.3 What the tests read

Nothing new. Section 2 already lets tests read `Sfx` counts; the re-pinned checks read `heal`'s count beside `pickup`'s. The tool's `--check` reads the take and the game file.

### R22.4 The assertions that change

Section 7's rule stands: none is deleted, and no expected value is weakened.

**Re-pinned** (the expected behaviour changes, because the pack now plays `heal` and there are seven sounds):

| Where | Now | After |
|---|---|---|
| `checks.gd:1201-1202` | "Sfx.play starts each of the six sounds from its own file, on the SFX bus", with `Sfx.STREAMS.size() == 6` | "… each of the seven sounds …", with `Sfx.STREAMS.size() == 7`. The rest of the check, each id playing `SFX-<ID>.wav` on the SFX bus, is unchanged |
| HP2 (`test_level_2.gd:285`) | at 2 hearts, the touch heals, the pack is taken and hidden, and one more `pickup` sound | the same, with one more `heal` sound and no more `pickup` sounds |

**Passes, but stops testing what it says** (as WR1 did in Revision 6): HP1 (`:270`) and HP4 (through `_pack_kept()`, `:387-388`) check that no `pickup` plays at full hearts. Each also checks that no `heal` plays, so a pack that played its sound at full hearts would fail them. Their other expected values do not change.

**Still passing, as the probe showed:** `checks.gd:1206-1207`, "every sound the game's scripts play has a file, and every file is played somewhere", since the pack plays `heal`; HP3, HP5, HP6; GP1, FP1, LP1; every other suite, at its count.

Each re-pinned file's header says what Revision 22 changed. `HANDOFF.md` gives each row's old and new wording.

**Mutations**, run at my gate in a copy outside the repository, each of which must make its check fail:

| # | Mutation | Fails |
|---|---|---|
| q1 | the pack plays `pickup` again | HP2 |
| q2 | the pack also plays `heal` on a touch at full hearts | HP1, HP4 |
| q3 | the pack plays both `heal` and `pickup` when it heals | HP2 |
| q4 | `heal` removed from `Sfx.STREAMS` and `TRIM`, the pack still playing it | `checks.gd`'s seven sounds, and its "every sound … has a file" |
| q5 | `SFX-HEAL.wav` replaced by `SFX-PICKUP.wav`'s bytes | `tools/prepare_sfx.py --check`. No Godot test reads a sound's bytes: `checks.gd` checks the file's name |

**What the tests cannot show.** How the sound reads in play: whether it is heard as drinking, whether its level sits well beside the music and the other six, and whether 820 ms feels long. Only my ear can judge it. Whether the Web build plays it before a key press is unverified without templates (D2, F10).

### R22.5 Unconfirmed

Which of the prompt file's two SFX-HEAL lines I used, the main one or the fallback without the glug, is not recorded yet; the log says so, and I confirm it before the commit.

### R22.6 What changes, and how it goes

**Changes:** `tools/prepare_sfx.py` (new); `game/systems/audio/sfx/SFX-HEAL.wav` and its `.import` (new); `game/systems/audio/sfx.gd` (two table lines and its comment); `game/content/level_2/health_pack.gd` (one line and its comment); `game/tests/checks.gd` (the re-pinned check and its comment); `game/tests/test_level_2.gd` (HP1, HP2, `_pack_kept()` and its header); this folder's `.gitignore` (Q6); and, committed with them, Q6's files. Nothing else: not Rudy, Main, the HUD, the sword, the music, Assignment 2's six files, the input map, the export preset, `game/shaders/`, the wrapper or `teach/`. This adds the tool and the sound to section 8's list of what may be added; `sfx.gd` and `health_pack.gd` change by this revision.

1. I accept this revision, and it is committed.
2. **Run 8**, the heal sound, as every run: its plan prompt; a read-only plan session; my approval; the run, resumed. Inside the run: first the tool and the game file, then one import, so that the WAV has its `.import` before any script names it (R22.1); then the wiring and a second import; then the re-pins; then the final rerun inside the real-folder bracket.
3. **My gate:** one import, every suite inside the bracket, `tools/prepare_sfx.py --check`, mutations q1–q5 in a copy; a commit on my word, with Q6's files.
4. I listen in play under `../play-home`: Level 2's pack at 2 hearts, and at 3 hearts, where nothing should play.
5. `CLAUDE.md` and `HANDOFF.md` are brought up to it.
