# CLAUDE.md — Assignment 10 (walker-rudy, 2D: the final project, from brief to export)

This file began as Assignment 9's, which a scoped Claude Code session drafted and which I reviewed (its history is in `git show a9:fall-2026/shuai-z/assignment-9/CLAUDE.md`). On 2026-12-14, after the brief was committed (`799317c2`), Claude Code brought it up to this assignment at my request:
- "Every run" is new;
- citations to Assignment 9's evidence now point into `../assignment-9/`;
- "Ownership", "One authority", "Out of scope" and "Unconfirmed" follow `CHANGE-BRIEF.md`.

On 2026-12-14, with the brief's Revision 2, Claude Code updated "Assertions that change on purpose" to follow it, moved the `HOME` override out of "Unconfirmed" (Run 2a verified it), and rewrote the Button item there, at my request. With Revision 3, the same day, it added the rule that test key events carry both codes, and corrected the Button item. With Revision 4, it noted that the real folder may hold my own save, and added RF1 and RF4 to the re-pinned rows.

On 2026-12-15, after Run 4 (`67a5aad3`), Claude Code updated this file at my request:
- "Assertions that change on purpose" became "Assertions changed on purpose: done", since Run 4 re-pinned them all;
- a block lists this assignment's tests, with their counts;
- the citations into `game/app/main.gd` follow its current lines, and a bullet says what this assignment added to Main;
- the Button facts moved from "Unconfirmed" to "Godot 4 names", since Run 3a's probe verified them inside the game;
- Quit on the desktop is recorded as my human check, not a test.

On 2026-12-15, after Run 5 (`15a6d3b8`), Claude Code added the export to "Project context" and moved thread support out of "Unconfirmed", at my request.

On 2026-12-15, after Run 6b (`8298cb14`), Claude Code added the level contract at my request: what a level session does ("Every run"), the placeholder tool and the walk test ("Project context" and the test list), who may change them ("Ownership"), and what is still unchecked about them ("Unconfirmed").

On 2026-12-17, after Level 2 was merged (`87f8af90`, brief Revisions 6–8), Claude Code updated this file at my request:
- the level list is three ids, and Level 2 has a bullet in "Project context";
- Rudy's `heal()`, and his citations, which moved 11 lines with it;
- the stand-in driver (Revision 7) in "Project context", the test list, "Ownership", "Out of scope" and "Unconfirmed";
- the walk test's count, `test_level_2`, and Level 2's re-pins;
- the play command, under `../play-home`.

On 2026-12-18, after Level 3's Giant Wood half was merged (`17319a64`, brief Revision 9), Claude Code updated this file at my request, from `HANDOFF.md`'s list "Stale in `CLAUDE.md`":
- the level list is four ids, and Giant Wood has a bullet in "Project context";
- the walk test's count, `test_giant_wood`, and Level 3's re-pins;
- three rows in "One authority" and four facts in "Godot 4 names";
- "Out of scope" and "Unconfirmed";
- two pointers into older handoffs, "Every row changed" and "The two failures", which now name the commit that holds them.

