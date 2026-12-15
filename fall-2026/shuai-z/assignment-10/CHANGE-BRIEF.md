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