On 2026-12-19, the Level 4 session merged three commits into this branch on my word: `c90413de` (Level 4, brief Revisions 11–13), `c9dee6b3` (Level 3 as one level, Revision 14) and `a7994213` (Rudy's shield block, Revision 15). Claude Code checked `a7994213` on a clean copy in the main session, then updated this file at my request, from the three `HANDOFF.md` lists "Stale in `CLAUDE.md`":
- the level list is `level_1`, `level_2`, `giant_wood`, `level_4`. Level 3 is Giant Wood to the dunes, Level 4 has a bullet, and the dunes are a stage outside the list;
- the block: the input map, Rudy's state machine and public API, his line numbers, the clips and "One authority";
- the test list's counts, `test_level_4`, `test_rudy_block`, and three new re-pin blocks;
- two rows in "One authority" for Level 4, and four facts in "Godot 4 names";
- "Out of scope" and "Unconfirmed". Revision 15 replaced Revision 10's "no new moves for Rudy" (L2).

## Every run: start from HANDOFF.md, end by writing it

Each agent run does **one** task from `CHANGE-BRIEF.md` section 9. A level session (brief D6) is a run whose task is one level, in its own worktree: it also follows `HANDOFF.md`'s section "How a level session uses the contract" (brief Revision 5, R5.4; Revision 7, R7.4), its lists of what Levels 2–4 and Revisions 14 and 15 learned, and its paragraph "A new shot".

**Start.**
1. Read this file, then `README.md` and `GDD.md` if they exist, then `CHANGE-BRIEF.md`, then `HANDOFF.md` if it exists, then `game/project.godot` and every script and test the task touches.
2. Rerun every test `HANDOFF.md` lists, through the wrapper. If any fails, stop and report.
3. Propose the smallest plan and edit nothing until I approve it.

**End.** Write `HANDOFF.md` with:
- the files changed;
- the exact test commands and their real results, pasted;
- what the next run may rely on;
- what is unverified.

**What counts as clean.** A run is clean only if every test exits 0 and its log has no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line. List any other `ERROR:` line and say what it means.

**Ground rules.** Use the Godot 4.7.2 API; if you are unsure something exists, say so instead of guessing. Never open a Godot window. Never commit.

## Project context

- **Root.** This folder stands in for the game repository's root. The game is `game/`, and `teach/` sits beside it (`CHANGE-BRIEF.md`, "Starting point"). Run every command from this folder; the wrapper `cd`s here itself (`scripts/run-test.sh:47`).
- **Godot 4.7.2 stable**, `v4.7.2.stable.official.ed1daf0bf` (first line of every log). Features `"4.7"`, `"GL Compatibility"` (`game/project.godot:16`).
- **Renderer:** GL Compatibility on desktop and mobile (`game/project.godot:113-114`). **The export target is Web**, which needs it; the renderer does not change (brief section 4). Export templates are not installed and are never downloaded (brief D2).
- **Export:** one preset, "Web", in `game/export_presets.cfg` (Run 5): `export_filter="all_resources"`, so the dunes, loaded by path, ship; `exclude_filter="tests/*, previews/*"`; `variant/thread_support=false`, which Run 5's probe showed exists on 4.7.2 and defaults to off, so the export asks for the `web_nothreads_*` templates. A command-line export never writes the preset back, so its other keys' defaults are unconfirmed (`HANDOFF.md`). `build/` is ignored. The state claimed is source-ready.
- **Physics:** 60 ticks/s, Godot's default. `game/project.godot` has no `[physics]` section, and the cost script prints "Physics ticks per second: 60" (`../assignment-9/logs/game_cost_scorpions_60fps.log`).
- **Viewport** 1920 × 1080, `canvas_items` stretch, 1280 × 720 window (`game/project.godot:25-29`).
- **User data:** `application/config/name` is "Walker Rudy" (`game/project.godot:13`), so on macOS `user://` is `~/Library/Application Support/Godot/app_userdata/Walker Rudy/`. Godot itself already writes `logs/` there on every run, because file logging is on (brief P2). The save file is `user://progress.json` (brief S1), read and written only by the `Progress` autoload (`game/systems/save/progress.gd`).
- **Input map:**
  - `move_left` A/←, `move_right` D/→, `jump` Space/W/↑;
  - `toggle_debug` F1, `restart` Enter/keypad Enter, `slash` J/X, `pause` Esc;
  - `mute_music` M, `mute_sfx` N;
  - `toggle_ai_debug` F3, `go_on` D/→ and `block` K/C (`game/project.godot:32-101`).

  `go_on` shares D and → with `move_right`; Main reads it only as a fresh press on Level 1's end card (`game/app/main.gd:186`). On every end card, `restart` (Enter) goes on to the next level (`:180-182`). F9 is read in code (`game/app/vsync_debug.gd:15`), the only key read outside the map. `test_input_map_pin.gd` pins all twelve. **One action is added**, `block`, after `go_on`, so no earlier line moved (brief Revision 15, B8). The menus use Godot's built-in `ui_up`, `ui_down`, `ui_accept` and `ui_cancel` (brief section 8). Space and ↑ are also `jump` (brief F6).
- **Rudy's state machine:** `game/content/rudy/rudy.gd`. `enum Mode` (`rudy.gd:50`), `var mode` (`:95`); `_pick_clip()` (`:344`) returns a clip name each physics tick, played through `RudyLook.play_clip()` (`:286`). The sword's hitbox is `_swing()` (`:292`), which defeats a `Goblin` or a `Scorpion` in its live box (`:299-302`). Level 2's grey goblin and beetle, Giant Wood's mushroom, and Level 4's archer and pirate goblin extend `Goblin`, so one cut defeats them too.
  - **The block** (brief Revision 15) is a state inside PLAY, like the slash, not a `Mode`. `_blocking` (`:107`) is set once each physics tick (`:258-259`): true while K or C is held with the sword, on the floor, in control and not slashing. A jump lowers it (`:272`). He walks at half speed (280 px/s) and cannot start a swing while it is up, and `_pick_clip()` returns `block`. `enum Mode`, `can_be_touched()` and `take_hit()` do not change, so everything that reads them treats a blocking Rudy as before.
- **Rudy's public API the scorpion uses:** `mode` and `can_be_touched()` (`rudy.gd:95`, `:126`), `take_hit(from)` (`:168`), `bounce()` (`:200`), and his position and `velocity.y`. The goblin uses them the same way (`game/content/goblin/goblin.gd:57-60`). For shots, Revision 15 adds two reads that change nothing: `is_blocking()` (`:138`), and `block_shot(travel)` (`:145`), true when he is blocking and the shot moves toward his front. A spore or an arrow asks `block_shot()` first and calls `take_hit()` only if it returns false (`spore.gd:91`, `arrow.gd:94`). A touch never asks, so a touch is never blocked.
- **`heal()`** (`rudy.gd:157`; brief Revision 6, X1): while he can be touched and has fewer than `max_hearts`, one heart back, `hearts_changed` emitted, and true; otherwise false. It is the one public way to add a heart. It was the first change to `rudy.gd` since Assignment 7; the block is the second (Revision 15, X13). Level 2's health pack calls it.
- **Main runs one level at a time:** Level 1 by default, or the scene named by `Main.level_path` in its place (`game/app/main.gd:79`, `_take_level()` `:104`). It takes that level's waystone, portal and pickup (`:95-97`). After a death it calls `reset()` on every child of the level's `Enemies` (`:264-265`). `title_shown` and `level_path` are static, so they survive a reload (`:74`, `:79`; brief F5).
- **What this assignment added to Main** (Runs 2b, 3a and 3b):
  - **the level list**, `game/app/levels.gd` (`id_of_path()` `:42`, `next_path()` `:53`): `level_1`, `level_2`, `giant_wood`, then `level_4`. A scene outside the list, such as the dunes' stage, ends as the last level does: `next_path()` gives `""` (Revision 14);
  - **the level's time**, `_play_ticks` (`main.gd:87`), counted only in play (`:169`). It is private, and no test reads it;
  - **the save**: on reaching a teleport circle, Main calls `Progress.record()` (`:324`) and builds the end card's lines (`_end_card_lines()`, `:344`; brief Revision 2, decision F);
  - **the end-card chain**: Enter on an end card goes to the next level in the list, or back to the title over Level 1 after the last (`_go_on_from_card()`, `:358`; brief D4);
  - **the menus' handlers**, `_on_new_journey()`, `_on_continue()`, `_on_restart_level()`, `_on_title()` and `_on_quit()` (`:194-236`). The buttons are in `game/ui/hud.tscn`, under `Title/Menu` and `Paused/Lines/Menu`. `hud.gd` focuses each menu's first visible button with `grab_focus.call_deferred()` (`hud.gd:141-144`).
- **The scorpion:** `game/content/scorpion/scorpion.gd` and `scorpion.tscn`, an `Area2D`.
  - States: BURIED, EMERGING, CHASING, BURROWING, DEFEATED.
  - Every transition is in `_decide()` (`scorpion.gd:203`), and each state's setup in `_enter()` (`scorpion.gd:226`). `state` is read-only (`scorpion.gd:81`).
  - Exported `start_state` (`scorpion.gd:74`) and `rng_seed` (`scorpion.gd:78`).
  - Its debug view is `scorpion_debug.gd` on the `AiDebug` node, off at start and flipped by F3.
  - It plays in Level 3's desert half and on the dunes' stage. Its code does not change in this assignment (brief section 1, as R14.7 words it).
- **Level 2, The Ashen Reach:** `game/content/level_2/level_2.tscn`, laid out as brief Revision 6's R6.2 table says. Level 1's end card leads to it, by Enter or `go_on`, and so does Continue when it is the first level with no best time.
  - **Grey goblins** (`grey_goblin.gd`) and **beetles** (`beetle.gd`) extend `Goblin`. The beetle replaces `_touch()`, so landing on it is a hit and it is never stomped; it crawls at 60 px/s inside its patrol span.
  - **Crumbling ledges** (`crumbling_ledge.gd`): SOLID, TOUCHED, CRACKED after 36 ticks, FALLEN 24 ticks later, SOLID again 180 ticks after the fall. `state` is read-only (its setter pushes an error), with `ticks_in_state`.
  - **The health pack** (`health_pack.gd`) sits under `Enemies`, so Main's `reset()` brings it back after a death. Below 3 hearts it heals through `heal()` and is taken. At 3 hearts it stays, and a new touch shakes it and shows "Hearts full" for 60 ticks (Revision 8).
  - Its art is stand-ins drawn in code (Revision 7). It still plays the `pickup` sound; a heal sound is left for the sound work (`HANDOFF.md`, "For the sound work").
- **Level 3, Giant Wood to the dunes:** `game/content/giant_wood/giant_wood.tscn`, id `giant_wood` (kept, J2), between Level 2 and Level 4. Its forest is laid out as brief Revision 9's R9.2 table says; Revision 14 added a desert half, so it is one level, as the GDD has it (R14.3). Level 2's end card leads to it by Enter, and so does Continue when it is the first level with no best time. `rudy.gd` and `rudy.tscn` did not change for it (G2, G3).
  - **Mushrooms** (`mushroom.gd`) extend `Goblin` and never walk. States IDLE, SWELLING (30 ticks, the cap's tell) and PUFFING (12); while Rudy is within 900 px in x, a spore every 150 ticks. `state` is read-only (`mushroom.gd:41-45`), with `ticks_in_state`. A stomp or one cut defeats one.
  - **Spores** (`spore.gd`), each a `top_level` child of its mushroom, fly level at 6 px a tick for at most 900 px and burst on terrain or on Rudy. A spore asks `block_shot()` first, and calls `take_hit()` only if it is not blocked (`spore.gd:91`). Spores are on no physics layer and are not a `Goblin`, so a swing never cuts one. A defeated mushroom's spore bursts when the mushroom is hidden, 0.4 s after the defeat, not "flies on" as R9.2 says (exception 1 in Level 3's handoff, `git show 43055b0f:fall-2026/shuai-z/assignment-10/HANDOFF.md`).
  - **Vine planks** (`vine_plank.gd`) are `AnimatableBody2D` pendulums, 25° and 3 s, kept level and one-way; the engine carries Rudy on them through his own `move_and_slide()`. `_place()` sets only `position` (`vine_plank.gd:47-50`).
  - **Quicksand** (`quicksand.gd`), an `AnimatableBody2D`: STILL, SINKING at 40 px/s while he stands on it, SWALLOWED at 120 px (a fall), RISING at 80 px/s once he is off. `state` is read-only (`quicksand.gd:46-50`), with `depth` and `ticks_in_state`. His jump stays full: the GDD's half-height jump is not built (G2). After a swallow he gets up at the waystone's `SpawnPoint`, x 5720, not R9.4's "x 5600" (`main.gd:313`; exception 2 in the same handoff).
  - **The health pack** is Level 2's `health_pack.tscn`, instanced under `Enemies` on the canopy branch at (5180, 420).
  - **The desert half** (Revision 14) is the dunes' stretch, moved 7660 px right, node for node. ScorpionA–D are instanced from `scorpion.tscn` at x 8960, 10560, 10860 and 11510, with the dunes' seeds (1300, 2900, 3200, 3850). QuicksandC (9460–9980) lies between A's and B's territories. The gap is at 11760–11960, the circle at 12460 and the bound at 12760. A second sword stand, `Enemies/SwordStand`, is Level 1's `sword_pickup.tscn` at x 5850, by the waystone (J4). The desert sky fades in over the forest's as the camera passes x 5800 to 6400 (`backdrop_fade.gd`), and an oasis is drawn behind the circle. `Enemies` holds 9 nodes. DS1 ties the copy to `dunes.tscn` by its seeds, places and ground.
  - Its art is 15 stand-ins drawn in code (`tools/stand_ins/giant_wood.py`). SFX-SPORE and SFX-SAND wait for the sound work.
- **The dunes' stage:** `game/content/dunes/dunes.tscn`, unchanged, and no longer in the level list (Revision 14, J1): its stretch is Level 3's desert half. It stays as the stage of Assignment 9's rule tests, which load it by path. No card leads to it, Continue never runs it, and `go_on` works only on Level 1's card. Its card reads as the last level's, `Press Enter to return to the title`, and Enter there gives the title over Level 1 (R14.4, R14.5; J6).
  - Scorpions A, B, C and D at x 1300, 2900, 3200 and 3850, each seeded with its start x.
  - The sword at 2000, the waystone at 2300, the gap from 4100 to 4300, the teleport circle at 4800.
- **Level 4, The port and the crossing:** `game/content/level_4/level_4.tscn`, laid out as brief Revision 11's R11.2 table says, with Revision 12's swords and Revision 13's aim. It is the last level in the list: Level 3's end card leads to it by Enter, and so does Continue once every earlier level has a best time; its own card returns to the title. It has no health pack (the GDD gives it none).
  - **Archers** (`archer.gd`) extend `Goblin` and never walk. States IDLE, DRAWING (36 ticks, the tell) and SHOOTING (12). While Rudy is within 900 px in x and within its aim, an arrow leaves every 120 ticks. It aims only from 15° above level to 75° below it, on the side it faces (Revision 13); outside that it waits in IDLE. `state` is read-only (`archer.gd:52-56`), with `ticks_in_state`. A stomp or one cut defeats one.
  - **Arrows** (`arrow.gd`), each a `top_level` child of its archer, leave the bow aimed at Rudy's chest as he is on that tick. They fly straight at 9 px a tick for at most 1080 px, pass through one-way shapes, and burst on solid terrain or on Rudy. Like a spore, an arrow asks `block_shot()` first (`arrow.gd:94`). It is not a `Goblin`, so a swing never cuts one.
  - **The circle** is a `GatedPortal` (`gated_portal.gd`), which extends `Portal`; `portal.gd` and Main do not change. Its guards are Archers C, D and E. `unlocked` is read-only and derived each tick from their `dead` (`gated_portal.gd:39-43`). While it is locked it is dim, and a new touch shows how many archers are left; when the last falls it lights, and a ring spreads once. Main's reset after a fall brings the guards back, and it is locked again.
  - **Pirate goblins** (`pirate_goblin.gd`) are Level 1's goblin with their own frames, as Level 2's grey goblin is.
  - **Two swords** (Revision 12): the level's `SwordPickup` at x 500, and `Enemies/SwordStand` at x 3950 by the waystone, which Main's reset brings back.
  - **The rope swings** are Giant Wood's `vine_plank.gd` under rope art, and the ground is Giant Wood's `wood_ground.gd` with Level 4's textures.
  - Its art is 20 stand-ins drawn in code (`tools/stand_ins/level_4.py`). SFX-ARROW waits for the sound work.
- **The level contract** (brief section 9, Revision 5 and Revision 7), complete after Run 6b, first used by Level 2:
  - **the level list**, `game/app/levels.gd`, as above. Saves are keyed by its ids (S2), and Enter on a card follows it (D4). It holds `level_1`, `level_2`, `giant_wood` and `level_4`;
  - **placeholder art**, `tools/make_placeholders.py` (Run 6a), Python 3 with Pillow 10.4.0, FreeType 2.13.2 and zlib 1.3.1, outside `game/` so it never ships. A level's manifest is `game/content/<id>/art/placeholders.json`; each PNG has the name the real image will have. A tile's texture width must be a multiple of 32 px, the stripe period, so a ground tile is 448 px wide, not Level 1's 440 (`HANDOFF.md`). A real image must be PNG, RGBA, at the placeholder's size. Every placeholder but a backdrop is imported with `mipmaps/generate=true` (R5.2);
  - **stand-ins drawn in code over the placeholders** (Revision 7), so no level ships with the grey style: the shared driver `tools/draw_stand_ins.py`, one module per level, `tools/stand_ins/<id>.py`, with one drawing function per manifest row, and a record, `game/content/<id>/art/stand_ins.json`. It writes a row only over its grey placeholder or its own last stand-in, so it never overwrites my image. `python3 tools/draw_stand_ins.py <id>` draws; `--check <id>` reports each row as `stand-in`, `placeholder`, `replaced` or `FAIL`. `make_placeholders.py --check` reports a stand-in as `replaced`, so only the driver's check tells a stand-in from my image;
  - **the walk test**, `game/tests/test_level_walk.tscn` (Run 6b), with one route per id in `game/tests/level_routes/<id>.json`. A route holds keys (A, D, W, SPACE, J, X, LEFT, RIGHT, UP) until conditions hold (`x_at_least`, `x_at_most`, `ticks`, `on_floor`, `complete`); no others exist (R5.3, decision 5). For every id it checks LW0–LW5: the route file, the six nodes Main reads, the walk to the circle with no death (hits are printed, never asserted), the saved time, the card's lines and where Enter leads. A level after a failed one is walked on a fresh Main and gets its own verdict;
  - **a level session's footprint** (R5.4, R7.4): one entry in the list, its own scene and art under `game/content/<id>/` with `art/stand_ins.json`, its own route, and its own drawing module, `tools/stand_ins/<id>.py`. Anything else needs a dated revision first, as Revision 6's X1–X3 and Revision 7's X4 were. A new level changes where the level before it leads, so assertions are re-pinned after a dated revision, never deleted. R5.4 named six for Level 2, but Revision 6's probe found 14 assertions, two fixtures that follow, and WR1's fixture (R6.5). So a level session first runs every suite on a throwaway copy with its level in the list, and gives the probe's stand-in level an enemy that is not a scorpion (`HANDOFF.md`, "What Level 2 learned"). Level 3's probe found exactly what that list predicted (R9.1). Level 4's found R10.3's prediction with one correction (R11.1), and Revision 14's found that removing an id also reaches the save tests (R14.1). LW4 and LW5 follow the list and need no re-pin.
- **Clips:** one `AnimationPlayer`, `Look/AnimationPlayer` (`game/content/rudy/rudy.tscn:69`), on the physics callback, with the library `game/animations/rudy_animations.tres` (`rudy.tscn:7`). One clip was added, `block` (Revision 15, B7: one key, cell 11, CHAR-SWORD-BLOCK), so there are 14.
- **Import a fresh copy first:** `godot --headless --path game --import`, and likewise `teach/solution` and `teach/starter` (`../assignment-7/README.md:24`).

### Tests: always through the wrapper

`[GODOT_PROJECT=<project>] scripts/run-test.sh <test-file in <project>/tests/> <fps|realtime> [timeout-seconds]` (`scripts/run-test.sh:2-3`, `:48-52`).

**How the wrapper runs:**
- `GODOT_PROJECT` defaults to `game` (`:48`). A number runs `--fixed-fps <n>`; `realtime` runs without it (`:54-58`). The timeout is 120 s by default, and status 124 means a hang (`:66`).
- A `.tscn` runs as the scene; a `.gd` runs with `--script` (`:59-63`). Tests that load Rudy or the scorpion are scenes, because a `--script` run cannot compile code naming the `Sfx` autoload (`../assignment-7/evidence/brief-probe/README.md:5`). The cost script is the exception: it names no game class and loads scenes at runtime.
- The log is `logs/<project folder's basename>_<test>_<fps>fps.log` or `_realtime.log`, e.g. `logs/game_checks_60fps.log` or `logs/solution_test_e1_emerge_60fps.log` (`:65`).
- Exit 0 is not enough: the run fails on `SHADER ERROR`, `SCRIPT ERROR`, the resource-load lines and `couldn't resolve track` (`:68-73`). Many logs end with `ERROR: N resources still in use at exit` and an ObjectDB leak warning. These come and go between runs, and the wrapper does not match them (`../assignment-9/TEST-REPORT.md:201`).

**Saving and tests** (brief S9).
- A test never writes to the real `user://`. A test that saves sets the save path to a scratch folder and prints it as a `FIXTURE:`.
- Save-touching tests also run with `HOME` pointed at `../scratch-home`, which is created once with `mkdir -p ../scratch-home`. That this moves `user://` on this Mac was verified in Run 2a by `game/tests/test_user_dir_probe.gd`, which fails if it does not.
- When a test checks that the real folder is unchanged, it leaves out `logs/` and `shader_cache/`, which Godot writes itself.
- The real folder may hold my own `progress.json`, from playing the game (brief Revision 4). A test lists it by size and SHA-256 and never reads its contents or writes to it; RF3 checks it is unchanged.
- **Playing.** `godot --path game` plays on my real save. To play apart from it, `HOME` is `../play-home` (`mkdir -p ../play-home`, then `HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/play-home godot --path game`), never the tests' `../scratch-home`: a play save there fails GD4 and NP2 (Level 2's handoff, "The two failures", in `git show be7b918c:fall-2026/shuai-z/assignment-10/HANDOFF.md`). A worktree has its own `../play-home` and `../scratch-home`.

**The game: the earlier layers, the baseline** (`CHANGE-BRIEF.md` section 8). Each keeps its count with 0 FAIL; the count is on its log's `RESULT` line or in its PASS lines.
```bash
scripts/run-test.sh test_rudy_clips.tscn 60            # 51 PASS
scripts/run-test.sh test_rudy_states.tscn 60           # 99 PASS
scripts/run-test.sh test_rudy_edges.tscn 60            # 108 PASS; and at 30: 66 PASS
scripts/run-test.sh test_rudy_pin.tscn 60              # 20 PASS
scripts/run-test.sh checks.tscn 60                     # 141 PASS, "all checks passed"
scripts/run-test.sh invulnerable_tint_checks.tscn 30   # also 60 and 144: 15 PASS each
scripts/run-test.sh test_slash_sparks_config.gd 60     # 108 checks + summary PASS
scripts/run-test.sh test_slash_sparks_state.tscn 60    # 14 PASS
scripts/run-test.sh test_run_dust_config.gd 60         # 61 checks + summary PASS; also realtime, the same 61
scripts/run-test.sh test_run_dust_state.tscn 60        # 14 PASS
scripts/run-test.sh cost_effects.gd 60 300             # Assignment 6's effects: A +0.0058 ms, B +0.0015 ms on 4a3029c8
```

**The game: Assignment 9's pins and the scorpion's tests** (`../assignment-9/TEST-REPORT.md`, "Pins before the change" and "Technique behaviour"). Every scorpion rule test:
- extends `game/tests/scorpion_rule_test.gd` and runs the real Main at 60 fps;
- drives Rudy only with `Input.parse_input_event` (D, A, W, Space, J, Esc, Enter, →, F3). Each key event sets both `keycode` and `physical_keycode`, as a real keyboard's does: the menus' built-in `ui_*` actions match `keycode`, and the project's own actions match `physical_keycode` (brief Revision 3);
- prints `FIXTURE:` for every placement of Rudy;
- reads `state`, positions, `facing`, hearts, gear and `Sfx` counts, and never calls `_decide()` or sets `state`.

Expected values come from the brief, never from the scorpion's constants.

```bash
scripts/run-test.sh test_input_map_pin.gd 60           # 4 PASS (P1-P4)
scripts/run-test.sh test_level_flow_pin.tscn 60        # 5 PASS (L1-L5)
scripts/run-test.sh test_scorpion_r01_buried.tscn 60   # R1: 3 PASS
# likewise, each at 60: r02_wake 3, r03_emerge 4, r04_chase 7, r05_ledge 2, r06_hysteresis 2, r07_give_up 3,
# r08_burrow 4, r09_defeated 3, r10_reset 2, r11_pause 3, r12_debug 3, r13_go_on 9, r14_flow 6, r15_territory 3
scripts/run-test.sh cost_scorpions.gd 60 300           # PASS budget: about 0.0043 ms per scorpion per frame <= 0.05; run in three fresh processes
```
Each rule test's mutations, which make it fail on purpose, are in `../assignment-9/evidence/step-*/` and `../assignment-9/evidence/r15-territory/`. A test that cannot fail tests nothing.

**The game: this assignment's tests** (Runs 1–6, Levels 2–4, and Revisions 14 and 15; the latest real results are in `HANDOFF.md`, "The final rerun", and its table "Every test, with its result"). Each runs at 60. The order matters: the real-folder pair brackets every save-touching run.
```bash
scripts/run-test.sh test_real_folder_before.tscn 60       # 3 PASS; plain HOME only, before everything else
scripts/run-test.sh audit_scorpion_after_hit.tscn 60 300  # measures and asserts nothing about P1; its last line, AUDIT DIGEST sha1 3793a39b…, is the same on every run
scripts/run-test.sh test_levels_list.tscn 60              # 5 PASS
scripts/run-test.sh test_save_read.tscn 60                # 20 PASS; likewise test_save_newer 3, test_save_write 6, test_save_unwritable 3
scripts/run-test.sh test_save_round_trip_write.tscn 60    # 1 PASS; then test_save_round_trip_read.tscn, 2 PASS: two processes, in that order
scripts/run-test.sh test_save_game_best.tscn 60           # 4 PASS; likewise test_save_game_pause 2, test_save_game_title 5, test_save_game_unwritable 2
scripts/run-test.sh probe_menu_input.tscn 60              # 8 PASS (P1-P7; P2 in two forms)
scripts/run-test.sh test_menu_title.tscn 60               # 9 PASS; likewise test_menu_pause 7, test_menu_end_card 9 (1488 frames)
HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_level_walk.tscn 60 300   # 21 PASS (1 + 5 per level); COUNTED level_1 734, level_2 931, giant_wood 1329, level_4 1205 on every run
HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_level_2.tscn 60          # 17 PASS: GG1-GG4, BT1-BT3, CL1-CL4, HP1-HP6 (Revisions 6 and 8)
HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_giant_wood.tscn 60 300   # 22 PASS: MU1-MU12, VP1, VP2, QS1-QS4, GP1, DS1-DS3 (Revisions 9, 14, 15)
HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_level_4.tscn 60 300      # 21 PASS: SW1, SW2, AR1-AR15, PG1, GC1-GC3 (Revisions 11-13, 15)
HOME=<absolute path of ../scratch-home> scripts/run-test.sh test_rudy_block.tscn 60       # 12 PASS: BL1-BL12, the block on Level 1 (Revision 15)
scripts/run-test.sh test_user_dir_probe.gd 60             # 3 PASS; once under the scratch HOME, once plain
scripts/run-test.sh test_real_folder_after.tscn 60        # 3 PASS; plain HOME only, after everything else
```
- Every suite above and every earlier one also runs as `HOME=<absolute path of ../scratch-home> scripts/run-test.sh …`, except the real-folder pair.
- No test activates Quit (brief Revision 2). On the desktop, I checked by hand that it closes the game: I pressed it with the keyboard while playing after Run 3b (`logs/human-check-run3/README.md`).
- Two tests run under the scratch `HOME` only: `test_save_guard.tscn` (4 PASS; GD0 fails at once under the real `HOME`), and `test_no_progress_anywhere.tscn` (2 PASS), run after every other suite (F1).
- `test_level_walk.tscn` runs under the scratch `HOME` inside the bracket, as R5.3 says. It saves only to `../scratch-home/save-tests/level-walk/`, which it empties first, so it also passes plain (Run 6b's gate). Run it twice: its `COUNTED:` lines must agree. Besides section 2's rows, tests may read Rudy's `is_on_floor()` (R5.3).
- **The placeholder tool's own check**, outside Godot: `python3 -I tools/make_placeholders.py --self-test` exits 0 and ends `self-test: PASS`. It writes only under `../scratch-home/placeholder-selftest/` and lists `game/` before and after to show nothing there changed. It does not cover the name check's skip of the manifest's own folder; Run 6a's gate checked that by hand (`a38c3847`).
- **The stand-in driver's own checks** (Revision 7): `python3 -I tools/draw_stand_ins.py --self-test` exits 0 and ends `self-test: PASS` (18 PASS lines). It renders Level 2's module and manifest into `../scratch-home/stand-in-selftest/` only, refuses an output folder inside `assignment-10/`, and lists `game/` before and after. `python3 -I tools/draw_stand_ins.py --check level_2` exits 0 with `counts: 11 stand-in`, `--check giant_wood` with `counts: 15 stand-in`, and `--check level_4` with `counts: 20 stand-in`, until my images replace them.
- `test_level_2.tscn` runs under the scratch `HOME` inside the bracket; it also passes plain (the main session's check of `87f8af90`). It extends `scorpion_rule_test.gd` and uses its Level 2 helpers, `level_2_fresh()`, `LEVEL_2`, `LEVEL_2_START` and `NEAR_PORTAL_2`, which any test that reaches Level 2 should use. `test_giant_wood.tscn`, `test_level_4.tscn` and `test_rudy_block.tscn` run the same way (scratch inside the bracket, and also plain). From `scorpion_rule_test.gd`, a test that reaches Level 3 uses `GIANT_WOOD`, `NEAR_PORTAL_GW` (12160, 840 since Revision 14), `LEVEL_3_SCORPIONS` and `level_3_scorpions()`; one that reaches Level 4 uses `LEVEL_4`, `LEVEL_4_STARTS`, `LEVEL_4_SWORDS` and `level_4_fresh()`.

**Assertions changed on purpose: done.** Run 4 (`67a5aad3`) re-pinned every row of brief Revision 2's R2.3 and Revision 4's R4.2, and every earlier test again passes with its count from before Run 3. Run 4's handoff ("Every row changed", in `git show 67a5aad3:fall-2026/shuai-z/assignment-10/HANDOFF.md`) gives each one's old and new wording. What changed:
- **re-pinned**, because D4 or a menu rule changed the behaviour: `checks.gd:425`; L1 and L3; R13.3, R13.4 and R13.7; R14.4 and R14.5; GU2;
- **re-pinned** by brief Revision 4: RF1 and RF4 check for no `progress.json.tmp`, and RF4 also that `progress.json` exists after exactly when it did before;
- **new input**, with the expected value unchanged: the title's taps of `restart` became the Enter key (in `checks.gd`, `invulnerable_tint_checks.gd` and `test_run_dust_state.gd`), and R1 sends W in place of Space;
- **fixtures, not assertions:** `checks.gd`'s `_start_level()` sets `Main.level_path = ""`; L2, R13.5 and R14.6 start from a printed fixture.

**Level 2's re-pins** (brief Revision 6, R6.5; `87f8af90`), because Level 2 now follows Level 1:
- **re-pinned**, 14: `checks.gd:425` (its check at `:430`), L2, L3, R13.4, R13.6, R13.8, R13.9, LV1, LV4, EC1, EC5, TM6, TM7 and GU2. Where an old assertion checked four BURIED scorpions on arrival, the re-pin checks `level_2_fresh()`. The scorpions are still checked where the dunes are reached, now through Level 2's card (R13.9, TM7);
- **follows**, with the expected value unchanged: R13.7 and EC4 reach the dunes through Level 2's card;
- **a fixture:** WR1's level id "not in the list" is `level_9`, not `level_2`.

Level 2's handoff ("The re-pin (R6.5), file by file", in `git show be7b918c:fall-2026/shuai-z/assignment-10/HANDOFF.md`) gives each one.

**Level 3's re-pins** (brief Revision 9, R9.5; `17319a64`), because Giant Wood now follows Level 2. Level 1's card still leads to Level 2, so none of Level 2's re-pins changed again:
- **re-pinned**, 3: LV1 and LV4 (the list), and TM7's fixture, whose "every level" now includes `giant_wood`; TM7's expected value, the dunes, is unchanged;
- **follows**, with the expected value unchanged: R13.9's path (and R13.7 and R13.8 after it) and EC4's fixture (and EC4, EC3, EC5, EC6.1–EC6.4 after it) take one more card, Giant Wood's, on the way to the dunes. R13 then ran 1328 frames (1150 since Revision 14).

Level 3's handoff ("The re-pin (R9.5), file by file", in `git show 43055b0f:fall-2026/shuai-z/assignment-10/HANDOFF.md`) gives each one.

**Level 4's re-pins** (brief Revision 11, R11.5; `c90413de`), because Level 4 came after the dunes:
- **re-pinned**, 7: LV1 and LV4 (the list); TM7, whose "every level" gained `level_4` and whose Continue then ran Level 4; and R13.7, R14.4, R14.5 and EC4, which read the dunes' card as a middle level's (H6);
- **a fixture:** EC3, EC5 and EC6.1–EC6.4 start from a fresh Main on the title, printed;
- **left in place, unused:** `TO_TITLE_LINE` in `test_scorpion_r13_go_on.gd` and `test_menu_end_card.gd`, and `TO_TITLE_LINE` and `NEW_JOURNEY` in `test_scorpion_r14_flow.gd`.

Level 4's handoff ("The re-pin (R11.5), file by file", in `git show c90413de:fall-2026/shuai-z/assignment-10/HANDOFF.md`) gives each one.

**Revision 14's re-pins** (R14.6; `c9dee6b3`), because the dunes left the list:
- **re-pinned:** LV1–LV4; R13.9 and R13.7, now on Level 3's desert half; R14.4 and R14.5, back to the last card's wording, since the stage is outside the list (J6); EC4; SG4, which records under `giant_wood`;
- **fixtures:** R13.9's and EC4's paths, which lose Giant Wood's own card; TM8's only completed level, WR1's id and NW2's second id, now `giant_wood`;
- **left in place, unused:** `NEAR_PORTAL_DUNES` (`save_game_test.gd`, `test_scorpion_r13_go_on.gd`), and the dunes branch of `test_menu_title.gd`'s `_continue_to()`.

Revision 14's handoff ("The re-pin (R14.6), file by file", in `git show c9dee6b3:fall-2026/shuai-z/assignment-10/HANDOFF.md`) gives each one.

**Revision 15's re-pins** (R15.6; `a7994213`), for the new action, clip and hint: P2 (twelve actions), clips checks 7 and 11 (the `block` clip), and `menu_test.gd`'s `CONTROLS_LINE` (TM2). Each file keeps its number of checks. `HANDOFF.md` ("The re-pins (R15.6), file by file") gives each one.

No earlier assertion changes any more without a dated revision of the brief first. Never delete a failing assertion, and never weaken an expected value.

**The teaching projects** (`../assignment-9/evidence/step-3-exercises/README.md`; `../assignment-9/TEST-REPORT.md`, "Exercise checks"). `teach/solution/` and `teach/starter/` are standalone Godot 4.7 projects, GL Compatibility, 60 ticks/s, kept as they were at `a9`. Import each once in a fresh clone.
```bash
GODOT_PROJECT=teach/solution scripts/run-test.sh test_e1_emerge.tscn 60   # 3 PASS; likewise test_e2_give_up.tscn 3, test_e3_ledge.tscn 3
GODOT_PROJECT=teach/starter  scripts/run-test.sh test_e1_emerge.tscn 60   # exit 1 on an assertion; likewise e2, e3
```
- On **the solution** every check passes, 3 PASS each.
- On **the starter** every exercise fails on an assertion, never on an error line: E1 fails 2 (E1.2, E1.3), E2 fails 1 (E2.3), E3 fails 2 (E3.2, E3.3) (`../assignment-9/logs/starter_test_e*_60fps.log`).
- The two projects differ only in `project.godot`'s name and description and in `scorpion/scorpion.gd`. Never put solution code in the starter to make a check behave.
- `teach/TUTORIAL.md`, `teach/DEBUGGING.md`, `teach/REPORT.md` and `teach/LICENSE` (MIT, for everything in `teach/`) are Assignment 9's. A learner's clone holds only `teach/` and `scripts/`.

## Current change

@CHANGE-BRIEF.md

## Ownership

- Every file in `game/shaders/` (the `.gdshader` files and their `.uid` files) is written by hand by me and is never edited by an agent.
- `teach/` stays as it was at `a9`. The tutorial's prose and the learning objectives are mine (Assignment 9's brief, "Who wrote what": `git show a9:fall-2026/shuai-z/assignment-9/CHANGE-BRIEF.md`). Agents do not edit them.
- `CHANGE-BRIEF.md` changes only by a dated revision added at its end, which I approve. The decisions in its section 0 are mine.
- `scripts/run-test.sh` stays as committed in `3eaded29` (brief section 8).
- Clips live as resources in `game/animations/` or in the scene that owns them, never built in code at runtime. A test may damage an in-memory copy for a negative check and never save it (`game/tests/test_rudy_clips.gd:34-38`).
- `tools/make_placeholders.py`, `tools/draw_stand_ins.py`, `game/tests/test_level_walk.gd` and `game/app/levels.gd`'s helpers are shared by every level session. A level session adds its own list entry, scene, art, `art/stand_ins.json`, route and `tools/stand_ins/<id>.py`, and changes nothing else of these, nor another level's files, without a dated revision of the brief first (R5.3, decision 5; R5.4; R7.4).
- Git is read-only for agents: `status`, `diff`, `log` and `show`. No commit, stage, stash, reset, restore, clean, branch switch or file deletion through git. Commits are mine.

## One authority

Exactly one writer for each piece of state. Never add a second.

| What | Its one writer |
|---|---|
| Rudy's `mode`, gear, hearts and position | `rudy.gd`. Main sets `mode` only at the title and at the start of play (`game/app/main.gd:137`, `:244`), as before. A heart comes back only through `heal()` (`rudy.gd:157`), which Level 2's health pack calls. Tests place Rudy only as a printed fixture |
| A crumbling ledge's `state` | its own script, `game/content/level_2/crumbling_ledge.gd`; read-only to everything else (its setter pushes an error, `:37-41`) |
| A mushroom's `state` | its own script, `game/content/giant_wood/mushroom.gd`; read-only to everything else (`:41-45`) |
| A quicksand pit's `state` and `depth` | its own script, `game/content/giant_wood/quicksand.gd`; `state` is read-only to everything else (`:46-50`) |
| A vine plank's position | its own script, `game/content/giant_wood/vine_plank.gd`, in `_place()`; it never sets `rotation` (`:47-50`; "Godot 4 names") |
| An archer's `state` | its own script, `game/content/level_4/archer.gd`; read-only to everything else (`:52-56`) |
| A gated circle's `unlocked` | nobody: `game/content/level_4/gated_portal.gd` derives it on every tick from its guards' `dead`, and its setter pushes an error (`:39-43`) |
| Whether the shield is up (`_blocking`) | `Rudy`, once each physics tick (`rudy.gd:258-259`); a jump, a hit, a fall, a respawn and the celebration lower it. Shots read it only through `block_shot()`, which changes nothing, so hearts and gear still change only in `take_hit()` |
| `Look/Sprite` `frame` and `visible`; `Look/SlashRig` and its rig's keyed properties | `Look/AnimationPlayer`. The texture is set only in `rudy.tscn:34`, and `autoplay` is empty (`rudy.tscn:74`) |
| `Look`'s `scale.x` (facing) and `modulate.a` (flash) | `Rudy` (`rudy.gd:283-284`) |
| Which clip plays | `Rudy`, only through `RudyLook.play_clip()` (`rudy.gd:122`, `:286`) |
| `SwordHitbox/Shape` `disabled` and `position` | `Rudy`'s `_swing()` (`rudy.gd:293-295`); never keyed |
| The scorpion's `state` | its own script: every transition in `_decide()`, each state's setup in `_enter()`. `state` is read-only to tests and the debug view (its setter pushes an error). `start_state` is set only in scene files |
| The scorpion's give-up count (`give_up_ticks`, `out_ticks`) and its RNG | its own script, in `_enter()` and `_decide()`. The RNG is seeded from `rng_seed` in `_ready()` and `reset()`, and never `randomize()`d |
| The scorpion's effect on Rudy | only his public API: it reads `mode`, position and `velocity.y`, and calls `take_hit()` and `bounce()`. It never sets his state, position or hearts |
| The debug view | `scorpion_debug.gd` writes only its own `visible` and draws. It reads the scorpion's public fields, and nothing reads it |
| Saved progress, in memory and on disk | the save module alone (brief S1–S10). It changes progress only after a whole file has been validated, and writes only through a temporary file and a rename |
| The order of levels | the one level list (brief section 9). Main, the end card and Continue read it |

No `AnimationTree`, second `AnimationPlayer`, `AnimatedSprite2D` or RESET clip exists for Rudy, and none is added.

## Godot 4 names

- Use Godot 4 class, property and method names for 4.7.2, never Godot 3 names:
  - `loop_mode`, not `loop`; `speed_scale`, not `playback_speed`;
  - `AnimatedSprite2D` with `sprite_frames`, not `AnimatedSprite`, `frames` or `playing` (`../assignment-7/evidence/brief-probe/README.md`);
  - `Area2D` with `monitorable` and `monitoring`;
  - `PhysicsShapeQueryParameters2D` and `intersect_shape()`, as the goblin and the scorpion use them (`goblin.gd:58`, `scorpion.gd:187`);
  - `PhysicsRayQueryParameters2D` and `PhysicsDirectSpaceState2D.intersect_ray()` (`../assignment-9/logs/probe_claude_md_review.log:17-20`);
  - `RandomNumberGenerator` with `seed`, which repeats its draws (`:21`).
- An area query finds an `Area2D` whether or not it is `monitorable` (`../assignment-9/evidence/step-0-probe/README.md`, fact 3). What keeps a scorpion harmless outside CHASING is its state.
- `draw_string()` on 4.7.2 takes 11 parameters, the last `oversampling` (`../assignment-9/evidence/step-0-probe/README.md`, fact 5). Menu text is a `Label` or a `Button`, never `draw_string`, so it can carry an `accessibility_name` (brief M7).
- From Module 15, section 4:
  - `FileAccess.open()` returns `null` on failure;
  - a file is flushed when it is closed;
  - `DirAccess.rename()` replaces an existing destination;
  - deserialized objects can carry code, so never allow them from a save file.
- Focus a menu's first button from code when it appears: `grab_focus.call_deferred()` (assignment text; brief M1).
- **Buttons on 4.7.2**, verified inside the game by `game/tests/probe_menu_input.tscn` (Run 3a, 8 PASS; brief Revisions 2 and 3):
  - a Button never receives an action sent with `Input.action_press` (P1);
  - a key event reaches the menus only if it carries `keycode`: the built-in `ui_*` actions match `keycode`, and this project's actions match `physical_keycode` (P2);
  - a Button acts on the release of `ui_accept` (P3);
  - while the tree is paused, only a menu with `PROCESS_MODE_WHEN_PAUSED` or `ALWAYS` gets input (P4);
  - `accessibility_name` exists on `Control` (P5). Check a property with `"name" in object`: `ClassDB.class_has_property()` does not exist on 4.7.2.
- **Found in the Level 3 session** (`HANDOFF.md`, "What Level 3 learned"):
  - a `top_level` child is hidden when its parent is hidden: `top_level` frees the transform, not the visibility;
  - on an `AnimatableBody2D` with `sync_to_physics`, set `position` and `rotation` in one assignment (`transform = …`), or set only one. Set separately in the same tick, the second set lost the first. Why is inferred, not read in the engine's source;
  - right after a test places Rudy, `is_on_floor()` still reports the tick before: wait one frame before waiting for him to land;
  - Main respawns Rudy at the lit waystone's `SpawnPoint`, 120 px right of the stone (`waystone.tscn`; `main.gd:313`).
- **Found in the Level 4, Revision 14 and shield sessions** (`HANDOFF.md`, "What Level 4 learned", "What Revision 14 learned" and "What Revision 15 learned"):
  - `intersect_shape()` returns one-way shapes too. `shape_find_owner()` and `shape_owner_get_owner()` give the `CollisionShape2D`, whose `one_way_collision` tells one apart (`arrow.gd`);
  - a ray that starts inside a `WorldBoundaryShape2D`'s half-plane does not hit it (`hit_from_inside` is false);
  - a GDScript lambda captures locals by value, so it cannot set an outer local: record into a `Dictionary` declared outside it;
  - a variable named `floor` shadows the built-in function, and Godot warns.
- An `Array`'s `max()` and `min()` return a Variant: type the variable (`var x: float = …`), since `:=` cannot infer it (`../assignment-9/evidence/step-7-cost/README.md`).
- `callback_mode_process`: physics is 0 (`../assignment-7/evidence/brief-probe/logs/anim_clock_physics_60fps.log:3`).
- Key times and `Animation.step` are 32-bit floats: compare with `is_equal_approx` or a tolerance (`../assignment-7/logs/probe_headless_facts_60fps.log:12-17`).
- If you are unsure a class, property, method or export option exists in 4.7.2, say so, then check it (`ClassDB`, or load and read back) instead of guessing.

## Out of scope

- Everything brief section 8 says must not change:
  - how Rudy moves, jumps, swings, gets hurt, flashes and respawns;
  - collision shapes and layers;
  - the scorpion, and `dunes.tscn` as the rule tests' stage (Revision 14 moved its stretch into Level 3; the scene itself did not change);
  - the effects, clips and animations;
  - `game/shaders/`, `scripts/run-test.sh` and `teach/`;
  - every earlier assertion, except by a dated revision of the brief ("Assertions changed on purpose: done", above).

  Revision 15 is the one exception for Rudy: the block, in `rudy.gd`, one clip, one input action and the controls line (X13–X16). Nothing else of how he moves changes, and every earlier Rudy suite keeps its count.
- The input map, except `block` (Revision 15). The menus use the built-in `ui_*` actions.
- Building any level in the session that runs this brief. Each new level is built in a session of its own, in its own worktree: Level 2 (`87f8af90`), Level 3 (Giant Wood `17319a64`, then as one level `c9dee6b3`) and Level 4 (`c90413de`) are done and merged. Revision 10 opened Levels 4–6 one at a time (L1): Level 5 is next, from this branch, then Level 6, and what time leaves out is cut from the end. `HANDOFF.md`'s "Level 5, predicted" says what it should re-pin; it is not probed.
- New generated art or sound. A level's art is grey placeholders from `tools/make_placeholders.py` with stand-ins drawn over them by `tools/draw_stand_ins.py`, only in the level sessions (D6, R5.2, Revision 7). My own images may replace them later. For Level 2 I found the stand-ins good enough, and its image prompts stay unmerged on their own branch (Level 2's handoff). A heal sound, Level 2's other sounds, SFX-SPORE, SFX-SAND, SFX-ARROW and SFX-BLOCK wait for the sound work (`HANDOFF.md`, "For the sound work").
- Export templates, a Web build and anything 3D (brief D2, D5).

## Unconfirmed

- **Web-only behaviour.** Audio before a key press, Quit hidden on the Web, and WebGL 2 particles: none can be checked without templates (brief F10).
- **Stand-ins in the game.** How the stand-ins of Levels 2–4 look at game scale, with the outline shader and `flip_h`, was judged only in my play; no test reads pixels. A PNG drawn over a placeholder keeps its `.import` file and uid: checked for 46 stand-ins (Level 2's 11, Giant Wood's 15, Level 4's 20), not yet for one of my own images. The same bytes are promised only with the same Pillow, FreeType and zlib (`HANDOFF.md`).
- **Level 3 in play.** I played the forest once (2026-12-18), and Level 3 as one level once after Revision 14, and found no problem. Two things differ from R9.2 and R9.4's wording, the spore after a defeat and the respawn at x 5720 (exceptions 1 and 2 in Level 3's handoff, `git show 43055b0f:fall-2026/shuai-z/assignment-10/HANDOFF.md`); no dated note records them yet. The canopy detour is not walked by any test: the route skips it, and GP1 places Rudy on the branch.
- **Level 4 in play.** I played it twice, the second time after Revisions 12 and 13, and found no problem. No test measures Archers A, B, C or E at the edges of their aim, two archers shooting at once, or the climb to yard A through play (Level 4's handoff, "What is unverified").
- **The block in play.** I played it once and found no problem. Whether the frame reads as a block, whether 280 px/s feels like half speed, whether K and C sit well beside J and X, and whether a shot bursting at the shield reads as blocked with no sound, all rest on that play. Walking off a ledge or into the circle with the shield up is not reached by a check (`HANDOFF.md`, "What is unverified").
- **Earlier citations.** The citations into `../assignment-7/` and `../assignment-9/` were checked to exist on 2026-12-14; not every cited line was reread.
